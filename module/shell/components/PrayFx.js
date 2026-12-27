.pragma library
.import "MusicFx.js" as M
// Les prières : calcul des horaires d'après la position du soleil (rien n'est demandé à Internet), date du
// calendrier musulman, et le dessin de la tuile.

// f : angle du soleil sous l'horizon pour Fajr ; i : pour Isha ; m : ou bien tant de minutes après Maghrib
var METHODS = [
    { id: "france", fr: "Musulmans de France", en: "Muslims of France", f: 12, i: 12, dfr: "Soleil à 12° sous l'horizon. Celle des Musulmans de France (ex-UOIF)", den: "Sun 12° below the horizon. Used by Musulmans de France (formerly UOIF)" },
    { id: "a15", fr: "Angle 15°", en: "15° angle", f: 15, i: 15, dfr: "Soleil à 15°. Un entre-deux, suivi par certaines mosquées", den: "Sun at 15°. A middle ground, used by some mosques" },
    { id: "a18", fr: "Angle 18°", en: "18° angle", f: 18, i: 18, dfr: "Soleil à 18°. Il ne reste plus aucune lueur dans le ciel", den: "Sun at 18°. No glow left in the sky" },
    { id: "mwl", fr: "Ligue islamique mondiale", en: "Muslim World League", f: 18, i: 17, dfr: "Soleil à 18° pour Fajr et 17° pour Isha", den: "Sun at 18° for Fajr and 17° for Isha" },
    { id: "makkah", fr: "Umm al-Qura, La Mecque", en: "Umm al-Qura, Makkah", f: 18.5, i: 18.5, m: 90, dfr: "Soleil à 18,5° pour Fajr. Isha, 90 minutes après Maghrib", den: "Sun at 18.5° for Fajr. Isha, 90 minutes after Maghrib" }
]
function method(id) { for (var k = 0; k < METHODS.length; k++) if (METHODS[k].id === id) return METHODS[k]; return METHODS[0] }
// sans choix de sa part : d'après le fuseau de la ville
function usual(tz) {
    if (/^Europe\/(Paris|Monaco)$/.test(tz)) return "france"
    if (/^Asia\/(Riyadh|Aden|Qatar|Bahrain|Kuwait)$/.test(tz)) return "makkah"
    if (/^(America|US|Canada)\//.test(tz)) return "a15"
    if (/^Asia\/(Karachi|Kolkata|Calcutta|Dhaka|Kabul)$/.test(tz)) return "a18"
    return "mwl"
}
var R = Math.PI / 180
function sunAt(jd) {      // [déclinaison en degrés, équation du temps en heures]
    var D = jd - 2451545, g = (357.529 + 0.98560028 * D) % 360, q = (280.459 + 0.98564736 * D) % 360, L = q + 1.915 * Math.sin(g * R) + 0.02 * Math.sin(2 * g * R), e = 23.439 - 0.00000036 * D
    var ra = Math.atan2(Math.cos(e * R) * Math.sin(L * R), Math.cos(L * R)) / R / 15, eq = q / 15 - ra
    return [Math.asin(Math.sin(e * R) * Math.sin(L * R)) / R, eq - 24 * Math.round(eq / 24)]
}
// heures décimales au fuseau du lieu (tz en heures) : [Fajr, lever, Dhuhr, Asr, Maghrib, Isha] ; Isha peut dépasser 24
function times(y, mo, d, lat, lon, tz, m, shadow, shift) {
    lat = Math.max(-89, Math.min(89, lat))
    var jd = Date.UTC(y, mo - 1, d) / 864e5 + 2440587.5 - lon / 360, T
    function ang(a, t, s) { var p = sunAt(jd + t), c = (-Math.sin(a * R) - Math.sin(p[0] * R) * Math.sin(lat * R)) / (Math.cos(p[0] * R) * Math.cos(lat * R)); return c < -1 || c > 1 ? NaN : 12 - p[1] + s * Math.acos(c) / R / 15 }
    function asr(t) { return ang(-Math.atan(1 / (shadow + Math.tan(Math.abs(lat - sunAt(jd + t)[0]) * R))) / R, t, 1) }
    for (;;) {
        T = [5, 6, 12, 13, 18, 18]
        for (var k = 0; k < 3; k++) { var o = T.map(function (x) { return (isNaN(x) ? 12 : x) / 24 }); T = [ang(m.f, o[0], -1), ang(0.833, o[1], -1), 12 - sunAt(jd + o[2])[1], asr(o[3]), ang(0.833, o[4], 1), m.m ? NaN : ang(m.i, o[5], 1)] }
        if (!isNaN(T[1] + T[3] + T[4]) || Math.abs(lat) < 40) break
        lat -= lat > 0 ? 1 : -1      // tout au nord, des jours sans lever ni coucher : on prend l'endroit le plus proche qui en a
    }
    // l'été, le soleil ne descend parfois pas assez bas : la nuit est alors coupée en deux
    var night = 24 - (T[4] - T[1])
    if (!(T[1] - T[0] < night / 2)) T[0] = T[1] - night / 2
    if (m.m) T[5] = T[4] + m.m / 60; else if (!(T[5] - T[4] < night / 2)) T[5] = T[4] + night / 2
    return T.map(function (x, i) { return Math.round((x + tz - lon / 15) * 60 + (i === 1 ? 0 : shift[i ? i - 1 : 0] || 0)) / 60 })
}
// calendrier Umm al-Qura, de 1447 à 1491 : un bit par mois (1 : 30 jours, 0 : 29) ; H0 : premier jour, compté depuis 1970
var HY = 1447, H0 = 20265, HM = [1373, 2778, 1748, 1701, 2855, 2637, 1197, 1389, 2906, 1876, 3913, 3730, 3366, 2646, 854, 1717, 2986, 2962, 2853, 1675, 2715, 1370, 2778, 1460, 3497, 2898, 2714, 1334, 630, 1397, 2802, 1748, 1705, 1365, 685, 1213, 2490, 1396, 2921, 2898, 2709, 1325, 2653, 1242, 2777]
var MFR = ["mouharram", "safar", "rabia al awal", "rabia ath-thani", "joumada al oula", "joumada ath-thania", "rajab", "chaabane", "ramadan", "chawwal", "dhou al-qi'da", "dhou al-hijja"]
var MEN = ["Muharram", "Safar", "Rabi' I", "Rabi' II", "Jumada I", "Jumada II", "Rajab", "Sha'ban", "Ramadan", "Shawwal", "Dhu al-Qi'dah", "Dhu al-Hijjah"]
function hijri(y, mo, d, fr) {
    var n = Math.round(Date.UTC(y, mo - 1, d) / 864e5) - H0; if (n < 0) return ""
    for (var a = 0; a < HM.length; a++) for (var k = 0; k < 12; k++) { var l = 29 + (HM[a] >> k & 1); if (n < l) return (n + 1) + " " + (fr ? MFR : MEN)[k] + " " + (HY + a); n -= l }
    return ""
}

// le ramadan de l'année a : { s, e }, premier jour et jour de l'Aïd en jours depuis 1970 ; et l'année en cours ou à venir au jour n
function ramadan(a) {
    if (a < HY || a - HY >= HM.length) return null
    var n = H0, k; for (k = 0; k < (a - HY) * 12 + 8; k++) n += 29 + (HM[Math.floor(k / 12)] >> k % 12 & 1)
    return { s: n, e: n + 29 + (HM[a - HY] >> 8 & 1) }
}
function ramadanYear(n) { for (var a = HY; a < HY + HM.length; a++) if (n <= ramadan(a).e + 2) return a; return 0 }

// la tuile : la journée est un chemin dans le ciel. s : { day, H (heure du lieu), next, t, y0, y1 (haut et bas du dessin), x0, cw (colonnes) }
var KY = [-0.2, 1, 0.66, 0, -0.2], KM = [1.3, 0, -0.55, -0.5, -0.05]
var STARS = []; for (var si = 0; si < 46; si++) STARS.push([Math.abs(Math.sin(si * 127.1 + 3.7) * 43758.5) % 1, Math.abs(Math.sin(si * 311.7 + 1.3) * 24634.6) % 1])
// où le soleil se lève sur le chemin : [x, y], avec les mêmes mesures que scene()
function way(v, y0, y1, q) { v = M.clamp(v, 0, 4); var ho = y0 + (y1 - y0) * 0.74, i = Math.min(3, Math.floor(v)), u = v - i, u2 = u * u, u3 = u2 * u; return ho - (ho - y0 - 0.7 * q) * ((2 * u3 - 3 * u2 + 1) * KY[i] + (u3 - 2 * u2 + u) * KM[i] + (3 * u2 - 2 * u3) * KY[i + 1] + (u3 - u2) * KM[i + 1]) }
function rise(day, q, y0, y1, x0, cw) { var v = M.clamp((day.sun - day.t[0]) / Math.max(0.01, day.t[1] - day.t[0]), 0, 1); return [x0 + cw * (v + 0.5), way(v, y0, y1, q)] }
function scene(g, w, h, q, s) {
    var S = s.day.t, up = s.day.sun, H = s.H, t = s.t, i, x, y, fa = S[0], ma = S[3], is = S[4], mix = M.mix, css = M.css, clamp = M.clamp
    var alt = H >= up && H < ma ? Math.sin(Math.PI * (H - up) / (ma - up)) : H < up ? (H < fa ? -0.4 - 0.6 * Math.min(1, (fa - H) / 2) : -0.4 * (up - H) / Math.max(0.01, up - fa)) : H < is ? -0.4 * (H - ma) / Math.max(0.01, is - ma) : -0.4 - 0.6 * Math.min(1, (H - is) / 2), nt = clamp(-alt * 2.6, 0, 1)
    var n = 1; while (n < M.SKY.length - 1 && M.SKY[n][0] < alt) n++
    var A = M.SKY[n - 1], B = M.SKY[n], f = clamp((alt - A[0]) / (B[0] - A[0]), 0, 1), top = mix(A[1], B[1], f), bot = mix(A[2], B[2], f)
    var y0 = s.y0, y1 = s.y1, ho = y0 + (y1 - y0) * 0.74, amp = ho - y0 - 0.7 * q
    function PX(i) { return s.x0 + s.cw * (i + 0.5) }
    function PY(v) { return way(v, y0, y1, q) }
    var G = g.createLinearGradient(0, 0, 0, ho); G.addColorStop(0, css(top)); G.addColorStop(1, css(bot)); g.globalAlpha = 1; g.fillStyle = G; g.fillRect(0, 0, w, h)
    if (nt > 0.02) { g.fillStyle = "#ffffff"; for (i = 0; i < STARS.length; i++) { var al = nt * (0.35 + 0.4 * Math.sin(t * 1.3 + i * 2.1)) * (1 - STARS[i][1] * 0.6); if (al > 0.01) { g.globalAlpha = al; M.disc(g, STARS[i][0] * w, STARS[i][1] * ho, (0.07 + (i % 4) * 0.03) * q) } } }
    // où en est la journée : 0 à Fajr, 4 à Isha
    var night = H < fa || H >= is, pos = 0
    if (!night) { i = 3; while (S[i] > H) i--; pos = i + (H - S[i]) / Math.max(0.01, S[i + 1] - S[i]) }
    var sx = night ? PX(2.75) : PX(pos), sy = night ? y0 + amp * 0.2 : PY(pos), sr = Math.min(1.35 * q, amp * 0.24)
    if (!night) { var wm = clamp(1 - Math.abs(alt) * 2.2, 0, 1); g.globalAlpha = 0.5; M.blob(g, w, h, sx, sy, sr * (5 + wm * 3), wm > 0.5 ? [255, 150, 96] : [255, 218, 140]); g.globalAlpha = 1; g.fillStyle = css(mix([255, 226, 160], [255, 168, 104], wm)); M.disc(g, sx, sy, sr) }
    else { g.globalAlpha = 0.4; M.blob(g, w, h, sx, sy, sr * 5, [190, 205, 255]); g.globalAlpha = 1; g.fillStyle = "#f4f1dc"; g.beginPath(); g.arc(sx, sy, sr * 1.15, 0.9, 5.1, false); g.arc(sx + sr * 0.52, sy - sr * 0.1, sr * 0.92, 4.75, 1.2, true); g.closePath(); g.fill() }
    // au loin des collines, puis la mosquée
    var gd = css(mix(bot, [16, 16, 38], 0.62)); g.fillStyle = css(mix(bot, [16, 16, 38], 0.38)); g.beginPath(); g.moveTo(0, h)
    for (i = 0; i <= 40; i++) g.lineTo(i / 40 * w, ho - q * (1.1 + 0.9 * Math.sin(i * 0.31 + 0.6) + 0.4 * Math.sin(i * 0.83))); g.lineTo(w, h); g.closePath(); g.fill()
    var z = Math.min(amp * 0.62, 6.4 * q) / 10, mx = PX(3.5), by = ho + 0.35 * q
    function X(v) { return mx + v * z } function Y(v) { return by - v * z }
    function dome(x, y, r) { g.beginPath(); g.moveTo(X(x - r), Y(y)); g.bezierCurveTo(X(x - r * 1.25), Y(y + r * 0.95), X(x - r * 0.3), Y(y + r * 1.1), X(x), Y(y + r * 1.65)); g.bezierCurveTo(X(x + r * 0.3), Y(y + r * 1.1), X(x + r * 1.25), Y(y + r * 0.95), X(x + r), Y(y)); g.closePath(); g.fill() }
    function box(x, y, ww, hh) { g.fillRect(X(x), Y(y), ww * z, hh * z) }
    g.fillStyle = gd; box(-6, 3.4, 12, 4.4); box(-3, 4.4, 6, 2); dome(0, 4.3, 2.7); dome(-4.6, 3.3, 1.05); dome(4.6, 3.3, 1.05); box(-0.07, 9.7, 0.14, 1.2)
    for (i = -8; i <= 8; i += 16) { box(i - 0.5, 9.05, 1, 10); box(i - 0.85, 6.6, 1.7, 0.5); g.beginPath(); g.moveTo(X(i - 0.75), Y(9)); g.lineTo(X(i), Y(12)); g.lineTo(X(i + 0.75), Y(9)); g.closePath(); g.fill() }
    var li = clamp(0.45 - alt * 2.2, 0, 1)      // le soir, les fenêtres s'allument
    if (li > 0.02) { g.globalAlpha = li * 0.5; M.blob(g, w, h, X(0), Y(1.6), 7 * z, [255, 190, 110]); g.globalAlpha = li * 0.95; g.fillStyle = "#ffd28a"
        for (i = -2; i <= 2; i++) { x = i * 2.3; var a = i ? 0.42 : 0.62, e = i ? 1.7 : 2.1; g.beginPath(); g.moveTo(X(x - a), Y(0.5)); g.lineTo(X(x - a), Y(e)); g.quadraticCurveTo(X(x - a), Y(e + 0.6), X(x), Y(e + 0.95)); g.quadraticCurveTo(X(x + a), Y(e + 0.6), X(x + a), Y(e)); g.lineTo(X(x + a), Y(0.5)); g.closePath(); g.fill() }
        box(-8.16, 8.3, 0.32, 0.8); box(7.84, 8.3, 0.32, 0.8) }
    g.globalAlpha = 1; var F = g.createLinearGradient(0, ho, 0, h); F.addColorStop(0, gd); F.addColorStop(1, css(mix(bot, [12, 12, 30], 0.82))); g.fillStyle = F; g.beginPath(); g.moveTo(0, h)
    for (i = 0; i <= 30; i++) g.lineTo(i / 30 * w, ho + 0.25 * q * Math.sin(i * 0.5 + 1)); g.lineTo(w, h); g.closePath(); g.fill()
    // le chemin et les cinq prières, par-dessus ; en pointillés ce qui reste
    g.fillStyle = "#ffffff"; g.globalAlpha = 0.55; var px = -99, py = 0
    for (i = 0; i <= 400; i++) { var v = i / 100; if (!night && v < pos) continue; x = PX(v); y = PY(v); if ((x - px) * (x - px) + (y - py) * (y - py) > 0.6 * q * q) { M.disc(g, x, y, 0.085 * q); px = x; py = y } }
    g.strokeStyle = "#ffffff"; g.lineCap = "round"; g.lineJoin = "round"
    if (!night && pos > 0) { g.globalAlpha = 0.75; g.lineWidth = 0.2 * q; g.beginPath(); g.moveTo(PX(0), PY(0)); for (i = 1; i <= 60; i++) g.lineTo(PX(pos * i / 60), PY(pos * i / 60)); g.stroke() }
    var up1 = rise(s.day, q, y0, y1, s.x0, s.cw); g.globalAlpha = 1; g.fillStyle = "#ffd98a"; M.disc(g, up1[0], up1[1], 0.34 * q)      // le lever
    for (i = 0; i < 5; i++) { x = PX(i); y = PY(i); var on = i === s.next
        if (on) { var u = (t * 0.45) % 1; g.globalAlpha = (1 - u) * 0.7; g.lineWidth = 0.14 * q; g.beginPath(); g.arc(x, y, (0.6 + u * 1.3) * q, 0, 6.2832); g.stroke() }
        g.globalAlpha = 1; g.fillStyle = on || H >= S[i] && !night ? "#ffffff" : gd; M.disc(g, x, y, (on ? 0.62 : 0.42) * q); g.lineWidth = 0.16 * q; g.beginPath(); g.arc(x, y, (on ? 0.62 : 0.42) * q, 0, 6.2832); g.stroke()
        if (on) { g.fillStyle = css(mix(bot, [214, 92, 70], 0.5)); M.disc(g, x, y, 0.28 * q) } }
    var V = g.createLinearGradient(0, 0, 0, y0 + 2 * q); V.addColorStop(0, "rgba(12,14,34,0.34)"); V.addColorStop(1, "rgba(12,14,34,0)"); g.globalAlpha = 1; g.fillStyle = V; g.fillRect(0, 0, w, y0 + 2 * q)
}

// réglages : le soleil sous l'horizon à Fajr et à Isha. depth(a) : hauteur du soleil à a degrés
function depth(h, a) { return 62 + a * 4.6 }
function explain(g, w, h, m) {
    var H = 62, L = w * 0.144, Rr = w * 0.856, u = w * 0.278, d = w * 0.722, yf = depth(h, m.f), yi = depth(h, m.m ? 17 : m.i), i
    var G = g.createLinearGradient(0, 0, w, 0), C = [[0, "#1c2350"], [0.24, "#d9805f"], [0.38, "#6fa9e0"], [0.62, "#6fa9e0"], [0.76, "#d9705a"], [1, "#1c2350"]]
    for (i = 0; i < 6; i++) G.addColorStop(C[i][0], C[i][1]); g.globalAlpha = 1; g.fillStyle = G; g.fillRect(0, 0, w, H); g.fillStyle = "#171a33"; g.fillRect(0, H, w, h - H)
    g.fillStyle = "#ffffff"; g.globalAlpha = 0.85; g.fillRect(0, H - 1, w, 2)
    function bez(a, b, c, v) { return (1 - v) * (1 - v) * a + 2 * v * (1 - v) * b + v * v * c }
    g.globalAlpha = 0.55; var P = [[L, yf, (L + u) / 2 + 8, H + 28, u, H], [u, H, w / 2, -46, d, H], [d, H, (d + Rr) / 2 - 8, H + 28, Rr, yi]]
    for (var k = 0; k < 3; k++) { var n = k === 1 ? 44 : 14; for (i = 0; i <= n; i++) M.disc(g, bez(P[k][0], P[k][2], P[k][4], i / n), bez(P[k][1], P[k][3], P[k][5], i / n), 0.9) }
    g.globalAlpha = 0.8; for (i = H + 5; i < yf - 13; i += 7) g.fillRect(L - 0.8, i, 1.6, 3); for (i = H + 5; i < yi - 13; i += 7) g.fillRect(Rr - 0.8, i, 1.6, 3)
    for (k = 0; k < 2; k++) { g.fillStyle = "#ffb45e"; g.globalAlpha = 0.22; M.disc(g, k ? Rr : L, k ? yi : yf, 17); g.globalAlpha = 1; g.fillStyle = "#ffc46b"; M.disc(g, k ? Rr : L, k ? yi : yf, 10); M.disc(g, k ? d : u, H, 5) }
}
