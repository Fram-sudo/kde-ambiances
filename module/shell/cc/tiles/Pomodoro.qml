import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    property real end: 0
    readonly property int remaining: { r.cc.nowTick; return Math.max(0, Math.ceil((r.end - Date.now()) / 1000)) }
    function mmss(s) { return String(Math.floor(s / 60)).padStart(2, "0") + ":" + String(s % 60).padStart(2, "0") }
    onRemainingChanged: if (r.end > 0 && r.remaining === 0) { r.end = 0; r.cc.sh("notify-send -a Pomodoro -i chronometer " + r.cc.q(r.cc.tr("Pomodoro terminé", "Pomodoro done")) + " " + r.cc.q(r.cc.tr("Fais une pause de 5 minutes.", "Take a 5-minute break."))) }
    Column { anchors.verticalCenter: parent.verticalCenter
        Label { cc: r.cc; display: true; bold: true; px: 28; text: r.end > 0 ? r.mmss(r.remaining) : "25:00" }
        Label { cc: r.cc; muted: true; px: 11; text: "Pomodoro" } }
    IconButton { cc: r.cc; size: 36; round: true; active: true; icon: r.end > 0 ? "x" : "playi"; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
        tip: r.end > 0 ? r.cc.tr("Arrêter", "Stop") : r.cc.tr("Lancer 25 min", "Start 25 min"); onClicked: r.end = r.end > 0 ? 0 : Date.now() + 25 * 60000 }
}
