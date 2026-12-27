.pragma library
.import "MusicFx.js" as M
// La tuile météo : un petit paysage sous le ciel de la ville. La colline suit les températures des prochaines heures.
// Les arbres : [entre quelles heures, décalage, taille, rond]. Jamais sur une température.
var TREES = [[1, -0.12, 0.95, 0], [1, 0.13, 0.72, 1], [3, -0.13, 0.78, 1], [3, 0.11, 1, 0], [4, 0.02, 0.8, 0], [5, -0.1, 1.05, 0], [5, 0.14, 0.74, 1]]

// la forme de la colline : s = { T, n, x0, cw, y0, y1, foot }
function shape(s) {
    var T = s.T.slice(0, s.n), lo = Math.min.apply(null, T), hi = Math.max.apply(null, T), z = s.y1 - s.y0
    return { md: (hi + lo) / 2, sp: Math.max(7, hi - lo), by: s.y0 + z * (s.foot ? 0.74 : 0.72), am: z * (s.foot ? 0.3 : 0.2) }
}
function ground(s, f, x, q) {
    var v = M.clamp((x - s.x0) / s.cw - 0.5, 0, s.n - 1), i = Math.min(s.n - 2, Math.floor(v)), u = v - i
    return f.by - f.am * ((s.T[i] + (s.T[i + 1] - s.T[i]) * u * u * (3 - 2 * u) - f.md) / f.sp) + 0.22 * q * Math.sin(x / q * 0.5)
}
function tone(a, z) { return [a[0] * z, a[1] * z, a[2] * z] }

