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
    function setMode(m) { st.mode = m; Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/ambiance-mode", m]) }
}
