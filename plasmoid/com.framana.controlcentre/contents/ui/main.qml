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
        saveConfig: function (key, value) {
            Plasmoid.configuration[key] = value
            if (key === "lang") backendObj.spawn('"$HOME/.local/bin/ambiance-helper" lang-set ' + value)
        }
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
                if (o.lang && o.lang !== Plasmoid.configuration.lang) Plasmoid.configuration.lang = o.lang
            } catch (e) {}
        })
    }
    readonly property var modeNames: miniCC.fr ? { game: "Jeu", video: "Vidéo", work: "Travail", jeu: "Jeu", travail: "Travail", custom: "Custom" }
                                               : { game: "Game", video: "Video", work: "Work", jeu: "Game", travail: "Work", custom: "Custom" }

    // une autre pastille (son, notifications...) a demandé une page précise
    onExpandedChanged: if (expanded) backendObj.run('cat "$HOME/.config/kde-ambiances/cc-page" 2>/dev/null && rm -f "$HOME/.config/kde-ambiances/cc-page"', out => {
        const p = String(out).trim()
        if (p) root.pageRequest = { page: p, n: root.pageRequest.n + 1 }
    })

    compactRepresentation: Item {
        // même hauteur que les deux autres pastilles (42 px), centrée dans le panneau
        Layout.minimumWidth: clockBtn.implicitWidth
        Layout.preferredWidth: clockBtn.implicitWidth
        Layout.maximumWidth: clockBtn.implicitWidth
        Layout.fillHeight: true
        ClockButton {
            id: clockBtn
            anchors.centerIn: parent
            height: Math.min(42, parent.height)
            cc: root.miniCC
            open: root.expanded
            modeLabel: root.mode !== "normal" ? (root.modeNames[root.mode] || root.mode) : ""
            onToggle: root.expanded = !root.expanded
        }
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
