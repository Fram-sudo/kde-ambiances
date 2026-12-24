// Aide-mémoire des raccourcis (Meta+/ ou Meta+F1) : tout ce que la coque sait faire au clavier.
// Échap, un clic à côté ou le même raccourci le referme.
import QtQuick
import Quickshell
import Quickshell.Io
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
    // les touches affichées sont les vraies, lues dans KDE (elles se changent dans Réglages > Raccourcis)
    property var keys: ({})
    Process { id: ask; command: [ShellState.bin + "ambiance-helper", "keys"]
        stdout: StdioCollector { onStreamFinished: { try { const o = {}; JSON.parse(text).forEach(k => o[k.id] = k.keys); h.keys = o } catch (e) {} } } }
    onShownChanged: if (shown) ask.running = true
    function key(id, def) {
        const k = (h.keys["ambiances-" + id] || []).slice().sort((a, b) => a.length - b.length)
        const s = k.length ? k[0] : h.keys["ambiances-" + id] ? "" : def
        return s ? s.split("+").map(x => Config.fr ? ({ Shift: "Maj", Print: "Impr", Escape: "Échap", Del: "Suppr" })[x] || x : x).join(" + ") : Config.tr("Aucun", "None")
    }
    readonly property var groups: [
        [Config.tr("Ouvrir", "Open"), [
            [key("launcher", "Meta"), Config.tr("Recherche", "Search")],
            [key("cc", "Meta+C"), Config.tr("Centre de contrôle", "Control centre")],
            [key("clip", "Meta+V"), Config.tr("Presse-papiers", "Clipboard")],
            [key("aide", "Meta+/"), Config.tr("Cet aide-mémoire", "This cheat sheet")]]],
        [Config.tr("Captures", "Captures"), [
            [Config.tr("Impr. écran", "Print"), "Spectacle"],
            [key("capture-zone", "Meta+Shift+S"), Config.tr("Une zone", "A region")],
            [key("capture-fenetre", "Meta+Print"), Config.tr("La fenêtre", "The window")],
            [key("capture-ecran", "Shift+Print"), Config.tr("Tout l'écran", "Full screen")],
            [key("capture-video", "Meta+Shift+R"), Config.tr("Vidéo", "Video")]]],
        ["Ambiances", [
            [key("next", "Meta+Shift+A"), Config.tr("Ambiance suivante", "Next ambiance")],
            [key("mode", "Meta+J"), Config.tr("Mode suivant (Jeu, Vidéo...)", "Next mode (Game, Video...)")],
            ["Meta + L", Config.tr("Verrouiller", "Lock")],
            [key("quitter", "Ctrl+Alt+Del"), Config.tr("Quitter", "Leave")]]],
        [Config.tr("Bureaux", "Desktops"), [
            ["Meta + Ctrl + ← →", Config.tr("Bureau d'à côté", "Next desktop over")],
            ["Meta + Ctrl + 1 à 4", Config.tr("Aller au bureau", "Go to desktop")],
            [Config.tr("Molette, pastille de gauche", "Scroll, left pill"), Config.tr("Changer de bureau", "Switch desktop")]]],
        [Config.tr("Partout", "Everywhere"), [
            [Config.tr("Échap", "Esc"), Config.tr("Fermer ce qui est ouvert", "Close what's open")],
            ["Ctrl + Z", Config.tr("Annuler (tuiles du centre)", "Undo (control centre tiles)")]]]
    ]

    MouseArea { anchors.fill: parent; onClicked: h.shown = false }
    BackgroundEffect.blurRegion: Region { x: Config.glass ? card.x : 0; y: Config.glass ? card.y : 0; width: Config.glass ? card.width : 0; height: Config.glass ? card.height : 0; radius: card.radius }
    Item { focus: h.shown; Keys.onEscapePressed: h.shown = false }
    Glass {
        id: card
        visible: h.modelData === Quickshell.screens[0]
        anchors.centerIn: parent
        width: 860; height: grid.height + 108; radius: Math.min(h.t.radius + 2, 28)
        opacity: h.shown ? 1 : 0
        scale: h.shown ? 1 : 0.97
        Behavior on opacity { NumberAnimation { duration: Motion.normal } }
        Behavior on scale { NumberAnimation { duration: Motion.normal; easing.type: Easing.OutCubic } }
        MouseArea { anchors.fill: parent }   // un clic sur la carte ne la ferme pas
        Text { x: 30; y: 24; text: Config.tr("Raccourcis", "Shortcuts"); color: h.t.tx; font.family: h.t.fontDisplay; font.pixelSize: 26; font.weight: Font.DemiBold }
        Grid {
            id: grid
            x: 30; y: 80; columns: 2; columnSpacing: 40; rowSpacing: 22
            Repeater {
                model: h.groups
                delegate: Column {
                    required property var modelData
                    width: 380; spacing: 5
                    Text { text: modelData[0]; color: h.t.at; font.family: h.t.fontBody; font.pixelSize: 14; font.weight: Font.Bold; bottomPadding: 2 }
                    Repeater {
                        model: modelData[1]
                        delegate: Item {
                            required property var modelData
                            width: 380; height: 32
                            Rectangle { height: 27; width: key.implicitWidth + 20; radius: 9; color: h.t.surf; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                                Text { id: key; anchors.centerIn: parent; text: modelData[0]; color: h.t.tx; font.family: h.t.fontBody; font.pixelSize: 13; font.weight: Font.Bold } }
                            Text { anchors.verticalCenter: parent.verticalCenter; text: modelData[1]; color: h.t.tx; font.family: h.t.fontBody; font.pixelSize: 14; font.weight: Font.DemiBold }
                        }
                    }
                }
            }
        }
    }
}
