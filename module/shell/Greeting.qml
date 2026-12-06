// Accueil à l'ouverture de session : « Bonjour Guillaume » (« Bonsoir » à partir de 18 h) s'écrit
// lettre par lettre sur la couleur de l'ambiance, pendant que la session se charge derrière (bureau,
// fond animé, ambiance par défaut). Il attend la fin de l'écran de chargement de KDE pour commencer.
// Le voile se lève quand tout est prêt, au moins 3,5 s après la
// dernière lettre. Une seule fois par session : pas quand la coque redémarre.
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
            visible: w.primary
            Row {
                id: letters
                anchors.horizontalCenter: parent.horizontalCenter
                Repeater {
                    id: rep
                    model: w.running ? w.hello.length : 0
                    delegate: Text {
                        id: ch
                        required property int index
                        text: w.hello.charAt(index)
                        color: w.t.tx
                        font.family: w.t.fontDisplay; font.pixelSize: 64; font.weight: Font.DemiBold
                        opacity: 0
                        transform: Translate { id: rise; y: 14 }
                        SequentialAnimation {
                            running: true
                            PauseAnimation { duration: 350 + index * 95 }
                            ParallelAnimation {
                                NumberAnimation { target: ch; property: "opacity"; to: 1; duration: 520; easing.type: Easing.OutQuad }
                                NumberAnimation { target: rise; property: "y"; to: 0; duration: 650; easing.type: Easing.OutCubic }
                            }
                        }
                    }
                }
            }
            Rectangle {   // point d'accent, comme le voile des ambiances
                anchors.horizontalCenter: parent.horizontalCenter
                width: 10; height: 10; radius: 5; color: w.t.acc
                opacity: 0
                NumberAnimation on opacity { running: w.running; to: 1; duration: 500; easing.type: Easing.OutQuad }
            }
        }
    }

    // déroulé : en attente de savoir si c'est une ouverture de session, puis lettres, puis attente
    // que la session soit prête, puis fondu
    property bool running: false
    readonly property int lettersMs: 350 + w.hello.length * 95 + 650
    // l'écran de chargement de KDE passe par-dessus tout : on attend qu'il soit parti pour écrire
    Process { id: splash; command: ["pgrep", "-u", Quickshell.env("USER") || "", "-x", "ksplashqml"]
        onExited: (code) => { if (code !== 0) w.begin(); else splashPoll.restart() } }
    Timer { id: splashPoll; interval: 200; onTriggered: if (Date.now() - w.waitFrom < 15000) splash.running = true; else w.begin() }
    property real waitFrom: 0
    function begin() { if (w.running) return; w.running = true; minHold.interval = w.lettersMs + 3500; minHold.restart(); maxHold.restart() }
    Connections {
        target: ShellState
        function onGreetChanged() {
            if (ShellState.greet === true) { w.t0 = Theme.t; w.waitFrom = Date.now(); splash.running = true }
            else if (ShellState.greet === false) { w.blocking = false; stage.opacity = 0 }   // coque redémarrée : pas d'accueil
        }
    }
    Component.onCompleted: if (ShellState.greet === false) { stage.opacity = 0 }
    // prêt = le pont est connecté (bureau KDE en place) et aucune ambiance n'est en train de s'appliquer
    readonly property bool ready: Bridge.connected && ShellState.veil === 0
    Timer { id: minHold; onTriggered: if (w.ready) out.restart() }
    Timer { id: maxHold; interval: 14000; onTriggered: out.restart() }
    onReadyChanged: if (ready && w.running && !minHold.running) out.restart()
    SequentialAnimation {
        id: out
        ScriptAction { script: { maxHold.stop(); w.blocking = false } }
        NumberAnimation { target: stage; property: "opacity"; to: 0; duration: 900; easing.type: Easing.InOutQuad }
        ScriptAction { script: w.running = false }
    }
}
