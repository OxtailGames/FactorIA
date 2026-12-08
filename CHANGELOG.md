# What's new in FactorIA

The editor shows these notes when it offers an update, and each release on GitHub uses its section. Newest first.

Older versions, one file per minor version with its patch releases: [0.46](changelog/0.46.md), [0.45](changelog/0.45.md), [0.44](changelog/0.44.md), [0.43](changelog/0.43.md), [0.42](changelog/0.42.md), [0.41](changelog/0.41.md), [0.40](changelog/0.40.md), [0.39](changelog/0.39.md), [0.38](changelog/0.38.md), [0.37](changelog/0.37.md), [0.36](changelog/0.36.md), [0.35](changelog/0.35.md), [0.34](changelog/0.34.md), [0.33](changelog/0.33.md), [0.32](changelog/0.32.md), [0.31](changelog/0.31.md), [0.30](changelog/0.30.md), [0.29](changelog/0.29.md), [0.28](changelog/0.28.md), [0.27](changelog/0.27.md), [0.26](changelog/0.26.md), [0.25](changelog/0.25.md), [0.24](changelog/0.24.md), [0.23](changelog/0.23.md), [0.22](changelog/0.22.md), [0.21](changelog/0.21.md), [0.20](changelog/0.20.md), [0.19](changelog/0.19.md), [0.18](changelog/0.18.md), [0.17](changelog/0.17.md), [0.16](changelog/0.16.md), [0.15](changelog/0.15.md), [0.14](changelog/0.14.md), [0.13](changelog/0.13.md), [0.12](changelog/0.12.md), [0.11](changelog/0.11.md), [0.10](changelog/0.10.md), [0.9](changelog/0.9.md), [0.8](changelog/0.8.md), [0.7](changelog/0.7.md), [0.6](changelog/0.6.md), [0.5](changelog/0.5.md), [0.4](changelog/0.4.md), [0.3](changelog/0.3.md), [0.2](changelog/0.2.md), [0.1](changelog/0.1.md).

## Unreleased

