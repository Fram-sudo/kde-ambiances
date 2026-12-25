// Dossiers rapides : ceux de l'ordinateur, plus les tiens (glisser depuis Dolphin, clic droit pour retirer).
import QtQuick
import "../../components"
import "../.."
Item {
    id: r
    property var cc; property var tile
    property var base: []
    Component.onCompleted: r.cc.helper("folders", o => { if (o) r.base = o })
    readonly property var mine: { r.cc.dataRev; return r.cc.store.folders || [] }
    readonly property var all: mine.map(p => ({ path: p, fr: p.split("/").pop(), en: p.split("/").pop(), icon: "folder", mine: true })).concat(base)
    readonly property int n: Math.max(2, Math.min(all.length, Math.floor((width + 9) / 104)))
    DropArea { anchors.fill: parent; onDropped: (d) => { const l = r.mine.slice(); (d.urls || []).forEach(u => { const p = decodeURIComponent(String(u).replace("file://", "")).replace(/\/$/, ""); if (l.indexOf(p) < 0) l.unshift(p) }); r.cc.store.folders = l.slice(0, 6); r.cc.saveData() } }
    Row { anchors.fill: parent; spacing: 9
        Repeater { model: r.all.slice(0, r.n)
            delegate: CardButton { required property var modelData; cc: r.cc; strong: true; stacked: true; icon: modelData.icon; text: r.cc.fr ? modelData.fr : modelData.en; tip: text; tipSub: modelData.path
                width: (r.width - (r.n - 1) * 9) / r.n; height: r.height; onClicked: r.cc.open("xdg-open " + r.cc.q(modelData.path))
                menu: modelData.mine ? () => [{ label: r.cc.tr("Retirer ce dossier", "Remove this folder"), icon: "trash", danger: true, action: () => { r.cc.store.folders = r.mine.filter(x => x !== modelData.path); r.cc.saveData() } }] : null } } }
}
