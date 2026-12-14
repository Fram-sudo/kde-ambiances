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
    WlrLayershell.namespace: "dock"   // KWin le traite comme un panneau : il reste là pendant « Afficher le bureau »
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    readonly property var t: Theme.t
    readonly property int tile: 54
    readonly property int gap: 8
    readonly property real dpr: dock.screen && dock.screen.devicePixelRatio ? dock.screen.devicePixelRatio : 1
    readonly property int iconPx: Math.ceil(34 * 1.55 * dpr)
    property bool menuOpen: false
    // grossissement comme sur macOS : chaque icône grandit selon sa distance à la souris,
    // calculée sur la position « au repos » (pas de va-et-vient quand les icônes s'écartent)
    property real mouseX: -1          // position de la souris, repère de la rangée au repos
    property real hoverK: (area.containsMouse || dock.menuOpen) && dock.shown && Config.dockMagnify ? 1 : 0
    Behavior on hoverK { NumberAnimation { duration: Motion.normal; easing.type: Easing.OutCubic } }
    readonly property real restW: items.length * tile + Math.max(0, items.length - 1) * gap
    function grow(i) {
        if (mouseX < 0 || hoverK === 0) return 0
        const c = i * (tile + gap) + tile / 2
        const d = Math.abs(c - mouseX), R = 2.4 * (tile + gap)
        return d >= R ? 0 : hoverK * (Math.cos(Math.PI * d / R) + 1) / 2
    }
    // lancement par KDE (kstart) : l'appli a sa propre place dans le système, elle ne dépend
    // pas de la coque (si la coque redémarre, tes applis restent ouvertes)
    function launch(e) {
        if (!e) return
        ShellState.ccOpen = false
        Quickshell.execDetached([ShellState.bin + "ambiance-open", e.id, e.id])
    }
    // visible : souris sur le dock ou sur le bord du bas, ou menu ouvert
    // le bord appelle le dock après un court arrêt (un quart de seconde) : pas d'apparition par
    // accident en visant la barre de lecture d'une vidéo en plein écran. Rien pendant un jeu.
    property bool edgeHeld: false
    Timer { id: edgeDwell; interval: 250; onTriggered: dock.edgeHeld = edge.containsMouse }
    Connections { target: edge; function onContainsMouseChanged() { if (edge.containsMouse) edgeDwell.restart(); else { edgeDwell.stop(); dock.edgeHeld = false } } }
    readonly property bool shown: !ShellState.hideForGame && (edgeHeld || area.containsMouse || menuOpen || peek)
    property bool peek: false   // le dock se montre un instant (au déverrouillage)
    Connections { target: Bridge; function onUnlocked() { dock.peek = true; peekOff.restart() } }
    Timer { id: peekOff; interval: 1800; onTriggered: dock.peek = false }
    property real offset: shown ? 0 : pill.height + 24
    Behavior on offset { NumberAnimation { duration: shown ? 220 : 320; easing.type: shown ? Easing.OutCubic : Easing.InOutCubic } }

    // la souris n'est captée que sur le dock (ou la fine bande du bas quand il est caché)
    mask: Region { item: ShellState.hideForGame ? null : (dock.shown ? area : edge) }

    // ------------------------------------------------------------------ liste : épinglées + ouvertes
    function keyOf(w) { return String(w.appId || w.cls || "").toLowerCase().replace(/\.desktop$/, "") }
    function entryFor(id) {
        return DesktopEntries.byId(id) || DesktopEntries.heuristicLookup(id) || null
    }
    readonly property var items: {
        // dépend de la liste des applis : si la coque démarre avant que KDE ait tout indexé,
        // le dock se remplit dès que la liste arrive (avant, il restait vide)
        const apps = DesktopEntries.applications ? DesktopEntries.applications.values : []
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
    DockMenu { id: menu; onVisibleChanged: dock.menuOpen = visible || picker.visible; onPickApps: picker.openOn(pill) }
    AppPicker { id: picker; onVisibleChanged: dock.menuOpen = visible || menu.visible }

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
        onPositionChanged: (m) => { if (!dock.menuOpen) dock.mouseX = m.x - (width - dock.restW) / 2 }

        Item {
            anchors.fill: parent
            transform: Translate { y: dock.offset }

            SoftShadow { target: pill; lift: 1.5 }
            Rectangle {
                id: pill
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 10
                width: row.width + 24
                height: dock.tile + 22
                radius: Math.min(dock.t.radius, height / 2)
                color: Theme.solid
                border.width: 0
            }
            MouseArea {   // clic droit sur le dock, hors icône
                anchors.fill: pill
                acceptedButtons: Qt.RightButton
                onClicked: menu.openForDock(pill)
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
                        readonly property real g: dock.grow(index)
                        readonly property bool running: modelData.windows.length > 0
                        readonly property int nWin: modelData.windows.length
                        readonly property bool isActive: running && !!Bridge.active && modelData.windows.some(w => w.id === Bridge.active.id)
                        readonly property string label: modelData.entry ? modelData.entry.name : (modelData.cls || modelData.key)
                        readonly property string iconSrc: modelData.entry && modelData.entry.icon ? Quickshell.iconPath(modelData.entry.icon, true) : ""
                        readonly property real s: 1 + 0.55 * g
                        property real lift: -6 * g
                        width: dock.tile * s
                        height: dock.tile
                        z: g > 0.5 ? 3 : 1

                        Rectangle {
                            id: sq
                            width: dock.tile; height: dock.tile
                            anchors.horizontalCenter: parent.horizontalCenter
                            radius: dock.t.radiusTile
                            color: ma.pressed ? Qt.tint(Theme.solid, Qt.rgba(Qt.color(dock.t.acc).r, Qt.color(dock.t.acc).g, Qt.color(dock.t.acc).b, 0.26)) : Qt.tint(Theme.solid, Qt.rgba(Qt.color(dock.t.acc).r, Qt.color(dock.t.acc).g, Qt.color(dock.t.acc).b, 0.14))
                            border.width: 0
                            transform: [
                                Scale { origin.x: dock.tile / 2; origin.y: dock.tile; xScale: slot.s; yScale: slot.s },
                                Translate { y: slot.lift + slot.hop }
                            ]
                            // icône chargée à sa taille agrandie maximale × densité de l'écran : nette même
                            // grossie au survol (sinon on étirait un petit carré de 34 px)
                            Image {
                                id: appIcon
                                anchors.centerIn: parent
                                visible: slot.iconSrc !== ""
                                // les icônes KDE prennent la couleur d'accent (dossiers, Dolphin...) : on les
                                // recharge après un changement d'ambiance, sinon on garderait l'ancienne couleur
                                cache: false
                                Connections { target: Theme; function onTChanged() { iconReload.restart() } }
                                Timer { id: iconReload; interval: 1500; onTriggered: { appIcon.source = ""; appIcon.source = Qt.binding(() => slot.iconSrc) } }
                                width: 34; height: 34
                                source: slot.iconSrc
                                sourceSize.width: dock.iconPx; sourceSize.height: dock.iconPx
                                fillMode: Image.PreserveAspectFit
                                smooth: true; mipmap: true
                                asynchronous: false   // icônes KDE : chargées dans le fil principal (KIconLoader plante sinon)
                            }
                            Icon {   // pas d'icône : pictogramme au trait de la maquette
                                anchors.centerIn: parent
                                visible: slot.iconSrc === ""
                                name: "apps"; size: 24; color: dock.t.tx
                            }
                            Rectangle {   // nombre de fenêtres ouvertes, à partir de 2 (en bas à droite, aux couleurs de l'ambiance)
                                visible: slot.nWin >= 2
                                x: parent.width - width + 5; y: parent.height - height + 5
                                width: Math.max(19, nwT.implicitWidth + 10); height: 19; radius: 9.5
                                color: dock.t.tx; border.width: 2; border.color: Theme.solid
                                Text { id: nwT; anchors.centerIn: parent; text: slot.nWin > 9 ? "9+" : slot.nWin; color: dock.t.bg
                                    font.family: dock.t.fontBody; font.pixelSize: 11; font.weight: Font.Bold }
                            }
                        }
                        Rectangle {   // point sous les applis ouvertes
                            visible: slot.running
                            width: slot.isActive ? 12 : 5; height: 5; radius: 3
                            Behavior on width { NumberAnimation { duration: Motion.fast } }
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
                            onContainsMouseChanged: (containsMouse && !dock.menuOpen) ? tipper.show(sq, slot.label + (slot.nWin > 1 ? " · " + Config.tr(slot.nWin + " fenêtres", slot.nWin + " windows") : ""), false) : tipper.hide(sq)
                            // molette : passe d'une fenêtre de l'appli à l'autre
                            onWheel: (w) => {
                                const ws = slot.modelData.windows; if (ws.length < 2) return
                                const i = ws.findIndex(x => Bridge.active && x.id === Bridge.active.id)
                                Bridge.activate(ws[((i < 0 ? 0 : i) + (w.angleDelta.y < 0 ? 1 : -1) + ws.length) % ws.length].id)
                            }
                            onClicked: (ev) => {
                                tipper.hide(sq)
                                if (ev.button !== Qt.RightButton) ShellState.ccOpen = false
                                const it = slot.modelData
                                if (ev.button === Qt.RightButton) { tipper.hide(sq); menu.openFor(sq, it); return }
                                if (ev.button === Qt.MiddleButton || !slot.running) {
                                    if (it.entry) { dock.launch(it.entry); bounce.restart() }
                                    return
                                }
                                if (it.windows.length === 1) { Bridge.toggle(it.windows[0].id); return }
                                // plusieurs fenêtres : la liste, pour choisir
                                menu.openWindows(sq, it)
                            }
                        }
                        // petit rebond quand on lance une appli
                        property real hop: 0
                        SequentialAnimation { id: bounce
                            NumberAnimation { target: slot; property: "hop"; to: -16; duration: Motion.fast; easing.type: Easing.OutQuad }
                            NumberAnimation { target: slot; property: "hop"; to: 0; duration: Motion.normal; easing.type: Easing.OutBounce } }
                    }
                }
            }
        }
    }
}
