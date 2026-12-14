# Vector illustration: the `vector.*` commands

SVG is the document. You write it (`assets.rasterize_svg` draws it, see [ASSETS.md](ASSETS.md)); these commands edit it:
combine shapes, grow or shrink them, turn strokes into outlines, tidy paths, line elements up, repeat them and apply the project's
style. A second group **builds** shapes the way AIs draw badly by hand (stars, gears, speech bubbles, smooth blobs, mirrored halves, text as
outlines, shading from the light), `vector.to_rig` turns a character drawn in named groups into something that animates in parts, and `vector.trace` turns a raster picture into an SVG of filled colour shapes. Each command reads an SVG, changes it, **writes it back keeping its ids, groups, transforms and styles**, and returns a
rasterized preview of the result as `$image`, so you look at the picture after every step.

```text
vector.info          list the shapes, their ids, bounds and node counts
vector.boolean       union, subtract, intersect, exclude
vector.offset        grow (offset path) or shrink (inset) a shape
vector.stroke_to_path   a stroke becomes a filled outline
vector.simplify      fewer nodes within a tolerance
vector.smooth        round corners into Bezier curves
vector.align         line elements up (selection, canvas, key element)
vector.distribute    equal gaps or equal centres along an axis
vector.repeat        copies in a grid or around a circle
vector.style         the project's style guide: outline and palette snapping
vector.shape         add a star, gear, rounded polygon, arrow, speech bubble or ribbon
vector.blob          add a smooth blob or curve through or around a few points
vector.mirror        mirror a shape across an axis and weld the halves (or add the copy)
vector.text_to_path  text as path outlines, with the engine's own fonts
vector.shade         shadow and highlight bands from the light direction
vector.to_rig        a character drawn in named groups becomes part pictures, joints and a Bone2D prefab
vector.trace         a raster picture becomes an SVG: one filled group per colour, curves fitted to the outlines
vector.add           add a path, rectangle, ellipse or line
vector.nodes         move anchors and handles, insert, delete, convert, break, join, close, append
vector.set_path      replace the path data of a shape
vector.set           fill, stroke, opacity, hidden, locked, id, attributes
vector.transform     move, scale, rotate, flip (writes the transform attribute)
vector.delete        delete elements
vector.duplicate     copy elements
vector.group         wrap elements in a group
vector.ungroup       dissolve a group, keeping the look
vector.reorder       change the drawing order or move into another group
vector.assign_ids    give every drawn element without an id one
```

The last eleven (from `vector.add`) are what the editor's Vector panel runs for every gesture ([EDITOR.md](EDITOR.md), "Vector panel"), so they are also
the way to draw by hand: see "Editing by hand".

## Where the SVG comes from

Every command takes exactly one of:

| Argument | The SVG is | The edit goes to |
| --- | --- | --- |
| `source` | a project `.svg` file, `"assets/art/crest.svg"` | the same file, or `out` |
| `svg` | text in the call | nowhere, unless `out`; the edited text comes back in the result's `svg` |
| `document` (+ `layer`) | an `svg` layer of a `*.image.json` ([IMAGES.md](IMAGES.md)) | the layer (see below) |

`out` writes the result to another `.svg` file (an existing one needs `overwrite: true`); the source stays as it was. `dryRun: true`
computes and previews the result and writes nothing. `previewSize` (32 to 2048, default 512) is the longer side of the `$image` picture.

**A layer of an image document.** `{"document": "assets/art/hero.image.json", "layer": "crest"}`: the layer by name or index path
(`"1"`, `"1/0"`; optional when the document has exactly one svg layer). An inline layer (`svg`) has its text replaced and the document is
saved and baked like `image.layer.set` does (`bake: false` skips the bake); the result is the picture of the whole document. A layer with
`source` rewrites that `.svg` file, and the document is baked again because its recipe reads the file. Other layers are not touched.

## What is edited, and what is kept

- **The text round-trips.** Comments, whitespace, indentation, attribute order and quoting, `<defs>`, `<style>`, CDATA and everything the
  command did not change are written back byte for byte. Only the start tags of the elements that changed are rewritten.
- **A shape that is replaced keeps its identity:** a rect, circle, polygon or path that gets a new outline becomes a `<path>` in the same
  place of the document with the same `id`, `class`, `fill`, `stroke`, `style`, `transform` and every other attribute (only `d`
  changes, and `x`, `y`, `width`, `height`, `cx`, `r`, `points`... of the old shape type go).
- **Transforms are honoured.** Every shape is measured in the drawing space (the `viewBox` units) with its own `transform` and those of its
  groups. The result is mapped back into the shape's own space, so a scaled, rotated or skewed shape keeps its transform and still lands
  where the operation says. Distances (`distance`, `tolerance`, `spacing`) are in drawing units whatever the shape's transform. A shape
  whose transform scales it to nothing cannot be mapped back, and the call fails with `invalid_svg` naming it.
