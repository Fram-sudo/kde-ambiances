// La pastille du milieu, vivante : l'heure au repos ; elle grandit pour la musique, le volume, une
// notification, un nouveau morceau, le minuteur. Quand on reste dessus : la musique en cours et le ciel du
// jour ; si rien ne joue, le ciel prend toute la pastille.
import QtQuick
import Quickshell
import QtQuick.Shapes
import Quickshell.Widgets
import Quickshell.Services.Notifications
import "../components"
import ".."

Glass {
    id: is
    property var bar
    property bool main: true                       // écran principal : lui seul montre les évènements
    readonly property var t: Theme.t
    readonly property alias hovered: hv.hovered
    readonly property bool playing: Media.playing
    readonly property bool out: y + height > 0     // rangée au-dessus de l'écran : rien ne bouge, donc rien à redessiner
    readonly property string rest: Pomo.on ? "timer" : Ramadan.pill ? "ram" : playing ? "music" : "idle"
    property string ev: ""                         // évènement en cours : vol | notif | track | pray | peek | hear
    readonly property string mode: ev || rest
    // tant qu'un évènement s'affiche, la pastille reste sortie (sauf pendant un jeu)
    readonly property bool wants: ev !== "" && !over
    readonly property bool over: ev === "peek" || ev === "hear"       // ouverte par la souris
    readonly property var sizes: ({ idle: [Math.max(200, hm.implicitWidth + dd.implicitWidth + md.width + 58), 46], music: [Math.max(290, hm.implicitWidth + dd.implicitWidth + md.width + 150), 46], timer: [270, 46], vol: [320, 46], notif: [440, acts.count ? 118 : 78], track: [400, 92], pray: [460, 96], maj: [430, 78], ram: [ramRow.implicitWidth + (playing ? 80 : 34), 46], peek: [500, 140], hear: [700, 140] })
    width: sizes[mode][0]; height: sizes[mode][1]
    radius: height > 50 ? Theme.t.radius : Theme.rp
    clip: true
    Behavior on width { NumberAnimation { duration: Motion.reduced ? 1 : 420; easing.type: Easing.OutBack; easing.overshoot: 0.9 } }
    Behavior on height { NumberAnimation { duration: Motion.reduced ? 1 : 420; easing.type: Easing.OutBack; easing.overshoot: 0.9 } }
    function show(k, ms) { if (!main) return; ev = k; back.interval = ms; back.restart() }
    Timer { id: back; interval: 1400; onTriggered: { if (is.ev === "notif" && (hv.hovered || (is.note && is.note.urgency === NotificationUrgency.Critical))) { restart(); return } if (is.ev === "pray" && Pray.playing) { interval = 1000; restart(); return } is.endNotif(); is.ev = ""; if (hv.hovered) peekT.restart() } }

    // ---- évènements
    property real lastVol: -1
    Connections { target: Audio
        function onVolumeChanged() { const v = Audio.volume; if (is.lastVol >= 0 && Math.abs(v - is.lastVol) > 0.004 && !ShellState.ccOpen && is.ev !== "notif") is.show("vol", 1400); is.lastVol = v }
        function onMutedChanged() { if (is.lastVol >= 0 && !ShellState.ccOpen && is.ev !== "notif") is.show("vol", 1400) } }
    readonly property string track: Media.player ? (Media.player.trackTitle || "") : ""
    property string lastTrack: ""
    onTrackChanged: trackT.restart()
    Timer { id: trackT; interval: 500; onTriggered: { if (is.track && is.lastTrack && is.track !== is.lastTrack && is.playing && !ShellState.ccOpen && is.ev !== "notif" && is.ev !== "hear") is.show("track", 3000); if (is.track) is.lastTrack = is.track } }
    // rappel de prière : il laisse passer une notification en cours, revient après, et reste tant que l'adhan joue
    property real prayUntil: 0
    property bool prayWait: false
    Connections { target: Pray; enabled: is.main; function onRemind() { if (is.ev === "notif") is.prayWait = true; else is.showPray() } }
    function showPray() { prayWait = false; prayUntil = Date.now() + 8500; show("pray", 9000) }
    Connections { target: Upd; enabled: is.main; function onNotice() { if (is.ev) return; is.show("maj", 9000); Upd.shown() } }
    function prayBack() { if (ev) return; if (prayWait) showPray(); else if (Pray.playing || Date.now() < prayUntil) show("pray", Math.max(3000, prayUntil - Date.now())) }
    onEvChanged: if (!ev && main) Qt.callLater(prayBack)
    property var note: null
    function press(a) { Notifs.follow({}, true, true); a.invoke(); endNotif(); ev = "" }     // ici et pas dans le bouton : il disparaît dès le clic
    function endNotif() { if (note) { const n = note; note = null; Notifs.dismissPopup(n) } }
    readonly property var lastPopup: Config.notifPlace === "coin" ? null : Notifs.popups[Notifs.popups.length - 1] || null
    onLastPopupChanged: if (lastPopup && main) { note = lastPopup; show("notif", Math.max(2, Config.notifTime) * 1000) } else if (!lastPopup && ev === "notif") { note = null; ev = "" }

    HoverHandler { id: hv; onHoveredChanged: if (hovered) peekT.restart(); else { peekT.stop(); if (is.over) is.ev = "" } }
    Timer { id: peekT; interval: 280; onTriggered: if (!is.ev && !ShellState.ccOpen) is.ev = is.playing ? "hear" : "peek" }
    Connections { target: ShellState; function onCcOpenChanged() { peekT.stop(); if (is.over) is.ev = "" } }

    MouseArea {
        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: (m) => {
            if (is.ev === "notif" && is.note) {
                if (m.button === Qt.LeftButton) Notifs.open(is.note)      // clic droit : juste la ranger
                is.endNotif(); is.ev = ""; return
            }
            if (is.ev === "pray") { Pray.stop(); is.prayUntil = 0; back.stop(); is.ev = ""; return }
            if (is.ev === "maj") { back.stop(); is.ev = ""; if (m.button === Qt.LeftButton) ShellState.openSettings("maj"); return }
            peekT.stop(); is.ev = ""
            if (m.button === Qt.MiddleButton) { if (Media.player) Media.player.togglePlaying(); return }
            is.bar.closePanels(); ShellState.toggleCC(m.button === Qt.RightButton ? "agenda" : undefined)
        }
        onWheel: (w) => is.bar.stepVolume(w.angleDelta.y)
    }
    property date now: new Date()
    Timer { interval: 1000; running: true; repeat: true; onTriggered: is.now = new Date() }
    readonly property string hhmm: Qt.formatTime(now, Config.use12h ? "h:mm AP" : "HH:mm")
    readonly property var loc: Qt.locale(Config.fr ? "fr_FR" : "en_GB")
    AudioLevels { id: audio; enabled: is.main && is.playing && is.visible && is.out }

    component Txt: Text { color: is.t.tx; font.family: is.t.fontBody; font.pixelSize: 14; elide: Text.ElideRight; maximumLineCount: 1; textFormat: Text.PlainText }
    component Eq: Row {   // cinq petites barres qui suivent le son
        spacing: 2.4; height: 17
        Repeater { model: 5
            delegate: Rectangle { required property int index
                property real fake: 0.4
                Glide { id: g; target: audio.live && audio.levels.length ? Math.min(1, (audio.levels[[1, 7, 15, 25, 36][index]] || 0) * 1.35) : parent.fake; up: audio.live ? 28 : 7; down: audio.live ? 9 : 5 }
                Timer { interval: [790, 530, 310, 620, 450][index]; repeat: true; running: is.playing && is.visible && is.out && !audio.live; onTriggered: parent.fake = 0.15 + Math.random() * 0.85 }
                width: 3.2; radius: 1.6; height: 3 + 14 * g.value; anchors.bottom: parent.bottom; color: is.t.at } }
    }
    component View: Item {   // un état : il apparaît en fondu, légèrement agrandi
        property string k
        property bool zoom: true         // faux quand la vue a son propre fond : agrandie, elle laisserait voir la pastille autour
        readonly property bool on: is.mode === k
        anchors.fill: parent; opacity: on ? 1 : 0; scale: on || !zoom ? 1 : 0.95; visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: on ? 220 : 110 } }
        Behavior on scale { NumberAnimation { duration: Motion.normal; easing.type: Easing.OutCubic } }
    }

    // ---- repos et musique : même heure, même date
    Item {
        anchors.fill: parent; readonly property bool on: is.mode === "idle" || is.mode === "music"
        opacity: on ? 1 : 0; visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: 180 } }
        RoundArt { id: art; visible: is.mode === "music"; x: 9; width: 30; height: 30; radius: 9; anchors.verticalCenter: parent.verticalCenter; source: Media.player ? String(Media.player.trackArtUrl || "") : ""
            Rectangle { anchors.fill: parent; z: -1; color: is.t.soft }
            Icon { anchors.centerIn: parent; visible: !art.ready; name: "music"; size: 15; color: is.t.at } }
        Row {
            spacing: 11; anchors.verticalCenter: parent.verticalCenter
            x: is.mode === "music" ? 51 : (parent.width - width) / 2
            Txt { id: hm; text: is.hhmm; font.pixelSize: 15; font.weight: Font.ExtraBold; font.features: ({ "tnum": 1 }); anchors.verticalCenter: parent.verticalCenter }
            Txt { id: dd; text: is.now.toLocaleDateString(is.loc, "ddd d MMM"); color: is.t.mu; anchors.verticalCenter: parent.verticalCenter }
            Rectangle { id: md; visible: ShellState.mode !== "normal"; anchors.verticalCenter: parent.verticalCenter; width: visible ? ml.implicitWidth + 16 : 0; height: 22; radius: 11; color: is.t.soft
                Text { id: ml; anchors.centerIn: parent; color: is.t.at; font.family: is.t.fontBody; font.pixelSize: 11; font.weight: Font.ExtraBold
                    text: ({ jeu: Config.tr("Jeu", "Game"), video: Config.tr("Vidéo", "Video"), travail: Config.tr("Travail", "Work"), custom: "Custom" })[ShellState.mode] || ShellState.mode } }
        }
        Eq { visible: is.mode === "music"; anchors.right: parent.right; anchors.rightMargin: 18; anchors.verticalCenter: parent.verticalCenter }
    }
    View { k: "timer"
        Icon { x: 17; anchors.verticalCenter: parent.verticalCenter; name: "timer"; size: 18; color: is.t.at }
        Txt { x: 46; anchors.verticalCenter: parent.verticalCenter; text: is.hhmm; font.pixelSize: 15; font.weight: Font.ExtraBold }
        Txt { anchors.right: parent.right; anchors.rightMargin: 18; anchors.verticalCenter: parent.verticalCenter; text: Pomo.text; color: is.t.at; font.pixelSize: 15; font.weight: Font.ExtraBold; font.features: ({ "tnum": 1 }) } }
    View { k: "vol"
        Icon { x: 17; anchors.verticalCenter: parent.verticalCenter; name: Audio.muted ? "volx" : "vol"; size: 19; color: is.t.tx }
        Rectangle { x: 50; width: parent.width - 50 - 72; height: 7; radius: 3.5; color: is.t.track; anchors.verticalCenter: parent.verticalCenter
            Rectangle { height: 7; radius: 3.5; color: Theme.acc; opacity: Audio.muted ? 0.35 : 1; width: parent.width * Math.min(1, Audio.volume); Behavior on width { NumberAnimation { duration: 90 } } } }
        Txt { anchors.right: parent.right; anchors.rightMargin: 18; anchors.verticalCenter: parent.verticalCenter; text: Math.round(Audio.volume * 100) + " %"; font.weight: Font.ExtraBold; font.features: ({ "tnum": 1 }) } }
    View { k: "ram"      // ramadan : le temps jusqu'à l'iftar, ou avant la fin du suhoor
        readonly property var r: Ramadan.now
        id: ramV
        property var keep: null; onRChanged: if (r) keep = r
        Row { id: ramRow; x: 17; anchors.verticalCenter: parent.verticalCenter; spacing: 11
            Txt { text: is.hhmm; font.pixelSize: 15; font.weight: Font.ExtraBold; font.features: ({ "tnum": 1 }); anchors.verticalCenter: parent.verticalCenter }
            Item { width: 30; height: 30; anchors.verticalCenter: parent.verticalCenter
                Shape { anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
                    ShapePath { strokeColor: is.t.track; strokeWidth: 2.6; fillColor: "transparent"; PathAngleArc { centerX: 15; centerY: 15; radiusX: 13; radiusY: 13; startAngle: 0; sweepAngle: 360 } }
                    ShapePath { strokeColor: Theme.acc; strokeWidth: 2.6; fillColor: "transparent"; capStyle: ShapePath.RoundCap; PathAngleArc { centerX: 15; centerY: 15; radiusX: 13; radiusY: 13; startAngle: -90; sweepAngle: Math.max(1, 360 * (ramV.keep ? ramV.keep.p : 0)) } } }
                Icon { anchors.centerIn: parent; name: "crescent"; size: 14; color: is.t.at } }
            Txt { text: ramV.keep && ramV.keep.k === "suh" ? Config.tr("Fin du suhoor", "Suhoor ends") : "Iftar"; color: is.t.mu; anchors.verticalCenter: parent.verticalCenter }
            Txt { text: ramV.keep ? Ramadan.until(ramV.keep.at - is.now.getTime()) : ""; font.pixelSize: 15; font.weight: Font.ExtraBold; font.features: ({ "tnum": 1 }); anchors.verticalCenter: parent.verticalCenter } }
        Eq { visible: is.playing; anchors.right: parent.right; anchors.rightMargin: 18; anchors.verticalCenter: parent.verticalCenter } }
    View { k: "maj"      // une nouvelle version, ou la fin d'une installation
        readonly property var n: Upd.note || ({ k: "new", v: "" })
        Rectangle { x: 16; width: 42; height: 42; radius: 21; color: is.t.soft; anchors.verticalCenter: parent.verticalCenter
            Icon { anchors.centerIn: parent; name: parent.parent.n.k === "new" ? "up" : parent.parent.n.k === "ok" ? "check" : "undo"; size: 20; color: is.t.at } }
        Column { x: 72; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 90; spacing: 3
            Txt { width: parent.width; font.pixelSize: 15; font.weight: Font.Bold; text: { const n = parent.parent.n
                return n.k === "new" ? Config.tr("Ambiances " + n.v + " est prête", "Ambiances " + n.v + " is ready") : n.k === "ok" ? Config.tr("Ambiances " + n.v + " est installée", "Ambiances " + n.v + " is installed")
                    : n.k === "back" ? Config.tr("Tu es revenu en " + n.v, "You're back on " + n.v) : n.k === "fail" ? Config.tr("La " + n.old + " n'a pas démarré", n.old + " didn't start") : Config.tr("L'installation n'a pas abouti", "The installation didn't finish") } }
            Txt { width: parent.width; font.pixelSize: 13; color: is.t.mu; text: { const n = parent.parent.n
                return n.k === "new" ? Config.tr("Clique pour voir ce qui change", "Click to see what's new") : n.k === "ok" ? Config.tr("Tout est à sa place", "Everything is in place")
                    : n.k === "back" ? Config.tr("Tes réglages n'ont pas bougé", "Your settings are untouched") : n.k === "fail" ? Config.tr("La " + n.v + " est de retour, tes réglages n'ont pas bougé", n.v + " is back, your settings are untouched") : Config.tr("Clique pour voir pourquoi", "Click to see why") } } } }
    View { k: "track"
        RoundArt { id: art2; x: 13; width: 66; height: 66; radius: 14; anchors.verticalCenter: parent.verticalCenter; source: art.source
            Icon { anchors.centerIn: parent; visible: !art2.ready; name: "music"; size: 26; color: is.t.at } }
        Column { x: 93; width: parent.width - 93 - 56; anchors.verticalCenter: parent.verticalCenter; spacing: 3
            Txt { width: parent.width; text: is.track; font.pixelSize: 15; font.weight: Font.Bold }
            Txt { width: parent.width; text: Media.player ? (Media.player.trackArtist || Media.player.identity || "") : ""; font.pixelSize: 13; color: is.t.mu } }
        Eq { anchors.right: parent.right; anchors.rightMargin: 20; anchors.verticalCenter: parent.verticalCenter } }
    View { k: "notif"
        AppBadge { x: 16; y: 17; size: 42; icon: is.note ? Notifs.appIconFor(is.note) : ""; image: is.note ? (is.note.image || "") : ""; bg: is.t.surf; fallback: is.t.at; ring: is.t.bg }
        Column { x: 72; y: acts.count ? 17 : (parent.height - height) / 2; width: parent.width - 90; spacing: 3
            Txt { width: parent.width; text: is.note ? (is.note.summary || is.note.appName) : ""; font.pixelSize: 15; font.weight: Font.Bold }
            Txt { width: parent.width; text: is.note ? String(is.note.body || "").replace(/<[^>]*>/g, "").replace(/\s*\n\s*/g, " ").trim() : ""; font.pixelSize: 13; color: is.t.mu }
            Row { spacing: 8; topPadding: 6; visible: acts.count > 0
                Repeater { id: acts; model: is.note ? (is.note.actions || []).filter(a => a.identifier !== "default").slice(0, 3) : []
                    delegate: Rectangle { required property var modelData; width: at.implicitWidth + 24; height: 28; radius: 14; color: am.containsMouse ? Theme.acc : is.t.surf
                        Txt { id: at; anchors.centerIn: parent; text: modelData.text; font.pixelSize: 12; font.weight: Font.Bold; color: am.containsMouse ? is.t.af : is.t.tx }
                        MouseArea { id: am; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: is.press(modelData) } } } } } }
    // ---- survol pendant la musique : pochette, morceau, avancement qui ondule, animation, ciel du jour
    Pulse { id: beat; running: hear.visible || prayV.visible || peekV.visible; playing: is.playing; live: audio.live; levels: audio.levels }
    property real pos: 0
    readonly property real len: Media.player && Media.player.lengthSupported ? Media.player.length : 0
    function readPos() { const p = Media.player; if (!p || !p.positionSupported) { pos = 0; return } p.positionChanged(); pos = p.position }     // les lecteurs ne l'envoient pas : on la relit
    Timer { interval: 1000; repeat: true; triggeredOnStart: true; running: hear.visible; onTriggered: is.readPos() }
    Connections { target: beat; function onFrame() { if (is.playing && is.len > 0) is.pos = Math.min(is.len, is.pos + beat.dt) } }
    function mmss(s) { s = Math.max(0, Math.floor(s)); const h = Math.floor(s / 3600), m = Math.floor(s / 60) % 60; return (h ? h + ":" + String(m).padStart(2, "0") : m) + ":" + String(s % 60).padStart(2, "0") }
    View { id: hear; k: "hear"
        CoverTint { id: tint; source: hear.visible ? art.source : "" }
        ClippingRectangle { x: (is.width - width) / 2; width: is.sizes.hear[0]; height: is.sizes.hear[1]; radius: is.radius; color: "transparent"
            MusicFx { anchors.fill: parent; pulse: beat; mode: Config.hearFx; cols: tint.cols; cx: 126; r: 47; on: hear.visible } }
        Item { x: (is.width - width) / 2; width: is.sizes.hear[0]; height: is.sizes.hear[1]
            RoundArt { id: art3; x: 19; y: 19; width: 102; height: 102; radius: 15; source: art.source; scale: 1 + beat.kick * 0.035
                Rectangle { anchors.fill: parent; z: -1; color: is.t.soft }
                Icon { anchors.centerIn: parent; visible: !art3.ready; name: "music"; size: 38; color: is.t.at } }
            Column { x: Config.hearFx === "vinyle" ? 185 : 141; width: 466 - x; anchors.verticalCenter: parent.verticalCenter; spacing: 3
                Behavior on x { NumberAnimation { duration: Motion.normal; easing.type: Easing.OutCubic } }
                Txt { width: parent.width; text: is.track || (Media.player ? Media.player.identity : ""); font.pixelSize: 19; font.weight: Font.Bold }
                Txt { width: parent.width; visible: text !== ""; text: Media.player ? (Media.player.trackArtist || (is.track ? Media.player.identity : "") || "") : ""; font.pixelSize: 14; opacity: 0.82 }
                Item { width: parent.width; height: 32
                    Txt { id: p0; visible: is.len > 0; anchors.verticalCenter: wb.verticalCenter; text: is.mmss(is.pos); font.pixelSize: 12; font.weight: Font.DemiBold; font.features: ({ "tnum": 1 }) }
                    WaveBar { id: wb; x: is.len > 0 ? p1.width + 10 : -8; y: 6; width: parent.width - x - (is.len > 0 ? p1.width + 10 : 0); pulse: beat; on: hear.visible; color: is.t.tx; value: is.len > 0 ? is.pos / is.len : -1 }
                    Txt { id: p1; visible: is.len > 0; anchors.right: parent.right; anchors.verticalCenter: wb.verticalCenter; text: is.mmss(is.len); font.pixelSize: 12; font.weight: Font.DemiBold; font.features: ({ "tnum": 1 }) } } }
            ClippingRectangle { x: 484; y: 16; width: 200; height: 108; radius: 16; color: "transparent"
                SkyScene { anchors.fill: parent; pulse: beat; on: hear.visible }
                Text { x: 14; anchors.bottom: parent.bottom; anchors.bottomMargin: 28; text: is.hhmm; color: "white"; style: Text.Raised; styleColor: "#50000000"; font.family: is.t.fontDisplay; font.pixelSize: Config.use12h ? 32 : 42; font.weight: Font.Bold }
                Txt { x: 15; anchors.bottom: parent.bottom; anchors.bottomMargin: 10; color: "white"; text: is.now.toLocaleDateString(is.loc, "ddd d MMM"); font.weight: Font.Bold }
                Txt { anchors.right: parent.right; anchors.rightMargin: 14; anchors.bottom: parent.bottom; anchors.bottomMargin: 10; color: "white"; text: Info.cur ? Info.cur.t + " °C" : ""; font.weight: Font.Bold } }
        } }
    // ---- rappel de prière : le ciel de l'heure de la prière, son nom, l'heure
    View { id: prayV; k: "pray"; zoom: false
        readonly property var n: Pray.note
        ClippingRectangle { anchors.fill: parent; radius: is.radius; color: "transparent"
            SkyScene { anchors.fill: parent; pulse: beat; on: prayV.visible; hour: prayV.n ? prayV.n.hour : 12; rise: Pray.day ? Pray.day.sun : 0; set: Pray.day ? Pray.day.t[3] : 0; want: Pray.auto ? Info.scene : [0.25, 0, 0, 0, 0, 0.05] } }
        Rectangle { id: pic; x: 18; width: 56; height: 56; radius: 28; anchors.verticalCenter: parent.verticalCenter; color: "#38ffffff"; border.width: 1; border.color: "#59ffffff"
            Rectangle { id: halo; anchors.fill: parent; radius: 28; color: "transparent"; border.width: 2; border.color: "#b3ffffff"; opacity: 0
                ParallelAnimation { running: prayV.on && !Motion.reduced; loops: 3
                    NumberAnimation { target: halo; property: "scale"; from: 1; to: 1.8; duration: 2200; easing.type: Easing.OutCubic }
                    NumberAnimation { target: halo; property: "opacity"; from: 0.9; to: 0; duration: 2200 } } }
            Icon { anchors.centerIn: parent; name: prayV.n && prayV.n.ram ? "crescent" : "mosque"; size: 29; color: "white" } }
        Column { x: 89; anchors.verticalCenter: parent.verticalCenter; width: parent.width - x - pt.width - 36; spacing: 2
            Txt { width: parent.width; color: "white"; style: Text.Raised; styleColor: "#50000000"; font.pixelSize: 20; font.weight: Font.ExtraBold; text: !prayV.n ? "" : prayV.n.name + (prayV.n.before && !prayV.n.ram ? Config.tr(" dans ", " in ") + prayV.n.before + " min" : "") }
            Txt { width: parent.width; color: "white"; style: Text.Raised; styleColor: "#50000000"; font.weight: Font.DemiBold; text: !prayV.n ? "" : Pray.playing ? Config.tr("Clique pour couper l'adhan", "Click to stop the adhan") : prayV.n.sub ? prayV.n.sub : prayV.n.before ? Config.tr("À ", "At ") + prayV.n.time + ", " + prayV.n.city : prayV.n.till ? prayV.n.till : Config.tr("C'est l'heure, à ", "It's time, in ") + prayV.n.city } }
        Text { id: pt; anchors.right: parent.right; anchors.rightMargin: 21; anchors.verticalCenter: parent.verticalCenter; color: "white"; style: Text.Raised; styleColor: "#50000000"; text: prayV.n ? prayV.n.time : ""; font.family: is.t.fontDisplay; font.pixelSize: Config.use12h ? 24 : 33; font.weight: Font.Bold } }
    // ---- survol sans musique : le ciel du jour prend toute la pastille
    View { id: peekV; k: "peek"; zoom: false
        component Sky: Txt { color: "white"; style: Text.Raised; styleColor: "#50000000"; font.weight: Font.DemiBold }
        ClippingRectangle { anchors.fill: parent; radius: is.radius; color: "transparent"
            SkyScene { width: is.sizes.peek[0]; height: is.sizes.peek[1]; anchors.centerIn: parent; q: 13; pulse: beat; on: peekV.visible
                scale: Math.max(1, is.width / width, is.height / height) } }     // la pastille dépasse un peu sa taille avant de se poser : le ciel suit
        Item { x: (is.width - width) / 2; width: is.sizes.peek[0]; height: is.sizes.peek[1]
            Column { x: 22; anchors.bottom: parent.bottom; anchors.bottomMargin: 14; width: parent.width * 0.52; spacing: 0
                Text { text: is.hhmm; color: "white"; style: Text.Raised; styleColor: "#50000000"; font.family: is.t.fontDisplay; font.pixelSize: Config.use12h ? 42 : 54; font.weight: Font.Bold }
                Sky { width: parent.width; font.pixelSize: 15; font.weight: Font.Bold; text: { const s = is.now.toLocaleDateString(is.loc, "dddd d MMMM"); return s.charAt(0).toUpperCase() + s.slice(1) } } }
            Column { anchors.right: parent.right; anchors.rightMargin: 22; anchors.bottom: parent.bottom; anchors.bottomMargin: 14; width: parent.width * 0.4; spacing: 2
                Sky { visible: !!Info.cur; width: parent.width; horizontalAlignment: Text.AlignRight; font.pixelSize: 26; font.weight: Font.Bold; text: Info.cur ? Info.cur.t + " °C" : "" }
                Sky { visible: !!Info.cur; width: parent.width; horizontalAlignment: Text.AlignRight; text: Info.cur ? Info.city + ", " + Info.sky(Info.cur.code) : "" }
                Sky { visible: !!Info.next; width: parent.width; horizontalAlignment: Text.AlignRight; font.pixelSize: 13; text: Info.next ? Info.when(Info.next) + " : " + Info.next.title : "" } } }
    }
}
