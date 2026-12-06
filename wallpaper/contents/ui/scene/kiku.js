// Kiku : chrysanthèmes peints sur papier washi. Fleurs pré-dessinées une fois (sprites), puis
// animées : balancement lent, pétales qui tombent en tournoyant, paillettes d'or qui brillent,
// lumière douce qui respire. Les fleurs du fond sont floues (profondeur de champ).
function KikuScene(cv, mk) {
  var P = Prelude(cv, mk, 11);
  var W = 1440, H = 810, dpr = mk.dpr, g = P.g;
  var seed = 11;
  function rnd() { seed = (seed * 16807) % 2147483647; return (seed - 1) / 2147483646; }
  function R(a, b) { return a + (b - a) * rnd(); }
  function off(w, h, s) { s = s || dpr; var c = mk.canvas(Math.ceil(w * s), Math.ceil(h * s)); var x = c.getContext('2d'); x.scale(s, s); return [c, x]; }
  function mix(a, b, k) {
    var A = [parseInt(a.substr(1, 2), 16), parseInt(a.substr(3, 2), 16), parseInt(a.substr(5, 2), 16)];
    var B = [parseInt(b.substr(1, 2), 16), parseInt(b.substr(3, 2), 16), parseInt(b.substr(5, 2), 16)];
    return '#' + A.map(function (v, i) { var c = Math.round(v + (B[i] - v) * k).toString(16); return c.length < 2 ? '0' + c : c; }).join('');
  }

  // ---------------------------------------------------------------- papier
  var bgc = off(W, H), bg = bgc[1];
  var gr = bg.createLinearGradient(0, 0, 0, H);
  gr.addColorStop(0, '#fbf6ec'); gr.addColorStop(1, '#f0e1c8');
  bg.fillStyle = gr; bg.fillRect(0, 0, W, H);
  var sun = bg.createRadialGradient(1120, 190, 10, 1120, 190, 330);
  sun.addColorStop(0, 'rgba(232,150,90,0.30)'); sun.addColorStop(0.45, 'rgba(240,190,130,0.16)'); sun.addColorStop(1, 'rgba(240,190,130,0)');
  bg.fillStyle = sun; bg.fillRect(0, 0, W, H);
  // brume horizontale
  for (var i = 0; i < 5; i++) {
    var y = 300 + i * 90;
    var m = bg.createLinearGradient(0, y - 40, 0, y + 40);
    m.addColorStop(0, 'rgba(255,255,255,0)'); m.addColorStop(0.5, 'rgba(255,252,245,0.14)'); m.addColorStop(1, 'rgba(255,255,255,0)');
    bg.fillStyle = m; bg.fillRect(0, y - 40, W, 80);
  }
  // fibres du papier
  for (i = 0; i < 2600; i++) {
    var x0 = R(0, W), y0 = R(0, H), l = R(4, 22), a = R(0, Math.PI);
    bg.strokeStyle = rnd() < 0.5 ? 'rgba(160,120,70,0.06)' : 'rgba(255,255,255,0.35)';
    bg.lineWidth = R(0.4, 1);
    bg.beginPath(); bg.moveTo(x0, y0); bg.quadraticCurveTo(x0 + Math.cos(a) * l / 2 + R(-3, 3), y0 + Math.sin(a) * l / 2 + R(-3, 3), x0 + Math.cos(a) * l, y0 + Math.sin(a) * l); bg.stroke();
  }
  // vagues seigaiha en or pâle, en bas à gauche
  bg.strokeStyle = 'rgba(196,150,80,0.22)'; bg.lineWidth = 1.1;
  for (var row = 0; row < 6; row++) for (var col = 0; col < 9; col++) {
    var cx = col * 64 + (row % 2) * 32 - 20, cy = H - row * 22 + 10;
    for (var k = 1; k <= 3; k++) { bg.beginPath(); bg.arc(cx, cy, k * 9.5, Math.PI, 2 * Math.PI); bg.stroke(); }
  }

  // ---------------------------------------------------------------- chrysanthème
  // pétales longs en spatule, ombrés de la base vers la pointe, recourbés ; vers le cœur ils
  // raccourcissent, s'élargissent et se referment (fleur bombée vue de face)
  function petal(x, r0, L, w, curl, base, tip, edge) {
    x.beginPath();
    x.moveTo(-w * 0.25, -r0);
    x.bezierCurveTo(-w * 0.9, -r0 - L * 0.35, -w + curl, -r0 - L * 0.82, curl * 0.7, -r0 - L);
    x.bezierCurveTo(w + curl, -r0 - L * 0.82, w * 0.9, -r0 - L * 0.35, w * 0.25, -r0);
    x.closePath();
    var lg = x.createLinearGradient(0, -r0, 0, -r0 - L);
    lg.addColorStop(0, base); lg.addColorStop(0.55, mix(tip, base, 0.25)); lg.addColorStop(1, tip);
    x.fillStyle = lg; x.fill();
    x.strokeStyle = edge; x.lineWidth = 0.6; x.stroke();
    x.beginPath(); x.moveTo(curl * 0.3, -r0 - L * 0.45); x.quadraticCurveTo(curl * 0.5, -r0 - L * 0.7, curl * 0.62, -r0 - L * 0.9);
    x.strokeStyle = 'rgba(255,255,255,0.18)'; x.lineWidth = Math.max(0.6, w * 0.22); x.stroke();
  }
  function bloom(Rr, pal, scale) {
    var S = Rr * 2.4, c = off(S, S, scale), x = c[1];
    x.translate(S / 2, S / 2);
    var sh = x.createRadialGradient(Rr * 0.06, Rr * 0.12, 0, Rr * 0.06, Rr * 0.12, Rr * 1.08);
    sh.addColorStop(0, 'rgba(90,50,20,0.22)'); sh.addColorStop(1, 'rgba(90,50,20,0)');
    x.fillStyle = sh; x.beginPath(); x.arc(Rr * 0.06, Rr * 0.12, Rr * 1.08, 0, 7); x.fill();
    var rings = 13;
    for (var ri = 0; ri < rings; ri++) {
      var f = ri / (rings - 1);                 // 0 = dehors, 1 = cœur
      var n = Math.round(44 - f * 26);
      var L = Rr * (0.86 - f * 0.74);
      var r0 = Rr * (0.2 - f * 0.19);
      var w = Rr * (0.05 + f * 0.035);
      var base = mix(pal[0], pal[1], 0.35 + f * 0.5), tip = mix(pal[2], pal[0], f * 0.45);
      var o = R(0, Math.PI * 2);
      var oc = x.createRadialGradient(0, 0, r0, 0, 0, r0 + L * 1.05);
      oc.addColorStop(0, 'rgba(60,25,5,0)'); oc.addColorStop(0.75, 'rgba(60,25,5,' + (0.10 + f * 0.12) + ')'); oc.addColorStop(1, 'rgba(60,25,5,0)');
      if (ri > 0) { x.fillStyle = oc; x.beginPath(); x.arc(0, 0, r0 + L * 1.05, 0, 7); x.fill(); }
      for (var pi = 0; pi < n; pi++) {
        x.save();
        x.rotate(o + pi * Math.PI * 2 / n + R(-0.06, 0.06));
        var Lj = L * R(0.88, 1.08);
        petal(x, r0, Lj, w * R(0.85, 1.1), R(-1, 1) * w * (1.4 - f), base, tip, pal[3]);
        x.restore();
      }
    }
    var core = x.createRadialGradient(0, 0, 0, 0, 0, Rr * 0.07);
    core.addColorStop(0, pal[1]); core.addColorStop(1, mix(pal[1], pal[2], 0.3));
    x.fillStyle = core; x.beginPath(); x.arc(0, 0, Rr * 0.07, 0, 7); x.fill();
    return { c: c[0], S: S };
  }
  function leaf(x, len, flip) {
    // feuille de chrysanthème : nervure centrale, lobes arrondis de chaque côté
    x.save(); x.scale(flip ? -1 : 1, 1);
    var lg = x.createLinearGradient(0, 0, len, 0);
    lg.addColorStop(0, '#46602f'); lg.addColorStop(1, '#7f9a57');
    x.fillStyle = lg;
    x.beginPath(); x.ellipse(len * 0.5, 0, len * 0.5, len * 0.16, 0, 0, 7); x.fill();
    [[0.32, 0.17, 0.13], [0.56, 0.2, 0.14], [0.78, 0.15, 0.11]].forEach(function (l, i) {
      [-1, 1].forEach(function (sd) {
        x.beginPath(); x.ellipse(l[0] * len, sd * l[1] * len, l[2] * len, l[2] * len * 0.8, sd * 0.5, 0, 7); x.fill();
      });
    });
    x.beginPath(); x.ellipse(len * 0.98, 0, len * 0.1, len * 0.08, 0, 0, 7); x.fill();
    x.strokeStyle = 'rgba(30,45,20,0.25)'; x.lineWidth = 1;
    x.strokeStyle = 'rgba(225,238,195,0.4)'; x.lineWidth = 1.4;
    x.beginPath(); x.moveTo(0, 0); x.lineTo(len * 0.96, 0); x.stroke();
    x.lineWidth = 1;
    [0.32, 0.56, 0.78].forEach(function (p) { [-1, 1].forEach(function (sd) { x.beginPath(); x.moveTo(p * len - len * 0.08, 0); x.lineTo(p * len, sd * len * 0.17); x.stroke(); }); });
    x.restore();
  }

  var GOLD = ['#a85a10', '#7a3d0a', '#ffd47a', 'rgba(110,55,10,0.35)'];
  var WHITE = ['#d2b386', '#a98852', '#fffdf7', 'rgba(150,120,80,0.3)'];
  var RUST = ['#9c3a1e', '#6a2412', '#f6a06a', 'rgba(90,30,15,0.35)'];
  var MAUVE = ['#8d3c6c', '#5e2148', '#f6c3dc', 'rgba(80,25,60,0.3)'];

  // fleurs du fond : vrai flou de profondeur, calculé une fois
  function farBloom(r, pal) { var b0 = bloom(r, pal, dpr); P.blurCanvas(b0.c, 7 * dpr); return b0; }
  var far = [
    { s: farBloom(150, WHITE), x: 330, y: 760, k: 1, a: 0.55 },
    { s: farBloom(120, GOLD), x: 1420, y: 60, k: 1, a: 0.5 },
    { s: farBloom(110, MAUVE), x: 70, y: 470, k: 1, a: 0.45 }
  ];
  var near = [
    { s: bloom(250, GOLD, dpr), x: 1190, y: 600, ph: 0.2 },
    { s: bloom(175, WHITE, dpr), x: 950, y: 710, ph: 1.4 },
    { s: bloom(120, RUST, dpr), x: 1365, y: 390, ph: 2.1 },
    { s: bloom(118, WHITE, dpr), x: 150, y: 95, ph: 0.9 },
    { s: bloom(84, MAUVE, dpr), x: 300, y: 40, ph: 2.7 },
    { s: bloom(70, GOLD, dpr), x: 40, y: 220, ph: 1.9 }
  ];
  // tiges et feuilles, sur un calque à part
  var lfc = off(W, H), lf = lfc[1];
  lf.lineCap = 'round';
  [[1190, 600, 1120, 820, 9], [950, 710, 990, 830, 7], [1365, 390, 1430, 600, 6], [150, 95, 60, -10, 6], [40, 220, -20, 300, 5]].forEach(function (s) {
    lf.strokeStyle = '#5b7340'; lf.lineWidth = s[4]; lf.beginPath(); lf.moveTo(s[0], s[1]); lf.quadraticCurveTo((s[0] + s[2]) / 2 + 30, (s[1] + s[3]) / 2, s[2], s[3]); lf.stroke();
  });
  [[1060, 790, -0.6, 150, false], [1280, 805, -1.9, 170, true], [1130, 700, 0.3, 120, true], [880, 800, -2.6, 120, false], [1410, 560, -1.2, 110, false],
   [230, 170, 0.6, 120, false], [70, 300, 2.2, 110, true], [260, 70, -0.3, 90, false]].forEach(function (L) {
    lf.save(); lf.translate(L[0], L[1]); lf.rotate(L[2]); leaf(lf, L[3], L[4]); lf.restore();
  });

  // pétales qui tombent
  var PC = ['#f1b23c', '#e8952a', '#fff6e4', '#e9c39a', '#d7744a'];
  var fall = [];
  for (i = 0; i < 24; i++) fall.push({ x: R(0, W), y: R(-H, H), vx: R(-0.15, 0.35), vy: R(0.25, 0.6), r: R(0, 6.3), vr: R(-0.02, 0.02), ph: R(0, 6.3), sp: R(0.02, 0.05), s: R(0.7, 1.4), c: PC[i % PC.length] });
  var gold = [];
  for (i = 0; i < 60; i++) gold.push({ x: R(0, W), y: R(0, H), s: R(0.8, 2.2), ph: R(0, 6.3), sp: R(0.6, 1.6) });

  function sprite(o, t, sway) {
    var s = o.s, a = Math.sin(t * 0.35 + (o.ph || 0)) * sway, k = 1 + Math.sin(t * 0.5 + (o.ph || 0)) * 0.006;
    g.save(); g.translate(o.x, o.y); g.rotate(a); g.scale(k, k);
    g.drawImage(s.c, -s.S / 2, -s.S / 2, s.S, s.S);
    g.restore();
  }

  function frame(t) {
    g.drawImage(bgc[0], 0, 0, W, H);
    var breathe = 0.5 + 0.5 * Math.sin(t * 0.25);
    var lg = g.createRadialGradient(1120, 190, 0, 1120, 190, 420);
    lg.addColorStop(0, 'rgba(255,210,140,' + (0.10 + breathe * 0.08) + ')'); lg.addColorStop(1, 'rgba(255,210,140,0)');
    g.fillStyle = lg; g.fillRect(0, 0, W, H);
    far.forEach(function (o) { g.globalAlpha = o.a; sprite(o, t, 0.01); });
    g.globalAlpha = 1;
    g.drawImage(lfc[0], 0, 0, W, H);
    near.forEach(function (o) { sprite(o, t, 0.018); });
    // paillettes d'or
    gold.forEach(function (p) {
      var a = Math.max(0, Math.sin(t * p.sp + p.ph));
      g.fillStyle = 'rgba(214,160,60,' + (0.15 + a * 0.6) + ')';
      g.fillRect(p.x, p.y, p.s, p.s);
      if (a > 0.92) { g.fillStyle = 'rgba(255,236,180,' + (a - 0.92) * 8 + ')'; g.fillRect(p.x - 3, p.y + p.s / 2 - 0.4, 6 + p.s, 0.8); g.fillRect(p.x + p.s / 2 - 0.4, p.y - 3, 0.8, 6 + p.s); }
    });
    // pétales qui tournoient en tombant
    fall.forEach(function (p) {
      p.ph += p.sp; p.r += p.vr;
      p.x += p.vx + Math.sin(t * 0.4 + p.y * 0.01) * 0.35; p.y += p.vy;
      if (p.y > H + 20) { p.y = -20; p.x = R(-100, W); }
      if (p.x > W + 20) p.x = -20;
      g.save(); g.translate(p.x, p.y); g.rotate(p.r); g.scale(Math.cos(p.ph) * p.s, p.s);
      g.beginPath(); g.moveTo(0, 0); g.bezierCurveTo(3.5, -4, 3.5, -12, 0, -16); g.bezierCurveTo(-3.5, -12, -3.5, -4, 0, 0);
      g.fillStyle = p.c; g.globalAlpha = 0.9; g.fill(); g.globalAlpha = 1;
      g.restore();
    });
  }
  return { frame: frame, fps: 60 };
}
