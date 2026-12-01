// Centre de notifications (historique de Plasma). En Ne pas déranger, tout arrive ici, sans pop-up.
import QtQuick
import org.kde.notificationmanager as NotificationManager
import "../components"
Item {
    id: r
    property var cc; property var tile
    property bool dnd: false
    Timer { interval: 5000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.cc.helper("dnd", o => { if (o) r.dnd = o.on }) }
    NotificationManager.Notifications {
        id: nm
        showExpired: true
        showDismissed: true
        showJobs: false
        groupMode: NotificationManager.Notifications.GroupDisabled
        sortMode: NotificationManager.Notifications.SortByDate
        limit: 30
    }
    Item {
        id: head; width: parent.width; height: 30
        TileHead { cc: r.cc; icon: "bell"; text: r.cc.tr("Notifications", "Notifications"); anchors.verticalCenter: parent.verticalCenter }
        IconButton { cc: r.cc; size: 30; round: true; icon: "trash"; tip: r.cc.tr("Tout effacer", "Clear all"); anchors.right: parent.right
            onClicked: nm.clear(NotificationManager.Notifications.ClearExpired) }
    }
    Rectangle {
        id: banner
        visible: r.dnd
        y: head.height + 6; width: parent.width; height: visible ? 32 : 0; radius: r.cc.t.radiusTile * 0.7; color: r.cc.t.acc
        Row { x: 10; anchors.verticalCenter: parent.verticalCenter; spacing: 8
            Icon { name: "belloff"; size: 14; color: r.cc.t.af; anchors.verticalCenter: parent.verticalCenter }
            Label { cc: r.cc; px: 11; bold: true; color: r.cc.t.af; width: banner.width - 40; text: r.cc.tr("Ne pas déranger : tout arrive ici, sans pop-up", "Do not disturb: everything lands here, no pop-ups"); anchors.verticalCenter: parent.verticalCenter } }
    }
    ListView {
        id: list
        y: head.height + (banner.visible ? 44 : 6)
        width: parent.width; height: parent.height - y
        clip: true; spacing: 6
        boundsBehavior: Flickable.StopAtBounds
        model: nm
        delegate: Rectangle {
            required property var model
            width: list.width; height: Math.max(54, col.height + 18); radius: r.cc.t.radiusTile * 0.8; color: r.cc.t.surf
            Rectangle { x: 10; y: 10; width: 30; height: 30; radius: 15; color: r.cc.t.tl
                Icon { anchors.centerIn: parent; name: "bell"; size: 15; color: r.cc.t.acc } }
            Column {
                id: col
                x: 50; y: 9; width: parent.width - 60; spacing: 1
                Item { width: parent.width; height: 16
                    Label { cc: r.cc; bold: true; px: 12; text: model.applicationName || ""; width: parent.width - 70 }
                    Label { cc: r.cc; muted: true; px: 11; anchors.right: parent.right; text: model.created ? Qt.formatTime(model.created, "HH:mm") : "" } }
                Label { cc: r.cc; bold: true; px: 12; text: model.summary || ""; width: parent.width }
                Label { cc: r.cc; px: 12; muted: true; text: String(model.body || "").replace(/<[^>]*>/g, ""); width: parent.width; maximumLineCount: 2; wrapMode: Text.WordWrap }
            }
        }
        Label { visible: list.count === 0; anchors.centerIn: parent; cc: r.cc; muted: true; px: 13; text: r.cc.tr("Tout est lu", "All caught up") }
    }
}
