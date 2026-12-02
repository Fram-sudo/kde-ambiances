import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    property var u: null
    Timer { interval: 1800000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.cc.helper("updates", o => { if (o) r.u = o }) }
    readonly property int total: r.u ? Math.max(0, r.u.repo) + r.u.aur : 0
    Row { anchors.verticalCenter: parent.verticalCenter; spacing: 12
        Icon { name: "download"; size: 24; stroke: 1.7; color: r.cc.t.acc; anchors.verticalCenter: parent.verticalCenter }
        Column { anchors.verticalCenter: parent.verticalCenter
            Label { cc: r.cc; bold: true; px: 13; text: r.cc.tr("Mises à jour", "Updates") }
            Label { cc: r.cc; muted: true; px: 12; text: !r.u ? r.cc.tr("Vérification…", "Checking…") : r.total === 0 ? r.cc.tr("Système à jour", "System up to date")
                : Math.max(0, r.u.repo) + r.cc.tr(" paquets", " packages") + (r.u.aur ? " · " + r.u.aur + " AUR" : "") } } }
    IconButton { visible: r.total > 0; cc: r.cc; size: 36; active: true; icon: "download"; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
        tip: r.cc.tr("Installer les mises à jour", "Install updates"); onClicked: { r.cc.requestClose(); r.cc.helper("upgrade", null) } }
}
