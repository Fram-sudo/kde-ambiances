// Petit panneau qui s'ouvre sous un bouton des pastilles (clic gauche) : Wi-Fi, son, média,
// notifications. Le clic droit du bouton ouvre les réglages KDE correspondants, la molette règle.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Widgets
import "../components"
import ".."

PopupWindow {
    id: pp
    property string kind: ""
    color: "transparent"
    implicitWidth: 316
    implicitHeight: Math.max(60, box.implicitHeight + 8)
    grabFocus: true
    visible: false
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    anchor.margins.top: 10

    readonly property var t: Theme.t
    readonly property var ctx: ({ t: Object.assign({}, Theme.t, { acc: Theme.acc }) })   // pour Slider et Switch
    readonly property var tr: Config.tr

    // ouverture un instant après le clic : l'infobulle doit avoir disparu (sinon Wayland refuse le panneau)
    property Item pendItem: null
    property string pendKind: ""
    function openFor(item, k) {
        if (visible && kind === k && anchor.item === item) { visible = false; return }
        pendItem = item; pendKind = k
        if (visible) visible = false
        openT.restart()
    }
    Timer {
        id: openT; interval: 70
        onTriggered: {
            const k = pp.pendKind
            pp.anchor.item = pp.pendItem
            pp.kind = k
            pp.visible = true
            pop.restart()
            if (k === "wifi") { wifiScan.running = true; wifiProc.running = true }
            if (k === "notifs") Notifs.markRead()
        }
    }
    function close() { openT.stop(); visible = false }

    // ------------------------------------------------------------------ Wi-Fi (nmcli via le helper)
    property var wifi: ({ on: false, wired: false, networks: [] })
    property string askSsid: ""      // réseau protégé jamais utilisé : on demande le mot de passe ici
    property string busySsid: ""
    function helper(args) { return ["sh", "-c", ShellState.bin + "ambiance-helper " + args] }
    function q(s) { return "'" + String(s).replace(/'/g, "'\\''") + "'" }
    Process { id: wifiProc; command: pp.helper("wifi")
        stdout: StdioCollector { onStreamFinished: { try { pp.wifi = JSON.parse(text) } catch (e) {} } } }
    Process { id: wifiScan; command: ["sh", "-c", "nmcli dev wifi rescan >/dev/null 2>&1; sleep 3"]; onExited: wifiProc.running = true }
    Timer { interval: 5000; repeat: true; running: pp.visible && pp.kind === "wifi"; onTriggered: wifiProc.running = true }
    Process { id: wifiAct
        stdout: StdioCollector { onStreamFinished: {
            let ok = false; try { ok = !!JSON.parse(text).ok } catch (e) {}
            if (pp.busySsid && !ok) ShellState.quiet("notify-send -a Wi-Fi -i network-wireless " + pp.q(pp.tr("Connexion impossible à ", "Couldn't connect to ") + pp.busySsid) + " " + pp.q(pp.tr("Mot de passe incorrect ou réseau trop faible", "Wrong password or weak signal")))
            pp.busySsid = ""; wifiProc.running = true } } }
    function wifiDo(args, ssid) { busySsid = ssid || ""; wifiAct.command = helper(args); wifiAct.running = true }
    function joinWifi(n) {
        if (n.active) return
        if (n.secure && !n.known) { askSsid = n.ssid; return }
        wifiDo("wifi-connect " + q(n.ssid), n.ssid)
    }

    // ------------------------------------------------------------------ dessin
    component Head: Item {
        property string title
        property alias extra: slot.data
        width: parent.width; height: 30
        Text { anchors.verticalCenter: parent.verticalCenter; text: parent.title; color: pp.t.tx
            font.family: pp.t.fontDisplay; font.pixelSize: 15; font.weight: Font.ExtraBold }
        Item { id: slot; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; width: childrenRect.width; height: childrenRect.height }
    }
    component Line: Rectangle {
        id: ln
        property string icon: ""
        property string text: ""
        property string side: ""
        property bool on: false
        property bool dim: false
        signal clicked()
        width: parent.width; height: 34; radius: 10
        color: lma.containsMouse ? pp.t.track : "transparent"
        opacity: dim ? 0.55 : 1
        Row { x: 10; anchors.verticalCenter: parent.verticalCenter; spacing: 10
            Icon { visible: ln.icon !== ""; name: ln.icon; size: 15; color: ln.on ? Theme.acc : pp.t.mu; anchors.verticalCenter: parent.verticalCenter }
            Text { text: ln.text; width: ln.width - 90; elide: Text.ElideRight; color: pp.t.tx; anchors.verticalCenter: parent.verticalCenter
                font.family: pp.t.fontBody; font.pixelSize: 13; font.weight: ln.on ? Font.Bold : Font.Normal } }
        Row { anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter; spacing: 6
            Text { text: ln.side; color: pp.t.mu; font.family: pp.t.fontBody; font.pixelSize: 11; anchors.verticalCenter: parent.verticalCenter }
            Icon { visible: ln.on; name: "check"; size: 14; color: Theme.acc; anchors.verticalCenter: parent.verticalCenter } }
        MouseArea { id: lma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ln.clicked() }
    }
    component Link: Text {
        property string cmd: ""
        color: Theme.acc; font.family: pp.t.fontBody; font.pixelSize: 12; font.weight: Font.Bold
        MouseArea { anchors.fill: parent; anchors.margins: -4; cursorShape: Qt.PointingHandCursor; onClicked: { if (!parent.cmd) return; pp.close(); if (parent.cmd.startsWith("cc:")) ShellState.toggleCC(parent.cmd.slice(3)); else ShellState.openCmd(parent.cmd) } }
    }
    component Sep: Rectangle { width: parent.width; height: 1; color: pp.t.bd; opacity: 0.6 }

    Rectangle {
        id: box
        x: 4; y: 4
        width: pp.implicitWidth - 8
        implicitHeight: col.implicitHeight + 24
        height: implicitHeight
        radius: Math.min(pp.t.radius, 18)
        color: Theme.solid
        transformOrigin: Item.Top
        Column {
            id: col
            x: 12; y: 12
            width: box.width - 24
            spacing: 8
            Loader {
                width: parent.width
                sourceComponent: ({ wifi: wifiC, sound: soundC, media: mediaC, notifs: notifC, desktop: deskC })[pp.kind] || null
            }
        }
    }
    ParallelAnimation { id: pop
        NumberAnimation { target: box; property: "opacity"; from: 0; to: 1; duration: Motion.fast }
        NumberAnimation { target: box; property: "scale"; from: 0.96; to: 1; duration: Motion.fast; easing.type: Easing.OutCubic } }

    // ------------------------------------------------------------------ un bureau virtuel : renommer, supprimer
    property var desk: null
    Component { id: deskC
        Column {
            spacing: 8
            Head { title: pp.tr("Bureau ", "Desktop ") + (Bridge.desktops.findIndex(d => pp.desk && d.id === pp.desk.id) + 1) }
            Rectangle {
                width: parent.width; height: 34; radius: 10; color: pp.t.track
                TextInput {
                    id: dn
                    anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12
                    verticalAlignment: TextInput.AlignVCenter; clip: true; selectByMouse: true; selectionColor: Theme.acc; selectedTextColor: pp.t.af
                    color: pp.t.tx; font.family: pp.t.fontBody; font.pixelSize: 13
                    text: pp.desk ? pp.desk.name : ""
                    Component.onCompleted: { forceActiveFocus(); selectAll() }
                    onAccepted: { if (pp.desk && text.trim()) Bridge.renameDesktop(pp.desk.id, text.trim()); pp.close() }
                    Keys.onEscapePressed: pp.close()
                }
            }
            Text { text: pp.tr("Entrée pour renommer", "Enter to rename"); color: pp.t.mu; font.family: pp.t.fontBody; font.pixelSize: 11 }
            Sep {}
            Row { spacing: 16
                Link { visible: Bridge.desktops.length > 1; text: pp.tr("Supprimer ce bureau", "Delete this desktop")
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { if (pp.desk) Bridge.removeDesktop(pp.desk.id); pp.close() } } }
                Link { text: pp.tr("Réglages des bureaux…", "Desktop settings…"); cmd: "systemsettings kcm_kwin_virtualdesktops" } }
        }
    }

    // ------------------------------------------------------------------ Wi-Fi
    Component { id: wifiC
        Column {
            spacing: 6
            Head { title: "Wi-Fi"; extra: Switch { cc: pp.ctx; checked: pp.wifi.on; onToggled: (on) => pp.wifiDo("wifi-set " + (on ? "on" : "off")) } }
            Text { visible: pp.wifi.wired; text: pp.tr("Câble réseau branché", "Wired network connected"); color: pp.t.mu; font.family: pp.t.fontBody; font.pixelSize: 12 }
            Text { visible: pp.wifi.on && !pp.wifi.networks.length; text: pp.tr("Recherche des réseaux…", "Looking for networks…"); color: pp.t.mu; font.family: pp.t.fontBody; font.pixelSize: 12 }
            Repeater {
                model: pp.wifi.on ? pp.wifi.networks.slice(0, 8) : []
                delegate: Column {
                    required property var modelData
                    width: parent.width
                    Line { icon: modelData.secure ? "lock" : "wifi"; text: modelData.ssid; on: modelData.active
                        side: pp.busySsid === modelData.ssid ? pp.tr("connexion…", "connecting…") : (modelData.active ? "" : modelData.signal + " %")
                        onClicked: pp.joinWifi(modelData) }
                    Rectangle {   // mot de passe, sur place
                        visible: pp.askSsid === modelData.ssid
                        width: parent.width; height: visible ? 34 : 0; radius: 10
                        color: pp.t.track
                        TextInput {
                            id: pw
                            anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12
                            verticalAlignment: TextInput.AlignVCenter
                            echoMode: TextInput.Password; color: pp.t.tx; font.family: pp.t.fontBody; font.pixelSize: 13
                            focus: parent.visible
                            onVisibleChanged: if (visible) { text = ""; forceActiveFocus() }
                            onAccepted: { pp.askSsid = ""; pp.wifiDo("wifi-connect " + pp.q(modelData.ssid) + " " + pp.q(text), modelData.ssid) }
                            Keys.onEscapePressed: pp.askSsid = ""
                            Text { visible: !parent.text; anchors.verticalCenter: parent.verticalCenter; text: pp.tr("Mot de passe, puis Entrée", "Password, then Enter"); color: pp.t.mu; font: parent.font }
                        }
                    }
                }
            }
            Sep {}
            Row { spacing: 16
                Link { visible: pp.wifi.networks.some(n => n.active); text: pp.tr("Se déconnecter", "Disconnect")
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: pp.wifiDo("wifi-disconnect") } }
                Link { text: pp.tr("Réglages réseau…", "Network settings…"); cmd: "systemsettings kcm_networkmanagement" } }
        }
    }

    // ------------------------------------------------------------------ son
    PwObjectTracker { objects: Audio.sinks.concat(Audio.sink ? [Audio.sink] : []) }
    Component { id: soundC
        Column {
            spacing: 8
            Head { title: pp.tr("Son", "Sound")
                extra: Text { text: Math.round(Audio.volume * 100) + " %"; color: pp.t.mu; font.family: pp.t.fontBody; font.pixelSize: 13; font.weight: Font.Bold } }
            Row { width: parent.width; spacing: 10
                Rectangle { width: 30; height: 30; radius: 15; color: Audio.muted ? Theme.acc : pp.t.track
                    Icon { anchors.centerIn: parent; name: Audio.muted ? "volx" : "vol"; size: 15; color: Audio.muted ? pp.t.af : pp.t.tx }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Audio.toggleMute() } }
                Slider { cc: pp.ctx; width: parent.width - 40; anchors.verticalCenter: parent.verticalCenter
                    value: Math.round(Audio.volume * 100); onMoved: (v) => Audio.setVolume(v / 100) } }
            Text { text: pp.tr("Sortie", "Output"); color: pp.t.mu; font.family: pp.t.fontBody; font.pixelSize: 11; font.weight: Font.Bold }
            Repeater {
                model: Audio.sinks
                delegate: Line {
                    required property var modelData
                    icon: Audio.deviceIcon(modelData); text: Audio.prettyName(modelData); side: Audio.kindText(modelData)
                    on: Audio.sink === modelData
                    onClicked: Audio.setDefaultSink(modelData)
                }
            }
            Sep {}
            Row { spacing: 16
                Link { text: pp.tr("Mixeur", "Mixer"); cmd: "cc:audio" }
                Link { text: pp.tr("Réglages du son…", "Sound settings…"); cmd: "systemsettings kcm_pulseaudio" } }
        }
    }

    // ------------------------------------------------------------------ média
    Component { id: mediaC
        Column {
            spacing: 10
            Row { width: parent.width; spacing: 12
                RoundArt { width: 56; height: 56; radius: 12; source: Media.player ? String(Media.player.trackArtUrl || "") : "" }
                Column { width: parent.width - 68; anchors.verticalCenter: parent.verticalCenter; spacing: 2
                    Text { width: parent.width; elide: Text.ElideRight; text: Media.player ? (Media.player.trackTitle || Media.player.identity) : ""
                        color: pp.t.tx; font.family: pp.t.fontBody; font.pixelSize: 14; font.weight: Font.Bold }
                    Text { width: parent.width; elide: Text.ElideRight; text: Media.player ? (Media.player.trackArtist || Media.player.identity || "") : ""
                        color: pp.t.mu; font.family: pp.t.fontBody; font.pixelSize: 12 } } }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter; spacing: 14
                Repeater {
                    model: [{ i: "left", f: "prev" }, { i: "play", f: "toggle" }, { i: "right", f: "next" }]
                    delegate: Rectangle {
                        required property var modelData
                        readonly property var p: Media.player
                        readonly property bool main: modelData.f === "toggle"
                        width: main ? 44 : 36; height: width; radius: width / 2
                        anchors.verticalCenter: parent.verticalCenter
                        color: main ? Theme.acc : (bma.containsMouse ? pp.t.track : "transparent")
                        Icon { anchors.centerIn: parent; size: main ? 18 : 16; color: main ? pp.t.af : pp.t.tx
                            name: main ? (p && p.isPlaying ? "pause" : "playi") : modelData.i }
                        MouseArea { id: bma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: { if (!p) return; if (modelData.f === "prev") p.previous(); else if (modelData.f === "next") p.next(); else p.togglePlaying() } }
                    }
                }
            }
            Sep {}
            Row { spacing: 16
                Link { text: pp.tr("Ouvrir le lecteur", "Open player")
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { pp.close(); if (Media.player && Media.player.canRaise) Media.player.raise() } } }
                Link { text: pp.tr("Centre de contrôle", "Control centre"); cmd: "cc:home" } }
        }
    }

    // ------------------------------------------------------------------ notifications
    function ago(ms) {
        const m = Math.floor((Date.now() - ms) / 60000)
        return m < 1 ? tr("à l'instant", "now") : m < 60 ? m + " min" : Math.floor(m / 60) + " h"
    }
    Component { id: notifC
        Column {
            spacing: 6
            Head { title: pp.tr("Notifications", "Notifications")
                extra: Row { spacing: 8
                    Text { text: pp.tr("Ne pas déranger", "Do not disturb"); color: pp.t.mu; font.family: pp.t.fontBody; font.pixelSize: 12; anchors.verticalCenter: parent.verticalCenter }
                    Switch { cc: pp.ctx; checked: Notifs.dnd; onToggled: (on) => Notifs.setDnd(on ? -1 : 0) } } }
            Text { visible: !Notifs.history.length; text: pp.tr("Rien de nouveau", "Nothing new"); color: pp.t.mu; font.family: pp.t.fontBody; font.pixelSize: 12 }
            Repeater {
                model: Notifs.history.slice(0, 5)
                delegate: Rectangle {
                    required property var modelData
                    // la case prend la hauteur de son contenu : titre sur une ligne, texte sur deux au plus
                    width: parent.width; height: Math.max(50, ncol.height + 16); radius: 10
                    color: nma.containsMouse ? pp.t.track : "transparent"
                    AppBadge { x: 6; y: 9; size: 30; icon: modelData.icon; image: modelData.image || ""
                        bg: pp.t.acc; fallback: pp.t.af; ring: pp.t.bg }
                    Column { id: ncol; x: 46; width: parent.width - 92; anchors.verticalCenter: parent.verticalCenter; spacing: 1
                        Text { width: parent.width; elide: Text.ElideRight; maximumLineCount: 1; text: modelData.summary || modelData.app; color: pp.t.tx; font.family: pp.t.fontBody; font.pixelSize: 13; font.weight: Font.Bold }
                        Text { width: parent.width; visible: text !== ""; textFormat: Text.PlainText; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight
                            text: String(modelData.body || "").replace(/<[^>]*>/g, "").replace(/\s*\n\s*/g, " ").trim(); color: pp.t.mu; font.family: pp.t.fontBody; font.pixelSize: 12 } }
                    Text { anchors.right: parent.right; anchors.rightMargin: 8; y: 8; text: pp.ago(modelData.time); color: pp.t.mu; font.family: pp.t.fontBody; font.pixelSize: 10 }
                    MouseArea { id: nma; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.MiddleButton; cursorShape: Qt.PointingHandCursor
                        onClicked: (m) => {
                            if (m.button === Qt.MiddleButton) { Notifs.remove(modelData.id); return }
                            const n = modelData.n
                            const a = n && n.actions ? n.actions.find(x => x.identifier === "default") : null
                            pp.close()
                            if (a) a.invoke(); else ShellState.openApp(modelData.app, modelData.app.toLowerCase())
                        } }
                }
            }
            Sep {}
            Row { spacing: 16
                Link { visible: Notifs.history.length > 0; text: pp.tr("Tout effacer", "Clear all")
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Notifs.clear() } }
                Link { text: pp.tr("Tout voir", "See all"); cmd: "cc:agenda" } }
        }
    }
}
