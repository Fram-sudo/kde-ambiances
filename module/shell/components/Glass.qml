// Verre de l'interface : couleur de l'ambiance un peu transparente (le flou est fait par KWin, voir
// BackgroundEffect dans chaque fenêtre), arête claire en haut, fin contour. Réglage « Transparence » :
// sans verre, la même surface devient pleine.
import QtQuick
import ".."

Rectangle {
    id: g
    property bool rim: true
    radius: Theme.t.radius
    color: Theme.glass
    /*BANC*/
    Rectangle { visible: g.rim; anchors.fill: parent; radius: g.radius; color: "transparent"; border.width: 1; border.color: Theme.edge }
    Rectangle {
        visible: g.rim; x: Math.min(g.radius, g.width / 2) * 0.8; width: Math.max(0, parent.width - 2 * x); height: 1
        gradient: Gradient { orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "transparent" }
            GradientStop { position: 0.12; color: Theme.edgeTop }
            GradientStop { position: 0.88; color: Theme.edgeTop }
            GradientStop { position: 1; color: "transparent" } }
    }
}
