pragma Singleton
import QtQuick
import Quickshell
QtObject {
  property QtObject player: QtObject {
    property string identity: "Spotify"; property string desktopEntry: "spotify"
    property string trackTitle: "Midnight Window"; property string trackArtist: "Rainy Loops"; property string trackAlbum: "City Nights"
    property string trackArtUrl: ""
    property bool isPlaying: true; property int playbackState: 1
    property real position: 74; property real length: 196; property bool positionSupported: true; property bool lengthSupported: true
    property bool canGoNext: true; property bool canGoPrevious: true; property bool canTogglePlaying: true; property bool canPlay: true; property bool canPause: true; property bool canSeek: true; property bool canControl: true; property bool canRaise: true
    property real volume: 0.8; property bool volumeSupported: true; property string dbusName: "org.mpris.MediaPlayer2.spotify"
    function togglePlaying() { isPlaying = !isPlaying } function next() {} function previous() {} function play() { isPlaying = true } function pause() { isPlaying = false } function seek(x) {} function raise() {}
  }
  readonly property QtObject players: QtObject { readonly property var values: [player] }
}
