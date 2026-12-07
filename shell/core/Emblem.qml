import QtQuick
import qs.core
import qs.services
Item {
 id:root
 property color color:Theme.teal
 implicitWidth:18;implicitHeight:18
 Image {anchors.fill:parent;source:Qt.resolvedUrl("../assets/faction-"+Faction.selected+".svg");fillMode:Image.PreserveAspectFit;visible:!Theme.stealth}
 Grid {anchors.fill:parent;visible:Theme.stealth;columns:2;spacing:root.width*0.14
  Repeater {model:4;Rectangle {width:root.width*0.43;height:width;color:root.color}}
 }
}
