import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.services
PanelWindow {
 screen:Shell.screenNamed(Shell.detailMonitor)
 visible:Shell.detail==="tip" && Shell.tipText!=="" && Shell.open==="" && !Shell.locked && !Faction.active
 anchors {bottom:true;right:true}
 margins {bottom:Theme.controlHeight+52;right:24}
 implicitWidth:Math.round(360*Theme.textScale)
 implicitHeight:caption.implicitHeight+28
 exclusionMode:ExclusionMode.Ignore;color:"transparent"
 WlrLayershell.layer:WlrLayer.Overlay
 WlrLayershell.keyboardFocus:WlrKeyboardFocus.None
 WlrLayershell.namespace:"wardogs-tooltip"
 Rectangle {anchors.fill:parent;color:Theme.panelSolid;border.color:Theme.border}
 Text {id:caption;anchors {left:parent.left;right:parent.right;top:parent.top;margins:14}
  text:Shell.tipText;textFormat:Text.PlainText;wrapMode:Text.Wrap;color:Theme.white;font.pixelSize:Theme.bodySize;font.family:Theme.plainFont
 }
}
