import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.services
PanelWindow {
    id: win
    readonly property bool shown: Shell.open === "settings"
    readonly property var pages: ["Appearance","Panels","Launcher","Workspaces","Motion and accessibility","Displays","Shortcuts","Audio","Network","Bluetooth","Notifications","Power and session","Diagnostics"]
    property string originMonitor: ""
    screen: Shell.screenNamed(originMonitor)
    Connections { target: Shell; function onOpenChanged() { if (win.shown) win.originMonitor = Shell.panelMonitor } }
    visible: life.retained
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"; exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: life.interactive ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    PanelLifecycle { id: life; requested: win.shown && !Shell.locked }
    onShownChanged: { if (shown) { search.forceActiveFocus(); Power.refresh(); Displays.refresh(); Preferences.diagnose() } }
    Rectangle { anchors.fill: parent; color: "#77000000"; opacity: life.progress; enabled: life.interactive; TapHandler { onTapped: Shell.close() } }
    Rectangle {
        id: surface; anchors.centerIn: parent; width: Math.min(1080,win.width-24); height: Math.min(800,win.height-24)
        color: Theme.surface; border.color: Theme.border; opacity: life.progress; enabled: life.interactive
        focus: true; Keys.onEscapePressed: Shell.close(); TapHandler {}
        Column {
            anchors {fill:parent;margins:24}
            spacing:16
            Text {text:Theme.t("SYSTEM / CONFIGURATION","Settings");color:Theme.white;font.family:Theme.label;font.pixelSize:Math.round(30*Theme.textScale)}
            Row {width:parent.width;spacing:8
                Field {id:search;width:parent.width-close.width-8;placeholder:"Search settings pages"}
                Button {id:close;text:"Close / Esc";onClicked:Shell.close()}
            }
            Flickable {
                id:tabs;width:parent.width;height:Theme.controlHeight+12;contentWidth:navigation.width;clip:true;flickableDirection:Flickable.HorizontalFlick
                Row {
                    id:navigation;spacing:8
                    Repeater {model:win.pages.filter(page=>page.toLowerCase().indexOf(search.text.toLowerCase())>=0)
                        Button {required property string modelData;text:modelData;checked:Shell.settingsPage===modelData;onClicked:Shell.settingsPage=modelData}
                    }
                }
            }
            Flickable {
                width:parent.width;height:parent.height-search.height-tabs.height-70*Theme.textScale;clip:true;contentHeight:detail.implicitHeight
                SettingsPage {id:detail;width:parent.width;page:Shell.settingsPage}
            }
        }
    }
}
