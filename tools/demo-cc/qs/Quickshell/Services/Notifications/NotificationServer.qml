import QtQuick
QtObject {
  property bool keepOnReload; property bool actionsSupported; property bool bodyMarkupSupported; property bool bodyHyperlinksSupported; property bool imageSupported; property bool persistenceSupported; property bool bodySupported; property bool bodyImagesSupported
  signal notification(var n)
  readonly property QtObject trackedNotifications: QtObject { readonly property var values: [] }
}
