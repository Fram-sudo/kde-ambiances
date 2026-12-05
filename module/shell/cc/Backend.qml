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
    function run(cmd, cb) { procC.createObject(be, { command: ["sh", "-c", "export PATH=\"$HOME/.local/bin:$PATH\"; " + cmd], cb: cb || null }) }
    function launch(id, fallback) { ShellState.openApp(id, fallback || id) }
    function spawn(cmd) { ShellState.runFromCC(["sh", "-c", "export PATH=\"$HOME/.local/bin:$PATH\"; " + cmd]) }
}
