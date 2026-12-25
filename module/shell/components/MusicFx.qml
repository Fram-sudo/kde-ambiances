// Une des animations de musique (voir MusicFx.js), dessinée dans la pastille ou dans son aperçu des réglages.
import QtQuick
import ".."
import "MusicFx.js" as Fx

Canvas {
    id: c
    property var pulse
    property string mode: "deux"
    property var cols: [[136, 136, 150], [100, 100, 120], [170, 170, 185]]
    property real cx: width * 0.18
    property real r: height * 0.336
    property bool on: true
    Connections { target: c.pulse; enabled: c.on; function onFrame() { c.requestPaint() } }
    onPaint: { const p = pulse; if (!p || width < 2) return
        Fx.music(getContext("2d"), width, height, mode, { t: p.t, lv: p.lv, kick: p.kick, spin: p.spin, flies: p.flies, cols: cols, light: !!Theme.t.light }, cx, r) }
}
