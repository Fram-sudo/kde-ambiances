pragma Singleton
// Ambiance active : couleurs, arrondis, polices. Suit ~/.config/ambiances/current (écrit par
// « ambiance set »), donc tout change en même temps : coque, KDE, fond, verrouillage.
import QtQuick
import Quickshell
import Quickshell.Io
import "Ambiances.js" as Amb

Singleton {
    id: th
    property string id: Amb.defaultId
    readonly property var list: Amb.list
    // ambiances claires passées en sombre (réglage dans le centre) : même fond d'écran, reste sombre.
    // « frozen » garde l'ancien état le temps que le voile couvre l'écran : tout change d'un coup dessous.
    property var frozen: null
    readonly property var darkIds: frozen || Config.darkLight || []
    // police du système choisie dans les réglages (Inter...) : remplace la police de texte de l'ambiance
    // partout ; la police des titres et de l'heure reste celle de l'ambiance
    function merged(i, ids) {
        const b = Amb.byId(i)
        const m = b.dark && ids.indexOf(i) >= 0 ? Object.assign({}, b, b.dark) : b
        return matter(Config.sysFont ? Object.assign({}, m, { fontBody: Config.sysFont }) : m)
    }
    // matière v4 : tout ce qui se pose sur le verre est une teinte de la couleur du texte, plus ou moins
    // forte (tl = tuile, surf = bouton, track = piste). Mêmes noms qu'avant : toutes les tuiles suivent.
    function hx(c, a) { const q = Qt.color(c), h = v => Math.round(v * 255).toString(16).padStart(2, "0"); return "#" + h(a) + h(q.r) + h(q.g) + h(q.b) }
    function blend(a, b, k) { const A = Qt.color(a), B = Qt.color(b), h = v => Math.round(v * 255).toString(16).padStart(2, "0"); return "#" + h(A.r * k + B.r * (1 - k)) + h(A.g * k + B.g * (1 - k)) + h(A.b * k + B.b * (1 - k)) }
    function matter(m) {
        const L = !!m.light
        const o = Object.assign({}, m, { mu: blend(m.mu, m.tx, 0.88), tl: hx(m.tx, L ? 0.05 : 0.06), surf: hx(m.tx, L ? 0.08 : 0.10),
            track: hx(m.tx, L ? 0.14 : 0.17), line: hx(m.tx, 0.34), soft: hx(m.acc, L ? 0.15 : 0.20), at: L ? m.acc : blend(m.acc, "#ffffff", 0.88) })
        return Object.assign(o, robe(o, clair(m.bg)))
    }
    // le style, au choix dans Réglages > Pastilles et dock. btn = bouton (btnH au survol), card = carte Wi-Fi et compagnie,
    // on = la même allumée (onInk, onSub : ses textes ; dot, dotInk : son icône), nav = page ou choix en cours,
    // seg = la case choisie, piste = champ ou rainure, info = cadre qui ne se clique pas, carte = élément d'une liste
    readonly property string style: ["verre", "epure", "trait", "ambiance"].indexOf(Config.style) >= 0 ? Config.style : "classique"
    function robe(o, l) {
        const X = a => hx(o.tx, a), A = a => hx(o.acc, a), W = a => hx("#ffffff", a), ink = blend(o.at, o.tx, 0.5)
        if (style === "classique") return { btn: o.surf, btnH: o.track, card: o.tl, on: o.tl, onH: o.track, onInk: o.tx, onSub: o.mu, dotOff: o.surf, dot: o.acc, dotInk: o.af, nav: o.soft, navInk: o.at, seg: o.acc, segInk: o.af, piste: o.surf, info: o.tl, carte: o.surf }
        const c = { onInk: o.tx, onSub: o.mu, dotOff: X(0.09), dot: o.acc, dotInk: o.af, navInk: ink, segInk: ink, piste: X(0.08), info: o.tl, carte: o.tl }
        if (style === "epure") Object.assign(c, { btn: X(0.07), btnH: X(0.13), on: o.acc, onH: hx(o.acc, 0.9), onInk: o.af, onSub: blend(o.af, o.acc, 0.82), dot: hx(o.af, 0.16), nav: X(0.10), piste: X(0.06), info: X(0), carte: X(0.045) })
        else if (style === "trait") Object.assign(c, { btn: X(0.012), btnH: X(0.07), on: A(0.13), onH: A(0.2), nav: A(0.13), piste: X(0), info: X(0), carte: X(0) })
        else if (style === "ambiance") Object.assign(c, { btn: A(0.13), btnH: A(0.22), on: A(0.34), onH: A(0.42), nav: A(0.26), piste: A(0.11), info: A(0.07), carte: A(0.07) })
        else Object.assign(c, { btn: W((0.06 + l * 0.36) * 0.32), btnH: W((0.06 + l * 0.36) * 0.4), on: A(0.26), onH: A(0.32), nav: W(0.05 + l * l * 0.5) })
        return Object.assign({ card: c.btn, seg: c.nav }, c)
    }
    function clair(bg) { const c = Qt.color(bg), l = x => x <= 0.04 ? x / 12.92 : Math.pow((x + 0.055) / 1.055, 2.4); return Math.cbrt(0.2126 * l(c.r) + 0.7152 * l(c.g) + 0.0722 * l(c.b)) }
    readonly property real clarity: clair(t.bg)
    readonly property var t: merged(id, darkIds)
    readonly property bool hasDark: !!Amb.byId(id).dark
    readonly property bool isDark: hasDark && darkIds.indexOf(id) >= 0
    function setDark(on) {
        if (!hasDark || applyProc.running || on === isDark) return
        frozen = (Config.darkLight || []).slice()
        const l = (Config.darkLight || []).filter(x => x !== id)
        if (on) l.push(id)
        Config.darkLight = l
        go(id)
    }
    // la surface des pastilles, rendue opaque (pas de flou derrière une surface au-dessus des fenêtres)
    readonly property color solid: Qt.tint(fond, t.surf)
    readonly property bool dark: { const c = Qt.color(t.bg); return 0.299 * c.r + 0.587 * c.g + 0.114 * c.b < 0.5 }
    // verre : couleur de l'ambiance, un peu transparente (le flou vient de KWin)
    readonly property real glassA: !Config.glass ? 1 : t.light ? 0.82 : isDark ? 0.90 : 0.76
    readonly property color fond: style === "ambiance" ? blend(t.bg, t.acc, 0.87) : t.bg      // Ambiance : les panneaux prennent la couleur du fond d'écran
    readonly property color glass: Qt.rgba(fond.r, fond.g, fond.b, glassA)
    // contour clair, au choix dans Réglages > Ambiances : [ambiance claire, ambiance sombre]
    readonly property var rims: ({ brillant: [0.55, 0.10, 0.95, 0.26], adouci: [0.22, 0.05, 0.35, 0.09], aucun: [0, 0, 0, 0] })[Config.rim] || [0.55, 0.10, 0.95, 0.26]
    readonly property color edge: rimOf(rims[t.light ? 0 : 1], 0.2)
    readonly property color edgeTop: rimOf(rims[t.light ? 2 : 3], 0)
    function rimOf(a, k) { const x = Qt.color(t.tx), c = Qt.color(t.acc), off = Config.rim === "aucun"
        return style === "epure" || off ? Qt.rgba(1, 1, 1, 0) : style === "trait" ? Qt.rgba(x.r, x.g, x.b, k) : style === "ambiance" ? Qt.rgba(c.r, c.g, c.b, Math.min(0.6, a * 1.6)) : Qt.rgba(1, 1, 1, a) }
    readonly property real rp: Math.min(23, t.radius)          // pastilles
    readonly property real rd: Math.min(30, t.radius + 6)      // dock
    readonly property real rc: Math.max(10, t.radius - 6)      // tuiles
    readonly property color shadow: dark ? Qt.rgba(0, 0, 0, 0.42) : Qt.rgba(Qt.color(t.tx).r, Qt.color(t.tx).g, Qt.color(t.tx).b, 0.13)
    readonly property real accentK: Math.max(0.4, Math.min(1, (Config.accentIntensity || 100) / 100))
    readonly property color acc: Qt.tint(t.bg, Qt.rgba(Qt.color(t.acc).r, Qt.color(t.acc).g, Qt.color(t.acc).b, accentK))

    FileView {
        path: Quickshell.env("HOME") + "/.config/ambiances/current"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: { const s = text().trim(); if (s && Amb.indexOf(s) >= 0) th.id = s }
    }

    // change d'ambiance pour tout le système : voile, application en une fois, puis le voile se lève
    property string pending: ""
    property double t0: 0
    function apply(newId) {
        if (applyProc.running || newId === th.id) return
        go(newId)
    }
    function go(newId) {
        th.pending = newId
        const nt = merged(newId, Config.darkLight || [])
        ShellState.veilColor = nt.bg; ShellState.veilAcc = nt.acc; ShellState.veilText = nt.tx
        ShellState.veilId = nt.id; ShellState.veilName = nt.name; ShellState.veilFont = nt.fontDisplay
        ShellState.veil = 1
        th.t0 = Date.now()
        startTimer.restart()
    }
    Timer { id: startTimer; interval: 560; onTriggered: { applyProc.running = true; safety.restart() } }
    Process {
        id: applyProc
        // la liste des ambiances en sombre est écrite pour appliquer.sh, puis on applique
        command: ["sh", "-c", 'mkdir -p "$HOME/.config/ambiances" && printf "%s\\n" "$@" > "$HOME/.config/ambiances/sombre" && exec "$HOME/.local/bin/ambiance" set "$0"',
                  th.pending].concat(Config.darkLight || [])
        onExited: { th.id = th.pending; th.frozen = null; lift.interval = Math.max(200, th.t0 + 1500 - 380 - Date.now()); lift.restart() }
    }
    Timer { id: lift; interval: 380; onTriggered: { safety.stop(); ShellState.veil = 0 } }
    Timer { id: safety; interval: 6000; onTriggered: { ShellState.veil = 0; th.frozen = null } }   // jamais d'écran bloqué

    // à l'ouverture de session : on repart toujours de l'ambiance par défaut (réglages > Ambiance par
    // défaut), quelle que soit celle qu'on avait en quittant. Une seule fois par session : le témoin
    // vit dans /run/user (vidé à la déconnexion), donc un redémarrage de la coque ne change rien.
    Process {
        id: bootProc
        // une session = un gestionnaire de session KDE (ksmserver) : son numéro sert de repère, même pour une
        // reconnexion immédiate. Repère identique = la coque a juste redémarré : pas d'accueil.
        command: ["sh", "-c", 'p=$(pgrep -u "$USER" -x ksmserver | head -1); [ -n "$p" ] || p=$(pgrep -u "$USER" -x plasmashell | head -1); m="$HOME/.cache/ambiances/session"; mkdir -p "${m%/*}"; [ "$(cat "$m" 2>/dev/null)" = "$p" ] && exit 0; echo "$p" > "$m"; echo "first $(cat "$HOME/.config/ambiances/default" 2>/dev/null)"']
        stdout: StdioCollector { onStreamFinished: {
            const w = text.trim().split(/\s+/)
            if (w[0] !== "first") { ShellState.greet = false; return }
            ShellState.greet = true          // accueil « Bonjour … » (Greeting.qml)
            const d = w[1] || ""
            bootApply.target = d && Amb.indexOf(d) >= 0 ? d : ""
            bootApply.restart()
        } }
    }
    // l'ambiance par défaut s'applique sous l'accueil, une fois les lettres affichées
    Timer { id: bootApply; property string target: ""; interval: 900; onTriggered: {
        if (Config.dayOn) { Config.dayHold = ""; Config.dayDone = ""; Day.redo() }       // l'ambiance suit la journée : c'est elle qui décide
        else if (target && target !== th.id) th.go(target) } }
    readonly property bool busy: applyProc.running || startTimer.running
    Component.onCompleted: bootProc.running = true
}
