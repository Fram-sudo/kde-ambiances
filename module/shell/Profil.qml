pragma Singleton
// Le profil de consommation (Réglages > Consommation) et le moment où le fond animé peut s'arrêter.
//   Complet : fond et effet sonore à 60 images par seconde.   Léger : à 30, et en pause quand personne n'est là.
//   Automatique : Léger sur un portable, Complet sur un PC fixe.
// Le dock, les pastilles et le centre gardent la vitesse de l'écran dans les deux cas.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: pf
    property bool laptop: false
    property bool known: false          // le matériel a été lu (ou n'a pas pu l'être)
    readonly property bool light: Config.profile === "leger" || (Config.profile !== "complet" && laptop)
    FileView { path: Quickshell.env("HOME") + "/.config/ambiances/hardware.json"; printErrors: false; watchChanges: true
        onFileChanged: reload()
        onLoaded: { try { pf.laptop = !!JSON.parse(text()).laptop } catch (e) {} pf.known = true }
        onLoadFailed: pf.known = true }

    // la vitesse du fond d'écran suit le profil, sauf s'il est réglé sur Fixe
    readonly property string wall: Config.wallMode === "fixe" ? "fixe" : light ? "eco" : "anim"
    readonly property string push: Config.loaded && known ? wall : ""
    onPushChanged: if (push) Config.wallKey("Mode", "'" + push + "'")

    // ---- le fond se fige : derrière le centre et l'écran Quitter (flouté), sous des fenêtres qui le cachent
    // entièrement sur tous les écrans, et en Léger après trois minutes sans souris ni clavier
    readonly property bool covered: {
        const outs = Bridge.outputs
        if (!outs.length || Bridge.showing) return false
        const hid = {}
        for (const w of Bridge.windows) if (w.full && !w.minimized && ((w.desktops || []).indexOf("*") >= 0 || (w.desktops || []).indexOf(Bridge.currentDesktop) >= 0)) hid[w.output] = true
        return outs.every(o => hid[o])
    }
    readonly property bool away: light && Watch.idle
    readonly property bool quiet: covered || away
    property bool rest: false           // une demi-seconde après : passer d'une fenêtre à l'autre ne l'arrête pas
    onQuietChanged: if (quiet) later.restart(); else { later.stop(); rest = false }
    Timer { id: later; interval: 500; onTriggered: pf.rest = pf.quiet }
    readonly property bool hold: ShellState.ccOpen || !!ShellState.leaving || rest

    // pour « ambiance diag » : pourquoi le fond est figé, ou vide s'il tourne
    readonly property string why: Config.wallMode === "fixe" ? "réglé sur Fixe" : Bridge.locked ? "session verrouillée" : ShellState.ccOpen ? "centre de contrôle ouvert" : ShellState.leaving ? "écran Quitter ouvert" : rest && covered ? "caché par une fenêtre" : rest ? "personne devant le PC" : ""

    // ---- mesurer ce que le thème utilise : le centre se ferme (il fige le fond), puis revient avec le résultat
    property var used: ({})             // { complet: %, leger: % } de tout le processeur
    property bool measuring: false
    property bool still: false          // le fond était en pause pendant la mesure
    function measure() { if (measuring) return; measuring = true; ShellState.ccOpen = false; start.restart() }
    Timer { id: start; interval: 1500; onTriggered: { pf.still = pf.rest || pf.wall === "fixe"; probe.running = true } }
    Process { id: probe; command: [ShellState.bin + "ambiance-helper", "usage", "5"]
        stdout: StdioCollector { onStreamFinished: {
            let v = -1; try { v = JSON.parse(text).pct } catch (e) {}
            const o = Object.assign({}, pf.used); if (v >= 0) o[pf.light ? "leger" : "complet"] = v; pf.used = o
            pf.measuring = false; ShellState.openSettings("conso") } } }
}
