import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    property var u: null
    Timer { interval: 1800000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.cc.helper("updates", o => { if (o) r.u = o }) }
    readonly property int total: r.u ? Math.max(0, r.u.repo) + r.u.aur : 0
    BigRow { cc: r.cc; anchors.fill: parent; icon: "download"; title: !r.u ? r.cc.tr("Mises à jour", "Updates") : r.u.repo < 0 && !r.u.aur ? r.cc.tr("Mises à jour", "Updates") : r.total === 0 ? r.cc.tr("Système à jour", "Up to date") : r.total + (r.total > 1 ? r.cc.tr(" mises à jour", " updates") : r.cc.tr(" mise à jour", " update"))
        sub: !r.u ? r.cc.tr("Vérification...", "Checking...") : r.u.repo < 0 && !r.u.aur ? r.cc.tr("Vérification impossible (réseau ?)", "Couldn't check (network?)") : r.total === 0 ? r.cc.tr("Rien à installer", "Nothing to install") : Math.max(0, r.u.repo) + r.cc.tr(" paquets", " packages") + (r.u.aur ? ", " + r.u.aur + " AUR" : "")
        Chip { visible: r.total > 0; cc: r.cc; h: 36; active: true; text: r.cc.tr("Installer", "Install"); onClicked: { r.cc.requestClose(); r.cc.helper("upgrade", null) } } }
}
