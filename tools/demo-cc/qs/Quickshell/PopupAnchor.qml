import QtQuick
QtObject { property Item item: null; property var window: null; property int edges: 8; property int gravity: 8
  readonly property PanelMargins margins: PanelMargins {}
  property rect rect: Qt.rect(0, 0, 0, 0) }
