// Barre du haut de la maquette : trois pastilles qui flottent, sur la couche « superposée » de
// Wayland. Elles restent au-dessus de toutes les fenêtres, plein écran compris, sauf pendant un
// jeu. Les fenêtres agrandies commencent juste en dessous (zone réservée), et la souris passe
// entre les pastilles (le masque ne couvre qu'elles).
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
    implicitHeight: 62
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ambiances-bar"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0    // les fenêtres gardent tout l'écran : elles passent sous les pastilles, la souris passe entre
    visible: true

    // pendant un jeu : on glisse hors de l'écran au lieu de disparaître d'un coup
    readonly property bool hidden: (ShellState.hideForGame && !ShellState.ccOpen) || Bridge.locked
    property real slide: hidden ? -70 : 0
    // au déverrouillage, la barre descend en douceur (comme sur la maquette, une seule entrée)
    Behavior on slide { NumberAnimation { duration: Bridge.locked ? 0 : 700; easing.type: Easing.OutCubic } }

    // pastilles gauche et droite : cachées en haut, elles descendent quand la souris touche le bord
    readonly property bool sideShown: !hidden && (edgeL.hovered || edgeR.hovered || hl.hovered || hr.hovered || trayMenu.visible || ShellState.ccOpen)
    property bool sideOpen: false
    onSideShownChanged: if (sideShown) { sideTimer.stop(); sideOpen = true } else sideTimer.restart()
    Timer { id: sideTimer; interval: 700; onTriggered: bar.sideOpen = bar.sideShown }
    property real sideOff: sideOpen ? 0 : -62
    Behavior on sideOff { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
    Item { x: 0; y: 0; width: left.x + left.width + 24; height: 3; HoverHandler { id: edgeL } }
    Item { x: right.x - 24; y: 0; width: bar.width - x; height: 3; HoverHandler { id: edgeR } }

    mask: Region {
        Region { x: 0; y: 0; width: hidden ? 0 : left.x + left.width + 24; height: 3 }
        Region { x: right.x - 24; y: 0; width: hidden ? 0 : bar.width - right.x + 24; height: 3 }
        Region { item: hidden ? null : left }
        Region { item: hidden ? null : clock }
        Region { item: hidden ? null : right }
    }

    readonly property var t: Theme.t
    readonly property real pr: Math.min(t.radius, 21)

    Tip { id: tipper }

    component Pill: Rectangle {
        height: 42
        y: 10 + bar.slide
        radius: bar.pr
        color: Theme.solid
        border.width: 1; border.color: bar.t.bd
    }

    // ------------------------------------------------ gauche : vue d'ensemble et bureaux virtuels
    Pill {
        id: left
        x: 12
        y: 10 + bar.slide + bar.sideOff
        HoverHandler { id: hl }
        width: lrow.width + 12
        Row {
            id: lrow
            x: 6; anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            BarButton {
                icon: "grid"; tipper: tipper
                tip: Config.tr("Vue d'ensemble (Meta+W)", "Overview (Meta+W)")
                onClicked: Quickshell.execDetached(["gdbus", "call", "--session", "--dest", "org.kde.kglobalaccel", "--object-path", "/component/kwin", "--method", "org.kde.kglobalaccel.Component.invokeShortcut", "Overview"])
            }
            Repeater {
                model: Bridge.desktops
                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    readonly property bool cur: Bridge.currentDesktop === modelData.id
                    width: 30; height: 28; radius: 14
                    anchors.verticalCenter: parent.verticalCenter
                    color: cur ? Theme.acc : (dma.containsMouse ? bar.t.track : "transparent")
                    Behavior on color { ColorAnimation { duration: 160 } }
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
                        cursorShape: Qt.PointingHandCursor
                        onEntered: tipper.show(parent, modelData.name || (Config.tr("Bureau ", "Desktop ") + (index + 1)))
                        onExited: tipper.hide(parent)
                        onClicked: Bridge.setDesktop(modelData.id)
                    }
                }
            }
        }
    }

    // ------------------------------------------------ milieu : l'heure, ouvre le centre de contrôle
    Pill {
        id: clock
        x: Math.round((bar.width - width) / 2)
        width: crow.width + 36
        color: ShellState.ccOpen ? Theme.acc : (cma.containsMouse ? Qt.tint(Theme.solid, bar.t.tl) : Theme.solid)
        border.color: ShellState.ccOpen ? Theme.acc : bar.t.bd
        Behavior on color { ColorAnimation { duration: 150 } }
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
            onEntered: tipper.show(clock, Config.tr("Centre de contrôle (Meta+C)", "Control centre (Meta+C)"))
            onExited: tipper.hide(clock)
            onClicked: { tipper.hide(clock); ShellState.toggleCC() }
        }
    }

    // ------------------------------------------------ droite : musique, réseau, son, langue, recherche, notifications, applis de fond
    readonly property var player: Media.playing ? Media.player : null
    PwObjectTracker { objects: Pipewire.defaultAudioSink ? [Pipewire.defaultAudioSink] : [] }
    AudioLevels { id: audio; enabled: !!bar.player }

    Pill {
        id: right
        x: bar.width - width - 12
        y: 10 + bar.slide + bar.sideOff
        HoverHandler { id: hr }
        width: rrow.width + 16
        Row {
            id: rrow
            x: 12; anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Row {   // trois petites barres qui suivent la musique
                visible: !!bar.player
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                height: 14
                Repeater {
                    model: 3
                    delegate: Rectangle {
                        required property int index
                        property real fake: 0.4
                        width: 3; radius: 1.5; color: Theme.acc
                        anchors.bottom: parent.bottom
                        height: 3 + 11 * (audio.live && audio.levels.length ? Math.min(1, audio.levels[[2, 10, 22][index]] * 1.3) : fake)
                        Behavior on height { NumberAnimation { duration: audio.live ? 60 : 300 } }
                        Timer { interval: [790, 530, 310][index]; repeat: true; running: !!bar.player && !audio.live; onTriggered: parent.fake = 0.15 + Math.random() * 0.85 }
                    }
                }
            }
            Item { width: bar.player ? 8 : 0; height: 1 }
            BarButton { icon: "wifi"; tipper: tipper; tip: Config.tr("Réseau", "Network"); onClicked: ShellState.toggleCC("home") }
            BarButton {
                icon: Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio && Pipewire.defaultAudioSink.audio.muted ? "volx" : "vol"
                tipper: tipper
                tip: Config.tr("Son ", "Sound ") + (Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio ? Math.round(Pipewire.defaultAudioSink.audio.volume * 100) + " %" : "")
                onClicked: ShellState.toggleCC("audio")
                onRightClicked: if (Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio) Pipewire.defaultAudioSink.audio.muted = !Pipewire.defaultAudioSink.audio.muted
                onWheel: (dy) => {
                    const a = Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio
                    if (a) a.volume = Math.max(0, Math.min(1, a.volume + (dy > 0 ? 0.05 : -0.05)))
                }
            }
            Rectangle {
                width: 38; height: 28; radius: 14
                anchors.verticalCenter: parent.verticalCenter
                color: lma.containsMouse ? bar.t.track : bar.t.tl
                border.width: 1; border.color: bar.t.bd
                Text { anchors.centerIn: parent; text: Config.fr ? "FR" : "EN"; font.family: bar.t.fontBody; font.pixelSize: 11; font.weight: Font.ExtraBold; color: bar.t.tx }
                MouseArea {
                    id: lma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onEntered: tipper.show(parent, Config.tr("Langue", "Language"))
                    onExited: tipper.hide(parent)
                    onClicked: {
                        Config.lang = Config.fr ? "en" : "fr"
                        const en = !Config.fr
                        Quickshell.execDetached(["sh", "-c", "kwriteconfig6 --file plasma-localerc --group Translations --key LANGUAGE " + (en ? "en_US" : "fr")
                            + " && notify-send -a Ambiances -i preferences-desktop-locale \"" + (en ? "Language: English" : "Langue : français")
                            + "\" \"" + (en ? "Applies to KDE and your apps at next login." : "S'applique à KDE et aux logiciels à la prochaine connexion.") + "\""])
                    }
                }
            }
            Item { width: 4; height: 1 }
            BarButton { icon: "search"; tipper: tipper; tip: Config.tr("Rechercher (Meta+Espace)", "Search (Meta+Space)")
                onClicked: Quickshell.execDetached(["sh", "-c", "gdbus call --session --dest org.kde.krunner --object-path /App --method org.kde.krunner.App.display || krunner"]) }
            BarButton { icon: "monitor"; tipper: tipper; tip: Config.tr("Afficher le bureau (re-cliquer pour revenir)", "Show desktop (click again to restore)")
                onClicked: ShellState.toggleDesktop() }
            BarButton {
                id: bell
                icon: Notifs.dnd ? "belloff" : "bell"; tipper: tipper
                tip: Notifs.dnd ? Config.tr("Ne pas déranger", "Do not disturb") : Config.tr("Notifications", "Notifications")
                onClicked: { Notifs.markRead(); ShellState.toggleCC("agenda") }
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
                            if (m.button === Qt.RightButton || (m.button === Qt.LeftButton && ti.modelData.onlyMenu)) {
                                if (ti.modelData.hasMenu) trayMenu.openFor(ti, ti.modelData.menu)
                            } else if (m.button === Qt.MiddleButton) ti.modelData.secondaryActivate()
                            else ti.modelData.activate()
                        }
                        onWheel: (w) => ti.modelData.scroll(w.angleDelta.y, false)
                    }
                }
            }
        }
    }
    TrayMenu { id: trayMenu }
}
