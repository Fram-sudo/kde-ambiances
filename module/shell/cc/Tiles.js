.pragma library
// Catalogue des tuiles sur une grille de 12 colonnes : tailles proposées (la première est celle par
// défaut), fichier, nom, icône, catégorie, et condition matérielle.
var COLS = 12;
var VERSION = 4;      // version de la grille (les dispositions plus anciennes sont converties)

var sizes = {
    ident: [[4,2],[6,2],[3,2]],
    power: [[4,2],[6,2],[12,2]],
    toggles: [[5,5],[6,2],[8,2],[12,2],[4,3],[3,2]],
    media: [[5,5],[6,3],[6,2],[8,3],[12,3],[5,2]],
    viz: [[6,3],[6,2],[4,2],[12,2],[12,3],[3,2]],
    modes: [[6,3],[12,2],[5,2]],
    sliders: [[2,5],[6,2],[4,2],[8,2],[12,2],[2,2]],
    weather: [[4,3],[4,2],[2,2],[6,2]],
    devices: [[3,3],[4,2],[6,2],[4,3],[3,2]],
    screen: [[6,2],[8,2],[12,2]],
    phone: [[4,2],[3,2],[6,2]],
    notifs: [[6,6],[6,5],[6,3],[8,5],[12,3]],
    calendar: [[6,6],[5,5],[6,5],[8,5]],
    events: [[6,4],[4,5],[4,3],[6,2],[12,2],[6,3]],
    tasks: [[6,6],[5,5],[6,3],[4,3],[6,5]],
    notes: [[4,4],[6,2],[4,3],[6,3],[12,2]],
    timer: [[3,3]],
    stopwatch: [[4,2],[6,2]],
    clocks: [[6,2],[8,2],[12,2],[4,3]],
    calc: [[4,2],[6,2]],
    clip: [[5,4],[6,3],[4,3]],
    picker: [[4,2],[6,2]],
    shots: [[12,2],[6,2],[8,2],[4,2]],
    mixer: [[7,4],[6,5],[6,3],[6,6],[12,3]],
    output: [[5,5],[6,3],[6,2],[4,3]],
    mic: [[5,4],[6,3],[6,2]],
    gauges: [[12,3],[8,3],[6,3]],
    cpuGraph: [[4,3],[4,2],[6,2],[12,2],[6,3]],
    gpuGraph: [[4,3],[4,2],[6,2],[12,2],[6,3]],
    netGraph: [[4,3],[4,2],[6,2],[12,2],[6,3]],
    temps: [[4,3],[4,2],[6,2]],
    fans: [[4,3],[4,2],[6,2]],
    disks: [[5,3],[4,2],[6,2],[4,3]],
    procs: [[7,5],[6,3],[6,5],[12,3],[6,6]],
    updates: [[5,2],[6,2],[8,2],[12,2]],
    ping: [[2,2],[4,2]],
    kernel: [[5,2],[4,2],[6,2]],
    profile: [[5,2],[4,2],[6,2]],
    steam: [[12,4],[6,3],[8,3],[12,3]],
    obs: [[5,3],[6,3],[8,3]],
    gamemode: [[4,2],[6,2]],
    mangohud: [[4,2],[6,2]],
    discord: [[5,2],[4,2],[6,2]],
    firefox: [[4,2],[6,2]],
    controller: [[4,2]],
    rss: [[6,4],[6,3],[4,3],[12,3]],
    quote: [[6,2],[12,2],[4,3]],
    photo: [[4,4],[4,3],[6,3],[4,2],[2,2]],
    battery: [[3,2],[4,2],[2,2]],
    hero: [[12,4],[11,3]],
    ambis: [[6,4],[4,3]],
    sounds: [[12,3],[4,3]],
    sun: [[4,3],[3,3]],
    countdown: [[3,3],[2,3]],
    habits: [[5,3]],
    gallery: [[12,4],[4,3]],
    downloads: [[5,3],[4,2]],
    folders: [[6,2],[4,2]],
    cmds: [[5,4],[4,3]],
    servers: [[5,4],[4,2]],
    screentime: [[5,4],[4,3]],
    pray: [[6,5],[5,4],[8,5],[12,5]],
    github: [[6,3],[5,3]]
};

