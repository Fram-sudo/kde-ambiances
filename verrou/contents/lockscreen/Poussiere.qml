// Quelques particules légères par-dessus l'image : pétales, lucioles, pluie, bulles, neige, braises.
// (La scène animée du bureau tourne dans un moteur web : il n'a rien à faire dans l'écran verrouillé.)
import QtQuick
Item {
    id: p
    property string amb: "lofi"
    property color color: "white"
    property bool running: true
    property bool still: false          // en pause : tout reprend où c'était
    property real k: 1
    readonly property var kind: ({ sakura: ["petale", "#f7b6cf"], kiku: ["petale", "#f2c14e"], golden: ["feuille", "#d98a3a"], foret: ["luciole", "#e7f5a2"], neon: ["pluie", "#8fdcff"], lofi: ["pluie", "#cdb9ff"], abysses: ["bulle", "#a8f0ff"],
        aurore: ["luciole", "#b8ffe4"], hanabi: ["braise", "#ffd27a"], chocolat: ["braise", "#ffb46b"], course: ["pluie", "#ffd9a8"], encre: ["petale", "#2a2824"] })[amb] || ["luciole", String(color)]
    function r(i, s) { const x = Math.sin((i + 1) * 127.1 + s * 311.7) * 43758.5; return x - Math.floor(x) }
    Repeater { model: p.kind[0] === "pluie" ? 60 : p.kind[0] === "luciole" ? 26 : 22
        delegate: Item { id: q; required property int index; readonly property string t: p.kind[0]; readonly property real a: p.r(index, 1); readonly property real b: p.r(index, 2); readonly property real c: p.r(index, 3)
            readonly property bool up: t === "bulle" || t === "braise"
            x: a * p.width; y: t === "luciole" ? (0.3 + 0.6 * b) * p.height : -40
            Rectangle { id: g; antialiasing: true; color: q.t === "bulle" ? "transparent" : p.kind[1]; border.width: q.t === "bulle" ? 1.4 * p.k : 0; border.color: p.kind[1]
                width: (q.t === "pluie" ? 1.3 : q.t === "petale" ? 13 + 7 * q.c : q.t === "feuille" ? 14 : q.t === "bulle" ? 8 + 14 * q.c : 3.5 + 3 * q.c) * p.k
                height: q.t === "pluie" ? (16 + 16 * q.c) * p.k : q.t === "petale" || q.t === "feuille" ? width * 0.66 : width; radius: q.t === "pluie" ? width / 2 : width / 2
                topRightRadius: q.t === "petale" || q.t === "feuille" ? 0 : radius; bottomLeftRadius: topRightRadius
                opacity: q.t === "pluie" ? 0.16 + 0.14 * q.c : q.t === "bulle" ? 0.4 : 0.75
                SequentialAnimation on opacity { running: p.running && (q.t === "luciole" || q.t === "braise"); paused: running && p.still; loops: Animation.Infinite
                    NumberAnimation { to: 0.08; duration: 1100 + 1500 * q.b; easing.type: Easing.InOutSine } NumberAnimation { to: 0.9; duration: 1100 + 1300 * q.c; easing.type: Easing.InOutSine } }
                NumberAnimation on rotation { running: p.running && (q.t === "petale" || q.t === "feuille"); paused: running && p.still; loops: Animation.Infinite; from: 360 * q.c; to: 360 * q.c + 360; duration: 6000 + 5000 * q.b } }
            SequentialAnimation on y { running: p.running && q.t !== "luciole"; paused: running && p.still; loops: Animation.Infinite
                NumberAnimation { from: q.up ? p.height * (1 - 0.0 * q.b) + 30 : -40 + q.b * p.height; to: q.up ? -40 : p.height + 40; duration: (q.t === "pluie" ? 900 + 500 * q.c : 14000 + 9000 * q.c) * (q.up ? 1 : 1 - q.b * 0.95) }
                NumberAnimation { from: q.up ? p.height + 30 : -40; to: q.up ? -40 : p.height + 40; duration: q.t === "pluie" ? 900 + 500 * q.c : 14000 + 9000 * q.c } }
            transform: Translate { SequentialAnimation on x { running: p.running && q.t !== "pluie"; paused: running && p.still; loops: Animation.Infinite
                NumberAnimation { from: 0; to: (50 + 50 * q.b) * p.k; duration: 3800 + 2400 * q.c; easing.type: Easing.InOutSine } NumberAnimation { to: 0; duration: 3800 + 2400 * q.b; easing.type: Easing.InOutSine } } } } }
}
