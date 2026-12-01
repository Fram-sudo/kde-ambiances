// Volume par appli : seulement les applis qui ont un flux audio ouvert (PipeWire).
import QtQuick
import "../components"
Item {
    id: r
    property var cc; property var tile
    property var streams: []
    property bool busy: false
    Timer { interval: 2000; repeat: true; running: r.cc.expanded && !r.busy; triggeredOnStart: true; onTriggered: r.cc.helper("pa sink-inputs", o => { if (o) r.streams = o }) }
    function icon(s) { const n = (s.bin + " " + s.name).toLowerCase(); return /firefox|chrom|brave/.test(n) ? "globe" : /spotify|deezer|music|rhythm|elisa/.test(n) ? "music" : /discord|vesktop|webcord/.test(n) ? "headset" : /steam|wine|proton|game/.test(n) ? "pad" : /obs/.test(n) ? "rec" : /mpv|vlc|haruna|celluloid/.test(n) ? "film" : "vol" }
    Item { id: head; width: parent.width; height: 18
        TileHead { cc: r.cc; icon: "sliders"; text: r.cc.tr("Volume par appli", "Per-app volume") }
        Label { anchors.right: parent.right; cc: r.cc; muted: true; bold: true; px: 11; text: r.streams.length + r.cc.tr(" flux", " streams") } }
    Label { visible: !r.streams.length; anchors.centerIn: parent; cc: r.cc; muted: true; px: 12; text: r.cc.tr("Aucune appli ne joue de son", "No app is playing sound") }
    ListView {
        y: head.height + 6; width: parent.width; height: parent.height - y
        clip: true; spacing: 4; model: r.streams
        boundsBehavior: Flickable.StopAtBounds
        delegate: Rectangle {
            required property var modelData
            width: ListView.view.width
            height: Math.max(38, Math.min(54, (ListView.view.height - (r.streams.length - 1) * 4) / Math.max(1, r.streams.length)))
            radius: r.cc.t.radiusTile * 0.7; color: r.cc.t.surf
            Row {
                x: 8; anchors.verticalCenter: parent.verticalCenter; spacing: 10
                Rectangle { width: 26; height: 26; radius: 13; color: r.cc.t.tl; anchors.verticalCenter: parent.verticalCenter
                    Icon { anchors.centerIn: parent; name: r.icon(modelData); size: 14; color: r.cc.t.acc } }
                Column { width: 100; anchors.verticalCenter: parent.verticalCenter
                    Label { cc: r.cc; bold: true; px: 12; text: modelData.name; width: parent.width }
                    Label { cc: r.cc; muted: true; px: 10; text: modelData.media; width: parent.width } }
                Slider { cc: r.cc; width: r.width - 196; value: modelData.vol || 0; anchors.verticalCenter: parent.verticalCenter
                    onMoved: (v) => { r.busy = true; r.cc.sh("pactl set-sink-input-volume " + modelData.id + " " + Math.round(v) + "%"); release.restart() } }
                IconButton { cc: r.cc; size: 26; round: true; icon: modelData.muted ? "volx" : "vol"; active: !!modelData.muted; anchors.verticalCenter: parent.verticalCenter
                    tip: (modelData.muted ? r.cc.tr("Rétablir ", "Unmute ") : r.cc.tr("Couper ", "Mute ")) + modelData.name
                    onClicked: { r.cc.sh("pactl set-sink-input-mute " + modelData.id + " toggle"); refreshSoon.restart() } }
            }
        }
    }
    Timer { id: release; interval: 1200; onTriggered: r.busy = false }
    Timer { id: refreshSoon; interval: 300; onTriggered: r.cc.helper("pa sink-inputs", o => { if (o) r.streams = o }) }
}
