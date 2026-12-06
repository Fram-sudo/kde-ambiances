// Accueil à l'ouverture de session. « Bonjour Guillaume » s'écrit pendant l'écran de chargement de KDE
// (lookandfeel/*/splash/Splash.qml). Quand KDE le ferme, cette fenêtre montre exactement le même texte au
// même endroit, attend que le bureau soit prêt puis fond : on ne voit pas le passage de l'un à l'autre.
// Si la coque arrive après la fin de l'écran de chargement, l'accueil n'est pas rejoué.
// Une seule fois par session : pas quand la coque redémarre.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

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
    readonly property string hello: (new Date().getHours() >= 18 || new Date().getHours() < 5 ? "Bonsoir" : "Bonjour") + (name ? " " + name : "")

    Process {
        id: who
        running: true
        command: ["sh", "-c", 'n=$(getent passwd "$USER" | cut -d: -f5 | cut -d, -f1 | awk "{print \\$1}"); [ -n "$n" ] || n="$USER"; printf "%s" "$n"']
        stdout: StdioCollector { onStreamFinished: { const n = text.trim(); w.name = n ? n.charAt(0).toUpperCase() + n.slice(1) : "" } }
    }

    Rectangle {
        id: stage
        anchors.fill: parent
        color: w.t.bg
        opacity: 1
        Column {
            anchors.centerIn: parent
            spacing: 18
            visible: w.primary && w.running
            Row {
                id: letters
                anchors.horizontalCenter: parent.horizontalCenter
                Repeater {
                    model: w.hello.length
                    delegate: Text {
                        required property int index
                        text: w.hello.charAt(index)
                        color: w.t.tx
                        font.family: w.t.fontDisplay; font.pixelSize: 64; font.weight: Font.DemiBold
                        renderType: Text.NativeRendering
                    }
                }
            }
            Rectangle {   // point d'accent, comme le voile des ambiances
                anchors.horizontalCenter: parent.horizontalCenter
                width: 10; height: 10; radius: 5; color: w.t.acc
            }
        }
    }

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
            if (ShellState.greet === true) { w.t0 = Theme.t; splash.running = true; maxHold.restart() }
            else if (ShellState.greet === false) { w.blocking = false; stage.opacity = 0 }   // coque redémarrée : pas d'accueil
        }
    }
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
        NumberAnimation { target: stage; property: "opacity"; to: 0; duration: Motion.reduced ? 1 : 700; easing.type: Easing.InOutQuad }
        ScriptAction { script: w.running = false }
    }
}
