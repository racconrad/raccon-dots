import QtQuick
import Quickshell

// Fallback Material You colors; Theme overwrites them from colors.json.
Singleton {
  property color primary: "#e1b8f5"
  property color on_primary: "#422255"
  property color primary_container: "#5a396d"
  property color on_primary_container: "#f5d9ff"
  property color secondary: "#d3c0d8"
  property color secondary_container: "#4f4255"
  property color on_secondary_container: "#efdcf5"
  property color tertiary: "#f4b7b8"
  property color on_tertiary: "#4b2527"
  property color tertiary_container: "#663b3c"
  property color on_tertiary_container: "#ffd9d9"
  property color error: "#ffb4ab"
  property color error_container: "#93000a"
  property color on_error_container: "#ffdad6"
  property color surface: "#161217"
  property color surface_container: "#221e24"
  property color surface_container_high: "#2d282e"
  property color surface_container_highest: "#383339"
  property color on_surface: "#e9e0e7"
  property color on_surface_variant: "#cec3ce"
  property color outline: "#978e98"
  property color outline_variant: "#4b444d"
  property color shadow: "#000000"

  // A wallpaper change fades the whole palette instead of snapping.
  Behavior on primary { ColorAnimation { duration: 700; easing.type: Easing.InOutQuad } }
  Behavior on on_primary { ColorAnimation { duration: 700; easing.type: Easing.InOutQuad } }
  Behavior on primary_container { ColorAnimation { duration: 700; easing.type: Easing.InOutQuad } }
  Behavior on on_primary_container { ColorAnimation { duration: 700; easing.type: Easing.InOutQuad } }
  Behavior on secondary { ColorAnimation { duration: 700; easing.type: Easing.InOutQuad } }
  Behavior on secondary_container { ColorAnimation { duration: 700; easing.type: Easing.InOutQuad } }
  Behavior on on_secondary_container { ColorAnimation { duration: 700; easing.type: Easing.InOutQuad } }
  Behavior on tertiary { ColorAnimation { duration: 700; easing.type: Easing.InOutQuad } }
  Behavior on tertiary_container { ColorAnimation { duration: 700; easing.type: Easing.InOutQuad } }
  Behavior on on_tertiary { ColorAnimation { duration: 700; easing.type: Easing.InOutQuad } }
  Behavior on on_tertiary_container { ColorAnimation { duration: 700; easing.type: Easing.InOutQuad } }
  Behavior on error { ColorAnimation { duration: 700; easing.type: Easing.InOutQuad } }
  Behavior on error_container { ColorAnimation { duration: 700; easing.type: Easing.InOutQuad } }
  Behavior on on_error_container { ColorAnimation { duration: 700; easing.type: Easing.InOutQuad } }
  Behavior on surface { ColorAnimation { duration: 700; easing.type: Easing.InOutQuad } }
  Behavior on surface_container { ColorAnimation { duration: 700; easing.type: Easing.InOutQuad } }
  Behavior on surface_container_high { ColorAnimation { duration: 700; easing.type: Easing.InOutQuad } }
  Behavior on surface_container_highest { ColorAnimation { duration: 700; easing.type: Easing.InOutQuad } }
  Behavior on on_surface { ColorAnimation { duration: 700; easing.type: Easing.InOutQuad } }
  Behavior on on_surface_variant { ColorAnimation { duration: 700; easing.type: Easing.InOutQuad } }
  Behavior on outline { ColorAnimation { duration: 700; easing.type: Easing.InOutQuad } }
  Behavior on outline_variant { ColorAnimation { duration: 700; easing.type: Easing.InOutQuad } }
  Behavior on shadow { ColorAnimation { duration: 700; easing.type: Easing.InOutQuad } }
}
