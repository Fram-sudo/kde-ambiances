pragma Singleton
// Serveur de notifications de la coque : bulles et historique aux couleurs de l'ambiance.
// Respecte « Ne pas déranger » (fichier ~/.config/ambiances/dnd, écrit par les modes et la tuile).
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

Singleton {
    id: nf
    property var history: []          // { id, app, icon, summary, body, time, urgency, n (objet vivant ou null) }
    property var popups: []           // objets Notification affichés en bulle
    property int unread: 0
    property real dndUntil: 0         // horodatage en ms ; -1 = jusqu'à nouvel ordre
    property var mutedApps: []        // applis sans bulle (mode Jeu : Discord...)
    readonly property bool dnd: dndUntil < 0 || dndUntil > Date.now()

    NotificationServer {
        id: server
        keepOnReload: false
        actionsSupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: true
        imageSupported: true
        persistenceSupported: true
        onNotification: (n) => {
            n.tracked = true
            const e = { id: n.id, app: n.appName || "", desktop: String(n.desktopEntry || ""), icon: nf.appIconFor(n), image: n.image || "", summary: n.summary || "",
                        body: n.body || "", time: Date.now(), urgency: n.urgency, n: n }
            nf.history = [e].concat(nf.history.filter(x => x.id !== n.id)).slice(0, 60)
            nf.unread++
            n.closed.connect(() => { nf.popups = nf.popups.filter(p => p !== n); nf.history = nf.history.map(x => x.n === n ? Object.assign({}, x, { n: null }) : x) })
            // en « Ne pas déranger », seules les urgences s'affichent
            const quiet = nf.mutedApps.some(a => a.toLowerCase() === String(n.appName).toLowerCase())
            if ((!nf.dnd && !quiet) || n.urgency === NotificationUrgency.Critical) {
                nf.popups = nf.popups.concat([n]).slice(-4)
                if (Config.notifSound) Quickshell.execDetached([ShellState.bin + "ambiance-helper", "ding"])
            }
        }
    }

    // l'icône de l'appli qui envoie : d'abord son fichier .desktop déclaré, puis l'icône qu'elle donne,
    // puis une recherche par son nom (« discord », « Firefox »…). Vide si rien ne correspond.
    function appIconFor(n) {
        const id = String(n.desktopEntry || "").replace(/\.desktop$/, "")
        const de = id ? DesktopEntries.byId(id) : null
        if (de && de.icon) return de.icon
        const ai = String(n.appIcon || "")
        if (ai && !/^(\/|file:|image:)/.test(ai)) return ai
        const h = n.appName ? DesktopEntries.heuristicLookup(String(n.appName)) : null
        if (h && h.icon) return h.icon
        return /^(\/|file:)/.test(ai) ? ai : ""
    }

    // ------------------------------------------------------------------ clic sur une notification
    // L'appli est prévenue du clic, mais Wayland lui interdit de passer devant toute seule, et certaines
    // notifications ne prévoient aucune action : c'est donc la coque qui va chercher la bonne fenêtre.
    function actionOf(n, id) { const l = n && n.actions ? n.actions : []; for (let i = 0; i < l.length; i++) if (l[i].identifier === id) return l[i]; return null }
    function open(n) { openEntry(nf.history.find(x => x.n === n) || { app: n.appName || "", desktop: String(n.desktopEntry || ""), summary: n.summary || "", body: n.body || "", n: n }) }
    function openEntry(e) {
        if (e.id === "pray") { remove(e.id); return }          // un rappel de prière : rien à ouvrir
        const a = actionOf(e.n, "default")
        follow(e, !!a)          // d'abord noter l'état des fenêtres : l'action peut le changer
        if (a) a.invoke()
    }
    property var ask: null       // le clic en cours : { e, acted, active, ids, attention }
    function follow(e, acted, soft) {     // soft : bouton d'une notification (« Marquer comme lu »...), on ne suit que l'appli qui le réclame
        const ws = Bridge.windows || []
        ask = { e: { app: e.app, desktop: e.desktop, summary: e.summary, body: e.body }, acted: acted, soft: !!soft, active: Bridge.active ? Bridge.active.id : "",
                ids: ws.map(w => w.id), attention: ws.filter(w => w.attention).map(w => w.id) }
        if (!soft) ShellState.ccOpen = false
        look.interval = acted ? 300 : 1; look.restart()      // le temps que l'appli choisisse sa fenêtre
    }
    Timer { id: look; onTriggered: {
        const k = nf.ask; nf.ask = null
        if (!k) return
        const ws = Bridge.windows || []
        if (k.acted) {
            if (Bridge.active && Bridge.active.id !== k.active) return               // une fenêtre est déjà passée devant
            if (ws.some(w => k.ids.indexOf(w.id) < 0)) return                        // une nouvelle fenêtre vient de s'ouvrir
            const asks = ws.filter(w => w.attention && k.attention.indexOf(w.id) < 0)
            if (asks.length === 1) { Bridge.activate(asks[0].id); return }           // celle que l'appli réclame : la plus sûre
            if (k.soft) return
        }
        const w = nf.windowFor(k.e)
        if (w) { Bridge.activate(w.id); return }
        const en = nf.entryOf(k.e)
        if (!k.acted && en) ShellState.openApp(en.id, en.id)                         // appli fermée ou rangée près de l'horloge
    } }
    function entryOf(e) {
        const d = String(e.desktop || "").replace(/\.desktop$/, "")
        return (d ? DesktopEntries.byId(d) : null) || (e.app ? DesktopEntries.heuristicLookup(String(e.app)) : null) || null
    }
    function windowFor(e) {      // la fenêtre d'où vient la notification, ou null
        const key = ShellState.appKey, en = entryOf(e), app = String(e.app || "").toLowerCase(), sum = String(e.summary || "").toLowerCase()
        const keys = [key(e.desktop), app.replace(/\s+/g, "-"), en ? key(en.id) : "", en ? key(en.startupClass) : ""].filter(k => k)
        // un site dans un navigateur écrit son adresse dans le texte : « claude.ai » mène à l'onglet « … Claude »
        const m = String(e.body || "").match(/(?:^|[\s\/>.])([a-z0-9-]{3,})\.(?:com|fr|ai|org|net|io|dev|app|tv|eu)\b/i), site = m ? m[1].toLowerCase() : ""
        const word = (txt, w) => w.length >= 4 && (" " + txt.replace(/[^\p{L}\p{N}]+/gu, " ") + " ").indexOf(" " + w + " ") >= 0
        const first = app.split(/\s+/)[0], generic = /^(notify-send|ambiances?|système|system|périphériques)$/.test(app)
        let best = null, top = 0
        for (const w of Bridge.windows || []) {
            const a = key(w.appId || w.cls), c = key(w.cls), title = String(w.title || "").toLowerCase()
            const we = DesktopEntries.byId(a) || DesktopEntries.heuristicLookup(a), name = we ? String(we.name || "").toLowerCase() : ""
            let p = 0
            if (keys.some(k => k === a || k === c || a.endsWith("." + k) || k.endsWith("." + a)) || (name && name === app)) p = 100
            else if (!generic && app.length >= 4 && title.indexOf(app) >= 0) p = 60
            else if (!generic && word(title, first)) p = 40                          // outil lancé dans un terminal ou un navigateur
            else if ((!app || app === "notify-send") && (word(sum, name.split(/\s+/)[0]) || word(sum, a.split(".").pop().split("-")[0]))) p = 30          // « Claude attend ta réponse », envoyé par un script
            if (!p) continue
            if (site && word(title, site)) p += 20
            if (sum.length >= 4 && title.indexOf(sum) >= 0) p += 10
            const r = (Bridge.recent || []).indexOf(w.id); p += r < 0 ? 0 : 5 / (r + 1)   // à égalité : la dernière utilisée
            if (p > top) { top = p; best = w }
        }
        return best
    }
    function dismissPopup(n) { nf.popups = nf.popups.filter(p => p !== n) }
    function remove(id) {
        const e = nf.history.find(x => x.id === id)
        if (e && e.n) e.n.dismiss()
        nf.history = nf.history.filter(x => x.id !== id)
    }
    function clear() {
        for (const e of nf.history) if (e.n) e.n.dismiss()
        nf.history = []; nf.popups = []; nf.unread = 0
    }
    function markRead() { nf.unread = 0 }

    FileView {
        path: Quickshell.env("HOME") + "/.config/ambiances/dnd"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: { const v = parseFloat(text()); nf.dndUntil = isNaN(v) ? 0 : v }
        onLoadFailed: nf.dndUntil = 0
    }
    FileView {
        path: Quickshell.env("HOME") + "/.config/ambiances/muted-apps.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: { try { nf.mutedApps = JSON.parse(text()) || [] } catch (e) { nf.mutedApps = [] } }
        onLoadFailed: nf.mutedApps = []
    }
    // la fin d'un « Ne pas déranger » minuté doit mettre à jour l'affichage
    Timer { interval: 30000; repeat: true; running: nf.dndUntil > 0; onTriggered: nf.dndUntilChanged() }
    function setDnd(minutes) {
        const v = minutes === 0 ? 0 : minutes < 0 ? -1 : Date.now() + minutes * 60000
        nf.dndUntil = v
        Quickshell.execDetached(["sh", "-c", "mkdir -p ~/.config/ambiances && echo " + v + " > ~/.config/ambiances/dnd"])
    }
}
