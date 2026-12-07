import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.services
PanelWindow {
 id:win
 screen:Shell.osdScreen
 visible:lifecycle.retained
 PanelLifecycle {id:lifecycle;requested:Shell.osdVisible && !Shell.locked && !Faction.active}
 anchors.bottom:true;margins.bottom:110
 implicitWidth:Math.round(360*Theme.textScale);implicitHeight:Math.round(80*Theme.textScale)
 exclusionMode:ExclusionMode.Ignore;color:"transparent"
 WlrLayershell.layer:WlrLayer.Overlay
 WlrLayershell.namespace:"wardogs-osd"
 Rectangle {anchors.fill:parent;color:Theme.panelSolid;border.color:Theme.border;opacity:lifecycle.progress
  Column {anchors {fill:parent;margins:16}
   spacing:12
   Row {width:parent.width
    Text {width:parent.width-70;text:Shell.osdLabel;color:Theme.white;font.family:Theme.label;font.pixelSize:Theme.bodySize}
    Text {width:70;horizontalAlignment:Text.AlignRight;text:Shell.osdMuted ? "MUTED" : Math.round(Shell.osdValue*100)+"%";color:Theme.teal;font.pixelSize:Theme.bodySize}
   }
   Rectangle {width:parent.width;height:6;color:Theme.faint
    Rectangle {height:parent.height;width:parent.width*Math.max(0,Math.min(1,Shell.osdValue));color:Shell.osdMuted ? Theme.muted : Theme.teal}
   }
  }
 }
}
