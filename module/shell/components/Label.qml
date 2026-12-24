import QtQuick
Text {
    property var cc
    property bool muted: false
    property bool display: false
    property real px: 12
    property bool bold: false
    color: muted ? cc.t.mu : cc.t.tx
    font.family: display ? cc.t.fontDisplay : cc.t.fontBody
    font.pixelSize: px
    font.weight: bold ? Font.Bold : Font.Normal
    elide: Text.ElideRight
    maximumLineCount: 1
}
