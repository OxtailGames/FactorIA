# Rendering from another place: view cameras

Part of [ARCHITECTURE.md](ARCHITECTURE.md) (rendering: [ARCHITECTURE_RENDERING.md](ARCHITECTURE_RENDERING.md), "Cameras
and viewports"). The editor's free viewport camera (docs/editor/EDITOR_CAMERA.md) and `game.screenshot`'s `view` look
from another place than the game's cameras.

## A value, not a component

`ViewCamera` (`fa/render/view_camera.h`) is handed to the renderer: nothing in the World changes, nothing is saved and the
state hash is the same. It holds a position in scene coordinates (so a floating-origin rebase does not move it), a
rotation, the lens, whether the HUD is drawn flat over it, and `cut`: a new number restarts what is kept from frame to
frame.

- `Renderer::set_view` stays until changed: the frames draw one view over the whole picture in place of the screen
  cameras (render targets keep their own). Clear colour, post stack, studio lighting and the tag filters are those of the
  game's first camera.
- `Renderer::begin_capture_view` / `end_capture_view` (`Engine::set_capture_view`) is for a picture asked between two
  frames; the view held by `set_view` is not drawn in it. An engine capture never draws the editor's view.
- A headset session ignores the view held by `set_view`: the headset is the point of view. A capture with a view is
  drawn flat, without the two eyes, from that view.

## A change of point of view is a cut

What a frame keeps for the next one belongs to one point of view, so the renderer starts it over when the point of view
changes (or `ViewCamera::cut` does): automatic exposure, temporal antialiasing, LOD fades, the persistence of
`render.screen`. That includes the game's own: the frame after a capture with a view, or after any capture while
`set_view` holds one, starts them over. This is accepted: a history per point of view would double that memory.

## Two sets of questions

Everything the game asks (`world_to_screen`, `screen_to_world`, `screen_ray`, `in_front_of_camera`, `camera_at`: scripts,
`Interactable`, parallax, the pointer over world-space UI, streaming) keeps the answer of the game's cameras while a view
is set. Whoever shows the picture to a person asks the `view_*` twins (`view_geometry`, `view_world_to_screen`,
`view_screen_ray`, ...), which are the same as the game's when no view is set. The editor's overlays and tools use only
those; `editor_camera_tests.cpp` lists the calls of the other set that are meant.

Three questions that were one are separate in the editor: whether the scene is 2D (the game camera's projection), whether
the picture is a perspective one, and whether it is flat (orthographic and head on, where the 2D tools work).
