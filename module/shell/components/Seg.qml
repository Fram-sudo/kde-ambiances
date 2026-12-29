// Choix à plusieurs cases, avec une pastille qui glisse sous le choix en cours. options : [[valeur, texte, icône?]]
import QtQuick
import ".."

Rectangle {
    id: s
    property var cc
    property var options: []
    property var value
    property real h: 34
    property bool fill: false            // cases de même largeur, sur toute la largeur
    signal picked(var v)
    readonly property int cur: options.findIndex(o => o[0] === value)
    implicitHeight: h
    implicitWidth: row.implicitWidth + 7
    radius: Math.min(cc.t.radiusTile, h / 2); color: cc.t.surf
    Relief { cc: s.cc; sunk: true }
    Rectangle {
        Relief { cc: s.cc; tone: "accent" }
        readonly property Item it: s.cur >= 0 && rep.count > s.cur ? rep.itemAt(s.cur) : null
        visible: !!it; x: it ? it.x + 3.5 : 0; y: 3.5; width: it ? it.width : 0; height: parent.height - 7
        radius: Math.max(4, s.radius - 3); color: s.cc.t.acc
        Behavior on x { NumberAnimation { duration: Motion.slow; easing.type: Easing.OutBack; easing.overshoot: 0.8 } }
        Behavior on width { NumberAnimation { duration: Motion.normal; easing.type: Easing.OutCubic } }
    }
    Row {
        id: row; x: 3.5; y: 3.5; height: parent.height - 7
        Repeater { id: rep; model: s.options
            delegate: Item {
                required property var modelData; required property int index
                readonly property bool on: s.cur === index
                property string tip: modelData[3] ? modelData[4] || modelData[1] : ""; property string tipSub: modelData[3] || ""      // [valeur, texte, icône, explication, nom entier]
                height: row.height; width: s.fill ? (s.width - 7) / s.options.length : tx.implicitWidth + 24
                Column { anchors.centerIn: parent; spacing: 4
                    Icon { visible: !!modelData[2]; name: modelData[2] || "circle"; size: 18; color: tx.color; anchors.horizontalCenter: parent.horizontalCenter }
                    Text { id: tx; text: modelData[1]; font.family: s.cc.t.fontBody; font.pixelSize: 13; font.weight: Font.Bold; anchors.horizontalCenter: parent.horizontalCenter
                        width: s.fill ? Math.min(implicitWidth, parent.parent.width - 4) : implicitWidth; elide: Text.ElideRight
                        color: on ? s.cc.t.af : ma.containsMouse ? s.cc.t.tx : s.cc.t.mu; Behavior on color { ColorAnimation { duration: Motion.fast } } } }
                MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: s.picked(modelData[0]) }
            } }
    }
}
