// Pipette : choisis une couleur à l'écran, son code est copié.
import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    property var picked: { r.cc.dataRev; return r.cc.store.colors || [] }
    IconButton { id: b; cc: r.cc; size: 36; active: true; icon: "pipette"; anchors.verticalCenter: parent.verticalCenter
        tip: r.cc.tr("Pipette de couleur", "Color picker")
        onClicked: { r.cc.requestClose(); r.cc.helper("pick", o => { if (o && o.ok) { const c = [o.color].concat(r.picked.filter(x => x !== o.color)).slice(0, 5); r.cc.store.colors = c; r.cc.saveData() } }) } }
    Row {
        anchors.left: b.right; anchors.leftMargin: 8; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; spacing: 5
        Repeater { model: 5
            delegate: Rectangle { required property int index
                width: (parent.width - 20) / 5; height: 30; radius: 8
                color: r.picked[index] || "transparent"; border.width: 1; border.color: r.cc.t.bd
                MouseArea { anchors.fill: parent; hoverEnabled: true; enabled: !!r.picked[index]
                    onEntered: r.cc.showTip(parent, r.picked[index] + r.cc.tr(" (clic pour copier)", " (click to copy)")); onExited: r.cc.hideTip(parent)
                    onClicked: r.cc.sh("wl-copy " + r.cc.q(r.picked[index])) } } }
    }
}
