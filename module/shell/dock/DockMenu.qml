// Clic droit sur une appli du dock : nouvelle fenêtre, actions de l'appli (navigation privée...),
// garder ou retirer du dock, fermer. Aux couleurs de l'ambiance.
import QtQuick
import Quickshell
import "../components"
import ".."

PopupWindow {
    id: pm
    property var app: null
    property var entries: []
    color: "transparent"
    implicitWidth: 240
    implicitHeight: col.height + 20
    grabFocus: true
    visible: false
    anchor.edges: Edges.Top
    anchor.gravity: Edges.Top
    anchor.margins.bottom: 10

    signal pickApps()
    // clic droit sur le dock lui-même (hors icône) : juste « Épingler un logiciel »
    function openForDock(item) {
        show(item, [{ sec: "Dock" }, { label: Config.tr("Épingler un logiciel…", "Pin an app…"), icon: "pin", act: () => pm.pickApps() }])
    }
    function show(item, e) {
        entries = e
        if (visible) { visible = false; Qt.callLater(() => { anchor.item = item; visible = true; pop.restart() }) }
        else { anchor.item = item; visible = true; pop.restart() }
    }
    function openFor(item, it) {
        app = it
        const e = []
        const name = it.entry ? it.entry.name : (it.cls || it.key)
        e.push({ sec: name })
        if (it.entry) {
            e.push({ label: Config.tr("Nouvelle fenêtre", "New window"), icon: "window", act: () => { ShellState.ccOpen = false; Quickshell.execDetached([ShellState.bin + "ambiance-open", it.entry.id, it.entry.id]) } })
            for (const a of (it.entry.actions || [])) e.push({ label: a.name, icon: "arrow", act: () => { ShellState.ccOpen = false; Quickshell.execDetached(["systemd-run", "--user", "--scope", "--quiet", "--collect", "--"].concat(a.command)) } })
        }
        const id = it.entry ? it.entry.id : it.key
        if (it.pinned) e.push({ label: Config.tr("Retirer du dock", "Remove from dock"), icon: "x",
                               act: () => { Config.launchers = Config.launchers.filter(x => x.toLowerCase() !== id.toLowerCase() && x.toLowerCase() !== it.key) } })
        else e.push({ label: Config.tr("Garder dans le dock", "Keep in dock"), icon: "pin", act: () => { Config.launchers = Config.launchers.concat([id]) } })
        if (it.windows.length) {
            e.push({ sep: true })
            e.push({ label: it.windows.length > 1 ? Config.tr("Fermer les " + it.windows.length + " fenêtres", "Close " + it.windows.length + " windows") : Config.tr("Fermer", "Close"),
                     icon: "x", danger: true, act: () => { for (const w of it.windows) Bridge.close(w.id) } })
        }
        e.push({ sep: true })
        e.push({ label: Config.tr("Épingler un logiciel…", "Pin an app…"), icon: "plus", act: () => pm.pickApps() })
        show(item, e)
    }

    Rectangle {
        id: box
        anchors.fill: parent
        anchors.margins: 4
        radius: 14
        color: Theme.solid
        border.width: 0
        transformOrigin: Item.Bottom
        Column {
            id: col
            x: 6; y: 6
            width: parent.width - 12
            Repeater {
                model: pm.entries
                delegate: Item {
                    id: en
                    required property var modelData
                    width: col.width
                    height: modelData.sep ? 9 : modelData.sec !== undefined ? 26 : 32
                    Rectangle { visible: !!en.modelData.sep; anchors.centerIn: parent; width: parent.width - 16; height: 1; color: Theme.t.bd }
                    Text {
                        visible: en.modelData.sec !== undefined
                        x: 10; y: 7
                        width: parent.width - 20; elide: Text.ElideRight
                        text: String(en.modelData.sec || "").toUpperCase()
                        font.family: Theme.t.fontBody; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1.2
                        color: Theme.t.mu
                    }
                    Rectangle {
                        visible: !en.modelData.sep && en.modelData.sec === undefined
                        anchors.fill: parent
                        radius: 9
                        readonly property bool hot: ema.containsMouse
                        color: hot ? (en.modelData.danger ? "#ef4444" : Theme.acc) : "transparent"
                        readonly property color fg: hot ? (en.modelData.danger ? "white" : Theme.t.af) : (en.modelData.danger ? "#ef4444" : Theme.t.tx)
                        Row {
                            x: 10; anchors.verticalCenter: parent.verticalCenter
                            spacing: 10
                            Icon { name: en.modelData.icon || "circle"; size: 15; color: parent.parent.hot ? parent.parent.fg : (en.modelData.danger ? "#ef4444" : Theme.acc); anchors.verticalCenter: parent.verticalCenter }
                            Text { text: en.modelData.label || ""; color: parent.parent.fg; width: col.width - 50; elide: Text.ElideRight
                                font.family: Theme.t.fontBody; font.pixelSize: 12; font.weight: Font.DemiBold }
                        }
                        MouseArea { id: ema; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: { pm.visible = false; if (en.modelData.act) en.modelData.act() } }
                    }
                }
            }
        }
    }
    ParallelAnimation { id: pop
        NumberAnimation { target: box; property: "opacity"; from: 0; to: 1; duration: Motion.fast }
        NumberAnimation { target: box; property: "scale"; from: 0.96; to: 1; duration: Motion.fast; easing.type: Easing.OutCubic } }
}
