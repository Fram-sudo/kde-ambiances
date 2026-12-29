// Volume (PipeWire) et luminosité de l'écran en cours d'utilisation (Lum.qml).
import QtQuick
import "../../components"
import "../.."
Item {
    id: r
    property var cc; property var tile
    readonly property bool tall: height > width * 0.8
    readonly property bool want: r.cc.expanded && r.visible
    property bool counted: false
    function follow(on) { if (on !== counted) { counted = on; Lum.users += on ? 1 : -1 } }
    onWantChanged: follow(want)
    Component.onCompleted: follow(want)
    Component.onDestruction: follow(false)
    readonly property bool dead: Lum.loaded && !Lum.ok      // toujours affichée ; sans réponse de l'écran, un message explique quoi faire
    readonly property real a: tall ? (width - 10) / 2 : width
    readonly property real b: tall ? height : Math.min(56, (height - 9) / 2)
    FatSlider { cc: r.cc; vertical: r.tall; width: r.a; height: r.b; y: r.tall ? 0 : (parent.height - 2 * r.b - 9) / 2; radius: Theme.rc; icon: Audio.muted ? "volx" : "vol"; value: Audio.volume * 100
        onMoved: (v) => Audio.setVolume(v / 100); onIconClicked: Audio.toggleMute() }
    FatSlider { id: lum; cc: r.cc; vertical: r.tall; width: r.a; height: r.b; x: r.tall ? r.a + 10 : 0; y: r.tall ? 0 : (parent.height - 2 * r.b - 9) / 2 + r.b + 9; radius: Theme.rc; icon: "sun"; value: Lum.value
        opacity: r.dead ? 0.45 : 1
        onMoved: (v) => Lum.set(v)
        // plusieurs écrans : le nom de celui qu'on règle, et un clic sur le soleil passe au suivant
        onIconClicked: if (Lum.screens.length > 1) { Lum.next(); r.cc.toast(Lum.name) }
        label: Lum.screens.length > 1 ? Lum.name : r.cc.tr("Luminosité", "Brightness")
        tipSub: Lum.screens.length > 1 ? r.cc.tr("Clic sur le soleil : régler l'autre écran", "Click the sun: switch screen") : r.cc.tr("Glisse, ou tourne la molette", "Drag, or scroll")
        HoverHandler { enabled: r.dead; onHoveredChanged: if (hovered) r.cc.showTip(lum, r.cc.tr("L'écran ne répond pas : active DDC/CI dans son menu", "Screen not responding: enable DDC/CI in its menu")); else r.cc.hideTip(lum) } }
}
