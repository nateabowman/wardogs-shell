pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Original bundled WARDOGS assets and validated appearance preferences.
Singleton {
    id: root
    readonly property string dir: Qt.resolvedUrl("../assets/").toString().replace("file://", "")
    readonly property var wallpapers: [dir + "kolchia.jpg", dir + "landscape-blue.jpg", dir + "landscape-red.jpg", dir + "landscape-green.jpg"]
    readonly property url factionLandscape: Qt.resolvedUrl("../assets/landscape-" + Faction.selected + ".jpg")
    property alias wallpaper: saved.wallpaper
    property alias soundLevel: saved.soundLevel   // 2 = all, 1 = effects only, 0 = silent
    property alias stealth: saved.stealth         // plain, silent work look (SUPER+B)
    property alias backdropMode: saved.backdropMode

    // A backdrop other than the current one.
    function shuffle() {
        var n = wallpapers.length
        if (n < 2) { wallpaper = n; return }
        var pick = wallpaper
        while (pick === wallpaper) pick = 1 + Math.floor(Math.random() * n)
        wallpaper = pick
    }
    Timer {
        interval: 30 * 60 * 1000; repeat: true
        running: root.backdropMode === "rotate" && !root.stealth
        onTriggered: root.shuffle()
    }

    function ui(name) { return "" } // Legacy decorative textures are retired.
    function wallpaperFor(name) {
        var override = Preferences.monitors[name]
        var index = override && override.wallpaper !== undefined ? override.wallpaper : backdropMode === "faction" ? 0 : wallpaper
        return index > 0 && index <= wallpapers.length ? "file://" + wallpapers[index - 1] : factionLandscape.toString()
    }
    readonly property string wallpaperSource: wallpaperFor("")

    // Compatibility aliases: asset consumers keep their existing API while the
    // preference service owns validation, XDG paths and persistence.
    QtObject {
        id: saved
        property int wallpaper: Preferences.appearance.wallpaper
        property int soundLevel: Preferences.sound.level
        property bool stealth: Preferences.appearance.stealth
        property string backdropMode: Preferences.appearance.backdropMode
        onWallpaperChanged: Preferences.set("appearance", "wallpaper", wallpaper)
        onSoundLevelChanged: Preferences.set("sound", "level", soundLevel)
        onStealthChanged: Preferences.set("appearance", "stealth", stealth)
        onBackdropModeChanged: Preferences.set("appearance", "backdropMode", backdropMode)
    }
    Connections {
        target: Preferences
        function onReadyChanged() { if (Preferences.ready && root.wallpapers.length && ["random", "rotate"].indexOf(root.backdropMode) !== -1) root.shuffle() }
        function onValuesChanged() {
            saved.wallpaper = Preferences.appearance.wallpaper
            saved.soundLevel = Preferences.sound.level
            saved.stealth = Preferences.appearance.stealth
            saved.backdropMode = Preferences.appearance.backdropMode
        }
    }
}
