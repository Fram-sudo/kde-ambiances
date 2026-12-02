import QtQuick
Rectangle {
    id: sw
    property var cc
    property bool checked: false
    signal toggled(bool on)
    width: 36; height: 20; radius: 10
    color: checked ? cc.t.acc : cc.t.track
    Behavior on color { ColorAnimation { duration: 180 } }
    Rectangle {
        width: 14; height: 14; radius: 7; y: 3
        x: sw.checked ? 19 : 3
        color: sw.checked ? sw.cc.t.af : sw.cc.t.surf
        Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.OutBack } }
    }
    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { sw.checked = !sw.checked; sw.toggled(sw.checked) } }
}
