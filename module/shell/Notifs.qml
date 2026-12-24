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
            const e = { id: n.id, app: n.appName || "", icon: nf.appIconFor(n), image: n.image || "", summary: n.summary || "",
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
