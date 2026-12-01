// Courbe des 60 dernières secondes.
import QtQuick
import QtQuick.Shapes
Item {
    id: sp
    property var cc
    property var values: []
    property real max: 100
    Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: sp.cc.t.track }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: sp.cc.t.acc; strokeWidth: 2; fillColor: "transparent"; joinStyle: ShapePath.RoundJoin
            PathPolyline {
                path: {
                    const v = sp.values, n = Math.max(2, v.length), pts = [];
                    const m = sp.max > 0 ? sp.max : Math.max(1, ...v);
                    for (let i = 0; i < v.length; i++) pts.push(Qt.point((60 - v.length + i) / 59 * sp.width, sp.height - 2 - Math.min(1, v[i] / m) * (sp.height - 4)));
                    return pts.length > 1 ? pts : [Qt.point(0, sp.height - 2), Qt.point(sp.width, sp.height - 2)];
                }
            }
        }
    }
}
