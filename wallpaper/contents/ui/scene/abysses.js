// Abysses : fond marin. Rayons de lumière qui descendent de la surface, coraux et rochers en
// silhouette, algues hautes sur les côtés, neige marine. Animé, léger : les algues ondulent, des
// reflets de vagues bougent sur le fond, quelques bulles montent, les rayons bougent à peine.
function AbyssesScene(cv, mk) {
  var P = Prelude(cv, mk, 101), W = P.W, H = P.H, g = P.g, R = P.R, rnd = P.rnd, lin = P.lin, rad = P.rad;
  var bgc = P.off(W, H), b = bgc[1];
  b.fillStyle = lin(b, 0, 0, 0, H, [[0, '#0d4a55'], [0.4, '#073038'], [1, '#02121a']]); b.fillRect(0, 0, W, H);
  P.glow(b, 760, -60, 700, '120,230,220', 0.35);
  // lointain flou : rochers et coraux
  b.drawImage(P.soft(10, function (x) {
    x.fillStyle = 'rgba(6,40,48,0.9)'; x.beginPath(); x.moveTo(0, H);
    for (var px = 0; px <= W; px += 50) x.lineTo(px, 640 - Math.abs(Math.sin(px * 0.006)) * 90 - R(0, 30)); x.lineTo(W, H); x.fill();
  }), 0, 0, W, H);
  // coraux du premier plan (branches arrondies) et rochers
  function coral(cx, cy, s, col) {
    b.strokeStyle = col; b.lineCap = 'round';
    (function br(x0, y0, a, l, w, d) { if (d > 5 || l < 8) return; var x1 = x0 + Math.cos(a) * l, y1 = y0 + Math.sin(a) * l;
      b.lineWidth = w; b.beginPath(); b.moveTo(x0, y0); b.lineTo(x1, y1); b.stroke();
      br(x1, y1, a - R(0.25, 0.6), l * 0.75, w * 0.72, d + 1); br(x1, y1, a + R(0.25, 0.6), l * 0.75, w * 0.72, d + 1); })(cx, cy, -Math.PI / 2, 60 * s, 14 * s, 0);
  }
  b.fillStyle = lin(b, 0, 690, 0, H, [[0, '#0c333b'], [0.5, '#07222a'], [1, '#02121a']]); b.beginPath(); b.moveTo(0, H); b.lineTo(0, 700); b.quadraticCurveTo(200, 660, 380, 720); b.quadraticCurveTo(700, 760, 1000, 730); b.quadraticCurveTo(1250, 690, W, 710); b.lineTo(W, H); b.fill();
  [[230, 700, 90, 50], [360, 724, 60, 34], [1090, 714, 110, 56], [980, 730, 50, 26]].forEach(function (r) {
    b.fillStyle = rad(b, r[0] - r[2] * 0.3, r[1] - r[3] * 0.6, 4, r[2] * 1.3, [[0, '#0d3d46'], [1, '#03161c']]); b.beginPath(); b.ellipse(r[0], r[1], r[2], r[3], 0, Math.PI, 0); b.fill(); });
  // gorgones : éventails pleins, nervurés
  [[300, 690, 70, -0.15], [1150, 680, 90, 0.1]].forEach(function (f) {
    b.save(); b.translate(f[0], f[1]); b.rotate(f[3]);
    b.fillStyle = rad(b, 0, -f[2] * 0.6, 4, f[2] * 1.1, [[0, 'rgba(20,80,90,0.75)'], [1, 'rgba(6,40,48,0.55)']]);
    b.beginPath(); b.moveTo(0, 0); b.bezierCurveTo(-f[2] * 1.1, -f[2] * 0.5, -f[2] * 0.9, -f[2] * 1.4, 0, -f[2] * 1.3); b.bezierCurveTo(f[2] * 0.9, -f[2] * 1.4, f[2] * 1.1, -f[2] * 0.5, 0, 0); b.fill();
    b.strokeStyle = 'rgba(60,140,150,0.25)'; b.lineWidth = 1;
    for (var k = -5; k <= 5; k++) { b.beginPath(); b.moveTo(0, 0); b.quadraticCurveTo(k * f[2] * 0.12, -f[2] * 0.7, k * f[2] * 0.16, -f[2] * 1.25); b.stroke(); }
    b.restore(); });
  // rayons de lumière (flous)
  var rays = P.soft(26, function (x) {
    for (var i = 0; i < 6; i++) { var rx = 300 + i * 170 + R(-40, 40);
      x.fillStyle = lin(x, rx, 0, rx, 700, [[0, 'rgba(170,255,240,0.5)'], [1, 'rgba(170,255,240,0)']]);
      x.beginPath(); x.moveTo(rx - 30, 0); x.lineTo(rx + 30, 0); x.lineTo(rx + 140, 700); x.lineTo(rx - 60, 700); x.fill(); }
  });
  var kelp = [];
  [[60, 9], [130, 7], [1330, 8], [1400, 10], [1250, 6]].forEach(function (k) { for (var j = 0; j < 3; j++) kelp.push({ x: k[0] + j * 18, h: k[1] * 50 + R(-40, 40), ph: R(0, 6.3) }); });
  var snow = [];
  for (var i = 0; i < 70; i++) snow.push({ x: R(0, W), y: R(0, H), v: R(0.08, 0.25), s: R(0.6, 1.6) });
  var bubbles = [];
  for (i = 0; i < 10; i++) bubbles.push({ x: R(200, W - 200), y: R(0, H), v: R(0.4, 0.9), r: R(2, 5), ph: R(0, 6.3) });
  function frame(t) {
    g.drawImage(bgc[0], 0, 0, W, H);
    g.save(); g.globalCompositeOperation = 'lighter'; g.globalAlpha = 0.42; g.translate(Math.sin(t * 0.15) * 30, 0); g.drawImage(rays, 0, 0, W, H); g.restore();
    // neige marine
    g.fillStyle = 'rgba(200,255,245,0.35)'; snow.forEach(function (s) { s.y += s.v; if (s.y > H) s.y = 0; g.fillRect(s.x + Math.sin(t * 0.3 + s.y * 0.01) * 6, s.y, s.s, s.s); });
    // reflets de vagues sur le fond (caustiques) : fines lignes de lumière qui ondulent
    g.save(); g.globalCompositeOperation = 'lighter'; g.lineCap = 'round';
    for (var c = 0; c < 9; c++) {
      var cy = 712 + c * 11;
      var cg = g.createLinearGradient(300, 0, 1150, 0), ca = (0.05 + 0.025 * Math.sin(t * 0.8 + c)).toFixed(3); cg.addColorStop(0, 'rgba(150,240,230,0)'); cg.addColorStop(0.5, 'rgba(150,240,230,' + ca + ')'); cg.addColorStop(1, 'rgba(150,240,230,0)'); g.strokeStyle = cg; g.lineWidth = 2.6;
      g.beginPath();
      for (var cx = 300; cx <= 1150; cx += 18) { var y = cy + Math.sin(cx * 0.025 + t * 0.9 + c * 1.7) * 4 + Math.sin(cx * 0.06 - t * 0.6 + c) * 2; if (cx === 300) g.moveTo(cx, y); else g.lineTo(cx, y); }
      g.stroke();
    }
    g.restore();
    // bulles
    g.strokeStyle = 'rgba(200,255,250,0.5)'; g.lineWidth = 1;
    bubbles.forEach(function (bb) { bb.y -= bb.v; if (bb.y < -10) { bb.y = H + 10; bb.x = R(200, W - 200); } var bx = bb.x + Math.sin(t * 2 + bb.ph) * 3; g.beginPath(); g.arc(bx, bb.y, bb.r, 0, 7); g.stroke(); g.fillStyle = 'rgba(255,255,255,0.5)'; g.fillRect(bx - bb.r * 0.4, bb.y - bb.r * 0.4, 1.2, 1.2); });
    // algues : longs rubans qui ondulent (forme pleine, effilée, ombrée)
    kelp.forEach(function (k) {
      var pts = [];
      for (var sI = 0; sI <= 14; sI++) { var f = sI / 14; pts.push([k.x + Math.sin(t * 0.7 + k.ph + f * 2.5) * 30 * f, H + 10 - k.h * f, (1 - f * 0.8) * 9 + 2]); }
      g.fillStyle = g.createLinearGradient(k.x - 20, 0, k.x + 20, 0);
      g.fillStyle.addColorStop ? 0 : 0;
      var gr = g.createLinearGradient(0, H, 0, H - k.h); gr.addColorStop(0, '#021a20'); gr.addColorStop(1, '#0a4450');
      g.fillStyle = gr; g.beginPath();
      pts.forEach(function (p, i) { var q = pts[Math.min(pts.length - 1, i + 1)], a = Math.atan2(q[1] - p[1], q[0] - p[0]), nx = -Math.sin(a) * p[2]; if (i) g.lineTo(p[0] + nx, p[1]); else g.moveTo(p[0] + nx, p[1]); });
      for (var i = pts.length - 1; i >= 0; i--) { var p = pts[i], q = pts[Math.min(pts.length - 1, i + 1)], a = Math.atan2(q[1] - p[1], q[0] - p[0]); g.lineTo(p[0] + Math.sin(a) * p[2], p[1]); }
      g.closePath(); g.fill();
    });
  }
  return { frame: frame, fps: 24 };
}
