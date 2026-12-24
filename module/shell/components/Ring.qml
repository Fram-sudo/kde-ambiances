// Jauge circulaire 270° (comme la maquette).
import QtQuick
import QtQuick.Shapes
Item {
    id: r
    property var cc
    property real value: 0      // 0..100
    property real thickness: 8
    property string big: ""
    property string small: ""
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: r.cc.t.track; strokeWidth: r.thickness; fillColor: "transparent"; capStyle: ShapePath.RoundCap
            PathAngleArc { centerX: r.width / 2; centerY: r.height / 2; radiusX: r.width / 2 - r.thickness / 2; radiusY: radiusX; startAngle: 0; sweepAngle: 360 }
        }
        ShapePath {
            strokeColor: r.cc.t.acc; strokeWidth: r.thickness; fillColor: "transparent"; capStyle: ShapePath.RoundCap
            PathAngleArc { centerX: r.width / 2; centerY: r.height / 2; radiusX: r.width / 2 - r.thickness / 2; radiusY: radiusX; startAngle: -90; sweepAngle: Math.max(1, 360 * Math.min(100, r.value) / 100)
                Behavior on sweepAngle { NumberAnimation { duration: 500; easing.type: Easing.OutCubic } } }
        }
    }
    Column {
        anchors.centerIn: parent
        Label { cc: r.cc; bold: true; px: Math.round(r.width * 0.21); text: r.big; anchors.horizontalCenter: parent.horizontalCenter }
        Label { cc: r.cc; muted: true; px: Math.max(10, Math.round(r.width * 0.1)); text: r.small; anchors.horizontalCenter: parent.horizontalCenter }
    }
}
