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
    readonly property bool hideForGame: Bridge.gameFullscreen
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
    function setMode(m) { st.mode = m; Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/ambiance-mode", m]) }
}
