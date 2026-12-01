// Dock des Ambiances : les applis épinglées et ouvertes, en vraies icônes posées dans des carrés,
// avec le grossissement au survol de la maquette. Couleurs : celles de l'ambiance active.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.taskmanager as TaskManager
import "Ambiances.js" as Amb

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    toolTipMainText: ""
    toolTipSubText: ""
    preferredRepresentation: fullRepresentation
    property string ambianceId: Amb.defaultId
    readonly property var t: Amb.byId(ambianceId)
    readonly property bool fr: ((Plasmoid.configuration.lang || Qt.locale().name).indexOf("fr") === 0)

    // ambiance courante : on relit le fichier d'état toutes les 3 s
    P5Support.DataSource {
        id: exec
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            disconnectSource(source)
            const id = String(data["stdout"] || "").trim()
            if (id && id !== root.ambianceId) root.ambianceId = id
        }
    }
    property int seq: 0
    Timer { interval: 1500; repeat: true; running: true; triggeredOnStart: true
        onTriggered: { root.seq++; exec.connectSource('cat "$HOME/.config/kde-ambiances/current" 2>/dev/null #' + root.seq) } }

    TaskManager.VirtualDesktopInfo { id: vdInfo }
    TaskManager.ActivityInfo { id: actInfo }
    TaskManager.TasksModel {
        id: tasksModel
        virtualDesktop: vdInfo.currentDesktop
        activity: actInfo.currentActivity
        filterByVirtualDesktop: false
        filterByScreen: false
        filterByActivity: true
        filterNotMinimized: false
        separateLaunchers: false
        launchInPlace: true
        groupMode: TaskManager.TasksModel.GroupApplications
        groupInline: false
        sortMode: TaskManager.TasksModel.SortManual
        launcherList: Plasmoid.configuration.launchers
        onLauncherListChanged: if (String(launcherList) !== String(Plasmoid.configuration.launchers)) Plasmoid.configuration.launchers = launcherList
    }

    fullRepresentation: Dock {
        t: root.t
        fr: root.fr
        model: tasksModel
        Layout.minimumWidth: implicitWidth
        Layout.preferredWidth: implicitWidth
        Layout.maximumWidth: implicitWidth
        Layout.fillHeight: true
        edge: Plasmoid.location
        onActivate: (i, launcher, group, active) => {
            const idx = tasksModel.makeModelIndex(i)
            if (launcher) { tasksModel.requestActivate(idx); return }
            if (group) {
                // plusieurs fenêtres : on passe à la suivante
                const n = tasksModel.rowCount(idx)
                let next = 0
                for (let c = 0; c < n; c++)
                    if (tasksModel.data(tasksModel.makeModelIndex(i, c), TaskManager.AbstractTasksModel.IsActive)) next = (c + 1) % n
                tasksModel.requestActivate(tasksModel.makeModelIndex(i, next))
                return
            }
            if (active) tasksModel.requestToggleMinimized(idx); else tasksModel.requestActivate(idx)
        }
        onNewInstance: (i) => tasksModel.requestNewInstance(tasksModel.makeModelIndex(i))
        onCloseTask: (i) => tasksModel.requestClose(tasksModel.makeModelIndex(i))
        onTogglePin: (url, pinned) => { if (pinned) tasksModel.requestRemoveLauncher(url); else tasksModel.requestAddLauncher(url) }
        isPinned: (url) => url && tasksModel.launcherPosition(url) >= 0
    }
}
