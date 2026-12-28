pragma Singleton
// Minuteur partagé : la tuile Pomodoro, le lanceur (« minuteur 10 min ») et la pastille du milieu montrent le même.
import QtQuick
import Quickshell

Singleton {
    id: p
    property double end: 0
    property int remain: 0
    readonly property bool on: end > 0
    readonly property int pomo: 25 * 60
    property int total: pomo            // durée en cours, ou celle de la tuile
    property bool plain: false          // lancé depuis le lanceur : un simple minuteur, pas une séance
    readonly property string text: { const s = on ? remain : total; return (s >= 3600 ? Math.floor(s / 3600) + ":" : "") + String(Math.floor(s % 3600 / 60)).padStart(2, "0") + ":" + String(s % 60).padStart(2, "0") }
    function toggle() { if (on) stop(); else start(pomo, false) }
    function start(sec, timer) { plain = !!timer; total = Math.max(1, Math.round(sec)); remain = total; end = Date.now() + total * 1000 }
    function stop() { end = 0; total = pomo; plain = false }
    function span(sec) { const h = Math.floor(sec / 3600), m = Math.floor(sec % 3600 / 60), s = Math.round(sec % 60); return [h ? h + " h" : "", m ? (h ? m : m + " min") : "", s ? s + " s" : ""].filter(x => x).join(" ") }
    Timer { interval: 250; repeat: true; running: p.on; triggeredOnStart: true
        onTriggered: {
            p.remain = Math.max(0, Math.ceil((p.end - Date.now()) / 1000))
            if (p.remain > 0) return
            const was = p.plain, len = p.span(p.total)
            p.stop()
            Quickshell.execDetached([ShellState.bin + "ambiance-helper", "remind", "gouttes"])
            if (was) { Quickshell.execDetached(["notify-send", "-a", "Ambiances", "-i", "chronometer", Config.tr("Minuteur terminé", "Timer done"), Config.tr("Les " + len + " sont passées.", len + " have gone by.")]); return }
            Quickshell.execDetached(["notify-send", "-a", "Pomodoro", "-i", "chronometer", Config.tr("Pomodoro terminé", "Pomodoro done"), Config.tr("Fais une pause de 5 minutes.", "Take a 5-minute break.")])
        } }
}
