import QtQuick
import QtQuick.Window
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam
import qs.core
import qs.services

// Session lock. Password is checked through PAM (the "login" service).
Scope {
    id: root
    property string state: "idle"     // idle | checking | denied
    property string secret: ""
    property string credential: ""
    property int testSeconds: 0        // > 0 while a self-unlocking trial lock is running

    function engage(trial) {
        // A production request upgrades a trial; it can never inherit a timed release.
        if (!trial) { root.testSeconds = 0; root.testUntil = 0 }
        if (lock.locked) return
        Shell.close()
        root.state = "idle"
        root.secret = ""
        root.credential = ""
        lock.locked = true
        Shell.locked = true
    }
    function release(authenticated) {
        if (!authenticated && root.testSeconds <= 0) return
        root.state = "idle"
        pam.abort()
        root.credential = ""
        lock.locked = false
        Shell.locked = lock.secure
        Shell.unlocked()
        root.secret = ""
        root.testSeconds = 0
    }
    function submit(text) {
        if (!lock.locked || root.state === "checking" || !text.length) return
        root.secret = text
        root.state = "checking"
        root.credential = ""
        if (!pam.start()) { root.secret = ""; root.state = "denied" }
    }

    Connections {
        target: Shell
        function onLockRequested() { root.engage(false) }
        function onLockTestRequested() { if (lock.locked) return; root.testUntil = Date.now() + 30000; root.testSeconds = 30; root.engage(true) }
        function onDenyPreviewRequested() { if (root.testSeconds > 0 && lock.locked) { root.state = "idle"; root.state = "denied"; Shell.denied() } }
    }

    // Trial-lock countdown. Driven by the wall clock: a QML Timer does not tick while the
    // session is locked, which left a trial lock stuck at 30 seconds.
    property double testUntil: 0
    SystemClock {
        precision: SystemClock.Seconds
        enabled: root.testSeconds > 0
        onDateChanged: {
            if (root.testSeconds <= 0 || !lock.locked) return
            var left = Math.ceil((root.testUntil - Date.now()) / 1000)
            if (left <= 0) root.release(false); else root.testSeconds = left
        }
    }

    PamContext {
        id: pam
        config: "login"
        onPamMessage: if (responseRequired) respond(root.secret)
        onCompleted: result => {
            if (!lock.locked || root.state !== "checking") return
            root.secret = ""
            if (result === PamResult.Success) root.release(true)
            else { root.state = "denied"; Shell.denied() }
        }
        onError: { root.secret = ""; if (lock.locked && root.state === "checking") root.state = "denied" }
    }

    WlSessionLock {
        id: lock
        onSecureChanged: { Shell.lockSecure = secure; Shell.locked = locked || secure }
        Component.onCompleted: { Shell.lockSecure = secure; Shell.locked = locked || secure }
        onLockedChanged: Shell.locked = locked || secure
        WlSessionLockSurface {
            id: surface
            color: Theme.base
            function refocus() {
                if (surface.visible && field.enabled) field.forceActiveFocus()
            }
            onVisibleChanged: Qt.callLater(surface.refocus)
            onScreenChanged: Qt.callLater(surface.refocus)
            Connections {
                target: field.Window.window
                function onActiveChanged() {
                    if (field.Window.window && field.Window.window.active) Qt.callLater(surface.refocus)
                }
            }

            SystemClock { id: clock; precision: SystemClock.Seconds }

            Image {
                anchors.fill: parent
                source: Assets.wallpaperSource
                fillMode: Image.PreserveAspectCrop
                visible: Assets.wallpaperSource !== "" && status === Image.Ready && !Theme.stealth
            }
            Rectangle { anchors.fill: parent; color: Theme.stealth ? "#1f242b" : Qt.rgba(0.02, 0.03, 0.045, 0.62) }
            Rectangle {
                visible:!Theme.stealth && surface.width >= 1100;anchors {right:parent.right;rightMargin:parent.width*0.08;verticalCenter:parent.verticalCenter}
                width:parent.width*0.30;height:220;color:Theme.panelSolid;border.color:Theme.border
                Column {anchors.centerIn:parent;spacing:16
                    Emblem {width:80;height:80;anchors.horizontalCenter:parent.horizontalCenter}
                    Text {text:Faction.name;color:Theme.teal;font.family:Theme.label;font.pixelSize:32}
                    Text {text:"PERSONNEL / SESSION SECURED";color:Theme.muted;font.pixelSize:12}
                }
            }
            MouseArea {
                anchors.fill: parent
                onClicked: surface.refocus()
            }
            StaticBurst {id:burst}
            // Denial flash
            Rectangle {
                id: deny
                anchors.fill: parent
                color: Theme.red
                opacity: 0
                NumberAnimation { id: denyAnim; target: deny; property: "opacity"; from: 0.35; to: 0; duration: Theme.feedbackDuration }
            }
            Connections {
                target: root
                function onStateChanged() {
                    if (root.state === "denied") { denyAnim.restart(); field.text = ""; shake.restart() }
                }
            }

            Column {
                id: credentials
                width: Math.min(520, surface.width * 0.82)
                scale: Math.min(1, (surface.height - 32) / implicitHeight, width / 520)
                transformOrigin: Item.Left
                anchors { left: parent.left; leftMargin: parent.width * 0.09; verticalCenter: parent.verticalCenter }
                spacing: 4

                Row {
                    spacing: 14
                    Emblem { implicitWidth: 46; implicitHeight: 46; anchors.verticalCenter: parent.verticalCenter }
                    Column {
                        spacing: -4
                        Text {
                            text: Theme.t("SESSION LOCKED", "Locked")
                            color: Theme.white
                            font.family: Theme.label; font.pixelSize: 34; font.weight: Theme.stealth ? Font.Medium : Font.Bold; font.letterSpacing: Theme.stealth ? 0 : 6
                        }
                        Label { text: Theme.t("PERSONNEL / ENTER PASSWORD", "Enter your password to unlock"); color: Theme.teal; font.pixelSize: 13 }
                    }
                }
                Text {
                    visible: Theme.glyphs !== ""
                    topPadding: 8
                    text: "local session authentication"
                    color: Theme.tealDim
                    font.family: Theme.glyphs; font.pixelSize: 16
                }
                Item { width: 1; height: 26 }
                Text {
                    text: Qt.formatDateTime(clock.date, "HH:mm:ss")
                    color: Theme.white
                    font.family: Theme.mono; font.pixelSize: 84
                }
                Text {
                    text: Qt.formatDateTime(clock.date, "dddd dd MMMM yyyy").toUpperCase()
                    color: Theme.muted
                    font.family: Theme.mono; font.pixelSize: 15
                }
                Item { width: 1; height: 30 }

                Item {
                    id: box
                    width: Math.min(420, credentials.width); height: 46
                    SequentialAnimation {
                        id: shake
                        NumberAnimation { target: box; property: "x"; to: 10; duration: Theme.fullMotion ? 40 : 0 }
                        NumberAnimation { target: box; property: "x"; to: -8; duration: Theme.fullMotion ? 60 : 0 }
                        NumberAnimation { target: box; property: "x"; to: 5; duration: Theme.fullMotion ? 50 : 0 }
                        NumberAnimation { target: box; property: "x"; to: 0; duration: Theme.fullMotion ? 40 : 0 }
                    }
                    Chamfer {
                        anchors.fill: parent
                        cut: 8; tr: false; bl: false
                        fillColor: Theme.panelSolid
                        strokeColor: root.state === "denied" ? Theme.red : Theme.teal
                    }
                    Label { id: cap; text: Theme.t("CREDENTIAL", "Password"); color: Theme.teal; anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter } }
                    TextInput {
                        id: field
                        anchors { left: cap.right; leftMargin: 14; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                        height: parent.height
                        verticalAlignment: TextInput.AlignVCenter
                        color: Theme.white
                        font.family: Theme.mono
                        font.pixelSize: 20
                        clip: true
                        selectByMouse: true
                        inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
                        activeFocusOnTab: true
                        text: root.credential
                        Connections {
                            target: root
                            function onCredentialChanged() { field.text = root.credential }
                        }
                        focus: true
                        echoMode: TextInput.Password
                        enabled: root.state !== "checking"
                        onEnabledChanged: if (enabled) Qt.callLater(surface.refocus)
                        onTextChanged: {
                            root.credential = text
                            if (text.length && root.state === "denied") root.state = "idle"
                        }
                        onAccepted: { var t = text; text = ""; root.submit(t) }
                        Keys.onEscapePressed: text = ""
                        Keys.onTabPressed: forceActiveFocus()
                        Keys.onBacktabPressed: forceActiveFocus()
                        Component.onCompleted: Qt.callLater(surface.refocus)
                    }
                }
                Item { width: 1; height: 4 }
                DecodeText {
                    target: root.state === "checking" ? Theme.t("VERIFYING IDENTITY...", "Checking...")
                        : root.state === "denied" ? Theme.t("IDENTITY REJECTED  //  NONCOMPLIANCE LOGGED", "Wrong password")
                        : Theme.t("AWAITING CREDENTIAL  //  ENTER TO SUBMIT", "Press Enter to unlock")
                    color: root.state === "denied" ? Theme.red : Theme.muted
                    font.pixelSize: 12
                }
                Label {
                    visible: root.testSeconds > 0
                    topPadding: 10
                    text: Theme.t("TRIAL LOCK  //  RELEASES AUTOMATICALLY IN " + root.testSeconds + "S", "Trial lock, unlocks by itself in " + root.testSeconds + "s")
                    color: Theme.amber
                }
            }
        }
    }
}
