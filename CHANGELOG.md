# What's new in FactorIA

The editor shows these notes when it offers an update, and each release on GitHub uses its section. Newest first.

Older versions, one file per minor version with its patch releases: [0.81](changelog/0.81.md), [0.80](changelog/0.80.md), [0.79](changelog/0.79.md), [0.78](changelog/0.78.md), [0.77](changelog/0.77.md), [0.76](changelog/0.76.md), [0.75](changelog/0.75.md), [0.74](changelog/0.74.md), [0.73](changelog/0.73.md), [0.72](changelog/0.72.md), [0.71](changelog/0.71.md), [0.70](changelog/0.70.md), [0.69](changelog/0.69.md), [0.68](changelog/0.68.md), [0.67](changelog/0.67.md), [0.66](changelog/0.66.md), [0.65](changelog/0.65.md), [0.64](changelog/0.64.md), [0.63](changelog/0.63.md), [0.62](changelog/0.62.md), [0.61](changelog/0.61.md), [0.60](changelog/0.60.md), [0.59](changelog/0.59.md), [0.58](changelog/0.58.md), [0.57](changelog/0.57.md), [0.56](changelog/0.56.md), [0.55](changelog/0.55.md), [0.54](changelog/0.54.md), [0.53](changelog/0.53.md), [0.52](changelog/0.52.md), [0.51](changelog/0.51.md), [0.50](changelog/0.50.md), [0.49](changelog/0.49.md), [0.48](changelog/0.48.md), [0.47](changelog/0.47.md), [0.46](changelog/0.46.md), [0.45](changelog/0.45.md), [0.44](changelog/0.44.md), [0.43](changelog/0.43.md), [0.42](changelog/0.42.md), [0.41](changelog/0.41.md), [0.40](changelog/0.40.md), [0.39](changelog/0.39.md), [0.38](changelog/0.38.md), [0.37](changelog/0.37.md), [0.36](changelog/0.36.md), [0.35](changelog/0.35.md), [0.34](changelog/0.34.md), [0.33](changelog/0.33.md), [0.32](changelog/0.32.md), [0.31](changelog/0.31.md), [0.30](changelog/0.30.md), [0.29](changelog/0.29.md), [0.28](changelog/0.28.md), [0.27](changelog/0.27.md), [0.26](changelog/0.26.md), [0.25](changelog/0.25.md), [0.24](changelog/0.24.md), [0.23](changelog/0.23.md), [0.22](changelog/0.22.md), [0.21](changelog/0.21.md), [0.20](changelog/0.20.md), [0.19](changelog/0.19.md), [0.18](changelog/0.18.md), [0.17](changelog/0.17.md), [0.16](changelog/0.16.md), [0.15](changelog/0.15.md), [0.14](changelog/0.14.md), [0.13](changelog/0.13.md), [0.12](changelog/0.12.md), [0.11](changelog/0.11.md), [0.10](changelog/0.10.md), [0.9](changelog/0.9.md), [0.8](changelog/0.8.md), [0.7](changelog/0.7.md), [0.6](changelog/0.6.md), [0.5](changelog/0.5.md), [0.4](changelog/0.4.md), [0.3](changelog/0.3.md), [0.2](changelog/0.2.md), [0.1](changelog/0.1.md).

## Unreleased

## 0.82.0

Virtual and mixed reality. One project plays in PC headsets through OpenXR, in Android headsets, in a browser through
WebXR and on Apple Vision Pro, with hands, controllers, grabbing, comfort options, panels in the world and the player's
real room. All of it can be tried with no headset, with a simulated one. So far it has run only against simulated
runtimes and a fake browser, never on a real headset (`docs/XR.md`).

- **Playing in a headset** (`docs/XR.md`). The `XROrigin` component says where the player is, and the camera below it
  follows the head: move, turn or scale its entity to move the player or make a giant. `factoria.json` `"xr": {"start":
  "off" | "auto" | "required"}` or the commands `xr.start`, `xr.stop` and `xr.recenter` run the session, `xr.info` says
  what the runtime and the headset offer and why something cannot be used, and `xr.simulate` is a headset without a
  headset: poses, room, hands, gaze and walking paths from a command, a test or Play. Head and hand poses are inputs of
  the game, so recordings, replays and rewind play them with no headset.