- **Chains in the rig document (M82).** `rig.add_chain {path, part, from?, segments?, count?, name?, mirror?}` records a chain of swinging bones (hair, a cape, a skirt, ears) in the rig document's `chains`; `rig.fit` and `rig.bake` place the bones along the part from the `from` bone to the part's far end (`count` strands around its section, `mirror` for `_l`/`_r` sets), name them `<name>_<strand>_<segment>`, and mark them with `chain` and `chainIndex` in `rig.info` and the baked .glb. `rig.remove_chain` undoes it and `rig.info` lists the chains. A rig over the 64-bone skin limit says how many bones each chain uses. Fix: a one-bone chain of the `tail` and `chain` templates now has `segment` 1 (it was 0). docs/RIGGING.md, "Secondary chains".
- **Chain and spring types (M82).** The shared base of the secondary motion packages: `RigChain` and `RigDoc::chains` (the types of `rig.add_chain`), `RigBoneFit::chain`, the glTF node extras `"chain"` read into `SkelNode::chain` and written by `rig.bake` (the bones of the whole-model `tail` and `chain` templates carry their template's name), the skin's bone sets as `RigBoneSet` (a 128-bit set instead of 64 bits, the same weights), and the components `SpringBones` and `SpringBones2D` with their fields, defaults and doc strings. They are registered and saved, but nothing simulates them yet: a scene that has them draws as before.
- Hair shading in the standard material (M82): `MeshRenderer.hair` (with `hairShift`, `hairSecondaryShift`, `hairSecondaryColor`, `hairWrap`, `hairFlowMap`) draws strands with two shifted highlights along the tangent, the second one tinted, and a soft wrap of the diffuse light; a glTF material carries it in `extras.factoriaHair`, custom materials set `Surface.hair*`, and with `hair` 0 the pixels do not change.

## 0.47.0

Cleaner art from rough sources (M81): `image.detect_pixel_grid` and `image.to_pixel_art {pixelSize: "auto"}` turn upscaled or blurred pixel art back into clean cells, `image.clean_edges` and `image.remove_background` take the halo and a flat background off a cut-out (and `assets.check_art` offers them as a `fix`), `image.sheet_from_video` and `image.sheet_fix` make an even, looping sprite sheet from a video or a rough sheet, `vector.trace` turns a flat picture into an SVG, model documents get `knobs` and `model.variants` with a review sheet to pick from, and `assets.directions_from_image` draws every facing of a character from one illustration and says how far each one drifted. The editor has buttons for all of it and the AI guide a recipe (9.23.1).

- **Model panel knobs and variants (M81).** The Model panel lists the document's knobs (a slider, drag field, switch, combo or colour per knob, with its doc string as the tooltip): dragging a slider moves the viewport and letting go writes the knob's default as one `model.edit` (op `knob`) and one undo step; **+ Knob** adds one and **remove** takes an unused one out (`remove_knob`). A parameter that a knob drives shows the knob's value with **Unbind** (writes the value as a plain number, one undo step), and **bind** on a parameter points it (or one entry of a vector) at a knob with an optional scale and offset (op `bind`). **Variants...** runs `model.variants` then `review.sheet` in a child process and opens the variants in the Review window. Autotest section M6.
- **Guides for cleaner art (M81).** The AI guide has a recipe, 9.23.1, with the order to follow for a rough source (check_art and its fix, pixel grid and `pixelSize: "auto"`, sheets from video and `image.sheet_fix`, directions with their drift numbers and redo, tracing, model variants); the make-art skill and the retro-2d template point to it.
- **Project panel art actions (M81).** Right-click a video for **Make sprite sheet...**, a PNG for **Fix sheet...** and **Trace to vector...** (the SVG opens in the Vector panel). Each is a popup with the command's main options, **Preview** (a dry run that writes nothing) and a button that runs it in a child process, so the editor never waits; a failure shows the command's own message and hint.
- **Image panel art tools and Art check (M81).** An Art tools section in the Image panel runs Detect pixel grid (with Snap to grid), To pixel art (auto), Clean edges and Remove background on the selected layer, each as one undo step, and the inspector shows the doc string of the `cleanEdges` and `removeBackground` effect fields. A new Art check window (the panel's Check art button, or the Project panel's right-click menu on a texture) lists every `assets.check_art` rule and has a button for each rule that carries a fix.
- **Pixel grid detection (M81).** `image.detect_pixel_grid` finds the cell size and offset of upscaled pixel art (edge
  spacing and colour runs per axis, autocorrelation for blurred edges) with a `confidence`; `image.to_pixel_art {pixelSize:
  "auto"}` snaps to that grid with one colour per cell (anti-aliasing and JPEG ringing ignored) and reports the `grid` it used.
- **Clean edges and remove background (M81).** `image.clean_edges` takes the halo off a cut-out (the edge colour is
  un-premultiplied against the estimated background and the soft rim trimmed); `image.remove_background` keys a flat or
  near-flat background (colour read from the border, `tolerance`, soft edge). Both are also image-document effects
  (`cleanEdges`, `removeBackground`), and `assets.check_art`'s fringe rules carry a `fix` {command, args, label} that runs the
  right one.
- **Sprite sheets from video, and sheet fixes (M81).** `image.sheet_from_video` turns an imported `.mpg` into a sheet and its
  clip (fps, from/to, crop, background key, near-duplicate frames dropped, the best loop found and its seam error reported).
  `image.sheet_fix` puts every frame of a rough sheet on one pivot (feet on one baseline), a uniform grid and new timing, and
  mirrors frames that face the wrong way.
- **Vector trace (M81).** `vector.trace` turns a flat picture into an SVG: one `<g>` per colour, contours with holes, specks
  removed, corners kept, a node budget. Its colours come from `quantize_colours` in `fa/core/palette.h` (median cut and
  OKLab k-means, deterministic).
- **Model knobs and variants (M81).** A `.model.json` can declare `knobs` (default, min, max, step, choices, doc) and point
  node fields at them with `{"$knob": name, "scale", "offset"}`; validation names the node and suggests knob names,
  `model.info` lists them and `model.edit` has the ops `knob`, `remove_knob` and `bind`. `model.variants {path, count, seed,
  vary, ranges}` writes deterministic variant documents with previews and a review sheet; `review.sheet` takes `model` items
  and `review.pick` bakes the chosen one (a failed bake puts every file back).
- **Directions from one illustration (M81).** `assets.directions_from_image` asks the image provider for each facing of a
  character with the illustration as reference, cleans the frames into sheets (sheet fix, clean edges, the pixel grid when
  the reference is pixel art), mirrors the missing sides, and reports palette and proportion drift per direction with a
  `redo` list; `dryRun` shows the requests and their cost first.
