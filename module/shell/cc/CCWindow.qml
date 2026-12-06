// Le centre de contrôle, centré sous la pastille de l'heure. Une surface plein écran transparente
// capte le clic à côté (qui ferme), Échap ferme aussi. Il est construit une fois pour toutes au
// démarrage et seulement montré/caché : il s'ouvre sans délai.
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../components"
import ".."

PanelWindow {
    id: win
    property var modelData
    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    // calque « Top » : au-dessus des fenêtres mais SOUS le dock et les pastilles (calque Overlay),
    // donc le dock passe toujours devant. Au-dessus d'un plein écran (jeu, vidéo), on monte en Overlay.
    readonly property bool overFullscreen: (Bridge.windows || []).some(w => w.fullScreen && !w.minimized && (Bridge.active === w.id || (Bridge.active && Bridge.active.id === w.id)))
    WlrLayershell.layer: overFullscreen ? WlrLayer.Overlay : WlrLayer.Top
    WlrLayershell.namespace: "ambiances-cc"
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    // on garde la fenêtre vivante pendant l'animation de fermeture
    readonly property bool shown: ShellState.ccOpen
    visible: true            // créé une fois, avant le dock : le dock reste toujours devant
    property bool alive: false   // vrai de l'ouverture à la fin du fondu de fermeture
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
        visible: win.alive
    }
    BackgroundEffect.blurRegion: Region { item: win.alive ? dim : null }

    // Échap ferme le centre, où que soit le focus dans la fenêtre
    // Échap : ferme d'abord la fenêtre ouverte dans le centre (villes, réglages), puis le centre
    function closeTop() { if (cc.clocksOpen) cc.clocksOpen = false; else if (cc.settingsOpen) cc.settingsOpen = false; else if (cc.catalogOpen) cc.catalogOpen = false; else if (cc.edit) cc.edit = false; else ShellState.ccOpen = false }
    Shortcut { sequences: [StandardKey.Undo]; enabled: win.shown && cc.edit; context: Qt.WindowShortcut; onActivated: cc.undo() }
    Shortcut { sequences: ["Escape"]; enabled: win.shown; context: Qt.WindowShortcut; onActivated: win.closeTop() }
    Item { focus: win.shown; Keys.onEscapePressed: win.closeTop() }

    Backend { id: be }

    SoftShadow { target: box; lift: 2.5; dy: shift.y }
    Rectangle {
        id: box
        anchors.horizontalCenter: parent.horizontalCenter
        y: 62
        width: cc.width + 16
        height: cc.height + 16
        radius: Theme.t.radius
        color: Theme.solid
        border.width: 0
        focus: true
        Keys.onEscapePressed: win.closeTop()
        // les clics dans le centre ne le ferment pas
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
        ControlCentre {
            id: cc
            x: 8; y: 8
            backend: be
            expanded: win.alive
            onRequestClose: ShellState.ccOpen = false
        }
        opacity: 0
        transform: Translate { id: shift; y: -40 }
    }
    Connections {
        target: ShellState
        function onCcOpenChanged() {
            if (ShellState.ccOpen) { closing.stop(); win.alive = true; opening.restart(); focusLater.restart() }
            else { opening.stop(); closing.restart(); cc.dismissPopups() }
        }
        function onCcPageChanged() { cc.page = ShellState.ccPage; cc.settingsOpen = false; cc.clocksOpen = false; cc.edit = false }
    }
    // ouverture : il descend du haut ; fermeture : il remonte. Une seule animation, sans saut.
    Timer { id: focusLater; interval: 30; onTriggered: { win.contentItem.forceActiveFocus(); box.forceActiveFocus() } }
    ParallelAnimation { id: opening
        NumberAnimation { target: box; property: "opacity"; to: 1; duration: Motion.normal; easing.type: Easing.OutCubic }
        NumberAnimation { target: shift; property: "y"; from: -40; to: 0; duration: Motion.normal; easing.type: Easing.OutCubic } }
    SequentialAnimation { id: closing
        ParallelAnimation {
            NumberAnimation { target: box; property: "opacity"; to: 0; duration: Motion.normal; easing.type: Easing.InCubic }
            NumberAnimation { target: shift; property: "y"; to: -40; duration: Motion.normal; easing.type: Easing.InCubic } }
        ScriptAction { script: win.alive = false } }
}
