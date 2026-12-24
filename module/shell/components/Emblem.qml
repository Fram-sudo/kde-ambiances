// L'emblème de l'ambiance (fleur, bol, tasse...), à sa couleur d'accent.
import QtQuick
import "../Emblems.js" as Emblems
import ".."

Image {
    property string amb: Theme.id
    property color color: Theme.t.at
    property color hole: Theme.t.bg
    property real size: 25
    width: size; height: size
    sourceSize.width: Math.ceil(size * 2); sourceSize.height: Math.ceil(size * 2)
    source: Emblems.svg(amb, color, hole)
    fillMode: Image.PreserveAspectFit
    smooth: true; mipmap: true
}
