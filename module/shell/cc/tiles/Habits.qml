// Habitudes de la semaine : coche les jours. Clic sur un nom pour le changer, + pour en ajouter.
import QtQuick
import "../../components"
import "../.."
Item {
    id: r
    property var cc; property var tile
    readonly property var list: { r.cc.dataRev; return r.cc.store.habits || [{ n: r.cc.tr("Sport", "Sport"), d: {} }, { n: r.cc.tr("Lecture", "Reading"), d: {} }, { n: r.cc.tr("Boire de l'eau", "Drink water"), d: {} }] }
    readonly property date mon: { const t = Info.now; return new Date(t.getFullYear(), t.getMonth(), t.getDate() - (t.getDay() + 6) % 7) }
    function key(i) { const d = new Date(mon.getFullYear(), mon.getMonth(), mon.getDate() + i); return d.getFullYear() + "-" + (d.getMonth() + 1) + "-" + d.getDate() }
    function put(l) { r.cc.store.habits = l; r.cc.saveData() }
    function copy() { return JSON.parse(JSON.stringify(list)) }
    readonly property int rowsN: Math.max(1, Math.floor((height - 30) / 32))
    TileHead { cc: r.cc; icon: "check"; text: r.cc.tr("Habitudes", "Habits") }
    IconButton { anchors.right: parent.right; y: -5; cc: r.cc; size: 28; round: true; icon: "plus"; visible: r.list.length < 8; tip: r.cc.tr("Ajouter une habitude", "Add a habit"); onClicked: { const l = r.copy(); l.push({ n: r.cc.tr("Nouvelle", "New"), d: {} }); r.put(l) } }
    Column { y: 32; width: parent.width; spacing: 7
        Repeater { model: r.list.slice(0, r.rowsN)
            delegate: Item { id: hr; required property var modelData; required property int index; width: parent.width; height: 25
                HoverHandler { id: hh }
                TextInput { text: hr.modelData.n; width: parent.width - 7 * 30 - 8; anchors.verticalCenter: parent.verticalCenter; clip: true; selectByMouse: true; color: r.cc.t.tx; font.family: r.cc.t.fontBody; font.pixelSize: 14; font.weight: Font.DemiBold
                    onEditingFinished: { const v = text.trim(); if (v === hr.modelData.n) return; const l = r.copy(); if (v) l[hr.index].n = v.slice(0, 30); else l.splice(hr.index, 1); r.put(l) } }
                Row { anchors.right: parent.right; spacing: 5
                    Repeater { model: r.cc.fr ? ["L", "M", "M", "J", "V", "S", "D"] : ["M", "T", "W", "T", "F", "S", "S"]
                        delegate: Rectangle { required property string modelData; required property int index; readonly property bool on: !!hr.modelData.d[r.key(index)]; width: 25; height: 25; radius: 8; color: on ? r.cc.t.acc : hm.containsMouse ? r.cc.t.track : r.cc.t.surf
                            Relief { cc: r.cc; tone: parent.on ? "accent" : "face"; pressed: hm.pressed }
                            border.width: index === (Info.now.getDay() + 6) % 7 && !on ? 1.5 : 0; border.color: r.cc.t.line
                            Label { anchors.centerIn: parent; cc: r.cc; px: 11; bold: true; text: modelData; color: parent.on ? r.cc.t.af : r.cc.t.mu }
                            Hint { text: hr.modelData.n + (r.cc.fr ? " : " : ": ") + new Date(r.mon.getFullYear(), r.mon.getMonth(), r.mon.getDate() + parent.index).toLocaleDateString(Qt.locale(r.cc.fr ? "fr_FR" : "en_GB"), "dddd"); sub: parent.on ? r.cc.tr("Réussi, clique pour annuler", "Done, click to undo") : r.cc.tr("Clique si c'est fait", "Click if it's done") }
                            MouseArea { id: hm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { const l = r.copy(), k = r.key(parent.index); if (l[hr.index].d[k]) delete l[hr.index].d[k]; else l[hr.index].d[k] = 1; r.put(l) } } } } } } } }
}
