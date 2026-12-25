.pragma library
// Dessins de la pastille du milieu quand on la survole : animations de musique, barre qui ondule, ciel du jour.
// Tout passe par un contexte de Canvas ; q = nombre de pixels pour une unité (10 px à taille normale).
function clamp(v, a, b) { return v < a ? a : v > b ? b : v }
function mix(a, b, u) { return [0, 1, 2].map(function (i) { return a[i] + (b[i] - a[i]) * u }) }
function css(a) { return "rgb(" + Math.round(a[0]) + "," + Math.round(a[1]) + "," + Math.round(a[2]) + ")" }
function fade(a) { return "rgba(" + Math.round(a[0]) + "," + Math.round(a[1]) + "," + Math.round(a[2]) + ",0)" }
// niveau du son à une position de 0 à 1, lissé avec ses voisins
function at(lv, u, sm) {
    u = clamp(u, 0, 1) * 47; var i = Math.floor(u), f = u - i, a = 0, w = 0
    for (var k = -sm; k <= sm + 1; k++) { var g = Math.exp(-(k - f) * (k - f) / (1 + sm)); a += g * (lv[clamp(i + k, 0, 47)] || 0); w += g }
    return a / w
}
function blob(g, w, h, X, Y, r, c) {
    var G = g.createRadialGradient(X, Y, 0, X, Y, r); G.addColorStop(0, css(c)); G.addColorStop(1, fade(c)); g.fillStyle = G
    var x0 = Math.max(0, X - r), y0 = Math.max(0, Y - r), x1 = Math.min(w, X + r), y1 = Math.min(h, Y + r)
    if (x1 > x0 && y1 > y0) g.fillRect(x0, y0, x1 - x0, y1 - y0)
}
function disc(g, X, Y, r) { g.beginPath(); g.arc(X, Y, r, 0, 6.2832); g.fill() }

// trois couleurs tirées d'une image réduite (28 x 28) : vives, et assez différentes entre elles
function palette(d) {
    var l = [], o = [], i, k
    for (i = 0; i < d.length; i += 4) { if (d[i + 3] < 128) continue; var a = [d[i], d[i + 1], d[i + 2]], M = Math.max(a[0], a[1], a[2]), m = Math.min(a[0], a[1], a[2]); l.push([a, (M - m) * (M / 255) + M * 0.12]) }
    if (!l.length) return null
    l.sort(function (a, b) { return b[1] - a[1] })
    var gaps = [110, 70, 35, 0]
    for (k = 0; k < 4 && o.length < 3; k++) for (i = 0; i < l.length && o.length < 3; i++) { var c = l[i][0]
        if (o.every(function (b) { return Math.sqrt((c[0] - b[0]) * (c[0] - b[0]) + (c[1] - b[1]) * (c[1] - b[1]) + (c[2] - b[2]) * (c[2] - b[2])) > gaps[k] })) o.push(c) }
    while (o.length < 3) o.push(o[0])
    return o.map(function (a) { var z = Math.max(1, 175 / Math.max(a[0], a[1], a[2], 40)), b = [a[0] * z, a[1] * z, a[2] * z], m = (b[0] + b[1] + b[2]) / 3; return b.map(function (v) { return clamp(m + (v - m) * 1.45, 0, 255) }) })
}

// une couleur plus douce : moins vive, et rapprochée de celle du fond
function calm(c, bg) { var m = c[0] * 0.3 + c[1] * 0.59 + c[2] * 0.11; return mix(c.map(function (v) { return m + (v - m) * 0.7 }), bg, 0.42) }

