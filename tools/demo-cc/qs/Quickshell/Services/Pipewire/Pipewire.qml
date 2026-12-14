pragma Singleton
import QtQuick
QtObject {
  function nd(o) { return Object.assign({ audio: { volume: 0.62, muted: false }, ready: true, isStream: false, properties: {}, nickname: "" }, o) }
  readonly property var all: [
    nd({ id: 1, name: "alsa_output.usb-headset", description: "Casque USB", isSink: true }),
    nd({ id: 2, name: "alsa_output.pci-hdmi", description: "Écran HDMI", isSink: true }),
    nd({ id: 3, name: "alsa_input.usb-mic", description: "Micro USB", isSink: false, audio: { volume: 0.8, muted: false } }),
    nd({ id: 4, name: "spotify", description: "Spotify", isSink: true, isStream: true, properties: { "application.name": "Spotify", "application.icon-name": "spotify", "media.name": "Spotify" }, audio: { volume: 0.9, muted: false } }),
    nd({ id: 5, name: "firefox", description: "Firefox", isSink: true, isStream: true, properties: { "application.name": "Firefox", "application.icon-name": "firefox", "media.name": "YouTube" }, audio: { volume: 0.55, muted: false } })
  ]
  readonly property QtObject nodes: QtObject { readonly property var values: all }
  property var defaultAudioSink: all[0]
  property var defaultAudioSource: all[2]
  property var preferredDefaultAudioSink: null
  property var preferredDefaultAudioSource: null
}
