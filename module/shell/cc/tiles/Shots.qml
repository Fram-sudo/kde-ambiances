// Captures : zone, fenêtre, écran entier, vidéo. Le centre se range avant de capturer.
import QtQuick
import "../../components"
import "../.."
Grid {
    id: r
    property var cc; property var tile
    anchors.fill: parent
    columns: width > 640 ? 4 : 2; spacing: 9
    Repeater {
        model: [["scan", "Une zone", "A region", "Meta+Maj+S", "zone"], ["window", "Une fenêtre", "A window", "Meta+Impr", "fenetre"], ["monitor", "Tout l'écran", "Full screen", "Maj+Impr", "ecran"], ["video", "Vidéo", "Video", "Meta+Maj+R", "video"]]
        delegate: CardButton { required property var modelData; cc: r.cc; tip: (r.cc.tr("Capturer : ", "Capture: ") + text.toLowerCase()); tipSub: r.cc.tr("Raccourci : ", "Shortcut: ") + (r.cc.fr ? modelData[3] : modelData[3].replace("Maj", "Shift").replace("Impr", "Print")).replace(/\+/g, " + "); icon: modelData[0]; text: r.cc.fr ? modelData[1] : modelData[2]; sub: r.columns === 4 ? (r.cc.fr ? modelData[3] : modelData[3].replace("Maj", "Shift").replace("Impr", "Print")) : ""
            width: (r.width - (r.columns - 1) * 9) / r.columns; height: r.columns === 4 ? r.height : (r.height - 9) / 2; onClicked: ShellState.capture(modelData[4]) }
    }
}
