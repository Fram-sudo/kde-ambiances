// Réglages > Prières : où en est le ramadan, d'où vient la date, et la question de la veille.
import QtQuick
import "../components"
import ".."

Rectangle {
    id: r
    property var cc
    readonly property var i: Ramadan.info
    readonly property int n: i ? i.s - Ramadan.dn : 0
    radius: Theme.rc; color: cc.t.info; implicitHeight: Math.max(76, tx.height + 30)
    Bord { tone: "info" }
    Rectangle { x: 16; width: 44; height: 44; radius: 22; color: r.cc.t.soft; anchors.verticalCenter: parent.verticalCenter; Icon { anchors.centerIn: parent; name: "crescent"; size: 21; color: r.cc.t.at } }
    Column { id: tx; x: 74; width: parent.width - x - (bt.visible ? bt.width + 30 : 16); anchors.verticalCenter: parent.verticalCenter; spacing: 3
        Label { cc: r.cc; px: 16; bold: true; width: parent.width; wrapMode: Text.WordWrap; maximumLineCount: 2; text: !r.i ? "" : Ramadan.question === "s" ? r.cc.tr("Le ramadan commence demain ?", "Does Ramadan start tomorrow?") : Ramadan.question === "e" ? r.cc.tr("L'Aïd, c'est demain ?", "Is Eid tomorrow?")
            : Ramadan.day ? r.cc.tr("Jour " + Ramadan.day + " du ramadan", "Day " + Ramadan.day + " of Ramadan") : Ramadan.dn >= r.i.e ? r.cc.tr("Aïd moubarak !", "Eid Mubarak!")
            : (r.i.sure || r.i.mine ? r.cc.tr("Le ramadan commence le ", "Ramadan starts on ") : r.cc.tr("Le ramadan devrait commencer le ", "Ramadan should start on ")) + Ramadan.date(r.i.s) }
        Label { cc: r.cc; px: 13; muted: true; width: parent.width; wrapMode: Text.WordWrap; maximumLineCount: 4; text: { if (!r.i) return ""
            const src = r.i.mine ? r.cc.tr("Date réglée par toi.", "Date set by you.") : r.i.by ? r.cc.tr("Annoncé par : ", "Announced by: ") + r.i.by + "." : r.i.late ? r.cc.tr("Dans ton pays, la lune est souvent vue un jour après l'Arabie saoudite.", "In your country the moon is often seen a day after Saudi Arabia.") : r.cc.tr("D'après le calendrier Umm al-Qura.", "From the Umm al-Qura calendar.")
            const eid = r.cc.tr("Aïd le ", "Eid on ") + Ramadan.date(r.i.e)
            if (Ramadan.question) return r.cc.tr("Prévu le ", "Expected on ") + Ramadan.date(Ramadan.question === "s" ? r.i.s : r.i.e) + ". " + src
            if (Ramadan.day) return eid + r.cc.tr(". Je te demanderai de confirmer la veille.", ". I'll ask you to confirm the evening before.")
            return r.cc.tr("Dans " + r.n + " jours, ", "In " + r.n + " days, ") + eid.charAt(0).toLowerCase() + eid.slice(1) + ". " + src + r.cc.tr(" Je te demanderai de confirmer la veille.", " I'll ask you to confirm the evening before.") } } }
    Row { id: bt; visible: Ramadan.question !== ""; anchors.right: parent.right; anchors.rightMargin: 16; anchors.verticalCenter: parent.verticalCenter; spacing: 6
        Chip { cc: r.cc; h: 34; text: r.cc.tr("Après-demain", "The day after"); onClicked: Ramadan.answer(Ramadan.question, false) }
        Chip { cc: r.cc; h: 34; active: true; text: r.cc.tr("Oui, demain", "Yes, tomorrow"); onClicked: Ramadan.answer(Ramadan.question, true) } }
}
