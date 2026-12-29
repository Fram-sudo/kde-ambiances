// Bouton à icône seule, avec une bulle (nom + raccourci), clic droit = menu.
import QtQuick
import ".."

Rectangle {
    id: b
    property var cc
    property string icon: "circle"
    property string tip: ""             // bulle du centre de contrôle
    property string tipSub: ""
    property bool active: false
    property bool danger: false
    property real size: 34
    property real iconSize: Math.round(size * 0.46)
    property var menu: null          // function () -> liste d'entrées de menu
    property color bg: active ? cc.t.acc : cc.t.btn
    property color fg: active ? cc.t.af : cc.t.tx
    property bool round: false
    signal clicked()
    implicitWidth: size; implicitHeight: size
    radius: round || Math.abs(width - height) < 6 ? height / 2 : cc.t.radiusTile * 0.8
    color: danger && ma.containsMouse ? "#ef4444" : bg
    scale: ma.pressed ? (Theme.style === "verre" ? 1.06 : 0.94) : 1
    Behavior on scale { NumberAnimation { duration: 90 } }
    Behavior on color { ColorAnimation { duration: Motion.fast } }
    Bord { on: b.bg.a > 0.005; tone: b.active ? "accent" : "face" }
    Rectangle { anchors.fill: parent; radius: parent.radius; color: b.fg; opacity: ma.containsMouse && !b.active ? 0.08 : 0 }
    Icon { anchors.centerIn: parent; name: b.icon; size: b.iconSize; color: b.danger && ma.containsMouse ? "white" : b.fg }
    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: (m) => {
            if (m.button === Qt.RightButton) { if (b.menu) b.cc.openMenu(b.menu(), b, m.x, m.y) }
            else b.clicked()
        }
    }
}
