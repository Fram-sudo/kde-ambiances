// Effet sonore du bureau, au-dessus de la scène animée : vagues, barres ou couronne, une lueur derrière
// l'heure et des étincelles sur les temps forts. Suit vraiment le son (ambiance-audio + cava). Visible
// seulement quand quelque chose joue. Sans cava, il reste une animation calme.
// Réglages (centre de contrôle > Effet sonore) : FxStyle, FxPlace, FxPower, FxGlow, FxSparks.
import QtQuick

Item {
    id: h
    property var t
    property string ambianceId: ""
    property real k: 1
    property string style: "vagues"     // vagues | barres | couronne | aucun
    property string place: "bas"        // bas | heure
    property real power: 0.7            // 0 à 1
    property bool glow: true
    property bool sparks: true
    readonly property bool mprisPlaying: probe.item ? probe.item.playing : false
    // le son réel compte aussi : certains lecteurs (onglets du navigateur) annoncent mal leur état
    property bool soundOn: false
    readonly property bool playing: (mprisPlaying || soundOn) && style !== "aucun"
    Timer { id: soundHold; interval: 2500; onTriggered: h.soundOn = false }
    Connections { target: audio; function onLevelChanged() { if (audio.level > 0.06) { h.soundOn = true; soundHold.restart() } } }
    readonly property bool live: audio.live && audio.levels.length > 0
    property real centerY: 0        // milieu de l'heure et de la date (donné par main.qml) : la lueur se pose dessous
    opacity: playing ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 700; easing.type: Easing.InOutQuad } }

    Loader { id: probe; source: "MprisProbe.qml" }   // isolé : si le module MPRIS manque, l'effet reste calme
    property bool eco: false
    property bool hold: false       // centre de contrôle ouvert : l'image reste figée derrière le flou
    property bool paused: false     // fond caché (fenêtre agrandie, plein écran...) : on n'écoute plus le son
    property bool asleep: false     // figé depuis un moment (fenêtre agrandie) : l'analyse du son s'arrête aussi
    onHoldChanged: if (hold) sleepT.restart(); else { sleepT.stop(); asleep = false }
    Timer { id: sleepT; interval: 4000; onTriggered: h.asleep = true }
    AudioLevels { id: audio; enabled: h.visible && !h.paused && !h.asleep && h.style !== "aucun" }

    // deux couleurs : le corps et la crête. Bien lisibles sur la scène de l'ambiance.
    readonly property var pair: ({ chocolat: ["#f0a35e", "#ffe3b8"], golden: ["#ff7d5a", "#fff1cc"], lofi: ["#ff9d8a", "#ffe1d6"] })[ambianceId] || null
    readonly property color base: t.clockAcc || t.acc
    readonly property color ca: pair ? pair[0] : t.light ? base : Qt.tint(base, "#40ffffff")
    readonly property color cb: pair ? pair[1] : t.light ? Qt.color(t.acc) : Qt.tint(t.acc, "#99ffffff")
    function al(c, a) { return Qt.rgba(c.r, c.g, c.b, Math.max(0, Math.min(1, a))) }

    // ------------------------------------------------------------------ niveaux lissés, à chaque image
    property var lv: new Array(48).fill(0)
    property real beat: 0
    property real clock: 0
    property real avg: 0
    property real lastKick: 0
    property real demoKick: 0
    property int demoN: -1
    readonly property bool mid: place === "heure"
    readonly property real x0: mid ? width * 0.24 : 0
    readonly property real w0: width - 2 * x0
    readonly property real yy: mid ? (centerY > 0 ? centerY + 200 * k : height * 0.56) : height
    readonly property real amp: height * (mid ? 0.1 : 0.22)
    function fold(m) { return mid ? Math.sqrt(m * m + 0.012) - 0.1 : (Math.sqrt((m - 0.56) * (m - 0.56) + 0.004) - 0.06) * 1.8 }   // sans pointe au sommet
    function at(u, sm) {
        u = Math.max(0, Math.min(1, u)) * 47
        const i = Math.floor(u), f = u - i, l = h.lv
        if (!sm) return l[i] + ((l[Math.min(47, i + 1)]) - l[i]) * f
        let a = 0, w = 0
        for (let q = -sm; q <= sm + 1; q++) { const g = Math.exp(-(q - f) * (q - f) / (1 + sm)); a += g * l[Math.max(0, Math.min(47, i + q))]; w += g }
        return a / w
    }
    // version très douce des niveaux (une fois par image) : les vagues n'ont ni pointe ni cran
    property var soft: new Array(48).fill(0)
    readonly property var gw: { const g = []; let w = 0; for (let q = -8; q <= 8; q++) { const v = Math.exp(-q * q / 20); g.push(v); w += v } return g.map(v => v / w) }
    function blur() { const l = h.lv, s = h.soft, g = h.gw; for (let i = 0; i < 48; i++) { let a = 0; for (let q = -8; q <= 8; q++) { let j = i + q; j = j < 0 ? -j : j > 47 ? 94 - j : j; a += g[q + 8] * l[j] } s[i] = a } }
    function softAt(u) {
        u = Math.max(0, Math.min(1, u)) * 47
        const s = h.soft, i = Math.min(46, Math.floor(u)), f = u - i, a = s[Math.max(0, i - 1)], b = s[i], c = s[i + 1], d = s[Math.min(47, i + 2)]
        return b + 0.5 * f * (c - a + f * (2 * a - 5 * b + 4 * c - d + f * (3 * (b - c) + d - a)))
    }
    // Surtout pas de FrameAnimation ici : tant qu'elle tourne, Qt redessine tout l'écran à chaque rafraîchissement
    // (120 fois par seconde sur un écran 120 Hz), même quand rien n'a changé. Un Timer ne redessine que ce qu'il faut.
    readonly property bool run: visible && opacity > 0 && !paused && !hold
    property real last: 0
    Timer { interval: h.eco ? 33 : 16; repeat: true; running: h.run; onTriggered: h.step() }
    function step() {
        const now = Date.now(), dt = Math.max(0.001, Math.min(0.05, (now - h.last) / 1000)); h.last = now; h.clock += dt
        const t = h.clock, l = h.lv, src = h.live ? audio.levels : null
        let hit = false
        if (!src) { const b = t * 1.4, n = Math.floor(b); if (h.playing && n !== h.demoN) { h.demoN = n; if (n % 2 === 0) { h.demoKick = 0.8; hit = true } } h.demoKick *= Math.exp(-dt * 4) }
        const ph = Math.floor(t * 0.7) * 2.4
        for (let i = 0; i < 48; i++) {
            const u = i / 47
            const v = src ? (src[i] || 0) : !h.playing ? 0 : 0.7 * h.demoKick * Math.exp(-u * u * 34) + 0.35 * Math.exp(-Math.pow((u - 0.25) * 7, 2)) * (0.6 + 0.4 * Math.sin(t * 2.6 + ph)) + 0.25 * Math.exp(-Math.pow((u - 0.6) * 6, 2)) * (0.6 + 0.4 * Math.sin(t * 3.7 + i))
            l[i] += (v - l[i]) * (1 - Math.exp(-(v > l[i] ? 24 : 7.5) * dt))
        }
        const bass = src ? Math.min(1, audio.bass * 1.5) : h.demoKick
        h.beat += (bass - h.beat) * (1 - Math.exp(-(bass > h.beat ? 24 : 6) * dt))
        // temps fort : les basses dépassent nettement leur niveau des dernières secondes
        if (src && bass > h.avg * 1.35 + 0.1 && t - h.lastKick > 0.22) hit = true
        h.avg += (bass - h.avg) * (1 - Math.exp(-1.6 * dt))
        if (hit) { h.lastKick = t; if (h.sparks && h.playing) dust.burst(3 + Math.round(5 * h.power)) }
        if (waves.active && waves.item) { h.blur(); waves.item.step(t) }
        if (bars.active && bars.item) bars.item.step()
        if (crown.active && crown.item) crown.item.step()
        if (h.sparks) dust.step(dt)
    }

    // ------------------------------------------------------------------ lueur derrière l'heure
    // la tache est dessinée une fois, seules sa taille et sa force changent
    Item {
        visible: h.glow; x: h.width / 2; y: h.centerY > 0 ? h.centerY : 250 * h.k; width: 0; height: 0
        scale: 1 + 0.196 * h.beat
        opacity: (0.4 + 0.75 * h.beat) / 1.15
        SoftBlob { rx: 330 * h.k; ry: 185 * h.k; core: 0.06; color: h.al(h.ca, (h.t.light && !h.pair ? 0.2 : 0.32) * 1.15 * (0.45 + 0.75 * h.power)) }
    }

    // ------------------------------------------------------------------ vagues : trois rubans de lumière
    // dessinées par la carte graphique (sources et commande : tools/vagues). Le processeur ne donne que
    // les 48 niveaux ; avant, il refaisait tout le tracé à chaque image et c'était le plus lourd du thème.
    Loader {
        id: waves; active: h.style === "vagues"; anchors.fill: parent
        sourceComponent: Item {
            function step(t) { const s = h.soft, m = i => Qt.matrix4x4(s[i], s[i + 4], s[i + 8], s[i + 12], s[i + 1], s[i + 5], s[i + 9], s[i + 13], s[i + 2], s[i + 6], s[i + 10], s[i + 14], s[i + 3], s[i + 7], s[i + 11], s[i + 15]); fx.s0 = m(0); fx.s1 = m(16); fx.s2 = m(32); fx.t = t }
            ShaderEffect { id: fx
                readonly property real haut: Math.max(0, h.yy - h.amp * 2.1)
                x: 0; y: haut; width: h.width; height: (h.mid ? Math.min(h.height, h.yy + h.amp * 2.1) : h.height) - haut
                property matrix4x4 s0; property matrix4x4 s1; property matrix4x4 s2
                property real t: 0
                property real mid: h.mid ? 1 : 0
                property real yy: h.yy - (h.mid ? 0 : h.height * 0.012) - haut
                property real amp: h.amp
                property real k: h.k
                property real power: h.power
                property real px: 1 / Screen.devicePixelRatio
                property vector4d size: Qt.vector4d(h.x0, h.w0, width, height)
                property color ca: h.ca
                property color cb: h.cb
                mesh: GridMesh { resolution: Qt.size(192, 1) }
                vertexShader: "vagues.vert.qsb"; fragmentShader: "vagues.frag.qsb"
            }
        }
    }

    // ------------------------------------------------------------------ barres fines, bouts ronds
    Loader {
        id: bars; active: h.style === "barres"; anchors.fill: parent; opacity: 0.25 + 0.75 * h.power
        sourceComponent: Item {
            readonly property real gap: h.w0 / 72
            function step() {
                const bw = gap * 0.46
                for (let i = 0; i < 72; i++) {
                    const b = rp.itemAt(i); if (!b) continue
                    const m = Math.abs((i + 0.5) / 72 - 0.5) * 2, v = h.at(h.fold(m), 0) * (0.55 + 0.45 * Math.sin(Math.PI * (i + 0.5) / 72))
                    const q = Math.max(bw, v * h.amp * 1.05); b.height = q; b.y = h.mid ? h.yy - q / 2 : h.yy - q - h.height * 0.008
                }
            }
            Repeater { id: rp; model: 72
                delegate: Rectangle { required property int index; x: h.x0 + index * parent.gap + parent.gap * 0.27; width: parent.gap * 0.46; radius: width / 2; antialiasing: true
                    gradient: Gradient { GradientStop { position: 0; color: h.al(h.cb, 0.95) } GradientStop { position: 1; color: h.al(h.ca, h.mid ? 0.95 : 0.22) } } } }
        }
    }

    // ------------------------------------------------------------------ couronne autour de l'heure
    Loader {
        id: crown; active: h.style === "couronne"; opacity: 0.25 + 0.75 * h.power
        x: h.width / 2; y: h.centerY > 0 ? h.centerY : h.height * 0.345
        sourceComponent: Item { id: cr
            readonly property real r0: h.height * 0.2
            scale: 1 + 0.05 * h.beat
            function step() { for (let i = 0; i < 132; i++) { const b = ry.itemAt(i); if (!b) continue; const v = h.at(1 - b.m, 1); b.width = r0 * (0.035 + 0.5 * v); b.opacity = 0.5 + 0.5 * v; b.color = v > 0.4 ? h.cb : h.ca } }
            Repeater { id: ry; model: 132
                delegate: Rectangle { required property int index; readonly property real m: Math.abs(((index / 132) * 2) % 2 - 1)
                    x: cr.r0; y: -height / 2; height: 3.4 * h.k; radius: height / 2; antialiasing: true
                    transform: Rotation { origin.x: -cr.r0; origin.y: height / 2; angle: index / 132 * 360 - 90 } } }
        }
    }

    // ------------------------------------------------------------------ étincelles sur les temps forts
    Item {
        id: dust; anchors.fill: parent; visible: h.sparks && h.style !== "aucun"
        property var p: []
        property int nx: 0
        function burst(n) {
            const ring = h.style === "couronne", r = h.height * 0.2
            for (let i = 0; i < n; i++) {
                const a = Math.random() * 6.2832, o = { x: ring ? h.width / 2 + Math.cos(a) * r : h.x0 + Math.random() * h.w0, y: ring ? crown.y + Math.sin(a) * r : h.yy - (h.mid ? 0 : 10 * h.k),
                    vx: ring ? Math.cos(a) * 90 * h.k : (Math.random() - 0.5) * 46 * h.k, vy: ring ? Math.sin(a) * 90 * h.k : -(80 + Math.random() * 140) * h.k, l: 1, i: nx }
                nx = (nx + 1) % 48; p = p.filter(z => z.i !== o.i); p.push(o)
                const s = sp.itemAt(o.i); if (s) { s.width = (2.4 + Math.random() * 4) * h.k; s.visible = true }
            }
        }
        function step(dt) {
            if (!p.length) return
            let gone = false
            for (const o of p) { o.l -= dt * 0.55; o.x += o.vx * dt; o.y += o.vy * dt; o.vy *= Math.exp(-dt * 0.9)
                const s = sp.itemAt(o.i); if (!s) continue
                if (o.l <= 0) { s.visible = false; gone = true; continue }
                s.x = o.x; s.y = o.y; s.opacity = Math.min(1, o.l * 1.6) * (0.35 + 0.6 * h.power) }
            if (gone) p = p.filter(o => o.l > 0)
        }
        Repeater { id: sp; model: 48; delegate: Rectangle { visible: false; height: width; radius: width / 2; color: h.cb; antialiasing: true } }
    }
}
