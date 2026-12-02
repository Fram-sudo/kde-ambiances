// Cadre d'une tuile : charge tiles/<Nom>.qml. Si le module KDE dont elle a besoin manque,
// seule cette tuile affiche "indisponible", le reste du centre de contrôle marche.
import QtQuick
import "../components"
import "Tiles.js" as Tiles

Rectangle {
    id: tile
    property var cc
    property string tileId: ""
    property int cs: 1
    property int rs: 1
    property int listIndex: 0
    radius: cc.t.radiusTile
    color: cc.t.tl
    clip: true

    Loader {
        id: loader
        anchors.fill: parent
        anchors.leftMargin: 12; anchors.rightMargin: 12; anchors.topMargin: 10; anchors.bottomMargin: 10
        asynchronous: false
        Component.onCompleted: setSource("tiles/" + Tiles.file[tile.tileId] + ".qml", { cc: tile.cc, tile: tile })
    }
    Column {
        visible: loader.status === Loader.Error
        anchors.centerIn: parent
        spacing: 4
        Icon { name: Tiles.icons[tile.tileId] || "circle"; size: 18; color: tile.cc.t.mu; anchors.horizontalCenter: parent.horizontalCenter }
        Label { cc: tile.cc; muted: true; px: 11; text: tile.cc.tr("Tuile indisponible", "Tile unavailable"); anchors.horizontalCenter: parent.horizontalCenter }
    }

    // clic droit sur le fond de la tuile
    MouseArea {
        anchors.fill: parent
        z: -1
        acceptedButtons: Qt.RightButton
        onClicked: (m) => tile.cc.openMenu(tile.cc.tileMenu(tile.listIndex), tile, m.x, m.y)
    }

    // mode édition : glisser pour déplacer, coin pour redimensionner, croix pour retirer
    Rectangle {
        visible: tile.cc.edit
        anchors.fill: parent
        radius: tile.radius
        color: Qt.tint(tile.cc.t.bg, Qt.rgba(Qt.color(tile.cc.t.surf).r, Qt.color(tile.cc.t.surf).g, Qt.color(tile.cc.t.surf).b, 0.85))
        opacity: 0.94
        border.width: 2; border.color: tile.cc.t.acc
        z: 10
        Column {
            anchors.centerIn: parent
            spacing: 4
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: nm.width + 34; height: 24; radius: 12; color: tile.cc.t.surf
                Row { anchors.centerIn: parent; spacing: 6
                    Icon { name: "grip"; size: 13; color: tile.cc.t.acc; anchors.verticalCenter: parent.verticalCenter }
                    Label { id: nm; cc: tile.cc; text: tile.cc.tileName(tile.tileId); px: 12; bold: true; anchors.verticalCenter: parent.verticalCenter } }
            }
            Label { cc: tile.cc; muted: true; bold: true; px: 11; text: tile.cs + " × " + tile.rs; anchors.horizontalCenter: parent.horizontalCenter }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
            property int startIdx: -1
            onPressed: { startIdx = tile.listIndex; tile.cc.dragging = true; tile.z = 5; tile.opacity = 0.6 }
            onPositionChanged: (m) => {
                if (!pressed) return
                const p = mapToItem(tile.cc, m.x, m.y)
                const to = tile.cc.tileIndexAt(p.x, p.y)
                if (to >= 0 && to !== tile.listIndex) tile.cc.moveTile(tile.listIndex, to)
            }
            onReleased: { tile.cc.dragging = false; tile.z = 0; tile.opacity = 1 }
        }
        IconButton {
            cc: tile.cc; size: 26; round: true; icon: "x"; active: true
            anchors.top: parent.top; anchors.right: parent.right; anchors.margins: 6
            tip: tile.cc.tr("Retirer", "Remove")
            onClicked: tile.cc.removeTile(tile.listIndex)
        }
        Rectangle {
            width: 24; height: 24
            anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 2
            radius: 8; color: tile.cc.t.acc
            Icon { anchors.centerIn: parent; name: "resize"; size: 13; color: tile.cc.t.af }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.SizeFDiagCursor
                property real sx; property real sy; property int scs; property int srs
                onPressed: (m) => { const p = mapToItem(tile.cc, m.x, m.y); sx = p.x; sy = p.y; scs = tile.cs; srs = tile.rs; tile.cc.dragging = true }
                onPositionChanged: (m) => {
                    if (!pressed) return
                    const p = mapToItem(tile.cc, m.x, m.y)
                    tile.cc.resizeTile(tile.listIndex, scs + Math.round((p.x - sx) / (tile.cc.cellW + tile.cc.gap)), srs + Math.round((p.y - sy) / (tile.cc.cellH + tile.cc.gap)))
                }
                onReleased: tile.cc.dragging = false
            }
        }
    }
}
