import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    property string prof: ""
    readonly property var names: ({ "power-saver": r.cc.tr("Économie", "Power saver"), "balanced": r.cc.tr("Équilibré", "Balanced"), "performance": "Performance" })
    function refresh() { r.cc.helper("profile", o => { if (o) r.prof = o.profile }) }
    Timer { interval: 5000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.refresh() }
    TileHead { cc: r.cc; icon: "zap"; text: r.names[r.prof] || "--"; anchors.verticalCenter: parent.verticalCenter; visible: r.width > 200 }
    Row {
        anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
        spacing: 5
        Repeater {
            model: [["power-saver", "leaf"], ["balanced", "scale"], ["performance", "rocket"]]
            delegate: IconButton {
                required property var modelData
                cc: r.cc; size: 34; icon: modelData[1]; tip: r.names[modelData[0]]; active: r.prof === modelData[0]
                onClicked: { r.prof = modelData[0]; r.cc.helper("profile-set " + modelData[0], () => r.refresh()) }
            }
        }
    }
}
