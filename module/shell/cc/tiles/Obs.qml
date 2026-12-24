// OBS Studio : enregistrer, streamer, sauvegarder le replay, changer de scène.
// Le thème parle directement à OBS (serveur WebSocket intégré, activé tout seul) : rien à installer.
import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    property var o: null
    property real recStart: 0
    function refresh() { r.cc.helper("obs status", x => { if (x) { if (x.recording && !r.recStart) r.recStart = Date.now(); if (!x.recording) r.recStart = 0; r.o = x } }) }
    Timer { interval: 3000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.refresh() }
    readonly property bool ready: !!(r.o && r.o.available && r.o.running && r.o.connected)
    Item { id: head; width: parent.width; height: 20
        TileHead { cc: r.cc; icon: "rec"; text: "OBS Studio" }
        Label { anchors.right: parent.right; cc: r.cc; bold: true; px: 13.5; color: "#ef4444"; visible: r.ready && r.o.recording
            text: { r.cc.nowTick; const s = Math.floor((Date.now() - r.recStart) / 1000); return "● " + Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0") } } }
    Label { visible: !r.ready; y: head.height + 14; width: parent.width; wrapMode: Text.WordWrap; maximumLineCount: 3; cc: r.cc; muted: true; px: 13.5
        text: !r.o ? "" : !r.o.installed ? r.cc.tr("OBS Studio n'est pas installé", "OBS Studio isn't installed")
            : !r.o.running ? r.cc.tr("OBS est fermé. Lance-le et tu pourras enregistrer d'ici.", "OBS is closed. Start it to control it from here.")
            : r.o.needRestart ? r.cc.tr("Ferme OBS une fois puis relance-le : le thème active alors la commande à distance tout seul.", "Close OBS once and reopen it: the theme then turns on remote control by itself.")
            : r.cc.tr("Connexion à OBS…", "Connecting to OBS…") }
    Chip { visible: !!r.o && r.o.available && !r.o.running; anchors.bottom: parent.bottom; cc: r.cc; h: 30; active: true; icon: "playi"; text: r.cc.tr("Lancer OBS", "Start OBS"); onClicked: r.cc.openApp("com.obsproject.Studio", "obs") }
    Row {
        visible: r.ready
        y: head.height + 10; width: parent.width; spacing: 8
        IconButton { cc: r.cc; width: (parent.width - 16) / 3; height: 42; icon: "rec"; active: r.ready && r.o.recording; bg: active ? "#ef4444" : r.cc.t.surf; fg: active ? "white" : r.cc.t.tx
            tip: r.ready && r.o.recording ? r.cc.tr("Arrêter l'enregistrement", "Stop recording") : r.cc.tr("Enregistrer", "Record"); onClicked: r.cc.helper("obs record", r.refresh) }
        IconButton { cc: r.cc; width: (parent.width - 16) / 3; height: 42; icon: "cast"; active: r.ready && r.o.streaming
            tip: r.ready && r.o.streaming ? r.cc.tr("Couper le direct", "End stream") : r.cc.tr("Streamer", "Stream"); onClicked: r.cc.helper("obs stream", r.refresh) }
        IconButton { cc: r.cc; width: (parent.width - 16) / 3; height: 42; icon: "restart"; tip: r.cc.tr("Sauvegarder les 30 dernières secondes", "Save the last 30 seconds"); onClicked: r.cc.helper("obs replay", null) }
    }
    Flow {
        visible: r.ready
        anchors.bottom: parent.bottom; width: parent.width; spacing: 5
        Repeater { model: r.ready ? r.o.scenes : []
            delegate: Chip { required property string modelData; cc: r.cc; h: 26; text: modelData; active: r.o.scene === modelData; onClicked: r.cc.helper("obs scene " + r.cc.q(modelData), r.refresh) } }
    }
}
