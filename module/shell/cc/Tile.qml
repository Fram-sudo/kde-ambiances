// Cadre d'une tuile : charge tiles/<Nom>.qml. Si le module KDE dont elle a besoin manque,
// seule cette tuile affiche "indisponible", le reste du centre de contrôle marche.
import QtQuick
import QtQuick.Shapes
import "../components"
import "Tiles.js" as Tiles
import "TileHints.js" as Says
import ".."

Rectangle {
    id: tile
    property var cc
    property string tileId: ""
    property int cw: 2                       // largeur et hauteur en cases (12 colonnes)
    property int ch: 2
    readonly property int cs: Math.max(1, Math.round(cw / 2))                         // équivalent de l'ancienne grille,
    readonly property int rs: ch <= 2 ? 1 : ch === 3 ? 2 : ch <= 5 ? 3 : 4             // utilisé par les tuiles d'origine
    readonly property bool bare: !!Tiles.bare[tileId]
    property int listIndex: 0
    radius: Theme.rc
    color: bare && !cc.edit ? "transparent" : cc.edit ? cc.t.tl : bouton ? cc.t.btn : cc.t.info
    readonly property bool bouton: tileId === "timer"        // toute la tuile se clique
    clip: !bare || cc.edit        // sans fond : l'ombre des boutons peut dépasser un peu
    Bord { on: !tile.cc.edit && !tile.bare && ["hero", "weather", "pray", "photo", "media"].indexOf(tile.tileId) < 0; tone: tile.bouton ? "face" : "info" }
    onTileIdChanged: loader.load()
    Connections { target: tile.cc; function onEverOpenedChanged() { loader.load() } }

    Hint { whole: true; text: tile.cc.edit || tile.bare || tile.tileId === "weather" ? "" : tile.cc.tileName(tile.tileId); sub: { const h = Says.text[tile.tileId]; return h ? tile.cc.tr(h[0], h[1]) : "" } }
    Loader {
        id: loader
        property bool noHints: tile.cc.edit
        anchors.fill: parent
        anchors.margins: tile.bare || tile.tileId === "hero" || tile.tileId === "pray" || tile.tileId === "weather" || tile.tileId === "photo" || tile.tileId === "media" ? 0 : 15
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
        HoverHandler { id: eh }
        Rectangle { anchors.fill: parent; radius: tile.radius; color: "transparent"; border.width: eh.hovered ? 2.5 : 1.5; border.color: eh.hovered ? tile.cc.t.acc : tile.cc.t.track }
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
        Rectangle {   // nom et taille, au survol
            visible: eh.hovered; anchors.left: parent.left; anchors.top: parent.top; anchors.margins: 8
            width: Math.min(nmRow.width + 22, parent.width - 48); height: 26; radius: 13; color: Theme.solid; clip: true
            Row { id: nmRow; x: 11; anchors.verticalCenter: parent.verticalCenter; spacing: 6
                Label { cc: tile.cc; text: tile.cc.tileName(tile.tileId); px: 12; bold: true; anchors.verticalCenter: parent.verticalCenter }
                Label { cc: tile.cc; muted: true; bold: true; px: 11; text: tile.cw + " x " + tile.ch; anchors.verticalCenter: parent.verticalCenter } }
        }
        IconButton {
            cc: tile.cc; size: 28; round: true; icon: "x"; bg: tile.cc.t.tx; fg: tile.cc.t.bg; visible: eh.hovered
            anchors.top: parent.top; anchors.right: parent.right; anchors.margins: 6
            tip: tile.cc.tr("Retirer", "Remove")
            onClicked: tile.cc.removeTile(tile.listIndex)
        }
        Handle { owner: tile; horiz: true; width: 12; anchors.right: parent.right; anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.topMargin: 38; anchors.bottomMargin: 32 }
        Handle { owner: tile; vert: true; height: 12; anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right; anchors.rightMargin: 32 }
        Handle { id: corner; owner: tile; horiz: true; vert: true; width: 34; height: 34; anchors.right: parent.right; anchors.bottom: parent.bottom
            Shape { anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
                ShapePath { strokeColor: tile.cc.t.acc; strokeWidth: corner.containsMouse || corner.pressed ? 4.5 : 3.5; fillColor: "transparent"; capStyle: ShapePath.RoundCap
                    startX: 25; startY: 12; PathLine { x: 25; y: 18 } PathArc { x: 18; y: 25; radiusX: 7; radiusY: 7 } PathLine { x: 12; y: 25 } } } }
    }
}
