import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    property var g: null
    function refresh() { r.cc.helper("gamemode", o => { if (o) r.g = o }) }
    Timer { interval: 4000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.refresh() }
    Column { anchors.verticalCenter: parent.verticalCenter
        TileHead { cc: r.cc; icon: "rocket"; text: "GameMode" }
        Label { cc: r.cc; muted: true; px: 12.5; text: r.g && r.g.active ? r.cc.tr("Actif", "Active") : r.cc.tr("Inactif", "Idle") } }
    IconButton { cc: r.cc; size: 36; icon: "zap"; active: !!(r.g && r.g.held); anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
        tip: r.g && r.g.held ? r.cc.tr("Relâcher GameMode", "Release GameMode") : r.cc.tr("Forcer GameMode", "Force GameMode")
        onClicked: r.cc.helper("gamemode-set " + (r.g && r.g.held ? "off" : "on"), r.refresh) }
}
