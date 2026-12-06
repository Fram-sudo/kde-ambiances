import QtQuick
import "../../components"
import "../.."
Row {
    id: r
    property var cc; property var tile
    spacing: 6
    readonly property var acts: [
        ["lock", r.cc.tr("Verrouiller (Meta + L)", "Lock (Meta + L)"), () => r.cc.sh("loginctl lock-session"), false],
        ["moon", r.cc.tr("Mettre en veille", "Sleep"), () => r.ask("sleep"), false],
        ["logout", r.cc.tr("Se déconnecter", "Log out"), () => r.ask("logout"), false],
        ["restart", r.cc.tr("Redémarrer", "Restart"), () => r.ask("restart"), false],
        ["power", r.cc.tr("Éteindre", "Shut down"), () => r.ask("power"), true]
    ]
    // d'abord ce qui bloquerait (sans rien fermer) ; si rien ne bloque, la confirmation habituelle
    function ask(kind) {
        const T = r.cc.tr
        const q = { logout: T("Te déconnecter de ta session ?", "Log out of your session?"),
                    restart: T("Redémarrer l'ordinateur ?", "Restart the computer?"), power: T("Éteindre l'ordinateur ?", "Shut down the computer?") }[kind]
        ShellState.checkSession(kind, () => { if (kind === "sleep") ShellState.runSession("sleep"); else r.cc.confirm(q, () => ShellState.runSession(kind)) })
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
