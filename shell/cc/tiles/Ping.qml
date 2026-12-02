import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    property var ms: null
    Timer { interval: 5000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.cc.helper("ping", o => { if (o) r.ms = o.ms }) }
    Grid { anchors.centerIn: parent; columns: r.tile.cs >= 2 ? 2 : 1; columnSpacing: 10; rowSpacing: 0; horizontalItemAlignment: Grid.AlignHCenter; verticalItemAlignment: Grid.AlignVCenter
        Icon { name: "globe"; size: 16; color: r.cc.t.acc }
        Label { cc: r.cc; display: true; bold: true; px: 20; text: r.ms != null ? r.ms + " ms" : "--" } }
    MouseArea { anchors.fill: parent; hoverEnabled: true; onEntered: r.cc.showTip(r, r.cc.tr("Latence vers 1.1.1.1", "Latency to 1.1.1.1")); onExited: r.cc.hideTip(r) }
}
