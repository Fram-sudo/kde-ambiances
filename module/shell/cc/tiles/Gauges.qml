// 4 grandes jauges : CPU, GPU, RAM, VRAM. En largeur 3 : barres horizontales.
import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    readonly property var s: r.cc.stats
    function f1(x) { return x.toFixed(1).replace(".", r.cc.fr ? "," : ".") }
    readonly property string go: r.cc.fr ? "Go" : "GB"
    readonly property var items: !s ? [] : [
        { k: "CPU", v: s.cpuTemp > 0 ? Math.round(s.cpuTemp) + "°" : Math.round(s.cpu) + "%", sub: s.cpuTemp > 0 ? Math.round(s.cpu) + " %" : f1(s.cpuGHz) + " GHz", p: s.cpuTemp > 0 ? s.cpuTemp : s.cpu },
        { k: "GPU", v: s.gpuTemp > 0 ? Math.round(s.gpuTemp) + "°" : Math.round(s.gpuLoad) + "%", sub: Math.round(s.gpuLoad) + " %", p: s.gpuTemp > 0 ? s.gpuTemp : s.gpuLoad },
        { k: "RAM", v: f1(s.ramUsed / 1073741824), sub: r.go + " / " + Math.round(s.ramTotal / 1073741824), p: s.ramTotal ? s.ramUsed / s.ramTotal * 100 : 0 },
        { k: "VRAM", v: f1(s.vramUsed / 1073741824), sub: r.go + " / " + Math.round(s.vramTotal / 1073741824), p: s.vramTotal ? s.vramUsed / s.vramTotal * 100 : 0 }
    ]
    Label { visible: !r.s; anchors.centerIn: parent; cc: r.cc; muted: true; px: 12; text: r.cc.tr("Capteurs KDE indisponibles (paquet ksystemstats)", "KDE sensors unavailable (ksystemstats)") }
    Row {
        visible: r.tile.cs >= 4 && !!r.s
        anchors.fill: parent
        Repeater {
            model: r.items
            delegate: Item {
                required property var modelData
                width: r.width / 4; height: r.height
                Ring { cc: r.cc; width: Math.min(parent.width - 10, parent.height - 22); height: width; anchors.horizontalCenter: parent.horizontalCenter; value: modelData.p; big: modelData.v; small: modelData.sub }
                Label { cc: r.cc; bold: true; px: 13; text: modelData.k; anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom }
            }
        }
    }
    Column {
        visible: r.tile.cs < 4 && !!r.s
        anchors.verticalCenter: parent.verticalCenter; width: parent.width; spacing: 12
        Repeater {
            model: r.items
            delegate: Row {
                required property var modelData
                width: parent.width; spacing: 10
                Label { cc: r.cc; bold: true; px: 12; text: modelData.k; width: 40 }
                Rectangle { width: parent.width - 110; height: 8; radius: 4; color: r.cc.t.track; anchors.verticalCenter: parent.verticalCenter
                    Rectangle { height: 8; radius: 4; color: r.cc.t.acc; width: parent.width * Math.min(1, modelData.p / 100) } }
                Label { cc: r.cc; bold: true; px: 12; text: modelData.v; width: 50; horizontalAlignment: Text.AlignRight }
            }
        }
    }
}