var file = {
    ident: "Ident",
    power: "Power",
    toggles: "Toggles",
    media: "Media",
    viz: "Viz",
    modes: "Modes",
    sliders: "Sliders",
    weather: "Weather",
    devices: "Devices",
    screen: "Screen",
    phone: "Phone",
    notifs: "Notifs",
    calendar: "Calendar",
    events: "Events",
    tasks: "Tasks",
    notes: "Notes",
    timer: "Pomodoro",
    stopwatch: "Stopwatch",
    clocks: "Clocks",
    calc: "Calc",
    clip: "Clip",
    picker: "Picker",
    shots: "Shots",
    mixer: "Mixer",
    output: "Output",
    mic: "Mic",
    gauges: "Gauges",
    cpuGraph: "Graph",
    gpuGraph: "Graph",
    netGraph: "Graph",
    temps: "KeyValues",
    fans: "KeyValues",
    disks: "KeyValues",
    procs: "Procs",
    updates: "Updates",
    ping: "Ping",
    kernel: "Kernel",
    profile: "Profile",
    steam: "Steam",
    obs: "Obs",
    gamemode: "GameModeTile",
    mangohud: "MangoHud",
    discord: "Discord",
    firefox: "Firefox",
    controller: "Controller",
    rss: "Rss",
    quote: "Quote",
    photo: "Photo",
    battery: "Battery",
    hero: "Hero",
    ambis: "Ambis",
    sounds: "Sounds",
    sun: "Sun",
    countdown: "Countdown",
    habits: "Habits",
    gallery: "Gallery",
    downloads: "Downloads",
    folders: "Folders",
    cmds: "Cmds",
    servers: "Servers",
    screentime: "ScreenTime",
    pray: "Prayers",
    github: "Github"
};

var names = {
    ident: ["Identité","Profile"],
    power: ["Alimentation","Power"],
    toggles: ["Raccourcis rapides","Quick toggles"],
    media: ["Lecteur","Player"],
    viz: ["Visualiseur","Visualizer"],
    modes: ["Modes","Modes"],
    sliders: ["Volume et luminosité","Volume & brightness"],
    weather: ["Météo","Weather"],
    devices: ["Batteries des périphériques","Device batteries"],
    screen: ["Écran","Monitor"],
    phone: ["Téléphone","Phone"],
    notifs: ["Notifications","Notifications"],
    calendar: ["Calendrier","Calendar"],
    events: ["Aujourd'hui","Today"],
    tasks: ["Tâches","Tasks"],
    notes: ["Notes","Notes"],
    timer: ["Pomodoro","Pomodoro"],
    stopwatch: ["Chronomètre","Stopwatch"],
    clocks: ["Horloges du monde","World clocks"],
    calc: ["Calculatrice","Calculator"],
    clip: ["Presse-papiers","Clipboard"],
    picker: ["Pipette de couleur","Color picker"],
    shots: ["Captures","Screenshots"],
    mixer: ["Volume par appli","Per-app volume"],
    output: ["Sortie audio","Audio output"],
    mic: ["Micro","Microphone"],
    gauges: ["Jauges principales","Main gauges"],
    cpuGraph: ["Graphique CPU","CPU graph"],
    gpuGraph: ["Graphique GPU","GPU graph"],
    netGraph: ["Graphique réseau","Network graph"],
    temps: ["Températures","Temperatures"],
    fans: ["Ventilateurs","Fans"],
    disks: ["Disques","Drives"],
    procs: ["Processus","Processes"],
    updates: ["Mises à jour","Updates"],
    ping: ["Latence","Latency"],
    kernel: ["Système","System"],
    profile: ["Profil d'énergie","Power profile"],
    steam: ["Steam","Steam"],
    obs: ["OBS Studio","OBS Studio"],
    gamemode: ["GameMode","GameMode"],
    mangohud: ["MangoHud","MangoHud"],
    discord: ["Discord","Discord"],
    firefox: ["Firefox","Firefox"],
    controller: ["Manette","Controller"],
    rss: ["Flux RSS","RSS feed"],
    quote: ["Citation du jour","Quote of the day"],
    photo: ["Cadre photo","Photo frame"],
    battery: ["Batterie","Battery"],
    hero: ["Bandeau","Banner"],
    ambis: ["Ambiances","Ambiances"],
    sounds: ["Bruits de fond","Background sounds"],
    sun: ["Soleil","Sun"],
    countdown: ["Compte à rebours","Countdown"],
    habits: ["Habitudes","Habits"],
    gallery: ["Dernières captures","Latest captures"],
    downloads: ["Téléchargements","Downloads"],
    folders: ["Dossiers rapides","Quick folders"],
    cmds: ["Mes commandes","My commands"],
    servers: ["Serveurs","Servers"],
    screentime: ["Temps d'écran","Screen time"],
    pray: ["Prières","Prayers"],
    github: ["GitHub","GitHub"]
};

