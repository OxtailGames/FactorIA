# Headsets: the OpenXR runtime and the session

What the engine does with a headset today and what the next pieces plug into. For users: [XR.md](../XR.md).

## Where it lives

`fa_platform`, namespace `fa::xr`. No loader is shipped: the engine does the loader's work for one runtime.

| File | What it holds |
|---|---|
| `include/fa/platform/xr.h` | what the rest of the engine uses: `Session`, `Frame`, `SessionState`, `Info`, `probe` |
| `include/fa/platform/openxr.h` | the types, constants and functions of OpenXR the engine calls, declared by hand from the specification |
| `include/fa/platform/xr_binding.h` | `GraphicsBinding`: what a graphics API adds to a session |
| `include/fa/platform/xr_runtime.h`, `xr_swapchain.h` | an opened runtime (library, negotiation, instance) and one swapchain, for bindings |
| `src/xr/xr_discovery.*` | finding and reading the runtime's manifest |
| `src/xr/xr_system*` | what differs per operating system: elevation, environment, registry, dynamic libraries |
| `src/xr/xr_session.cpp` | the states, the frame loop, `probe` |
| `include/fa/platform/xr_types.h` | `SessionState`, `Pose`, `Tracking`: what `Input` and recordings hold |
| `engine/scene/.../xr_origin.h` | the `XROrigin` component and what is wrong with a scene's |
| `engine/runtime/src/xr_play.*` | the session in the game's loop, the simulated headset |
| `tests/programs/xr_fake/` | the simulated runtime |

`openxr.h` declares only what is called. To call something more, add its structure with a `static_assert` of its size
(64 and 32 bits: Android has armv7) and add the function to the list the `Api` struct is made from.

## Opening a runtime

1. `discover` picks the manifest (the order is in [XR.md](../XR.md)). Everything it reads of the machine is in
   `Environment`, so the tests walk the search of each system on any host.
2. `parse_manifest` reads it as input from another program: 64 KiB at most, every member checked. A relative
   `library_path` starts at the folder of the manifest (links resolved); a bare name is left to the system's search.
   `functions` may rename the negotiation export. The fuzz target `xr_manifest` covers it.
3. `Runtime::open` loads the library, negotiates (`xrNegotiateLoaderRuntimeInterface`), takes every function with
   `xrGetInstanceProcAddr` and creates an instance: of OpenXR 1.1 when the runtime has it, else 1.0.
   An extension in `required` that the runtime does not offer is an error that names both; `optional` ones are
   enabled when they are there.

A runtime allows one instance per process. A process has one live session, and `probe` answers from it meanwhile.

## Session states

| The runtime says | The engine does | `SessionState` |
|---|---|---|
| IDLE | nothing | `Waiting` |
| READY | `xrBeginSession` (after `stop()`: closes) | `Waiting` |
| SYNCHRONIZED | nothing | `Waiting` |
| VISIBLE, FOCUSED | nothing | `Visible`, `Focused` |
| STOPPING | ends an open frame, `xrEndSession` | `Stopping` |
| EXITING | destroys everything; `closedByRuntime` when the game did not ask | `Off` |
| LOSS_PENDING, instance loss, a lost session or instance from any call | destroys everything | `Lost` |
| any other failure of a call of the session or of the frame loop | destroys everything | `Error` |

Eyes or a head that cannot be located end nothing: their pose is marked not valid, or `eyeCount` is 0.

After `Off`, `Lost` or `Error` the same `Session` can `start()` again: the runtime is found and opened anew.
`poll()` returns every state passed through since the last call, so a game misses none.

## Frames and threads

A session and its frames belong to one thread, the game's; `probe` may be called from any. `begin_frame` calls
`xrWaitFrame`, which blocks until the runtime wants the next frame, then `xrBeginFrame`, and locates the two eyes and
the head at the predicted display time. The `Frame` it returns ends itself (`xrEndFrame`) when it goes out of scope,
also with no layers, and the session ends it first when it stops or goes away, so no frame is left half done.

A game that never calls `start` or `probe` pays nothing: no library is opened and nothing is allocated.

## The session in the game's loop

`engine/runtime/src/xr_play.cpp` (`XrPlay`, owned by `Engine::Impl`) is the one owner of the session: started by
`factoria.json` `xr.start` at the first frame of a game with a window (never in the editor), or by `xr.start`;
`xr.simulate` puts a simulated headset in the same place. Off, `Engine::Impl` holds no `XrPlay` and a frame costs two
branches (`tests/xr_origin_tests.cpp`, "xr off": with a runtime installed, not one call reaches it).

One frame:

