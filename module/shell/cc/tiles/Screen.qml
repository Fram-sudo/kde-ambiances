// Écran : luminosité (Lum.qml), et pour un écran externe contraste et entrée vidéo en DDC/CI (ddcutil).
import QtQuick
import "../../components"
import "../.."
Item {
    id: r
    property var cc; property var tile
    // contraste et entrée : seulement pour un écran externe qui parle DDC/CI
    readonly property bool ddc: !!r.cc.hw.ddc && Lum.loaded && !Lum.internal
    property real c: 60
    readonly property bool want: r.cc.expanded && r.visible
    property bool counted: false
    function follow(on) { if (on !== counted) { counted = on; Lum.users += on ? 1 : -1 } }
    onWantChanged: follow(want)
    Component.onCompleted: follow(want)
    Component.onDestruction: follow(false)
    onDdcChanged: if (r.ddc) r.cc.helper("ddc-get", o => { if (o && o.contrast != null) r.c = o.contrast })
    Timer { id: deb; interval: 350; onTriggered: r.cc.helper("ddc-contrast " + Math.round(r.c), null) }
    Column {
        id: left
        anchors.verticalCenter: parent.verticalCenter; spacing: 6
        TileHead { cc: r.cc; icon: "monitor"; text: Lum.name || r.cc.tr("Écran", "Display") }
        Chip { visible: Lum.screens.length > 1; cc: r.cc; h: 24; icon: "swap"; text: r.cc.tr("Autre écran", "Other screen"); onClicked: Lum.next() }
        Chip { visible: r.ddc; cc: r.cc; h: 24; icon: "monitor"; text: r.cc.tr("Entrée", "Input")
            onClicked: r.cc.openMenu([{ sec: r.cc.tr("Entrée vidéo", "Video input") }, { label: "DisplayPort 1", action: () => r.cc.helper("ddc-input 0x0f", null) }, { label: "DisplayPort 2", action: () => r.cc.helper("ddc-input 0x10", null) }, { label: "HDMI 1", action: () => r.cc.helper("ddc-input 0x11", null) }, { label: "HDMI 2", action: () => r.cc.helper("ddc-input 0x12", null) }], this, 0, height) }
    }
    Column {
        anchors.left: left.right; anchors.leftMargin: 16; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
        spacing: 12
        Row { width: parent.width; spacing: 10
            Icon { name: "sun"; size: 15; color: r.cc.t.tx; anchors.verticalCenter: parent.verticalCenter }
            Slider { cc: r.cc; width: parent.width - 25; value: Lum.value; onMoved: (v) => Lum.set(v); anchors.verticalCenter: parent.verticalCenter } }
        Row { visible: r.ddc; width: parent.width; spacing: 10
            Icon { name: "circle"; size: 15; color: r.cc.t.tx; anchors.verticalCenter: parent.verticalCenter }
            Slider { cc: r.cc; width: parent.width - 25; value: r.c; onMoved: (v) => { r.c = v; deb.restart() }; anchors.verticalCenter: parent.verticalCenter } }
    }
}
