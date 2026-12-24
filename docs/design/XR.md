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

## Controllers, hands and gaze

| File | What it holds |
|---|---|
| `include/fa/platform/openxr_input.h` | actions, spaces, hand tracking and haptics of OpenXR, declared by hand |
| `src/xr/xr_input.*` (`SessionInput`) | the one action set, the suggested bindings, the spaces, hand trackers, haptics |
| `include/fa/platform/xr_hands.h` | gestures, the hand made by code, quantisation and the packed joints |
| `engine/runtime/src/xr_hand_look.*` | the capsule hand, and the joints given to a skinned model's bones |
| `engine/platform/src/input.cpp` | the binding names and what each reads |

The actions are made from the controls the engine offers, never from the game's names, and attached once per session,
so rebinding needs no new session. A runtime refuses a whole profile for one path the profile lacks: the table in
`SessionInput::suggest` follows the specification's, and the simulated runtime checks every path against its profile.
An inactive action reads zero; without focus everything is released.

A hand is filled in this order: the controller's actions, the joints, `complete_hand` (pinch and fist as trigger and
grip, aim from the joints), `quantise_hand`. The quantised values are what the step and the recording get, so a replay
reads exactly what the game read. Joints travel packed (`encode_joints`) and only when the hand changes.

Poses reach entities as the head does: `xr_apply_tracked` writes the step's sample into `Transform` before each step,
`xr_draw_late` gives the frame's pose to `World::set_drawn_pose`, which only the renderer reads and no snapshot holds.
The capsule hand is a hidden mesh with an id made from the entity (`MeshStore::put_hidden`), so two runs name it the
same; it is rebuilt when the joints move or the stored version is not the component's. A skinned hand is posed after
the Animator and before bone constraints.

`game.xr` and `XRTracked` read `Input`'s `Tracking`, never the session: they work the same in a replay.

## Two eyes

`Renderer::set_stereo` takes a `render::StereoView`: the head camera, each eye's offset, turn and four angles relative
to it, the size of an eye's image, the clip planes and the panel of the screen-space items. `Engine::Impl::sync_stereo`
fills it from the session and the active `XROrigin` before every picture; it asks for no stereo in a replay, in the
editor outside Play, without a tracked head, or without an origin and a head camera under it. The renderer half is
`renderer_stereo.cpp`. An orthographic head camera is drawn flat, with one warning, and so are an `.exr` screenshot and
`render.pathtrace` (`flatPicture`).

The frame is one frame graph with one job per eye (`camera:0`, `camera:1`), a `screen` job that only makes the
screen-space items ready, an `eye-copy` pass after each eye, `mirror` (the left eye cropped to the window's shape, the
screen-space items over it) and one `ui-panel` pass per eye. The eye target is a `Target` per eye (`eyeImage`, display
values, depth): `eye-copy` and `ui-panel` are the only writers, so a session gives them its swapchain images instead.
`Mat4::frustum_angles` builds the projections. The second eye declares the same resource names, told apart by
`FrameGraph::set_resource_suffix`.

One culling camera, `stereoFrame->cull`, has the head's orientation, a frustum that holds what both eyes see and its
apex a little behind the head. Whatever chooses *what* is drawn reads it: the 2D gather, the mesh gather, culling and
batching, levels of detail, the lights, the decals, the shadow cascades and the cascade a pixel picks. So no object,
level or cascade differs between the eyes. Billboards face it too.

| Pass or use of the camera | In two eyes |
|---|---|
| `RenderScene` build, 2D gather, probes and probe GI, render targets, `CameraView` | once |
| `shadow`, `light-cookies`, `sky-env`, `sky-view` | once, read by both eyes |
| Mesh gather, culling, batching, lights and decals | twice on the CPU, both times with the culling camera |
| Level of detail cross-fades | one state; the second eye lets no time pass |
| `light-buffer`, 2D lighting and GI2D | per eye (screen space of the view) |
| `prepass`, `velocity`, `quad-velocity`, `quad-reactive`, `gbuffer`, main pass, outline coverage, water | per eye |
| `vol-march`, SSAO, SSR, fog, underwater, subsurface, bloom, custom post, colour filter | per eye |
| TAA, motion vectors, scene effect, custom pass and GI2D histories | per eye (`history_key`) |
| Auto exposure | metered and adapted on the left eye, used by both |
| Depth of field, motion blur, film grain, vignette, chromatic aberration, lens distortion, radial blur, sun shafts | off unless `XROrigin.screenEffects` |
| Hierarchical occlusion, `Occluder` culling, portal and area culling | off: what one point does not see an eye may |
| Ray traced shadows, reflections, AO, GI, translucency and the path tracer | off |
| Upscalers, frame generation, display screen (`render.screen`), dynamic resolution | off |
| Screen-space UI and HUD | the window, and the panel when `XROrigin.uiDistance` is above 0 |

SSAO rebuilds view positions from the depth, so it takes the frustum's lean (`SsaoCamera::leanX/leanY`); a new effect
that does the same must too.

Not built or not checked:

- The images reach no headset: `game.screenshot` (`eye`) and `Engine::capture_eyes` read them. Waiting for the display,
  the swapchains and their formats come with the session's graphics binding.
- Only the head camera is drawn in the eyes: split screen and other cameras with a viewport are not.
- No single pass for both eyes (multiview or instanced stereo): the draw calls of an eye's passes are made twice.
- The design size (queries, input, the layout of screen items) stays the window's.
- The engine has no planar mirror. A game's own, rendered from the head camera into a texture, is the same in both eyes.
- Losing the graphics device while two eyes are drawn has no test. The two-eye tests have run on Metal only.
