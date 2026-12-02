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
        onTriggered: { r.cc.helper("app-notif-get " + r.app, o => { if (o) r.notif = o.on }); r.cc.helper("volume", o => { if (o) r.micMuted = o.source.muted }) } }
    Row { anchors.verticalCenter: parent.verticalCenter; spacing: 10
        Icon { name: "headset"; size: 19; color: r.cc.t.acc; anchors.verticalCenter: parent.verticalCenter }
        Label { visible: r.tile.cs >= 3 || r.width > 230; cc: r.cc; bold: true; px: 14; text: r.app === "vesktop" ? "Vesktop" : "Discord"; anchors.verticalCenter: parent.verticalCenter } }
    Row { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; spacing: 6
        IconButton { cc: r.cc; size: 36; icon: "window"; tip: r.cc.tr("Ouvrir ", "Open ") + r.app; onClicked: { r.cc.requestClose(); r.cc.sh(r.app) } }
        IconButton { cc: r.cc; size: 36; icon: r.notif ? "bell" : "belloff"; active: r.notif; tip: r.cc.tr("Notifications Discord", "Discord notifications")
            onClicked: { r.notif = !r.notif; r.cc.helper("app-notif " + r.app + (r.notif ? " on" : " off"), null) } }
        IconButton { cc: r.cc; size: 36; icon: "mic"; active: r.micMuted; tip: (r.micMuted ? r.cc.tr("Réactiver le micro", "Unmute mic") : r.cc.tr("Couper le micro", "Mute mic"))
            onClicked: { r.micMuted = !r.micMuted; r.cc.sh("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle") } } }
}