// une animation : deux (halo et vagues) | halo | vagues | vinyle | lucioles. s : { t, lv, kick, spin, flies, cols, light } ; cx, r : le disque
function music(g, w, h, mode, s, cx, r) {
    var L = s.light, lv = s.lv, t = s.t, c = s.cols, i, k
    g.clearRect(0, 0, w, h)
    if (mode === "deux" || mode === "halo") {
        g.globalAlpha = L ? 0.62 : 0.72
        var B = [[0.12, 0.5, 1.5, 0, 1], [0.45, 1, 1.25, 1, 10], [0.78, 0.15, 1.2, 2, 22], [1, 0.9, 1.1, 0, 36]]
        for (i = 0; i < 4; i++) { var b = B[i], a = t * (0.35 + i * 0.07) + i * 2
            blob(g, w, h, (b[0] + Math.sin(a) * 0.09) * w, (b[1] + Math.cos(a * 1.3) * 0.28) * h, h * b[2] * (0.7 + lv[b[4]] * 0.35 + (i ? 0 : s.kick * 0.1)), c[b[3]]) }
    }
    if (mode === "deux" || mode === "vagues") for (k = 2; k >= 0; k--) {
        g.globalAlpha = (L ? [0.62, 0.5, 0.4] : [0.72, 0.52, 0.42])[k]; g.fillStyle = css(c[k]); g.beginPath(); g.moveTo(0, h)
        for (i = 0; i <= 54; i++) { var u = i / 54, e = at(lv, k % 2 ? 1 - u : u, 3); g.lineTo(u * w, h * (0.86 - k * 0.07) - (e * (0.5 + k * 0.1) + 0.05 * Math.sin(u * 9 + t * (1.3 + k * 0.5) + k * 2)) * h) }
        g.lineTo(w, h); g.closePath(); g.fill()
    }
    if (mode === "vinyle") { var y = h / 2
        g.globalAlpha = L ? 0.6 : 0.7; blob(g, w, h, cx, y, r * (1.9 + lv[2] * 0.7 + s.kick * 0.5), c[0])
        g.globalAlpha = L ? 0.35 : 0.4; blob(g, w, h, w * 0.8, h, h * (0.9 + lv[20] * 0.5), c[1])
        g.globalAlpha = 1; g.fillStyle = "#121216"; disc(g, cx, y, r)
        for (i = 0; i < 9; i++) { g.globalAlpha = Math.min(1, 0.1 + lv[i * 5] * 0.75); g.strokeStyle = css(c[i % 3]); g.lineWidth = r * 0.022; g.beginPath(); g.arc(cx, y, r * (0.45 + i * 0.06), 0, 6.2832); g.stroke() }
        g.globalAlpha = 0.2; g.fillStyle = "#ffffff"
        for (i = 0; i < 2; i++) { var o = s.spin + i * Math.PI; g.beginPath(); g.moveTo(cx, y); g.arc(cx, y, r * 0.98, o - 0.2, o + 0.2); g.closePath(); g.fill() }
        g.globalAlpha = 1; g.fillStyle = css(c[0]); disc(g, cx, y, r * 0.36)
        g.fillStyle = css(c[2]); g.beginPath(); g.moveTo(cx, y); g.arc(cx, y, r * 0.36, s.spin, s.spin + 1.3); g.closePath(); g.fill()
        g.fillStyle = "#121216"; disc(g, cx, y, r * 0.06)
    }
    if (mode === "lucioles") {
        g.globalAlpha = L ? 0.5 : 0.55; blob(g, w, h, w * 0.15, h * 1.1, h * (1.3 + lv[2] * 0.6), c[0]); blob(g, w, h, w * 0.7, h * 1.15, h * (1.1 + lv[16] * 0.6), c[1])
        for (i = 0; i < s.flies.length; i++) { var p = s.flies[i], X = (p.x + Math.sin(t * 0.7 + p.p) * 0.012) * w, Y = p.y * h, z = h * 0.021 * p.z * (1 + lv[Math.floor(p.x * 47)] * 1.2)
            var al = Math.sin(Math.PI * clamp(p.y, 0, 1)) * (0.55 + 0.45 * Math.sin(t * 2.2 + p.p * 3)); if (al <= 0.01) continue
            g.globalAlpha = al * (L ? 0.3 : 0.38); blob(g, w, h, X, Y, z * 4.5, c[p.k]); g.globalAlpha = al; g.fillStyle = L ? css(c[p.k]) : "#ffffff"; disc(g, X, Y, z) }
    }
    g.globalAlpha = 1
}

// ce qui est joué ondule avec le son (p de 0 à 1, amp : 0 en pause) ; le reste est une ligne droite
function wave(g, w, h, q, p, amp, s, col, head) {
    var pad = 0.8 * q, L = w - pad * 2, X = pad + p * L, y = h / 2, len = X - pad
    g.clearRect(0, 0, w, h); g.lineCap = "round"; g.lineJoin = "round"; g.strokeStyle = col; g.fillStyle = col
    if (X < w - pad - 1) { g.globalAlpha = 0.28; g.lineWidth = 0.45 * q; g.beginPath(); g.moveTo(X, y); g.lineTo(w - pad, y); g.stroke() }
    g.globalAlpha = 1; g.lineWidth = 0.5 * q; g.beginPath(); g.moveTo(pad, y)
    if (amp < 0.02) { g.lineTo(X, y); if (len > 0.3 * q) g.stroke(); if (head) disc(g, X, y, 0.62 * q); return }
    for (var x = 0.25 * q; x <= len; x += 0.25 * q) { var ed = Math.min(1, x / (2.2 * q), (len - x) / (1.6 * q))
        g.lineTo(pad + x, y + Math.sin(x / q * 1.75 - s.t * 5) * (0.22 + Math.min(1, at(s.lv, x / Math.max(1, len), 2) * 1.5) * 0.78) * ed * amp * (h / 2 - 0.5 * q)) }
    if (len > 0.3 * q) g.stroke()
    if (head) disc(g, X, y, (0.62 + s.kick * 0.16 * amp) * q)
}

