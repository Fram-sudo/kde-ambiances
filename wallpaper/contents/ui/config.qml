// Page de réglages du fond d'écran (Clic droit sur le bureau > Configurer le bureau).
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "Ambiances.js" as Amb

Kirigami.FormLayout {
    id: page
    property string cfg_Ambiance
    property bool cfg_ShowHalo
    property bool cfg_ShowClock
    property bool cfg_Use12h
    property bool cfg_Animated
    property string cfg_Mode
    readonly property var modes: [["anim", "Animé"], ["eco", "Économe (moins d'images par seconde)"], ["fixe", "Fixe (image, aucune animation)"]]

    QQC2.ComboBox {
        Kirigami.FormData.label: "Ambiance :"
        model: Amb.list.map(a => a.name)
        currentIndex: Amb.indexOf(page.cfg_Ambiance)
        onActivated: page.cfg_Ambiance = Amb.list[currentIndex].id
    }
    QQC2.CheckBox { Kirigami.FormData.label: "Afficher :"; text: "l'heure et la date"; checked: page.cfg_ShowClock; onToggled: page.cfg_ShowClock = checked }
    QQC2.CheckBox { text: "le halo qui suit la musique"; checked: page.cfg_ShowHalo; onToggled: page.cfg_ShowHalo = checked }
    QQC2.CheckBox { text: "heure au format AM/PM"; checked: page.cfg_Use12h; onToggled: page.cfg_Use12h = checked }
    QQC2.ComboBox {
        Kirigami.FormData.label: "Fond :"
        model: page.modes.map(m => m[1])
        currentIndex: Math.max(0, page.modes.findIndex(m => m[0] === (page.cfg_Mode || "anim")))
        onActivated: page.cfg_Mode = page.modes[currentIndex][0]
    }
}
