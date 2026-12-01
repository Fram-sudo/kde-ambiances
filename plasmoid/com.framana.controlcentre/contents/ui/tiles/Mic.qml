// Micro : entrée choisie, coupure, et vu-mètre qui ne réagit qu'au micro (pas à la musique).
import QtQuick
import "../components"
Item {
    id: r
    property var cc; property var tile
    property var sources: []
    property bool muted: false
    readonly property bool compact: tile.rs === 1
    Timer { interval: 3000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: { r.cc.helper("pa sources", o => { if (o) r.sources = o }); r.cc.helper("volume", o => { if (o) r.muted = o.source.muted }) } }
    function short(s) { return s.desc.replace(/(Analog|Digital) (Stereo|Mono).*$/i, "").replace(/\s+Input$/i, "").trim() || s.desc }
    function menu() { return [{ sec: r.cc.tr("Entrée", "Input") }].concat(r.sources.map(s => ({ label: r.short(s), icon: "mic", checked: s.default, action: () => r.cc.sh("pactl set-default-source " + r.cc.q(s.name)) }))).concat([{ sep: true }, { label: r.cc.tr("Configurer le son…", "Configure audio…"), icon: "gear", action: () => r.cc.sh("systemsettings kcm_pulseaudio") }]) }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.RightButton; onClicked: (m) => r.cc.openMenu(r.menu(), r, m.x, m.y) }
    Item { id: head; visible: !r.compact; width: parent.width; height: visible ? 18 : 0
        TileHead { cc: r.cc; icon: "mic"; text: r.cc.tr("Micro", "Microphone") }
        Label { anchors.right: parent.right; cc: r.cc; muted: true; px: 10; bold: true; text: r.muted ? r.cc.tr("Micro coupé", "Mic muted") : meter.status === Loader.Ready ? r.cc.tr("Parle pour tester", "Speak to test") : r.cc.tr("Niveau indisponible", "Level unavailable") } }
    Row {
        id: devs
        visible: !r.compact
        y: head.height + 8; width: parent.width; height: visible ? 32 : 0; spacing: 6
        Repeater {
            model: r.sources.slice(0, 3)
            delegate: Rectangle {
                required property var modelData
                width: (devs.width - (Math.min(3, r.sources.length) - 1) * 6) / Math.min(3, r.sources.length); height: 32
                radius: 16; color: modelData.default ? r.cc.t.acc : r.cc.t.surf
                Label { anchors.centerIn: parent; width: parent.width - 20; horizontalAlignment: Text.AlignHCenter; cc: r.cc; bold: true; px: 11; color: modelData.default ? r.cc.t.af : r.cc.t.tx; text: r.short(modelData) }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: r.cc.sh("pactl set-default-source " + r.cc.q(modelData.name)) }
            }
        }
    }
    Row {
        y: r.compact ? 0 : devs.y + devs.height + 8
        width: parent.width; height: parent.height - y; spacing: 10
        IconButton { cc: r.cc; size: 30; round: true; icon: "mic"; active: r.muted; anchors.verticalCenter: parent.verticalCenter
            tip: r.muted ? r.cc.tr("Réactiver le micro", "Unmute mic") : r.cc.tr("Couper le micro", "Mute mic")
            onClicked: { r.muted = !r.muted; r.cc.sh("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle") } }
        Loader {
            id: meter
            width: parent.width - 40; height: Math.min(40, parent.height); anchors.verticalCenter: parent.verticalCenter
            active: r.cc.expanded
            source: "MicMeter.qml"
            onLoaded: { item.cc = r.cc; item.muted = Qt.binding(() => r.muted) }
        }
    }
}
