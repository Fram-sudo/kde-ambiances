// 4 grandes jauges : CPU, GPU, RAM, VRAM. En largeur 3 : barres horizontales.
import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    readonly property var s: r.cc.stats
    function f1(x) { return x.toFixed(1).replace(".", r.cc.fr ? "," : ".") }
    readonly property string gi: r.cc.fr ? "Gio" : "GiB"   // 1 Gio = 1024³ octets, comme le Moniteur système de KDE
    function pct(x) { return Math.round(Math.max(0, Math.min(100, x))) }
    // l'anneau et le grand chiffre disent toujours la même chose : l'utilisation en %. La température
    // (ou la fréquence) est en petit dessous. RAM utilisée = totale − disponible (comme « free »).
    readonly property var items: !s ? [] : [
        { k: "CPU", v: pct(s.cpu) + " %", sub: s.cpuTemp > 0 ? Math.round(s.cpuTemp) + " °C" : f1(s.cpuGHz) + " GHz", p: pct(s.cpu), says: r.cc.tr("Ce que tes applis lui demandent", "What your apps ask of it"), n: r.cc.tr("Processeur", "Processor") },
        { k: "GPU", v: pct(s.gpuLoad) + " %", sub: s.gpuTemp > 0 ? Math.round(s.gpuTemp) + " °C" : (s.gpuMHz > 0 ? Math.round(s.gpuMHz) + " MHz" : ""), p: pct(s.gpuLoad), says: r.cc.tr("Monte dans les jeux et les vidéos", "Goes up in games and videos"), n: r.cc.tr("Carte graphique", "Graphics card") },
        { k: r.cc.tr("Mémoire", "Memory"), v: s.ramTotal ? pct(s.ramUsed / s.ramTotal * 100) + " %" : "--", sub: f1(s.ramUsed / 1073741824) + " / " + f1(s.ramTotal / 1073741824), unit: r.gi, p: s.ramTotal ? s.ramUsed / s.ramTotal * 100 : 0, says: r.cc.tr("Partagée entre toutes tes applis", "Shared by all your apps"), n: r.cc.tr("Mémoire", "Memory") },
        { k: "VRAM", v: s.vramTotal ? pct(s.vramUsed / s.vramTotal * 100) + " %" : "--", sub: s.vramTotal ? f1(s.vramUsed / 1073741824) + " / " + f1(s.vramTotal / 1073741824) : r.cc.tr("indisponible", "unavailable"), unit: s.vramTotal ? r.gi : "", p: s.vramTotal ? s.vramUsed / s.vramTotal * 100 : 0, says: r.cc.tr("Pour les textures des jeux et l'écran", "For game textures and the screen"), n: r.cc.tr("Mémoire graphique", "Graphics memory") }
    ]
    Label { visible: !r.s; anchors.centerIn: parent; cc: r.cc; muted: true; px: 13.5; text: r.cc.tr("Capteurs KDE indisponibles (paquet ksystemstats)", "KDE sensors unavailable (ksystemstats)") }
    Row {
        visible: r.tile.cs >= 3 && !!r.s
        anchors.fill: parent
        Repeater {
            model: r.items.slice(0, r.width > 560 ? 4 : 3)
            delegate: Item {
                required property var modelData
                width: r.width / (r.width > 560 ? 4 : 3); height: r.height
                Hint { text: modelData.n + (r.cc.fr ? " : " : ": ") + modelData.v; sub: modelData.says }
                Ring { cc: r.cc; width: Math.min(parent.width - 10, parent.height - 22); height: width; anchors.horizontalCenter: parent.horizontalCenter; value: modelData.p; big: modelData.v; small: modelData.k }
                Label { cc: r.cc; muted: true; px: 12.5; text: modelData.sub + (modelData.unit ? " " + modelData.unit : ""); anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; anchors.bottomMargin: -3 }
            }
        }
    }
    Column {
        visible: r.tile.cs < 3 && !!r.s
        anchors.verticalCenter: parent.verticalCenter; width: parent.width; spacing: 12
        Repeater {
            model: r.items
            delegate: Row {
                required property var modelData
                width: parent.width; spacing: 10
                Label { cc: r.cc; bold: true; px: 13.5; text: modelData.k; width: 40 }
                Rectangle { width: parent.width - 110; height: 8; radius: 4; color: r.cc.t.track; anchors.verticalCenter: parent.verticalCenter
                    Rectangle { height: 8; radius: 4; color: r.cc.t.acc; width: parent.width * Math.min(1, modelData.p / 100) } }
                Label { cc: r.cc; bold: true; px: 13.5; text: modelData.v; width: 50; horizontalAlignment: Text.AlignRight; font.features: { "tnum": 1 } }
            }
        }
    }
}
