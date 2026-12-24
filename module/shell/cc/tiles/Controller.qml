import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    property var pad: null
    Timer { interval: 30000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.cc.helper("devices", o => { if (o) r.pad = o.find(d => d.kind === "gaming-input") || null }) }
    Row { anchors.verticalCenter: parent.verticalCenter; spacing: 12
        Icon { name: "pad"; size: 30; stroke: 1.6; color: r.cc.t.acc; anchors.verticalCenter: parent.verticalCenter }
        Column { anchors.verticalCenter: parent.verticalCenter
            Label { cc: r.cc; bold: true; px: 14.5; text: r.pad ? r.pad.model : r.cc.tr("Manette", "Controller"); width: r.width - 50 }
            Label { cc: r.cc; muted: true; px: 13.5; text: r.pad ? r.pad.pct + " %" : r.cc.tr("Non connectée", "Not connected") } } }
}
