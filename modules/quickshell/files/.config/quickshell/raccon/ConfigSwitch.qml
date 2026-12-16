import QtQuick

// On/off pill. It only shows the state; the row around it handles the click.
Rectangle {
  id: root

  property bool on: false

  implicitWidth: 44; implicitHeight: 26
  radius: height / 2; antialiasing: true
  color: on ? Theme.primary : Theme.surface_container_high
  border.width: on ? 0 : 2
  border.color: Theme.outline
  Behavior on color { enabled: Theme.animations; ColorAnimation { duration: Theme.motionFast } }

  Rectangle {
    width: root.on ? 20 : 14; height: width; radius: width / 2; antialiasing: true
    anchors.verticalCenter: parent.verticalCenter
    x: root.on ? parent.width - width - 3 : 6
    color: root.on ? Theme.on_primary : Theme.on_surface_variant
    Behavior on x { enabled: Theme.animations; NumberAnimation { duration: Theme.motionFast; easing.type: Easing.OutCubic } }
    Behavior on width { enabled: Theme.animations; NumberAnimation { duration: Theme.motionFast } }
  }
}
