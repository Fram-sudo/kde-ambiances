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
    // colonnes du tableau : nom | CPU | mémoire | bouton (mêmes positions pour l'en-tête et les lignes)
    readonly property real colBtn: 22
    readonly property real colMem: 64
    readonly property real colCpu: 58
    readonly property real xMem: width - colBtn - 8 - colMem
    readonly property real xCpu: xMem - 10 - colCpu
    Item { id: head; width: parent.width; height: 18
        TileHead { cc: r.cc; icon: "list"; text: r.cc.tr("Processus", "Processes") } }
    Item { id: cols; y: head.height + 6; width: parent.width; height: 16
        Label { cc: r.cc; muted: true; bold: true; px: 11.5; text: r.cc.tr("NOM", "NAME"); x: 0; width: r.xCpu - 10; font.letterSpacing: 0.6 }
        Label { cc: r.cc; muted: true; bold: true; px: 11.5; text: "CPU"; x: r.xCpu; width: r.colCpu; horizontalAlignment: Text.AlignRight; font.letterSpacing: 0.6 }
        Label { cc: r.cc; muted: true; bold: true; px: 11.5; text: r.cc.tr("MÉMOIRE", "MEMORY"); x: r.xMem; width: r.colMem; horizontalAlignment: Text.AlignRight; font.letterSpacing: 0.6 } }
    Rectangle { y: cols.y + cols.height + 2; width: parent.width; height: 1; color: r.cc.t.mu; opacity: 0.18 }
    ListView {
        id: procList
        y: cols.y + cols.height + 5; width: parent.width; height: parent.height - y
        clip: true; model: r.procs; boundsBehavior: Flickable.StopAtBounds
        delegate: Item {
            required property var modelData
            required property int index
            width: ListView.view.width; height: 26
            Rectangle { anchors.fill: parent; radius: 6; color: r.cc.t.tx; opacity: index % 2 ? 0.035 : 0 }   // lignes alternées
            MouseArea { anchors.fill: parent; acceptedButtons: Qt.RightButton; onClicked: (m) => r.cc.openMenu(r.menu(modelData), parent, m.x, m.y) }
            Label { cc: r.cc; bold: true; px: 13.5; x: 4; width: r.xCpu - 14; anchors.verticalCenter: parent.verticalCenter
                text: modelData.name + (modelData.nice > 0 ? r.cc.tr("  · basse", "  · low") : modelData.nice < 0 ? r.cc.tr("  · haute", "  · high") : "") }
            Label { cc: r.cc; bold: true; px: 13.5; x: r.xCpu; width: r.colCpu; horizontalAlignment: Text.AlignRight; anchors.verticalCenter: parent.verticalCenter
                font.features: { "tnum": 1 }
                text: String(modelData.cpu.toFixed(1)).replace(".", r.cc.fr ? "," : ".") + " %" }
            Label { cc: r.cc; muted: true; px: 13.5; x: r.xMem; width: r.colMem; horizontalAlignment: Text.AlignRight; anchors.verticalCenter: parent.verticalCenter
                font.features: { "tnum": 1 }
                text: r.cc.fmtBytes(modelData.rssMb * 1048576) }
            IconButton { cc: r.cc; size: 20; round: true; icon: "x"; x: parent.width - r.colBtn; anchors.verticalCenter: parent.verticalCenter; tip: r.cc.tr("Fermer ", "Quit ") + modelData.name
                onClicked: r.cc.openMenu(r.menu(modelData), this, 0, height) }
        }
    }
    ScrollHint { target: procList; color: r.cc.tileBg; accent: r.cc.t.acc }
}
