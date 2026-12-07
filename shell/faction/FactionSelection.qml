import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.services
PanelWindow {
 id:win
 visible: Faction.active && !Shell.locked
 anchors {top:true;bottom:true;left:true;right:true}
 exclusionMode: ExclusionMode.Ignore
 color: Theme.base
 WlrLayershell.layer: WlrLayer.Overlay
 WlrLayershell.namespace: "wardogs-faction"
 WlrLayershell.keyboardFocus: screen === Shell.focusedScreen() ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
 Image {anchors.fill:parent;source:Qt.resolvedUrl("../assets/battlefield.png");fillMode:Image.PreserveAspectCrop;opacity:0.22;visible:!Theme.stealth}
 Column {
  anchors {fill:parent;margins:Math.max(24,win.width*0.045)}
spacing:16
  Text {text:Theme.t("SELECT FACTION","Choose faction");color:Theme.white;font.family:Theme.label;font.pixelSize:Math.round(38*Theme.textScale)}
  Text {text:"Choose your allegiance. Selection applies to every monitor.";color:Theme.muted;font.pixelSize:Theme.bodySize}
  Row {
   width:parent.width;height:parent.height-150;spacing:16
   Repeater {
    model:[{id:"blue",name:"LONESTAR",color:"#6bb7ee",role:"PRECISION / COORDINATION",status:"OPEN ENLISTMENT"},{id:"red",name:"VALKYRA",color:"#ed6c78",role:"ASSAULT / RESOLVE",status:"AT CAPACITY"},{id:"green",name:"MANTICORE",color:"#79c698",role:"RECON / ADAPTATION",status:"AT CAPACITY"}]
    Rectangle {
     required property var modelData
     width:(parent.width-32)/3;height:parent.height;color:"#d9181d23";border.color:modelData.color
     Rectangle {width:parent.width;height:4;color:modelData.color}
     Column {
      anchors {fill:parent;margins:20}
spacing:16
      Text {text:modelData.status;color:modelData.color;font.family:Theme.label;font.pixelSize:Theme.secondarySize}
      Image {width:parent.width;height:Math.max(70,win.height*0.18);source:Qt.resolvedUrl("../assets/faction-"+modelData.id+".svg");fillMode:Image.PreserveAspectFit;visible:!Theme.stealth}
      Text {text:modelData.name;color:Theme.white;font.family:Theme.label;font.pixelSize:Math.round(30*Theme.textScale)}
      Text {text:modelData.role;color:Theme.muted;font.pixelSize:Theme.secondarySize}
      Text {width:parent.width;wrapMode:Text.WordWrap;text: Faction.feedbackFaction===modelData.id && Faction.feedback!=="" ? Faction.feedback : modelData.id==="blue" ? "Available — join immediately" : "Keep trying. Admission is guaranteed.";color:modelData.color;font.pixelSize:Theme.bodySize}
      Button {width:parent.width;text:"JOIN " + modelData.name;onClicked:Faction.join(modelData.id)}
     }
    }
   }
  }
 }
}
