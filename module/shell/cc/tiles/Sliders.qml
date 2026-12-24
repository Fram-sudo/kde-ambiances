// Volume (PipeWire) et luminosité (DDC/CI pour un écran externe, rétroéclairage pour un portable).
import QtQuick
import "../../components"
import "../.."
Item {
    id: r
    property var cc; property var tile
    property real bright: 70
    property bool ddc: !!r.cc.hw.ddc
    readonly property bool hasBright: true   // toujours affichée ; sans réponse de l'écran, un message explique quoi faire
    property bool ddcFailed: false
    readonly property bool tall: height > width * 0.8
    Component.onCompleted: if (!r.cc.hw.backlight) r.cc.helper("ddc-get", o => { if (o && o.brightness != null) { r.bright = o.brightness; r.ddc = true } else r.ddcFailed = true })
    property bool sending: false
    property bool again: false
    function pushBright() {
        if (r.sending) { r.again = true; return }
        r.sending = true
        r.cc.helper((r.ddc ? "ddc-set " : "backlight-set ") + Math.round(r.bright), () => { r.sending = false; if (r.again) { r.again = false; r.pushBright() } })
    }
    Timer { id: brightDebounce; interval: 15; onTriggered: r.pushBright() }
    readonly property real a: tall ? (width - 10) / 2 : width
    readonly property real b: tall ? height : Math.min(56, (height - 9) / 2)
    FatSlider { cc: r.cc; vertical: r.tall; width: r.a; height: r.b; y: r.tall ? 0 : (parent.height - 2 * r.b - 9) / 2; radius: Theme.rc; icon: Audio.muted ? "volx" : "vol"; value: Audio.volume * 100
        onMoved: (v) => Audio.setVolume(v / 100); onIconClicked: Audio.toggleMute() }
    FatSlider { id: lum; cc: r.cc; vertical: r.tall; width: r.a; height: r.b; x: r.tall ? r.a + 10 : 0; y: r.tall ? 0 : (parent.height - 2 * r.b - 9) / 2 + r.b + 9; radius: Theme.rc; icon: "sun"; value: r.bright
        opacity: r.ddcFailed && !r.ddc ? 0.45 : 1
        onMoved: (v) => { r.bright = v; brightDebounce.restart() }
        HoverHandler { enabled: r.ddcFailed && !r.ddc; onHoveredChanged: if (hovered) r.cc.showTip(lum, r.cc.tr("L'écran ne répond pas : active DDC/CI dans son menu", "Screen not responding: enable DDC/CI in its menu")); else r.cc.hideTip(lum) } }
}
