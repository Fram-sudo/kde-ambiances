pragma Singleton
// Pomodoro partagé : la tuile et la pastille du milieu montrent le même minuteur.
import QtQuick
import Quickshell

Singleton {
    id: p
    property double end: 0
    property int remain: 0
    readonly property bool on: end > 0
    readonly property int total: 25 * 60
    readonly property string text: { const s = on ? remain : total; return String(Math.floor(s / 60)).padStart(2, "0") + ":" + String(s % 60).padStart(2, "0") }
    function toggle() { if (on) end = 0; else { remain = total; end = Date.now() + total * 1000 } }
    Timer { interval: 250; repeat: true; running: p.on; triggeredOnStart: true
        onTriggered: {
            p.remain = Math.max(0, Math.ceil((p.end - Date.now()) / 1000))
            if (p.remain > 0) return
            p.end = 0
            Quickshell.execDetached(["notify-send", "-a", "Pomodoro", "-i", "chronometer", Config.tr("Pomodoro terminé", "Pomodoro done"), Config.tr("Fais une pause de 5 minutes.", "Take a 5-minute break.")])
        } }
}
