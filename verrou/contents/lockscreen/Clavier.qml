// Verr. Maj et disposition du clavier, donnés par KDE.
import QtQuick
import org.kde.plasma.private.keyboardindicator as KeyboardIndicator
import org.kde.plasma.workspace.components as PW
Item {
    readonly property bool caps: caps0.locked
    readonly property string layout: sw.layoutNames ? sw.layoutNames.longName || "" : ""
    readonly property bool many: !!sw.hasMultipleKeyboardLayouts
    function next() { sw.keyboardLayout.switchToNextLayout() }
    KeyboardIndicator.KeyState { id: caps0; key: Qt.Key_CapsLock }
    PW.KeyboardLayoutSwitcher { id: sw; visible: false }
}
