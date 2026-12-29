// Toutes les ambiances, en grand, et la version sombre de celle en cours.
import QtQuick
import "../../components"
import "../.."
Item {
    id: r
    property var cc; property var tile
    TileHead { id: h; cc: r.cc; icon: "palette"; text: r.cc.tr("Ambiances", "Ambiances") }
    Label { visible: !Theme.hasDark; anchors.right: parent.right; cc: r.cc; muted: true; px: 13; text: Theme.t.name }
    Label { visible: Theme.hasDark; anchors.right: parent.right; cc: r.cc; bold: true; px: 13; color: r.cc.t.at; text: Theme.isDark ? r.cc.tr("Passer en clair", "Go light") : r.cc.tr("Passer en sombre", "Go dark")
        MouseArea { anchors.fill: parent; anchors.margins: -5; cursorShape: Qt.PointingHandCursor; onClicked: Theme.setDark(!Theme.isDark) } }
    Grid { id: g; y: 32; width: parent.width; height: parent.height - y; columns: r.width > r.height * 5 ? 12 : r.width < 250 ? 4 : 6; spacing: 8
        readonly property int rowsN: Math.ceil(12 / columns)
        Repeater { model: Theme.list
            delegate: AmbThumb { id: th; cc: r.cc; required property var modelData; amb: modelData; ring: r.cc.t.acc; radius: 11; on: Theme.id === modelData.id
                width: (g.width - (g.columns - 1) * 8) / g.columns; height: (g.height - (g.rowsN - 1) * 8) / g.rowsN
                onClicked: r.cc.setAmbiance(modelData.id); tip: modelData.name; tipSub: Theme.id === modelData.id ? r.cc.tr("Ambiance en cours", "Current ambiance") : r.cc.tr("Clique pour changer", "Click to switch") } } }
}
