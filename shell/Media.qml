pragma Singleton
// Ce qui joue en ce moment (MPRIS : Spotify, Firefox avec Deezer ou YouTube, VLC...).
// On prend le lecteur qui joue ; sinon le dernier utilisé.
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: md
    property var last: null
    readonly property var players: Mpris.players.values
    readonly property var player: players.find(p => p.isPlaying) || (players.indexOf(last) >= 0 ? last : null) || players[0] || null
    readonly property bool playing: !!player && player.isPlaying
    onPlayerChanged: if (player) last = player
}
