import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.core
PanelWindow {
    id: root
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "wardogs-wallpaper"
    color: Theme.base
    Image { anchors.fill: parent; source: Qt.resolvedUrl("../assets/battlefield.png"); fillMode: Image.PreserveAspectCrop; visible: !Theme.stealth }
    Rectangle { anchors.fill: parent; visible: Theme.stealth; color: Theme.base }
}
