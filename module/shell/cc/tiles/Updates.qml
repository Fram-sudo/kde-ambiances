import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    property var u: null
    Timer { interval: 1800000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.cc.helper("updates", o => { if (o) r.u = o }) }
    readonly property int total: r.u ? Math.max(0, r.u.repo) + r.u.aur : 0
    // même présentation que les autres tuiles : titre en haut, état dessous
    TileHead { id: head; cc: r.cc; icon: "download"; text: r.cc.tr("Mises à jour", "Updates") }
    Label { y: head.height + 6; width: parent.width - 48; cc: r.cc; muted: true; px: 12
        text: !r.u ? r.cc.tr("Vérification…", "Checking…") : r.u.repo < 0 && !r.u.aur ? r.cc.tr("Vérification impossible (réseau ?)", "Couldn't check (network?)") : r.total === 0 ? r.cc.tr("Système à jour", "System up to date")
            : Math.max(0, r.u.repo) + r.cc.tr(" paquets", " packages") + (r.u.aur ? " · " + r.u.aur + " AUR" : "") }
    IconButton { visible: r.total > 0; cc: r.cc; size: 36; active: true; icon: "download"; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
        tip: r.cc.tr("Installer les mises à jour", "Install updates"); onClicked: { r.cc.requestClose(); r.cc.helper("upgrade", null) } }
}
