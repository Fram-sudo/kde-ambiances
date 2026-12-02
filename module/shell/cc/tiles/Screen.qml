// Écran : luminosité et contraste en DDC/CI (ddcutil), entrée vidéo. Sur un portable : rétroéclairage.
import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    readonly property bool ddc: !!r.cc.hw.ddc
    property real b: 70
    property real c: 60
    Component.onCompleted: if (r.ddc) r.cc.helper("ddc-get", o => { if (o) { if (o.brightness != null) r.b = o.brightness; if (o.contrast != null) r.c = o.contrast } })
    Timer { id: deb; interval: 350; onTriggered: r.cc.helper(r.ddc ? ("ddc-set " + Math.round(r.b) + " " + Math.round(r.c)) : ("backlight-set " + Math.round(r.b)), null) }
    Column {
        id: left
        anchors.verticalCenter: parent.verticalCenter; spacing: 6
        TileHead { cc: r.cc; icon: "monitor"; text: r.ddc ? "DDC/CI" : r.cc.tr("Rétroéclairage", "Backlight") }
        Chip { visible: r.ddc; cc: r.cc; h: 24; icon: "monitor"; text: r.cc.tr("Entrée", "Input")
            onClicked: r.cc.openMenu([{ sec: r.cc.tr("Entrée vidéo", "Video input") }, { label: "DisplayPort 1", action: () => r.cc.helper("ddc-input 0x0f", null) }, { label: "DisplayPort 2", action: () => r.cc.helper("ddc-input 0x10", null) }, { label: "HDMI 1", action: () => r.cc.helper("ddc-input 0x11", null) }, { label: "HDMI 2", action: () => r.cc.helper("ddc-input 0x12", null) }], this, 0, height) }
    }
    Column {
        anchors.left: left.right; anchors.leftMargin: 16; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
        spacing: 12
        Row { width: parent.width; spacing: 10
            Icon { name: "sun"; size: 15; color: r.cc.t.tx; anchors.verticalCenter: parent.verticalCenter }
            Slider { cc: r.cc; width: parent.width - 25; value: r.b; onMoved: (v) => { r.b = v; deb.restart() }; anchors.verticalCenter: parent.verticalCenter } }
        Row { visible: r.ddc; width: parent.width; spacing: 10
            Icon { name: "circle"; size: 15; color: r.cc.t.tx; anchors.verticalCenter: parent.verticalCenter }
            Slider { cc: r.cc; width: parent.width - 25; value: r.c; onMoved: (v) => { r.c = v; deb.restart() }; anchors.verticalCenter: parent.verticalCenter } }
    }
}
