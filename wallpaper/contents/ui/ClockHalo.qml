// Voile radial très doux (ellipse) derrière l'heure : lisibilité sans cadre visible.
// Dégradé circulaire écrasé en hauteur, pour qu'il s'efface aussi doucement en haut qu'en bas.
import QtQuick
import QtQuick.Shapes

Item {
    id: h
    property color color: "black"
    opacity: 0.75
    Shape {
        width: h.width; height: h.width
        transform: Scale { yScale: h.height / Math.max(1, h.width) }
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: 0; strokeColor: "transparent"
            fillGradient: RadialGradient {
                centerX: h.width / 2; centerY: h.width / 2; centerRadius: h.width / 2
                focalX: h.width / 2; focalY: h.width / 2
                GradientStop { position: 0; color: h.color }
                GradientStop { position: 1; color: Qt.rgba(h.color.r, h.color.g, h.color.b, 0) }
            }
            PathAngleArc { centerX: h.width / 2; centerY: h.width / 2; radiusX: h.width / 2; radiusY: h.width / 2; startAngle: 0; sweepAngle: 360 }
        }
    }
}