var icons = {
    ident: "home",
    power: "power",
    toggles: "wifi",
    media: "music",
    viz: "wave",
    modes: "layers",
    sliders: "vol",
    weather: "sun",
    devices: "mouse",
    screen: "monitor",
    phone: "phone",
    notifs: "bell",
    calendar: "calendar",
    events: "clock",
    tasks: "list",
    notes: "note",
    timer: "timer",
    stopwatch: "watch",
    clocks: "globe",
    calc: "calc",
    clip: "clip",
    picker: "pipette",
    shots: "scan",
    mixer: "sliders",
    output: "headphones",
    mic: "mic",
    gauges: "gauge",
    cpuGraph: "cpu",
    gpuGraph: "gauge",
    netGraph: "net",
    temps: "thermo",
    fans: "fan",
    disks: "ssd",
    procs: "list",
    updates: "download",
    ping: "globe",
    kernel: "term",
    profile: "zap",
    steam: "pad",
    obs: "rec",
    gamemode: "rocket",
    mangohud: "gauge",
    discord: "headset",
    firefox: "globe",
    controller: "pad",
    rss: "rss",
    quote: "quote",
    photo: "image",
    battery: "zap",
    hero: "image",
    ambis: "palette",
    sounds: "wave",
    sun: "sunset",
    countdown: "calendar",
    habits: "check",
    gallery: "image",
    downloads: "download",
    folders: "folder",
    cmds: "term",
    servers: "ssd",
    screentime: "eye",
    pray: "mosque",
    github: "layers"
};

// tuiles posées sans fond : leurs boutons sont déjà des cartes
var bare = { toggles: true, sliders: true, shots: true };

var categories = [
 [
  "new",
  "Nouvelles",
  "New",
  [
   "pray",
   "hero",
   "ambis",
   "sounds",
   "sun",
   "countdown",
   "habits",
   "gallery",
   "downloads",
   "folders",
   "cmds",
   "servers",
   "screentime",
   "github"
  ]
 ],
 [
  "dev",
  "Appareils",
  "Devices",
  [
   "ident",
   "power",
   "toggles",
   "modes",
   "devices",
   "screen",
   "phone",
   "battery"
  ]
 ],
 [
  "media",
  "Média",
  "Media",
  [
   "media",
   "sliders",
   "viz",
   "mixer",
   "output",
   "mic",
   "sounds"
  ]
 ],
 [
  "prod",
  "Productivité",
  "Productivity",
  [
   "notifs",
   "calendar",
   "events",
   "pray",
   "tasks",
   "notes",
   "timer",
   "stopwatch",
   "countdown",
   "habits",
   "clocks",
   "calc",
   "clip",
   "picker",
   "shots",
   "gallery",
   "downloads",
   "folders",
   "cmds"
  ]
 ],
 [
  "sys",
  "Système",
  "System",
  [
   "gauges",
   "cpuGraph",
   "gpuGraph",
   "netGraph",
   "temps",
   "fans",
   "disks",
   "procs",
   "updates",
   "ping",
   "kernel",
   "profile",
   "servers",
   "screentime",
   "github"
  ]
 ],
 [
  "game",
  "Jeu",
  "Gaming",
  [
   "steam",
   "obs",
   "gamemode",
   "mangohud",
   "discord",
   "firefox",
   "controller"
  ]
 ],
 [
  "misc",
  "Divers",
  "Misc",
  [
   "hero",
   "ambis",
   "weather",
   "sun",
   "rss",
   "quote",
   "photo"
  ]
 ]
];
function isNew(id) { return categories[0][3].indexOf(id) >= 0 }

