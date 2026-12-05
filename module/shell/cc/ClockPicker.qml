// Choix des villes des horloges du monde (1 à 6). On tape une ville, on voit son heure actuelle,
// un clic l'ajoute ; la croix retire une ville. Recherche : open-meteo (donne le fuseau horaire).
import QtQuick
import "../components"
import ".."

Rectangle {
    id: cp
    property var cc
    radius: cc.t.radius
    color: "#59000000"
    z: 31
    MouseArea { anchors.fill: parent; onClicked: cp.cc.clocksOpen = false }
    readonly property var list: { cp.cc.dataRev; return cp.cc.store.clocks || [] }
    property var results: []
    property string status: ""
    onVisibleChanged: if (visible) { results = []; status = ""; inp.text = ""; inp.forceActiveFocus() }

    function search(name) {
        name = (name || "").trim(); if (!name) return
        status = cc.tr("Recherche…", "Searching…")
        const x = new XMLHttpRequest()
        x.onreadystatechange = () => {
            if (x.readyState !== 4) return
            let g = null; try { g = x.status === 200 ? JSON.parse(x.responseText) : null } catch (e) {}
            const res = ((g && g.results) || []).filter(c => c.timezone).map(c => ({ name: c.name, tz: c.timezone, label: [c.admin1, c.country].filter(v => v).join(", ") }))
            cp.results = res
            cp.status = g === null ? cp.cc.tr("Pas de réponse : connexion ?", "No answer: offline?") : res.length ? "" : cp.cc.tr("Aucune ville trouvée", "No city found")
            if (res.length) cp.cc.refreshTz(res.map(r => r.tz))   // heure affichée à côté de chaque résultat
        }
        x.open("GET", "https://geocoding-api.open-meteo.com/v1/search?count=6&language=" + (cc.fr ? "fr" : "en") + "&name=" + encodeURIComponent(name))
        x.send()
    }
    function add(c) {
        if (list.length >= 6 || list.some(k => k[0] === c.name && k[1] === c.tz)) return
        cc.setClocks(list.concat([[c.name, c.tz]]))
    }
    function remove(i) { if (list.length <= 1) return; const l = list.slice(); l.splice(i, 1); cc.setClocks(l) }

    Rectangle {
        anchors.centerIn: parent
        width: Math.min(420, parent.width - 40)
        height: col.height + 36
        radius: cp.cc.t.radius
        color: cp.cc.t.bg
        MouseArea { anchors.fill: parent }
        Column {
            id: col
            x: 18; y: 18
            width: parent.width - 36
            spacing: 10
            Item { width: parent.width; height: 28
                TileHead { cc: cp.cc; icon: "globe"; text: cp.cc.tr("Horloges du monde", "World clocks"); anchors.verticalCenter: parent.verticalCenter }
                Label { cc: cp.cc; muted: true; px: 11; text: cp.list.length + " / 6"; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter } }
            // villes choisies
            Repeater {
                model: cp.list
                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    width: col.width; height: 38; radius: cp.cc.t.radiusTile * 0.7; color: cp.cc.t.surf
                    Label { cc: cp.cc; bold: true; px: 13; x: 12; width: parent.width - 150; text: modelData[0]; anchors.verticalCenter: parent.verticalCenter }
                    Label { cc: cp.cc; display: true; bold: true; px: 15; text: cp.cc.timeIn(modelData[1]); anchors.right: parent.right; anchors.rightMargin: 44; anchors.verticalCenter: parent.verticalCenter }
                    Rectangle {
                        visible: cp.list.length > 1
                        width: 26; height: 26; radius: 13; anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter
                        color: xma.containsMouse ? cp.cc.t.track : "transparent"
                        Icon { anchors.centerIn: parent; name: "x"; size: 13; color: cp.cc.t.mu }
                        MouseArea { id: xma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: cp.remove(index) }
                    }
                }
            }
            // recherche
            Rectangle {
                visible: cp.list.length < 6
                width: col.width; height: 34; radius: 17; color: cp.cc.t.surf
                border.width: 1; border.color: Qt.rgba(Qt.color(cp.cc.t.tx).r, Qt.color(cp.cc.t.tx).g, Qt.color(cp.cc.t.tx).b, 0.12)
                Icon { x: 12; anchors.verticalCenter: parent.verticalCenter; name: "search"; size: 14; color: cp.cc.t.mu }
                TextInput {
                    id: inp
                    anchors.fill: parent; anchors.leftMargin: 34; anchors.rightMargin: 12
                    verticalAlignment: TextInput.AlignVCenter; clip: true; selectByMouse: true
                    color: cp.cc.t.tx; font.family: cp.cc.t.fontBody; font.pixelSize: 13
                    onAccepted: cp.search(text)
                    onTextChanged: deb.restart()
                    Keys.onEscapePressed: cp.cc.clocksOpen = false
                    Label { cc: cp.cc; muted: true; px: 13; text: cp.cc.tr("Ajouter une ville (Tokyo, Montréal…)", "Add a city (Tokyo, Montreal…)"); visible: !parent.text; anchors.verticalCenter: parent.verticalCenter }
                }
                Timer { id: deb; interval: 450; onTriggered: if (inp.text.trim().length >= 2) cp.search(inp.text) }
            }
            Label { cc: cp.cc; muted: true; px: 11; visible: cp.list.length >= 6; text: cp.cc.tr("6 villes au maximum : retire-en une pour en ajouter une autre", "6 cities max: remove one to add another") }
            Label { cc: cp.cc; muted: true; px: 12; visible: cp.status !== ""; text: cp.status }
            Repeater {
                model: cp.list.length < 6 ? cp.results : []
                delegate: Rectangle {
                    required property var modelData
                    width: col.width; height: 40; radius: cp.cc.t.radiusTile * 0.7
                    color: rma.containsMouse ? cp.cc.t.track : "transparent"
                    Column { x: 12; width: parent.width - 120; anchors.verticalCenter: parent.verticalCenter
                        Label { cc: cp.cc; bold: true; px: 13; text: modelData.name; width: parent.width }
                        Label { cc: cp.cc; muted: true; px: 11; text: modelData.label; width: parent.width } }
                    Row { anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter; spacing: 8
                        Label { cc: cp.cc; display: true; bold: true; px: 14; text: cp.cc.timeIn(modelData.tz); anchors.verticalCenter: parent.verticalCenter }
                        Icon { name: "plus"; size: 15; color: cp.cc.t.acc; anchors.verticalCenter: parent.verticalCenter } }
                    MouseArea { id: rma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { cp.add(modelData); cp.results = []; inp.text = "" } }
                }
            }
            Item { width: 1; height: 2 }
            Chip { cc: cp.cc; h: 30; text: cp.cc.tr("Terminé", "Done"); active: true; anchors.right: parent.right; onClicked: cp.cc.clocksOpen = false }
        }
    }
}
