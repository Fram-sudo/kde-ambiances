import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    property var b: null
    Timer { interval: 20000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.cc.helper("battery", o => { if (o) r.b = o }) }
    readonly property int pct: r.b && r.b.pct != null ? r.b.pct : 0
    Row { anchors.centerIn: r.tile.cs === 1 ? parent : undefined; anchors.verticalCenter: parent.verticalCenter; spacing: 12
        Rectangle { width: 44; height: 22; radius: 6; color: "transparent"; border.width: 2; border.color: r.cc.t.tx; anchors.verticalCenter: parent.verticalCenter
            Rectangle { x: 3; y: 3; height: parent.height - 6; width: (parent.width - 6) * r.pct / 100; radius: 3; color: r.pct <= 15 ? "#ef4444" : r.cc.t.acc }
            Rectangle { x: parent.width + 1; y: 6; width: 3; height: 8; radius: 1; color: r.cc.t.tx } }
        Column { anchors.verticalCenter: parent.verticalCenter
            Label { cc: r.cc; display: true; bold: true; px: 18; text: r.pct + " %" }
            Label { visible: r.tile.cs > 1; cc: r.cc; muted: true; px: 12.5; text: !r.b ? "" : r.b.state === "charging" ? r.cc.tr("En charge", "Charging") : r.b.timeToEmpty || r.cc.tr("Batterie", "Battery") } } }
}
