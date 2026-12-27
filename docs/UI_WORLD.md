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

The world's `Sprite`s, world-space `Text`, `Shape2D`s and particles are drawn after the canvases that are not `onTop`.
In a 3D scene one of them that stands behind such a panel therefore shows over it, and with an orthographic camera (a 2D
game), which has no depth to order by, all of them do, whatever their layer: give a canvas of a 2D scene `onTop`. Among
`onTop` canvases the farther one is drawn first, by depth along the view with an orthographic camera.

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
runs; `xr.simulate` drives it all in a test ([Headsets](XR.md), "Testing without a headset").

## Virtual keyboard

The engine has an on-screen keyboard made of its own widgets. It types into a `TextField` with the same editing as a
real keyboard (caret, `maxLength`, password fields) and the same `ui.change` and `ui.submit` events. Its keys are
pressed like any button: by the mouse, a finger tip, a ray or the focus of a pad, two hands at once. All of that is
recorded input, so a replay types the same text.

`factoria.json` says when the engine opens one by itself for a focused field:

| `"ui": {"virtualKeyboard": ...}` | It opens |
| --- | --- |
| `"headset"` (default) | with a headset on (or `xr.simulate`): a `WorldCanvas` 0.5 m ahead and 0.35 m below the eyes |
| `"gamepad"` | also in a flat game whose last input was a gamepad, when the platform has no keyboard of its own |
| `"always"` | for every focused field |
| `"off"` | never |

The default leaves a flat game as it was: opening one for a pad is a choice. In a flat game it is a `Panel` at the
bottom of the screen; opened by a pad the focus goes to the keys, the d-pad and the stick walk them and A presses.
B or Escape, or the Close key, take it away and give the focus back to the field. It also goes when the field does,
when the focus moves to another widget and, in `"gamepad"` mode, when the player uses the mouse or keyboard again.

Keys: shift (once for a capital, twice for caps lock), the symbols page, the caret arrows, Backspace (held, it
repeats), Done (sends `ui.submit` and closes). A letter held for half a second shows its accented forms above the keys.
Held means by a finger, a ray, the mouse button or a pad's A, which therefore types when it is let go.

`TextField.keyboard` picks the layout: `en`, `es`, `fr`, `de`, `pt`, `it`, `email`, `numeric` or a name of yours. Empty
means the game's language (`en` when there is no layout for it). A project adds a layout, or replaces one of the
engine's, with `keyboards/<name>.json` (`symbols.json` is the symbols page):

```json
{"rows": [["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"], ["{backspace}", "0", "{done}"]],
 "accents": {"1": "¹"},
 "labels": {"{done}": "OK"}}
```

At most 8 rows of 20 keys. A key is the text it types, or one of `{shift}`, `{symbols}`, `{letters}`, `{space}`,
`{left}`, `{right}`, `{backspace}`, `{done}`, `{close}`. A file that is not a layout is reported once in the log, with
the line or the JSON pointer, and the engine's own of that name is used (else `en`). A name that no file has is
reported once too, with the closest one. A file name is lowercase letters, digits, `_` and `-`, at most 32.

A keyboard of your own is an entity with `VirtualKeyboard` and a `WorldCanvas` (or a `Panel`): the engine builds the
keys below it, keeps it where you put it and opens no other one for the fields it serves (`target`, empty = any).
A scene without fields or keyboards pays nothing for any of this.

## In the editor

Right-click in the Hierarchy > **Create world panel** makes an entity with a `WorldCanvas` of 0.6 x 0.4 m and a Panel, a
title and a button on it, and `onTop` in a 2D scene. A selected canvas is outlined in the Viewport (perspective view)
and, in edit mode or paused, has a handle on its right edge (width) and one on its top edge (height). The canvas stays
centred on its entity; Ctrl (Cmd) snaps to 5 cm, Esc cancels and the drag is one undo step. The other fields (curve,
`pixelsPerMetre`, `onTop`...) are set in the Inspector.

## Layout checks

The `overlap` and `offscreen` findings of `ui.check_layout` are measured on the surface a widget is on: the screen, or
the pixels of its canvas. `game.click` (in a test and as a command) clicks a canvas widget through the camera, and says why when the pointer
cannot reach it: behind the camera, seen from behind, behind another panel or a solid body, or
`interactable = false`. `ui.widgetAt` and the `widget` that `game.click` answers see canvas widgets too.

`ui.check_layout` and `factoria validate` (`project.validate`) check the interface of a scene with an `XROrigin`, as the
player sees it from where the scene starts. The limits are rules of thumb, not standards of a device:

| Finding | When | Where the number comes from |
| --- | --- | --- |
| `xrTextSize` | text under 1 degree tall where it is read | about 20 pixels of a headset that shows about 20 per degree |
| `xrTargetSize` | a `WorldCanvas` widget under 2 cm within 0.7 m, or under 1.5 degrees further | a finger tip; a hand's ray shakes about half a degree |
| `xrDistance` | a canvas under 0.35 m from the eyes | hard to focus on |
| `xrOutOfView` | head-locked past 30 degrees aside, 20 up or 30 down; fixed past 30 up or 50 down | where the neck is at ease |
| `xrHud` | screen-space UI with `XROrigin.uiDistance` 0 (the eyes never see it) or under 0.75 m | |

Each finding names the entity, the value and the fix.
