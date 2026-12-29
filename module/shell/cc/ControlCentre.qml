// Centre de contrôle : les pages à gauche, une grille de tuiles sur 12 colonnes qu'on range comme on
// veut, le catalogue à droite, les réglages, les menus et les infobulles.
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
        const base = Theme.t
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
            d.laySel = "def"; d.grid = Tiles.VERSION
        }
        // passage à la grille de 12 colonnes : tes anciennes dispositions sont converties et gardées, à
        // côté des nouvelles (« Défaut », « Jeu » et « Travail » prennent la nouvelle présentation)
        if ((d.grid || 0) < Tiles.VERSION) {
            const old = d.sets || {}, lays = (d.lays || []).slice(), fresh = { def: Tiles.defaultPages(), game: Tiles.gamePages(), work: Tiles.workPages() }
            d.oldGrid = JSON.parse(JSON.stringify({ sets: old, lays: lays, laySel: d.laySel }))    // retour arrière possible
            const conv = {}, moved = []
            if (Config.loaded || lays.length > 3) for (const l of lays) {
                const o = old[l.id]; if (!o || !d.touched && ["def", "game", "work"].indexOf(l.id) >= 0 && !Tiles.customised(l.id, o)) continue
                const id = ["def", "game", "work"].indexOf(l.id) >= 0 ? "v3" + l.id : l.id
                conv[id] = {}; for (const pg in o) conv[id][pg] = Tiles.convert(o[pg] || [])
                moved.push({ id: id, name: id === l.id ? l.name : l.name + " (v3)", mode: id === l.id ? l.mode : "none" })
            }
            d.sets = Object.assign({ base: Tiles.defaultPages() }, fresh, conv)
            d.lays = [{ id: "def", name: tr("Défaut", "Default"), mode: "none" }, { id: "game", name: tr("Jeu", "Gaming"), mode: "jeu" }, { id: "work", name: tr("Travail", "Work"), mode: "travail" }].concat(moved)
            d.laySel = "def"; d.grid = Tiles.VERSION
            if (Config.loaded) Qt.callLater(saveData)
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

    Connections { target: ShellState
        function onSettingsAsked(tab) { ctl.edit = false; ctl.catalogOpen = false; ctl.settingsTab = tab; ctl.settingsOpen = true }
        function onEditAsked() { ctl.settingsOpen = false; ctl.clocksOpen = false; ctl.edit = true; ctl.catalogOpen = true } }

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
    // tuile en train d'être déplacée : { idx, col, row }, changé seulement quand elle change de case (toute la
    // page est recalculée à ce moment-là). Sa position exacte sous la souris est à part.
    property var drag: null
    property real dragX: 0
    property real dragY: 0
    property real dragOffX: 0
    property real dragOffY: 0
    property var sizing: null    // { idx, cs, rs } : tuile en train d'être redimensionnée
    // disposition affichée : celle de la page, avec l'aperçu du geste en cours (les autres tuiles s'écartent)
    readonly property var layoutNow: {
        const l = tileList.map(t => drag && drag.idx === t.idx ? Object.assign({}, t, { col: drag.col, row: drag.row })
                                  : sizing && sizing.idx === t.idx ? Object.assign({}, t, { cs: sizing.cs, rs: sizing.rs }) : t)
        const res = Tiles.place(l, drag ? drag.idx : sizing ? sizing.idx : -1)
        const by = {}, used = {}       // used : les cases occupées, pour la grille du mode Modifier
        l.forEach((t, i) => { const p = res.pos[i]; by[t.idx] = { col: p.col, row: p.row, cs: t.cs, rs: t.rs }
            if (edit) for (let r = 0; r < t.rs; r++) for (let c = 0; c < t.cs; c++) used[(p.row + r) * Tiles.COLS + p.col + c] = true })
        return { by: by, rows: res.rows, used: used }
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

    // --------------------------------------------------------------- bulles
    // Le curseur reste posé 0,8 s sur un élément : une bulle dit ce que c'est et ce qu'il fait. On cherche sous
    // le curseur l'élément le plus précis qui a une étiquette : un « tip » (boutons), un Hint, ou showTip().
    property var tipSrc: null            // d'où vient le texte : { tip, tipSub } ou un Hint
    property rect tipBox                 // l'élément montré, en coordonnées du centre
    property rect tipMute                // on vient d'y cliquer : pas de bulle tant qu'on y reste
    property point tipAt
    property var named: null             // showTip : { item, tip }
    function showTip(item, text) { named = { item: item, tip: text } }
    function hideTip(item) { if (named && named.item === item) named = null }
    readonly property bool tipsOff: menu.visible || confirmBox.visible || dragging || clocksOpen || press.active
    onTipsOffChanged: if (tipsOff) tipClose()
    function tipClose() { tipTimer.stop(); tip.visible = false; tipSrc = null }
    function inBox(p, r, m) { return r.width > 0 && p.x >= r.x - m && p.y >= r.y - m && p.x <= r.x + r.width + m && p.y <= r.y + r.height + m }
    function hintAt(it, x, y) {
        const k = it.children
        for (let i = k.length - 1; i >= 0; i--) {
            const c = k[i]
            if (!c.visible || c.opacity < 0.05 || c === tip || c.noHints === true) continue
            const cx = x - c.x, cy = y - c.y
            if (c.width > 0 && c.height > 0 && (cx < -8 || cy < -8 || cx > c.width + 8 || cy > c.height + 8)) continue
            const h = hintAt(c, cx, cy); if (h) return h
        }
        if (x < 0 || y < 0 || x > it.width || y > it.height) return null
        if (named && named.item === it) return { item: it, src: named }
        if (typeof it.tip === "string" && it.tip) return { item: it, src: it }
        for (let i = 0; i < k.length; i++) if (k[i].isHint === true && k[i].text) return { item: it, src: k[i] }
        return null
    }
    function boxOf(it) { const p = it.mapToItem(ctl, 0, 0); return Qt.rect(p.x, p.y, it.width, it.height) }
    function tipMove(p) {
        if (Math.abs(p.x - tipAt.x) < 1 && Math.abs(p.y - tipAt.y) < 1) return
        if (tip.visible) { const far = tipSrc && tipSrc.whole && Math.hypot(p.x - tip.fromX, p.y - tip.fromY) > 40; if (inBox(p, tipBox, 2) && !far) { tipAt = p; return } tip.visible = false; tipSrc = null }
        tipAt = p
        if (tipMute.width > 0) { if (inBox(p, tipMute, 0)) return; tipMute = Qt.rect(0, 0, 0, 0) }
        if (!tipsOff) tipTimer.restart()
    }
    HoverHandler { id: over; onPointChanged: ctl.tipMove(point.position); onHoveredChanged: if (!hovered) { ctl.tipClose(); ctl.tipAt = Qt.point(-99, -99) } }
    Timer { id: tipTimer; interval: 800; onTriggered: {
        if (ctl.tipsOff || !over.hovered) return
        const h = ctl.hintAt(ctl, ctl.tipAt.x, ctl.tipAt.y); if (!h) return
        ctl.tipBox = ctl.boxOf(h.item); ctl.tipSrc = h.src; tip.place(); tip.visible = true } }
    Item { anchors.fill: parent; z: 300     // voit passer les clics sans les prendre
        PointHandler { id: press; acceptedButtons: Qt.AllButtons
            onActiveChanged: if (active) { const p = point.position, h = ctl.hintAt(ctl, p.x, p.y); ctl.tipMute = h ? ctl.boxOf(h.item) : Qt.rect(p.x - 6, p.y - 6, 12, 12) } } }

    // --------------------------------------------------------------- menus contextuels
    function openMenu(items, item, x, y) {
        if (!items || !items.length) return
        tipClose()
        const p = item.mapToItem(ctl, x, y)
        menu.items = items
        menu.open(p.x, p.y)
    }
    // à la fermeture du centre : rien ne doit rester ouvert pour la fois suivante
    function goTo(p) { page = p || "home"; settingsOpen = false; clocksOpen = false; catalogOpen = false; edit = false; gridArea.contentY = 0 }
    // une fenêtre du système doit passer devant (choix d'un fichier) : le centre se range, puis revient où il était
    property var aside: null
    function stepAside() { aside = { page: page, settings: settingsOpen, scroll: settings.scroll, y: gridArea.contentY }; ShellState.ccOpen = false }
    function stepBack() {
        const a = aside; aside = null
        if (!a || ShellState.ccOpen || Bridge.locked) return
        ShellState.ccOpen = true
        page = a.page; settingsOpen = a.settings
        Qt.callLater(() => { if (a.settings) settings.scroll = a.scroll; else gridArea.contentY = a.y })
    }
    function dismissPopups() { menu.visible = false; tipClose(); named = null; confirmBox.visible = false }
    function confirm(text, action) { confirmBox.ask = false; confirmBox.text = text; confirmBox.action = action; confirmBox.visible = true }
    // demande un mot de passe (Wi-Fi...) : action(motDePasse)
    function askPassword(text, action) { confirmBox.ask = true; pwField.text = ""; confirmBox.text = text; confirmBox.action = action; confirmBox.visible = true; pwField.forceActiveFocus() }

    readonly property real railW: 96
    readonly property real contentX: railW + 16
    readonly property real contentW: width - railW - 32
    property real maxH: 800                 // donné par la fenêtre, selon la hauteur de l'écran
    implicitWidth: 1080
    implicitHeight: Math.max(580, Math.min(maxH, settingsOpen ? settings.wanted : (edit ? 70 : 16) + gridArea.contentHeight + 16))
    width: implicitWidth
    height: implicitHeight

    readonly property bool relief: true      // les boutons ressortent (components/Relief.qml)
    // --------------------------------------------------------------- pages, à gauche
    component RailButton: Item {
        id: rb
        property string icon
        property string text
        property bool on: false
        property string tip: ""
        property string tipSub: ""
        property bool dot: false
        signal clicked(var m)
        width: 74; height: 57; anchors.horizontalCenter: parent ? parent.horizontalCenter : undefined
        Rectangle { anchors.fill: parent; radius: ctl.t.radiusTile; color: rb.on ? ctl.t.soft : rma.containsMouse ? ctl.t.surf : "transparent"; Behavior on color { ColorAnimation { duration: Motion.fast } }
            Relief { cc: ctl; on: rb.on || rma.containsMouse; pressed: rma.pressed } }
        Column { anchors.centerIn: parent; spacing: 6
            Icon { anchors.horizontalCenter: parent.horizontalCenter; name: rb.icon; size: 21; color: rb.on ? ctl.t.at : rma.containsMouse ? ctl.t.tx : ctl.t.mu }
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: rb.text; color: rb.on ? ctl.t.at : rma.containsMouse ? ctl.t.tx : ctl.t.mu; font.family: ctl.t.fontBody; font.pixelSize: 12; font.weight: Font.DemiBold } }
        Rectangle { visible: rb.dot; x: 48; y: 8; width: 9; height: 9; radius: 4.5; color: ctl.t.acc }
        MouseArea { id: rma; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton; cursorShape: Qt.PointingHandCursor; onClicked: (m) => rb.clicked(m) }
    }
    Item {
        id: rail
        width: ctl.railW; height: parent.height; clip: true
        Rectangle { width: parent.width + Theme.t.radius; height: parent.height; radius: Theme.t.radius + 4; color: ctl.t.tl }
        Column {
            y: 16; width: parent.width; spacing: 6
            Repeater {
                id: pageTabs
                model: [["home", "home", "Accueil", "Home", "Tes réglages de tous les jours", "Your everyday controls"], ["agenda", "calendar", "Agenda", "Agenda", "Notifications, tâches et calendrier", "Notifications, tasks and calendar"], ["audio", "headphones", "Son", "Sound", "Volumes, sorties et micro", "Volumes, outputs and microphone"], ["sys", "gauge", "Système", "System", "Processeur, mémoire, températures", "Processor, memory, temperatures"], ["apps", "apps", "Applis", "Apps", "Jeux, OBS et captures", "Games, OBS and captures"]]
                delegate: RailButton { required property var modelData
                    tip: text; tipSub: ctl.tr(modelData[4], modelData[5])
                    icon: modelData[1]; text: ctl.tr(modelData[2], modelData[3]); on: ctl.page === modelData[0] && !ctl.settingsOpen
                    onClicked: { ctl.page = modelData[0]; ctl.settingsOpen = false; gridArea.contentY = 0 } }
            }
        }
        Column {
            anchors.bottom: parent.bottom; anchors.bottomMargin: 16; width: parent.width; spacing: 6
            RailButton { icon: ctl.edit ? "check" : "edit"; text: ctl.edit ? ctl.tr("Terminé", "Done") : ctl.tr("Modifier", "Edit"); on: ctl.edit
                tip: text; tipSub: ctl.edit ? ctl.tr("Garde ta disposition", "Keep your layout") : ctl.tr("Déplacer, agrandir, ajouter. Clic droit : dispositions", "Move, resize, add. Right-click: layouts")
                onClicked: (m) => { if (m.button === Qt.RightButton) { ctl.openMenu(ctl.layMenu(), rail, m.x + 20, rail.height - 130); return } ctl.settingsOpen = false; ctl.edit = !ctl.edit; ctl.catalogOpen = ctl.edit } }
            RailButton { dot: Upd.dot; icon: "gear"; text: ctl.tr("Réglages", "Settings"); tip: text; tipSub: ctl.tr("Tout ce qui se règle dans le thème", "Everything you can tune"); on: ctl.settingsOpen; onClicked: { ctl.edit = false; ctl.catalogOpen = false; ctl.settingsOpen = !ctl.settingsOpen } }
        }
    }
    function layMenu() { return [{ sec: tr("Dispositions", "Layouts") }].concat((store.lays || []).map(l => ({ label: l.name, icon: "grid", checked: layoutId === l.id, action: () => { store.laySel = l.id; saveData() } }))) }
    function resetPage() { pushUndo(); setPage((layoutId === "game" ? Tiles.gamePages() : layoutId === "work" ? Tiles.workPages() : Tiles.defaultPages())[page] || []); toast(tr("Page remise comme au départ", "Page restored"), () => undo()) }

    // ---- barre du mode Modifier
    Row {
        id: editBar
        visible: opacity > 0; opacity: ctl.edit ? 1 : 0; x: ctl.contentX; y: 16; width: ctl.contentW; height: 42; spacing: 7
        Behavior on opacity { NumberAnimation { duration: Motion.fast } }
        Label { cc: ctl; muted: true; px: 13; width: parent.width - editBtns.width - 7; anchors.verticalCenter: parent.verticalCenter
            text: ctl.tr("Glisse une tuile pour la déplacer. Tire son coin pour changer sa taille.", "Drag a tile to move it. Pull its corner to resize it.") }
        Row { id: editBtns; spacing: 7; anchors.verticalCenter: parent.verticalCenter
            Repeater { model: { ctl.dataRev; return ctl.store.lays || [] }
                delegate: Chip { required property var modelData; cc: ctl; h: 34; text: modelData.name; active: ctl.layoutId === modelData.id; onClicked: { ctl.store.laySel = modelData.id; ctl.saveData() } } }
            IconButton { cc: ctl; size: 34; round: true; icon: "restart"; tip: ctl.tr("Remettre cette page comme au départ", "Restore this page"); onClicked: ctl.resetPage() }
            Chip { cc: ctl; h: 34; icon: "plus"; active: true; text: ctl.tr("Ajouter une tuile", "Add a tile"); onClicked: ctl.catalogOpen = !ctl.catalogOpen } }
    }

    // --------------------------------------------------------------- grille
    readonly property real cellW: (contentW - gap * (Tiles.COLS - 1)) / Tiles.COLS
    readonly property real cellH: 50
    readonly property real gap: 12
    Flickable {
        id: gridArea
        x: ctl.contentX; y: ctl.edit ? 70 : 16
        Behavior on y { NumberAnimation { duration: Motion.normal; easing.type: Easing.OutCubic } }
        width: ctl.contentW
        height: parent.height - y - 16
        visible: !ctl.settingsOpen
        readonly property int shownRows: Math.max(1, ctl.layoutNow.rows) + (ctl.edit ? 3 : 0)
        contentHeight: shownRows * (ctl.cellH + ctl.gap) - ctl.gap
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentHeight > height && !ctl.dragging

        // mode édition : un clic dans le vide sort de l'édition
        MouseArea { width: gridArea.width; height: Math.max(gridArea.height, gridArea.contentHeight); enabled: ctl.edit; onClicked: ctl.edit = false }

        // mode édition : les cases de la grille, à peine marquées
        Repeater {
            model: ctl.edit ? gridArea.shownRows * Tiles.COLS : 0
            delegate: Rectangle {
                required property int index
                x: (index % Tiles.COLS) * (ctl.cellW + ctl.gap); y: Math.floor(index / Tiles.COLS) * (ctl.cellH + ctl.gap)
                width: ctl.cellW; height: ctl.cellH; radius: 10; color: ctl.t.tl
                readonly property bool taken: !!ctl.layoutNow.used[index]
                opacity: taken ? 0 : 0.8
                Behavior on opacity { NumberAnimation { duration: Motion.fast } }
            }
        }
        // empreinte : là où la tuile va se poser
        Rectangle {
            readonly property var g: ctl.drag ? ctl.layoutNow.by[ctl.drag.idx] : ctl.sizing ? ctl.layoutNow.by[ctl.sizing.idx] : null
            visible: !!g
            x: g ? g.col * (ctl.cellW + ctl.gap) : 0; y: g ? g.row * (ctl.cellH + ctl.gap) : 0
            width: g ? g.cs * ctl.cellW + (g.cs - 1) * ctl.gap : 0; height: g ? g.rs * ctl.cellH + (g.rs - 1) * ctl.gap : 0
            radius: Theme.rc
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
                cw: g.cs; ch: g.rs
                listIndex: e.idx
                z: held ? 20 : (ctl.sizing && ctl.sizing.idx === e.idx ? 10 : 0)
                x: held ? ctl.dragX : g.col * (ctl.cellW + ctl.gap)
                y: held ? ctl.dragY : g.row * (ctl.cellH + ctl.gap)
                width: cw * ctl.cellW + (cw - 1) * ctl.gap
                height: ch * ctl.cellH + (ch - 1) * ctl.gap
                scale: held ? 1.03 : 1
                Behavior on x { enabled: !td.held; NumberAnimation { duration: Motion.normal; easing.type: Easing.OutCubic } }
                Behavior on y { enabled: !td.held; NumberAnimation { duration: Motion.normal; easing.type: Easing.OutCubic } }
                Behavior on width { NumberAnimation { duration: Motion.fast; easing.type: Easing.OutCubic } }
                Behavior on height { NumberAnimation { duration: Motion.fast; easing.type: Easing.OutCubic } }
                Behavior on scale { NumberAnimation { duration: Motion.fast; easing.type: Easing.OutCubic } }
            }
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
        return { col: Math.max(0, Math.min(Tiles.COLS - cs, Math.round(gx / (cellW + gap)))), row: Math.max(0, Math.round(gy / (cellH + gap))) }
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
        dragX = p.x - offX; dragY = p.y - offY; dragOffX = offX; dragOffY = offY
        drag = { idx: idx, col: g.col, row: g.row }
        dragging = true
    }
    function dragMove(px, py) {
        if (!drag) return
        const g = layoutNow.by[drag.idx], p = gridPoint(px, py)
        dragX = p.x - dragOffX; dragY = p.y - dragOffY
        const c = cellAt(px - dragOffX, py - dragOffY, g.cs)
        if (c.col !== drag.col || c.row !== drag.row) drag = { idx: drag.idx, col: c.col, row: c.row }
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
        radius: Theme.rc; color: Theme.solid; opacity: 0.94
        border.width: 2; border.color: ctl.t.acc
        Row { anchors.centerIn: parent; spacing: 8
            Icon { name: ctl.newDrag ? (Tiles.icons[ctl.newDrag.id] || "circle") : "circle"; size: 18; color: ctl.t.acc; anchors.verticalCenter: parent.verticalCenter }
            Label { cc: ctl; bold: true; px: 13; text: ctl.newDrag ? ctl.tileName(ctl.newDrag.id) : ""; anchors.verticalCenter: parent.verticalCenter } }
    }

    // --------------------------------------------------------------- surcouches
    ScrollHint { target: gridArea; color: ctl.panelBg; accent: ctl.t.acc; barOut: 9; visible: !ctl.settingsOpen && !ctl.clocksOpen }
    Catalog { id: catalog; cc: ctl; on: ctl.catalogOpen && ctl.edit; x: Math.min(parent.width + 14, ctl.catalogMaxX) + (on ? 0 : -40); height: parent.height }
    readonly property alias catalogItem: catalog
    property real catalogMaxX: 9999         // bord de l'écran (donné par la fenêtre)
    SettingsPanel { id: settings; cc: ctl; visible: ctl.settingsOpen; x: ctl.railW; width: parent.width - x; height: parent.height }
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
        property real fromX; property real fromY
        function place() {      // sous l'élément, au-dessus s'il n'y a pas la place ; près du curseur pour une tuile
            const b = ctl.tipBox, whole = !!(ctl.tipSrc && ctl.tipSrc.whole); fromX = ctl.tipAt.x; fromY = ctl.tipAt.y
            const cx = whole ? fromX : b.x + b.width / 2, under = whole ? fromY + 22 : b.y + b.height + 8
            x = Math.max(6, Math.min(ctl.width - width - 6, cx - width / 2))
            y = under + height > ctl.height - 6 ? (whole ? fromY - height - 12 : b.y - height - 8) : under
        }
        readonly property string main: { const s = ctl.tipSrc; return !s ? "" : s.isHint === true ? s.text : s.tip || "" }
        readonly property string sub: { const s = ctl.tipSrc; return !s ? "" : s.isHint === true ? s.sub : s.tipSub || "" }
        onWidthChanged: if (visible) place()
        readonly property var parts: { const m = /^(.*) \(([^()]*(?:\+|Print|Entrée|Enter|F\d+)[^()]*)\)$/.exec(main); return m ? [m[1], m[2].split(" + ")] : [main, []] }
        width: Math.max(tipRow.width, subL.visible ? subL.width : 0) + 24; height: subL.visible ? 48 : 32; radius: 12
        border.width: 1; border.color: Theme.edge
        color: Theme.solid
        onVisibleChanged: if (visible) { opacity = 0; tipIn.restart() }
        NumberAnimation { id: tipIn; target: tip; property: "opacity"; from: 0; to: 1; duration: Motion.fast }
        Label { id: subL; visible: tip.sub !== ""; x: 12; y: 25; cc: ctl; px: 12; muted: true; text: tip.sub; width: Math.min(implicitWidth, 420) }
        Row {
            id: tipRow
            x: 12; y: subL.visible ? 7 : (parent.height - height) / 2; height: 18
            spacing: 8
            Label { cc: ctl; text: tip.parts[0]; px: 13; bold: true; width: Math.min(implicitWidth, 380); anchors.verticalCenter: parent.verticalCenter }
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
