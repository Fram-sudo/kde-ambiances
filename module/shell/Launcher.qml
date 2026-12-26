// Lanceur unique : Meta seul, Meta+Espace, Meta+A ou le bouton de la pastille de gauche.
// Vide : tes logiciels épinglés, les plus utilisés, tes derniers fichiers, puis tous les logiciels.
// Quand tu tapes : logiciels, fichiers, réglages (les tiens et ceux de KDE), ambiances, calcul, web.
// À droite, ce qu'on peut faire avec le résultat choisi. Flèches, Entrée, Tab pour changer de filtre.
// Clic droit sur un logiciel : épingler / désépingler.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import "components"
import "Ambiances.js" as Amb

PanelWindow {
    id: ln
    property var modelData
    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ambiances-launcher"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    property bool open: false
    visible: open || box.opacity > 0.01

    readonly property var t: Theme.t
    readonly property int cols: 6
    property int filter: 0          // 0 tout, 1 applis, 2 fichiers, 3 réglages, 4 ambiances
    readonly property bool searching: query.trim() !== ""
    property string query: ""

    // ------------------------------------------------------------------ données
    readonly property var all: {
        const a = DesktopEntries.applications ? DesktopEntries.applications.values : []
        return a.filter(e => !e.noDisplay).sort((x, y) => x.name.localeCompare(y.name))
    }
    function byId(id) { return all.find(e => e.id === id) || null }
    readonly property var pins: (Config.launcherPins || []).map(byId).filter(e => e)
    readonly property var frequent: {
        const u = Config.appUsage || {}
        return Object.keys(u).sort((a, b) => u[b] - u[a]).map(byId)
            .filter(e => e && pins.indexOf(e) < 0).slice(0, cols)
    }
    function isPinned(e) { return (Config.launcherPins || []).indexOf(e.id) >= 0 }
    function togglePin(e) {
        const l = (Config.launcherPins || []).slice(), i = l.indexOf(e.id)
        if (i >= 0) l.splice(i, 1); else l.push(e.id)
        Config.launcherPins = l.slice(0, cols)
    }
    // petite calculatrice : chiffres et opérateurs seulement (12*7, 2^10, (3+4)/2, 15 %)
    readonly property string calc: {
        const q = query.trim()
        if (!/[0-9]/.test(q) || !/[+\-*/^%x×÷]/.test(q) || !/^[0-9+\-*/().,%^x×÷\s]+$/.test(q)) return ""
        try {
            const v = Function('"use strict"; return (' + q.replace(/,/g, ".").replace(/[x×]/g, "*").replace(/÷/g, "/").replace(/\^/g, "**").replace(/(\d+(?:\.\d+)?)\s*%/g, "($1/100)") + ")")()
            if (typeof v !== "number" || !isFinite(v)) return ""
            return String(Math.round(v * 1e10) / 1e10).replace(".", Config.fr ? "," : ".")
        } catch (e) { return "" }
    }

    // ---- fichiers et pages de réglages de KDE : demandés à l'aide
    property var files: []
    property var recents: []
    property var kcms: []
    component Ask: Process { property var done; stdout: StdioCollector { onStreamFinished: { let o = null; try { o = JSON.parse(text) } catch (e) {} if (o) done(o) } } }
    Ask { id: fileAsk; property string q: ""; done: o => { if (q === ln.query.trim()) ln.files = o } }
    Ask { id: recentAsk; command: [ShellState.bin + "ambiance-helper", "recents"]; done: o => ln.recents = o }
    Ask { id: kcmAsk; command: [ShellState.bin + "ambiance-helper", "kcms", Config.fr ? "fr" : "en"]; done: o => ln.kcms = o }
    Timer { id: fileWait; interval: 160; onTriggered: { if (fileAsk.running) { restart(); return } const q = ln.query.trim(); if (q.length < 2) return; fileAsk.q = q; fileAsk.command = [ShellState.bin + "ambiance-helper", "files", q]; fileAsk.running = true } }
    onQueryChanged: { if (query.trim().length < 2) files = []; else fileWait.restart() }

    // ---- nos réglages et actions
    function setTab(t) { ShellState.openSettings(t) }
    readonly property var acts: {
        const T = Config.tr
        return [["monitor", T("Pastilles et dock", "Pills and dock"), T("Ce qui reste affiché, ce qui se cache", "What stays, what hides"), "écran cacher garder verre animations hide keep glass", () => setTab("barre")],
            ["palette", T("Ambiances", "Ambiances"), T("Au démarrage, selon l'heure, version sombre", "At startup, by time of day, dark version"), "apparence sombre dark theme police accent appearance", () => setTab("look")],
            ["image", T("Fond d'écran", "Wallpaper"), T("Animé ou fixe, effet avec la musique", "Animated or still, effect with music"), "effet sonore musique visualiseur animé music sound", () => setTab("fond")],
            ["scan", T("Captures", "Captures"), T("Dossier, format, délai", "Folder, format, delay"), "screenshot", () => setTab("cap")],
            ["bell", "Notifications", T("Où elles arrivent, combien de temps", "Where and how long"), "", () => setTab("notif")],
            ["lock", T("Écran verrouillé et veille", "Lock screen and sleep"), T("Musique, notifications, délais", "Music, notifications, delays"), "verrouillage inactivité idle", () => setTab("lock")],
            ["grid", T("Dispositions", "Layouts"), T("Tes grilles de tuiles", "Your tile grids"), "", () => setTab("lays")],
            ["layers", "Modes", T("Jeu, Vidéo, Travail", "Gaming, Video, Work"), "", () => setTab("modes")],
            ["kbd", T("Raccourcis des ambiances", "Ambiances shortcuts"), T("Changer les touches", "Change the keys"), "clavier keyboard", () => setTab("keys")],
            ["gear", T("Ville, langue, heure", "City, language, time"), T("Météo, agenda, flux RSS", "Weather, agenda, RSS"), "", () => setTab("gen")],
            ["scan", T("Capturer une zone", "Capture a region"), "Meta+Maj+S", "screenshot", () => ShellState.capture("zone")],
            ["window", T("Capturer une fenêtre", "Capture a window"), "Meta+Impr", "screenshot", () => ShellState.capture("fenetre")],
            ["video", T("Filmer l'écran", "Record the screen"), "Meta+Maj+R", "video", () => ShellState.capture("video")],
            ["edit", T("Modifier les tuiles", "Edit tiles"), T("Déplacer, agrandir, ajouter", "Move, resize, add"), "centre", () => ShellState.editTiles()],
            ["lock", T("Verrouiller", "Lock"), "Meta+L", "", () => ShellState.leave("lock")],
            ["moon", T("Mettre en veille", "Sleep"), "", "suspend", () => ShellState.leave("sleep")],
            ["power", T("Quitter", "Leave"), T("Éteindre, redémarrer, fermer la session", "Shut down, restart, log out"), "arreter shutdown logout", () => ShellState.leave("")]]
            .map(a => ({ kind: "act", icon: a[0], name: a[1], sub: a[2], words: a[3], run: a[4] }))
    }

    // ------------------------------------------------------------------ recherche
    function nrm(s) { return String(s || "").toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "") }
    function rank(q, name, sub, words) {
        const n = nrm(name)
        if (n.indexOf(q) === 0) return 300
        if (n.split(/[\s\-_.'’]/).some(w => w.indexOf(q) === 0)) return 200
        if (n.indexOf(q) >= 0) return 120
        if (nrm(words).indexOf(q) >= 0) return 70
        return nrm(sub).indexOf(q) >= 0 ? 60 : 0
    }
    function best(list, max) { return list.filter(x => x.s > 0).sort((a, b) => b.s - a.s).slice(0, max).map(x => x.it) }
    function when(t) { const d = new Date(t), k = Math.floor((new Date().setHours(23, 59, 59) - t) / 86400000)
        return k === 0 ? Config.tr("aujourd'hui", "today") : k === 1 ? Config.tr("hier", "yesterday") : d.toLocaleDateString(Qt.locale(Config.fr ? "fr_FR" : "en_GB"), "d MMM yyyy") }
    function fileIcon(f) { return f.isDir ? "folder" : /\.(png|jpe?g|webp|gif|svg|avif)$/i.test(f.name) ? "image" : /\.(mp4|mkv|webm|mov|avi)$/i.test(f.name) ? "film" : /\.(mp3|flac|ogg|wav|opus|m4a)$/i.test(f.name) ? "music" : /\.(sh|py|js|c|cpp|rs|qml|go)$/i.test(f.name) ? "term" : "note" }
    function fileItem(f) { return { kind: "file", icon: fileIcon(f), name: f.name, sub: f.dir + ", " + when(f.t), f: f } }
    function appItem(e) { return { kind: "app", e: e, name: e.name, sub: e.genericName || e.comment || "" } }
    function ambItem(a) { return { kind: "amb", a: a, name: a.name, sub: a.id === Theme.id ? Config.tr("Ambiance en cours", "Current ambiance") : Config.tr("Passer dans cette ambiance", "Switch to this ambiance") } }
    function kcmItem(k) { return { kind: "kcm", k: k, icon: "gear", name: k.name, sub: k.desc || Config.tr("Réglages de KDE", "KDE settings") } }

    // la liste affichée : { sec } = titre, { tiles } = rangée de logiciels, sinon un résultat
    readonly property var lines: {
        const T = Config.tr, q = nrm(query.trim()), f = filter, r = [], u = Config.appUsage || {}
        const sec = (t, items) => { if (items.length) { r.push({ sec: t }); items.forEach(i => r.push({ it: i })) } }
        const tiles = (t, list) => { if (!list.length) return; r.push({ sec: t }); for (let i = 0; i < list.length; i += cols) r.push({ tiles: list.slice(i, i + cols).map(appItem) }) }
        if (!q) {
            if (f < 2) { if (pins.length) tiles(T("Épinglés", "Pinned"), pins); tiles(T("Les plus utilisés", "Most used"), frequent) }
            if (f === 0) sec(T("Récents", "Recent"), recents.slice(0, 3).map(fileItem))
            if (f < 2) tiles(T("Tous les logiciels", "All apps"), all)
            if (f === 2) sec(T("Récents", "Recent"), recents.map(fileItem))
            if (f === 3) { sec("Ambiances", acts); sec("KDE", kcms.map(kcmItem)) }
            if (f === 4) sec("Ambiances", Amb.list.map(ambItem))
            return r
        }
        if (calc && !f) r.push({ it: { kind: "calc", icon: "calc", name: query.trim() + " = " + calc, sub: T("Entrée pour copier le résultat", "Enter to copy the result") } })
        const groups = []
        const add = (n, title, list, max) => { if (!f || f === n) { const sc = list.map(x => ({ it: x, s: rank(q, x.name, x.sub, x.words) })); const b = best(sc.map(x => x.it.kind === "app" && x.s ? { it: x.it, s: x.s + Math.min(50, u[x.it.e.id] || 0) } : x), max); if (b.length) groups.push({ t: title, l: b, s: Math.max.apply(null, sc.map(x => x.s)) - n }) } }
        add(1, T("Applis", "Apps"), all.map(e => Object.assign(appItem(e), { words: (e.keywords || []).join(" ") + " " + (e.execString || "") })), f ? 14 : 5)
        if (!f || f === 2) { const l = files.slice(0, f ? 12 : 4).map(fileItem); if (l.length) groups.push({ t: T("Fichiers", "Files"), l: l, s: rank(q, l[0].name, "", "") - 2 }) }
        add(3, T("Réglages", "Settings"), acts.concat(kcms.map(k => Object.assign(kcmItem(k), { words: k.words }))), f ? 14 : 4)
        add(4, "Ambiances", Amb.list.map(ambItem).map(x => Object.assign(x, { sub: x.sub })), f ? 12 : 3)
        groups.sort((a, b) => b.s - a.s).forEach(g => sec(g.t, g.l))
        r.push({ sec: T("Ailleurs", "Elsewhere") })
        r.push({ it: { kind: "web", icon: "globe", name: T("Chercher « ", "Search \"") + query.trim() + T(" » sur le web", "\" on the web"), sub: T("Dans ton navigateur", "In your browser") } })
        r.push({ it: { kind: "search", icon: "search", name: T("Chercher partout", "Search everywhere"), sub: "KRunner" } })
        return r
    }
    // lignes navigables au clavier : { l: numéro dans lines, n: nombre d'éléments }
    readonly property var nav: { const r = []; lines.forEach((x, i) => { if (!x.sec) r.push({ l: i, n: x.tiles ? x.tiles.length : 1 }) }); return r }
    property int selR: 0
    property int selC: 0
    readonly property var cur: { const v = nav[selR]; if (!v) return null; const x = lines[v.l]; return x ? (x.tiles ? x.tiles[Math.min(selC, x.tiles.length - 1)] : x.it) : null }
    property string navKey: query + "/" + filter
    onNavKeyChanged: { selR = 0; selC = 0; list.positionViewAtBeginning() }
    onNavChanged: if (selR >= nav.length) { selR = 0; selC = 0 }
    function isSel(line, c) { const v = nav[selR]; return !!v && v.l === line && selC === c }
    function select(line, c) { const r = nav.findIndex(v => v.l === line); if (r >= 0) { selR = r; selC = c } }
    function move(dr, dc) {
        if (!nav.length) return
        if (dc) {
            let c = selC + dc, r = selR
            if (c < 0 && r > 0) { r--; c = nav[r].n - 1 } else if (c >= nav[r].n && r < nav.length - 1) { r++; c = 0 }
            selR = r; selC = Math.max(0, Math.min(nav[r].n - 1, c))
        } else { selR = Math.max(0, Math.min(nav.length - 1, selR + dr)); selC = Math.min(selC, nav[selR].n - 1) }
        if (selR === 0) list.positionViewAtBeginning(); else list.positionViewAtIndex(nav[selR].l, ListView.Contain)
    }
    function setFilter(i) { filter = (i + 5) % 5; if (filter === 3 && !kcms.length) kcmAsk.running = true; field.forceActiveFocus() }

    // ------------------------------------------------------------------ actions
    // Meta seul peut arriver par deux chemins (KWin et kglobalaccel) : un seul appui compte
    property double lastToggle: 0
    function toggle() {
        const now = Date.now(); if (now - lastToggle < 300) return; lastToggle = now
        if (open) close(); else reveal()
    }
    function reveal() {
        ShellState.hideAll()
        field.text = ""; query = ""; filter = 0; selR = 0; selC = 0; files = []; list.positionViewAtBeginning()
        recentAsk.running = true; if (!kcms.length) kcmAsk.running = true
        open = true; focusT.restart()
    }
    function close() { open = false }
    function sh(p) { return "'" + String(p).replace(/'/g, "'\\''") + "'" }
    function activate(it) {
        if (!it) return
        if (it.kind === "app") { close(); ShellState.openApp(it.e.id, it.e.id) }
        else if (it.kind === "calc") { Quickshell.execDetached(["wl-copy", calc]); close() }
        else if (it.kind === "file") { close(); ShellState.openCmd("xdg-open " + sh(it.f.path)) }
        else if (it.kind === "act") { close(); it.run() }
        else if (it.kind === "kcm") { close(); ShellState.openCmd("systemsettings " + it.k.id) }
        else if (it.kind === "amb") { close(); if (it.a.id !== Theme.id) Theme.apply(it.a.id) }
        else if (it.kind === "web") { const q = query.trim(); close(); ShellState.openCmd("if [ \"$(xdg-settings get default-web-browser 2>/dev/null)\" = firefox.desktop ]; then firefox --search " + sh(q) + "; else xdg-open " + sh("https://duckduckgo.com/?q=" + encodeURIComponent(q)) + "; fi") }
        else if (it.kind === "search") searchEverywhere()
    }
    function searchEverywhere() {
        const q = query.trim()
        close()
        ShellState.quiet("gdbus call --session --dest org.kde.krunner --object-path /App --method org.kde.krunner.App.query " + sh(q) + " || krunner")
    }
    function inDock(e) { return (Config.launchers || []).some(x => ShellState.appKey(x) === ShellState.appKey(e.id)) }
    function toggleDock(e) { const l = (Config.launchers || []).filter(x => ShellState.appKey(x) !== ShellState.appKey(e.id)); if (l.length === (Config.launchers || []).length) l.push(e.id); Config.launchers = l }
    // ce qu'on peut faire avec le résultat choisi : [icône, texte, action]
    readonly property var doable: {
        const it = cur, T = Config.tr
        if (!it) return []
        if (it.kind === "app") {
            const e = it.e, r = [["playi", T("Ouvrir", "Open"), () => activate(it)]]
            Array.from(e.actions || []).slice(0, 4).forEach(a => r.push(["right", a.name, () => { close(); a.execute() }]))
            r.push(["pin", isPinned(e) ? T("Retirer des épinglés", "Unpin") : T("Épingler ici", "Pin here"), () => togglePin(e)])
            r.push(["grid", inDock(e) ? T("Retirer du dock", "Remove from dock") : T("Mettre dans le dock", "Add to dock"), () => toggleDock(e)])
            return r
        }
        if (it.kind === "file") return [["playi", T("Ouvrir", "Open"), () => activate(it)], ["folder", T("Montrer le dossier", "Show in folder"), () => { close(); ShellState.openCmd("dolphin --select " + sh(it.f.path)) }],
            ["clip", T("Copier le chemin", "Copy path"), () => { Quickshell.execDetached(["wl-copy", it.f.path]); close() }]]
        if (it.kind === "calc") return [["clip", T("Copier le résultat", "Copy result"), () => activate(it)]]
        if (it.kind === "amb") return [["palette", T("Changer d'ambiance", "Switch ambiance"), () => activate(it)]]
        return [["playi", T("Ouvrir", "Open"), () => activate(it)]]
    }
    Connections { target: Bridge; function onLauncherRequested() { ln.toggle() } }
    Connections { target: ShellState; function onHideAllRequested() { ln.close() } }
    Timer { id: focusT; interval: 30; onTriggered: field.forceActiveFocus() }

    // ------------------------------------------------------------------ dessin
    MouseArea { anchors.fill: parent; onClicked: ln.close() }
    BackgroundEffect.blurRegion: Region { x: ln.open && Config.glass ? box.x : 0; y: ln.open && Config.glass ? box.y : 0; width: ln.open && Config.glass ? box.width : 0; height: ln.open && Config.glass ? box.height : 0; radius: box.radius }

    component Txt: Text { color: ln.t.tx; font.family: ln.t.fontBody; font.pixelSize: 14; elide: Text.ElideRight; textFormat: Text.PlainText }
    component Key: Rectangle { property alias text: kt.text; width: Math.max(26, kt.implicitWidth + 16); height: 24; radius: 8; color: ln.t.surf; Txt { id: kt; anchors.centerIn: parent; font.pixelSize: 12; font.weight: Font.Bold; color: ln.t.mu } }
    component AppIcon: Image { property var e; sourceSize.width: 96; sourceSize.height: 96; fillMode: Image.PreserveAspectFit; smooth: true; mipmap: true; cache: false
        source: e ? Quickshell.iconPath(e.icon || "application-x-executable", "application-x-executable") : "" }
    // icône d'un résultat : logiciel, emblème d'une ambiance, ou pictogramme
    component Pic: Item { id: pc; property var it; property real s: 42
        width: s; height: s
        AppIcon { visible: !!pc.it && pc.it.kind === "app"; anchors.fill: parent; anchors.margins: pc.s * 0.04; e: pc.it && pc.it.kind === "app" ? pc.it.e : null }
        Rectangle { visible: !!pc.it && pc.it.kind !== "app"; anchors.fill: parent; radius: pc.s * 0.29; color: pc.it && pc.it.kind === "amb" ? pc.it.a.bg : ln.t.surf
            Emblem { visible: !!pc.it && pc.it.kind === "amb"; anchors.centerIn: parent; size: pc.s * 0.6; amb: pc.it && pc.it.kind === "amb" ? pc.it.a.id : Theme.id; color: pc.it && pc.it.kind === "amb" ? pc.it.a.acc : "white"; hole: pc.it && pc.it.kind === "amb" ? pc.it.a.bg : "black" }
            Icon { visible: !!pc.it && pc.it.kind !== "amb"; anchors.centerIn: parent; name: pc.it && pc.it.icon ? pc.it.icon : "circle"; size: Math.round(pc.s * 0.48); color: ln.t.at } } }

    Glass {
        id: box
        width: Math.min(ln.width - 80, 940); height: Math.min(ln.height - 240, 610)
        x: (parent.width - width) / 2; y: Math.max(80, (parent.height - height) * 0.32); radius: Math.min(ln.t.radius + 4, 30)
        opacity: ln.open ? 1 : 0; scale: ln.open ? 1 : 0.97
        Behavior on opacity { NumberAnimation { duration: Motion.fast; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: Motion.normal; easing.type: Easing.OutBack } }
        MouseArea { anchors.fill: parent }

        Item { id: head; width: parent.width; height: 74
            Icon { x: 26; anchors.verticalCenter: parent.verticalCenter; name: "search"; size: 25; color: ln.t.at }
            TextInput {
                id: field
                x: 68; width: parent.width - 150; anchors.verticalCenter: parent.verticalCenter
                color: ln.t.tx; font.family: ln.t.fontBody; font.pixelSize: 23; font.weight: Font.Medium; clip: true; selectByMouse: true; selectionColor: Theme.acc; selectedTextColor: ln.t.af
                onTextChanged: ln.query = text
                Keys.onEscapePressed: ln.close()
                Keys.onReturnPressed: ln.activate(ln.cur)
                Keys.onEnterPressed: ln.activate(ln.cur)
                Keys.onUpPressed: ln.move(-1, 0)
                Keys.onDownPressed: ln.move(1, 0)
                Keys.onLeftPressed: (k) => { if (!ln.searching) ln.move(0, -1); else k.accepted = false }
                Keys.onRightPressed: (k) => { if (!ln.searching) ln.move(0, 1); else k.accepted = false }
                Keys.onTabPressed: ln.setFilter(ln.filter + 1)
                Keys.onBacktabPressed: ln.setFilter(ln.filter - 1)
                Text { visible: !parent.text; anchors.verticalCenter: parent.verticalCenter; width: parent.width; elide: Text.ElideRight
                    text: Config.tr("Une appli, un fichier, un calcul, une ambiance", "An app, a file, a calculation, an ambiance"); color: ln.t.mu; font: parent.font }
            }
            Key { anchors.right: parent.right; anchors.rightMargin: 24; anchors.verticalCenter: parent.verticalCenter; text: "Meta" }
        }
        Row { id: chips; x: 22; y: head.height; spacing: 8
            Repeater { model: [["spark", "Tout", "All"], ["apps", "Applis", "Apps"], ["folder", "Fichiers", "Files"], ["gear", "Réglages", "Settings"], ["palette", "Ambiances", "Ambiances"]]
                delegate: Rectangle { id: ch; required property var modelData; required property int index; readonly property bool on: ln.filter === index; width: cr.width + 28; height: 34; radius: 17; color: on ? Theme.acc : chm.containsMouse ? ln.t.track : ln.t.surf
                    Behavior on color { ColorAnimation { duration: Motion.fast } }
                    Row { id: cr; anchors.centerIn: parent; spacing: 8
                        Icon { name: ch.modelData[0]; size: 15; color: ch.on ? ln.t.af : ln.t.tx; anchors.verticalCenter: parent.verticalCenter }
                        Txt { text: Config.fr ? ch.modelData[1] : ch.modelData[2]; font.pixelSize: 13; font.weight: Font.Bold; color: ch.on ? ln.t.af : ln.t.tx; anchors.verticalCenter: parent.verticalCenter } }
                    MouseArea { id: chm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ln.setFilter(ch.index) } } }
        }
        Rectangle { id: hr; y: chips.y + chips.height + 14; width: parent.width; height: 1; color: ln.t.track }
        Rectangle { x: list.x + list.width + 11; y: hr.y; width: 1; height: foot.y - y; color: ln.t.track }

        ListView {
            id: list
            x: 12; y: hr.y + 8; width: parent.width - 312 - 24; height: foot.y - y - 4
            clip: true; boundsBehavior: Flickable.StopAtBounds; reuseItems: false; cacheBuffer: 600
            model: ln.open || box.opacity > 0.01 ? ln.lines : []
            delegate: Item {
                id: li
                required property var modelData
                required property int index
                width: list.width; height: modelData.sec ? 32 : modelData.tiles ? 104 : 58
                Txt { visible: !!li.modelData.sec; x: 12; anchors.bottom: parent.bottom; anchors.bottomMargin: 6; text: li.modelData.sec || ""; font.pixelSize: 12; font.weight: Font.Bold; color: ln.t.mu }
                Row { visible: !!li.modelData.tiles
                    Repeater { model: li.modelData.tiles || []
                        delegate: Item { id: at; required property var modelData; required property int index; readonly property bool sel: ln.isSel(li.index, index)
                            width: list.width / ln.cols; height: 104
                            Rectangle { anchors.fill: parent; anchors.margins: 3; radius: ln.t.radiusTile; color: at.sel ? ln.t.soft : "transparent" }
                            AppIcon { anchors.horizontalCenter: parent.horizontalCenter; y: 13; width: 50; height: 50; e: at.modelData.e; scale: am.containsMouse ? 1.08 : 1; Behavior on scale { NumberAnimation { duration: Motion.fast } } }
                            Txt { y: 71; x: 6; width: parent.width - 12; horizontalAlignment: Text.AlignHCenter; text: at.modelData.name; font.pixelSize: 13; font.weight: Font.DemiBold }
                            Icon { visible: ln.isPinned(at.modelData.e); x: parent.width - 24; y: 10; name: "pin"; size: 12; color: ln.t.at }
                            MouseArea { id: am; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; acceptedButtons: Qt.LeftButton | Qt.RightButton
                                onPositionChanged: ln.select(li.index, at.index)
                                onClicked: (m) => { if (m.button === Qt.RightButton) ln.togglePin(at.modelData.e); else ln.activate(at.modelData) } } } } }
                Rectangle { id: rs; visible: !!li.modelData.it; readonly property bool sel: ln.isSel(li.index, 0); anchors.fill: parent; anchors.topMargin: 1; anchors.bottomMargin: 1; radius: ln.t.radiusTile; color: sel ? ln.t.soft : "transparent"
                    Pic { id: pic; x: 11; anchors.verticalCenter: parent.verticalCenter; it: li.modelData.it || null }
                    Column { x: 67; width: parent.width - x - (rs.sel ? 92 : 14); anchors.verticalCenter: parent.verticalCenter; spacing: 1
                        Txt { width: parent.width; text: li.modelData.it ? li.modelData.it.name : ""; font.pixelSize: 15; font.weight: Font.Bold }
                        Txt { width: parent.width; visible: text !== ""; text: li.modelData.it ? li.modelData.it.sub || "" : ""; font.pixelSize: 12; color: ln.t.mu } }
                    Key { visible: rs.sel; anchors.right: parent.right; anchors.rightMargin: 13; anchors.verticalCenter: parent.verticalCenter; text: Config.tr("Entrée", "Enter") }
                    MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onPositionChanged: ln.select(li.index, 0)
                        onClicked: (m) => { const it = li.modelData.it; if (m.button === Qt.RightButton) { if (it.kind === "app") ln.togglePin(it.e) } else ln.activate(it) } } }
            }
        }
        ScrollHint { target: list; color: Theme.solid; accent: ln.t.acc }

        // ---- à droite : le résultat choisi et ce qu'on peut en faire
        Column {
            id: side
            visible: !!ln.cur
            x: list.x + list.width + 34; width: box.width - x - 24; y: hr.y + 26; spacing: 5
            readonly property string shot: !ln.cur ? "" : ln.cur.kind === "amb" ? "file://" + Quickshell.env("HOME") + "/.local/share/wallpapers/Ambiances/ambiance-" + ln.cur.a.id + ".jpg" : ln.cur.kind === "file" && ln.cur.icon === "image" ? "file://" + ln.cur.f.path : ""
            RoundArt { visible: side.shot !== ""; width: parent.width; height: width * 0.56; radius: ln.t.radiusTile; source: side.shot }
            Pic { visible: side.shot === ""; s: 92; anchors.horizontalCenter: parent.horizontalCenter; it: ln.cur }
            Item { width: 1; height: 8 }
            Txt { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: ln.cur ? ln.cur.name : ""; font.pixelSize: 19; font.weight: Font.Bold; wrapMode: Text.Wrap; maximumLineCount: 2 }
            Txt { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: ln.cur ? ln.cur.sub || "" : ""; font.pixelSize: 13; color: ln.t.mu; wrapMode: Text.Wrap; maximumLineCount: 2 }
            Item { width: 1; height: 8 }
            Repeater { model: ln.doable
                delegate: Rectangle { id: dob; required property var modelData; width: side.width; height: 40; radius: ln.t.radiusTile; color: dm.containsMouse ? ln.t.track : ln.t.surf
                    Icon { x: 13; anchors.verticalCenter: parent.verticalCenter; name: dob.modelData[0]; size: 16; color: ln.t.at }
                    Txt { x: 40; width: parent.width - 50; anchors.verticalCenter: parent.verticalCenter; text: dob.modelData[1]; font.weight: Font.DemiBold }
                    MouseArea { id: dm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: dob.modelData[2]() } } }
        }

        Item { id: foot; anchors.bottom: parent.bottom; width: parent.width; height: 44
            Rectangle { width: parent.width; height: 1; color: ln.t.track }
            component Hint: Row { property alias k: hk.text; property alias text: ht.text; spacing: 8; Key { id: hk } Txt { id: ht; font.pixelSize: 13; color: ln.t.mu; anchors.verticalCenter: parent.verticalCenter } }
            Row { x: 22; anchors.verticalCenter: parent.verticalCenter; spacing: 20
                Hint { k: "↑ ↓"; text: Config.tr("choisir", "choose") } Hint { k: Config.tr("Entrée", "Enter"); text: Config.tr("ouvrir", "open") } Hint { k: "Tab"; text: Config.tr("filtre suivant", "next filter") } }
            Hint { anchors.right: parent.right; anchors.rightMargin: 22; anchors.verticalCenter: parent.verticalCenter; k: Config.tr("Échap", "Esc"); text: Config.tr("fermer", "close") } }
    }
}
