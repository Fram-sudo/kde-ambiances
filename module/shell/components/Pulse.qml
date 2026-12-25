// Le rythme : lisse les niveaux du son, repère les temps forts et donne une image à dessiner (60 par
// seconde au plus). Ne tourne que quand « running » est vrai.
import QtQuick

Item {
    id: p
    property bool running: false
    property bool playing: true
    property var levels: []             // 48 niveaux d'AudioLevels
    property bool live: false           // faux : pas de mesure du son, on garde un mouvement calme
    property var lv: new Array(48).fill(0)
    property real t: 0
    property real dt: 0
    property real kick: 0               // 1 sur un temps fort, puis retombe
    property real spin: 0
    property real amp: 0                // 0 en pause, 1 en lecture
    property var flies: { const l = []; for (let i = 0; i < 46; i++) l.push({ x: Math.random(), y: Math.random(), z: 0.4 + Math.random() * 0.6, p: Math.random() * 6.28, k: i % 3, v: 0 }); return l }
    signal frame()
    property real acc: 0
    property real mean: 0
    property real since: 0
    visible: false
    FrameAnimation {
        running: p.running
        onTriggered: { p.acc += Math.min(0.1, frameTime); if (p.acc < 0.0155) return; const d = p.acc; p.acc = 0; p.step(d) }
    }
    function step(d) {
        dt = d; t += d; since += d
        const n = levels.length, up = 1 - Math.exp(-26 * d), dn = 1 - Math.exp(-7 * d)
        for (let i = 0; i < 48; i++) {
            const w = !playing ? 0 : live && n ? levels[Math.min(n - 1, Math.floor(i * n / 48))] || 0 : 0.16 + 0.13 * Math.sin(t * 2.3 + i * 0.5) * Math.sin(t * 1.1 + i * 0.17)
            lv[i] += (w - lv[i]) * (w > lv[i] ? up : dn)
        }
        // temps fort : les basses dépassent nettement leur moyenne récente
        let b = 0; if (live && n) { for (let i = 0; i < 6; i++) b += levels[i] || 0; b /= 6 }
        const hit = playing && since > 0.22 && (live && n ? b > mean * 1.22 + 0.05 : since > 0.72)
        mean += (b - mean) * (1 - Math.exp(-2.2 * d))
        kick *= Math.exp(-4.2 * d)
        if (hit) { kick = 1; since = 0 }
        amp += ((playing ? 1 : 0) - amp) * Math.min(1, d * 6)
        if (playing) spin = (spin + d * 2.2) % 6.2832
        for (const f of flies) {
            if (hit && Math.random() < 0.6) f.v = 0.5 + Math.random() * 0.5
            f.v *= Math.exp(-2.4 * d); f.y -= d * (0.05 * f.z + f.v * 0.5) * (playing ? 1 : 0.25)
            if (f.y < -0.05) { f.y = 1.05; f.x = Math.random() }
        }
        frame()
    }
}
