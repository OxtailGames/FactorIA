# Headsets (XR)

The engine finds the OpenXR runtime of the machine, runs a headset session in the game's loop, moves the scene's
camera with the player's head, draws the picture of each eye and, in a game window on Windows or Linux, hands it to the
headset. There are no controllers yet. Everything below has been run only against the simulated runtime of the engine's
tests: never against a real runtime or a headset.

## First steps

The player stands at an entity with `XROrigin`; a camera below it is the player's head:

```json
{"format": "factoria.scene/1", "entities": [
  {"id": "player", "components": {"Transform": {}, "XROrigin": {}}, "children": [
    {"id": "head", "components": {"Transform": {}, "Camera": {"projection": "perspective"}}}]},
  {"id": "cube", "components": {"Transform": {"position": [0, 1.2, -2]}, "MeshRenderer": {"mesh": "cube"}}}
]}
```

and `factoria.json` says when the headset starts:

```json
"xr": {"start": "auto", "pauseUnfocused": true}
```

| `start` | What the game does |
|---|---|
| `"off"` (default) | nothing: no library is opened and nothing is allocated. `xr.start {}` starts it later |
| `"auto"` | starts when a runtime with a headset answers; otherwise it is the flat game |
| `"required"` | without a headset the game ends with exit code 1 and the reason in the log; the exported player on Windows, started without a console, also shows it in a message box |

`"auto"` and `"required"` act when the game has a window, not in the editor or a headless run: there `xr.start` or
`xr.simulate` turn a headset on.

Metres are the unit: 1 unit of the scene is 1 metre of the player's room. To move, turn or walk the player, move the
`XROrigin` entity; to make a giant or an ant, give it the same scale in x, y and z. Do not move the head camera: the
engine writes the headset's pose into its `Transform` at every step, so scripts, sounds and gameplay read where the
player is looking from `position` and `rotation` as from any entity.

A real headset's picture is drawn from where the head is in that frame, which is a few milliseconds newer than the
camera's `Transform`: what is a child of the camera (a model in front of the face, a panel) follows the `Transform`
and can trail the view slightly, and writing to the camera or shaking it does not move what the player sees.

```js
import { game, world } from "factoria";
game.on("xrState", ({ state, previous, closed }) => { /* "focused", "visible", "waiting", "lost", "off" ... */ });
game.on("xrRecentred", () => {});
const head = world.find("head").worldPosition;
```

While the headset is on and its state is not `focused` (its menu is over the game, the player took it off) the game's
time stops, as with `time.scale = 0`; `"pauseUnfocused": false` lets it go on. A session that is `lost` or in `error`
does not hold the time: it is closed after the game has heard of it (`lost`, then `off`), and `xr.start {}` starts
another. `xr.recenter {}` makes where the player stands and looks the centre.

`XROrigin` also says which centre the runtime is asked for (`space`: `floor`, `stage` or `local` for a seated game),
the height of the head over a runtime that knows no floor (`heightWithoutFloor`) and, for the eyes, other clip planes
than the camera's (`nearClip`, `farClip`), and what the eyes show of the interface and of the screen effects (below).
The command
`docs.components {"name": "XROrigin"}` lists every field. A scene with a second `XROrigin`, one with no camera below it, an orthographic head
camera or an uneven scale says so when it loads and in `factoria validate`.

## Two eyes

While a headset (or `xr.simulate`) is on and the scene has an `XROrigin` with a perspective camera below it, the game is
drawn once for each eye, and the window shows the left eye, cut to the window's shape, with the screen-space UI over it.
`game.screenshot {"eye": "left" | "right" | "both"}` takes the eyes' pictures (`.png`; an `.exr` is the head camera's
own flat view, and so is `render.pathtrace`). What one eye needs and the other does not is drawn for both: they have
the same shadows, levels of detail and exposure.

Not on the eyes:

- The screen-space UI and HUD, unless `XROrigin.uiDistance` is above 0: then they are on a flat panel that many metres
  in front of the origin, 1.2 times as wide as it is far. It stays there when the head turns.
- Depth of field, motion blur, film grain, vignette, chromatic aberration, lens distortion, radial blur and sun shafts,
  because the two pictures would not agree. `XROrigin.screenEffects: true` draws them anyway.
- Ray tracing and path tracing, occlusion culling (hierarchical, `Occluder`, portals and areas), upscalers, the display
  screen of `render.screen` and dynamic resolution.
- The other cameras of the scene: only the player's head is drawn, so there is no split screen.

The editor's view of a scene stays the camera's until you press Play.

## Testing without a headset

`xr.simulate` is a headset made of commands (from the CLI, MCP, the editor, or a test with `fa.call`). From then on the
game runs as with a real one.

```
xr.simulate {"position": [0, 1.7, 0], "lookAt": [0, 1, -2]}
xr.simulate {"path": [{"step": 60, "position": [1, 1.7, 0]}, {"step": 120, "rotation": [0, 90, 0]}]}
xr.simulate {"state": "visible"}
xr.stop {}
```

