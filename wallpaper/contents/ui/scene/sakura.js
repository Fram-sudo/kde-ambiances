// Sakura : matin de printemps. Branche de cerisier en fleurs au premier plan (en haut à gauche),
// pont rouge et pagode floutés dans une brume rose au loin, quelques fleurs floues devant.
// Animé, léger : la branche se balance, une douzaine de pétales tombent, la lumière respire.
function SakuraScene(cv, mk) {
  var P = Prelude(cv, mk, 31), W = P.W, H = P.H, g = P.g, R = P.R, rnd = P.rnd, lin = P.lin, rad = P.rad;

  // ---------------------------------------------------------------- fond : ciel, brume, lointain flou
  var bgc = P.off(W, H), b = bgc[1];
  b.fillStyle = lin(b, 0, 0, 0, H, [[0, '#fdf1f3'], [0.55, '#f9e1e7'], [1, '#f3d2dc']]); b.fillRect(0, 0, W, H);
  P.glow(b, 980, 200, 520, '255,236,214', 0.7);
  b.drawImage(P.soft(5, function (x) {
    // collines et pagode, très lointaines, mauves
    x.fillStyle = 'rgba(214,170,196,0.55)'; x.beginPath(); x.moveTo(0, 560);
    for (var px = 0; px <= W; px += 60) x.lineTo(px, 520 - Math.sin(px * 0.004) * 60 - Math.sin(px * 0.011) * 20); x.lineTo(W, H); x.lineTo(0, H); x.fill();
    x.fillStyle = 'rgba(196,142,176,0.55)';
    var px0 = 1130, base = 520;
    for (var lv = 0; lv < 5; lv++) { var w = 120 - lv * 18, y = base - lv * 46;
      x.beginPath(); x.moveTo(px0 - w / 2 - 18, y); x.quadraticCurveTo(px0, y - 30, px0 + w / 2 + 18, y); x.lineTo(px0 + w / 2 - 6, y + 10); x.lineTo(px0 - w / 2 + 6, y + 10); x.fill();
      x.fillRect(px0 - w / 2 + 14, y + 10, w - 28, 36); }
    x.fillRect(px0 - 2, base - 280, 4, 60);
    // pont rouge en arc et son reflet
    x.strokeStyle = 'rgba(200,70,70,0.7)'; x.lineWidth = 12; x.beginPath(); x.moveTo(380, 640); x.quadraticCurveTo(600, 520, 820, 640); x.stroke();
    x.lineWidth = 5; x.beginPath(); x.moveTo(380, 612); x.quadraticCurveTo(600, 494, 820, 612); x.stroke();
    for (var i = 0; i <= 10; i++) { var t = i / 10, bx = 380 + t * 440, by = (1 - t) * (1 - t) * 612 + 2 * t * (1 - t) * 494 + t * t * 612; x.lineWidth = 4; x.beginPath(); x.moveTo(bx, by); x.lineTo(bx, by + 24); x.stroke(); }
    x.fillStyle = 'rgba(232,196,214,0.9)'; x.fillRect(0, 650, W, H - 650);
    x.strokeStyle = 'rgba(200,70,70,0.25)'; x.lineWidth = 12; x.beginPath(); x.moveTo(380, 660); x.quadraticCurveTo(600, 760, 820, 660); x.stroke();
  }), 0, 0, W, H);
  // bande de brume
  b.fillStyle = lin(b, 0, 560, 0, 700, [[0, 'rgba(255,245,248,0)'], [0.5, 'rgba(255,245,248,0.7)'], [1, 'rgba(255,245,248,0)']]); b.fillRect(0, 560, W, 140);
  for (var i = 0; i < 1500; i++) { b.fillStyle = 'rgba(255,255,255,0.2)'; b.fillRect(R(0, W), R(0, H), 1, 1); }

  // ---------------------------------------------------------------- fleurs (sprites)
  function flower(r, open) {
    var S = r * 2.6, c = P.off(S, S), x = c[1]; x.translate(S / 2, S / 2);
    for (var k = 0; k < 5; k++) {
      x.save(); x.rotate(k * Math.PI * 2 / 5 + R(-0.1, 0.1));
      x.beginPath(); x.moveTo(0, 0);
      x.bezierCurveTo(-r * 0.55, -r * 0.25, -r * 0.62, -r * 0.95, -r * 0.16, -r * open);
      x.lineTo(0, -r * open * 0.86); x.lineTo(r * 0.16, -r * open);
      x.bezierCurveTo(r * 0.62, -r * 0.95, r * 0.55, -r * 0.25, 0, 0);
      x.fillStyle = lin(x, 0, 0, 0, -r, [[0, '#f28db0'], [0.45, '#fbd1df'], [1, '#fff7f9']]); x.fill();
      x.strokeStyle = 'rgba(214,110,150,0.35)'; x.lineWidth = 0.6; x.stroke();
      x.restore();
    }
    for (k = 0; k < 14; k++) { var a = R(0, 6.3), l = r * R(0.25, 0.45);
      x.strokeStyle = 'rgba(200,60,110,0.8)'; x.lineWidth = 0.8; x.beginPath(); x.moveTo(0, 0); x.lineTo(Math.cos(a) * l, Math.sin(a) * l); x.stroke();
      x.fillStyle = '#f6d27a'; x.beginPath(); x.arc(Math.cos(a) * l, Math.sin(a) * l, 1.3, 0, 7); x.fill(); }
    x.fillStyle = '#c2336d'; x.beginPath(); x.arc(0, 0, r * 0.1, 0, 7); x.fill();
    return { c: c[0], S: S };
  }
  var FL = [flower(28, 1), flower(23, 1), flower(18, 0.9), flower(14, 0.85)];

  // branche : bois sombre, nœuds, rameaux ; fleurs en grappes (dessinée une fois, balancée entière)
  var brc = P.off(W, H), br = brc[1];
  function limb(pts, w0, w1) {
    for (var i = 1; i < pts.length; i++) {
      var t = i / (pts.length - 1);
      br.strokeStyle = lin(br, pts[i - 1][0], pts[i - 1][1] - 10, pts[i - 1][0], pts[i - 1][1] + 10, [[0, '#6b4a46'], [0.5, '#3e2826'], [1, '#2a1a19']]);
      br.lineWidth = w0 + (w1 - w0) * t; br.lineCap = 'round';
      br.beginPath(); br.moveTo(pts[i - 1][0], pts[i - 1][1]); br.lineTo(pts[i][0], pts[i][1]); br.stroke();
    }
  }
  var main = [[-30, 40], [90, 70], [200, 92], [300, 140], [390, 160], [470, 210], [560, 228], [640, 270]];
  limb(main, 38, 8);
  limb([[200, 92], [250, 40], [320, 16], [400, -10]], 10, 3);
  limb([[300, 140], [330, 220], [300, 300], [320, 360]], 9, 3);
  limb([[470, 210], [520, 160], [600, 150]], 6, 2);
  limb([[90, 70], [120, 170], [100, 250]], 10, 3);
  var spots = [];
  [[main, 1], [[[200, 92], [250, 40], [320, 16], [400, -10]], 0.8], [[[300, 140], [330, 220], [300, 300], [320, 360]], 0.8], [[[470, 210], [520, 160], [600, 150]], 0.7], [[[90, 70], [120, 170], [100, 250]], 0.8]].forEach(function (L) {
    var pts = L[0];
    for (var i = 1; i < pts.length; i++) for (var k = 0; k < 7; k++) { var t = rnd(); spots.push([pts[i - 1][0] + (pts[i][0] - pts[i - 1][0]) * t + R(-28, 28), pts[i - 1][1] + (pts[i][1] - pts[i - 1][1]) * t + R(-26, 26)]); }
  });
  spots.forEach(function (s) {
    var f = FL[Math.floor(R(0, FL.length))];
    br.save(); br.translate(s[0], s[1]); br.rotate(R(0, 6.3)); br.drawImage(f.c, -f.S / 2, -f.S / 2, f.S, f.S); br.restore();
    if (rnd() < 0.3) { br.fillStyle = '#e46a96'; br.beginPath(); br.ellipse(s[0] + R(-14, 14), s[1] + R(-14, 14), 4, 6, R(0, 3), 0, 7); br.fill(); }
  });
  // fleurs floues au premier plan, en bas à droite
  var bokeh = P.soft(9, function (x) {
    for (var k = 0; k < 9; k++) { var f = FL[k % 2]; var cx = 1150 + R(-160, 220), cy = 680 + R(-60, 120), s = R(2.2, 3.6);
      x.save(); x.translate(cx, cy); x.scale(s, s); x.globalAlpha = 0.75; x.drawImage(f.c, -f.S / 2, -f.S / 2, f.S, f.S); x.restore(); }
  });

  // ---------------------------------------------------------------- animé
  var fall = [], PC = ['#f9c3d5', '#fbd7e3', '#f4a5c0', '#fff0f4'];
  for (i = 0; i < 30; i++) fall.push({ x: R(0, W), y: R(-H, H), vx: R(0.1, 0.45), vy: R(0.35, 0.7), r: R(0, 6.3), vr: R(-0.02, 0.02), ph: R(0, 6.3), sp: R(0.02, 0.05), s: R(0.8, 1.4), c: PC[i % 4] });
  function frame(t) {
    g.drawImage(bgc[0], 0, 0, W, H);
    P.glow(g, 980, 200, 420, '255,240,220', (0.12 + 0.08 * Math.sin(t * 0.25)).toFixed(3));
    g.save(); g.translate(-30, 40); g.rotate(Math.sin(t * 0.45) * 0.012 + Math.sin(t * 0.17) * 0.006); g.translate(30, -40);
    g.drawImage(brc[0], 0, 0, W, H); g.restore();
    g.globalAlpha = 0.9; g.drawImage(bokeh, 0, 0, W, H); g.globalAlpha = 1;
    // coup de vent toutes les 20 s : les pétales accélèrent et filent vers la droite
    var gust = Math.max(0, Math.sin((t % 20) / 20 * Math.PI * 2 - 1.2)); gust = gust * gust * gust * 2.2;
    fall.forEach(function (p) {
      p.ph += p.sp * (1 + gust); p.r += p.vr * (1 + gust * 2); p.x += p.vx + gust * 2.4 + Math.sin(t * 0.5 + p.y * 0.01) * 0.4; p.y += p.vy * (1 + gust * 0.6);
      if (p.x > W + 20) { p.x = -20; p.y = R(-50, H * 0.6); }
      if (p.y > H + 20) { p.y = -20; p.x = R(-100, W * 0.7); }
      g.save(); g.translate(p.x, p.y); g.rotate(p.r); g.scale(Math.cos(p.ph) * p.s, p.s);
      g.beginPath(); g.moveTo(0, 0); g.bezierCurveTo(5, -3, 6, -11, 1.5, -14); g.lineTo(0, -12); g.lineTo(-1.5, -14); g.bezierCurveTo(-6, -11, -5, -3, 0, 0);
      g.fillStyle = p.c; g.fill(); g.restore();
    });
  }
  return { frame: frame, fps: 24 };
}
