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
    onTileIdChanged: loader.load()
    Connections { target: tile.cc; function onEverOpenedChanged() { loader.load() } }

    Loader {
        id: loader
        anchors.fill: parent
        anchors.leftMargin: 12; anchors.rightMargin: 12; anchors.topMargin: 10; anchors.bottomMargin: 10
        asynchronous: false
        Component.onCompleted: load()
        property string loadedId: ""
        function load() { if (tile.cc.everOpened && tile.tileId && tile.tileId !== loadedId) { loadedId = tile.tileId; setSource("tiles/" + Tiles.file[tile.tileId] + ".qml", { cc: tile.cc, tile: tile }) } }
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

    // poignée de taille (mode édition)
    component Handle: MouseArea {
    property var owner
    property bool horiz: false
    property bool vert: false
    property real sx; property real sy
    preventStealing: true
    hoverEnabled: true
    cursorShape: horiz && vert ? Qt.SizeFDiagCursor : horiz ? Qt.SizeHorCursor : Qt.SizeVerCursor
    onPressed: (m) => { const p = mapToItem(owner.cc, m.x, m.y); sx = p.x; sy = p.y; owner.cc.sizeStart(owner.listIndex) }
    onPositionChanged: (m) => { if (pressed) { const p = mapToItem(tile.cc, m.x, m.y); tile.cc.sizeMove(p.x - sx, p.y - sy, horiz, vert, p.y) } }
    onReleased: tile.cc.sizeEnd()
    onCanceled: tile.cc.sizeEnd()
}

    // mode édition : le contenu reste visible sous un léger voile. Toute la tuile se déplace
    // (appuyer, glisser, lâcher) ; trois poignées pour la taille : bord droit, bord du bas, coin.
    Item {
        id: editLayer
        visible: tile.cc.edit
        anchors.fill: parent
        z: 10
        Rectangle {
            anchors.fill: parent
            radius: tile.radius
            color: Qt.rgba(Qt.color(tile.cc.t.bg).r, Qt.color(tile.cc.t.bg).g, Qt.color(tile.cc.t.bg).b, 0.28)
            border.width: 2; border.color: tile.cc.t.acc
        }
        MouseArea {
            id: mover
            anchors.fill: parent
            preventStealing: true
            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
            onPressed: (m) => { const p = mapToItem(tile.cc, m.x, m.y); tile.cc.dragStart(tile.listIndex, p.x, p.y, m.x, m.y) }
            onPositionChanged: (m) => { if (pressed) { const p = mapToItem(tile.cc, m.x, m.y); tile.cc.dragMove(p.x, p.y) } }
            onReleased: (m) => { const p = mapToItem(tile.cc, m.x, m.y); tile.cc.dragEnd(p.x, p.y) }
            onCanceled: tile.cc.dragEnd(-1, -1)
        }
        Rectangle {   // nom et taille
            anchors.horizontalCenter: parent.horizontalCenter; anchors.top: parent.top; anchors.topMargin: 8
            width: nmRow.width + 22; height: 24; radius: 12; color: tile.cc.t.surf
            Row { id: nmRow; anchors.centerIn: parent; spacing: 6
                Icon { name: "grip"; size: 13; color: tile.cc.t.acc; anchors.verticalCenter: parent.verticalCenter }
                Label { cc: tile.cc; text: tile.cc.tileName(tile.tileId); px: 12; bold: true; anchors.verticalCenter: parent.verticalCenter }
                Label { cc: tile.cc; muted: true; bold: true; px: 11; text: tile.cs + " × " + tile.rs; anchors.verticalCenter: parent.verticalCenter } }
        }
        IconButton {
            cc: tile.cc; size: 24; round: true; icon: "x"; active: true
            anchors.top: parent.top; anchors.right: parent.right; anchors.margins: 6
            tip: tile.cc.tr("Retirer", "Remove")
            onClicked: tile.cc.removeTile(tile.listIndex)
        }
        Handle { owner: tile; horiz: true; width: 14; anchors.right: parent.right; anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.topMargin: 34; anchors.bottomMargin: 26
            Rectangle { anchors.centerIn: parent; width: 4; height: Math.min(36, parent.height * 0.5); radius: 2; color: tile.cc.t.acc; opacity: parent.containsMouse || parent.pressed ? 1 : 0.6 } }
        Handle { owner: tile; vert: true; height: 14; anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right; anchors.rightMargin: 26
            Rectangle { anchors.centerIn: parent; height: 4; width: Math.min(36, parent.width * 0.5); radius: 2; color: tile.cc.t.acc; opacity: parent.containsMouse || parent.pressed ? 1 : 0.6 } }
        Handle { owner: tile; horiz: true; vert: true; width: 24; height: 24; anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 2
            Rectangle { anchors.fill: parent; radius: 8; color: tile.cc.t.acc
                Icon { anchors.centerIn: parent; name: "resize"; size: 13; color: tile.cc.t.af } } }
    }
}
