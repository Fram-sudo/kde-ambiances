pragma Singleton
// L'ambiance suit la journée (éteint au départ) : une ambiance par moment, matin, après-midi, fin de journée et nuit.
// Le changement attend la fin d'un jeu ou d'une vidéo en plein écran. Si tu changes d'ambiance toi-même, on n'y touche
// plus jusqu'au moment suivant, ou jusqu'au lendemain (Config.dayKeep).
import QtQuick
import Quickshell
import "Ambiances.js" as Amb
import "components/PrayFx.js" as Fx

Singleton {
    id: dy
    property date clock: new Date()
    Timer { interval: 15000; repeat: true; running: true; onTriggered: { dy.clock = new Date(); dy.check() } }
    readonly property real hour: clock.getHours() + clock.getMinutes() / 60
    readonly property bool sunOk: !!(Config.cityLat || Config.cityLon)
    readonly property bool sun: Config.dayMode === "soleil" && sunOk
    // début du matin, de l'après-midi, de la fin de journée et de la nuit
    readonly property string today: Qt.formatDate(clock, "yyyy-MM-dd")
    readonly property var hours: {
        if (!sun) return Config.dayHours
        const p = today.split("-").map(Number), T = Fx.times(p[0], p[1], p[2], Config.cityLat, Config.cityLon, -new Date(p[0], p[1] - 1, p[2], 12).getTimezoneOffset() / 60, Fx.method("mwl"), 1, [])
        const up = Math.max(3, Math.min(11, T[1] || 7)), dn = Math.max(14, Math.min(23, ((T[4] % 24) + 24) % 24 || 19))
        return [up, 12, dn - 1, Math.min(23.75, dn + 1)]
    }
    function at(h) { const H = hours; return h < H[0] || h >= H[3] ? 3 : h >= H[2] ? 2 : h >= H[1] ? 1 : 0 }
    readonly property int moment: at(hour)
    readonly property string day: { const d = new Date(clock); if (hour < hours[0]) d.setDate(d.getDate() - 1); return Qt.formatDate(d, "yyyy-MM-dd") }      // la nuit appartient à la veille
    readonly property string amb: Config.dayAmbs[moment] || "sakura"
    readonly property bool busy: Bridge.gameFullscreen || Bridge.locked || ShellState.fullscreenActive || ShellState.veil > 0 || !!Theme.busy
    function names(i) { return Config.fr ? ["Matin", "Après-midi", "Fin de journée", "Nuit"][i] : ["Morning", "Afternoon", "Late afternoon", "Night"][i] }

    property string target: ""             // la dernière ambiance posée par nous
    function put(id) { target = id; Config.dayDone = day + "#" + moment; if (id !== Theme.id) Theme.apply(id) }
    function check() {
        if (!Config.loaded || !Config.dayOn || busy) return
        if (Config.dayDone === day + "#" + moment) return
        if (Config.dayHold === day) { Config.dayDone = day + "#" + moment; return }
        put(amb)
    }
    function turn(on) { Config.dayOn = on; Config.dayHold = ""; Config.dayDone = ""; clock = new Date(); check() }
    // un réglage change : tout de suite si ça touche le moment en cours
    function choose(i, id) { const l = Config.dayAmbs.slice(); l[i] = id; Config.dayAmbs = l; if (Config.dayOn && i === moment && !busy) put(id) }
    function redo() { clock = new Date(); check() }
    property bool ready: false             // au démarrage, l'ambiance se lit dans un fichier : ce n'est pas un changement fait à la main
    Timer { interval: 3000; running: true; onTriggered: { dy.target = Theme.id; dy.ready = true } }
    Connections { target: Theme; function onIdChanged() { if (dy.ready && Config.loaded && Config.dayOn && Theme.id !== dy.target) { dy.target = Theme.id; if (Config.dayKeep === "demain") Config.dayHold = dy.day } } }
}
