pragma Singleton
// Ce qui tourne en arrière-plan : le temps d'écran (une minute par appli active), et ce que l'écran
// verrouillé a le droit de montrer (~/.config/ambiances/verrou.json, lisible par toi seul).
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: w
    property bool idle: false           // plus de souris ni de clavier depuis un moment (IdleWarn)
    function start() {}                 // appelé par shell.qml : un singleton n'existe que si on s'en sert

    Timer { interval: 60000; repeat: true; running: true
        onTriggered: {
            if (w.idle || Bridge.locked) return
            const a = ShellState.activeWin; if (!a) return
            const id = String(a.appId || a.cls || "").replace(/\.desktop$/, ""); if (!id) return
            Quickshell.execDetached([ShellState.bin + "ambiance-helper", "screentime", id])
        } }

    readonly property string lockData: {
        const t = Theme.t, n = Config.lockNotif, list = Notifs.history.slice(0, Notifs.unread)
        return JSON.stringify({ id: Theme.id, fr: Config.fr, h12: Config.use12h, glass: Config.glass, wall: Config.lockWall === "fixe" || Config.wallMode === "fixe" ? "fixe" : "anim", emblems: Config.lockEmblems, music: Config.lockMusic, reduced: Motion.reduced,
            t: { bg: t.bg, tx: t.tx, mu: t.mu, acc: t.acc, af: t.af, at: t.at, surf: t.surf, track: t.track, tl: t.tl, light: !!t.light, radius: t.radius, radiusTile: t.radiusTile, fontBody: t.fontBody, fontDisplay: t.fontDisplay },
            count: n === "rien" ? 0 : list.length, icons: n === "rien" ? [] : list.map(x => String(x.icon || "")).filter((x, i, l) => x && l.indexOf(x) === i).slice(0, 3),
            notifs: n === "contenu" ? list.slice(0, 3).map(x => ({ icon: String(x.icon || ""), app: x.app, title: String(x.summary).slice(0, 80), body: String(x.body).replace(/<[^>]*>/g, "").slice(0, 120) })) : [],
            weather: Config.lockWeather && Info.cur ? { t: Info.cur.t, icon: Info.icon(Info.cur.code, Info.night(Info.now.getHours())), city: Info.city } : null,
            name: Info.firstName, avatar: String(ShellState.avatarUrl || "").replace(/\?.*$/, "") })
    }
    onLockDataChanged: if (Config.loaded) later.restart()
    Connections { target: Config; function onLoadedChanged() { later.restart() } }
    Timer { id: later; interval: 700; onTriggered: { if (put.running) { restart(); return } put.command = [ShellState.bin + "ambiance-helper", "lock-state", w.lockData]; put.running = true } }
    Process { id: put }
}
