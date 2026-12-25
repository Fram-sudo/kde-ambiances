// Modes : Normal, Jeu, Vidéo, Travail, Perso. Leurs effets se règlent dans Réglages > Modes.
import QtQuick
import "../../components"
import "../.."
Item {
    id: r
    property var cc; property var tile
    readonly property var modes: [["normal", "circle", "Ton bureau tel quel", "Your desktop as is"], ["jeu", "pad", "Performances au maximum, zéro distraction", "Full performance, no distractions"], ["video", "film", "Écran toujours allumé, notifications coupées", "Screen stays on, notifications off"], ["travail", "brief", "Concentration, yeux reposés", "Focus, easy on the eyes"], ["custom", "sliders", "Tes propres règles", "Your own rules"]]
    readonly property bool big: tile.ch > 2
    readonly property var cur: modes.find(m => m[0] === r.cc.mode) || modes[0]
    TileHead { id: h; visible: r.big; cc: r.cc; icon: "layers"; text: r.cc.tr("Mode", "Mode") }
    Label { visible: r.big; anchors.right: parent.right; cc: r.cc; muted: true; px: 13; text: r.cc.tr("Régler", "Tune")
        Hint { text: r.cc.tr("Régler les modes", "Tune the modes"); sub: r.cc.tr("Choisis ce que chacun change", "Choose what each one changes") }
        MouseArea { anchors.fill: parent; anchors.margins: -6; cursorShape: Qt.PointingHandCursor; onClicked: { r.cc.settingsTab = "modes"; r.cc.settingsOpen = true } } }
    Seg { id: sg; cc: r.cc; fill: true; width: parent.width; h: 66; y: r.big ? 32 : (parent.height - h) / 2; value: r.cc.mode
        options: r.modes.map(m => [m[0], r.cc.modeName(m[0]), m[1], r.cc.fr ? m[2] : m[3], "Mode " + r.cc.modeName(m[0])]); onPicked: (v) => r.cc.setMode(v) }
    Label { visible: r.big && r.height > 116; y: sg.y + sg.height + 11; width: parent.width; cc: r.cc; muted: true; px: 13; text: r.cc.fr ? r.cur[2] : r.cur[3] }
}
