// Horaires de prière, calculés sur le PC à partir de la position du soleil (rien n'est demandé à Internet).
// Renvoie des heures décimales dans le fuseau du lieu : [Fajr, lever, Dhuhr, Asr, Maghrib, Isha].
var PRAY_METHODS = [
  { id: 'france', n: 'Musulmans de France', h: '12°', f: 12, i: 12 },
  { id: 'a15', n: 'Angle 15°', h: '15°', f: 15, i: 15 },
  { id: 'a18', n: 'Angle 18°', h: '18°', f: 18, i: 18 },
  { id: 'mwl', n: 'Ligue islamique mondiale', h: '18° / 17°', f: 18, i: 17 },
  { id: 'makkah', n: 'Umm al-Qura, La Mecque', h: '18,5°, Isha 90 min après Maghrib', f: 18.5, m: 90 }
];
function praySun(jd) { // déclinaison (degrés) et équation du temps (heures)
  var D = jd - 2451545, r = Math.PI / 180, g = (357.529 + 0.98560028 * D) % 360, q = (280.459 + 0.98564736 * D) % 360, L = q + 1.915 * Math.sin(g * r) + 0.02 * Math.sin(2 * g * r), e = 23.439 - 0.00000036 * D;
  var ra = Math.atan2(Math.cos(e * r) * Math.sin(L * r), Math.cos(L * r)) / r / 15, eq = q / 15 - ra; eq = eq - 24 * Math.round(eq / 24);
  return [Math.asin(Math.sin(e * r) * Math.sin(L * r)) / r, eq] }
function prayTimes(y, mo, d, lat, lon, tz, method, shadow, adjust) {
  var r = Math.PI / 180, jd0 = Date.UTC(y, mo - 1, d) / 864e5 + 2440587.5 - lon / 360, M = PRAY_METHODS.filter(function (x) { return x.id === method })[0] || PRAY_METHODS[0];
  function noon(t) { return 12 - praySun(jd0 + t)[1] }
  function ang(a, t, s) { var p = praySun(jd0 + t), c = (-Math.sin(a * r) - Math.sin(p[0] * r) * Math.sin(lat * r)) / (Math.cos(p[0] * r) * Math.cos(lat * r)); return c < -1 || c > 1 ? NaN : 12 - p[1] + s * Math.acos(c) / r / 15 }
  function asr(t) { var de = praySun(jd0 + t)[0]; return ang(-Math.atan(1 / (shadow + Math.tan(Math.abs(lat - de) * r))) / r, t, 1) }
  var T = [5, 6, 12, 13, 18, 18];
  for (var k = 0; k < 3; k++) { var o = T.map(function (x) { return (isNaN(x) ? 12 : x) / 24 }); T = [ang(M.f, o[0], -1), ang(0.833, o[1], -1), noon(o[2]), asr(o[3]), ang(0.833, o[4], 1), M.m ? NaN : ang(M.i, o[5], 1)] }
  // l'été, plus au nord, le soleil ne descend pas assez : la nuit est coupée en deux
  var night = 24 - (T[4] - T[1]); if (!(T[1] - T[0] < night / 2)) T[0] = T[1] - night / 2; if (M.m) T[5] = T[4] + M.m / 60; else if (!(T[5] - T[4] < night / 2)) T[5] = T[4] + night / 2;
  return T.map(function (x, i) { var j = i === 1 ? 0 : (adjust || [])[i ? i - 1 : 0] || 0; return Math.round((x + tz - lon / 15) * 60 + j) / 60 }) }
if (typeof module !== 'undefined') module.exports = { prayTimes: prayTimes, PRAY_METHODS: PRAY_METHODS };
