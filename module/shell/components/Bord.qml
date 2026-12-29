// Bord d'un bouton, selon le style choisi dans Réglages > Pastilles et dock (Config.style) :
// verre = arêtes claires et ombre légère, trait = un trait fin, ambiance = une lueur autour de ce qui est allumé.
// Épuré et Classique n'en ont pas. À poser en premier dans le bouton ; les couleurs de fond viennent de Theme.t.
import QtQuick
import ".."

ShaderEffect {
    id: s
    property bool on: true
    property string tone: "face"     // face : bouton ; on : bouton allumé ; nav : choix en cours ; accent : bouton de couleur ; champ : zone de texte, piste ; info : cadre qui ne se clique pas
    property real radius: parent && parent.radius !== undefined ? parent.radius : 0
    readonly property string st: Theme.style
    readonly property bool verre: st === "verre"
    readonly property bool lisse: tone === "champ" || tone === "info"
    visible: on && (verre ? !lisse : st === "trait" ? tone !== "accent" : st === "ambiance" && (tone === "on" || tone === "accent")) && width > 2 * marge + 2 && height > 2 * marge + 2
    anchors.fill: parent; anchors.margins: -marge
    function v(c, a) { const q = Qt.color(c); return Qt.vector4d(q.r, q.g, q.b, a) }
    function fonce(k, a) { const q = Qt.color(Theme.t.bg); return Qt.vector4d(q.r * k, q.g * k, q.b * k, a) }
    readonly property vector4d rien: Qt.vector4d(0, 0, 0, 0)
    readonly property real cl: Theme.clarity
    HoverHandler { id: hh; parent: s.parent; enabled: s.visible && s.verre }
    // --- ce que lit le shader (tools/bord/bord.frag)
    readonly property real marge: 16
    readonly property real rayon: radius
    readonly property real epais: verre ? 1 : tone === "on" ? 2 : tone === "nav" ? 1.6 : tone === "info" ? 1 : 1.3
    readonly property real plein: verre ? 0 : 1
    readonly property real ombreY: verre ? 3.5 : 0
    readonly property real ombreF: verre ? 6 : 14
    readonly property size taille: Qt.size(width, height)
    readonly property point souris: Qt.point(hh.point.position.x - width / 2 + marge, hh.point.position.y - height / 2 + marge)
    readonly property vector4d haut: verre ? Qt.vector4d(1, 1, 1, tone === "accent" ? 0.5 : 0.52 + cl * 0.46)
        : st !== "trait" ? rien : tone === "on" || tone === "nav" ? v(Theme.acc, 1) : v(Theme.t.tx, tone === "info" ? 0.1 : 0.24)
    readonly property vector4d bas: verre ? Qt.vector4d(1, 1, 1, tone === "accent" ? 0.22 : 0.2 + cl * 0.55) : rien
    readonly property vector4d teinte: verre && tone !== "accent" ? v(Theme.acc, 0.34) : rien
    readonly property vector4d voile: verre && tone !== "accent" ? Qt.vector4d(1, 1, 1, 0.06 + cl * 0.7) : rien
    readonly property vector4d trait: verre ? fonce(0.45, 0.34) : rien
    readonly property vector4d ombre: verre ? (tone === "accent" ? v(Theme.acc, 0.45) : fonce(0.3, 0.42 - cl * 0.12)) : st === "ambiance" ? v(Theme.acc, 0.5) : rien
    property vector4d lueur: verre && hh.hovered ? Qt.vector4d(1, 1, 1, 0.12 + cl * 0.5) : rien
    fragmentShader: Qt.resolvedUrl("bord.frag.qsb")
}
