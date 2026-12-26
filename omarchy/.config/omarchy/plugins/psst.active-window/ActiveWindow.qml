import QtQuick
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "omarchy.active-window"


  readonly property var toplevel: ToplevelManager.activeToplevel
  readonly property string title: toplevel ? (toplevel.title || toplevel.appId || "") : ""
  readonly property int maxLabelWidth: Number(setting("maxWidth", 280))
  readonly property bool tooltipHovered: visible && opacity > 0 && mouseArea.containsMouse

  visible: title !== "" && !vertical
  // Track ancestor positions too: the center section moves when icons appear.
  function barX(item) {
    let offset = 0
    for (let node = item; node; node = node.parent)
      offset += node.x
    return offset
  }

  // Locate the indicator in this bar window. Stop at widget boundaries.
  function findIndicators(node) {
    if (!node || node === root) return null
    if ("moduleName" in node && "inTraySection" in node && "settings" in node)
      return node.moduleName === "omarchy.indicators" && !node.inTraySection ? node : null
    for (const child of node.children) {
      const match = findIndicators(child)
      if (match) return match
    }
    return null
  }

  readonly property var indicators: Window.window ? findIndicators(Window.window.contentItem) : null
  readonly property real availableWidth: {
    if (vertical || !indicators || !indicators.visible) return Infinity
    const distance = barX(indicators) - barX(root)
    return distance > 0 ? distance : Infinity
  }

  TextMetrics {
    id: metrics
    font: labelText.font
    text: root.title
  }

  implicitWidth: visible ? Math.min(availableWidth, Math.min(maxLabelWidth, metrics.advanceWidth) + Style.spacing.controlPaddingX * 2) : 0
  implicitHeight: barSize

  Behavior on implicitWidth {
    NumberAnimation { duration: Style.duration(180); easing.type: Easing.OutCubic }
  }

  Item {
    anchors.left: parent.left
    anchors.leftMargin: Style.space(8)
    height: parent.height
    // Clip immediately on expansion, even while the host is still animating.
    width: Math.max(0, Math.min(root.width, root.availableWidth) - Style.space(16))
    clip: true

    Text {
      id: labelText
      textFormat: Text.PlainText
      anchors.verticalCenter: parent.verticalCenter
      anchors.left: parent.left
      width: parent.width
      text: root.title
      color: root.bar ? root.bar.barForeground : Commons.Color.foreground
      font.family: root.bar ? root.bar.fontFamily : Style.font.family
      font.pixelSize: Style.font.body
      elide: Text.ElideRight
      opacity: 0.85
    }
  }

  MouseArea {
    id: mouseArea
    width: Math.min(root.width, root.availableWidth)
    height: root.height
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    cursorShape: Qt.PointingHandCursor

    onClicked: function(mouse) {
      if (!root.toplevel) return
      if (mouse.button === Qt.MiddleButton) {
        root.toplevel.close()
      } else if (mouse.button === Qt.RightButton) {
        root.toplevel.close()
      } else {
        root.toplevel.activate()
      }
    }
    onEntered: if (root.bar) root.bar.showTooltip(root, root.title)
    onExited: if (root.bar) root.bar.hideTooltip(root)
  }
}
