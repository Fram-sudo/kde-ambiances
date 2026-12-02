// Volume (PipeWire) et luminosité (DDC/CI pour un écran externe, rétroéclairage pour un portable).
import QtQuick
import "../../components"
import "../.."
Column {
    id: r
    property var cc; property var tile
    property real bright: 70
    readonly property bool ddc: !!r.cc.hw.ddc
    readonly property bool hasBright: !!(r.cc.hw.ddc || r.cc.hw.backlight)
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined
    spacing: 12
    Component.onCompleted: if (r.ddc) r.cc.helper("ddc-get", o => { if (o && o.brightness != null) r.bright = o.brightness })
    Timer { id: brightDebounce; interval: 350; onTriggered: r.cc.helper((r.ddc ? "ddc-set " : "backlight-set ") + Math.round(r.bright), null) }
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
}
