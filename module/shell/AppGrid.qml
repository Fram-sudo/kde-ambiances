// Tous les logiciels (Meta+A, ou le bouton de la pastille de gauche) : grille avec recherche.
// Taper filtre, Entrée lance le premier, Échap ferme. Aux couleurs de l'ambiance.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import "components"

PanelWindow {
    id: ag
    property var modelData
    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ambiances-apps"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    property bool open: false
    visible: open || fade.running
    property string query: ""
    readonly property var apps: {
        const q = ag.query.trim().toLowerCase()
        const all = DesktopEntries.applications ? DesktopEntries.applications.values : []
        return all.filter(e => !e.noDisplay && (!q || e.name.toLowerCase().indexOf(q) >= 0 || String(e.genericName || "").toLowerCase().indexOf(q) >= 0
                                               || (e.keywords || []).some(k => String(k).toLowerCase().indexOf(q) >= 0)))
                  .sort((a, b) => a.name.localeCompare(b.name))
    }
    function toggle() { if (open) close(); else { ShellState.ccOpen = false; query = ""; field.text = ""; open = true; box.opacity = 0; fade.to = 1; fade.restart(); focusT.restart() } }
    function close() { open = false; fade.to = 0; fade.restart() }
    function launch(e) { if (!e) return; close(); ShellState.openApp(e.id, e.id) }
    NumberAnimation { id: fade; target: box; property: "opacity"; duration: 160; easing.type: Easing.OutCubic }
    Timer { id: focusT; interval: 30; onTriggered: field.forceActiveFocus() }

    Rectangle { anchors.fill: parent; color: Qt.rgba(Qt.color(Theme.t.bg).r, Qt.color(Theme.t.bg).g, Qt.color(Theme.t.bg).b, 0.55); opacity: box.opacity
        MouseArea { anchors.fill: parent; onClicked: ag.close() } }
    BackgroundEffect.blurRegion: Region { item: ag.open ? box.parent : null }
    SoftShadow { target: box; lift: 2.5 }
    Rectangle {
        id: box
        width: Math.min(ag.width - 160, 980); height: Math.min(ag.height - 200, 680)
        anchors.centerIn: parent
        radius: Math.min(Theme.t.radius, 26); color: Theme.solid
        MouseArea { anchors.fill: parent }
        Rectangle {
            id: search
            x: 24; y: 22; width: parent.width - 48; height: 44; radius: 22; color: Theme.t.tl
            Icon { x: 16; anchors.verticalCenter: parent.verticalCenter; name: "search"; size: 17; color: Theme.acc }
            TextInput {
                id: field
                x: 44; width: parent.width - 60; anchors.verticalCenter: parent.verticalCenter
                color: Theme.t.tx; font.family: Theme.t.fontBody; font.pixelSize: 15; clip: true
                onTextChanged: ag.query = text
                Keys.onEscapePressed: ag.close()
                Keys.onReturnPressed: ag.launch(ag.apps[0]); Keys.onEnterPressed: ag.launch(ag.apps[0])
                Text { visible: !parent.text; anchors.verticalCenter: parent.verticalCenter; text: Config.tr("Rechercher un logiciel…", "Search apps…"); color: Theme.t.mu; font: parent.font }
            }
        }
        GridView {
            id: grid
            x: 16; y: search.y + search.height + 16; width: parent.width - 32; height: parent.height - y - 16
            clip: true; boundsBehavior: Flickable.StopAtBounds
            cellWidth: Math.floor(width / Math.max(1, Math.floor(width / 118))); cellHeight: 112
            model: ag.apps
            delegate: Item {
                required property var modelData
                width: grid.cellWidth; height: grid.cellHeight
                Rectangle { anchors.fill: parent; anchors.margins: 4; radius: 16; color: gma.containsMouse ? Theme.t.tl : "transparent" }
                IconImage { anchors.horizontalCenter: parent.horizontalCenter; y: 16; implicitSize: 52; mipmap: true
                    source: Quickshell.iconPath(modelData.icon || "application-x-executable", true) }
                Text { anchors.horizontalCenter: parent.horizontalCenter; y: 76; width: parent.width - 14; horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight; maximumLineCount: 2; wrapMode: Text.WordWrap
                    text: modelData.name; color: Theme.t.tx; font.family: Theme.t.fontBody; font.pixelSize: 12 }
                MouseArea { id: gma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ag.launch(modelData) }
            }
        }
    }
}
