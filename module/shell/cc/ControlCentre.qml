// Centre de contrôle : en-tête (pages, dispositions, ambiances, réglages, édition),
// grille de tuiles sur 6 colonnes, catalogue, réglages, menus contextuels, infobulles.
import QtQuick
import QtQuick.Shapes
import "../components"
import "../Ambiances.js" as Amb
import ".."
import "Tiles.js" as Tiles

Item {
    id: ctl

    // --------------------------------------------------------------- liens avec Plasma (voir main.qml)
    property var backend                      // run(cmd, cb), spawn(cmd), config, saveConfig(key, value)
    property bool expanded: true
    // les tuiles ne sont créées qu'à la première ouverture : la coque démarre plus vite et plus légère
    property bool everOpened: false
    onExpandedChanged: { if (expanded) everOpened = true; else { toastTimer.stop(); toastText = ""; toastUndo = null } }
    signal requestClose()

    // --------------------------------------------------------------- état
    readonly property string ambianceId: Theme.id
    readonly property string mode: ShellState.mode
    property var modesCfg: ({})
    property var hw: ({})
    property bool agendaConfigured: false
    property string page: "home"
    property var pageRequest: null
    onPageRequestChanged: if (pageRequest && pageRequest.page) { page = pageRequest.page; settingsOpen = false; edit = false }
    property bool edit: false
    property bool catalogOpen: false
    property bool settingsOpen: false
    property bool clocksOpen: false
    property string settingsTab: "gen"
    property var store: ({})
    property int dataRev: 0

    readonly property bool fr: Config.fr
    readonly property bool h12: backend ? !!backend.config.use12h : false
    readonly property int accInt: backend ? (backend.config.accentIntensity || 100) : 100
    function tr(f, e) { return fr ? f : e }

    readonly property string helperPath: 'ambiance-helper'
    function helper(args, cb) {
        backend.run(helperPath + " " + args, function (out) {
            let o = null
            try { o = JSON.parse(out) } catch (e) { o = null }
            if (cb) cb(o)
        })
    }
    function sh(cmd) { backend.spawn(cmd) }
    function open(cmd) { ShellState.openCmd(cmd) }      // ouvre une fenêtre : ferme le centre d'abord
    function openApp(id, fb) { ShellState.openApp(id, fb) }
    function q(s) { return "'" + String(s).replace(/'/g, "'\\''") + "'" }

    // --------------------------------------------------------------- thème (avec intensité de l'accent)
    function hexToRgb(c) { const s = String(c).replace("#", ""); const o = s.length === 8 ? 2 : 0; return [parseInt(s.substr(o, 2), 16), parseInt(s.substr(o + 2, 2), 16), parseInt(s.substr(o + 4, 2), 16)] }
    function mix(a, b, k) { const A = hexToRgb(a), B = hexToRgb(b); return Qt.rgba((A[0] * k + B[0] * (1 - k)) / 255, (A[1] * k + B[1] * (1 - k)) / 255, (A[2] * k + B[2] * (1 - k)) / 255, 1) }
    readonly property var t: {
        const base = ambianceId === Theme.id ? Theme.t : Amb.byId(ambianceId)   // Theme.t : avec la version sombre si choisie
        const o = Object.assign({}, base)
        o.acc = mix(base.acc, base.mu, 0.35 + 0.65 * accInt / 100)
        return o
    }

    // fonds réels (opaques) sous les listes : pour les fondus de défilement
    readonly property color panelBg: Theme.solid
    readonly property color tileBg: Qt.tint(Theme.solid, t.tl)

    // --------------------------------------------------------------- données persistées (dispositions, tâches...)
    function loadData() {
        let d = {}
        try { d = JSON.parse(backend.config.dataJson || "{}") } catch (e) { d = {} }
        if (!d.sets) {
            d.sets = { base: Tiles.defaultPages(), def: Tiles.defaultPages(), game: Tiles.gamePages(), work: Tiles.workPages() }
            d.lays = [{ id: "def", name: tr("Défaut", "Default"), mode: "none" }, { id: "game", name: tr("Jeu", "Gaming"), mode: "jeu" }, { id: "work", name: tr("Travail", "Work"), mode: "travail" }]
            d.laySel = "def"
        }
        // mise à jour : l'ancienne page Audio (sortie sur une seule ligne) passe à la nouvelle liste des sorties
        for (const k in d.sets) {
            const a = d.sets[k] && d.sets[k].audio
            if (a && JSON.stringify(a.map(t => [t.id, t.cs, t.rs])) === JSON.stringify([["mixer", 3, 3], ["output", 3, 1], ["mic", 3, 2]]))
                d.sets[k].audio = Tiles.defaultPages().audio
        }
        d.tasks = d.tasks || []
        d.notes = d.notes || ""
        d.clocks = d.clocks || [["Paris", "Europe/Paris"], ["Tokyo", "Asia/Tokyo"], ["New York", "America/New_York"], ["Bamako", "Africa/Bamako"]]
        d.rss = d.rss || "https://www.lemonde.fr/rss/une.xml"
        d.photo = d.photo || ""
        store = d
        dataRev++
    }
    function saveData() { dataRev++; if (Config.loaded) backend.saveConfig("dataJson", JSON.stringify(store)) }
    // les dispositions et le contenu des tuiles sont relus une fois le fichier de réglages chargé
    // (avant, c'étaient les valeurs par défaut, et la première modification les écrasait)
    Component.onCompleted: { loadData(); refreshState() }
    Connections { target: Config; function onLoadedChanged() { if (Config.loaded) ctl.loadData() } }

    // --------------------------------------------------------------- disposition active
    readonly property string layoutId: {
        dataRev
        const lays = store.lays || []
        if (!lays.length) return "base"
        const linked = lays.find(l => l.mode && l.mode !== "none" && l.mode === mode)
        if (linked) return linked.id
        return lays.find(l => l.id === store.laySel) ? store.laySel : lays[0].id
    }
    readonly property var pageList: {
        dataRev
        const set = (store.sets || {})[layoutId] || Tiles.defaultPages()
        return set[page] || []
    }
    // tuiles visibles de la page (idx = place dans pageList). L'ordre ne change jamais pendant
    // l'édition : les délégués restent les mêmes, seules leurs cases bougent.
    readonly property var tileList: pageList.map((x, i) => ({ id: x.id, cs: x.cs, rs: x.rs, col: x.col, row: x.row, idx: i })).filter(x => Tiles.sizes[x.id] && Tiles.available(x.id, hw))
    property var drag: null      // { idx, col, row, x, y } : tuile en train d'être déplacée
    property var sizing: null    // { idx, cs, rs } : tuile en train d'être redimensionnée
    // disposition affichée : celle de la page, avec l'aperçu du geste en cours (les autres tuiles s'écartent)
    readonly property var layoutNow: {
        const l = tileList.map(t => drag && drag.idx === t.idx ? Object.assign({}, t, { col: drag.col, row: drag.row })
                                  : sizing && sizing.idx === t.idx ? Object.assign({}, t, { cs: sizing.cs, rs: sizing.rs }) : t)
        const res = Tiles.place(l, drag ? drag.idx : sizing ? sizing.idx : -1)
        const by = {}
        l.forEach((t, i) => { by[t.idx] = { col: res.pos[i].col, row: res.pos[i].row, cs: t.cs, rs: t.rs } })
        return { by: by, rows: res.rows }
    }
    function setPage(list) {
        const set = store.sets[layoutId] || Tiles.defaultPages()
        set[page] = list
        store.sets[layoutId] = set
        saveData()
    }

    // --------------------------------------------------------------- état système (ambiance, mode, matériel)
    function refreshState() {
        helper("state", function (o) {
            if (!o) return
            if (JSON.stringify(o.modes || {}) !== JSON.stringify(modesCfg)) modesCfg = o.modes || {}
            if (JSON.stringify(o.hardware || {}) !== JSON.stringify(hw)) hw = o.hardware || {}
            agendaConfigured = !!o.agendaConfigured
        })
    }
    Timer { interval: 5000; repeat: true; running: ctl.expanded; triggeredOnStart: true; onTriggered: ctl.refreshState() }

    // mesures système partagées par les tuiles (null si le module KDE manque)
    Loader { id: sensorsLoader; active: ctl.expanded; source: "SensorsHub.qml" }
    readonly property var stats: sensorsLoader.status === Loader.Ready ? sensorsLoader.item : null
    // événements de l'agenda (iCal), partagés par Calendrier et Aujourd'hui
    property var events: []
    Timer { interval: 600000; repeat: true; running: ctl.expanded && ctl.agendaConfigured; triggeredOnStart: true
        onTriggered: ctl.helper("ics", o => { if (o && o.events) ctl.events = o.events }) }
    function fmtBytes(b, perSec) {
        // unités binaires (1 Kio = 1024 o) : les mêmes chiffres et les mêmes noms que Dolphin et le Moniteur système
        const u = ctl.fr ? ["o", "Kio", "Mio", "Gio", "Tio"] : ["B", "KiB", "MiB", "GiB", "TiB"]
        let i = 0; while (b >= 1024 && i < 4) { b /= 1024; i++ }
        return (i >= 2 ? b.toFixed(1) : Math.round(b)).toString().replace(".", ctl.fr ? "," : ".") + " " + u[i] + (perSec ? "/s" : "")
    }

    function setAmbiance(id) { Theme.apply(id) }
    function setMode(m) { ShellState.setMode(m) }
    property int nowTick: 0
    Timer { interval: 1000; repeat: true; running: true; onTriggered: ctl.nowTick++ }

    // --------------------------------------------------------------- horloges du monde
    // l'heure de chaque fuseau vient du système (décalage UTC, heure d'été comprise), relu toutes les 10 min
    property var tzOff: ({})
    function refreshTz(extra) {
        const zones = (store.clocks || []).map(c => c[1]).concat(extra || [])
        if (!zones.length) return
        helper("tz " + zones.map(q).join(" "), o => { if (o) tzOff = Object.assign({}, tzOff, o) })
    }
    Timer { interval: 600000; repeat: true; running: true; triggeredOnStart: true; onTriggered: ctl.refreshTz() }
    function timeIn(tz) {
        nowTick
        const off = tzOff[tz]
        if (off === undefined) return "--:--"
        const d = new Date(Date.now() + off * 60000)
        const h = d.getUTCHours(), m = String(d.getUTCMinutes()).padStart(2, "0")
        return h12 ? ((h % 12) || 12) + ":" + m + (h < 12 ? " AM" : " PM") : String(h).padStart(2, "0") + ":" + m
    }
    function setClocks(list) { store.clocks = list.slice(0, 6); saveData(); refreshTz() }

    // --------------------------------------------------------------- infobulles (0,6 s, puis immédiates d'un bouton à l'autre)
    property var tipItem: null
    property string tipText: ""
    property real lastTipHide: 0
    function showTip(item, text) {
        tipItem = item; tipText = text
        if (tip.visible || Date.now() - lastTipHide < 350) { tip.place(); tip.visible = true } else tipTimer.restart()
    }
    function hideTip(item) { if (tipItem === item) { tipTimer.stop(); if (tip.visible) lastTipHide = Date.now(); tip.visible = false; tipItem = null } }
    Timer { id: tipTimer; interval: 600; onTriggered: { if (ctl.tipItem) { tip.place(); tip.visible = true } } }

    // --------------------------------------------------------------- menus contextuels
    function openMenu(items, item, x, y) {
        if (!items || !items.length) return
        tip.visible = false
        const p = item.mapToItem(ctl, x, y)
        menu.items = items
        menu.open(p.x, p.y)
    }
    // à la fermeture du centre : rien ne doit rester ouvert pour la fois suivante
    function dismissPopups() { menu.visible = false; tipTimer.stop(); tip.visible = false; tipItem = null; confirmBox.visible = false }
    function confirm(text, action) { confirmBox.ask = false; confirmBox.text = text; confirmBox.action = action; confirmBox.visible = true }
    // demande un mot de passe (Wi-Fi...) : action(motDePasse)
    function askPassword(text, action) { confirmBox.ask = true; pwField.text = ""; confirmBox.text = text; confirmBox.action = action; confirmBox.visible = true; pwField.forceActiveFocus() }

    implicitWidth: 1000
    implicitHeight: Math.min(826, 16 + header.height + 12 + gridArea.contentHeight + 16)
    width: implicitWidth
    height: implicitHeight

    // --------------------------------------------------------------- en-tête
    Item {
        id: header
        x: 16; y: 16
        width: parent.width - 32
        height: 38
      Row {
        id: leftPart
        spacing: 8

        Rectangle {   // pages
            height: 38; width: pagesRow.width + 8; radius: 19; color: ctl.t.tl
            Row {
                id: pagesRow
                anchors.centerIn: parent
                spacing: 4
                Repeater {
                    id: pageTabs
                    model: [["home", "home", "Accueil", "Home"], ["agenda", "calendar", "Agenda", "Agenda"], ["audio", "headphones", "Audio", "Audio"], ["sys", "gauge", "Système", "System"], ["apps", "apps", "Applis", "Apps"]]
                    delegate: IconButton {
                        required property var modelData
                        cc: ctl; size: 30; round: true; icon: modelData[1]
                        width: 38
                        active: ctl.page === modelData[0]
                        bg: active ? ctl.t.acc : "transparent"
                        fg: active ? ctl.t.af : ctl.t.mu
                        tip: ctl.tr(modelData[2], modelData[3])
                        onClicked: { ctl.page = modelData[0]; ctl.catalogOpen = false }
                    }
                }
            }
        }
        Rectangle {   // dispositions
            visible: (ctl.store.lays || []).length > 0
            height: 38; width: laysRow.width + 10; radius: 19; color: ctl.t.tl
            Row {
                id: laysRow
                anchors.centerIn: parent
                spacing: 3
                Icon { name: "grid"; size: 15; color: ctl.t.acc; anchors.verticalCenter: parent.verticalCenter; width: 22 }
                Repeater {
                    model: { ctl.dataRev; return ctl.store.lays || [] }
                    delegate: Chip {
                        required property var modelData
                        cc: ctl; h: 26
                        text: modelData.name
                        icon: modelData.mode && modelData.mode !== "none" ? "zap" : ""
                        active: ctl.layoutId === modelData.id
                        tip: modelData.mode && modelData.mode !== "none" ? ctl.tr("Liée au mode ", "Linked to mode ") + ctl.modeName(modelData.mode) : ""
                        onClicked: { ctl.store.laySel = modelData.id; ctl.saveData() }
                    }
                }
            }
        }
      }
        Row {
            id: rightPart
            anchors.right: parent.right
            spacing: 8
            Rectangle {   // ambiances
                height: 38; width: dots.width + 18; radius: 19; color: ctl.t.tl
                Row {
                    id: dots
                    anchors.centerIn: parent
                    spacing: 6
                    // claires à gauche, sombres à droite, un petit trait entre les deux
                    Repeater { model: Amb.list.filter(a => a.light); delegate: AmbianceDot {
                        id: dot
                        required property var modelData
                        amb: modelData
                        active: ctl.ambianceId === modelData.id
                        ring: ctl.t.acc
                        edge: Qt.rgba(Qt.color(ctl.t.tx).r, Qt.color(ctl.t.tx).g, Qt.color(ctl.t.tx).b, 0.22)
                        onClicked: ctl.setAmbiance(modelData.id)
                        onHovered: (on) => { if (on) ctl.showTip(dot, modelData.name); else ctl.hideTip(dot) }
                    } }
                    Rectangle { width: 1; height: 16; anchors.verticalCenter: parent.verticalCenter; color: ctl.t.mu; opacity: 0.35 }
                    Repeater { model: Amb.list.filter(a => !a.light); delegate: AmbianceDot {
                        id: dot2
                        required property var modelData
                        amb: modelData
                        active: ctl.ambianceId === modelData.id
                        ring: ctl.t.acc
                        edge: Qt.rgba(Qt.color(ctl.t.tx).r, Qt.color(ctl.t.tx).g, Qt.color(ctl.t.tx).b, 0.22)
                        onClicked: ctl.setAmbiance(modelData.id)
                        onHovered: (on) => { if (on) ctl.showTip(dot2, modelData.name); else ctl.hideTip(dot2) }
                    } }
                }
            }
            // ambiance claire : version claire ou sombre (même fond d'écran), retenue pour chaque ambiance
            IconButton { visible: Theme.hasDark; cc: ctl; size: 38; round: true; icon: Theme.isDark ? "moon" : "sun"; bg: ctl.t.tl
                tip: Theme.isDark ? ctl.tr("Version sombre · cliquer pour la version claire", "Dark version · click for the light one")
                                  : ctl.tr("Version claire · cliquer pour la version sombre (même fond d'écran)", "Light version · click for the dark one (same wallpaper)")
                onClicked: Theme.setDark(!Theme.isDark) }
            IconButton { cc: ctl; size: 38; round: true; icon: "gear"; bg: ctl.t.tl; tip: ctl.tr("Réglages", "Settings"); active: ctl.settingsOpen; onClicked: { ctl.settingsOpen = !ctl.settingsOpen; ctl.catalogOpen = false } }
            Chip { visible: ctl.edit; cc: ctl; h: 38; text: ctl.tr("Terminé", "Done"); active: true; onClicked: { ctl.edit = false; ctl.catalogOpen = false } }
            IconButton { cc: ctl; size: 38; round: true; icon: "edit"; bg: ctl.edit ? ctl.t.acc : ctl.t.tl; active: ctl.edit; tip: ctl.edit ? ctl.tr("Terminé", "Done") : ctl.tr("Modifier la disposition", "Edit layout"); onClicked: { ctl.edit = !ctl.edit; ctl.catalogOpen = false; ctl.settingsOpen = false } }
        }
    }

    // --------------------------------------------------------------- grille
    readonly property real cellW: (width - 32 - 50) / 6
    readonly property real cellH: 74
    readonly property real gap: 10
    Flickable {
        id: gridArea
        x: 16; y: header.y + header.height + 12
        width: parent.width - 32
        height: parent.height - y - 16
        readonly property int shownRows: Math.max(1, ctl.layoutNow.rows) + (ctl.edit ? 2 : 0)
        contentHeight: shownRows * (ctl.cellH + ctl.gap) - ctl.gap
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentHeight > height && !ctl.dragging

        // mode édition : un clic dans le vide sort de l'édition
        MouseArea { width: gridArea.width; height: Math.max(gridArea.height, gridArea.contentHeight); enabled: ctl.edit; onClicked: ctl.edit = false }

        // mode édition : les cases de la grille, en pointillés très légers
        Repeater {
            model: ctl.edit ? gridArea.shownRows * 6 : 0
            delegate: Shape {
                required property int index
                x: (index % 6) * (ctl.cellW + ctl.gap); y: Math.floor(index / 6) * (ctl.cellH + ctl.gap)
                width: ctl.cellW; height: ctl.cellH
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: "transparent"; strokeColor: Qt.rgba(Qt.color(ctl.t.tx).r, Qt.color(ctl.t.tx).g, Qt.color(ctl.t.tx).b, 0.14); strokeWidth: 1.2
                    strokeStyle: ShapePath.DashLine; dashPattern: [3, 4]
                    PathRectangle { x: 0.6; y: 0.6; width: ctl.cellW - 1.2; height: ctl.cellH - 1.2; radius: ctl.t.radiusTile }
                }
            }
        }
        // empreinte : là où la tuile va se poser
        Rectangle {
            readonly property var g: ctl.drag ? ctl.layoutNow.by[ctl.drag.idx] : ctl.sizing ? ctl.layoutNow.by[ctl.sizing.idx] : null
            visible: !!g
            x: g ? g.col * (ctl.cellW + ctl.gap) : 0; y: g ? g.row * (ctl.cellH + ctl.gap) : 0
            width: g ? g.cs * ctl.cellW + (g.cs - 1) * ctl.gap : 0; height: g ? g.rs * ctl.cellH + (g.rs - 1) * ctl.gap : 0
            radius: ctl.t.radiusTile
            color: Qt.rgba(Qt.color(ctl.t.acc).r, Qt.color(ctl.t.acc).g, Qt.color(ctl.t.acc).b, 0.14)
            border.width: 2; border.color: Qt.rgba(Qt.color(ctl.t.acc).r, Qt.color(ctl.t.acc).g, Qt.color(ctl.t.acc).b, 0.6)
            Behavior on x { NumberAnimation { duration: Motion.fast; easing.type: Easing.OutCubic } }
            Behavior on y { NumberAnimation { duration: Motion.fast; easing.type: Easing.OutCubic } }
            Behavior on width { NumberAnimation { duration: Motion.fast; easing.type: Easing.OutCubic } }
            Behavior on height { NumberAnimation { duration: Motion.fast; easing.type: Easing.OutCubic } }
        }

        Repeater {
            model: ctl.tileList.length
            delegate: Tile {
                id: td
                required property int index
                readonly property var e: ctl.tileList[index] || { id: "", idx: -1, cs: 1, rs: 1 }
                readonly property var g: ctl.layoutNow.by[e.idx] || { col: 0, row: 0, cs: e.cs, rs: e.rs }
                readonly property bool held: !!ctl.drag && ctl.drag.idx === e.idx
                cc: ctl
                tileId: e.id
                cs: g.cs; rs: g.rs
                listIndex: e.idx
                z: held ? 20 : (ctl.sizing && ctl.sizing.idx === e.idx ? 10 : 0)
                x: held ? ctl.drag.x : g.col * (ctl.cellW + ctl.gap)
                y: held ? ctl.drag.y : g.row * (ctl.cellH + ctl.gap)
                width: cs * ctl.cellW + (cs - 1) * ctl.gap
                height: rs * ctl.cellH + (rs - 1) * ctl.gap
                scale: held ? 1.03 : 1
                Behavior on x { enabled: !td.held; NumberAnimation { duration: Motion.normal; easing.type: Easing.OutCubic } }
                Behavior on y { enabled: !td.held; NumberAnimation { duration: Motion.normal; easing.type: Easing.OutCubic } }
                Behavior on width { NumberAnimation { duration: Motion.fast; easing.type: Easing.OutCubic } }
                Behavior on height { NumberAnimation { duration: Motion.fast; easing.type: Easing.OutCubic } }
                Behavior on scale { NumberAnimation { duration: Motion.fast; easing.type: Easing.OutCubic } }
            }
        }
        Rectangle {   // + Ajouter une tuile (sous la dernière rangée)
            visible: ctl.edit
            x: 0; y: Math.max(0, ctl.layoutNow.rows) * (ctl.cellH + ctl.gap)
            width: ctl.cellW; height: ctl.cellH; radius: ctl.t.radiusTile
            color: "transparent"; border.width: 2; border.color: ctl.t.acc
            Icon { anchors.centerIn: parent; name: "plus"; size: 22; color: ctl.t.acc }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: ctl.catalogOpen = !ctl.catalogOpen }
        }
    }
    // glisser une tuile près du haut ou du bas de la grille : la grille défile toute seule
    property real dragEdge: 0
    FrameAnimation {
        running: ctl.dragging && ctl.dragEdge !== 0
        onTriggered: gridArea.contentY = Math.max(0, Math.min(gridArea.contentHeight - gridArea.height, gridArea.contentY + ctl.dragEdge * 540 * Math.min(0.05, frameTime)))
    }

    // --------------------------------------------------------------- éditeur : gestes et enregistrement
    property bool dragging: false
    property var undoStack: []
    // case de la grille sous un point (coordonnées du centre de contrôle)
    function cellAt(px, py, cs) {
        const gx = px - gridArea.x, gy = py - gridArea.y + gridArea.contentY
        return { col: Math.max(0, Math.min(6 - cs, Math.round(gx / (cellW + gap)))), row: Math.max(0, Math.round(gy / (cellH + gap))) }
    }
    function gridPoint(px, py) { return { x: px - gridArea.x, y: py - gridArea.y + gridArea.contentY } }
    function updateEdge(py) {
        const ly = py - gridArea.y
        dragEdge = ly < 30 ? -1 : ly > gridArea.height - 30 ? 1 : 0
    }
    // déplacement : début, suivi (la tuile colle à la souris), dépôt
    function dragStart(idx, px, py, offX, offY) {
        const g = layoutNow.by[idx]; if (!g) return
        const p = gridPoint(px, py)
        drag = { idx: idx, col: g.col, row: g.row, x: p.x - offX, y: p.y - offY, offX: offX, offY: offY }
        dragging = true
    }
    function dragMove(px, py) {
        if (!drag) return
        const g = layoutNow.by[drag.idx], p = gridPoint(px, py)
        const tx = p.x - drag.offX, ty = p.y - drag.offY
        const c = cellAt(px - drag.offX + (cellW + gap) * 0, py - drag.offY, g.cs)
        drag = { idx: drag.idx, col: c.col, row: c.row, x: tx, y: ty, offX: drag.offX, offY: drag.offY }
        updateEdge(py)
    }
    function dragEnd(px, py) {
        if (!drag) return
        const d = drag
        const tab = pageTabAt(px, py)
        dragging = false; dragEdge = 0
        if (tab && tab !== page) { drag = null; moveToPage(d.idx, tab); return }
        commit(d.idx, { col: d.col, row: d.row })
        drag = null
    }
    // redimensionnement : poignées droite, bas, coin
    function sizeStart(idx) { const g = layoutNow.by[idx]; if (!g) return; sizing = { idx: idx, cs: g.cs, rs: g.rs, cs0: g.cs, rs0: g.rs }; dragging = true }
    function sizeMove(dx, dy, horiz, vert, py) {
        if (!sizing) return
        const e = pageList[sizing.idx]
        const s = Tiles.snap(e.id, horiz ? sizing.cs0 + Math.round(dx / (cellW + gap)) : sizing.cs0, vert ? sizing.rs0 + Math.round(dy / (cellH + gap)) : sizing.rs0)
        if (s[0] !== sizing.cs || s[1] !== sizing.rs) sizing = { idx: sizing.idx, cs: s[0], rs: s[1], cs0: sizing.cs0, rs0: sizing.rs0 }
        updateEdge(py)
    }
    function sizeEnd() {
        if (!sizing) return
        const z = sizing
        dragging = false; dragEdge = 0
        commit(z.idx, { cs: z.cs, rs: z.rs })
        sizing = null
    }
    // applique un changement à une tuile, recalcule toute la page (les autres s'écartent) et enregistre
    // les cases de chacune : la disposition reste exactement celle qu'on voit
    function commit(idx, change) {
        const l = pageList.map(x => Object.assign({}, x))
        if (!l[idx]) return
        Object.assign(l[idx], change)
        const vis = l.map((x, i) => Object.assign({ idx: i }, x)).filter(x => Tiles.sizes[x.id] && Tiles.available(x.id, hw))
        const res = Tiles.place(vis, idx)
        vis.forEach((v, i) => { l[v.idx].col = res.pos[i].col; l[v.idx].row = res.pos[i].row })
        if (JSON.stringify(l) === JSON.stringify(pageList)) return
        pushUndo()
        setPage(l)
    }
    function pushUndo() { undoStack = undoStack.concat([{ page: page, layout: layoutId, list: JSON.stringify(pageList) }]).slice(-30) }
    function undo() {
        if (!undoStack.length) return
        const u = undoStack[undoStack.length - 1]; undoStack = undoStack.slice(0, -1)
        if (u.layout !== layoutId) return
        page = u.page
        setPage(JSON.parse(u.list))
    }
    function resizeTile(idx, cs, rs) { const s = Tiles.snap(pageList[idx].id, cs, rs); commit(idx, { cs: s[0], rs: s[1] }) }
    function removeTile(idx) {
        pushUndo(); const l = pageList.slice(); l.splice(idx, 1); setPage(l)
        toast(tr("Tuile retirée", "Tile removed"), () => undo())
    }
    // ------------------------------------------------------------ bandeau « Annuler » après une suppression
    property string toastText: ""
    property var toastUndo: null
    function toast(text, undoFn) { toastText = text; toastUndo = undoFn; toastTimer.restart() }
    Timer { id: toastTimer; interval: 5000; onTriggered: { ctl.toastText = ""; ctl.toastUndo = null } }
    // nouvelle tuile : à la case donnée (glissée depuis le catalogue) ou à la première place libre
    function addTile(id, cell) {
        const s = Tiles.sizes[id][0]
        const l = pageList.concat([cell ? { id: id, cs: s[0], rs: s[1], col: cell.col, row: cell.row } : { id: id, cs: s[0], rs: s[1] }])
        pushUndo()
        if (!cell) { setPage(l); return }
        const vis = l.map((x, i) => Object.assign({ idx: i }, x)).filter(x => Tiles.sizes[x.id] && Tiles.available(x.id, hw))
        const res = Tiles.place(vis, l.length - 1)
        vis.forEach((v, i) => { l[v.idx].col = res.pos[i].col; l[v.idx].row = res.pos[i].row })
        setPage(l)
    }
    // tuile lâchée sur l'onglet d'une autre page : elle y part, à la première place libre
    function pageTabAt(px, py) {
        for (let i = 0; i < pageTabs.count; i++) {
            const it = pageTabs.itemAt(i); if (!it) continue
            const p = it.mapFromItem(ctl, px, py)
            if (p.x >= -4 && p.y >= -4 && p.x <= it.width + 4 && p.y <= it.height + 4) return it.modelData[0]
        }
        return ""
    }
    function moveToPage(idx, target) {
        pushUndo()
        const set = store.sets[layoutId] || Tiles.defaultPages()
        const it = pageList[idx]
        const here = pageList.slice(); here.splice(idx, 1)
        set[page] = here
        set[target] = (set[target] || []).concat([{ id: it.id, cs: it.cs, rs: it.rs }])
        store.sets[layoutId] = set
        saveData()
        page = target
    }
    function tileName(id) { return Tiles.names[id] ? Tiles.names[id][fr ? 0 : 1] : id }
    function modeName(m) { return ({ normal: "Normal", jeu: tr("Jeu", "Gaming"), video: tr("Vidéo", "Video"), travail: tr("Travail", "Work"), custom: "Custom" })[m] || m }
    function tileMenu(idx) {
        const x = pageList[idx]; if (!x) return []
        const extra = x.id === "clocks" ? [{ label: tr("Choisir les villes…", "Choose cities…"), icon: "globe", action: () => { clocksOpen = true } }, { sep: true }] : []
        return [{ sec: tileName(x.id) }].concat(extra).concat(Tiles.sizes[x.id].map(s => ({ label: s[0] + " × " + s[1], icon: "resize", checked: x.cs === s[0] && x.rs === s[1], action: () => resizeTile(idx, s[0], s[1]) })))
            .concat([{ sep: true }, { label: tr("Modifier la disposition", "Edit layout"), icon: "edit", action: () => { edit = true } },
                     { label: tr("Retirer la tuile", "Remove tile"), icon: "trash", danger: true, action: () => removeTile(idx) }])
    }

    // tuile glissée depuis le catalogue : un fantôme suit la souris, lâché sur la grille il s'y pose
    property var newDrag: null   // { id, x, y }
    function newDragMove(id, px, py) { newDrag = { id: id, x: px, y: py }; updateEdge(py); dragging = true }
    function newDragEnd(id, px, py) {
        newDrag = null; dragging = false; dragEdge = 0
        const gx = px - gridArea.x, gy = py - gridArea.y
        if (gx < 0 || gy < 0 || gx > gridArea.width || gy > gridArea.height) return false
        const s = Tiles.sizes[id][0]
        addTile(id, cellAt(px - (s[0] * cellW) / 2, py - (s[1] * cellH) / 2, s[0]))
        return true
    }
    Rectangle {
        visible: !!ctl.newDrag
        z: 100
        readonly property var s: ctl.newDrag ? Tiles.sizes[ctl.newDrag.id][0] : [1, 1]
        width: s[0] * ctl.cellW + (s[0] - 1) * ctl.gap; height: s[1] * ctl.cellH + (s[1] - 1) * ctl.gap
        x: ctl.newDrag ? ctl.newDrag.x - width / 2 : 0; y: ctl.newDrag ? ctl.newDrag.y - height / 2 : 0
        radius: ctl.t.radiusTile; color: ctl.t.surf; opacity: 0.92
        border.width: 2; border.color: ctl.t.acc
        Row { anchors.centerIn: parent; spacing: 8
            Icon { name: ctl.newDrag ? (Tiles.icons[ctl.newDrag.id] || "circle") : "circle"; size: 18; color: ctl.t.acc; anchors.verticalCenter: parent.verticalCenter }
            Label { cc: ctl; bold: true; px: 13; text: ctl.newDrag ? ctl.tileName(ctl.newDrag.id) : ""; anchors.verticalCenter: parent.verticalCenter } }
    }

    // --------------------------------------------------------------- surcouches
    ScrollHint { target: gridArea; color: ctl.panelBg; accent: ctl.t.acc; visible: !ctl.settingsOpen && !ctl.clocksOpen }
    Catalog { id: catalog; cc: ctl; visible: ctl.catalogOpen; x: parent.width - width - 12; y: header.y + header.height + 10; height: parent.height - y - 12 }
    SettingsPanel { cc: ctl; visible: ctl.settingsOpen; anchors.fill: parent }
    ClockPicker { cc: ctl; visible: ctl.clocksOpen; anchors.fill: parent }

    Rectangle {
        id: confirmBox
        property string text: ""
        property var action: null
        property bool ask: false
        function accept() { confirmBox.visible = false; if (confirmBox.action) confirmBox.action(pwField.text) }
        visible: false
        anchors.fill: parent
        color: "#59000000"
        radius: ctl.t.radius
        MouseArea { anchors.fill: parent; onClicked: confirmBox.visible = false }
        Rectangle {
            anchors.centerIn: parent
            width: 380; height: confirmBox.ask ? 190 : 140; radius: ctl.t.radius
            color: Qt.tint(ctl.t.bg, Qt.rgba(Qt.color(ctl.t.surf).r, Qt.color(ctl.t.surf).g, Qt.color(ctl.t.surf).b, 0.7))
            Column {
                anchors.centerIn: parent
                spacing: 18
                Label { cc: ctl; text: confirmBox.text; px: 15; bold: true; anchors.horizontalCenter: parent.horizontalCenter }
                Rectangle {
                    visible: confirmBox.ask
                    width: 300; height: 36; radius: 18; color: ctl.t.tl; anchors.horizontalCenter: parent.horizontalCenter
                    TextInput { id: pwField; anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; verticalAlignment: TextInput.AlignVCenter
                        echoMode: TextInput.Password; color: ctl.t.tx; font.family: ctl.t.fontBody; font.pixelSize: 13; clip: true
                        Keys.onReturnPressed: confirmBox.accept(); Keys.onEnterPressed: confirmBox.accept()
                        Keys.onEscapePressed: confirmBox.visible = false
                        Text { visible: !parent.text; anchors.verticalCenter: parent.verticalCenter; text: ctl.tr("Mot de passe", "Password"); color: ctl.t.mu; font: parent.font } }
                }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 10
                    Chip { cc: ctl; h: 34; text: ctl.tr("Annuler", "Cancel"); onClicked: confirmBox.visible = false }
                    Chip { cc: ctl; h: 34; text: confirmBox.ask ? ctl.tr("Se connecter", "Connect") : ctl.tr("Confirmer", "Confirm"); active: true; onClicked: confirmBox.accept() }
                }
            }
        }
    }

    PopupMenu { id: menu; cc: ctl; anchors.fill: parent }

    Rectangle {
        id: toastBox
        z: 90
        readonly property bool on: ctl.toastText !== ""
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height - height - (on ? 18 : 4)
        width: toastRow.width + 28; height: 40; radius: 14
        color: ctl.t.bg; border.width: 1; border.color: ctl.t.bd
        opacity: on ? 1 : 0; visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: Motion.normal } }
        Behavior on y { NumberAnimation { duration: Motion.normal; easing.type: Easing.OutCubic } }
        Row {
            id: toastRow
            anchors.centerIn: parent; spacing: 14
            Label { cc: ctl; text: ctl.toastText; px: 12; anchors.verticalCenter: parent.verticalCenter }
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: undoL.width + 20; height: 26; radius: 9
                color: undoMa.containsMouse ? ctl.t.acc : Qt.rgba(Qt.color(ctl.t.acc).r, Qt.color(ctl.t.acc).g, Qt.color(ctl.t.acc).b, 0.18)
                Behavior on color { ColorAnimation { duration: Motion.fast } }
                Label { id: undoL; cc: ctl; anchors.centerIn: parent; text: ctl.tr("Annuler", "Undo"); px: 12; bold: true }
                MouseArea { id: undoMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: { const f = ctl.toastUndo; toastTimer.stop(); ctl.toastText = ""; ctl.toastUndo = null; if (f) f() } }
            }
        }
        HoverHandler { onHoveredChanged: hovered ? toastTimer.stop() : (toastBox.on && toastTimer.restart()) }
    }

    Rectangle {
        id: tip
        visible: false
        z: 100
        function place() {
            if (!ctl.tipItem) return
            const p = ctl.tipItem.mapToItem(ctl, ctl.tipItem.width / 2, 0)
            const below = p.y < 60
            const q = ctl.tipItem.mapToItem(ctl, 0, ctl.tipItem.height)
            x = Math.max(6, Math.min(ctl.width - width - 6, p.x - width / 2))
            y = below ? q.y + 8 : p.y - height - 8
        }
        readonly property var parts: { const m = /^(.*) \(([^()]*(?:\+|Print|Entrée|Enter|F\d+)[^()]*)\)$/.exec(ctl.tipText); return m ? [m[1], m[2].split(" + ")] : [ctl.tipText, []] }
        width: tipRow.width + 22; height: 30; radius: 12
        color: Qt.tint(ctl.t.bg, Qt.rgba(Qt.color(ctl.t.surf).r, Qt.color(ctl.t.surf).g, Qt.color(ctl.t.surf).b, 0.7))
        onVisibleChanged: if (visible) { opacity = 0; tipIn.restart() }
        NumberAnimation { id: tipIn; target: tip; property: "opacity"; from: 0; to: 1; duration: Motion.fast }
        Row {
            id: tipRow
            anchors.centerIn: parent
            spacing: 8
            Rectangle { width: 6; height: 6; radius: 3; color: ctl.t.acc; anchors.verticalCenter: parent.verticalCenter }
            Label { cc: ctl; text: tip.parts[0]; px: 12; bold: true; anchors.verticalCenter: parent.verticalCenter }
            Repeater {
                model: tip.parts[1]
                delegate: Rectangle {
                    required property string modelData
                    anchors.verticalCenter: parent.verticalCenter
                    width: kt.width + 12; height: 18; radius: 6; color: ctl.t.tl
                    Label { id: kt; cc: ctl; anchors.centerIn: parent; text: modelData; px: 10; bold: true; muted: true }
                }
            }
        }
    }
}