// s, en plus : { k: état du ciel, want, H, up, down, t, dt, sn: neige au sol, at: heure montrée }
function scene(g, w, h, q, s) {
    var i, j, x, y, a, b, c, p, mix = M.mix, css = M.css, clamp = M.clamp, disc = M.disc, t = s.t, up = s.up, dn = s.down, H = s.H, F = shape(s), zz = s.y1 - s.y0, D = M.DROPS
    if (!(dn > up)) { up = 7.5; dn = 19.5 }
    s.k.bare = { y0: s.y0 + 1.2 * q, y1: s.y0 + zz * 0.95 }
    M.sky(g, w, h, q, s.k, s.dt, t, s.want, H, up, dn, 0)
    var W = s.k.w, cl = W[0], ra = W[1], fo = W[3], st = W[4], wi = W[5], fg = W[6], dr = W[7], ic = W[9], ho = W[10], sn = s.sn, wind = s.k.gust
    var day = H > up && H < dn, u = day ? (H - up) / (dn - up) : ((H - dn + 24) % 24) / (24 - dn + up), alt = Math.sin(Math.PI * u) * (day ? 1 : -1), lit = clamp(alt * 2.2 + 0.35, 0.2, 1), nt = clamp(0.5 - alt * 2.4 + (cl > 0.8 ? 0.25 : 0) * (ra + st), 0, 1)
    var warm = s.T[Math.round(s.at)], G = function (x) { return ground(s, F, x, q) }
    var haze = tone([205, 212, 224], clamp(lit + 0.05, 0.25, 1) * (1 - ra * 0.3 - st * 0.22)), mist = clamp(fg * 0.55 + fo * 0.4 + ra * 0.1, 0, 0.7)
    var land = mix(mix(mix(tone([98, 150, 96], lit), tone([196, 170, 96], lit), ho * 0.75), tone([190, 214, 228], lit), ic * 0.5), tone([232, 239, 250], clamp(lit + 0.16, 0.42, 1)), sn)
    var far = mix(mix(tone([92, 138, 138], lit), tone([204, 164, 110], lit), ho * 0.7), tone([205, 217, 236], clamp(lit + 0.14, 0.38, 1)), sn)
    // au loin
    g.globalAlpha = 1; g.fillStyle = css(mix(far, haze, clamp(0.32 + mist, 0, 0.9))); g.beginPath(); g.moveTo(0, h)
    for (i = 0; i <= 50; i++) g.lineTo(i / 50 * w, F.by - F.am * 0.62 - q * (0.9 * Math.sin(i * 0.21 + 2.2) + 0.4 * Math.sin(i * 0.52)))
    g.lineTo(w, h); g.closePath(); g.fill()
    // des oiseaux quand il fait beau
    a = clamp(alt * 4, 0, 1) * clamp(1 - ra * 3 - sn * 3 - st - fg * 2 - wi * 1.2 - cl * 0.9, 0, 1); g.lineCap = "round"
    if (a > 0.02) { g.strokeStyle = css(tone([40, 52, 80], lit)); g.lineWidth = 0.16 * q; g.globalAlpha = a * 0.75
        for (i = 0; i < 4; i++) { x = (((t * 0.028 + i * 0.035 + (i % 2) * 0.012) % 1.3) - 0.15) * w; y = s.y0 + zz * (0.2 + 0.05 * i) + Math.sin(t * 0.9 + i) * 0.4 * q; b = Math.sin(t * 7 + i * 1.7) * 0.3 * q
            g.beginPath(); g.moveTo(x - 0.6 * q, y - b); g.quadraticCurveTo(x - 0.25 * q, y - 0.22 * q, x, y); g.quadraticCurveTo(x + 0.25 * q, y - 0.22 * q, x + 0.6 * q, y - b); g.stroke() } }
    // les arbres plient avec le vent
    var z = Math.min(q * 1.05, zz * (s.foot ? 0.1 : 0.085)), white = css(tone([246, 249, 255], clamp(lit + 0.2, 0.5, 1)))
    for (i = 0; i < TREES.length; i++) { var R = TREES[i], v = R[0] / s.n; if (R[0] >= s.n || !s.foot && R[0] < 3) continue
        x = s.x0 + (R[0] + R[1]) * s.cw; y = G(x) + 0.15 * q; var T0 = z * 2.5 * R[2]; b = wi * (0.34 + 0.2 * Math.sin(t * 2.6 + v * 9) + 0.08 * Math.sin(t * 6.1 + v * 20)) + (0.025 + ra * 0.03) * Math.sin(t * 1.4 + v * 12)
        g.save(); g.translate(x, y); g.globalAlpha = 1; g.strokeStyle = css(mix(tone([92, 70, 62], lit), haze, mist * 0.5)); g.lineWidth = 0.24 * z; g.beginPath(); g.moveTo(0, 0); g.quadraticCurveTo(0, -T0 * 0.4, b * T0 * 0.35, -T0 * 0.6); g.stroke()
        var leaf = css(mix(mix(tone(R[3] ? [70, 128, 88] : [52, 108, 88], lit), tone([186, 150, 74], lit), ho * 0.5), haze, mist * 0.55))
        if (R[3]) { g.fillStyle = leaf; disc(g, b * T0 * 0.527, -0.85 * T0, 0.46 * T0); disc(g, -0.24 * T0 + b * T0 * 0.384, -0.62 * T0, 0.34 * T0); disc(g, 0.26 * T0 + b * T0 * 0.397, -0.64 * T0, 0.36 * T0)
            if (sn > 0.05) { g.globalAlpha = sn; g.fillStyle = white; g.beginPath(); g.arc(b * T0 * 0.5, -0.85 * T0, 0.46 * T0, 3.5, 5.9); g.closePath(); g.fill() } }
        else for (j = 0; j < 3; j++) { var yb = -T0 * (0.22 + j * 0.32), hh = T0 * 0.55, ww = T0 * (0.4 - j * 0.09), o = -b * yb * 0.62, o2 = b * (hh - yb) * 0.72
            g.globalAlpha = 1; g.fillStyle = leaf; g.beginPath(); g.moveTo(o - ww, yb); g.lineTo(o2, yb - hh); g.lineTo(o + ww, yb); g.closePath(); g.fill()
            if (sn > 0.05) { g.globalAlpha = sn; g.fillStyle = white; g.beginPath(); g.moveTo(o2 - ww * 0.42, yb - hh * 0.56); g.lineTo(o2, yb - hh * 1.04); g.lineTo(o2 + ww * 0.42, yb - hh * 0.56); g.quadraticCurveTo(o2, yb - hh * 0.4, o2 - ww * 0.42, yb - hh * 0.56); g.closePath(); g.fill() } }
        g.restore() }
    // la maison : la cheminée fume quand il fait frais, la fumée suit le vent, les fenêtres s'allument quand il fait sombre
    x = s.x0 + (s.foot ? 2 : s.n > 5 ? 2.45 : 3.72) * s.cw; y = G(x) + 0.3 * q; a = z * 1.15
    function wall(m) { return css(mix(tone(m, lit), haze, mist * 0.4)) }
    c = clamp((17 - warm) / 6, 0, 1)
    if (c > 0.02) { g.fillStyle = css(tone([238, 240, 246], clamp(lit + 0.15, 0.45, 1))); for (i = 0; i < 7; i++) { p = (t * 0.16 + i / 7) % 1; g.globalAlpha = c * (1 - p) * 0.5 * Math.min(1, p * 8); disc(g, x + 0.72 * a + (p * p * (0.8 + wi * 7) + Math.sin(t * 0.9 + p * 6) * 0.16 * p) * a, y - 2.75 * a - p * (3.2 - wi * 2.1) * a, (0.28 + p * 0.85) * a) } }
    g.globalAlpha = 1; g.fillStyle = wall([150, 104, 96]); g.fillRect(x + 0.5 * a, y - 2.7 * a, 0.42 * a, 1.1 * a); g.fillStyle = wall([244, 230, 214]); g.fillRect(x - 1.15 * a, y - 1.45 * a, 2.3 * a, 1.6 * a)
    g.fillStyle = wall([188, 92, 84]); g.beginPath(); g.moveTo(x - 1.5 * a, y - 1.4 * a); g.lineTo(x, y - 2.6 * a); g.lineTo(x + 1.5 * a, y - 1.4 * a); g.closePath(); g.fill()
    if (sn > 0.05) { g.globalAlpha = sn; g.strokeStyle = white; g.lineWidth = 0.3 * a; g.lineJoin = "round"; g.beginPath(); g.moveTo(x - 1.4 * a, y - 1.55 * a); g.lineTo(x, y - 2.68 * a); g.lineTo(x + 1.4 * a, y - 1.55 * a); g.stroke() }
    if (nt > 0.02) { g.globalAlpha = nt * 0.55; M.blob(g, w, h, x, y - 0.8 * a, 4.2 * a, [255, 196, 110]) }
    g.globalAlpha = 1; g.fillStyle = css(mix(tone([96, 124, 150], lit), [255, 214, 138], nt)); g.fillRect(x - 0.78 * a, y - 1.12 * a, 0.5 * a, 0.5 * a); g.fillRect(x + 0.3 * a, y - 1.12 * a, 0.5 * a, 0.5 * a); g.fillStyle = wall([122, 78, 72]); g.fillRect(x - 0.18 * a, y - 0.95 * a, 0.38 * a, 0.95 * a)
    // la terre, par-dessus les pieds des arbres
    var L = g.createLinearGradient(0, F.by - F.am * 0.5, 0, Math.max(s.y1 + 0.6 * q, F.by + F.am)); L.addColorStop(0, css(mix(land, haze, mist * 0.5))); L.addColorStop(1, css(mix(tone([28, 52, 58], 0.35 + lit * 0.65), [84, 104, 138], sn * 0.45 * lit)))
    g.fillStyle = L; g.beginPath(); g.moveTo(0, h); for (i = 0; i <= 90; i++) g.lineTo(i / 90 * w, G(i / 90 * w)); g.lineTo(w, h); g.closePath(); g.fill()
    // la pluie devant, et ses éclats au sol
    var wet = Math.max(ra, dr * 0.4)
    if (wet > 0.02) { g.strokeStyle = "#e4eeff"; for (i = 0; i < 46 * wet; i++) { c = D[i][2]; p = (t * 1.5 * c + D[i][1]) % 1; x = ((D[i][0] + wind * 0.8 * c) % 1) * w
        if (i % 2) { g.globalAlpha = 0.4 * wet * c; g.lineWidth = 0.1 * q; y = s.y0 + p * (zz + 3 * q); g.beginPath(); g.moveTo(x, y); g.lineTo(x + (wi * 1.1 - 0.1) * c * q, y + 1.2 * c * q); g.stroke() }
        else { p = p * 3 % 1; y = G(x) + (0.2 + (i % 5) * 0.22) * q; a = (0.1 + p * 0.6) * q; g.globalAlpha = 0.6 * wet * (1 - p); g.lineWidth = 0.09 * q; g.beginPath(); g.moveTo(x - a, y); g.quadraticCurveTo(x, y - a * 0.7, x + a, y); g.stroke() } } }
    if (W[2] > 0.02) { g.fillStyle = "#ffffff"; for (i = 0; i < D.length; i += 3) { c = D[i][2]; g.globalAlpha = 0.9 * W[2] * c; disc(g, ((D[i][0] + Math.sin(t * 0.8 + i) * 0.02 + wind * 0.5 * c + 0.4) % 1) * w, s.y0 * 0.5 + ((D[i][1] + t * 0.12 * c) % 1) * (s.y1 - s.y0 * 0.5), 0.2 * c * q) } }
    c = Math.max(fg, fo * 0.7)
    if (c > 0.02) for (i = 0; i < 5; i++) { g.save(); g.translate((((i / 5 * 1.5 + t * (i % 2 ? 0.018 : -0.013) + 9000) % 1.5) - 0.25) * w, F.by - F.am * 0.2 + (i % 3 - 1) * 0.8 * q); g.scale(3.2, 1); g.globalAlpha = c * 0.5; M.puff(g, 2.1 * q, haze); g.restore() }
    // des lucioles les nuits douces
    c = clamp((warm - 14) / 4, 0, 1) * clamp(-alt * 5, 0, 1) * (1 - Math.min(1, ra * 3 + cl * 0.6))
    if (c > 0.02) for (i = 0; i < 9; i++) { x = ((i * 0.137 + 0.05 * Math.sin(t * 0.21 + i * 2) + 1) % 1) * w; y = G(x) - (0.5 + 1.2 * Math.abs(Math.sin(t * 0.33 + i * 1.9))) * q; a = Math.max(0, Math.sin(t * 1.3 + i * 2.4)); if (a < 0.02) continue
        g.save(); g.translate(x, y); g.globalAlpha = c * a * 0.6; M.puff(g, 0.9 * q, [214, 255, 130]); g.restore(); g.globalAlpha = c * a; g.fillStyle = "#f2ffc4"; disc(g, x, y, 0.14 * q) }
    // un point par heure ; celle qu'on regarde bat doucement
    if (s.foot) for (i = 0; i < s.n; i++) { x = s.x0 + s.cw * (i + 0.5); y = G(x); a = clamp(1 - Math.abs(s.at - i), 0, 1)
        if (a > 0.02) { p = (t * 0.45) % 1; g.globalAlpha = (1 - p) * 0.7 * a; g.strokeStyle = "#ffffff"; g.lineWidth = 0.14 * q; g.beginPath(); g.arc(x, y, (0.5 + p * 1.2) * q, 0, 6.2832); g.stroke() }
        g.globalAlpha = 1; g.fillStyle = "#ffffff"; disc(g, x, y, (0.34 + a * 0.18) * q) }
    var V = g.createLinearGradient(0, 0, 0, s.y0 + 1.5 * q); V.addColorStop(0, "rgba(10,18,40,0.36)"); V.addColorStop(1, "rgba(10,18,40,0)"); g.globalAlpha = 1; g.fillStyle = V; g.fillRect(0, 0, w, s.y0 + 1.5 * q)
}
