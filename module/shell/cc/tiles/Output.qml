// Sortie audio : tes appareils (casque, enceintes, écran...) et le volume, en direct (PipeWire).
import QtQuick
import Quickshell
import "../../components"
import "../.."
Item {
    id: r
    property var cc; property var tile
    readonly property var sinks: Audio.sinks
    readonly property bool compact: tile.rs === 1
    function menu() {
        return [{ sec: r.cc.tr("Sortie", "Output") }]
            .concat(r.sinks.map(s => ({ label: Audio.label(s), icon: Audio.deviceIcon(s), checked: s === Audio.sink, action: () => Audio.setDefaultSink(s) })))
            .concat([{ sep: true }, { label: r.cc.tr("Configurer le son…", "Configure audio…"), icon: "gear", action: () => Quickshell.execDetached(["systemsettings", "kcm_pulseaudio"]) }])
    }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.RightButton; onClicked: (m) => r.cc.openMenu(r.menu(), r, m.x, m.y) }
    Item { id: head; visible: !r.compact; width: parent.width; height: visible ? 18 : 0
        TileHead { cc: r.cc; icon: "headphones"; text: r.cc.tr("Sortie", "Output") }
        Label { anchors.right: parent.right; cc: r.cc; muted: true; px: 11; bold: true; text: Audio.label(Audio.sink) } }
    Row {
        id: devs
        readonly property int n: Math.max(1, Math.min(4, r.sinks.length))
        y: r.compact ? (parent.height - height) / 2 : head.height + 8
        width: r.compact ? Math.min(parent.width * 0.45, r.sinks.length * 52) : parent.width
        height: r.compact ? 40 : Math.min(48, parent.height - head.height - 46)
        spacing: 6
        Repeater {
            model: r.sinks.slice(0, 4)
            delegate: Rectangle {
                required property var modelData
                readonly property bool on: modelData === Audio.sink
                width: (devs.width - (devs.n - 1) * 6) / devs.n; height: devs.height
                radius: r.cc.t.radiusTile * 0.7; color: on ? r.cc.t.acc : r.cc.t.surf
                Behavior on color { ColorAnimation { duration: 150 } }
                Row { anchors.centerIn: parent; spacing: 7
                    Icon { name: Audio.deviceIcon(modelData); size: 16; color: on ? r.cc.t.af : r.cc.t.tx; anchors.verticalCenter: parent.verticalCenter }
                    Label { visible: !r.compact && r.tile.cs >= 3; cc: r.cc; bold: true; px: 11; color: on ? r.cc.t.af : r.cc.t.tx; text: Audio.label(modelData)
                        width: Math.min(implicitWidth, devs.width / devs.n - 40); anchors.verticalCenter: parent.verticalCenter } }
                MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Audio.setDefaultSink(modelData)
                    onEntered: r.cc.showTip(parent, modelData.description || modelData.name); onExited: r.cc.hideTip(parent) }
            }
        }
    }
    Row {
        x: r.compact ? devs.width + 14 : 0
        y: r.compact ? (parent.height - height) / 2 : parent.height - height
        width: parent.width - x; spacing: 10
        IconButton { cc: r.cc; size: 26; round: true; bg: "transparent"; icon: Audio.muted ? "volx" : "vol"; active: Audio.muted
            tip: Audio.muted ? r.cc.tr("Rétablir le son", "Unmute") : r.cc.tr("Couper le son", "Mute"); onClicked: Audio.toggleMute(); anchors.verticalCenter: parent.verticalCenter }
        Slider { cc: r.cc; width: parent.width - 36; value: Audio.volume * 100; anchors.verticalCenter: parent.verticalCenter
            onMoved: (v) => Audio.setVolume(v / 100) }
    }
}
