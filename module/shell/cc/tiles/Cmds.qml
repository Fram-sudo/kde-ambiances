// Mes commandes : un nom, une commande, un clic pour la lancer dans Konsole.
import QtQuick
import "../../components"
import "../.."
Item {
    id: r
    property var cc; property var tile
    property int ed: -2          // -2 rien, -1 nouvelle, 0.. ligne modifiée
    readonly property var list: { r.cc.dataRev; const apt = !!(r.cc.hw.apps || {}).apt
        return r.cc.store.cmds || (apt ? [{ n: r.cc.tr("Mettre à jour le système", "Update the system"), c: "sudo apt update && sudo apt full-upgrade" }, { n: r.cc.tr("Nettoyer les paquets inutiles", "Clean unused packages"), c: "sudo apt autoremove && sudo apt clean" }] : [{ n: r.cc.tr("Mettre à jour CachyOS", "Update CachyOS"), c: "sudo pacman -Syu" }, { n: r.cc.tr("Nettoyer le cache des paquets", "Clean the package cache"), c: "sudo paccache -r" }]) }
    function put(l) { r.cc.store.cmds = l; r.cc.saveData() }
    function start(i) { ed = i; nm.text = i >= 0 ? list[i].n : ""; cm.text = i >= 0 ? list[i].c : ""; nm.focusIt() }
    function ok() { const l = list.slice(); if (cm.text.trim()) { const o = { n: nm.text.trim() || cm.text.trim(), c: cm.text.trim() }; if (ed >= 0) l[ed] = o; else l.push(o); put(l) } ed = -2 }
    component In: Rectangle { property alias text: i.text; property string ph; signal ok(); function focusIt() { i.forceActiveFocus() } width: parent.width; height: 34; radius: 12; color: r.cc.t.surf
        Relief { cc: r.cc; sunk: true }
        TextInput { id: i; anchors.fill: parent; anchors.leftMargin: 11; anchors.rightMargin: 11; verticalAlignment: TextInput.AlignVCenter; clip: true; selectByMouse: true; color: r.cc.t.tx; font.family: r.cc.t.fontBody; font.pixelSize: 13; onAccepted: parent.ok(); Keys.onEscapePressed: r.ed = -2
            Label { cc: r.cc; muted: true; px: 13; text: parent.parent.ph; visible: !i.text; anchors.verticalCenter: parent.verticalCenter } } }
    TileHead { cc: r.cc; icon: "term"; text: r.cc.tr("Mes commandes", "My commands") }
    Label { visible: r.ed === -2; anchors.right: parent.right; cc: r.cc; bold: true; px: 13; color: r.cc.t.at; text: r.cc.tr("Ajouter", "Add"); MouseArea { anchors.fill: parent; anchors.margins: -5; cursorShape: Qt.PointingHandCursor; onClicked: r.start(-1) } }
    ListView { id: lv; visible: r.ed === -2; y: 30; width: parent.width; height: parent.height - y; clip: true; model: r.list; boundsBehavior: Flickable.StopAtBounds
        delegate: Rectangle { required property var modelData; required property int index; width: lv.width; height: 40; radius: r.cc.t.radiusTile * 0.8; color: cma.containsMouse ? r.cc.t.surf : "transparent"
            Icon { x: 10; anchors.verticalCenter: parent.verticalCenter; name: "term"; size: 17; color: r.cc.t.mu }
            Label { x: 38; width: parent.width - 110; anchors.verticalCenter: parent.verticalCenter; cc: r.cc; px: 14; bold: true; text: modelData.n }
            Label { anchors.right: parent.right; anchors.rightMargin: 11; anchors.verticalCenter: parent.verticalCenter; cc: r.cc; px: 12.5; muted: true; text: r.cc.tr("Lancer", "Run") }
            MouseArea { id: cma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; acceptedButtons: Qt.LeftButton | Qt.RightButton
                onEntered: r.cc.showTip(parent, modelData.c); onExited: r.cc.hideTip(parent)
                onClicked: (m) => { if (m.button === Qt.RightButton) r.cc.openMenu([{ sec: modelData.n }, { label: r.cc.tr("Modifier", "Edit"), icon: "edit", action: () => r.start(index) }, { label: r.cc.tr("Supprimer", "Delete"), icon: "trash", danger: true, action: () => { const l = r.list.slice(); l.splice(index, 1); r.put(l) } }], parent, m.x, m.y)
                    else r.cc.open("konsole --hold -e sh -c " + r.cc.q(modelData.c)) } } } }
    Column { visible: r.ed !== -2; y: 32; width: parent.width; spacing: 8
        In { id: nm; ph: r.cc.tr("Nom", "Name"); onOk: r.ok() }
        In { id: cm; ph: r.cc.tr("Commande, comme ssh proxmox", "Command, like ssh proxmox"); onOk: r.ok() }
        Row { spacing: 7; Chip { cc: r.cc; h: 30; active: true; text: r.cc.tr("Enregistrer", "Save"); onClicked: r.ok() } Chip { cc: r.cc; h: 30; text: r.cc.tr("Annuler", "Cancel"); onClicked: r.ed = -2 } } }
}
