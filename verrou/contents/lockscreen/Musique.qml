// Lecteur : pause et chanson suivante sans déverrouiller.
import QtQuick
import org.kde.plasma.private.mpris as Mpris
Item {
    id: m
    property var look: null
    readonly property bool shown: rep.count > 0
    width: shown ? 400 : 0; height: 70
    Repeater { id: rep; model: Mpris.MultiplexerModel {}
        delegate: Rectangle { id: c; required property var model; readonly property var t: m.look ? m.look.t : ({}); anchors.fill: parent; visible: !!m.look
            color: m.look ? m.look.glass : "black"; radius: Math.min(t.radius || 20, 26); border.width: 1; border.color: t.light ? "#66ffffff" : "#1fffffff"
            Rectangle { id: art; x: 11; width: 48; height: 48; radius: 12; anchors.verticalCenter: parent.verticalCenter; color: c.t.surf || "gray"; clip: true
                Trait { anchors.centerIn: parent; name: "music"; size: 20; color: c.t.at || "white"; visible: img.status !== Image.Ready }
                Image { id: img; anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize.width: 96; sourceSize.height: 96; source: /^(file|qrc|image):/.test(String(c.model.artUrl)) ? c.model.artUrl : "" } }
            Column { x: 72; width: parent.width - x - 128; anchors.verticalCenter: parent.verticalCenter
                Text { width: parent.width; elide: Text.ElideRight; textFormat: Text.PlainText; text: c.model.track || c.model.identity || ""; color: c.t.tx || "white"; font.family: c.t.fontBody || ""; font.pixelSize: 15; font.weight: Font.Bold }
                Text { width: parent.width; elide: Text.ElideRight; textFormat: Text.PlainText; text: c.model.artist || c.model.identity || ""; color: c.t.mu || "white"; font.family: c.t.fontBody || ""; font.pixelSize: 13 } }
            Row { anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
                Repeater { model: ["left", "play", "right"]
                    delegate: Rectangle { required property string modelData; width: 38; height: 38; radius: 19; color: bm.containsMouse ? c.t.surf : "transparent"
                        Trait { anchors.centerIn: parent; size: 18; color: c.t.tx || "white"; name: parent.modelData === "play" ? (c.model.playbackStatus === Mpris.PlaybackStatus.Playing ? "pause" : "playi") : parent.modelData }
                        MouseArea { id: bm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { const p = c.model.container; if (parent.modelData === "left") p.Previous(); else if (parent.modelData === "right") p.Next(); else p.PlayPause() } } } } } } }
}
