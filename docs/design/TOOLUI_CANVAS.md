# Tool UI: the canvas, the node graph, the timeline and the curve editor

Part of [TOOLUI.md](TOOLUI.md). A canvas is a surface that is panned and zoomed, with items in units of its own. The
node graph, the timeline and the curve editor are written on it. The picture of each is one node of the
tree: their items are drawn, not declared, only those that can be seen are looked at, and none of the widgets keeps the
document. It reads a model the host owns and reports what was done for the host to apply.

Headers: `fa/toolui/widgets/canvas.h`, `node_graph.h`, `timeline.h`, `curves.h`.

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
  when what they draw did; at 0 the picture is made again at every build. What the pointer does looks at no item, and
  the items on screen are asked for again only when the view, the model or what moves changes.
- **A selection revision**: without `selectionRevision` every build compares the whole selection with the one it had.
  A host that keeps a number beside the selection, as `revision()` is beside the model, and changes it whenever its own
  code changes the keys, passes it, and builds compare nothing until it differs. What the canvas itself changes needs no
  step of the number.
- **Over the picture**: a model whose `draws_over()` is true has the item under the pointer and the cursor in a second
  picture, so that another item under the pointer draws nothing else again. A `quiet(i)` item is asked to draw only
  there; whatever else it shows, the model's underlay draws in one walk of its own.
- **Snapping**: a move lands on the edges and middles of the items around, or with `snapGrid` on the grid; Alt turns
  both off. `snapMove` replaces it.
- **Moves** are reported as `CanvasMove` with the whole distance from where the drag began. Its `keys` come at `started`,
  `ended` and `cancelled` and are empty in between: keep them and their places at `started`, apply the distance (saying
  `moved(i)`, not `changed()`), make one step of Undo at `ended`, put them back at `cancelled`.

| Input | What it does |
| --- | --- |
| Wheel of a mouse | zooms at the pointer (`wheelZooms` off: scrolls) |
| Trackpad, Mod + wheel, pinch | pans; with Mod or a pinch, zooms |
| Wheel of a canvas with `wheelPasses` | scrolls what holds the canvas; with Mod, zooms |
| Middle button, Space + drag | pans |
| Press, Shift, Mod | selects, adds, toggles |
| Drag on an item / on the empty canvas | moves the selection / selects a box |
| Arrows (Shift: ten steps) | nudges the selection; with nothing selected, or with Alt, goes to the next item |
| Mod + arrows | pans |
| Enter, Delete, Mod+A, Escape | activates, asks to remove, selects all, selects nothing |
| Home or F (Shift+F), Mod+0 or 1, `=` and `-` | fit (the selection), 100 %, zoom |

**A canvas of one's own**: a node with `NodeDesc::canvas` draws a `Canvas` the host fills: boxes, lines, curves,
quads, runs of text and pictures (`Canvas::images`, a texture's view with its rectangle and corners, nearest or
linear), all in pixels relative to the node and clipped to it. A `CanvasPainter` also puts a checkerboard
(`px_checker`) and a picture (`px_image`) under what it draws.

When the keyboard put the focus on a control that is not the canvas or the timeline (Tab), `Space` is that control's,
wherever the mouse rests. `Space` released without a drag reaches the canvas as a key. The pinch is an input event (`EventType::Pinch`): a host has
to feed it from its windowing system.

**For the registry and for tools** the items are children of the canvas with their name, rectangle and whether they are
selected (`test/board/<key>`), built only when somebody asks. `CanvasModel::part` names places inside an item (the
sockets of a node). Scrolling to one brings it into view.

**For a widget written on it**: `CanvasTool` takes presses, drags and keys before the canvas does (`holding` tells it the
modifier keys held during a drag, and a tool whose `wants_confirm` is true is given Enter as it is Escape); `constrain` keeps the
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
- **What a host shows on it.** A socket may give the colour of its dot and wires (a kind of value) and, for an input,
  room in its row for one widget (`GraphSocket::field`, declared by `GraphViewProps::field` under the same limits as
  `body`; `GraphNode::row` makes the rows taller). `GraphNode::badge` puts a word at the right of a node's title (`!`
  for a problem) and `outline` colours its frame. `hoverTooltip` gives the tooltip of the socket, link or node under the pointer, and `limits` how far the view
  zooms.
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
  an empty or repeated key, and a link to a node or a socket that is not there (or, when nodes or sockets are past their
  limit, not among those shown).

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

## The curve editor

`curve_editor(ui, key, props)` shows the curves of a `CurveModel` on the canvas: x is time and y grows upwards, each
zoomed on its own. Under the picture are number fields for the time, the value and the two slopes of the selected keys,
and their mode (`fields = false` leaves them out).

