import QtQuick
import QtCore
import "../components"
Item {
    id: r
    property var cc; property var tile
    property int uptime: 0
    readonly property string home: StandardPaths.writableLocation(StandardPaths.HomeLocation).toString().replace("file://", "")
    Timer { interval: 60000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.cc.helper("sys", o => { if (o) r.uptime = o.uptime }) }
    Row {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12
        Rectangle {
            width: Math.min(48, r.height - 4); height: width; radius: width / 2; color: r.cc.t.acc; clip: true
            border.width: 2; border.color: r.cc.t.surf
            Image { id: face; anchors.fill: parent; anchors.margins: 2; source: "file://" + r.home + "/.face.icon"; fillMode: Image.PreserveAspectCrop; cache: false; visible: status === Image.Ready }
            Label { anchors.centerIn: parent; visible: face.status !== Image.Ready; cc: r.cc; display: true; bold: true; px: 20; color: r.cc.t.af; text: ((r.cc.hw.user || {}).firstName || "?").charAt(0) }
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            Label { cc: r.cc; display: true; bold: true; px: 17; text: (r.cc.hw.user || {}).fullName || (r.cc.hw.user || {}).firstName || ""; width: r.width - 70 }
            Label { cc: r.cc; muted: true; px: 11; width: r.width - 70
                text: r.cc.tr("Allumé depuis ", "Up for ") + Math.floor(r.uptime / 3600) + " h " + String(Math.floor(r.uptime / 60) % 60).padStart(2, "0") + " min" }
        }
    }
}