// Tuile visible sur cette machine ? (hw = contenu de hardware.json, vide = on montre tout)
function available(id, hw) {
    if (!hw || !hw.apps) return id !== "battery" && id !== "controller";
    var a = hw.apps;
    switch (id) {
    case "battery": return !!hw.battery;
    case "fans": return hw.fans && hw.fans.length > 0;
    case "steam": return !!a.steam;
    case "mangohud": return !!a.mangohud;
    case "obs": return !!a.obs;
    case "discord": return !!a.discord;
    case "firefox": return !!a.firefox;
    case "controller": return !!hw.gamepad;
    case "phone": return !!a.kdeconnect;
    case "screen": return !!(hw.ddc || hw.backlight);
    case "gamemode": return !!a.gamemode;
    default: return true;
    }
}


function P(l) { return l.map(function (x) { return { id: x[0], col: x[1], row: x[2], cs: x[3], rs: x[4] }; }); }
var base = {"home":[["hero",0,0,12,4],["toggles",0,4,5,5],["media",5,4,5,5],["sliders",10,4,2,5],["modes",0,9,6,3],["devices",6,9,3,3],["timer",9,9,3,3]],"agenda":[["notifs",0,0,6,6],["tasks",0,6,6,6],["calendar",6,0,6,6],["events",6,6,6,4],["clocks",6,10,6,2]],"audio":[["media",0,0,7,5],["output",7,0,5,5],["mixer",0,5,7,4],["mic",7,5,5,4],["sounds",0,9,12,3]],"sys":[["gauges",0,0,12,3],["cpuGraph",0,3,4,3],["gpuGraph",4,3,4,3],["netGraph",8,3,4,3],["procs",0,6,7,5],["updates",7,6,5,2],["disks",7,8,5,3],["temps",0,11,4,3],["fans",4,11,4,3],["servers",8,11,4,3],["kernel",0,14,5,2],["profile",5,14,5,2],["ping",10,14,2,2]],"apps":[["steam",0,0,12,4],["discord",0,4,5,2],["firefox",5,4,4,2],["phone",9,4,3,2],["shots",0,6,12,2],["gallery",0,8,12,4]]};
function defaultPages() { var o = {}; for (var k in base) o[k] = P(base[k]); return o; }
function gamePages() { var p = defaultPages(); p.home = P([["gauges",0,0,12,3],["media",0,3,7,4],["discord",7,3,5,2],["gamemode",7,5,5,2],["steam",0,7,10,4],["sliders",10,7,2,4]]); return p; }
function workPages() { var p = defaultPages(); p.home = P([["hero",0,0,12,4],["tasks",0,4,5,5],["events",5,4,4,5],["timer",9,4,3,3],["ping",9,7,3,2],["clip",0,9,5,4],["notes",5,9,4,4],["countdown",9,9,3,4]]); return p; }

// Taille libre : de la plus petite taille prévue pour la tuile jusqu'à 12 colonnes x 12 rangées.
var MAX_ROWS = 12;
function minSize(id) {
    var c = COLS, r = MAX_ROWS;
    sizes[id].forEach(function (s) { c = Math.min(c, s[0]); r = Math.min(r, s[1]); });
    return [c, r];
}
function snap(id, cs, rs) {
    var m = minSize(id);
    return [Math.max(m[0], Math.min(COLS, cs)), Math.max(m[1], Math.min(MAX_ROWS, rs))];
}

// Ancienne grille (6 colonnes) vers la nouvelle : deux fois plus large, même hauteur à l'écran.
function convert(list) {
    var H = { 1: 2, 2: 3, 3: 5, 4: 6, 5: 7, 6: 9 };
    var l = list.filter(function (t) { return sizes[t.id]; }).map(function (t) {
        var s = snap(t.id, t.cs * 2, H[t.rs] || 3);
        var o = { id: t.id, cs: s[0], rs: s[1] };
        if (t.col !== undefined && t.col !== null && t.row !== undefined && t.row !== null) { o.col = t.col * 2; o.row = Math.round(t.row * 84 / 62); }
        return o;
    });
    var p = place(l, -1);
    l.forEach(function (t, i) { t.col = p.pos[i].col; t.row = p.pos[i].row; });
    return l;
}

