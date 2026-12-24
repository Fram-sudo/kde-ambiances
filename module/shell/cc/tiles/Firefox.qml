import QtQuick
import "../../components"
import "../.."
Item {
    id: r
    property var cc; property var tile
    readonly property int n: (Bridge.windows || []).filter(w => /firefox/i.test(w.appId || w.cls || "")).length
    BigRow { cc: r.cc; anchors.fill: parent; app: "firefox"; title: "Firefox"; sub: r.width > 220 ? (r.n ? r.n + (r.n > 1 ? r.cc.tr(" fenêtres", " windows") : r.cc.tr(" fenêtre", " window")) : r.cc.tr("Fermé", "Closed")) : ""
        IconButton { cc: r.cc; size: 36; icon: "plus"; tip: r.cc.tr("Nouvelle fenêtre (Ctrl + N)", "New window (Ctrl + N)"); onClicked: { r.cc.open("firefox --new-window") } }
        IconButton { cc: r.cc; size: 36; icon: "shield"; tip: r.cc.tr("Navigation privée (Ctrl + Maj + P)", "Private window (Ctrl + Shift + P)"); onClicked: { r.cc.open("firefox --private-window") } } }
}
