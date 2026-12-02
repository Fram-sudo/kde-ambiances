// Un lecteur MPRIS est-il en lecture ? (n'importe lequel, pas seulement le « courant »)
import QtQuick
import org.kde.plasma.private.mpris as Mpris

Item {
    id: pr
    readonly property var model: Mpris.Mpris2Model {}
    property bool playing: false
    function check() {
        let on = false
        for (let i = 0; i < rep.count; i++) { const it = rep.itemAt(i); if (it && it.st === Mpris.PlaybackStatus.Playing) on = true }
        if (!on && model.currentPlayer) on = model.currentPlayer.playbackStatus === Mpris.PlaybackStatus.Playing
        playing = on
    }
    Repeater {
        id: rep
        model: pr.model
        delegate: Item { required property var model; readonly property int st: model.playbackStatus !== undefined ? model.playbackStatus : -1; onStChanged: pr.check() }
        onCountChanged: pr.check()
    }
    Timer { interval: 2000; running: true; repeat: true; onTriggered: pr.check() }
}
