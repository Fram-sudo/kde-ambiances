import QtQuick
QtObject {
  id: w
  property color color: "transparent"
  property bool grabFocus
  property bool focusable
  property var screen
  property bool visible: false
  property real implicitWidth: 0
  property real implicitHeight: 0
  readonly property PopupAnchor anchor: PopupAnchor {}
  readonly property real width: content.width
  readonly property real height: content.height
  readonly property Item contentItem: content
  default property alias data: content.data
  property Item __content: Item {
    id: content
    parent: Stage.root
    z: 50000
    visible: w.visible
    width: w.implicitWidth; height: w.implicitHeight
    function place() {
      const it = w.anchor.item; if (!it || !Stage.root) return
      const p = it.mapToItem(Stage.root, 0, 0)
      x = Math.max(4, Math.min(Stage.root.width - width - 4, p.x + it.width / 2 - width / 2))
      if (w.anchor.edges & 8) y = p.y + it.height + w.anchor.margins.top
      else y = p.y - height - w.anchor.margins.bottom
    }
    onVisibleChanged: place()
    onWidthChanged: place()
    onHeightChanged: place()
  }
}
