.pragma library
// Catalogue des tuiles : tailles autorisées (la première est la taille par défaut), nom, icône, catégorie,
// et condition matérielle (la tuile est masquée si le matériel ou l'appli n'est pas détecté).

var sizes = {
    ident: [[2, 1], [3, 1]], power: [[2, 1], [3, 1], [6, 1]], toggles: [[3, 1], [4, 1], [6, 1], [2, 2]], media: [[3, 2], [2, 1], [3, 1], [4, 2], [6, 2]],
    viz: [[3, 1], [2, 1], [6, 1], [3, 2], [6, 2]], modes: [[6, 1], [3, 2]], sliders: [[3, 1], [2, 1], [4, 1], [6, 1]], weather: [[2, 1], [1, 1], [3, 1]],
    devices: [[2, 1], [3, 1], [2, 2]], screen: [[3, 1], [4, 1], [6, 1]], phone: [[2, 1], [3, 1]],
    notifs: [[3, 3], [3, 2], [3, 4], [4, 3], [6, 2]], calendar: [[3, 3], [4, 3], [3, 4]], events: [[3, 1], [6, 1], [3, 2]], tasks: [[3, 2], [2, 2], [3, 3]],
    notes: [[3, 1], [2, 2], [3, 2], [6, 1]], timer: [[2, 1], [3, 1]], stopwatch: [[2, 1], [3, 1]], clocks: [[3, 1], [4, 1], [6, 1], [2, 2]], calc: [[2, 1], [3, 1]],
    clip: [[3, 2], [2, 2]], picker: [[2, 1], [3, 1]], shots: [[3, 1], [4, 1], [6, 1]],
    mixer: [[3, 3], [3, 2], [3, 4], [6, 2]], output: [[3, 2], [3, 1], [2, 2]], mic: [[3, 2], [3, 1]], gauges: [[6, 2], [4, 2], [3, 2]],
    cpuGraph: [[2, 1], [3, 1], [6, 1], [3, 2]], gpuGraph: [[2, 1], [3, 1], [6, 1], [3, 2]], netGraph: [[2, 1], [3, 1], [6, 1], [3, 2]],
    temps: [[2, 1], [3, 1], [2, 2]], fans: [[2, 1], [3, 1], [2, 2]], disks: [[2, 1], [3, 1], [2, 2]], procs: [[3, 2], [3, 3], [6, 2], [3, 4]],
    updates: [[3, 1], [4, 1], [6, 1]], ping: [[1, 1], [2, 1]], kernel: [[2, 1], [3, 1]], profile: [[2, 1], [3, 1]],
    steam: [[3, 2], [4, 2], [6, 2]], obs: [[3, 2], [4, 2]], gamemode: [[2, 1], [3, 1]], mangohud: [[2, 1], [3, 1]], discord: [[2, 1], [3, 1]],
    firefox: [[2, 1], [3, 1]], controller: [[2, 1]], rss: [[3, 2], [2, 2], [6, 2]], quote: [[3, 1], [6, 1], [2, 2]], photo: [[2, 2], [3, 2], [2, 1], [1, 1]],
    battery: [[2, 1], [1, 1]]
};

var file = {
    ident: "Ident", power: "Power", toggles: "Toggles", media: "Media", viz: "Viz", modes: "Modes", sliders: "Sliders", weather: "Weather",
    devices: "Devices", screen: "Screen", phone: "Phone", notifs: "Notifs", calendar: "Calendar", events: "Events", tasks: "Tasks", notes: "Notes",
    timer: "Pomodoro", stopwatch: "Stopwatch", clocks: "Clocks", calc: "Calc", clip: "Clip", picker: "Picker", shots: "Shots", mixer: "Mixer",
    output: "Output", mic: "Mic", gauges: "Gauges", cpuGraph: "Graph", gpuGraph: "Graph", netGraph: "Graph", temps: "KeyValues", fans: "KeyValues",
    disks: "KeyValues", procs: "Procs", updates: "Updates", ping: "Ping", kernel: "Kernel", profile: "Profile", steam: "Steam", obs: "Obs",
    gamemode: "GameModeTile", mangohud: "MangoHud", discord: "Discord", firefox: "Firefox", controller: "Controller", rss: "Rss", quote: "Quote",
    photo: "Photo", battery: "Battery"
};

