pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Services.UPower
import Quickshell.Services.Notifications
import QtQuick

// Original synthesized interface cues. Missing events remain silent.
Singleton {
    id: root
    readonly property string dir: Assets.dir + "sounds/"
    property var have: ({})            // event -> number of variants
    property bool ready: false
    property real lastLight: 0
    property real lastVoice: 0
    property real lastFlash: 0
    property var lastPlayed: ({})
    property bool warned: false
    readonly property int battery: UPower.displayDevice && UPower.displayDevice.isPresent ? Math.round(UPower.displayDevice.percentage * 100) : -1

    function init() { scan.running = true }
    // Blink the keyboard backlight three times, then return to the saved colour (not in stealth)
    function kbdFlash(hex) { }

    function play(name, volume) {
        var level = Assets.soundLevel
        if (Assets.stealth || level <= 0 || Preferences.sound.volume<=0 || !have[name]) return
        var extra = name.startsWith("voice_") || name.startsWith("amb_")
        if (extra && (level < 2 || !Preferences.sound.voice || Preferences.appearance.atmosphere !== "Cinematic")) return
        var now = Date.now()
        if (now-(lastPlayed[name] || 0)<(name==="alert" ? 1000 : 100)) return
        var played=Object.assign({},lastPlayed); played[name]=now; lastPlayed=played
        if (name === "hover" || name === "move") {       // no machine-gunning
            if (now - lastLight < 110) return
            lastLight = now
        }
        if (name.startsWith("voice_")) {
            if (now - lastVoice < 45000) return
            lastVoice = now
        }
        var i = Math.floor(Math.random() * have[name])
        Quickshell.execDetached(["pw-play", "--volume", String((volume === undefined ? 0.45 : volume) * Preferences.sound.volume), dir + name + "." + i + ".wav"])
    }

    Process {
        id: scan
        command: ["sh", "-c", "ls " + root.dir + " 2>/dev/null; [ -e \"$XDG_RUNTIME_DIR/wardogs-greeted\" ] && echo __greeted; touch \"$XDG_RUNTIME_DIR/wardogs-greeted\""]
        property bool greeted: false
        property var found: ({})
        stdout: SplitParser {
            onRead: line => {
                if (line === "__greeted") { scan.greeted = true; return }
                var m = line.match(/^(.+)\.\d+\.wav$/)
                if (m) scan.found[m[1]] = (scan.found[m[1]] || 0) + 1
            }
        }
        onRunningChanged: {
            if (running) { found = ({}); greeted = false; return }
            root.have = found
            root.ready = true
            if (!greeted) { root.play("login", 0.5); root.play("voice_login", 0.5) }
        }
    }

    // Own one player at a time; ambient audio stops on battery or dismissal.
    readonly property bool humWanted: Preferences.appearance.atmosphere === "Cinematic" && Preferences.sound.voice && Preferences.sound.volume>0 && !UPower.onBattery && Shell.locked && !Assets.stealth && Assets.soundLevel >= 2 && !!root.have["amb_lock"]
    onHumWantedChanged: { humRestart.stop(); hum.running=humWanted }
    Process {
        id: hum
        command: ["pw-play","--volume",String(0.10*Preferences.sound.volume),root.dir+"amb_lock.0.wav"]
        onExited: (code,status) => { if (code===0 && root.humWanted) humRestart.restart() }
    }
    Timer { id: humRestart; interval: 100; onTriggered: hum.running=root.humWanted }

    Connections {
        target: Notifs
        function onArrived(n) {
            if (n.urgency === NotificationUrgency.Critical) { root.play("alert", 0.45); root.play("voice_alert", 0.4); root.kbdFlash("ff2a1f") }
            else root.play("notify", 0.45)
        }
    }
    Connections {
        target: Shell
        function onSfx(name) { root.play(name, name === "hover" || name === "move" ? 0.14 : 0.36) }
        function onOpenChanged() {
            if (!root.ready) return
            root.play(Shell.open === "" ? "close" : "open", 0.35)
            if (Shell.open === "launcher") root.play("amb_terminal", 0.22)
        }
        function onFlash() { root.play("scan", 0.6) }
        function onLockRequested() { root.play("lock", 0.5); root.play("voice_lock", 0.4) }
        function onUnlocked() { root.play("unlock", 0.5) }
        function onDenied() { root.play("deny", 0.5) }
    }
    Connections {
        target: Hyprland
        function onFocusedWorkspaceChanged() { if (root.ready) root.play("workspace", 0.3) }
    }
    Connections {
        target: UPower
        function onOnBatteryChanged() {
            if (root.ready) root.play(UPower.onBattery ? "unplug" : "plug", 0.4)
            if (!UPower.onBattery) root.warned = false
        }
    }
    onBatteryChanged: {
        if (UPower.onBattery && battery >= 0 && battery <= 10 && !warned) { warned = true; play("lowpower", 0.5); kbdFlash("ffb347") }
    }
}
