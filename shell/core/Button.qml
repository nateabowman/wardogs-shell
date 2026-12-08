import QtQuick
import qs.core

FocusScope {
    id: root
    property string text: ""
    property bool checked: false
    property bool destructive: false
    property bool chrome: true
    readonly property bool hovered: hover.hovered
    signal clicked()
    activeFocusOnTab: true
    onActiveFocusChanged: if (activeFocus) {
        var ancestor=parent
        while (ancestor) {
            if (ancestor instanceof Flickable) {
                var viewport = ancestor as Flickable
                var point=mapToItem(viewport.contentItem,0,0)
                viewport.contentX=Math.max(0,Math.min(Math.max(0,viewport.contentWidth-viewport.width),point.x<viewport.contentX ? point.x : Math.max(viewport.contentX,point.x+width-viewport.width)))
                viewport.contentY=Math.max(0,Math.min(Math.max(0,viewport.contentHeight-viewport.height),point.y<viewport.contentY ? point.y : Math.max(viewport.contentY,point.y+height-viewport.height)))
                break
            }
            ancestor=ancestor.parent
        }
    }
    implicitWidth: caption.implicitWidth + 24
    implicitHeight: Theme.controlHeight
    Accessible.role: Accessible.Button
    Accessible.name: text
    Accessible.onPressAction: if (enabled) clicked()
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
            if (enabled && !event.isAutoRepeat) clicked()
            event.accepted = true
        }
    }
    Rectangle {
        visible: root.chrome
        anchors.fill: parent
        radius: Theme.stealth ? 5 : 2
        color: root.checked || hover.hovered ? Theme.interactionFill : Theme.surfaceRaised
        border.width: root.activeFocus ? 2 : 1
        border.color: root.activeFocus ? Theme.focusRing : root.destructive ? Theme.error : Theme.border
        opacity: root.enabled ? 1 : 0.45
        Behavior on color { ColorAnimation { duration: Theme.feedbackDuration } }
    }
    Text {
        visible: root.chrome
        id: caption
        anchors.centerIn: parent
        width: Math.max(0, root.width - 24)
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        text: root.text
        color: root.destructive ? Theme.error : Theme.textPrimary
        font.family: Theme.plainFont
        font.pixelSize: Theme.bodySize
        textFormat: Text.PlainText
    }
    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
    TapHandler { onTapped: { root.forceActiveFocus(); root.clicked() } }
}
