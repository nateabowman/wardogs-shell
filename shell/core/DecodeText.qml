import QtQuick
import qs.core

// Compatibility component: functional text is never withheld by an effect.
Text {
    property string target: ""
    property int stepMs: 22
    property int charsPerStep: 2
    text: target
    textFormat: Text.PlainText
    color: Theme.text
    font.family: Theme.mono
    font.pixelSize: Theme.secondarySize
}
