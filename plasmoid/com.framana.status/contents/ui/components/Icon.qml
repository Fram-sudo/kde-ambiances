// Icône vectorielle recolorable (traits 24×24 de la maquette).
import QtQuick
import QtQuick.Shapes
import "../Icons.js" as Icons

Item {
    id: ic
    property string name: "circle"
    property color color: "white"
    property real size: 18
    property real stroke: 2
    property bool filled: false
    width: size; height: size
    readonly property var def: Icons.icons[name] || Icons.icons["circle"]
    Shape {
        width: 24; height: 24
        scale: ic.size / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: ic.color
            strokeWidth: ic.stroke
            fillColor: ic.filled ? ic.color : "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: ic.def.s || "M0 0" }
        }
    }
}
