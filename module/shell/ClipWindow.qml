// Presse-papiers (Meta+V) : l'historique de cliphist, textes et images, avec recherche et clavier.
// Flèches pour choisir, Entrée pour copier, Suppr pour retirer une entrée, Échap pour fermer.
// « Tout effacer » vide l'historique (deuxième clic pour confirmer). Aux couleurs de l'ambiance.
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
    visible: open || box.opacity > 0.01
    property var items: []          // [{ id, text }]
    property string query: ""
    property int sel: 0
    readonly property var shown: items.filter(x => !query || x.label.toLowerCase().indexOf(query.toLowerCase()) >= 0).slice(0, 60)
    readonly property string thumbs: Quickshell.env("HOME") + "/.cache/ambiances/clip"
    function isImage(t) { return /^\[\[ binary data/.test(t) }
    // « [[ binary data 23 KiB png 1920x1080 ]] » → « Image · 1920 × 1080 · 23 Kio »
    function imageLabel(t) {
        const m = /binary data\s+([\d.]+\s*\w+)\s+(\w+)(?:\s+(\d+)x(\d+))?/.exec(t)
        if (!m) return Config.tr("Image", "Image")
        const size = Config.fr ? m[1].replace("KiB", "Kio").replace("MiB", "Mio").replace("B", "o") : m[1]
        return Config.tr("Image", "Image") + (m[3] ? " · " + m[3] + " × " + m[4] : "") + " · " + size
    }
    property bool confirmWipe: false
    Timer { id: wipeT; interval: 3000; onTriggered: cw.confirmWipe = false }
    function wipe() {
        if (!confirmWipe) { confirmWipe = true; wipeT.restart(); return }
        confirmWipe = false; wipeT.stop()
        del.command = ["sh", "-c", 'cliphist wipe; wl-copy --clear; rm -rf "$HOME/.cache/ambiances/clip"']
        del.running = true
        items = []
    }
    Connections { target: ShellState; function onHideAllRequested() { cw.open = false } }
    function toggle() { if (open) open = false; else { query = ""; sel = 0; confirmWipe = false; list.running = true; open = true; focusT.restart() } }
    function pick(it) {
        if (!it) return
        copy.command = ["sh", "-c", 'printf "%s\\t\\n" "$1" | cliphist decode | wl-copy', "sh", String(it.id)]
        copy.running = true
        open = false
    }
    Process {
        id: list
        // la liste, et une vignette pour chaque image (décodée une seule fois, gardée dans le cache)
        command: ["sh", "-c", 'd="$HOME/.cache/ambiances/clip"; mkdir -p "$d"; cliphist list 2>/dev/null | head -200 > "$d/list"; '
            + 'grep "	\\[\\[ binary data" "$d/list" | cut -f1 | while read -r id; do [ -s "$d/$id.img" ] || printf "%s\\t\\n" "$id" | cliphist decode > "$d/$id.img" 2>/dev/null; done; '
            + 'find "$d" -name "*.img" -mtime +14 -delete 2>/dev/null; cat "$d/list"']
        stdout: StdioCollector { onStreamFinished: cw.items = text.split("\n").filter(l => l.indexOf("\t") > 0).map(l => {
            const i = l.indexOf("\t"), t = l.slice(i + 1), img = cw.isImage(t)
            return { id: l.slice(0, i), text: t, img: img, label: img ? cw.imageLabel(t) : t.replace(/\s+/g, " ") } }) }
    }
    Process { id: copy }
    Process { id: del }
    Timer { id: focusT; interval: 30; onTriggered: field.forceActiveFocus() }

    MouseArea { anchors.fill: parent; onClicked: cw.open = false }
    BackgroundEffect.blurRegion: Region { x: Config.glass ? box.x : 0; y: Config.glass ? box.y : 0; width: Config.glass ? box.width : 0; height: Config.glass ? box.height : 0; radius: box.radius }
    Glass {
        id: box
        width: 620; height: Math.min(660, 86 + Math.max(46, lv.contentHeight))
        x: (parent.width - width) / 2; y: Math.max(70, (parent.height - height) * 0.38)
        radius: Math.min(Theme.t.radius + 2, 28)
        opacity: cw.open ? 1 : 0; scale: cw.open ? 1 : 0.97
        Behavior on opacity { NumberAnimation { duration: Motion.fast } }
        Behavior on scale { NumberAnimation { duration: Motion.normal; easing.type: Easing.OutBack } }
        MouseArea { anchors.fill: parent }
        Column {
            x: 14; y: 14; width: parent.width - 28; spacing: 10
            Rectangle {
                width: parent.width; height: 48; radius: Theme.t.radiusTile + 2; color: Theme.t.surf
                Icon { x: 16; anchors.verticalCenter: parent.verticalCenter; name: "clip"; size: 19; color: Theme.t.at }
                // tout effacer : un clic arme, le deuxième (dans les 3 s) efface
                Rectangle {
                    id: wipeBtn
                    visible: cw.items.length > 0
                    anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter
                    height: 32; radius: 12; width: wipeRow.width + 22
                    color: cw.confirmWipe ? "#ef4444" : (wipeMa.containsMouse ? Theme.t.track : "transparent")
                    Behavior on color { ColorAnimation { duration: Motion.fast } }
                    Row { id: wipeRow; anchors.centerIn: parent; spacing: 6
                        Icon { name: "trash"; size: 13; color: cw.confirmWipe ? "white" : Theme.t.mu; anchors.verticalCenter: parent.verticalCenter }
                        Text { text: cw.confirmWipe ? Config.tr("Confirmer ?", "Confirm?") : Config.tr("Tout effacer", "Clear all"); color: cw.confirmWipe ? "white" : Theme.t.mu
                            font.family: Theme.t.fontBody; font.pixelSize: 12; font.weight: Font.DemiBold; anchors.verticalCenter: parent.verticalCenter } }
                    MouseArea { id: wipeMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { cw.wipe(); field.forceActiveFocus() } }
                }
                TextInput {
                    id: field
                    x: 48; width: parent.width - 62 - (wipeBtn.visible ? wipeBtn.width + 8 : 0); anchors.verticalCenter: parent.verticalCenter
                    color: Theme.t.tx; font.family: Theme.t.fontBody; font.pixelSize: 17; clip: true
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
            Text { visible: !cw.shown.length; text: Config.tr("Rien dans l'historique pour l'instant", "Nothing in the history yet"); color: Theme.t.mu; font.family: Theme.t.fontBody; font.pixelSize: 14; topPadding: 8; leftPadding: 4 }
            ListView {
                id: lv
                width: parent.width; height: box.height - 86
                clip: true; spacing: 2; boundsBehavior: Flickable.StopAtBounds
                model: cw.shown; currentIndex: cw.sel
                onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)
                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    readonly property bool cur: index === cw.sel
                    width: lv.width; height: modelData.img ? 92 : 46; radius: Theme.t.radiusTile
                    color: cur ? Theme.t.soft : "transparent"
                    Rectangle {   // vignette de l'image
                        id: thumbBox
                        visible: modelData.img
                        x: 8; anchors.verticalCenter: parent.verticalCenter
                        width: 122; height: 76; radius: 10; clip: true; color: Theme.t.track
                        Image {
                            anchors.fill: parent; anchors.margins: 2
                            source: modelData.img ? "file://" + cw.thumbs + "/" + modelData.id + ".img" : ""
                            fillMode: Image.PreserveAspectFit; asynchronous: true; cache: false; smooth: true; mipmap: true
                            sourceSize.width: 224; sourceSize.height: 136
                        }
                    }
                    Text { x: modelData.img ? thumbBox.width + 24 : 14; width: parent.width - x - 12; anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight
                        text: modelData.label; textFormat: Text.PlainText; font.family: Theme.t.fontBody; font.pixelSize: 14
                        font.weight: Font.DemiBold; color: modelData.img && !cur ? Theme.t.mu : Theme.t.tx }
                    MouseArea { id: ima; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onEntered: cw.sel = index; onClicked: cw.pick(modelData) }
                }
            }
        }
    }
}
