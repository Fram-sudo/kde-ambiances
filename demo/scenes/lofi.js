// Lo-fi : la ville sous la pluie, vue d'une grande fenêtre la nuit. Illustration en aplats : ciel mauve,
// trois plans d'immeubles (le plus loin le plus pâle), un viaduc de métro, un château d'eau sur un toit.
// Dans la pièce, juste un rideau et une petite plante sur le rebord.
// Animé, léger : pluie dehors, gouttes qui coulent sur la vitre, un métro qui passe de temps en temps,
// quelques fenêtres qui s'allument ou s'éteignent.
function LofiScene(cv, mk) {
  var P = Prelude(cv, mk, 97), Q = Paint(P), W = P.W, H = P.H, g = P.g, R = P.R, rnd = P.rnd, lin = P.lin, rad = P.rad, dpr = P.dpr;
  var WX = 96, WY = 40, WW = 1250, WH = 600, SILL = WY + WH, M1 = 470, M2 = 975, TR = 150, VIA = 512;
  function rect(x, a, b2, w, h, c) { x.fillStyle = c; x.fillRect(a, b2, w, h); }

  // ---------------------------------------------------------------- dehors
  var out = P.off(W, H), o = out[1];
  o.fillStyle = lin(o, 0, WY, 0, SILL, [[0, '#1b1636'], [0.5, '#30244f'], [0.8, '#4e3462'], [1, '#6a4068']]); o.fillRect(WX, WY, WW, WH);
  // nuages en aplats, très peu contrastés
  [[300, 120, 240, 30], [520, 96, 180, 22], [1050, 200, 260, 28], [1180, 170, 150, 20], [760, 160, 200, 18]].forEach(function (c) {
    var u = P.off(c[2] * 2.4, 90), y = u[1], n = Q.noise(); y.fillStyle = lin(y, 0, 10, 0, 74, [[0, '#8a6aae'], [1, '#4c3874']]); y.beginPath(); y.moveTo(0, 70); for (var i = 0; i <= 1.001; i += 0.02) { var h = Math.sin(i * Math.PI) * (26 + 30 * Math.abs(n(i * 7, 2))); y.lineTo(c[2] * 2.4 * i, 70 - h); } y.lineTo(0, 70); y.fill(); o.globalAlpha = 0.34; o.drawImage(u[0], c[0] - c[2] * 1.2, c[1] - 50, c[2] * 2.4, 90); o.globalAlpha = 1; });
  // étoiles entre les nuages, lueur de la ville
  for (var si = 0; si < 130; si++) { o.fillStyle = 'rgba(255,236,250,' + R(0.15, 0.7).toFixed(2) + ')'; o.fillRect(R(WX, WX + WW), R(WY, 330), R(0.7, 1.7), R(0.7, 1.7)); }
  P.glow(o, 720, 640, 620, '255,130,130', 0.3); P.glow(o, 1070, 236, 230, '255,214,232', 0.3);
  // lune voilée
  o.fillStyle = 'rgba(255,225,235,0.12)'; o.beginPath(); o.arc(1070, 236, 46, 0, 7); o.fill();
  o.fillStyle = '#f6e3e6'; o.beginPath(); o.arc(1070, 236, 24, 0, 7); o.fill();
  var flick = [];
  function block(x, bx, top, bw, base, col, win, cell, lit, roof) {
    var big = cell > 6; x.fillStyle = lin(x, 0, top, 0, base, [[0, Q.mix(col, '#0c0818', big ? 0.25 : 0)], [0.55, col], [1, Q.mix(col, '#a0587c', big ? 0.34 : 0.22)]]); x.fillRect(bx, top, bw, base - top);
    if (big) { x.fillStyle = lin(x, bx, 0, bx + bw, 0, bx < 720 ? [[0, 'rgba(0,0,0,0.25)'], [0.8, 'rgba(0,0,0,0)'], [1, 'rgba(255,160,190,0.16)']] : [[0, 'rgba(255,160,190,0.16)'], [0.2, 'rgba(0,0,0,0)'], [1, 'rgba(0,0,0,0.25)']]); x.fillRect(bx, top, bw, base - top); rect(x, bx - 2, top - 3, bw + 4, 5, Q.mix(col, '#8a6aa0', 0.3)); }
    if (roof === 1) { rect(x, bx + bw * 0.15, top - 10, bw * 0.3, 10, col); rect(x, bx + bw * 0.6, top - 6, bw * 0.2, 6, col); }
    if (roof === 2) { rect(x, bx + bw / 2 - 1, top - 46, 2, 46, col); x.fillStyle = '#ff6a6a'; x.beginPath(); x.arc(bx + bw / 2, top - 47, 2, 0, 7); x.fill(); }
    if (!win) return;
    for (var wy = top + cell; wy < base - cell; wy += cell * 1.6) for (var wx = bx + cell * 0.8; wx < bx + bw - cell * 1.2; wx += cell * 1.4) {
      var on = rnd() < lit; if (Math.abs(wx - 720) < 330 && wy < 420) on = on && rnd() < 0.35;
      if (big && !on) { rect(x, wx, wy, cell * 0.7, cell, 'rgba(10,6,20,0.35)'); } if (on) { var wc = !big ? win : ['rgba(255,196,132,0.92)', 'rgba(255,170,104,0.85)', 'rgba(255,222,176,0.95)', 'rgba(190,206,255,0.7)', 'rgba(255,150,170,0.7)'][Math.floor(rnd() * 5)]; if (cell > 8 && rnd() < 0.5) P.glow(x, wx + cell * 0.35, wy + cell / 2, cell * 1.8, '255,170,110', 0.22); rect(x, wx, wy, cell * 0.7, cell, wc); if (big) rect(x, wx, wy + cell * 0.55, cell * 0.7, cell * 0.45, 'rgba(120,50,40,0.22)'); if (cell > 6 && rnd() < 0.04) flick.push([wx, wy, cell * 0.7, cell, win, R(0, 6.3)]); }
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

  // lumières floues de la rue, comme vues à travers l'eau de la vitre
  var bok = P.soft(3, function (x) { var c = ['255,150,120', '255,190,120', '255,110,170', '130,200,255', '190,130,255']; for (var i = 0; i < 46; i++) { var X = R(WX, WX + WW), e = Math.abs(X - 720) / 620, r = R(7, 24); x.fillStyle = 'rgba(' + c[i % 5] + ',' + R(0.07, 0.24).toFixed(2) + ')'; x.beginPath(); x.arc(X, R(470 - e * 60, SILL - 6), r, 0, 7); x.fill(); x.strokeStyle = 'rgba(' + c[i % 5] + ',0.2)'; x.lineWidth = 1.4; x.stroke(); } });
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
  // le bureau devant la fenêtre : bois sombre, lampe allumée, platine qui tourne
  var DY = 706; x.fillStyle = 'rgba(6,3,12,0.55)'; x.fillRect(0, DY - 10, W, 12); x.fillStyle = lin(x, 0, DY, 0, H, [[0, '#4e3038'], [0.12, '#5d3a3f'], [1, '#3a2230']]); x.fillRect(0, DY, W, H - DY); for (var gi = 0; gi < 150; gi++) { var gy = DY + 4 + Math.pow(rnd(), 1.2) * 104, gx = R(-100, W), gl2 = R(120, 520); x.strokeStyle = gi % 3 ? 'rgba(24,10,20,' + R(0.1, 0.34).toFixed(2) + ')' : 'rgba(255,190,150,0.08)'; x.lineWidth = R(0.6, 2.2); x.beginPath(); x.moveTo(gx, gy); x.bezierCurveTo(gx + gl2 * 0.3, gy + R(-3, 3), gx + gl2 * 0.6, gy + R(-3, 3), gx + gl2, gy); x.stroke(); } x.fillStyle = 'rgba(255,190,160,0.28)'; x.fillRect(0, DY, W, 1.6);
  x.save(); x.globalCompositeOperation = 'lighter'; x.beginPath(); x.rect(0, DY, W, H); x.clip(); x.save(); x.translate(925, 752); x.scale(1, 0.26); P.glow(x, 0, 0, 430, '255,158,84', 0.5); P.glow(x, 0, 0, 230, '255,196,128', 0.42); x.restore(); x.restore();
  function sh(cx, cy, rx, ry) { x.save(); x.translate(cx, cy); x.scale(1, ry / rx); P.glow(x, 0, 0, rx * 1.25, '10,4,14', 0.95); x.restore(); }
  // platine : un vrai meuble en bois épais, plateau en alu, vinyle, bras avec contrepoids
  function el(cx, cy, a, c, f) { x.fillStyle = f; x.beginPath(); x.ellipse(cx, cy, a, c, 0, 0, 7); x.fill(); }
  function poly(p, f) { x.fillStyle = f; x.beginPath(); p.forEach(function (q) { x.lineTo(q[0], q[1]); }); x.closePath(); x.fill(); }
  var TX = 700, TY = 722, RX = TX - 34, bl = 142, br = 150, fl = 160, frr = 168, y0 = TY - 38, y1 = TY + 40, th = 34;
  sh(TX + 6, y1 + th + 6, 200, 20); [-1, 1].forEach(function (s) { x.fillStyle = '#120b12'; x.beginPath(); x.roundRect(TX + s * 132 - 16, y1 + th - 3, 32, 11, 4); x.fill(); x.fillStyle = 'rgba(255,200,150,0.25)'; x.fillRect(TX + s * 132 - 13, y1 + th - 1, 26, 1.4); });
  // façade en noyer, veinée, avec son bandeau et ses boutons
  poly([[TX - fl, y1], [TX + frr, y1], [TX + frr - 1, y1 + th], [TX - fl + 1, y1 + th]], lin(x, TX - fl, 0, TX + frr, 0, [[0, '#4a2822'], [0.45, '#7d4632'], [0.85, '#b8704a'], [1, '#9a5a3e']])); x.save(); x.beginPath(); x.rect(TX - fl, y1, fl + frr, th); x.clip(); for (gi = 0; gi < 46; gi++) { x.strokeStyle = gi % 3 ? 'rgba(48,18,12,' + R(0.14, 0.42).toFixed(2) + ')' : 'rgba(255,196,140,0.16)'; x.lineWidth = R(0.6, 1.7); var vy = y1 + R(0, th), vx = R(TX - 220, TX + 150); x.beginPath(); x.moveTo(vx, vy); x.bezierCurveTo(vx + 50, vy + R(-3, 3), vx + 100, vy + R(-3, 3), vx + R(120, 220), vy); x.stroke(); } x.fillStyle = lin(x, 0, y1, 0, y1 + th, [[0, 'rgba(255,220,180,0.25)'], [0.12, 'rgba(255,220,180,0)'], [0.75, 'rgba(20,6,10,0)'], [1, 'rgba(20,6,10,0.6)']]); x.fillRect(TX - fl, y1, fl + frr, th); x.restore();
  [[-128, 7.5], [-104, 7.5]].forEach(function (k) { el(TX + k[0], y1 + 18, k[1] + 1.5, k[1] + 1.5, 'rgba(20,8,10,0.6)'); el(TX + k[0], y1 + 17, k[1], k[1], lin(x, 0, y1 + 9, 0, y1 + 25, [[0, '#fbe6cc'], [0.5, '#b99c8c'], [1, '#5c4850']])); x.strokeStyle = '#3a2530'; x.lineWidth = 1.4; x.beginPath(); x.moveTo(TX + k[0], y1 + 17); x.lineTo(TX + k[0] + 3, y1 + 11); x.stroke(); }); P.glow(x, TX - 80, y1 + 17, 9, '255,120,90', 0.9); el(TX - 80, y1 + 17, 2, 2, '#ffd0b4');
  // le dessus
  poly([[TX - bl, y0], [TX + br, y0], [TX + frr, y1], [TX - fl, y1]], lin(x, TX - 150, 0, TX + 170, 0, [[0, '#2b2029'], [0.6, '#47333a'], [1, '#6e4c48']])); x.strokeStyle = 'rgba(255,214,176,0.6)'; x.lineWidth = 1.5; x.beginPath(); x.moveTo(TX - fl, y1); x.lineTo(TX + frr, y1); x.stroke(); x.strokeStyle = 'rgba(255,214,176,0.22)'; x.lineWidth = 1; x.beginPath(); x.moveTo(TX - fl, y1); x.lineTo(TX - bl, y0); x.lineTo(TX + br, y0); x.lineTo(TX + frr, y1); x.stroke();
  // plateau : une tranche en alu brossé avec ses repères, le feutre, puis le disque avec son épaisseur
  var PY = TY - 9; el(RX + 5, TY + 8, 114, 32, 'rgba(8,3,8,0.65)'); for (gi = 11; gi >= 0; gi--) el(RX, PY + gi, 110, 30, lin(x, RX - 110, 0, RX + 110, 0, [[0, '#4e444e'], [0.25, '#a7979a'], [0.4, '#6d6068'], [0.72, '#f1d6bd'], [0.85, '#b28f80'], [1, '#6a4f50']])); for (gi = 0; gi < 44; gi++) { var da = 0.06 + gi / 43 * 3.02; x.fillStyle = 'rgba(30,18,26,0.75)'; x.fillRect(RX + Math.cos(da) * 110 - 1.1 * Math.abs(Math.sin(da)), PY + 5.5 + Math.sin(da) * 30, 2.4 * Math.abs(Math.sin(da)) + 0.3, 2.6); }
  el(RX, PY, 110, 30, '#1b1318'); for (gi = 3; gi >= 0; gi--) el(RX, PY - 2 - (3 - gi), 105, 28.4, gi ? '#050306' : '#0f0b12'); var VY = PY - 5; x.strokeStyle = 'rgba(255,214,184,0.4)'; x.lineWidth = 1; x.beginPath(); x.ellipse(RX, VY, 104.6, 28.2, 0, 0.1, 1.5); x.stroke();
  for (gi = 0; gi < 30; gi++) { var gq = 0.36 + gi * 0.0208; x.strokeStyle = gi % 8 === 7 ? 'rgba(0,0,0,0.9)' : 'rgba(255,240,235,' + (gi % 2 ? 0.05 : 0.09) + ')'; x.lineWidth = gi % 8 === 7 ? 1.5 : 0.7; x.beginPath(); x.ellipse(RX, VY, 105 * gq, 28.4 * gq, 0, 0, 7); x.stroke(); }
  // reflets en éventail de la lampe sur les sillons
  var vin = P.off(230, 80), vx2 = vin[1]; vx2.translate(115, 40); vx2.scale(1, 0.27); [[-0.12, 0.55], [2.98, 0.32], [0.85, 0.14], [3.95, 0.12]].forEach(function (s) { for (var q = -12; q <= 12; q++) { vx2.fillStyle = 'rgba(255,206,160,' + (s[1] * 0.16 * Math.exp(-q * q / 40)).toFixed(3) + ')'; vx2.beginPath(); vx2.moveTo(0, 0); vx2.arc(0, 0, 103, s[0] + q * 0.026 - 0.05, s[0] + q * 0.026 + 0.05); vx2.fill(); } }); vx2.globalCompositeOperation = 'destination-out'; vx2.beginPath(); vx2.arc(0, 0, 37, 0, 7); vx2.fill(); P.blurCanvas(vin[0], 1.6 * P.dpr); x.drawImage(vin[0], RX - 115, VY - 40, 230, 80);
  // le bras est dessiné à part : il passe devant le disque qui tourne
  var armC = P.off(W, H), room0 = x; x = armC[1];
  var AX = TX + 116, AY = TY - 22; el(AX + 4, AY + 7, 23, 8, 'rgba(8,3,8,0.6)'); for (gi = 9; gi >= 0; gi--) el(AX, AY - 4 + gi, 19, 6.6, lin(x, AX - 19, 0, AX + 19, 0, [[0, '#4a3e48'], [0.6, '#cdb2a4'], [1, '#7c625e']])); el(AX, AY - 4, 19, 6.6, '#3b2f38'); for (gi = 10; gi >= 0; gi--) el(AX, AY - 13 + gi, 8.5, 3.2, lin(x, AX - 9, 0, AX + 9, 0, [[0, '#6a5a62'], [0.55, '#fbe4cd'], [1, '#8c726c']]));
  var hx = RX + 70, hy = VY + 13; x.lineCap = 'round'; x.lineJoin = 'round'; function arm(dy, w, c) { x.strokeStyle = c; x.lineWidth = w; x.beginPath(); x.moveTo(AX + 9, AY - 27 + dy); x.lineTo(AX - 3, AY - 8 + dy); x.quadraticCurveTo(AX - 12, AY + 14 + dy, hx + 14, hy - 6 + dy); x.stroke(); } x.save(); x.globalAlpha = 0.5; x.translate(4, 9); arm(0, 4, '#060207'); x.restore(); arm(0, 5, '#54464e'); arm(-0.7, 3.4, '#c9b1a6'); arm(-1.6, 1.2, '#fff2e0');
  x.save(); x.translate(AX + 11, AY - 30); x.rotate(-1.02); x.fillStyle = lin(x, 0, -8, 0, 8, [[0, '#f6dcc4'], [0.4, '#a08a88'], [1, '#3a2d36']]); x.beginPath(); x.roundRect(-9, -8, 19, 16, 3); x.fill(); x.fillStyle = 'rgba(30,18,26,0.55)'; x.fillRect(-3, -8, 1.6, 16); x.fillRect(2, -8, 1.6, 16); x.restore();
  x.save(); x.translate(hx + 8, hy - 5); x.rotate(2.72); x.fillStyle = '#17101a'; x.beginPath(); x.roundRect(-3, -5.5, 25, 11, 2.5); x.fill(); x.fillStyle = '#e0785a'; x.beginPath(); x.roundRect(9, -4, 11, 8, 1.6); x.fill(); x.fillStyle = 'rgba(255,240,225,0.6)'; x.fillRect(-1, 3, 21, 1.4); x.strokeStyle = '#cdb6aa'; x.lineWidth = 1.7; x.beginPath(); x.moveTo(5, -5); x.quadraticCurveTo(8, -12, 15, -12); x.stroke(); x.restore(); x.strokeStyle = '#efe0d0'; x.lineWidth = 1; x.beginPath(); x.moveTo(hx - 7, hy + 1); x.lineTo(hx - 8, hy + 5); x.stroke();
  // curseur de vitesse
  x.fillStyle = '#120b12'; x.beginPath(); x.roundRect(TX + 118, TY + 12, 30, 5, 2.5); x.fill(); x.fillStyle = '#f0d6be'; x.beginPath(); x.roundRect(TX + 130, TY + 9.5, 7, 9, 2); x.fill(); x = room0; armC = Q.crop(armC[0], TX + 10, TY - 80, 170, 120);
  // carnet relié : couverture, deux blocs de pages épais, tranche visible, marque-page
  sh(400, 794, 150, 15); x.save(); x.translate(398, 752); poly([[-134, 28], [134, 28], [138, 38], [-138, 38]], '#1f3c48'); poly([[-122, -22], [122, -22], [136, 30], [-136, 30]], lin(x, 0, -22, 0, 30, [[0, '#2f5766'], [1, '#3f7486']])); x.fillStyle = 'rgba(160,220,226,0.45)'; x.fillRect(-136, 28, 272, 1.4);
  [-1, 1].forEach(function (s) { // tranche avant du bloc, page par page
    for (var k = 0; k < 13; k++) { x.strokeStyle = k % 3 === 0 ? '#a98d86' : k % 2 ? '#e2cdbd' : '#f3e2d0'; x.lineWidth = 1.15; x.beginPath(); x.moveTo(s * 2, 27 - k * 0.35); x.quadraticCurveTo(s * 46, 30 - k * 1.75, s * (126 - k * 0.25), 27 - k * 1.05); x.stroke(); }
    poly([[s * 111, -22], [s * 114, -27], [s * 123, 15], [s * 126, 27]], s > 0 ? '#e8d2bf' : '#a58c8c'); for (k = 0; k < 4; k++) { x.strokeStyle = 'rgba(110,76,80,0.4)'; x.lineWidth = 0.7; x.beginPath(); x.moveTo(s * (111.6 + k * 0.7), -23 - k); x.lineTo(s * (125.6 - k * 0.7), 25 - k * 3); x.stroke(); }
    x.fillStyle = lin(x, 0, 0, s * 122, 0, [[0, '#9c7f80'], [0.07, '#d3b9ac'], [0.3, s > 0 ? '#fff1df' : '#eedccb'], [1, s > 0 ? '#ffe9d2' : '#d8c0b4']]); x.beginPath(); x.moveTo(0, -20); x.bezierCurveTo(s * 18, -38, s * 62, -36, s * 114, -27); x.lineTo(s * 123, 15); x.bezierCurveTo(s * 66, 5, s * 20, 6, 0, 25); x.closePath(); x.fill();
    x.lineCap = 'round'; for (k = 0; k < 6; k++) { var v = k / 6, a0 = s > 0 ? 17 : -112 - v * 5, len = s > 0 ? [88, 94, 70, 96, 82, 40][k] : [90, 84, 95, 88, 92, 60][k], yb = -25 + k * 6.4; x.strokeStyle = 'rgba(70,52,86,0.72)'; x.lineWidth = 1.15; x.beginPath(); for (var q = 0; q <= len; q += 0.8) { var px = a0 + q, u = Math.abs(px) / 120, cy = yb - 11 * Math.sin(Math.min(1, u * 1.25) * 2.2) + 8 * u; if (Math.sin(q * 0.33 + k * 5) + 0.35 * Math.sin(q * 0.83 + k) > 0.92) { x.moveTo(px + 1, cy); continue; } if (q) x.lineTo(px, cy + (Math.sin(q * 2.3 + k) * 0.8 + Math.sin(q * 1.13 + k * 3) * 0.6) - (Math.sin(q * 0.71 + k * 2) > 0.9 ? 2.6 : 0)); else x.moveTo(px, cy); } x.stroke(); } });
  x.strokeStyle = 'rgba(70,40,50,0.5)'; x.lineWidth = 1.6; x.beginPath(); x.moveTo(0, -20); x.lineTo(0, 25); x.stroke(); x.fillStyle = '#c9485a'; x.beginPath(); x.moveTo(-3, 22); x.lineTo(4, 22); x.lineTo(9, 50); x.lineTo(4, 46); x.lineTo(0, 51); x.fill(); x.fillStyle = 'rgba(255,200,190,0.35)'; x.fillRect(-2, 23, 2, 18);
  // le crayon, à six pans, posé en travers avec son ombre
  x.translate(20, 6); x.rotate(-0.3); x.fillStyle = 'rgba(60,30,44,0.35)'; x.beginPath(); x.roundRect(8, 3, 92, 6, 3); x.fill(); [['#a35e1c', 1.8, 2.6], ['#e59a3a', -0.6, 2.6], ['#ffcb7a', -2.6, 2.2]].forEach(function (f) { x.fillStyle = f[0]; x.fillRect(12, f[1], 72, f[2]); }); poly([[12, -2.6], [12, 4.4], [0, 1.2]], '#f3d9b4'); poly([[4, 0], [4, 2.2], [-0.5, 1.2]], '#3a2836'); x.fillStyle = lin(x, 0, -3, 0, 5, [[0, '#ffffff'], [0.5, '#b9a6a8'], [1, '#6b5660']]); x.fillRect(84, -2.8, 8, 7.4); x.fillStyle = lin(x, 0, -3, 0, 5, [[0, '#ff9fae'], [1, '#b34a62']]); x.beginPath(); x.roundRect(92, -2.8, 9, 7.4, 3); x.fill(); x.restore();
  // lampe d'architecte, allumée
  sh(1066, 758, 60, 9); el(1062, 750, 40, 10, '#1b121d'); el(1062, 746, 38, 9, lin(x, 1024, 0, 1100, 0, [[0, '#e8a868'], [1, '#5a3440']])); [['#1b121d', 8], ['#c98a62', 4.6], ['#ffd9a8', 1.3]].forEach(function (s) { x.strokeStyle = s[0]; x.lineWidth = s[1]; x.beginPath(); x.moveTo(1066, 744); x.lineTo(1102, 660); x.lineTo(1022, 598); x.stroke(); }); el(1102, 660, 6.5, 6.5, '#e8a868'); x.save(); x.translate(1014, 606); x.rotate(0.5); x.fillStyle = lin(x, -44, 0, 44, 0, [[0, '#f0956c'], [0.5, '#d86a58'], [1, '#7c343f']]); x.beginPath(); x.moveTo(-14, -26); x.quadraticCurveTo(0, -33, 14, -26); x.quadraticCurveTo(34, -10, 44, 22); x.lineTo(-44, 22); x.quadraticCurveTo(-34, -10, -14, -26); x.fill(); el(0, 22, 44, 9, '#8e3f3c'); el(0, 22, 41, 7.6, lin(x, -41, 0, 41, 0, [[0, '#ffb878'], [0.5, '#ffe6b4'], [1, '#f59a62']])); el(0, 23, 15, 4.6, '#fffaf0'); x.strokeStyle = 'rgba(255,224,190,0.55)'; x.lineWidth = 2; x.beginPath(); x.moveTo(-34, 6); x.quadraticCurveTo(-26, -16, -12, -24); x.stroke(); x.fillStyle = '#3a2028'; x.beginPath(); x.roundRect(-8, -36, 16, 9, 3); x.fill(); x.restore();
  P.grain(x, 0.04);
  // la lumière de la lampe : douce, sans bord, plus forte près de l'ampoule, et sa flaque sur le bois
  var beam = P.off(W, H, P.dpr / 2), be = beam[1]; for (gi = 0; gi < 9; gi++) { var sp = 0.35 + gi * 0.13; be.fillStyle = lin(be, 1002, 628, 925, 770, [[0, 'rgba(255,198,130,0.05)'], [0.55, 'rgba(255,178,104,0.026)'], [1, 'rgba(255,170,96,0)']]); be.beginPath(); be.moveTo(1004 - 34 * sp, 624 - 17 * sp); be.lineTo(1004 + 34 * sp, 624 + 17 * sp); be.lineTo(925 + 190 * sp, 800); be.lineTo(925 - 235 * sp, 800); be.closePath(); be.fill(); } P.blurCanvas(beam[0], 16 * P.dpr / 2);
  // le chat, endormi sur le rebord : corps en boule, queue qui bat doucement
  function cat(x, X, Y, t) { var br = 1 + 0.018 * Math.sin(t * 1.25), tw = Math.sin(t * 0.8) * 0.5 + Math.sin(t * 2.1) * 0.2; x.save(); x.translate(X, Y);
    x.fillStyle = 'rgba(8,4,14,0.45)'; x.beginPath(); x.ellipse(4, 1, 74, 6, 0, 0, 7); x.fill();
    x.strokeStyle = '#d98a52'; x.lineWidth = 13; x.lineCap = 'round'; x.beginPath(); x.moveTo(54, -9); x.bezierCurveTo(82, -4, 84, 22 + tw * 5, 70 + tw * 14, 44); x.stroke(); x.strokeStyle = '#f4d9b8'; x.beginPath(); x.moveTo(72 + tw * 13, 38); x.lineTo(70 + tw * 14, 44); x.stroke();
    x.save(); x.scale(1, br); var c = lin(x, 0, -58, 0, 0, [[0, '#e59a5e'], [1, '#a85f3c']]); x.fillStyle = c; x.beginPath(); x.moveTo(-58, 0); x.bezierCurveTo(-72, -30, -34, -60, 8, -58); x.bezierCurveTo(52, -56, 74, -26, 62, 0); x.closePath(); x.fill(); x.strokeStyle = 'rgba(130,64,34,0.75)'; x.lineWidth = 5; [[-2, -57, 4, -38], [16, -57, 22, -36], [33, -51, 38, -31], [47, -41, 50, -24]].forEach(function (s) { x.beginPath(); x.moveTo(s[0], s[1]); x.quadraticCurveTo(s[0] + 7, s[1] + 8, s[2], s[3]); x.stroke(); }); x.strokeStyle = 'rgba(255,196,150,0.55)'; x.lineWidth = 2; x.beginPath(); x.moveTo(-40, -44); x.bezierCurveTo(-16, -60, 30, -62, 56, -34); x.stroke(); x.restore();
    x.fillStyle = '#dc8f55'; x.beginPath(); x.moveTo(-74, -30); x.lineTo(-73, -50); x.lineTo(-57, -40); x.lineTo(-45, -41); x.lineTo(-31, -52); x.lineTo(-29, -30); x.fill(); x.beginPath(); x.ellipse(-51, -21, 26, 20, 0, 0, 7); x.fill(); x.fillStyle = '#c0705a'; x.beginPath(); x.moveTo(-70, -36); x.lineTo(-69, -44); x.lineTo(-62, -39); x.fill(); x.beginPath(); x.moveTo(-34, -36); x.lineTo(-34, -45); x.lineTo(-42, -39); x.fill(); x.fillStyle = '#f4d9b8'; x.beginPath(); x.ellipse(-51, -12, 13, 8.5, 0, 0, 7); x.fill(); x.fillStyle = '#7a3a34'; x.beginPath(); x.moveTo(-54, -17); x.lineTo(-48, -17); x.lineTo(-51, -13.5); x.fill();
    x.strokeStyle = '#5a2c24'; x.lineWidth = 1.8; [[-62, -22], [-40, -22]].forEach(function (e) { x.beginPath(); x.arc(e[0], e[1] - 2, 5, 0.35, 2.8); x.stroke(); }); x.lineWidth = 1.2; x.beginPath(); x.arc(-54, -11.5, 3, 0, 2.6); x.moveTo(-45, -11.5); x.arc(-48, -11.5, 3, 0.5, 3.1); x.stroke(); x.strokeStyle = 'rgba(255,240,225,0.6)'; x.lineWidth = 0.9; [-1, 1].forEach(function (s) { [0, 5].forEach(function (d) { x.beginPath(); x.moveTo(-51 + s * 14, -13 + d); x.lineTo(-51 + s * 36, -16 + d * 1.7); x.stroke(); }); }); x.strokeStyle = 'rgba(130,64,34,0.7)'; x.lineWidth = 3; x.beginPath(); x.moveTo(-56, -40); x.lineTo(-55, -33); x.moveTo(-50, -41); x.lineTo(-50, -32); x.moveTo(-44, -40); x.lineTo(-45, -33); x.stroke(); x.fillStyle = '#e59a5e'; x.beginPath(); x.ellipse(-26, -4, 17, 6, 0, 0, 7); x.fill(); x.fillStyle = '#f4d9b8'; x.beginPath(); x.ellipse(-38, -4, 7, 5, 0, 0, 7); x.fill(); x.restore(); }
  // sur le rebord : une pile de livres et une tasse qui fume ; dans la pièce, un bureau et sa lampe
  (function () { [[560, 98, '#7d4a68', 15], [566, 88, '#3f6b78', 13], [558, 92, '#c98a5a', 12]].reduce(function (y, b) { y -= b[3]; rect(x, b[0], y, b[1], b[3], b[2]); rect(x, b[0] + 4, y + 2.5, b[1] - 8, 1.6, 'rgba(255,230,210,0.35)'); rect(x, b[0] + b[1] - 12, y, 4, b[3], 'rgba(255,230,210,0.4)'); return y; }, SILL);
    x.fillStyle = '#c9a7a0'; x.beginPath(); x.moveTo(684, SILL - 30); x.lineTo(716, SILL - 30); x.quadraticCurveTo(716, SILL, 706, SILL); x.lineTo(694, SILL); x.quadraticCurveTo(684, SILL, 684, SILL - 30); x.fill(); x.strokeStyle = '#c9a7a0'; x.lineWidth = 4; x.beginPath(); x.arc(718, SILL - 18, 7, -1.5, 1.5); x.stroke(); x.fillStyle = '#6a4038'; x.beginPath(); x.ellipse(700, SILL - 30, 15, 2.6, 0, 0, 7); x.fill(); })();
  // guirlande lumineuse le long du haut de la fenêtre
  var bulbs = []; (function () { x.strokeStyle = '#0d0914'; x.lineWidth = 1.6; [[200, 470], [470, 975], [975, 1350]].forEach(function (s, z) { x.beginPath(); for (var u = 0; u <= 1.001; u += 0.05) { var px = s[0] + (s[1] - s[0]) * u, py = 52 + Math.sin(u * Math.PI) * 34; if (u) x.lineTo(px, py); else x.moveTo(px, py); } x.stroke(); var n = Math.round((s[1] - s[0]) / 46); for (var k = 1; k < n; k++) { u = k / n; bulbs.push([s[0] + (s[1] - s[0]) * u, 58 + Math.sin(u * Math.PI) * 34, R(0, 6.3), k % 3]); } }); })();
  var bulb = P.off(60, 60); P.glow(bulb[1], 30, 30, 30, '255,190,120', 0.6); bulb[1].fillStyle = '#ffe6bd'; bulb[1].beginPath(); bulb[1].ellipse(30, 30, 3.4, 4.8, 0, 0, 7); bulb[1].fill();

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
    flick.forEach(function (f) { if (Math.sin(t * 0.11 + f[5]) < -0.2) { g.fillStyle = '#231932'; g.fillRect(f[0], f[1], f[2], f[3]); } });
    g.save(); g.beginPath(); g.rect(WX, WY, WW, WH); g.clip();
    g.strokeStyle = 'rgba(220,200,255,1)'; g.lineWidth = 1;
    rain.forEach(function (d) { d.y += d.v * dt; d.x -= d.v * dt * 0.1; if (d.y > SILL) { d.y = WY - 20; d.x = R(WX, WX + WW + 80); } g.globalAlpha = d.a; g.beginPath(); g.moveTo(d.x, d.y); g.lineTo(d.x + d.l * 0.1, d.y - d.l); g.stroke(); });
    g.globalAlpha = 1;
    g.save(); g.globalCompositeOperation = 'lighter'; g.globalAlpha = 0.85 + 0.15 * Math.sin(t * 0.5); g.drawImage(bok, 0, 0, W, H); g.restore(); g.drawImage(glass[0], 0, 0, W, H);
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
    cat(g, 352, SILL + 3, t);
    // le disque tourne : l'étiquette et un reflet qui ondule ; le cône de la lampe ; quelques notes s'envolent
    var ga = t * 3.49; g.save(); g.translate(RX, VY + Math.sin(ga) * 0.25); g.scale(1, 0.27); g.save(); g.rotate(ga); g.fillStyle = '#d9694c'; g.beginPath(); g.arc(0, 0, 35, 0, 7); g.fill(); g.fillStyle = '#f3c98a'; g.beginPath(); g.arc(0, 0, 35, 0.15, 2.99); g.fill(); g.strokeStyle = 'rgba(80,24,30,0.55)'; g.lineWidth = 1; g.beginPath(); g.arc(0, 0, 32, 0, 7); g.arc(0, 0, 16, 0, 7); g.stroke(); g.fillStyle = 'rgba(66,22,34,0.85)'; g.fillRect(-20, -23, 40, 5); g.fillRect(-13, -14, 26, 3); g.fillRect(-22, 13, 18, 2.6); g.fillRect(4, 13, 18, 2.6); g.fillRect(-12, 20, 24, 2.6); g.restore();
    // la fine poussière du disque accroche la lumière à chaque tour
    g.strokeStyle = 'rgba(255,220,186,0.2)'; g.lineWidth = 1.6; for (var gv = 0; gv < 5; gv++) { var gr2 = 48 + gv * 12, ga2 = ga + gv * 1.7; g.globalAlpha = 0.35 + 0.65 * Math.max(0, Math.cos(ga2)); g.beginPath(); g.arc(0, 0, gr2, ga2, ga2 + 0.34); g.stroke(); } g.globalAlpha = 1; g.restore(); g.fillStyle = '#cdb6aa'; g.fillRect(RX - 1.6, VY - 7, 3.2, 7); g.fillStyle = '#fff2e0'; g.beginPath(); g.ellipse(RX, VY - 7, 1.6, 0.8, 0, 0, 7); g.fill();
    g.save(); g.translate(0, Math.sin(ga) * 0.3); g.drawImage(armC.im, armC.x, armC.y, armC.w, armC.h); g.restore();
    g.save(); g.globalCompositeOperation = 'lighter'; g.drawImage(beam[0], 0, 0, W, H); P.glow(g, 1000, 630, 150, '255,180,104', 0.2); P.glow(g, 1002, 628, 46, '255,220,160', 0.4); g.restore();
    for (var nn = 0; nn < 4; nn++) { var nu = (t * 0.085 + nn / 4) % 1, na = Math.sin(nu * Math.PI) * 0.6, nx = RX - 40 + nn * 26 + Math.sin(nu * 7 + nn * 2) * 16, ny = 690 - nu * 140; g.save(); g.translate(nx, ny); g.rotate(Math.sin(nu * 6 + nn) * 0.25); g.globalAlpha = na; g.fillStyle = g.strokeStyle = nn % 2 ? '#ffc9a0' : '#f3a6c4'; g.lineWidth = 1.8; g.beginPath(); g.ellipse(0, 0, 4.6, 3.4, -0.35, 0, 7); g.fill(); g.beginPath(); g.moveTo(4.2, -1); g.lineTo(4.2, -17); if (nn % 2) g.quadraticCurveTo(12, -13, 10, -6); else { g.lineTo(16, -20); g.lineTo(16, -4); } g.stroke(); if (!(nn % 2)) { g.beginPath(); g.ellipse(11.8, -3, 4.6, 3.4, -0.35, 0, 7); g.fill(); } g.restore(); }
    for (var v = 0; v < 6; v++) { var u = (t * 0.17 + v / 6) % 1; P.glow(g, 700 + Math.sin(u * 5 + v) * 6, SILL - 36 - u * 60, 6 + u * 14, '236,214,240', (0.16 * Math.sin(u * Math.PI)).toFixed(3)); }
    g.save(); g.globalCompositeOperation = 'lighter'; bulbs.forEach(function (b) { g.globalAlpha = 0.7 + 0.3 * Math.sin(t * 0.8 + b[2]); g.drawImage(bulb[0], b[0] - 30, b[1] - 30, 60, 60); }); g.restore();
  }
  return { frame: frame, fps: 60 };
}
