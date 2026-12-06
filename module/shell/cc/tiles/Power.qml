import QtQuick
import "../../components"
import "../.."
Row {
    id: r
    property var cc; property var tile
    spacing: 6
    readonly property string sd: "gdbus call --session --dest org.kde.Shutdown --object-path /Shutdown --method org.kde.Shutdown."
    readonly property var acts: [
        ["lock", r.cc.tr("Verrouiller (Meta + L)", "Lock (Meta + L)"), () => r.cc.sh("loginctl lock-session"), false],
        ["moon", r.cc.tr("Mettre en veille", "Sleep"), () => r.ask("sleep"), false],
        ["logout", r.cc.tr("Se déconnecter", "Log out"), () => r.ask("logout"), false],
        ["restart", r.cc.tr("Redémarrer", "Restart"), () => r.ask("restart"), false],
        ["power", r.cc.tr("Éteindre", "Shut down"), () => r.ask("power"), true]
    ]
    // avant d'agir : ce qui pourrait bloquer (mise à jour, téléchargement...) est dit dans la confirmation
    function ask(kind) {
        const T = r.cc.tr
        const q = { sleep: T("Mettre l'ordinateur en veille ?", "Put the computer to sleep?"), logout: T("Te déconnecter de ta session ?", "Log out of your session?"),
                    restart: T("Redémarrer l'ordinateur ?", "Restart the computer?"), power: T("Éteindre l'ordinateur ?", "Shut down the computer?") }[kind]
        const go = (blk) => {
            let txt = q
            if (blk && blk.length) txt = blk.map(b => b.who + (b.why ? " : " + b.why : "")).join("\n") + "\n" + T("empêche cette action pour l'instant. Continuer quand même ?", "is blocking this for now. Continue anyway?")
            if (kind === "sleep" && !(blk && blk.length)) { r.cc.sh("systemctl suspend"); return }
            r.cc.confirm(txt, () => {
                if (kind === "sleep") r.cc.sh("systemctl suspend -i")
                else if (kind === "logout") ShellState.sessionAction(T("À bientôt", "See you soon"), r.sd + "logout", "logout")
                else if (kind === "restart") ShellState.sessionAction(T("Redémarrage", "Restarting"), r.sd + "logoutAndReboot", "restart")
                else ShellState.sessionAction(T("Extinction", "Shutting down"), r.sd + "logoutAndShutdown", "power")
            })
        }
        if (kind === "logout") go([])
        else r.cc.helper("inhib " + (kind === "sleep" ? "sleep" : "shutdown"), go)
    }
    Repeater {
        model: r.acts
        delegate: IconButton {
            required property var modelData
            cc: r.cc; icon: modelData[0]; tip: modelData[1]; active: modelData[3]
            width: (r.width - 24) / 5; height: Math.min(36, r.height); anchors.verticalCenter: parent.verticalCenter
            iconSize: 17
            onClicked: modelData[2]()
        }
    }
}
