// Ombre profonde sous une surface en verre. Elle est découpée au bord de la surface : sinon elle se
// verrait au travers.
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import ".."

Item {
    id: sh
    property Item target
    property real dy: 0            // décalage animé de la cible (ex. centre qui descend)
    property real lift: 1          // 1 = pastilles, menus ; 2 = centre de contrôle
    readonly property real pad: 22 * lift
    x: target ? target.x - pad : 0
    y: target ? target.y + dy - pad : 0
    width: target ? target.width + 2 * pad : 0
    height: target ? target.height + 2 * pad : 0
    opacity: target ? target.opacity : 0
    visible: !!target && target.visible && target.opacity > 0
    readonly property real rad: target && target.radius !== undefined ? target.radius : 12
    layer.enabled: Config.glass
    layer.effect: MultiEffect { maskEnabled: true; maskInverted: true; maskSource: hole; maskThresholdMin: 0.5; maskSpreadAtMin: 1; autoPaddingEnabled: false }
    RectangularShadow {
        x: sh.pad; y: sh.pad + 5 * sh.lift; width: sh.width - 2 * sh.pad; height: sh.height - 2 * sh.pad
        radius: sh.rad; blur: 15 * sh.lift; color: Theme.shadow
    }
    Item { id: hole; visible: false; layer.enabled: Config.glass; width: sh.width; height: sh.height
        Rectangle { x: sh.pad; y: sh.pad; width: sh.width - 2 * sh.pad; height: sh.height - 2 * sh.pad; radius: sh.rad } }
}
