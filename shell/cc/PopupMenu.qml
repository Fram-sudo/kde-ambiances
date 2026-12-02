// Menu contextuel aux couleurs de l'ambiance. Entrées : { sec }, { sep }, { label, icon, right, checked, danger, action }.
import QtQuick
import "../components"

Item {
    id: pm
    property var cc
    property var items: []
    visible: false
    z: 90
    function open(px, py) {
        visible = true
        box.x = Math.max(6, Math.min(width - box.width - 6, px))
        box.y = Math.max(6, Math.min(height - box.height - 6, py))
        box.opacity = 0; box.scale = 0.96; showAnim.restart()
    }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onPressed: pm.visible = false }
    ParallelAnimation { id: showAnim
        NumberAnimation { target: box; property: "opacity"; to: 1; duration: 130 }
        NumberAnimation { target: box; property: "scale"; to: 1; duration: 130 } }
    Rectangle {
        id: box
        width: 250
        height: col.height + 12
        radius: 14
        transformOrigin: Item.TopLeft
        color: Qt.tint(pm.cc.t.bg, Qt.rgba(Qt.color(pm.cc.t.surf).r, Qt.color(pm.cc.t.surf).g, Qt.color(pm.cc.t.surf).b, 0.7))
        border.width: 1; border.color: Qt.rgba(pm.cc.t.acc.r, pm.cc.t.acc.g, pm.cc.t.acc.b, 0.3)
        Column {
            id: col
            x: 6; y: 6
            width: parent.width - 12
            Repeater {
                model: pm.items
                delegate: Loader {
                    required property var modelData
                    width: col.width
                    sourceComponent: modelData.sep ? sepC : modelData.sec !== undefined ? secC : itemC
                    property var entry: modelData
                }
            }
        }
    }
    Component { id: sepC; Item { height: 9; Rectangle { anchors.centerIn: parent; width: parent.width - 16; height: 1; color: pm.cc.t.bd } } }
    Component { id: secC; Item { height: 26; Label { cc: pm.cc; x: 10; y: 8; text: String(parent.parent.entry.sec).toUpperCase(); px: 10; bold: true; muted: true; font.letterSpacing: 1.2; width: parent.width - 20 } } }
    Component {
        id: itemC
        Rectangle {
            id: it
            readonly property var e: parent ? parent.entry : ({})
            height: 32; radius: 9
            color: ma.containsMouse ? (e.danger ? "#ef4444" : pm.cc.t.acc) : "transparent"
            readonly property color fg: ma.containsMouse ? (e.danger ? "white" : pm.cc.t.af) : (e.danger ? "#ef4444" : pm.cc.t.tx)
            Row {
                x: 10; anchors.verticalCenter: parent.verticalCenter
                spacing: 10
                Item { width: 16; height: 16; Icon { anchors.centerIn: parent; visible: !!it.e.icon; name: it.e.icon || "circle"; size: 15; color: ma.containsMouse ? it.fg : (it.e.danger ? "#ef4444" : pm.cc.t.acc) } }
                Label { cc: pm.cc; text: it.e.label || ""; px: 12; bold: true; color: it.fg; width: it.width - 56 - rl.width }
                Label { id: rl; cc: pm.cc; text: it.e.right || ""; px: 11; color: it.fg; opacity: 0.7 }
            }
            Icon { visible: !!it.e.checked; name: "check"; size: 15; color: it.fg; anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter }
            MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onClicked: { pm.visible = false; if (it.e.action) it.e.action() } }
        }
    }
}
