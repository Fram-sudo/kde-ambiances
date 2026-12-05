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
    readonly property var t: Amb.byId(id)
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
        th.pending = newId
        const nt = Amb.byId(newId)
        ShellState.veilColor = nt.bg; ShellState.veilAcc = nt.acc; ShellState.veilText = nt.tx
        ShellState.veilName = nt.name; ShellState.veilFont = nt.fontDisplay
        ShellState.veil = 1
        th.t0 = Date.now()
        startTimer.restart()
    }
    Timer { id: startTimer; interval: 560; onTriggered: { applyProc.running = true; safety.restart() } }
    Process {
        id: applyProc
        command: [Quickshell.env("HOME") + "/.local/bin/ambiance", "set", th.pending]
        onExited: { th.id = th.pending; lift.interval = Math.max(200, th.t0 + 1500 - 380 - Date.now()); lift.restart() }
    }
    Timer { id: lift; interval: 380; onTriggered: { safety.stop(); ShellState.veil = 0 } }
    Timer { id: safety; interval: 6000; onTriggered: ShellState.veil = 0 }   // jamais d'écran bloqué
}
