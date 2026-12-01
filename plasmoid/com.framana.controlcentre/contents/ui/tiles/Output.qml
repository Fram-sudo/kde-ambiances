// Sortie audio : tes appareils (casque, enceintes, écran...), le volume. Clic droit = menu.
import QtQuick
import "../components"
Item {
    id: r
    property var cc; property var tile
    property var sinks: []
    property real vol: 50
    readonly property bool compact: tile.rs === 1
    Timer { interval: 3000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: { r.cc.helper("pa sinks", o => { if (o) r.sinks = o }); r.cc.helper("volume", o => { if (o && o.sink.vol != null) r.vol = o.sink.vol }) } }
    function icon(s) { const t = (s.form + " " + s.icon + " " + s.desc).toLowerCase(); return /head|casque|usb/.test(t) ? "headphones" : /hdmi|displayport|monitor|écran/.test(t) ? "monitor" : "vol" }
    function short(s) { return s.desc.replace(/(Analog|Digital) (Stereo|Surround).*$/i, "").replace(/\s+Output$/i, "").trim() || s.desc }
    function setDefault(s) { r.cc.sh("pactl set-default-sink " + r.cc.q(s.name)); s.default = true; r.sinks = r.sinks.map(x => Object.assign({}, x, { default: x.name === s.name })) }
    function menu() { return [{ sec: r.cc.tr("Sortie", "Output") }].concat(r.sinks.map(s => ({ label: r.short(s), icon: r.icon(s), checked: s.default, action: () => r.setDefault(s) }))).concat([{ sep: true }, { label: r.cc.tr("Configurer le son…", "Configure audio…"), icon: "gear", action: () => r.cc.sh("systemsettings kcm_pulseaudio") }]) }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.RightButton; onClicked: (m) => r.cc.openMenu(r.menu(), r, m.x, m.y) }
    Item { id: head; visible: !r.compact; width: parent.width; height: visible ? 18 : 0
        TileHead { cc: r.cc; icon: "headphones"; text: r.cc.tr("Sortie", "Output") }
        Label { anchors.right: parent.right; cc: r.cc; muted: true; px: 11; bold: true; text: { const d = r.sinks.find(s => s.default); return d ? r.short(d) : "" } } }
    Row {
        id: devs
        y: r.compact ? (parent.height - height) / 2 : head.height + 8
        width: r.compact ? Math.min(parent.width * 0.45, r.sinks.length * 52) : parent.width
        height: r.compact ? 40 : Math.min(48, parent.height - head.height - 46)
        spacing: 6
        Repeater {
            model: r.sinks.slice(0, 4)
            delegate: Rectangle {
                required property var modelData
                width: (devs.width - (Math.min(4, r.sinks.length) - 1) * 6) / Math.min(4, r.sinks.length); height: devs.height
                radius: r.cc.t.radiusTile * 0.7; color: modelData.default ? r.cc.t.acc : r.cc.t.surf
                Row { anchors.centerIn: parent; spacing: 7
                    Icon { name: r.icon(modelData); size: 16; color: modelData.default ? r.cc.t.af : r.cc.t.tx; anchors.verticalCenter: parent.verticalCenter }
                    Label { visible: !r.compact && r.tile.cs >= 3; cc: r.cc; bold: true; px: 11; color: modelData.default ? r.cc.t.af : r.cc.t.tx; text: r.short(modelData); width: Math.min(implicitWidth, devs.width / Math.min(4, r.sinks.length) - 40); anchors.verticalCenter: parent.verticalCenter } }
                MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: r.setDefault(modelData)
                    onEntered: r.cc.showTip(parent, modelData.desc); onExited: r.cc.hideTip(parent) }
            }
        }
    }
    Row {
        x: r.compact ? devs.width + 14 : 0
        y: r.compact ? (parent.height - height) / 2 : parent.height - height
        width: parent.width - x; spacing: 10
        Icon { name: "vol"; size: 15; color: r.cc.t.tx; anchors.verticalCenter: parent.verticalCenter }
        Slider { cc: r.cc; width: parent.width - 25; value: r.vol; anchors.verticalCenter: parent.verticalCenter
            onMoved: (v) => { r.vol = v; r.cc.sh("wpctl set-volume @DEFAULT_AUDIO_SINK@ " + Math.round(v) + "%") } }
    }
}
