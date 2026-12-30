// Miniature en direct d'une fenêtre : KWin la filme et l'envoie par PipeWire, comme pour la barre des tâches de Plasma.
// Il faut son accord : ambiances-apercus.desktop, posé par module-installer.sh. Chargé par WinList.qml, qui garde
// l'icône de l'appli si ces composants manquent ou si KWin refuse. Ne tourne que tant que la liste est ouverte.
import QtQuick
import org.kde.pipewire as PW
import org.kde.taskmanager as TM

Item {
    id: th
    property string uuid: ""
    readonly property bool ready: src.ready && rq.nodeId > 0
    TM.ScreencastingRequest { id: rq; uuid: th.uuid }
    PW.PipeWireSourceItem {      // dessinée quatre fois plus grande puis réduite avec un filtre : sinon le texte des fenêtres scintille
        id: src; nodeId: rq.nodeId
        width: th.width * 4; height: th.height * 4; scale: 0.25; transformOrigin: Item.TopLeft
        layer.enabled: true; layer.smooth: true; layer.mipmap: true
    }
}
