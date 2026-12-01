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
    toolTipMainText: ""
    toolTipSubText: ""
    hideOnWindowDeactivate: true

    // ambiance courante, partagée par l'horloge (le centre de contrôle a la sienne, plus complète)
    property string ambianceId: Amb.defaultId
    readonly property var miniCC: ({ t: Amb.byId(ambianceId), fr: ((Plasmoid.configuration.lang || Qt.locale().name).indexOf("fr") === 0), h12: Plasmoid.configuration.use12h })

    Backend {
        id: backendObj
        config: Plasmoid.configuration
        saveConfig: function (key, value) { Plasmoid.configuration[key] = value }
    }
    property string mode: "normal"
    property var pageRequest: ({ page: "home", n: 0 })
    Timer {
        interval: 4000; repeat: true; running: true; triggeredOnStart: true
        onTriggered: backendObj.run('"$HOME/.local/bin/ambiance-helper" state', out => {
            try {
                const o = JSON.parse(out)
                if (o.ambiance) root.ambianceId = o.ambiance
                root.mode = o.mode || "normal"
            } catch (e) {}
        })
    }
    readonly property var modeNames: miniCC.fr ? { game: "Jeu", video: "Vidéo", work: "Travail", jeu: "Jeu", travail: "Travail", custom: "Custom" }
                                               : { game: "Game", video: "Video", work: "Work", jeu: "Game", travail: "Work", custom: "Custom" }

    compactRepresentation: TopBar {
        cc: root.miniCC
        open: root.expanded
        mode: root.mode
        modeLabel: root.modeNames[root.mode] || root.mode
        onToggle: root.expanded = !root.expanded
        onOpenPage: (p) => { root.pageRequest = { page: p, n: root.pageRequest.n + 1 }; root.expanded = true }
        onRun: (cmd) => backendObj.spawn(cmd)
        onFlipLang: Plasmoid.configuration.lang = miniCC.fr ? "en" : "fr"
        Layout.fillWidth: true
        Layout.minimumWidth: 600
        Layout.fillHeight: true
    }

    fullRepresentation: ControlCentre {
        backend: backendObj
        expanded: root.expanded
        ambianceId: root.ambianceId
        pageRequest: root.pageRequest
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
