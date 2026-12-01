// Pour les petits widgets de la barre : suit l'ambiance et le mode actifs, et lance des commandes.
import QtQuick
import org.kde.plasma.plasma5support as P5Support

Item {
    id: aw
    property string ambianceId: ""
    property string mode: "normal"
    property string lang: ""
    property int interval: 2000
    property var cbs: ({})
    property int seq: 0
    P5Support.DataSource {
        id: exec
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            const cb = aw.cbs[source]
            delete aw.cbs[source]
            disconnectSource(source)
            if (cb) cb(data["stdout"] || "")
        }
    }
    function run(cmd, cb) {
        seq++
        const src = cmd + " #" + seq
        if (cb) cbs[src] = cb
        exec.connectSource(src)
    }
    function spawn(cmd) { run("setsid -f sh -c '" + String(cmd).replace(/'/g, "'\\''") + "' >/dev/null 2>&1", null) }
    Timer {
        interval: aw.interval; repeat: true; running: true; triggeredOnStart: true
        onTriggered: aw.run('cat "$HOME/.config/kde-ambiances/current" "$HOME/.config/kde-ambiances/mode" "$HOME/.config/kde-ambiances/lang" 2>/dev/null', out => {
            const l = String(out).split("\n").map(x => x.trim())
            if (l[0]) aw.ambianceId = l[0]
            aw.mode = l[1] || "normal"
            aw.lang = l[2] || ""
        })
    }
}
