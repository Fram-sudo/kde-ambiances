// Forêt : sous-bois au crépuscule. Troncs en profondeur (de plus en plus flous et bleutés au
// loin), fougères au sol, brume basse, rayons de lumière entre les arbres.
// Animé, léger : une quinzaine de lucioles qui flottent et clignotent, la brume qui glisse.
function ForetScene(cv, mk) {
  var P = Prelude(cv, mk, 41), W = P.W, H = P.H, g = P.g, R = P.R, rnd = P.rnd, lin = P.lin, rad = P.rad;
  var bgc = P.off(W, H), b = bgc[1];
  b.fillStyle = lin(b, 0, 0, 0, H, [[0, '#13261d'], [0.5, '#1d3a2a'], [1, '#0a140e']]); b.fillRect(0, 0, W, H);
  P.glow(b, 860, 180, 640, '170,220,150', 0.28);
  function trunks(n, wmin, wmax, col, y0, k) {
    b.drawImage(P.soft(k, function (x) {
      for (var i = 0; i < n; i++) { var tx = R(-40, W + 40), w = R(wmin, wmax);
        x.fillStyle = lin(x, tx - w / 2, 0, tx + w / 2, 0, [[0, col[0]], [0.4, col[1]], [1, col[0]]]);
        x.beginPath(); x.moveTo(tx - w / 2, -10); x.lineTo(tx + w / 2, -10); x.lineTo(tx + w * 0.6, y0); x.quadraticCurveTo(tx, y0 + 12, tx - w * 0.6, y0); x.fill(); }
    }), 0, 0, W, H);
  }
  trunks(26, 10, 22, ['rgba(60,95,80,0.55)', 'rgba(80,120,100,0.55)'], 640, 6);
  trunks(16, 22, 40, ['rgba(34,60,45,0.85)', 'rgba(52,84,62,0.85)'], 680, 3);
  // rayons de lumière (flous)
  var rays = P.soft(24, function (x) {
    [[760, 320], [930, 280], [1080, 360], [620, 260]].forEach(function (r) {
      x.fillStyle = lin(x, r[0], 0, r[0] - 260, 760, [[0, 'rgba(220,240,190,0.45)'], [1, 'rgba(220,240,190,0)']]);
      x.beginPath(); x.moveTo(r[0] - 20, 0); x.lineTo(r[0] + 40, 0); x.lineTo(r[0] - 260 + r[1] * 0.2, 760); x.lineTo(r[0] - 380, 760); x.fill(); });
  });
  // sol, fougères
  b.fillStyle = lin(b, 0, 640, 0, H, [[0, '#132a1c'], [1, '#07100a']]); b.beginPath(); b.moveTo(0, 660);
  for (var px = 0; px <= W; px += 80) b.quadraticCurveTo(px + 40, 640 + R(-10, 10), px + 80, 660 + R(-8, 8)); b.lineTo(W, H); b.lineTo(0, H); b.fill();
  function fern(cx, cy, len, ang, col) {
    b.save(); b.translate(cx, cy); b.rotate(ang);
    b.strokeStyle = col; b.lineWidth = 2; b.beginPath(); b.moveTo(0, 0); b.quadraticCurveTo(len * 0.3, -len * 0.5, len * 0.1, -len); b.stroke();
    for (var i = 1; i < 16; i++) { var t = i / 16, px2 = len * 0.3 * 2 * t * (1 - t) + len * 0.1 * t * t, py2 = -len * t, l = len * 0.28 * (1 - t * 0.8);
      b.fillStyle = col; [-1, 1].forEach(function (s) { b.beginPath(); b.ellipse(px2 + s * l / 2, py2 + l * 0.12, l / 2, l * 0.14, s * 0.35, 0, 7); b.fill(); }); }
    b.restore();
  }
  for (var i = 0; i < 26; i++) { var fx = R(0, W); fern(fx, 700 + R(0, 110), R(90, 170), R(-0.7, 0.7), rnd() < 0.5 ? '#1d4a2c' : '#2a5c37'); }
  // gros troncs du premier plan, avec écorce
  [[70, 120], [1370, 140], [1180, 70]].forEach(function (tr, k) {
    var tx = tr[0], w = tr[1];
    b.fillStyle = lin(b, tx - w / 2, 0, tx + w / 2, 0, [[0, '#08110b'], [0.35, '#1f3326'], [0.6, '#162a1e'], [1, '#050a07']]); b.fillRect(tx - w / 2, 0, w, H);
    b.strokeStyle = 'rgba(0,0,0,0.35)'; b.lineWidth = 2;
    for (var j = 0; j < 30; j++) { var bx = tx + R(-w / 2 + 6, w / 2 - 6), by = R(0, H); b.beginPath(); b.moveTo(bx, by); b.quadraticCurveTo(bx + R(-6, 6), by + 30, bx + R(-4, 4), by + 70); b.stroke(); }
    b.fillStyle = 'rgba(120,170,90,0.18)'; b.fillRect(tx + w * 0.1, 0, w * 0.15, H);
  });
  var fogA = P.soft(20, function (x) { for (var i = 0; i < 14; i++) P.glow(x, R(0, W * 1.5), 660 + R(-40, 60), R(160, 300), '190,220,200', 0.35); });

  var flies = [];
  for (i = 0; i < 15; i++) flies.push({ x: R(150, W - 150), y: R(350, 720), ph: R(0, 6.3), sp: R(0.25, 0.6), bl: R(0, 6.3), bs: R(0.6, 1.4) });
  function frame(t) {
    g.drawImage(bgc[0], 0, 0, W, H);
    g.save(); g.globalCompositeOperation = 'lighter'; g.globalAlpha = 0.28 + 0.08 * Math.sin(t * 0.2); g.drawImage(rays, 0, 0, W, H); g.restore();
    var dx = (t * 8) % (W * 0.5);
    g.globalAlpha = 0.8; g.drawImage(fogA, -dx, 0, W * 1.5, H); g.globalAlpha = 1;
    g.save(); g.globalCompositeOperation = 'lighter';
    flies.forEach(function (f) {
      var px = f.x + Math.sin(t * f.sp + f.ph) * 40, py = f.y + Math.sin(t * f.sp * 1.3 + f.ph * 2) * 24;
      var a = Math.max(0, Math.sin(t * f.bs + f.bl)); a = a * a;
      P.glow(g, px, py, 16, '220,255,140', (0.45 * a).toFixed(3));
      g.fillStyle = 'rgba(245,255,200,' + (0.9 * a).toFixed(3) + ')'; g.beginPath(); g.arc(px, py, 1.8, 0, 7); g.fill();
    });
    g.restore();
  }
  return { frame: frame, fps: 60 };
}
