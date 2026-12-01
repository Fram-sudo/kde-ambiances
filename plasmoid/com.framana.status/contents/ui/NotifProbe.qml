// Nombre de notifications non lues, pour la pastille de la cloche. Isolé : si le module manque, 0.
import QtQuick
import org.kde.notificationmanager as NotificationManager

Item {
    NotificationManager.Notifications {
        id: nm
        showExpired: true
        showDismissed: false
        showJobs: false
        groupMode: NotificationManager.Notifications.GroupDisabled
    }
    readonly property int unread: nm.unreadNotificationsCount !== undefined ? nm.unreadNotificationsCount : nm.count
}
