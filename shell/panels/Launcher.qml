import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import qs.core
import qs.services

// Left-hand terminal panel. Two modes: application index and clipboard records.
PanelWindow {
    id: win
    readonly property bool emoji: Shell.open === "emoji"
    readonly property bool clip: Shell.open === "clipboard" || emoji     // list mode without icons
    readonly property bool shown: !Theme.stealth && (Shell.open === "launcher" || clip)
    property string category: "All"
    property var results: []
    readonly property var selectedItem: results[list.currentIndex] || null
    function pin(item) {
        if (!item || !item.entry) return
        var pins=Preferences.panels.pins.slice(), i=pins.indexOf(item.id)
        if (i>=0) pins.splice(i,1); else if(pins.length<6) pins.push(item.id)
        Preferences.set("panels","pins",pins)
    }

    visible: lifecycle.retained
    property string originMonitor: ""
    screen: Shell.screenNamed(originMonitor)
    Connections { target: Shell; function onOpenChanged() { if (win.shown) win.originMonitor = Shell.panelMonitor } }
    PanelLifecycle { id: lifecycle; requested: win.shown && !Shell.locked }
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "wardogs-panel"
    WlrLayershell.keyboardFocus: lifecycle.interactive ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    property var contextItem: null
    property string commandReview: ""
    property bool clearReview: false
    property bool awaitingCopy: false
    function refresh() {
        var q = input.text.trim().toLowerCase()
        if (emoji) results = Emoji.search(q).map(item => ({name:item.emoji + "   " + item.name,id:item.emoji,sub:"",group:"Emoji"}))
        else if (clip) results = Clipboard.entries.filter(item => !q || item.name.toLowerCase().indexOf(q)>=0)
        else { Search.setQuery(input.text); results = Search.results.filter(item => category==="All" || /^[>=]/.test(input.text.trim()) || category==="Applications" && !!item.entry || category==="Pinned" && Preferences.panels.pins.indexOf(item.id)>=0 || item.group===category) }
        list.currentIndex = 0
    }
    function activate(item) {
        if (!item) return
        if (emoji) { awaitingCopy = true; Clipboard.writeText(item.id) }
        else if (clip) { awaitingCopy = true; Clipboard.request("copy",item.id) }
        else if (item.command) commandReview = item.command
        else if (item.panel) Shell.toggle(item.panel,win.screen)
        else if (item.copy) { awaitingCopy = true; Clipboard.writeText(item.copy) }
        else if (item.path) { Quickshell.execDetached(["xdg-open",item.path]); Shell.close() }
        else if (item.entry) { item.entry.execute(); Search.launched(item.id); Shell.close() }
        Shell.fx("select")
    }
    onShownChanged: {
        awaitingCopy = false
        if (!shown) return
        input.text = ""; contextItem = null; commandReview = ""; clearReview = false
        if (clip && !emoji) Clipboard.refresh()
        refresh(); burst.fire(); input.forceActiveFocus()
    }
    Connections { target: Search; function onResultsChanged() { if (win.shown && !win.clip) win.results = Search.results.filter(item => category==="All" || /^[>=]/.test(input.text.trim()) || category==="Applications" && !!item.entry || category==="Pinned" && Preferences.panels.pins.indexOf(item.id)>=0 || item.group===category) } }
    Connections { target: Clipboard; function onEntriesChanged() { if (win.shown && win.clip && !win.emoji) win.refresh() } function onCopied() { if (win.shown && win.awaitingCopy) { win.awaitingCopy = false; Shell.close() } } }
    Connections { target: Emoji; function onEntriesChanged() { if (win.shown && win.emoji) win.refresh() } }

    Rectangle {anchors.fill:parent;color:Theme.panelSolid;opacity:lifecycle.progress}
    Image {
        anchors.fill: parent; visible: !Theme.stealth
        source: Assets.factionLandscape; fillMode: Image.PreserveAspectCrop
        verticalAlignment: Image.AlignTop; opacity: lifecycle.progress * 0.27
    }
    StaticBurst {id:burst}
    Item {
        id:panel
        anchors {fill:parent;margins:Math.max(24,win.width*0.035)}
        enabled:lifecycle.interactive;opacity:lifecycle.progress
        Keys.onEscapePressed:Shell.close()
        Column {
            id:head;width:parent.width;spacing:12
            Row {width:parent.width;spacing:16
                Text {width:parent.width-closeButton.width-16;text:win.emoji ? "EMOJI INVENTORY" : win.clip ? "CLIPBOARD INVENTORY" : Theme.t("EQUIPMENT / LOADOUT","Applications");color:Theme.white;font.family:Theme.label;font.pixelSize:Math.round(32*Theme.textScale)}
                Button {id:closeButton;text:"Close / Esc";onClicked:Shell.close()}
            }
            Rectangle {
                width:parent.width;height:Theme.controlHeight+8;color:Theme.surfaceRaised;border.color:Theme.border
                TextInput {
                    id:input;anchors {fill:parent;margins:12}
color:Theme.white;font.family:Theme.plainFont;font.pixelSize:Theme.bodySize;clip:true;selectionColor:Theme.teal
                    onTextChanged:win.refresh()
                    Keys.onPressed:event=>{
                        if(event.key===Qt.Key_Escape){Shell.close();event.accepted=true}
                        else if(event.key===Qt.Key_Down){list.currentIndex=Math.min(win.results.length-1,list.currentIndex+list.columns);event.accepted=true}
                        else if(event.key===Qt.Key_Up){list.currentIndex=Math.max(0,list.currentIndex-list.columns);event.accepted=true}
                        else if(event.key===Qt.Key_Return || event.key===Qt.Key_Enter){if(!event.isAutoRepeat)win.activate(win.selectedItem);event.accepted=true}
                        else if(event.key===Qt.Key_Right){list.currentIndex=Math.min(win.results.length-1,list.currentIndex+1);event.accepted=true}
                        else if(event.key===Qt.Key_Left){list.currentIndex=Math.max(0,list.currentIndex-1);event.accepted=true}
                        else if(event.key===Qt.Key_Menu || (event.key===Qt.Key_F10 && (event.modifiers & Qt.ShiftModifier))){win.contextItem=win.selectedItem;event.accepted=true}
                    }
                    Text {anchors.fill:parent;text:"Search applications, files…   = calculate   > review command";color:Theme.muted;visible:!input.text && !input.activeFocus;font.pixelSize:Theme.bodySize}
                }
            }
            Flow {width:parent.width;spacing:8;visible:!win.clip
                Repeater {model:["All","Applications","Favorites","Recent","Pinned","Files","Actions"]
                    Button {required property string modelData;text:modelData;checked:win.category===modelData;onClicked:{win.category=modelData;win.refresh()}}
                }
                Button {text:"Clipboard";onClicked:Shell.toggle("clipboard",win.screen)}
                Button {text:"Emoji";onClicked:Shell.toggle("emoji",win.screen)}
            }
        }
        GridView {
            id:list
            readonly property int columns:Math.max(1,Math.floor(width/(190*Theme.textScale)))
            anchors {left:parent.left;top:head.bottom;bottom:slots.top;right:detail.left;topMargin:24;rightMargin:24;bottomMargin:16}
            cellWidth:width/columns;cellHeight:Math.round(116*Theme.textScale)
            clip:true;model:win.results;highlightMoveDuration:0
            onCurrentIndexChanged:if(win.clip && !win.emoji && win.selectedItem)Clipboard.inspect(win.selectedItem.id)
            delegate:Rectangle {
                id:card;required property var modelData;required property int index
                width:list.cellWidth-8;height:list.cellHeight-8
                color:GridView.isCurrentItem ? Theme.fill : Theme.surfaceRaised
                border.color:GridView.isCurrentItem ? Theme.teal : Theme.border
                Column {anchors {fill:parent;margins:12}
spacing:8
                    AppIcon {name:card.modelData.name;implicitSize:30;visible:!win.clip;source:card.modelData.icon ? Quickshell.iconPath(card.modelData.icon,true) : ""}
                    Text {width:parent.width;text:card.modelData.name;color:Theme.white;font.family:Theme.label;font.pixelSize:Theme.bodySize;elide:Text.ElideRight}
                    Text {width:parent.width;text:card.modelData.group || "";color:Theme.muted;font.pixelSize:Theme.secondarySize;elide:Text.ElideRight}
                }
                HoverHandler {onHoveredChanged:if(hovered)list.currentIndex=card.index}
                TapHandler {onTapped:{list.currentIndex=card.index;win.contextItem=card.modelData}
 onDoubleTapped:win.activate(card.modelData)}
            }
        }
        Rectangle {
            id:detail
            anchors {right:parent.right;top:head.bottom;bottom:slots.top;topMargin:24;bottomMargin:16}
            width:Math.min(parent.width*0.35,460*Theme.textScale);color:Theme.surfaceRaised;border.color:Theme.border
            Flickable {anchors {fill:parent;margins:20}
clip:true;contentHeight:details.implicitHeight
                Column {id:details;width:parent.width;spacing:detail.height<400 ? 10 : 16
                    Text {text:"SELECTED EQUIPMENT";color:Theme.teal;font.family:Theme.label;font.pixelSize:Theme.secondarySize}
                    AppIcon {name:win.selectedItem ? win.selectedItem.name : "";implicitSize:detail.height<400 ? 48 : 70;visible:!win.clip;source:win.selectedItem && win.selectedItem.icon ? Quickshell.iconPath(win.selectedItem.icon,true) : ""}
                    Text {width:parent.width;text:win.selectedItem ? win.selectedItem.name : "No selection";wrapMode:Text.Wrap;color:Theme.white;font.family:Theme.label;font.pixelSize:Math.round(26*Theme.textScale)}
                    Text {width:parent.width;text:win.selectedItem ? win.selectedItem.sub || win.selectedItem.group || "" : Search.error;wrapMode:Text.Wrap;color:Theme.muted;font.pixelSize:Theme.bodySize}
                    Button {width:parent.width;text:win.clip ? "Copy selection" : "Launch / Enter";enabled:!!win.selectedItem;onClicked:win.activate(win.selectedItem)}
                    Button {width:parent.width;text:win.selectedItem && win.selectedItem.favorite ? "Remove favorite" : "Favorite";visible:!win.clip;enabled:!!win.selectedItem && !!win.selectedItem.entry;onClicked:Search.favorite(win.selectedItem.id)}
                    Button {width:parent.width;text:win.selectedItem && Preferences.panels.pins.indexOf(win.selectedItem.id)>=0 ? "Unpin slot" : "Pin to slot";visible:!win.clip;enabled:!!win.selectedItem && !!win.selectedItem.entry;onClicked:win.pin(win.selectedItem)}
                    Repeater {model:win.selectedItem && win.selectedItem.entry ? win.selectedItem.entry.actions : [];Button {required property var modelData;text:modelData.name;onClicked:{modelData.execute();Search.launched(win.selectedItem.id);Shell.close()}}}
                    Text {width:parent.width;visible:win.clip && !win.emoji;text:Clipboard.preview.text;wrapMode:Text.Wrap;maximumLineCount:6;elide:Text.ElideRight;color:Theme.text;font.pixelSize:Theme.bodySize;textFormat:Text.PlainText}
                    Image {width:parent.width;height:100;visible:win.clip && !win.emoji && !!Clipboard.preview.image;source:Clipboard.preview.image ? "file://"+Clipboard.preview.image : "";fillMode:Image.PreserveAspectFit}
                    Flow {width:parent.width;spacing:8;visible:win.clip && !win.emoji
                        Button {text:"Pin";enabled:!!win.selectedItem;onClicked:Clipboard.request("pin",win.selectedItem.id)}
                        Button {text:"Delete";enabled:!!win.selectedItem;onClicked:Clipboard.request("delete",win.selectedItem.id)}
                        Button {text:"Clear history";onClicked:win.clearReview=true}
                        Button {text:"Retry";onClicked:Clipboard.retry()}
                        Button {text:"Confirm clear";visible:win.clearReview;destructive:true;onClicked:{Clipboard.request("clear","",true);win.clearReview=false}}
                        Button {text:"Cancel";visible:win.clearReview;onClicked:win.clearReview=false}
                    }
                    StatusView {width:parent.width;visible:win.awaitingCopy;message:Clipboard.message}
                    StatusView {width:parent.width;visible:win.commandReview!=="";message:"Review command before execution";detail:win.commandReview}
                    Button {width:parent.width;visible:win.commandReview!=="";text:"Execute command";destructive:true;onClicked:{Shell.run(win.commandReview);Shell.close()}}
                    Button {visible:win.commandReview!=="";text:"Cancel command";onClicked:win.commandReview=""}
                }
            }
        }
        Column {
            id:slots;anchors {left:parent.left;right:parent.right;bottom:parent.bottom}
spacing:8
            Text {text:Theme.t("PV-1  /  PINNED LOADOUT  /  6 SLOTS","Pinned applications");color:Theme.muted;font.family:Theme.label;font.pixelSize:Theme.secondarySize}
            Row {width:parent.width;spacing:8
                Repeater {model:6
                    Button {
                        required property int index
                        readonly property string appId:Preferences.panels.pins[index] || ""
                        readonly property var entry:DesktopEntries.applications.values.find(e=>e.id===appId)
                        width:(parent.width-40)/6;text:entry ? entry.name : "EMPTY SLOT "+(index+1);enabled:!!entry
                        onClicked:{entry.execute();Search.launched(appId);Shell.close()}
                    }
                }
            }
        }
    }
}
