// Dix secondes avant le verrouillage automatique de KDE : l'écran baisse et on prévient. Un mouvement de
// souris ou une touche, et tout revient. Rien ne s'affiche si une appli garde l'écran allumé (vidéo...).
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "components"

PanelWindow {
    id: iw
    required property var modelData
    screen: modelData
    readonly property bool primary: modelData === Quickshell.screens[0]
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ambiances-inactif"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region { width: iw.demo ? iw.width : 0; height: iw.demo ? iw.height : 0 }     // laisse tout passer
    visible: shade.opacity > 0.001 || on

    property int lockMin: 0             // délai de verrouillage de KDE, en minutes (0 = jamais)
    property bool demo: false
    property bool on: false
    property int left: 10
    Process { id: ask; running: true; command: [ShellState.bin + "ambiance-helper", "sleep-status"]
        stdout: StdioCollector { onStreamFinished: { try { iw.lockMin = JSON.parse(text).lock || 0 } catch (e) {} } } }
    Timer { interval: 120000; repeat: true; running: true; onTriggered: ask.running = true }
    Connections { target: ShellState; function onCcOpenChanged() { if (!ShellState.ccOpen) ask.running = true }
        function onIdleDemo() { iw.demo = true; iw.begin() } }

    IdleMonitor { enabled: Config.lockWarn && iw.lockMin > 0 && !Bridge.locked; timeout: Math.max(20, iw.lockMin * 60 - 10); respectInhibitors: true
        onIsIdleChanged: { if (isIdle) { iw.demo = false; iw.begin() } else iw.end() } }
    IdleMonitor { enabled: true; timeout: 180; respectInhibitors: true; onIsIdleChanged: if (iw.primary) Watch.idle = isIdle }
    Connections { target: Bridge; function onLockedChanged() { if (Bridge.locked) iw.end() } }
    function begin() { left = 10; on = true; tick.restart(); grace.restart() }
    function end() { on = false; demo = false; tick.stop() }
    Timer { id: tick; interval: 1000; repeat: true; onTriggered: { iw.left--; if (iw.left <= 0) { const d = iw.demo; iw.end(); if (d) ShellState.leave("lock") } } }
    Timer { id: grace; interval: 900 }          // essai depuis les réglages : le clic lui-même ne l'arrête pas
    HoverHandler { enabled: iw.demo; property point p: Qt.point(-1, -1); onPointChanged: { const q = point.position; if (!grace.running && p.x >= 0 && Math.abs(q.x - p.x) + Math.abs(q.y - p.y) > 3) iw.end(); p = Qt.point(q.x, q.y) } }

    Rectangle { id: shade; anchors.fill: parent; color: "black"; opacity: iw.on ? 0.66 : 0; Behavior on opacity { NumberAnimation { duration: iw.on ? 1500 : 250; easing.type: Easing.InOutQuad } } }
    Column { visible: iw.primary; anchors.centerIn: parent; anchors.verticalCenterOffset: 70; spacing: 12; opacity: iw.on ? 1 : 0; Behavior on opacity { NumberAnimation { duration: 300 } }
        Icon { name: "lock"; size: 42; color: "white"; anchors.horizontalCenter: parent.horizontalCenter }
        Text { anchors.horizontalCenter: parent.horizontalCenter; color: "white"; font.family: Theme.t.fontBody; font.pixelSize: 25; font.weight: Font.Bold; font.features: ({ "tnum": 1 }); text: Config.tr("Verrouillage dans ", "Locking in ") + Math.max(1, iw.left) + " s" }
        Text { anchors.horizontalCenter: parent.horizontalCenter; color: "#c8ffffff"; font.family: Theme.t.fontBody; font.pixelSize: 16; font.weight: Font.Medium; text: Config.tr("Bouge la souris pour rester", "Move the mouse to stay") } }
}
