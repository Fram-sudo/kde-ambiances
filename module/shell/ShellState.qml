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
    readonly property bool hideForGame: Bridge.gameFullscreen || fullscreenActive
    // pendant un jeu, le raccourci peut quand même ouvrir le centre de contrôle (par-dessus)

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
    // « Afficher le bureau » fait maison : réduit les fenêtres du bureau courant, puis les remet.
    // (celui de KWin cache aussi les pastilles et le dock)
    property var peekIds: []
    readonly property bool desktopShown: peekIds.length > 0
    function toggleDesktop() {
        if (peekIds.length) {
            const back = peekIds; peekIds = []
            for (let i = back.length - 1; i >= 0; i--) Bridge.activate(back[i])
            return
        }
        const cur = Bridge.currentDesktop
        const act = (Bridge.active && Bridge.active.id !== undefined) ? Bridge.active.id : Bridge.active
        const ws = (Bridge.windows || []).filter(w => !w.minimized && (!cur || !w.desktops || w.desktops.length === 0 || w.desktops.indexOf(cur) >= 0))
        ws.sort((a, b) => (b.id === act) - (a.id === act))
        peekIds = ws.map(w => w.id)
        ws.forEach(w => Bridge.minimize(w.id))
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

    // voile de transition entre deux ambiances
    property real veil: 0
    property color veilColor: "black"
    property color veilAcc: "white"
    property color veilText: "white"
    property string veilName: ""
    property string veilFont: ""
    function setMode(m) { st.mode = m; Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/ambiance-mode", m]) }
}