- **Drawing for two eyes.** Both eyes are drawn in one pass where the graphics device can (`xr.stereo`), with
  multisampling (`xr.msaa`), foveation (`xr.foveation`, also eye tracked), a render scale, a refresh rate and a dynamic
  resolution that holds the headset's budget. The interface goes on a panel in front of the player that the headset
  samples by itself, so small text stays sharp, and the runtime gets each eye's depth to correct a late picture. `xr.info`
  and the Profiler show the headset's timing. Sprite material snippets have `FA_FRAG_XY`, the pixel within its own eye.
- **Controllers, hands and gaze.** Controls such as `XRRightTrigger` are bindings in `input.actions`, so a game made for
  a pad takes them by data alone. `XRTracked` keeps an entity at a hand or at the gaze, `XRHand` shows a bare hand, and
  `game.xr` gives scripts the head, the hands with their joints and haptics. A bare hand pinches as the trigger. Gaze is
  asked for only with `xr.eyeGaze` and never written to a recording.
- **Hands on things, without writing code** (`docs/XR_INTERACTION.md`). `XRGrabber` and `XRGrabbable` (near and far, two
  hands, throwing), `XRSocket` (holsters, slots, locks), `XRMechanism` (lever, wheel, slider, door, button, dial) and
  `XRLocomotion` (teleport, smooth movement, turning, climbing, comfort vignette, seated height). They also work in a
  flat game with the mouse or a gamepad.
- **Interface in the world** (`docs/UI_WORLD.md`). A `WorldCanvas` puts ordinary widgets on a flat or curved rectangle of
  the world, pressed with the mouse, a ray, a fingertip or the gaze. A text field with no physical keyboard opens a
  virtual one (`ui.virtualKeyboard`), and `ui.check_layout` and `factoria validate` report text too small, targets too
  small and panels out of comfortable reach. The new template `xr-room` shows it all, with a headset or in a window.
- **Mixed reality** (`docs/XR_MIXED_REALITY.md`). `XROrigin.background: "passthrough"` shows the player's surroundings
  behind the scene; `RealRoom` turns the floor, walls and furniture into entities that collide, hide and take shadows;
  `game.xr.anchors` and `RealAnchor` keep places of the real room by name; where the device measures depth, real things
  hide the virtual ones behind them (`XROrigin.realOcclusion`); and the room's estimated light can light the scene
  (`XROrigin.lightEstimation`). Permissions are asked for at the first use, and a "no" turns only that feature off.
- **Where it runs.** Windows and Linux with Direct3D 11, Direct3D 12, Vulkan or OpenGL. Android headsets with `factoria
  export --platform android --headset quest|pico|androidxr`. Browsers, from any web export (`export.web.xr`). Apple
  Vision Pro with `factoria export --platform visionos`, in an immersive space or in a window, with
  hands, look and pinch, spatial controllers, the room, its light and anchors. There the pinch is the only press, and
  nothing is hovered before it: where the eyes look is never told to an app (`xr.info` `"hover": false`). The export
  writes the permission texts of what the game uses (`export.visionos.handsPurpose`, `roomPurpose`,
  `controllersPurpose`). That player has been compiled and packaged but never run.
- **Headsets in networked games.** Each player moves its own rig and the server checks it, the other players see head and
  hands, and grabbing a networked thing hands it over through the server. A `rollback` or `lockstep` match refuses a
  headset. The session protocol is now 3: both ends need this version.
- With a headset on, camera shake and scripts that write the camera's Transform no longer move the view; move the
  `XROrigin` instead.
- **Smaller players on Apple and Windows.** The built-in shaders were in every macOS and iOS player three times; they are
  there once, compressed, and the Direct3D ones are compressed too.
