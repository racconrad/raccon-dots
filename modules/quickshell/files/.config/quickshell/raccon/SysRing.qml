import QtQuick
import QtQuick.Shapes

// Round gauge that sweeps to its value.
Item {
  id: root

  property real fraction: 0
  property real stroke: 8
  property color accent: Theme.primary
  property real sweep: Math.max(0, Math.min(1, fraction)) * 360
  Behavior on sweep { enabled: Theme.animations; NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }

  component Arc: ShapePath {
    property real turn: 360
    fillColor: "transparent"
    strokeWidth: root.stroke
    capStyle: ShapePath.RoundCap
    PathAngleArc {
      centerX: root.width / 2; centerY: root.height / 2
      radiusX: (root.width - root.stroke) / 2; radiusY: (root.height - root.stroke) / 2
      startAngle: -90; sweepAngle: turn
    }
  }

  Shape {
    anchors.fill: parent
    preferredRendererType: Shape.CurveRenderer
    Arc { strokeColor: Qt.alpha(Theme.on_surface_variant, 0.22) }
    Arc { strokeColor: root.fraction >= 0.85 ? Theme.error : root.accent; turn: root.sweep }
  }
}
