import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    property var ms: null
    Timer { interval: 5000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.cc.helper("ping", o => { if (o) r.ms = o.ms }) }
    // petite tuile (1 × 1) : la valeur au centre ; plus large : titre en haut comme les autres tuiles
    readonly property bool small: r.width < 120
    Grid { visible: r.small; anchors.centerIn: parent; columns: 1; rowSpacing: 0; horizontalItemAlignment: Grid.AlignHCenter
        Icon { name: "globe"; size: 16; color: r.cc.t.acc }
        Label { cc: r.cc; display: true; bold: true; px: 20; text: r.ms != null ? r.ms + " ms" : "--" } }
    TileHead { id: head; visible: !r.small; cc: r.cc; icon: "globe"; text: r.cc.tr("Latence", "Latency") }
    Label { visible: !r.small; y: head.height + 4; cc: r.cc; display: true; bold: true; px: 20; text: r.ms != null ? r.ms + " ms" : "--" }
    Hint { text: r.cc.tr("Latence", "Latency"); sub: r.cc.tr("Le temps que met 1.1.1.1 à répondre", "How long 1.1.1.1 takes to answer") }
}
