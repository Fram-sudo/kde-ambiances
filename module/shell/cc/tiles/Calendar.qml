// Calendrier du mois. Les jours avec un événement (agenda Google en iCal) ont un point.
import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    property int off: 0
    readonly property date now: { r.cc.nowTick; return new Date() }
    readonly property date month: new Date(now.getFullYear(), now.getMonth() + off, 1)
    readonly property int lead: (month.getDay() + 6) % 7
    readonly property var evDays: {
        const s = {}
        ;(r.cc.events || []).forEach(e => { const d = new Date(e.start); if (d.getMonth() === month.getMonth() && d.getFullYear() === month.getFullYear()) s[d.getDate()] = true })
        return s
    }
    Item {
        id: head; width: parent.width; height: 30
        Row { anchors.verticalCenter: parent.verticalCenter; spacing: 6
            Label { cc: r.cc; display: true; bold: true; px: 17; text: { const s = r.month.toLocaleDateString(Qt.locale(r.cc.fr ? "fr_FR" : "en_GB"), "MMMM"); return s.charAt(0).toUpperCase() + s.slice(1) } }
            Label { cc: r.cc; muted: true; bold: true; px: 14.5; text: r.month.getFullYear(); anchors.baseline: parent.children[0].baseline } }
        Row { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; spacing: 2
            Chip { visible: r.off !== 0; cc: r.cc; h: 24; active: true; text: r.cc.tr("Aujourd'hui", "Today"); onClicked: r.off = 0 }
            IconButton { cc: r.cc; size: 30; round: true; bg: "transparent"; icon: "left"; tip: r.cc.tr("Mois précédent", "Previous month"); onClicked: r.off-- }
            IconButton { cc: r.cc; size: 30; round: true; bg: "transparent"; icon: "right"; tip: r.cc.tr("Mois suivant", "Next month"); onClicked: r.off++ } }
    }
    Row {
        id: wk; y: head.height + 4; width: parent.width
        Repeater { model: r.cc.fr ? ["lun", "mar", "mer", "jeu", "ven", "sam", "dim"] : ["mon", "tue", "wed", "thu", "fri", "sat", "sun"]
            delegate: Label { required property string modelData; required property int index; cc: r.cc; width: wk.width / 7; horizontalAlignment: Text.AlignHCenter
                px: 11.5; bold: true; muted: true; text: modelData.toUpperCase(); opacity: index > 4 ? 0.6 : 0.85; font.letterSpacing: 0.8 } }
    }
    Grid {
        id: g
        y: wk.y + wk.height + 4; width: parent.width; height: parent.height - y
        columns: 7
        readonly property real ch: height / 6
        Repeater {
            model: 42
            delegate: Item {
                required property int index
                readonly property date d: new Date(r.month.getFullYear(), r.month.getMonth(), 1 - r.lead + index)
                readonly property bool inM: d.getMonth() === r.month.getMonth()
                readonly property bool today: inM && r.off === 0 && d.getDate() === r.now.getDate()
                width: g.width / 7; height: g.ch
                opacity: inM ? (index % 7 > 4 ? 0.65 : 1) : 0.25
                readonly property var evs: inM ? (r.cc.events || []).filter(e => new Date(e.start).toDateString() === d.toDateString()) : []
                Hint { text: { if (!inM) return ""; const s = d.toLocaleDateString(Qt.locale(r.cc.fr ? "fr_FR" : "en_GB"), "dddd d MMMM"); return s.charAt(0).toUpperCase() + s.slice(1) }
                    sub: evs.length ? evs.slice(0, 2).map(e => e.title).join(", ") + (evs.length > 2 ? " +" + (evs.length - 2) : "") : today ? r.cc.tr("Aujourd'hui, rien de prévu", "Today, nothing planned") : r.cc.tr("Rien de prévu", "Nothing planned") }
                Rectangle { anchors.centerIn: parent; width: Math.min(26, parent.height - 2); height: width; radius: width / 2
                    color: today ? r.cc.t.acc : "transparent"; border.width: today ? 3 : 0; border.color: r.cc.t.track
                    Label { anchors.centerIn: parent; cc: r.cc; px: 13.5; bold: today; color: today ? r.cc.t.af : r.cc.t.tx; text: d.getDate() } }
                Rectangle { visible: inM && !today && !!r.evDays[d.getDate()]; width: 4; height: 4; radius: 2; color: r.cc.t.acc; anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom }
            }
        }
    }
}
