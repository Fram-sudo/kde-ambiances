// Accueil à l'ouverture de session. « Bonjour <prénom> » s'écrit pendant l'écran de chargement de KDE
// (lookandfeel/*/splash/Splash.qml). Quand KDE le ferme, cette fenêtre montre exactement le même texte au
// même endroit, attend que le bureau soit prêt puis s'ouvre en cercle : on ne voit pas le passage de l'un à l'autre.
// Si la coque arrive après la fin de l'écran de chargement, l'accueil n'est pas rejoué.
// Une seule fois par session : pas quand la coque redémarre.
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "components"

PanelWindow {
    id: w
    required property var modelData
    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ambiances-greeting"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    visible: stage.opacity > 0.001
    mask: Region { item: w.blocking ? stage : null }   // tant qu'il est là, il prend la souris
    property bool blocking: true

    // couleurs : celles de l'ambiance au démarrage (= l'écran de chargement de KDE), figées ensuite
    property var t0: null
    readonly property var t: t0 || Theme.t
    readonly property bool primary: modelData === Quickshell.screens[0]
    property string name: ""
    readonly property string hello: (new Date().getHours() >= 18 || new Date().getHours() < 5 ? Config.tr("Bonsoir", "Good evening") : Config.tr("Bonjour", "Hello")) + (name ? " " + name : "")

    Process {
        id: who
        running: true
        command: ["sh", "-c", 'n=$(getent passwd "$USER" | cut -d: -f5 | cut -d, -f1 | awk "{print \\$1}"); [ -n "$n" ] || n="$USER"; printf "%s" "$n"']
        stdout: StdioCollector { onStreamFinished: { const n = text.trim(); w.name = n ? n.charAt(0).toUpperCase() + n.slice(1) : "" } }
    }

    Item {
        id: stage
        anchors.fill: parent
        opacity: 1
        layer.enabled: w.opening
        layer.effect: MultiEffect { maskEnabled: true; maskInverted: true; maskSource: hole; maskThresholdMin: 0.5; maskSpreadAtMin: 0.5 }
        SplashStage { id: pic; anchors.fill: parent; t: w.t; content: w.primary && w.running; text: w.hello; bar: 1 }
    }
    // le bureau s'ouvre par un cercle qui grandit depuis l'emblème
    property bool opening: false
    property real r: 0
    Item { id: hole; anchors.fill: parent; visible: false; layer.enabled: w.opening
        Rectangle { x: parent.width / 2 - w.r; y: parent.height / 2 - 73 - w.r; width: w.r * 2; height: w.r * 2; radius: w.r; color: "black"; antialiasing: true } }

    // déroulé : l'écran de chargement de KDE est-il là ? oui → on prend le relais ; non → pas d'accueil
    property bool running: false
    Process { id: splash; command: ["pgrep", "-u", Quickshell.env("USER") || "", "-x", "ksplashqml"]
        onExited: (code) => {
            if (code === 0) { w.running = true; splashPoll.restart() }          // il est là : on attend qu'il parte
            else if (w.running) settle.restart()                                  // il vient de partir
            else { w.blocking = false; stage.opacity = 0 }                        // trop tard : pas d'accueil
        } }
    Timer { id: splashPoll; interval: 150; onTriggered: splash.running = true }
    Connections {
        target: ShellState
        function onGreetChanged() {
            if (ShellState.greet === true) { w.t0 = Theme.merged(Theme.id, []);   // la version claire, comme l'écran de chargement
                splash.running = true; maxHold.restart() }
            else if (ShellState.greet === false) { w.blocking = false; stage.opacity = 0 }   // coque redémarrée : pas d'accueil
        }
    }
    Connections { target: ShellState; function onHelloDemo() { w.t0 = Theme.t; w.r = 0; pic.emblem.scale = 1; pic.emblem.rotation = 0; stage.opacity = 1; w.running = true; w.blocking = true; pic.write = true; demoT.restart() } }
    Timer { id: demoT; interval: 2600; onTriggered: { pic.write = false; out.restart() } }
    Component.onCompleted: if (ShellState.greet === false) { stage.opacity = 0 }
    // prêt = le pont est connecté (bureau KDE en place) et aucune ambiance n'est en train de s'appliquer
    readonly property bool ready: Bridge.connected && ShellState.veil === 0
    // l'écran de KDE parti : encore un court instant (lecture), puis fondu dès que le bureau est prêt
    Timer { id: settle; interval: 700; onTriggered: if (w.ready) out.restart() }
    Timer { id: maxHold; interval: 12000; onTriggered: { splashPoll.stop(); out.restart() } }
    onReadyChanged: if (ready && w.running && !settle.running && !splashPoll.running && !splash.running) out.restart()
    SequentialAnimation {
        id: out
        ScriptAction { script: { maxHold.stop(); splashPoll.stop(); w.blocking = false } }
        ScriptAction { script: w.opening = !Motion.reduced && w.primary }
        ParallelAnimation {
            NumberAnimation { target: w; property: "r"; from: 0; to: Math.hypot(w.width / 2, w.height / 2 + 80); duration: Motion.reduced ? 1 : 1000; easing.type: Easing.InOutCubic }
            NumberAnimation { target: pic.emblem; property: "scale"; to: 3; duration: Motion.reduced ? 1 : 700; easing.type: Easing.InCubic }
            NumberAnimation { target: pic.emblem; property: "rotation"; to: 60; duration: Motion.reduced ? 1 : 700; easing.type: Easing.InCubic }
            SequentialAnimation { PauseAnimation { duration: Motion.reduced || !w.primary ? 0 : 450 } NumberAnimation { target: stage; property: "opacity"; to: 0; duration: Motion.reduced ? 1 : 550; easing.type: Easing.InOutQuad } }
        }
        ScriptAction { script: w.opening = false }
        ScriptAction { script: w.running = false }
    }
}
