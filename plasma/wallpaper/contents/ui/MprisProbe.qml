// Lit l'état du lecteur actif via le module MPRIS de Plasma 6.
import QtQuick
import org.kde.plasma.private.mpris as Mpris

QtObject {
    readonly property var model: Mpris.Mpris2Model {}
    readonly property bool playing: model.currentPlayer ? model.currentPlayer.playbackStatus === Mpris.PlaybackStatus.Playing : false
}
