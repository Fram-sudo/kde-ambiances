// Réglages > Mises à jour : où on en est, ce qui change, et le bouton pour installer.
import QtQuick
import "../components"
import ".."

Rectangle {
    id: u
    property var cc
    readonly property var r: Upd.run
    readonly property var s: Upd.s
    readonly property string k: Upd.working ? "run" : r.st === "fail" || r.st === "err" ? r.st : s.next && !later ? "new" : r.st === "back" ? "back" : "ok"
    property bool later: false
    radius: Theme.rc; color: k === "fail" || k === "err" ? Qt.tint(cc.t.info, "#26e5484d") : cc.t.info
    Bord { tone: "info" }
    implicitHeight: col.height + 32
    function step() {
        const tr = cc.tr, v = r.v || ""
        return r.st === "mdp" ? tr("J'attends ton mot de passe", "Waiting for your password") : ({ sauve: tr("Je sauvegarde tes réglages", "Backing up your settings"), charge: tr("Je télécharge la nouvelle version", "Downloading the new version"),
            installe: tr("J'installe la " + v, "Installing " + v), relance: tr("Je relance les pastilles et le dock", "Restarting the pills and the dock"), remets: tr("Je remets la " + v, "Putting " + v + " back") })[r.step] || ""
    }
    function why() {
        const tr = cc.tr
        return ({ reseau: tr("Pas de connexion à GitHub, ou des fichiers du thème modifiés à la main. Rien n'a changé sur ton PC.", "No connection to GitHub, or theme files edited by hand. Nothing changed on your PC."),
            depot: tr("Le dossier du thème est introuvable. Réinstalle-le avec la commande du README.", "The theme folder is missing. Reinstall it with the README command."), garde: tr("Cette version n'est plus sur ton PC.", "This version is no longer on your PC."),
            demarre: tr("La coque répond mal. Tu peux remettre la version d'avant, juste en dessous.", "The shell isn't responding well. You can put the previous version back, just below.") })[r.step]
            || tr("L'installation s'est arrêtée en route. Tu peux réessayer, ou remettre la version d'avant.", "The installation stopped halfway. You can try again, or put the previous version back.")
    }
    function ago(ms) { const m = Math.floor((Upd.clock - ms) / 60000); return m < 2 ? cc.tr("Vérifié à l'instant", "Checked just now") : m < 60 ? cc.tr("Vérifié il y a " + m + " min", "Checked " + m + " min ago") : m < 1440 ? cc.tr("Vérifié il y a " + Math.floor(m / 60) + " h", "Checked " + Math.floor(m / 60) + " h ago") : cc.tr("Vérifié il y a " + Math.floor(m / 1440) + " j", "Checked " + Math.floor(m / 1440) + " d ago") }
    Column { id: col; x: 16; y: 16; width: parent.width - 32; spacing: 13
        Item { width: parent.width; height: Math.max(44, tx.height); visible: u.k !== "run"
            Rectangle { id: ic; width: 44; height: 44; radius: 22; color: u.cc.t.soft; anchors.verticalCenter: parent.verticalCenter
                Icon { anchors.centerIn: parent; size: 21; color: u.cc.t.at; name: u.k === "new" ? "up" : u.k === "ok" ? "check" : "undo" } }
            Column { id: tx; x: 58; width: parent.width - 58 - bt.width - 14; anchors.verticalCenter: parent.verticalCenter; spacing: 2
                Label { cc: u.cc; px: 16; bold: true; width: parent.width; text: u.k === "new" ? u.cc.tr("La " + u.s.next + " est prête", u.s.next + " is ready") : u.k === "back" ? u.cc.tr("Tu es revenu en " + u.s.v, "You're back on " + u.s.v)
                    : u.k === "fail" ? u.cc.tr("La " + u.r.old + " n'a pas démarré, tu es de retour en " + u.r.v, u.r.old + " didn't start, you're back on " + u.r.v) : u.k === "err" ? u.cc.tr("Ça n'a pas abouti", "It didn't finish")
                    : u.s.next ? u.cc.tr("Tu es en " + u.s.v, "You're on " + u.s.v) : u.cc.tr("Tu es à jour, en " + u.s.v, "You're up to date, on " + u.s.v) }
                Label { cc: u.cc; px: 13; muted: true; width: parent.width; wrapMode: Text.WordWrap; maximumLineCount: 3
                    text: Upd.checking ? u.cc.tr("Je regarde…", "Checking…") : u.k === "new" ? (u.s.bad === u.s.next ? u.cc.tr("Elle n'a pas démarré la dernière fois. ", "It didn't start last time. ") : "") + u.cc.tr("Tu es en " + u.s.v + ". Rien ne s'installe sans ton clic.", "You're on " + u.s.v + ". Nothing installs without your click.")
                        : u.k === "back" ? u.cc.tr("Elle reste jusqu'à ce que tu installes une autre version.", "It stays until you install another version.") : u.k === "fail" ? u.cc.tr("Tes réglages et tes tuiles n'ont pas bougé. La prochaine version te sera proposée.", "Your settings and tiles are untouched. You'll hear about the next version.")
                        : u.k === "err" ? u.why() : Upd.offline ? u.cc.tr("Pas de connexion à GitHub, réessaie plus tard", "No connection to GitHub, try again later") : u.s.at ? u.ago(u.s.at) : u.cc.tr("Pas encore vérifié", "Not checked yet") } }
            Row { id: bt; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; spacing: 6
                Chip { cc: u.cc; h: 36; visible: u.k === "new"; text: u.cc.tr("Plus tard", "Later"); onClicked: u.later = true }
                Chip { cc: u.cc; h: 36; visible: u.k === "new"; active: true; text: u.cc.tr("Installer", "Install"); onClicked: Upd.install() }
                Chip { cc: u.cc; h: 36; visible: u.k === "fail" || u.k === "err"; text: u.cc.tr("D'accord", "Got it"); onClicked: { u.later = u.k === "fail"; Upd.forget() } }
                Chip { cc: u.cc; h: 36; visible: u.k === "ok" || u.k === "back"; text: u.s.next ? u.cc.tr("Voir la " + u.s.next, "See " + u.s.next) : u.cc.tr("Vérifier", "Check"); onClicked: { if (u.s.next) { u.later = false; Upd.forget() } else Upd.check() } } } }
        Column { visible: u.k === "new" && u.s.news.length > 0; width: parent.width; spacing: 7      // ce qui change, version par version
            Repeater { model: u.s.news.slice(0, 4)
                delegate: Column { id: nv; required property var modelData; width: parent.width; spacing: 5
                    Label { visible: u.s.news.length > 1; cc: u.cc; px: 12.5; bold: true; muted: true; text: nv.modelData.v }
                    Repeater { model: (u.cc.fr ? nv.modelData.fr : nv.modelData.en) || []
                        delegate: Item { required property var modelData; width: nv.width; height: li.height
                            Rectangle { x: 5; y: 7; width: 6; height: 6; radius: 3; color: u.cc.t.at }
                            Label { id: li; x: 20; width: parent.width - 20; cc: u.cc; px: 14; wrapMode: Text.WordWrap; maximumLineCount: 3; text: modelData } } } } } }
        Column { visible: u.k === "run"; width: parent.width; spacing: 11
            Item { width: parent.width; height: 20
                Label { cc: u.cc; px: 16; bold: true; text: u.step() }
                Label { anchors.right: parent.right; cc: u.cc; px: 14; bold: true; color: u.cc.t.at; font.features: ({ "tnum": 1 }); text: Math.round(u.r.p || 0) + " %" } }
            Rectangle { width: parent.width; height: 9; radius: 4.5; color: u.cc.t.track
                Rectangle { height: 9; radius: 4.5; color: u.cc.t.acc; width: Math.max(9, parent.width * Math.min(100, u.r.p || 0) / 100); Behavior on width { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } } } }
            Label { width: parent.width; cc: u.cc; px: 13; muted: true; wrapMode: Text.WordWrap; maximumLineCount: 2; text: u.cc.tr("Tu peux continuer à te servir du PC. À la fin, les pastilles et le dock disparaissent quelques secondes, le temps de redémarrer.", "You can keep using your PC. At the end, the pills and the dock disappear for a few seconds while they restart.") } }
    }
}
