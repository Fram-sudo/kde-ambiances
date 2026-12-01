// Ce qu'on voit dans la barre : l'heure et la date. Clic = centre de contrôle. Clic droit = format, calendrier.
import QtQuick
import "components"
import "Ambiances.js" as Amb

Rectangle {
    id: cb
    property var cc            // un petit objet { t, fr, h12 } fourni par main.qml
    property bool open: false
    signal toggle()
    signal menuRequested(real x, real y)
    property date now: new Date()
    Timer { interval: 1000; running: true; repeat: true; onTriggered: cb.now = new Date() }
    implicitWidth: row.implicitWidth + 28
    implicitHeight: 30
    radius: height / 2
    color: open ? cc.t.acc : (ma.containsMouse ? cc.t.track : cc.t.surf)
    Behavior on color { ColorAnimation { duration: 150 } }
    Row {
        id: row
        anchors.centerIn: parent
        spacing: 9
        Text {
            text: Qt.formatTime(cb.now, cb.cc.h12 ? "h:mm AP" : "HH:mm")
            font.family: cb.cc.t.fontDisplay; font.pixelSize: 14; font.weight: Font.Bold
            color: cb.open ? cb.cc.t.af : cb.cc.t.tx
            anchors.verticalCenter: parent.verticalCenter
        }
        Rectangle { width: 4; height: 4; radius: 2; color: cb.open ? cb.cc.t.af : cb.cc.t.acc; anchors.verticalCenter: parent.verticalCenter }
        Text {
            text: { const s = cb.now.toLocaleDateString(Qt.locale(cb.cc.fr ? "fr_FR" : "en_GB"), "ddd d MMM"); return s.charAt(0).toUpperCase() + s.slice(1) }
            font.family: cb.cc.t.fontBody; font.pixelSize: 12; font.weight: Font.DemiBold
            color: cb.open ? cb.cc.t.af : cb.cc.t.mu
            anchors.verticalCenter: parent.verticalCenter
        }
    }
    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: (m) => { if (m.button === Qt.RightButton) cb.menuRequested(m.x, m.y); else cb.toggle() }
    }
}
