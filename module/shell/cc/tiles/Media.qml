// Lecteur : détecte tout seul ce qui joue (MPRIS : Spotify, Firefox avec Deezer ou YouTube, VLC...).
// Pochette ronde pour la musique, miniature 16:9 pour une vidéo. S'adapte à la taille de la tuile.
import QtQuick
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
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.RightButton; onClicked: (m) => r.cc.openMenu(r.menu(), r, m.x, m.y) }

    Label { visible: !r.has; anchors.centerIn: parent; cc: r.cc; muted: true; px: 13; text: r.cc.tr("Rien en lecture", "Nothing playing") }

    Row {
        visible: r.has
        anchors.fill: parent
        spacing: 12
        // visuel
        Item {
            id: art
            visible: !(r.compact && r.tile.cs < 3)
            width: r.video ? (r.compact ? 82 : Math.min(150, r.width * 0.38)) : (r.compact ? 46 : Math.min(r.height, 148))
            height: r.video ? width * 9 / 16 : width
            anchors.verticalCenter: parent.verticalCenter
            // couronne de la maquette : 44 barres qui partent du bord de la pochette et dansent avec le son
            Item {
                id: ring
                visible: !r.video && !r.compact && r.playing
                anchors.fill: parent
                readonly property int n: 44
                readonly property real cover: width - 2 * 28
                readonly property real rad: cover / 2 + 8
                property real tick: 0
                Timer { interval: 110; repeat: true; running: r.playing && !audio.live && r.cc.expanded; onTriggered: ring.tick += 1 }
                Repeater {
                    model: ring.n
                    delegate: Item {
                        required property int index
                        readonly property real sp: 0.55 + ((index * 37) % 11) / 11      // vitesses différentes, comme les animations CSS
                        readonly property real ph: ((index * 53) % 17) / 17 * 6.28
                        readonly property real lv: audio.live ? Math.min(1, (audio.levels[Math.floor(index * audio.levels.length / ring.n)] || 0) * 1.7)
                                                              : 0.25 + 0.75 * Math.abs(Math.sin(ring.tick * 0.35 * sp + ph))
                        width: ring.width; height: ring.height
                        rotation: index * 360 / ring.n
                        Rectangle {
                            width: 4; radius: 2
                            height: Math.max(3, 12 * parent.lv)
                            x: ring.width / 2 - 2
                            y: ring.height / 2 - ring.rad - height
                            Behavior on height { NumberAnimation { duration: audio.live ? 60 : 120; easing.type: Easing.OutQuad } }
                            color: r.cc.t.acc; opacity: 0.85
                        }
                    }
                }
            }
            Rectangle {
                anchors.fill: parent; anchors.margins: (!r.video && !r.compact) ? 28 : 0
                radius: r.video || r.compact ? r.cc.t.radiusTile * 0.7 : width / 2
                color: r.cc.t.tl
                RoundArt {
                    id: cover
                    anchors.fill: parent
                    source: r.art
                    radius: parent.radius
                    // la pochette tourne doucement pendant la lecture, comme un disque
                    RotationAnimation on rotation { running: r.playing && !r.compact; loops: Animation.Infinite; from: cover.rotation; to: cover.rotation + 360; duration: 24000 }
                }
                Icon { anchors.centerIn: parent; name: r.video ? "video" : "music"; size: 22; color: r.cc.t.mu; visible: !cover.ready }
            }
        }
        // infos
        Column {
            width: parent.width - (art.visible ? art.width + 12 : 0) - (r.compact ? ctlRow.width + 12 : 0)
            anchors.verticalCenter: parent.verticalCenter
            spacing: 5
            Row {
                visible: !r.compact
                spacing: 8
                Rectangle {
                    width: Math.min(r.width * 0.5, srcL.implicitWidth + 16); height: 18; radius: 9; color: r.cc.t.acc
                    Label { id: srcL; cc: r.cc; anchors.centerIn: parent; width: parent.width - 16; horizontalAlignment: Text.AlignHCenter; px: 10; bold: true; color: r.cc.t.af; text: r.cc.tr("Détecté : ", "Detected: ") + r.source }
                }
                // petit égaliseur à côté, comme sur la maquette
                Row {
                    visible: r.playing
                    anchors.bottom: parent.bottom; spacing: 2; height: 16
                    Repeater {
                        model: 6
                        delegate: Rectangle {
                            required property int index
                            readonly property real lv: audio.live ? Math.min(1, (audio.levels[index * 4] || 0) * 1.7) : 0.3 + 0.7 * Math.abs(Math.sin(ring.tick * (0.4 + index * 0.13) + index))
                            width: 3; radius: 1.5; height: Math.max(3, 16 * lv); anchors.bottom: parent.bottom
                            Behavior on height { NumberAnimation { duration: 90 } }
                            color: r.cc.t.acc
                        }
                    }
                }
            }
            Label { cc: r.cc; bold: true; px: 14; width: parent.width; text: r.has ? (r.p.trackTitle || r.cc.tr("Sans titre", "Untitled")) : "" }
            Label { visible: !r.compact; cc: r.cc; muted: true; px: 12; width: parent.width; text: r.has ? [r.p.trackArtist, r.p.trackAlbum].filter(x => x).join(" · ") : "" }
            Row {
                visible: !r.compact && r.len > 0
                spacing: 8; width: parent.width
                Label { cc: r.cc; muted: true; px: 11; text: r.mmss(r.pos) }
                Rectangle { width: parent.width - 80; height: 4; radius: 2; color: r.cc.t.track; anchors.verticalCenter: parent.verticalCenter
                    Rectangle { height: 4; radius: 2; color: r.cc.t.acc; width: parent.width * Math.min(1, r.pos / Math.max(1, r.len)) } }
                Label { cc: r.cc; muted: true; px: 11; text: r.mmss(r.len) }
            }
            Loader { active: !r.compact; sourceComponent: controls }
        }
        Loader { id: ctlRow; visible: r.compact; active: r.compact; sourceComponent: controls; anchors.verticalCenter: parent.verticalCenter }
    }
    Component {
        id: controls
        Row {
            spacing: 6
            IconButton { cc: r.cc; size: r.compact ? 30 : 32; round: true; icon: "left"; bg: "transparent"; tip: r.cc.tr("Précédent", "Previous"); onClicked: r.p.previous() }
            IconButton { cc: r.cc; size: r.compact ? 30 : 34; round: true; icon: r.playing ? "pause" : "playi"; active: true; tip: r.playing ? "Pause" : r.cc.tr("Lecture", "Play"); onClicked: r.p.togglePlaying() }
            IconButton { cc: r.cc; size: r.compact ? 30 : 32; round: true; icon: "right"; bg: "transparent"; tip: r.cc.tr("Suivant", "Next"); onClicked: r.p.next() }
        }
    }
}
