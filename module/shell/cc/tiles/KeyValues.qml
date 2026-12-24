// Températures, ventilateurs ou disques : détectés automatiquement (hwmon, df).
import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    property var info: null
    Timer { interval: 3000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.cc.helper("sensors", o => { if (o) r.info = o }) }
    readonly property string kind: r.tile.tileId
    readonly property var rows: {
        if (!info) return []
        if (kind === "temps") {
            const seen = {}; return info.temps.filter(t => { const k = t.label; if (seen[k]) return false; seen[k] = true; return t.c > 0 && t.c < 120 }).map(t => [t.label, t.c + " °C"]).slice(0, 8)
        }
        if (kind === "fans") return info.fans.map(f => [f.label, f.rpm ? f.rpm + (r.cc.fr ? " tr/min" : " rpm") : r.cc.tr("Arrêt", "Stopped")]).slice(0, 8)
        const d = [[r.cc.tr("Lecture", "Read"), r.cc.stats ? r.cc.fmtBytes(r.cc.stats.diskRead, true) : "--"], [r.cc.tr("Écriture", "Write"), r.cc.stats ? r.cc.fmtBytes(r.cc.stats.diskWrite, true) : "--"]]
        return d.concat(info.disks.map(x => [x.mount === "/" ? r.cc.tr("Système", "System") : x.mount.split("/").pop(), r.cc.fmtBytes(x.used) + " / " + r.cc.fmtBytes(x.size)])).slice(0, 8)
    }
    TileHead { id: head; cc: r.cc; icon: r.kind === "temps" ? "thermo" : r.kind === "fans" ? "fan" : "ssd"; text: r.kind === "temps" ? r.cc.tr("Températures", "Temperatures") : r.kind === "fans" ? r.cc.tr("Ventilateurs", "Fans") : r.cc.tr("Disques", "Drives") }
    Grid {
        y: head.height + 6; width: parent.width; height: parent.height - y
        columns: r.tile.rs >= 2 ? 1 : 2
        columnSpacing: 14; rowSpacing: r.tile.rs >= 2 ? 8 : 2
        readonly property int maxRows: r.tile.rs >= 2 ? 8 : 2
        Repeater {
            model: r.rows.slice(0, parent.maxRows * parent.columns)
            delegate: Item {
                required property var modelData
                width: (parent.width - (parent.columns - 1) * 14) / parent.columns; height: 15
                Label { cc: r.cc; muted: true; px: 12.5; text: modelData[0]; width: parent.width - vl.implicitWidth - 6 }
                Label { id: vl; cc: r.cc; bold: true; px: 12.5; text: modelData[1]; anchors.right: parent.right }
            }
        }
    }
}
