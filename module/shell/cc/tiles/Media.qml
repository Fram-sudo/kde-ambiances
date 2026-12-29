// Lecteur : détecte tout seul ce qui joue (MPRIS : Spotify, Firefox avec Deezer ou YouTube, VLC...).
// Pochette ronde pour la musique, miniature 16:9 pour une vidéo. S'adapte à la taille de la tuile.
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import "../../components"
import "../.."
Item {
    id: r
    property var cc; property var tile
    readonly property var p: Media.player
    readonly property bool has: !!p
    readonly property bool playing: has && p.isPlaying
    AudioLevels { id: audio; enabled: r.cc.expanded && r.playing }
    readonly property string art: has ? String(p.trackArtUrl || "") : ""
    readonly property bool video: /ytimg|youtube|vimeo|twitch/i.test(art) || /mpv|vlc|celluloid|haruna/i.test(has ? (p.identity || "") : "")
    readonly property string source: {
        if (!has) return ""
        if (/ytimg|youtube/i.test(art)) return "YouTube" + (/firefox/i.test(p.identity) ? r.cc.tr(" dans Firefox", " in Firefox") : "")
        if (/dzcdn|deezer/i.test(art)) return "Deezer" + (/firefox/i.test(p.identity) ? r.cc.tr(" dans Firefox", " in Firefox") : "")
        return p.identity || ""
    }
    readonly property bool compact: tile.rs === 1
    readonly property real len: has && p.lengthSupported ? p.length : 0
    property real pos: 0
    // la position n'est pas poussée par les lecteurs : on la relit chaque seconde, seulement à l'écran
    Timer { interval: 1000; repeat: true; running: r.playing && r.cc.expanded; triggeredOnStart: true
        onTriggered: { r.p.positionChanged(); r.pos = r.p.position } }
    function mmss(s) { s = Math.max(0, Math.floor(s)); return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0") }
    function menu() {
        if (!has) return []
        return [{ sec: r.source }, { label: r.playing ? "Pause" : r.cc.tr("Lecture", "Play"), icon: r.playing ? "pause" : "playi", action: () => r.p.togglePlaying() },
                { label: r.cc.tr("Suivant", "Next"), icon: "right", action: () => r.p.next() }, { sep: true },
                { label: r.cc.tr("Afficher ", "Show ") + (r.p.identity || ""), icon: "window", action: () => r.p.raise() }]
    }
    readonly property bool small: tile.ch < 4
    readonly property bool tall: tile.ch > 4
    readonly property real side: small ? Math.min(56, r.height - 30) : 74
    component Bars: Item {      // les barres du son, symétriques autour du milieu
        id: bs
        property int n: 34
        property color ink: "white"
        readonly property real step: (width + 3.5) / Math.max(1, n)
        Repeater { model: bs.n
            delegate: Rectangle { required property int index
                readonly property real m: Math.abs(index - (bs.n - 1) / 2) / ((bs.n - 1) / 2)
                readonly property real lv: !r.playing ? 0 : audio.live ? (audio.levels[Math.floor(m * 40)] || 0) : 0.12 + 0.5 * (r.beat, Math.random()) * (1 - m * 0.6)
                Glide { id: mg; target: Math.min(1, lv * 1.25); up: audio.live ? 28 : 6; down: audio.live ? 9 : 4 }
                x: index * bs.step; width: bs.step - 3.5; radius: width / 2.4; height: Math.max(3, bs.height * mg.value); anchors.bottom: parent.bottom; color: bs.ink } }
    }
    component White: Text { color: "white"; font.family: r.cc.t.fontBody; font.pixelSize: 14; elide: Text.ElideRight; maximumLineCount: 1; textFormat: Text.PlainText }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.RightButton; onClicked: (m) => r.cc.openMenu(r.menu(), r, m.x, m.y) }

    // la pochette, très floue et assombrie, remplit la tuile
    ClippingRectangle { anchors.fill: parent; radius: Theme.rc; color: "#2b2b33"
        Image { id: back; anchors.fill: parent; anchors.margins: -40; source: r.art; sourceSize: Qt.size(200, 200); fillMode: Image.PreserveAspectCrop; asynchronous: true; visible: false }
        Image { id: scene; anchors.fill: parent; anchors.margins: -40; sourceSize: Qt.size(320, 200); fillMode: Image.PreserveAspectCrop; asynchronous: true; visible: false; source: "file://" + Quickshell.env("HOME") + "/.local/share/wallpapers/Ambiances/ambiance-" + Theme.id + ".jpg" }
        MultiEffect { anchors.fill: back; source: back.status === Image.Ready ? back : scene; blurEnabled: true; blur: 1; blurMax: 48; saturation: 0.25; brightness: -0.08 }
        Rectangle { anchors.fill: parent; color: "#6b000000" } }
    // tuile basse : les barres passent derrière les boutons, en transparence (en retrait des coins arrondis)
    Bars { visible: r.has && !r.tall; x: Math.max(12, Theme.rc * 0.75); width: parent.width - 2 * x; height: parent.height * (r.small ? 0.52 : 0.6); opacity: r.playing ? 1 : 0; Behavior on opacity { NumberAnimation { duration: Motion.slow } } anchors.bottom: parent.bottom; n: r.has && !r.tall ? 40 : 0; ink: "#38ffffff" }
    White { visible: !r.has; anchors.centerIn: parent; text: r.cc.tr("Rien en lecture", "Nothing playing"); opacity: 0.85 }
    Item { visible: r.has; anchors.fill: parent; anchors.margins: 16
        Row { id: top; spacing: 15; width: parent.width - (r.small ? ctl.width + 12 : 0); anchors.verticalCenter: r.small ? parent.verticalCenter : undefined
            anchors.verticalCenterOffset: r.small && bar.visible ? -9 : 0
            RoundArt { id: cover; width: r.video ? r.side * 1.5 : r.side; height: r.side; radius: 13; source: r.art
                tip: r.has ? (r.p.trackTitle || r.cc.tr("Sans titre", "Untitled")) : ""; tipSub: r.has ? [r.p.trackArtist, r.source].filter(x => x).join(", ") : ""
                Rectangle { anchors.fill: parent; z: -1; color: "#26ffffff" }
                Icon { anchors.centerIn: parent; visible: !cover.ready; name: r.video ? "video" : "music"; size: 26; color: "white" } }
            Column { width: parent.width - cover.width - 15; anchors.verticalCenter: parent.verticalCenter; spacing: 3
                White { width: parent.width; font.pixelSize: r.small ? 16 : 19.5; font.weight: Font.Bold; text: r.has ? (r.p.trackTitle || r.cc.tr("Sans titre", "Untitled")) : "" }
                White { width: parent.width; font.pixelSize: 14; opacity: 0.82; text: r.has ? [r.p.trackArtist, r.source].filter(x => x).join(", ") : "" } } }
        Bars { visible: r.tall; anchors.bottom: bar.visible ? bar.top : ctl.top; anchors.bottomMargin: 10; width: parent.width; height: Math.min(64, parent.height - top.height - ctl.height - 60); n: r.tall ? 34 : 0; ink: "#8cffffff" }
        Row { id: bar; visible: r.len > 0 && r.tile.ch > 2; anchors.bottom: r.small ? parent.bottom : ctl.top; anchors.bottomMargin: r.small ? -4 : 10; width: parent.width; spacing: 11
            White { id: t0; font.pixelSize: 12; font.features: ({ "tnum": 1 }); text: r.mmss(r.pos) }
            Rectangle { Item { x: 0; y: -7; width: parent.width; height: 20; Hint { text: r.cc.tr("Avancer ou reculer", "Jump in the track"); sub: r.mmss(r.pos) + r.cc.tr(" sur ", " of ") + r.mmss(r.len) } }
                width: parent.width - t0.width - t1.width - 22; height: 6; radius: 3; color: "#40ffffff"; anchors.verticalCenter: parent.verticalCenter
                Rectangle { height: 6; radius: 3; color: "white"; width: parent.width * Math.min(1, r.pos / Math.max(1, r.len)) }
                MouseArea { anchors.fill: parent; anchors.margins: -7; cursorShape: Qt.PointingHandCursor; enabled: r.has && r.p.canSeek; onClicked: (m) => { const v = (m.x - 7) / parent.width * r.len; r.p.position = v; r.pos = v } } }
            White { id: t1; font.pixelSize: 12; font.features: ({ "tnum": 1 }); text: r.mmss(r.len) } }
        Row { id: ctl; spacing: r.small ? 6 : 18; x: r.small ? parent.width - width : (parent.width - width) / 2; y: r.small ? top.y + (top.height - height) / 2 : parent.height - height
            Repeater { model: [["left", r.cc.tr("Précédent", "Previous")], ["play", ""], ["right", r.cc.tr("Suivant", "Next")]]
                delegate: Rectangle { required property var modelData; required property int index; readonly property bool main: index === 1
                    readonly property string tip: main ? (r.playing ? "Pause" : r.cc.tr("Lecture", "Play")) : modelData[1]
                    width: main ? (r.small ? 42 : 50) : 36; height: width; radius: width / 2; anchors.verticalCenter: parent.verticalCenter; color: main ? "white" : bm.containsMouse ? "#30ffffff" : "transparent"; scale: main && bm.containsMouse ? 1.06 : 1
                    Behavior on scale { NumberAnimation { duration: Motion.fast } }
                    Relief { cc: r.cc; on: main; tone: "image"; pressed: bm.pressed }
                    Icon { anchors.centerIn: parent; name: main ? (r.playing ? "pause" : "playi") : modelData[0]; size: 20; color: main ? "#111111" : "white" }
                    MouseArea { id: bm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: index === 0 ? r.p.previous() : index === 2 ? r.p.next() : r.p.togglePlaying() } } } }
    }
    property int beat: 0
    Timer { interval: 300; repeat: true; running: r.playing && !audio.live && r.cc.expanded; onTriggered: r.beat++ }
}
