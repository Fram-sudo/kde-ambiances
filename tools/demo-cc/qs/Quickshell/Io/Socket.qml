import QtQuick
QtObject { property string path; property bool connected: false; property QtObject parser: null; signal connectionStateChanged()
  function write(s) {} function flush() {} }
