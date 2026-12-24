// Pictogramme au trait, repris de la coque.
import QtQuick
import QtQuick.Shapes
import "Icons.js" as Icons
Item {
    id: ic
    property string name: "circle"
    property color color: "white"
    property real size: 18
    width: size; height: size
    Shape { width: 24; height: 24; scale: ic.size / 24; transformOrigin: Item.TopLeft; preferredRendererType: Shape.CurveRenderer
        ShapePath { strokeColor: ic.color; strokeWidth: 2; fillColor: "transparent"; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin; PathSvg { path: (Icons.icons[ic.name] || Icons.icons.circle).s || "M0 0" } } }
}