// Placement libre sur 12 colonnes (éditeur) : une tuile qui a une case (col, row) s'y pose ; si la
// place est prise, elle descend dans sa colonne jusqu'à la première place libre. La tuile « first »
// (celle qu'on déplace ou redimensionne) passe avant les autres : ce sont les autres qui s'écartent.
// Les tuiles sans case (anciennes dispositions, nouvelles tuiles) prennent la première place libre.
// Renvoie { pos: [{row, col}] dans l'ordre de la liste, rows: hauteur occupée }.
function place(list, first) {
    var occ = [], pos = new Array(list.length), rows = 0;
    function free(r, c, w, h) {
        if (c < 0 || c + w > COLS) return false;
        for (var y = r; y < r + h; y++) for (var x = c; x < c + w; x++) if (occ[y] && occ[y][x]) return false;
        return true;
    }
    function mark(i, r, c) {
        var t = list[i];
        for (var y = r; y < r + t.rs; y++) { occ[y] = occ[y] || []; for (var x = c; x < c + t.cs; x++) occ[y][x] = true; }
        pos[i] = { row: r, col: c }; rows = Math.max(rows, r + t.rs);
    }
    function atSpot(i) {
        var t = list[i]; if (t.col === undefined || t.col === null || t.row === undefined || t.row === null) return;
        var c = Math.max(0, Math.min(COLS - t.cs, t.col)), r = Math.max(0, t.row);
        while (!free(r, c, t.cs, t.rs) && r < 400) r++;
        mark(i, r, c);
    }
    var fi = -1;
    list.forEach(function (t, i) { if (t.idx === first) fi = i; });
    if (fi >= 0) atSpot(fi);
    list.forEach(function (t, i) { if (i !== fi) atSpot(i); });
    list.forEach(function (t, i) {
        if (pos[i]) return;
        for (var r = 0; r < 400; r++) for (var c = 0; c + t.cs <= COLS; c++) if (free(r, c, t.cs, t.rs)) { mark(i, r, c); return; }
    });
    return { pos: pos, rows: rows };
}


// ---- grille d'avant (v3) : sert seulement à savoir si une disposition avait été modifiée
function P3(arr) { return arr.map(function (x) { return { id: x[0], cs: x[1], rs: x[2] }; }); }

function old3() {
    return {
        home: P3([["ident", 2, 1], ["power", 2, 1], ["profile", 2, 1], ["toggles", 3, 1], ["media", 3, 2], ["sliders", 3, 1], ["modes", 6, 1], ["weather", 2, 1], ["devices", 2, 1], ["timer", 2, 1], ["battery", 2, 1]]),
        agenda: P3([["notifs", 3, 4], ["calendar", 3, 3], ["events", 3, 1], ["tasks", 3, 2], ["clocks", 3, 1]]),
        audio: P3([["mixer", 3, 3], ["output", 3, 2], ["mic", 3, 1]]),
        sys: P3([["gauges", 6, 2], ["cpuGraph", 2, 1], ["gpuGraph", 2, 1], ["netGraph", 2, 1], ["temps", 2, 1], ["fans", 2, 1], ["disks", 2, 1], ["procs", 3, 3], ["updates", 3, 1], ["kernel", 2, 1], ["ping", 1, 1]]),
        apps: P3([["steam", 3, 2], ["obs", 3, 2], ["gamemode", 2, 1], ["discord", 2, 1], ["firefox", 2, 1], ["shots", 6, 1]])
    };
}

function old3game() {
    var p = old3();
    p.home = P3([["power", 2, 1], ["gamemode", 2, 1], ["mangohud", 2, 1], ["gauges", 6, 2], ["media", 3, 2], ["discord", 3, 1], ["profile", 3, 1]]);
    return p;
}

function old3work() {
    var p = old3();
    p.home = P3([["ident", 2, 1], ["power", 2, 1], ["timer", 2, 1], ["tasks", 3, 2], ["events", 3, 1], ["notes", 3, 1], ["toggles", 6, 1], ["sliders", 6, 1]]);
    return p;
}


function customised(id, set) {
    var o = id === "game" ? old3game() : id === "work" ? old3work() : old3();
    function flat(p) { return JSON.stringify((p || []).map(function (t) { return [t.id, t.cs, t.rs]; })); }
    for (var k in o) if (set[k] && flat(set[k]) !== flat(o[k])) return true;
    return false;
}
