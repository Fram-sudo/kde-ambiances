// Pastille de droite : musique en cours, Wi-Fi, son, langue, recherche, notifications.
import QtQuick
import org.kde.plasma.core as PlasmaCore
import "components"

Item {
    id: pill
    property var cc                 // { t, fr }
    signal run(string cmd)
    signal openPage(string page)
    signal flipLang()
    readonly property real pillH: Math.min(42, height)
    readonly property real pr: Math.min(cc.t.radius, pillH / 2)
    implicitWidth: right.width
    implicitHeight: 42
    Loader { id: notif; source: "NotifProbe.qml" }
    Loader { id: mpris; source: "MprisMini.qml" }
    readonly property bool playing: mpris.item ? mpris.item.playing : false
    AudioLevels { id: audio; enabled: pill.playing }

    component Pill: Rectangle {
        height: pill.pillH
        radius: pill.pr
        color: Qt.tint(pill.cc.t.bg, pill.cc.t.surf)   // opaque : les fenêtres passent dessous
        border.width: 1; border.color: pill.cc.t.bd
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
        color: active ? pill.cc.t.acc : (ma.containsMouse ? pill.cc.t.track : "transparent")
        Behavior on color { ColorAnimation { duration: 130 } }
        Icon { anchors.centerIn: parent; name: bb.icon; size: 17; color: bb.active ? pill.cc.t.af : pill.cc.t.tx }
        PlasmaCore.ToolTipArea {
            anchors.fill: parent; mainText: bb.tip; location: PlasmaCore.Types.TopEdge
            MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onClicked: bb.clicked()
                onWheel: (w) => bb.wheel(w.angleDelta.y) }
        }
    }

    Pill {
        id: right
        width: rrow.width + 16
        Row {
            id: rrow
            x: 12; anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Row {   // petites barres quand la musique joue (suivent le son)
                visible: pill.playing
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                height: 14
                Repeater {
                    model: 3
                    delegate: Rectangle {
                        required property int index
                        property real fake: 0.4
                        width: 3; radius: 1.5; color: pill.cc.t.acc
                        anchors.bottom: parent.bottom
                        height: 3 + 11 * (audio.live && audio.levels.length ? Math.min(1, audio.levels[[2, 10, 22][index]] * 1.3) : fake)
                        Behavior on height { NumberAnimation { duration: audio.live ? 70 : 300 } }
                        Timer { interval: [790, 530, 310][index]; repeat: true; running: pill.playing && !audio.live; onTriggered: parent.fake = 0.15 + Math.random() * 0.85 }
                    }
                }
            }
            Item { width: pill.playing ? 8 : 0; height: 1 }
            BarBtn { icon: "wifi"; tip: pill.cc.fr ? "Réseau" : "Network"; onClicked: pill.openPage("home") }
            BarBtn { icon: "vol"; tip: pill.cc.fr ? "Son (molette pour régler)" : "Sound (scroll to adjust)"; onClicked: pill.openPage("audio")
                onWheel: (dy) => pill.run("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ " + (dy > 0 ? "5%+" : "5%-")) }
            Rectangle {
                width: 38; height: 28; radius: 14
                anchors.verticalCenter: parent.verticalCenter
                color: lma.containsMouse ? pill.cc.t.track : pill.cc.t.tl
                border.width: 1; border.color: pill.cc.t.bd
                Text { anchors.centerIn: parent; text: pill.cc.fr ? "FR" : "EN"; font.family: pill.cc.t.fontBody; font.pixelSize: 11; font.weight: Font.ExtraBold; color: pill.cc.t.tx }
                PlasmaCore.ToolTipArea { anchors.fill: parent; location: PlasmaCore.Types.TopEdge; mainText: pill.cc.fr ? "Langue" : "Language"
                    MouseArea { id: lma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: pill.flipLang() } }
            }
            Item { width: 4; height: 1 }
            BarBtn { icon: "search"; tip: pill.cc.fr ? "Rechercher (Meta+Espace)" : "Search (Meta+Space)"; w: 34
                onClicked: pill.run("gdbus call --session --dest org.kde.krunner --object-path /App --method org.kde.krunner.App.toggleDisplay") }
            BarBtn {
                id: bell
                icon: "bell"; w: 34
                readonly property int n: notif.item ? notif.item.unread : 0
                tip: pill.cc.fr ? "Notifications" : "Notifications"
                onClicked: pill.openPage("agenda")
                Rectangle {
                    visible: bell.n > 0
                    x: 19; y: 1
                    width: Math.max(15, nt.implicitWidth + 8); height: 15; radius: 8
                    color: pill.cc.t.acc
                    Text { id: nt; anchors.centerIn: parent; text: bell.n > 9 ? "9+" : bell.n; color: pill.cc.t.af; font.pixelSize: 10; font.weight: Font.ExtraBold; font.family: pill.cc.t.fontBody }
                }
            }
        }
    }
}
