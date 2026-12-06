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
        return Config.sysFont ? Object.assign({}, m, { fontBody: Config.sysFont }) : m
    }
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
    readonly property color solid: Qt.tint(t.bg, t.surf)
    readonly property bool dark: { const c = Qt.color(t.bg); return 0.299 * c.r + 0.587 * c.g + 0.114 * c.b < 0.5 }
    readonly property color shadow: dark ? Qt.rgba(0, 0, 0, 0.35) : Qt.rgba(Qt.color(t.tx).r, Qt.color(t.tx).g, Qt.color(t.tx).b, 0.13)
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
        ShellState.veilName = nt.name; ShellState.veilFont = nt.fontDisplay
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
            if (d && Amb.indexOf(d) >= 0 && d !== th.id) bootApply.restart()
            bootApply.target = d
        } }
    }
    // l'ambiance par défaut s'applique sous l'accueil, une fois les lettres affichées
    Timer { id: bootApply; property string target: ""; interval: 900; onTriggered: if (target && target !== th.id) th.go(target) }
    Component.onCompleted: bootProc.running = true
}
