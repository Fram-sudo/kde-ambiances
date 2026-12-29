// Relief d'un bouton du centre de contrôle : il ressort un peu du panneau, et s'enfonce quand on appuie.
// À poser en premier dans le bouton. « sunk » : une rainure (curseur, interrupteur, champ de texte).
// La force se règle dans Réglages > Pastilles et dock (Config.relief), les couleurs viennent de Theme.
import QtQuick
import ".."

ShaderEffect {
    id: s
    property var cc                  // le relief ne vit que dans le centre (cc.relief)
    property bool on: true
    property string tone: "face"     // face : couleur du panneau ; accent : bouton de couleur ; image : posé sur une photo
    property bool sunk: false
    property bool pressed: false
    property real radius: parent && parent.radius !== undefined ? parent.radius : 0
    visible: on && !!cc && !!cc.relief && width > 2 * marge + 2 && height > 2 * marge + 2
    anchors.fill: parent; anchors.margins: -marge
    readonly property real k: Theme.reliefK
    // --- ce que lit le shader (tools/relief/relief.frag)
    readonly property real marge: 14
    readonly property real rayon: radius
    property real appui: sunk || pressed ? 1 : 0
    Behavior on appui { enabled: !s.sunk; NumberAnimation { duration: 90 } }
    readonly property real levre: sunk ? 0.6 : 0
    readonly property size taille: Qt.size(width, height)
    readonly property vector4d lumiere: tone === "face" ? Qt.vector4d(1, 1, 1, Theme.reliefHi) : Qt.vector4d(1, 1, 1, 0.42 * k)
    readonly property vector4d voile: Qt.vector4d(1, 1, 1, tone === "face" ? Theme.reliefVeil : tone === "accent" ? 0.24 * k : 0.14 * k)
    readonly property vector4d ombre: tone === "image" ? Qt.vector4d(0, 0, 0, 0.42 * k) : Theme.reliefLo
    fragmentShader: Qt.resolvedUrl("relief.frag.qsb")
}
