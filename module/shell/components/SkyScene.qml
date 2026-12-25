// Le ciel de l'heure qu'il est, avec le temps qu'il fait : soleil, lune, étoiles, nuages, pluie, neige,
// brume, orage, vent. Le lever, le coucher et la météo viennent de la ville choisie (Info.qml).
import QtQuick
import ".."
import "MusicFx.js" as Fx

Canvas {
    id: c
    property var pulse
    property bool on: true
    property var want: Info.scene       // [nuages, pluie, neige, brume, orage, vent]
    property real hour: -1              // -1 : maintenant
    property real rise: Info.clock(Info.sunrise)
    property real set: Info.clock(Info.sunset)
    property real q: 10                 // échelle du dessin
    property var keep: Fx.newSky()
    Connections { target: c.pulse; enabled: c.on; function onFrame() { c.requestPaint() } }
    onPaint: { const p = pulse; if (!p || width < 2) return
        const d = new Date(), h = hour >= 0 ? hour : d.getHours() + d.getMinutes() / 60
        Fx.sky(getContext("2d"), width, height, q, keep, p.dt, p.t, want, h, rise, c.set, p.kick) }
}
