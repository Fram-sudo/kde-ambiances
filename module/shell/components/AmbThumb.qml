// Vignette d'une ambiance : son fond d'écran.
import QtQuick
import Quickshell
import ".."

RoundArt {
    id: a
    property var amb
    property bool on: false
    property color ring: "white"
    signal clicked()
    signal hovered(bool on)
    radius: 9
    source: "file://" + Quickshell.env("HOME") + "/.local/share/wallpapers/Ambiances/ambiance-" + amb.id + ".jpg"
    scale: ma.containsMouse ? 1.1 : 1
    z: ma.containsMouse ? 2 : 0
    Behavior on scale { NumberAnimation { duration: Motion.normal; easing.type: Easing.OutBack } }
    property var cc
    Relief { cc: a.cc; radius: a.radius; tone: "image"; pressed: ma.pressed }
    Rectangle { anchors.fill: parent; radius: a.radius; color: "transparent"; border.width: a.on ? 3 : 1; border.color: a.on ? a.ring : Qt.rgba(1, 1, 1, 0.35) }
    MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: a.clicked(); onContainsMouseChanged: a.hovered(containsMouse) }
}
