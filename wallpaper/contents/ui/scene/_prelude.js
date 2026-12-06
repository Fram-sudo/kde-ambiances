// Outils communs aux fonds animés : hasard reproductible, calques hors écran, dégradés, grain,
// et vrai flou gaussien (trois passes de flou en boîte, alpha prémultiplié) calculé une seule fois
// au chargement : pas d'agrandissement d'images minuscules, donc pas d'effet pixelisé.
function Prelude(cv, mk, seed0) {
  var W = 1440, H = 810, dpr = mk.dpr;
  cv.width = W * dpr; cv.height = H * dpr;
  var g = cv.getContext('2d'); g.scale(dpr, dpr);
  var seed = seed0 || 7;
  function rnd() { seed = (seed * 16807) % 2147483647; return (seed - 1) / 2147483646; }
  function R(a, b) { return a + (b - a) * rnd(); }
  function off(w, h, s) { s = s || dpr; var c = mk.canvas(Math.ceil(w * s), Math.ceil(h * s)); var x = c.getContext('2d'); x.scale(s, s); return [c, x]; }
  function lin(x, x0, y0, x1, y1, st) { var l = x.createLinearGradient(x0, y0, x1, y1); st.forEach(function (s) { l.addColorStop(s[0], s[1]); }); return l; }
  function rad(x, cx, cy, r0, r1, st) { var l = x.createRadialGradient(cx, cy, r0, cx, cy, r1); st.forEach(function (s) { l.addColorStop(s[0], s[1]); }); return l; }
  function glow(x, cx, cy, r, rgb, a) { x.fillStyle = rad(x, cx, cy, 0, r, [[0, 'rgba(' + rgb + ',' + a + ')'], [0.4, 'rgba(' + rgb + ',' + (a * 0.45) + ')'], [1, 'rgba(' + rgb + ',0)']]); x.fillRect(cx - r, cy - r, r * 2, r * 2); }

  // flou gaussien approché (3 boîtes), sur un canvas, rayon en pixels du canvas
  function blurCanvas(c, r) {
    r = Math.max(1, Math.round(r));
    var x = c.getContext('2d'), w = c.width, h = c.height, im = x.getImageData(0, 0, w, h), d = im.data, n = w * h;
    var ch = [new Float32Array(n), new Float32Array(n), new Float32Array(n), new Float32Array(n)], tmp = new Float32Array(Math.max(w, h));
    for (var i = 0, p = 0; i < n; i++, p += 4) { var a = d[p + 3] / 255; ch[0][i] = d[p] * a; ch[1][i] = d[p + 1] * a; ch[2][i] = d[p + 2] * a; ch[3][i] = d[p + 3]; }
    var rr = Math.max(1, Math.round(r / 1.7));
    function pass(arr, len, stride, count, step) {
      for (var line = 0; line < count; line++) {
        var o = line * step, acc = 0, k;
        for (k = -rr; k <= rr; k++) acc += arr[o + Math.min(len - 1, Math.max(0, k)) * stride];
        for (k = 0; k < len; k++) {
          tmp[k] = acc / (2 * rr + 1);
          acc += arr[o + Math.min(len - 1, k + rr + 1) * stride] - arr[o + Math.max(0, k - rr) * stride];
        }
        for (k = 0; k < len; k++) arr[o + k * stride] = tmp[k];
      }
    }
    ch.forEach(function (arr) { for (var it = 0; it < 3; it++) { pass(arr, w, 1, h, w); pass(arr, h, w, w, 1); } });
    for (i = 0, p = 0; i < n; i++, p += 4) { var al = ch[3][i]; d[p + 3] = al; if (al > 0.5) { var k2 = 255 / al; d[p] = ch[0][i] * k2; d[p + 1] = ch[1][i] * k2; d[p + 2] = ch[2][i] * k2; } }
    x.putImageData(im, 0, 0);
    return c;
  }
  // calque plein écran dessiné en coordonnées normales puis flouté (rayon r en pixels d'écran)
  // (toujours en pleine définition jusqu'à la 4K : rien de pixelisé)
  function soft(r, draw) {
    var s = r >= 6 && dpr > 2 ? dpr * 0.6 : dpr, c = off(W, H, s);   // pleine définition (réduite seulement au-delà de la 4K)
    draw(c[1]);
    return blurCanvas(c[0], r * s);
  }
  // grain très léger : casse les bandes des dégradés
  function grain(x, amt) {
    var c = off(256, 256, 1), gx = c[1], im = gx.createImageData(256, 256);
    for (var i = 0; i < im.data.length; i += 4) { var v = rnd() * 255; im.data[i] = im.data[i + 1] = im.data[i + 2] = v; im.data[i + 3] = 255 * amt; }
    gx.putImageData(im, 0, 0);
    x.save(); x.globalCompositeOperation = 'overlay'; x.fillStyle = x.createPattern(c[0], 'repeat'); x.fillRect(0, 0, W, H); x.restore();
  }
  return { W: W, H: H, dpr: dpr, g: g, rnd: rnd, R: R, off: off, lin: lin, rad: rad, soft: soft, blurCanvas: blurCanvas, glow: glow, grain: grain };
}
