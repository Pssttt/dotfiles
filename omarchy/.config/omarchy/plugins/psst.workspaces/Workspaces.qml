import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.Commons
import qs.Ui

// AeroSpace-style workspaces, cloned from omarchy.workspaces.
//
// Shows the fixed set from the AeroSpace config (1, 2, 3, B, C, D, M, N, T)
// with the same icons as the macOS sketchybar setup. The numbered slots stay
// per-monitor like stock Omarchy (1-10 per output); named workspaces are
// Hyprland named workspaces. Only slots 1-3 are displayed on each monitor.
BarWidget {
  id: root
  moduleName: "psst.workspaces"

  readonly property int slots: 10

  // Icon + label pairs mirror sketchybar/items/spaces.lua in the dotfiles repo.
  readonly property var fixedSlots: [
    { key: "1", kind: "number", slot: 1, icon: "\u{F033E}", label: "Secrets" },
    { key: "2", kind: "number", slot: 2, icon: "\u{F02BB}", label: "Teams" },
    { key: "3", kind: "number", slot: 3, icon: "\u{F472}", label: "Database" },
    { key: "B", kind: "named", name: "B", icon: "\u{F059F}", label: "Browser" },
    { key: "C", kind: "named", name: "C", icon: "\u{EAC4}", label: "Code" },
    { key: "D", kind: "named", name: "D", icon: "\u{F1FF}", label: "Discord" },
    { key: "M", kind: "named", name: "M", icon: "\u{F001}", label: "Music" },
    { key: "N", kind: "named", name: "N", icon: "\u{F1781}", label: "Notes" },
    { key: "T", kind: "named", name: "T", icon: "\u{EA85}", label: "Terminal" }
  ]

  readonly property var monitor: {
    var window = root.QsWindow.window
    var screen = window ? window.screen : null
    return screen ? Hyprland.monitorFor(screen) : Hyprland.focusedMonitor
  }
  readonly property string monitorName: root.monitor ? root.monitor.name : ""

  // Connector -> block, from the file Hyprland keeps them in.
  property var blocks: ({})

  function readBlocks(text) {
    var next = {}
    var lines = String(text || "").split("\n")
    for (var i = 0; i < lines.length; i++) {
      var fields = lines[i].split("\t")
      if (fields.length >= 3 && fields[1] !== "") next[fields[1]] = parseInt(fields[0], 10)
    }
    root.blocks = next
  }

  FileView {
    path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/omarchy/monitors/workspaces"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.readBlocks(text())
    onLoadFailed: root.readBlocks("")
  }

  function blockOf(id) {
    return Math.floor((id - 1) / root.slots)
  }

  function slotOf(id) {
    return (id - 1) % root.slots + 1
  }

  readonly property int block: {
    var block = root.blocks[root.monitorName]
    if (block !== undefined) return block
    var active = root.activeWorkspaceId()
    return active > 0 ? root.blockOf(active) : 0
  }

  function activeWorkspaceId() {
    return root.monitor && root.monitor.activeWorkspace ? root.monitor.activeWorkspace.id : -1
  }

  function workspaceById(id) {
    var values = Hyprland.workspaces.values
    for (var i = 0; i < values.length; i++) {
      if (values[i].id === id) return values[i]
    }
    return null
  }

  function workspaceByName(name) {
    var values = Hyprland.workspaces.values
    for (var i = 0; i < values.length; i++) {
      if (String(values[i].name) === String(name)) return values[i]
    }
    return null
  }

  function workspaceIdOf(def) {
    return root.block * root.slots + def.slot
  }

  function workspaceFor(def) {
    if (def.kind === "number") return root.workspaceById(root.workspaceIdOf(def))
    return root.workspaceByName(def.name)
  }

  function isOccupied(def) {
    var workspace = root.workspaceFor(def)
    return workspace !== null && workspace.toplevels && workspace.toplevels.values.length > 0
  }

  // T uses scrolling, where another terminal can be offscreen even without Full width.
  function otherTileCount(workspace) {
    if (!workspace || !workspace.toplevels) return 0
    var windows = workspace.toplevels.values
    var terminal = String(workspace.name) === "T"
    var maximized = false
    var tiles = 0
    for (var i = 0; i < windows.length; i++) {
      var client = windows[i].lastIpcObject || {}
      if (client.floating || client.hidden || client.mapped === false) continue
      if (Number(client.fullscreen) === 1) maximized = true
      tiles++
    }
    return terminal || maximized ? Math.max(0, tiles - 1) : 0
  }

  function isShown(def) {
    var active = root.monitor && root.monitor.activeWorkspace ? root.monitor.activeWorkspace : null
    if (!active) return false
    if (def.kind === "named") return String(active.name) === def.name
    var id = root.workspaceIdOf(def)
    return active.id === id || String(active.name) === String(id)
  }

  function tooltipFor(def) {
    return def.label + " \u00b7 workspace " + def.key + " \u00b7 Alt+" + def.key
  }

  function dispatch(expression) {
    Hyprland.dispatch(expression)
  }

  function focusWorkspace(id) {
    if (root.blockOf(id) === root.block) {
      root.dispatch("o.workspaces.focus(" + root.slotOf(id) + ", \"" + root.monitorName + "\")")
    } else {
      root.dispatch("hl.dsp.focus({ workspace = \"" + id + "\" })")
    }
  }

  function focusEntry(def) {
    if (def.kind === "number") {
      root.focusWorkspace(root.workspaceIdOf(def))
    } else {
      root.dispatch("hl.dsp.focus({ workspace = \"name:" + def.name + "\" })")
    }
  }

  // Clicking the workspace already shown cycles its layout, as stock does.
  function cycleLayout() {
    if (!root.bar) return
    var command = "omarchy-hyprland-workspace-layout-toggle"
    if (root.monitor && !root.monitor.focused) {
      command = "hyprctl dispatch " + Util.shellQuote("hl.dsp.focus({ monitor = \"" + root.monitorName + "\" })") + " >/dev/null && " + command
    }
    root.bar.run(command)
  }

  // A wheel notch moves one entry along the row; a touchpad adds up its
  // smaller deltas until they make a notch's worth.
  property real wheelAccumulator: 0

  function scrollEntries(delta) {
    var wheel = Util.wheelSteps(root.wheelAccumulator, delta)
    root.wheelAccumulator = wheel.remainder
    if (wheel.steps === 0) return

    var list = root.fixedSlots
    var index = -1
    for (var i = 0; i < list.length; i++) {
      if (root.isShown(list[i])) {
        index = i
        break
      }
    }
    if (index === -1) return

    var target = list[Util.clamp(index - wheel.steps, 0, list.length - 1)]
    if (!root.isShown(target)) root.focusEntry(target)
  }

  Connections {
    target: root.monitor
    function onActiveWorkspaceChanged() {}
  }

  Connections {
    target: Hyprland
    function onRawEvent(event) {
      var name = event ? String(event.name) : ""
      // Quickshell credits every workspace switch to the focused monitor, as
      // the event doesn't say which one switched, and misses the workspace a
      // monitor falls back to when its own is moved away. Ask Hyprland for the
      // truth on switches so the icons follow.
      var switched = name === "workspacev2" && root.monitor !== null && root.monitor.focused
      if (switched || name === "moveworkspacev2" || name === "changeworkspaceid") {
        Hyprland.refreshMonitors()
        Hyprland.refreshWorkspaces()
      }
    }
  }

  readonly property real trailingGap: root.vertical ? 0 : Style.spaceReal(1.5)

  implicitWidth: grid.implicitWidth + trailingGap
  implicitHeight: grid.implicitHeight

  GridLayout {
    id: grid
    anchors.fill: parent
    anchors.rightMargin: root.trailingGap
    columns: root.vertical ? 1 : root.fixedSlots.length
    columnSpacing: root.vertical ? 0 : Style.space(1)
    rowSpacing: root.vertical ? Style.space(2) : 0

    Repeater {
      model: root.fixedSlots

      WidgetButton {
        required property var modelData
        required property int index

        readonly property bool occupied: root.isOccupied(modelData)
        readonly property bool shown: root.isShown(modelData)

        bar: root.bar
        readonly property int otherTiles: shown ? root.otherTileCount(root.workspaceFor(modelData)) : 0
        readonly property bool showCount: otherTiles > 0
        text: modelData.icon + (showCount ? (root.vertical ? "\n+" : " +") + I18n.formatNumber(otherTiles) : "")
        tooltipText: root.tooltipFor(modelData)
        // Empty workspaces sit dim; the active one takes the bar's highlight.
        active: shown
        opacity: occupied || shown ? 1 : 0.5
        horizontalMargin: 6
        verticalPadding: 6
        fixedWidth: root.vertical ? root.barSize : (showCount ? -1 : Style.space(20))
        fixedHeight: root.vertical && showCount ? -1 : root.barSize
        onPressed: function() {
          if (shown) root.cycleLayout()
          else root.focusEntry(modelData)
        }
        onWheelMoved: function(delta) { root.scrollEntries(delta) }
      }
    }
  }
}
