// Voile de transition : quand on change d'ambiance, l'écran se couvre en un éclair de la couleur
// de la nouvelle ambiance, tout s'applique dessous, puis il se lève : tout apparaît d'un coup.
import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: v
    required property var modelData
    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ambiances-veil"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region {}              // ne prend jamais la souris
    visible: true   // toujours là (créé en dernier = toujours devant), transparent et sans souris au repos
    Rectangle {
        id: veilRect
        anchors.fill: parent
        color: ShellState.veilColor
        opacity: ShellState.veil
        Behavior on opacity { NumberAnimation { duration: ShellState.veil > 0 ? 160 : 320; easing.type: Easing.InOutQuad } }
    }
}
