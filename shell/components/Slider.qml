// Curseur aux couleurs de l'ambiance (piste, remplissage, poignée).
import QtQuick

Item {
    id: s
    property var cc
    property real value: 50
    property real from: 0
    property real to: 100
    signal moved(real v)
    implicitHeight: 18
    readonly property real pos: (value - from) / Math.max(1, to - from)
    Rectangle { id: track; anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 6; radius: 3; color: s.cc.t.track }
    Rectangle { anchors.verticalCenter: parent.verticalCenter; width: Math.max(6, s.pos * parent.width); height: 6; radius: 3; color: s.cc.t.acc }
    Rectangle {
        x: s.pos * (parent.width - width); anchors.verticalCenter: parent.verticalCenter
        width: 16; height: 16; radius: 8; color: s.cc.t.acc
        border.width: 3; border.color: s.cc.t.surf
        scale: ma.containsMouse || ma.pressed ? 1.2 : 1
        Behavior on scale { NumberAnimation { duration: 120 } }
    }
    MouseArea {
        id: ma
        anchors.fill: parent; anchors.margins: -6
        hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        function upd(mx) { const v = s.from + Math.max(0, Math.min(1, (mx - 6) / Math.max(1, s.width))) * (s.to - s.from); s.value = v; s.moved(v) }
        onPressed: (m) => upd(m.x)
        onPositionChanged: (m) => { if (pressed) upd(m.x) }
        onWheel: (w) => { const v = Math.max(s.from, Math.min(s.to, s.value + (w.angleDelta.y > 0 ? 5 : -5))); s.value = v; s.moved(v) }
    }
}
