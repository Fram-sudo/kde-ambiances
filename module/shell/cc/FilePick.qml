// Choix d'un fichier depuis le centre de contrôle. Le centre passe devant toutes les fenêtres : il se range
// le temps du choix, sinon la fenêtre s'ouvrirait derrière lui, puis il revient au même endroit.
import QtQuick
import QtQuick.Dialogs
import ".."

Item {
    id: fp
    property var cc
    property alias title: dlg.title
    property alias nameFilters: dlg.nameFilters
    signal picked(url file, string path)
    function open() { if (wait.running || dlg.visible) return; cc.stepAside(); wait.restart() }
    // le centre rend d'abord le clavier, pour que la fenêtre s'ouvre devant et prête à servir
    Timer { id: wait; interval: Math.max(80, Motion.normal); onTriggered: dlg.open() }
    FileDialog {
        id: dlg
        modality: Qt.NonModal
        onAccepted: { fp.picked(selectedFile, decodeURIComponent(String(selectedFile).replace("file://", ""))); fp.cc.stepBack() }
        onRejected: fp.cc.stepBack()
    }
}
