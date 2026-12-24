// Temps d'écran du jour, par appli. Compté sur l'ordinateur, rien n'en sort.
import Quickshell
import QtQuick
import "../../components"
import "../.."
Item {
    id: r
    property var cc; property var tile
    property var d: ({ total: 0, apps: [] })
    Timer { interval: 30000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.cc.helper("screentime", o => { if (o) r.d = o }) }
    function hm(m) { return m < 60 ? m + " min" : Math.floor(m / 60) + " h " + String(m % 60).padStart(2, "0") }
    TileHead { cc: r.cc; icon: "eye"; text: r.cc.tr("Temps d'écran", "Screen time") }
    Label { anchors.right: parent.right; cc: r.cc; px: 13; bold: true; color: r.cc.t.at; text: r.hm(r.d.total) }
    Label { visible: !r.d.apps.length; y: 36; cc: r.cc; muted: true; px: 13; text: r.cc.tr("Ça commence à compter", "Counting starts now") }
    Column { y: 32; width: parent.width; spacing: 9
        Repeater { model: r.d.apps.slice(0, Math.max(1, Math.floor((r.height - 26) / 33)))
            delegate: Item { required property var modelData; readonly property var e: DesktopEntries.byId(modelData[0]) || DesktopEntries.heuristicLookup(modelData[0]); width: parent.width; height: 24
                Image { width: 24; height: 24; sourceSize.width: 48; sourceSize.height: 48; cache: false; source: Quickshell.iconPath(e && e.icon ? e.icon : "application-x-executable", "application-x-executable") }
                Label { x: 34; width: 86; anchors.verticalCenter: parent.verticalCenter; cc: r.cc; px: 13.5; bold: true; text: e ? e.name : modelData[0] }
                Rectangle { x: 128; width: parent.width - x - 74; height: 6; radius: 3; color: r.cc.t.track; anchors.verticalCenter: parent.verticalCenter
                    Rectangle { height: 6; radius: 3; color: r.cc.t.acc; width: Math.max(6, parent.width * modelData[1] / Math.max(1, r.d.apps[0][1])) } }
                Label { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; cc: r.cc; px: 13; muted: true; text: r.hm(modelData[1]) } } } }
}
