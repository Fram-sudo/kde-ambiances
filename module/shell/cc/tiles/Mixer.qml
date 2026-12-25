// Volume par appli : seulement les applis qui jouent du son en ce moment (PipeWire, en direct).
import QtQuick
import Quickshell
import Quickshell.Widgets
import "../../components"
import "../.."
Item {
    id: r
    property var cc; property var tile
    readonly property var streams: Audio.streams
    function icon(n) {
        const s = (Audio.appName(n) + " " + n.name).toLowerCase()
        return /firefox|chrom|brave/.test(s) ? "globe" : /spotify|deezer|music|rhythm|elisa/.test(s) ? "music" : /discord|vesktop|webcord/.test(s) ? "headset"
             : /steam|wine|proton|game/.test(s) ? "pad" : /obs/.test(s) ? "rec" : /mpv|vlc|haruna|celluloid/.test(s) ? "film" : "vol"
    }
    Item { id: head; width: parent.width; height: 18
        TileHead { cc: r.cc; icon: "sliders"; text: r.cc.tr("Volume par appli", "Per-app volume") }
        Label { anchors.right: parent.right; cc: r.cc; muted: true; bold: true; px: 12.5; text: r.streams.length + r.cc.tr(" flux", " streams") } }
    Label { visible: !r.streams.length; anchors.centerIn: parent; cc: r.cc; muted: true; px: 13.5; text: r.cc.tr("Aucune appli ne joue de son", "No app is playing sound") }
    ListView {
        id: mixList
        y: head.height + 6; width: parent.width; height: parent.height - y
        clip: true; spacing: 4; model: r.streams
        boundsBehavior: Flickable.StopAtBounds
        delegate: Rectangle {
            required property var modelData
            readonly property var a: modelData.audio
            width: ListView.view.width
            height: Math.max(38, Math.min(54, (ListView.view.height - (r.streams.length - 1) * 4) / Math.max(1, r.streams.length)))
            radius: r.cc.t.radiusTile * 0.7; color: r.cc.t.surf
            Row {
                x: 8; anchors.verticalCenter: parent.verticalCenter; spacing: 10
                Rectangle { width: 26; height: 26; radius: 13; color: r.cc.t.tl; anchors.verticalCenter: parent.verticalCenter
                    IconImage { id: ai; anchors.centerIn: parent; implicitSize: 16; source: Audio.appIcon(modelData) ? Quickshell.iconPath(Audio.appIcon(modelData), true) : ""; visible: source !== "" }
                    Icon { anchors.centerIn: parent; visible: !ai.visible; name: r.icon(modelData); size: 14; color: r.cc.t.acc } }
                Column { width: 100; anchors.verticalCenter: parent.verticalCenter
                    Label { cc: r.cc; bold: true; px: 13.5; text: Audio.appName(modelData); width: parent.width }
                    Label { cc: r.cc; muted: true; px: 11.5; text: (modelData.properties || {})["media.name"] || ""; width: parent.width } }
                Slider { cc: r.cc; label: r.cc.tr("Volume de ", "Volume of ") + Audio.appName(modelData); width: r.width - 196; value: a ? a.volume * 100 : 0; anchors.verticalCenter: parent.verticalCenter
                    onMoved: (v) => { if (a) a.volume = v / 100 } }
                IconButton { cc: r.cc; size: 26; round: true; icon: a && a.muted ? "volx" : "vol"; active: !!(a && a.muted); anchors.verticalCenter: parent.verticalCenter
                    tip: (a && a.muted ? r.cc.tr("Rétablir ", "Unmute ") : r.cc.tr("Couper ", "Mute ")) + Audio.appName(modelData)
                    onClicked: if (a) a.muted = !a.muted }
            }
        }
    }
    ScrollHint { target: mixList; color: r.cc.tileBg; accent: r.cc.t.acc }
}
