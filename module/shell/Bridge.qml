pragma Singleton
// Lien avec KWin, via le service ambiance-bridge : fenêtres ouvertes, fenêtre active, bureaux
// virtuels, jeu en plein écran. Tout arrive par événement, rien n'est interrogé en boucle.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: br
    property var windows: []
    property var active: null
    property var recent: []           // fenêtres, la dernière utilisée en premier
    onActiveChanged: if (active && active.id && recent[0] !== active.id) recent = [active.id].concat(recent.filter(i => i !== active.id)).slice(0, 40)
    property var desktops: []
    property string currentDesktop: ""
    property var outputs: []          // noms des écrans
    property bool showing: false      // « Afficher le bureau »
    property bool gameFullscreen: false
    property bool locked: false
    readonly property bool connected: sock.connected

    Socket {
        id: sock
        path: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/ambiances.sock"
        connected: true
        parser: SplitParser {
            onRead: (line) => {
                let m
                try { m = JSON.parse(line) } catch (e) { return }
                if (m.type === "launcher") { br.launcherRequested(); return }
                if (m.type === "prepareCapture") { ShellState.hideAll(); return }
                if (m.type === "cursor" && m.wins) { br.layoutAt(m); return }
                if (m.type === "cursor") { br.cursorAt(m.x, m.y, m.w, m.h, m.output || ""); return }
                if (m.type !== "state") return
                br.windows = m.windows || []
                br.active = m.active
                br.desktops = (m.desktops && m.desktops.list) || []
                br.currentDesktop = (m.desktops && m.desktops.current) || ""
                br.outputs = (m.desktops && m.desktops.outputs) || []
                br.showing = !!m.showing
                br.gameFullscreen = !!m.gameFullscreen
                if (br.locked && !m.locked) br.unlocked()
                br.locked = !!m.locked
            }
        }
        onConnectionStateChanged: if (!connected) retry.restart()
    }
    // tant que le pont n'est pas joignable, on réessaie : la coque peut démarrer avant lui
    Timer { id: retry; interval: 1500; repeat: true; running: !sock.connected; onTriggered: { sock.connected = false; sock.connected = true } }

    signal unlocked()
    signal launcherRequested()
    signal cursorAt(real x, real y, real w, real h, string output)   // réponse à askCursor()
    signal layoutAt(var o)              // réponse à askLayout() : { output, w, h, wins: [{x, y, w, h, title, active}] }
    function askLayout() { send({ cmd: "layout" }) }
    function askCursor() { send({ cmd: "cursor" }) }
    function send(o) { if (sock.connected) { sock.write(JSON.stringify(o) + "\n"); sock.flush() } }
    function activate(id) { send({ cmd: "activate", id: id }) }
    function toggle(id) { send({ cmd: "toggle", id: id }) }
    function minimize(id) { send({ cmd: "minimize", id: id }) }
    function close(id) { send({ cmd: "close", id: id }) }
    function spread(ids) { send({ cmd: "spread", ids: ids }) }      // étale ces fenêtres sur l'écran, pour en choisir une
    function peek(ids) { send({ cmd: "peek", ids: ids }) }          // ne laisse voir que ces fenêtres ; liste vide : tout revient
    function setDesktop(id) { br.currentDesktop = id; send({ cmd: "desktop", id: id }) }
    function addDesktop() { send({ cmd: "addDesktop" }) }
    function removeDesktop(id) { send({ cmd: "removeDesktop", id: id }) }
    function renameDesktop(id, name) { send({ cmd: "renameDesktop", id: id, name: name }) }
}
