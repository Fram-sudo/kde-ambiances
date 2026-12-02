// Dock de la maquette. Caché sous le bord de l'écran ; il remonte quand la souris touche le bas,
// grossit au survol comme sur macOS, et redescend quand on s'en va. Toujours au-dessus des
// fenêtres (couche « superposée »), sauf pendant un jeu en plein écran.
// Icônes : la vraie icône de l'appli, posée dans un carré aux dimensions et couleurs de l'ambiance.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import "../components"
import ".."

PanelWindow {
    id: dock
    property var modelData
    screen: modelData
    anchors { bottom: true; left: true; right: true }
    implicitHeight: 150
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ambiances-dock"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    readonly property var t: Theme.t
    readonly property int tile: 54
    readonly property int gap: 8
    property int hovered: -1
    property bool menuOpen: false
    // visible : souris sur le dock ou sur le bord du bas, ou menu ouvert
    readonly property bool shown: !ShellState.hideForGame && (edge.containsMouse || area.containsMouse || menuOpen || peek)
    property bool peek: false   // le dock se montre un instant (au déverrouillage)
    Connections { target: Bridge; function onUnlocked() { dock.peek = true; peekOff.restart() } }
    Timer { id: peekOff; interval: 1800; onTriggered: dock.peek = false }
    property real offset: shown ? 0 : pill.height + 24
    Behavior on offset { NumberAnimation { duration: shown ? 220 : 320; easing.type: shown ? Easing.OutCubic : Easing.InOutCubic } }

    // la souris n'est captée que sur le dock (ou la fine bande du bas quand il est caché)
    mask: Region { item: dock.shown ? area : edge }

    // ------------------------------------------------------------------ liste : épinglées + ouvertes
    function keyOf(w) { return String(w.appId || w.cls || "").toLowerCase().replace(/\.desktop$/, "") }
    function entryFor(id) {
        return DesktopEntries.byId(id) || DesktopEntries.heuristicLookup(id) || null
    }
    readonly property var items: {
        const out = []
        const seen = {}
        for (const id of Config.launchers) {
            const e = entryFor(id)
            if (!e) continue          // appli épinglée mais pas installée : on ne l'affiche pas
            const k = e.id.toLowerCase()
            if (seen[k]) continue
            seen[k] = true
            out.push({ key: k, entry: e, pinned: true, windows: [] })
        }
        for (const w of Bridge.windows) {
            let k = keyOf(w)
            const e = entryFor(k)
            if (e) k = e.id.toLowerCase()
            let it = out.find(x => x.key === k || (x.entry && e && x.entry.id === e.id))
            if (!it) { it = { key: k, entry: e, pinned: false, windows: [], cls: w.cls }; out.push(it) }
            it.windows.push(w)
        }
        return out
    }

    Tip { id: tipper }
    DockMenu { id: menu; onVisibleChanged: dock.menuOpen = visible }

    // bande invisible tout en bas : y toucher fait remonter le dock
    MouseArea {
        id: edge
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: pill.width + 40
        height: 3
        hoverEnabled: true
    }

    MouseArea {
        id: area
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: pill.width + 80
        height: dock.height
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
        onContainsMouseChanged: if (!containsMouse) leave.restart()

        Item {
            anchors.fill: parent
            transform: Translate { y: dock.offset }

            Rectangle {
                id: pill
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 10
                width: row.width + 24
                height: dock.tile + 22
                radius: Math.min(dock.t.radius, height / 2)
                color: Theme.solid
                border.width: 1; border.color: dock.t.bd
            }
            Row {
                id: row
                anchors.horizontalCenter: pill.horizontalCenter
                anchors.bottom: pill.bottom
                anchors.bottomMargin: 12
                spacing: dock.gap
                Repeater {
                    model: dock.items
                    delegate: Item {
                        id: slot
                        required property var modelData
                        required property int index
                        readonly property bool magnify: Config.dockMagnify
                        readonly property int dist: dock.hovered < 0 || !magnify ? 99 : Math.abs(index - dock.hovered)
                        readonly property bool running: modelData.windows.length > 0
                        readonly property bool isActive: running && !!Bridge.active && modelData.windows.some(w => w.id === Bridge.active.id)
                        readonly property string label: modelData.entry ? modelData.entry.name : (modelData.cls || modelData.key)
                        readonly property string iconSrc: modelData.entry && modelData.entry.icon ? Quickshell.iconPath(modelData.entry.icon, true) : ""
                        property real s: dist === 0 ? 1.55 : dist === 1 ? 1.25 : 1
                        property real m: dist === 0 ? 16 : dist === 1 ? 8 : 0
                        property real lift: dist === 0 ? -4 : dist === 1 ? -2 : 0
                        Behavior on s { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                        Behavior on m { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                        Behavior on lift { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                        width: dock.tile + 2 * m
                        height: dock.tile
                        z: dist === 0 ? 3 : 1

                        Rectangle {
                            id: sq
                            width: dock.tile; height: dock.tile
                            anchors.horizontalCenter: parent.horizontalCenter
                            radius: dock.t.radiusTile
                            color: ma.pressed ? dock.t.track : dock.t.tl
                            border.width: 1; border.color: Qt.rgba(Qt.color(dock.t.acc).r, Qt.color(dock.t.acc).g, Qt.color(dock.t.acc).b, 0.08)
                            transform: [
                                Scale { origin.x: dock.tile / 2; origin.y: dock.tile; xScale: slot.s; yScale: slot.s },
                                Translate { y: slot.lift * slot.s }
                            ]
                            IconImage {
                                anchors.centerIn: parent
                                visible: slot.iconSrc !== ""
                                implicitSize: 34
                                source: slot.iconSrc
                                mipmap: true
                            }
                            Icon {   // pas d'icône : pictogramme au trait de la maquette
                                anchors.centerIn: parent
                                visible: slot.iconSrc === ""
                                name: "apps"; size: 24; color: dock.t.tx
                            }
                        }
                        Rectangle {   // point sous les applis ouvertes
                            visible: slot.running
                            width: slot.isActive ? 12 : 5; height: 5; radius: 3
                            Behavior on width { NumberAnimation { duration: 160 } }
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: dock.tile + 4
                            color: Theme.acc
                            opacity: slot.isActive ? 1 : 0.55
                        }
                        MouseArea {
                            id: ma
                            anchors.fill: parent
                            anchors.topMargin: -14
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                            cursorShape: Qt.PointingHandCursor
                            onContainsMouseChanged: {
                                if (containsMouse) { leave.stop(); dock.hovered = slot.index; tipper.show(sq, slot.label, false) }
                                else { if (dock.hovered === slot.index) hoverOut.restart(); tipper.hide(sq) }
                            }
                            onClicked: (ev) => {
                                tipper.hide(sq)
                                const it = slot.modelData
                                if (ev.button === Qt.RightButton) { menu.openFor(sq, it); return }
                                if (ev.button === Qt.MiddleButton || !slot.running) {
                                    if (it.entry) { it.entry.execute(); bounce.restart() }
                                    return
                                }
                                if (it.windows.length === 1) { Bridge.toggle(it.windows[0].id); return }
                                // plusieurs fenêtres : on passe à la suivante
                                const i = it.windows.findIndex(w => Bridge.active && w.id === Bridge.active.id)
                                Bridge.activate(it.windows[(i + 1) % it.windows.length].id)
                            }
                        }
                        // petit rebond quand on lance une appli
                        SequentialAnimation { id: bounce
                            NumberAnimation { target: slot; property: "lift"; to: -16; duration: 150; easing.type: Easing.OutQuad }
                            NumberAnimation { target: slot; property: "lift"; to: 0; duration: 260; easing.type: Easing.OutBounce } }
                    }
                }
            }
        }
    }
    Timer { id: hoverOut; interval: 90; onTriggered: dock.hovered = -1 }
    Timer { id: leave; interval: 450; onTriggered: if (!area.containsMouse) dock.hovered = -1 }
}
