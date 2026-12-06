// Centre de notifications : l'historique de la coque. En « Ne pas déranger », tout arrive ici,
// sans bulle. Clic sur une notification = son action principale ; croix = l'effacer.
import QtQuick
import Quickshell
import Quickshell.Widgets
import "../../components"
import "../.."
Item {
    id: r
    property var cc; property var tile
    Item {
        id: head; width: parent.width; height: 30
        TileHead { cc: r.cc; icon: "bell"; text: r.cc.tr("Notifications", "Notifications"); anchors.verticalCenter: parent.verticalCenter }
        IconButton { cc: r.cc; size: 30; round: true; icon: "trash"; tip: r.cc.tr("Tout effacer", "Clear all"); anchors.right: parent.right
            visible: Notifs.history.length > 0
            onClicked: Notifs.clear() }
    }
    Rectangle {
        id: banner
        visible: Notifs.dnd
        y: head.height + 6; width: parent.width; height: visible ? 32 : 0; radius: r.cc.t.radiusTile * 0.7; color: r.cc.t.acc
        Row { x: 10; anchors.verticalCenter: parent.verticalCenter; spacing: 8
            Icon { name: "belloff"; size: 14; color: r.cc.t.af; anchors.verticalCenter: parent.verticalCenter }
            Label { cc: r.cc; px: 11; bold: true; color: r.cc.t.af; width: banner.width - 40; text: r.cc.tr("Ne pas déranger : tout arrive ici, sans bulle", "Do not disturb: everything lands here, no pop-ups"); anchors.verticalCenter: parent.verticalCenter } }
    }
    ListView {
        id: list
        y: head.height + (banner.visible ? 44 : 6)
        width: parent.width; height: parent.height - y
        clip: true; spacing: 6
        boundsBehavior: Flickable.StopAtBounds
        model: Notifs.history
        add: Transition { NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Motion.normal } }
        delegate: Rectangle {
            id: row
            required property var modelData
            width: list.width; height: Math.max(54, col.height + 18); radius: r.cc.t.radiusTile * 0.8
            color: hov.containsMouse ? r.cc.t.track : r.cc.t.surf
            Behavior on color { ColorAnimation { duration: Motion.fast } }
            MouseArea {
                id: hov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onClicked: {
                    const n = row.modelData.n
                    const d = n ? (n.actions || []).find(a => a.identifier === "default") : null
                    if (d) { d.invoke(); r.cc.requestClose() }
                }
            }
            Rectangle { x: 10; y: 10; width: 30; height: 30; radius: 15; color: r.cc.t.tl
                IconImage { anchors.centerIn: parent; implicitSize: 18; visible: source !== ""
                    source: row.modelData.image || (row.modelData.icon ? Quickshell.iconPath(row.modelData.icon, true) : "") }
                Icon { anchors.centerIn: parent; visible: !row.modelData.image && !row.modelData.icon; name: "bell"; size: 15; color: r.cc.t.acc } }
            Column {
                id: col
                x: 50; y: 9; width: parent.width - 84; spacing: 1
                Item { width: parent.width; height: 16
                    Label { cc: r.cc; bold: true; px: 12; text: row.modelData.app; width: parent.width - 50 }
                    Label { cc: r.cc; muted: true; px: 11; anchors.right: parent.right; text: Qt.formatTime(new Date(row.modelData.time), r.cc.h12 ? "h:mm AP" : "HH:mm") } }
                Label { cc: r.cc; bold: true; px: 12; text: row.modelData.summary; width: parent.width }
                Label { cc: r.cc; px: 12; muted: true; text: String(row.modelData.body || "").replace(/<[^>]*>/g, ""); width: parent.width; maximumLineCount: 2; wrapMode: Text.WordWrap }
            }
            IconButton { cc: r.cc; size: 24; round: true; icon: "x"; bg: "transparent"; tip: r.cc.tr("Effacer", "Dismiss")
                anchors.right: parent.right; anchors.rightMargin: 8; y: 10
                opacity: 0.75
                onClicked: Notifs.remove(row.modelData.id) }
        }
        Label { visible: list.count === 0; anchors.centerIn: parent; cc: r.cc; muted: true; px: 13; text: r.cc.tr("Tout est lu", "All caught up") }
    }
    ScrollHint { target: list; color: r.cc.tileBg; accent: r.cc.t.acc }
}
