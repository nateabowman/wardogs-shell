pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "FactionLogic.js" as Logic
Singleton {
 id: root
 property bool active: false
 property string pendingSelection: ""
 property string selected: Preferences.values.faction.selected
 readonly property color accent: selected === "red" ? "#ed6c78" : selected === "green" ? "#79c698" : "#6bb7ee"
 readonly property string name: selected === "red" ? "VALKYRA" : selected === "green" ? "MANTICORE" : "LONESTAR"
 property int redThreshold: 15
 property int greenThreshold: 50
 property int redAttempts: 0
 property int greenAttempts: 0
 property string feedback: ""
 property string feedbackFaction: ""
 function decorate() {
  var hex=Assets.stealth ? "6ea8dc" : selected==="red" ? "ed6c78" : selected==="green" ? "79c698" : "6bb7ee"
  var work=Assets.stealth
  var config='hl.config({general={gaps_in=4,gaps_out='+ (work ? 8 : 10)+',col={active_border="rgba('+hex+'ff)",inactive_border="rgba(353c44ff)"}},decoration={rounding='+ (work ? 6 : 0)+',active_opacity='+ (work ? 1 : 0.96)+',inactive_opacity='+ (work ? 1 : 0.93)+',dim_inactive='+ (work ? 'false' : 'true')+',shadow={range='+ (work ? 10 : 18)+',color="rgba('+ (work ? '00000066' : hex+'38')+')"}},animations={enabled='+ (work || Preferences.motion.mode!=="full" ? 'false' : 'true')+'}})'
  decoration.command=["hyprctl","eval",config]
  if(!decoration.running)decoration.running=true
 }
 Process {id:decoration;onExited:if(root.decorationPending){root.decorationPending=false;root.decorate()}}
 property bool decorationPending:false
 onSelectedChanged:{if(decoration.running)decorationPending=true;else decorate()}
 Connections {target:Assets;function onStealthChanged(){if(decoration.running)root.decorationPending=true;else root.decorate()}}
 Component.onCompleted:decorate()
 function begin() {
  redThreshold=Logic.threshold(15,45,Math.random()); greenThreshold=Logic.threshold(50,100,Math.random())
  redAttempts=0; greenAttempts=0; feedback=""; feedbackFaction=""; active=true
 }
 function join(faction) {
  if (!active || ["blue","red","green"].indexOf(faction)<0) return false
  if (faction === "red") redAttempts++
  if (faction === "green") greenAttempts++
  if (!Logic.admitted(faction,redAttempts,greenAttempts,redThreshold,greenThreshold)) {
   feedbackFaction=faction; feedback="Faction full · Attempt " + (faction === "red" ? redAttempts : greenAttempts); Shell.fx("radio-retry"); retry.restart(); return false
  }
  selected=faction; if (Preferences.ready) Preferences.set("faction","selected",faction); else pendingSelection=faction; active=false; feedback=""; Shell.fx("radio-join"); Shell.close(); return true
 }
 Connections {target:Preferences
  function onReadyChanged() {if(Preferences.ready){if(root.pendingSelection!==""){Preferences.set("faction","selected",root.pendingSelection);root.pendingSelection=""}else root.selected=Preferences.values.faction.selected}}
  function onValuesChanged() {if(Preferences.ready && root.pendingSelection==="")root.selected=Preferences.values.faction.selected}
 }
 Timer {id:retry; interval:1800; onTriggered:root.feedback=""}
}
