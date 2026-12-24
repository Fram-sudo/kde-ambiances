// Clic droit sur une appli du dock : nouvelle fenêtre, actions de l'appli (navigation privée...),
// garder ou retirer du dock, fermer. Aux couleurs de l'ambiance.
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../components"
import ".."

PopupWindow {
    id: pm
    property var app: null
    property var entries: []
    color: "transparent"
    property bool wide: false              // liste des fenêtres : plus large, pour lire les titres
    implicitWidth: wide ? 320 : 262
    implicitHeight: col.height + 20
    grabFocus: true
    visible: false
    anchor.edges: Edges.Top
    anchor.gravity: Edges.Top
    anchor.margins.bottom: 10

    BackgroundEffect.blurRegion: Config.glass ? blur : null
    Region { id: blur; x: box.x; y: box.y; width: box.width; height: box.height; radius: box.radius }

    signal pickApps()
    // clic droit sur le dock lui-même (hors icône) : juste « Épingler un logiciel »
    function openForDock(item) {
        show(item, [{ sec: "Dock" }, { label: Config.tr("Épingler un logiciel…", "Pin an app…"), icon: "pin", act: () => pm.pickApps() }])
    }
    // les fenêtres d'une appli, une ligne chacune ; la fenêtre active est marquée
    function winEntries(it) {
        return it.windows.map(w => ({ win: w, label: w.title || w.caption || (it.entry ? it.entry.name : it.key), active: !!Bridge.active && Bridge.active.id === w.id }))
    }
    // clic sur une appli qui a plusieurs fenêtres : la liste, pour choisir
    function openWindows(item, it) {
        app = it
        const name = it.entry ? it.entry.name : (it.cls || it.key)
        show(item, [{ sec: name + " · " + Config.tr(it.windows.length + " fenêtres", it.windows.length + " windows") }].concat(winEntries(it)), true)
    }
    function show(item, e, wideList) {
        wide = !!wideList
        entries = e
        if (visible) { visible = false; Qt.callLater(() => { anchor.item = item; visible = true; pop.restart() }) }
        else { anchor.item = item; visible = true; pop.restart() }
    }
    function openFor(item, it) {
        app = it
        const e = []
        const name = it.entry ? it.entry.name : (it.cls || it.key)
        e.push({ sec: name + (it.windows.length > 1 ? " · " + Config.tr(it.windows.length + " fenêtres", it.windows.length + " windows") : "") })
        if (it.windows.length > 1) { for (const w of winEntries(it)) e.push(w); e.push({ sep: true }) }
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
        show(item, e, it.windows.length > 1)
    }

    Glass {
        id: box
        anchors.fill: parent
        anchors.margins: 4
        radius: Theme.t.radiusTile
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
                    height: modelData.sep ? 9 : modelData.sec !== undefined ? 26 : modelData.win ? 37 : 36
                    Rectangle { visible: !!en.modelData.sep; anchors.centerIn: parent; width: parent.width - 16; height: 1; color: Theme.t.bd }
                    Text {
                        visible: en.modelData.sec !== undefined
                        x: 10; y: 7
                        width: parent.width - 20; elide: Text.ElideRight
                        text: String(en.modelData.sec || "").toUpperCase()
                        font.family: Theme.t.fontBody; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1.2
                        color: Theme.t.mu
                    }
                    // une fenêtre de l'appli : son titre ; la fenêtre active a une barre de couleur ; une croix pour la fermer
                    Rectangle {
                        visible: !!en.modelData.win
                        anchors.fill: parent
                        radius: 9
                        color: en.modelData.active ? Qt.rgba(Qt.color(Theme.acc).r, Qt.color(Theme.acc).g, Qt.color(Theme.acc).b, 0.22)
                             : wma.containsMouse ? Qt.rgba(Qt.color(Theme.t.tx).r, Qt.color(Theme.t.tx).g, Qt.color(Theme.t.tx).b, 0.07) : "transparent"
                        Rectangle { visible: !!en.modelData.active; x: 8; width: 3; height: 16; radius: 1.5; color: Theme.acc; anchors.verticalCenter: parent.verticalCenter }
                        Text { x: 18; width: parent.width - 52; anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight
                            text: en.modelData.label || ""; color: Theme.t.tx
                            font.family: Theme.t.fontBody; font.pixelSize: 13; font.weight: en.modelData.active ? Font.DemiBold : Font.Normal }
                        MouseArea { id: wma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: { pm.visible = false; if (en.modelData.win) Bridge.activate(en.modelData.win.id) } }
                        Rectangle {   // fermer cette fenêtre
                            visible: wma.containsMouse || xma.containsMouse
                            anchors.right: parent.right; anchors.rightMargin: 6; anchors.verticalCenter: parent.verticalCenter
                            width: 24; height: 24; radius: 12
                            color: xma.containsMouse ? "#ef4444" : "transparent"
                            Icon { anchors.centerIn: parent; name: "x"; size: 12; color: xma.containsMouse ? "white" : Theme.t.mu }
                            MouseArea { id: xma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Bridge.close(en.modelData.win.id)
                                    const rest = pm.entries.filter(x => x !== en.modelData)
                                    if (!rest.some(x => x.win)) pm.visible = false; else pm.entries = rest
                                } }
                        }
                    }
                    Rectangle {
                        visible: !en.modelData.sep && en.modelData.sec === undefined && !en.modelData.win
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
