pragma Singleton
// Luminosité : les écrans réglables et celui qu'on règle. Au départ, celui en cours d'utilisation (celui
// de la fenêtre active) ; next() passe au suivant. KDE fait le travail (dalle du portable et écrans
// externes) : voir screens_lum dans ambiance-helper. Partagé par les tuiles et le lanceur.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: lu
    property var screens: []
    property int sel: 0
    property bool loaded: false
    readonly property var cur: screens[sel] || null
    readonly property bool ok: !!cur
    readonly property bool internal: !!cur && cur.internal
    readonly property string name: !cur ? "" : cur.internal ? Config.tr("Écran du portable", "Laptop screen") : cur.label || Config.tr("Écran externe", "External screen")
    property real value: 70
    property int users: 0           // tuiles et lanceur ouverts : on suit aussi les touches du clavier
    property bool keep: false       // écran choisi à la main : on le garde jusqu'à la fermeture
    property double last: 0         // dernier réglage venu d'ici
    onUsersChanged: if (users > 0) { if (users === 1) { keep = false; refresh() } } else keep = false

    function refresh() { if (ask.running) ask.again = true; else ask.running = true }
    function next() { if (screens.length < 2) return; keep = true; sel = (sel + 1) % screens.length; value = cur.value }
    function set(v) {
        value = Math.max(1, Math.min(100, Math.round(v))); last = Date.now()
        if (cur) { const l = screens.slice(); l[sel] = Object.assign({}, cur, { value: value }); screens = l }
        push.go()
    }
    readonly property string helper: ShellState.bin + "ambiance-helper"
    Process {
        id: ask
        property bool again: false
        command: [lu.helper, "screens-lum"]
        stdout: StdioCollector { onStreamFinished: {
            let o = null; try { o = JSON.parse(text) } catch (e) {}
            if (!o || Date.now() - lu.last < 700) { if (o) late.restart(); return }     // on est en train de régler : la valeur d'ici fait foi
            const id = lu.cur ? lu.cur.id : "", i = lu.keep ? o.screens.findIndex(x => x.id === id) : -1
            lu.screens = o.screens; lu.sel = i >= 0 ? i : Math.max(0, Math.min(o.cur, o.screens.length - 1)); lu.loaded = true
            if (lu.cur) lu.value = lu.cur.value
        } }
        onExited: if (again) { again = false; running = true }
    }
    Timer { id: late; interval: 800; onTriggered: lu.refresh() }
    // un réglage à la fois ; pendant ce temps, seul le dernier demandé compte
    Process {
        id: push
        property bool again: false
        function go() { if (!lu.cur) { again = true; lu.refresh(); return } if (running) { again = true; return } again = false; command = [lu.helper, "lum-set", lu.cur.id, String(lu.value)]; running = true }
        onExited: { if (again) go(); else late.restart() }      // relu juste après : si l'écran a refusé, le curseur revient
    }
    onCurChanged: if (cur && push.again && !push.running) push.go()
    // les touches de luminosité, un écran branché ou débranché : KDE le dit, on relit
    Process { running: lu.users > 0; command: ["gdbus", "monitor", "--session", "--dest", "org.kde.ScreenBrightness"]
        stdout: SplitParser { onRead: (l) => { if (/BrightnessChanged|DisplayAdded|DisplayRemoved|PropertiesChanged/.test(l) && Date.now() - lu.last > 700) soon.restart() } } }
    Timer { id: soon; interval: 120; onTriggered: lu.refresh() }
}
