// Ombre douce sous une surface (style « plein + ombre » : aucune bordure, la surface se détache du fond).
import QtQuick
import QtQuick.Effects
import ".."

RectangularShadow {
    property Item target
    property real dy: 0            // décalage animé de la cible (ex. centre qui descend)
    property real lift: 1          // 1 = pastilles, menus ; 2 = centre de contrôle
    x: target ? target.x : 0
    y: target ? target.y + dy + 3 * lift : 0
    width: target ? target.width : 0
    height: target ? target.height : 0
    radius: target && target.radius !== undefined ? target.radius : 12
    blur: 10 * lift
    color: Theme.shadow
    opacity: target ? target.opacity : 0
    visible: !!target && target.visible && target.opacity > 0
}
