// Petit aperçu animé d'un effet sonore, dans les réglages.
import QtQuick

Canvas {
    id: c
    property string style: "vagues"
    property color color: "white"
    property bool running: false
    property real t: 0
    onColorChanged: requestPaint()
    Timer { interval: 40; repeat: true; running: c.running && c.style !== "aucun"; onTriggered: { c.t += 0.04; c.requestPaint() } }
    function lv(u) { return Math.max(0, 0.55 * Math.exp(-u * u * 9) * (0.6 + 0.4 * Math.sin(t * 6)) + 0.4 * Math.exp(-Math.pow((u - 0.45) * 6, 2)) * (0.6 + 0.4 * Math.sin(t * 4.3 + 1)) + 0.06) }
    onPaint: {
        const g = getContext("2d"), w = width, h = height; g.reset(); g.lineCap = "round"
        g.strokeStyle = color; g.fillStyle = color
        if (style === "vagues") for (let k = 0; k < 3; k++) {
            g.beginPath(); g.moveTo(0, h)
            for (let i = 0; i <= 40; i++) { const u = i / 40, m = Math.abs(u - 0.5) * 2; g.lineTo(u * w, h - 6 - Math.pow(Math.sin(Math.PI * u), 0.6) * h * [0.85, 0.62, 0.42][k] * lv(m) * (0.8 + 0.4 * Math.sin(u * 9 + t * (1.4 - k) + k * 2))) }
            g.lineTo(w, h); g.closePath(); g.globalAlpha = 0.22; g.fill(); g.globalAlpha = [0.95, 0.5, 0.3][k]; g.lineWidth = 1.6; g.stroke()
        }
        else if (style === "barres") { const n = 20, s = w / n; for (let i = 0; i < n; i++) { const b = Math.max(3, lv(Math.abs((i + 0.5) / n - 0.5) * 2) * h * 1.15); g.globalAlpha = 0.85; g.fillRect(i * s + s * 0.27, h - b - 6, s * 0.46, b) } }
        else if (style === "couronne") for (let i = 0; i < 44; i++) { const q = i / 44 * 6.2832, m = 1 - Math.abs((i / 44 * 2) % 2 - 1), v = lv(m), r = h * 0.26; g.globalAlpha = 0.4 + 0.6 * v; g.lineWidth = 1.6; g.beginPath(); g.moveTo(w / 2 + Math.cos(q) * r, h / 2 + Math.sin(q) * r); g.lineTo(w / 2 + Math.cos(q) * r * (1.06 + v * 0.7), h / 2 + Math.sin(q) * r * (1.06 + v * 0.7)); g.stroke() }
        else { g.globalAlpha = 0.5; g.lineWidth = 2; g.beginPath(); g.moveTo(w * 0.3, h / 2); g.lineTo(w * 0.7, h / 2); g.stroke() }
    }
}
