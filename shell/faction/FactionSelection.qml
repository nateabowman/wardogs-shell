import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.services

PanelWindow {
    id: win
    visible: Faction.active && !Shell.locked
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: Theme.stealth ? Theme.base : "#141414"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "wardogs-faction"
    WlrLayershell.keyboardFocus: screen === Shell.focusedScreen() ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    readonly property real factor: Math.min((width - 24) / 382, (height - 72) / 204,
                                             Math.max(1, Math.min(1.65, height / 720)) * Theme.textScale)
    property int inspected: -1
    function navigate(index) { tiles.itemAt((index + tiles.count) % tiles.count).forceActiveFocus(Qt.TabFocusReason) }
    onVisibleChanged: if (visible) { inspected = -1; dialog.forceActiveFocus() }

    Image {
        anchors.fill: parent
        visible: !Theme.stealth
        source: "../assets/field-camo.png"
        fillMode: Image.Tile
    }
    Rectangle {
        id: dialog
        anchors.centerIn: parent
        width: Math.round(382 * win.factor); height: Math.round(204 * win.factor)
        color: Theme.stealth ? Theme.surface : "#1d1d1d"
        border.color: "#777777"
        focus: true
        Keys.onRightPressed: win.navigate(0)
        Keys.onLeftPressed: win.navigate(2)
        Keys.onTabPressed: win.navigate(0)
        Keys.onBacktabPressed: win.navigate(2)
        Text {
            anchors { left: parent.left; leftMargin: 10 * win.factor; top: parent.top; topMargin: 6 * win.factor }
            text: Theme.t("// SELECT FACTION", "Choose faction")
            color: "#eeeeee"; font.family: Theme.plainFont; font.pixelSize: Math.round(14 * win.factor)
            font.weight: Font.DemiBold; font.letterSpacing: win.factor
        }
        Rectangle { y: Math.round(34 * win.factor); width: parent.width - 2; x: 1; height: 1; color: "#393939" }
        Row {
            anchors { fill: parent; leftMargin: 10 * win.factor; rightMargin: 10 * win.factor; topMargin: 44 * win.factor; bottomMargin: 10 * win.factor }
            spacing: 10 * win.factor
            Repeater {
                id: tiles
                model: [{ key: "blue", name: "Lonestar", roster: "28", ink: "#63b7ee" },
                        { key: "red", name: "Valkyra", roster: "30", ink: "#e8756d" },
                        { key: "green", name: "Manticore", roster: "30", ink: "#69c68c" }]
                Button {
                    id: tile
                    required property var modelData
                    required property int index
                    readonly property bool open: index === 0
                    readonly property bool retrying: Faction.feedback !== "" && Faction.feedbackFaction === modelData.key
                    readonly property bool inspecting: hovered || activeFocus
                    readonly property string availability: open ? "Open enlistment" : "At capacity · retry to join"
                    width: (parent.width - parent.spacing * 2) / 3; height: parent.height
                    text: modelData.name
                    chrome: false
                    Accessible.name: "Join " + modelData.name
                    Accessible.description: retrying ? Faction.feedback : availability
                    onClicked: Faction.join(modelData.key)
                    onInspectingChanged: {
                        if (inspecting) win.inspected = index
                        else if (win.inspected === index) win.inspected = -1
                    }
                    Keys.onLeftPressed: win.navigate(index - 1)
                    Keys.onRightPressed: win.navigate(index + 1)
                    Keys.onTabPressed: win.navigate(index + 1)
                    Keys.onBacktabPressed: win.navigate(index - 1)
                    Rectangle {
                        anchors.fill: parent
                        gradient: Gradient {
                            GradientStop { position: 0; color: Theme.stealth ? Theme.surfaceRaised : tile.inspecting || tile.retrying ? Qt.darker(tile.modelData.ink, 2.9) : tile.open ? "#203c4c" : "#080808" }
                            GradientStop { position: 1; color: Theme.stealth ? Theme.surface : "#080808" }
                        }
                        border.width: tile.activeFocus ? 2 : 1
                        border.color: tile.activeFocus ? "#ffffff" : tile.inspecting || tile.retrying ? tile.modelData.ink : tile.open ? "#536774" : "#292929"
                    }
                    Image {
                        visible: !Theme.stealth
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: parent.height * 0.13; width: parent.width * 0.65; height: parent.height * 0.45
                        source: "../assets/faction-" + tile.modelData.key + ".svg"
                        fillMode: Image.PreserveAspectFit
                        opacity: tile.open || tile.inspecting || tile.retrying ? 1 : 0.34
                    }
                    Text {
                        visible: Theme.stealth; anchors.centerIn: parent; text: tile.modelData.name
                        color: Theme.textPrimary; font.pixelSize: Theme.bodySize
                    }
                    Rectangle {
                        visible: !Theme.stealth
                        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 12 * win.factor }
                        color: "#111111"; width: 25 * win.factor; height: 21 * win.factor
                        Text {
                            anchors.centerIn: parent; text: tile.modelData.roster
                            color: tile.modelData.ink; opacity: tile.open || tile.inspecting || tile.retrying ? 0.9 : 0.32
                            font.family: Theme.label; font.pixelSize: Math.round(15 * win.factor)
                        }
                    }
                }
            }
        }
    }
    Text {
        anchors { top: dialog.bottom; topMargin: 8 * win.factor; horizontalCenter: parent.horizontalCenter }
        text: Faction.feedback || (win.inspected >= 0 && tiles.itemAt(win.inspected) ?
              tiles.itemAt(win.inspected).text + " · " + tiles.itemAt(win.inspected).availability : "")
        color: "#efefef"; font.family: Theme.plainFont; font.pixelSize: Math.round(13 * win.factor)
    }
}
