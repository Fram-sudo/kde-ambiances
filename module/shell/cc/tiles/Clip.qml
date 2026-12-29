// Presse-papiers (historique de Klipper). Clic = recopier.
import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    property var items: []
    Timer { interval: 4000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.cc.helper("clipboard", o => { if (o) r.items = o }) }
    TileHead { id: head; cc: r.cc; icon: "clip"; text: r.cc.tr("Presse-papiers", "Clipboard") }
    Column {
        y: head.height + 6; width: parent.width; spacing: 4
        Repeater {
            model: r.items.slice(0, Math.max(1, Math.floor((r.height - 24) / 30)))
            delegate: Rectangle {
                required property string modelData
                width: r.width; height: 26; radius: 8; color: ma.containsMouse ? r.cc.t.track : r.cc.t.surf
                Relief { cc: r.cc; pressed: ma.pressed }
                Label { x: 8; anchors.verticalCenter: parent.verticalCenter; cc: r.cc; px: 13.5; text: modelData.replace(/\s+/g, " "); width: parent.width - 16 }
                Hint { text: r.cc.tr("Copier", "Copy"); sub: modelData.replace(/\s+/g, " ").slice(0, 90) }
                MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: r.cc.sh("printf %s " + r.cc.q(modelData) + " | wl-copy") }
            }
        }
    }
    Label { visible: !r.items.length; anchors.centerIn: parent; cc: r.cc; muted: true; px: 13.5; text: r.cc.tr("Presse-papiers vide", "Clipboard empty") }
}
