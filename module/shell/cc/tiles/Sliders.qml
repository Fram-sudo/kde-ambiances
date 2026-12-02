// Volume (PipeWire) et luminosité (DDC/CI pour un écran externe, rétroéclairage pour un portable).
import QtQuick
import "../../components"
import "../.."
Column {
    id: r
    property var cc; property var tile
    property real bright: 70
    property bool ddc: !!r.cc.hw.ddc
    readonly property bool hasBright: true   // toujours affichée ; sans réponse de l'écran, un message explique quoi faire
    property bool ddcFailed: false
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined
    spacing: 12
    Component.onCompleted: if (!r.cc.hw.backlight) r.cc.helper("ddc-get", o => { if (o && o.brightness != null) { r.bright = o.brightness; r.ddc = true } else r.ddcFailed = true })
    property bool sending: false
    property bool again: false
    function pushBright() {
        if (r.sending) { r.again = true; return }
        r.sending = true
        r.cc.helper((r.ddc ? "ddc-set " : "backlight-set ") + Math.round(r.bright), () => { r.sending = false; if (r.again) { r.again = false; r.pushBright() } })
    }
    Timer { id: brightDebounce; interval: 15; onTriggered: r.pushBright() }
    Row {
        width: parent.width; spacing: 10
        Icon { name: Audio.muted ? "volx" : "vol"; size: 16; color: r.cc.t.tx; anchors.verticalCenter: parent.verticalCenter }
        Slider { cc: r.cc; width: parent.width - 26 - 52; value: Audio.volume * 100; anchors.verticalCenter: parent.verticalCenter
            onMoved: (v) => Audio.setVolume(v / 100) }
        Label { cc: r.cc; width: 42; horizontalAlignment: Text.AlignRight; bold: true; px: 12; anchors.verticalCenter: parent.verticalCenter
            text: Math.round(Audio.volume * 100) + " %" }
    }
    Row {
        visible: r.hasBright
        width: parent.width; spacing: 10
        Icon { name: "sun"; size: 16; color: r.cc.t.tx; anchors.verticalCenter: parent.verticalCenter }
        Slider { cc: r.cc; width: parent.width - 26 - 52; value: r.bright; anchors.verticalCenter: parent.verticalCenter
            onMoved: (v) => { r.bright = v; brightDebounce.restart() } }
        Label { cc: r.cc; width: 42; horizontalAlignment: Text.AlignRight; bold: true; px: 12; anchors.verticalCenter: parent.verticalCenter
            text: Math.round(r.bright) + " %" }
    }
    Label { visible: r.ddcFailed && !r.ddc; cc: r.cc; muted: true; px: 10; width: parent.width; wrapMode: Text.WordWrap
        text: r.cc.tr("L'écran ne répond pas : active DDC/CI dans son menu", "Screen not responding: enable DDC/CI in its menu")
    }
}
