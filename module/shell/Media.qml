pragma Singleton
// Ce qui joue en ce moment (MPRIS : Spotify, Firefox avec Deezer ou YouTube, VLC...).
// Plusieurs lecteurs en même temps : on prend celui qui a (re)commencé à jouer le plus récemment,
// pas le premier de la liste (un lecteur qui se croit encore « en lecture » ne bloque plus les autres).
// Sinon, le dernier utilisé.
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: md
    property var last: null
    property var started: ({})          // clé du lecteur → moment où il a commencé à jouer (ms)
    readonly property var players: Mpris.players.values
    function key(p) { return String(p.dbusName || p.identity || "") }
    function mark(p) { const s = Object.assign({}, md.started); s[md.key(p)] = Date.now(); md.started = s }
    readonly property var player: {
        const on = players.filter(p => p.isPlaying)
        if (on.length) return on.reduce((a, b) => (md.started[md.key(b)] || 0) > (md.started[md.key(a)] || 0) ? b : a)
        return (players.indexOf(last) >= 0 ? last : null) || players[0] || null
    }
    readonly property bool playing: !!player && player.isPlaying
    onPlayerChanged: if (player) last = player
    // suit chaque lecteur : départ de la lecture, ou nouveau morceau pendant la lecture
    Instantiator {
        model: Mpris.players.values
        delegate: Connections {
            required property var modelData
            target: modelData
            function onIsPlayingChanged() { if (modelData.isPlaying) md.mark(modelData) }
            function onPlaybackStateChanged() { if (modelData.isPlaying) md.mark(modelData) }
            function onTrackTitleChanged() { if (modelData.isPlaying) md.mark(modelData) }
            Component.onCompleted: if (modelData.isPlaying) md.mark(modelData)
        }
    }
}
