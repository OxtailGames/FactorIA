Part of [EDITOR.md](../EDITOR.md): the camera of the Viewport. The other panels are on [Editor: panels](EDITOR_PANELS.md)
and [world panels](EDITOR_PANELS_WORLD.md).

# Editor: the viewport camera

While a scene is being edited the Viewport shows it through one of two cameras:

- **Game camera** (the one a project opens with): the scene as the game's own `Camera` shows it.
- **Free camera**: the editor's own, to look around. It is no entity and no component: moving it changes nothing in the
  scene and does not mark it unsaved.

The button over the picture says which one is on and switches between them. Any of the movements below also turns the
free camera on, starting from what is on screen.

## Moving

| Do | Get |
|---|---|
| Right button drag | Look around (in a 2D scene: pan). A right click that moves less than 4 pixels still opens the context menu. |
| Right button held + W A S D, Q E | Fly: forward, left, back, right, down, up. Shift is 4 times faster; the wheel changes the speed. |
| Middle button drag, or Space + left drag | Pan |
| Alt + left drag | Orbit around the selection (nothing selected: around the point in the middle). In a 2D scene it pans. |
| Wheel | Zoom towards the pointer. A perspective view comes closer to the middle and never goes through it. |
| F | Frame the selection, with its children (nothing selected: the whole scene) |

The voxel, tilemap, terrain, spline and level tools use Alt themselves, so with one of them on Alt + drag does not orbit.
An open popup and a drag of a gizmo or a tool come before the camera. A drag of the camera takes the keyboard from a text
field being typed in (Space + left drag does not start then: the space is text).

A perspective free view has the game camera's `fov`, as it changes, and reaches at least as far as its `farPlane`.

**Trackpad.** The editor cannot tell a trackpad from a wheel, so **View button > Two-finger scroll pans (trackpad)** says which
you have: with it on, two fingers pan and Ctrl (or Cmd) + scroll zooms. A pinch gesture does nothing. This setting is
yours, not the project's.

## The View button

The **View** button over the picture, next to the camera button, holds the switches of what the Viewport draws (colliders,
joints, light probes, navmesh, selection overlay, effects in the edit view, viewport view, draw only when needed) and the
camera's own entries. In a 3D scene: **Perspective**, **Front**, **Side** and **Top** (the last three are orthographic). A scene is 3D when its
game camera is a perspective one (with no camera: when it has meshes). Also **Frame selection**, **Frame scene**, the
trackpad switch and **Game HUD over the free camera**: the HUD drawn flat over the free view (the default) or left out. A
HUD left out cannot be clicked.

## Working in the free view

Selection, the marquee, the gizmos, the overlays and the tools work through whichever camera is on. The tools that draw
on a flat picture (tilemap, bones) need it head on: the game's 2D camera, or an orthographic view looking along -Z
(Front). With split screen the free view is one view over the whole picture.

Meshes and billboard sprites are clicked, marqueed and outlined through any view, orthographic ones included. Where a
view that is orthographic (Front, the game's 2D or isometric camera) has 2D and 3D things under the pointer, a click takes what is drawn flat
first (the HUD, then sprites, tiles, shapes and text, which are painted over the meshes), then the nearest mesh or
billboard, then what draws nothing. In a 3D scene an empty, a light or a camera is not clicked in the viewport: pick it
in the Hierarchy.

**Play, paused too, always shows the game's camera.** Stop gives the free camera back where it was. Screenshots
(File > Save Screenshot, `game.screenshot`, thumbnails, play marks) use the game's camera too; one taken while the free
camera is on, or with `view`, starts over in the next frame what is kept from frame to frame (automatic exposure,
temporal antialiasing, LOD fades). With a headset the free camera does not apply.

## Put game camera here

Moves the game's camera (the first one the scene draws with) to where you are looking, as **one Undo step**: its position
and rotation, and an orthographic camera's `orthoSize` when the view shows another one (`fov` is never written: the free
view uses the game camera's). A camera under a parent ends up at the same
place in the scene. The view must be of the camera's kind: Front, Side or Top (or any orthographic view) for an
orthographic camera, Perspective for a perspective one; otherwise a message says which to choose. A camera with a
`FollowCamera` goes back to its target when the game plays, and the editor says so. A scene with no camera gets a message
on how to add one.

## Where the place is kept

One file per scene under `.factoria/editor-view/` in the project (never in the scene file), written when a movement ends
and when the scene changes. A file that cannot be read is ignored with a line in the log. Whether the free camera is on
is not kept: a project opens on the game's camera, and the button brings the kept place back.

## Streamed worlds

Looking around loads nothing by itself. In the [Cells section](EDITOR_PANELS_WORLD.md#cells-section), **Follow the view** (off by
default) loads the cells around the middle of the view each time a movement ends, like **Load around the view**; they
stay loaded until you unload them. Nothing is simulated, and Save writes what it would write otherwise.

## For an AI: a picture from another place

`game.screenshot` takes `view: {from: [x,y,z], to: [x,y,z], fov?}` (perspective) or `{center: [x,y], height}` (2D, head
on), in scene coordinates. The picture is taken from there without moving the game's camera or changing anything else;
the HUD is left out unless `hud` is true.
