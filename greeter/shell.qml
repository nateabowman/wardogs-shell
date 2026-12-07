//@ pragma UseQApplication
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Services.Greetd
ShellRoot {
 id:root
 FontLoader {source:"BarlowCondensed-SemiBold.ttf"}
 function revealControl(item) {var ancestor=item.parent;while(ancestor){if(ancestor instanceof Flickable){var viewport=ancestor;Qt.callLater(()=>{var p=item.mapToItem(viewport.contentItem,0,0);viewport.contentY=Math.max(0,Math.min(viewport.contentHeight-viewport.height,p.y<viewport.contentY ? p.y : Math.max(viewport.contentY,p.y+item.height-viewport.height)))});break}ancestor=ancestor.parent}}

 component CommandButton: Button {
  id:control
  onActiveFocusChanged:if(activeFocus)root.revealControl(control)
  implicitHeight:44;implicitWidth:Math.max(160,contentItem.implicitWidth+32)
  opacity:enabled ? 1 : 0.45
  background:Rectangle {color:control.down ? "#f5f6f7" : control.hovered ? "#354453" : "#202730";border.color:"#f5f6f7"}
  contentItem:Text {text:control.text;color:control.down ? "#10160f" : "#f5f6f7";font.family:"DejaVu Sans Mono";font.pixelSize:13;horizontalAlignment:Text.AlignHCenter;verticalAlignment:Text.AlignVCenter}
 }

 property bool preview:Quickshell.env("WARDOGS_PREVIEW")==="1"
 property string status:preview ? "LOGIN PREVIEW / AUTHENTICATION DISABLED" : Greetd.available ? "Enter your user name" : "greetd socket unavailable"
 property bool awaiting:false
 property bool authenticating:false
 property bool authDenied:false
 property bool echo:false
 property var sessions:[]
 property int chosen:0
 onSessionsChanged:{var wardogs=sessions.findIndex(s=>s.name==="WARDOGS");chosen=wardogs>=0 ? wardogs : sessions.length ? 0 : -1}
 Process {command:["python3",Qt.resolvedUrl("sessions.py").toString().replace("file://","")];running:true;stdout:StdioCollector {onStreamFinished:{try{root.sessions=JSON.parse(text)}catch(e){root.status="Session discovery failed"}}} }
 Connections {
 target:Greetd
 function onAuthMessage(message,error,responseRequired,echoResponse){root.status=message;root.awaiting=responseRequired;root.echo=echoResponse;}
 function onAuthFailure(message){root.authDenied=true;root.status="Authentication denied. Check your credentials and try again.";root.awaiting=false;root.authenticating=false;}
 function onError(error){if(!root.authDenied)root.status="Login service unavailable. Retry or select another session.";root.awaiting=false;root.authenticating=false;}
 function onReadyToLaunch(){root.authDenied=false;root.awaiting=false;if(root.sessions.length)Greetd.launch(root.sessions[root.chosen].command);else root.status="No installed Wayland session found"}
 }
 Variants {
 model:Quickshell.screens
 PanelWindow {
 anchors {top:true;bottom:true;left:true;right:true}
 exclusionMode:ExclusionMode.Ignore
 WlrLayershell.layer:WlrLayer.Overlay
 WlrLayershell.keyboardFocus:WlrKeyboardFocus.Exclusive
 required property var modelData
 screen:modelData
 Connections {target:Greetd;function onAuthMessage(message,error,responseRequired,echoResponse){credential.clear();if(responseRequired)credential.forceActiveFocus()} function onAuthFailure(message){credential.clear()} function onReadyToLaunch(){credential.clear()} }
 id:window
 function reveal(item) {Qt.callLater(()=>{var p=item.mapToItem(loginViewport.contentItem,0,0);loginViewport.contentY=Math.max(0,Math.min(loginViewport.contentHeight-loginViewport.height,p.y<loginViewport.contentY ? p.y : Math.max(loginViewport.contentY,p.y+item.height-loginViewport.height)))})}
 visible:true
 implicitWidth:1280;implicitHeight:800
 color:"#11151a"
 Image {anchors.fill:parent;source:Qt.resolvedUrl("battlefield.png");fillMode:Image.PreserveAspectCrop;opacity:0.3}
 Rectangle {id:housing;anchors.centerIn:parent;width:Math.min(680,parent.width-48);height:Math.min(650,parent.height-48);color:"#ed181d23"
 Rectangle {anchors.fill:parent;anchors.margins:32;color:"transparent";border.color:"#49545f"}
 Flickable {
 id:loginViewport;anchors.fill:parent;anchors.margins:32;clip:true;contentHeight:loginForm.implicitHeight
 ScrollBar.vertical:ScrollBar {}
 ColumnLayout {
 id:loginForm;width:loginViewport.width;spacing:18
 Text {text:"WARDOGS";color:"#f5f6f7";font.family:"Barlow Condensed";font.pixelSize:64;font.letterSpacing:8}
 Text {text:"PERSONNEL / SIGN IN";color:"#9ca5af";font.family:"DejaVu Sans Mono";font.pixelSize:16}
 Rectangle {Layout.fillWidth:true;height:2;color:"#f5f6f7"}
 Text {text:root.status;textFormat:Text.PlainText;color:"#f5f6f7";font.family:"DejaVu Sans Mono";wrapMode:Text.Wrap;Layout.fillWidth:true}
 TextField {
 color:"#f5f6f7";placeholderTextColor:"#aeb7c0";font.family:"DejaVu Sans Mono";padding:12
 background:Rectangle {color:"#202730";border.color:"#f5f6f7"}
id:user;onActiveFocusChanged:if(activeFocus)window.reveal(user);Layout.fillWidth:true;placeholderText:"User name";enabled:!root.authenticating;focus:true;onAccepted:if(!root.preview && text.length){root.authDenied=false;root.authenticating=true;Greetd.createSession(text)}}
 ComboBox {
 id:sessionPicker;onActiveFocusChanged:if(activeFocus)window.reveal(sessionPicker);Layout.fillWidth:true;implicitHeight:44;model:root.sessions;textRole:"name";currentIndex:root.chosen;onActivated:root.chosen=currentIndex;enabled:!root.authenticating
 contentItem:Text {text:root.chosen>=0 && root.sessions[root.chosen] ? root.sessions[root.chosen].name : "Loading installed sessions…";color:"#f5f6f7";font.family:"DejaVu Sans Mono";font.pixelSize:13;leftPadding:12;rightPadding:40;verticalAlignment:Text.AlignVCenter;elide:Text.ElideRight}
 background:Rectangle {color:"#202730";border.color:"#526170"}
 indicator:Text {text:"▾";color:"#f5f6f7";anchors.right:parent.right;anchors.rightMargin:14;anchors.verticalCenter:parent.verticalCenter;font.pixelSize:20}
 delegate:ItemDelegate {
  required property var modelData;required property int index
  width:sessionPicker.width;implicitHeight:44;highlighted:sessionPicker.highlightedIndex===index
  background:Rectangle {color:parent.highlighted ? "#354453" : "#202730"}
  contentItem:Text {text:modelData.name;color:"#f5f6f7";font.family:"DejaVu Sans Mono";font.pixelSize:13;verticalAlignment:Text.AlignVCenter;leftPadding:12}
 }
 popup:Popup {
  y:sessionPicker.height;width:sessionPicker.width;padding:1;implicitHeight:Math.min(240,contentItem.implicitHeight+2)
  background:Rectangle {color:"#202730";border.color:"#f5f6f7"}
  contentItem:ListView {clip:true;implicitHeight:contentHeight;model:sessionPicker.popup.visible ? sessionPicker.delegateModel : null;currentIndex:sessionPicker.highlightedIndex;ScrollIndicator.vertical:ScrollIndicator {}}
 }
 }
 TextField {
 color:"#f5f6f7";placeholderTextColor:"#aeb7c0";font.family:"DejaVu Sans Mono";padding:12
 background:Rectangle {color:"#202730";border.color:"#f5f6f7"}
id:credential;onActiveFocusChanged:if(activeFocus)window.reveal(credential);Layout.fillWidth:true;placeholderText:"Authentication response";echoMode:root.echo ? TextInput.Normal : TextInput.Password;enabled:root.awaiting;onAccepted:if(root.awaiting){Greetd.respond(text);clear();root.awaiting=false}}
 RowLayout {CommandButton {text:root.awaiting ? "SUBMIT" : "AUTHENTICATE";enabled:!root.preview && Greetd.available && root.sessions.length>0 && (!root.authenticating || root.awaiting);onClicked:{if(root.awaiting){Greetd.respond(credential.text);credential.clear();root.awaiting=false}else if(user.text.length){root.authDenied=false;root.authenticating=true;Greetd.createSession(user.text)}}} CommandButton {text:root.preview ? "CLOSE PREVIEW" : "CANCEL";onClicked:{credential.clear();if(root.preview)Qt.quit();else{Greetd.cancelSession();root.authDenied=false;root.authenticating=false;root.awaiting=false;root.status="Enter your user name"}}} }
 Text {text:"LOCAL AUTHENTICATION / NO REMOTE CREDENTIAL STORAGE";color:"#9ca5af";font.family:"DejaVu Sans Mono";font.pixelSize:11;wrapMode:Text.Wrap;Layout.fillWidth:true}
 }
 }
 }
 }
 }
}
