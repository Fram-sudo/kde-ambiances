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
    component White: Text { color: "white"; style: Text.Raised; styleColor: "#46000000"; font.family: r.cc.t.fontBody; font.weight: Font.DemiBold; font.pixelSize: 13; elide: Text.ElideRight; maximumLineCount: 1; textFormat: Text.PlainText }
    ClippingRectangle { anchors.fill: parent; radius: Theme.rc; color: Pray.ready ? "transparent" : r.cc.t.tl
        Canvas { id: c; anchors.fill: parent; visible: Pray.ready
            property real t: 0
            property real acc: 0
            onPaint: { if (!r.day || width < 10) return
                Fx.scene(getContext("2d"), width, height, 10, { day: r.day, H: Pray.hour, next: r.nx ? r.nx.i : -1, t: t, y0: head.y + head.height + 6, y1: foot.y - 5, x0: foot.x, cw: foot.width / 5 }) }
            FrameAnimation { running: Pray.ready && r.visible && r.cc.expanded; onTriggered: { c.acc += Math.min(0.1, frameTime); if (c.acc < 0.0155) return; c.t += c.acc; c.acc = 0; c.requestPaint() } } }
        Item { id: head; visible: Pray.ready; x: 15; y: 11; width: parent.width - 30; height: 46
            White { id: nm; text: r.nx ? Pray.name(r.nx.i, r.nx.day) : ""; font.family: r.cc.t.fontDisplay; font.pixelSize: 24; font.weight: Font.Bold; width: Math.min(implicitWidth, parent.width - lf.width - 12) }
            White { id: lf; anchors.right: parent.right; text: r.nx ? Config.tr("dans ", "in ") + Pray.span(r.nx.at - Pray.now) : ""; font.family: r.cc.t.fontDisplay; font.pixelSize: 24; font.weight: Font.Bold }
            White { y: 29; width: parent.width - 80; text: Pray.city + (Pray.hijri ? ", " + Pray.hijri : "") }
            White { y: 29; anchors.right: parent.right; text: r.nx ? Config.tr("à ", "at ") + Pray.hm(r.nx.day.t[r.nx.i]) : "" } }
        Row { id: foot; visible: Pray.ready; x: 10; width: parent.width - 20; height: 44; anchors.bottom: parent.bottom; anchors.bottomMargin: 9
            Repeater { model: 5
                delegate: Rectangle { id: p; required property int index; readonly property bool on: !!r.nx && r.nx.i === index; readonly property bool rings: !Config.prayOn || Pray.active(index)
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
