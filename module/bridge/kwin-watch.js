// Pont KWin -> coque Ambiances. KWin n'offre pas aux autres programmes la liste des fenêtres :
// ce script la pousse (en JSON) au service ambiance-bridge sur le bus de session, à chaque changement.
const BUS = "fr.framana.Ambiances", PATH = "/Bridge", IFACE = "fr.framana.Ambiances.Bridge";

function tracked(w) {
    return w && w.normalWindow && !w.skipTaskbar && !w.specialWindow && !w.dock && !w.desktopWindow;
}
// la fenêtre cache tout son écran, sans laisser voir un bout du fond (ni bord, ni transparence)
function full(w) {
    try {
        if (w.opacity < 1) return false;
        const g = w.frameGeometry, o = w.output && w.output.geometry;
        if (!g || !o) return false;
        const ix = Math.max(0, Math.min(g.x + g.width, o.x + o.width) - Math.max(g.x, o.x));
        const iy = Math.max(0, Math.min(g.y + g.height, o.y + o.height) - Math.max(g.y, o.y));
        return ix * iy >= 0.998 * o.width * o.height;
    } catch (e) { return false; }
}
function info(w) {
    return {
        id: String(w.internalId),
        appId: String(w.desktopFileName || ""),
        cls: String(w.resourceClass || ""),
        title: String(w.caption || ""),
        minimized: !!w.minimized,
        attention: !!w.demandsAttention,   // l'appli demande qu'on la regarde (elle n'a pas le droit de passer devant toute seule)
        fullScreen: !!w.fullScreen,
        desktops: w.onAllDesktops ? ["*"] : (w.desktops || []).map(d => String(d.id)),
        output: w.output ? String(w.output.name) : "",
        full: full(w)
    };
}
function sendWindows() {
    const list = [];
    for (const w of workspace.windowList()) if (tracked(w)) list.push(info(w));
    callDBus(BUS, PATH, IFACE, "windows", JSON.stringify(list));
}
function sendActive() {
    const w = workspace.activeWindow;
    callDBus(BUS, PATH, IFACE, "active", JSON.stringify(w && tracked(w) ? info(w) : null));
}
function sendDesktops() {
    const list = workspace.desktops.map(d => ({ id: String(d.id), name: String(d.name) }));
    const outputs = (workspace.screens || []).map(s => String(s.name));
    callDBus(BUS, PATH, IFACE, "desktops", JSON.stringify({ list: list, current: workspace.currentDesktop ? String(workspace.currentDesktop.id) : "", outputs: outputs, showingDesktop: !!workspace.showingDesktop }));
}

// regroupe les rafales de changements (une fenêtre qui s'ouvre en émet plusieurs)
let pending = false;
let timer = null;
try {
    timer = new QTimer();
    timer.singleShot = true;
    timer.interval = 40;
    timer.timeout.connect(() => { pending = false; sendWindows(); sendActive(); });
} catch (e) { timer = null; }
function soon() {
    if (!timer) { sendWindows(); sendActive(); return; }
    if (!pending) { pending = true; timer.start(); }
}

function wire(w) {
    for (const s of ["captionChanged", "minimizedChanged", "demandsAttentionChanged", "fullScreenChanged", "desktopsChanged", "outputChanged", "skipTaskbarChanged", "frameGeometryChanged", "opacityChanged"])
        if (w[s]) w[s].connect(soon);
}
workspace.windowAdded.connect(w => { wire(w); soon(); });
workspace.windowRemoved.connect(soon);
workspace.windowActivated.connect(soon);
workspace.currentDesktopChanged.connect(() => { sendDesktops(); soon(); });
if (workspace.screensChanged) workspace.screensChanged.connect(sendDesktops);
if (workspace.showingDesktopChanged) workspace.showingDesktopChanged.connect(sendDesktops);   // Afficher le bureau : le fond redevient visible
workspace.desktopsChanged.connect(() => { wireDesktops(); sendDesktops(); });
// renommer un bureau ne change pas la liste : on suit le nom de chacun
const wiredD = [];
function wireDesktops() {
    for (const d of workspace.desktops)
        if (wiredD.indexOf(d) < 0 && d.nameChanged) { wiredD.push(d); d.nameChanged.connect(sendDesktops); }
}
wireDesktops();
for (const w of workspace.windowList()) wire(w);
sendWindows(); sendActive(); sendDesktops();
