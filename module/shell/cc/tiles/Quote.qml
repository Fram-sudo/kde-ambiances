// Citation du jour : proverbes (domaine public), une par jour.
import QtQuick
import "../../components"
Item {
    id: r
    property var cc; property var tile
    readonly property var fr: ["Petit à petit, l'oiseau fait son nid.", "Rien ne sert de courir, il faut partir à point.", "Qui va lentement va sûrement.", "Après la pluie, le beau temps.", "Il n'est jamais trop tard pour bien faire.", "L'union fait la force.", "Chaque chose en son temps.", "Patience et longueur de temps font plus que force ni que rage.", "C'est en forgeant qu'on devient forgeron.", "Mieux vaut tard que jamais.", "Un tiens vaut mieux que deux tu l'auras.", "La nuit porte conseil."]
    readonly property var en: ["Little by little, the bird builds its nest.", "Slow and steady wins the race.", "Every cloud has a silver lining.", "It is never too late to do the right thing.", "Unity is strength.", "Rome wasn't built in a day.", "Practice makes perfect.", "Better late than never.", "A bird in the hand is worth two in the bush.", "Sleep on it.", "Where there's a will, there's a way.", "Fortune favours the bold."]
    readonly property string q: { const l = r.cc.fr ? fr : en; const d = new Date(); return l[(d.getFullYear() * 400 + d.getMonth() * 31 + d.getDate()) % l.length] }
    Row {
        anchors.centerIn: parent; spacing: 12; width: Math.min(parent.width, implicitWidth)
        Icon { name: "quote"; size: 28; stroke: 1.6; color: r.cc.t.acc; anchors.verticalCenter: parent.verticalCenter; visible: r.tile.rs === 1 }
        Text { text: r.q; width: Math.min(r.width - 44, implicitWidth); wrapMode: Text.WordWrap; maximumLineCount: r.tile.rs >= 2 ? 6 : 2; elide: Text.ElideRight
            horizontalAlignment: r.tile.rs >= 2 ? Text.AlignHCenter : Text.AlignLeft
            color: r.cc.t.tx; font.family: r.cc.t.fontDisplay; font.pixelSize: 15; font.italic: true; anchors.verticalCenter: parent.verticalCenter }
    }
}
