// Pastille de gauche de la barre : vue d'ensemble et bureaux virtuels.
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
    readonly property var cc: ({ t: Amb.byId(watch.ambianceId || Amb.defaultId), fr: (watch.lang || Qt.locale().name).indexOf("fr") === 0 })
    fullRepresentation: DesktopsPill {
        cc: root.cc
        onRun: (cmd) => watch.spawn(cmd)
        Layout.minimumWidth: implicitWidth
        Layout.preferredWidth: implicitWidth
        Layout.maximumWidth: implicitWidth
        Layout.fillHeight: true
    }
}
