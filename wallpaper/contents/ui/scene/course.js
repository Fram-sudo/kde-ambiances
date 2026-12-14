// Course de rue : la ville de nuit vue d'un pont. Tours avec fenêtres allumées, brume orangée
// des lampadaires, voie rapide en courbe en dessous. Animé, léger : traînées lentes des phares
// (blanc d'un côté, rouge de l'autre), quelques fenêtres qui s'allument ou s'éteignent.
function CourseScene(cv, mk) {
  var P = Prelude(cv, mk, 91), W = P.W, H = P.H, g = P.g, R = P.R, rnd = P.rnd, lin = P.lin, rad = P.rad;
  var bgc = P.off(W, H), b = bgc[1];
  b.fillStyle = lin(b, 0, 0, 0, H, [[0, '#07080c'], [0.55, '#1b1a22'], [0.75, '#3a2a22'], [1, '#14110f']]); b.fillRect(0, 0, W, H);
  P.glow(b, 720, 640, 560, '255,150,60', 0.25);   // lueur de la ville : basse, elle ne fait plus de tache claire au-dessus de l'heure
  var wins = [];
  // zone calme derrière l'heure : moins de fenêtres, et plus faibles
  function calm(x, y) { var dx = (x - 720) / 430, dy = (y - 320) / 190, d = dx * dx + dy * dy; return d >= 1 ? 1 : 0.15 + 0.85 * d * d; }
  function towers(n, hmin, hmax, col, base, k, win) {
    var lay = P.off(W, H), x = lay[1];
    for (var i = 0; i < n; i++) { var tx = R(-30, W), tw = R(50, 120), th = R(hmin, hmax);
      x.fillStyle = col; x.fillRect(tx, base - th, tw, th + 200);
      if (rnd() < 0.3) { x.fillRect(tx + tw / 2 - 2, base - th - 40, 4, 40); x.fillStyle = 'rgba(255,60,50,0.9)'; x.fillRect(tx + tw / 2 - 2, base - th - 42, 4, 4); }
      if (win) for (var wy = base - th + 12; wy < base - 10; wy += 14) for (var wx = tx + 8; wx < tx + tw - 10; wx += 12) if (rnd() < 0.32 * calm(wx, wy)) wins.push([wx, wy, rnd() < 0.8 ? '255,200,130' : '170,210,255', R(0.4, 0.9), rnd() < 0.06]);
    }
    b.drawImage(k > 1 ? P.soft(k, function (s) { s.drawImage(lay[0], 0, 0, W, H); }) : lay[0], 0, 0, W, H);
  }
  towers(30, 160, 340, '#14151d', 520, 3, false);
  towers(22, 120, 300, '#0c0d12', 540, 1, true);
  wins.forEach(function (w) { if (!w[4]) { b.fillStyle = 'rgba(' + w[2] + ',' + w[3] + ')'; b.fillRect(w[0], w[1], 5, 7); } });
  // brume haute : elle avale le haut des tours du centre, derrière l'heure et la date
  b.drawImage(P.soft(40, function (x) {
    for (var i = 0; i < 26; i++) { var fx = 720 + R(-560, 560), fy = R(200, 440), k = Math.max(0, 1 - Math.abs(fx - 720) / 640);
      x.fillStyle = rad(x, fx, fy, 0, R(160, 280), [[0, 'rgba(38,36,44,' + (0.55 * k + 0.12).toFixed(3) + ')'], [1, 'rgba(38,36,44,0)']]);
      x.beginPath(); x.ellipse(fx, fy, R(220, 360), R(60, 110), 0, 0, 7); x.fill(); }
    x.fillStyle = rad(x, 720, 320, 40, 470, [[0, 'rgba(30,29,36,0.82)'], [0.6, 'rgba(30,29,36,0.45)'], [1, 'rgba(30,29,36,0)']]);
    x.save(); x.translate(720, 320); x.scale(1, 0.48); x.translate(-720, -320); x.fillRect(0, -400, W, 1600); x.restore();
  }), 0, 0, W, H);
  // lumière orangée de la ville qui remonte dans la brume, sous le texte
  P.glow(b, 720, 305, 470, '255,145,65', 0.2);   // la lueur de la ville, centrée sous l'heure et la date
  // sol de la ville sous les tours
  b.fillStyle = lin(b, 0, 540, 0, H, [[0, '#17130f'], [1, '#0a0908']]); b.fillRect(0, 540, W, H - 540);
  // brume orangée au niveau de la rue
  b.fillStyle = lin(b, 0, 460, 0, 600, [[0, 'rgba(255,150,70,0)'], [1, 'rgba(255,150,70,0.25)']]); b.fillRect(0, 460, W, 140);
  // voie rapide en courbe, vue d'en haut
  b.fillStyle = '#121216'; b.beginPath(); b.moveTo(-50, H); b.bezierCurveTo(300, 640, 900, 560, W + 50, 560); b.lineTo(W + 50, 610); b.bezierCurveTo(900, 620, 420, 700, 200, H); b.fill();
  b.strokeStyle = 'rgba(255,255,255,0.18)'; b.setLineDash([18, 22]); b.lineWidth = 2;
  b.beginPath(); b.moveTo(70, H); b.bezierCurveTo(360, 660, 900, 586, W + 50, 585); b.stroke(); b.setLineDash([]);
  // lampadaires le long de la voie
  for (var i = 0; i < 12; i++) { var u = i / 11, lx = -50 + u * (W + 100), ly = 560 + (1 - u) * (1 - u) * 240 - 10;
    b.fillStyle = '#0a0a0d'; b.fillRect(lx, ly - 70, 3, 70); P.glow(b, lx + 1, ly - 72, 40, '255,170,90', 0.55); }
  // garde-corps du pont au premier plan
  b.fillStyle = '#060608'; b.fillRect(0, 760, W, 50);
  for (i = 0; i < 40; i++) b.fillRect(i * 38, 700, 6, 70);
  b.fillRect(0, 696, W, 8);
  // traînées des phares : on suit la courbe de la voie
  function lane(u, side) { // u 0..1 le long de la voie ; side 0 = voie du haut, 1 = voie du bas
    var a = [[-50, H - 20], [300, 630], [900, 562], [W + 50, 562]], bb = [[120, H], [420, 680], [900, 610], [W + 50, 606]];
    var p = side ? bb : a, v = 1 - u;
    return [v * v * v * p[0][0] + 3 * v * v * u * p[1][0] + 3 * v * u * u * p[2][0] + u * u * u * p[3][0], v * v * v * p[0][1] + 3 * v * v * u * p[1][1] + 3 * v * u * u * p[2][1] + u * u * u * p[3][1]];
  }
  var cars = [];
  for (i = 0; i < 7; i++) cars.push({ u: rnd(), side: i % 2, sp: R(0.018, 0.03) });
  var flick = wins.filter(function (w) { return w[4]; });
  function frame(t) {
    g.drawImage(bgc[0], 0, 0, W, H);
    flick.forEach(function (w, i) { if (Math.sin(t * 0.13 + i * 1.7) > 0) { g.fillStyle = 'rgba(' + w[2] + ',' + w[3] + ')'; g.fillRect(w[0], w[1], 5, 7); } });
    g.save(); g.globalCompositeOperation = 'lighter'; g.lineCap = 'butt';
    cars.forEach(function (c) {
      var dir = c.side ? -1 : 1;
      c.u += c.sp / 30 * dir; if (c.u > 1.08) c.u = -0.08; if (c.u < -0.08) c.u = 1.08;
      var col = c.side ? '255,70,60' : '255,236,205', N = 22, step = 0.009;
      var pts = []; for (var k = 0; k <= N; k++) pts.push(lane(c.u - dir * k * step, c.side));
      // halo large et très doux sous la traînée
      for (k = 1; k <= N; k++) { var f = 1 - k / N; g.strokeStyle = 'rgba(' + col + ',' + (0.07 * f).toFixed(3) + ')'; g.lineWidth = 10 * f + 2; g.beginPath(); g.moveTo(pts[k - 1][0], pts[k - 1][1]); g.lineTo(pts[k][0], pts[k][1]); g.stroke(); }
      // traînée fine, effilée, qui s'éteint
      for (k = 1; k <= N; k++) { var f2 = 1 - k / N; g.strokeStyle = 'rgba(' + col + ',' + (0.55 * f2 * f2).toFixed(3) + ')'; g.lineWidth = 2.4 * f2 + 0.3; g.beginPath(); g.moveTo(pts[k - 1][0], pts[k - 1][1]); g.lineTo(pts[k][0], pts[k][1]); g.stroke(); }
      // deux feux, petits halos
      var h = pts[0], q = pts[1], a = Math.atan2(h[1] - q[1], h[0] - q[0]), nx = -Math.sin(a) * 2.6, ny = Math.cos(a) * 2.6;
      [1, -1].forEach(function (sd) { P.glow(g, h[0] + nx * sd, h[1] + ny * sd, 9, col, 0.4); g.fillStyle = 'rgba(' + col + ',0.9)'; g.beginPath(); g.arc(h[0] + nx * sd, h[1] + ny * sd, 1.1, 0, 7); g.fill(); });
    });
    g.restore();
    g.fillStyle = '#060608'; g.fillRect(0, 760, W, 50); for (var i = 0; i < 40; i++) g.fillRect(i * 38, 700, 6, 70); g.fillRect(0, 696, W, 8);
  }
  return { frame: frame, fps: 60 };
}
