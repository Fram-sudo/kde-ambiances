// La pastille de l'heure, au milieu de la barre. Clic = centre de contrôle.
import QtQuick
import "components"

Rectangle {
    id: cb
    property var cc            // { t, fr, h12 }
    property bool open: false
    property string modeLabel: ""
    signal toggle()
    property date now: new Date()
    Timer { interval: 1000; running: true; repeat: true; onTriggered: cb.now = new Date() }
    implicitWidth: row.implicitWidth + 36
    width: implicitWidth
    implicitHeight: 42
    radius: Math.min(cc.t.radius, height / 2)
    color: open ? cc.t.acc : (ma.containsMouse ? Qt.tint(Qt.tint(cc.t.bg, cc.t.surf), cc.t.tl) : Qt.tint(cc.t.bg, cc.t.surf))
    border.width: 1; border.color: open ? cc.t.acc : cc.t.bd
    Behavior on color { ColorAnimation { duration: 150 } }
    Row {
        id: row
        anchors.centerIn: parent
        spacing: 10
        Text {
            text: Qt.formatTime(cb.now, cb.cc.h12 ? "h:mm AP" : "HH:mm")
            font.family: cb.cc.t.fontBody; font.pixelSize: 14; font.weight: Font.ExtraBold
            color: cb.open ? cb.cc.t.af : cb.cc.t.tx
            anchors.verticalCenter: parent.verticalCenter
        }
        Text {
            text: cb.now.toLocaleDateString(Qt.locale(cb.cc.fr ? "fr_FR" : "en_GB"), "ddd d MMM")
            font.family: cb.cc.t.fontBody; font.pixelSize: 14
            color: cb.open ? cb.cc.t.af : cb.cc.t.tx
            anchors.verticalCenter: parent.verticalCenter
        }
        Rectangle {
            visible: cb.modeLabel !== ""
            anchors.verticalCenter: parent.verticalCenter
            width: ml.implicitWidth + 18; height: 20; radius: 10
            color: "transparent"; border.width: 1; border.color: ml.color
            Text { id: ml; anchors.centerIn: parent; text: cb.modeLabel; font.family: cb.cc.t.fontBody; font.pixelSize: 11; font.weight: Font.ExtraBold
                color: cb.open ? cb.cc.t.af : cb.cc.t.tx }
        }
    }
    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: cb.toggle()
    }
}
