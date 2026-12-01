import QtQuick
import org.kde.plasma.private.mpris as Mpris
QtObject {
    readonly property var model: Mpris.Mpris2Model {}
    readonly property bool playing: model.currentPlayer ? model.currentPlayer.playbackStatus === Mpris.PlaybackStatus.Playing : false
}
