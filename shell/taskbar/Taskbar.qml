import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import qs.core
import qs.services
import "../services/WindowGroups.js" as WindowGroups

PanelWindow {
    id: bar
    anchors { top: Preferences.panels.taskbarPosition === "top"; bottom: Preferences.panels.taskbarPosition === "bottom"; left: true; right: true }
    margins.top: anchors.top ? Theme.barHeight : 0
    implicitHeight: hiding ? 3 : Preferences.panels.taskbarSize
    property bool hovered: false
    readonly property bool hiding: Preferences.panels.autoHide && !hovered && !Shell.barsRaised && Shell.open !== "windowmenu"
    readonly property var monitor: Hyprland.monitors.values.find(m => screen && m.name === screen.name)
    visible: Theme.stealth && !Shell.locked && !Faction.active && (Preferences.panels.monitorPolicy !== "primary" || (screen && Quickshell.screens[0] && screen.name === Quickshell.screens[0].name))
    readonly property var groups: WindowGroups.group(Windows.list,Preferences.panels.pins,Preferences.panels.monitorPolicy === "current" && monitor ? monitor.id : null,Preferences.panels.groupApplications)
    color: Theme.panel
    WlrLayershell.namespace: "wardogs-taskbar"
    WlrLayershell.layer: Shell.barsRaised ? WlrLayer.Overlay : WlrLayer.Top
    exclusionMode: Preferences.panels.autoHide ? ExclusionMode.Ignore : ExclusionMode.Auto
    HoverHandler { onHoveredChanged: bar.hovered = hovered }
    Flickable {
        id: viewport
        anchors { fill: parent; margins: 4 }
        contentWidth: row.implicitWidth; contentHeight: height; clip: true; flickableDirection: Flickable.HorizontalFlick
    Row {
        id: row
        height: viewport.height
        spacing: 4; visible: !bar.hiding
        Button { text: "Overview"; implicitHeight: parent.height; onClicked: Shell.toggle("overview",bar.screen) }
        Repeater {
            model: bar.groups
            FocusScope {
                id: tab
                required property var modelData
                readonly property var entry: DesktopEntries.heuristicLookup(modelData.appId)
                width: Math.max(40,Math.min(190,(viewport.width-120)/Math.max(1,bar.groups.length)-4)); height: row.height
                activeFocusOnTab: true
                onActiveFocusChanged: if (activeFocus) viewport.contentX=Math.max(0,Math.min(viewport.contentWidth-viewport.width,x<viewport.contentX ? x : Math.max(viewport.contentX,x+width-viewport.width)))
                Accessible.role: Accessible.Button
                Accessible.name: modelData.windows.length === 1 && !Preferences.panels.groupApplications ? (modelData.windows[0].title || (entry ? entry.name : modelData.appId)) : (entry ? entry.name : modelData.appId) + ", " + modelData.windows.length + " windows"
                function openMenu() { Shell.windowGroup = modelData.id; Shell.windowAddress = modelData.windows.length ? modelData.windows[0].address : ""; Shell.toggle("windowmenu",bar.screen) }
                function activate() {
                    if (modelData.windows.length === 1) Windows.act("toggle",modelData.windows[0].address)
                    else if (modelData.windows.length>1) openMenu()
                    else if (entry) entry.execute()
                }
                Keys.onReturnPressed: activate()
                Keys.onSpacePressed: activate()
                Keys.onMenuPressed: openMenu()
                Rectangle { anchors.fill: parent; radius: 3; color: tab.modelData.active ? Theme.fill : hover.hovered ? Theme.surfaceRaised : "transparent"; border.color: tab.activeFocus ? Theme.focusRing : Theme.border; border.width: tab.activeFocus ? 2 : 1; opacity: tab.modelData.minimized ? 0.6 : 1 }
                AppIcon { id: icon; name: tab.entry ? tab.entry.name : tab.modelData.appId; anchors { left: parent.left; leftMargin: 6; verticalCenter: parent.verticalCenter } implicitSize: 20; source: Quickshell.iconPath(tab.entry ? tab.entry.icon : tab.modelData.appId,"application-x-executable") }
                Text { anchors { left: icon.right; leftMargin: 6; right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter } visible: tab.width>80; text: !Preferences.panels.groupApplications && tab.modelData.windows.length ? (tab.modelData.windows[0].title || (tab.entry ? tab.entry.name : tab.modelData.appId)) : (tab.entry ? tab.entry.name : tab.modelData.appId) + (tab.modelData.windows.length>1 ? " ("+tab.modelData.windows.length+")" : ""); elide: Text.ElideRight; color: Theme.textPrimary; font.family: Theme.plainFont; font.pixelSize: Theme.secondarySize }
                Rectangle { anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter } height: 2; width: parent.width-12; color: tab.modelData.attention ? Theme.warning : tab.modelData.active ? Theme.interaction : Theme.textSecondary; visible: tab.modelData.windows.length>0 }
                Timer { id: previewDelay; interval: 300; onTriggered: if (hover.hovered && tab.modelData.windows.length && Shell.open==="") { Shell.detail=""; Shell.previewMonitor=bar.screen ? bar.screen.name : ""; Shell.previewX=tab.mapToItem(null,0,0).x; Shell.previewAnchor=true; Shell.previewGroup=tab.modelData.id } }
                HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor; onHoveredChanged: {
                    if (hovered) { Shell.previewAnchor=true; previewDelay.restart() }
                    else { previewDelay.stop(); Shell.previewAnchor=false; Shell.deferPreviewClose() }
                } }
                TapHandler { acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton; onTapped: (point,button) => {
                    tab.forceActiveFocus()
                    if (button === Qt.MiddleButton) { if (tab.modelData.windows.length) Windows.act("close",tab.modelData.windows[0].address) }
                    else if (button === Qt.RightButton) {
                        if (Preferences.panels.groupApplications) tab.openMenu()
                        else if (tab.modelData.windows.length) Windows.act("maximize",tab.modelData.windows[0].address)
                        else tab.openMenu()
                    } else tab.activate()
                } }
            }
        }
    }
    }
}
