// Le dock lui-même : une pastille aux couleurs de l'ambiance, des carrés arrondis avec la vraie icône
// de chaque appli, un point sous les applis ouvertes. Au survol, le carré grossit (x1,55) et ses voisins
// un peu (x1,25), comme sur la maquette. La largeur réservée ne bouge pas : le panneau ne saute pas.
import QtQuick
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import "components"

Item {
    id: dock
    property var t
    property bool fr: true
    property var model
    property int edge: PlasmaCore.Types.BottomEdge
    property var isPinned: function (url) { return false }
    signal activate(int index, bool launcher, bool group, bool active)
    signal newInstance(int index)
    signal closeTask(int index)
    signal togglePin(var url, bool pinned)

    // pictogrammes de la maquette pour les applis connues ; les autres : leur icône, en silhouette
    function glyphFor(key) {
        const k = String(key).toLowerCase()
        const map = [[/firefox|librewolf|zen-browser|floorp|waterfox|chromium|chrome|brave|vivaldi/, "globe"],
                     [/dolphin|nautilus|thunar|nemo|files/, "folder"],
                     [/konsole|terminal|kitty|alacritty|wezterm|foot|ghostty|yakuake/, "term"],
                     [/discord|vesktop|webcord|armcord/, "headset"],
                     [/steam|lutris|heroic|bottles/, "pad"],
                     [/obs(?!idian)/, "rec"],
                     [/spotify|deezer|elisa|amarok|strawberry|rhythmbox|music/, "music"],
                     [/systemsettings|kcm|settings/, "sliders"],
                     [/claude/, "spark"],
                     [/thunderbird|kmail|mail/, "bell"],
                     [/vlc|mpv|haruna|celluloid|video/, "film"],
                     [/code|kate|zed|neovim|vscodium/, "edit"]]
        for (const m of map) if (m[0].test(k)) return m[1]
        return ""
    }
    readonly property int tile: 54
    readonly property int gap: 8
    property int hovered: -1
    readonly property int n: rep.count
    implicitWidth: Math.max(1, n) * tile + Math.max(0, n - 1) * gap + 24 + 64
    implicitHeight: 118

    Timer { id: leaveTimer; interval: 90; onTriggered: dock.hovered = -1 }

    Rectangle {
        id: pill
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 2
        width: row.width + 24
        height: dock.tile + 22
        radius: Math.min(dock.t.radius, height / 2)
        color: Qt.tint(dock.t.bg, dock.t.surf)
        border.width: 1
        border.color: dock.t.bd
    }

    Row {
        id: row
        anchors.horizontalCenter: pill.horizontalCenter
        anchors.bottom: pill.bottom
        anchors.bottomMargin: 12
        spacing: dock.gap
        Repeater {
            id: rep
            model: dock.model
            delegate: Item {
                id: slot
                required property int index
                required property var model
                readonly property int dist: dock.hovered < 0 ? 99 : Math.abs(index - dock.hovered)
                readonly property bool running: !model.IsLauncher && !model.IsStartup
                readonly property string glyph: dock.glyphFor(String(model.AppId || "") + " " + String(model.LauncherUrlWithoutIcon || "") + " " + String(model.AppName || ""))
                readonly property bool accentTile: glyph === "sliders"   // les Réglages, en couleur, comme la maquette
                property real s: dist === 0 ? 1.55 : dist === 1 ? 1.25 : 1
                property real m: dist === 0 ? 16 : dist === 1 ? 8 : 0
                property real lift: dist === 0 ? -4 : dist === 1 ? -2 : 0
                Behavior on s { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                Behavior on m { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                Behavior on lift { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                width: dock.tile + 2 * m
                height: dock.tile
                z: dist === 0 ? 3 : 1

                Rectangle {
                    id: sq
                    width: dock.tile; height: dock.tile
                    anchors.horizontalCenter: parent.horizontalCenter
                    radius: dock.t.radiusTile
                    color: slot.accentTile ? dock.t.acc : (pressArea.pressed ? dock.t.track : dock.t.tl)
                    transform: [
                        Scale { origin.x: dock.tile / 2; origin.y: dock.tile; xScale: slot.s; yScale: slot.s },
                        Translate { y: slot.lift * slot.s }
                    ]
                    Icon {
                        anchors.centerIn: parent
                        visible: slot.glyph !== ""
                        name: slot.glyph || "circle"
                        size: 26
                        color: slot.accentTile ? dock.t.af : dock.t.tx
                        opacity: slot.model.IsStartup ? 0.5 : 1
                    }
                    Kirigami.Icon {
                        anchors.centerIn: parent
                        visible: slot.glyph === ""
                        width: 26; height: 26
                        source: slot.model.decoration
                        isMask: true
                        color: dock.t.tx
                        opacity: slot.model.IsStartup ? 0.5 : 1
                    }
                }
                Rectangle {
                    // point sous les applis ouvertes (plein = fenêtre active)
                    visible: slot.running
                    width: 5; height: 5; radius: 3
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: dock.tile + 4
                    color: slot.model.IsDemandingAttention ? "#ef4444" : dock.t.acc
                    opacity: slot.model.IsActive ? 1 : 0.55
                }

                PlasmaCore.ToolTipArea {
                    anchors.fill: parent
                    anchors.topMargin: -12
                    mainText: slot.model.display || slot.model.AppName || ""
                    location: dock.edge
                    active: !menu.visible
                    MouseArea {
                        id: pressArea
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                        cursorShape: Qt.PointingHandCursor
                        onContainsMouseChanged: {
                            if (containsMouse) { leaveTimer.stop(); dock.hovered = slot.index }
                            else if (dock.hovered === slot.index) leaveTimer.restart()
                        }
                        onClicked: (ev) => {
                            if (ev.button === Qt.MiddleButton) dock.newInstance(slot.index)
                            else if (ev.button === Qt.RightButton) menu.openFor(slot)
                            else { bounce.restart(); dock.activate(slot.index, !!slot.model.IsLauncher, !!slot.model.IsGroupParent, !!slot.model.IsActive) }
                        }
                    }
                }
                // petit rebond au clic, comme le dock de la maquette
                SequentialAnimation { id: bounce
                    NumberAnimation { target: slot; property: "lift"; to: -14; duration: 140; easing.type: Easing.OutQuad }
                    NumberAnimation { target: slot; property: "lift"; to: slot.dist === 0 ? -4 : 0; duration: 220; easing.type: Easing.OutBounce } }
            }
        }
    }

    DockMenu {
        id: menu
        t: dock.t
        fr: dock.fr
        edge: dock.edge
        isPinned: dock.isPinned
        onNewInstance: (i) => dock.newInstance(i)
        onCloseTask: (i) => dock.closeTask(i)
        onTogglePin: (url, p) => dock.togglePin(url, p)
    }
}
