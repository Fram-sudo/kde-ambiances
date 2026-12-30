// Dock. Les icônes grossissent sous la souris et se rangent où on veut (on en attrape une et on la
// glisse). Caché sous le bord de l'écran par défaut, ou toujours affiché (réglages > Pastilles et dock).
// La souris n'est prise que sur la pastille et les icônes dessinées, jamais autour.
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
    implicitHeight: 190
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "dock"   // KWin le traite comme un panneau : il reste là pendant « Afficher le bureau »
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    BackgroundEffect.blurRegion: Config.glass && offset < pill.height ? blurs : null
    Region { id: blurs; x: pill.x; y: pill.y + dock.offset; width: pill.width; height: pill.height; radius: pill.radius }

    readonly property var t: Theme.t
    readonly property real tile: 54
    readonly property real gap: 11
    readonly property real sepW: 16
    readonly property real pillH: 82
    readonly property real midY: height - 12 - pillH / 2     // milieu du dock : les icônes y sont centrées au repos
    readonly property real baseY: midY + tile / 2            // bas des icônes au repos
    function rise(s) { return Math.max(0, s - 1) / 0.52 * 16 }   // au survol elles grossissent et montent : elles ressortent du dock
    readonly property real dpr: dock.screen && dock.screen.devicePixelRatio ? dock.screen.devicePixelRatio : 1
    property bool menuOpen: false

    // ------------------------------------------------------------------ montrer, cacher
    readonly property bool stay: Config.keepD && !ShellState.fullscreenActive
    property bool edgeHeld: false
    Timer { id: edgeDwell; interval: 200; onTriggered: dock.edgeHeld = edge.containsMouse }
    Connections { target: edge; function onContainsMouseChanged() { if (edge.containsMouse) edgeDwell.restart(); else { edgeDwell.stop(); dock.edgeHeld = false } } }
    readonly property bool over: area.containsMouse && !ghost
    property bool linger: false
    onOverChanged: if (over) { linger = true; lingerT.stop() } else lingerT.restart()
    Timer { id: lingerT; interval: 450; onTriggered: dock.linger = false }
    readonly property bool shown: !ShellState.hideForGame && !Bridge.locked && (stay || edgeHeld || over || linger || menuOpen || peek || dragKey !== "")
    property bool peek: false   // le dock se montre un instant (au déverrouillage)
    Connections { target: Bridge; function onUnlocked() { dock.peek = true; peekOff.restart() } }
    Timer { id: peekOff; interval: 1800; onTriggered: dock.peek = false }
    property real offset: shown ? 0 : pill.height + 30
    Behavior on offset { NumberAnimation { duration: Motion.reduced ? 1 : shown ? 240 : 320; easing.type: shown ? Easing.OutCubic : Easing.InOutCubic } }
    // la souris est-elle vraiment encore là ? Une sortie très rapide peut ne pas être signalée à la
    // fenêtre : on demande sa place à KWin tant que le dock est retenu par le survol.
    property bool ghost: false
    Timer { interval: 1000; repeat: true; running: area.containsMouse && !dock.stay && !dock.ghost; onTriggered: Bridge.askCursor() }
    Connections { target: Bridge; function onCursorAt(x, y, w, h, o) {
        if (!area.containsMouse || dock.menuOpen || dock.dragKey) return
        if ((o && dock.screen && dock.screen.name && o !== dock.screen.name) || y < h - 130 || Math.abs(x - w / 2) > pill.width / 2 + 60) dock.ghost = true } }

    // ------------------------------------------------------------------ liste : épinglées + ouvertes
    function keyOf(w) { return String(w.appId || w.cls || "").toLowerCase().replace(/\.desktop$/, "") }
    function entryFor(id) { return DesktopEntries.byId(id) || DesktopEntries.heuristicLookup(id) || null }
    readonly property var items: {
        // dépend de la liste des applis : si la coque démarre avant que KDE ait tout indexé,
        // le dock se remplit dès que la liste arrive
        const apps = DesktopEntries.applications ? DesktopEntries.applications.values : []
        const out = [], seen = {}
        for (const id of Config.launchers) {
            const e = entryFor(id)
            if (!e) continue          // appli épinglée mais pas installée : on ne l'affiche pas
            const k = e.id.toLowerCase()
            if (seen[k]) continue
            seen[k] = true
            out.push({ key: k, entry: e, pinned: true, windows: [], id: id })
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
    readonly property var byKey: { const o = {}; items.forEach(i => o[i.key] = i); return o }
    // ordre affiché ; pendant un glissé, l'ordre provisoire
    property var dragOrder: null      // { keys, pins }
    readonly property var keys: dragOrder ? dragOrder.keys : items.map(i => i.key)
    readonly property int nPins: dragOrder ? dragOrder.pins : items.filter(i => i.pinned).length
    readonly property bool hasSep: nPins > 0 && nPins < keys.length
    ScriptModel { id: keyModel; values: dock.keys.slice().sort() }   // les icônes ne sont jamais recréées : seule leur place change

    // ------------------------------------------------------------------ places et grossissement
    property real mouseX: -1
    property real hoverK: (over || menuOpen) && shown && Config.dockMagnify && !dragKey ? 1 : 0
    Behavior on hoverK { NumberAnimation { duration: Motion.normal; easing.type: Easing.OutCubic } }
    readonly property real restW: keys.length * tile + Math.max(0, keys.length - 1) * gap + (hasSep ? sepW : 0)
    function restC(i) { return (width - restW) / 2 + i * (tile + gap) + (hasSep && i >= nPins ? sepW : 0) + tile / 2 }
    readonly property var scales: keys.map((k, i) => {
        if (hoverK === 0 || mouseX < 0) return 1
        const d = Math.abs(restC(i) - mouseX), R = 2.5 * (tile + gap)
        return d >= R ? 1 : 1 + 0.52 * hoverK * (Math.cos(Math.PI * d / R) + 1) / 2
    })
    readonly property real rowW: scales.reduce((a, s) => a + s * tile, 0) + Math.max(0, keys.length - 1) * gap + (hasSep ? sepW : 0)
    readonly property var centers: {
        const c = []; let x = (width - rowW) / 2
        scales.forEach((s, i) => { if (hasSep && i === nPins) x += sepW; c.push(x + s * tile / 2); x += s * tile + gap })
        return c
    }

    // ------------------------------------------------------------------ ranger à la souris
    property string dragKey: ""
    property real dragX: 0
    property real dragY: 0
    function dragBegin(key, x, y) { dragOrder = { keys: keys.slice(), pins: nPins }; dragKey = key; dragX = x; dragY = y }
    function dragMove(x, y) {
        dragX = x; dragY = Math.min(0, y)
        const ks = dragOrder.keys.slice(), i = ks.indexOf(dragKey)
        let j = i
        for (let n = 0; n < ks.length; n++) if (n !== i && Math.abs(restC(n) - x) < tile * 0.55) { j = n; break }
        // une appli seulement ouverte, posée parmi les épinglées, le devient
        let pins = dragOrder.pins
        if (j === i) return
        ks.splice(i, 1); ks.splice(j, 0, dragKey)
        if (i >= pins && j < pins) pins++
        else if (i < pins && j >= pins) { ks.splice(j, 1); ks.splice(pins - 1, 0, dragKey) }   // une épinglée reste parmi les épinglées
        dragOrder = { keys: ks, pins: pins }
    }
    function dragEnd() {
        const o = dragOrder
        if (o) {
            const ids = o.keys.slice(0, o.pins).map(k => { const it = byKey[k]; return it ? (it.id || (it.entry ? it.entry.id : it.key)) : k })
            const gone = Config.launchers.filter(id => !entryFor(id))      // épinglées mais pas installées : on les garde en réserve
            Config.launchers = ids.concat(gone)
        }
        dragKey = ""; dragOrder = null
    }
    function launch(e) {
        if (!e) return
        ShellState.ccOpen = false
        Quickshell.execDetached([ShellState.bin + "ambiance-open", e.id, e.id])
    }

    // ------------------------------------------------------------------ zones de la souris
    readonly property real maxS: scales.reduce((a, s) => Math.max(a, s), 1)
    mask: Region { item: ShellState.hideForGame ? null : dock.shown ? (dock.dragKey ? area : pillZone) : edge
        Region { item: dock.shown && dock.maxS > 1.02 ? bulge : null } }
    Item { id: bulge; x: Math.max(pill.x, dock.mouseX - 90); width: Math.min(180, pill.width); y: dock.baseY - dock.tile * dock.maxS - dock.rise(dock.maxS) - 6; height: dock.height - y }
    Item { id: pillZone; x: pill.x - 6; y: pill.y - 6; width: pill.width + 12; height: dock.height - y }

    DockMenu { id: menu; onVisibleChanged: dock.menuOpen = visible || picker.visible || wins.visible; onPickApps: picker.openOn(pill) }
    AppPicker { id: picker; onVisibleChanged: dock.menuOpen = visible || menu.visible || wins.visible }
    WinList { id: wins; property string key: ""; app: key ? dock.byKey[key] || null : null; onVisibleChanged: dock.menuOpen = visible || menu.visible || picker.visible; onLaunch: (e) => dock.launch(e) }
    Connections { target: ShellState; function onHideAllRequested() { menu.visible = false; picker.visible = false; wins.visible = false; dock.linger = false } }

    MouseArea {   // bande invisible tout en bas : y toucher fait remonter le dock
        id: edge
        anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter
        width: pill.width + 40; height: 3; hoverEnabled: true
        onEntered: dock.ghost = false
    }
    MouseArea {
        id: area
        anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.NoButton
        onEntered: dock.ghost = false
        onPositionChanged: (m) => { if (dock.ghost) dock.ghost = false; if (!dock.menuOpen) dock.mouseX = m.x }

        Item {
            id: stage
            anchors.fill: parent
            transform: Translate { y: dock.offset }
            SoftShadow { target: pill; lift: 1.4 }
            Glass {
                id: pill
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom; anchors.bottomMargin: 12
                width: dock.rowW + 30; height: dock.pillH
                radius: Theme.rd
            }
            MouseArea { anchors.fill: pill; acceptedButtons: Qt.RightButton; onClicked: menu.openForDock(pill) }
            Rectangle {   // entre les épinglées et celles qui sont seulement ouvertes
                visible: dock.hasSep; width: 1; height: 40; color: dock.t.track; y: pill.y + (pill.height - height) / 2
                x: dock.hasSep && dock.centers.length > dock.nPins ? dock.centers[dock.nPins] - dock.scales[dock.nPins] * dock.tile / 2 - (dock.gap + dock.sepW) / 2 : 0
            }
            Repeater {
                model: keyModel
                delegate: Item {
                    id: slot
                    required property string modelData
                    readonly property var it: dock.byKey[modelData] || ({ windows: [], key: modelData })
                    readonly property int pos: dock.keys.indexOf(modelData)
                    readonly property bool held: dock.dragKey === modelData
                    readonly property int nWin: it.windows.length
                    readonly property bool running: nWin > 0
                    readonly property bool isActive: running && !!Bridge.active && it.windows.some(w => w.id === Bridge.active.id)
                    readonly property string label: it.entry ? it.entry.name : (it.cls || it.key)
                    readonly property string tag: label + (nWin > 1 ? " · " + Config.tr(nWin + " fenêtres", nWin + " windows") : "")
                    readonly property string iconSrc: it.entry && it.entry.icon ? Quickshell.iconPath(it.entry.icon, true) : ""
                    readonly property real s: held ? 1.16 : pos >= 0 ? dock.scales[pos] : 1
                    // quand l'ordre change, l'icône glisse jusqu'à sa nouvelle place
                    readonly property real place: pos >= 0 ? dock.centers[pos] : 0
                    property int lastPos: -1
                    property real slide: 0
                    onPosChanged: { if (lastPos >= 0 && pos >= 0 && lastPos !== pos && !held) { slideA.stop(); slide = (lastPos - pos) * (dock.tile + dock.gap); slideA.restart() } lastPos = pos }
                    Component.onCompleted: lastPos = pos
                    NumberAnimation { id: slideA; target: slot; property: "slide"; to: 0; duration: Motion.normal; easing.type: Easing.OutCubic }
                    property real drop: 0                 // retour à sa place après un glissé
                    NumberAnimation { id: dropA; target: slot; property: "drop"; to: 0; duration: Motion.normal; easing.type: Easing.OutCubic }
                    width: dock.tile * s; height: dock.tile * s
                    x: (held ? dock.dragX : place + slide + drop) - width / 2
                    y: dock.baseY - height + (held ? dock.dragY : -dock.rise(s)) + hop
                    z: held ? 10 : s > 1.3 ? 3 : 1
                    Behavior on height { enabled: slot.held; NumberAnimation { duration: Motion.fast } }

                    Item { id: perch; width: parent.width; y: (Config.dockMagnify ? dock.baseY - dock.tile * 1.52 - dock.rise(1.52) : pill.y) - slot.y; height: slot.height - y }     // les menus s'ouvrent au-dessus du dock, et de l'icône quand elle ressort
                    Image {
                        id: appIcon
                        anchors.fill: parent
                        visible: slot.iconSrc !== ""
                        // les icônes KDE prennent la couleur d'accent : rechargées après un changement d'ambiance
                        cache: false
                        Connections { target: Theme; function onTChanged() { iconReload.restart() } }
                        Timer { id: iconReload; interval: 1500; onTriggered: { appIcon.source = ""; appIcon.source = Qt.binding(() => slot.iconSrc) } }
                        source: slot.iconSrc
                        sourceSize: Qt.size(Math.ceil(dock.tile * 1.55 * dock.dpr), Math.ceil(dock.tile * 1.55 * dock.dpr))   // nette même grossie
                        fillMode: Image.PreserveAspectFit; smooth: true; mipmap: true
                        opacity: slot.running || ma.containsMouse ? 1 : 0.93
                        asynchronous: false   // icônes KDE : chargées dans le fil principal (KIconLoader plante sinon)
                    }
                    Rectangle { anchors.fill: parent; anchors.margins: 4; visible: slot.iconSrc === ""; radius: 14 * slot.s; color: dock.t.surf
                        Icon { anchors.centerIn: parent; name: "apps"; size: 24 * slot.s; color: dock.t.tx } }
                    Rectangle {   // nombre de fenêtres ouvertes, à partir de 2
                        visible: slot.nWin >= 2
                        x: parent.width - width + 5; y: parent.height - height + 4
                        width: Math.max(21, nwT.implicitWidth + 11); height: 21; radius: 10.5
                        color: dock.t.tx; border.width: 2; border.color: Theme.solid
                        Text { id: nwT; anchors.centerIn: parent; text: slot.nWin > 9 ? "9+" : slot.nWin; color: dock.t.bg; font.family: dock.t.fontBody; font.pixelSize: 11; font.weight: Font.ExtraBold }
                    }
                    MouseArea {
                        id: ma
                        anchors.fill: parent; anchors.margins: -dock.gap / 2
                        hoverEnabled: true; preventStealing: true
                        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                        cursorShape: dock.dragKey ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                        property real px; property real py; property bool moved: false
                        onContainsMouseChanged: (containsMouse && !dock.menuOpen && !dock.dragKey) ? nameTag.show(slot) : nameTag.hide(slot)
                        onPressed: (m) => { const p = mapToItem(stage, m.x, m.y); px = p.x; py = p.y; moved = false }
                        onPositionChanged: (m) => {
                            if (!pressed || !(pressedButtons & Qt.LeftButton)) return
                            const p = mapToItem(stage, m.x, m.y)
                            if (!moved && Math.hypot(p.x - px, p.y - py) > 8) { moved = true; nameTag.hide(slot); dock.dragBegin(slot.modelData, p.x, 0) }
                            if (moved) dock.dragMove(p.x, p.y - py)
                        }
                        function finish() { if (!moved) return; const dx = dock.dragX; dock.dragEnd(); slot.drop = dx - slot.place; dropA.restart() }
                        onReleased: finish()
                        onCanceled: { finish(); moved = false }
                        // molette : passe d'une fenêtre de l'appli à l'autre
                        onWheel: (w) => {
                            const ws = slot.it.windows; if (ws.length < 2) return
                            const i = ws.findIndex(x => Bridge.active && x.id === Bridge.active.id)
                            Bridge.activate(ws[((i < 0 ? 0 : i) + (w.angleDelta.y < 0 ? 1 : -1) + ws.length) % ws.length].id)
                        }
                        onClicked: (ev) => {
                            if (moved) { moved = false; return }
                            nameTag.hide(slot)
                            const it = slot.it
                            if (ev.button === Qt.RightButton) { menu.openFor(perch, it); return }
                            ShellState.ccOpen = false
                            if (ev.button === Qt.MiddleButton || !slot.running) { if (it.entry) { dock.launch(it.entry); bounce.restart() } return }
                            if (it.windows.length === 1) { Bridge.toggle(it.windows[0].id); return }
                            wins.key = slot.modelData; wins.openOn(perch)      // plusieurs fenêtres : la liste, pour choisir
                        }
                    }
                    property real hop: 0                  // petit rebond quand on lance une appli
                    SequentialAnimation { id: bounce
                        NumberAnimation { target: slot; property: "hop"; to: -20; duration: Motion.fast; easing.type: Easing.OutQuad }
                        NumberAnimation { target: slot; property: "hop"; to: 0; duration: Motion.slow; easing.type: Easing.OutBounce } }
                }
            }
            Repeater {   // sous les applis ouvertes : un point, une barre pour celle qui est devant
                model: keyModel
                delegate: Rectangle {
                    required property string modelData
                    readonly property var it: dock.byKey[modelData] || ({ windows: [] })
                    readonly property int pos: dock.keys.indexOf(modelData)
                    readonly property bool act: !!Bridge.active && it.windows.some(w => w.id === Bridge.active.id)
                    visible: it.windows.length > 0 && pos >= 0
                    width: act ? 17 : 5; height: 5; radius: 2.5; color: act ? Theme.acc : dock.t.mu
                    Behavior on width { NumberAnimation { duration: Motion.normal; easing.type: Easing.OutBack } }
                    x: (dock.dragKey === modelData ? dock.dragX : pos >= 0 ? dock.centers[pos] : 0) - width / 2; y: pill.y + pill.height - 9
                }
            }
            Glass {   // nom de l'appli : dessiné dans le dock, accroché à l'icône, il suit chacun de ses mouvements
                id: nameTag
                property Item on: null                // icône suivie
                property bool up: false
                property real slide: 0                // d'une icône à sa voisine, il glisse au lieu de sauter
                function show(s) {
                    const was = opacity > 0.05 && on ? x + width / 2 : NaN
                    slideN.stop(); on = s; slide = 0
                    if (!isNaN(was)) { slide = was - (s.x + s.width / 2); slideN.restart() }
                    up = true
                }
                function hide(s) { if (on === s) up = false }
                NumberAnimation { id: slideN; target: nameTag; property: "slide"; to: 0; duration: Motion.fast; easing.type: Easing.OutCubic }
                z: 20
                visible: opacity > 0 && !!on
                opacity: up && dock.shown && !dock.menuOpen ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Motion.fast } }
                width: tagT.implicitWidth + 20; height: tagT.implicitHeight + 13; radius: 11; color: Theme.solid
                x: on ? on.x + on.width / 2 + slide - width / 2 : 0
                y: (on ? Math.min(pill.y, on.y) : pill.y) - height - 8
                Text { id: tagT; anchors.centerIn: parent; text: nameTag.on ? nameTag.on.tag : ""; color: dock.t.tx; font.family: dock.t.fontBody; font.pixelSize: 13; font.weight: Font.DemiBold }
            }
        }
    }
}
