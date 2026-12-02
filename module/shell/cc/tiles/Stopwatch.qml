import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    property real start: 0
    property real acc: 0
    readonly property real ms: { r.cc.nowTick; return r.acc + (r.start ? Date.now() - r.start : 0) }
    Label { cc: r.cc; display: true; bold: true; px: 26; anchors.verticalCenter: parent.verticalCenter
        text: { const s = Math.floor(r.ms / 1000); return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0") } }
    Row { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; spacing: 6
        IconButton { cc: r.cc; size: 32; round: true; active: true; icon: r.start ? "pause" : "playi"; tip: r.start ? "Pause" : r.cc.tr("Démarrer", "Start")
            onClicked: { if (r.start) { r.acc += Date.now() - r.start; r.start = 0 } else r.start = Date.now() } }
        IconButton { cc: r.cc; size: 32; round: true; icon: "refresh"; tip: r.cc.tr("Remettre à zéro", "Reset"); onClicked: { r.acc = 0; r.start = 0 } } }
}
