import QtQuick
import "../../components"
Column {
    id: r
    property var cc; property var tile
    property var s: null
    spacing: 6   // titre en haut, comme les autres tuiles
    Timer { interval: 60000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.cc.helper("sys", o => { if (o) r.s = o }) }
    TileHead { cc: r.cc; icon: "term"; text: r.s ? r.s.kernel : "" }
    Label { cc: r.cc; muted: true; px: 12.5; width: r.width; text: { if (!r.s) return ""; const u = r.s.uptime, d = Math.floor(u / 86400), h = Math.floor(u / 3600) % 24, m = Math.floor(u / 60) % 60
              return r.cc.tr("Allumé depuis ", "Up for ") + (d ? d + r.cc.tr(" j ", " d ") : "") + h + " h " + String(m).padStart(2, "0") + " min" } }
    Label { cc: r.cc; muted: true; px: 12.5; width: r.width; text: "KDE Plasma " + (r.s ? r.s.plasma : "") + (r.s && r.s.session ? " · " + (r.s.session === "wayland" ? "Wayland" : "X11") : "") }
}
