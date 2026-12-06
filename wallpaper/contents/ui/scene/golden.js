// Golden hour : colline d'herbes hautes au coucher du soleil. Grand soleil bas, nuages roses et
// dorés, collines bleutées au loin, herbes en contre-jour au premier plan.
// Animé, léger : les herbes ondulent au vent, les nuages glissent, des poussières dorées flottent.
function GoldenScene(cv, mk) {
  var P = Prelude(cv, mk, 81), W = P.W, H = P.H, g = P.g, R = P.R, rnd = P.rnd, lin = P.lin, rad = P.rad;
  var SX = 1060, SY = 520;
  var bgc = P.off(W, H), b = bgc[1];
  b.fillStyle = lin(b, 0, 0, 0, H, [[0, '#f9e3c4'], [0.45, '#fbd3a8'], [0.65, '#f6b38c'], [1, '#e9967e']]); b.fillRect(0, 0, W, H);
  P.glow(b, SX, SY, 620, '255,226,170', 0.85);
  P.glow(b, SX, SY, 90, '255,250,230', 1);
  // collines lointaines
  [[560, 70, 'rgba(201,129,140,0.55)', 8], [610, 50, 'rgba(176,104,120,0.6)', 5]].forEach(function (h) {
    b.drawImage(P.soft(h[3], function (x) { x.fillStyle = h[2]; x.beginPath(); x.moveTo(0, H); for (var px = 0; px <= W; px += 40) x.lineTo(px, h[0] - Math.sin(px * 0.003 + h[1]) * h[1] - Math.sin(px * 0.009) * 14); x.lineTo(W, H); x.fill(); }), 0, 0, W, H);
  });
  // colline du premier plan
  b.fillStyle = lin(b, 0, 600, 0, H, [[0, '#b0745c'], [1, '#6e3e34']]); b.beginPath(); b.moveTo(0, 650); b.quadraticCurveTo(500, 600, 900, 640); b.quadraticCurveTo(1200, 668, W, 630); b.lineTo(W, H); b.lineTo(0, H); b.fill();
  // nuages (calque qui glisse)
  var clouds = P.soft(26, function (x) {
    for (var i = 0; i < 14; i++) { var cx = R(0, W * 1.5), cy = R(80, 380), w = R(160, 360);
      for (var k = 0; k < 6; k++) P.glow(x, cx + R(-w / 2, w / 2), cy + R(-20, 20), R(50, 90), rnd() < 0.5 ? '255,214,200' : '250,190,190', 0.55); }
  });
  // herbes : quelques centaines de brins, dessinés à chaque image (simples courbes)
  var blades = [];
  for (var i = 0; i < 230; i++) { var bx = R(-20, W + 20); blades.push({ x: bx, y: 680 + R(0, 140), h: R(80, 220), w: R(1.2, 3), ph: R(0, 6.3), c: rnd() < 0.5 ? '#5a2e26' : '#7a4630', seed: rnd() < 0.25 }); }
  blades.sort(function (a, c) { return a.y - c.y; });
  var specks = [];
  for (i = 0; i < 30; i++) specks.push({ x: R(0, W), y: R(300, 760), ph: R(0, 6.3), sp: R(0.1, 0.3) });
  function frame(t) {
    g.drawImage(bgc[0], 0, 0, W, H);
    var dx = (t * 5) % (W * 0.5); g.globalAlpha = 0.8; g.drawImage(clouds, -dx, 0, W * 1.5, H); g.globalAlpha = 1;
    g.lineCap = 'round';
    blades.forEach(function (bl) {
      var wind = Math.sin(t * 0.9 + bl.x * 0.006) * 0.6 + Math.sin(t * 2.1 + bl.ph) * 0.15;
      var tx = bl.x + wind * bl.h * 0.25, ty = bl.y - bl.h;
      g.strokeStyle = bl.c; g.lineWidth = bl.w; g.beginPath(); g.moveTo(bl.x, bl.y); g.quadraticCurveTo(bl.x + wind * bl.h * 0.05, bl.y - bl.h * 0.6, tx, ty); g.stroke();
      if (bl.seed) { g.fillStyle = 'rgba(255,210,150,0.7)'; g.beginPath(); g.ellipse(tx, ty, 2.5, 9, wind * 0.4, 0, 7); g.fill(); }
    });
    g.save(); g.globalCompositeOperation = 'lighter';
    specks.forEach(function (s) { var x = s.x + Math.sin(t * s.sp + s.ph) * 30 + t * 4 % W, y = s.y + Math.sin(t * s.sp * 1.4 + s.ph) * 14; var a = 0.3 + 0.3 * Math.sin(t + s.ph); P.glow(g, x % W, y, 6, '255,230,170', a.toFixed(2)); });
    g.restore();
  }
  return { frame: frame, fps: 24 };
}
