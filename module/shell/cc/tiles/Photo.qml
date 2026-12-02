import QtQuick
import QtQuick.Dialogs
import "../../components"
Rectangle {
    id: r
    property var cc; property var tile
    readonly property string src: { r.cc.dataRev; return r.cc.store.photo || "" }
    radius: r.cc.t.radiusTile * 0.7; color: "transparent"; clip: true
    border.width: src ? 0 : 1; border.color: r.cc.t.mu
    Image { anchors.fill: parent; source: r.src ? "file://" + r.src : ""; fillMode: Image.PreserveAspectCrop; asynchronous: true; layer.enabled: true }
    Column { visible: !r.src; anchors.centerIn: parent; spacing: 4
        Icon { name: "image"; size: 24; color: r.cc.t.mu; anchors.horizontalCenter: parent.horizontalCenter }
        Label { visible: r.tile.cs > 1; cc: r.cc; muted: true; px: 11; text: r.cc.tr("Choisis une photo", "Choose a photo"); anchors.horizontalCenter: parent.horizontalCenter } }
    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: dlg.open() }
    FileDialog { id: dlg; nameFilters: ["Images (*.png *.jpg *.jpeg *.webp)"]; onAccepted: { r.cc.store.photo = String(selectedFile).replace("file://", ""); r.cc.saveData() } }
}
