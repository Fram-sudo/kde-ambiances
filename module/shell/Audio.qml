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
    // nom lisible d'une sortie : « Écran ASUS XG27ACDMS », « Casque USB Logitech », « Prise jack (carte mère) »...
    function prettyName(n) {
        if (!n) return ""
        const p = n.properties || {}
        const desc = n.description || n.nickname || n.name || ""
        const bus = String(p["device.bus"] || "").toLowerCase(), api = String(p["device.api"] || "").toLowerCase()
        const port = String(p["device.profile.description"] || p["api.alsa.pcm.name"] || "").toLowerCase()
        const product = p["device.product.name"] || p["device.description"] || ""
        if (/hdmi|displayport/i.test(desc + " " + port)) {
            const mon = p["api.alsa.card.longname"] && /\b([A-Z]{2,}[\w-]*\d[\w-]*)\b/.exec(desc)
            return Config.tr("Écran", "Screen") + (mon ? " " + mon[1] : " (HDMI / DisplayPort)")
        }
        if (bus === "bluetooth" || api === "bluez5") return (product || label(n)) + " (Bluetooth)"
        if (bus === "usb") return (product || label(n)) + " (USB)"
        if (/analog|jack|headphone|speaker|line/i.test(desc + " " + port)) return Config.tr("Prise jack / enceintes (carte mère)", "Jack / speakers (motherboard)")
        return label(n)
    }
    function kindText(n) {
        const s = (((n && n.description) || "") + " " + (((n && n.properties) || {})["device.bus"] || "")).toLowerCase()
        return /bluez|bluetooth/.test(s) ? "Bluetooth" : /usb/.test(s) ? "USB" : /hdmi|displayport/.test(s) ? "HDMI / DP" : Config.tr("Carte son", "Sound card")
    }
    function appName(n) {
        const p = n.properties || {}
        return p["application.name"] || p["application.process.binary"] || n.name || ""
    }
    function appIcon(n) { return (n.properties || {})["application.icon-name"] || "" }
    function deviceIcon(n) {
        const s = ((n && (n.description + " " + n.name)) || "").toLowerCase()
        return /hdmi|displayport|monitor|écran/.test(s) ? "monitor" : /head|casque|usb|bluez|airpods|buds/.test(s) ? "headphones" : "vol"
    }
}
