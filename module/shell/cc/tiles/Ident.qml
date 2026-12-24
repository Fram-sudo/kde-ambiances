import QtQuick
import QtCore
import "../../components"
import "../.."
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
            width: Math.min(48, r.height - 4); height: width; radius: width / 2; color: r.cc.t.acc
            border.width: 2; border.color: r.cc.t.surf
            RoundArt { id: face; anchors.fill: parent; anchors.margins: 2; source: ShellState.avatarUrl }
            Label { anchors.centerIn: parent; visible: !face.ready; cc: r.cc; display: true; bold: true; px: 20; color: r.cc.t.af; text: ((r.cc.hw.user || {}).firstName || "?").charAt(0) }
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            Label { cc: r.cc; display: true; bold: true; px: 17; text: (r.cc.hw.user || {}).firstName || (r.cc.hw.user || {}).login || ""; width: r.width - 70 }
            Label { cc: r.cc; muted: true; px: 12.5; width: r.width - 70
                text: { const u = r.uptime, d = Math.floor(u / 86400), h = Math.floor(u / 3600) % 24, m = Math.floor(u / 60) % 60
                        return r.cc.tr("Allumé depuis ", "Up for ") + (d ? d + r.cc.tr(" j ", " d ") : "") + h + " h " + String(m).padStart(2, "0") + " min" } }
        }
    }
}
