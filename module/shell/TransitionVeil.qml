// Transition entre deux ambiances : un cercle de la nouvelle couleur part de l'horloge et couvre
// l'écran, le nom de l'ambiance apparaît au centre ; tout s'applique dessous, puis le voile se dissout.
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
    visible: true                // toujours là (créé en dernier = toujours devant), invisible au repos

    readonly property real far: Math.hypot(width / 2, height) + 40
    Item {
        id: stage
        anchors.fill: parent
        opacity: 0
        Rectangle {   // le cercle qui s'ouvre depuis l'horloge
            id: disc
            property real r: 0
            x: v.width / 2 - r; y: 34 - r
            width: r * 2; height: r * 2; radius: r
            color: ShellState.veilColor
        }
        Column {
            id: label
            anchors.centerIn: parent
            spacing: 14
            opacity: 0
            scale: 0.94
            Rectangle { anchors.horizontalCenter: parent.horizontalCenter; width: 14; height: 14; radius: 7; color: ShellState.veilAcc }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: ShellState.veilName
                color: ShellState.veilText
                font.family: ShellState.veilFont; font.pixelSize: 46; font.weight: Font.DemiBold
            }
        }
    }
    Connections {
        target: ShellState
        function onVeilChanged() {
            if (ShellState.veil > 0) { leave.stop(); enter.restart() }
            else { enter.stop(); leave.restart() }
        }
    }
    SequentialAnimation {
        id: enter
        ScriptAction { script: { disc.r = 0; label.opacity = 0; label.scale = 0.94; stage.opacity = 1 } }
        NumberAnimation { target: disc; property: "r"; to: v.far; duration: 320; easing.type: Easing.InOutCubic }
        ParallelAnimation {
            NumberAnimation { target: label; property: "opacity"; to: 1; duration: 180 }
            NumberAnimation { target: label; property: "scale"; to: 1; duration: 220; easing.type: Easing.OutCubic }
        }
    }
    SequentialAnimation {
        id: leave
        ParallelAnimation {
            NumberAnimation { target: stage; property: "opacity"; to: 0; duration: 380; easing.type: Easing.InOutQuad }
            NumberAnimation { target: label; property: "scale"; to: 1.06; duration: 380; easing.type: Easing.OutCubic }
        }
    }
}
