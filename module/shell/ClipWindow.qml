// Presse-papiers (Meta+V) : l'historique de cliphist, avec recherche et clavier.
// Flèches pour choisir, Entrée pour copier, Échap pour fermer. Aux couleurs de l'ambiance.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "components"

PanelWindow {
    id: cw
    property var modelData
    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ambiances-clip"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    property bool open: false
    visible: open
    property var items: []          // [{ id, text }]
    property string query: ""
    property int sel: 0
    readonly property var shown: items.filter(x => !query || x.text.toLowerCase().indexOf(query.toLowerCase()) >= 0).slice(0, 60)
    Connections { target: ShellState; function onHideAllRequested() { cw.open = false } }
    function toggle() { if (open) open = false; else { query = ""; sel = 0; list.running = true; open = true; focusT.restart() } }
    function pick(it) {
        if (!it) return
        copy.command = ["sh", "-c", 'printf "%s\\t\\n" "$1" | cliphist decode | wl-copy', "sh", String(it.id)]
        copy.running = true
        open = false
    }
    Process {
        id: list
        command: ["sh", "-c", "cliphist list 2>/dev/null | head -200"]
        stdout: StdioCollector { onStreamFinished: cw.items = text.split("\n").filter(l => l).map(l => { const i = l.indexOf("\t"); return { id: l.slice(0, i), text: l.slice(i + 1) } }) }
    }
    Process { id: copy }
    Process { id: del }
    Timer { id: focusT; interval: 30; onTriggered: field.forceActiveFocus() }

    MouseArea { anchors.fill: parent; onClicked: cw.open = false }
    SoftShadow { target: box; lift: 2 }
    Rectangle {
        id: box
        width: 520; height: Math.min(560, 70 + Math.max(1, cw.shown.length) * 40)
        anchors.centerIn: parent
        radius: Math.min(Theme.t.radius, 22); color: Theme.solid
        MouseArea { anchors.fill: parent }
        Column {
            x: 12; y: 12; width: parent.width - 24; spacing: 8
            Rectangle {
                width: parent.width; height: 38; radius: 19; color: Theme.t.tl
                Icon { x: 12; anchors.verticalCenter: parent.verticalCenter; name: "clip"; size: 16; color: Theme.acc }
                TextInput {
                    id: field
                    x: 38; width: parent.width - 50; anchors.verticalCenter: parent.verticalCenter
                    color: Theme.t.tx; font.family: Theme.t.fontBody; font.pixelSize: 13; clip: true
                    onTextChanged: { cw.query = text; cw.sel = 0 }
                    Keys.onEscapePressed: cw.open = false
                    Keys.onDownPressed: cw.sel = Math.min(cw.shown.length - 1, cw.sel + 1)
                    Keys.onUpPressed: cw.sel = Math.max(0, cw.sel - 1)
                    Keys.onReturnPressed: cw.pick(cw.shown[cw.sel])
                    Keys.onEnterPressed: cw.pick(cw.shown[cw.sel])
                    Keys.onDeletePressed: { const it = cw.shown[cw.sel]; if (it) { del.command = ["sh", "-c", 'printf "%s\\t\\n" "$1" | cliphist delete', "sh", String(it.id)]; del.running = true; cw.items = cw.items.filter(x => x.id !== it.id) } }
                    Text { visible: !parent.text; anchors.verticalCenter: parent.verticalCenter; text: Config.tr("Presse-papiers : rechercher…", "Clipboard: search…"); color: Theme.t.mu; font: parent.font }
                }
            }
            Text { visible: !cw.shown.length; text: Config.tr("Rien dans l'historique pour l'instant", "Nothing in the history yet"); color: Theme.t.mu; font.family: Theme.t.fontBody; font.pixelSize: 12; topPadding: 8 }
            ListView {
                id: lv
                width: parent.width; height: box.height - 70
                clip: true; spacing: 2; boundsBehavior: Flickable.StopAtBounds
                model: cw.shown; currentIndex: cw.sel
                onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)
                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    width: lv.width; height: 38; radius: 12
                    color: index === cw.sel ? Theme.acc : (ima.containsMouse ? Theme.t.tl : "transparent")
                    Text { x: 12; width: parent.width - 24; anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight
                        text: /^\[\[ binary data/.test(modelData.text) ? Config.tr("Image copiée ", "Copied image ") + modelData.text.replace(/^\[\[ binary data\s*/, "(").replace(/\s*\]\]$/, ")") : modelData.text.replace(/\s+/g, " "); font.family: Theme.t.fontBody; font.pixelSize: 12
                        color: index === cw.sel ? Theme.t.af : Theme.t.tx }
                    MouseArea { id: ima; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onEntered: cw.sel = index; onClicked: cw.pick(modelData) }
                }
            }
        }
    }
}
