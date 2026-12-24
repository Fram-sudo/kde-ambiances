// Accueil et au revoir : le fond de l'ambiance très flou, l'emblème et une phrase. L'écran de chargement
// de KDE (tools/gen_lnf.py) dessine exactement la même chose, pour qu'on ne voie pas le passage.
import QtQuick
import Quickshell
import "../Ambiances.js" as Amb
import ".."

Item {
    id: s
    property string amb: Theme.id
    property var t: Theme.t
    property string text: ""
    property bool write: false          // les lettres arrivent une par une
    property real bar: -1               // 0 à 1 : barre de chargement ; -1 = pas de barre
    property bool content: true
    property alias emblem: em
    Rectangle { anchors.fill: parent; color: s.t.bg }
    Image { anchors.fill: parent; anchors.margins: -20; fillMode: Image.PreserveAspectCrop; smooth: true; opacity: 0.22
        source: "file://" + Quickshell.env("HOME") + "/.local/share/plasma/look-and-feel/com.framana.ambiances." + s.amb + "/contents/splash/fond.jpg" }
    Item {
        anchors.fill: parent; visible: s.content
        Emblem {
            id: em
            size: 130; amb: s.amb; color: s.t.at || s.t.acc; hole: s.t.bg
            anchors.horizontalCenter: parent.horizontalCenter; y: parent.height / 2 - 138
        }
        ParallelAnimation { running: s.write && s.visible
            NumberAnimation { target: em; property: "scale"; from: 0.3; to: 1; duration: 1500; easing.type: Easing.OutBack; easing.overshoot: 1.2 }
            NumberAnimation { target: em; property: "rotation"; from: -140; to: 0; duration: 1500; easing.type: Easing.OutCubic }
            NumberAnimation { target: em; property: "opacity"; from: 0; to: 1; duration: 500 } }
        Row {
            id: letters
            anchors.horizontalCenter: parent.horizontalCenter; y: parent.height / 2 + 18
            Repeater { model: s.text.length
                delegate: Text {
                    id: ch
                    required property int index
                    text: s.text.charAt(index); color: s.t.tx; font.family: s.t.fontDisplay; font.pixelSize: 64; font.weight: Font.DemiBold; renderType: Text.NativeRendering
                    opacity: s.write ? 0 : 1
                    transform: Translate { id: rise }
                    SequentialAnimation { running: s.write && s.visible
                        PauseAnimation { duration: 250 + ch.index * 55 }
                        ParallelAnimation { NumberAnimation { target: ch; property: "opacity"; to: 1; duration: 420; easing.type: Easing.OutQuad }
                            NumberAnimation { target: rise; property: "y"; from: 16; to: 0; duration: 550; easing.type: Easing.OutCubic } } }
                } }
        }
        Rectangle { visible: s.bar >= 0; width: 260; height: 5; radius: 2.5; anchors.horizontalCenter: parent.horizontalCenter; y: parent.height / 2 + 124; color: s.t.track || "#33888888"
            Rectangle { height: 5; radius: 2.5; width: parent.width * Math.max(0, Math.min(1, s.bar)); color: s.t.acc } }
    }
}
