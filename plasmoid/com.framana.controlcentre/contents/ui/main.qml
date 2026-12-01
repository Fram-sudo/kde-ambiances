// Widget Plasma : l'heure dans la barre, le centre de contrôle en popup.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import "Ambiances.js" as Amb

PlasmoidItem {
    id: root

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: compactRepresentation
    toolTipMainText: Qt.formatTime(new Date(), Plasmoid.configuration.use12h ? "h:mm AP" : "HH:mm")
    toolTipSubText: Qt.locale().toString(new Date(), "dddd d MMMM yyyy")
    hideOnWindowDeactivate: true

    // ambiance courante, partagée par l'horloge (le centre de contrôle a la sienne, plus complète)
    property string ambianceId: Amb.defaultId
    readonly property var miniCC: ({ t: Amb.byId(ambianceId), fr: ((Plasmoid.configuration.lang || Qt.locale().name).indexOf("fr") === 0), h12: Plasmoid.configuration.use12h })

    Backend {
        id: backend
        config: Plasmoid.configuration
        saveConfig: function (key, value) { Plasmoid.configuration[key] = value }
    }
    Timer {
        interval: 5000; repeat: true; running: true; triggeredOnStart: true
        onTriggered: backend.run('cat "$HOME/.config/kde-ambiances/current" 2>/dev/null', out => { const id = String(out).trim(); if (id) root.ambianceId = id })
    }

    compactRepresentation: ClockButton {
        cc: root.miniCC
        open: root.expanded
        onToggle: root.expanded = !root.expanded
        onMenuRequested: root.expanded = true
        Layout.minimumWidth: implicitWidth
        Layout.preferredWidth: implicitWidth
    }

    fullRepresentation: ControlCentre {
        backend: backend
        expanded: root.expanded
        ambianceId: root.ambianceId
        onAmbianceIdChanged: root.ambianceId = ambianceId
        onRequestClose: root.expanded = false
        Layout.preferredWidth: implicitWidth
        Layout.preferredHeight: implicitHeight
        Layout.minimumWidth: implicitWidth
        Layout.minimumHeight: implicitHeight
        Layout.maximumWidth: implicitWidth
        Layout.maximumHeight: implicitHeight
    }
}
