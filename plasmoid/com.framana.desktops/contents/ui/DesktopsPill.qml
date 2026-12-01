// Pastille de gauche : vue d'ensemble et bureaux virtuels.
import QtQuick
import org.kde.plasma.core as PlasmaCore
import "components"

Item {
    id: pill
    property var cc                 // { t, fr }
    signal run(string cmd)
    signal openPage(string page)
    signal flipLang()
    readonly property real pillH: Math.min(42, height)
    readonly property real pr: Math.min(cc.t.radius, pillH / 2)
    implicitWidth: left.width
    implicitHeight: 42
    Loader { id: desk; source: "DesktopsProbe.qml" }

    component Pill: Rectangle {
        height: pill.pillH
        radius: pill.pr
        color: Qt.tint(pill.cc.t.bg, pill.cc.t.surf)   // opaque : les fenêtres passent dessous
        border.width: 1; border.color: pill.cc.t.bd
        anchors.verticalCenter: parent.verticalCenter
    }
    component BarBtn: Rectangle {
        id: bb
        property string icon: "circle"
        property string tip: ""
        property bool active: false
        property real w: 32
        signal clicked()
        signal wheel(int dy)
        width: w; height: 32; radius: 16
        anchors.verticalCenter: parent ? parent.verticalCenter : undefined
        color: active ? pill.cc.t.acc : (ma.containsMouse ? pill.cc.t.track : "transparent")
        Behavior on color { ColorAnimation { duration: 130 } }
        Icon { anchors.centerIn: parent; name: bb.icon; size: 17; color: bb.active ? pill.cc.t.af : pill.cc.t.tx }
        PlasmaCore.ToolTipArea {
            anchors.fill: parent; mainText: bb.tip; location: PlasmaCore.Types.TopEdge
            MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onClicked: bb.clicked()
                onWheel: (w) => bb.wheel(w.angleDelta.y) }
        }
    }

    Pill {
        id: left
        width: lrow.width + 12
        Row {
            id: lrow
            x: 6; anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            BarBtn { icon: "grid"; tip: pill.cc.fr ? "Vue d'ensemble (Meta+W)" : "Overview (Meta+W)"
                onClicked: pill.run("gdbus call --session --dest org.kde.kglobalaccel --object-path /component/kwin --method org.kde.kglobalaccel.Component.invokeShortcut Overview") }
            Repeater {
                model: desk.item ? desk.item.ids : []
                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    readonly property bool cur: desk.item && String(desk.item.current) === String(modelData)
                    width: 30; height: 28; radius: 14
                    anchors.verticalCenter: parent.verticalCenter
                    color: cur ? pill.cc.t.acc : (dma.containsMouse ? pill.cc.t.track : "transparent")
                    Behavior on color { ColorAnimation { duration: 150 } }
                    Text { anchors.centerIn: parent; text: index + 1; font.family: pill.cc.t.fontBody; font.pixelSize: 13; font.weight: Font.ExtraBold
                        color: parent.cur ? pill.cc.t.af : pill.cc.t.mu }
                    PlasmaCore.ToolTipArea {
                        anchors.fill: parent; location: PlasmaCore.Types.TopEdge
                        mainText: (desk.item && desk.item.names[index]) || ((pill.cc.fr ? "Bureau " : "Desktop ") + (index + 1))
                        MouseArea { id: dma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: desk.item.activate(modelData) }
                    }
                }
            }
        }
    }

}
