// Pinceaux communs aux scènes refaites : bruit doux, nuages modelés, brins d'herbe, mélange de couleurs.
function Paint(P) {
  var R = P.R, rnd = P.rnd;
  function mix(a, b, k) { function h(c) { return [parseInt(c.slice(1, 3), 16), parseInt(c.slice(3, 5), 16), parseInt(c.slice(5, 7), 16)]; } var x = h(a), y = h(b);
    return '#' + x.map(function (v, i) { return ('0' + Math.round(v + (y[i] - v) * k).toString(16)).slice(-2); }).join(''); }
  function rgba(c, a) { return 'rgba(' + parseInt(c.slice(1, 3), 16) + ',' + parseInt(c.slice(3, 5), 16) + ',' + parseInt(c.slice(5, 7), 16) + ',' + a + ')'; }
  function noise() { var v = []; for (var i = 0; i < 256; i++) v.push(rnd() * 2 - 1);
    function n(x) { var i = Math.floor(x), f = x - i; f = f * f * (3 - 2 * f); return v[i & 255] * (1 - f) + v[(i + 1) & 255] * f; }
    return function (x, o) { var s = 0, a = 1, t = 0; for (var k = 0; k < (o || 4); k++) { s += n(x) * a; t += a; a *= 0.5; x = x * 2.03 + 17; } return s / t; }; }
  function ridge(x, base, amp, freq, fill, oct) { var n = noise(), pts = []; for (var px = -10; px <= P.W + 10; px += 3) pts.push([px, base - n(px * freq, oct || 5) * amp]);
    x.fillStyle = fill; x.beginPath(); x.moveTo(-10, P.H + 10); pts.forEach(function (p) { x.lineTo(p[0], p[1]); }); x.lineTo(P.W + 10, P.H + 10); x.fill();
    return function (px) { return pts[Math.max(0, Math.min(pts.length - 1, Math.round((px + 10) / 3)))][1]; }; }
  // nuage : des dizaines de volumes éclairés du même côté, du plus haut (clair) au plus bas (ombre)
  function cumulus(x, cx, base, w, h, c, lx, ly) {
    var n = noise(), l = [], N = Math.round(260 + w * 0.9);
    for (var i = 0; i < N; i++) { var u = R(-1, 1), e = Math.pow(1 - u * u, 0.7) * h * (0.6 + 0.6 * n(u * 2.6 + 9, 3)), v = Math.pow(rnd(), 0.6);
      l.push([cx + u * w / 2, base - v * e, (0.05 + 0.13 * rnd() * rnd() + 0.05 * (1 - v)) * h * (1.1 - 0.5 * Math.abs(u)), v]); }
    l.sort(function (a, b) { return a[1] - a[2] * 0.6 - b[1] + b[2] * 0.6; });
    l.forEach(function (p) { var r = p[2], sh = Math.min(1, (1 - p[3]) * 0.85 + R(0, 0.2)), side = Math.max(0, Math.min(1, 0.5 + (p[0] - cx) / w * (lx > 0 ? 1 : -1))), mid = mix(mix(c[1], c[2], sh), c[0], 0.3 * side * (1 - sh)), hi = mix(mid, c[0], 0.75 - 0.5 * sh), g = x.createRadialGradient(p[0] + lx * r * 0.6, p[1] - r * 0.6, 0, p[0], p[1], r);
      g.addColorStop(0, rgba(hi, 1)); g.addColorStop(0.55, rgba(mid, 0.9)); g.addColorStop(1, rgba(mid, 0)); x.fillStyle = g; x.beginPath(); x.arc(p[0], p[1], r, 0, 7); x.fill(); });
  }
  // brin effilé
  function blade(x, bx, by, len, bend, w, c) { var tx = bx + bend, ty = by - len; x.fillStyle = c; x.beginPath(); x.moveTo(bx - w / 2, by); x.quadraticCurveTo(bx - w / 2 + bend * 0.12, by - len * 0.6, tx, ty); x.quadraticCurveTo(bx + w / 2 + bend * 0.2, by - len * 0.5, bx + w / 2, by); x.fill(); return [tx, ty]; }
  // ne garde que la partie utile d'un calque : moins de pixels à recopier à chaque image
  function crop(c, x, y, w, h) { var s = c.width / (c._w || P.W), o = P.off(w, h, s); o[1].drawImage(c, -x, -y, c._w || P.W, c.height / s); return { im: o[0], x: x, y: y, w: w, h: h }; }
  return { crop: crop, mix: mix, rgba: rgba, noise: noise, ridge: ridge, cumulus: cumulus, blade: blade };
}
