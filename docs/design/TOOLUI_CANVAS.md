# Tool UI: the canvas, the node graph and the timeline

Part of [TOOLUI.md](TOOLUI.md). A canvas is a surface that is panned and zoomed, with items in units of its own. The
node graph and the timeline are written on it, and so can another widget (a curve editor). All three are one node of the
tree: their items are drawn, not declared, only those that can be seen are looked at, and none of the widgets keeps the
document. It reads a model the host owns and reports what was done for the host to apply.

Headers: `fa/toolui/widgets/canvas.h`, `node_graph.h`, `timeline.h`.

## The canvas

`canvas_view(ui, key, props)` shows the items of a `CanvasModel`: a key, a rectangle and a name each, painted in order.

- **Units** are whatever the host measures in (pixels of a graph, seconds and values of a curve), as doubles.
  `CanvasView` says where it is looked at: the point at a corner and the zoom of each axis. A host that owns one can
  save it, and can ask for `Fit`, `FitSelection` or `Actual` through its `request`.
- **Maths** that can be used alone: `canvas_transform` (canvas to pixels and back), `canvas_zoom_at` (keeps the point
  under the pointer), `canvas_pan`, `canvas_fit`, `canvas_grid_step`, `canvas_snap`.
- **Painter**: `CanvasPainter` puts boxes, lines, curves, dots and texts in canvas units into the picture. An item draws
  itself with it (`CanvasModel::draw`), and `underlay` and `overlay` draw under and over all of them.
- **A model** says when it changed with `revision()`. Its rectangles are read once per revision; a build costs what is on
  screen. Keys are unique and not empty. At most 100,000 items, with an error past that.
- **The picture is kept** while nothing that is drawn changes. With an `underlay` or an `overlay`, `drawRevision` tells
  when what they draw did; at 0 the picture is made again at every build.
- **Snapping**: a move lands on the edges and middles of the items around, or with `snapGrid` on the grid; Alt turns
  both off. `snapMove` replaces it.
- **Moves** are reported as `CanvasMove` with the whole distance from where the drag began: keep the places at
  `started`, apply, make one step of Undo at `ended`, put them back at `cancelled`.

| Input | What it does |
| --- | --- |
| Wheel of a mouse | zooms at the pointer (`wheelZooms` off: scrolls) |
| Trackpad, Mod + wheel, pinch | pans; with Mod or a pinch, zooms |
| Middle button, Space + drag | pans |
| Press, Shift, Mod | selects, adds, toggles |
| Drag on an item / on the empty canvas | moves the selection / selects a box |
| Arrows (Shift: ten steps) | nudges the selection; with nothing selected, or with Alt, goes to the next item |
| Mod + arrows | pans |
| Enter, Delete, Mod+A, Escape | activates, asks to remove, selects all, selects nothing |
| Home or F (Shift+F), Mod+0 or 1, `=` and `-` | fit (the selection), 100 %, zoom |

`Space` released without a drag reaches the canvas as a key. The pinch is an input event (`EventType::Pinch`): a host has
to feed it from its windowing system.

**For the registry and for tools** the items are children of the canvas with their name, rectangle and whether they are
selected (`test/board/<key>`), built only when somebody asks. `CanvasModel::part` names places inside an item (the
sockets of a node). Scrolling to one brings it into view.

**For a widget written on it**: `CanvasTool` takes presses, drags and keys before the canvas does; `constrain` keeps the
view where it may be; `covered` is what the widget's own chrome hides at the left and the top; `content` declares real
widgets over the picture, each in a node with `NodeDesc::placed`.

### Placed nodes

`NodeDesc::placed = Placed{at, zoom}` puts a node at a position in pixels from its parent's top left, outside the rows and
columns, clipped to the parent. `zoom` multiplies every size inside it (text, padding, icons), and `Ui::scale()` includes
it while the node is declared. It is meant for widgets over a canvas.

## The node graph

`node_graph(ui, key, props)` draws a `GraphModel`: nodes with a title, sockets and optionally widgets inside (`body`,
declared from 60 % of zoom up), links between an output and an input, groups that carry the nodes on them, and a minimap.

- **Sockets have a type.** A link between two types, two inputs or two outputs, or a node and itself, is refused with its
  reason, shown while it is held; the host adds its own with `refuses`. An input that takes one link replaces it.
- **The host applies** what is reported: `linked`, `unlinked`, `move`, `removeNodes`, `removeGroups`, and `create` (a link
  let go on the empty canvas, or an empty input dragged out: offer to make a node there).
- **Keyboard**: on a selected node `C` starts a link; Up and Down choose where it goes, Enter makes it, Escape gives it
  up. Delete removes the selected nodes, or the selected link.
- **Layout**: `graph_layout(nodes, edges, options)` is a pure function that puts them in columns along the links, cycles
  included, with the same result for the same input. `graph_auto_layout(model)` gives the places for a model; applying them
  is the host's.
- Limits: 20,000 nodes, 40,000 links, 64 sockets a side.

## The timeline

`timeline_view(ui, key, props)` draws a `TimelineModel`: tracks with their names at the left, clips (`length` 0: a moment,
drawn as a dot), a ruler with markers and the playhead. `x` is seconds; `y` scrolls the tracks.

- **The ruler** moves the playhead: `seek` while it is held, landing on the ends of clips, markers and frames (`fps`).
- **Clips** are selected, dragged in time and across tracks, and trimmed by an end. They land on the ends of other
  clips, markers, the playhead and frames; with Alt, where they are put. `move` and `trim` are reported once, when they
  are let go; the widget shows them on their way. `refuses(clip, track)` keeps a clip off a track.
- **Also reported**: `remove` (Delete), `activated` (Enter, a double click), `context` with its track, a double click on
  an empty place of a track, and what is dropped on one (`accept` says what may).
- **Keyboard**: the arrows move the selected clips by a frame and a track; comma and period move the playhead by a
  frame, Home and End take it to the start and the end; Space reports `playPause`; F fits.
- **Track names** of the rows on screen are widgets; `header` declares a host's own (name, mute, lock).
- The view stays on the timeline, and one the widget keeps shows the whole duration at first. The wheel scrolls; Mod +
  wheel and the pinch zoom the time.
- Limits: 4,000 tracks, 100,000 clips, 4,000 markers. Clip keys are unique in the whole timeline.

## What it costs

A build looks at what is on screen. Reading a model is linear (the timeline and the graph sort and index it) and happens
when its `revision()` changes. A still canvas asks for no frame.

CPU of a frame (built and painted, 760 by 560, Release, an Apple M5), median while the view moves, from
`widgets_canvas_speed_tests.cpp`:

| What | On screen | A frame |
| --- | --- | --- |
| 5,000 canvas items | 80 / all of them | 0.08 ms / 0.9 ms |
| 1,000 nodes | 20 / 975 | 0.12 ms / 0.8 ms |
| Timeline, 200 tracks and 20,000 clips | 161 / 2,300 clips | 0.16 ms / 1.3 ms |

The first builds of each take under 7 ms.
