// Catalogue des tuiles, par catégorie. Ne montre que ce qui n'est pas déjà sur la page
// et ce que la machine sait faire (détection).
import QtQuick
import "../components"
import "Tiles.js" as Tiles

Rectangle {
    id: cat
    property var cc
    property int catIndex: 0
    width: 470
    radius: cc.t.radius
    color: Qt.tint(cc.t.bg, Qt.rgba(Qt.color(cc.t.surf).r, Qt.color(cc.t.surf).g, Qt.color(cc.t.surf).b, 0.6))
    border.width: 0
    z: 20
    MouseArea { anchors.fill: parent }   // bloque les clics vers la grille
    readonly property var items: {
        cc.dataRev
        const used = cc.pageList.map(x => x.id)
        return Tiles.categories[catIndex][3].filter(id => used.indexOf(id) < 0 && Tiles.available(id, cc.hw))
    }
    Flickable {
        id: catFlick
        anchors.fill: parent; anchors.margins: 14
        contentHeight: col.height
        clip: true
        Column {
            id: col
            width: parent.width
            spacing: 10
            Item {
                width: parent.width; height: 32
                TileHead { cc: cat.cc; icon: "plus"; text: cat.cc.tr("Ajouter une tuile", "Add a tile"); anchors.verticalCenter: parent.verticalCenter }
                IconButton { cc: cat.cc; size: 30; round: true; icon: "x"; bg: cat.cc.t.tl; tip: cat.cc.tr("Fermer", "Close"); anchors.right: parent.right; onClicked: cat.cc.catalogOpen = false }
            }
            Flow {
                width: parent.width; spacing: 5
                Repeater {
                    model: Tiles.categories
                    delegate: Chip { required property var modelData; required property int index
                        cc: cat.cc; h: 28; text: cat.cc.fr ? modelData[1] : modelData[2]; active: cat.catIndex === index; onClicked: cat.catIndex = index }
                }
            }
            Label { visible: cat.items.length === 0; cc: cat.cc; muted: true; px: 13; text: cat.cc.tr("Tout est déjà placé dans cette catégorie", "Everything in this category is already placed") }
            Grid {
                columns: 2; spacing: 6
                width: parent.width
                Repeater {
                    model: cat.items
                    delegate: Rectangle {
                        required property string modelData
                        width: (col.width - 6) / 2; height: 46; radius: cat.cc.t.radiusTile
                        color: hov.containsMouse ? cat.cc.t.track : cat.cc.t.tl
                        Row { x: 12; anchors.verticalCenter: parent.verticalCenter; spacing: 10
                            Icon { name: Tiles.icons[modelData]; size: 17; color: cat.cc.t.acc; anchors.verticalCenter: parent.verticalCenter }
                            Label { cc: cat.cc; text: cat.cc.tileName(modelData); px: 12; bold: true; anchors.verticalCenter: parent.verticalCenter } }
                        MouseArea { id: hov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: cat.cc.addTile(modelData) }
                    }
                }
            }
        }
    }
    ScrollHint { target: catFlick; color: cat.color; accent: cat.cc.t.acc }
}
