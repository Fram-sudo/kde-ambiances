// Les cinq prières du jour : le soleil avance de l'une à l'autre sur un chemin dans le ciel.
// Clic sur une prière : couper ou remettre son rappel.
import QtQuick
import Quickshell.Widgets
import "../../components"
import "../../components/PrayFx.js" as Fx
import "../.."
Item {
    id: r
    property var cc; property var tile
    readonly property var day: Pray.day
    readonly property var nx: Pray.next
    readonly property var dawn: Pray.dawn      // on est entre Fajr et le lever : c'est ce qui reste qui compte
    component White: Text { color: "white"; style: Text.Raised; styleColor: "#46000000"; font.family: r.cc.t.fontBody; font.weight: Font.DemiBold; font.pixelSize: 13; elide: Text.ElideRight; maximumLineCount: 1; textFormat: Text.PlainText }
    ClippingRectangle { anchors.fill: parent; radius: Theme.rc; color: Pray.ready ? "transparent" : r.cc.t.tl
        Canvas { id: c; anchors.fill: parent; visible: Pray.ready
            property real t: 0
            onPaint: { if (!r.day || width < 10) return
                Fx.scene(getContext("2d"), width, height, 10, { day: r.day, H: Pray.hour, next: Pray.cur, t: t, y0: head.y + head.height + 6, y1: foot.y - 5, x0: foot.x, cw: foot.width / 5 }) }
            property real last: 0
            Timer { interval: Profil.light ? 33 : 16; repeat: true; running: Pray.ready && r.visible && r.cc.expanded && !r.cc.edit; onTriggered: { const n = Date.now(); c.t += Math.min(0.1, (n - c.last) / 1000); c.last = n; c.requestPaint() } } }
        Item { id: head; visible: Pray.ready; x: 15; y: 11; width: parent.width - 30; height: 46
            White { id: nm; text: Ramadan.day ? r.cc.tr("Jour ", "Day ") + Ramadan.day + r.cc.tr(" du ramadan", " of Ramadan") : r.dawn ? "Fajr" : r.nx ? Pray.name(r.nx.i, r.nx.day) : ""; font.family: r.cc.t.fontDisplay; font.pixelSize: 24; font.weight: Font.Bold; width: Math.min(implicitWidth, parent.width - lf.width - 12) }
            White { id: lf; anchors.right: parent.right; text: r.dawn ? r.cc.tr("encore ", "") + Pray.span(r.dawn.left) + r.cc.tr("", " left") : Ramadan.now ? (Ramadan.now.k === "ift" ? r.cc.tr("Iftar dans ", "Iftar in ") : r.cc.tr("Suhoor, encore ", "Suhoor, ")) + Ramadan.until(Ramadan.now.at - Pray.now) : r.nx ? Config.tr("dans ", "in ") + Pray.span(r.nx.at - Pray.now) : ""; font.family: r.cc.t.fontDisplay; font.pixelSize: 24; font.weight: Font.Bold }
            Row { visible: Ramadan.day > 0; y: 35; spacing: 3      // les jours du mois
                Repeater { model: Ramadan.day > 0 ? Ramadan.len : 0; delegate: Rectangle { required property int index; readonly property bool cur: index === Ramadan.day - 1; width: cur ? 11 : 5; height: 5; radius: 2.5; color: "white"; opacity: index < Ramadan.day ? 1 : 0.4; anchors.verticalCenter: parent.verticalCenter } } }
            White { visible: !Ramadan.day; y: 29; width: parent.width - 80; text: Pray.city + (Pray.hijri ? ", " + Pray.hijri : "") }
            White { y: 29; anchors.right: parent.right; text: r.dawn ? (Ramadan.day ? r.cc.tr("Fajr, jusqu'au lever à ", "Fajr, until sunrise at ") : r.cc.tr("jusqu'au lever à ", "until sunrise at ")) + Pray.hm(r.dawn.t) : Ramadan.now ? Config.tr("à ", "at ") + Pray.hm(Ramadan.now.t) : r.nx ? (Ramadan.day ? Pray.name(r.nx.i, r.nx.day) + " " : "") + Config.tr("à ", "at ") + Pray.hm(r.nx.day.t[r.nx.i]) : "" } }
        White { readonly property var at: r.day && r.height > 50 ? Fx.rise(r.day, 10, head.y + head.height + 6, foot.y - 5, foot.x, foot.width / 5) : [0, 0]
            visible: Pray.ready; x: at[0] + 10; y: at[1] - height / 2; font.weight: Font.Bold; font.features: ({ "tnum": 1 }); text: r.day ? r.cc.tr("Lever ", "Sunrise ") + Pray.hm(r.day.sun) : "" }
        Row { id: foot; visible: Pray.ready; x: 10; width: parent.width - 20; height: 44; anchors.bottom: parent.bottom; anchors.bottomMargin: 9
            Repeater { model: 5
                delegate: Rectangle { id: p; required property int index; readonly property bool on: Pray.cur === index; readonly property bool rings: !Config.prayOn || Pray.active(index)
                    width: foot.width / 5; height: foot.height; radius: 12; color: on ? "#33ffffff" : pm.containsMouse && Config.prayOn ? "#24ffffff" : "transparent"; border.width: on ? 1 : 0; border.color: "#4dffffff"
                    Row { y: 5; spacing: 3; anchors.horizontalCenter: parent.horizontalCenter; opacity: p.rings ? 1 : 0.65
                        Icon { visible: !p.rings; name: "belloff"; size: 12; color: "white"; anchors.verticalCenter: parent.verticalCenter }
                        White { text: Pray.name(p.index, r.day) } }
                    White { y: 21; anchors.horizontalCenter: parent.horizontalCenter; opacity: p.rings ? 1 : 0.65; font.pixelSize: Config.use12h ? 13 : 15; font.weight: Font.ExtraBold; font.features: ({ "tnum": 1 }); text: r.day ? Pray.hm(r.day.t[p.index]) : "" }
                    Hint { text: Pray.name(p.index, r.day); sub: !Config.prayOn ? r.cc.tr("Les rappels sont éteints dans les réglages", "Reminders are off in settings") : p.rings ? r.cc.tr("Clique pour couper ce rappel", "Click to mute this reminder") : r.cc.tr("Clique pour remettre ce rappel", "Click to turn this reminder back on") }
                    MouseArea { id: pm; anchors.fill: parent; hoverEnabled: true; enabled: Config.prayOn; cursorShape: Qt.PointingHandCursor; onClicked: Pray.toggle(p.index) } } } }
        Label { visible: !Pray.ready; anchors.centerIn: parent; width: parent.width - 30; cc: r.cc; muted: true; px: 14; horizontalAlignment: Text.AlignHCenter; text: r.cc.tr("Choisis ta ville dans les réglages", "Pick your city in settings") }
    }
}
