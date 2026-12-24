import QtQuick
import "../../components"
import "../.."
Row {
    id: r
    property var cc; property var tile
    spacing: (width - 5 * Math.min(44, (width - 24) / 5)) / 4
    width: parent ? parent.width : 0
    readonly property var acts: [
        ["lock", r.cc.tr("Verrouiller (Meta + L)", "Lock (Meta + L)"), () => ShellState.leave("lock"), false],
        ["moon", r.cc.tr("Mettre en veille", "Sleep"), () => ShellState.leave("sleep"), false],
        ["logout", r.cc.tr("Fermer la session", "Log out"), () => ShellState.leave("logout"), false],
        ["restart", r.cc.tr("Redémarrer", "Restart"), () => ShellState.leave("restart"), false],
        ["power", r.cc.tr("Éteindre", "Shut down"), () => ShellState.leave("power"), false]
    ]
    Repeater {
        model: r.acts
        delegate: IconButton {
            required property var modelData
            cc: r.cc; icon: modelData[0]; tip: modelData[1]; active: modelData[3]
            width: Math.min(44, (r.width - 24) / 5); height: width; anchors.verticalCenter: parent.verticalCenter
            iconSize: 19
            onClicked: modelData[2]()
        }
    }
}
