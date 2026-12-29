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
                Relief { cc: r.cc; tone: parent.on ? "accent" : "face"; pressed: oma.pressed }
                Icon { anchors.centerIn: parent; name: Audio.deviceIcon(modelData); size: 16; color: parent.on ? r.cc.t.af : r.cc.t.tx }
                MouseArea { id: oma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Audio.setDefaultSink(modelData)
                }
                Hint { text: Audio.prettyName(modelData); sub: parent.on ? r.cc.tr("Utilisée en ce moment", "In use") : r.cc.tr("Clique pour l'utiliser", "Click to use it") }
            }
        }
    }

    // ---- grande tuile : la liste
    TileHead { id: head; visible: !r.compact; cc: r.cc; icon: "headphones"; text: r.cc.tr("Sortie audio", "Audio output") }
    ListView {
        id: lv
        visible: !r.compact
        y: head.height + 8; width: parent.width; height: parent.height - y - vol.height - 10
        clip: true; spacing: 6; boundsBehavior: Flickable.StopAtBounds
        model: r.compact ? [] : r.sinks
        delegate: Rectangle {
            required property var modelData
            readonly property bool on: modelData === Audio.sink
            width: lv.width; height: 48; radius: r.cc.t.radiusTile * 0.7
            color: on ? r.cc.t.acc : (dma.containsMouse ? r.cc.t.track : r.cc.t.surf)
            Behavior on color { ColorAnimation { duration: Motion.fast } }
            Relief { cc: r.cc; tone: parent.on ? "accent" : "face"; pressed: dma.pressed }
            Icon { x: 12; anchors.verticalCenter: parent.verticalCenter; name: Audio.deviceIcon(modelData); size: 17; color: parent.on ? r.cc.t.af : r.cc.t.acc }
            Column {
                x: 40; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 80
                Label { cc: r.cc; bold: true; px: 13.5; width: parent.width; color: on ? r.cc.t.af : r.cc.t.tx; text: Audio.prettyName(modelData) }
                Label { cc: r.cc; px: 11.5; width: parent.width; color: on ? r.cc.t.af : r.cc.t.mu; opacity: 0.85; text: Audio.kindText(modelData) + (on ? r.cc.tr(" · en cours", " · active") : "") }
            }
            Hint { text: Audio.prettyName(modelData); sub: parent.on ? r.cc.tr("Utilisée en ce moment", "In use") : r.cc.tr("Clique pour l'utiliser", "Click to use it") }
            Icon { visible: parent.on; anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter; name: "check"; size: 16; color: r.cc.t.af }
            MouseArea { id: dma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Audio.setDefaultSink(modelData) }
        }
    }

    FatSlider {
        id: vol
        cc: r.cc; height: r.compact ? 44 : 42; icon: Audio.muted ? "volx" : "vol"
        x: r.compact ? 50 * Math.min(4, r.sinks.length) + 4 : 0; y: r.compact ? (parent.height - height) / 2 : parent.height - height; width: parent.width - x
        value: Audio.volume * 100; onMoved: (v) => Audio.setVolume(v / 100); onIconClicked: Audio.toggleMute()
    }
    ScrollHint { target: lv; color: r.cc.tileBg; accent: r.cc.t.acc; visible: lv.visible }
}
