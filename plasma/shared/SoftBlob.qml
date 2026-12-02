// Tache de lumière douce (dégradé radial elliptique), sans effet de flou : léger pour le GPU.
import QtQuick
import QtQuick.Shapes

Shape {
    id: b
    property color color: "white"
    property real rx: 100
    property real ry: 100
    property real cx: 0
    property real cy: 0
    property real core: 0
    x: cx - rx; y: cy - ry
    width: 2 * rx; height: 2 * ry
    preferredRendererType: Shape.CurveRenderer
    ShapePath {
        strokeWidth: -1
        fillGradient: RadialGradient {
            centerX: b.rx; centerY: b.rx; centerRadius: b.rx
            focalX: b.rx; focalY: b.rx
            GradientStop { position: 0; color: b.color }
            GradientStop { position: b.core; color: b.color }
            GradientStop { position: 1; color: "transparent" }
        }
        startX: 0; startY: 0
        PathLine { x: 2 * b.rx; y: 0 }
        PathLine { x: 2 * b.rx; y: 2 * b.rx }
        PathLine { x: 0; y: 2 * b.rx }
        PathLine { x: 0; y: 0 }
    }
    transform: Scale { xScale: 1; yScale: b.ry / Math.max(1, b.rx) }
}