`position` and `rotation` are relative to the `XROrigin`; a `path` walks the head over fixed steps counted from the
call and is read once per frame (at its last step), so in a window the pose each step gets depends on the frame rate;
headless and in tests every step is a frame. `state` is `focused`, `visible`, `asleep`, `lost` or `quit`. `room`, `floor`, `eyeDistance`, `fov`, `size` and
`refreshRate` set the rest (`factoria docs commands`, `xr.simulate`). Take a picture of both eyes, with the difference
between them that gives depth, after a step:

```
xr.simulate {"position": [0, 1.7, 0], "size": [800, 800]}
game.step {"frames": 2}
game.screenshot {"eye": "both"}
```

In Play, while the simulated headset is on and
focused, the right mouse button looks, `W A S D` walk inside the room and `Q E` crouch and rise.

## Recordings, replays and rewind

The pose of the head is an input of the game, like a key. `input.record` writes it, `factoria run --input` plays it with
no headset and no runtime, and `play.restore` goes back through it. A test made from a session with `play.to_test`
does not replay headset poses yet (it says so): in a test, move the head with `fa.call("xr.simulate", {...})`, which
`factoria test` takes off again between tests.

In a replay no command touches a headset or a runtime: `xr.start` succeeds if the recording has one and fails as it
did without one, `xr.info` answers `{headset, replay: true, state}`, and `xr.stop`, `xr.recenter` and `xr.simulate`
change nothing.

## Is there a headset?

```bash
factoria call --no-graphics xr.info
```

`xr.info` (also through MCP) opens the active runtime, asks it and closes it again. While a session of the program is
running it answers from that session, because a runtime takes one at a time. Some runtimes start their own software
when a program opens them.

| Member | What it says |
|---|---|
| `installed` | a runtime registered itself on this machine |
| `source`, `manifest`, `library` | where the runtime was found |
| `runtime`, `apiVersion`, `extensions` | its name and version, the OpenXR version of the instance, what it offers |
| `headset`, `system` | whether it sees a head mounted display, and which |
| `views`, `blendModes` | the size of the image it wants for each eye |
| `spaces`, `bounds` | the reference spaces and the play area in metres (from a running session, or a runtime with headless sessions) |
| `images` | while a session draws into the headset: `api`, `gpu`, `format`, `width`, `height` of each eye's image and their `count` |
| `problem` | `message` and `hint`: why a runtime that is installed cannot be used |

## Which runtime is used

The engine reads the runtime's manifest itself; it ships no OpenXR loader, and it loads no API layers.

| System | Where it looks, in this order |
|---|---|
| Windows | `XR_RUNTIME_JSON`, then the registry value `ActiveRuntime` of `HKLM\SOFTWARE\Khronos\OpenXR\1` |
| Linux | `XR_RUNTIME_JSON`, then `openxr/1/active_runtime.<arch>.json` or `active_runtime.json` in `$XDG_CONFIG_HOME` (`~/.config`), `$XDG_CONFIG_DIRS` (`/etc/xdg`) and `/etc` |
| Android | `XR_RUNTIME_JSON`, then `etc/openxr/1` of `/product`, `/odm`, `/oem`, `/vendor` and `/system` (the runtime broker of the headset makers is not asked yet) |
| macOS | `XR_RUNTIME_JSON` only |

A program that runs with raised rights (setuid, or an elevated process on Windows) ignores the environment variables,
because they name code to load.

## What works where

`simulated` means built and tested against the simulated runtime only. `not built` means it does not exist.

| Function | Windows | Linux | macOS | Android headsets | Web |
|---|---|---|---|---|---|
| Find the runtime (`xr.info`) | simulated | simulated | simulated (`XR_RUNTIME_JSON` only; no maker ships a headset runtime for macOS) | not built (the manifest folders are read, never run) | not built |
| Session states, loss and restart | simulated | simulated | simulated | not built | not built |
| Head and eye poses | simulated | simulated | simulated | not built | not built |
| `XROrigin`, the camera that follows the head | simulated | simulated | simulated | not built | not built |
| `xr.simulate` | built | built | built | not run | not run |
| A picture for each eye (window, `game.screenshot`) | not run | not run | simulated | not run | not run |
| Images in the headset | simulated (Direct3D 11; Direct3D 12, Vulkan and OpenGL not run) | simulated (Vulkan; OpenGL not run) | not built | not built | not built |
| Controllers, hands, gaze | not built | not built | not built | not built | not built |

## Images in the headset

A game window that draws with Direct3D 11, Direct3D 12, Vulkan or desktop OpenGL shows the eyes in the headset; the
window keeps the left eye and does not wait for the monitor. Nothing is configured: the engine takes the image size and
format the runtime asks for.

On a machine with two GPUs the game has to draw with the one the headset is plugged into. `"xr": {"start": "auto"}` (or
`"required"`) chooses it before the graphics device is made. `xr.start` on a game that is already running cannot move
it: the error names both GPUs. If a Direct3D 12 or Vulkan device cannot be made for the headset, an `"auto"` game runs
without it and a warning says why.

The editor, a run with no window and macOS send no images. A session there needs a runtime with the `XR_MND_headless`
extension. `xr.info` answers on any runtime.

The player of playable ads has no XR (the feature `XR` of the feature profiles).

How it works inside, for people changing the engine: `docs/design/XR.md` (repository only, not in the binary).
