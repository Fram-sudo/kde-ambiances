// Transition entre deux ambiances : un cercle de la nouvelle couleur part de l'horloge et couvre
// l'écran, le nom de l'ambiance apparaît au centre ; tout s'applique dessous, puis le voile se dissout.
import QtQuick
import Quickshell
import Quickshell.Wayland
import "components"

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
    visible: true                // toujours là (créé en dernier = toujours devant), invisible au repos

    readonly property real far: Math.hypot(width / 2, height) + 40
    Item {
        id: stage
        anchors.fill: parent
        opacity: 0
        Rectangle {   // le cercle qui s'ouvre depuis l'horloge : dessiné une fois, agrandi par la carte graphique
            id: disc
            property real r: 0
            x: v.width / 2 - v.far; y: 34 - v.far
            width: v.far * 2; height: v.far * 2; radius: v.far
            scale: r / v.far
            color: ShellState.veilColor
            antialiasing: true
        }
        // le nom : dessiné une fois dans sa propre texture (layer), puis on ne bouge que l'opacité
        // et un petit glissement vertical. Pas de mise à l'échelle : pas de flou, pas de saccade.
        Column {
            id: label
            anchors.centerIn: parent
            spacing: 20
            visible: !ShellState.veilBusy
            opacity: 0
            layer.enabled: true
            layer.smooth: true
            transform: Translate { id: lift; y: 10 }
            Emblem { id: em; anchors.horizontalCenter: parent.horizontalCenter; size: 108; amb: ShellState.veilId || Theme.id; color: ShellState.veilAcc; hole: ShellState.veilColor }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: ShellState.veilName
                color: ShellState.veilText
                font.family: ShellState.veilFont; font.pixelSize: 46; font.weight: Font.DemiBold
            }
        }
    }
    // au revoir : la même image que l'accueil, avec les lettres qui arrivent
    Loader { anchors.fill: parent; active: ShellState.veilBusy; opacity: 0; onLoaded: byeIn.restart()
        NumberAnimation on opacity { id: byeIn; to: 1; duration: 450; running: false }
        sourceComponent: SplashStage { content: v.modelData === Quickshell.screens[0]; write: true; text: ShellState.veilName } }

    // toutes les polices des ambiances sont chargées au démarrage (hors écran) : au moment du
    // changement, le nom s'affiche sans attendre le chargement d'une police
    Repeater {
        model: Theme.list
        delegate: Text {
            required property var modelData
            x: -4000; y: -4000
            text: modelData.name
            font.family: modelData.fontDisplay; font.pixelSize: 46; font.weight: Font.DemiBold
        }
    }
    Connections {
        target: ShellState
        function onVeilChanged() {
            if (ShellState.veil > 0) { leave.stop(); enter.restart() }
            else { enter.stop(); leave.restart() }
        }
    }
    // cercle 420 ms ; le nom apparaît pendant la fin du cercle ; « ambiance set » part une fois le
    // nom lisible (Theme.qml) ; le voile se lève au plus tôt 1,5 s après le clic
    ParallelAnimation {
        id: enter
        ScriptAction { script: { disc.r = 0; label.opacity = 0; lift.y = 10; stage.opacity = 1 } }
        NumberAnimation { target: disc; property: "r"; from: 0; to: v.far; duration: 420; easing.type: Easing.InOutCubic }
        SequentialAnimation {
            PauseAnimation { duration: 240 }
            ParallelAnimation {
                NumberAnimation { target: label; property: "opacity"; to: 1; duration: 260; easing.type: Easing.OutQuad }
                NumberAnimation { target: em; property: "scale"; from: 0.4; to: 1; duration: 620; easing.type: Easing.OutBack }
                NumberAnimation { target: em; property: "rotation"; from: -90; to: 0; duration: 620; easing.type: Easing.OutCubic }
                NumberAnimation { target: lift; property: "y"; to: 0; duration: 320; easing.type: Easing.OutCubic }
            }
        }
    }
    ParallelAnimation {
        id: leave
        NumberAnimation { target: stage; property: "opacity"; to: 0; duration: 380; easing.type: Easing.InOutQuad }
        NumberAnimation { target: lift; property: "y"; to: -8; duration: 380; easing.type: Easing.InCubic }
    }
}
