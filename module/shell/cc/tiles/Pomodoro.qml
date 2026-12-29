// Pomodoro : 25 minutes. Il se voit aussi dans la pastille du milieu.
import QtQuick
import QtQuick.Shapes
import "../../components"
import "../.."
Item {
    id: r
    property var cc; property var tile
    readonly property bool pressed: pma.pressed      // toute la tuile est un bouton (relief dans Tile.qml)
    readonly property real s: Math.min(width, height)
    Shape { width: r.s; height: r.s; anchors.centerIn: parent; preferredRendererType: Shape.CurveRenderer
        ShapePath { strokeColor: r.cc.t.track; strokeWidth: 8; fillColor: "transparent"; PathAngleArc { centerX: r.s / 2; centerY: r.s / 2; radiusX: r.s / 2 - 5; radiusY: r.s / 2 - 5; startAngle: 0; sweepAngle: 360 } }
        ShapePath { strokeColor: r.cc.t.acc; strokeWidth: 8; fillColor: "transparent"; capStyle: ShapePath.RoundCap; PathAngleArc { centerX: r.s / 2; centerY: r.s / 2; radiusX: r.s / 2 - 5; radiusY: r.s / 2 - 5; startAngle: -90; sweepAngle: Pomo.on ? Math.max(1, 360 * Pomo.remain / Pomo.total) : 360 } } }
    Column { anchors.centerIn: parent; spacing: 1
        Label { anchors.horizontalCenter: parent.horizontalCenter; cc: r.cc; px: Math.min(30, r.s * 0.2); bold: true; font.features: ({ "tnum": 1 }); text: Pomo.text }
        Label { anchors.horizontalCenter: parent.horizontalCenter; cc: r.cc; px: 12; muted: true; text: Pomo.on ? r.cc.tr("Arrêter", "Stop") : "Pomodoro" } }
    Hint { text: "Pomodoro"; sub: Pomo.on ? r.cc.tr("Clique pour arrêter", "Click to stop") : r.cc.tr("Clique pour lancer 25 minutes", "Click to start 25 minutes") }
    MouseArea { id: pma; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Pomo.toggle() }
}
