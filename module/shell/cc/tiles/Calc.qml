import QtQuick
import "../../components"
Column {
    id: r
    property var cc; property var tile
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined
    spacing: 4
    property string res: ""
    Rectangle {
        width: r.width; height: 30; radius: 15; color: r.cc.t.surf
        Row { x: 10; anchors.verticalCenter: parent.verticalCenter; spacing: 8
            Icon { name: "calc"; size: 14; color: r.cc.t.acc; anchors.verticalCenter: parent.verticalCenter }
            TextInput { id: inp; width: r.width - 46; color: r.cc.t.tx; font.pixelSize: 13; font.family: r.cc.t.fontBody; clip: true; anchors.verticalCenter: parent.verticalCenter
                onTextChanged: {
                    const s = text.replace(/,/g, ".").replace(/×/g, "*").replace(/÷/g, "/")
                    if (!/^[0-9+\-*/(). %]+$/.test(s) || !s.trim()) { r.res = ""; return }
                    try { const v = Function("return (" + s + ")")(); r.res = isFinite(v) ? "= " + (Math.round(v * 1e6) / 1e6).toString().replace(".", r.cc.fr ? "," : ".") : "" } catch (e) { r.res = "" }
                }
                Label { cc: r.cc; muted: true; px: 14.5; text: "12 × 4,5"; visible: !inp.text && !inp.activeFocus } } }
    }
    Label { cc: r.cc; bold: true; px: 15; color: r.cc.t.acc; width: r.width; horizontalAlignment: Text.AlignRight; text: r.res }
}
