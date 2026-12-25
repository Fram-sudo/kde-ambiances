// Avancement du morceau : la partie jouée ondule avec le son, le reste est une ligne droite.
import QtQuick
import "MusicFx.js" as Fx

Canvas {
    id: c
    property var pulse
    property real value: 0              // 0 à 1 ; -1 : durée inconnue, toute la ligne ondule
    property color color: "white"
    property bool on: true
    implicitHeight: 26
    Connections { target: c.pulse; enabled: c.on; function onFrame() { c.requestPaint() } }
    onPaint: { const p = pulse; if (!p || width < 20) return
        Fx.wave(getContext("2d"), width, height, 10, value < 0 ? 1 : Math.min(1, value), p.amp, { t: p.t, lv: p.lv, kick: p.kick }, String(color), value >= 0) }
}
