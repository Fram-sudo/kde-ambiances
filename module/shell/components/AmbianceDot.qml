// Pastille d'une ambiance (17 px) : disque coupé en diagonale, fond de l'ambiance en haut à gauche,
// son accent en bas à droite, fin liseré et petit reflet. L'ambiance active a un anneau d'accent et
// un point dessous ; au survol la pastille grossit un peu.
import QtQuick
import QtQuick.Shapes
import ".."

Item {
    id: d
    property var amb
    property bool active: false
    property color ring: "white"
    property color edge: "#33000000"
    signal clicked()
    signal hovered(bool on)
    width: 17; height: 17
    readonly property real r: 8.5

    Rectangle {   // anneau de l'ambiance active
        anchors.centerIn: parent
        width: 24; height: 24; radius: 12
        color: "transparent"
        border.width: 2; border.color: d.ring
        opacity: d.active ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Motion.fast } }
    }
    Rectangle {   // point sous l'ambiance active
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height + 7
        width: 4; height: 4; radius: 2
        color: d.ring
        opacity: d.active ? 1 : 0
    }
    Item {
        id: disc
        anchors.fill: parent
        scale: ma.containsMouse && !d.active ? 1.18 : 1
        Behavior on scale { NumberAnimation { duration: Motion.fast; easing.type: Easing.OutCubic } }
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {   // moitié haut-gauche : le fond
                strokeWidth: 0; strokeColor: "transparent"
                fillColor: d.amb ? d.amb.swatch[1] : "grey"
                startX: d.r + d.r * Math.cos(Math.PI * 0.75); startY: d.r - d.r * Math.sin(Math.PI * 0.75)
                PathAngleArc { centerX: d.r; centerY: d.r; radiusX: d.r; radiusY: d.r; startAngle: 135; sweepAngle: 180 }
            }
            ShapePath {   // moitié bas-droite : l'accent
                strokeWidth: 0; strokeColor: "transparent"
                fillColor: d.amb ? d.amb.swatch[0] : "grey"
                startX: d.r + d.r * Math.cos(-Math.PI * 0.25); startY: d.r - d.r * Math.sin(-Math.PI * 0.25)
                PathAngleArc { centerX: d.r; centerY: d.r; radiusX: d.r; radiusY: d.r; startAngle: -45; sweepAngle: 180 }
            }
            ShapePath {   // liseré
                fillColor: "transparent"; strokeColor: d.edge; strokeWidth: 1
                PathAngleArc { centerX: d.r; centerY: d.r; radiusX: d.r - 0.5; radiusY: d.r - 0.5; startAngle: 0; sweepAngle: 360 }
            }
            ShapePath {   // reflet
                fillColor: "transparent"; strokeColor: "#73ffffff"; strokeWidth: 1.4; capStyle: ShapePath.RoundCap
                PathAngleArc { centerX: d.r; centerY: d.r; radiusX: d.r - 3; radiusY: d.r - 3; startAngle: 200; sweepAngle: 55 }
            }
        }
    }
    MouseArea {
        id: ma
        anchors.fill: parent; anchors.margins: -2
        hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        onClicked: d.clicked()
        onEntered: d.hovered(true)
        onExited: d.hovered(false)
    }
}
