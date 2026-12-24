// Veille, changer d'utilisateur, redémarrer, éteindre : demandés à KDE.
import QtQuick
import org.kde.plasma.private.sessions
Item {
    SessionManagement { id: s }
    function can(a) { return a === "sleep" ? s.canSuspend : a === "user" ? s.canSwitchUser : a === "restart" ? s.canReboot : s.canShutdown }
    function act(a) { if (a === "sleep") s.suspend(); else if (a === "user") s.switchUser(); else if (a === "restart") s.requestReboot(SessionManagement.Skip); else s.requestShutdown(SessionManagement.Skip) }
}
