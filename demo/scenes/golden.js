// Golden hour : une vallée au coucher du soleil. Grands nuages modelés par la lumière, collines
// dans la brume dorée, un arbre seul sur la butte, hautes herbes à contre-jour que les rafales couchent.
function GoldenScene(cv, mk) {
  var P = Prelude(cv, mk, 81), Q = Paint(P), W = P.W, H = P.H, g = P.g, R = P.R, rnd = P.rnd, lin = P.lin, rad = P.rad;
  var SX = 1090, SY = 520, i, bgc = P.off(W, H), b = bgc[1];
  b.fillStyle = lin(b, 0, 0, 0, 640, [[0, '#d9b4c4'], [0.3, '#f3c7b6'], [0.62, '#fdd6a2'], [1, '#ffe3ae']]); b.fillRect(0, 0, W, H);
  P.glow(b, SX, SY, 780, '255,206,150', 0.7);
  // nuages lointains, en bandes fines
  b.drawImage(P.soft(5, function (x) { for (var i = 0; i < 26; i++) { var cy = R(60, 470), k = cy / 470; x.fillStyle = 'rgba(' + (rnd() < 0.5 ? '255,238,214' : '236,160,160') + ',' + (0.16 + 0.22 * k).toFixed(2) + ')'; x.beginPath(); x.ellipse(R(-50, W + 50), cy, R(90, 300), R(2, 8), 0, 0, 7); x.fill(); } }), 0, 0, W, H);
  // cumulus : éclairés par le soleil, ils dérivent lentement (deux plans)
  function bank(list) { var c = P.off(W + 700, H), x = c[1]; list.forEach(function (n) { Q.cumulus(x, n[0], n[1], n[2], n[3], n[4], n[0] < SX ? 0.8 : -0.8, 0.1); });
    P.blurCanvas(c[0], 2.4 * P.dpr); x.globalCompositeOperation = 'destination-out'; x.fillStyle = lin(x, 0, 470, 0, 590, [[0, 'rgba(0,0,0,0)'], [1, 'rgba(0,0,0,1)']]); x.fillRect(0, 470, W + 700, H); c[0]._w = W + 700; return Q.crop(c[0], 0, 240, W + 700, 350); }
  var far = bank([[220, 560, 520, 170, ['#fff0cf', '#f7c2a6', '#dd9a9c']], [820, 575, 420, 90, ['#fff3d6', '#fbd0a8', '#eeb09a']], [1420, 560, 560, 190, ['#fff2d2', '#f9c79f', '#e0a098']], [1900, 560, 420, 150, ['#fff0cf', '#f7c2a6', '#dd9a9c']]]);
  var near = bank([[60, 585, 620, 300, ['#fff6de', '#f6b99c', '#c98796']], [1560, 590, 700, 340, ['#fff6de', '#f7bd98', '#cb8a94']]]);
  // le relief : cinq plans, de plus en plus chauds
  var land = P.off(W, H), l = land[1];
  [[545, 46, 0.0032, '#e3a598', 8], [578, 40, 0.0045, '#d08d84', 4], [610, 34, 0.006, '#b97568', 1.5]].forEach(function (h, k) {
    l.drawImage(P.soft(h[4], function (x) { var y = Q.ridge(x, h[0], h[1], h[2], h[3], 4);
      if (k) for (var i = 0; i < 260; i++) { var tx = R(0, W), s = R(3, 9) * k; x.beginPath(); x.ellipse(tx, y(tx) - s * 0.3, s * 0.6, s, 0, 0, 7); x.fill(); } }), 0, 0, W, H);
    l.fillStyle = lin(l, 0, h[0] - 20, 0, h[0] + 90, [[0, 'rgba(255,214,150,0)'], [1, 'rgba(255,214,150,0.5)']]); l.globalCompositeOperation = 'source-atop'; l.fillRect(0, 0, W, H); l.globalCompositeOperation = 'source-over'; });
  P.glow(l, SX, 560, 330, '255,226,150', 0.5);
  // la butte
  function hill(px) { return 662 - 74 * Math.exp(-Math.pow((px - 270) / 330, 2)) + 22 * Math.sin(px * 0.0045 + 1.2); }
  l.fillStyle = lin(l, 0, 590, 0, H, [[0, '#a9683f'], [0.4, '#7c4730'], [1, '#4b2a24']]); l.beginPath(); l.moveTo(0, H); for (var px = 0; px <= W; px += 8) l.lineTo(px, hill(px)); l.lineTo(W, H); l.fill();
  for (i = 0; i < 5200; i++) { px = R(-10, W + 10); var d = Math.pow(rnd(), 1.4), y0 = hill(px) + d * 150, lit = Math.max(0, 1 - Math.abs(px - SX) / 620);
    Q.blade(l, px, y0 + 3, R(7, 15) + d * 22, R(-5, 7), 1.1 + d, Q.rgba(rnd() < 0.18 + 0.5 * lit * (1 - d) ? '#ffcf86' : Q.mix('#b4703f', '#54302a', Math.min(1, d + R(0, 0.3))), R(0.45, 0.9).toFixed(2))); }
  // l'arbre : tronc et branches, puis le feuillage en touffes (bougé par le vent)
  var TX = 262, TY = hill(262) + 6, tips = [];
  // chaque branche est une forme effilée qui prolonge la précédente : ni jointure visible, ni tuyau
  function limb(pts, w0, w1) { var L = [], Rr = [], n = 14, i, k; for (i = 0; i <= n; i++) { var u = i / n, v = 1 - u, px = v * v * pts[0][0] + 2 * v * u * pts[1][0] + u * u * pts[2][0], py = v * v * pts[0][1] + 2 * v * u * pts[1][1] + u * u * pts[2][1], a = Math.atan2(v * (pts[1][1] - pts[0][1]) + u * (pts[2][1] - pts[1][1]), v * (pts[1][0] - pts[0][0]) + u * (pts[2][0] - pts[1][0])), w = (w0 + (w1 - w0) * u) / 2; L.push([px - Math.sin(a) * w, py + Math.cos(a) * w]); Rr.push([px + Math.sin(a) * w, py - Math.cos(a) * w]); } l.beginPath(); L.forEach(function (p) { l.lineTo(p[0], p[1]); }); for (i = n; i >= 0; i--) l.lineTo(Rr[i][0], Rr[i][1]); l.closePath(); l.fill(); l.beginPath(); l.arc(pts[2][0], pts[2][1], w1 / 2, 0, 7); l.fill(); if (w0 > 5) { l.strokeStyle = 'rgba(255,186,112,0.55)'; l.lineWidth = Math.min(2, w0 * 0.12); l.beginPath(); L.forEach(function (p, i) { if (i) l.lineTo(p[0] - 1, p[1]); else l.moveTo(p[0] - 1, p[1]); }); l.stroke(); } }
  // ombre longue, à l'opposé du soleil
  l.save(); l.translate(TX - 70, TY + 16); l.transform(1, 0.06, 0, 0.13, 0, 0); P.glow(l, 0, 0, 190, '52,22,24', 0.75); l.restore();
  (function br(x0, y0, a, len, w, dep) { var x1 = x0 + Math.cos(a) * len, y1 = y0 + Math.sin(a) * len; l.fillStyle = dep ? lin(l, x0 - w, 0, x0 + w * 1.4, 0, [[0, '#38201d'], [0.7, Q.mix('#4a2a22', '#6a3c2c', dep / 6)], [1, '#8a5232']]) : lin(l, TX - 28, 0, TX + 30, 0, [[0, '#2e1a19'], [0.5, '#4a2a22'], [0.82, '#8a5232'], [1, '#d08a4c']]); limb([[x0, y0], [x0 + Math.cos(a - 0.22) * len * 0.5, y0 + Math.sin(a - 0.22) * len * 0.5], [x1, y1]], w, w * 0.72); if (dep > 1) tips.push([x1, y1]); if (dep > 5) return; var n = dep ? 2 : 3; for (var k = 0; k < n; k++) br(x1, y1, a + (k - (n - 1) / 2) * R(0.6, 0.95) + R(-0.12, 0.12), len * R(0.68, 0.84), w * 0.66, dep + 1); })(TX + 3, TY - 50, -1.5, 50, 28, 0); for (i = 0; i < 46; i++) { var bv = rnd(), bu = R(-1, 1), by = TY - 104 + bv * 52; l.strokeStyle = i % 3 ? 'rgba(28,12,12,' + R(0.2, 0.5).toFixed(2) + ')' : 'rgba(255,196,124,' + (0.1 + 0.3 * Math.max(0, bu)).toFixed(2) + ')'; l.lineWidth = R(0.7, 1.8); l.beginPath(); l.moveTo(TX + 6 + bu * 8, by); l.quadraticCurveTo(TX + 4 + bu * 9, by + 12, TX + 3 + bu * 11, by + 26); l.stroke(); }
  // le tronc : il s'évase, ses racines plongent dans la butte, l'écorce est sillonnée
  (function () { var B = TY + 12; function trunk() { l.beginPath(); l.moveTo(TX - 12, TY - 62); l.bezierCurveTo(TX - 14, TY - 34, TX - 15, TY - 16, TX - 26, TY - 3); l.quadraticCurveTo(TX - 40, TY + 5, TX - 58, B); l.quadraticCurveTo(TX - 34, B - 1, TX - 22, B + 4); l.quadraticCurveTo(TX - 10, B - 4, TX - 2, B + 6); l.quadraticCurveTo(TX + 12, B - 3, TX + 24, B + 5); l.quadraticCurveTo(TX + 40, B + 1, TX + 60, B + 3); l.quadraticCurveTo(TX + 38, TY + 3, TX + 27, TY - 5); l.bezierCurveTo(TX + 16, TY - 18, TX + 17.5, TY - 36, TX + 15.5, TY - 62); l.closePath(); }
    trunk(); l.fillStyle = lin(l, TX - 28, 0, TX + 30, 0, [[0, '#2e1a19'], [0.5, '#4a2a22'], [0.82, '#8a5232'], [1, '#d08a4c']]); l.fill(); l.save(); l.clip(); for (var k = 0; k < 70; k++) { var u = R(-1, 1), y = R(TY - 62, TY - 6), x0 = TX + 2 + u * 13; l.strokeStyle = k % 3 ? 'rgba(28,12,12,' + R(0.25, 0.6).toFixed(2) + ')' : 'rgba(255,196,124,' + (0.12 + 0.3 * Math.max(0, u)).toFixed(2) + ')'; l.lineWidth = R(0.7, 2); l.beginPath(); l.moveTo(x0, y); l.bezierCurveTo(x0 + R(-2, 2), y + 14, TX + u * 17, y + 26, TX + u * R(24, 44), y + R(34, 60)); l.stroke(); } l.fillStyle = 'rgba(24,10,10,0.75)'; l.beginPath(); l.ellipse(TX - 1, TY - 34, 3.6, 7, 0.1, 0, 7); l.fill(); l.strokeStyle = 'rgba(255,190,120,0.35)'; l.lineWidth = 1.3; l.beginPath(); l.ellipse(TX - 1, TY - 34, 5.4, 9, 0.1, -1.2, 1.6); l.stroke(); l.restore();
    for (k = 0; k < 44; k++) { var ju = R(-1, 1), jy = TY - R(58, 92); l.strokeStyle = k % 3 ? 'rgba(30,14,13,' + R(0.3, 0.6).toFixed(2) + ')' : 'rgba(255,196,124,' + (0.1 + 0.28 * Math.max(0, ju)).toFixed(2) + ')'; l.lineWidth = R(0.8, 2.2); l.beginPath(); l.moveTo(TX + 3 + ju * 9, jy); l.quadraticCurveTo(TX + 2 + ju * 11, jy + 20, TX + 1.5 + ju * 12.5, jy + R(34, 50)); l.stroke(); }
    // l'herbe repousse par-dessus les racines
    for (k = 0; k < 230; k++) { var gx = TX + R(-84, 84), d = Math.abs(gx - TX) / 84, gy = hill(gx) + R(6, 24); Q.blade(l, gx, gy, R(8, 20) * (1 - d * 0.3), R(-6, 8), R(1.2, 2.4), Q.rgba(['#d9954f', '#8f5534', '#6d3f2e', '#f3b566'][k % 4], 0.95)); } for (k = 0; k < 16; k++) { l.fillStyle = ['#c9783f', '#ffd08a', '#8a4a34'][k % 3]; gx = TX + R(-90, 100); l.beginPath(); l.ellipse(gx, hill(gx) + R(8, 18), 3.6, 1.8, R(0, 3), 0, 7); l.fill(); } })();
  function foliage(pal, spread, count) { var c = P.off(420, 340), x = c[1]; tips.forEach(function (p) { for (var i = 0; i < count; i++) { var a = R(0, 6.3), r = Math.sqrt(rnd()) * spread, fx = p[0] - TX + 210 + Math.cos(a) * r, fy = p[1] - TY + 320 + Math.sin(a) * r * 0.75;
      var li = Math.max(0, Math.min(1, 0.5 + (fx - 210) / 230 - (fy - 160) / 420 + R(-0.35, 0.35))); x.fillStyle = Q.rgba(li > 0.72 ? pal[0] : li > 0.42 ? pal[1] : pal[2], 0.85); x.beginPath(); x.ellipse(fx, fy, R(2, 4.2), R(1.2, 2.2), R(0, 3), 0, 7); x.fill(); } }); return c[0]; }
  var leafA = foliage(['#8a4a34', '#6a3a30', '#4d2b28'], 26, 26), leafB = foliage(['#ffd08a', '#c9783f', '#7b4431'], 24, 20);
  // herbes hautes : des touffes préparées, éclairées par derrière, penchées à chaque image
  function tuft(hh, pal, seeds) { var c = P.off(150, hh + 30), x = c[1]; for (var i = 0; i < 26; i++) { var len = R(hh * 0.45, hh), t = Q.blade(x, 75 + R(-34, 34), hh + 28, len, R(-26, 26), R(1.6, 3.6), pal[Math.floor(rnd() * pal.length)]);
      if (seeds && rnd() < 0.3) { x.save(); x.translate(t[0], t[1]); x.rotate(R(-0.3, 0.3)); for (var k = 0; k < 7; k++) { x.fillStyle = k % 2 ? '#ffd994' : '#e9a55f'; x.beginPath(); x.ellipse((k % 2 ? 1 : -1) * 1.7, k * 3.4, 1.7, 3.2, (k % 2 ? 1 : -1) * 0.4, 0, 7); x.fill(); } x.restore(); } }
    x.globalCompositeOperation = 'destination-out'; x.fillStyle = lin(x, 0, hh - 14, 0, hh + 30, [[0, 'rgba(0,0,0,0)'], [1, 'rgba(0,0,0,1)']]); x.fillRect(0, hh - 14, 150, 50); return c[0]; }
  var mid = [], fr = []; for (i = 0; i < 7; i++) mid.push(tuft(110, ['#8a5233', '#a8683c', '#6d3f2e', '#d9954f'], true)); for (i = 0; i < 5; i++) fr.push(tuft(190, ['#4a2822', '#5d3429', '#3a1f1d', '#7e4a30'], true));
  var tufts = []; function put(n, set, y0, y1, s, hh, amp) { for (var i = 0; i < n; i++) { var x = (i + R(0, 1)) * (W + 120) / n - 60; tufts.push({ x: x, y: Math.max(R(y0, y1), hill(x) + 70), im: set[i % set.length], s: s * R(0.8, 1.2), h: hh, a: amp, ph: R(0, 6.3) }); } }
  put(50, mid, 716, 760, 0.85, 140, 0.2); put(32, mid, 770, 806, 1.1, 140, 0.24); put(24, fr, 836, 858, 0.8, 220, 0.24); tufts.sort(function (a, c) { return a.y - c.y; });
  land = Q.crop(land[0], 0, 420, W, H - 420);
  var birds = []; for (i = 0; i < 9; i++) birds.push([Math.abs(i - 4) * 15 + R(-4, 4), (i - 4) * 11 + R(-4, 4), R(0, 6)]);
  var specks = []; for (i = 0; i < 46; i++) specks.push({ x: R(0, W), y: R(420, 800), ph: R(0, 6.3), sp: R(0.15, 0.4), r: R(1.5, 5) });
  var sp = P.off(20, 20); P.glow(sp[1], 10, 10, 10, '255,236,180', 1);
  function gust(x, t) { return 0.25 + 0.55 * Math.sin(t * 0.55 - x * 0.0042) + 0.3 * Math.sin(t * 1.25 - x * 0.011) ; }
  // deux montgolfières au loin, éclairées par le côté du soleil
  function balloon(c) { var o = P.off(120, 170), x = o[1]; x.beginPath(); x.moveTo(60, 128); x.bezierCurveTo(40, 112, 10, 92, 10, 58); x.bezierCurveTo(10, 24, 34, 8, 60, 8); x.bezierCurveTo(86, 8, 110, 24, 110, 58); x.bezierCurveTo(110, 92, 80, 112, 60, 128); x.save(); x.clip(); var pr = []; for (var y = 6; y <= 130; y += 2) { var v = (y - 8) / 120; pr.push([y, 51 * (v < 0.42 ? Math.sqrt(Math.max(0, 1 - Math.pow((0.42 - v) / 0.42, 2))) : 0.1 + 0.9 * Math.pow(Math.cos((v - 0.42) / 0.58 * 1.5708), 0.85))]); } for (var k = 0; k < 9; k++) { x.fillStyle = c[k % 2]; var s0 = Math.sin(-1.5708 + k * 0.349), s1 = Math.sin(-1.5708 + (k + 1) * 0.349) + 0.012; x.beginPath(); pr.forEach(function (p) { x.lineTo(60 + p[1] * s0 * 1.1, p[0]); }); for (var j = pr.length - 1; j >= 0; j--) x.lineTo(60 + pr[j][1] * s1 * 1.1, pr[j][0]); x.fill(); x.strokeStyle = 'rgba(110,40,40,0.28)'; x.lineWidth = 0.8; x.beginPath(); pr.forEach(function (p) { x.lineTo(60 + p[1] * s1 * 1.1, p[0]); }); x.stroke(); } x.fillStyle = 'rgba(120,40,50,0.25)'; x.fillRect(0, 92, 120, 5); x.fillStyle = lin(x, 10, 0, 110, 0, [[0, 'rgba(110,50,60,0.5)'], [0.55, 'rgba(255,200,140,0)'], [1, 'rgba(255,240,196,0.65)']]); x.fillRect(0, 0, 120, 140); x.restore(); x.strokeStyle = 'rgba(90,50,46,0.8)'; x.lineWidth = 1; x.beginPath(); [-7, -3, 3, 7].forEach(function (d) { x.moveTo(60 + d, 126); x.lineTo(60 + d * 0.9, 146); }); x.stroke(); x.fillStyle = '#3a2430'; [57, 62.5].forEach(function (d) { x.beginPath(); x.arc(d, 142, 1.7, 0, 7); x.fill(); x.fillRect(d - 1.8, 143, 3.6, 5); }); x.fillStyle = lin(x, 52, 0, 68, 0, [[0, '#5e3426'], [1, '#c98a52']]); x.beginPath(); x.roundRect(52, 146, 16, 12, 2.5); x.fill(); x.strokeStyle = 'rgba(50,22,16,0.5)'; x.lineWidth = 0.7; for (k = 0; k < 4; k++) { x.beginPath(); x.moveTo(52, 148.5 + k * 2.6); x.lineTo(68, 148.5 + k * 2.6); x.stroke(); } x.fillStyle = '#e0b070'; x.fillRect(51.4, 145.4, 17.2, 2); return o[0]; }
  var BL = [[balloon(['#c9584f', '#f6dfc0']), 1240, 236, 0.86, 2.4, 0], [balloon(['#d98a3c', '#a8485a']), 1010, 150, 0.5, 1.7, 2], [balloon(['#7a5a86', '#f0c49a']), 470, 178, 0.36, 1.2, 4]];
  // feuilles arrachées à l'arbre par les rafales
  var LV = []; for (i = 0; i < 26; i++) LV.push([R(0, 1), R(0.045, 0.085), R(-90, 60), R(0, 6.3), R(0.7, 1.4), ['#ffd08a', '#c9783f', '#e59a4c', '#8a4a34'][i % 4]]);
  function frame(t) {
    g.drawImage(bgc[0], 0, 0, W, H);
    function drift(im, v, o) { var w2 = W + 700, x = -((t * v + o) % w2); g.drawImage(im.im, x, im.y, w2, im.h); if (x + w2 < W) g.drawImage(im.im, x + w2, im.y, w2, im.h); }
    drift(far, 1.6, 0); drift(near, 3.2, 0);
    // soleil, qui respire
    var s = 1 + 0.02 * Math.sin(t * 0.5); g.save(); g.globalCompositeOperation = 'lighter'; P.glow(g, SX, SY, 260 * s, '255,150,90', 0.3); P.glow(g, SX, SY, 84 * s, '255,226,190', 0.8); g.restore();
    g.fillStyle = '#fffaf0'; g.beginPath(); g.arc(SX, SY, 27, 0, 7); g.fill();
    g.drawImage(land.im, 0, land.y, W, land.h);
    // feuillage
    [[leafA, 0.02], [leafB, 0.032]].forEach(function (f, k) { var w = gust(TX, t) * f[1] + Math.sin(t * 2 + k) * 0.004; g.save(); g.translate(TX, TY); g.transform(1, 0, -w, 1, 0, 0); g.drawImage(f[0], -210, -320, 420, 340); g.restore(); });
    BL.forEach(function (q) { var x = ((q[1] - t * q[4]) % (W + 200) + W + 200) % (W + 200) - 80, y = q[2] + Math.sin(t * 0.22 + q[5]) * 9, z = q[3], fl = Math.max(0, Math.sin(t * 0.6 + q[5] * 3)); g.drawImage(q[0], x - 60 * z, y - 70 * z, 120 * z, 170 * z); if (fl > 0.7) { g.save(); g.globalCompositeOperation = 'lighter'; P.glow(g, x, y + 48 * z, 46 * z, '255,190,90', ((fl - 0.7) * 1.9).toFixed(3)); g.restore(); } });
    LV.forEach(function (f) { var u = (f[0] + t * f[1]) % 1, x = TX + 40 + f[2] + u * 1150, y = TY - 150 + f[2] * 0.4 + Math.sin(u * 9 + f[3]) * 42 + u * u * 230 - u * 60; g.save(); g.globalAlpha = Math.min(1, u * 14, (1 - u) * 6); g.translate(x, y); g.rotate(t * 1.6 * f[4] + f[3]); g.scale(f[4], f[4] * (0.35 + 0.65 * Math.abs(Math.cos(t * 2.1 + f[3])))); g.fillStyle = f[5]; g.beginPath(); g.moveTo(-6, 0); g.quadraticCurveTo(0, -5, 7, 0); g.quadraticCurveTo(0, 5, -6, 0); g.fill(); g.restore(); });
    // oiseaux
    var bt = (t * 16) % 2100, bx = -200 + bt, by = 300 - bt * 0.045; g.strokeStyle = 'rgba(96,52,56,0.75)'; g.lineWidth = 1.6; g.lineCap = 'round';
    birds.forEach(function (d) { var x = bx - d[0] * 1.5, y = by + d[1] + Math.sin(t * 0.7 + d[2]) * 5, f = Math.sin(t * 5 + d[2]) * 3.5; g.beginPath(); g.moveTo(x - 7, y - f); g.quadraticCurveTo(x - 3, y - 2.5, x, y); g.quadraticCurveTo(x + 3, y - 2.5, x + 7, y - f); g.stroke(); });
    // herbes
    tufts.forEach(function (u) { var w = gust(u.x, t) * u.a + Math.sin(t * 2.3 + u.ph) * 0.025; g.save(); g.translate(u.x, u.y); g.transform(u.s, 0, -w * u.s, u.s, 0, 0); g.drawImage(u.im, -75, -u.h, 150, u.h); g.restore(); });
    // la rafale se voit : une vague de lumière court sur les épis
    g.save(); g.globalCompositeOperation = 'overlay'; for (var wv = 0; wv < 3; wv++) { var wx = (t * 105 + wv * 760) % 2280 - 420; g.save(); g.translate(wx, 716 + wv * 22); g.transform(1, 0, -0.5, 0.34, 0, 0); P.glow(g, 0, 0, 250, '255,226,150', 0.5); g.restore(); } g.restore();
    // lumière rasante et poussières
    g.save(); g.globalCompositeOperation = 'lighter'; P.glow(g, SX, 610, 520, '255,150,70', 0.2);
    specks.forEach(function (p) { var x = (p.x + t * 9 * (1 + p.sp) + Math.sin(t * p.sp + p.ph) * 34) % (W + 20) - 10, y = p.y + Math.sin(t * p.sp * 1.5 + p.ph) * 22; g.globalAlpha = 0.35 + 0.35 * Math.sin(t * 0.9 + p.ph); g.drawImage(sp[0], x - p.r, y - p.r, p.r * 2, p.r * 2); }); g.restore();
  }
  return { frame: frame, fps: 60 };
}
