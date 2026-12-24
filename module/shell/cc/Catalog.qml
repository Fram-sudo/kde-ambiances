// Catalogue des tuiles, à droite du centre. Un clic ajoute à la première place libre, un glissé pose la
// tuile où on veut. Ne propose que ce que la machine sait faire.
import QtQuick
import "../components"
import "Tiles.js" as Tiles
import ".."

Glass {
    id: cat
    property var cc
    property bool on: false
    property int catIndex: 0
    width: 312; radius: Theme.t.radius
    opacity: on ? 1 : 0; visible: opacity > 0.01
    Behavior on opacity { NumberAnimation { duration: Motion.fast } }
    Behavior on x { NumberAnimation { duration: Motion.normal; easing.type: Easing.OutCubic } }
    z: -1
    MouseArea { anchors.fill: parent }   // bloque les clics vers l'extérieur
    readonly property var used: { cc.dataRev; return cc.pageList.map(x => x.id) }
    readonly property var items: Tiles.categories[catIndex][3].filter(id => Tiles.available(id, cc.hw))
    Label { x: 18; y: 20; cc: cat.cc; px: 15; bold: true; text: cat.cc.tr("Ajouter une tuile", "Add a tile") }
    IconButton { cc: cat.cc; size: 30; round: true; icon: "x"; tip: cat.cc.tr("Fermer", "Close"); anchors.right: parent.right; anchors.rightMargin: 14; y: 14; onClicked: cat.cc.catalogOpen = false }
    Flow {
        id: cats
        x: 16; y: 56; width: parent.width - 32; spacing: 6
        Repeater { model: Tiles.categories
            delegate: Chip { required property var modelData; required property int index
                cc: cat.cc; h: 30; text: cat.cc.fr ? modelData[1] : modelData[2]; active: cat.catIndex === index; onClicked: { cat.catIndex = index; flick.contentY = 0 } } }
    }
    Flickable {
        id: flick
        x: 10; y: cats.y + cats.height + 12; width: parent.width - 20; height: parent.height - y - 14
        contentHeight: col.height; clip: true; boundsBehavior: Flickable.StopAtBounds
        Column {
            id: col; width: parent.width
            Repeater {
                model: cat.items
                delegate: Rectangle {
                    id: row
                    required property string modelData
                    readonly property bool has: cat.used.indexOf(modelData) >= 0
                    width: col.width; height: 56; radius: cat.cc.t.radiusTile; color: hov.containsMouse && !has ? cat.cc.t.surf : "transparent"; opacity: has ? 0.45 : 1
                    Rectangle { x: 9; width: 38; height: 38; radius: 12; color: cat.cc.t.soft; anchors.verticalCenter: parent.verticalCenter
                        Icon { anchors.centerIn: parent; name: Tiles.icons[row.modelData] || "circle"; size: 19; color: cat.cc.t.at } }
                    Column { x: 59; width: parent.width - 68; anchors.verticalCenter: parent.verticalCenter; spacing: 1
                        Label { cc: cat.cc; px: 14; bold: true; width: parent.width; text: cat.cc.tileName(row.modelData) }
                        Label { cc: cat.cc; px: 12; muted: true; width: parent.width; text: row.has ? cat.cc.tr("Déjà sur cette page", "Already on this page") : cat.cc.tr("Clique ou fais glisser", "Click or drag") } }
                    MouseArea { id: hov; anchors.fill: parent; hoverEnabled: true; preventStealing: moved; enabled: !row.has
                        cursorShape: moved ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                        property real px0; property real py0; property bool moved: false
                        onPressed: (m) => { px0 = m.x; py0 = m.y; moved = false }
                        onPositionChanged: (m) => { if (!pressed) return
                            if (!moved && Math.abs(m.x - px0) > 6 && Math.abs(m.x - px0) > Math.abs(m.y - py0) * 0.6) moved = true
                            if (moved) { const p = mapToItem(cat.cc, m.x, m.y); cat.cc.newDragMove(row.modelData, p.x, p.y) } }
                        onReleased: (m) => { if (moved) { const p = mapToItem(cat.cc, m.x, m.y); cat.cc.newDragEnd(row.modelData, p.x, p.y); moved = false } else cat.cc.addTile(row.modelData) }
                        onCanceled: { if (moved) cat.cc.newDragEnd(row.modelData, -1, -1); moved = false } }
                }
            }
        }
    }
    ScrollHint { target: flick; color: Theme.solid; accent: cat.cc.t.acc }
}
