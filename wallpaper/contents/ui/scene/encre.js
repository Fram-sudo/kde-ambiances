// Encre : paysage à l'encre de Chine sur papier. Montagnes en lavis superposés dans la brume,
// un pin tordu sur un rocher, une barque sur l'eau calme, un sceau rouge.
// Animé, léger : la brume dérive, la barque oscille, trois oiseaux passent de temps en temps.
function EncreScene(cv, mk) {
  var P = Prelude(cv, mk, 61), Q = Paint(P), W = P.W, H = P.H, g = P.g, R = P.R, rnd = P.rnd, lin = P.lin, rad = P.rad;
  var bgc = P.off(W, H), b = bgc[1];
  b.fillStyle = lin(b, 0, 0, 0, H, [[0, '#f6f1e6'], [1, '#ece3d1']]); b.fillRect(0, 0, W, H);
  for (var i = 0; i < 2600; i++) { b.strokeStyle = rnd() < 0.5 ? 'rgba(120,100,70,0.05)' : 'rgba(255,255,255,0.4)'; b.lineWidth = R(0.4, 1); var x0 = R(0, W), y0 = R(0, H); b.beginPath(); b.moveTo(x0, y0); b.lineTo(x0 + R(-10, 10), y0 + R(-10, 10)); b.stroke(); }
  // montagnes en lavis : chaque chaîne plus sombre et plus nette que la précédente
  function range(base, amp, ink, k, sd, peaks) {
    b.drawImage(P.soft(k, function (x) {
      var grd = x.createLinearGradient(0, base - amp, 0, base + 80);
      grd.addColorStop(0, 'rgba(30,28,30,' + ink + ')'); grd.addColorStop(0.6, 'rgba(30,28,30,' + (ink * 0.45) + ')'); grd.addColorStop(1, 'rgba(30,28,30,0)');
      x.fillStyle = grd; x.beginPath(); x.moveTo(0, base + 80);
      for (var px = 0; px <= W; px += 20) { var y = base; peaks.forEach(function (pk) { var d = (px - pk[0]) / pk[1]; y -= pk[2] * Math.exp(-d * d); }); x.lineTo(px, y + Math.sin(px * 0.05 + sd) * 4); }
      x.lineTo(W, base + 80); x.fill();
    }), 0, 0, W, H);
  }
  // soleil pâle, peint d'un seul lavis
  b.drawImage(P.soft(1.5, function (x) { x.fillStyle = rad(x, 1046, 190, 10, 58, [[0, 'rgba(196,62,44,0.62)'], [0.85, 'rgba(196,62,44,0.74)'], [1, 'rgba(196,62,44,0.5)']]); x.beginPath(); x.arc(1046, 190, 56, 0, 7); x.fill(); }), 0, 0, W, H);
  // pitons : une silhouette rongée, l'encre s'accumule en haut et se dilue dans la brume, puis les rides de la roche
  function peak(x, cx, base, w, h, ink, det) { var n = Q.noise(), L = [], Rr = [], y, sk = R(-0.18, 0.18), k;
    for (y = 0; y <= h; y += 4) { var u = y / h, hw = w * 0.5 * Math.pow(u, 0.52) * (0.72 + 0.28 * u); L.push([cx + sk * (h - y) - hw - n(y * 0.03) * w * 0.09, base - h + y]); Rr.push([cx + sk * (h - y) + hw + n(y * 0.03 + 70) * w * 0.09, base - h + y]); }
    x.save(); x.beginPath(); L.forEach(function (p, i) { if (i) x.lineTo(p[0], p[1]); else x.moveTo(p[0], p[1]); }); for (k = Rr.length - 1; k >= 0; k--) x.lineTo(Rr[k][0], Rr[k][1]); x.closePath();
    x.fillStyle = lin(x, 0, base - h, 0, base, [[0, 'rgba(34,34,38,' + ink + ')'], [0.35, 'rgba(48,48,52,' + ink * 0.62 + ')'], [0.8, 'rgba(70,70,74,' + ink * 0.16 + ')'], [1, 'rgba(70,70,74,0)']]); x.fill(); x.clip();
    x.fillStyle = lin(x, cx - w / 2, 0, cx + w / 2, 0, [[0, 'rgba(250,245,234,' + 0.5 * ink + ')'], [0.5, 'rgba(250,245,234,0)'], [1, 'rgba(20,20,24,' + 0.35 * ink + ')']]); x.globalAlpha = 0.7; x.fillRect(cx - w, base - h, w * 2, h * 0.7); x.globalAlpha = 1;
    for (k = 0; k < det; k++) { var v = Math.pow(rnd(), 1.3) * 0.75, yy = base - h + v * h, hw2 = w * 0.5 * Math.pow(v + 0.02, 0.52), px = cx + sk * (h - v * h) + R(-1, 1) * hw2, len = R(12, 52) * (0.5 + v), dir = (px - cx) / w * 0.9; x.strokeStyle = 'rgba(22,22,26,' + (ink * R(0.14, 0.5) * (1 - v)).toFixed(3) + ')'; x.lineWidth = R(0.7, 3.4); x.beginPath(); x.moveTo(px, yy); x.quadraticCurveTo(px + dir * len * 0.4 + R(-4, 4), yy + len * 0.5, px + dir * len + R(-5, 5), yy + len); x.stroke(); } x.restore();
    // petits arbres accrochés à la crête
    if (det > 60) for (k = 0; k < 26; k++) { var e = (rnd() < 0.5 ? L : Rr)[Math.floor(R(0, L.length * 0.4))]; x.fillStyle = 'rgba(20,24,20,' + (ink * R(0.5, 0.95)).toFixed(2) + ')'; x.strokeStyle = x.fillStyle; x.lineCap = 'round'; for (var q = 0; q < 13; q++) { var bx = e[0] + R(-6, 6), ba = -1.57 + R(-1, 1) + (e[0] < cx ? -0.3 : 0.3), bl = R(3, 9); x.lineWidth = R(0.8, 2.4); x.beginPath(); x.moveTo(bx, e[1] + 3); x.quadraticCurveTo(bx + Math.cos(ba) * bl * 0.4, e[1] + 2 + Math.sin(ba) * bl * 0.8, bx + Math.cos(ba) * bl, e[1] + 2 + Math.sin(ba) * bl); x.stroke(); } }  return function (yy) { return cx + sk * (base - yy); }; }
  function veil(y, a) { b.drawImage(P.soft(16, function (x) { for (var i = 0; i < 22; i++) { x.fillStyle = 'rgba(243,237,224,' + a + ')'; x.beginPath(); x.ellipse(R(0, W), y + R(-22, 22), R(120, 320), R(12, 34), 0, 0, 7); x.fill(); } }), 0, 0, W, H); }
  b.drawImage(P.soft(5, function (x) { [[520, 170, 210], [640, 120, 150], [830, 200, 190], [960, 130, 260], [1120, 150, 200], [1290, 190, 280], [420, 150, 140]].forEach(function (p) { peak(x, p[0], 520, p[1], p[2], 0.26, 20); }); }), 0, 0, W, H); veil(500, 0.55);
  b.drawImage(P.soft(1.6, function (x) { [[1010, 170, 230], [1130, 120, 330], [1410, 220, 390], [330, 170, 200]].forEach(function (p) { peak(x, p[0], 580, p[1], p[2], 0.5, 110); }); }), 0, 0, W, H); veil(565, 0.6);
  var pkA = peak(b, 1256, 640, 216, 420, 0.86, 460), pkB = peak(b, 1380, 650, 150, 250, 0.8, 240), DXA = pkA(490) - 1236, PVX = Math.min(1396, pkB(404)); peak(b, 1150, 640, 100, 150, 0.62, 120);
  // cascade
  b.save(); b.translate(DXA, 0);
  // elle sort d'une faille, rebondit sur deux ressauts et s'élargit en tombant dans la brume
  for (i = 0; i < 14; i++) { b.strokeStyle = 'rgba(16,14,18,' + R(0.3, 0.7).toFixed(2) + ')'; b.lineWidth = R(1.2, 3.6); b.lineCap = 'round'; var cx0 = 1212 + i * 1.9; b.beginPath(); b.moveTo(cx0, 386 + R(-5, 3)); b.quadraticCurveTo(cx0 + R(-2, 3), 380, cx0 + R(-3, 5), 376 + R(-6, 6)); b.stroke(); }
  b.drawImage(P.soft(0.8, function (x) { x.lineCap = 'round'; function fall(x0, x1, y0, y1, w0, w1, n) { for (var i = 0; i < n; i++) { var u = i / (n - 1) - 0.5, e = Math.abs(u) * 2; x.strokeStyle = i % 4 === 3 ? 'rgba(120,120,128,' + R(0.25, 0.5).toFixed(2) + ')' : 'rgba(251,247,238,' + (0.96 - e * 0.35).toFixed(2) + ')'; x.lineWidth = R(0.8, 2.6); x.beginPath(); x.moveTo(x0 + u * w0, y0 + R(0, 5)); x.bezierCurveTo(x0 + u * w0 * 1.1, y0 + (y1 - y0) * 0.35, x1 + u * w1, y0 + (y1 - y0) * 0.6, x1 + u * w1 + R(-2, 2), y1 - R(0, 10) * e); x.stroke(); } } fall(1225, 1222, 386, 452, 11, 17, 16); fall(1220, 1226, 456, 524, 15, 24, 20); fall(1227, 1224, 528, 604, 22, 36, 26); }), 0, 0, W, H);
  [[1220, 454, 15], [1227, 526, 20]].forEach(function (s) { for (var k = 0; k < 9; k++) { b.strokeStyle = 'rgba(20,18,22,' + R(0.4, 0.8).toFixed(2) + ')'; b.lineWidth = R(1.4, 3.4); b.lineCap = 'round'; var sd = k % 2 ? 1 : -1, sx = s[0] + sd * R(s[2] * 0.45, s[2]); b.beginPath(); b.moveTo(sx, s[1] + R(-4, 3)); b.quadraticCurveTo(sx + sd * 5, s[1] - 1, sx + sd * R(6, 14), s[1] + R(2, 9)); b.stroke(); } P.glow(b, s[0], s[1] + 2, 17, '250,246,236', 0.75); });
  b.restore(); veil(632, 0.5);
  // pavillon sur l'éperon
  (function (X, Y) { b.fillStyle = 'rgba(20,18,20,0.88)'; [-17, -6, 6, 17].forEach(function (d) { b.fillRect(X + d - 1.2, Y - 24, 2.4, 24); }); b.fillRect(X - 24, Y - 1, 48, 3.5); b.beginPath(); b.moveTo(X - 36, Y - 22); b.quadraticCurveTo(X - 15, Y - 28, X - 8, Y - 42); b.lineTo(X + 8, Y - 42); b.quadraticCurveTo(X + 15, Y - 28, X + 36, Y - 22); b.quadraticCurveTo(X, Y - 27, X - 36, Y - 22); b.fill(); b.beginPath(); b.moveTo(X - 19, Y - 42); b.quadraticCurveTo(X - 5, Y - 46, X, Y - 58); b.quadraticCurveTo(X + 5, Y - 46, X + 19, Y - 42); b.fill(); b.fillStyle = 'rgba(190,60,44,0.8)'; b.fillRect(X - 3, Y - 17, 6, 17); })(PVX, 403); for (i = 0; i < 26; i++) { b.strokeStyle = 'rgba(22,20,24,' + R(0.45, 0.85).toFixed(2) + ')'; b.lineWidth = R(2, 6); b.lineCap = 'round'; var qx = PVX - 24 + i * 1.9; b.beginPath(); b.moveTo(qx, 407); b.quadraticCurveTo(qx + R(-3, 3), 420, qx + (PVX - qx) * 0.2 + R(-4, 4), 407 + R(16, 44)); b.stroke(); } b.fillStyle = 'rgba(20,18,20,0.88)'; [-24, 24].forEach(function (d) { b.fillRect(PVX + d - 0.8, 393, 1.6, 9); }); b.fillRect(PVX - 24, 393, 48, 1.2);
  // eau calme : quelques traits horizontaux
  b.strokeStyle = 'rgba(40,40,40,0.18)'; b.lineCap = 'round';
  for (i = 0; i < 60; i++) { var wy = 648 + Math.pow(rnd(), 1.2) * 158, wx = R(320, 1420); b.lineWidth = R(0.5, 1.8); b.beginPath(); b.moveTo(wx, wy); b.lineTo(wx + R(40, 180), wy); b.stroke(); }
  // rocher et pin (traits d'encre)
  // le rocher : contour cassé, papier laissé clair sur les faces éclairées, rides à la pointe sèche, mousse
  (function (x) { var T = [[-10, 604], [28, 586], [64, 590], [96, 566], [150, 572], [186, 588], [214, 586], [246, 618], [252, 654], [286, 678], [292, 726], [326, 758], [352, 820]]; function path() { x.beginPath(); T.forEach(function (p, i) { if (i) x.lineTo(p[0], p[1]); else x.moveTo(p[0], p[1]); }); x.lineTo(-10, 820); x.closePath(); } path(); x.fillStyle = '#ddd4c2'; x.fill(); x.save(); path(); x.clip(); x.fillStyle = lin(x, 0, 570, 330, 760, [[0, 'rgba(40,38,40,0.12)'], [0.5, 'rgba(40,38,40,0.4)'], [1, 'rgba(24,22,24,0.78)']]); x.fillRect(-10, 550, 380, 280); x.fillStyle = lin(x, 0, 690, 0, 812, [[0, 'rgba(24,22,24,0)'], [1, 'rgba(24,22,24,0.55)']]); x.fillRect(-10, 690, 380, 130);
    var FA = [[[96, 566], [120, 640], [92, 720], [118, 820]], [[186, 588], [196, 660], [170, 730], [190, 820]], [[28, 586], [44, 670], [20, 760]], [[246, 618], [232, 690], [252, 760], [240, 820]]]; FA.forEach(function (f, k) { for (var j = 0; j < 80; j++) { var u = rnd() * (f.length - 1), q = Math.floor(u), v = u - q, px = f[q][0] + (f[q + 1][0] - f[q][0]) * v, py = f[q][1] + (f[q + 1][1] - f[q][1]) * v, L = R(8, 46); x.strokeStyle = 'rgba(18,16,18,' + R(0.05, 0.3).toFixed(2) + ')'; x.lineWidth = R(0.8, 9); x.lineCap = 'round'; x.beginPath(); x.moveTo(px, py); x.quadraticCurveTo(px + L * 0.35, py + L * 0.3, px + L * R(0.2, 0.7), py + L * R(0.8, 1.7)); x.stroke(); } }); x.restore();
    for (var i = 0; i < T.length - 1; i++) { x.strokeStyle = 'rgba(16,14,16,0.85)'; x.lineCap = 'round'; x.lineWidth = 2 + (i * 7 % 5); x.beginPath(); x.moveTo(T[i][0], T[i][1]); x.quadraticCurveTo((T[i][0] + T[i + 1][0]) / 2 + 3, (T[i][1] + T[i + 1][1]) / 2 - 3, T[i + 1][0], T[i + 1][1]); x.stroke(); }
    for (i = 0; i < 150; i++) { var z = Math.floor(rnd() * 8), v = rnd(); x.fillStyle = 'rgba(16,20,16,' + R(0.35, 0.85).toFixed(2) + ')'; x.beginPath(); x.ellipse(T[z][0] + (T[z + 1][0] - T[z][0]) * v + R(-4, 4), T[z][1] + (T[z + 1][1] - T[z][1]) * v + R(-3, 12), R(1.4, 4), R(1, 2.4), 0, 0, 7); x.fill(); } })(b);
  // pinceau : une trentaine de poils qui suivent le trait, plus ou moins chargés d'encre ;
  // vers la fin du trait le pinceau sèche (poils qui se séparent, trous)
  function brushOn(x, pts, w0, w1, ink) {
    var sm = [];
    // courbe lissée (Catmull-Rom) : pas d'angles, un vrai geste de pinceau
    for (var i = 0; i < pts.length - 1; i++) {
      var p0 = pts[Math.max(0, i - 1)], p1 = pts[i], p2 = pts[i + 1], p3 = pts[Math.min(pts.length - 1, i + 2)];
      for (var k = 0; k < 10; k++) { var u = k / 10, u2 = u * u, u3 = u2 * u;
        sm.push([0.5 * (2 * p1[0] + (-p0[0] + p2[0]) * u + (2 * p0[0] - 5 * p1[0] + 4 * p2[0] - p3[0]) * u2 + (-p0[0] + 3 * p1[0] - 3 * p2[0] + p3[0]) * u3),
                 0.5 * (2 * p1[1] + (-p0[1] + p2[1]) * u + (2 * p0[1] - 5 * p1[1] + 4 * p2[1] - p3[1]) * u2 + (-p0[1] + 3 * p1[1] - 3 * p2[1] + p3[1]) * u3)]); }
    }
    sm.push(pts[pts.length - 1]);
    var hairs = 34;
    for (var hI = 0; hI < hairs; hI++) {
      var off0 = (hI / (hairs - 1) - 0.5), load = R(0.55, 1), dry = R(0.55, 0.95);
      x.strokeStyle = 'rgba(18,16,16,' + (ink * load).toFixed(2) + ')'; x.lineWidth = R(0.8, 2.2); x.lineCap = 'round';
      x.beginPath(); var pen = false;
      for (var j = 0; j < sm.length; j++) {
        var f = j / (sm.length - 1), w = w0 + (w1 - w0) * f;
        var a = j < sm.length - 1 ? Math.atan2(sm[j + 1][1] - sm[j][1], sm[j + 1][0] - sm[j][0]) : 0;
        var px = sm[j][0] - Math.sin(a) * off0 * w, py = sm[j][1] + Math.cos(a) * off0 * w;
        var gap = f > dry && rnd() < (f - dry) * 3;
        if (gap) { pen = false; continue; }
        if (!pen) { x.moveTo(px, py); pen = true; } else x.lineTo(px, py);
      }
      x.stroke();
    }
  }
  function brush(pts, w0, w1, col) { brushOn(b, pts, w0, w1, 0.5); }
  brushOn(b, [[150, 590], [170, 520], [150, 460], [190, 400], [250, 360], [330, 330], [420, 320]], 30, 7, 0.55); brushOn(b, [[150, 590], [170, 520], [150, 460], [190, 400], [250, 360], [330, 330], [420, 320]], 20, 5, 0.4);
  brushOn(b, [[190, 400], [140, 360], [90, 350]], 14, 3, 0.55);
  brushOn(b, [[250, 360], [270, 300], [320, 270]], 12, 3, 0.55);
  // touffes d'aiguilles : petits éventails de traits
  [[420, 318, 62], [352, 326, 54], [322, 266, 58], [266, 286, 40], [88, 346, 60], [140, 354, 40], [212, 384, 44], [270, 346, 50], [196, 330, 46], [232, 236, 34]].forEach(function (c) { var w = c[2];
    P.glow(b, c[0], c[1] - 6, w * 1.35, '26,38,30', 0.42); for (var q = 0; q < 9; q++) { b.fillStyle = 'rgba(26,36,28,' + R(0.1, 0.24).toFixed(2) + ')'; b.beginPath(); b.ellipse(c[0] + R(-0.7, 0.7) * w, c[1] - 6 + R(-8, 5), R(0.25, 0.5) * w, R(5, 11), 0, 0, 7); b.fill(); }
    for (var k = 0; k < w * 5; k++) { var u = R(-1, 1), px = c[0] + u * w, py = c[1] + 3 - (1 - u * u) * R(2, 20), a = -Math.PI / 2 + u * 0.95 + R(-0.5, 0.5), l = R(8, 19); b.strokeStyle = 'rgba(16,24,18,' + R(0.35, 0.9).toFixed(2) + ')'; b.lineWidth = R(0.7, 1.7); b.beginPath(); b.moveTo(px, py); b.lineTo(px + Math.cos(a) * l, py + Math.sin(a) * l); b.stroke(); } });
  brushOn(b, [[190, 400], [186, 360], [204, 336]], 10, 3, 0.55); brushOn(b, [[270, 300], [250, 262], [232, 244]], 7, 2, 0.5);
  // le pied du pin : les racines agrippent la roche, un peu de mousse et d'herbe dessus
  b.fillStyle = 'rgba(20,18,18,0.86)'; [[[142, 566], [128, 580], [104, 584], [84, 594]], [[150, 570], [140, 590], [132, 606], [118, 622]], [[158, 570], [164, 588], [160, 606], [168, 624]], [[166, 566], [182, 580], [204, 584], [222, 600]]].forEach(function (p) { var w = 8; b.beginPath(); b.moveTo(p[0][0] - w, p[0][1] - 6); b.bezierCurveTo(p[1][0] - w * 0.7, p[1][1], p[2][0] - 2, p[2][1], p[3][0], p[3][1]); b.bezierCurveTo(p[2][0] + 4, p[2][1] + 3, p[1][0] + w * 0.8, p[1][1] + 2, p[0][0] + w, p[0][1] - 6); b.fill(); }); brushOn(b, [[150, 594], [170, 520], [150, 460], [190, 400]], 27, 17, 0.45); b.fillStyle = 'rgba(20,18,18,0.7)'; b.beginPath(); b.moveTo(140, 566); b.quadraticCurveTo(136, 582, 120, 592); b.quadraticCurveTo(154, 584, 192, 593); b.quadraticCurveTo(174, 582, 171, 566); b.quadraticCurveTo(156, 574, 140, 566); b.fill(); for (i = 0; i < 60; i++) { var mx0 = R(92, 224); Q.blade(b, mx0, 594 + Math.abs(mx0 - 156) * 0.04, R(5, 15), R(-5, 6), R(1, 2.2), 'rgba(18,24,18,' + R(0.4, 0.85).toFixed(2) + ')'); }
  // roseaux au bord, en bas à gauche et à droite
  [[300, 40], [1240, 46]].forEach(function (c, z) { for (var k = 0; k < c[1]; k++) { var bx = c[0] + R(-60, z ? 260 : 70), l = R(40, 130), be = R(-34, 40); Q.blade(b, bx, H + 6, l, be, R(1.5, 3.6), 'rgba(20,20,18,' + R(0.3, 0.8).toFixed(2) + ')'); if (rnd() < 0.25) { b.fillStyle = 'rgba(30,24,20,0.7)'; b.beginPath(); b.ellipse(bx + be, H + 6 - l, 2.2, 9, be * 0.012, 0, 7); b.fill(); } } });
  // sceau rouge
  b.fillStyle = '#b3261e'; b.fillRect(1320, 690, 58, 58);
  b.strokeStyle = '#f6efe3'; b.lineWidth = 4; b.lineCap = 'square';
  [[1332, 704, 1366, 704], [1349, 700, 1349, 738], [1334, 720, 1364, 720], [1336, 736, 1362, 736], [1336, 704, 1336, 736]].forEach(function (l) { b.beginPath(); b.moveTo(l[0], l[1]); b.lineTo(l[2], l[3]); b.stroke(); });

  var boatSprite = P.off(240, 160), bs = boatSprite[1];
  bs.translate(120, 120);
  bs.fillStyle = 'rgba(20,18,18,0.82)'; bs.beginPath(); bs.moveTo(-78, -4); bs.quadraticCurveTo(-10, 16, 76, -6); bs.quadraticCurveTo(70, -2, 64, -10); bs.quadraticCurveTo(0, 0, -66, -9); bs.closePath(); bs.fill();
  brushOn(bs, [[-70, -6], [0, 6], [70, -6]], 5, 2, 0.5);
  // passeur : cape (un trait épais qui s'effile), tête, chapeau conique en lavis
  brushOn(bs, [[14, -46], [12, -30], [16, -12]], 16, 9, 0.75);
  bs.fillStyle = 'rgba(20,18,18,0.85)'; bs.beginPath(); bs.arc(13, -50, 5, 0, 7); bs.fill();
  bs.fillStyle = 'rgba(20,18,18,0.7)'; bs.beginPath(); bs.moveTo(-8, -50); bs.quadraticCurveTo(12, -70, 36, -50); bs.quadraticCurveTo(13, -55, -8, -50); bs.fill();
  brushOn(bs, [[22, -34], [44, -6], [66, 28]], 3, 1, 0.8);
  // brume : une bande qui se répète sans couture
  var mist = P.off(W, 260); for (i = 0; i < 34; i++) { var mx = R(0, W), mr = R(120, 260); mist[1].save(); mist[1].scale(1, 0.36); [-W, 0, W].forEach(function (o) { P.glow(mist[1], mx + o, R(110, 160) / 0.36, mr, '247,242,231', 0.42); }); mist[1].restore(); }
  // la même bande deux fois de suite dans un seul calque : aucun raccord visible
  var mw = Math.round(W * P.dpr), mist2 = mk.canvas(mw * 2, mist[0].height), m2 = mist2.getContext('2d'); m2.drawImage(mist[0], 0, 0); m2.drawImage(mist[0], mw, 0);
  var birds = [{ x: -60, y: 210, s: 1 }, { x: -110, y: 230, s: 0.8 }, { x: -150, y: 200, s: 0.7 }];
  // deux carpes : l'une rouge, l'autre à l'encre, qui se suivent sous la surface
  function koi(t, k) { var SP = k ? 15 : 19, X0 = 400, LN = 840, d = ((t * SP + 330 + k * 420) % LN), a = k ? -d : d, ko = k ? 4.2 : 4.8, fd = Math.min(1, d / 90, (LN - d) / 90), sg = k ? -1 : 1; if (fd <= 0) return;
    function at(q) { var x = (k ? X0 + LN : X0) + q; return [x, 752 - 34 * k + Math.sin(x * 0.011 + k * 2) * 17 + Math.sin(x * 0.027) * 5]; } g.save(); g.globalAlpha = fd;
    var pts = []; for (var i = 0; i <= 22; i++) { var p = at(a - i * ko * sg), n = at(a - i * ko * sg + sg), an = Math.atan2(n[1] - p[1], n[0] - p[0]), w = Math.sin(t * 3.4 - i * 0.36 + k) * i * 0.5; pts.push([p[0] - Math.sin(an) * w, p[1] + Math.cos(an) * w * 0.6, an]); }
    var c = k ? '26,24,28' : '186,48,34'; [[4, 1], [4, -1], [12, 1], [12, -1]].forEach(function (f) { var p = pts[f[0]], L = f[0] < 8 ? 22 : 13, q = p[2] + f[1] * (2.1 + 0.25 * Math.sin(t * 2.2 + f[0])); g.fillStyle = 'rgba(' + c + ',0.3)'; g.beginPath(); g.moveTo(p[0], p[1]); g.quadraticCurveTo(p[0] + Math.cos(q) * L * 1.1, p[1] + Math.sin(q) * L * 0.75, p[0] + Math.cos(q + f[1] * 0.45) * L * 1.35, p[1] + Math.sin(q + f[1] * 0.45) * L * 0.8); g.quadraticCurveTo(p[0] - Math.cos(p[2]) * 8, p[1] - Math.sin(p[2]) * 6, p[0], p[1]); g.fill(); });
    function hull(m, f) { g.fillStyle = f; g.beginPath(); for (var s = 1; s >= -1; s -= 2) for (var j = 0; j <= 19; j++) { var i = s > 0 ? j : 19 - j, p = pts[i], u = i / 19, w = m * (k ? 9.4 : 10.5) * Math.pow(Math.sin(Math.pow(u * 0.965, 0.62) * Math.PI), 0.8) + (u ? 0.6 : 0); g.lineTo(p[0] - Math.sin(p[2]) * w * s, p[1] + Math.cos(p[2]) * w * s * 0.72); } g.fill(); } hull(1.25, 'rgba(' + c + ',0.16)'); hull(1, 'rgba(' + c + ',0.72)'); hull(0.42, k ? 'rgba(120,116,120,0.35)' : 'rgba(255,236,214,0.4)');
    var T = pts[19], E = pts[22]; [-1, 1].forEach(function (s) { g.fillStyle = 'rgba(' + c + ',0.42)'; g.beginPath(); g.moveTo(T[0], T[1]); g.quadraticCurveTo(E[0] - Math.sin(T[2]) * 4 * s, E[1] + 3 * s, E[0] - Math.cos(T[2]) * 24 - Math.sin(T[2]) * 20 * s, E[1] - Math.sin(T[2]) * 18 + Math.cos(T[2]) * 17 * s); g.quadraticCurveTo(E[0] - Math.cos(T[2]) * 4, E[1], T[0], T[1]); g.fill(); }); g.restore(); }
  function frame(t) {
    g.drawImage(bgc[0], 0, 0, W, H);
    [[372, 7, 0.75], [500, -11, 0.85]].forEach(function (m) { var dx = ((t * m[1]) % W + W) % W; g.globalAlpha = m[2]; g.drawImage(mist2, dx * P.dpr, 0, W * P.dpr, mist2.height, 0, m[0], W, 260); }); g.globalAlpha = 1;
    // la cascade : filets clairs qui descendent
    g.strokeStyle = 'rgba(255,252,244,0.8)'; g.lineCap = 'round'; for (var c = 0; c < 9; c++) { var cu = (t * 0.5 + c * 0.37) % 1, cy = 384 + cu * 190; g.globalAlpha = Math.sin(cu * Math.PI) * 0.9; g.lineWidth = 1.4; g.beginPath(); var cw = 0.55 + cu * 1.6; g.moveTo(1224 + DXA + (c - 4) * 1.6 * cw, cy); g.lineTo(1224 + DXA + (c - 4) * 1.75 * cw, cy + 18); g.stroke(); } g.globalAlpha = 1;
    koi(t, 1); koi(t, 0); g.strokeStyle = 'rgba(30,30,30,1)'; g.lineWidth = 1; for (var rr = 0; rr < 4; rr++) { var ru = (t * 0.16 + rr / 4) % 1, rq = Math.floor(t * 0.16 + rr / 4) * 7 + rr * 3; g.globalAlpha = (1 - ru) * 0.24; g.beginPath(); g.ellipse(430 + (rq * 137) % 700, 676 + (rq * 53) % 110, 6 + ru * 46, 1.4 + ru * 9, 0, 0, 7); g.stroke(); } g.globalAlpha = 1;
    // barque et passeur, peints : coque en lavis, chapeau conique, cape d'un seul trait, perche effilée
    var bob = Math.sin(t * 0.8) * 2, tilt = Math.sin(t * 0.8 + 0.6) * 0.02;
    g.save(); g.translate(880, 690 + bob); g.rotate(tilt);
    g.drawImage(boatSprite[0], -120, -120, 240, 160);
    g.restore();
    g.strokeStyle = 'rgba(30,30,30,0.14)'; g.lineWidth = 1.2; for (var r = 0; r < 3; r++) { g.beginPath(); g.globalAlpha = 1 - (r + (t * 0.23) % 1) / 3; g.ellipse(880, 696 + bob, 90 + (r + (t * 0.23) % 1) * 30, 5 + (r + (t * 0.23) % 1) * 2.4, 0, 0, 7); g.stroke(); } g.globalAlpha = 1;
    // trois grues traversent le ciel toutes les 60 s environ
    var ph = (t + 14) % 60;
    birds.forEach(function (bd, i) { var x = -120 - i * 70 + ph * 38, y = bd.y - ph * 1.6 + Math.sin(t * 0.8 + i) * 5, f = Math.sin(t * 2.3 + i * 0.8), k = bd.s; if (x > W + 100) return; g.save(); g.translate(x, y); g.scale(k, k); g.strokeStyle = 'rgba(24,22,24,0.85)'; g.fillStyle = 'rgba(24,22,24,0.8)'; g.lineWidth = 2; g.beginPath(); g.moveTo(12, 0); g.quadraticCurveTo(26, -3, 38, -7); g.stroke(); g.lineWidth = 1; g.beginPath(); g.moveTo(-10, 1); g.lineTo(-38, 5); g.stroke(); g.beginPath(); g.ellipse(0, 0, 14, 4, -0.08, 0, 7); g.fill(); g.fillStyle = '#b8352a'; g.beginPath(); g.arc(38, -8, 1.8, 0, 7); g.fill();
      [1, 0.8].forEach(function (s, z) { var a = f * 26 * s; g.fillStyle = z ? 'rgba(24,22,24,0.42)' : 'rgba(24,22,24,0.78)'; g.beginPath(); g.moveTo(8, -2); g.quadraticCurveTo(4, -a * 0.8 - 6, -8 - z * 6, -a * 1.25 - 4); g.quadraticCurveTo(-8, -a * 0.6, -9, 0); g.fill(); }); g.restore(); });
  }
  return { frame: frame, fps: 60 };
}
