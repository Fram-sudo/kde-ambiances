import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    property var ph: ({ connected: false })
    Timer { interval: 20000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.cc.helper("phone", o => { if (o) r.ph = o }) }
    Row {
        anchors.verticalCenter: parent.verticalCenter; spacing: 12
        Icon { name: "phone"; size: 28; stroke: 1.7; color: r.cc.t.acc; anchors.verticalCenter: parent.verticalCenter }
        Column { anchors.verticalCenter: parent.verticalCenter
            Label { cc: r.cc; bold: true; px: 14.5; text: r.ph.connected ? r.ph.name : r.cc.tr("Téléphone non connecté", "Phone not connected"); width: r.width - 90 }
            Label { cc: r.cc; muted: true; px: 12.5; text: r.ph.connected && r.ph.battery != null ? r.cc.tr("Batterie ", "Battery ") + r.ph.battery + " %" : "KDE Connect" } }
    }
    IconButton { visible: r.ph.connected; cc: r.cc; size: 34; round: true; icon: "bell"; tip: r.cc.tr("Faire sonner", "Ring it"); anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; onClicked: r.cc.helper("phone-ring", null) }
}
