// Le centre de contrôle, centré sous la pastille de l'heure. Une surface plein écran transparente
// capte le clic à côté (qui ferme), Échap ferme aussi. Il est construit une fois pour toutes au
// démarrage et seulement montré/caché : il s'ouvre sans délai.
import QtQuick
import Quickshell
import Quickshell.Wayland
import ".."

PanelWindow {
    id: win
    property var modelData
    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ambiances-cc"
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    // on garde la fenêtre vivante pendant l'animation de fermeture
    readonly property bool shown: ShellState.ccOpen
    visible: shown || closing.running
    // le bas de l'écran reste au dock : il peut sortir et servir pendant que le centre est ouvert
    mask: Region { item: win.shown ? catcher : null
        Region { item: dockZone; intersection: Intersection.Subtract } }
    Item { id: dockZone; anchors.bottom: parent.bottom; width: parent.width; height: 150 }

    MouseArea {
        id: catcher
        anchors.fill: parent
        onClicked: ShellState.ccOpen = false
    }

    // fond flouté et légèrement teinté derrière le centre (flou KWin via ext-background-effect)
    Rectangle {
        id: dim
        anchors.fill: parent
        color: Qt.rgba(Qt.color(Theme.t.bg).r, Qt.color(Theme.t.bg).g, Qt.color(Theme.t.bg).b, 0.35)
        opacity: box.opacity
    }
    BackgroundEffect.blurRegion: Region { item: win.visible ? dim : null }

    Backend { id: be }

    Rectangle {
        id: box
        anchors.horizontalCenter: parent.horizontalCenter
        y: 62
        width: cc.width + 16
        height: cc.height + 16
        radius: Theme.t.radius
        color: Theme.solid
        border.width: 1; border.color: Theme.t.bd
        focus: true
        Keys.onEscapePressed: ShellState.ccOpen = false
        // les clics dans le centre ne le ferment pas
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
        ControlCentre {
            id: cc
            x: 8; y: 8
            backend: be
            expanded: win.shown
            onRequestClose: ShellState.ccOpen = false
        }
        opacity: 0
        transform: Translate { id: shift; y: -8 }
    }
    Connections {
        target: ShellState
        function onCcOpenChanged() {
            if (ShellState.ccOpen) { closing.stop(); opening.restart(); box.forceActiveFocus() }
            else { opening.stop(); closing.restart() }
        }
        function onCcPageChanged() { cc.page = ShellState.ccPage; cc.settingsOpen = false; cc.edit = false }
    }
    ParallelAnimation { id: opening
        NumberAnimation { target: box; property: "opacity"; to: 1; duration: 200; easing.type: Easing.OutCubic }
        NumberAnimation { target: shift; property: "y"; to: 0; duration: 220; easing.type: Easing.OutCubic } }
    ParallelAnimation { id: closing
        NumberAnimation { target: box; property: "opacity"; to: 0; duration: 140; easing.type: Easing.InCubic }
        NumberAnimation { target: shift; property: "y"; to: -8; duration: 140; easing.type: Easing.InCubic } }
}
