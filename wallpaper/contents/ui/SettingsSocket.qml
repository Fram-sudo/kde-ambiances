// Langue et format de l'heure, reçus en direct du thème (ambiance-audio) : à la connexion, puis à chaque
// changement. Isolé dans son propre fichier : si QtWebSockets manque, seul ce fichier échoue.
import QtQuick
import QtWebSockets

Item {
    id: ss
    property bool hold: false      // le centre de contrôle est ouvert
    property var values: null      // { lang, h12 }, ou null tant que rien n'est arrivé
    WebSocket {
        id: ws
        url: "ws://127.0.0.1:47800/reglages"
        active: true
        onTextMessageReceived: (m) => { try { const o = JSON.parse(m); if (o && o.h12 !== undefined) ss.values = o; if (o && o.hold !== undefined) ss.hold = o.hold } catch (e) {} }
        onStatusChanged: if (ws.status === WebSocket.Error || ws.status === WebSocket.Closed) { ss.hold = false; retry.restart() }
    }
    Timer { id: retry; interval: 3000; onTriggered: { ws.active = false; ws.active = true } }
}
