// Niveaux du son en direct, envoyés par ambiance-audio (cava). levels : 48 valeurs de 0 à 1.
// Si le service ne répond pas, levels reste vide et "live" vaut false : les widgets gardent
// alors une animation calme.
import QtQuick

Item {
    id: al
    property bool enabled: true
    property var levels: []
    property real bass: 0
    property real level: 0
    readonly property bool live: loader.item ? loader.item.connected : false
    Loader {
        id: loader
        active: al.enabled
        source: "AudioSocket.qml"
    }
    Connections {
        target: loader.item
        ignoreUnknownSignals: true
        function onFrame(msg) {
            const p = msg.split(";")
            const v = new Array(p.length)
            let b = 0, s = 0
            for (let i = 0; i < p.length; i++) { v[i] = Math.min(1, (parseInt(p[i]) || 0) / 1000); s += v[i]; if (i < 6) b += v[i] }
            al.levels = v
            al.bass = b / 6
            al.level = p.length ? s / p.length : 0
        }
        function onDisconnected() { al.levels = []; al.bass = 0; al.level = 0 }
    }
}
