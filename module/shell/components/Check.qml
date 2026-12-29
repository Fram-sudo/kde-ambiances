import QtQuick
import ".."
Rectangle {
    id: ck
    property var cc
    property string tip: ""
    property string tipSub: ""
    property bool checked: false
    signal toggled(bool on)
    width: 18; height: 18; radius: 6
    color: checked ? cc.t.acc : "transparent"
    border.width: checked ? 0 : 2; border.color: cc.t.mu
    scale: 1
    Relief { cc: ck.cc; tone: ck.checked ? "accent" : "face"; sunk: !ck.checked }
    Icon { anchors.centerIn: parent; name: "check"; size: 13; stroke: 2.6; color: ck.cc.t.af; visible: ck.checked }
    SequentialAnimation { id: pop; NumberAnimation { target: ck; property: "scale"; to: 1.18; duration: Motion.fast } NumberAnimation { target: ck; property: "scale"; to: 1; duration: Motion.fast; easing.type: Easing.OutBack } }
    MouseArea { anchors.fill: parent; anchors.margins: -4; cursorShape: Qt.PointingHandCursor; onClicked: { ck.checked = !ck.checked; if (ck.checked) pop.start(); ck.toggled(ck.checked) } }
}
