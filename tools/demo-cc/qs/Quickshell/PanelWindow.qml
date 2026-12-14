import QtQuick
QtObject {
  id: w
  property var screen
  property color color: "transparent"
  property bool visible: true
  property int exclusionMode
  property int exclusiveZone
  property real implicitWidth: 0
  property real implicitHeight: 0
  readonly property PanelAnchors anchors: PanelAnchors {}
  readonly property PanelMargins margins: PanelMargins {}
  property var mask
  property int layer: 2
  property string title
  property bool focusable
  property bool aboveWindows
  readonly property real width: content.width
  readonly property real height: content.height
  readonly property Item contentItem: content
  default property alias data: content.data
  property Item __content: Item {
    id: content
    parent: Stage.root
    property int ord: 0
    Component.onCompleted: ord = Stage.nextZ()
    z: w.layer * 1000 + ord
    readonly property real sw: parent ? parent.width : 1920
    readonly property real sh: parent ? parent.height : 1080
    visible: w.visible
    enabled: !w.mask || !!w.mask.item || (w.mask.regions && w.mask.regions.length > 0 && Array.prototype.some.call(w.mask.regions, r => r.intersection !== 1 && (!!r.item || r.width > 0)))
    width: w.anchors.left && w.anchors.right ? sw - w.margins.left - w.margins.right : w.implicitWidth
    height: w.anchors.top && w.anchors.bottom ? sh - w.margins.top - w.margins.bottom : w.implicitHeight
    x: w.anchors.left ? w.margins.left : w.anchors.right ? sw - width - w.margins.right : (sw - width) / 2
    y: w.anchors.top ? w.margins.top : w.anchors.bottom ? sh - height - w.margins.bottom : (sh - height) / 2
    Rectangle { anchors.fill: parent; color: w.color; z: -1 }
  }
}
