import QtQuick
import "../../components"
Rectangle {
    id: r
    property var cc; property var tile
    radius: r.cc.t.radiusTile * 0.7; color: r.cc.t.surf
    Flickable {
        id: noteFlick
        anchors.fill: parent; anchors.margins: 10; clip: true
        contentHeight: ed.contentHeight
        TextEdit {
            id: ed; width: parent.width
            text: r.cc.store.notes || ""
            wrapMode: TextEdit.Wrap; color: r.cc.t.tx; font.family: r.cc.t.fontBody; font.pixelSize: 12; selectByMouse: true
            onTextChanged: saveT.restart()
            Label { cc: r.cc; muted: true; px: 12; text: r.cc.tr("Écris une note…", "Write a note…"); visible: !ed.text && !ed.activeFocus }
        }
    }
    Timer { id: saveT; interval: 800; onTriggered: { r.cc.store.notes = ed.text; r.cc.saveData() } }
    ScrollHint { target: noteFlick; color: r.color; accent: r.cc.t.acc }
}