var names = {
    ident: ["Identité", "Profile"], power: ["Alimentation", "Power"], toggles: ["Raccourcis rapides", "Quick toggles"], media: ["Lecteur", "Player"],
    viz: ["Visualiseur", "Visualizer"], modes: ["Modes", "Modes"], sliders: ["Volume et luminosité", "Volume & brightness"], weather: ["Météo", "Weather"],
    devices: ["Batteries des périphériques", "Device batteries"], screen: ["Écran", "Monitor"], phone: ["Téléphone", "Phone"],
    notifs: ["Notifications", "Notifications"], calendar: ["Calendrier", "Calendar"], events: ["Aujourd'hui", "Today"], tasks: ["Tâches", "Tasks"],
    notes: ["Notes", "Notes"], timer: ["Pomodoro", "Pomodoro"], stopwatch: ["Chronomètre", "Stopwatch"], clocks: ["Horloges du monde", "World clocks"],
    calc: ["Calculatrice", "Calculator"], clip: ["Presse-papiers", "Clipboard"], picker: ["Pipette de couleur", "Color picker"], shots: ["Captures", "Screenshots"],
    mixer: ["Volume par appli", "Per-app volume"], output: ["Sortie audio", "Audio output"], mic: ["Micro", "Microphone"], gauges: ["Jauges principales", "Main gauges"],
    cpuGraph: ["Graphique CPU", "CPU graph"], gpuGraph: ["Graphique GPU", "GPU graph"], netGraph: ["Graphique réseau", "Network graph"],
    temps: ["Températures", "Temperatures"], fans: ["Ventilateurs", "Fans"], disks: ["Disques", "Drives"], procs: ["Processus", "Processes"],
    updates: ["Mises à jour", "Updates"], ping: ["Latence", "Latency"], kernel: ["Système", "System"], profile: ["Profil d'énergie", "Power profile"],
    steam: ["Steam", "Steam"], obs: ["OBS Studio", "OBS Studio"], gamemode: ["GameMode", "GameMode"], mangohud: ["MangoHud", "MangoHud"],
    discord: ["Discord", "Discord"], firefox: ["Firefox", "Firefox"], controller: ["Manette", "Controller"], rss: ["Flux RSS", "RSS feed"],
    quote: ["Citation du jour", "Quote of the day"], photo: ["Cadre photo", "Photo frame"], battery: ["Batterie", "Battery"]
};

var icons = {
    ident: "home", power: "power", toggles: "wifi", media: "music", viz: "wave", modes: "layers", sliders: "vol", weather: "sun", devices: "mouse",
    screen: "monitor", phone: "phone", notifs: "bell", calendar: "calendar", events: "clock", tasks: "list", notes: "note", timer: "timer",
    stopwatch: "watch", clocks: "globe", calc: "calc", clip: "clip", picker: "pipette", shots: "scan", mixer: "sliders", output: "headphones", mic: "mic",
    gauges: "gauge", cpuGraph: "cpu", gpuGraph: "gauge", netGraph: "net", temps: "thermo", fans: "fan", disks: "ssd", procs: "list", updates: "download",
    ping: "globe", kernel: "term", profile: "zap", steam: "pad", obs: "rec", gamemode: "rocket", mangohud: "gauge", discord: "headset", firefox: "globe",
    controller: "pad", rss: "rss", quote: "quote", photo: "image", battery: "zap"
};

var categories = [
    ["sys", "Système", "System", ["gauges", "cpuGraph", "gpuGraph", "netGraph", "temps", "fans", "disks", "procs", "updates", "ping", "kernel", "profile"]],
    ["media", "Média", "Media", ["media", "viz", "mixer", "output", "mic", "sliders"]],
    ["prod", "Productivité", "Productivity", ["calendar", "events", "tasks", "notes", "timer", "stopwatch", "clocks", "calc", "clip", "picker", "shots", "notifs"]],
    ["game", "Jeu", "Gaming", ["steam", "obs", "gamemode", "mangohud", "discord", "firefox", "controller", "modes"]],
    ["dev", "Appareils", "Devices", ["battery", "devices", "phone", "screen", "toggles", "power", "ident"]],
    ["misc", "Divers", "Misc", ["weather", "rss", "quote", "photo"]]
];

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

function P(arr) { return arr.map(function (x) { return { id: x[0], cs: x[1], rs: x[2] }; }); }

