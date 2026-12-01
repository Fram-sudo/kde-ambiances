// État du Verr. Maj. via le moteur "keystate" de Plasma (isolé dans un Loader).
import QtQuick
import org.kde.plasma.plasma5support as P5Support

P5Support.DataSource {
    engine: "keystate"
    connectedSources: ["Caps Lock"]
    readonly property bool caps: data["Caps Lock"] ? !!data["Caps Lock"]["Locked"] : false
}
