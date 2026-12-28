// Lanceur unique : Meta seul, Meta+Espace, Meta+A ou le bouton de la pastille de gauche.
// Vide : tes huit logiciels (épinglés d'abord), tes derniers fichiers, et tous les logiciels si on déplie.
// Quand tu tapes : le meilleur résultat en grand, prêt à lancer. Fenêtres ouvertes, logiciels, fichiers,
// ambiances, réglages, presse-papiers. Il comprend aussi des demandes : minuteur, volume, éteindre dans...,
// conversions, heure ailleurs, « yt lofi », « :feu », calcul. Voir ask().
// Entrée lance, flèche droite complète, Alt+2 prend le deuxième. Il retient ce que tu choisis.
import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import "components"
import "Ambiances.js" as Amb
import "Emoji.js" as Emoji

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
    readonly property bool alive: open || box.opacity > 0.01

    readonly property var t: Theme.t
    readonly property int cols: 8
    property string query: ""
    readonly property string q0: query.trim()
    readonly property bool searching: q0 !== ""
    property bool showAll: false

    // ------------------------------------------------------------------ données
    readonly property var all: {
        const a = DesktopEntries.applications ? DesktopEntries.applications.values : []
        return a.filter(e => !e.noDisplay).sort((x, y) => x.name.localeCompare(y.name))
    }
    function byId(id) { return all.find(e => e.id === id) || null }
    readonly property var pins: (Config.launcherPins || []).map(byId).filter(e => e)
    // les huit de l'accueil : épinglés, puis les plus utilisés, puis ceux du dock pour finir la rangée
    readonly property var mine: {
        const u = Config.appUsage || {}, r = pins.slice()
        const add = e => { if (e && r.length < cols && r.indexOf(e) < 0) r.push(e) }
        Object.keys(u).sort((a, b) => u[b] - u[a]).map(byId).forEach(add)
        ;(Config.launchers || []).map(byId).forEach(add)
        return r.slice(0, cols)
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
    // ---- fichiers, pages de réglages de KDE, presse-papiers, heure d'une ville : demandés à l'aide
    property var files: []
    property var recents: []
    property var kcms: []
    property var clips: []
    property var town: null
    property bool phone: false
    component Ask: Process { property var done; stdout: StdioCollector { onStreamFinished: { let o = null; try { o = JSON.parse(text) } catch (e) {} done(o) } } }
    function helper(p, args) { p.command = [ShellState.bin + "ambiance-helper"].concat(args); p.running = true }
    Ask { id: fileAsk; property string q: ""; done: o => { if (o && q === ln.q0) ln.files = o } }
    Ask { id: recentAsk; done: o => { if (o) ln.recents = o } }
    Ask { id: kcmAsk; done: o => { if (o) ln.kcms = o } }
    Ask { id: clipAsk; done: o => { if (o) ln.clips = o.filter(x => !x.img && !x.sec) } }
    Ask { id: townAsk; property string q: ""; done: o => ln.town = o ? Object.assign({ q: q }, o) : null }
    Ask { id: phoneAsk; done: o => ln.phone = !!(o && o.connected) }
    Ask { id: brightAsk; done: o => ln.brightNow = o && o.brightness != null ? o.brightness : -1 }
    property int brightNow: -1
    Timer { id: fileWait; interval: 160; onTriggered: { if (fileAsk.running) { restart(); return } if (ln.q0.length < 2) return; fileAsk.q = ln.q0; ln.helper(fileAsk, ["files", ln.q0]) } }
    Timer { id: townWait; interval: 120; onTriggered: { const w = ln.townOf(ln.nrm(ln.q0)); if (w.length < 3 || (ln.town && ln.town.q === w)) return; if (townAsk.running) { restart(); return } townAsk.q = w; ln.helper(townAsk, ["zone", w]) } }
    onQueryChanged: { sel = 0; val = -1; if (q0.length < 2) files = []; else fileWait.restart(); if (townOf(nrm(q0))) townWait.restart(); list.positionViewAtBeginning() }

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

    // ------------------------------------------------------------------ demandes
    readonly property int tick: clockT.n      // les heures affichées (« il sonne à ») suivent l'horloge
    Timer { id: clockT; property int n: 0; interval: 10000; repeat: true; running: ln.open; onTriggered: n++ }
    function at(min) { return Qt.formatTime(new Date(Date.now() + min * 60000), Config.use12h ? "h:mm AP" : "HH:mm") }
    function mins(n, u) { return u[0] === "h" ? n * 60 : u[0] === "s" ? n / 60 : n }
    function span(min) { return Pomo.span(min * 60) }
    function townOf(n) { const m = n.match(/^(?:quelle heure (?:est-il )?|il est quelle heure |heure |what time is it |time )(?:a |au |aux |en |in |at )?(.{3,})$/); return m ? m[1].trim() : "" }
    readonly property var units: { const T = Config.tr, u = {}, add = (k, n, f, g) => k.split(" ").forEach(x => u[x] = [n, f, g])
        add("km", "km", 1000, 1); add("m metre metres meters", "m", 1, 1); add("cm", "cm", 0.01, 1); add("mm", "mm", 0.001, 1); add("mile miles", "miles", 1609.344, 1); add("pouce pouces inch inches", T("pouces", "inches"), 0.0254, 1); add("pied pieds feet foot ft", T("pieds", "feet"), 0.3048, 1); add("yard yards", "yards", 0.9144, 1)
        add("kg kilo kilos", "kg", 1, 2); add("g grammes grams", "g", 0.001, 2); add("mg", "mg", 0.000001, 2); add("livre livres lb lbs pounds", T("livres", "lb"), 0.45359237, 2); add("once onces oz", "oz", 0.028349523, 2)
        add("ko kb", T("Ko", "KB"), 1e3, 3); add("mo mb", T("Mo", "MB"), 1e6, 3); add("go gb", T("Go", "GB"), 1e9, 3); add("to tb", T("To", "TB"), 1e12, 3); add("mio mib", T("Mio", "MiB"), 1048576, 3); add("gio gib", T("Gio", "GiB"), 1073741824, 3); add("tio tib", T("Tio", "TiB"), 1099511627776, 3)
        add("l litre litres liters", "L", 1, 4); add("cl", "cL", 0.01, 4); add("ml", "mL", 0.001, 4); add("gallon gallons", "gallons", 3.785411784, 4)
        add("km/h kmh", "km/h", 1, 5); add("mph", "mph", 1.609344, 5); add("m/s", "m/s", 3.6, 5)
        add("s sec secondes seconds", "s", 1, 6); add("min minutes", "min", 60, 6); add("h heure heures hours", "h", 3600, 6); add("j jour jours days", T("jours", "days"), 86400, 6)
        add("c °c celsius", "°C", 0, 7); add("f °f fahrenheit", "°F", 0, 7); return u }
    function num(v) { const r = Math.abs(v) >= 100 ? Math.round(v * 100) / 100 : Number(v.toPrecision(5)); const p = String(r).split("."); p[0] = p[0].replace(/\B(?=(\d{3})+(?!\d))/g, Config.fr ? "\u202f" : ","); return p.join(Config.fr ? "," : ".") }
    readonly property var sites: ({ yt: ["YouTube", "https://www.youtube.com/results?search_query="], gh: ["GitHub", "https://github.com/search?q="], w: [Config.tr("Wikipédia", "Wikipedia"), Config.fr ? "https://fr.wikipedia.org/w/index.php?search=" : "https://en.wikipedia.org/w/index.php?search="], maps: ["OpenStreetMap", "https://www.openstreetmap.org/search?query="], aur: ["AUR", "https://aur.archlinux.org/packages?K="] })
    // ce que la phrase demande : une réponse ou une action, avant toute recherche. null : rien de spécial
    readonly property var answer: { tick; return q0 ? ask(q0, nrm(q0)) : null }
    function ask(q, n) {
        const T = Config.tr; let m
        const mk = (type, icon, name, sub, go, run, more) => Object.assign({ kind: "ask", type: type, icon: icon, name: name, sub: sub, go: go, run: run }, more || {})
        if (/^(annuler|cancel|stop|arreter?)( (l'|le |the )?(extinction|arret|minuteur|timer|veille|shutdown))?$/.test(n) && (ShellState.planned || Pomo.on)) {
            const p = ShellState.planned
            if (p) return mk("big", "x", T("Annuler : ", "Cancel: ") + ShellState.plannedName(p.kind).toLowerCase(), T("Prévu à ", "Planned at ") + Qt.formatTime(new Date(p.at), "HH:mm"), T("Annuler", "Cancel"), () => ShellState.unplan(), { big: Qt.formatTime(new Date(p.at), "HH:mm"), under: ShellState.plannedName(p.kind) })
            return mk("big", "x", T("Arrêter le minuteur", "Stop the timer"), T("Il reste ", "Left: ") + Pomo.text, T("Arrêter", "Stop"), () => Pomo.stop(), { big: Pomo.text, under: T("Temps restant", "Time left") })
        }
        if (m = n.match(/^(?:minuteur|minuterie|timer|chrono)(?: (?:de |dans |of |for )?(\d+(?:[.,]\d+)?) ?(h|heures?|hours?|m|min|minutes?|s|sec|secondes?|seconds?)?)?$/)) {
            const d = Math.min(1439, m[1] ? mins(parseFloat(m[1].replace(",", ".")), m[2] || "min") : 10); if (d <= 0) return null
            return mk("timer", "timer", T("Minuteur de ", "Timer: ") + span(d), T("Il sonne à ", "Rings at ") + at(d) + T(". Tu le verras dans la pastille", ". You'll see it in the pill"), T("Lancer", "Start"), () => Pomo.start(d * 60, true), { d: d })
        }
        if (m = n.match(/^(volume|son|sound|luminosite|lumiere|brightness)(?: (?:a |to )?(\d{1,3}) ?%?)?$/)) {
            const v = m[1][0] === "v" || m[1][0] === "s", now = v ? Math.round(Audio.volume * 100) : brightNow
            const x = Math.max(v ? 0 : 1, Math.min(100, m[2] === undefined ? (now < 0 ? 70 : now) : +m[2]))
            return mk("slide", v ? "vol" : "sun", (v ? "Volume" : T("Luminosité", "Brightness")) + T(" à ", " at ") + (val >= 0 ? val : x) + " %", now >= 0 ? T("En ce moment : ", "Right now: ") + now + " %" : T("Écran principal", "Main screen"), T("Régler", "Set"), () => slide(v, val >= 0 ? val : x), { x: x, v: v })
        }
        if (m = n.match(/^(?:ne pas deranger|silence|dnd|do not disturb)(?: (?:pendant |for )?(\d+) ?(h|min|m)?)?$/)) {
            const d = m[1] ? mins(+m[1], m[2] || "min") : 60; if (d < 1) return null
            return mk("big", "belloff", T("Ne pas déranger pendant ", "Do not disturb for ") + span(d), T("Les notifications reviennent à ", "Notifications come back at ") + at(d), T("Activer", "Turn on"), () => Quickshell.execDetached([ShellState.bin + "ambiance-helper", "dnd-set", "on", String(Math.round(d))]), { big: at(d), under: T("Retour des notifications", "Notifications back") })
        }
        if (m = n.match(/^(eteindre|arreter le pc|shut ?down|power off|redemarrer|restart|reboot|veille|mettre en veille|sleep|suspend|verrouiller|lock)(?: (?:dans|in) (\d+) ?(h|heures?|hours?|min|m|minutes?)?)?$/)) {
            const k = /^(red|res|reb)/.test(m[1]) ? "restart" : /^(veille|mettre|sleep|susp)/.test(m[1]) ? "sleep" : /^(verr|lock)/.test(m[1]) ? "lock" : "power", d = m[2] ? mins(+m[2], m[3] || "min") : 0
            const name = { power: T("Éteindre", "Shut down"), restart: T("Redémarrer", "Restart"), sleep: T("Mettre en veille", "Sleep"), lock: T("Verrouiller", "Lock") }[k], icon = { power: "power", restart: "restart", sleep: "moon", lock: "lock" }[k]
            return d ? mk("big", icon, name + T(" dans ", " in ") + span(d), T("Prévenu une minute avant. Tu peux annuler d'ici là", "You're told a minute before, and can cancel until then"), T("Programmer", "Schedule"), () => ShellState.plan(k, d), { big: at(d), under: name })
                     : mk("icon", icon, name, k === "lock" || k === "sleep" ? T("Tout de suite", "Right away") : T("Avec le délai pour changer d'avis", "With time to change your mind"), name, () => ShellState.leave(k))
        }
        if (m = n.match(/^(-?[\d ]*[.,]?\d+) ?(°?[a-z]+(?:\/[a-z]+)?) (?:en|vers|to|in|=|->) (°?[a-z]+(?:\/[a-z]+)?)$/)) {
            const a = units[m[2]], b = units[m[3]], x = parseFloat(m[1].replace(/ /g, "").replace(",", "."))
            if (a && b && a[2] === b[2] && a[0] !== b[0] && !isNaN(x)) {
                const r = num(a[2] === 7 ? (a[0] === "°C" ? x * 9 / 5 + 32 : (x - 32) * 5 / 9) : x * a[1] / b[1]) + " " + b[0], from = num(x) + " " + a[0]
                return mk("conv", "swap", r, from, T("Copier", "Copy"), () => copy(r), { from: from, res: r })
            }
        }
        const w = townOf(n)
        if (w && town && town.q === w) {
            const d = new Date(Date.now() + (town.off + new Date().getTimezoneOffset()) * 60000), h = Qt.formatTime(d, Config.use12h ? "h:mm AP" : "HH:mm"), day = d.toLocaleDateString(Qt.locale(Config.fr ? "fr_FR" : "en_GB"), "dddd d MMMM")
            return mk("big", "globe", h + T(" à ", " in ") + town.name, day, T("Copier", "Copy"), () => copy(h), { big: h, under: town.name })
        }
        if (m = q.match(/^(yt|gh|w|maps|aur)\s+(.+)$/i)) { const s = sites[m[1].toLowerCase()], x = m[2]
            return mk("icon", "globe", T("« ", "\"") + x + T(" » sur ", "\" on ") + s[0], T("Va droit au site", "Straight to the site"), T("Ouvrir", "Open"), () => ShellState.openCmd("xdg-open " + sh(s[1] + encodeURIComponent(x)))) }
        if (n[0] === ":" && n.length > 2) { const l = Emoji.find(n.slice(1).trim(), 12)
            if (l.length) return mk("emoji", "smile", l.slice(0, 6).join("  "), T("Clique, ou Entrée pour copier le premier", "Click one, or Enter to copy the first"), T("Copier", "Copy"), () => copy(l[0]), { l: l }) }
        if (calc) return mk("conv", "calc", calc, q, T("Copier", "Copy"), () => copy(calc), { from: q, res: calc })
        return null
    }
    function copy(x) { Quickshell.execDetached(["wl-copy", "--", x]) }
    // volume et luminosité : le curseur agit en direct
    property int val: -1
    function slide(v, x) { if (v) Audio.setVolume(x / 100); else { brightT.x = x; brightT.restart() } }
    Timer { id: brightT; property int x: 0; interval: 60; onTriggered: { if (brightSet.running) { restart(); return } ln.helper(brightSet, ["bright", String(x)]) } }
    Process { id: brightSet }
    readonly property bool wantsBright: !!answer && answer.type === "slide" && !answer.v
    onWantsBrightChanged: if (wantsBright && brightNow < 0) helper(brightAsk, ["bright"])

    // ------------------------------------------------------------------ recherche
    function nrm(s) { return String(s || "").toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "") }
    function rank(q, name, sub, words) {
        const n = nrm(name)
        if (n.indexOf(q) === 0) return 300
        if (n.split(/[\s\-_.,'’\/]/).some(w => w.indexOf(q) === 0)) return 200
        if (n.indexOf(q) >= 0) return 120
        if (nrm(words).indexOf(q) >= 0) return 70
        return nrm(sub).indexOf(q) >= 0 ? 60 : 0
    }
    function when(t) { const d = new Date(t), k = Math.floor((new Date().setHours(23, 59, 59) - t) / 86400000)
        return k === 0 ? Config.tr("aujourd'hui", "today") : k === 1 ? Config.tr("hier", "yesterday") : d.toLocaleDateString(Qt.locale(Config.fr ? "fr_FR" : "en_GB"), "d MMM yyyy") }
    function fileIcon(f) { return f.isDir ? "folder" : /\.(png|jpe?g|webp|gif|svg|avif)$/i.test(f.name) ? "image" : /\.(mp4|mkv|webm|mov|avi)$/i.test(f.name) ? "film" : /\.(mp3|flac|ogg|wav|opus|m4a)$/i.test(f.name) ? "music" : /\.(sh|py|js|c|cpp|rs|qml|go)$/i.test(f.name) ? "term" : "note" }
    function appItem(e) { return { kind: "app", key: "app:" + e.id, e: e, name: e.name, sub: e.genericName || e.comment || "", go: Config.tr("Ouvrir", "Open") } }
    function fileItem(f) { return { kind: "file", key: "file:" + f.path, icon: fileIcon(f), name: f.name, sub: f.dir + ", " + when(f.t), f: f, go: Config.tr("Ouvrir", "Open") } }
    function ambItem(a) { return { kind: "amb", key: "amb:" + a.id, a: a, name: a.name, sub: a.id === Theme.id ? Config.tr("Ambiance en cours", "Current ambiance") : Config.tr("Passer dans cette ambiance", "Switch to this ambiance"), go: Config.tr("Appliquer", "Apply") } }
    function kcmItem(k) { return { kind: "kcm", key: "kcm:" + k.id, k: k, icon: "gear", name: k.name, sub: k.desc || Config.tr("Réglages de KDE", "KDE settings"), words: k.words, go: Config.tr("Ouvrir", "Open") } }
    function winEntry(w) { return DesktopEntries.byId(w.appId || w.cls) || DesktopEntries.heuristicLookup(w.appId || w.cls) }
    function deskName(w) { const l = Bridge.desktops || [], d = l.find(x => (w.desktops || []).indexOf(x.id) >= 0); return l.length > 1 && d ? d.name : "" }
    function winItem(w) { const e = winEntry(w), a = e ? e.name : w.cls, d = deskName(w); return { kind: "win", key: "", w: w, e: e, app: a, name: String(w.title || a).replace(/\s+[—–-]\s+(Mozilla )?[^—–-]+$/, "") || a, sub: a + (d ? ", " + d : ""), go: Config.tr("Y aller", "Go there") } }
    function clipItem(c) { return { kind: "clip", key: "", c: c, icon: "clip", name: c.label || c.text, sub: Config.tr("Presse-papiers", "Clipboard"), words: c.text, go: Config.tr("Copier", "Copy") } }
    function windowsOf(e) { return (Bridge.windows || []).filter(w => { const x = winEntry(w); return x && x.id === e.id }) }

    // résultats : le meilleur en premier (c'est lui qu'Entrée lance), les autres par groupe
    readonly property var found: {
        const T = Config.tr, q = nrm(q0), u = Config.appUsage || {}, r = []
        if (!q) return r
        const max = answer ? 4 : 9
        const add = (g, items, n, k) => items.map(it => ({ it: it, s: rank(q, it.name, it.sub, it.words) * (k || 1) + (it.plus || 0) })).filter(x => x.s >= 50).sort((a, b) => b.s - a.s).slice(0, n).forEach(x => r.push(Object.assign(x.it, { g: g, s: x.s })))
        if (q[0] !== ":") {
            add(T("Applis", "Apps"), all.map(e => Object.assign(appItem(e), { words: (e.keywords || []).join(" ") + " " + (e.execString || "") })).map(it => rank(q, it.name, it.sub, it.words) ? Object.assign(it, { plus: Math.min(50, u[it.e.id] || 0) }) : it), 4)
            add(T("Fenêtres ouvertes", "Open windows"), (Bridge.windows || []).map(winItem), 4)
            add(T("Fichiers", "Files"), files.map(fileItem), 4, 0.95)
            add("Ambiances", Amb.list.map(ambItem), 3)
            add(T("Réglages", "Settings"), acts.map(a => Object.assign({}, a, { key: "act:" + a.name, go: T("Ouvrir", "Open") })).concat(kcms.map(kcmItem)), 3, 0.9)
            if (q.length > 2) add(T("Copié récemment", "Copied recently"), clips.map(clipItem), 2, 0.8)
        }
        let best = -1; const mem = (Config.launcherMemory || {})[q]
        r.forEach((x, i) => { if (best < 0 || x.s > r[best].s) best = i })
        if (mem) { const i = r.findIndex(x => x.key === mem); if (i >= 0) best = i }
        const top = answer || (best >= 0 ? r.splice(best, 1)[0] : null)
        const order = []; r.forEach(x => { if (order.indexOf(x.g) < 0) order.push(x.g) })
        order.sort((a, b) => Math.max(...r.filter(x => x.g === b).map(x => x.s)) - Math.max(...r.filter(x => x.g === a).map(x => x.s)))
        const l = []; order.forEach(g => r.filter(x => x.g === g).forEach(x => l.push(x)))
        const res = (top ? [top] : []).concat(l.slice(0, max))
        const g = T("Ailleurs", "Elsewhere")
        res.push({ kind: "web", g: g, icon: "globe", name: T("Chercher « ", "Search \"") + q0 + T(" » sur le web", "\" on the web"), sub: T("Dans ton navigateur", "In your browser"), go: T("Chercher", "Search") })
        res.push({ kind: "search", g: g, icon: "search", name: T("Chercher partout", "Search everywhere"), sub: "KRunner", go: T("Chercher", "Search") })
        return res
    }
    // ce que montre la liste : le premier en grand, puis { sec } = titre ou un résultat ; i = son numéro
    readonly property var lines: { const r = []; let g = ""; found.forEach((x, i) => { if (i && x.g !== g) { g = x.g; r.push({ sec: g }) } r.push({ it: x, i: i }) }); return r }
    // accueil : rangées pour le clavier
    readonly property var home: searching ? [] : [mine.map(appItem), recents.slice(0, 3).map(fileItem)].concat(showAll ? rowsOf(all.map(appItem)) : []).filter(x => x.length)
    function rowsOf(l) { const r = []; for (let i = 0; i < l.length; i += cols) r.push(l.slice(i, i + cols)); return r }
    property int sel: 0          // résultat choisi, ou logiciel de l'accueil dans l'ordre de lecture
    readonly property int count: searching ? found.length : home.reduce((a, r) => a + r.length, 0)
    onCountChanged: if (sel >= count) sel = Math.max(0, count - 1)
    readonly property var cur: { if (searching) return found[sel] || null; let i = sel; for (const r of home) { if (i < r.length) return r[i]; i -= r.length } return null }
    // la fin du mot, en gris
    readonly property string ghost: { const x = found[0]; return searching && x && x.kind !== "ask" && x.kind !== "web" && nrm(x.name).indexOf(nrm(query)) === 0 && nrm(x.name).length === x.name.length ? x.name.slice(query.length) : "" }

    function move(dr, dc) {
        if (searching) { sel = Math.max(0, Math.min(count - 1, sel + dr)); const l = lines.findIndex(x => x.i === sel); if (sel === 0) list.positionViewAtBeginning(); else if (sel === count - 1) list.positionViewAtEnd(); else list.positionViewAtIndex(l, ListView.Contain); return }
        if (dc) { sel = Math.max(0, Math.min(count - 1, sel + dc)); show(); return }
        let i = sel, r = 0; while (r < home.length && i >= home[r].length) { i -= home[r].length; r++ }
        const to = Math.max(0, Math.min(home.length - 1, r + dr)); if (to === r) return
        const n = home[r].length, k = home[to].length, c = n === k ? i : Math.min(k - 1, Math.floor((i + 0.5) / (n === 3 ? 3 : cols) * (k === 3 ? 3 : cols)))
        sel = home.slice(0, to).reduce((a, x) => a + x.length, 0) + Math.max(0, c); show()
    }
    function show() { if (!showAll) return; let i = sel, r = 0; while (r < home.length && i >= home[r].length) { i -= home[r].length; r++ } const first = home.length - rowsOf(all).length
        if (r < first) { hf.contentY = 0; return } const y = allG.y + (r - first) * 88; if (y < hf.contentY + 30) hf.contentY = Math.max(0, y - 30); else if (y + 88 > hf.contentY + hf.height) hf.contentY = Math.min(hf.contentHeight - hf.height, y + 100 - hf.height) }

    // la souris ne choisit que si elle bouge vraiment (pas quand la liste change dessous)
    property point mouse: Qt.point(-1, -1)
    function hover(o, m, n) { const p = o.mapToItem(null, m.x, m.y), was = mouse; mouse = Qt.point(p.x, p.y); if (was.x >= 0 && Math.abs(p.x - was.x) + Math.abs(p.y - was.y) > 1) sel = n }

    // ------------------------------------------------------------------ actions
    // Meta seul peut arriver par deux chemins (KWin et kglobalaccel) : un seul appui compte
    property double lastToggle: 0
    function toggle() {
        const now = Date.now(); if (now - lastToggle < 300) return; lastToggle = now
        if (open) close(); else reveal()
    }
    function reveal() {
        ShellState.hideAll()
        field.text = ""; query = ""; sel = 0; files = []; town = null; brightNow = -1; showAll = false; mouse = Qt.point(-1, -1); hf.contentY = 0; hintT.n = 0
        helper(recentAsk, ["recents"]); helper(clipAsk, ["clip-list"]); helper(phoneAsk, ["phone"]); if (!kcms.length) helper(kcmAsk, ["kcms", Config.fr ? "fr" : "en"])
        open = true; focusT.restart()
    }
    function close() { open = false }
    function sh(p) { return "'" + String(p).replace(/'/g, "'\\''") + "'" }
    // retient ce que tu prends pour ce que tu as tapé : la prochaine fois, c'est en premier
    function learn(it) {
        const q = nrm(q0); if (!q || !it.key || q.length > 24) return
        const m = Object.assign({}, Config.launcherMemory || {}); delete m[q]; m[q] = it.key
        const k = Object.keys(m); while (k.length > 120) delete m[k.shift()]
        Config.launcherMemory = m
    }
    function activate(it) {
        if (!it) return
        const q = q0; if (searching) learn(it)
        close()
        if (it.kind === "app") ShellState.openApp(it.e.id, it.e.id)
        else if (it.kind === "win") Bridge.activate(it.w.id)
        else if (it.kind === "file") ShellState.openCmd("xdg-open " + sh(it.f.path))
        else if (it.kind === "act" || it.kind === "ask") it.run()
        else if (it.kind === "kcm") ShellState.openCmd("systemsettings " + it.k.id)
        else if (it.kind === "clip") Quickshell.execDetached([ShellState.bin + "ambiance-helper", "clip-copy", String(it.c.id)])
        else if (it.kind === "amb") { if (it.a.id !== Theme.id) Theme.apply(it.a.id) }
        else if (it.kind === "web") ShellState.openCmd("if [ \"$(xdg-settings get default-web-browser 2>/dev/null)\" = firefox.desktop ]; then firefox --search " + sh(q) + "; else xdg-open " + sh("https://duckduckgo.com/?q=" + encodeURIComponent(q)) + "; fi")
        else if (it.kind === "search") ShellState.quiet("gdbus call --session --dest org.kde.krunner --object-path /App --method org.kde.krunner.App.query " + sh(q) + " || krunner")
    }
    function inDock(e) { return (Config.launchers || []).some(x => ShellState.appKey(x) === ShellState.appKey(e.id)) }
    function toggleDock(e) { const l = (Config.launchers || []).filter(x => ShellState.appKey(x) !== ShellState.appKey(e.id)); if (l.length === (Config.launchers || []).length) l.push(e.id); Config.launchers = l }
    function type(x) { field.text = x; field.forceActiveFocus() }
    // ce qu'on peut faire avec le résultat choisi : [icône, texte, action]
    readonly property var doable: {
        const it = cur, T = Config.tr
        if (!it || !searching) return []
        if (it.kind === "app" || (it.kind === "win" && it.e)) {
            const e = it.e, r = []
            // ses fenêtres, si elles ne sont pas déjà dans la liste
            if (!found.some(x => x.kind === "win" && x.e === e)) windowsOf(e).slice(0, 3).map(winItem).forEach(w => r.push(["window", w.name, () => { close(); Bridge.activate(w.w.id) }]))
            Array.from(e.actions || []).slice(0, 3).forEach(a => r.push(["right", a.name, () => { close(); a.execute() }]))
            if (it.kind === "app") r.push(["pin", isPinned(e) ? T("Retirer de l'accueil", "Remove from home") : T("Garder à l'accueil", "Keep on home"), () => togglePin(e)])
            r.push(["grid", inDock(e) ? T("Retirer du dock", "Remove from dock") : T("Mettre dans le dock", "Add to dock"), () => toggleDock(e)])
            return r.slice(0, 6)
        }
        if (it.kind === "file") { const r = [["folder", T("Montrer le dossier", "Show in folder"), () => { close(); ShellState.openCmd("dolphin --select " + sh(it.f.path)) }], ["copy", T("Copier le chemin", "Copy path"), () => { copy(it.f.path); close() }]]
            if (phone && !it.f.isDir) r.push(["send", T("Envoyer au téléphone", "Send to phone"), () => { Quickshell.execDetached([ShellState.bin + "ambiance-helper", "phone-send", "file", it.f.path]); close() }])
            return r }
        if (it.type === "timer") return [5, 15, 25].map(n => ["", n + " min", () => type(T("minuteur ", "timer ") + n + " min")])
        if (it.type === "conv") return [["copy", T("Copier le calcul entier", "Copy the whole line"), () => { copy(it.from + " = " + it.res); close() }]]
        return []
    }
    Connections { target: Bridge; function onLauncherRequested() { ln.toggle() } }
    Connections { target: ShellState; function onHideAllRequested() { ln.close() } }
    Timer { id: focusT; interval: 30; onTriggered: field.forceActiveFocus() }
    // Alt + la touche du haut, quelle que soit la disposition du clavier (AZERTY : pas besoin de Maj)
    function altKey(k) { const c = k.nativeScanCode; return c >= 10 && c <= 18 ? c - 9 : k.key >= Qt.Key_1 && k.key <= Qt.Key_9 ? k.key - Qt.Key_0 : 0 }

    // ------------------------------------------------------------------ dessin
    MouseArea { anchors.fill: parent; onClicked: ln.close() }
    BackgroundEffect.blurRegion: Region { x: ln.open && Config.glass ? box.x : 0; y: ln.open && Config.glass ? box.y : 0; width: ln.open && Config.glass ? box.width : 0; height: ln.open && Config.glass ? box.height : 0; radius: box.radius }

    component Txt: Text { color: ln.t.tx; font.family: ln.t.fontBody; font.pixelSize: 14; elide: Text.ElideRight; textFormat: Text.PlainText }
    component Key: Rectangle { property alias text: kt.text; property alias ink: kt.color; width: Math.max(26, kt.implicitWidth + 16); height: 24; radius: 8; color: ln.t.surf; Txt { id: kt; anchors.centerIn: parent; font.pixelSize: 12; font.weight: Font.Bold; color: ln.t.mu } }
    component AppIcon: Image { property var e; sourceSize.width: 96; sourceSize.height: 96; fillMode: Image.PreserveAspectFit; smooth: true; mipmap: true; cache: false
        source: e ? Quickshell.iconPath(e.icon || "application-x-executable", "application-x-executable") : "" }
    // aperçu d'un fichier : l'image, la miniature de Dolphin, ou une petite page dessinée
    component Page: Item { id: pg; property var f; property string icon: "note"
        readonly property string pic: !f ? "" : icon === "image" ? "file://" + f.path : f.thumb ? "file://" + f.thumb : ""
        RoundArt { id: pa; anchors.fill: parent; radius: Math.min(14, pg.width * 0.12); source: pg.pic }
        Rectangle { visible: !pa.ready; anchors.fill: parent; radius: Math.min(14, pg.width * 0.12); color: pg.icon === "note" ? "#fbfaf7" : ln.t.surf
            Icon { visible: pg.icon !== "note"; anchors.centerIn: parent; name: pg.icon; size: pg.width * 0.42; color: ln.t.at }
            Column { visible: pg.icon === "note"; x: pg.width * 0.14; y: pg.width * 0.15; width: pg.width * 0.72; spacing: pg.width * 0.075
                Repeater { model: [0.6, 1, 1, 0.8, 0, 1, 0.9, 0.55]; delegate: Rectangle { required property real modelData; required property int index; width: parent.width * modelData; height: pg.width * (index ? 0.045 : 0.09); radius: height / 2; color: index ? "#cbc7d2" : "#6d6678" } } } } }
    // icône d'un résultat : logiciel, emblème d'une ambiance, image, ou pictogramme
    component Pic: Item { id: pc; property var it; property real s: 42; property bool lit: false
        readonly property string k: it ? it.kind : ""
        readonly property bool isApp: k === "app" || (k === "win" && !!it.e)
        width: s; height: s
        AppIcon { visible: pc.isApp; anchors.fill: parent; anchors.margins: pc.s * 0.04; e: pc.isApp ? pc.it.e : null }
        Rectangle { visible: !pc.isApp; anchors.fill: parent; radius: pc.s * 0.29; color: pc.k === "amb" ? pc.it.a.bg : pc.lit ? Qt.alpha(ln.t.af, 0.18) : ln.t.surf
            Emblem { visible: pc.k === "amb"; anchors.centerIn: parent; size: pc.s * 0.6; amb: pc.k === "amb" ? pc.it.a.id : Theme.id; color: pc.k === "amb" ? pc.it.a.acc : "white"; hole: pc.k === "amb" ? pc.it.a.bg : "black" }
            Icon { visible: pc.k !== "amb" && !th.ready; anchors.centerIn: parent; name: pc.it && pc.it.icon ? pc.it.icon : "circle"; size: Math.round(pc.s * 0.48); color: pc.lit ? ln.t.af : ln.t.at }
            RoundArt { id: th; anchors.fill: parent; radius: pc.s * 0.29; source: pc.k === "file" ? (pc.it.icon === "image" ? "file://" + pc.it.f.path : pc.it.f.thumb ? "file://" + pc.it.f.thumb : "") : "" } } }
    component Tile: Item { id: at; property var it; property int n; readonly property bool on: ln.sel === n && !ln.searching
        width: hf.width / ln.cols; height: 88
        Rectangle { anchors.fill: parent; anchors.margins: 2; radius: ln.t.radiusTile; color: at.on ? ln.t.soft : "transparent" }
        AppIcon { anchors.horizontalCenter: parent.horizontalCenter; y: 12; width: 46; height: 46; e: at.it ? at.it.e : null; scale: at.on ? 1.08 : 1; Behavior on scale { NumberAnimation { duration: Motion.normal; easing.type: Easing.OutBack } } }
        Txt { y: 65; x: 6; width: parent.width - 12; horizontalAlignment: Text.AlignHCenter; text: at.it ? at.it.name : ""; font.pixelSize: 13; font.weight: Font.DemiBold }
        Icon { visible: !!at.it && ln.isPinned(at.it.e); x: parent.width - 22; y: 9; name: "pin"; size: 11; color: ln.t.at }
        MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; acceptedButtons: Qt.LeftButton | Qt.RightButton
            onPositionChanged: (m) => ln.hover(at, m, at.n)
            onClicked: (m) => { if (m.button === Qt.RightButton) ln.togglePin(at.it.e); else ln.activate(at.it) } } }

    Glass {
        id: box
        readonly property real max: Math.min(ln.height - 200, 560)
        width: Math.min(ln.width - 80, 880)
        height: ln.searching ? Math.min(max, ln.answer && ln.found.length < 6 ? 396 : 540) : Math.min(max, 74 + 1 + hf.contentHeight + 45)
        Behavior on height { enabled: ln.open && box.opacity > 0.9; NumberAnimation { duration: Motion.fast; easing.type: Easing.OutCubic } }
        x: (parent.width - width) / 2; y: Math.max(80, (parent.height - 610) * 0.32); radius: Math.min(ln.t.radius + 4, 30)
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
                readonly property bool atEnd: cursorPosition === text.length && !selectedText
                function complete() { if (ln.ghost && atEnd) { text += ln.ghost; return true } return false }
                Keys.onEscapePressed: ln.close()
                Keys.onReturnPressed: ln.activate(ln.cur)
                Keys.onEnterPressed: ln.activate(ln.cur)
                Keys.onUpPressed: ln.move(-1, 0)
                Keys.onDownPressed: ln.move(1, 0)
                Keys.onLeftPressed: (k) => { if (!ln.searching) ln.move(0, -1); else k.accepted = false }
                Keys.onRightPressed: (k) => { if (!ln.searching) ln.move(0, 1); else if (!complete()) k.accepted = false }
                Keys.onTabPressed: { if (!ln.searching) ln.showAll = !ln.showAll; else complete() }
                Keys.onPressed: (k) => { if (!(k.modifiers & Qt.AltModifier) || (k.modifiers & Qt.ControlModifier)) return; const n = ln.altKey(k); if (n) { k.accepted = true; if (n <= ln.count) { ln.sel = n - 1; ln.activate(ln.cur) } } }
                Text { visible: !parent.text; anchors.verticalCenter: parent.verticalCenter; width: parent.width; elide: Text.ElideRight
                    text: hintT.list[hintT.n]; color: ln.t.mu; font: parent.font }
            }
            Text { visible: ln.ghost !== "" && field.contentWidth < field.width - 40; x: field.x + field.contentWidth; width: field.width - field.contentWidth; anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight; text: ln.ghost; color: ln.t.mu; opacity: 0.7; font: field.font; textFormat: Text.PlainText }
            Key { anchors.right: parent.right; anchors.rightMargin: 24; anchors.verticalCenter: parent.verticalCenter; text: "Meta" }
        }
        // ce qu'on peut taper, à tour de rôle
        Timer { id: hintT; property int n: 0; interval: 2800; repeat: true; running: ln.open && !field.text; onTriggered: n = (n + 1) % list.length
            readonly property var list: { const T = Config.tr, e = (a, b) => T("Essaie « " + a + " »", "Try \"" + b + "\""); return [T("Une appli, un fichier, une question", "An app, a file, a question"), e("minuteur 10 min", "timer 10 min"), e("25 km en miles", "25 km to miles"), e("heure à Tokyo", "time in Tokyo"), e("volume 30", "volume 30"), e("yt lofi", "yt lofi"), e(":feu", ":fire"), e("éteindre dans 30 min", "shut down in 30 min")] } }
        Rectangle { id: hr; y: head.height; width: parent.width; height: 1; color: ln.t.track }

        // ---- accueil
        Flickable {
            id: hf
            visible: !ln.searching; x: 18; width: parent.width - 36; y: hr.y + 1; height: foot.y - y
            contentHeight: hc.height + 20; clip: true; boundsBehavior: Flickable.StopAtBounds; interactive: contentHeight > height + 1
            Column {
                id: hc; width: parent.width; y: 12; spacing: 6
                Row { Repeater { model: ln.alive ? ln.mine : []; delegate: Tile { required property var modelData; required property int index; it: ln.appItem(modelData); n: index } } }
                Txt { visible: ln.recents.length > 0; x: 10; height: 24; verticalAlignment: Text.AlignVCenter; text: Config.tr("Continuer", "Carry on"); font.pixelSize: 12; font.weight: Font.Bold; color: ln.t.mu }
                Row { spacing: 10; x: 4; visible: ln.recents.length > 0
                    Repeater { model: ln.alive ? ln.recents.slice(0, 3) : []
                        delegate: Rectangle { id: rc; required property var modelData; required property int index; readonly property int n: ln.mine.length + index; readonly property bool on: ln.sel === n; readonly property var it: ln.fileItem(modelData)
                            width: (hc.width - 28) / 3; height: 76; radius: ln.t.radiusTile; color: on ? ln.t.soft : ln.t.surf
                            Page { x: 11; anchors.verticalCenter: parent.verticalCenter; width: 44; height: 54; f: rc.modelData; icon: rc.it.icon }
                            Column { x: 68; width: parent.width - 80; anchors.verticalCenter: parent.verticalCenter; spacing: 2
                                Txt { width: parent.width; text: rc.modelData.name; font.weight: Font.Bold; elide: Text.ElideMiddle }
                                Txt { width: parent.width; text: rc.it.sub; font.pixelSize: 12; color: ln.t.mu; elide: Text.ElideMiddle } }
                            MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onPositionChanged: (m) => ln.hover(rc, m, rc.n); onClicked: ln.activate(rc.it) } } } }
                Item { visible: ln.showAll; width: 1; height: 1 }
                Flow { id: allG; visible: ln.showAll; width: parent.width
                    Repeater { model: ln.alive && ln.showAll ? ln.all : []; delegate: Tile { required property var modelData; required property int index; it: ln.appItem(modelData); n: ln.mine.length + Math.min(3, ln.recents.length) + index } } }
                Rectangle { anchors.horizontalCenter: parent.horizontalCenter; width: mr.width + 28; height: 34; radius: 17; color: mm.containsMouse ? ln.t.surf : "transparent"
                    Row { id: mr; anchors.centerIn: parent; spacing: 7
                        Txt { text: ln.showAll ? Config.tr("Réduire", "Show less") : Config.tr("Toutes les applis", "All apps"); font.pixelSize: 13; font.weight: Font.Bold; color: ln.t.mu }
                        Icon { name: ln.showAll ? "up" : "down"; size: 14; color: ln.t.mu; anchors.verticalCenter: parent.verticalCenter } }
                    MouseArea { id: mm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { ln.showAll = !ln.showAll; hf.contentY = 0; field.forceActiveFocus() } } }
            }
        }
        ScrollHint { visible: hf.visible; target: hf; barOut: 12; color: Theme.solid; accent: ln.t.acc }

        // ---- résultats
        ListView {
            id: list
            visible: ln.searching; x: 12; y: hr.y + 1; width: parent.width - 290 - 24; height: foot.y - y
            topMargin: 11; bottomMargin: 8; clip: true; boundsBehavior: Flickable.StopAtBounds; reuseItems: false; cacheBuffer: 600
            model: ln.alive ? ln.lines : []
            delegate: Item {
                id: li
                required property var modelData
                required property int index
                readonly property var it: modelData.it || null
                readonly property bool first: modelData.i === 0
                readonly property bool on: !!it && ln.sel === modelData.i
                width: list.width; height: modelData.sec ? 32 : first ? 88 : 56
                Txt { visible: !!li.modelData.sec; x: 12; anchors.bottom: parent.bottom; anchors.bottomMargin: 6; text: li.modelData.sec || ""; font.pixelSize: 12; font.weight: Font.Bold; color: ln.t.mu }
                Rectangle { visible: !!li.it; anchors.fill: parent; anchors.topMargin: 1; anchors.bottomMargin: li.first ? 5 : 1; radius: li.first ? Theme.rc : ln.t.radiusTile; color: li.first ? (li.on ? Theme.acc : ln.t.surf) : li.on ? ln.t.soft : "transparent"
                    Pic { id: pic; x: li.first ? 16 : 11; s: li.first ? 54 : 40; anchors.verticalCenter: parent.verticalCenter; it: li.it; lit: li.first && li.on }
                    Column { x: pic.x + pic.width + (li.first ? 16 : 14); width: parent.width - x - (li.first ? (li.on ? go.width + 26 : 16) : 66); anchors.verticalCenter: parent.verticalCenter; spacing: li.first ? 2 : 0
                        Txt { width: parent.width; maximumLineCount: 1; text: li.it ? li.it.name : ""; font.pixelSize: li.first ? 20 : 15; font.weight: Font.Bold; color: li.first && li.on ? ln.t.af : ln.t.tx }
                        Txt { width: parent.width; maximumLineCount: 1; visible: text !== ""; text: li.it ? li.it.sub || "" : ""; font.pixelSize: li.first ? 13 : 12; color: li.first && li.on ? Qt.alpha(ln.t.af, 0.82) : ln.t.mu } }
                    Row { id: go; visible: li.first && li.on; spacing: 8; anchors.right: parent.right; anchors.rightMargin: 16; anchors.verticalCenter: parent.verticalCenter
                        Txt { text: li.it ? li.it.go || "" : ""; font.pixelSize: 14; font.weight: Font.Bold; color: ln.t.af; anchors.verticalCenter: parent.verticalCenter }
                        Key { text: "↵"; color: Qt.alpha(ln.t.af, 0.2); ink: ln.t.af } }
                    Key { visible: !li.first && (li.modelData.i || 0) < 9; opacity: li.on ? 1 : 0.65; anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter; text: li.on ? "↵" : "Alt " + ((li.modelData.i || 0) + 1) }
                    MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onPositionChanged: (m) => ln.hover(li, m, li.modelData.i)
                        onClicked: (m) => { if (m.button === Qt.RightButton) { if (li.it.kind === "app") ln.togglePin(li.it.e) } else ln.activate(li.it) } } }
            }
        }
        ScrollHint { visible: list.visible; target: list; barOut: 8; color: Theme.solid; accent: ln.t.acc }
        Rectangle { visible: ln.searching; x: list.x + list.width + 11; y: hr.y; width: 1; height: foot.y - y; color: ln.t.track }

        // ---- à droite : le résultat choisi et ce qu'on peut en faire
        Column {
            id: side
            readonly property var it: ln.searching ? ln.cur : null
            readonly property string type: it && it.type ? it.type : ""
            readonly property bool plain: !!it && type === ""
            visible: !!it
            x: list.x + list.width + 32; width: box.width - x - 20; spacing: 6
            y: hr.y + Math.max(12, (foot.y - hr.y - height) / 2)
            // minuteur : le cadran
            Item { visible: side.type === "timer"; width: 118; height: visible ? 118 : 0; anchors.horizontalCenter: parent.horizontalCenter
                Shape { anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
                    ShapePath { strokeColor: ln.t.track; strokeWidth: 9; fillColor: "transparent"; PathAngleArc { centerX: 59; centerY: 59; radiusX: 52; radiusY: 52; startAngle: 0; sweepAngle: 360 } }
                    ShapePath { strokeColor: ln.t.acc; strokeWidth: 9; fillColor: "transparent"; capStyle: ShapePath.RoundCap; PathAngleArc { centerX: 59; centerY: 59; radiusX: 52; radiusY: 52; startAngle: -90; sweepAngle: side.type === "timer" ? Math.max(4, Math.min(360, side.it.d * 6)) : 0 } } }
                Txt { anchors.centerIn: parent; width: 88; horizontalAlignment: Text.AlignHCenter; text: side.type === "timer" ? ln.span(side.it.d) : ""; font.family: ln.t.fontDisplay; font.pixelSize: 21; font.weight: Font.Bold; color: ln.t.at; fontSizeMode: Text.HorizontalFit; minimumPixelSize: 12 } }
            // une grande réponse : résultat, heure, pourcentage
            Txt { visible: side.type === "conv"; width: parent.width; horizontalAlignment: Text.AlignHCenter; text: visible ? side.it.from : ""; color: ln.t.mu }
            Txt { visible: text !== ""; width: parent.width; horizontalAlignment: Text.AlignHCenter; font.family: ln.t.fontDisplay; font.pixelSize: 42; font.weight: Font.Bold; color: ln.t.at; fontSizeMode: Text.HorizontalFit; minimumPixelSize: 16
                text: side.type === "conv" ? side.it.res : side.type === "big" ? side.it.big : side.type === "slide" ? (ln.val >= 0 ? ln.val : side.it.x) + " %" : "" }
            Txt { visible: text !== ""; width: parent.width; horizontalAlignment: Text.AlignHCenter; color: ln.t.mu; text: side.type === "big" ? side.it.under : side.type === "timer" ? Config.tr("Jusqu'à ", "Until ") + ln.at(side.it.d) : "" }
            Item { visible: side.type === "slide"; width: parent.width; height: visible ? 26 : 0; readonly property real v: side.type === "slide" ? (ln.val >= 0 ? ln.val : side.it.x) / 100 : 0; id: sl
                Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 8; radius: 4; color: ln.t.track; Rectangle { height: 8; radius: 4; width: Math.max(8, parent.width * sl.v); color: Theme.acc } }
                Rectangle { x: sl.v * (parent.width - width); anchors.verticalCenter: parent.verticalCenter; width: 20; height: 20; radius: 10; color: Theme.acc; border.width: 3; border.color: Theme.solid }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                    function to(x) { ln.val = Math.round(Math.max(0, Math.min(1, (x - 10) / (width - 20))) * 100); ln.slide(side.it.v, ln.val) }
                    onPressed: (m) => to(m.x); onPositionChanged: (m) => { if (pressed) to(m.x) }
                    onWheel: (w) => { ln.val = Math.max(0, Math.min(100, Math.round(sl.v * 100) + (w.angleDelta.y > 0 ? 5 : -5))); ln.slide(side.it.v, ln.val) } } }
            Txt { visible: side.type === "slide"; width: parent.width; horizontalAlignment: Text.AlignHCenter; color: ln.t.mu; text: Config.tr("Le curseur agit tout de suite", "The slider acts right away"); font.pixelSize: 13 }
            Grid { visible: side.type === "emoji"; anchors.horizontalCenter: parent.horizontalCenter; columns: 4; spacing: 4
                Repeater { model: side.type === "emoji" ? side.it.l : []
                    delegate: Rectangle { id: em; required property string modelData; width: 56; height: 56; radius: 14; color: emm.containsMouse ? ln.t.track : "transparent"; Text { anchors.centerIn: parent; text: em.modelData; font.pixelSize: 31 }
                        MouseArea { id: emm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { ln.copy(em.modelData); ln.close() } } } } }
            // un résultat ordinaire
            RoundArt { visible: side.plain && side.it.kind === "amb"; width: parent.width; height: visible ? width * 0.56 : 0; radius: ln.t.radiusTile; source: visible ? "file://" + Quickshell.env("HOME") + "/.local/share/wallpapers/Ambiances/ambiance-" + side.it.a.id + ".jpg" : "" }
            Page { visible: side.plain && side.it.kind === "file"; readonly property bool wide: visible && side.it.icon === "image"; width: wide ? parent.width : 120; height: visible ? (wide ? width * 0.6 : 152) : 0; anchors.horizontalCenter: parent.horizontalCenter; f: visible ? side.it.f : null; icon: visible ? side.it.icon : "note" }
            Pic { visible: (side.plain && side.it.kind !== "amb" && side.it.kind !== "file") || side.type === "icon"; s: 78; height: visible ? s : 0; anchors.horizontalCenter: parent.horizontalCenter; it: visible ? side.it : null }
            Txt { visible: side.plain || side.type === "icon"; topPadding: 6; width: parent.width; horizontalAlignment: Text.AlignHCenter; text: !side.it ? "" : side.it.kind === "win" ? side.it.app : side.it.name; font.pixelSize: 18; font.weight: Font.Bold; wrapMode: Text.Wrap; maximumLineCount: side.it && side.it.kind === "clip" ? 5 : 2 }
            Txt { visible: side.plain && side.it.kind !== "web" && side.it.kind !== "search" && side.it.kind !== "win"; width: parent.width; horizontalAlignment: Text.AlignHCenter; text: side.it ? side.it.sub || "" : ""; font.pixelSize: 13; color: ln.t.mu; wrapMode: Text.Wrap; maximumLineCount: 2 }
            Item { width: 1; height: 4 }
            Row { visible: side.type === "timer"; spacing: 6; anchors.horizontalCenter: parent.horizontalCenter
                Repeater { model: side.type === "timer" ? ln.doable : []
                    delegate: Rectangle { id: tq; required property var modelData; width: (side.width - 12) / 3; height: 34; radius: ln.t.radiusTile; color: tm.containsMouse ? ln.t.track : ln.t.surf; Txt { anchors.centerIn: parent; text: tq.modelData[1]; font.pixelSize: 13; font.weight: Font.DemiBold }
                        MouseArea { id: tm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: tq.modelData[2]() } } } }
            Repeater { model: side.type === "timer" ? [] : ln.doable
                delegate: Rectangle { id: dob; required property var modelData; width: side.width; height: 38; radius: ln.t.radiusTile; color: dm.containsMouse ? ln.t.track : ln.t.surf
                    Icon { x: 13; anchors.verticalCenter: parent.verticalCenter; name: dob.modelData[0]; size: 16; color: ln.t.at }
                    Txt { x: 40; width: parent.width - 50; anchors.verticalCenter: parent.verticalCenter; text: dob.modelData[1]; font.pixelSize: 14; font.weight: Font.DemiBold }
                    MouseArea { id: dm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: dob.modelData[2]() } } }
        }

        Item { id: foot; anchors.bottom: parent.bottom; width: parent.width; height: 44
            Rectangle { width: parent.width; height: 1; color: ln.t.track }
            component Hint: Row { property alias k: hk.text; property alias text: ht.text; spacing: 8; Key { id: hk } Txt { id: ht; font.pixelSize: 13; color: ln.t.mu; anchors.verticalCenter: parent.verticalCenter } }
            Row { x: 22; anchors.verticalCenter: parent.verticalCenter; spacing: 20
                Hint { k: "↵"; text: ln.searching && ln.cur && ln.cur.go ? ln.cur.go.toLowerCase() : Config.tr("ouvrir", "open") }
                Hint { visible: !ln.searching; k: "Tab"; text: ln.showAll ? Config.tr("réduire", "show less") : Config.tr("toutes les applis", "all apps") }
                Hint { visible: ln.ghost !== ""; k: "→"; text: Config.tr("compléter", "complete") }
                Hint { visible: ln.searching && ln.count > 1; k: "Alt 2"; text: Config.tr("le deuxième", "the second") } }
            Hint { anchors.right: parent.right; anchors.rightMargin: 22; anchors.verticalCenter: parent.verticalCenter; k: Config.tr("Échap", "Esc"); text: Config.tr("fermer", "close") } }
    }
}
