// Téléchargements : ceux en cours (Firefox, Chromium) et les derniers reçus.
import QtQuick
import "../../components"
import "../.."
Item {
    id: r
    property var cc; property var tile
    property var files: []
    property string dir: ""
    readonly property int busy: files.filter(f => f.busy).length
    Timer { interval: 2500; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.cc.helper("downloads", o => { if (o) { r.files = o.files; r.dir = o.dir } }) }
    TileHead { cc: r.cc; icon: "download"; text: r.cc.tr("Téléchargements", "Downloads") }
    Label { visible: r.width > 260; anchors.right: parent.right; cc: r.cc; px: 13; muted: !r.busy; bold: !!r.busy; color: r.busy ? r.cc.t.at : r.cc.t.mu; text: r.busy ? r.busy + r.cc.tr(" en cours", " running") : "" }
    Label { visible: !r.files.length; y: 36; cc: r.cc; muted: true; px: 13; text: r.cc.tr("Rien pour l'instant", "Nothing yet") }
    Column { y: 30; width: parent.width; spacing: 2
        Repeater { model: r.files.slice(0, Math.max(1, Math.floor((r.height - 28) / 40)))
            delegate: Rectangle { required property var modelData; width: parent.width; height: 38; radius: 11; color: dm.containsMouse ? r.cc.t.surf : "transparent"
                Label { x: 7; y: modelData.busy ? 5 : 11; width: parent.width - sz.width - 24; cc: r.cc; px: 13.5; bold: true; elide: Text.ElideMiddle; text: modelData.name }
                Label { id: sz; anchors.right: parent.right; anchors.rightMargin: 7; y: modelData.busy ? 5 : 11; cc: r.cc; px: 12.5; muted: true; text: r.cc.fmtBytes(modelData.size) }
                Rectangle { visible: modelData.busy; x: 7; y: 27; width: parent.width - 14; height: 5; radius: 2.5; color: r.cc.t.track; clip: true      // la taille finale n'est pas connue : une barre qui passe
                    Rectangle { height: 5; radius: 2.5; width: parent.width * 0.35; color: r.cc.t.acc; NumberAnimation on x { running: modelData.busy && r.cc.expanded; loops: Animation.Infinite; from: -120; to: 460; duration: 1500; easing.type: Easing.InOutSine } } }
                MouseArea { id: dm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: r.cc.open("xdg-open " + r.cc.q(modelData.busy ? r.dir : modelData.path)) } } } }
}
