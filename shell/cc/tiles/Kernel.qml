import QtQuick
import "../../components"
Column {
    id: r
    property var cc; property var tile
    property var s: null
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined
    spacing: 3
    Timer { interval: 60000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.cc.helper("sys", o => { if (o) r.s = o }) }
    TileHead { cc: r.cc; icon: "term"; text: r.s ? r.s.kernel : "" }
    Label { cc: r.cc; muted: true; px: 11; width: r.width; text: r.s ? r.cc.tr("Allumé depuis ", "Up for ") + Math.floor(r.s.uptime / 3600) + " h " + String(Math.floor(r.s.uptime / 60) % 60).padStart(2, "0") + " min" : "" }
    Label { cc: r.cc; muted: true; px: 11; width: r.width; text: "KDE Plasma " + (r.s ? r.s.plasma : "") + (r.s && r.s.session ? " · " + (r.s.session === "wayland" ? "Wayland" : "X11") : "") }
}
