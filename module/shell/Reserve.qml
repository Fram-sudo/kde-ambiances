// Place réservée en haut et en bas de l'écran quand une pastille ou le dock reste affiché : une fenêtre
// agrandie s'arrête avant, au lieu de passer dessous. Fenêtre invisible, qui ne prend jamais la souris.
import QtQuick
import Quickshell
import Quickshell.Wayland

Scope {
    id: rs
    property var modelData
    component Strip: PanelWindow {
        property int zone: 0
        screen: rs.modelData
        color: "transparent"
        implicitHeight: 1
        exclusiveZone: zone
        visible: zone > 0
        mask: Region {}
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.namespace: "ambiances-place"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    }
    Strip { anchors { top: true; left: true; right: true } zone: Config.keepRoom && (Config.keepL || Config.keepC || Config.keepR) ? 64 : 0 }
    Strip { anchors { bottom: true; left: true; right: true } zone: Config.keepRoom && Config.keepD ? 98 : 0 }
}
