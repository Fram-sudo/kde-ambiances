// Processus les plus gourmands. Croix ou clic droit : terminer, forcer l'arrêt, priorité.
import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    property var procs: []
    function refresh() { r.cc.helper("procs", o => { if (o) r.procs = o }) }
    Timer { interval: 3000; repeat: true; running: r.cc.expanded; triggeredOnStart: true; onTriggered: r.refresh() }
    function menu(p) {
        const T = r.cc.tr, prio = p.nice > 0 ? "low" : p.nice < 0 ? "high" : "normal"
        return [{ sec: p.name + " (" + p.pid + ")" },
                { label: T("Terminer", "End"), icon: "x", action: () => r.cc.helper("kill " + p.pid + " term", r.refresh) },
                { label: T("Forcer l'arrêt", "Force quit"), icon: "skull", danger: true, action: () => r.cc.confirm(T("Forcer l'arrêt de ", "Force quit ") + p.name + " ?", () => r.cc.helper("kill " + p.pid + " kill", r.refresh)) },
                { sep: true }, { sec: T("Priorité", "Priority") },
                { label: T("Basse", "Low"), checked: prio === "low", action: () => r.cc.helper("renice " + p.pid + " low", r.refresh) },
                { label: T("Normale", "Normal"), checked: prio === "normal", action: () => r.cc.helper("renice " + p.pid + " normal", r.refresh) },
                { label: T("Haute (mot de passe)", "High (password)"), checked: prio === "high", action: () => r.cc.helper("renice " + p.pid + " high", r.refresh) }]
    }
    Item { id: head; width: parent.width; height: 18
        TileHead { cc: r.cc; icon: "list"; text: r.cc.tr("Processus", "Processes") }
        Label { anchors.right: parent.right; cc: r.cc; muted: true; px: 11; text: "CPU · RAM" } }
    ListView {
        id: procList
        y: head.height + 4; width: parent.width; height: parent.height - y
        clip: true; model: r.procs; boundsBehavior: Flickable.StopAtBounds
        delegate: Item {
            required property var modelData
            width: ListView.view.width; height: 25
            MouseArea { anchors.fill: parent; acceptedButtons: Qt.RightButton; onClicked: (m) => r.cc.openMenu(r.menu(modelData), parent, m.x, m.y) }
            Label { cc: r.cc; bold: true; px: 12; text: modelData.name + (modelData.nice > 0 ? r.cc.tr("  · basse", "  · low") : modelData.nice < 0 ? r.cc.tr("  · haute", "  · high") : ""); width: parent.width - 160; anchors.verticalCenter: parent.verticalCenter }
            Label { cc: r.cc; bold: true; px: 12; x: parent.width - 150; width: 56; horizontalAlignment: Text.AlignRight; text: String(modelData.cpu).replace(".", r.cc.fr ? "," : ".") + " %"; anchors.verticalCenter: parent.verticalCenter }
            Label { cc: r.cc; muted: true; px: 12; x: parent.width - 90; width: 60; horizontalAlignment: Text.AlignRight; text: r.cc.fmtBytes(modelData.rssMb * 1048576); anchors.verticalCenter: parent.verticalCenter }
            IconButton { cc: r.cc; size: 20; round: true; icon: "x"; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; tip: r.cc.tr("Fermer ", "Quit ") + modelData.name
                onClicked: r.cc.openMenu(r.menu(modelData), this, 0, height) }
        }
    }
    ScrollHint { target: procList; color: r.cc.tileBg; accent: r.cc.t.acc }
}
