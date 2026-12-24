// Discord (ou Vesktop) : notifications de l'appli, micro système.
import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    readonly property string app: ((r.cc.hw.apps || {}).discordCmd) || "discord"
    property bool notif: true
    property bool micMuted: false
    Timer { interval: 4000; repeat: true; running: r.cc.expanded; triggeredOnStart: true
        onTriggered: { r.cc.helper("app-notif-get " + r.app, o => { if (o) r.notif = !!o.on }); r.cc.helper("volume", o => { if (o) r.micMuted = !!o.source.muted }) } }
    BigRow { cc: r.cc; anchors.fill: parent; app: r.app; title: r.app === "vesktop" ? "Vesktop" : "Discord"; sub: r.width > 250 ? (r.notif ? r.cc.tr("Notifications activées", "Notifications on") : r.cc.tr("Notifications coupées", "Notifications off")) : ""
        IconButton { cc: r.cc; size: 36; icon: "window"; tip: r.cc.tr("Ouvrir ", "Open ") + r.app; onClicked: r.cc.openApp(r.app, r.app) }
        IconButton { cc: r.cc; size: 36; icon: r.notif ? "bell" : "belloff"; active: r.notif; tip: r.cc.tr("Notifications Discord", "Discord notifications")
            onClicked: { r.notif = !r.notif; r.cc.helper("app-notif " + r.app + (r.notif ? " on" : " off"), null) } }
        IconButton { cc: r.cc; size: 36; icon: "mic"; active: r.micMuted; tip: (r.micMuted ? r.cc.tr("Réactiver le micro", "Unmute mic") : r.cc.tr("Couper le micro", "Mute mic"))
            onClicked: { r.micMuted = !r.micMuted; r.cc.sh("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle") } } }
}
