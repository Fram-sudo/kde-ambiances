// Bruits de fond (pluie, cheminée, forêt, vagues) : fabriqués par le thème, ils se mélangent entre eux et
// avec ta musique. Ils apparaissent dans « Volume par appli » pour les doser.
import QtQuick
import "../../components"
import "../.."
Item {
    id: r
    property var cc; property var tile
    property var st: ({})
    readonly property int cols: width > 560 ? 4 : 2
    Timer { interval: 5000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.cc.helper("sounds", o => { if (o) r.st = o }) }
    function flip(k) { const n = Object.assign({}, r.st); n[k] = !n[k]; r.st = n; r.cc.helper("sound-set " + k + (n[k] ? " on" : " off"), null) }
    TileHead { cc: r.cc; icon: "wave"; text: r.cc.tr("Bruits de fond", "Background sounds") }
    Label { visible: r.width > 420; anchors.right: parent.right; cc: r.cc; muted: true; px: 13; text: r.cc.tr("Se mélangent à ta musique", "Mix with your music") }
    Grid { id: g; y: 32; width: parent.width; height: parent.height - y; columns: r.cols; spacing: 9
        Repeater { model: [["pluie", "Pluie", "Rain"], ["feu", "Cheminée", "Fireplace"], ["foret", "Forêt", "Forest"], ["vagues", "Vagues", "Waves"]]
            delegate: CardButton { required property var modelData; cc: r.cc; strong: true; on: !!r.st[modelData[0]]; icon: on ? "pause" : "playi"; text: r.cc.fr ? modelData[1] : modelData[2]; tipSub: on ? r.cc.tr("Clique pour arrêter", "Click to stop") : r.cc.tr("Clique pour écouter", "Click to listen")
                width: (g.width - (g.columns - 1) * 9) / g.columns; height: r.cols === 4 ? g.height : (g.height - 9) / 2; onClicked: r.flip(modelData[0]) } } }
}
