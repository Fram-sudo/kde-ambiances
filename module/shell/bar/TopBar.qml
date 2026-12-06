// Barre du haut de la maquette : trois pastilles qui flottent, sur la couche « superposée » de
// Wayland (au-dessus du plein écran). Les trois sont rangées en haut : elles descendent une par
// une quand la souris reste un quart de seconde sur le bord, juste au-dessus. Pendant un jeu,
// rien ne descend (les raccourcis clavier marchent toujours).
// Clic gauche : petit panneau sous le bouton. Clic droit : réglages KDE. Molette : règle.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import "../components"
import ".."

PanelWindow {
    id: bar
    property var modelData
    screen: modelData
    anchors { top: true; left: true; right: true }
    implicitHeight: 72   // place pour l'ombre douce sous les pastilles
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    // « dock » : KWin la traite comme un panneau (elle reste là pendant « Afficher le bureau »)
    WlrLayershell.namespace: "dock"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0
    visible: true

    // jeu en plein écran (sauf si on a ouvert le centre au clavier) ou session verrouillée : tout reste rangé
    readonly property bool hidden: (Bridge.gameFullscreen && !ShellState.ccOpen) || Bridge.locked
    readonly property bool forced: ShellState.ccOpen && !Bridge.locked

    // une pastille descend : souris sur le bord au-dessus (après 120 ms), sur la pastille,
    // ou panneau/menu ouvert dessous. Elle remonte 0,9 s après, sans se presser.
    component Rev: Item {
        id: rv
        property bool edge: false
        property bool keep: false
        property bool open: false
        readonly property bool hold: edge || keep
        onEdgeChanged: if (edge && !open) dwell.restart(); else dwell.stop()
        onKeepChanged: if (keep) open = true
        onHoldChanged: if (hold) leave.stop(); else leave.restart()
        Timer { id: dwell; interval: 120; onTriggered: if (rv.edge) rv.open = true }   // 120 ms : rapide, sans sortir à chaque passage de souris
        Timer { id: leave; interval: 900; onTriggered: if (!rv.hold) rv.open = false }
    }
    Rev { id: revL; edge: zL.hovered && !bar.hidden; keep: !bar.hidden && (hl.hovered || bar.forced || (panel.visible && bar.panelSide === "l")) }
    Rev { id: revC; edge: zC.hovered && !bar.hidden; keep: !bar.hidden && (cma.containsMouse || bar.forced) }
    Rev { id: revR; edge: zR.hovered && !bar.hidden; keep: !bar.hidden && (hr.hovered || bar.forced || trayMenu.visible || (panel.visible && bar.panelSide === "r")) }
    function off(r) { return (r.open && !hidden) ? 0 : -66 }
    property real offL: off(revL); Behavior on offL { NumberAnimation { duration: Motion.normal; easing.type: Easing.InOutCubic } }
    property real offC: off(revC); Behavior on offC { NumberAnimation { duration: Motion.normal; easing.type: Easing.InOutCubic } }
    property real offR: off(revR); Behavior on offR { NumberAnimation { duration: Motion.normal; easing.type: Easing.InOutCubic } }

    // bandes du bord : l'écran est partagé en trois, chaque morceau appelle la pastille en dessous
    readonly property real cutL: Math.round((left.x + left.width + clock.x) / 2)
    readonly property real cutR: Math.round((clock.x + clock.width + right.x) / 2)
    Item { x: 0; y: 0; width: bar.cutL; height: revL.open ? 10 : 3; HoverHandler { id: zL } }
    Item { x: bar.cutL; y: 0; width: bar.cutR - bar.cutL; height: revC.open ? 10 : 3; HoverHandler { id: zC } }
    Item { x: bar.cutR; y: 0; width: bar.width - bar.cutR; height: revR.open ? 10 : 3; HoverHandler { id: zR } }

    mask: Region {
        Region { x: 0; y: 0; width: bar.hidden ? 0 : bar.cutL; height: revL.open ? 10 : 3 }
        Region { x: bar.cutL; y: 0; width: bar.hidden ? 0 : bar.cutR - bar.cutL; height: revC.open ? 10 : 3 }
        Region { x: bar.cutR; y: 0; width: bar.hidden ? 0 : bar.width - bar.cutR; height: revR.open ? 10 : 3 }
        Region { item: bar.hidden || !revL.open ? null : left }
        Region { item: bar.hidden || !revC.open ? null : clock }
        Region { item: bar.hidden || !revR.open ? null : right }
    }

    readonly property var t: Theme.t
    readonly property real pr: Math.min(t.radius, 21)

    Tip { id: tipper }
    PillPanel { id: panel }
    property string panelSide: ""
    function openPanel(item, kind, side) { tipper.hide(item); panelSide = side; panel.openFor(item, kind) }
    property real deskAcc: 0
    function wheelDesk(dy) {
        deskAcc += dy; if (Math.abs(deskAcc) < 120 && Math.abs(dy) >= 120) deskAcc = dy
        if (Math.abs(deskAcc) < 120) return
        const up = deskAcc > 0; deskAcc = 0
        const ds = Bridge.desktops, i = ds.findIndex(d => d.id === Bridge.currentDesktop)
        const j = Math.max(0, Math.min(ds.length - 1, i + (up ? -1 : 1)))
        if (ds.length > 1 && j !== i) Bridge.setDesktop(ds[j].id)
    }
    function kcm(name) { panel.close(); ShellState.openCmd("systemsettings " + name) }

    component Pill: Rectangle {
        height: 42
        radius: bar.pr
        color: Theme.solid
        border.width: 0
    }

    SoftShadow { target: left; visible: bar.offL > -60 }
    SoftShadow { target: clock; visible: bar.offC > -60 }
    SoftShadow { target: right; visible: bar.offR > -60 }

    // ------------------------------------------------ gauche : lanceur, bureaux virtuels
    Pill {
        id: left
        x: 12
        y: 10 + bar.offL
        HoverHandler { id: hl }
        width: lrow.width + 12
        // molette n'importe où sur la pastille (boutons compris) : bureau précédent / suivant
        WheelHandler { onWheel: (w) => bar.wheelDesk(w.angleDelta.y) }
        Row {
            id: lrow
            x: 6; anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            BarButton {
                icon: "apps"; tipper: tipper
                tip: Config.tr("Lanceur (Meta) · clic droit : configuration du système", "Launcher (Meta) · right-click: system settings")
                onClicked: { panel.close(); Bridge.launcherRequested() }
                onRightClicked: ShellState.openCmd("systemsettings")
                onWheel: (dy) => bar.wheelDesk(dy)
            }
            Rectangle { width: 1; height: 18; color: bar.t.bd; anchors.verticalCenter: parent.verticalCenter }
            Repeater {
                model: Bridge.desktops
                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    readonly property bool cur: Bridge.currentDesktop === modelData.id
                    width: 30; height: 28; radius: 14
                    anchors.verticalCenter: parent.verticalCenter
                    color: cur ? Theme.acc : (dma.containsMouse ? bar.t.track : "transparent")
                    Behavior on color { ColorAnimation { duration: Motion.fast } }
                    Text {
                        anchors.centerIn: parent
                        text: index + 1
                        font.family: bar.t.fontBody; font.pixelSize: 13; font.weight: Font.ExtraBold
                        color: parent.cur ? bar.t.af : bar.t.mu
                    }
                    MouseArea {
                        id: dma
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        cursorShape: Qt.PointingHandCursor
                        onEntered: tipper.show(parent, (modelData.name || (Config.tr("Bureau ", "Desktop ") + (index + 1))) + Config.tr(" · clic droit : renommer, supprimer", " · right-click: rename, delete"))
                        onExited: tipper.hide(parent)
                        onWheel: (w) => bar.wheelDesk(w.angleDelta.y)
                        onClicked: (m) => {
                            tipper.hide(parent)
                            if (m.button === Qt.RightButton) { panel.desk = modelData; bar.openPanel(parent, "desktop", "l") }
                            else { panel.close(); Bridge.setDesktop(modelData.id) }
                        }
                    }
                }
            }
            BarButton {   // nouveau bureau (et on y va)
                id: bAdd
                icon: "plus"; tipper: tipper; implicitWidth: 28
                tip: Config.tr("Nouveau bureau · molette : changer de bureau (Meta+Ctrl+← →)", "New desktop · wheel: switch desktop (Meta+Ctrl+← →)")
                onClicked: { panel.close(); Bridge.addDesktop() }
                onRightClicked: bar.kcm("kcm_kwin_virtualdesktops")
                onWheel: (dy) => bar.wheelDesk(dy)
            }
        }
    }

    // ------------------------------------------------ milieu : l'heure, ouvre le centre de contrôle
    Pill {
        id: clock
        x: Math.round((bar.width - width) / 2)
        y: 10 + bar.offC
        width: crow.width + 36
        color: ShellState.ccOpen ? Theme.acc : (cma.containsMouse ? Qt.tint(Theme.solid, bar.t.tl) : Theme.solid)
        border.width: 0
        Behavior on color { ColorAnimation { duration: Motion.fast } }
        property date now: new Date()
        Timer { interval: 1000; running: true; repeat: true; onTriggered: clock.now = new Date() }
        Row {
            id: crow
            anchors.centerIn: parent
            spacing: 10
            readonly property color fg: ShellState.ccOpen ? bar.t.af : bar.t.tx
            Text {
                text: Qt.formatTime(clock.now, Config.use12h ? "h:mm AP" : "HH:mm")
                font.family: bar.t.fontBody; font.pixelSize: 14; font.weight: Font.ExtraBold
                color: crow.fg
            }
            Text {
                text: clock.now.toLocaleDateString(Qt.locale(Config.fr ? "fr_FR" : "en_GB"), "ddd d MMM")
                font.family: bar.t.fontBody; font.pixelSize: 14
                color: crow.fg
            }
            Rectangle {
                visible: ShellState.mode !== "normal"
                anchors.verticalCenter: parent.verticalCenter
                width: ml.implicitWidth + 18; height: 20; radius: 10
                color: "transparent"; border.width: 1; border.color: crow.fg
                Text {
                    id: ml; anchors.centerIn: parent
                    text: ({ jeu: Config.tr("Jeu", "Game"), video: Config.tr("Vidéo", "Video"), travail: Config.tr("Travail", "Work"), custom: "Custom" })[ShellState.mode] || ShellState.mode
                    font.family: bar.t.fontBody; font.pixelSize: 11; font.weight: Font.ExtraBold; color: crow.fg
                }
            }
        }
        MouseArea {
            id: cma
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onEntered: tipper.show(clock, Config.tr("Centre de contrôle (Meta+C) · clic droit : agenda", "Control centre (Meta+C) · right-click: agenda"))
            onExited: tipper.hide(clock)
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: (m) => { tipper.hide(clock); panel.close(); ShellState.toggleCC(m.button === Qt.RightButton ? "agenda" : undefined) }
        }
    }

    // ------------------------------------------------ droite : musique, réseau, son, langue, recherche, notifications, applis de fond
    readonly property var player: Media.playing ? Media.player : null
    PwObjectTracker { objects: Pipewire.defaultAudioSink ? [Pipewire.defaultAudioSink] : [] }
    AudioLevels { id: audio; enabled: !!bar.player }

    Pill {
        id: right
        x: bar.width - width - 12
        y: 10 + bar.offR
        HoverHandler { id: hr }
        width: rrow.width + 16
        Row {
            id: rrow
            x: 12; anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Item {   // trois petites barres qui suivent la musique : clic = commandes du lecteur
                id: eq
                visible: !!bar.player
                width: visible ? 26 : 0; height: 30
                anchors.verticalCenter: parent.verticalCenter
                Rectangle { anchors.fill: parent; radius: 15; color: ema.containsMouse ? bar.t.track : "transparent" }
                Row {
                    anchors.centerIn: parent
                    spacing: 2
                    height: 14
                    Repeater {
                        model: 3
                        delegate: Rectangle {
                            required property int index
                            property real fake: 0.4
                            width: 3; radius: 1.5; color: Theme.acc
                            anchors.bottom: parent.bottom
                            Glide { id: eqv; target: audio.live && audio.levels.length ? Math.min(1, audio.levels[[2, 10, 22][index]] * 1.3) : parent.fake; up: audio.live ? 28 : 7; down: audio.live ? 9 : 5 }
                            height: 3 + 11 * eqv.value
                            Timer { interval: [790, 530, 310][index]; repeat: true; running: !!bar.player && !audio.live; onTriggered: parent.fake = 0.15 + Math.random() * 0.85 }
                        }
                    }
                }
                MouseArea {
                    id: ema
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: Qt.PointingHandCursor
                    onEntered: tipper.show(eq, (bar.player ? (bar.player.trackTitle || bar.player.identity) : "") + Config.tr(" · clic droit : ouvrir le lecteur", " · right-click: open player"))
                    onExited: tipper.hide(eq)
                    onClicked: (m) => {
                        tipper.hide(eq)
                        if (m.button === Qt.RightButton) { panel.close(); if (bar.player && bar.player.canRaise) bar.player.raise() }
                        else bar.openPanel(eq, "media", "r")
                    }
                    onWheel: (w) => { const p = bar.player; if (p && p.volumeSupported) p.volume = Math.max(0, Math.min(1, Math.round(p.volume * 20 + (w.angleDelta.y > 0 ? 1 : -1)) / 20)) }
                }
            }
            Item { width: bar.player ? 4 : 0; height: 1 }
            BarButton { id: bWifi; icon: "wifi"; tipper: tipper; tip: Config.tr("Réseau · clic droit : réglages", "Network · right-click: settings")
                onClicked: bar.openPanel(bWifi, "wifi", "r")
                onRightClicked: bar.kcm("kcm_networkmanagement") }
            BarButton {
                id: bVol
                icon: Audio.muted ? "volx" : "vol"
                tipper: tipper
                tip: Config.tr("Son ", "Sound ") + Math.round(Audio.volume * 100) + Config.tr(" % · molette : volume · clic droit : réglages", " % · wheel: volume · right-click: settings")
                onClicked: bar.openPanel(bVol, "sound", "r")
                onRightClicked: bar.kcm("kcm_pulseaudio")
                property real acc: 0
                onWheel: (dy) => {
                    acc += dy; if (Math.abs(acc) < 120 && Math.abs(dy) >= 120) acc = dy
                    if (Math.abs(acc) < 120) return
                    const up = acc > 0; acc = 0
                    const c = Math.round(Audio.volume * 100)
                    Audio.setVolume(Math.max(0, Math.min(100, up ? (Math.floor(c / 5) + 1) * 5 : (Math.ceil(c / 5) - 1) * 5)) / 100)
                }
            }
            BarButton { icon: "monitor"; tipper: tipper; tip: Config.tr("Coup d'œil au bureau (Meta+D) · re-cliquer pour revenir · clic droit : écrans", "Peek at desktop (Meta+D) · click again to restore · right-click: displays")
                onClicked: { panel.close(); ShellState.ccOpen = false; ShellState.toggleDesktop() }
                onRightClicked: bar.kcm("kcm_kscreen") }
            BarButton {
                id: bell
                icon: Notifs.dnd ? "belloff" : "bell"; tipper: tipper
                tip: (Notifs.dnd ? Config.tr("Ne pas déranger", "Do not disturb") : Config.tr("Notifications", "Notifications")) + Config.tr(" · clic droit : réglages", " · right-click: settings")
                onClicked: bar.openPanel(bell, "notifs", "r")
                onRightClicked: bar.kcm("kcm_notifications")
                Rectangle {
                    visible: Notifs.unread > 0 && !Notifs.dnd
                    x: 18; y: 1
                    width: Math.max(15, nt.implicitWidth + 8); height: 15; radius: 8
                    color: Theme.acc
                    Text { id: nt; anchors.centerIn: parent; text: Notifs.unread > 9 ? "9+" : Notifs.unread; color: bar.t.af; font.pixelSize: 10; font.weight: Font.ExtraBold; font.family: bar.t.fontBody }
                }
            }
            // applis qui tournent en fond (Discord, Steam...) : dans la pastille, comme le reste
            Rectangle { visible: trayRep.count > 0; width: 1; height: 18; color: bar.t.bd; anchors.verticalCenter: parent.verticalCenter }
            Item { visible: trayRep.count > 0; width: 4; height: 1 }
            Repeater {
                id: trayRep
                model: SystemTray.items
                delegate: Rectangle {
                    id: ti
                    required property var modelData
                    width: 30; height: 30; radius: 15
                    anchors.verticalCenter: parent.verticalCenter
                    color: tma.containsMouse ? bar.t.track : "transparent"
                    IconImage { anchors.centerIn: parent; implicitSize: 18; source: ti.modelData.icon }
                    MouseArea {
                        id: tma
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                        cursorShape: Qt.PointingHandCursor
                        onEntered: tipper.show(ti, ti.modelData.tooltipTitle || ti.modelData.title || ti.modelData.id)
                        onExited: tipper.hide(ti)
                        onClicked: (m) => {
                            tipper.hide(ti)
                            if ((m.button === Qt.RightButton || (m.button === Qt.LeftButton && ti.modelData.onlyMenu)) && ti.modelData.hasMenu) {
                                panel.close(); trayMenu.openFor(ti, ti.modelData.menu)
                            } else {
                                ShellState.ccOpen = false; panel.close()
                                if (m.button === Qt.MiddleButton) ti.modelData.secondaryActivate(); else ti.modelData.activate()
                            }
                        }
                        onWheel: (w) => ti.modelData.scroll(w.angleDelta.y, false)
                    }
                }
            }
        }
    }
    TrayMenu { id: trayMenu }
    Connections { target: ShellState; function onHideAllRequested() { panel.close(); trayMenu.visible = false } }
}
