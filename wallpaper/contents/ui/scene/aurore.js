// Aurore : nuit polaire, réaliste et sobre. Ciel très étoilé avec une voie lactée discrète,
// aurore en rideaux striés (verte en bas, rosée en haut), montagnes rocheuses enneigées éclairées
// par l'aurore, forêt d'épicéas, lac en partie gelé qui reflète le ciel.
// Animé, léger : les rideaux ondulent lentement (recalculés 12 fois par seconde), les étoiles
// scintillent, le reflet suit l'aurore.
function AuroreScene(cv, mk) {
  var P = Prelude(cv, mk, 113), W = P.W, H = P.H, g = P.g, R = P.R, rnd = P.rnd, lin = P.lin, rad = P.rad, dpr = P.dpr;
  var HZ = 520, SHORE = 600;

  // ---------------------------------------------------------------- ciel
  var sky = P.off(W, H), s = sky[1];
  s.fillStyle = lin(s, 0, 0, 0, HZ, [[0, '#02040c'], [0.5, '#061127'], [0.85, '#0c2338'], [1, '#14324a']]); s.fillRect(0, 0, W, HZ + 100);
  s.drawImage(P.soft(18, function (x) {   // voie lactée : nuage de poussière d'étoiles
    for (var i = 0; i < 260; i++) { var u = rnd(), px = u * W, py = 60 + u * 200 + R(-70, 70) * (0.4 + rnd()); P.glow(x, px, py, R(20, 60), rnd() < 0.5 ? '150,165,220' : '190,175,210', R(0.04, 0.12)); }
  }), 0, 0, W, H);
  for (var i = 0; i < 1400; i++) { var u = rnd(), px = u * W, py = 60 + u * 200 + R(-60, 60) * rnd(); s.fillStyle = 'rgba(230,235,255,' + R(0.15, 0.5).toFixed(2) + ')'; s.fillRect(px, py, 0.8, 0.8); }
  var stars = [];
  for (i = 0; i < 320; i++) { var big = rnd() < 0.08; stars.push({ x: R(0, W), y: Math.pow(rnd(), 1.3) * (HZ - 20), s: big ? R(1.4, 2.2) : R(0.5, 1.2), ph: R(0, 6.3), sp: R(0.6, 2), c: rnd() < 0.15 ? '255,225,200' : rnd() < 0.2 ? '200,220,255' : '245,248,255' }); }

  // ---------------------------------------------------------------- aurore (calque recalculé)
  var AW = W, AH = 420, auA = P.off(AW, AH, dpr), auB = P.off(AW, AH, dpr), ax = auA[1];
  function noise(x, t, k) { return Math.sin(x * 0.011 * k + t * 0.21) * 0.5 + Math.sin(x * 0.027 * k - t * 0.17 + 1.3) * 0.3 + Math.sin(x * 0.063 * k + t * 0.33 + 2.1) * 0.2; }
  // dessine les colonnes [x0, x1) de l'aurore à l'instant t dans un calque (par morceaux : le calcul
  // est réparti sur plusieurs images pour ne jamais créer d'à-coup)
  function drawAurora(lay, t, x0, x1) {
    x0 = x0 || 0; x1 = x1 === undefined ? AW : x1;
    ax = lay[1];
    ax.clearRect(x0, 0, x1 - x0, AH);
    ax.globalCompositeOperation = 'lighter';
    [[0, 1, 120], [1, 0.6, 60]].forEach(function (band) {
      for (var xx = x0; xx < x1; xx += 2) {
        var base = 250 + noise(xx + band[2] * 7, t + band[0] * 3, 1) * 70 + band[0] * 40;
        var hgt = 120 + (noise(xx * 1.7, t * 1.3 + band[0], 1.6) * 0.5 + 0.5) * 170;
        var bright = Math.max(0, noise(xx * 2.3, t * 0.8 + band[0] * 2, 2.4) * 0.6 + 0.5);
        var ray = 0.72 + 0.28 * Math.sin(xx * 0.21 + noise(xx, t, 3) * 4);     // stries verticales, douces
        var side = Math.min(1, Math.abs(xx - 720) / 560), a = Math.min(0.62, bright * ray * 0.42 * band[1] * (0.28 + 0.92 * side * side));   // calme au centre, derrière l'heure
        if (a < 0.01) continue;
        var gr = ax.createLinearGradient(0, base, 0, base - hgt);
        gr.addColorStop(0, 'rgba(90,255,170,0)'); gr.addColorStop(0.04, 'rgba(110,255,180,' + a.toFixed(3) + ')');
        gr.addColorStop(0.45, 'rgba(70,220,170,' + (a * 0.55).toFixed(3) + ')'); gr.addColorStop(0.8, 'rgba(200,110,220,' + (a * 0.3).toFixed(3) + ')'); gr.addColorStop(1, 'rgba(200,110,220,0)');
        ax.fillStyle = gr; ax.fillRect(xx, base - hgt, 2.4, hgt + 6);
      }
    });
    ax.globalCompositeOperation = 'source-over';
  }

  // ---------------------------------------------------------------- montagnes
  var mt = P.off(W, H), m = mt[1];
  function range(base, peaks, body, snowCol, rimK) {
    var top = [];
    for (var px = -10; px <= W + 10; px += 6) { var y = base; peaks.forEach(function (pk) { var d = Math.abs(px - pk[0]) / pk[1]; y -= pk[2] * Math.max(0, 1 - Math.pow(d, 1.25)); }); top.push([px, y + Math.sin(px * 0.09) * 3 + R(-2.5, 2.5)]); }
    m.save(); m.beginPath(); m.moveTo(-10, HZ + 20); top.forEach(function (p) { m.lineTo(p[0], p[1]); }); m.lineTo(W + 10, HZ + 20); m.closePath();
    m.fillStyle = body; m.fill(); m.clip();
    // ombre douce sur le flanc droit de chaque sommet (lumière venant de la gauche)
    peaks.forEach(function (pk) {
      var gx = m.createLinearGradient(pk[0] - 30, 0, pk[0] + pk[1] * 0.9, 0);
      gx.addColorStop(0, 'rgba(5,10,22,0)'); gx.addColorStop(0.3, 'rgba(5,10,22,0.38)'); gx.addColorStop(1, 'rgba(5,10,22,0)');
      m.fillStyle = gx; m.beginPath(); m.moveTo(pk[0] - 30, base - pk[2] - 10); m.lineTo(pk[0] + pk[1], base + 20); m.lineTo(pk[0] - 60, base + 20); m.closePath(); m.fill();
    });
    // neige : bande qui suit la crête, bord inférieur irrégulier, adoucie par un léger flou
    var sn = P.off(W, H), sx = sn[1];
    sx.fillStyle = snowCol; sx.beginPath();
    top.forEach(function (p, i) { if (i) sx.lineTo(p[0], p[1] - 2); else sx.moveTo(p[0], p[1] - 2); });
    for (var j = top.length - 1; j >= 0; j--) { var p2 = top[j], hgt2 = base - p2[1], dep = Math.max(0, hgt2 - 70) * (0.42 + 0.18 * Math.sin(p2[0] * 0.021)) + Math.sin(p2[0] * 0.11) * 6 * Math.min(1, hgt2 / 120); sx.lineTo(p2[0], p2[1] + dep); }
    sx.closePath(); sx.fill();
    // couloirs : quelques traînées sombres qui descendent dans la neige
    for (var k = 0; k < 40; k++) { var tp = top[Math.floor(R(0, top.length))]; if (base - tp[1] < 120) continue; var len = R(16, 50);
      sx.globalCompositeOperation = 'destination-out'; sx.strokeStyle = 'rgba(0,0,0,' + R(0.15, 0.35).toFixed(2) + ')'; sx.lineWidth = R(2, 5);
      sx.beginPath(); sx.moveTo(tp[0], tp[1] + R(8, 20)); sx.quadraticCurveTo(tp[0] + R(-6, 6), tp[1] + len * 0.6, tp[0] + R(-10, 10), tp[1] + len); sx.stroke(); }
    sx.globalCompositeOperation = 'source-over';
    P.blurCanvas(sn[0], 2.2 * dpr);
    m.drawImage(sn[0], 0, 0, W, H);
    m.fillStyle = lin(m, 0, base - 260, 0, base, [[0, 'rgba(110,255,190,' + rimK + ')'], [1, 'rgba(110,255,190,0)']]); m.fillRect(0, 0, W, base);
    m.restore();
  }
  range(HZ + 10, [[260, 260, 230], [700, 320, 300], [1150, 280, 250], [1430, 200, 150]], '#1d2c46', 'rgba(205,220,240,0.8)', 0.1);
  range(HZ + 14, [[90, 180, 120], [480, 220, 150], [930, 200, 130], [1320, 230, 170]], '#121d33', 'rgba(185,200,225,0.6)', 0.06);

  // ---------------------------------------------------------------- sapins lointains, rive, glace (pas de grands sapins au premier plan)
  var fg = P.off(W, H), f = fg[1];
  function spruce(x, cx, cy, h, col, snow) {
    x.fillStyle = col;
    var n = Math.max(4, Math.round(h / 9));
    for (var k = 0; k < n; k++) {
      var u = k / n, w = h * 0.3 * (1 - u) + 2, y = cy - u * h;
      x.beginPath(); x.moveTo(cx - w, y + 2); x.quadraticCurveTo(cx - w * 0.3, y - h / n * 0.4, cx, y - h / n * 1.6); x.quadraticCurveTo(cx + w * 0.3, y - h / n * 0.4, cx + w, y + 2); x.closePath(); x.fill();
      if (snow && k % 2 === 0) { x.fillStyle = snow; x.beginPath(); x.ellipse(cx - w * 0.35, y - 1, w * 0.4, 1.6, -0.15, 0, 7); x.fill(); x.fillStyle = col; }
    }
    x.fillRect(cx - 1.5, cy - 2, 3, 8);
  }
  for (i = 0; i < 160; i++) spruce(f, R(-10, W + 10), HZ + 22 + R(0, 8), R(18, 46), '#0d1a2c', null);   // rangée lointaine au bord du lac
  f.fillStyle = '#0c1828'; f.fillRect(0, HZ + 20, W, 12);
  var ice = P.off(W, H), ic = ice[1];
  ic.save(); ic.beginPath(); ic.rect(0, HZ + 32, W, SHORE - HZ); ic.clip();
  [[180, 590, 260, 22], [600, 600, 200, 14], [1100, 588, 300, 26], [1350, 576, 160, 12]].forEach(function (p) {
    ic.fillStyle = rad(ic, p[0], p[1], 4, p[2], [[0, 'rgba(200,220,240,0.32)'], [1, 'rgba(200,220,240,0)']]); ic.beginPath(); ic.ellipse(p[0], p[1], p[2], p[3], 0, 0, 7); ic.fill();
    ic.strokeStyle = 'rgba(230,240,255,0.18)'; ic.lineWidth = 0.8;
    for (var k = 0; k < 6; k++) { var a = R(0, 6.3); ic.beginPath(); ic.moveTo(p[0], p[1]); ic.lineTo(p[0] + Math.cos(a) * p[2] * 0.7, p[1] + Math.sin(a) * p[3] * 0.7); ic.stroke(); }
  });
  ic.restore();
  f.fillStyle = lin(f, 0, SHORE, 0, H, [[0, '#9fb0cf'], [0.4, '#7487ad'], [1, '#3a4766']]);
  f.beginPath(); f.moveTo(0, H); f.lineTo(0, SHORE + 30); f.bezierCurveTo(300, SHORE - 10, 520, SHORE + 50, 820, SHORE + 40); f.bezierCurveTo(1060, SHORE + 30, 1250, SHORE - 6, W, SHORE + 10); f.lineTo(W, H); f.fill();
  f.fillStyle = lin(f, 0, SHORE, 0, SHORE + 80, [[0, 'rgba(140,255,200,0.12)'], [1, 'rgba(140,255,200,0)']]); f.fillRect(0, SHORE - 10, W, 90);
  for (i = 0; i < 400; i++) { f.fillStyle = 'rgba(255,255,255,' + R(0.05, 0.25).toFixed(2) + ')'; f.fillRect(R(0, W), R(SHORE + 20, H), 1, 1); }

  // brume de nuit légère sur les sommets du centre
  var mist = P.soft(34, function (x) {
    for (var i = 0; i < 18; i++) { var fx = 720 + R(-380, 380), fy = R(250, 440), k = 1 - Math.abs(fx - 720) / 520;
      x.fillStyle = rad(x, fx, fy, 0, 260, [[0, 'rgba(34,52,78,' + (0.5 * k + 0.1).toFixed(3) + ')'], [1, 'rgba(34,52,78,0)']]);
      x.beginPath(); x.ellipse(fx, fy, R(200, 320), R(50, 90), 0, 0, 7); x.fill(); }
  });
  var lastA = -1, nextPart = 0;
  function frame(t) {
    g.drawImage(sky[0], 0, 0, W, H);
    stars.forEach(function (st) { var a = 0.4 + 0.6 * (0.5 + 0.5 * Math.sin(t * st.sp + st.ph)); g.fillStyle = 'rgba(' + st.c + ',' + a.toFixed(2) + ')'; g.beginPath(); g.arc(st.x, st.y, st.s * 0.6, 0, 7); g.fill(); });
    // l'aurore est calculée 12 fois par seconde (c'est le plus lourd) dans deux calques, et l'image
    // affichée passe de l'un à l'autre en fondu : le mouvement reste continu à 60 images par seconde
    var STEP = 1 / 12, PARTS = 4, PW = AW / PARTS;
    if (lastA < 0 || t < lastA || t - lastA > 3 * STEP) { lastA = t; drawAurora(auA, t); drawAurora(auB, t + STEP); nextPart = PARTS; }
    while (t - lastA >= STEP) {
      while (nextPart < PARTS) { drawAurora(auB, lastA + STEP, nextPart * PW, (nextPart + 1) * PW); nextPart++; }   // finir le calque suivant
      var tmp = auA; auA = auB; auB = tmp; lastA += STEP; nextPart = 0;
    }
    if (nextPart < PARTS) { drawAurora(auB, lastA + STEP, nextPart * PW, (nextPart + 1) * PW); nextPart++; }   // un quart par image
    var f = (t - lastA) / STEP;
    g.save(); g.globalCompositeOperation = 'lighter';
    g.globalAlpha = 1 - f; g.drawImage(auA[0], 0, 0, AW, AH);
    g.globalAlpha = f; g.drawImage(auB[0], 0, 0, AW, AH);
    g.restore();
    g.drawImage(mt[0], 0, 0, W, H);
    g.drawImage(mist, 0, 0, W, H);
    g.save(); g.beginPath(); g.rect(0, HZ + 32, W, SHORE + 60 - HZ); g.clip();
    g.translate(0, (HZ + 30) * 2); g.scale(1, -1); g.globalAlpha = 0.42;
    g.drawImage(cv, 0, 0, W * dpr, (HZ + 30) * dpr, 0, 0, W, HZ + 30);
    g.restore();
    g.fillStyle = lin(g, 0, HZ + 30, 0, SHORE + 60, [[0, 'rgba(8,18,34,0.35)'], [1, 'rgba(8,18,34,0.6)']]); g.fillRect(0, HZ + 30, W, SHORE + 30 - HZ);
    g.drawImage(ice[0], 0, 0, W, H);
    g.drawImage(fg[0], 0, 0, W, H);
  }
  return { frame: frame, fps: 60 };
}
