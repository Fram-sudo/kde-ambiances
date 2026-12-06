// Hanabi : nuit de festival d'été. Vraies fusées (montée, traînée), éclatements en chrysanthème,
// pivoine, saule et anneau, avec gravité, frottement, scintillement et fumée éclairée par les
// flashs ; le tout se reflète en ondulant dans la rivière. Lanternes qui vacillent sur la berge.
function HanabiScene(cv, mk) {
  var W = 1440, H = 810, dpr = mk.dpr, HZ = 600, WT = 640;   // horizon, début de l'eau
  cv.width = W * dpr; cv.height = H * dpr;
  var g = cv.getContext('2d'); g.scale(dpr, dpr);
  var seed = 5;
  function rnd() { seed = (seed * 16807) % 2147483647; return (seed - 1) / 2147483646; }
  function R(a, b) { return a + (b - a) * rnd(); }
  function off(w, h) { var c = mk.canvas(w * dpr, h * dpr); var x = c.getContext('2d'); x.scale(dpr, dpr); return [c, x]; }

  // ---------------------------------------------------------------- ciel et décor (fixes)
  var skyc = off(W, H), sk = skyc[1];
  var gr = sk.createLinearGradient(0, 0, 0, HZ);
  gr.addColorStop(0, '#04061a'); gr.addColorStop(0.5, '#0d1340'); gr.addColorStop(0.85, '#2a1d5c'); gr.addColorStop(1, '#4a2a62');
  sk.fillStyle = gr; sk.fillRect(0, 0, W, HZ + 40);
  var mw = sk.createLinearGradient(0, 0, W, 0);           // voie lactée très discrète
  mw.addColorStop(0, 'rgba(120,130,220,0)'); mw.addColorStop(0.5, 'rgba(140,150,230,0.07)'); mw.addColorStop(1, 'rgba(120,130,220,0)');
  for (var mi = 0; mi < 900; mi++) { var mx = R(0, W), my = 260 - mx * 0.22 + R(-50, 50) * R(0, 1); sk.fillStyle = 'rgba(200,205,255,' + R(0.05, 0.25).toFixed(2) + ')'; sk.fillRect(mx, my, 1, 1); }
  var stars = [];
  for (var i = 0; i < 220; i++) stars.push({ x: R(0, W), y: R(0, HZ - 40) * R(0.4, 1), s: R(0.5, 1.6), ph: R(0, 6.3), sp: R(0.5, 2) });

  var landc = off(W, H), ld = landc[1];
  // collines lointaines puis proches
  function hills(y0, amp, col, sd) {
    seed = sd; ld.fillStyle = col; ld.beginPath(); ld.moveTo(0, H);
    for (var x = 0; x <= W; x += 40) ld.lineTo(x, y0 - Math.abs(Math.sin(x * 0.004 + sd)) * amp - R(0, amp * 0.25));
    ld.lineTo(W, H); ld.closePath(); ld.fill();
  }
  hills(HZ - 10, 70, '#151639', 3); hills(HZ + 12, 40, '#0b0c24', 8);
  // petite ville au pied des collines : fenêtres chaudes
  seed = 21;
  for (i = 0; i < 70; i++) { var bx = R(0, W), bw = R(14, 34), bh = R(10, 30); ld.fillStyle = '#0a0b20'; ld.fillRect(bx, HZ + 26 - bh, bw, bh + 20);
    if (rnd() < 0.7) { ld.fillStyle = 'rgba(255,190,110,' + R(0.4, 0.9) + ')'; ld.fillRect(bx + R(2, bw - 6), HZ + 30 - bh + R(2, bh - 6), 3, 3); } }
  // pont arqué (silhouette) à gauche
  ld.strokeStyle = '#090a1d'; ld.lineWidth = 9; ld.beginPath(); ld.moveTo(120, WT + 4); ld.quadraticCurveTo(330, HZ - 70, 540, WT + 4); ld.stroke();
  ld.lineWidth = 3; ld.beginPath(); ld.moveTo(120, WT - 14); ld.quadraticCurveTo(330, HZ - 92, 540, WT - 14); ld.stroke();
  for (i = 0; i <= 12; i++) { var px = 140 + i * 33, t0 = (px - 120) / 420, py = (1 - t0) * (1 - t0) * (WT - 14) + 2 * t0 * (1 - t0) * (HZ - 92) + t0 * t0 * (WT - 14);
    ld.lineWidth = 2; ld.beginPath(); ld.moveTo(px, py); ld.lineTo(px, py + 20); ld.stroke(); }

  // berge du premier plan (en bas à droite) avec deux silhouettes assises
  var fgc = off(W, H), fg = fgc[1];
  fg.fillStyle = '#05060f';
  fg.beginPath(); fg.moveTo(860, H); fg.quadraticCurveTo(980, 742, 1180, 735); fg.quadraticCurveTo(1340, 730, 1440, 700); fg.lineTo(1440, H); fg.closePath(); fg.fill();
  function person(x, y, s, bun) {
    fg.save(); fg.translate(x, y); fg.scale(s, s);
    fg.beginPath(); fg.ellipse(0, -46, 12, 13, 0, 0, 7); fg.fill();
    if (bun) { fg.beginPath(); fg.arc(4, -60, 7, 0, 7); fg.fill(); }
    fg.beginPath(); fg.moveTo(-16, -32); fg.quadraticCurveTo(-24, 0, -30, 8); fg.lineTo(34, 8); fg.quadraticCurveTo(22, -4, 18, -32); fg.quadraticCurveTo(0, -40, -16, -32); fg.fill();
    fg.restore();
  }
  person(1190, 742, 1.15, true); person(1232, 742, 1.2, false);
  // éventail tenu (uchiwa)
  fg.beginPath(); fg.ellipse(1166, 705, 11, 13, -0.5, 0, 7); fg.fill(); fg.fillRect(1170, 712, 2, 16);

  // lanternes (fil qui pend au-dessus de l'eau)
  var lanterns = [];
  for (i = 0; i < 17; i++) { var lx = 30 + i * 87; var sag = Math.sin(Math.PI * lx / W) * 60; lanterns.push({ x: lx, y: 470 + sag, c: i % 3 === 1 ? [255, 160, 70] : [235, 70, 55], ph: R(0, 6.3) }); }

  // ---------------------------------------------------------------- feux
  var rockets = [], parts = [], smoke = [], flashes = [];
  var PAL = { gold: [255, 200, 110], orange: [255, 140, 60], pink: [255, 120, 180], cyan: [110, 230, 255], lime: [170, 255, 120], violet: [190, 140, 255], white: [255, 245, 225] };
  var TYPES = ['chrysanthemum', 'willow', 'peony', 'chrysanthemum', 'ring', 'willow'];
  var nextLaunch = 1.2;
  function launch() {
    var x = R(220, W - 220);
    rockets.push({ x: x, y: HZ + 10, vx: R(-0.4, 0.4), vy: -R(8.6, 10.4), ty: R(110, 330), type: TYPES[Math.floor(R(0, TYPES.length))], trail: [] });
  }
  function shell(x, y, type) {
    var keys = Object.keys(PAL), col = PAL[keys[Math.floor(R(0, keys.length))]];
    var n, sp, drag, grav, life, tl, glitter = false, cols;
    if (type === 'chrysanthemum') { n = 70; sp = 6.2; drag = 0.968; grav = 0.045; life = 95; tl = 9; col = PAL.gold; glitter = true; }
    else if (type === 'peony') { n = 60; sp = 5.6; drag = 0.962; grav = 0.04; life = 80; tl = 3; }
    else if (type === 'willow') { n = 50; sp = 4.4; drag = 0.976; grav = 0.03; life = 200; tl = 16; col = PAL.gold; glitter = true; }
    else if (type === 'ring') { n = 44; sp = 5; drag = 0.966; grav = 0.035; life = 85; tl = 4; }
    else { shell(x, y, 'peony'); n = 70; sp = 2.1; drag = 0.96; grav = 0.035; life = 70; tl = 4; col = PAL.white; }
    var tilt = R(0.35, 0.7), rot = R(0, 6.3);
    for (var i = 0; i < n; i++) {
      var a = i * Math.PI * 2 / n + R(-0.04, 0.04), v = sp * (type === 'ring' ? 1 : R(0.75, 1.05));
      var vx = Math.cos(a) * v, vy = Math.sin(a) * v;
      if (type === 'ring') { var rx = vx, ry = vy * tilt; vx = rx * Math.cos(rot) - ry * Math.sin(rot); vy = rx * Math.sin(rot) + ry * Math.cos(rot); }
      parts.push({ x: x, y: y, vx: vx, vy: vy, drag: drag, grav: grav, life: life * R(0.85, 1.1), age: 0, col: col, tl: tl, hist: [], glitter: glitter && rnd() < 0.5 });
    }
    flashes.push({ x: x, y: y, a: 1, col: col });
    for (i = 0; i < 3; i++) smoke.push({ x: x + R(-60, 60), y: y + R(-50, 50), r: R(50, 110), a: 0.11, vx: R(0.05, 0.25), vy: R(-0.05, 0.05) });
  }

  var last = 0;
  function step(t) {
    var dt = Math.min(0.05, t - last); last = t;
    nextLaunch -= dt;
    if (nextLaunch <= 0) { launch(); nextLaunch = R(8, 10); }   // un seul feu toutes les 8 à 10 s
    rockets = rockets.filter(function (r) {
      r.trail.push([r.x, r.y]); if (r.trail.length > 10) r.trail.shift();
      r.x += r.vx; r.y += r.vy; r.vy += 0.09;
      if (r.y <= r.ty || r.vy >= -1.2) { shell(r.x, r.y, r.type); return false; }
      return true;
    });
    parts = parts.filter(function (p) {
      p.hist.push([p.x, p.y]); if (p.hist.length > p.tl) p.hist.shift();
      p.vx *= p.drag; p.vy = p.vy * p.drag + p.grav; p.x += p.vx; p.y += p.vy; p.age++;
      return p.age < p.life;
    });
    smoke = smoke.filter(function (s) { s.x += s.vx; s.y += s.vy; s.r += 0.12; s.a *= 0.9975; return s.a > 0.01; });
    flashes = flashes.filter(function (f) { f.a *= 0.9; return f.a > 0.02; });
  }

  function sky(t) {
    g.drawImage(skyc[0], 0, 0, W, H);
    stars.forEach(function (s) { var a = 0.35 + 0.65 * (0.5 + 0.5 * Math.sin(t * s.sp + s.ph)); g.fillStyle = 'rgba(255,255,255,' + a.toFixed(2) + ')'; g.fillRect(s.x, s.y, s.s, s.s); });
    // fumée éclairée par les flashs
    var light = flashes.reduce(function (m, f) { return Math.max(m, f.a); }, 0);
    smoke.forEach(function (s) {
      var rg = g.createRadialGradient(s.x, s.y, 0, s.x, s.y, s.r);
      var c = Math.round(90 + light * 120);
      rg.addColorStop(0, 'rgba(' + c + ',' + Math.round(c * 0.85) + ',' + Math.round(c * 1.15) + ',' + (s.a * (1 + light * 2)).toFixed(3) + ')'); rg.addColorStop(1, 'rgba(80,70,110,0)');
      g.fillStyle = rg; g.beginPath(); g.arc(s.x, s.y, s.r, 0, 7); g.fill();
    });
    g.globalCompositeOperation = 'lighter';
    flashes.forEach(function (f) {
      var rg = g.createRadialGradient(f.x, f.y, 0, f.x, f.y, 420);
      rg.addColorStop(0, 'rgba(' + f.col.join(',') + ',' + (f.a * 0.28).toFixed(3) + ')'); rg.addColorStop(1, 'rgba(' + f.col.join(',') + ',0)');
      g.fillStyle = rg; g.fillRect(f.x - 420, f.y - 420, 840, 840);
    });
    g.lineCap = 'round';
    rockets.forEach(function (r) {
      for (var i = 1; i < r.trail.length; i++) { g.strokeStyle = 'rgba(255,200,140,' + (i / r.trail.length * 0.8).toFixed(2) + ')'; g.lineWidth = 1.6; g.beginPath(); g.moveTo(r.trail[i - 1][0], r.trail[i - 1][1]); g.lineTo(r.trail[i][0], r.trail[i][1]); g.stroke(); }
      g.fillStyle = '#fff3d6'; g.fillRect(r.x - 1.2, r.y - 1.2, 2.4, 2.4);
    });
    parts.forEach(function (p) {
      var k = 1 - p.age / p.life, c = p.col;
      // la couleur chauffe puis s'éteint vers l'orange
      var col = k > 0.6 ? [255, 250, 235] : c;
      if (p.glitter && k < 0.5 && Math.random() < 0.5) return;
      for (var i = 1; i < p.hist.length; i++) {
        g.strokeStyle = 'rgba(' + col.join(',') + ',' + (k * i / p.hist.length * 0.7).toFixed(3) + ')';
        g.lineWidth = 1.7 * k + 0.4;
        g.beginPath(); g.moveTo(p.hist[i - 1][0], p.hist[i - 1][1]); g.lineTo(p.hist[i][0], p.hist[i][1]); g.stroke();
      }
      g.fillStyle = 'rgba(' + c.join(',') + ',' + (k * 0.12).toFixed(3) + ')';
      g.beginPath(); g.arc(p.x, p.y, 4 + k * 3, 0, 7); g.fill();
      g.fillStyle = 'rgba(' + col.join(',') + ',' + Math.min(1, k * 1.3).toFixed(3) + ')';
      g.beginPath(); g.arc(p.x, p.y, 1.1 + k * 1.4, 0, 7); g.fill();
    });
    g.globalCompositeOperation = 'source-over';
  }

  function frame(t) {
    step(t);
    sky(t);
    g.drawImage(landc[0], 0, 0, W, H);
    // reflet : on recopie le haut de l'image à l'envers, en bandes qui ondulent
    var band = 3;
    for (var y = WT; y < H; y += band) {
      var d = y - WT, sy = WT - d * 3.2 - 6;
      if (sy < 0) break;
      var ox = Math.sin(t * 1.6 + y * 0.12) * (1.5 + d * 0.05);
      g.drawImage(cv, 0, sy * dpr, W * dpr, band * 3.2 * dpr, ox, y, W, band);
    }
    var wg = g.createLinearGradient(0, WT, 0, H);
    wg.addColorStop(0, 'rgba(10,14,46,0.45)'); wg.addColorStop(1, 'rgba(4,6,20,0.85)');
    g.fillStyle = wg; g.fillRect(0, WT, W, H - WT);
    g.fillStyle = 'rgba(255,255,255,0.05)'; g.fillRect(0, WT, W, 1);
    // fil et lanternes
    g.strokeStyle = 'rgba(30,18,14,0.9)'; g.lineWidth = 1.4; g.beginPath();
    lanterns.forEach(function (l, i) { if (i) g.lineTo(l.x, l.y - 12); else g.moveTo(l.x, l.y - 12); }); g.stroke();
    lanterns.forEach(function (l) {
      var fl = 0.82 + 0.18 * Math.sin(t * 7 + l.ph) * Math.sin(t * 3.1 + l.ph * 2);
      var rg = g.createRadialGradient(l.x, l.y + 8, 0, l.x, l.y + 8, 46);
      rg.addColorStop(0, 'rgba(' + l.c.join(',') + ',' + (0.38 * fl).toFixed(3) + ')'); rg.addColorStop(1, 'rgba(' + l.c.join(',') + ',0)');
      g.fillStyle = rg; g.fillRect(l.x - 46, l.y - 38, 92, 92);
      g.fillStyle = '#25140e'; g.fillRect(l.x - 9, l.y - 12, 18, 4); g.fillRect(l.x - 7, l.y + 22, 14, 3);
      var bg2 = g.createLinearGradient(l.x - 12, 0, l.x + 12, 0);
      bg2.addColorStop(0, 'rgba(' + l.c.map(function (v) { return Math.round(v * 0.6); }).join(',') + ',1)');
      bg2.addColorStop(0.45, 'rgba(' + l.c.map(function (v) { return Math.min(255, Math.round(v * fl + 30)); }).join(',') + ',1)');
      bg2.addColorStop(1, 'rgba(' + l.c.map(function (v) { return Math.round(v * 0.55); }).join(',') + ',1)');
      g.fillStyle = bg2; g.beginPath(); g.ellipse(l.x, l.y + 5, 12, 17, 0, 0, 7); g.fill();
      g.strokeStyle = 'rgba(0,0,0,0.25)'; g.lineWidth = 0.8;
      for (var k = -2; k <= 2; k++) { g.beginPath(); g.moveTo(l.x - 11.5 + Math.abs(k) * 0.8, l.y + 5 + k * 6); g.lineTo(l.x + 11.5 - Math.abs(k) * 0.8, l.y + 5 + k * 6); g.stroke(); }
      // reflet de la lanterne
      g.fillStyle = 'rgba(' + l.c.join(',') + ',' + (0.22 * fl).toFixed(3) + ')';
      for (var j = 0; j < 4; j++) g.fillRect(l.x - 10 + Math.sin(t * 2 + j + l.ph) * 3, WT + 40 + j * 9 + (l.y - 470) * 0.5, 20 - j * 3, 2);
    });
    g.drawImage(fgc[0], 0, 0, W, H);
  }
  return { frame: frame, fps: 60 };
}
