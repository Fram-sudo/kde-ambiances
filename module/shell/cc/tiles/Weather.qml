// Météo (Open-Meteo, sans compte), pour la ville choisie dans Réglages > Général. Données partagées : Info.
// Un paysage sous le ciel de la ville : la colline est la courbe des températures, les barres bleues la pluie heure par heure.
// On glisse la souris dessus, les heures défilent ; un clic sur un jour montre ce jour-là. Le dessin est dans Paysage.js.
import QtQuick
import Quickshell.Widgets
import "../../components"
import "../../components/Paysage.js" as Land
import "../.."
Item {
    id: r
    property var cc; property var tile
    readonly property var plan: Info.hasCity ? Info.plan(day) : []
    readonly property bool ok: plan.length === 24
    readonly property bool tiny: width < 130
    readonly property bool tall: height > 130 && width > 200       // assez de place pour les heures
    readonly property bool mini: width < 330
    readonly property int cells: mini ? 5 : 6
    readonly property int per: mini ? 5 : 4                        // une case, combien d'heures
    readonly property bool chips: Info.days.length > 0 && (tall ? height > 250 : !mini)
    property int day: 0
    property bool on: false                                        // la souris est sur le paysage
    readonly property real rest: day ? 12 : 0
    property real to: 0                                            // l'heure visée, entre 0 et 23
    onRestChanged: if (!on) to = rest
    onChipsChanged: if (!chips) day = 0
    readonly property int pick: Math.max(0, Math.min(23, Math.round(to)))
    readonly property var sel: plan[pick] || null
    readonly property var sun: Info.suns[day] || { up: 7.5, down: 19.5 }
    function deg(v) { return (v || 0) + "°" }
    function icon(o) { return Info.icon(o.code, o.h < sun.up - 0.5 || o.h >= sun.down) }
    function most(k) { let m = plan.length ? plan[0].t : 0; for (const o of plan) m = k > 0 ? Math.max(m, o.t) : Math.min(m, o.t); return m }
    component White: Text { color: "white"; style: Text.Raised; styleColor: "#5a0a1430"; font.family: r.cc.t.fontBody; font.weight: Font.DemiBold; font.pixelSize: 13; elide: Text.ElideRight; maximumLineCount: 1; textFormat: Text.PlainText }
    ClippingRectangle { anchors.fill: parent; radius: Theme.rc; color: r.ok ? "transparent" : r.cc.t.tl
        Canvas { id: c; anchors.fill: parent; visible: r.ok
            property var s: ({ T: [], H: -1, W: null, sn: -1, sea: null, bow: 0, p: 0, t: 0, up: -1 })
            // une heure de prévision → [nuages, pluie, neige, brouillard, orage, vent, chaleur], de 0 à 1
            function sky(o) {
                const k = Info.wet(o.code), m = (v) => Math.max(0, Math.min(1, v)), mm = k === "p" || k === "o" ? Math.max(o.mm, 0.12) : k ? 0 : o.mm > 0.1 ? o.mm : 0
                return [Math.max(o.clouds >= 0 ? o.clouds / 100 : [0.05, 0.22, 0.5, 1][o.code] || 0.9, k && k !== "b" ? 0.8 : 0), m(Math.sqrt(mm / 5)), k === "n" ? m(0.35 + o.mm * 0.35) : 0, k === "b" ? 1 : o.sight > 0 && o.sight < 4000 && !k ? 0.5 : 0, k === "o" ? 1 : 0, m((o.wind - 6) / 58), o.code <= 2 ? m((o.t - 31) / 5) : 0]
            }
            function step(dt) {
                const A = r.plan, ez = (v) => 1 - Math.exp(-dt * v), mix = (a, b, u) => a + (b - a) * u; if (A.length < 24 || width < 10) return
                s.p += (r.to - s.p) * ez(r.on ? 9 : 3.4)
                const i = Math.max(0, Math.min(22, Math.floor(s.p))), u = s.p - i, a = A[i], b = A[i + 1], h0 = !r.day && !i ? Info.cityHour() : a.h, H = (h0 + ((b.h - h0 + 24) % 24) * u) % 24
                if (s.H < 0) s.H = H
                let d = ((H - s.H) % 24 + 24) % 24; if (d > 12) d -= 24
                s.H = (s.H + d * ez(r.on ? 9 : 3.6) + 24) % 24
                const e = ez(3.6), V0 = sky(a), V1 = sky(b), V = V0.map((v, k) => mix(v, V1[k], u))
                for (let k = 0; k < 24; k++) s.T[k] = s.T[k] === undefined ? A[k].t : s.T[k] + (A[k].t - s.T[k]) * e
                s.W = s.W ? s.W.map((v, k) => v + (V[k] - v) * e) : V
                const snow = a.snow || A.slice(0, i + 1).some(o => Info.wet(o.code) === "n" && o.t <= 1) ? 1 : 0; s.sn = s.sn < 0 ? snow : s.sn + (snow - s.sn) * ez(1.4)
                const bow = s.W[1] < 0.12 && V[0] < 0.7 && A.slice(Math.max(0, i - 2), i + 1).some(o => o.mm > 0.8 && Info.wet(o.code) !== "n") ? 1 : 0; s.bow += (bow - s.bow) * ez(1.6)
                s.sea = Info.season; s.up = s.up < 0 ? r.sun.up : s.up + (r.sun.up - s.up) * e; s.down = s.down === undefined ? r.sun.down : s.down + (r.sun.down - s.down) * e
                s.moon = ((Date.now() / 86400000 - 10962.76) / 29.530588) % 1; s.t += dt; s.n = r.cells; s.per = r.per; s.foot = r.tall
                s.x0 = r.tall ? foot.x : 0; s.cw = (r.tall ? foot.width : width) / s.n; s.y0 = r.tall ? head.y + head.height : height * 0.16; s.y1 = r.tall ? foot.y - 1 : height * 0.98
                s.mm = A.map(o => o.mm); s.pop = A.map(o => o.pc)
                if (r.tall) { const f = Land.PAY.shape(s), put = (o, p, up) => { const x = Land.PAY.PX(s, p); o.text = r.deg(Math.round(Land.PAY.temp(s, p))); o.x = x + 2 - o.width / 2; o.y = Land.PAY.hill(s, f, x) - up }
                    for (let k = 0; k < temps.count; k++) { const o = temps.itemAt(k); if (!o) continue; put(o, k * s.per, 26); o.opacity = Math.max(0, Math.min(1, (Math.abs(k * s.per - s.p) / s.per - 0.35) * 4)) }
                    put(mark, s.p, 30) }
                requestPaint()
            }
            property real cost: 0      // sur un PC lent, une image sur deux suffit
            onPaint: if (s.W && s.sea && s.n) { const a = Date.now(); Land.PAY.scene(getContext("2d"), width, height, 10, s); cost += (Date.now() - a - cost) * 0.05 }
            // un Timer, pas une FrameAnimation : elle ferait redessiner tout le centre à la vitesse de l'écran
            property real last: 0
            Timer { interval: Profil.light || c.cost > 7 ? 33 : 16; repeat: true; running: r.ok && r.visible && r.cc.expanded && !r.cc.edit; onTriggered: { const n = Date.now(), d = Math.min(0.1, (n - c.last) / 1000); c.last = n; c.step(d) } } }
        // la souris sur le paysage : les heures défilent
        Item { visible: r.ok && r.tall; width: parent.width; height: foot.y + foot.height
            HoverHandler { onPointChanged: if (hovered) { r.on = true; r.to = Math.max(0, Math.min(23, ((point.position.x - foot.x) / foot.width * r.cells - 0.5) * r.per)) }
                onHoveredChanged: if (!hovered) { r.on = false; r.to = r.rest } } }
        Item { id: head; visible: r.ok; x: r.tiny ? 0 : 15; y: r.tall ? 10 : r.tiny ? (parent.height - height) / 2 : 9; width: parent.width - 2 * x; height: r.tiny ? 34 : 60
            White { id: deg; anchors.horizontalCenter: r.tiny ? parent.horizontalCenter : undefined; text: r.sel ? r.deg(r.sel.t) : ""; font.family: r.cc.t.fontDisplay; font.pixelSize: r.tiny ? 25 : r.tall ? 37 : 30; font.weight: Font.Bold }
            White { visible: !r.mini; x: deg.width + 9; anchors.verticalCenter: deg.verticalCenter; font.pixelSize: 12; lineHeight: 1.05; maximumLineCount: 2; text: r.sel ? r.cc.tr("ressenti", "feels") + "\n" + r.deg(r.sel.f) : "" }
            White { visible: !r.tiny; y: deg.height - 3; width: parent.width - (more.visible ? more.width + 12 : 0); text: !r.sel ? "" : r.mini ? r.cc.tr("ressenti ", "feels ") + r.deg(r.sel.f) : Info.city + ", " + Info.sky(r.sel.code) }
            Column { id: more; visible: r.tall && head.width > 230; y: 3; anchors.right: parent.right; width: Math.min(head.width - deg.width - (r.mini ? 10 : 74), Math.max(l1.implicitWidth, l2.implicitWidth, l3.visible ? l3.implicitWidth : 0)); spacing: 0
                White { id: l1; width: parent.width; horizontalAlignment: Text.AlignRight; font.family: r.cc.t.fontDisplay; font.pixelSize: r.mini ? 17 : 19; font.weight: Font.Bold
                    text: !r.on || !r.sel ? Info.change(r.plan, r.day) : r.day ? name(Info.days[r.day - 1]) + ", " + Info.hh(r.sel.h, true) : r.pick ? r.cc.tr("Vers ", "Around ") + Info.hh(r.sel.h) : r.cc.tr("En ce moment", "Right now")
                    function name(d) { const s = new Date(d.d + "T12:00").toLocaleDateString(Qt.locale(r.cc.fr ? "fr_FR" : "en_GB"), "dddd"); return s[0].toUpperCase() + s.slice(1) } }
                White { id: l2; width: parent.width; horizontalAlignment: Text.AlignRight
                    text: !r.sel ? "" : !r.on ? "max " + r.deg(r.most(1)) + ", min " + r.deg(r.most(-1)) : r.sel.pc < 10 ? r.cc.tr("pas de pluie", "no rain") : r.sel.pc + r.cc.tr(" % de pluie", "% rain") + (r.sel.mm >= 0.1 ? ", " + (Math.round(r.sel.mm * 10) / 10 + " mm").replace(".", r.cc.fr ? "," : ".") : "") }
                White { id: l3; visible: r.on; width: parent.width; horizontalAlignment: Text.AlignRight; text: r.sel ? r.cc.tr("vent ", "wind ") + Math.round(r.sel.wind) + " km/h" : "" } } }
        Repeater { id: temps; model: r.ok && r.tall ? r.cells : 0
            White { font.pixelSize: 13; font.weight: Font.ExtraBold; style: Text.Outline; styleColor: "#66243a5c"; elide: Text.ElideNone } }
        White { id: mark; visible: r.ok && r.tall; font.pixelSize: 16; font.weight: Font.ExtraBold; style: Text.Outline; styleColor: "#66243a5c"; elide: Text.ElideNone }
        Row { id: foot; visible: r.ok && r.tall; x: 10; width: parent.width - 20; height: 38; y: parent.height - height - (r.chips ? 45 : 8)
            Repeater { model: r.tall ? r.cells : 0
                delegate: Item { id: p; required property int index; readonly property var o: r.plan[Math.min(23, index * r.per)] || null; width: foot.width / r.cells; height: foot.height
                    Icon { y: 2; anchors.horizontalCenter: parent.horizontalCenter; size: 18; stroke: 2; color: "white"; name: p.o ? r.icon(p.o) : "cloud" }
                    White { y: 20; anchors.horizontalCenter: parent.horizontalCenter; font.pixelSize: 12; font.weight: Font.Bold; text: !p.o ? "" : p.index || r.day ? Info.hh(p.o.h, true) : r.cc.tr("Là", "Now") } } } }
        // les jours : en bas quand c'est grand, à droite quand c'est bas et large
        Row { id: jours; visible: r.ok && r.chips; spacing: 5; x: r.tall ? 10 : parent.width - width - 10; y: parent.height - height - 10; height: 30
            readonly property real one: r.tall ? (r.width - 20 - 15) / 4 : 92
            Repeater { model: r.chips ? [{ d: "", code: Info.cur ? Info.cur.code : 0, t: Info.tMax, m: Info.tMin }].concat(Info.days) : []
                delegate: Rectangle { id: j; required property var modelData; required property int index; readonly property bool sel: r.day === index
                    width: jours.one; height: 30; radius: 11; color: sel ? "#3dffffff" : jm.containsMouse ? "#29ffffff" : r.tall ? "#14ffffff" : "#1f0a1430"; border.width: sel ? 1 : 0; border.color: "#4dffffff"
                    Behavior on color { ColorAnimation { duration: Motion.fast } }
                    Row { anchors.centerIn: parent; spacing: 5
                        White { anchors.verticalCenter: parent.verticalCenter; font.pixelSize: 12; font.weight: Font.Bold; text: j.index ? new Date(j.modelData.d + "T12:00").toLocaleDateString(Qt.locale(r.cc.fr ? "fr_FR" : "en_GB"), "ddd") : r.cc.tr("Auj.", "Today") }
                        Icon { anchors.verticalCenter: parent.verticalCenter; size: 16; stroke: 2; color: "white"; name: Info.icon(j.modelData.code, false) }
                        White { anchors.verticalCenter: parent.verticalCenter; font.weight: Font.ExtraBold; text: r.deg(j.modelData.t) }
                        White { visible: r.width > 400 && r.tall; anchors.verticalCenter: parent.verticalCenter; font.pixelSize: 12; opacity: 0.78; text: r.deg(j.modelData.m) } }
                    MouseArea { id: jm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: r.day = r.day === j.index ? 0 : j.index } } } }
        Label { visible: !r.ok; anchors.centerIn: parent; width: parent.width - 24; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; maximumLineCount: 3; cc: r.cc; muted: true; px: 13
            text: Info.hasCity ? r.cc.tr("La météo ne répond pas pour l'instant", "The weather isn't answering right now") : r.cc.tr("Choisis ta ville dans les réglages", "Pick your city in settings")
            MouseArea { anchors.fill: parent; enabled: !Info.hasCity; cursorShape: Qt.PointingHandCursor; onClicked: { r.cc.settingsTab = "gen"; r.cc.settingsOpen = true } } }
    }
}
