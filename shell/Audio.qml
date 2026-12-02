pragma Singleton
// Son, directement depuis PipeWire : appareils, volumes, applis qui jouent. Tout est en direct,
// sans interroger le système en boucle.
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: au
    readonly property var nodes: Pipewire.nodes.values
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property var sinks: nodes.filter(n => n.audio && n.isSink && !n.isStream)
    readonly property var sources: nodes.filter(n => n.audio && !n.isSink && !n.isStream && !/\.monitor$/.test(n.name || ""))
    // applis qui jouent du son (flux de lecture)
    readonly property var streams: nodes.filter(n => n.audio && n.isSink && n.isStream)
    PwObjectTracker { objects: au.sinks.concat(au.sources).concat(au.streams) }

    readonly property real volume: sink && sink.audio ? sink.audio.volume : 0
    readonly property bool muted: sink && sink.audio ? sink.audio.muted : false
    function setVolume(v) { if (sink && sink.audio) sink.audio.volume = Math.max(0, Math.min(1, v)) }
    function toggleMute() { if (sink && sink.audio) sink.audio.muted = !sink.audio.muted }
    function setDefaultSink(n) { Pipewire.preferredDefaultAudioSink = n }
    function setDefaultSource(n) { Pipewire.preferredDefaultAudioSource = n }

    function label(n) {
        if (!n) return ""
        const d = n.description || n.nickname || n.name || ""
        return d.replace(/(Analog|Digital) (Stereo|Surround).*$/i, "").replace(/\s+(Output|Input)$/i, "").trim() || d
    }
    function appName(n) {
        const p = n.properties || {}
        return p["application.name"] || p["application.process.binary"] || n.name || ""
    }
    function appIcon(n) { return (n.properties || {})["application.icon-name"] || "" }
    function deviceIcon(n) {
        const s = ((n && (n.description + " " + n.name)) || "").toLowerCase()
        return /head|casque|usb|bluez|airpods|buds/.test(s) ? "headphones" : /hdmi|displayport|monitor|écran/.test(s) ? "monitor" : "vol"
    }
}
