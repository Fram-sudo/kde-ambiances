// Ce dont le centre de contrôle a besoin pour parler au système : lancer une commande et lire sa
// réponse (run), lancer sans attendre (spawn), lire et écrire les réglages.
import QtQuick
import Quickshell
import Quickshell.Io
import ".."

Item {
    id: be
    readonly property QtObject config: QtObject {
        readonly property string lang: Config.lang
        readonly property bool use12h: Config.use12h
        readonly property int accentIntensity: Config.accentIntensity
        readonly property string city: Config.city
        readonly property string dataJson: JSON.stringify(Config.store || {})
    }
    function saveConfig(key, value) {
        if (key === "dataJson") { try { Config.store = JSON.parse(value) } catch (e) {} }
        else Config[key] = value
    }
    Component {
        id: procC
        Process {
            id: proc
            property var cb: null
            running: true
            stdout: StdioCollector {
                onStreamFinished: { if (proc.cb) proc.cb(text, 0); proc.destroy() }
            }
        }
    }
    // assistant permanent (ambiance-helper serve) : les tuiles l'interrogent sans relancer Python à
    // chaque fois. S'il n'est pas là (ancienne version), on retombe sur un lancement par demande.
    property int seq: 0
    property var pending: ({})
    Process {
        id: daemon
        command: ["sh", "-c", "export PATH=\"$HOME/.local/bin:$PATH\"; exec ambiance-helper serve"]
        running: true
        stdinEnabled: true
        stdout: SplitParser {
            onRead: (line) => {
                const i = line.indexOf("\t"); if (i < 0) return
                const n = line.slice(0, i); let t = ""
                try { t = JSON.parse(line.slice(i + 1)) } catch (e) { t = "" }
                const cb = be.pending[n]; delete be.pending[n]
                if (cb) cb(t, 0)
            }
        }
        onExited: { const p = be.pending; be.pending = {}; for (const k in p) if (p[k]) p[k]("", 1); restartDaemon.restart() }
    }
    Timer { id: restartDaemon; interval: 1500; onTriggered: daemon.running = true }
    function run(cmd, cb) {
        const pre = "ambiance-helper "
        if (daemon.running && cmd.indexOf(pre) === 0) {
            const n = String(++seq)
            pending[n] = cb || null
            daemon.write(n + "\t" + cmd.slice(pre.length).replace(/\n/g, " ") + "\n")
            return
        }
        procC.createObject(be, { command: ["sh", "-c", "export PATH=\"$HOME/.local/bin:$PATH\"; " + cmd], cb: cb || null })
    }
    function launch(id, fallback) { ShellState.openApp(id, fallback || id) }
    function spawn(cmd) { ShellState.runFromCC(["sh", "-c", "export PATH=\"$HOME/.local/bin:$PATH\"; " + cmd]) }
}
