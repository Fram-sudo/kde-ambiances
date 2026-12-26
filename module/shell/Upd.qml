pragma Singleton
// Mises à jour, retour en arrière, sauvegardes : ce que dit ambiance-maj, et quand te prévenir.
// On vérifie une fois par jour ; rien ne s'installe sans ton clic.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: up
    readonly property string bin: ShellState.bin + "ambiance-maj"
    property var s: ({ v: "", next: "", news: [], versions: [], saves: [], at: 0, skip: "", bad: "", repo: true })
    property var run: ({ st: "" })                 // l'avancement : { st : run mdp ok back fail err, step, p, v, old, at, centre }
    property bool checking: false
    property bool offline: false                   // la dernière vérification demandée n'a pas abouti
    readonly property bool working: (run.st === "run" || run.st === "mdp") && clock - run.at < 900000
    property real clock: Date.now()
    readonly property bool fresh: !!s.next && s.next !== s.skip
    readonly property bool dot: fresh && Config.majTell !== "jamais"

    function read() { if (!state.running) state.running = true }
    Process { id: state; command: [up.bin, "etat"]; stdout: StdioCollector { onStreamFinished: up.take(text) } }
    Process { id: look; property real from: 0; command: [up.bin, "verifier"]; stdout: StdioCollector { onStreamFinished: { up.take(text); up.checking = false; up.offline = !(up.s.at >= look.from) } } }
    function take(t) { try { s = JSON.parse(t) } catch (e) {} }
    function check() { if (look.running || working) return; checking = true; offline = false; look.from = Date.now() - 1000; look.running = true }
    Timer { interval: 60000; repeat: true; running: true; triggeredOnStart: true; onTriggered: { up.clock = Date.now(); up.tell() } }
    Timer { interval: 90000; running: true; onTriggered: { up.daily(); again.start() } }        // pas pendant l'ouverture de session
    Timer { id: again; interval: 1800000; repeat: true; onTriggered: up.daily() }
    function daily() { if (Config.loaded && Config.majAuto && !Bridge.gameFullscreen && Date.now() - s.at > 86400000) check() }

    // hors de la coque : elle redémarre pendant l'installation
    function launch(args) { Quickshell.execDetached(["systemd-run", "--user", "--unit=ambiances-maj", "--collect", "--quiet", "--", bin].concat(args, ["--centre"])) }
    function install() { if (working) return; start("sauve", s.next || s.v); launch(["installer"]) }
    function back(v) { if (working) return; start("sauve", v); launch(["retour", v]) }
    function restore(f) { launch(["reprendre", f]) }
    function start(step, v) { clock = Date.now(); run = { st: "run", step: step, p: 2, v: v, old: s.v, at: clock, centre: true } }
    property string exported: ""
    function save() { if (!keep.running) { keep.command = [bin, "sauver"]; keep.running = true } }
    function toFile() { if (!keep.running) { exported = ""; keep.command = [bin, "exporter"]; keep.running = true } }
    Process { id: keep; stdout: StdioCollector { onStreamFinished: { if (keep.command[1] === "exporter") up.exported = text.trim(); up.read() } } }

    FileView { id: fv; path: Quickshell.env("HOME") + "/.cache/ambiances/maj.json"; printErrors: false; watchChanges: true; onFileChanged: reload(); onLoaded: up.seen(text()) }
    Timer { interval: 500; repeat: true; running: up.working; onTriggered: { up.clock = Date.now(); fv.reload() } }
    function seen(t) {
        let o; try { o = JSON.parse(t) } catch (e) { return }
        if (!o || o.at < (run.at || 0) - 1500 && working) return          // encore celui d'avant
        const was = run.st, st = o.st; clock = Date.now()
        if (JSON.stringify(o) === JSON.stringify(run)) return
        run = o
        if (st === "mdp" && was !== "mdp") ShellState.ccOpen = false       // la fenêtre du mot de passe passe devant
        if (st !== "run" && st !== "mdp") {
            read()
            if (o.centre && clock - o.at < 120000 && Config.loaded && Config.majSaid !== String(o.at)) { Config.majSaid = String(o.at); note = { k: st, v: o.v || "", old: o.old || "", step: o.step }; want = true }
        }
    }
    function forget() { if (run.st !== "run" && run.st !== "mdp") run = { st: "", at: run.at } }

    // ---- la pastille : une seule fois par version, jamais pendant un jeu ou une vidéo
    property var note: null                        // { k : new ok back fail err, v, old }
    property bool want: false
    signal notice()
    function tell() {
        if (Config.loaded && fresh && !want && !working && Config.majTell === "pastille" && Config.majSeen !== s.next) { note = { k: "new", v: s.next, old: s.v }; want = true }
    }
    onSChanged: Qt.callLater(tell)
    Timer { interval: 2500; repeat: true; running: up.want; onTriggered: if (!Bridge.gameFullscreen && !Bridge.locked && !ShellState.fullscreenActive && !ShellState.ccOpen && !ShellState.greet && !Notifs.dnd) up.notice() }
    function shown() { want = false; if (note && note.k === "new") Config.majSeen = note.v }
    Component.onCompleted: read()
}