**The model is the host's**, and so is the evaluation: `sample(curve, times, values)` is asked for every point of a
segment that is not a straight line, so a host that answers with the engine's own code (`sample_clip_track`,
`fa::Curve::eval`) draws what plays. `key()` gives the slopes in effect; for the automatic ones of a clip that is
`clip_auto_slope` (`fa/scene/anim_clip.h`). A host keeps what it computes for this: the widget asks again at every frame
it draws. `revision()` changes with the set of curves and `curve_revision(i)` with the keys of one, which is then the only
one read. `min_time`, `max_time` and `min_gap` say where the keys of a curve may be, and `CurveInfo` what it is called,
its colour, whether it can be edited and which modes its keys may have. A host whose curve has one interpolation for all
its keys (`fa::Curve`) applies the segment of an edit to the whole curve. The engine's curves have no weighted tangents,
and neither has the editor.

**Edits** are states, not deltas: `CurveEdit` holds, for each key it changes, all of what that key is to be. `started`
opens one step of Undo and `ended` closes it; `cancelled` (Escape in a drag or a field) comes with the states from
before. Nudges, modes and `[` `]` are started and ended at once, and a step that changes nothing is not reported. A key
keeps its `id` when it passes another one; two keys of a curve are never put at one time (the moved one goes on to the
next free one, `min_gap` apart). `add` asks for a key (with the slopes the curve has there) and `remove` for keys to go.

A gesture follows its keys by curve and `id` while the model changes under it (a live edit, recording): keys added leave
it going, and one that is taken out cancels it, once. What is typed in a field goes to the keys that were selected when
the typing began, whatever is selected when it is committed.

- **Keys** are canvas items named `curve_key_name(curve, id)` (`"<curve>:<id>"`), so selection, the box, moves and the
  registry are the canvas's. A diamond is a linear key, a square a step, a dot a smooth or bezier one.
- **Fields**: a drag or an arrow on the time moves by a frame (by the grid's step at this zoom without `fps`), on the
  value and the slopes by a step taken from what is seen, whatever the limits are.
- **Moving**: a vertical move leaves every time as it is, also of a key past `min_time` or `max_time`. Shift keeps to one
  axis; with `fps` moved keys land on frames and with `snapValues` on lines of the grid;
  Alt lets go of both.
- **Handles** of selected bezier keys set the slopes (the first 64 selected keys near what is seen have them): a free
  key keeps both sides as one, Alt breaks them, only into the modes the curve has. A press on a handle is the handle's
  unless a key is nearer to the pointer than its tip. The box around several selected keys has handles that scale them about the opposite side.
- **A double click** adds a key on the curve under it, or on the active curve where the pointer is; on a curve that
  cannot be edited it adds nothing.
- **Keyboard**: the canvas's, and 1 to 6 for the mode (auto, free, broken, linear, step, smooth), N or Insert for a key
  at the playhead or the middle, `[` and `]` to scale the times of the selection (Shift: the values). F, Home and Mod+1
  fit.
- `playhead` draws a line at a time; `strip` draws the host's own band under the ruler of the times (markers, a
  waveform), and `stripRevision` says when it changes.
- Limits: 256 curves and 100,000 keys; what is over them is left out and reported through `Ui::error`, and so are curves
  without a key of their own and two keys of a curve with one id.

- **The picture**: every stretch wider than two pixels is evaluated and drawn; only the keys of one column of two pixels
  are reduced to their least and most value. Lines are cut to what is seen before they become pixels. Where the keys
  of a curve are too close to be marked, only the selected ones are, as dots, one for those it would cover.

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

The curve editor (`widgets_curves_tests.cpp`, the same size and machine, `selectionRevision` passed): with 20 curves
and 2,000 keys every gesture measured stays under 1.5 ms a frame, all keys selected and dragged included.

At its limit, 100 curves of 1,000 keys, it was measured over three runs of 30 frames a gesture with the machine's load
average between 2 and 3.5; a load of 7 doubled the times. The range is of the medians, and the worst is the longest
frame of the three runs. The host's own work is timed apart and is in none of these figures.

| 100,000 keys | Median, ms | Worst, ms |
| --- | --- | --- |
| Pointer moving | 0.8 to 0.9 | 0.9 |
| The same, all selected | 1.9 | 2.2 |
| Panning | 1.7 | 2.1 |
| Panning, all selected | 3.2 to 3.5 | 4.6 |
| Zooming | 1.5 | 2.0 |
| One key dragged | 1.8 to 1.9 | 2.5 |
| All dragged | 5.9 to 6.2 | 16 |

The frame that lets go of a drag of all of them takes about 8.5 ms, and the longest frame of that drag is near 16 ms:
both walk every selected key. Panning with all of them selected is over the 2 ms of the others, mostly in painting some
thousands of selected marks. To measure again: `fa_test_toolui -tc="curves: what 100\,000 keys cost" -ns -s`.