// ---------------------------------------------------------------- le ciel
var SKY = [[-1, [16, 18, 46], [44, 40, 92]], [-0.18, [34, 32, 84], [140, 74, 122]], [0.05, [92, 82, 150], [255, 148, 96]], [0.3, [92, 146, 214], [255, 208, 158]], [1, [58, 132, 220], [168, 214, 246]]]
var CLOUDS = [[0.2, 0.28, 1, 0.012], [0.75, 0.36, 1.2, 0.008], [1.2, 0.18, 0.85, 0.015], [0.48, 0.14, 1.05, 0.01], [1, 0.1, 1.3, 0.006], [0.05, 0.1, 1.2, 0.009], [0.6, 0.46, 0.8, 0.014], [1.3, 0.34, 1, 0.011]]
function rnd(n, f) { var r = []; for (var i = 0; i < n; i++) r.push(f(i)); return r }
var STARS = rnd(26, function () { return [Math.random(), Math.random() * 0.7, Math.random() * 6] })
var DROPS = rnd(70, function () { return [Math.random(), Math.random(), 0.6 + Math.random() * 0.4] })
var GUSTS = rnd(6, function (i) { return [i / 6 + Math.random() * 0.1, 0.16 + i * 0.105, 0.7 + Math.random() * 0.6] })
var LEAVES = rnd(11, function () { return [Math.random(), 0.2 + Math.random() * 0.6, 0.7 + Math.random() * 0.7, Math.random() * 6] })
function newSky() { return { w: null, drift: 0, gust: 0, bolt: 0, wait: 3, path: [] } }