- **Curves come back as curves.** The operations work on the exact outline of the shape (arcs and Béziers are flattened finely), then fit
  cubic Béziers to the result again, keeping real corners sharp (`cornerAngle`, default 28 degrees of turn; `curves: false` keeps the
  polygon). A circle that is subtracted from stays a handful of Béziers, not hundreds of lines. `tolerance` is the largest distance the
  result may be from the exact outline (default: 1/4000 of the drawing's longer side, 1/500 for `vector.simplify`).
- **Atomic.** A call computes everything first and writes after. When anything fails (a missing id, an empty result, a bad argument) the
  file is exactly as it was.
- **Same call, same bytes.** The operations are deterministic.
- **Not edited:** `<text>` (it has no outline here), shapes inside `<defs>`, `<clipPath>`, `<mask>`, `<pattern>`, `<symbol>`, `<marker>`,
  and `<use>` instances (the shape they point to is). CSS rules in `<style>` are not read: `fill`, `stroke`, `stroke-width` and
  `fill-rule` come from attributes and `style="..."` (with inheritance from groups), and the result carries a warning when the SVG has
  such rules. Gradients and filters stay as they are.

## Picking elements

`elements` (or `element`, `key`) takes an SVG id, a selector, or a list of them. A group stands for the shapes in it, in document order.
Selectors: `#id`, `.class`, a tag (`path`), `[attr]`, `[attr=value]` (also `~= ^= $= *= |=`), `*`, `:first-child`, `:last-child`,
`:nth-child(2)`, compounds (`path.ring`), descendants (`g path`), children (`g > path`) and lists (`#a, .b`). A word that is an id is
an id. An id or selector that matches nothing is an error with the ids that exist and a "did you mean".

## Commands

### `vector.info`

Lists the drawable elements: `tag`, `id`, `bounds` `[x, y, w, h]` in the drawing space, `nodes`, `curves`, `closed`, `fill`, `stroke`,
`transform`; groups with the number of children. Also `canvas` (the viewBox) and `declaredSize`. Read-only. Use it first to find ids.

### `vector.boolean`

`{"source": "assets/art/badge.svg", "op": "subtract", "elements": ["disc", "hole"]}`

`op`: `union` (all merged), `subtract` (the later shapes removed from the first), `intersect` (what all cover), `exclude` (what an odd
number cover). The result is ONE `<path>` that takes the place, id, style and transform of the **first** shape; the other shapes are
removed (`keepInputs: true` keeps them). A group as an operand stands for the union of its shapes. `fill-rule` (`evenodd` or `nonzero`) is
read per shape, so a ring drawn with an even-odd hole is a ring. Needs two or more shapes; an empty result (`intersect` of shapes that do
not overlap) is an error, never an empty path. A group that is emptied stays in the document (with its id and transform). Result:
`result` (the id), `removed`, `nodes`, `nodesBefore`, `bounds`.

### `vector.offset`

`{"source": "...", "elements": ["disc"], "distance": -3, "join": "round", "copy": true}`

Moves the outline by `distance` (positive grows, negative insets). `join`: `round` (default), `miter` (sharp, up to `miterLimit` times
the distance, then bevelled), `bevel`, `square`. Holes move the opposite way, as in any offset path. Each shape keeps its id, or with
`copy: true` stays and a copy `<id>-offset` follows it. Insetting by more than the shape is thick is an `empty_result` error. Result:
`results` (`element`, `nodes`, `bounds`).

### `vector.stroke_to_path`

`{"source": "...", "elements": ["swoosh"], "cap": "round", "dashes": [6, 4]}`

Turns the stroke into a filled outline using SVG's own rules: `stroke-width`, `stroke-linecap`, `stroke-linejoin`,
`stroke-miterlimit`, `stroke-dasharray` and `stroke-dashoffset`, read with inheritance, or the overrides `width`, `cap`, `join`,
`miterLimit`, `dashes` (`[]` = solid), `dashOffset`. The width is in the shape's own units, so a scaled shape keeps its look.

- A shape with **no fill** (line art) becomes the outline: fill = its stroke colour, `stroke="none"`, same id.
- A shape with a fill keeps its fill and id; the outline is added **after** it as `<id>-stroke`.
- A shape with no stroke is skipped with a warning (`color` strokes it anyway, with `width`); when none of the shapes has a stroke the call is an
  error.

Result: `results` (`element`, `from`, `role` `stroke`, `nodes`, `bounds`).

### `vector.simplify` and `vector.smooth`

`{"source": "assets/art/tree.svg", "tolerance": 0.4}`

`vector.simplify` rewrites each picked shape (default: all) with fewer nodes. A path with curves is refitted from its outline with as few
cubic Béziers as `tolerance` allows; a path of straight lines loses every vertex within `tolerance` of the line between its neighbours.
Corners stay corners. A shape that cannot lose nodes (a `<rect>`, a `<circle>`, an already minimal path) is left as it is and listed in
`unchanged`; the call then reports `changed: false` and writes nothing. To turn a polygon into curves use `vector.smooth`.

`vector.smooth` gives every node that is not a sharp corner smooth handles, so a polygon or a rough hand-drawn path flows through the
same nodes. `smoothness` 0 to 1 (default 1); nodes that turn more than `cornerAngle` stay sharp. Curves already in the path are kept;
only its straight segments get handles. A square, whose corners all turn 90 degrees, comes back unchanged.

### `vector.align` and `vector.distribute`

`{"source": "...", "elements": ["a", "b", "c"], "vertical": "middle", "to": "key", "key": "a"}`

`vector.align`: `horizontal` (`left`, `center`, `right`) and/or `vertical` (`top`, `middle`, `bottom`), relative to `to`: `selection` (the
union of the elements' bounds, the default for two or more), `canvas` (the viewBox, the default for one element) or `key` (given with
`key`: that element stays put). `vector.distribute`: `axis` and `by` (`gaps`, default: equal gaps between edges; `centers`: equal
distance between centres), or `spacing` for a fixed gap (the first element stays and the rest follow, negative overlaps). The elements
are ordered by position and the first and last stay put; three or more are needed.

A group moves as one piece (its bounds are the union of its shapes). Bounds are `visual` by default (they include half the stroke
width) or `geometry` (`bounds`). Elements are moved with their own `transform` attribute (a `translate(...)` is added or updated), so
ids, groups, styles and the coordinates of the shapes stay as they are; the move is computed in the drawing space, so parent transforms
(a scaled group) are honoured. Result: `moved` (`element`, `dx`, `dy`, in the drawing).

### `vector.repeat`

`{"source": "...", "element": "petal", "mode": "radial", "count": 8, "center": [50, 50]}`

Adds copies of ONE element (a shape or a group). `mode: "grid"`: `columns` x `rows` (the original included) with `spacing` between the
copies' bounds (a number or `[x, y]`). `mode: "radial"`: `count` elements in total around `center` (or `radius` away from the element) over
`sweep` degrees (default 360), turned to follow the circle (`orient: false` keeps them upright). `rotation` turns each copy that many
degrees more than the last about its own centre. Angles are in degrees, clockwise on screen, 0 pointing right.

Copies are clones placed with a `transform` attribute, named `<id>-2`, `<id>-3`... (ids inside a copied group get the same suffix) and
placed right after the original in the drawing. Result: `original`, `copies`, `count`.

### `vector.style`

`{"source": "assets/art/crest.svg"}`

Applies the `style` of `assets.json` ([ASSETS.md](ASSETS.md), "House style"):

- `outline` (`color`, `width` in pixels of the SVG's *declared* size) is put on every **filled** shape as `stroke` and `stroke-width`.
  The width is converted to viewBox units (`width="200"` over `viewBox="0 0 100 100"`: a 2 px outline is 1 unit) and divided by the
  shape's own scale, so the line is the same width on screen. Line art (no fill) already has its strokes and is skipped
  (`outlineSkippedNoFill`).
- `palette` snaps every `fill`, `stroke` and gradient `stop-color` to the nearest colour of `style.palette` (nearest in RGB; alpha is
  kept). `url(...)`, `none` and `currentColor` are left alone. Result: `recoloured` and the first `colours` mapped.

With neither argument both are applied, whichever the guide defines. One asked for alone applies only that one (`{"outline": true}`);
one switched off alone applies the other (`{"outline": false}`). Give values instead of `true` to override the guide:
`{"outline": {"width": 2, "color": "#101018"}}`, `{"palette": ["#101018", "#e8e0d0"]}`. `elements` limits it to some shapes (default:
the whole drawing). A guide with neither an outline nor a palette is an error that says how to add them.

## Editing by hand

`vector.add`, `vector.nodes`, `vector.set_path`, `vector.set`, `vector.transform`, `vector.delete`, `vector.duplicate`, `vector.group`,
`vector.ungroup`, `vector.reorder` and `vector.assign_ids` edit one thing at a time, the way a drawing program does. They take the same
`source` / `svg` / `document` + `layer`, `out`, `overwrite`, `dryRun` and `previewSize` as the rest, and keep the file as described in "What
is edited, and what is kept": ids, groups, `transform` attributes and the text of everything they do not touch stay as they were. Points
are in the drawing space (the `viewBox` units) and are mapped back into the element's own space through its transforms; `space: "local"`
on `vector.add`, `vector.nodes` and `vector.set_path` means the element's own numbers.

| Command | Does | Main arguments |
| --- | --- | --- |
| `vector.add` | one new element at the end of the drawing, of `parent`, or in front of `before` | `kind` path (`d`), rect (`x`, `y`, `width`, `height`, `cornerRadius`), ellipse (`center`, `rx`, `ry`: a `<circle>` when equal) or line (`from`, `to`); `fill`, `stroke`, `strokeWidth`, `id`... Open paths and lines get a stroke and no fill |
| `vector.nodes` | a list of node operations on ONE shape (a rect or circle becomes a path with the same outline) | `element`, `ops` |
| `vector.set_path` | the outline of one shape | `element`, `d`, `space` (default local) |
| `vector.set` | presentation properties of shapes or groups | `elements`, `fill`, `stroke`, `strokeWidth`, `opacity`, `fillOpacity`, `strokeOpacity`, `fillRule`, `lineCap`, `lineJoin`, `miterLimit`, `dashes`, `hidden`, `locked`, `id`, `attributes`; `null` removes a property |
| `vector.transform` | a drawing-space transform written as the `transform` attribute (the nodes are not rewritten) | `elements`, `translate`, `scale`, `rotate`, `flip`, `matrix`, `about` |
| `vector.delete`, `vector.duplicate` | remove, or copy right after the original (`<id>-copy`) | `elements`, `offset` |
| `vector.group`, `vector.ungroup` | wrap in a `<g>` (it takes the place of the topmost element), or dissolve one (its transform and inherited style go onto the children; a group with `clip-path`, `mask` or `filter` is refused) | `elements`, `id` |
| `vector.reorder` | `to` front, back, forward or backward; or `parent` (a group id or `root`) and `before` to move; the look is kept by compensating the transforms of the old and new group | `elements`, `to`, `parent`, `before` |
| `vector.assign_ids` | an id (the tag, `path`, `path-2`, `g`...) for every drawn element without one; `elements` limits it | `elements` |

`vector.nodes` numbers the nodes from 0 in path-data order, per subpath (`subpath`, default 0). The operations run in order, all or
nothing:

| `op` | Arguments |
| --- | --- |
| `move` | `node`, `to` or `by`, `handles` (false leaves the handles where they are) |
| `handle` | `node`, `which` in/out, `to`, `link` auto / none / angle / mirror (auto: a smooth node keeps its handles on one line, a symmetric one mirrors them) |
| `insert` | `segment` and `t`, or `at` near the path (the curve keeps its shape) |
| `delete` | `node`, `keepShape` |
| `convert` | `node`, `to` corner / smooth / symmetric |
| `break` | `node`: opens a closed subpath there, or splits an open one |
| `join` | `node`, `otherNode`, `other` (the subpath), `connect` merge / line: two ends |
| `close`, `reverse` | the subpath |
| `append` | `at`, `out`, `end` end / start: continues an open path; a `subpath` equal to the number of subpaths starts a new one |

`vector.set` with `hidden: true` writes `display="none"` (every renderer honours it); `locked: true` writes `data-locked="true"`, which only
the Vector panel reads (it does not pick or move a locked element; the picture is unchanged). `id` renames ONE element and updates the
`href`, `xlink:href` and `url(#...)` that point to it.

**Parametric shapes.** `vector.shape` with `parametric: true` also writes `data-fa-shape` (the kind) and `data-fa-args` (its arguments as
JSON) on the element, so an editor can show them as fields; calling `vector.shape` again with `replace: "<id>"` and new arguments redraws
that element (its id, style and transform stay, and `replace` cannot be combined with `id`, `parent`, `before`, `transform` or the style
arguments). Any command that changes the outline of such an element (`vector.nodes`, `vector.set_path`, a boolean...) removes both attributes: it is a plain path from
then on. A `ribbon` is a group, so it cannot be parametric.

**`preview: false`** skips the `$image` picture in the result. A caller that draws the result itself (the Vector panel does, many times a
second while a handle is dragged, with `dryRun`) asks for no picture. **`bake: false`** (with `document`) writes the layer without baking the
document's PNG; `image.save` bakes it later.

## Building shapes

These commands **insert** new elements (or, for `vector.mirror`, `vector.text_to_path` with `elements` and `vector.shade`, rework existing
ones) with exact geometry. They take the same `source` / `svg` / `document` + `layer`, `dryRun`, `out`, `overwrite`, `tolerance`,
`decimals` and `previewSize` as the commands above and return the preview as `$image`. Names: `shape` builds a *named* form
(`kind`), `blob` a free-form one, `mirror` and `shade` act on shapes that exist, `text_to_path` says what happens to the text.

### Placement arguments

`vector.shape`, `vector.blob` and `vector.text_to_path` (with `text`) share these:

| Argument | Meaning |
| --- | --- |
| `id` | the new element's id (default: the kind, `star`, `blob`, `text`; a taken name gets `-2`, `-3`...). An id the SVG already has is an `exists` error |
| `parent` | ONE group (`<g>`) to put it in, at the end of the group. Coordinates are then **the group's own**, so a translated or scaled group moves and scales the shape |
| `before` | ONE element it goes in front of in the drawing order (in the same group) |
| `transform` | a `transform` attribute for the new element |
| `fill`, `stroke`, `strokeWidth`, `opacity` | the style. Default: a blue fill and no stroke for closed shapes; no fill and a dark stroke 1% of the drawing's longer side wide for open curves |
| `attributes` | any other attributes: `{"class": "body", "stroke-linejoin": "round"}` |

Positions and sizes are in the parent's coordinates (the `viewBox` at the top level). Anything left out defaults to a good size in the middle
of the drawing, so `{"kind": "star"}` works on its own. Angles are degrees, clockwise on screen, 0 pointing right, **-90 up**.

### `vector.shape`

`{"source": "assets/art/badge.svg", "kind": "star", "points": 6, "innerRatio": 0.45, "roundness": 0.3, "fill": "#f2c14e"}`

| `kind` | Arguments (defaults) |
| --- | --- |
| `star` | `center`, `radius` (to the tips), `points` 3-128 (5), `innerRatio` 0.02-0.98 (0.5: the valleys' radius over the tips'), `roundness` 0-1 (0), `rotation` (-90) |
| `gear` | `center`, `radius` (to the tooth tips), `teeth` 3-128 (8), `depth` (0.2 of the radius), `toothWidth` (0.5 of the pitch), `hole` (0.3 of the radius, 0 for none, a second sub-path), `rotation` |
| `polygon` | `center`, `radius` (to the corners), `sides` 3-128 (6), `cornerRadius` (0; a true circular fillet in the parent's units, cut down where the sides are too short), `rotation` |
| `arrow` | `from` (the tail), `to` (the tip), `shaftWidth`, `headLength`, `headWidth`, `curve` -0.5..0.5 (0 straight; the bend as a fraction of the length, positive to the right of `from` -> `to`, curves are Béziers) |
| `bubble` | `center`, `width`, `height`, `cornerRadius`, `tail` (false for none), `tailTo` (the tip, **outside** the box: the tail grows from the nearest side and points at it), `tailWidth`, `tailRoundness` 0 sharp .. 1 round |
| `ribbon` | `center`, `width`, `height` (the front band), `extent` (how far the tails stick out), `drop` (how much lower they sit, also the fold size), `notch` (V cut in the ends, 0 for straight), `foldFill` |

An argument that belongs to another kind (`teeth` on a star) is an error naming the arguments of the kind you asked for. A `bubble` whose
`tailTo` is inside the box is an error too. A `ribbon` is a `<g>` of five paths (`<id>-tail-left`, `-tail-right`, `-fold-left`, `-fold-right`,
`-band`); the band takes `fill`, the folds are a darker OKLab shade of it unless `foldFill` is given.

Result (a star, from a real run): `{"element": "badge-star", "nodes": 24, "curves": true, "bounds": [17.518, 12.721, 64.965, 74.559], "parent": "svg", "kind": "star", "points": 6, "changed": true}`.
A speech bubble pointing at `[30, 92]` in a 100 x 100 drawing: `{"kind": "bubble", "tailTo": [30, 92], "id": "say"}` gives
`<path id="say" d="M25 28 L75 28 C81.075 28 86 32.925 86 39 ... L33.815 82.694 C32.606 85.643 28.334 85.335 27.561 82.243 L25.875 75.499 ..." fill="#6d9eeb"/>`:
the tail leaves the bottom side and its rounded tip reaches y = 84.7.

### `vector.blob`

`{"source": "assets/art/cloud.svg", "points": [[20,50],[50,20],[80,50],[50,80]], "fill": "#e8eef7"}`

A smooth closed shape from a few `points` ([x, y] each, 3 or more), or with `closed: false` an open curve (2 or more; a stroke and no fill by default).

- `fit: "through"` (default): the curve passes **through** every point, as a cardinal spline. `tension` 0 is straight lines, 0.5 (default) the usual
  smooth curve, up to 1.5 loose and overshooting.
- `fit: "around"`: the points are a **control polygon**; the curve is a uniform cubic B-spline that stays inside it and never touches it, and is
  smooth at every point. `tension` does not apply (a warning says so).

The four points above give `<path id="cloud" d="M20 50 C20 40 40 20 50 20 C60 20 80 40 80 50 C80 60 60 80 50 80 C40 80 20 60 20 50 Z" .../>`.

### `vector.mirror`

`{"source": "assets/art/face.svg", "elements": ["half"], "axis": "vertical", "at": 50}`

Reflects each picked shape across the line `x = at` (`axis: "vertical"`) or `y = at` (`"horizontal"`). `at` is a number in the drawing's
coordinates, `"canvas"` (default: the drawing's middle line) or `"start"` / `"end"` (the shape's own left or top / right or bottom edge).

- `weld: true` (default): the shape and its reflection are **united into one path** that keeps the shape's id, style and group, so you draw
  half a face, a wing or a vase and get the whole. Points within `snap` of the axis (default twice the tolerance) are put on it first, so the halves
  meet without a hairline. Open lines cannot be welded: they get the copy.
- `weld: false`: the mirrored copy is added after the original as `<id>-mirror`, with the exact curves (no recomputing).

From a real run, `<path id="half" d="M50 10 L80 30 L70 90 L50 90 Z"/>` mirrored at 50 becomes `<path id="half" d="M80 30 L70 90 L30 90 L20 30 L50 10 L80 30 Z"/>`
(bounds `[20, 10, 60, 80]`); the seam has no node left. Transforms are honoured.

### `vector.text_to_path`

`{"source": "assets/art/title.svg", "text": "LEVEL 3", "font": "builtin:display", "size": 24, "at": [50, 40], "anchor": "middle"}`

Text becomes **one `<path>`** (fill rule nonzero), so the picture needs no font installed. It uses the engine's own text stack: HarfBuzz shaping
(kerning, ligatures, joining scripts such as Arabic, right-to-left), the built-in DejaVu Sans (`font` omitted or `"builtin"`) and families
`builtin:serif`, `builtin:hand`, `builtin:display`, `builtin:blackletter`, `builtin:pixel`, or a project `.ttf` / `.otf`. A character the font lacks is
drawn from DejaVu Sans, or left out with a warning.

- With `text`: `size` is the em height in the parent's units, `at` the point of the first baseline selected by `anchor` (`start`, `middle`, `end`;
  default: centred in the drawing), `letterSpacing` in ems, `lineSpacing` a multiplier (a `\n` starts a line). Result: `advance` (the widest line,
  in the parent's units), `lines`, `glyphs`, `lineHeight`.
- With `elements`: each `<text>` of the drawing becomes a path **in the same place**, keeping its id, class, fill and transform; position, `font-size` and
  `text-anchor` are read from it. Pass `font` since an SVG family name cannot be looked up.

`{"text": "GO", "size": 40, "at": [50, 65], "anchor": "middle"}` gives `advance` 62.48, 2 glyphs, bounds `[21.006, 35.313, 57.988, 30.254]`.

### `vector.shade`

`{"source": "assets/art/orb.svg", "elements": ["orb"], "light": "upper-left", "depth": 8}`

For each solid shape adds two bands right after it, with its transform: `<id>-shadow` (the part of the shape on the side **away** from the light) and
`<id>-highlight` (the part on the light's side). Both are the shape minus itself pushed along the light by `depth` (the shadow) or against it by
`highlightDepth` (default 60% of `depth`; `depth` defaults to 10% of the shape's smaller side), so they never leave the shape. `shadow: false` or
`highlight: false` builds one. A shape without a solid fill needs `shadowColour` / `highlightColour`.

- **Light.** `light` is the direction **towards the light**, in degrees counter-clockwise from the right with y up (the same as the style guide's
  `lightDirection`): 90 from above, 135 upper-left, 0 from the right; or a name (`upper-left`, `top`...). Default: the style guide's `lightDirection` (docs/ASSETS.md,
  "House style"), and 135 if the project sets none; the result says which one was used (`light.from`: `argument`, `style` or `default`).
- **Colours.** If the fill is a colour of the style palette (`assets.json` `style.palette`), the bands use the next darker and next lighter colours of
  the palette (its colour ramp when one is declared). Otherwise the fill is shifted in OKLab by `strength` (default 0.12) and a warning says the
  fill was not in the palette. `shadowColour` / `highlightColour` set them, `shadowOpacity` / `highlightOpacity` fade them. Each band reports
  `colourFrom`: `palette ramp`, `palette`, `oklab` or `argument`.

On a red disc (`#cc3333`) lit from the upper left: `orb-shadow` is `#a70000` along the lower right, `orb-highlight` `#f1645d` along the upper left.

## Characters in parts

`vector.to_rig` makes an illustrated character animate with no other step: every named group of the SVG is a **part**, drawn alone,
trimmed and packed into one atlas, with a **joint** (the pivot it turns about) and a prefab that has one entity per part, in the
hierarchy of the drawing, with a `Sprite` (region, size, pivot, layer) and a `Bone2D`. Rotating a part (`Transform.rotation.z`, in a clip)
turns it and everything under it about its joint. (A character drawn as pictures instead of an SVG is rigged by `rig2d.create`
and `rig2d.split`, and `anim2d.generate` makes its walk, jump and attack clips from the rig: docs_read {"name":"animation"},
"Rigging from parts" and "Generating clips".) Write the SVG with this in mind:

```svg
<svg viewBox="0 0 200 300" width="200" height="300">
  <g id="leg_r">...</g> <g id="leg_l">...</g>             <!-- drawn first = behind -->
  <g id="arm_upper_r">...</g> <g id="arm_lower_r">...</g>
  <g id="torso">...                                       <!-- a group in a group is a child part -->
    <g id="head"><circle .../><circle id="head-pivot" cx="100" cy="76" r="2"/></g>
  </g>
  <g id="arm_upper_l">...</g> <g id="arm_lower_l">...</g>
</svg>
```

`{"source": "assets/art/hero.svg", "pixelsPerUnit": 4}` writes `assets/art/hero_parts.png` (the atlas) and `prefabs/hero.prefab.json`.

**What is a part.** Every group with an id (`<g id="arm_upper_l">`). Ids an editor makes up (`g1234`, `path-12`, `layer1`), ids that
start with `_` and Inkscape layers do not count; a shape with an id outside every group is a part too. `parts` names them yourself (ids
or selectors). A group's own shapes are the picture of the part; the shapes of a part nested inside belong to that child. The part's
name in the prefab is its id. Shapes that belong to no part are left out of the rig and the result says so; a part that draws
nothing is a joint with no picture (a child of it still hangs from it). A part is one sprite, so it is drawn at the place of its first
shape: do not draw another part between two of its shapes (a warning says when you do).

**Pictures: one atlas, or one file each.** `layout: "atlas"` (default) packs the parts into one PNG (`atlas`, default
`assets/art/<name>_parts.png`) and each `Sprite` has a `region` in it: one texture, so one draw call for the whole character.
`layout: "files"` writes `assets/art/<name>_parts/<part>.png` instead (`atlas` is then the folder), for a character you edit part by
part in another program. Each picture is trimmed to the ink of its part and padded by `padding` pixels (2, or 1 for pixel art) of
transparent pixels, so filtering does not bleed into a neighbour. `scale` is the pixels drawn per drawing unit (default: the SVG's size over its
viewBox); `pixelsPerUnit` is how many of those pixels are one world unit (default: the style's `texelsPerUnit`, else `scale`).
`pixelArt` (default: the style's) is written to every `Sprite.pixelArt`.

**Joints, in this order.** (1) `pivots` `{"part": [x, y]}`, in drawing units; (2) a marker: any shape with the id `<part>-pivot`
(or `<part>_pivot`) anywhere in the SVG, whose centre is the joint (it is not drawn and not part of any picture); (3) a
`data-pivot="x y"` attribute on the group; (4) the **overlap** with the nearest ancestor that has a picture: the centre of where
the two pictures cover each other, moved to the end of the part that is nearer when the part is long (an arm's joint is its
shoulder end, a forearm's its elbow end); (5) the top centre of the part. The result says which one each part used
(`pivotFrom`: `pivots`, `marker`, `data-pivot`, `overlap` or `default`) and the picture shows a red cross at each joint: where one
is off, put a `<part>-pivot` shape there.

**Hierarchy, in this order.** Nesting in the SVG; then `data-parent="<part>"` on a group and `parents` `{"part": "parent"}` (`""` makes
a part a child of the rig's root); then, unless `naming: false`, the names: `arm_lower_l` hangs from `arm_upper_l` (an `upper` word
is replaced by `lower`, with `_`, `-`, `.` or space between the words), and when exactly one of `root`, `body`, `torso`, `trunk`,
`hips`, `pelvis` or `chest` is left with no parent, the other parts with none hang from it. `parentFrom` says why. A part that would
hang from its own descendant is an error.

**Draw order.** `Sprite.layer` follows the order of the SVG (the part whose first shape comes first is the furthest back), starting at
`layer` (default 0), one per part. A part is also drawn in front of its parent only if the SVG draws it later: there is no rule
that a child is on top.

**Bones.** Each part gets a `Bone2D` whose `length` is the distance from its joint to the farthest child joint (a part with no
children: twice the distance to the middle of its picture, at least half of its longer side). `data-min-angle` / `data-max-angle`
on a group set `Bone2D.minAngle` / `maxAngle` in degrees. These bones are the joint skeleton of the rig, at rest rotation 0 (the
parts are placed by their positions); a skeleton made for IK (`IK2D`, a chain pointing along +X) is `bones.create`'s job. Use the
rig's entities directly: clips rotate `Transform.rotation.z` by the path of names (`"torso/arm_upper_r/arm_lower_r"`).

**Coordinates.** The prefab's root is at the **bottom centre** of the drawing (`origin`: `"bottom-center"`, `"center"`, `"top-left"`
or a point `[x, y]` in the drawing), so the feet stand on the root. The drawing's y points down and the engine's up: the prefab's
y is flipped. Each part's `Transform.position` is its joint, relative to its parent's, in world units
(pixels / `pixelsPerUnit`); `Sprite.pivot` is the joint inside the picture (0 to 1, from the bottom-left), so the picture hangs
from the joint and turns about it.

**The rest pose is the SVG.** The command draws the SVG whole, puts the prefab's sprites back together on the CPU from what it wrote
(region, size, pivot, position, layer) and compares: `restPose` `{matches, maxDifference, differingPixels, tolerance}` (the
largest difference of any pixel, premultiplied, of 255; `matches` is a difference of at most 8, the rounding of the edges). The
`$image` is the SVG on the left and the rig at rest on the right, a cross at each joint. A mismatch has a warning that names the usual causes:
a shape outside every part, a part drawn around another one, a mask or clip shared across parts.

**Running it again.** The prefab is **updated in place**, not rebuilt: entities keep their names and everything you added (an
`Animator` on the root, colliders, scripts, children that are not parts); only `Transform.position`, `Sprite` and
`Bone2D.length` (and the limits, when the SVG gives them) are rewritten, so clips that name the parts by path keep working. A part
that is new in the SVG is added (`added`). A part that is in the prefab (it draws this rig's picture) and no longer in the SVG
(`removed`) stays, drawing its stale region, and a warning names it, suggests the closest new name (a renamed group) and lists the
clips that have tracks on it. `prune: true` removes those entities (their own children move up one level). A prefab that exists and
draws none of this rig's pictures is not touched without `overwrite: true`; a picture this command did not make is not replaced
without it either. `dryRun: true` does everything and writes nothing.

**It goes stale like any recipe.** The atlas (or each part picture) records a recipe in `assets.json` with the SVG as its input, so
`assets.regenerate {"stale": true}` redraws the rig when the SVG changes and `factoria validate` warns until then.

### A worked example

A character with eight parts (`assets/art/hero.svg`, 200 x 300), the head marked with `head-pivot`, everything else guessed:

```text
vector.to_rig {"source": "assets/art/hero.svg", "pixelsPerUnit": 4}

part          parent       joint (drawing)   from      position (local)   bone
leg_r         torso        [106, 180]        overlap   [1.5, 30.0]        25.0
leg_l         torso        [81, 180]         overlap   [-4.75, 30.0]      25.0
arm_upper_r   torso        [137, 85]         overlap   [9.25, 53.75]      10.0
arm_lower_r   arm_upper_r  [136, 125]        overlap   [9.0, 43.75]       12.5
torso         (root)       [100, 80]         default   [0.0, 55.0]        25.4
head          torso        [100, 76]         marker    [0.0, 56.0]        13.0
arm_upper_l   torso        [63, 85]          overlap   [-9.25, 53.75]     10.0
arm_lower_l   arm_upper_l  [63, 125]         overlap   [-9.25, 43.75]     12.5
atlas 250 x 169, restPose {"matches": true, "maxDifference": 1, "differingPixels": 0}
```

(The positions of the table are world units from the rig's origin, as the result lists them; in the prefab each is relative to its
parent.) The prefab, abridged:

```json
{ "format": "factoria.prefab/1",
  "entity": { "name": "hero", "components": { "Transform": { "position": [0, 0, 0] } },
    "children": [ { "name": "torso",
      "components": { "Transform": { "position": [0.0, 55.0, 0] },
        "Sprite": { "texture": "assets/art/hero_parts.png", "region": [0, 0, 68, 114], "size": [17.0, 28.5], "pivot": [0.5, 0.9825], "layer": 4, "pixelArt": false },
        "Bone2D": { "length": 25.4472 } },
      "children": [ { "name": "arm_upper_r", "components": { "Transform": { "position": [9.25, -1.25, 0] }, "...": "..." },
                      "children": [ { "name": "arm_lower_r", "...": "..." } ] }, "..." ] } ] } }
```

To animate it, put an `Animator` on the root entity of the prefab (`"Animator": {"clips": {"wave": "anim/hero_wave.anim.json"}, "clip": "wave"}`)
and write the clip with `anim.create_clip`; this one lifts the right arm at the shoulder and bends the forearm back and forth, and
`anim.check {"entity": "hero", "clip": "wave"}` finds nothing to fix:

```json
{ "format": "factoria.anim/1", "duration": 1.2, "loop": true,
  "doc": "Waves the right arm: the shoulder lifts the arm, the elbow bends it back and forth.",
  "tracks": [
    { "path": "torso/arm_upper_r", "component": "Transform", "field": "rotation.z",
      "keys": [ { "t": 0, "value": 0 }, { "t": 0.3, "value": 150, "interp": "sineInOut" }, { "t": 0.9, "value": 150 }, { "t": 1.2, "value": 0, "interp": "sineInOut" } ] },
    { "path": "torso/arm_upper_r/arm_lower_r", "component": "Transform", "field": "rotation.z",
      "keys": [ { "t": 0, "value": 0 }, { "t": 0.3, "value": 0 }, { "t": 0.5, "value": -25, "interp": "sineInOut" }, { "t": 0.7, "value": 25, "interp": "sineInOut" },
                { "t": 0.9, "value": 0, "interp": "sineInOut" }, { "t": 1.2, "value": 0 } ] } ] }
```

See [ANIMATION.md](ANIMATION.md) for clips, the Animator and `anim.filmstrip` (the poses as one picture).

## Trace an image

`vector.trace` turns a raster picture (a rough illustration, a generated image, a sprite) into an SVG made of filled shapes, one group per
colour, that the other `vector.*` commands then edit. Nothing outside the engine is needed.

```text
vector.trace {"image": "assets/art/hero.png", "colours": 6, "tolerance": 0.6}
```

| Argument | Meaning |
| --- | --- |
| `image` / `source` / `document` | exactly one: a PNG, JPG, BMP or TGA of the project, or a `*.image.json` (its flattened picture is traced) |
| `colours` | a count (1 to 64, default 8) or a list `["#102a43", "#f0b429"]`. A count picks the colours from the picture (median cut and k-means in OKLab, the same result every run); a picture with fewer colours keeps its own. With a list every opaque pixel takes the nearest listed colour |
| `tolerance` | the largest distance, in pixels of the picture, between a fitted curve and the smoothed pixel outline (0.05 to 20, default 0.5). Larger: fewer nodes, softer shapes |
| `minArea` | a region (pixels of one colour that touch along an edge) smaller than this is a speckle and takes the colour it shares the longest border with, "no colour" included (default 4; 0 or 1 keeps all) |
| `cornerAngle` | a vertex that turns more than this many degrees (1 to 89, default 28) stays a sharp corner; the others become curves |
| `alphaThreshold` | pixels with alpha below this (default 128) are "no colour": nothing is drawn there, so a transparent background stays transparent |
| `smooth` | `true` (default) smooths the stairs of slanted and curved pixel edges; `false` keeps every pixel corner, for hard pixel art (more nodes, exact squares) |
| `out`, `overwrite`, `dryRun` | `out` defaults to the picture's path with `.svg`; an existing file needs `overwrite: true`; `dryRun` returns the text in `svg` and writes nothing |
| `preview`, `previewSize`, `measure` | the `$image` preview (default 512 px on the longer side), and whether to draw the SVG back to measure `colourMatch` |

**The SVG.** `viewBox="0 0 width height"`: one unit is one pixel of the picture, y down. Each colour is `<g id="colour-<n>" fill="#rrggbb"
fill-rule="evenodd">`, painted largest area first, with one `<path id="colour-<n>-<m>">` per connected piece (its outline and its holes).
Edit it like any SVG: `vector.set` a fill, `vector.style` to snap to the palette, `vector.simplify` for fewer nodes, `vector.boolean`.

**Touching colours share one edge.** A layer covers its own pixels and the pixels of every colour painted after it, so the later layer's
outline lies on top of the earlier layer's fill. There is no hairline gap between two colours, whatever the renderer's anti-aliasing does,
and an edge is fitted once. The `pixels` of a layer count its own colour; the area it covers is larger.

**Result.** `layers` (colour, `pixels`, `paths`, `nodes` of each, in painting order), `colours`, `paths`, `nodes`, `speckles` (regions merged),
`tolerance`, `colourMatch` (0 to 1: the share of pixels that have their colour when the SVG is drawn back at the picture's size; the edge pixels the renderer
anti-aliases count as the colour they are nearest to), `svgBytes`, `written` and `path`, the `$image` preview, `nextSteps` and `warnings`.

**Limits** (counts, never time, so a result does not depend on the machine): a picture of at most 2048 x 2048 pixels (`image.resize` a bigger one first),
at most 64 colours and 500000 nodes in all. Past a limit the call fails and says what to change (a larger `tolerance` or `minArea`, fewer
`colours`). Noise with no structure (a photograph with 64 colours) makes many small regions: raise `minArea` or lower `colours`.

Choosing the options: a painted illustration traces well with 6 to 12 colours, `minArea` 8 to 30 and `tolerance` 0.5 to 1. A pixel-art
sprite: `colours` as the sprite's own palette, `smooth: false`, `minArea` 1. A flat logo: `colours` 2 to 4, `tolerance` 0.3. If `colourMatch` is low
the palette is too small for the picture; if the node count is high, raise `tolerance` or `minArea`.

## Errors

Every error names the argument (a JSON pointer such as `/elements/1`), what is wrong and how to fix it:

| Code | When |
| --- | --- |
| `invalid_svg` | the SVG is not well-formed XML or has no `<svg>` root (line and column named), or a shape cannot be used: path data with a mistake, a transform that scales it to nothing |
| `not_found` | an id or selector matches nothing, or the `source`/`document` does not exist; lists the ids and suggests the closest |
| `invalid_argument` | a wrong, missing or unknown argument (an unknown name gets a "did you mean"), one shape for a boolean, `vector.stroke_to_path` on shapes with no stroke, an `align` with nothing to do |
| `empty_result` | the operation leaves nothing (the shapes do not overlap, an inset removed the shape) |
| `exists` | `out` exists and `overwrite` is not true, or the `id` of a shape to add is already in the SVG; `vector.to_rig`: a picture it did not make, or a prefab that draws none of its pictures |

## A workflow

1. `assets.rasterize_svg` or `vector.info` to see what there is.
2. Combine: `vector.boolean` a shield from a circle and a rectangle, `vector.offset` an inset copy for the inner line (`copy: true`).
3. `vector.stroke_to_path` the line art so its width scales with the shape; `vector.simplify` the result.
4. Build the parts you would draw badly by hand: `vector.shape` (a gear, a star, a bubble), `vector.blob` (a cloud), `vector.mirror` (half a
   face), `vector.text_to_path` (a title); then `vector.shade` them from the style's light. `vector.align` / `vector.distribute` /
   `vector.repeat` the parts into a layout; `vector.style` last, so the outline and palette are the project's.
5. A character drawn in named groups: `vector.to_rig` (see "Characters in parts"), then animate the prefab.
   A raster picture to clean up: `vector.trace` it (see "Trace an image"), then edit the SVG with the commands above.
6. Look at each `$image`; `assets.rasterize_svg` the final `.svg` to its PNG (or keep it as an svg layer of a `*.image.json`), then
   `assets.check_art` it.

## For code that builds on this

The operations live in `tools/common/src/vector_*.cpp` (`vector_svg.h`: the round-tripping SVG tree, selectors and styles; `vector.h`:
paths, the Clipper2 clipping on an integer grid, the stroker and the Bézier fitting; `vector_ops.h`: one function per command that edits
an `SvgDoc`; `vector_shapes.h`: the shape geometry). The shapes are also available without a command in `fa/tooling/vector.h`
(`vector_star_path`, `vector_gear_path`, `vector_polygon_path`, `vector_arrow_path`, `vector_bubble_path`, `vector_ribbon_paths`,
`vector_blob_path`, `vector_text_path`), each returning the `d` of a path (y down, angles clockwise on screen); text outlines come from
`outline_text` in `fa/render/fonts.h`. Clipping and offsetting use [Clipper2](https://github.com/AngusJohnson/Clipper2) (`external/clipper2`, Boost license).

The tracer behind `vector.trace` is `trace_image` in `fa/tooling/vector_trace.h` (an `Image` and `TraceOptions` in, an SVG and the counts out); the colour picking is
`quantize_colours` in `fa/core/palette.h`.
