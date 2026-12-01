import QtQuick

Column {
    id: c
    property var t
    property bool use12h: false
    property date now: new Date()
    spacing: 2
    Timer { interval: 1000; running: true; repeat: true; onTriggered: c.now = new Date() }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.formatTime(c.now, c.use12h ? "h:mm" : "HH:mm")
        font.family: c.t.fontDisplay; font.pixelSize: 96; font.weight: Font.Bold
        color: c.t.tx
        Text {
            anchors.left: parent.right; anchors.leftMargin: 8; anchors.baseline: parent.baseline
            visible: c.use12h
            text: Qt.formatTime(c.now, "AP")
            font.family: c.t.fontDisplay; font.pixelSize: 28; font.weight: Font.Bold; color: c.t.acc
        }
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: { const s = c.now.toLocaleDateString(Qt.locale(), "dddd d MMMM"); return s.charAt(0).toUpperCase() + s.slice(1); }
        font.family: c.t.fontBody; font.pixelSize: 20; font.weight: Font.DemiBold
        color: c.t.mu
    }
}
