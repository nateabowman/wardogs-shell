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
    Image { anchors.fill: parent; source: Assets.wallpaperFor(root.screen ? root.screen.name : ""); fillMode: Image.PreserveAspectCrop; visible: !Theme.stealth }
    Column {
        visible: !Theme.stealth
        anchors { left: parent.left; bottom: parent.bottom; leftMargin: parent.width * 0.046; bottomMargin: Math.max(100, parent.height * 0.14) }
        Text { text: "K O L C H I A   /   P V - 1"; color: "#e8e8e5"; font.family: Theme.label; font.pixelSize: Theme.bodySize; style: Text.Outline; styleColor: "#5531373b" }
        Text { text: Faction.name; color: "#f4f4ef"; font.family: Theme.label; font.pixelSize: Math.round(48 * Theme.textScale); style: Text.Outline; styleColor: "#5531373b" }
    }
    Rectangle { anchors.fill: parent; visible: Theme.stealth; color: Theme.base }
}
