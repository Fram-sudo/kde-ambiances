// Néon : une rue cyberpunk sous la pluie, vue à travers une vitre mouillée. Profondeur de champ :
// la rue est floue (bokeh), seule l'enseigne du restaurant de ramen juste derrière la vitre est nette, et elle grésille
// comme une enseigne défectueuse. Animé, léger : bokeh des voitures qui glisse, gouttes qui coulent
// sur la vitre, bruine fine, une lettre de l'enseigne qui clignote.
function NeonScene(cv, mk) {
  var P = Prelude(cv, mk, 61), W = P.W, H = P.H, g = P.g, R = P.R, rnd = P.rnd, lin = P.lin, rad = P.rad, dpr = P.dpr;
  var VX = 720, VY = 430;
  var COLS = ['255,60,170', '60,220,255', '255,170,60', '170,90,255', '255,80,90', '90,255,200'];
  function C() { return COLS[Math.floor(rnd() * COLS.length)]; }

  // ---------------------------------------------------------------- la rue, dessinée nette puis floutée
  var street = P.soft(11, function (x) {
    x.fillStyle = lin(x, 0, 0, 0, H, [[0, '#07040f'], [0.45, '#140a26'], [0.56, '#1d0f30'], [1, '#0a0614']]); x.fillRect(0, 0, W, H);
    P.glow(x, VX, VY - 30, 420, '120,60,200', 0.25);
    // façades des deux côtés, en perspective vers le point de fuite
    [-1, 1].forEach(function (sd) {
      for (var i = 0; i < 9; i++) {
        var u0 = i / 9, u1 = (i + 1) / 9, xa = VX + sd * (90 + Math.pow(1 - u0, 1.6) * 700), xb = VX + sd * (90 + Math.pow(1 - u1, 1.6) * 700);
        var top0 = VY - 40 - Math.pow(1 - u0, 1.4) * R(380, 520), top1 = VY - 40 - Math.pow(1 - u1, 1.4) * 380;
        x.fillStyle = i % 2 ? '#0d0818' : '#120b20';
        x.beginPath(); x.moveTo(xa, top0); x.lineTo(xb, top1); x.lineTo(xb, VY + 20); x.lineTo(xa, VY + 20 + (1 - u0) * 300); x.closePath(); x.fill();
        // enseignes : bandes verticales et caissons lumineux
        var n = 2 + Math.floor(rnd() * 3);
        for (var k = 0; k < n; k++) {
          var t = rnd(), sx = xa + (xb - xa) * t, sc = Math.pow(1 - (u0 + (u1 - u0) * t), 1.3) + 0.15, col = C();
          var sy = VY - R(40, 320) * sc;
          if (rnd() < 0.5) { x.fillStyle = 'rgba(' + col + ',0.9)'; x.fillRect(sx, sy, 10 * sc, R(60, 150) * sc); P.glow(x, sx + 5 * sc, sy + 50 * sc, 90 * sc, col, 0.45); }
          else { x.fillStyle = 'rgba(' + col + ',0.75)'; x.fillRect(sx - 30 * sc, sy, R(50, 90) * sc, R(16, 30) * sc); P.glow(x, sx, sy + 10 * sc, 110 * sc, col, 0.4); }
        }
        // fenêtres éclairées, rares
        for (k = 0; k < 6; k++) { var tt = rnd(), wx = xa + (xb - xa) * tt, ws = Math.pow(1 - (u0 + (u1 - u0) * tt), 1.3) + 0.15;
          x.fillStyle = 'rgba(255,200,150,' + R(0.15, 0.4).toFixed(2) + ')'; x.fillRect(wx, VY - R(60, 360) * ws, 8 * ws, 10 * ws); }
      }
    });
    // chaussée mouillée : reflets étirés des enseignes
    x.fillStyle = lin(x, 0, VY + 20, 0, H, [[0, '#120a20'], [1, '#05030a']]);
    x.beginPath(); x.moveTo(VX - 90, VY + 20); x.lineTo(VX + 90, VY + 20); x.lineTo(W + 200, H); x.lineTo(-200, H); x.closePath(); x.fill();
    for (var i = 0; i < 40; i++) { var rx = VX + R(-1, 1) * R(60, 700), col = C();
      x.fillStyle = lin(x, 0, VY + 30, 0, H, [[0, 'rgba(' + col + ',0.35)'], [1, 'rgba(' + col + ',0)']]); x.fillRect(rx, VY + 30, R(4, 14), H - VY); }
    // câbles et passerelle tout au fond
    x.strokeStyle = 'rgba(10,5,20,0.9)'; x.lineWidth = 3;
    for (i = 0; i < 4; i++) { x.beginPath(); x.moveTo(0, R(80, 200)); x.quadraticCurveTo(VX, R(200, 300), W, R(80, 200)); x.stroke(); }
  });

  // ---------------------------------------------------------------- bokeh : disques à bord légèrement plus clair
  function disc(x, cx, cy, r, col, a) {
    x.fillStyle = rad(x, cx, cy, 0, r, [[0, 'rgba(' + col + ',' + (a * 0.7).toFixed(3) + ')'], [0.82, 'rgba(' + col + ',' + a.toFixed(3) + ')'], [0.93, 'rgba(' + col + ',' + (a * 0.55).toFixed(3) + ')'], [1, 'rgba(' + col + ',0)']]);
    x.beginPath(); x.arc(cx, cy, r, 0, 7); x.fill();
  }
  var bk = P.off(W, H), bx = bk[1];
  bx.globalCompositeOperation = 'lighter';
  for (var i = 0; i < 70; i++) {
    var side = rnd() < 0.5 ? -1 : 1, px = VX + side * R(150, 760), py = R(80, 520);
    if (Math.abs(px - VX) < 380 && py > 180 && py < 420) continue;   // pas derrière l'heure
    disc(bx, px, py, R(10, 34), C(), R(0.06, 0.16));
  }
  // flux de voitures, tout en bas : bokeh qui glisse
  var cars = [];
  for (i = 0; i < 14; i++) cars.push({ x: R(0, W), y: R(470, 560), r: R(14, 30), c: rnd() < 0.5 ? '255,235,200' : '255,60,60', v: R(14, 30) * (rnd() < 0.5 ? 1 : -1), a: R(0.1, 0.2) });

  // ---------------------------------------------------------------- l'enseigne nette, juste derrière la vitre
  var SX = 1196, SY = 96, SW = 112, SH = 420, LET = ['R', 'A', 'M', 'E', 'N'];
  function signLayer(on, broken) {
    var c = P.off(W, H), x = c[1];
    // deux câbles de suspension et caisson sombre
    x.strokeStyle = '#120c1c'; x.lineWidth = 2.5; x.beginPath(); x.moveTo(SX + 24, 0); x.lineTo(SX + 24, SY + 4); x.moveTo(SX + SW - 24, 0); x.lineTo(SX + SW - 24, SY + 4); x.stroke();
    x.fillStyle = 'rgba(14,9,22,0.92)'; x.beginPath(); x.roundRect ? x.roundRect(SX, SY, SW, SH, 14) : x.rect(SX, SY, SW, SH); x.fill();
    // tube du cadre (rose) et lettres (cyan)
    function tube(draw, col, a) {
      x.save(); x.lineCap = 'round'; x.lineJoin = 'round';
      x.shadowColor = 'rgba(' + col + ',' + a + ')'; x.shadowBlur = 26; x.strokeStyle = 'rgba(' + col + ',' + (a * 0.8) + ')'; x.lineWidth = 7; draw(); x.stroke();
      x.shadowBlur = 8; x.strokeStyle = 'rgba(' + col + ',' + a + ')'; x.lineWidth = 3.5; draw(); x.stroke();
      x.shadowBlur = 0; x.strokeStyle = 'rgba(255,255,255,' + (a * 0.85) + ')'; x.lineWidth = 1.2; draw(); x.stroke();
      x.restore();
    }
    var fa = on ? 1 : 0.12;
    tube(function () { x.beginPath(); x.roundRect ? x.roundRect(SX + 10, SY + 10, SW - 20, SH - 20, 10) : x.rect(SX + 10, SY + 10, SW - 20, SH - 20); }, '255,60,170', fa);
    x.font = '700 60px ' + mk.sans; x.textAlign = 'center'; x.textBaseline = 'middle';
    LET.forEach(function (L, i) {
      var la = (broken && i === 3) ? 0.1 : fa;
      x.save(); x.lineJoin = 'round';
      x.shadowColor = 'rgba(60,220,255,' + la + ')'; x.shadowBlur = 24; x.strokeStyle = 'rgba(60,220,255,' + (la * 0.85) + ')'; x.lineWidth = 6; x.strokeText(L, SX + SW / 2, SY + 58 + i * 76);
      x.shadowBlur = 6; x.strokeStyle = 'rgba(200,250,255,' + la + ')'; x.lineWidth = 2; x.strokeText(L, SX + SW / 2, SY + 58 + i * 76);
      x.restore();
    });
    if (on) P.glow(x, SX + SW / 2, SY + SH / 2, 260, '255,60,170', 0.1);
    return c[0];
  }
  var S_ON = signLayer(true, false), S_BRK = signLayer(true, true), S_OFF = signLayer(false, false);

  // ---------------------------------------------------------------- la vitre : gouttes posées (légèrement floues, proches)
  var drops = P.off(W, H), dx = drops[1];
  function drop(x, cx, cy, r) {
    x.fillStyle = rad(x, cx, cy + r * 0.3, 0, r, [[0, 'rgba(255,225,250,0.26)'], [0.65, 'rgba(140,100,190,0.12)'], [1, 'rgba(10,5,20,0.4)']]);
    x.beginPath(); x.ellipse(cx, cy, r * 0.9, r, 0, 0, 7); x.fill();
    x.fillStyle = 'rgba(255,255,255,0.5)'; x.beginPath(); x.arc(cx - r * 0.3, cy - r * 0.35, Math.max(0.6, r * 0.18), 0, 7); x.fill();
  }
  for (i = 0; i < 420; i++) { var r0 = Math.pow(rnd(), 2.4) * 6 + 1.2; drop(dx, R(0, W), R(0, H), r0); }
  // buée en bas de la vitre
  dx.fillStyle = lin(dx, 0, H - 200, 0, H, [[0, 'rgba(40,25,60,0)'], [1, 'rgba(40,25,60,0.45)']]); dx.fillRect(0, H - 200, W, 200);
  P.blurCanvas(drops[0], 0.8 * dpr);
  // gouttes qui coulent
  var run = [];
  function newRun(r) { r.x = R(30, W - 30); if (Math.abs(r.x - VX) < 300) r.x += 600 * (r.x < VX ? -1 : 1); r.y = R(-60, H * 0.5); r.v = R(30, 90); r.r = R(2.5, 4.2); r.trail = []; r.w = R(0, 6.3); return r; }
  for (i = 0; i < 7; i++) run.push(newRun({}));
  // bruine dehors, très fine
  var rain = []; for (i = 0; i < 90; i++) rain.push({ x: R(0, W), y: R(0, H), v: R(380, 560), l: R(10, 22), a: R(0.05, 0.14) });

  var last = 0;
  function frame(t) {
    var dt = Math.min(0.1, t - last); last = t;
    g.drawImage(street, 0, 0, W, H);
    g.drawImage(bk[0], 0, 0, W, H);
    g.save(); g.globalCompositeOperation = 'lighter';
    cars.forEach(function (c) { c.x += c.v * dt; if (c.x > W + 40) c.x = -40; if (c.x < -40) c.x = W + 40; disc(g, c.x, c.y, c.r, c.c, c.a); });
    g.restore();
    // bruine
    g.strokeStyle = 'rgba(200,190,255,1)'; g.lineWidth = 1;
    rain.forEach(function (d) { d.y += d.v * dt; d.x -= d.v * dt * 0.12; if (d.y > H) { d.y = -20; d.x = R(0, W + 100); } g.globalAlpha = d.a; g.beginPath(); g.moveTo(d.x, d.y); g.lineTo(d.x + d.l * 0.12, d.y - d.l); g.stroke(); });
    g.globalAlpha = 1;
    // enseigne défectueuse : allumée, avec des ratés irréguliers et une lettre capricieuse
    var cyc = t % 9, s = S_ON;
    if (cyc > 6.2 && cyc < 6.35) s = S_OFF; else if (cyc > 6.45 && cyc < 6.5) s = S_OFF; else if (cyc > 2 && cyc < 4.2 && Math.sin(t * 37) > 0.55) s = S_BRK;
    g.drawImage(s, 0, 0, W, H);
    // reflet de l'enseigne sur la vitre (léger)
    g.drawImage(drops[0], 0, 0, W, H);
    run.forEach(function (r) {
      r.y += r.v * dt * (0.6 + 0.4 * Math.sin(t * 3 + r.w)); r.x += Math.sin(t * 1.3 + r.w) * 0.15;
      r.trail.push([r.x, r.y]); if (r.trail.length > 40) r.trail.shift();
      g.strokeStyle = 'rgba(220,200,255,0.10)'; g.lineWidth = r.r * 0.9; g.lineCap = 'round';
      g.beginPath(); r.trail.forEach(function (p, i) { if (i) g.lineTo(p[0], p[1]); else g.moveTo(p[0], p[1]); }); g.stroke();
      drop(g, r.x, r.y, r.r);
      if (r.y > H + 20) newRun(r);
    });
  }
  return { frame: frame, fps: 24 };
}
