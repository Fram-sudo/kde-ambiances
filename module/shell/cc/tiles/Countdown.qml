// Compte à rebours jusqu'à une date. Un clic pour changer la date et le nom.
import QtQuick
import "../../components"
import "../.."
Item {
    id: r
    property var cc; property var tile
    property bool edit: false
    readonly property var cd: { r.cc.dataRev; const n = new Date(); return r.cc.store.countdown || { d: (n.getFullYear() + 1) + "-01-01", n: r.cc.tr("le Nouvel An", "New Year") } }
    readonly property int days: { const a = Info.now, p = cd.d.split("-"); return Math.round((new Date(+p[0], +p[1] - 1, +p[2]) - new Date(a.getFullYear(), a.getMonth(), a.getDate())) / 86400000) }
    function save() {
        const m = /^(\d{1,2})[\/.\- ](\d{1,2})(?:[\/.\- ](\d{2,4}))?$/.exec(dt.text.trim()); const t = new Date()
        let d = cd.d
        if (m) { let y = m[3] ? +m[3] : t.getFullYear(); if (y < 100) y += 2000; let x = new Date(y, +m[2] - 1, +m[1]); if (!m[3] && x < t) x = new Date(y + 1, +m[2] - 1, +m[1]); d = x.getFullYear() + "-" + String(x.getMonth() + 1).padStart(2, "0") + "-" + String(x.getDate()).padStart(2, "0") }
        r.cc.store.countdown = { d: d, n: nm.text.trim() || cd.n }; r.cc.saveData(); r.edit = false
    }
    component In: Rectangle { property alias text: i.text; property string ph; signal ok(); width: parent.width; height: 32; radius: 12; color: r.cc.t.surf
        Relief { cc: r.cc; sunk: true }
        TextInput { id: i; anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10; verticalAlignment: TextInput.AlignVCenter; clip: true; selectByMouse: true; color: r.cc.t.tx; font.family: r.cc.t.fontBody; font.pixelSize: 13; onAccepted: parent.ok()
            Label { cc: r.cc; muted: true; px: 13; text: parent.parent.ph; visible: !i.text; anchors.verticalCenter: parent.verticalCenter } } }
    Column { visible: !r.edit; anchors.centerIn: parent; width: parent.width
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: Math.abs(r.days); color: r.cc.t.at; font.family: r.cc.t.fontDisplay; font.pixelSize: Math.min(64, r.height * 0.42); font.weight: Font.Bold }
        Label { anchors.horizontalCenter: parent.horizontalCenter; cc: r.cc; px: 14; bold: true; text: r.days === 0 ? r.cc.tr("C'est aujourd'hui", "It's today") : Math.abs(r.days) === 1 ? r.cc.tr("jour", "day") : r.cc.tr("jours", "days") }
        Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; cc: r.cc; px: 12.5; muted: true; text: (r.days < 0 ? r.cc.tr("depuis ", "since ") : r.cc.tr("avant ", "until ")) + r.cd.n } }
    MouseArea { anchors.fill: parent; enabled: !r.edit; cursorShape: Qt.PointingHandCursor; onClicked: { nm.text = r.cd.n; dt.text = r.cd.d.split("-").reverse().join("/"); r.edit = true } }
    Column { visible: r.edit; anchors.centerIn: parent; width: parent.width; spacing: 7
        In { id: nm; ph: r.cc.tr("le concert", "the concert"); onOk: r.save() }
        In { id: dt; ph: "25/12/2026"; onOk: r.save() }
        Chip { cc: r.cc; h: 28; active: true; text: "OK"; anchors.horizontalCenter: parent.horizontalCenter; onClicked: r.save() } }
}