// k : état gardé d'une image à l'autre ; want : [nuages, pluie, neige, brume, orage, vent] de 0 à 1 ; hour, up, down : heure, lever et coucher (8.5 = 8 h 30)
function sky(g, w, h, q, k, dt, t, want, hour, up, down, kick) {
    var i, z
    if (!k.w) k.w = want.slice()
    for (i = 0; i < 6; i++) k.w[i] += (want[i] - k.w[i]) * (1 - Math.exp(-dt * 2.2))
    var cl = k.w[0], ra = k.w[1], sn = k.w[2], fo = k.w[3], st = k.w[4], wi = k.w[5]
    k.drift += dt * (1 + ra + wi * 9); k.gust += dt * wi
    if (!(down > up)) { up = 7.5; down = 19.5 }
    var day = hour > up && hour < down, u = day ? (hour - up) / (down - up) : ((hour - down + 24) % 24) / (24 - down + up), alt = Math.sin(Math.PI * u) * (day ? 1 : -1)
    var lit = clamp(alt * 2.2 + 0.35, 0.27, 1), gm = clamp((cl - 0.35) * 1.15 + fo * 0.45, 0, 0.85), dk = 1 - ra * 0.22 - st * 0.25
    var n = 1; while (n < 4 && SKY[n][0] < alt) n++
    var A = SKY[n - 1], B = SKY[n], f = clamp((alt - A[0]) / (B[0] - A[0]), 0, 1), gz = 0.72 * dk * lit, gb = (1.12 + sn * 0.15) * dk * lit
    var top = mix(mix(A[1], B[1], f), [150 * gz, 160 * gz, 176 * gz], gm), bot = mix(mix(A[2], B[2], f), [150 * gb, 160 * gb, 176 * gb], gm)
    var G = g.createLinearGradient(0, 0, 0, h); G.addColorStop(0, css(top)); G.addColorStop(1, css(bot)); g.globalAlpha = 1; g.fillStyle = G; g.fillRect(0, 0, w, h)
    if (alt < 0.02) { g.fillStyle = "#ffffff"; for (i = 0; i < STARS.length; i++) { z = clamp(-alt * 3 + 0.1, 0, 1) * (1 - Math.min(1, cl * 1.05)) * (0.45 + 0.45 * Math.sin(t * 1.6 + STARS[i][2])); if (z > 0.01) { g.globalAlpha = z; disc(g, STARS[i][0] * w, STARS[i][1] * h, 0.11 * q) } } }
    // la course du soleil (ou de la lune), en pointillés
    function X(v) { return (0.1 + v * 0.8) * w } function Y(v) { return (0.86 - Math.sin(Math.PI * v) * 0.66) * h }
    g.globalAlpha = 0.35; g.fillStyle = "#ffffff"; for (i = 0; i <= 24; i++) disc(g, X(i / 24), Y(i / 24), 0.075 * q)
    var sun = clamp(1.25 - cl * 0.95 - fo * 0.3, 0.12, 1)
    g.globalAlpha = 0.55 * sun; blob(g, w, h, X(u), Y(u), 3.6 * q * (1 + kick * 0.12 + (1 - sun) * 0.5), day ? [255, 214, 130] : [200, 210, 255])
    g.globalAlpha = sun; g.fillStyle = day ? "#ffe2a0" : "#eef0ff"; disc(g, X(u), Y(u), 1.05 * q)
    // nuages
    var cc = mix([255, 255, 255], [96, 104, 122], clamp((cl - 0.5) * 0.9 + ra * 0.35 + st * 0.3 - sn * 0.2, 0, 0.85)), dim = alt > 0 ? 1 : 0.55 + lit * 0.3
    g.fillStyle = css([cc[0] * dim, cc[1] * dim, cc[2] * dim])
    var P = [[-1.5, 0.3, 0.9], [-0.4, -0.2, 1.3], [1, 0.1, 1.05], [2, 0.4, 0.7]]
    for (i = 0; i < CLOUDS.length; i++) { var c = CLOUDS[i], al = clamp(cl * 8.4 - i, 0, 1) * (alt > 0 ? 0.42 + cl * 0.3 : 0.3 + cl * 0.25); if (al < 0.01) continue
        var cx = ((c[0] + k.drift * c[3]) % 1.5 - 0.25) * w, cy = c[1] * h; z = c[2] * (1 + cl * 0.35) * q; g.globalAlpha = al; g.beginPath()
        for (var j = 0; j < 4; j++) { var b = P[j]; g.moveTo(cx + (b[0] + b[2]) * z, cy + b[1] * z); g.arc(cx + b[0] * z, cy + b[1] * z, b[2] * z, 0, 6.2832) }
        g.fill() }
    function hills(col, a) { g.globalAlpha = a; g.fillStyle = col; g.beginPath(); g.moveTo(0, h); for (var i = 0; i <= 30; i++) g.lineTo(i / 30 * w, h * (0.74 - 0.1 * Math.sin(i * 0.33 + 1) - 0.05 * Math.sin(i * 0.8))); g.lineTo(w, h); g.closePath(); g.fill() }
    if (st > 0.05) { k.wait -= dt
        if (k.wait <= 0) { k.wait = 2 + Math.random() * 3.5; k.bolt = 1; k.path = [[0.3 + Math.random() * 0.6, 0.12]]; for (i = 1; i < 6; i++) k.path.push([k.path[i - 1][0] + (Math.random() - 0.5) * 0.09, 0.12 + i * 0.115]) }
        k.bolt *= Math.exp(-dt * 5)
        if (k.bolt > 0.02 && k.path.length) { g.globalAlpha = k.bolt * st * 0.55; g.fillStyle = "#dfe6ff"; g.fillRect(0, 0, w, h); g.globalAlpha = Math.min(1, k.bolt * 1.6) * st; g.strokeStyle = "#fff6cf"; g.lineWidth = 0.22 * q; g.lineJoin = "round"; g.beginPath(); g.moveTo(k.path[0][0] * w, k.path[0][1] * h); for (i = 1; i < k.path.length; i++) g.lineTo(k.path[i][0] * w, k.path[i][1] * h); g.stroke() } }
    hills(css(mix(top, [10, 10, 26], 0.55)), 0.5 + gm * 0.2)
    if (sn > 0.02) { z = clamp(lit + 0.2, 0.5, 1); hills(css([236 * z, 242 * z, 252 * z]), sn * 0.95) }
    if (ra > 0.02) { g.strokeStyle = "#dbe8ff"; g.lineWidth = 0.1 * q; for (i = 0; i < 70 * ra; i++) { z = DROPS[i][2]; var y0 = ((DROPS[i][1] + t * 1.5 * z) % 1.1) * h, x0 = ((DROPS[i][0] + k.gust * 0.8 * z) % 1) * w; g.globalAlpha = 0.5 * z * ra; g.beginPath(); g.moveTo(x0, y0); g.lineTo(x0 + (wi * 1.1 - 0.1) * z * q, y0 + 1.25 * z * q); g.stroke() } }
    if (sn > 0.02) { g.fillStyle = "#ffffff"; for (i = 0; i < 55 * sn; i++) { z = DROPS[i][2]; g.globalAlpha = 0.9 * sn * z; disc(g, ((DROPS[i][0] + Math.sin(t * 0.8 + i) * 0.018 + k.gust * 0.5 * z + 1) % 1) * w, ((DROPS[i][1] + t * 0.13 * z) % 1.06) * h, 0.17 * z * q) } }
    // le vent : des filets qui s'enroulent, et des feuilles quand il fait sec
    if (wi > 0.3) { var W = clamp((wi - 0.3) / 0.7, 0, 1), dry = 1 - Math.max(ra, sn); g.lineWidth = 0.16 * q; g.strokeStyle = "#ffffff"; g.lineCap = "round"
        for (i = 0; i < GUSTS.length; i++) { z = GUSTS[i][2]; var a = (k.gust * 0.34 * z + GUSTS[i][0]) % 1, l = 4.6 * z * q, gx = (-0.25 + a * 1.5) * w, gy = GUSTS[i][1] * h + Math.sin(i + t * 0.8) * 0.2 * q, rr = 0.62 * z * q
            g.globalAlpha = Math.sin(Math.PI * a) * 0.6 * W; g.beginPath(); g.moveTo(gx - l, gy + 0.25 * q); g.quadraticCurveTo(gx - l * 0.5, gy - 0.3 * q, gx, gy)
            for (j = 0; j <= 14; j++) { var o = Math.PI / 2 - j / 14 * 4.6, e = rr * (1 - j / 14 * 0.55); g.lineTo(gx + Math.cos(o) * e, gy - rr + Math.sin(o) * e) } g.stroke() }
        for (i = 0; i < LEAVES.length && dry > 0.05; i++) { z = LEAVES[i][2]; a = (k.gust * 0.3 * z + LEAVES[i][0]) % 1; g.save(); g.translate((-0.1 + a * 1.2) * w, (LEAVES[i][1] + Math.sin(a * 11 + LEAVES[i][3]) * 0.09) * h); g.rotate(k.gust * 5 * z + LEAVES[i][3]); g.scale(1, 0.35 + 0.65 * Math.abs(Math.sin(k.gust * 4 + LEAVES[i][3])))
            g.globalAlpha = 0.95 * W * dry * clamp(lit + 0.15, 0.4, 1); g.fillStyle = ["#e8a24a", "#c96b3c", "#9db35a"][i % 3]; g.beginPath(); g.moveTo(-0.55 * q, 0); g.quadraticCurveTo(0, -0.42 * q, 0.55 * q, 0); g.quadraticCurveTo(0, 0.42 * q, -0.55 * q, 0); g.closePath(); g.fill(); g.restore() } }
    if (fo > 0.02) { z = clamp(lit + 0.1, 0.35, 1); g.globalAlpha = fo * 0.3; g.fillStyle = css([205 * z, 211 * z, 222 * z]); g.fillRect(0, 0, w, h); z = clamp(lit + 0.2, 0.35, 1); var fc = [225 * z, 230 * z, 238 * z]
        for (i = 0; i < 4; i++) { var fy = h * (0.42 + i * 0.16) + Math.sin(t * 0.22 + i * 2) * 0.6 * q, F = g.createLinearGradient(0, fy - 2 * q, 0, fy + 2 * q); F.addColorStop(0, fade(fc)); F.addColorStop(0.5, css(fc)); F.addColorStop(1, fade(fc)); g.globalAlpha = fo * (0.6 + 0.2 * Math.sin(t * 0.5 + i * 1.7)); g.fillStyle = F; g.fillRect(0, fy - 2 * q, w, 4 * q) } }
    // le bas s'assombrit un peu : l'heure reste lisible par tous les temps
    var V = g.createLinearGradient(0, h * 0.35, 0, h); V.addColorStop(0, "rgba(12,14,30,0)"); V.addColorStop(1, "rgba(12,14,30," + (0.5 - sn * 0.12) + ")"); g.globalAlpha = 1; g.fillStyle = V; g.fillRect(0, 0, w, h)
}
