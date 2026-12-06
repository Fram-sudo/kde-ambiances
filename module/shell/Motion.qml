pragma Singleton
// Rythme commun de toutes les animations de la coque : rapide (survols, couleurs), normal (ce qui
// glisse ou s'ouvre), ample (grands panneaux, voiles). « Réduire les animations » (réglages) les
// rend quasi instantanées.
import QtQuick
import Quickshell

Singleton {
    readonly property bool reduced: Config.reduceMotion
    readonly property int fast: reduced ? 1 : 150
    readonly property int normal: reduced ? 1 : 220
    readonly property int slow: reduced ? 1 : 360
}