function defaultPages() {
    return {
        home: P([["ident", 2, 1], ["power", 2, 1], ["profile", 2, 1], ["toggles", 3, 1], ["media", 3, 2], ["sliders", 3, 1], ["modes", 6, 1], ["weather", 2, 1], ["devices", 2, 1], ["timer", 2, 1], ["battery", 2, 1]]),
        agenda: P([["notifs", 3, 4], ["calendar", 3, 3], ["events", 3, 1], ["tasks", 3, 2], ["clocks", 3, 1]]),
        audio: P([["mixer", 3, 3], ["output", 3, 2], ["mic", 3, 1]]),
        sys: P([["gauges", 6, 2], ["cpuGraph", 2, 1], ["gpuGraph", 2, 1], ["netGraph", 2, 1], ["temps", 2, 1], ["fans", 2, 1], ["disks", 2, 1], ["procs", 3, 3], ["updates", 3, 1], ["kernel", 2, 1], ["ping", 1, 1]]),
        apps: P([["steam", 3, 2], ["obs", 3, 2], ["gamemode", 2, 1], ["discord", 2, 1], ["firefox", 2, 1], ["shots", 6, 1]])
    };
}

function gamePages() {
    var p = defaultPages();
    p.home = P([["power", 2, 1], ["gamemode", 2, 1], ["mangohud", 2, 1], ["gauges", 6, 2], ["media", 3, 2], ["discord", 3, 1], ["profile", 3, 1]]);
    return p;
}

function workPages() {
    var p = defaultPages();
    p.home = P([["ident", 2, 1], ["power", 2, 1], ["timer", 2, 1], ["tasks", 3, 2], ["events", 3, 1], ["notes", 3, 1], ["toggles", 6, 1], ["sliders", 6, 1]]);
    return p;
}

// Taille libre : de la plus petite taille prévue pour la tuile jusqu'à 6 colonnes × 6 rangées.
// Les tailles de la liste restent proposées dans le menu du clic droit.
var MAX_ROWS = 6;
function minSize(id) {
    var c = 6, r = MAX_ROWS;
    sizes[id].forEach(function (s) { c = Math.min(c, s[0]); r = Math.min(r, s[1]); });
    return [c, r];
}
function snap(id, cs, rs) {
    var m = minSize(id);
    return [Math.max(m[0], Math.min(6, cs)), Math.max(m[1], Math.min(MAX_ROWS, rs))];
}

// Placement libre sur 6 colonnes (éditeur) : une tuile qui a une case (col, row) s'y pose ; si la
// place est prise, elle descend dans sa colonne jusqu'à la première place libre. La tuile « first »
// (celle qu'on déplace ou redimensionne) passe avant les autres : ce sont les autres qui s'écartent.
// Les tuiles sans case (anciennes dispositions, nouvelles tuiles) prennent la première place libre.
// Renvoie { pos: [{row, col}] dans l'ordre de la liste, rows: hauteur occupée }.
function place(list, first) {
    var occ = [], pos = new Array(list.length), rows = 0;
    function free(r, c, w, h) {
        if (c < 0 || c + w > 6) return false;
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
        var c = Math.max(0, Math.min(6 - t.cs, t.col)), r = Math.max(0, t.row);
        while (!free(r, c, t.cs, t.rs) && r < 400) r++;
        mark(i, r, c);
    }
    var fi = -1;
    list.forEach(function (t, i) { if (t.idx === first) fi = i; });
    if (fi >= 0) atSpot(fi);
    list.forEach(function (t, i) { if (i !== fi) atSpot(i); });
    list.forEach(function (t, i) {
        if (pos[i]) return;
        for (var r = 0; r < 400; r++) for (var c = 0; c + t.cs <= 6; c++) if (free(r, c, t.cs, t.rs)) { mark(i, r, c); return; }
    });
    return { pos: pos, rows: rows };
}

// Placement "dense" sur 6 colonnes : chaque tuile prend la première place libre.
function pack(list) {
    var occ = [], pos = [];
    function free(r, c, w, h) {
        if (c + w > 6) return false;
        for (var y = r; y < r + h; y++) for (var x = c; x < c + w; x++) if (occ[y] && occ[y][x]) return false;
        return true;
    }
    list.forEach(function (t) {
        var placed = false;
        for (var r = 0; !placed && r < 200; r++) for (var c = 0; c < 6; c++) {
            if (free(r, c, t.cs, t.rs)) {
                for (var y = r; y < r + t.rs; y++) { occ[y] = occ[y] || []; for (var x = c; x < c + t.cs; x++) occ[y][x] = true; }
                pos.push({ row: r, col: c }); placed = true; break;
            }
        }
    });
    return { pos: pos, rows: occ.length };
}
