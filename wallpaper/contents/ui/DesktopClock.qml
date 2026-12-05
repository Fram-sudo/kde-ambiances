// Grande horloge du bureau, comme sur la maquette : les deux-points dans la couleur de l'ambiance,
// la date en dessous. Tailles proportionnelles à l'écran (maquette : 140 px sur un écran de 900 px).
import QtQuick

Column {
    id: c
    property var t
    property bool use12h: false
    property string lang: ""
    property real k: 1
    property date now: new Date()
    spacing: 6 * k
    Timer { interval: 1000; running: true; repeat: true; onTriggered: c.now = new Date() }
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 14 * c.k
        Text {
            renderType: Text.CurveRendering   // vectoriel : net à toute taille et densité
            id: big
            textFormat: Text.StyledText
            text: {
                const H = c.now.getHours(), h = c.use12h ? String((H + 11) % 12 + 1) : Qt.formatTime(c.now, "HH"), m = Qt.formatTime(c.now, "mm")
                return h + '<font color="' + c.t.acc + '">:</font>' + m
            }
            font.family: c.t.fontDisplay; font.pixelSize: 140 * c.k; font.weight: Font.Bold
            font.letterSpacing: -4 * c.k
            color: c.t.tx
        }
        Text {
            renderType: Text.CurveRendering   // vectoriel : net à toute taille et densité
            visible: c.use12h
            anchors.baseline: big.baseline
            text: c.now.getHours() < 12 ? "AM" : "PM"
            font.family: c.t.fontDisplay; font.pixelSize: 38 * c.k; font.weight: Font.Bold; color: c.t.acc
        }
    }
    Text {
            renderType: Text.CurveRendering   // vectoriel : net à toute taille et densité
        anchors.horizontalCenter: parent.horizontalCenter
        text: c.now.toLocaleDateString(Qt.locale(c.lang || String(Qt.locale().uiLanguages[0] || Qt.locale().name).replace("-", "_")), "dddd d MMMM yyyy").replace(/(^|\s)(\S)/g, (a, s, l) => s + l.toUpperCase())
        font.family: c.t.fontBody; font.pixelSize: 21 * c.k
        color: c.t.mu
    }
}
