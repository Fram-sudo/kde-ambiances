// Serveurs : est-ce qu'ils répondent, et en combien de temps. Adresse seule = ping, « adresse:port » = connexion.
import QtQuick
import "../../components"
import "../.."
Item {
    id: r
    property var cc; property var tile
    property bool add: false
    property var ms: ({})
    readonly property var list: { r.cc.dataRev; return r.cc.store.servers || [] }
    readonly property int down: list.filter(s => ms[s.h] === -1).length
    function check() { const l = list.slice(); if (!l.length) return; r.cc.helper("servers " + l.map(s => r.cc.q(s.h)).join(" "), o => { if (!o) return; const m = {}; l.forEach((s, i) => m[s.h] = o[i]); r.ms = m }) }
    onListChanged: check()
    Timer { interval: 15000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.check() }
    function save() { const h = ho.text.trim(); if (h) { r.cc.store.servers = list.concat([{ n: nm.text.trim() || h, h: h }]); r.cc.saveData() } nm.text = ""; ho.text = ""; add = false }
    component In: Rectangle { property alias text: i.text; property string ph; signal ok(); width: parent.width; height: 32; radius: 12; color: r.cc.t.surf
        Relief { cc: r.cc; sunk: true }
        TextInput { id: i; anchors.fill: parent; anchors.leftMargin: 11; anchors.rightMargin: 11; verticalAlignment: TextInput.AlignVCenter; clip: true; selectByMouse: true; color: r.cc.t.tx; font.family: r.cc.t.fontBody; font.pixelSize: 13; onAccepted: parent.ok(); Keys.onEscapePressed: r.add = false
            Label { cc: r.cc; muted: true; px: 13; text: parent.parent.ph; visible: !i.text; anchors.verticalCenter: parent.verticalCenter } } }
    TileHead { cc: r.cc; icon: "ssd"; text: r.cc.tr("Serveurs", "Servers") }
    Row { anchors.right: parent.right; spacing: 8
        Label { visible: r.width > 290 && r.list.length > 0; cc: r.cc; px: 13; muted: true; text: !r.down ? r.cc.tr("Tout répond", "All up") : r.down === 1 ? r.cc.tr("1 ne répond pas", "1 is down") : r.down + r.cc.tr(" ne répondent pas", " are down"); anchors.verticalCenter: parent.verticalCenter }
        IconButton { y: -4; cc: r.cc; size: 26; round: true; icon: r.add ? "x" : "plus"; tip: r.cc.tr("Ajouter un serveur", "Add a server"); onClicked: r.add = !r.add } }
    Label { visible: !r.list.length && !r.add; y: 34; width: parent.width; wrapMode: Text.WordWrap; maximumLineCount: 3; cc: r.cc; muted: true; px: 13; text: r.cc.tr("Ajoute ton Proxmox, ton NAS ou un site avec le +", "Add your Proxmox, NAS or a website with +") }
    ListView { id: lv; visible: !r.add; y: 32; width: parent.width; height: parent.height - y; clip: true; model: r.list; boundsBehavior: Flickable.StopAtBounds
        delegate: Item { required property var modelData; required property int index; readonly property var v: r.ms[modelData.h]; width: lv.width; height: 30
            Rectangle { x: 2; width: 10; height: 10; radius: 5; anchors.verticalCenter: parent.verticalCenter; color: v === undefined ? r.cc.t.line : v < 0 ? "#ef5350" : "#35c46b" }
            Label { x: 24; width: parent.width - 130; anchors.verticalCenter: parent.verticalCenter; cc: r.cc; px: 14; bold: true; text: modelData.n }
            Label { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; cc: r.cc; px: 13; muted: true; text: v === undefined ? "..." : v < 0 ? r.cc.tr("Ne répond pas", "Down") : (v < 10 ? v.toFixed(1).replace(".", r.cc.fr ? "," : ".") : Math.round(v)) + " ms" }
            MouseArea { anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton; cursorShape: Qt.PointingHandCursor; onEntered: r.cc.showTip(parent, modelData.h); onExited: r.cc.hideTip(parent)
                onClicked: (m) => { if (m.button === Qt.LeftButton) { if (/^https?:/.test(modelData.h)) r.cc.open("xdg-open " + r.cc.q(modelData.h)); return } r.cc.openMenu([{ sec: modelData.n }, { label: r.cc.tr("Retirer", "Remove"), icon: "trash", danger: true, action: () => { const l = r.list.slice(); l.splice(index, 1); r.cc.store.servers = l; r.cc.saveData() } }], parent, m.x, m.y) } } } }
    Column { visible: r.add; y: 32; width: parent.width; spacing: 7
        In { id: nm; ph: r.cc.tr("Nom, comme Proxmox", "Name, like Proxmox"); onOk: r.save() }
        In { id: ho; ph: r.cc.tr("192.168.1.20:8006 ou https://...", "192.168.1.20:8006 or https://..."); onOk: r.save() }
        Chip { visible: r.height > 140; cc: r.cc; h: 28; active: true; text: r.cc.tr("Ajouter", "Add"); onClicked: r.save() } }
}
