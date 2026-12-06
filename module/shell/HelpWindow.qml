// Aide-mémoire des raccourcis (Meta+/ ou Meta+F1) : tout ce que la coque sait faire au clavier.
// Échap, un clic à côté ou le même raccourci le referme.
import QtQuick
import Quickshell
import Quickshell.Wayland
import "components"

PanelWindow {
    id: h
    required property var modelData
    screen: modelData
    property bool shown: false
    function toggle() { shown = !shown }
    visible: shown || card.opacity > 0.01
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ambiances-aide"
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    readonly property var t: Theme.t
    readonly property var groups: [
        [Config.tr("Ouvrir", "Open"), [
            ["Meta", Config.tr("Lanceur et recherche", "Launcher and search")],
            ["Meta + C", Config.tr("Centre de contrôle", "Control centre")],
            ["Meta + V", Config.tr("Presse-papiers", "Clipboard")],
            ["Meta + /  ou  Meta + F1", Config.tr("Cet aide-mémoire", "This cheat sheet")]]],
        [Config.tr("Ambiances", "Ambiances"), [
            ["Meta + Maj + A", Config.tr("Ambiance suivante", "Next ambiance")],
            ["Meta + J", Config.tr("Mode suivant (Jeu, Vidéo…)", "Next mode (Game, Video…)")],
            ["Meta + L", Config.tr("Verrouiller", "Lock")]]],
        [Config.tr("Bureaux", "Desktops"), [
            ["Meta + Ctrl + ← / →", Config.tr("Bureau précédent / suivant", "Previous / next desktop")],
            ["Meta + Ctrl + 1 … 4", Config.tr("Aller au bureau", "Go to desktop")],
            [Config.tr("Molette sur la pastille de gauche", "Scroll on the left pill"), Config.tr("Changer de bureau", "Switch desktop")]]],
        [Config.tr("Captures", "Captures"), [
            [Config.tr("Impr. écran", "Print"), "Spectacle"],
            ["Meta + Maj + S", Config.tr("Une zone", "A region")],
            ["Meta + Impr. écran", Config.tr("La fenêtre", "The window")],
            ["Maj + Impr. écran", Config.tr("Tout l'écran", "Full screen")],
            ["Meta + Maj + R", Config.tr("Vidéo", "Video")]]],
        [Config.tr("Partout", "Everywhere"), [
            [Config.tr("Échap", "Esc"), Config.tr("Fermer ce qui est ouvert", "Close what's open")],
            ["Ctrl + Z", Config.tr("Annuler (édition du centre)", "Undo (control centre editor)")]]]
    ]

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.35)
        opacity: h.shown ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Motion.normal } }
        MouseArea { anchors.fill: parent; onClicked: h.shown = false }
    }
    Item { focus: h.shown; Keys.onEscapePressed: h.shown = false }
    Rectangle {
        id: card
        visible: h.modelData === Quickshell.screens[0]
        anchors.centerIn: parent
        width: 760; height: grid.height + 90; radius: h.t.radius
        color: h.t.bg; border.width: 1; border.color: h.t.bd
        opacity: h.shown ? 1 : 0
        scale: h.shown ? 1 : 0.97
        Behavior on opacity { NumberAnimation { duration: Motion.normal } }
        Behavior on scale { NumberAnimation { duration: Motion.normal; easing.type: Easing.OutCubic } }
        MouseArea { anchors.fill: parent }   // un clic sur la carte ne la ferme pas
        Text { x: 28; y: 24; text: Config.tr("Raccourcis", "Shortcuts"); color: h.t.tx; font.family: h.t.fontDisplay; font.pixelSize: 22; font.weight: Font.DemiBold }
        Grid {
            id: grid
            x: 28; y: 68; columns: 2; columnSpacing: 36; rowSpacing: 18
            Repeater {
                model: h.groups
                delegate: Column {
                    required property var modelData
                    width: 334; spacing: 6
                    Text { text: modelData[0].toUpperCase(); color: h.t.acc; font.family: h.t.fontBody; font.pixelSize: 11; font.weight: Font.Bold; font.letterSpacing: 0.8 }
                    Repeater {
                        model: modelData[1]
                        delegate: Item {
                            required property var modelData
                            width: 334; height: 26
                            Rectangle { height: 22; width: key.implicitWidth + 16; radius: 6; color: h.t.track; anchors.verticalCenter: parent.verticalCenter
                                Text { id: key; anchors.centerIn: parent; text: modelData[0]; color: h.t.tx; font.family: h.t.fontBody; font.pixelSize: 11; font.weight: Font.DemiBold } }
                            Text { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; text: modelData[1]; color: h.t.mu; font.family: h.t.fontBody; font.pixelSize: 12 }
                        }
                    }
                }
            }
        }
    }
}
