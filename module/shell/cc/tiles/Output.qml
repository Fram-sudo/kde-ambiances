// Sortie audio : la liste de tes appareils avec un nom lisible, la sortie active cochée,
// un clic pour changer ; le volume en bas. Petite tuile : des pastilles.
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
            .concat(r.sinks.map(s => ({ label: Audio.prettyName(s), icon: Audio.deviceIcon(s), checked: s === Audio.sink, action: () => Audio.setDefaultSink(s) })))
            .concat([{ sep: true }, { label: r.cc.tr("Configurer le son…", "Configure audio…"), icon: "gear", action: () => r.cc.open("systemsettings kcm_pulseaudio") }])
    }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.RightButton; onClicked: (m) => r.cc.openMenu(r.menu(), r, m.x, m.y) }

    // ---- petite tuile : pastilles
    Row {
        visible: r.compact
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6
        Repeater {
            model: r.compact ? r.sinks.slice(0, 4) : []
            delegate: Rectangle {
                required property var modelData
                readonly property bool on: modelData === Audio.sink
                width: 44; height: 40; radius: r.cc.t.radiusTile * 0.7; color: on ? r.cc.t.acc : r.cc.t.surf
                Icon { anchors.centerIn: parent; name: Audio.deviceIcon(modelData); size: 16; color: parent.on ? r.cc.t.af : r.cc.t.tx }
                MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Audio.setDefaultSink(modelData)
                    onEntered: r.cc.showTip(parent, Audio.prettyName(modelData)); onExited: r.cc.hideTip(parent) }
            }
        }
    }

    // ---- grande tuile : la liste
    TileHead { id: head; visible: !r.compact; cc: r.cc; icon: "headphones"; text: r.cc.tr("Sortie audio", "Audio output") }
    ListView {
        id: lv
        visible: !r.compact
        y: head.height + 8; width: parent.width; height: parent.height - y - vol.height - 10
        clip: true; spacing: 4; boundsBehavior: Flickable.StopAtBounds
        model: r.compact ? [] : r.sinks
        delegate: Rectangle {
            required property var modelData
            readonly property bool on: modelData === Audio.sink
            width: lv.width; height: 36; radius: r.cc.t.radiusTile * 0.7
            color: on ? r.cc.t.acc : (dma.containsMouse ? r.cc.t.track : r.cc.t.surf)
            Behavior on color { ColorAnimation { duration: Motion.fast } }
            Icon { x: 12; anchors.verticalCenter: parent.verticalCenter; name: Audio.deviceIcon(modelData); size: 17; color: parent.on ? r.cc.t.af : r.cc.t.acc }
            Column {
                x: 40; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 80
                Label { cc: r.cc; bold: true; px: 12; width: parent.width; color: on ? r.cc.t.af : r.cc.t.tx; text: Audio.prettyName(modelData) }
                Label { cc: r.cc; px: 10; width: parent.width; color: on ? r.cc.t.af : r.cc.t.mu; opacity: 0.85; text: Audio.kindText(modelData) + (on ? r.cc.tr(" · en cours", " · active") : "") }
            }
            Icon { visible: parent.on; anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter; name: "check"; size: 16; color: r.cc.t.af }
            MouseArea { id: dma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Audio.setDefaultSink(modelData) }
        }
    }

    Row {
        id: vol
        x: r.compact ? 44 * Math.min(4, r.sinks.length) + 6 * Math.min(4, r.sinks.length) + 8 : 0
        y: r.compact ? (parent.height - height) / 2 : parent.height - height
        width: parent.width - x; spacing: 10
        IconButton { cc: r.cc; size: 26; round: true; bg: "transparent"; icon: Audio.muted ? "volx" : "vol"; active: Audio.muted
            tip: Audio.muted ? r.cc.tr("Rétablir le son", "Unmute") : r.cc.tr("Couper le son", "Mute"); onClicked: Audio.toggleMute(); anchors.verticalCenter: parent.verticalCenter }
        Slider { cc: r.cc; width: parent.width - 36 - 52; value: Audio.volume * 100; anchors.verticalCenter: parent.verticalCenter
            onMoved: (v) => Audio.setVolume(v / 100) }
        Label { cc: r.cc; width: 42; horizontalAlignment: Text.AlignRight; bold: true; px: 12; anchors.verticalCenter: parent.verticalCenter; text: Math.round(Audio.volume * 100) + " %" }
    }
    ScrollHint { target: lv; color: r.cc.tileBg; accent: r.cc.t.acc; visible: lv.visible }
}
