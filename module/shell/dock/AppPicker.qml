// « Épingler un logiciel » : tous les logiciels installés, avec recherche. Un clic l'ajoute au dock.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import "../components"
import ".."

PopupWindow {
    id: ap
    color: "transparent"
    implicitWidth: 340
    implicitHeight: 440
    grabFocus: true
    visible: false
    anchor.edges: Edges.Top
    anchor.gravity: Edges.Top
    anchor.margins.bottom: 10
    BackgroundEffect.blurRegion: Config.glass ? blur : null
    Region { id: blur; x: box.x; y: box.y; width: box.width; height: box.height; radius: box.radius }
    property string query: ""
    readonly property var pinned: Config.launchers.map(x => x.toLowerCase())
    readonly property var apps: {
        const q = ap.query.trim().toLowerCase()
        return (DesktopEntries.applications ? DesktopEntries.applications.values : [])
            .filter(e => !e.noDisplay && (!q || e.name.toLowerCase().indexOf(q) >= 0 || String(e.genericName || "").toLowerCase().indexOf(q) >= 0))
            .sort((a, b) => a.name.localeCompare(b.name))
    }
    function openOn(item) { query = ""; anchor.item = item; visible = true; field.text = ""; field.forceActiveFocus() }

    Glass {
        id: box
        anchors.fill: parent; anchors.margins: 4
        radius: Theme.t.radiusTile + 4
        Keys.onEscapePressed: ap.visible = false
        Column {
            x: 10; y: 10; width: parent.width - 20; spacing: 8
            Text { text: Config.tr("Épingler un logiciel", "Pin an app"); color: Theme.t.tx; font.family: Theme.t.fontBody; font.pixelSize: 13; font.bold: true }
            Rectangle {
                width: parent.width; height: 32; radius: 16; color: Theme.t.tl
                TextInput { id: field; anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12; verticalAlignment: TextInput.AlignVCenter
                    color: Theme.t.tx; font.family: Theme.t.fontBody; font.pixelSize: 12; clip: true
                    onTextChanged: ap.query = text
                    Keys.onEscapePressed: ap.visible = false
                    Text { visible: !parent.text; anchors.verticalCenter: parent.verticalCenter; text: Config.tr("Rechercher…", "Search…"); color: Theme.t.mu; font: parent.font } }
            }
            ListView {
                id: lv
                width: parent.width; height: 440 - 4 * 2 - 10 - 8 * 2 - 32 - 20 - 10
                clip: true; spacing: 2; boundsBehavior: Flickable.StopAtBounds
                model: ap.apps
                delegate: Rectangle {
                    required property var modelData
                    readonly property bool isPinned: ap.pinned.indexOf(modelData.id.toLowerCase()) >= 0
                    width: lv.width; height: 38; radius: 10
                    color: rma.containsMouse ? Theme.t.tl : "transparent"
                    IconImage { x: 8; anchors.verticalCenter: parent.verticalCenter; implicitSize: 24; source: Quickshell.iconPath(modelData.icon || "application-x-executable", true) }
                    Text { x: 42; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 120; elide: Text.ElideRight
                        text: modelData.name; color: Theme.t.tx; font.family: Theme.t.fontBody; font.pixelSize: 12 }
                    Text { anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter
                        text: parent.isPinned ? Config.tr("épinglé", "pinned") : Config.tr("épingler", "pin")
                        color: parent.isPinned ? Theme.t.mu : Theme.acc; font.family: Theme.t.fontBody; font.pixelSize: 11; font.bold: true }
                    MouseArea { id: rma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            const id = parent.modelData.id
                            Config.launchers = parent.isPinned ? Config.launchers.filter(x => x.toLowerCase() !== id.toLowerCase()) : Config.launchers.concat([id])
                        } }
                }
            }
        }
    }
}
