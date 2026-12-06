// Bouton rond de la barre : une icône au trait, un survol doux, une infobulle.
import QtQuick
import "../components"
import ".."

Rectangle {
    id: bb
    property string icon: "circle"
    property string tip: ""
    property bool active: false
    property var tipper: null
    signal clicked()
    signal rightClicked()
    signal wheel(int dy)
    implicitWidth: 32; implicitHeight: 32
    radius: height / 2
    color: active ? Theme.acc : (ma.containsMouse ? Theme.t.track : "transparent")
    Behavior on color { ColorAnimation { duration: Motion.fast } }
    scale: ma.pressed ? 0.92 : 1
    Behavior on scale { NumberAnimation { duration: 90 } }
    Icon { anchors.centerIn: parent; name: bb.icon; size: 17; color: bb.active ? Theme.t.af : Theme.t.tx }
    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onEntered: if (bb.tipper) bb.tipper.show(bb, bb.tip)
        onExited: if (bb.tipper) bb.tipper.hide(bb)
        onClicked: (m) => { if (bb.tipper) bb.tipper.hide(bb); if (m.button === Qt.RightButton) bb.rightClicked(); else bb.clicked() }
        onWheel: (w) => bb.wheel(w.angleDelta.y)
    }
}
