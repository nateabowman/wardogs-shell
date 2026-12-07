import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../bar"
import qs.core
import qs.services
PanelWindow {
 id:win
 SystemClock {id:clock;precision:SystemClock.Minutes}
 anchors {bottom:true;left:true;right:true}
 implicitHeight:Theme.controlHeight+40
 exclusionMode:ExclusionMode.Normal
 color:"transparent"
 visible:!Theme.stealth && !Shell.locked && !Faction.active
 WlrLayershell.layer:WlrLayer.Top
 WlrLayershell.keyboardFocus:WlrKeyboardFocus.None
 Row {
  anchors {left:parent.left;leftMargin:24;verticalCenter:parent.verticalCenter}
  spacing:10
  Emblem {width:32;height:32;anchors.verticalCenter:parent.verticalCenter}
  Column {spacing:4
   Text {text:Theme.t(Faction.name,"Desktop");color:Theme.teal;font.family:Theme.label;font.pixelSize:Theme.secondarySize}
   Row {spacing:6
    Button {text:Theme.t("LOADOUT","Applications");onClicked:Shell.toggle("launcher",win.screen)}
    Button {text:"Menu";onClicked:Shell.toggle("session",win.screen)}
    Button {text:"Window";visible:!!Windows.active && !!Windows.active.address;onClicked:{Shell.windowGroup=Windows.active.cls.toLowerCase();Shell.toggle("windowmenu",win.screen)}}
   }
  }
 }

 Row {
  anchors.centerIn:parent;spacing:6
  Repeater {model:Hyprland.workspaces.values.filter(w=>w.id>0 && Math.abs(w.id-(Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1))<=2);Button {required property var modelData;text:String(modelData.id);checked:Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id===modelData.id;onClicked:Windows.dispatch("hl.dsp.focus({workspace = "+modelData.id+"})")}}
  Button {text:"Deploy";onClicked:Shell.toggle("overview",win.screen)}
 }
 Row {
  anchors {right:parent.right;rightMargin:24;verticalCenter:parent.verticalCenter}
spacing:6
  Tray {window:win;anchors.verticalCenter:parent.verticalCenter}
  Button {text:"Dispatch";onClicked:Shell.toggle("notifications",win.screen)}
  Button {text:"Status";onClicked:Shell.toggle("control",win.screen)}
  Button {text:Qt.formatTime(clock.date,"hh:mm");onClicked:Shell.toggle("calendar",win.screen)}
 }
}
