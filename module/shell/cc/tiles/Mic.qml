// Micro : entrée choisie, coupure, et vu-mètre qui ne réagit qu'au micro (pas à la musique).
import QtQuick
import Quickshell
import "../../components"
import "../.."
Item {
    id: r
    property var cc; property var tile
    readonly property var sources: Audio.sources
    readonly property var src: Audio.source
    readonly property bool muted: !!(src && src.audio && src.audio.muted)
    readonly property bool compact: tile.rs === 1
    function menu() {
        return [{ sec: r.cc.tr("Entrée", "Input") }]
            .concat(r.sources.map(s => ({ label: Audio.label(s), icon: "mic", checked: s === r.src, action: () => Audio.setDefaultSource(s) })))
            .concat([{ sep: true }, { label: r.cc.tr("Configurer le son…", "Configure audio…"), icon: "gear", action: () => ShellState.runFromCC(["systemsettings", "kcm_pulseaudio"]) }])
    }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.RightButton; onClicked: (m) => r.cc.openMenu(r.menu(), r, m.x, m.y) }
    Item { id: head; visible: !r.compact; width: parent.width; height: visible ? 18 : 0
        TileHead { cc: r.cc; icon: "mic"; text: r.cc.tr("Micro", "Microphone") }
        Label { anchors.right: parent.right; cc: r.cc; muted: true; px: 11.5; bold: true; text: r.muted ? r.cc.tr("Micro coupé", "Mic muted") : r.cc.tr("Parle pour tester", "Speak to test") } }
    Row {
        id: devs
        readonly property int n: Math.max(1, Math.min(3, r.sources.length))
        visible: !r.compact
        y: head.height + 8; width: parent.width; height: visible ? 32 : 0; spacing: 6
        Repeater {
            model: r.sources.slice(0, 3)
            delegate: Rectangle {
                required property var modelData
                readonly property bool on: modelData === r.src
                width: (devs.width - (devs.n - 1) * 6) / devs.n; height: 32
                radius: 16; color: on ? r.cc.t.acc : r.cc.t.surf
                Relief { cc: r.cc; tone: parent.on ? "accent" : "face"; pressed: sma.pressed }
                Label { anchors.centerIn: parent; width: parent.width - 20; horizontalAlignment: Text.AlignHCenter; cc: r.cc; bold: true; px: 12.5; color: on ? r.cc.t.af : r.cc.t.tx; text: Audio.label(modelData) }
                Hint { text: Audio.label(modelData); sub: parent.on ? r.cc.tr("Utilisé en ce moment", "In use") : r.cc.tr("Clique pour l'utiliser", "Click to use it") }
                MouseArea { id: sma; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Audio.setDefaultSource(modelData) }
            }
        }
    }
    Row {
        y: r.compact ? 0 : devs.y + devs.height + 8
        width: parent.width; height: parent.height - y; spacing: 10
        IconButton { cc: r.cc; size: 30; round: true; icon: "mic"; active: r.muted; anchors.verticalCenter: parent.verticalCenter
            tip: r.muted ? r.cc.tr("Réactiver le micro", "Unmute mic") : r.cc.tr("Couper le micro", "Mute mic")
            onClicked: if (r.src && r.src.audio) r.src.audio.muted = !r.src.audio.muted }
        MicMeter {
            width: parent.width - 40; height: Math.min(40, parent.height); anchors.verticalCenter: parent.verticalCenter
            cc: r.cc
            muted: r.muted
            sourceName: r.src ? r.src.name : ""
            active: r.cc.expanded && !r.muted
        }
    }
}
