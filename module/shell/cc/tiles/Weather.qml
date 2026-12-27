// Météo (Open-Meteo, sans compte), pour la ville choisie dans Réglages > Général. Données partagées : Info.
// Un petit paysage : la colline suit les températures des prochaines heures. Le curseur sur une heure : tout le paysage y va.
import QtQuick
import Quickshell.Widgets
import "../../components"
import "../../components/MusicFx.js" as Sky
import "../../components/WeatherFx.js" as Fx
import "../.."
Item {
    id: r
    property var cc; property var tile
    readonly property var cur: Info.cur
    readonly property bool ok: Info.hasCity && !!cur
    readonly property bool tiny: width < 130
    readonly property bool tall: height > 130 && width > 200       // assez de place pour les heures
    readonly property bool wide: width > 330
    // la première case est maintenant, puis toutes les trois heures
    readonly property var hours: !cur ? [] : [{ h: "", t: cur.t, code: cur.code, wind: cur.wind, clouds: cur.clouds, sight: cur.sight }].concat(Info.hours).slice(0, wide ? 6 : 5)
    readonly property var days: !Info.hasCity || (tall ? height < 330 : !wide) ? [] : Info.days
    property int pick: 0
    onHoursChanged: if (pick >= hours.length) pick = 0
    readonly property var sel: hours[pick] || cur
    component White: Text { color: "white"; style: Text.Raised; styleColor: "#46000000"; font.family: r.cc.t.fontBody; font.weight: Font.DemiBold; font.pixelSize: 13; elide: Text.ElideRight; maximumLineCount: 1; textFormat: Text.PlainText }
    ClippingRectangle { anchors.fill: parent; radius: Theme.rc; color: r.ok ? "transparent" : r.cc.t.tl
        Canvas { id: c; anchors.fill: parent; visible: r.ok
            property var s: ({ k: Sky.newSky(), T: [], H: -1, sn: -1, at: 0, t: 0, dt: 0 })
            property real acc: 0
            function step(dt) {
                const n = r.hours.length; if (n < 2 || width < 10) return
                const e = 1 - Math.exp(-dt * 3.2), want = Info.sceneOf(r.sel), H = r.pick ? +r.sel.h : Info.cityHour()
                if (s.H < 0) s.H = H
                let d = ((H - s.H) % 24 + 24) % 24; if (d > 18) d -= 24
                s.H = (s.H + d * e + 24) % 24
                for (let i = 0; i < n; i++) s.T[i] = s.T[i] === undefined ? r.hours[i].t : s.T[i] + (r.hours[i].t - s.T[i]) * e
                s.at += (r.pick - s.at) * (1 - Math.exp(-dt * 7)); s.sn = s.sn < 0 ? want[2] : s.sn + (want[2] - s.sn) * (1 - Math.exp(-dt * (want[2] ? 0.9 : 1.6)))
                s.want = want; s.t += dt; s.dt = dt; s.n = n; s.up = Info.clock(Info.sunrise); s.down = Info.clock(Info.sunset); s.foot = r.tall
                s.x0 = r.tall ? foot.x : 0; s.cw = (r.tall ? foot.width : width) / n; s.y0 = r.tall ? head.y + head.height + 4 : height * 0.2; s.y1 = r.tall ? foot.y + 2 : height * 0.98
                const f = Fx.shape(s)
                for (let i = 0; i < temps.count; i++) { const o = temps.itemAt(i), on = Math.max(0, 1 - Math.abs(s.at - i)); if (!o || i >= n) continue; const x = s.x0 + s.cw * (i + 0.5); o.x = x + 2 - o.width / 2; o.y = Fx.ground(s, f, x, 10) - 23 - on * 2; o.scale = 1 + on * 0.14 }
                requestPaint()
            }
            onPaint: { if (s.n > 1 && s.want) Fx.scene(getContext("2d"), width, height, 10, s) }
            FrameAnimation { running: r.ok && r.visible && r.cc.expanded; onTriggered: { c.acc += Math.min(0.1, frameTime); if (c.acc < 0.0155) return; const d = c.acc; c.acc = 0; c.step(d) } } }
        Item { id: head; visible: r.ok; x: r.tiny ? 0 : 15; y: r.tall ? 10 : r.tiny ? (parent.height - height) / 2 : 9; width: parent.width - 2 * x; height: r.tiny ? 34 : 56
            White { id: deg; anchors.horizontalCenter: r.tiny ? parent.horizontalCenter : undefined; text: r.sel ? r.sel.t + "°" : ""; font.family: r.cc.t.fontDisplay; font.pixelSize: r.tiny ? 25 : 34; font.weight: Font.Bold }
            White { visible: !r.tiny; y: 39; width: parent.width - (more.visible ? more.width + 12 : 0); text: r.sel ? Info.city + ", " + Info.sky(r.sel.code) : "" }
            Column { id: more; visible: r.tall && head.width > 230; y: 4; anchors.right: parent.right; width: Math.min(head.width - deg.width - 14, Math.max(l1.implicitWidth, l2.implicitWidth)); spacing: 1
                White { id: l1; width: parent.width; horizontalAlignment: Text.AlignRight; font.family: r.cc.t.fontDisplay; font.pixelSize: 19; font.weight: Font.Bold; text: r.pick && r.sel ? r.cc.tr("Vers ", "Around ") + Info.hh(+r.sel.h) : Info.change }
                White { id: l2; width: parent.width; horizontalAlignment: Text.AlignRight; text: "max " + Info.tMax + "°, min " + Info.tMin + "°" } } }
        Repeater { id: temps; model: r.ok && r.tall ? r.hours.length : 0
            White { required property int index; font.pixelSize: 14; font.weight: Font.ExtraBold; text: r.hours[index] ? r.hours[index].t + "°" : "" } }
        Row { id: foot; visible: r.ok && r.tall; x: 10; width: parent.width - 20; height: 44; y: parent.height - height - (r.days.length ? 47 : 9)
            Repeater { model: r.tall ? r.hours.length : 0
                delegate: Rectangle { id: p; required property int index; readonly property var o: r.hours[index]; readonly property bool on: r.pick === index
                    width: foot.width / r.hours.length; height: foot.height; radius: 12; color: on ? "#33ffffff" : "transparent"; border.width: on ? 1 : 0; border.color: "#4dffffff"
                    Icon { y: 5; anchors.horizontalCenter: parent.horizontalCenter; size: 18; stroke: 2; color: "white"; name: p.o ? Info.icon(p.o.code, Info.night(p.index ? +p.o.h : Info.cityHour())) : "cloud" }
                    White { y: 24; anchors.horizontalCenter: parent.horizontalCenter; font.weight: Font.Bold; text: !p.o ? "" : p.index ? Info.hh(+p.o.h, true) : r.cc.tr("Là", "Now") }
                    Hint { text: !p.o ? "" : (p.index ? Info.hh(+p.o.h, true) : r.cc.tr("En ce moment", "Right now")) + ", " + Info.sky(p.o.code); sub: p.o ? r.cc.tr("Vent à ", "Wind ") + Math.round(p.o.wind) + " km/h" : "" }
                    HoverHandler { onHoveredChanged: { if (hovered) r.pick = p.index; else if (r.pick === p.index) r.pick = 0 } } } } }
        Rectangle { visible: r.ok && r.tall && r.days.length > 0; x: 10; width: parent.width - 20; height: 1; color: "#2effffff"; y: foot.y + foot.height + 5 }
        Row { visible: r.ok && r.days.length > 0      // les jours suivants : en bas quand c'est grand, à droite quand c'est bas et large
            x: r.tall ? 10 : parent.width - width - 15; width: r.tall ? parent.width - 20 : 168; y: r.tall ? parent.height - 34 : (parent.height - height) / 2; height: r.tall ? 24 : 56
            Repeater { model: r.days
                delegate: Item { id: d; required property var modelData; width: parent.width / 3; height: parent.height
                    Grid { anchors.centerIn: parent; columns: r.tall ? 3 : 1; spacing: r.tall ? 6 : 2; horizontalItemAlignment: Grid.AlignHCenter; verticalItemAlignment: Grid.AlignVCenter
                        White { text: new Date(d.modelData.d + "T12:00").toLocaleDateString(Qt.locale(r.cc.fr ? "fr_FR" : "en_GB"), "ddd") }
                        Icon { name: Info.icon(d.modelData.code, false); size: 17; stroke: 2; color: "white" }
                        White { font.pixelSize: 14; font.weight: Font.ExtraBold; text: d.modelData.t + "°" } } } } }
        Label { visible: !r.ok; anchors.centerIn: parent; width: parent.width - 24; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; maximumLineCount: 3; cc: r.cc; muted: true; px: 13
            text: Info.hasCity ? r.cc.tr("La météo ne répond pas pour l'instant", "The weather isn't answering right now") : r.cc.tr("Choisis ta ville dans les réglages", "Pick your city in settings")
            MouseArea { anchors.fill: parent; enabled: !Info.hasCity; cursorShape: Qt.PointingHandCursor; onClicked: { r.cc.settingsTab = "gen"; r.cc.settingsOpen = true } } }
    }
}
