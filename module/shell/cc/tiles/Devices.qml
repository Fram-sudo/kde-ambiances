// Batteries des périphériques (souris, clavier, casque, manette...) via UPower. Détecté automatiquement.
import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    property var devs: []
    Timer { interval: 30000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.cc.helper("devices", o => { if (o) r.devs = o }) }
    Label { visible: !r.devs.length; anchors.centerIn: parent; cc: r.cc; muted: true; px: 13.5; text: r.cc.tr("Aucun appareil sans fil", "No wireless device") }
    Column {
        anchors.verticalCenter: parent.verticalCenter; width: parent.width
        spacing: r.tile.rs > 1 ? 10 : 6
        Repeater {
            model: r.devs.slice(0, r.tile.rs > 1 ? 6 : 2)
            delegate: Row {
                required property var modelData
                width: parent.width; spacing: 10
                Icon { name: /mouse/.test(modelData.kind) ? "mouse" : /keyboard/.test(modelData.kind) ? "kbd" : /head/.test(modelData.kind) ? "headphones" : /gaming/.test(modelData.kind) ? "pad" : /phone/.test(modelData.kind) ? "phone" : "zap"; size: 15; color: r.cc.t.acc; anchors.verticalCenter: parent.verticalCenter }
                Label { cc: r.cc; bold: true; px: 13.5; text: modelData.model; width: parent.width - 80; anchors.verticalCenter: parent.verticalCenter }
                Label { cc: r.cc; bold: true; px: 13.5; text: modelData.pct + " %"; color: modelData.pct <= 15 ? "#ef4444" : r.cc.t.tx; anchors.verticalCenter: parent.verticalCenter }
            }
        }
    }
}
