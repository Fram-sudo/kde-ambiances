// Graphiques CPU, GPU, réseau sur 60 s.
import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    readonly property var s: r.cc.stats
    readonly property string kind: r.tile.tileId
    readonly property var vals: !s ? [] : kind === "cpuGraph" ? s.cpuH : kind === "gpuGraph" ? s.gpuH : s.netH
    readonly property string now: {
        if (!s) return "--"
        if (kind === "cpuGraph") return Math.round(s.cpu) + " % · " + s.cpuGHz.toFixed(1).replace(".", r.cc.fr ? "," : ".") + " GHz"
        if (kind === "gpuGraph") return Math.round(s.gpuLoad) + " %" + (s.gpuW > 0 ? " · " + Math.round(s.gpuW) + " W" : "")
        return "↓ " + r.cc.fmtBytes(s.down, true) + "  ↑ " + r.cc.fmtBytes(s.up, true)
    }
    Item { id: head; width: parent.width; height: 18
        TileHead { cc: r.cc; icon: r.kind === "cpuGraph" ? "cpu" : r.kind === "gpuGraph" ? "gauge" : "net"; text: r.kind === "cpuGraph" ? "CPU" : r.kind === "gpuGraph" ? "GPU" : r.cc.tr("Réseau", "Network") }
        Label { anchors.right: parent.right; cc: r.cc; bold: true; px: 13.5; text: r.now } }
    Spark { cc: r.cc; y: head.height + 6; width: parent.width; height: parent.height - y; values: r.vals; max: r.kind === "netGraph" ? 0 : 100 }
}
