// Bouton-carte : une pastille ronde avec l'icône, un nom, un état.
import QtQuick
import ".."

Rectangle {
    id: b
    property var cc
    property string icon: "circle"
    property string text: ""
    property string sub: ""
    property bool on: false
    property bool stacked: false        // icône au-dessus du texte
    property bool strong: false         // posé sur une tuile : un ton plus marqué
    property string tip: text + (sub ? (cc && cc.fr ? " : " : ": ") + sub : "")
    property string tipSub: ""
    property var menu: null
    signal clicked()
    radius: Theme.rc; color: ma.containsMouse ? cc.t.track : strong ? cc.t.surf : cc.t.tl
    Behavior on color { ColorAnimation { duration: Motion.fast } }
    scale: ma.pressed ? 0.97 : 1
    Behavior on scale { NumberAnimation { duration: 90 } }
    Relief { cc: b.cc; pressed: ma.pressed }
    readonly property real dot: Math.min(39, height - 12)
    Rectangle { id: d; width: b.dot; height: b.dot; radius: width / 2; color: b.on ? b.cc.t.acc : b.cc.t.surf
        x: b.stacked ? (parent.width - width) / 2 : 11; y: b.stacked ? (parent.height - height - 24) / 2 : (parent.height - height) / 2
        Behavior on color { ColorAnimation { duration: Motion.normal } }
        Relief { cc: b.cc; on: b.on; tone: "accent" }
        Icon { anchors.centerIn: parent; name: b.icon; size: b.dot * 0.49; color: b.on ? b.cc.t.af : b.cc.t.tx } }
    Column { id: col
        x: b.stacked ? 4 : d.x + d.width + 11; width: parent.width - x - (b.stacked ? 4 : 8); y: b.stacked ? d.y + d.height + 6 : (parent.height - height) / 2; spacing: 1
        Label { cc: b.cc; px: 14; bold: true; text: b.text; width: parent.width; horizontalAlignment: b.stacked ? Text.AlignHCenter : Text.AlignLeft }
        Label { visible: b.sub !== "" && !b.stacked; cc: b.cc; px: 12; muted: true; text: b.sub; width: parent.width } }
    MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: (m) => { if (m.button === Qt.RightButton) { if (b.menu) b.cc.openMenu(b.menu(), b, m.x, m.y) } else b.clicked() } }
}
