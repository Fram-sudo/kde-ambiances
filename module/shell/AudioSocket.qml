// Isolé dans son propre fichier : si le module QtWebSockets manque, seul ce fichier échoue.
import QtQuick
import QtWebSockets

Item {
    id: as
    signal frame(string msg)
    signal disconnected()
    readonly property bool connected: ws.status === WebSocket.Open
    WebSocket {
        id: ws
        url: "ws://127.0.0.1:47800"
        active: true
        onTextMessageReceived: (m) => as.frame(m)
        onStatusChanged: if (ws.status === WebSocket.Error || ws.status === WebSocket.Closed) { as.disconnected(); retry.restart() }
    }
    Timer { id: retry; interval: 3000; onTriggered: { ws.active = false; ws.active = true } }
}
