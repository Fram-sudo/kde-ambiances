// Fond de l'ambiance : couleur, dégradé, taches de lumière, puis le motif animé.
// Partagé par le fond d'écran et l'écran de verrouillage (copié dans chaque paquet à l'installation).
import QtQuick
import "Ambiances.js" as Amb

Item {
    id: root
    clip: true
    property string ambianceId: Amb.defaultId
    property var t: Amb.byId(ambianceId)
    property bool animated: true
    readonly property real k: Math.max(width / 1440, height / 900)

    function st(i) {
        const L = root.t.wallLinear || [];
        if (!L.length) return { pos: i / 3, color: root.t.bg };
        return i < L.length ? L[i] : { pos: 1, color: L[L.length - 1].color };
    }
    Rectangle {
        anchors.fill: parent
        color: root.t.bg
        gradient: Gradient {
            GradientStop { position: root.st(0).pos; color: root.st(0).color }
            GradientStop { position: root.st(1).pos; color: root.st(1).color }
            GradientStop { position: root.st(2).pos; color: root.st(2).color }
            GradientStop { position: root.st(3).pos; color: root.st(3).color }
        }
    }

    Repeater {
        model: root.t.wallBlobs
        delegate: SoftBlob {
            required property var modelData
            cx: modelData.x * root.width; cy: modelData.y * root.height
            rx: modelData.rx * root.k * 0.72; ry: modelData.ry * root.k * 0.72
            color: modelData.color
        }
    }

    Motif {
        anchors.fill: parent
        motif: root.t.motif
        accent: root.t.acc
        running: root.animated
        k: root.k
    }
}