1. `frame_begin`: `XrPlay::frame_begin` polls the session, calls `begin_frame` (which waits for the headset: the
   window's vsync is off only while there is such a frame) or samples the simulated headset, applies the game's
   recentring and gives the result to `Input::on_xr_tracking`. A lost or broken session is closed by the next frame.
   A replay and a step played again skip it: they have theirs. The `xr.*` commands know it
   (`Engine::set_replay_headset`, told by every runner before the first frame whether the file has `xr` entries) and
   touch no device then.
2. `ScriptSystem::dispatch_xr` hands the changes of state and the recentrings to `game.on`.
3. Each fixed step, before anything reads it, `xr_apply_head` writes the pose into the head camera's local
   `Transform`, under the `XROrigin` of `fa/scene/xr_origin.h`.
4. `frame_end` ends the headset's frame (with no layers until a graphics binding draws).

A paused app keeps the session's frames going (`XrPlay::idle`). The editor's Stop destroys the `XrPlay`, and so does
`resetInput` of `factoria test` for a simulated headset (`ScriptHost::reset_simulated_headset`).

## Two poses

The pose of a frame (`FrameData`, kept in `XrPlay`) is for drawing: the runtime's prediction for the moment the frame
is shown, never interpolated, never written to the World. The pose of the simulation is one `xr::Tracking` per frame
(`fa/platform/xr_types.h`), an input like a key: `Input` holds it, `InputRecorder` writes it as the `xr` entry of a
recording, the rewind copies it with the rest of `Input`, and only it reaches the World. The two can differ by some
milliseconds. Poses are always local to the origin: moving the `XROrigin` and walking in the room never add up in the
same numbers.

A new field of `Tracking` goes in `operator==`, `xr_tracking_to_json` and `xr_tracking_from_json`, or a replay loses it.

## Axes and origin

OpenXR and the engine use the same axes (metres, right handed, +Y up, -Z forward), so a pose is copied, never mirrored.
A pose that is not made of numbers is marked not valid and left at the origin. `OriginSpace` says where the origin is
wanted (floor, middle of the room, height of the head); `Info::originSpace` and `floorOrigin` say what the runtime gave.

## Graphics bindings

A session without images uses `headless_binding()` (`XR_MND_headless`). A graphics API implements `GraphicsBinding`
and gives it in `SessionOptions::graphics`:

1. `extension()` names the instance extension, which the engine then asks for.
2. `requirements` calls the API's requirements function (`Runtime::lookup`), which a runtime demands before a session.
3. `session_binding` returns the structure for `xrCreateSession`.
4. `session_created` makes the swapchains (`Swapchain::create`), one size per eye.
5. `layers` returns the layers of each frame the runtime wants an image for.
6. `session_ending` destroys the swapchains, before the session is.

## The simulated runtime

`tests/programs/xr_fake/fake_runtime.cpp` builds into a shared library and a manifest that only the tests use. It
checks the order and the arguments of every call and records each violation by name; a test drives it through
`fa_xr_fake::Control` (events, failures of any call, a moving head, bounds) and ends by checking that there is no
violation and no handle left. A new function the engine calls has to be added to it. It has its own graphics extension,
so the whole of a binding is run without a GPU.

Tests always name their manifest (`SessionOptions::runtimeManifest`, `set_default_runtime_manifest`): the runtime of the
machine that runs them is never opened, and `XR_RUNTIME_JSON` is ignored by the elevated processes of some CI runners.

## Two eyes: the plan (not built)

Nothing draws in stereo yet. What follows was read from the pass list of the frame graph (`renderer.cpp`, the planning
of the jobs; `renderer_draw.cpp`, `build_graph`), not checked pass by pass: whoever builds it verifies each row.

Decided:

- An XR view is the head camera planned twice, inside the same frame graph as split screen and `CameraView`: one scene
  gather, one set of shadow maps and probes, one culling volume that holds both eyes, level of detail measured from the
  head.
- Projections are built from the four angles of each eye, in both depth ranges (a `Mat4` next to the symmetric one,
  tested against it).
- The renderer draws each eye into an image of its own behind a small interface (the eye target), which the swapchains
  of a session replace. The size is the session's times a render scale.
- Histories are keyed by camera today (`prevViewProj`, `TaaFx`, the denoisers, the upscalers, the occlusion pyramid,
  all by `Entity::bits()`): in stereo the key takes the eye as well. Exposure and the bloom threshold stay one for both.
- Screen-space UI is on neither eye: a panel at a set distance in front of the origin.

| Pass or use of the camera | In stereo |
|---|---|
| Scene gather, skinning, particles, streaming, level of detail | once, from the head |
| `shadow`, `light-cookies`, `sky-env`, probes, probe GI | once (cascades fitted to the volume of both eyes) |
| `sky-view` | once, from the head |
| `light-buffer`, 2D lighting and GI2D | per eye (screen space of the view) |
| `prepass`, `velocity`, `quad-velocity`, `quad-reactive`, `gbuffer`, main pass, outline coverage, water | per eye |
| `vol-march`, SSAO, SSR, fog, underwater, subsurface, bloom, custom post | per eye |
| Ray traced shadows, reflections, AO and pixel GI with their denoisers | per eye, a history each |
| TAA | per eye, a history each |
| Auto exposure | once, both eyes get the same value |
| Hierarchical occlusion | to decide: per eye, or off (one eye's result must not cull for the other) |
| `CameraView` and render targets | once; a planar mirror computed for the head is wrong in stereo: off, with a warning |
| Motion blur, depth of field, film grain, chromatic aberration, vignette, lens flares, light shafts | off by default |
| Dynamic resolution, upscalers, frame generation | off by default |
| Noise and dithering of screen effects | the same seed in both eyes |
| Billboards | face the head, not the eye |
| Screen-space UI and HUD | the mirror window only |
