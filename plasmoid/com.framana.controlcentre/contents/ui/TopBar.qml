// La barre du haut de la maquette : trois pastilles qui flottent sur le fond.
// À gauche les bureaux virtuels, au milieu l'heure (ouvre le centre de contrôle),
// à droite la musique en cours, le Wi-Fi, le son, la langue, la recherche et les notifications.
import QtQuick
import org.kde.plasma.core as PlasmaCore
import "components"

Item {
    id: bar
    property var cc                 // { t, fr, h12 }
    property bool open: false
    property string mode: "normal"
    property string modeLabel: ""
    signal toggle()
    signal openPage(string page)
    signal run(string cmd)
    signal flipLang()
    implicitHeight: 42

    readonly property real pillH: Math.min(42, height)
    readonly property real pr: Math.min(cc.t.radius, pillH / 2)

    Loader { id: desk; source: "DesktopsProbe.qml" }
    Loader { id: notif; source: "NotifProbe.qml" }
    Loader { id: mpris; source: "MprisMini.qml" }
    readonly property bool playing: mpris.item ? mpris.item.playing : false
    AudioLevels { id: audio; enabled: bar.playing }

    component Pill: Rectangle {
        height: bar.pillH
        radius: bar.pr
        color: bar.cc.t.surf
        border.width: 1; border.color: bar.cc.t.bd
        anchors.verticalCenter: parent.verticalCenter
    }
    component BarBtn: Rectangle {
        id: bb
        property string icon: "circle"
        property string tip: ""
        property bool active: false
        property real w: 32
        signal clicked()
        signal wheel(int dy)
        width: w; height: 32; radius: 16
        anchors.verticalCenter: parent ? parent.verticalCenter : undefined
        color: active ? bar.cc.t.acc : (ma.containsMouse ? bar.cc.t.track : "transparent")
        Behavior on color { ColorAnimation { duration: 130 } }
        Icon { anchors.centerIn: parent; name: bb.icon; size: 17; color: bb.active ? bar.cc.t.af : bar.cc.t.tx }
        PlasmaCore.ToolTipArea {
            anchors.fill: parent; mainText: bb.tip; location: PlasmaCore.Types.TopEdge
            MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onClicked: bb.clicked()
                onWheel: (w) => bb.wheel(w.angleDelta.y) }
        }
    }

    // ------------------------------------------------ gauche : bureaux virtuels
    Pill {
        id: left
        x: 0
        width: lrow.width + 12
        Row {
            id: lrow
            x: 6; anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            BarBtn { icon: "grid"; tip: bar.cc.fr ? "Vue d'ensemble (Meta+W)" : "Overview (Meta+W)"
                onClicked: bar.run("gdbus call --session --dest org.kde.kglobalaccel --object-path /component/kwin --method org.kde.kglobalaccel.Component.invokeShortcut Overview") }
            Repeater {
                model: desk.item ? desk.item.ids : []
                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    readonly property bool cur: desk.item && String(desk.item.current) === String(modelData)
                    width: 30; height: 28; radius: 14
                    anchors.verticalCenter: parent.verticalCenter
                    color: cur ? bar.cc.t.acc : (dma.containsMouse ? bar.cc.t.track : "transparent")
                    Behavior on color { ColorAnimation { duration: 150 } }
                    Text { anchors.centerIn: parent; text: index + 1; font.family: bar.cc.t.fontBody; font.pixelSize: 13; font.weight: Font.ExtraBold
                        color: parent.cur ? bar.cc.t.af : bar.cc.t.mu }
                    PlasmaCore.ToolTipArea {
                        anchors.fill: parent; location: PlasmaCore.Types.TopEdge
                        mainText: (desk.item && desk.item.names[index]) || ((bar.cc.fr ? "Bureau " : "Desktop ") + (index + 1))
                        MouseArea { id: dma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: desk.item.activate(modelData) }
                    }
                }
            }
        }
    }

    // ------------------------------------------------ milieu : l'heure
    ClockButton {
        id: clock
        anchors.centerIn: parent
        height: bar.pillH
        cc: bar.cc
        open: bar.open
        modeLabel: bar.mode !== "normal" ? bar.modeLabel : ""
        onToggle: bar.toggle()
    }

    // ------------------------------------------------ droite
    Pill {
        id: right
        anchors.right: parent.right
        width: rrow.width + 16
        Row {
            id: rrow
            x: 12; anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Row {   // petites barres quand la musique joue (suivent le son)
                visible: bar.playing
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                height: 14
                Repeater {
                    model: 3
                    delegate: Rectangle {
                        required property int index
                        property real fake: 0.4
                        width: 3; radius: 1.5; color: bar.cc.t.acc
                        anchors.bottom: parent.bottom
                        height: 3 + 11 * (audio.live && audio.levels.length ? Math.min(1, audio.levels[[2, 10, 22][index]] * 1.3) : fake)
                        Behavior on height { NumberAnimation { duration: audio.live ? 70 : 300 } }
                        Timer { interval: [790, 530, 310][index]; repeat: true; running: bar.playing && !audio.live; onTriggered: parent.fake = 0.15 + Math.random() * 0.85 }
                    }
                }
            }
            Item { width: bar.playing ? 8 : 0; height: 1 }
            BarBtn { icon: "wifi"; tip: bar.cc.fr ? "Réseau" : "Network"; onClicked: bar.openPage("home") }
            BarBtn { icon: "vol"; tip: bar.cc.fr ? "Son (molette pour régler)" : "Sound (scroll to adjust)"; onClicked: bar.openPage("audio")
                onWheel: (dy) => bar.run("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ " + (dy > 0 ? "5%+" : "5%-")) }
            Rectangle {
                width: 38; height: 28; radius: 14
                anchors.verticalCenter: parent.verticalCenter
                color: lma.containsMouse ? bar.cc.t.track : bar.cc.t.tl
                border.width: 1; border.color: bar.cc.t.bd
                Text { anchors.centerIn: parent; text: bar.cc.fr ? "FR" : "EN"; font.family: bar.cc.t.fontBody; font.pixelSize: 11; font.weight: Font.ExtraBold; color: bar.cc.t.tx }
                PlasmaCore.ToolTipArea { anchors.fill: parent; location: PlasmaCore.Types.TopEdge; mainText: bar.cc.fr ? "Langue" : "Language"
                    MouseArea { id: lma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: bar.flipLang() } }
            }
            Item { width: 4; height: 1 }
            BarBtn { icon: "search"; tip: bar.cc.fr ? "Rechercher (Meta+Espace)" : "Search (Meta+Space)"; w: 34
                onClicked: bar.run("gdbus call --session --dest org.kde.krunner --object-path /App --method org.kde.krunner.App.toggleDisplay") }
            BarBtn {
                id: bell
                icon: "bell"; w: 34
                readonly property int n: notif.item ? notif.item.unread : 0
                tip: bar.cc.fr ? "Notifications" : "Notifications"
                onClicked: bar.openPage("agenda")
                Rectangle {
                    visible: bell.n > 0
                    x: 19; y: 1
                    width: Math.max(15, nt.implicitWidth + 8); height: 15; radius: 8
                    color: bar.cc.t.acc
                    Text { id: nt; anchors.centerIn: parent; text: bell.n > 9 ? "9+" : bell.n; color: bar.cc.t.af; font.pixelSize: 10; font.weight: Font.ExtraBold; font.family: bar.cc.t.fontBody }
                }
            }
        }
    }
}
