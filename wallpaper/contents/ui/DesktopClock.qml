// Grande horloge du bureau, comme sur la maquette : les deux-points dans la couleur de l'ambiance,
// la date en dessous. Tailles proportionnelles à l'écran (104 px sur un écran de 900 px).
// Rendu de texte normal de Qt (le rendu « vectoriel » abîmait les polices variables : encoches).
import QtQuick

Column {
    id: c
    property var t
    property bool use12h: false
    property string lang: ""
    property real k: 1
    property int shift: 0          // minutes d'écart avec l'heure de l'ordinateur (autre fuseau, réglages)
    property string zoneLabel: ""   // ville du fuseau, affichée après la date
    property date now: new Date(Date.now() + shift * 60000)
    spacing: 5 * k
    Timer { interval: 1000; running: true; repeat: true; onTriggered: c.now = new Date(Date.now() + c.shift * 60000) }
    // chaque chiffre a sa propre case, de la largeur du chiffre le plus large : rien ne se
    // chevauche, et l'heure ne bouge pas d'une minute à l'autre. Les deux-points ont leur case,
    // avec un petit espace de chaque côté.
    FontMetrics { id: fm; font: big0.font }
    readonly property real px: 104 * k
    readonly property real digitW: {
        let w = 0
        for (const d of "0123456789") w = Math.max(w, fm.tightBoundingRect(d).width)
        return Math.ceil(w + px * 0.07)
    }
    readonly property real colonW: Math.ceil(fm.tightBoundingRect(":").width + px * 0.18)
    readonly property string hh: use12h ? String((now.getHours() + 11) % 12 + 1) : String(now.getHours()).padStart(2, "0")
    readonly property string mm: String(now.getMinutes()).padStart(2, "0")
    // zone réellement dessinée (sans le vide que la police réserve au-dessus des chiffres pour les
    // accents) : du haut des chiffres au bas de la date. Le flou derrière l'heure se centre dessus.
    FontMetrics { id: fmd; font: dateT.font }
    readonly property real inkTop: big0.baselineOffset + fm.tightBoundingRect("0").y
    readonly property real inkBottom: dateT.y + dateT.baselineOffset + fmd.descent * 0.6
    readonly property real inkCenter: (inkTop + inkBottom) / 2
    readonly property real inkHeight: inkBottom - inkTop
    Text { id: big0; visible: false; renderType: Text.NativeRendering; text: "0"; font.family: c.t.fontDisplay; font.pixelSize: c.px; font.weight: c.t.clockWeight || Font.Bold }   // police sans gras (Hanabi) : pas de faux gras qui déborde
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 0
        Repeater {
            model: (c.hh + ":" + c.mm).split("")
            delegate: Item {
                required property string modelData
                readonly property bool colon: modelData === ":"
                width: colon ? c.colonW : c.digitW
                height: ch.height
                Text {
                    id: ch
                    // centré dans sa case selon l'encre réelle du glyphe (pas sa chasse)
                    x: (parent.width - fm.tightBoundingRect(parent.modelData).width) / 2 - fm.tightBoundingRect(parent.modelData).x
                    text: parent.modelData
                    renderType: Text.NativeRendering   // net à toutes les tailles
                    font: big0.font
                    color: parent.colon ? (c.t.clockAcc || c.t.acc) : (c.t.clockTx || c.t.tx)
                }
            }
        }
        Item { width: c.use12h ? 14 * c.k : 0; height: 1 }
        Text {
            id: ampm
            visible: c.use12h
            y: big0.baselineOffset - baselineOffset
            text: c.now.getHours() < 12 ? "AM" : "PM"
            renderType: Text.NativeRendering
            font.family: c.t.fontDisplay; font.pixelSize: 30 * c.k; font.weight: Font.Bold; color: c.t.acc
        }
    }
    Text {
        id: dateT
        anchors.horizontalCenter: parent.horizontalCenter
        text: c.now.toLocaleDateString(Qt.locale(c.lang || String(Qt.locale().uiLanguages[0] || Qt.locale().name).replace("-", "_")), "dddd d MMMM yyyy").replace(/(^|\s)(\S)/g, (a, s, l) => s + l.toUpperCase())
              + (c.zoneLabel ? "  ·  " + c.zoneLabel : "")
        renderType: Text.NativeRendering
        font.family: c.t.fontBody; font.pixelSize: 17 * c.k
        color: c.t.clockMu || c.t.mu
    }
}
