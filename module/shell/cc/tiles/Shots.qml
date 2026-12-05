// Captures avec Spectacle : zone, fenêtre, écran, vidéo.
import QtQuick
import "../../components"
import "../.."
Row {
    id: r
    property var cc; property var tile
    spacing: 8
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined
    Icon { name: "scan"; size: 19; color: r.cc.t.acc; anchors.verticalCenter: parent.verticalCenter; visible: r.tile.cs >= 4 }
    Label { visible: r.tile.cs >= 4; cc: r.cc; bold: true; px: 13; text: r.cc.tr("Captures", "Screenshots"); width: r.width - 4 * 52 - 60; anchors.verticalCenter: parent.verticalCenter }
    Repeater {
        model: [["scan", "Zone (Meta + Maj + S)", "Region (Meta + Shift + S)", "zone"], ["window", "Fenêtre (Meta + Impr)", "Window (Meta + Print)", "fenetre"], ["monitor", "Écran entier (Impr)", "Full screen (Print)", "ecran"], ["video", "Filmer l'écran (Meta + Maj + R)", "Record screen (Meta + Shift + R)", "video"]]
        delegate: IconButton {
            required property var modelData
            cc: r.cc; height: 40; width: r.tile.cs >= 4 ? 48 : (r.width - 24) / 4; anchors.verticalCenter: parent.verticalCenter
            icon: modelData[0]; tip: r.cc.fr ? modelData[1] : modelData[2]
            onClicked: ShellState.capture(modelData[3])   // le centre se range avant la capture
        }
    }
}
