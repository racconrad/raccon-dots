import QtQuick
import QtQuick.Shapes

// Cut-paper polygon with a hard offset copy behind it. `points` are x/y fractions of the item.
Item {
  id: root

  property var points: [[0, 0], [1, 0], [1, 1], [0, 1]]
  property color fill: Theme.surface_container_high
  property color shadowColor: Theme.shadowColor
  property real lift: 0
  property real shadowOffset: 3
  default property alias content: body.data

  readonly property var outline: root.points.concat([root.points[0]])

  component Piece: Shape {
    id: piece
    property color tint
    anchors.fill: parent
    preferredRendererType: Shape.CurveRenderer
    ShapePath {
      strokeWidth: 0
      fillColor: piece.tint
      startX: root.points[0][0] * root.width
      startY: root.points[0][1] * root.height
      PathPolyline { path: root.outline.map(p => Qt.point(p[0] * root.width, p[1] * root.height)) }
    }
  }

  Piece {
    tint: root.shadowColor
    x: root.shadowOffset; y: root.shadowOffset
  }

  Item {
    x: -root.lift; y: -root.lift
    width: root.width; height: root.height
    Behavior on x { enabled: Theme.animations; NumberAnimation { duration: Theme.motionFast } }
    Behavior on y { enabled: Theme.animations; NumberAnimation { duration: Theme.motionFast } }

    Piece { tint: root.fill }
    Item { id: body; anchors.fill: parent }
  }
}
