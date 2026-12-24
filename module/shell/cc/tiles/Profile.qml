import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    property string prof: ""
    readonly property var names: ({ "power-saver": r.cc.tr("Économie", "Power saver"), "balanced": r.cc.tr("Équilibré", "Balanced"), "performance": "Performance" })
    function refresh() { r.cc.helper("profile", o => { if (o) r.prof = o.profile }) }
    Timer { interval: 5000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.refresh() }
    Seg { cc: r.cc; fill: true; width: parent.width; h: Math.min(66, parent.height); anchors.verticalCenter: parent.verticalCenter; value: r.prof
        options: [["power-saver", r.width > 300 ? r.names["power-saver"] : r.cc.tr("Éco", "Eco"), "leaf"], ["balanced", r.names["balanced"], "scale"], ["performance", r.width > 330 ? "Performance" : "Perf", "rocket"]]
        onPicked: (v) => { r.prof = v; r.cc.helper("profile-set " + v, () => r.refresh()) } }
}
