// Chocolat : dimanche soir, cocooning. Illustration en aplats (une ombre, une lumière par objet).
// Tasse de chocolat chaud avec chantilly (le chocolat reste visible), M peint au pinceau, assiette de
// brioche perdue, calendrier mural sans chiffres où le 7e jour est entouré. La lampe chauffe la gauche,
// un rayon de lune entre par une fenêtre hors champ et traverse la pièce jusqu'à la table.
// Animé, léger : vapeur, poussière qui flotte dans le rayon de lune, lampe qui respire à peine.
function ChocolatScene(cv, mk) {
  var P = Prelude(cv, mk, 41), W = P.W, H = P.H, g = P.g, R = P.R, rnd = P.rnd, lin = P.lin, rad = P.rad, dpr = P.dpr;
  var TOP = 540;
  var bg = P.off(W, H), b = bg[1];
  function poly(x, pts, col) { x.fillStyle = col; x.beginPath(); pts.forEach(function (p, i) { if (i) x.lineTo(p[0], p[1]); else x.moveTo(p[0], p[1]); }); x.closePath(); x.fill(); }

  // ---------------------------------------------------------------- mur et table, en aplats
  b.fillStyle = '#34201a'; b.fillRect(0, 0, W, TOP);
  b.fillStyle = '#2c1b15'; b.fillRect(0, TOP - 26, W, 26);                  // plinthe
  b.fillStyle = '#6a3e24'; b.fillRect(0, TOP, W, H - TOP);                   // plateau
  b.fillStyle = '#7a4a2c'; b.fillRect(0, TOP, W, 5);
  b.strokeStyle = 'rgba(40,18,8,0.22)'; b.lineWidth = 2;
  [596, 660, 742].forEach(function (y) { b.beginPath(); b.moveTo(0, y); b.lineTo(W, y); b.stroke(); });   // lames
  // lumière chaude de la lampe hors champ à gauche (large, douce)
  b.save(); b.translate(40, 320); b.scale(1.25, 1); b.fillStyle = rad(b, 0, 0, 0, 640, [[0, 'rgba(255,165,85,0.34)'], [0.45, 'rgba(255,150,75,0.16)'], [1, 'rgba(255,140,70,0)']]); b.fillRect(-700, -700, 1400, 1400); b.restore();

  // ---------------------------------------------------------------- rayon de lune : la fenêtre (hors champ, en haut à droite)
  // se projette sur le mur puis sur la table, avec l'ombre du croisillon
  function beamPatch(x, cx, cy, w, h, skew, col) {   // tache de fenêtre à 4 carreaux, parallélogramme
    var gap = 9;
    [[0, 0], [1, 0], [0, 1], [1, 1]].forEach(function (q) {
      var x0 = cx + q[0] * (w / 2 + gap / 2) + q[1] * skew * (h / 2 + gap / 2), y0 = cy + q[1] * (h / 2 + gap / 2), pw = w / 2 - gap / 2, ph = h / 2 - gap / 2;
      poly(x, [[x0, y0], [x0 + pw, y0], [x0 + pw + skew * ph, y0 + ph], [x0 + skew * ph, y0 + ph]], col);
    });
  }
  b.save(); b.globalCompositeOperation = 'screen';
  b.drawImage(P.soft(3, function (x) {
    beamPatch(x, 1080, 60, 300, 330, -0.55, 'rgba(120,140,200,0.22)');      // sur le mur
    beamPatch(x, 700, TOP + 30, 420, 170, -1.1, 'rgba(130,150,210,0.26)');  // sur la table
  }), 0, 0, W, H);
  b.restore();

  // ---------------------------------------------------------------- calendrier mural (sans chiffres)
  (function () {
    var x = b, L = 196, T0 = 168, CW = 168, CH = 196;
    x.fillStyle = '#1e120d'; x.beginPath(); x.arc(L + CW / 2, T0 - 34, 3.5, 0, 7); x.fill();       // clou
    x.strokeStyle = '#1e120d'; x.lineWidth = 1.6; x.beginPath(); x.moveTo(L + 30, T0); x.lineTo(L + CW / 2, T0 - 33); x.lineTo(L + CW - 30, T0); x.stroke();
    x.fillStyle = 'rgba(15,6,3,0.35)'; x.fillRect(L + 6, T0 + 6, CW, CH);                              // ombre portée nette
    x.fillStyle = '#efe0c8'; x.fillRect(L, T0, CW, CH);
    x.fillStyle = '#e2cfb2'; x.fillRect(L + CW - 22, T0, 22, CH);                                       // ombre côté droit
    x.fillStyle = '#8a4523'; x.fillRect(L, T0, CW, 34);
    x.fillStyle = '#743a1d'; x.fillRect(L + CW - 22, T0, 22, 34);
    var gx = L + 14, gy = T0 + 52, cw = 20.5, ch = 26;
    for (var c = 0; c < 7; c++) { x.fillStyle = c === 6 ? '#8a4523' : '#a48a70'; x.fillRect(gx + c * cw + 4, gy, 11, 3); }
    for (var r = 0; r < 5; r++) for (c = 0; c < 7; c++) {
      if (r === 0 && c < 3) continue;
      var cx = gx + c * cw + 9.5, cy = gy + 22 + r * ch;
      var past = r === 0 || (r === 1 && c < 6);
      if (past) { x.strokeStyle = '#8f7258'; x.lineWidth = 1.5; x.beginPath(); x.moveTo(cx - 4, cy - 4); x.lineTo(cx + 4, cy + 4); x.moveTo(cx + 4, cy - 4); x.lineTo(cx - 4, cy + 4); x.stroke(); }
      else { x.fillStyle = '#c9b294'; x.fillRect(cx - 1.5, cy - 1.5, 3, 3); }
    }
    var tx = gx + 6 * cw + 9.5, ty = gy + 22 + ch;     // aujourd'hui : 7e jour, entouré au feutre
    x.strokeStyle = '#b8352a'; x.lineWidth = 2.4; x.lineCap = 'round'; x.beginPath();
    for (var u = 0; u <= 1.12; u += 0.02) { var an = -2.4 + u * Math.PI * 2, rr = 11.5 + u * 2; var px = tx + Math.cos(an) * rr * 1.1, py = ty + Math.sin(an) * rr * 0.92; if (u) x.lineTo(px, py); else x.moveTo(px, py); }
    x.stroke();
  })();

  // ---------------------------------------------------------------- ombres de contact (nettes, un peu adoucies)
  b.drawImage(P.soft(4, function (x) {
    x.fillStyle = 'rgba(30,12,4,0.45)';
    x.beginPath(); x.ellipse(1250, 690, 150, 30, 0, 0, 7); x.fill();
    x.beginPath(); x.ellipse(990, 716, 174, 34, 0, 0, 7); x.fill();
    x.beginPath(); x.ellipse(500, 732, 250, 56, 0, 0, 7); x.fill();
  }), 0, 0, W, H);

  // ---------------------------------------------------------------- assiette et brioche perdue
  (function () {
    var x = b, cx = 492, cy = 712;
    x.fillStyle = '#cdbba2'; x.beginPath(); x.ellipse(cx, cy + 6, 246, 66, 0, 0, 7); x.fill();
    x.fillStyle = '#efe4d2'; x.beginPath(); x.ellipse(cx, cy, 246, 64, 0, 0, 7); x.fill();
    x.fillStyle = '#e3d5bf'; x.beginPath(); x.ellipse(cx, cy + 2, 176, 44, 0, 0, 7); x.fill();
    x.fillStyle = '#f6eee0'; x.beginPath(); x.ellipse(cx - 40, cy - 34, 150, 18, 0, Math.PI, Math.PI * 1.6); x.lineTo(cx - 40, cy - 34); x.fill();
    // tranche de brioche épaisse, posée à plat : dessus doré marbré de caramel, tranche dorée, bord bien cuit
    var tops = [];
    function rr(w, d) { var r = 30; x.beginPath(); x.moveTo(-w / 2 + r, -d / 2); x.lineTo(w / 2 - r, -d / 2); x.quadraticCurveTo(w / 2, -d / 2, w / 2, -d / 2 + r); x.lineTo(w / 2, d / 2 - r); x.quadraticCurveTo(w / 2, d / 2, w / 2 - r, d / 2); x.lineTo(-w / 2 + r, d / 2); x.quadraticCurveTo(-w / 2, d / 2, -w / 2, d / 2 - r); x.lineTo(-w / 2, -d / 2 + r); x.quadraticCurveTo(-w / 2, -d / 2, -w / 2 + r, -d / 2); x.closePath(); }
    function slice(sx, sy, rot, w, d) {
      var T = 26;
      function at(dy) { x.save(); x.translate(sx, sy + dy); x.scale(1, 0.5); x.rotate(rot); }
      at(T); rr(w, d); x.fillStyle = '#7e3d14'; x.fill(); x.restore();
      for (var k = T - 3; k >= 2; k -= 2) { at(k); rr(w, d); x.fillStyle = k > T - 8 ? '#b86e2c' : '#d99848'; x.fill(); x.restore(); }
      at(0); rr(w, d); x.fillStyle = '#8f4a1a'; x.fill();
      rr(w - 10, d - 10); x.fillStyle = '#e9aa55'; x.fill();
      x.save(); rr(w - 10, d - 10); x.clip();
      var rs = sx * 0.37;   // marbrures caramélisées, toujours les mêmes pour une tranche
      for (var j = 0; j < 9; j++) { var px = Math.sin(rs + j * 2.1) * w * 0.35, py = Math.cos(rs * 1.3 + j * 1.7) * d * 0.32, r0 = 10 + (j % 3) * 7;
        x.fillStyle = j % 2 ? 'rgba(190,108,40,0.55)' : 'rgba(160,80,25,0.4)'; x.beginPath(); x.ellipse(px, py, r0 * 1.4, r0, j, 0, 7); x.fill(); }
      x.fillStyle = 'rgba(255,240,200,0.35)'; x.beginPath(); x.ellipse(-w * 0.18, -d * 0.2, w * 0.28, d * 0.12, -0.2, 0, 7); x.fill();   // brillance
      x.restore();
      x.restore();
      tops.push([sx, sy, rot, w, d]);
    }
    // dressage : deux tranches côte à côte, deux en croix par-dessus, la pile centrée dans l'assiette
    var TX = 494, TY = 640;
    slice(436, 694, -0.16, 150, 128);
    slice(552, 698, 0.2, 150, 128);
    slice(492, 668, 0.06, 176, 136);
    slice(TX, TY, -0.1, 168, 130);
    // caramel en zigzag sur toute la pile, puis une nappe sur le dessus qui coule sur l'avant
    x.strokeStyle = '#a8561a'; x.lineWidth = 4.5; x.lineCap = 'round'; x.lineJoin = 'round';
    x.beginPath(); x.moveTo(TX - 70, TY - 14); x.lineTo(TX - 40, TY + 10); x.lineTo(TX - 14, TY - 16); x.lineTo(TX + 14, TY + 12); x.lineTo(TX + 40, TY - 14); x.lineTo(TX + 66, TY + 8); x.stroke();
    x.fillStyle = '#a8561a'; x.beginPath();
    for (var j2 = 0; j2 <= 40; j2++) { var a2 = j2 / 40 * 6.283, r2 = 1 + Math.sin(a2 * 4 + 1) * 0.12 + Math.sin(a2 * 9) * 0.06; x.lineTo(TX + 6 + Math.cos(a2) * 40 * r2, TY + 8 + Math.sin(a2) * 11 * r2); }
    x.fill();
    [[TX - 16, 24], [TX + 24, 36], [TX + 52, 18]].forEach(function (d) { x.beginPath(); x.moveTo(d[0] - 6, TY + 30); x.lineTo(d[0] - 4, TY + 34 + d[1]); x.arc(d[0], TY + 34 + d[1], 4.5, Math.PI, 0, true); x.lineTo(d[0] + 6, TY + 30); x.closePath(); x.fill(); });
    x.strokeStyle = 'rgba(255,214,150,0.7)'; x.lineWidth = 1.6; x.beginPath(); x.moveTo(TX - 66, TY - 16); x.lineTo(TX - 40, TY + 6); x.lineTo(TX - 16, TY - 18); x.stroke();
    x.fillStyle = 'rgba(255,214,150,0.6)'; x.beginPath(); x.ellipse(TX - 6, TY + 4, 16, 3.5, -0.1, 0, 7); x.fill();
    // sucre glace : sur le dessus et un voile léger sur le marli de l'assiette
    x.save(); x.translate(TX, TY); x.scale(1, 0.5); x.rotate(-0.1); rr(158, 120); x.clip();
    for (var k2 = 0; k2 < 300; k2++) { var ang = R(0, 6.3), rad0 = Math.sqrt(rnd()) * 85; x.fillStyle = 'rgba(255,251,244,' + R(0.55, 0.95).toFixed(2) + ')'; x.fillRect(Math.cos(ang) * rad0, Math.sin(ang) * rad0 * 0.8, 2.2, 2.2); }
    x.restore();
    for (k2 = 0; k2 < 140; k2++) { var a3 = R(Math.PI * 0.05, Math.PI * 0.95) * (rnd() < 0.5 ? 1 : -1), r3 = R(200, 236); x.fillStyle = 'rgba(255,251,244,' + R(0.4, 0.8).toFixed(2) + ')'; x.fillRect(492 + Math.cos(a3) * r3, 712 + Math.sin(a3) * r3 * 0.26, 1.8, 1.8); }
    // noisette de beurre qui fond, sur le dessus
    x.fillStyle = '#f3d77a'; x.beginPath(); x.ellipse(TX - 30, TY - 6, 22, 8, 0.1, 0, 7); x.fill();
    x.fillStyle = '#fbe9a6'; x.beginPath(); x.moveTo(TX - 42, TY - 15); x.lineTo(TX - 18, TY - 17); x.lineTo(TX - 14, TY - 8); x.lineTo(TX - 38, TY - 6); x.closePath(); x.fill();
    x.fillStyle = '#e2bf5c'; x.beginPath(); x.moveTo(TX - 38, TY - 6); x.lineTo(TX - 14, TY - 8); x.lineTo(TX - 14, TY - 3); x.lineTo(TX - 37, TY - 1); x.closePath(); x.fill();
    // fruits : une couronne sur le dessus, quelques-uns autour de la pile
    function rasp(px, py, r) { x.fillStyle = '#9e2236'; x.beginPath(); x.arc(px, py, r, 0, 7); x.fill();
      for (var k = 0; k < 6; k++) { var a = k / 6 * 6.28 + 0.4; x.fillStyle = '#c33a4e'; x.beginPath(); x.arc(px + Math.cos(a) * r * 0.5, py + Math.sin(a) * r * 0.5 - 1, r * 0.3, 0, 7); x.fill(); }
      x.fillStyle = '#e8798a'; x.beginPath(); x.arc(px - r * 0.35, py - r * 0.45, r * 0.18, 0, 7); x.fill(); }
    function blue(px, py, r) { x.fillStyle = '#2f2c52'; x.beginPath(); x.arc(px, py, r, 0, 7); x.fill(); x.fillStyle = '#5a5a86'; x.beginPath(); x.arc(px - r * 0.3, py - r * 0.35, r * 0.3, 0, 7); x.fill(); }
    function straw(px, py, r, rot) { x.save(); x.translate(px, py); x.rotate(rot);
      x.fillStyle = '#c42b3a'; x.beginPath(); x.moveTo(0, r); x.bezierCurveTo(-r * 1.1, r * 0.2, -r * 0.9, -r, 0, -r * 0.8); x.bezierCurveTo(r * 0.9, -r, r * 1.1, r * 0.2, 0, r); x.fill();
      x.fillStyle = '#f4c6c4'; x.beginPath(); x.moveTo(0, r * 0.6); x.bezierCurveTo(-r * 0.55, r * 0.1, -r * 0.45, -r * 0.6, 0, -r * 0.5); x.bezierCurveTo(r * 0.45, -r * 0.6, r * 0.55, r * 0.1, 0, r * 0.6); x.fill();
      x.fillStyle = '#5c8a46'; x.beginPath(); x.ellipse(0, -r * 0.85, r * 0.45, r * 0.15, 0, 0, 7); x.fill();
      x.restore(); }
    straw(TX + 30, TY - 12, 13, 0.3); rasp(TX + 50, TY - 4, 8.5); blue(TX + 14, TY - 18, 6); rasp(TX + 2, TY - 20, 8); blue(TX + 42, TY - 22, 5.5);
    straw(332, 718, 14, -0.5); rasp(352, 738, 9); blue(338, 744, 6.5);
    straw(650, 728, 14, 0.5); rasp(628, 748, 9); blue(664, 748, 6.5); rasp(676, 714, 8);
    // menthe
    x.fillStyle = '#5c8a46'; x.beginPath(); x.ellipse(TX + 18, TY - 30, 13, 5, -0.6, 0, 7); x.fill(); x.fillStyle = '#6f9e56'; x.beginPath(); x.ellipse(TX + 32, TY - 32, 11, 4.5, 0.4, 0, 7); x.fill();
  })();

  // ---------------------------------------------------------------- deux tasses sur leurs soucoupes : M et G
  var RX = 104, RY = 26;
  function mug(MX, RIM, sc, letter, seed) {
    var x = b; x.save(); x.translate(MX, RIM); x.scale(sc, sc);
    // soucoupe : la tasse est posée dans le creux
    x.fillStyle = '#cdbba2'; x.beginPath(); x.ellipse(0, 212, 170, 40, 0, 0, 7); x.fill();
    x.fillStyle = '#efe4d2'; x.beginPath(); x.ellipse(0, 206, 170, 38, 0, 0, 7); x.fill();
    x.fillStyle = '#dccbb2'; x.beginPath(); x.ellipse(0, 206, 106, 22, 0, 0, 7); x.fill();
    x.fillStyle = 'rgba(70,40,20,0.3)'; x.beginPath(); x.ellipse(8, 208, 94, 16, 0, 0, 7); x.fill();
    // corps : fond arrondi en perspective
    function body() { x.beginPath(); x.moveTo(-RX, 0); x.lineTo(-90, 192); x.ellipse(0, 192, 90, 20, 0, Math.PI, 0, true); x.lineTo(RX, 0); x.ellipse(0, 0, RX, RY, 0, 0, Math.PI); x.closePath(); }
    body(); x.fillStyle = '#f2e5cf'; x.fill();
    x.save(); body(); x.clip();
    x.fillStyle = '#ddc8a8'; x.beginPath(); x.moveTo(38, 0); x.bezierCurveTo(58, 80, 56, 150, 40, 230); x.lineTo(RX + 10, 230); x.lineTo(RX + 10, 0); x.fill();
    x.fillStyle = '#fbf3e4'; x.fillRect(-RX + 20, 26, 10, 150);
    x.fillStyle = 'rgba(150,175,235,0.55)'; x.fillRect(RX - 12, 20, 5, 170);
    x.save(); x.translate(-12, 112); x.rotate(letter === 'M' ? -0.05 : 0.04);
    x.font = '104px ' + ((mk.fonts && mk.fonts.brush) || 'cursive'); x.textAlign = 'center'; x.textBaseline = 'middle';
    x.fillStyle = '#8a4523'; x.fillText(letter, 0, 0);
    x.restore();
    x.restore();
    // anse : une seule forme pleine, avec des attaches évasées qui se fondent dans le flanc à l'ombre
    var hx = RX + 26, hy = 96;
    x.beginPath(); x.moveTo(RX - 20, 18); x.quadraticCurveTo(RX - 4, 30, hx + Math.cos(-1.3) * 44, hy + Math.sin(-1.3) * 62);
    x.ellipse(hx, hy, 44, 62, 0, -1.3, 1.3);
    x.quadraticCurveTo(RX - 4, 168, RX - 20, 178); x.lineTo(RX - 18, 150);
    x.quadraticCurveTo(RX + 2, 150, hx + Math.cos(1.15) * 22, hy + Math.sin(1.15) * 38);
    x.ellipse(hx, hy, 22, 38, 0, 1.15, -1.15, true);
    x.quadraticCurveTo(RX + 2, 44, RX - 18, 44); x.closePath();
    x.fillStyle = '#ddc8a8'; x.fill();
    x.strokeStyle = '#efe2cb'; x.lineWidth = 5; x.lineCap = 'round'; x.beginPath(); x.ellipse(hx, hy, 38, 56, 0, -1.0, 0.5); x.stroke();
    x.strokeStyle = 'rgba(120,85,55,0.35)'; x.lineWidth = 2; x.beginPath(); x.ellipse(hx, hy, 23, 39, 0, -1.0, 1.0); x.stroke();
    // bord, intérieur, chocolat
    x.fillStyle = '#f7ecda'; x.beginPath(); x.ellipse(0, 0, RX, RY, 0, 0, 7); x.fill();
    x.fillStyle = '#d8c3a2'; x.beginPath(); x.ellipse(0, 1, RX - 7, RY - 5, 0, 0, 7); x.fill();
    x.fillStyle = '#4a2313'; x.beginPath(); x.ellipse(0, 4, RX - 9, RY - 8, 0, 0, 7); x.fill();
    // chantilly qui fond : une flaque irrégulière, un reste de dôme, des volutes qui se mélangent au chocolat
    var rs = seed;
    function wob(cx, cy, rx, ry, k) { x.beginPath(); for (var j = 0; j <= 48; j++) { var a = j / 48 * 6.283, r = 1 + Math.sin(a * 3 + rs) * 0.12 * k + Math.sin(a * 7 + rs * 2) * 0.07 * k; var px = cx + Math.cos(a) * rx * r, py = cy + Math.sin(a) * ry * r; if (j) x.lineTo(px, py); else x.moveTo(px, py); } x.closePath(); }
    x.strokeStyle = '#8a5a3a'; x.lineWidth = 2.2; x.lineCap = 'round';
    x.beginPath(); x.ellipse(-4, 5, 70, 11, 0, 0.3, 2.4); x.stroke();
    x.beginPath(); x.ellipse(6, 3, 82, 13, 0, 3.6, 5.2); x.stroke();
    x.fillStyle = '#c49a74'; wob(-4, 4, 62, 12, 1.4); x.fill();
    x.fillStyle = '#f6ead8'; wob(-6, 3, 54, 10, 1.2); x.fill();
    x.fillStyle = '#fffaf1'; wob(-10, 1, 32, 7, 0.8); x.fill();
    x.fillStyle = '#fffdf8'; x.beginPath(); x.ellipse(-14, -1, 14, 4, 0, 0, 7); x.fill();
    for (var j = 0; j < 22; j++) { x.fillStyle = '#7a4128'; x.fillRect(R(-50, 40), R(-4, 9), 1.5, 1.5); }
    x.restore();
  }
  var MUGS = [[1250, 470, 0.86, 'G', 2.1], [990, 494, 1, 'M', 0.7]];
  MUGS.forEach(function (m) { mug(m[0], m[1], m[2], m[3], m[4]); });

  // vignette légère
  b.fillStyle = rad(b, W / 2, H * 0.5, 420, 960, [[0, 'rgba(12,5,2,0)'], [1, 'rgba(12,5,2,0.5)']]); b.fillRect(0, 0, W, H);
  P.grain(b, 0.05);

  // ---------------------------------------------------------------- volume du rayon de lune (pour la poussière)
  // de la fenêtre hors champ (en haut à droite) vers la tache sur la table
  var BA = [[W + 40, -120], [W + 40, 220]], BB = [[1040, TOP + 200], [600, TOP + 30]];
  var beam = P.soft(26, function (x) { poly(x, [BA[0], BA[1], BB[0], BB[1]], 'rgba(140,165,230,0.15)'); });
  function inBeam(px, py) {     // 0..1 : intensité selon la position dans le rayon
    var u = (W + 40 - px) / (W + 40 - 820); if (u < 0 || u > 1.05) return 0;
    var top = BA[0][1] + (BB[1][1] - BA[0][1]) * u, bot = BA[1][1] + (BB[0][1] - BA[1][1]) * u;
    if (py < top || py > bot) return 0; var m = (py - top) / (bot - top); return Math.sin(m * Math.PI);
  }
  var dust = []; for (var i = 0; i < 110; i++) dust.push({ x: R(700, W), y: R(-100, TOP + 160), r: R(0.6, 1.8), vx: R(-4, 4), vy: R(-3, 5), ph: R(0, 6.3) });
  var lamp = P.off(W, H); (function (x) { x.translate(40, 320); x.scale(1.25, 1); x.fillStyle = rad(x, 0, 0, 0, 640, [[0, 'rgba(255,165,85,0.18)'], [1, 'rgba(255,165,85,0)']]); x.fillRect(-700, -700, 1400, 1400); })(lamp[1]); lamp = lamp[0];

  var steam = [0, 1, 2].map(function (k) {
    var c = P.off(180, 340), x = c[1];
    x.strokeStyle = lin(x, 0, 290, 0, 50, [[0, 'rgba(255,246,236,0)'], [0.2, 'rgba(255,246,236,0.42)'], [0.6, 'rgba(255,246,236,0.3)'], [1, 'rgba(255,246,236,0)']]);
    x.lineCap = 'round'; x.lineWidth = 30;
    x.beginPath(); x.moveTo(90, 290); for (var u = 0; u <= 1; u += 0.05) x.lineTo(90 + Math.sin(u * 4.2 + k * 2) * (8 + u * 22), 290 - u * 240); x.stroke();
    return P.blurCanvas(c[0], 16 * dpr);
  });
  var last = 0;
  function frame(t) {
    var dt = Math.min(0.1, t - last); last = t;
    g.drawImage(bg[0], 0, 0, W, H);
    g.save(); g.globalCompositeOperation = 'screen';
    g.globalAlpha = 0.55 + 0.25 * Math.sin(t * 0.45) + 0.06 * Math.sin(t * 1.6); g.drawImage(lamp, 0, 0, W, H);
    g.globalAlpha = 1; g.drawImage(beam, 0, 0, W, H);
    g.restore();
    // poussière qui flotte : visible seulement dans le rayon
    dust.forEach(function (d) {
      d.x += (d.vx + Math.sin(t * 0.3 + d.ph) * 3) * dt; d.y += (d.vy + Math.cos(t * 0.25 + d.ph) * 3) * dt;
      if (d.x < 700) d.x = W; if (d.x > W) d.x = 700; if (d.y > TOP + 170) d.y = -100; if (d.y < -110) d.y = TOP + 160;
      var k = inBeam(d.x, d.y); if (k <= 0.02) return;
      var a = k * (0.35 + 0.3 * Math.sin(t * 1.3 + d.ph));
      g.fillStyle = 'rgba(225,232,255,' + Math.max(0, a).toFixed(3) + ')'; g.beginPath(); g.arc(d.x, d.y, d.r, 0, 7); g.fill();
    });
    // vapeur : des voiles flous qui montent, s'élargissent et s'effacent
    MUGS.forEach(function (m, mi) {
      for (var i = 0; i < 3; i++) {
        var p = (t * 0.11 + i / 3 + mi * 0.17) % 1, spr = steam[(i + mi) % 3];
        var sx = m[0] - 6 * m[2] + Math.sin(t * 0.5 + i * 2 + mi) * 10 * p, sy = m[1] + 30 * m[2] - p * 150 * m[2];
        var w = 150 * m[2] * (0.7 + p * 0.7), h = 280 * m[2];
        g.globalAlpha = Math.sin(p * Math.PI) * 0.7; g.drawImage(spr, sx - w / 2, sy - h, w, h);
      }
    });
    g.globalAlpha = 1;
  }
  return { frame: frame, fps: 60 };
}
