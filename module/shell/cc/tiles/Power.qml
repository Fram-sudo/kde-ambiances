import QtQuick
import "../../components"
import "../.."
Row {
    id: r
    property var cc; property var tile
    spacing: 6
    readonly property var acts: [
        ["lock", r.cc.tr("Verrouiller (Meta + L)", "Lock (Meta + L)"), () => r.cc.sh("loginctl lock-session"), false],
        ["moon", r.cc.tr("Mettre en veille", "Sleep"), () => r.cc.sh("systemctl suspend"), false],
        ["logout", r.cc.tr("Se déconnecter", "Log out"), () => r.cc.confirm(r.cc.tr("Te déconnecter de ta session ?", "Log out of your session?"), () => ShellState.sessionAction(r.cc.tr("À bientôt", "See you soon"), "gdbus call --session --dest org.kde.Shutdown --object-path /Shutdown --method org.kde.Shutdown.logout")), false],
        ["restart", r.cc.tr("Redémarrer", "Restart"), () => r.cc.confirm(r.cc.tr("Redémarrer l'ordinateur ?", "Restart the computer?"), () => ShellState.sessionAction(r.cc.tr("Redémarrage", "Restarting"), "gdbus call --session --dest org.kde.Shutdown --object-path /Shutdown --method org.kde.Shutdown.logoutAndReboot")), false],
        ["power", r.cc.tr("Éteindre", "Shut down"), () => r.cc.confirm(r.cc.tr("Éteindre l'ordinateur ?", "Shut down the computer?"), () => ShellState.sessionAction(r.cc.tr("Extinction", "Shutting down"), "gdbus call --session --dest org.kde.Shutdown --object-path /Shutdown --method org.kde.Shutdown.logoutAndShutdown")), true]
    ]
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
