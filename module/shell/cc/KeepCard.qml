// Réglages > Mises à jour : les versions gardées, ou les sauvegardes des réglages. On confirme sur la ligne même.
import QtQuick
import "../components"
import ".."

Rectangle {
    id: k
    property var cc
    property bool saves: false             // false : les versions
    property string ask: ""                // ligne à confirmer
    signal file()
    readonly property var rows: saves ? Upd.s.saves : Upd.s.versions
    radius: Theme.rc; color: cc.t.info; implicitHeight: col.height + 30
    Bord { tone: "info" }
    function when(ms) {
        const d = new Date(ms), n = new Date(), days = Math.round((new Date(n.getFullYear(), n.getMonth(), n.getDate()) - new Date(d.getFullYear(), d.getMonth(), d.getDate())) / 864e5)
        return (days === 0 ? cc.tr("Aujourd'hui", "Today") : days === 1 ? cc.tr("Hier", "Yesterday") : d.toLocaleDateString(Qt.locale(cc.fr ? "fr_FR" : "en_GB"), "d MMMM")) + ", " + Qt.formatTime(d, Config.use12h ? "h:mm AP" : "HH:mm")
    }
    function why(w) { return w === "main" ? cc.tr("Faite à la main", "Made by hand") : w === "reprise" ? cc.tr("Avant de reprendre une sauvegarde", "Before restoring a backup") : cc.tr("Avant de passer en " + w, "Before moving to " + w) }
    Column { id: col; x: 16; y: 15; width: parent.width - 32; spacing: 4
        Item { width: parent.width; height: 27
            Label { cc: k.cc; px: 15; bold: true; text: k.saves ? k.cc.tr("Sauvegardes de tes réglages", "Backups of your settings") : k.cc.tr("Revenir en arrière", "Go back") }
            Label { anchors.right: parent.right; y: 1; cc: k.cc; px: 12.5; muted: true; text: k.saves ? k.cc.tr("Tuiles, ville, prières, notes", "Tiles, city, prayers, notes") : k.cc.tr("Les 3 dernières versions restent sur ton PC", "The last 3 versions stay on your PC") } }
        Label { visible: k.saves ? !k.rows.length : k.rows.length < 2; width: parent.width; cc: k.cc; px: 13; muted: true; wrapMode: Text.WordWrap; maximumLineCount: 2; bottomPadding: 6
            text: k.saves ? k.cc.tr("Aucune pour l'instant. Il s'en fait une toute seule avant chaque mise à jour.", "None yet. One is made before every update.") : k.cc.tr("Une seule pour l'instant : les prochaines s'ajouteront ici.", "Just one for now: the next ones will show up here.") }
        Repeater { model: k.rows
            delegate: Item { id: ln; required property var modelData; readonly property string key: k.saves ? modelData.id : modelData.v; readonly property bool now: !k.saves && !!modelData.now; width: col.width; height: 50
                Rectangle { width: 34; height: 34; radius: 17; color: ln.now ? k.cc.t.acc : k.cc.t.surf; anchors.verticalCenter: parent.verticalCenter
                    Icon { anchors.centerIn: parent; size: 16; name: k.saves ? "save" : ln.now ? "check" : "undo"; color: ln.now ? k.cc.t.af : k.cc.t.tx } }
                Column { x: 47; width: parent.width - x - bt.width - 12; anchors.verticalCenter: parent.verticalCenter; spacing: 1
                    Label { cc: k.cc; px: 14; bold: true; width: parent.width; text: k.saves ? k.when(ln.modelData.at) : ln.modelData.v }
                    Label { cc: k.cc; px: 12.5; muted: true; width: parent.width; visible: text !== ""; text: k.saves ? k.why(ln.modelData.why) : ((k.cc.fr ? ln.modelData.fr : ln.modelData.en) || [])[0] || "" } }
                Row { id: bt; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; spacing: 6
                    Label { visible: ln.now; cc: k.cc; px: 13; bold: true; color: k.cc.t.at; text: k.cc.tr("Installée", "Installed") }
                    Chip { cc: k.cc; h: 32; visible: !ln.now && k.ask !== ln.key && !Upd.working; text: k.saves ? k.cc.tr("Reprendre", "Restore") : k.cc.tr("Remettre", "Put back"); onClicked: k.ask = ln.key }
                    Chip { cc: k.cc; h: 32; visible: k.ask === ln.key; text: k.cc.tr("Annuler", "Cancel"); onClicked: k.ask = "" }
                    Chip { cc: k.cc; h: 32; visible: k.ask === ln.key; active: true; text: k.saves ? k.cc.tr("Oui, reprendre", "Yes, restore") : k.cc.tr("Oui, remettre la " + ln.key, "Yes, put " + ln.key + " back"); onClicked: { k.ask = ""; if (k.saves) Upd.restore(ln.modelData.id); else Upd.back(ln.key) } } } } }
        Flow { visible: k.saves; width: parent.width; spacing: 7; topPadding: 7
            Chip { cc: k.cc; h: 34; active: true; text: k.cc.tr("Sauvegarder maintenant", "Back up now"); onClicked: Upd.save() }
            Chip { cc: k.cc; h: 34; text: k.cc.tr("Enregistrer dans un fichier", "Save to a file"); onClicked: Upd.toFile() }
            Chip { cc: k.cc; h: 34; text: k.cc.tr("Reprendre un fichier…", "Restore a file…"); onClicked: k.file() } }
        Label { visible: k.saves && Upd.exported !== ""; width: parent.width; topPadding: 5; cc: k.cc; px: 12.5; muted: true; text: k.cc.tr("Enregistré : ", "Saved: ") + Upd.exported.replace(/^\/home\/[^/]+/, "~") }
    }
}
