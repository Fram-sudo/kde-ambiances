// Centre de contrôle : en-tête (pages, dispositions, ambiances, réglages, édition),
// grille de tuiles sur 6 colonnes, catalogue, réglages, menus contextuels, infobulles.
import QtQuick
import "../components"
import "../Ambiances.js" as Amb
import ".."
import "Tiles.js" as Tiles

Item {
    id: ctl

    // --------------------------------------------------------------- liens avec Plasma (voir main.qml)
    property var backend                      // run(cmd, cb), spawn(cmd), config, saveConfig(key, value)
    property bool expanded: true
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

    component AmbDot: AmbianceDot {
        id: dot
        required property var modelData
        amb: modelData
        active: ctl.ambianceId === modelData.id
        ring: ctl.t.acc
        edge: Qt.rgba(Qt.color(ctl.t.tx).r, Qt.color(ctl.t.tx).g, Qt.color(ctl.t.tx).b, 0.22)
        onClicked: ctl.setAmbiance(modelData.id)
        onHovered: (on) => { if (on) ctl.showTip(dot, modelData.name); else ctl.hideTip(dot) }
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
    function saveData() { dataRev++; backend.saveConfig("dataJson", JSON.stringify(store)) }
    Component.onCompleted: { loadData(); refreshState() }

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
    readonly property var visibleTiles: pageList.map((x, i) => ({ id: x.id, cs: x.cs, rs: x.rs, idx: i })).filter(x => Tiles.sizes[x.id] && Tiles.available(x.id, hw))
    readonly property var packed: Tiles.pack(visibleTiles)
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
        const u = ctl.fr ? ["o", "Ko", "Mo", "Go", "To"] : ["B", "KB", "MB", "GB", "TB"]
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
                    Repeater { model: Amb.list.filter(a => a.light); delegate: AmbDot {} }
                    Rectangle { width: 1; height: 16; anchors.verticalCenter: parent.verticalCenter; color: ctl.t.mu; opacity: 0.35 }
                    Repeater { model: Amb.list.filter(a => !a.light); delegate: AmbDot {} }
                }
            }
            // ambiance claire : version claire ou sombre (même fond d'écran), retenue pour chaque ambiance
            IconButton { visible: Theme.hasDark; cc: ctl; size: 38; round: true; icon: Theme.isDark ? "moon" : "sun"; bg: ctl.t.tl
                tip: Theme.isDark ? ctl.tr("Version sombre · cliquer pour la version claire", "Dark version · click for the light one")
                                  : ctl.tr("Version claire · cliquer pour la version sombre (même fond d'écran)", "Light version · click for the dark one (same wallpaper)")
                onClicked: Theme.setDark(!Theme.isDark) }
            IconButton { cc: ctl; size: 38; round: true; icon: "gear"; bg: ctl.t.tl; tip: ctl.tr("Réglages", "Settings"); active: ctl.settingsOpen; onClicked: { ctl.settingsOpen = !ctl.settingsOpen; ctl.catalogOpen = false } }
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
        contentHeight: Math.max(1, ctl.packed.rows) * (ctl.cellH + ctl.gap) - ctl.gap + (ctl.edit ? ctl.cellH + ctl.gap : 0)
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentHeight > height && !ctl.dragging

        Repeater {
            model: ctl.visibleTiles
            delegate: Tile {
                required property var modelData
                required property int index
                cc: ctl
                tileId: modelData.id
                cs: modelData.cs; rs: modelData.rs
                listIndex: modelData.idx
                readonly property var p: ctl.packed.pos[index] || { row: 0, col: 0 }
                x: p.col * (ctl.cellW + ctl.gap)
                y: p.row * (ctl.cellH + ctl.gap)
                width: cs * ctl.cellW + (cs - 1) * ctl.gap
                height: rs * ctl.cellH + (rs - 1) * ctl.gap
                Behavior on x { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                Behavior on y { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
            }
        }
        Rectangle {   // + Ajouter une tuile
            visible: ctl.edit
            x: 0; y: Math.max(0, ctl.packed.rows) * (ctl.cellH + ctl.gap)
            width: ctl.cellW; height: ctl.cellH; radius: ctl.t.radiusTile
            color: "transparent"; border.width: 2; border.color: ctl.t.acc
            Icon { anchors.centerIn: parent; name: "plus"; size: 22; color: ctl.t.acc }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: ctl.catalogOpen = !ctl.catalogOpen }
        }
    }

    // glisser-déposer : l'index de la tuile sous le curseur
    property bool dragging: false
    function tileIndexAt(px, py) {
        const gx = px - gridArea.x, gy = py - gridArea.y + gridArea.contentY
        for (let i = 0; i < visibleTiles.length; i++) {
            const p = packed.pos[i], v = visibleTiles[i]
            const x0 = p.col * (cellW + gap), y0 = p.row * (cellH + gap)
            if (gx >= x0 && gx <= x0 + v.cs * cellW + (v.cs - 1) * gap && gy >= y0 && gy <= y0 + v.rs * cellH + (v.rs - 1) * gap) return v.idx
        }
        return -1
    }
    function moveTile(from, to) {
        if (from === to || to < 0) return
        const l = pageList.slice(); const it = l.splice(from, 1)[0]; l.splice(to, 0, it); setPage(l)
    }
    function resizeTile(idx, cs, rs) {
        const l = pageList.slice(); const s = Tiles.snap(l[idx].id, cs, rs)
        if (l[idx].cs === s[0] && l[idx].rs === s[1]) return
        l[idx] = { id: l[idx].id, cs: s[0], rs: s[1] }; setPage(l)
    }
    function removeTile(idx) { const l = pageList.slice(); l.splice(idx, 1); setPage(l) }
    function addTile(id) { const s = Tiles.sizes[id][0]; setPage(pageList.concat([{ id: id, cs: s[0], rs: s[1] }])) }
    function tileName(id) { return Tiles.names[id] ? Tiles.names[id][fr ? 0 : 1] : id }
    function modeName(m) { return ({ normal: "Normal", jeu: tr("Jeu", "Gaming"), video: tr("Vidéo", "Video"), travail: tr("Travail", "Work"), custom: "Custom" })[m] || m }
    function tileMenu(idx) {
        const x = pageList[idx]; if (!x) return []
        const extra = x.id === "clocks" ? [{ label: tr("Choisir les villes…", "Choose cities…"), icon: "globe", action: () => { clocksOpen = true } }, { sep: true }] : []
        return [{ sec: tileName(x.id) }].concat(extra).concat(Tiles.sizes[x.id].map(s => ({ label: s[0] + " × " + s[1], icon: "resize", checked: x.cs === s[0] && x.rs === s[1], action: () => resizeTile(idx, s[0], s[1]) })))
            .concat([{ sep: true }, { label: tr("Modifier la disposition", "Edit layout"), icon: "edit", action: () => { edit = true } },
                     { label: tr("Retirer la tuile", "Remove tile"), icon: "trash", danger: true, action: () => removeTile(idx) }])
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
        NumberAnimation { id: tipIn; target: tip; property: "opacity"; from: 0; to: 1; duration: 160 }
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
