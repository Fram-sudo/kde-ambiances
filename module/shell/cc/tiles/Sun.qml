// Course du soleil : lever, coucher, et où il en est.
import QtQuick
import "../../components"
import "../.."
Item {
    id: r
    property var cc; property var tile
    function mins(s) { const p = String(s).split(":"); return p.length === 2 ? +p[0] * 60 + +p[1] : 0 }
    readonly property real up: mins(Info.sunrise)
    readonly property real down: mins(Info.sunset)
    readonly property real now: Info.now.getHours() * 60 + Info.now.getMinutes()
    readonly property bool day: down > up && now >= up && now <= down
    readonly property real k: day ? (now - up) / (down - up) : now > down ? 1 : 0
    TileHead { cc: r.cc; icon: "sunset"; text: r.cc.tr("Soleil", "Sun") }
    Label { anchors.right: parent.right; cc: r.cc; muted: true; px: 13; text: !Info.sunrise ? "" : r.day ? r.cc.tr("Jour", "Day") : r.cc.tr("Nuit", "Night") }
    Label { visible: !Info.sunrise; anchors.centerIn: parent; cc: r.cc; muted: true; px: 13; text: r.cc.tr("Choisis ta ville dans les réglages", "Pick your city in settings"); width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; maximumLineCount: 2 }
    Canvas { id: c; visible: !!Info.sunrise; y: 30; width: parent.width; height: parent.height - y - 24
        onPaint: { const g = getContext("2d"), w = width, h = height, R = w / 2 - 16, H = h - 12; g.reset(); g.lineCap = "round"
            g.strokeStyle = r.cc.t.line; g.lineWidth = 2.5; g.setLineDash([1, 3]); g.beginPath(); for (let i = 0; i <= 40; i++) { const a = Math.PI * (1 - i / 40), x = w / 2 + Math.cos(a) * R, y = h - 4 - Math.sin(a) * H; i ? g.lineTo(x, y) : g.moveTo(x, y) } g.stroke()
            g.setLineDash([]); g.strokeStyle = r.cc.t.track; g.lineWidth = 1.5; g.beginPath(); g.moveTo(0, h - 4); g.lineTo(w, h - 4); g.stroke()
            const a = Math.PI * (1 - r.k); g.fillStyle = r.cc.t.acc; g.globalAlpha = r.day ? 1 : 0.55; g.beginPath(); g.arc(w / 2 + Math.cos(a) * R, h - 6 - Math.sin(a) * H * 0.98, 6.5, 0, 7); g.fill() }
        Connections { target: r; function onKChanged() { c.requestPaint() } }
        Connections { target: Theme; function onTChanged() { c.requestPaint() } } }
    Label { visible: !!Info.sunrise; anchors.bottom: parent.bottom; cc: r.cc; px: 13; bold: true; text: r.cc.tr("Lever ", "Rise ") + Info.sunrise }
    Label { visible: !!Info.sunrise; anchors.bottom: parent.bottom; anchors.right: parent.right; cc: r.cc; px: 13; bold: true; text: r.cc.tr("Coucher ", "Set ") + Info.sunset }
}
