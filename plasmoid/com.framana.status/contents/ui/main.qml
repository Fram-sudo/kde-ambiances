// Pastille de droite de la barre : musique, Wi-Fi, son, langue, recherche, notifications.
// Le Wi-Fi, le son et la cloche ouvrent le centre de contrôle sur la bonne page.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import "Ambiances.js" as Amb

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    toolTipMainText: ""
    toolTipSubText: ""
    AmbianceWatch { id: watch }
    readonly property bool fr: (watch.lang || Plasmoid.configuration.lang || Qt.locale().name).indexOf("fr") === 0
    readonly property var cc: ({ t: Amb.byId(watch.ambianceId || Amb.defaultId), fr: root.fr })
    fullRepresentation: StatusPill {
        cc: root.cc
        onRun: (cmd) => watch.spawn(cmd)
        onOpenPage: (p) => watch.spawn('"$HOME/.local/bin/ambiance-helper" cc-open ' + p)
        // la langue est partagée avec le centre de contrôle : on la change des deux côtés
        onFlipLang: {
            const l = root.fr ? "en" : "fr"
            Plasmoid.configuration.lang = l
            watch.spawn('"$HOME/.local/bin/ambiance-helper" lang-set ' + l)
        }
        Layout.minimumWidth: implicitWidth
        Layout.preferredWidth: implicitWidth
        Layout.maximumWidth: implicitWidth
        Layout.fillHeight: true
    }
}
