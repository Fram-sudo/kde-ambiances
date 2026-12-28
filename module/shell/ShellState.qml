pragma Singleton
// État partagé de la coque : centre de contrôle ouvert, page, mode actif.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: st
    property bool ccOpen: false
    property string ccPage: "home"
    property string mode: "normal"
    // la barre et le dock se cachent pendant un jeu en plein écran
    // toute fenêtre active en plein écran (vidéo, jeu, présentation...) cache pastilles et dock
    readonly property var activeWin: (Bridge.windows || []).find(w => Bridge.active && (w.id === Bridge.active || w.id === Bridge.active.id)) || null
    readonly property bool fullscreenActive: !!activeWin && !!activeWin.fullScreen && !activeWin.minimized
    readonly property bool hideForGame: Bridge.gameFullscreen
    // pendant un jeu, le raccourci peut quand même ouvrir le centre de contrôle (par-dessus) ;
    // en plein écran hors jeu (vidéo, navigateur), pastilles et dock restent rangés et descendent au survol du bord

    // tout ranger (centre, panneaux, menus, lanceur, presse-papiers) : avant une capture d'écran
    signal hideAllRequested()
    function hideAll() { ccOpen = false; hideAllRequested() }
    // capture : l'outil de la coque (CaptureTool) ; la vidéo passe par Spectacle, une fois tout rangé
    signal captureAsked(string mode)
    function capture(mode) {
        hideAll()
        if (mode === "video") Quickshell.execDetached([bin + "ambiance-capture", mode, "--deja-range"]); else captureAsked(mode)
    }

    function toggleCC(page) {
        if (page && page !== ccPage) { ccPage = page; ccOpen = true; return }
        ccOpen = !ccOpen
    }
    FileView {
        path: Quickshell.env("HOME") + "/.config/ambiances/mode"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: st.mode = text().trim() || "normal"
    }
    // « Coup d'œil au bureau » : celui de KWin (les fenêtres s'écartent, on re-clique pour les remettre).
    // Pastilles et dock sont des « dock » pour KWin : ils restent affichés.
    function toggleDesktop() {
        Quickshell.execDetached(["gdbus", "call", "--session", "--dest", "org.kde.kglobalaccel", "--object-path", "/component/kwin",
                                 "--method", "org.kde.kglobalaccel.Component.invokeShortcut", "Show Desktop"])
    }
    // ---------------------------------------------------------------- lancer / ouvrir
    // Règle unique pour tout le thème (centre, pastilles, dock, zone de notification) :
    // on ferme le centre (sinon la fenêtre s'ouvre derrière lui et son flou), puis
    // - openApp : si le logiciel a déjà une fenêtre, on l'amène devant ; sinon on le lance ;
    // - openCmd : commande qui ouvre une fenêtre (réglages, assistant Bluetooth...) ;
    // - quiet   : commande en arrière-plan qui n'ouvre rien (le centre reste ouvert).
    readonly property string bin: Quickshell.env("HOME") + "/.local/bin/"
    function appKey(s) { return String(s || "").toLowerCase().replace(/\.desktop$/, "") }
    function openApp(id, fallback) {
        ccOpen = false
        const e = DesktopEntries.byId(id) || DesktopEntries.heuristicLookup(id)
        if (e) { const u = Object.assign({}, Config.appUsage || {}); u[e.id] = (u[e.id] || 0) + 1; Config.appUsage = u }   // « les plus utilisés » du lanceur
        const keys = [appKey(id)]; if (e) keys.push(appKey(e.id))
        if (e && e.startupClass) keys.push(appKey(e.startupClass))
        const w = (Bridge.windows || []).find(w => { const a = appKey(w.appId || w.cls); return keys.some(k => a === k || a.endsWith("." + k) || k.endsWith("." + a)) })
        if (w) { Bridge.activate(w.id); return }
        Quickshell.execDetached([bin + "ambiance-open", e ? e.id : id, fallback || id])
    }
    function openCmd(cmd) {
        ccOpen = false
        Quickshell.execDetached(["systemd-run", "--user", "--scope", "--quiet", "--collect", "--", "sh", "-c", "export PATH=\"$HOME/.local/bin:$PATH\"; " + cmd])
    }
    function quiet(cmd) { Quickshell.execDetached(["sh", "-c", "export PATH=\"$HOME/.local/bin:$PATH\"; " + cmd]) }
    // ancien nom, gardé pour les tuiles : ferme le centre si la commande ouvre une fenêtre
    readonly property var opensWindow: /systemsettings|kcmshell|kstart|gtk-launch|dolphin|konsole|xdg-open|bluedevil|blueman|kdeconnect|plasma-systemmonitor|spectacle|steam|discord|vesktop|firefox|^obs\b|\bobs$|kate|pavucontrol|nm-connection|ambiance-open/
    function runFromCC(argv) {
        if (opensWindow.test(argv.join(" "))) ccOpen = false
        Quickshell.execDetached(["systemd-run", "--user", "--scope", "--quiet", "--collect", "--"].concat(argv))
    }
    // photo de profil : la plus récente entre ~/.face.icon et celle de KDE (AccountsService) ;
    // relue toutes les 3 s pendant que le centre est ouvert, l'URL change avec la date du fichier (pas de cache figé)
    property string avatarUrl: ""
    Process {
        id: faceProc
        command: ["sh", "-c", 'for f in "$HOME/.face.icon" "/var/lib/AccountsService/icons/$USER"; do [ -s "$f" ] && echo "$(stat -c %Y "$f") $f"; done | sort -rn | head -1']
        stdout: StdioCollector { onStreamFinished: { const t = text.trim(); const i = t.indexOf(" "); st.avatarUrl = i > 0 ? "file://" + t.slice(i + 1) + "?v=" + t.slice(0, i) : "" } }
    }
    Timer { interval: 3000; repeat: true; running: true; triggeredOnStart: true; onTriggered: if (st.ccOpen || !st.avatarUrl) faceProc.running = true }

    // heure du bureau dans un autre fuseau (Réglages > Heure du bureau) : on calcule l'écart avec
    // l'heure de l'ordinateur (heure d'été comprise) et on le donne au fond d'écran. Revu toutes les 5 min.
    property int deskShift: 0
    property string deskShiftSent: ""
    Process {
        id: tzProc
        command: [Quickshell.env("HOME") + "/.local/bin/ambiance-helper", "tz", Config.deskTz || "UTC"]
        stdout: StdioCollector { onStreamFinished: {
            let o = null; try { o = JSON.parse(text) } catch (e) {}
            const z = Config.deskTz
            st.sendDeskTz(z && o && o[z] !== undefined ? o[z] + new Date().getTimezoneOffset() : 0, z ? (Config.deskTzLabel || z.split("/").pop().replace(/_/g, " ")) : "")
        } }
    }
    function refreshDeskTz() { if (!Config.loaded) return; if (!Config.deskTz) sendDeskTz(0, ""); else tzProc.running = true }
    function sendDeskTz(shift, label) {
        const key = shift + "|" + label
        if (key === deskShiftSent) return
        deskShiftSent = key
        const js = "desktops().forEach(d => { d.currentConfigGroup = ['Wallpaper', 'com.framana.ambiances.wallpaper', 'General']; d.writeConfig('TzShift', " + shift + "); d.writeConfig('TzLabel', " + JSON.stringify(label) + ") })"
        Quickshell.execDetached(["gdbus", "call", "--session", "--dest", "org.kde.plasmashell", "--object-path", "/PlasmaShell", "--method", "org.kde.PlasmaShell.evaluateScript", js])
    }
    Connections { target: Config
        function onDeskTzChanged() { st.refreshDeskTz() }
        function onLoadedChanged() { st.refreshDeskTz() } }
    Timer { interval: 300000; repeat: true; running: true; onTriggered: st.refreshDeskTz() }

    // accueil d'ouverture de session : null = on ne sait pas encore, true = à afficher, false = non
    property var greet: null

    // voile de transition entre deux ambiances
    property real veil: 0
    property color veilColor: "black"
    property color veilAcc: "white"
    property color veilText: "white"
    property string veilName: ""
    property string veilFont: ""
    property string veilId: ""        // ambiance dont on montre l'emblème
    property bool veilBusy: false     // point qui pulse sous le texte (déconnexion, redémarrage...)
    // déconnexion, redémarrage, extinction : le voile couvre l'écran tout de suite avec un mot,
    // puis KDE ferme la session (ça prend une ou deux secondes, le temps de fermer les applis).
    // Si KDE annule (une appli refuse de fermer), le voile se lève tout seul.
    function sessionAction(text, cmd, kind) {
        ccOpen = false
        blocked = null
        const t = Theme.t
        veilColor = t.bg; veilAcc = t.acc; veilText = t.tx; veilFont = t.fontDisplay; veilName = text; veilId = Theme.id
        veilBusy = true
        veil = 1
        sessionTimer.cmd = cmd
        sessionTimer.kind = kind || ""
        sessionTimer.restart()
        sessionWatch.stop()
    }
    // le mot reste lisible 1,8 s, puis KDE ferme la session
    Timer { id: sessionTimer; property string cmd: ""; property string kind: ""; interval: 1800
        onTriggered: { Quickshell.execDetached(["sh", "-c", cmd]); sessionWatch.restart() } }
    // toujours là 8 s plus tard : quelque chose retient la session (document non enregistré, appli
    // qui demande une confirmation...). On lève le voile et on dit quelles fenêtres sont encore ouvertes.
    property var blocked: null    // { kind, cmd, windows: [titres] }
    Timer { id: sessionWatch; interval: 8000
        onTriggered: {
            const wins = (Bridge.windows || []).map(w => (w.title || w.cls || w.appId)).filter(x => x)
            st.blocked = { kind: sessionTimer.kind, cmd: sessionTimer.cmd, windows: wins.slice(0, 6) }
            st.veilBusy = false; st.veil = 0
        } }
    // --- vérification avant d'agir (comme Windows) : ce qui empêcherait la fermeture est listé AVANT,
    // sans rien fermer. Rien ne bloque : on continue (confirm). Quelque chose bloque : écran « guard ».
    // --- quitter : verrouiller et mettre en veille tout de suite, le reste passe par l'écran « Quitter »
    property var leaving: null      // { kind } : écran Quitter ouvert ; kind vide = on choisit, sinon compte à rebours
    property var leaveItems: []     // ce qui bloquerait : [{ icon, app, why, win }] ; le compte à rebours attend alors ton choix
    property bool leaveKnown: false // la vérification est finie
    function leave(kind) {
        hideAll()
        if (kind === "lock") { Quickshell.execDetached(["loginctl", "lock-session"]); return }
        leaveItems = []; leaveKnown = false
        if (kind === "sleep") { checkSession("sleep", items => { if (items.length) { leaveItems = items; leaveKnown = true; leaving = { kind: "sleep" } } else runSession("sleep") }); return }
        leaving = { kind: kind || "" }
        checkSession(kind || "power", items => { leaveItems = items; leaveKnown = true })
    }
    // --- « éteindre dans 30 min » (lanceur) : prévenu une minute avant, puis l'écran Quitter avec son compte à rebours
    property var planned: null      // { kind, at } ; se perd si la session se ferme
    property bool plannedWarned: false
    function plan(kind, min) { planned = { kind: kind, at: Date.now() + min * 60000 }; plannedWarned = min <= 1 }
    function unplan() { planned = null }
    function plannedName(k) { return ({ power: Config.tr("Extinction", "Shutdown"), restart: Config.tr("Redémarrage", "Restart"), sleep: Config.tr("Mise en veille", "Sleep"), lock: Config.tr("Verrouillage", "Lock") })[k] || k }
    Timer { interval: 1000; repeat: true; running: !!st.planned
        onTriggered: {
            const p = st.planned, left = p.at - Date.now()
            if (left < -120000) { st.unplan(); return }      // le PC dormait à ce moment-là : on n'éteint pas au réveil
            if (left <= 0) { st.unplan(); st.leave(p.kind); return }
            if (left > 60000 || st.plannedWarned) return
            st.plannedWarned = true
            Quickshell.execDetached(["notify-send", "-a", "Ambiances", "-i", "system-shutdown", st.plannedName(p.kind) + Config.tr(" dans une minute", " in one minute"), Config.tr("Pour annuler : Meta, puis « annuler ».", "To cancel: Meta, then \"cancel\".")])
        } }

    // le centre s'ouvre sur une rubrique des réglages, ou en mode modification
    signal settingsAsked(string tab)
    signal editAsked()
    function openSettings(tab) { ccOpen = true; settingsAsked(tab || "gen") }
    function editTiles() { ccOpen = true; editAsked() }
    signal idleDemo()
    signal helloDemo()
    function tryIdle() { ccOpen = false; idleDemo() }
    function tryHello() { ccOpen = false; helloDemo() }
    signal annotateRequested(string path)
    function annotate(path) { ccOpen = false; annotateRequested(path) }
    readonly property string sdCmd: "gdbus call --session --dest org.kde.Shutdown --object-path /Shutdown --method org.kde.Shutdown."
    readonly property var unsavedRx: /(^\*|\s\*\s|\*$|\s\*[\s\]—–-]|●|\[modifi|\(modifi|modifié|modified|non enregistr|unsaved)/i
    function sessionLabel(kind) {
        return Config.tr("À bientôt", "See you soon") + (Info.firstName ? " " + Info.firstName : "")
    }
    function runSession(kind) {
        leaving = null
        if (kind === "sleep") { ccOpen = false; Quickshell.execDetached(["sh", "-c", "systemctl suspend -i"]); return }
        sessionAction(sessionLabel(kind), sdCmd + ({ logout: "logout", restart: "logoutAndReboot", power: "logoutAndShutdown" })[kind], kind)
    }
    // ce qui empêcherait l'action (travail non enregistré, mise à jour en cours...), sans rien fermer
    function checkSession(kind, done) {
        guardProc.kind = kind; guardProc.done = done
        guardProc.command = [Quickshell.env("HOME") + "/.local/bin/ambiance-helper", "inhib", kind === "sleep" ? "sleep" : "shutdown"]
        guardProc.running = true
    }
    Process {
        id: guardProc
        property string kind: ""
        property var done: null
        stdout: StdioCollector { onStreamFinished: {
            let inh = []; try { inh = JSON.parse(text) || [] } catch (e) { inh = [] }
            const k = guardProc.kind
            const items = (k === "logout" ? [] : inh).map(b => ({ icon: b.app || "system-run", app: b.who, why: b.why || Config.tr("bloque cette action", "is blocking this"), win: "" }))
            if (k !== "sleep")
                (Bridge.windows || []).forEach(w => { if (st.unsavedRx.test(w.title || "")) items.push({ icon: w.appId || w.cls, app: w.title.replace(/\s+[—–-]\s+[^—–-]+$/, "") || w.cls, why: Config.tr("travail non enregistré", "unsaved work"), win: w.id }) })
            if (guardProc.done) guardProc.done(items)
        } }
    }
    function retrySession() { const b = blocked; blocked = null; if (b) sessionAction(veilName, b.cmd, b.kind) }
    function setMode(m) { st.mode = m; Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/ambiance-mode", m]) }
}
