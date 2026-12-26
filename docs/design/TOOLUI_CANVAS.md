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
- **Text while the zoom changes**: at most 64 texts a frame are laid out again at the new size. The others are drawn
  with their last layout, and the canvas asks for frames until all are done.
- **A model** says when it changed with `revision()`. Its items are read once per revision; a build costs what is on
  screen. Keys are unique and not empty (an error says when they are not). At most 100,000 items, with an error past that.
- **Rectangles alone**: a model can say that only some rectangles are others, with `moves()` and `moved_since()`; the
  canvas then reads those and no others. `VectorCanvasModel::moved(i)` does it, and `MoveLog` helps a model of a host's
  own. `GraphModel` has the same pair for nodes and groups (`VectorGraphModel::moved_node`, `moved_group`).
- **The picture is kept** while nothing that is drawn changes. With an `underlay` or an `overlay`, `drawRevision` tells
  when what they draw did; at 0 the picture is made again at every build.
- **Snapping**: a move lands on the edges and middles of the items around, or with `snapGrid` on the grid; Alt turns
  both off. `snapMove` replaces it.
- **Moves** are reported as `CanvasMove` with the whole distance from where the drag began. Its `keys` come at `started`,
  `ended` and `cancelled` and are empty in between: keep them and their places at `started`, apply the distance (saying
  `moved(i)`, not `changed()`), make one step of Undo at `ended`, put them back at `cancelled`.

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

When the keyboard put the focus on a control that is not the canvas or the timeline (Tab), `Space` is that control's,
wherever the mouse rests. `Space` released without a drag reaches the canvas as a key. The pinch is an input event (`EventType::Pinch`): a host has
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
  let go on the empty canvas, or an empty input dragged out: offer to make a node there). `move` has the new places of
  what is moved in every report.
- **Keyboard**: on a selected node `C` starts a link; Up and Down choose where it goes, Enter makes it, Escape gives it
  up. Delete removes the selected nodes, or the selected link.
- **Layout**: `graph_layout(nodes, edges, options)` is a pure function that puts them in columns along the links, cycles
  included, with the same result for the same input. `graph_auto_layout(model)` gives the places for a model; applying them
  is the host's.
- **Far away**: under 30 % of zoom a node is one box and a link a straight line (the one under the pointer keeps its
  curve). Past 1,000 nodes the minimap shows the cells that have nodes, not each node.
- **Bodies** that are no longer declared (off screen, under 60 %) end an edit being typed as a focus loss does:
  `take_edits()` gets the commit under the field's id. Read edits there: the field is not called to say `committed`.
- Limits: 20,000 nodes and groups, 40,000 links, 64 sockets a side. An error says what is left out: what is past a limit,
  an empty or repeated key, and a link to a node or a socket that is not there.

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
- The view stays on the timeline. A view nobody has touched (the widget's own, or a host's just made `CanvasView`) shows
  the whole duration at first. The wheel scrolls; Mod + wheel and the pinch zoom the time.
- Limits: 4,000 tracks, 100,000 clips, 4,000 markers. Clip keys are unique in the whole timeline.

## What it costs

A build looks at what is on screen. Reading a model is linear (the timeline and the graph sort and index it) and happens
when its `revision()` changes; a change told by `moves()` costs what moved. A still canvas asks for no frame.

CPU of a frame (built and painted, 760 by 560, Release, an Apple M5) from `widgets_canvas_speed_tests.cpp`, in
milliseconds as median / 99th percentile. "Drag" is the whole selection, everything selected, with the host applying each
report (the timeline's clips are applied when let go).

| What | On screen | Pan or scroll | Zoom | Drag |
| --- | --- | --- | --- | --- |
| 5,000 canvas items | 80 | 0.11 / 0.17 | 0.09 / 0.6 | 0.12 / 0.18 |
| | 357 | 0.3 / 0.4 | 0.3 / 1.1 | 0.3 / 0.4 |
| | 5,000 | 0.8 / 2.2 | 0.8 / 2.2 | 1.3 / 1.4 |
| 1,000 nodes | 20 | 0.11 / 0.13 | 0.12 / 0.3 | 0.15 / 0.17 |
| | 975 | 0.16 / 0.18 | 0.16 / 0.19 | 0.23 / 0.27 |
| 20,000 nodes | 20 | 0.13 / 0.15 | 0.14 / 0.3 | 1.2 / 1.5 |
| | 1,989 | 0.3 / 0.33 | 0.3 / 1.1 | 0.7 / 0.8 |
| Timeline, 200 tracks and 20,000 clips | 161 clips | 0.16 / 0.4 | 0.16 / 0.3 | 0.3 / 0.4 |
| | 2,300 clips | 1.4 / 1.7 | 1.1 / 1.6 | 1.8 / 3.3 |

The worst frame of these is under 4 ms; letting a drag of 20,000 clips go takes 4.5 ms. The first builds of each take
under 8 ms.
