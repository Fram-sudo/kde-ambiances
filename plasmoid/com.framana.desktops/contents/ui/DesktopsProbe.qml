// Bureaux virtuels de KWin (liste, bureau actif, changement). Isolé dans son fichier.
import QtQuick
import org.kde.taskmanager as TaskManager

Item {
    TaskManager.VirtualDesktopInfo { id: vd }
    readonly property var ids: vd.desktopIds
    readonly property var names: vd.desktopNames
    readonly property var current: vd.currentDesktop
    function activate(id) { vd.requestActivate(id) }
}
