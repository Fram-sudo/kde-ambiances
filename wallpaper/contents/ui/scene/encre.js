// Encre : paysage à l'encre de Chine sur papier. Montagnes en lavis superposés dans la brume,
// un pin tordu sur un rocher, une barque sur l'eau calme, un sceau rouge.
// Animé, léger : la brume dérive, la barque oscille, trois oiseaux passent de temps en temps.
function EncreScene(cv, mk) {
  var P = Prelude(cv, mk, 61), W = P.W, H = P.H, g = P.g, R = P.R, rnd = P.rnd, lin = P.lin, rad = P.rad;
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
  range(420, 200, 0.18, 8, 1, [[900, 160, 220], [1150, 140, 170], [600, 200, 120]]);
  range(500, 160, 0.32, 5, 2, [[1250, 120, 230], [980, 90, 120], [300, 180, 140]]);
  range(580, 120, 0.5, 3, 3, [[1350, 90, 200], [180, 110, 160], [1100, 70, 80]]);
  // eau calme : quelques traits horizontaux
  b.strokeStyle = 'rgba(40,40,40,0.18)'; b.lineCap = 'round';
  for (i = 0; i < 26; i++) { var wy = 640 + i * 6.5, wx = R(300, 1200); b.lineWidth = R(0.8, 2); b.beginPath(); b.moveTo(wx, wy); b.lineTo(wx + R(40, 180), wy); b.stroke(); }
  // rocher et pin (traits d'encre)
  b.fillStyle = lin(b, 0, 580, 300, H, [[0, 'rgba(25,22,22,0.75)'], [0.6, 'rgba(25,22,22,0.45)'], [1, 'rgba(25,22,22,0.2)']]); b.beginPath(); b.moveTo(0, 600); b.bezierCurveTo(80, 560, 200, 570, 260, 640); b.bezierCurveTo(300, 700, 280, 780, 320, H); b.lineTo(0, H); b.fill();
  brushOn(b, [[10, 596], [90, 572], [180, 584], [250, 630], [280, 690]], 18, 5, 0.35);
  brushOn(b, [[60, 660], [140, 650], [200, 690]], 10, 3, 0.25);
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
  [[420, 320], [330, 330], [320, 270], [90, 350], [210, 390], [380, 300], [270, 345]].forEach(function (c) {
    // nuage d'aiguilles : lavis doux en dessous, puis aiguilles effilées
    P.glow(b, c[0], c[1] - 4, 60, '30,40,32', 0.18);
    for (var k = 0; k < 46; k++) { var a = Math.PI + R(-0.4, Math.PI + 0.4), l = R(18, 46), ex = c[0] + Math.cos(a) * l * 1.4, ey = c[1] + Math.sin(a) * l * 0.5;
      b.fillStyle = 'rgba(20,30,22,' + R(0.45, 0.85).toFixed(2) + ')';
      var nx = -Math.sin(a) * 1.1, ny = Math.cos(a) * 1.1;
      b.beginPath(); b.moveTo(c[0] + nx, c[1] + ny); b.lineTo(ex, ey); b.lineTo(c[0] - nx, c[1] - ny); b.fill(); }
  });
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
  var mist = P.soft(14, function (x) { for (var i = 0; i < 16; i++) P.glow(x, R(0, W * 1.6), R(380, 620), R(160, 320), '250,246,238', 0.55); });
  var birds = [{ x: -60, y: 210, s: 1 }, { x: -110, y: 230, s: 0.8 }, { x: -150, y: 200, s: 0.7 }];
  function frame(t) {
    g.drawImage(bgc[0], 0, 0, W, H);
    var dx = (t * 6) % (W * 0.6);
    g.drawImage(mist, -dx, 0, W * 1.6, H);
    // barque et passeur, peints : coque en lavis, chapeau conique, cape d'un seul trait, perche effilée
    var bob = Math.sin(t * 0.8) * 2, tilt = Math.sin(t * 0.8 + 0.6) * 0.02;
    g.save(); g.translate(880, 690 + bob); g.rotate(tilt);
    g.drawImage(boatSprite[0], -120, -120, 240, 160);
    g.restore();
    g.strokeStyle = 'rgba(30,30,30,0.14)'; g.lineWidth = 1.2; for (var r = 0; r < 3; r++) { g.beginPath(); g.ellipse(880, 696 + bob, 90 + r * 26 + (t * 6) % 26, 5 + r * 2, 0, 0, 7); g.stroke(); }
    // oiseaux : passent toutes les 40 s environ
    var ph = (t % 40) / 40;
    birds.forEach(function (bd, i) {
      var bx = bd.x + ph * (W + 300), by = bd.y - ph * 60 + Math.sin(t * 1.5 + i) * 4, fl = Math.sin(t * 6 + i) * 5 * bd.s;
      g.fillStyle = 'rgba(20,18,18,0.75)';
      g.beginPath(); g.moveTo(bx - 13 * bd.s, by - fl); g.quadraticCurveTo(bx - 5 * bd.s, by - 5, bx, by + 1); g.quadraticCurveTo(bx - 5 * bd.s, by - 2, bx - 13 * bd.s, by - fl); g.fill();
      g.beginPath(); g.moveTo(bx + 13 * bd.s, by - fl); g.quadraticCurveTo(bx + 5 * bd.s, by - 5, bx, by + 1); g.quadraticCurveTo(bx + 5 * bd.s, by - 2, bx + 13 * bd.s, by - fl); g.fill();
    });
  }
  return { frame: frame, fps: 60 };
}
