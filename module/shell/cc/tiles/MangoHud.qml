import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    property bool vis: true
    function refresh() { r.cc.helper("mangohud", o => { if (o) r.vis = o.visible }) }
    Component.onCompleted: refresh()
    Column { anchors.verticalCenter: parent.verticalCenter
        TileHead { cc: r.cc; icon: "gauge"; text: "MangoHud" }
        Label { cc: r.cc; muted: true; px: 12.5; text: r.vis ? r.cc.tr("Affiché en jeu", "Shown in game") : r.cc.tr("Masqué au lancement", "Hidden at start") } }
    IconButton { cc: r.cc; size: 36; icon: "eye"; active: r.vis; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
        tip: r.cc.tr("MangoHud (Maj droite + F12 en jeu)", "MangoHud (Right Shift + F12 in game)"); onClicked: r.cc.helper("mangohud-set " + (r.vis ? "off" : "on"), r.refresh) }
}
