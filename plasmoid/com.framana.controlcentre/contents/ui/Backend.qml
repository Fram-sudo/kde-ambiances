// Lance des commandes pour le centre de contrôle (moteur "executable" de Plasma).
import QtQuick
import org.kde.plasma.plasma5support as P5Support

Item {
    id: be
    property var config
    property var saveConfig: function (key, value) {}
    property var cbs: ({})
    property int seq: 0
    P5Support.DataSource {
        id: exec
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            const cb = be.cbs[source]
            delete be.cbs[source]
            disconnectSource(source)
            if (cb) cb(data["stdout"] || "", data["exit code"])
        }
    }
    function run(cmd, cb) {
        seq++
        const src = cmd + " #" + seq   // le commentaire rend chaque appel unique
        if (cb) cbs[src] = cb
        exec.connectSource(src)
    }
    function spawn(cmd) { run("setsid -f sh -c " + "'" + String(cmd).replace(/'/g, "'\\''") + "' >/dev/null 2>&1", null) }
}
