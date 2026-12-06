// Lo-fi : la ville sous la pluie, vue d'une grande fenêtre la nuit. Illustration en aplats : ciel mauve,
// trois plans d'immeubles (le plus loin le plus pâle), un viaduc de métro, un château d'eau sur un toit.
// Dans la pièce, juste un rideau et une petite plante sur le rebord.
// Animé, léger : pluie dehors, gouttes qui coulent sur la vitre, un métro qui passe de temps en temps,
// quelques fenêtres qui s'allument ou s'éteignent.
function LofiScene(cv, mk) {
  var P = Prelude(cv, mk, 97), W = P.W, H = P.H, g = P.g, R = P.R, rnd = P.rnd, lin = P.lin, rad = P.rad, dpr = P.dpr;
  var WX = 96, WY = 40, WW = 1250, WH = 600, SILL = WY + WH, M1 = 470, M2 = 975, TR = 150, VIA = 512;
  function rect(x, a, b2, w, h, c) { x.fillStyle = c; x.fillRect(a, b2, w, h); }

  // ---------------------------------------------------------------- dehors
  var out = P.off(W, H), o = out[1];
  o.fillStyle = lin(o, 0, WY, 0, SILL, [[0, '#1b1636'], [0.5, '#30244f'], [0.8, '#4e3462'], [1, '#6a4068']]); o.fillRect(WX, WY, WW, WH);
  // nuages en aplats, très peu contrastés
  [[300, 120, 240, 30], [520, 96, 180, 22], [1050, 200, 260, 28], [1180, 170, 150, 20], [760, 160, 200, 18]].forEach(function (c) {
    o.fillStyle = 'rgba(110,84,150,0.28)'; o.beginPath(); o.ellipse(c[0], c[1], c[2], c[3], 0, 0, 7); o.fill();
    o.beginPath(); o.ellipse(c[0] - c[2] * 0.3, c[1] - c[3] * 0.6, c[2] * 0.45, c[3] * 0.9, 0, 0, 7); o.fill(); });
  // lune voilée
  o.fillStyle = 'rgba(255,225,235,0.12)'; o.beginPath(); o.arc(1070, 236, 46, 0, 7); o.fill();
  o.fillStyle = '#f6e3e6'; o.beginPath(); o.arc(1070, 236, 24, 0, 7); o.fill();
  var flick = [];
  function block(x, bx, top, bw, base, col, win, cell, lit, roof) {
    rect(x, bx, top, bw, base - top, col);
    if (roof === 1) { rect(x, bx + bw * 0.15, top - 10, bw * 0.3, 10, col); rect(x, bx + bw * 0.6, top - 6, bw * 0.2, 6, col); }
    if (roof === 2) { rect(x, bx + bw / 2 - 1, top - 46, 2, 46, col); x.fillStyle = '#ff6a6a'; x.beginPath(); x.arc(bx + bw / 2, top - 47, 2, 0, 7); x.fill(); }
    if (!win) return;
    for (var wy = top + cell; wy < base - cell; wy += cell * 1.6) for (var wx = bx + cell * 0.8; wx < bx + bw - cell * 1.2; wx += cell * 1.4) {
      var on = rnd() < lit; if (Math.abs(wx - 720) < 330 && wy < 420) on = on && rnd() < 0.35;
      if (on) { rect(x, wx, wy, cell * 0.7, cell, win); if (cell > 6 && rnd() < 0.04) flick.push([wx, wy, cell * 0.7, cell, win, R(0, 6.3)]); }
    }
  }
  // plan lointain
  for (var i = 0, bx = WX - 20; bx < WX + WW; i++) { var bw = R(50, 110), top = R(360, 450); if (Math.abs(bx - 720) < 260) top = R(420, 460); block(o, bx, top, bw, VIA + 40, '#4a3768', 'rgba(255,200,170,0.35)', 5, 0.15, rnd() < 0.2 ? 2 : 0); bx += bw + R(0, 6); }
  // viaduc du métro
  rect(o, WX, VIA, WW, 9, '#2a1f40'); rect(o, WX, VIA + 9, WW, 3, '#3b2c55');
  for (var px = WX + 40; px < WX + WW; px += 150) rect(o, px, VIA + 12, 10, 80, '#2a1f40');
  // plan moyen et premier plan : sur un calque à part, devant le métro
  var front = P.off(W, H), ob = o; o = front[1];
  for (bx = WX - 30; bx < WX + WW; ) { bw = R(70, 140); top = R(300, 430); if (Math.abs(bx + bw / 2 - 720) < 330) top = R(528, 566); block(o, bx, top, bw, SILL, '#2f2448', 'rgba(255,190,150,0.75)', 7, 0.16, rnd() < 0.3 ? 1 : 0); bx += bw + R(4, 18); }
  // premier plan : deux grands immeubles sur les bords, château d'eau à droite
  block(o, WX - 10, 250, 230, SILL, '#1e1730', 'rgba(255,184,140,0.9)', 10, 0.25, 1);
  block(o, 1130, 360, 230, SILL, '#1e1730', 'rgba(255,184,140,0.9)', 10, 0.25, 0);
  var tx = 1236;
  rect(o, tx - 30, 300, 4, 60, '#1e1730'); rect(o, tx + 26, 300, 4, 60, '#1e1730'); rect(o, tx - 30, 330, 60, 3, '#1e1730');
  rect(o, tx - 34, 230, 68, 72, '#1e1730'); rect(o, tx - 34, 246, 68, 3, '#2c2242'); rect(o, tx - 34, 272, 68, 3, '#2c2242');
  o.fillStyle = '#1e1730'; o.beginPath(); o.moveTo(tx - 40, 232); o.lineTo(tx, 198); o.lineTo(tx + 40, 232); o.closePath(); o.fill();
  o = ob;
  // brume de pluie basse, derrière le plan moyen
  o.fillStyle = lin(o, 0, VIA - 120, 0, VIA + 60, [[0, 'rgba(200,130,150,0)'], [1, 'rgba(200,130,150,0.18)']]); o.fillRect(WX, VIA - 120, WW, 180);

  // ---------------------------------------------------------------- la vitre
  var glass = P.off(W, H), gl = glass[1];
  function drop(x, cx, cy, r) {
    x.fillStyle = 'rgba(25,16,40,0.35)'; x.beginPath(); x.ellipse(cx, cy + r * 0.15, r * 0.92, r, 0, 0, 7); x.fill();
    x.fillStyle = 'rgba(255,215,225,0.28)'; x.beginPath(); x.ellipse(cx, cy + r * 0.25, r * 0.6, r * 0.55, 0, 0, 7); x.fill();
    x.fillStyle = 'rgba(255,255,255,0.6)'; x.beginPath(); x.arc(cx - r * 0.3, cy - r * 0.4, Math.max(0.6, r * 0.2), 0, 7); x.fill();
  }
  for (i = 0; i < 300; i++) { var r0 = Math.pow(rnd(), 2.6) * 4.5 + 1; var dx = R(WX, WX + WW), dy = R(WY, SILL); if (Math.abs(dx - 720) < 240 && dy > 200 && dy < 400 && rnd() < 0.75) continue; drop(gl, dx, dy, r0); }

  // ---------------------------------------------------------------- la pièce : cadre, rebord, rideau, plante
  var room = P.off(W, H), x = room[1];
  x.fillStyle = '#231b30'; x.beginPath(); x.rect(0, 0, W, H); x.rect(WX, WY, WW, WH); x.fill('evenodd');
  x.fillStyle = '#16111f';
  x.fillRect(WX - 12, WY - 12, WW + 24, 12); x.fillRect(WX - 12, WY - 12, 12, WH + 12); x.fillRect(WX + WW, WY - 12, 12, WH + 12);
  x.fillRect(M1 - 5, WY, 10, WH); x.fillRect(M2 - 5, WY, 10, WH); x.fillRect(WX, TR - 5, WW, 10);
  x.fillStyle = 'rgba(255,170,150,0.16)'; x.fillRect(M1 + 3, WY, 2, WH); x.fillRect(M2 + 3, WY, 2, WH);   // la ville éclaire la tranche des montants
  rect(x, WX - 40, SILL, WW + 80, 20, '#33284a'); rect(x, WX - 40, SILL, WW + 80, 3, '#5a4470'); rect(x, WX - 40, SILL + 20, WW + 80, 6, '#18121f');
  x.fillStyle = '#1d1628'; x.fillRect(0, SILL + 26, W, H - SILL - 26);
  // rideaux : plis arrondis (chaque pli a son côté éclairé par la ville), tenus par une embrasse à gauche
  function curtain(x0, x1, tieY, pull, n, light) {
    var fw = (x1 - x0) / n;
    for (var k = 0; k < n; k++) {
      var a0 = x0 + k * fw, a1 = a0 + fw, mid = (a0 + a1) / 2;
      function sx(xx, y) { if (y < tieY) { var u = y / tieY; return xx + (pull - xx) * Math.pow(u, 2.2) * 0.55; } var v = (y - tieY) / (H - tieY); var at = xx + (pull - xx) * 0.55; return at + (xx - at) * Math.pow(v, 0.7) * 1.05; }
      x.beginPath();
      for (var y = 0; y <= H; y += 10) x.lineTo(sx(a0, y), y);
      for (y = H; y >= 0; y -= 10) x.lineTo(sx(a1, y) + 1, y);
      x.closePath();
      var gx = x.createLinearGradient(sx(a0, tieY + 140), 0, sx(a1, tieY + 140), 0);
      gx.addColorStop(0, '#2c2138'); gx.addColorStop(light ? 0.65 : 0.35, '#4a3a60'); gx.addColorStop(1, '#30243e');
      x.fillStyle = gx; x.fill();
    }
    // embrasse : un lien autour du rideau rassemblé
    var l0 = x0 + (pull - x0) * 0.55, l1 = x1 + (pull - x1) * 0.55, cx = (l0 + l1) / 2, hw = (l1 - l0) / 2 + 5;
    x.fillStyle = '#7a4a5a'; x.beginPath(); x.roundRect ? x.roundRect(cx - hw, tieY - 8, hw * 2, 16, 8) : x.rect(cx - hw, tieY - 8, hw * 2, 16); x.fill();
    x.fillStyle = 'rgba(255,190,170,0.35)'; x.fillRect(cx - hw + 4, tieY - 6, hw * 2 - 8, 2);
  }
  curtain(-20, 200, 440, -40, 6, true);
  curtain(1372, 1460, 440, 1480, 3, false);
  rect(x, 0, 14, W, 7, '#120d18');
  for (var ri = 0; ri < 9; ri++) { x.strokeStyle = '#2a2034'; x.lineWidth = 2; x.beginPath(); x.arc(-10 + ri * 26, 18, 6, 0, 7); x.stroke(); }
  for (ri = 0; ri < 4; ri++) { x.beginPath(); x.arc(1380 + ri * 22, 18, 6, 0, 7); x.stroke(); }
  // plante : un pothos dans un petit pot en terre cuite, quelques tiges retombent par-dessus le rebord
  var PX = 1240;
  function heart(cx, cy, sz, rot, dark) {
    x.save(); x.translate(cx, cy); x.rotate(rot);
    x.fillStyle = dark ? '#2f5a3e' : '#3d6e4b';
    x.beginPath(); x.moveTo(0, -sz * 0.2); x.bezierCurveTo(-sz * 0.9, -sz * 0.9, -sz * 0.9, sz * 0.5, 0, sz); x.bezierCurveTo(sz * 0.9, sz * 0.5, sz * 0.9, -sz * 0.9, 0, -sz * 0.2); x.fill();
    x.fillStyle = 'rgba(160,210,150,0.22)'; x.beginPath(); x.moveTo(0, -sz * 0.2); x.bezierCurveTo(-sz * 0.9, -sz * 0.9, -sz * 0.9, sz * 0.5, 0, sz); x.closePath(); x.fill();
    x.strokeStyle = 'rgba(20,40,25,0.45)'; x.lineWidth = 1; x.beginPath(); x.moveTo(0, -sz * 0.1); x.lineTo(0, sz * 0.85); x.stroke();
    x.restore();
  }
  x.fillStyle = 'rgba(10,6,18,0.4)'; x.beginPath(); x.ellipse(PX + 6, SILL + 2, 40, 6, 0, 0, 7); x.fill();
  // tiges qui retombent (derrière le pot pour celle de gauche, devant pour la droite)
  function vine(pts, n, side) {
    x.strokeStyle = '#2c4a33'; x.lineWidth = 2; x.beginPath(); x.moveTo(pts[0][0], pts[0][1]); x.bezierCurveTo(pts[1][0], pts[1][1], pts[2][0], pts[2][1], pts[3][0], pts[3][1]); x.stroke();
    for (var k = 1; k <= n; k++) { var u = k / (n + 0.4), v = 1 - u;
      var bx = v * v * v * pts[0][0] + 3 * v * v * u * pts[1][0] + 3 * v * u * u * pts[2][0] + u * u * u * pts[3][0];
      var by = v * v * v * pts[0][1] + 3 * v * v * u * pts[1][1] + 3 * v * u * u * pts[2][1] + u * u * u * pts[3][1];
      heart(bx + side * (k % 2 ? 6 : -6), by + 4, 9 + (1 - u) * 4, (k % 2 ? 0.7 : -0.7) * side + 0.3, k % 3 === 0); }
  }
  vine([[PX - 18, SILL - 40], [PX - 60, SILL - 30], [PX - 66, SILL + 10], [PX - 58, SILL + 120]], 7, -1);
  // pot
  x.fillStyle = '#b8634a'; x.beginPath(); x.moveTo(PX - 30, SILL - 44); x.lineTo(PX + 30, SILL - 44); x.lineTo(PX + 23, SILL); x.lineTo(PX - 23, SILL); x.closePath(); x.fill();
  x.fillStyle = '#9c5040'; x.beginPath(); x.moveTo(PX + 8, SILL - 44); x.lineTo(PX + 30, SILL - 44); x.lineTo(PX + 23, SILL); x.lineTo(PX + 5, SILL); x.closePath(); x.fill();
  x.fillStyle = '#c87458'; x.fillRect(PX - 34, SILL - 50, 68, 11);
  x.fillStyle = '#a95a44'; x.fillRect(PX + 10, SILL - 50, 24, 11);
  // feuillage : un dôme de feuilles en cœur au-dessus du pot
  var L = [[-26, -58, -0.9], [-8, -66, -0.3], [12, -64, 0.4], [28, -56, 0.9], [-18, -78, -0.5], [2, -84, 0.1], [20, -76, 0.6], [-34, -48, -1.3], [36, -46, 1.2], [-6, -96, -0.1], [14, -92, 0.3]];
  L.forEach(function (l, k) { heart(PX + l[0], SILL + l[1], 14 + (k % 3) * 2, l[2] + Math.PI, k % 4 === 1); });
  vine([[PX + 20, SILL - 44], [PX + 56, SILL - 36], [PX + 62, SILL + 4], [PX + 54, SILL + 78], 0], 5, 1);
  P.grain(x, 0.04);

  // ---------------------------------------------------------------- animation
  var run = [];
  function newRun(r) { r.x = R(WX + 20, WX + WW - 20); if (Math.abs(r.x - 720) < 260) r.x += 520 * (r.x < 720 ? -1 : 1); r.y = R(WY - 40, WY + WH * 0.4); r.v = R(26, 70); r.r = R(2.6, 4); r.trail = []; r.w = R(0, 6.3); return r; }
  for (i = 0; i < 6; i++) run.push(newRun({}));
  var rain = []; for (i = 0; i < 120; i++) rain.push({ x: R(WX, WX + WW + 80), y: R(WY, SILL), v: R(420, 600), l: R(12, 24), a: R(0.08, 0.2) });
  var last = 0;
  function frame(t) {
    var dt = Math.min(0.1, t - last); last = t;
    g.drawImage(out[0], 0, 0, W, H);
    // métro : passe toutes les 24 s, de droite à gauche, sur le viaduc (derrière le plan moyen)
    var cyc = t % 24;
    if (cyc < 9) {
      var trainX = WX + WW + 60 - cyc / 9 * (WW + 720);
      g.save(); g.beginPath(); g.rect(WX, WY, WW, VIA - WY + 1); g.clip();
      for (var k = 0; k < 5; k++) { var cx = trainX + k * 124; g.fillStyle = '#2a2040'; g.fillRect(cx, VIA - 26, 118, 26);
        g.fillStyle = 'rgba(255,225,180,0.85)'; for (var w = 0; w < 6; w++) g.fillRect(cx + 8 + w * 18, VIA - 20, 11, 9); }
      g.restore();
    }
    g.drawImage(front[0], 0, 0, W, H);
    flick.forEach(function (f) { if (Math.sin(t * 0.11 + f[5]) < -0.2) { g.fillStyle = f[2] > 6 ? '#1e1730' : '#2f2448'; g.fillRect(f[0], f[1], f[2], f[3]); } });
    g.save(); g.beginPath(); g.rect(WX, WY, WW, WH); g.clip();
    g.strokeStyle = 'rgba(220,200,255,1)'; g.lineWidth = 1;
    rain.forEach(function (d) { d.y += d.v * dt; d.x -= d.v * dt * 0.1; if (d.y > SILL) { d.y = WY - 20; d.x = R(WX, WX + WW + 80); } g.globalAlpha = d.a; g.beginPath(); g.moveTo(d.x, d.y); g.lineTo(d.x + d.l * 0.1, d.y - d.l); g.stroke(); });
    g.globalAlpha = 1;
    g.drawImage(glass[0], 0, 0, W, H);
    run.forEach(function (r) {
      r.y += r.v * dt * (0.6 + 0.4 * Math.sin(t * 3 + r.w)); r.x += Math.sin(t * 1.3 + r.w) * 0.12;
      r.trail.push([r.x, r.y]); if (r.trail.length > 36) r.trail.shift();
      g.strokeStyle = 'rgba(230,210,255,0.12)'; g.lineWidth = r.r * 0.8; g.lineCap = 'round';
      g.beginPath(); r.trail.forEach(function (p, i) { if (i) g.lineTo(p[0], p[1]); else g.moveTo(p[0], p[1]); }); g.stroke();
      drop(g, r.x, r.y, r.r);
      if (r.y > SILL + 10) newRun(r);
    });
    g.restore();
    g.drawImage(room[0], 0, 0, W, H);
  }
  return { frame: frame, fps: 60 };   // 60 : le métro glisse sans à-coups
}
