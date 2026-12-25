# UI in the world

A `WorldCanvas` puts UI widgets on a rectangle that stands in the world: a settings panel on a wall, a screen on a
machine, a menu in front of a player in a headset. It works the same in a flat game, where the mouse is the pointer.

```json
{"id": "panel", "components": {
  "Transform": {"position": [0, 1.4, -1.2]},
  "WorldCanvas": {"size": [0.8, 0.6], "pixelsPerMetre": 1000}},
 "children": [
  {"id": "title", "components": {"UiElement": {"anchor": "topCenter", "position": [0, 30]},
                                 "Text": {"text": "Settings", "space": "screen"}}},
  {"id": "ok", "components": {"UiElement": {"anchor": "bottomCenter", "position": [0, -30]},
                              "Button": {"text": "OK", "size": [240, 64]}}}]}
```

The widgets are the screen's widgets, as children of the canvas entity: `Panel`, `Button`, `Toggle`, `Slider`,
`TextField`, `ScrollList`, `Interactable`, and `Text`, `Sprite`, `Shape2D` and `ParticleEmitter` in space `screen`.
Layout, themes, `UiMotion` and text effects work as they do on the screen ([MENUS.md](MENUS.md), [UI.md](UI.md),
[TEXT.md](TEXT.md)); the design size they are laid out in is the canvas's own, `size * pixelsPerMetre` pixels, with no
safe-area margins. Widgets under a canvas are never drawn on the screen.

## The component

| Field | Default | What it does |
|---|---|---|
| `size` | `[0.8, 0.6]` | width and height in metres |
| `pixelsPerMetre` | `1000` | the resolution of the widgets: at 1000 a UI pixel is a millimetre |
| `curve` | `0` | radius in metres of the vertical cylinder the rectangle is bent on, towards the viewer; 0 = flat |
| `doubleSided` | `false` | also seen from behind, the right way round (only the front is pointed at) |
| `onTop` | `false` | drawn over the scene instead of hidden by what stands in front of it |
| `lit` | `false` | lit by the scene's lights and shadows instead of showing its own colours |
| `interactable` | `true` | `false`: a display only; pointers go through it |
| `pokeDepth`, `pokeRelease` | `0.004`, `0.012` | the finger press (below) |

The canvas lies in its entity's XY plane, centred on it, x right and y up, and faces +Z: turn the entity to aim it. The
entity's scale scales it. A canvas draws its children, not widgets on its own entity.

A canvas side is at most 4096 pixels, and the canvases of a world hold at most 16 million pixels together: the ones
past that are not drawn and the log says which.

## Drawing

Each canvas has an image with mip levels, so text does not shimmer at a distance, and it is **drawn again only when
something in it changed**. A canvas that shows a live picture (a `CameraView`, a render target, a video), a widget with
a custom material or a built-in 2D effect is drawn every frame. `game.render_stats` answers `uiCanvases` and
`uiCanvasRedraws`. A game with no `WorldCanvas` pays nothing for the feature.

In the world a canvas is a surface of the scene: it is hidden by what stands in front of it, casts no shadow and takes
no part in baked lighting. An `onTop` canvas is drawn over the scene (before the post effects), always unlit. A camera
with `renderTarget` sees a canvas's picture one frame after it changes.

## Pointers

Every pointer hovers, presses, drags and scrolls on its own, so two hands work at once. A press belongs to the canvas
it went down on until it is released, and a click needs the release over the same widget.

- **Mouse**: a ray from the camera under the cursor. A widget of the screen under the cursor takes the mouse first; then
  the nearest canvas. Something solid (a collider) more than 2 cm in front of a canvas hides it from the pointer,
  except for `onTop` canvases.
- **Dragging** a `ScrollList` more than 12 pixels up or down scrolls it and takes the press back, so a scroll is never a
  click. A `Slider` and a `TextField` keep the drag. The wheel scrolls the list under the pointer.
- **Focus**: pressing a widget focuses it. Keyboard and gamepad navigation and Tab stay on the screen or on the canvas
  that has the focus, and `autoFocus` focuses widgets of the screen only. A modal `Panel` blocks the other widgets of
  its own surface.

The UI events are the screen's (`ui.click`, `ui.change`, `ui.hover`, and `ui.press` / `ui.release` of an
`Interactable`), with one more field on a canvas: `pointer`, `"mouse"`, `"left"`, `"right"` or `"gaze"`.

Screen-only for now: drag and drop, tooltips, chart hover and the events of a `CameraView`.

## With a headset

Each hand is a pointer of its own, `"left"` or `"right"`, with no component to add:

- **Ray**: from the hand's aim pose. The trigger (a bare hand: the pinch) presses at 0.6 and lets go under 0.4. A ray
  that ends on a canvas does not far-grab what is behind it ([XR_INTERACTION.md](XR_INTERACTION.md)).
- **Poke**: the finger tip of a bare hand (a controller: the point it aims from). Within 5 cm in front of a canvas the
  finger takes over from the ray. It presses `pokeDepth` metres past the surface and lets go `pokeRelease` metres back
  in front of it, and only a finger that was seen in front presses: one that comes from behind does nothing. Dragging
  the finger scrolls a list.
- **Stick**: up and down scrolls the list the hand points at. While it does, that stick neither turns nor moves the
  player.
- **Eyes**: with bare hands, a headset that tracks the eyes and `"xr": {"eyeGaze": true}`, a pinch of a hand whose own
  ray is on no panel presses what the eyes look at (`"gaze"`). Recordings do not keep the gaze, so a replay does not
  repeat these presses.

A hand that holds something (`XRGrabber.held`) neither points nor pokes. Without a headset (`xr.stop`) none of this
runs; `xr.simulate` drives it all in a test ([XR.md](XR.md), "Testing without a headset").
