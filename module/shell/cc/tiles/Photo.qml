import QtQuick
import "../../components"
import ".."
import "../.."
Item {
    id: r
    property var cc; property var tile
    readonly property string src: { r.cc.dataRev; return r.cc.store.photo || "" }
    RoundArt { anchors.fill: parent; radius: Theme.rc; source: r.src ? "file://" + r.src : "" }
    Column { visible: !r.src; anchors.centerIn: parent; spacing: 4
        Icon { name: "image"; size: 24; color: r.cc.t.mu; anchors.horizontalCenter: parent.horizontalCenter }
        Label { visible: r.tile.cs > 1; cc: r.cc; muted: true; px: 12.5; text: r.cc.tr("Choisis une photo", "Choose a photo"); anchors.horizontalCenter: parent.horizontalCenter } }
    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: dlg.open() }
    FilePick { id: dlg; cc: r.cc; title: r.cc.tr("Choisis une photo", "Choose a photo"); nameFilters: ["Images (*.png *.jpg *.jpeg *.webp)"]; onPicked: (file) => { r.cc.store.photo = String(file).replace("file://", ""); r.cc.saveData() } }
}
