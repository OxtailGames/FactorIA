# Headsets: the OpenXR runtime and the session

What the engine does with a headset today and what the next pieces plug into. For users: [XR.md](../XR.md).

## Pages

- ["In the browser"](#in-the-browser), at the end: the second provider, WebXR.
- ["On visionOS"](#on-visionos), after it: the third, the operating system's own compositor.

- [docs/XR_INTERACTION.md](../XR_INTERACTION.md): the components for hands and moving (for users).
- [docs/XR_MIXED_REALITY.md](../XR_MIXED_REALITY.md): passthrough and `RealSurface` (for users).

## Where it lives

`fa_platform`, namespace `fa::xr`. No loader is shipped: the engine does the loader's work for one runtime.

| File | What it holds |
|---|---|
| `include/fa/platform/xr.h` | what the rest of the engine uses: `Session`, `Frame`, `SessionState`, `Info`, `probe` |
| `include/fa/platform/openxr.h` | the types, constants and functions of OpenXR the engine calls, declared by hand from the specification |
| `include/fa/platform/xr_binding.h` | `GraphicsBinding`: what a graphics API adds to a session |
| `include/fa/platform/xr_runtime.h`, `xr_swapchain.h` | an opened runtime (library, negotiation, instance) and one swapchain, for bindings |
| `include/fa/platform/openxr_graphics.h`, `xr_gl.h` | the graphics structures of the four APIs, declared by hand; the current OpenGL context (WGL, GLX) |
| `engine/render/.../xr_graphics.*` | `render::XrGraphics`, the binding that puts the eyes into the headset |
| `engine/render/src/xr_images.*`, `xr_layers.*`, `renderer_xr_layers.cpp` | the swapchains, the layers over the eyes and the panel's picture |
| `src/xr/xr_discovery.*` | finding and reading the runtime's manifest |
| `src/xr/xr_system*` | what differs per operating system: elevation, environment, registry, dynamic libraries |
| `src/xr/xr_session.cpp` | the states, the frame loop, `probe` |
| `src/xr/xr_compositor.*`, `compositor_host_visionos.mm`, `eye_copy_apple.mm` | the session over visionOS's compositor ("On visionOS") |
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

### Android

There is no manifest file to read first: the runtime broker, a content provider of the headset's system or of the
runtime's package, names the library. `xr_broker_android.cpp` asks the two brokers through JNI and keeps what they
answer as it came (`BrokerReply`); `broker_manifest` checks it as another program's data (rows, names and paths
capped and validated) and makes the same `Manifest` the file parser makes, so the rest of the opening is one path and
the tests give the engine any answer on any host. A broker that fails does not end the search.

`Runtime::open` then also calls `xrInitializeLoaderKHR` (`XR_KHR_loader_init` and `_android`: before the negotiation
when the manifest names the function, else after it) and creates the instance with the Java VM and the activity
(`XR_KHR_android_create_instance`). The engine's thread runs the game and draws it, so it is the one named to the
runtime (`XR_KHR_android_thread_settings`, renderer main). Without the OpenXR loader library a headset could refuse to
negotiate: the error says exactly that and asks for the model and system version.

The permissions of bare hands and gaze that a headset treats as dangerous are asked of the player when the session's
input is made (`xr_permissions_android.cpp`): only those the manifest declares, the system knows and are not granted.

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
4. `frame_end`, after the pictures are drawn, ends the headset's frame: with the eyes as a projection layer when the
   session has a graphics binding that draws ("Images"), else with no layers.

A paused app keeps the session's frames going (`XrPlay::idle`): it begins one, samples its poses, lets the frame be
drawn with them and `frame_end` hands it back. The editor's Stop destroys the `XrPlay`, and so does
`resetInput` of `factoria test` for a simulated headset (`ScriptHost::reset_simulated_headset`).

## Two poses

The pose of a frame (`FrameData`, kept in `XrPlay`) is for drawing: the runtime's prediction for the moment the frame
is shown, never interpolated, never written to the World. With a real headset `Engine::Impl::sync_stereo` places the
head with it (`XrPlay::frame_tracking`, the origin's drawn matrix, `StereoView::headPlace`) and the renderer uses that
for the eyes, culling, LOD, shadows and the mirror instead of the head camera's matrix: the runtime gets the picture
back with the pose it was drawn with, also in a frame with no fixed step and while paused. `xr_origin_pose` is the one
place that turns a room pose into the space of the origin. A simulated headset and a replay draw from the camera. The
pose of the simulation is one `xr::Tracking` per frame
(`fa/platform/xr_types.h`), an input like a key: `Input` holds it, `InputRecorder` writes it as the `xr` entry of a
recording, the rewind copies it with the rest of `Input`, and only it reaches the World. The two can differ by some
milliseconds: `xr_draw_late` has the head camera and what hangs from it (a held model, a world panel) drawn at the
frame's pose too, while a sound's listener stays at the pose of the simulation. Poses are always local to the origin: moving the `XROrigin` and walking in the room never add up in the
same numbers.

A new field of `Tracking` goes in `operator==`, `xr_tracking_to_json` and `xr_tracking_from_json`, or a replay loses it.

## Axes and origin

OpenXR and the engine use the same axes (metres, right handed, +Y up, -Z forward), so a pose is copied, never mirrored.
A pose that is not made of numbers is marked not valid and left at the origin. `OriginSpace` says where the origin is
wanted (floor, middle of the room, height of the head); `Info::originSpace` and `floorOrigin` say what the runtime gave.

## Graphics bindings

A session without images uses `headless_binding()` (`XR_MND_headless`). A graphics API implements `GraphicsBinding`
and gives it in `SessionOptions::graphics`:

1. `extension()` names the instance extension, which the engine then asks for; with `fallback_extension()` either of
   the two will do.
2. `requirements` calls the API's requirements function (`Runtime::lookup`), which a runtime demands before a session.
3. `session_binding` returns the structure for `xrCreateSession`.
4. `session_created` makes the swapchains (`Swapchain::create`), one size per eye.
5. `layers` returns the layers of each frame the runtime wants an image for.
6. `session_ending` destroys the swapchains, before the session is.

`queue_lock()` is held around `xrBeginFrame` and `xrEndFrame`, and `describe` fills the image members of `Info`.
`xr::prepare(options)` opens the runtime and asks the requirements before there is a graphics device; `SessionOptions::
prepared` gives that runtime to the session, so it is not opened twice.

## Images

A session draws into the headset when the game has a window, is not the editor and its renderer is Direct3D 11,
Direct3D 12, Vulkan, desktop OpenGL or, on Android, OpenGL ES. Any other session is headless and behaves as above: the
editor, a run with no window, Metal, WebGL and OpenGL ES elsewhere. Tests ask for images without a window with
`EngineConfig::xrImagesApi`.

OpenGL ES (`XR_KHR_opengl_es_enable`) is bound to the EGL display, context and configuration current on the frame
thread; its swapchain images are GL textures imported as the desktop ones are. An Android export draws with Vulkan
first and hands over to the OpenGL ES player where Vulkan cannot start, as on a phone.

### The GPU

The runtime's requirements are asked before the session, and the device has to be on the GPU the runtime names.

- XR wanted at the start (`xr.start` `auto` or `required`): `Engine::Impl::xr_prepare` asks before the device is made,
  for each backend the engine tries. The answer goes into `RendererDesc::gpuAdapter` (`gpu::AdapterRequest`) and, for
  the Direct3D 11 window of the platform, `app_set_gpu_luid`. With no runtime or no headset the device is made as
  always.
- A Direct3D 12 or Vulkan device that cannot be made as the headset asks (the runtime's create call fails, its physical
  device is not there, no adapter has its LUID) is started once more without the headset, and one warning says that the
  headset was left out and why; the game does not try it again by itself. With `xr.start` `required`, or when the
  second start fails too, the engine falls back to its default backend as for any other failure.
- XR started later: Direct3D compares the adapter LUIDs and Vulkan the `VkPhysicalDevice`. Another GPU is an error that
  names both and says how to solve it. OpenGL has no way to choose or to compare: the runtime accepts or refuses the
  context at `xrCreateSession`.

Which Vulkan path is used:

| The device | The runtime has | What happens |
|---|---|---|
| not made yet | `XR_KHR_vulkan_enable2` | the runtime creates instance and device (`xrCreateVulkanInstanceKHR`, `xrCreateVulkanDeviceKHR`) |
| not made yet | only `XR_KHR_vulkan_enable` | the engine creates them on `xrGetVulkanGraphicsDeviceKHR` with the extensions the runtime lists |
| made through the runtime | `XR_KHR_vulkan_enable2` | as at first (XR stopped and started again) |
| made by the engine alone | `XR_KHR_vulkan_enable` | shared, if it is the headset's GPU and has every extension listed (or has it in its core) |
| made by the engine alone | only `XR_KHR_vulkan_enable2` | an error that says to start XR with the game |

The runtime may use the graphics queue inside `xrBeginFrame`, `xrEndFrame`, acquire and release. The engine holds
`gpu::Device::lock_queue()` around those four, the mutex the Vulkan device's own submissions and presents take.

### Swapchains and formats

One swapchain per eye, one sample, one layer, one mip (`make_swapchains` is the one place that chooses that layout). The
size is the eye picture's: the runtime's recommendation, then whatever the render scale makes it, never over the
runtime's maximum. Another size makes new swapchains, after the GPU finished with the old ones.

The format is the first of the runtime's list, its order of preference, that is one of these. None is an error that
lists both sides.

| Backend | Formats written | How the eye gets into the image |
|---|---|---|
| Direct3D 11 | `R8G8B8A8_UNORM_SRGB` | copied by a draw |
| Direct3D 12 | `R8G8B8A8_UNORM_SRGB`, `B8G8R8A8_UNORM_SRGB` | copied by a draw; left in `RENDER_TARGET` |
| Vulkan | `R8G8B8A8_SRGB`, `B8G8R8A8_SRGB` | copied by a draw; left in `COLOR_ATTACHMENT_OPTIMAL` |
| OpenGL, OpenGL ES | `GL_SRGB8_ALPHA8` | copied by a draw |

`gpu::Device::import_image` turns the runtime's image into a `gpu::Image` the engine draws into and never destroys. The
renderer does not draw the scene into it directly: the eye targets stay its own and are copied (`copy_eye`). They hold
display values (already sRGB encoded) and the view of the swapchain image is sRGB, so the copy decodes first: the image
ends with the same bytes, not encoded twice.

### Layers

`xr_graphics.cpp` sends the projection layer and, over it, the quads the renderer lists for the frame
(`EyePictures::quads`, filled by `Renderer::Impl::add_quad_layer`: a picture of the engine, its size, the matrix that
places a unit square (x and y from -1 to 1, front +Z) in the world, and a radius when it is bent).
`renderer_xr_layers.cpp` makes the panel's one; `xr_layers.*` makes the runtime's structure of each
(`XrCompositionLayerQuad`, or `XrCompositionLayerCylinderKHR` for a bent one where the runtime has
`XR_KHR_composition_layer_cylinder`, else flat) and holds one swapchain per quad (`XrImages`, `xr_images.*`, which the
eyes use too), made again when the size changes and released in the frame it is written. A swapchain the runtime
refuses is remembered (`XrGraphics::panel_block`), so the next frame draws the panel in the eyes; the refusal is
forgotten when the session ends.

A quad's picture holds display values with premultiplied alpha, as the screen-space items are blended. The copy
(`blit.glsl`, `encode.x` -2) divides by alpha, decodes sRGB and multiplies again, and the sRGB view of the swapchain
encodes it: premultiplied linear, the layer flag `BLEND_TEXTURE_SOURCE_ALPHA` without `UNPREMULTIPLIED_ALPHA`. The
pose is in the session's LOCAL (or STAGE) space: the renderer takes the quad from the world into it with
`StereoView::tracking`, which is the origin's placement times the recentre (`XrPlay::tracking_to_origin`).

**Depth** (`XrCompositionLayerDepthInfoKHR`, chained to each projection view). The engine asks `StereoView::depth` for
it (`Engine::sync_stereo`): `IfThere` takes the view depth a prepass of the frame leaves anyway, `Prepass` makes
`plan_prepass` draw one (which rules out one pass for both eyes), `None` where the runtime, its swapchain formats or
`xr.depthLayer` say no. The frame graph pass `eye-depth:<eye>` turns that R16F/R32F view depth into the window depth
of the eye's own projection, `d = f / (f - n) * (1 - n / viewDepth)` (0 at `nearZ`, 1 at `farZ`, not reversed), and 1
where no mesh was drawn (`xr_depth.glsl`); `copy_depth` writes it into the runtime's D32F image with a depth-only pass
(`gl_FragDepth`). `nearZ` and `farZ` are the clip planes in metres of the room: the world planes divided by the
player's scale (`StereoView::unitsPerMetre`). The depth swapchains are made at the first frame that has a depth; a
runtime that refuses them is not asked again in that session, and the pictures go on without.
The UI panel drawn into the eyes is over every mesh, so it then stamps its own distance into that R32F image
(`Renderer::Impl::plan_panel_depth`): `ui-panel:flat` draws the panel's items into the panel image, and
`ui-panel-depth:<eye>` writes the window depth of the panel's plane where that image's alpha is at least 0.02 (program
`xr_depth_panel`; the rest of the image is loaded as it was).

**Motion (not made).** A layer that lets the runtime synthesize every other frame (`XR_FB_space_warp`, which the
specification marks deprecated by `XR_EXT_frame_synthesis`) takes, per eye, the motion of each pixel's surface as
current minus previous normalized device coordinates, x, y and z, camera and objects together, with a depth image. The
engine's velocity image cannot give it: it is RG16F (`uvPrev - uvCurr`), so how far a moving object came closer or
went away is in no image, and a pixel no object wrote holds a sentinel (the camera's own motion would be rebuilt from
the depth, which is only a shader). It needs a third channel: `mesh_common.glsl` carries clip x, y and w of both
frames and would carry z too, `quad_motion.glsl` likewise, and every pipeline that writes the image would need a second
variant for an RGBA16F target. Also needed: velocity asked for the eyes' jobs, the runtime's recommended image size
(`XrSystemSpaceWarpPropertiesFB`), `appSpaceDeltaPose` from how `XrPlay::tracking_to_origin` changed since the frame
before, and a check on a headset of the Y direction each graphics API's device coordinates have, which the
specification's pages do not settle. No setting, extension or `render.supports` row exists for it.

### A frame

With a new picture: acquire and wait both eyes, copy, submit, release, and send one projection layer with the pose and
the angles of the two views of this frame. With no new picture the layer of the images released last is sent again. When
the runtime does not want an image (`shouldRender`) nothing is copied and the frame still ends.

A frame whose images cannot be had releases what it acquired, is logged once and makes new swapchains the next time.
Three in a row stop the images until XR is started again; the session and its poses go on. A lost session or instance
destroys the swapchains with the session and the game goes on flat; `xr.start` makes another.

The pose's age (`xr.info` `timing.latencyMs`) is the frame's predicted display time minus the runtime's "now" read right
after the views were located. `XrTime` has no epoch a program may assume, so "now" is converted by the runtime itself
from the system's monotonic clock (`xr_system_posix.cpp`, `xr_system_win32.cpp`): the two extensions are asked for as
optional, and without one `FrameData::posesReadTime` stays 0 and the answer is `"unknown"`. The simulation never reads
it.

### The window

The window shows the mirror. While the headset paces the frames it must not wait for the monitor or slow a hidden
window: vsync is off and a minimised window does not sleep. A window of the platform's own swapchain gets
`app_set_vsync(false)` (the flip model of Direct3D 11 then presents with `DXGI_PRESENT_DO_NOT_WAIT`). A window of
Direct3D 12 or Vulkan has the device's swapchain, which `app_set_vsync` does not reach and is not asked to:
`Renderer::set_window_vsync` remakes it without vsync while the headset paces and with the game's setting afterwards.
Closing the window quits the game, which ends the session.

### The Android loop

sokol_app starts a frame only when the activity is resumed, focused and has a window, and paces it by that window
(Choreographer or `eglSwapBuffers`). A headset paces with `xrWaitFrame` and may take the focus or the surface away
while the session goes on. The loop is inside sokol's header, which the engine does not edit, so the engine adds a
source to the same `ALooper`: a timer whose callback runs one frame on sokol's loop thread, between sokol's own
messages (window, pause, input), which keep arriving. What the timer does is a pure decision, `headset_tick`
(`headset_pacing.h`, tested on any host):

| The session | Timer | Frames | Flat window |
|---|---|---|---|
| none | off | sokol_app's, as on a phone | presented |
| waiting | every 20 ms, 100 ms while paused | sokol_app's when it starts them, else the timer's | held while the timer runs the game |
| pacing | at once again | the timer's only, paced by `xrWaitFrame` | held: nothing swaps or presents, so nothing blocks on it |

`app_set_headset_frames` (fa_platform) starts it from `xr_after_runtime`, and `Renderer::set_window_held` stops the
presents. Suspend, resume and back arrive as for any app. A phone never has a session, so its loop is untouched.

## Speed settings

`xr_performance.cpp` asks `XR_FB_display_refresh_rate` and `XR_EXT_performance_settings` of every runtime that offers
them, once per session: only a key the project writes changes anything, a rate the display does not list is not
requested, and what is refused is `Info::performanceProblem` and a warning, never an error. `renderScale` scales the
recommended image size, rounded and never over the runtime's maximum (`scaled_eye_side`). The export proposes the
settings for headsets (a warning when `xr.msaa` is not written) and writes none.

## Android headset exports

`export_headset.cpp` holds what differs per headset: the manifest's permissions, features, queries, metadata and
launch category, the SDK levels and the warnings of what the shop would refuse. A headset is a target of its own, not
a switch inside one APK: the manifest of a headset app declares landscape, VR or XR features and launch categories
that a phone's shop and launcher read as "not for phones". Only values found on the makers' and the specification's
public pages are written; what could not be confirmed is left out. `export_android_test.cpp` compares the exact lines
each target adds.

## The simulated runtime

`tests/programs/xr_fake/fake_runtime.cpp` builds into a shared library and a manifest that only the tests use. It
checks the order and the arguments of every call and records each violation by name; a test drives it through
`fa_xr_fake::Control` (events, failures of any call, a moving head, bounds) and ends by checking that there is no
violation and no handle left. A new function the engine calls has to be added to it. It has a graphics extension of its
own, so the whole of a binding is run without a GPU, and the extensions of the four APIs: the test gives it a function
that makes real images (`Control::images`) and reads what was shown.

| Test | What it runs | Where |
|---|---|---|
| `engine/render/tests/gpu_import_tests.cpp` | `import_image` on the recording device; a round trip on the sokol backend of the build, Direct3D 12 (WARP) and Vulkan | each where the device exists, else skipped with a reason |
| `engine/runtime/tests/xr_images_tests.cpp` | the eyes byte for byte in the images, formats, failures, sizes, losses, the GPU, through the Direct3D 11 structures on the backend of the build | wherever a GPU context opens |
| the same, Vulkan cases | both Vulkan paths, with the runtime creating instance and device | where a Vulkan device exists |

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

"Per eye" above is how two passes draw. With one pass (next section) the main pass is made once for both.

SSAO rebuilds view positions from the depth, so it takes the frustum's lean (`SsaoCamera::leanX/leanY`); a new effect
that does the same must too.

### One pass for both eyes

The meshes, the sky and the world's 2D items go into one image twice as wide as an eye (`stereoWide`): each mesh draw
has twice the instances and the eye is `gl_InstanceIndex & 1`. No shader variant is added: every mesh program takes a
switch (`fa_stereo.x`) that is 0 in a flat or two-pass picture. In the vertex stage (`fa_shade_vertex`,
`mesh_common.glsl`) the clip-space x is halved and moved into the eye's half, and `gl_ClipDistance[0]` cuts the
triangle at the middle line, so no pixel of one half ever receives the other eye's triangle. The camera block holds
both eyes (`fa_view_proj`, `fa_view_proj_r`, `fa_camera_pos`, `fa_camera_pos_r`); the pixel shader picks its eye by
its column. The instance buffer is the culled one with every record twice, and so are the material params of the
instances.

| Backend | Technique | State |
|---|---|---|
| Metal | instanced double-wide, `[[clip_distance]]` | built and run |
| Direct3D 11 | a draw for each half (two viewports) | run by the tests on the software device |
| Direct3D 12 | a draw for each half (two viewports) | written, never run |
| Vulkan | instanced double-wide, `shaderClipDistance` | written, never run |
| OpenGL, GLES3, WebGL2 | two passes | |
| Multiview (Vulkan) | not used: the shader compiler and the pipeline layer have no view mask | |

On Direct3D the instances are not doubled: every mesh is drawn once over each half (`Renderer::Impl::eyes_by_half`). With
`SV_ClipDistance` the software device of Direct3D 11 left out parts of the right eye's large triangles, for a cause not
found. The culling, the uploads and the rest of the pass are still done once for both eyes; only the draw calls are not
fewer.

Drawn once per half of the wide image instead (two viewports, the same draw list): full-shader materials and meshes
from a mesh buffer (their vertex stage is their own), the sky, the sprites, texts and particles of the world and the
debug lines. What follows the main pass (bloom, fog of the post chain, colour filter) runs per eye on the half copied
back to the eye's size, so no effect can read across the seam.

A picture is drawn in two passes, and says why in `renderStats.stereoWhy` and `xr.info`, when `xr.stereo` is
`twoPass`, the backend has no clip distances, the camera draws no world or does not clear all of the picture, a depth
prepass is drawn, an eye is under water or sees the sun of `sunShaftsEnabled`, a material or a 2D shader reads the picture behind it, a sprite outline needs
a coverage pass, a debug view is on, or the wide image is above the largest texture or cannot be made
(`Impl::one_pass_block`).

The first eye's job plans for both: the second one gathers nothing, and plans no environment (it has no lights, so it
would key another one and evict the first's). What is each camera's own is asked for both eyes (underwater). The wide
image is kept for 60 frames of two passes, then freed.

In the vertex stage `fa_view_proj` is the matrix of the eye the instance belongs to (`fa_view_proj_eye`), so the
outline's hull and a snippet's `vertex()` are right in both. A device without `shaderClipDistance` (Vulkan) draws two
passes, and its shader modules are made without the clip distance (`strip_clip_distance`).

### MSAA

`"xr": {"msaa"}` is the sample count of the game target (and of `stereoWide`) while two eyes are drawn
(`Impl::game_samples`); pipelines are keyed by the format of the pass, so no other image changes. The multisampled
samples resolve inside the main pass and are not stored; the resolved image is then copied into the eye's image
(`eye-copy`), so the headset's swapchain is not the resolve attachment itself. `drop_depth_effects` takes the
`PostProcess` effects that read the depth off the eyes' post stacks, so those do not cost an MSAA picture its one pass.
The rest of what needs a depth prepass or reads the picture (water, glass, contact shadows, subsurface scattering,
volumetric fog) is drawn, in two passes.

### Cost, and what `auto` picks

`auto` draws one pass whenever the backend and the frame can. The rule does not look at the scene: one pass always
records less on the CPU, and the engine cannot tell from a frame whether the CPU or the GPU limits it on a backend
with no GPU timer. It costs the GPU one more copy of each eye (its half of `stereoWide`). Measured on an Apple M5
(Metal, Release, 1440x1584 per eye, two example scenes whose frame time the GPU sets; frame = wall time per redraw
with no readback, CPU = process CPU time of the same redraws):

| Scene | Picture | Frame ms | CPU ms | Draws |
|---|---|---|---|---|
| gem-roller | flat (one camera) | 2.31 | 0.49 | 18 |
| | two passes | 2.58 to 2.66 | 1.12 to 1.14 | 27 |
| | one pass | 2.67 to 2.83 | 0.73 to 1.01 | 19 |
| | one pass, MSAA 4x | 3.28 | 1.05 | 19 |
| larkspur-lodge (ground) | flat (one camera) | 11.21 | 1.60 | 199 |
| | two passes | 14.16 to 14.51 | 2.56 to 2.74 | 399 |
| | one pass | 14.46 to 14.62 | 1.85 to 1.86 | 267 |
| | one pass, MSAA 4x | 17.38 | 1.98 | 267 |

So on this machine one pass is not faster in frame time (2 to 5 % slower, the copy) and takes 10 to 35 % less CPU
than two passes. No headset GPU has been measured.

Not built or not checked:

- No runtime other than the simulated one has been given an image. In particular the engine has not run the headset
  path of Direct3D 12 (the engine tests use no hardware adapter; only the import runs, on WARP) nor the OpenGL session
  binding (it needs the context of a WGL or GLX window).
- The minimum feature level (Direct3D) and version (OpenGL) a runtime asks for are not compared with the device's.
- When a backend cannot make its device on the headset's GPU the engine tries the next backend, not the same one without
  the headset.
- Nothing of the Android headset path has run on a device: the broker query, the loader initialization, the loop, the
  OpenGL ES and Vulkan images and the exported manifests are compiled, checked as data and tried against the simulated
  runtime.
- Only the head camera is drawn in the eyes: split screen and other cameras with a viewport are not.
- One pass has run on Metal and on the software device of Direct3D 11 only: on Direct3D 12 and Vulkan it has never run.
- One pass shares the main pass only: a camera with a depth prepass (ambient occlusion, reflections, TAA, motion
  vectors, GI2D), a material that reads the picture behind it or a 2D shader that reads the scene draws two passes.
- The design size (queries, input, the layout of screen items) stays the window's.
- The engine has no planar mirror. A game's own, rendered from the head camera into a texture, is the same in both eyes.
- Losing the graphics device while two eyes are drawn has no test. The two-eye tests have run on Metal only.

## The interaction kit

`engine/scene/src/xr_interaction.cpp` reflects the components; `engine/runtime/src/xr_interaction*.cpp`, `xr_grab.cpp`,
`xr_socket.cpp`, `xr_mechanism.cpp` and `xr_locomotion.cpp` run them once per fixed step, right before 3D physics:
locomotion (it moves the origin, then the hands are read again), grab, sockets, mechanisms. What a step needs next time
is in component fields (`XRGrabber.memory` for a hold), so saves and snapshots carry it; the pairs a holder does not
collide with are set on the physics each step and are part of its snapshot. Events go to `WorldEvents` (`calls` for the
behaviour methods, `game` for `game.on`). `XrOwnership` (`fa/runtime/xr_interaction.h`) is where a network session says
who may move a thing.

## In the browser

`Session` has a second backend (`src/xr/webxr.cpp`) behind the same interface: it is chosen when a page was installed
with `xr::web::set_page` (`include/fa/platform/webxr.h`), which the web player's host does and tests do with a page of
their own. So it builds and is tested on a desktop; only `src/xr/webxr_host_web.cpp` and `platforms/web/webxr.js` are
the browser's, and both are left out when `FA_WEB_XR` is off (the playable profile).

The script only asks the browser and copies: the status as JSON, each frame as a flat array of doubles whose places
`webxr.h` names. What it means (controls, hands, the angles of each eye taken out of its projection matrix) is C++, which
trusts none of it. `platforms/web/webxr_frame.fixture.json` is one such frame and status, written by the glue's test and
read by the C++ tests, so the two cannot drift apart. A change of the places raises `kFrameVersion`.

A projection matrix gives the engine's four angles exactly when it has no shear; a browser with one would lose it.

**The click.** `requestSession` needs a gesture, so `start()` only arms: `pending()` is true, the state stays `off`, and
the engine tells the game of no headset until the session runs. `SessionOptions::Page::buttonOnly` keeps a session the
player just left from being entered again by the gesture that left it.

**Frames.** While a session runs, the script calls `fa_web_xr_frame` from `XRSession.requestAnimationFrame`, and it runs
the same `game_frame` as sokol's callback does; `on_frame` (`app.cpp`) returns without a step while the headset gave a
frame in the last 250 ms. sokol_app keeps its own `requestAnimationFrame` loop, untouched, and takes over by itself when
the headset stops. The frame's time comes from one clock for both, so nothing is stepped twice.

**Drawing.** The session draws into its `XRWebGLLayer`'s framebuffer, which is registered with Emscripten's GL table so
sokol can name it (`FrameData::layer`). The renderer draws the two eyes into its own images as on a desktop, then
`Renderer::present_layer` copies each into its viewport of that framebuffer. No graphics binding and no swapchain of the
engine's are involved, and nothing reads the framebuffer back.

**The context.** `makeXRCompatible` may lose a WebGL context that was made on another adapter, and the engine cannot
rebuild one. So the player wraps `getContext` to ask for `xrCompatible` before sokol makes the context, when the project
has XR settings.

## On visionOS

Compositor Services is a third `detail::Backend` (`src/xr/xr_compositor.cpp`): `Session::start` takes it when the app's
shell has registered a `compositor::Host` (`set_host`), so the renderer and the runtime have no line that asks for
visionOS. The host is the frame calls of the system and the device anchor; `compositor_host_visionos.mm` is the real
one (Compositor Services and ARKit world tracking), and `tests/xr_compositor_tests.cpp` drives the backend with a fake.
There are no swapchains and no graphics binding: the renderer draws the eyes into images of its own, hands them to the
session (`Session::submit`, `takes_eye_images`) and `eye_copy_apple.mm` copies colour and depth into the textures of the
frame's drawable, through its rasterization rate map where the layer has one (so foveation saves no shading).

**A frame.** `begin_frame` asks the compositor for the next frame, opens the update half and locates the eyes at the
predicted time. `latch`, called just before the renderer draws, ends the update, waits for the optimal input time, opens
the submission half, takes the drawable and reads the device anchor again. `end_frame` presents: the images of the frame,
or an empty drawable when nothing was drawn (black, or the room in a mixed space).

**The app.** sokol_app is not built for visionOS. `app_visionos.mm` implements the `sapp_*` functions the engine calls;
`platforms/visionos/shell/FactoriaApp.swift` is the SwiftUI app. An immersive game (`xr.start` other than `"off"`) opens
an `ImmersiveSpace` with a `CompositorLayer`, and its loop runs on a thread of its own: it waits while the layer is
paused (with the engine's suspend and resume events) and ends the process when the layer is invalidated, since the main
thread belongs to SwiftUI. A game without a headset opens a window with an `MTKView`.

**The senses.** The backend asks the host for hands, the room, light, anchors and controllers one by one (`Sense`), each
with its own permission (`access`, `start`); `senses_visionos.mm` answers with one ARKit session per sense, started at
first use once the player allows it. A permission whose usage text the app lacks is `unavailable` and never asked, since
the system ends an app that does. What needs no SDK is in `xr/xr_vision*.cpp`, tested everywhere
(`tests/xr_vision_tests.cpp`): ARKit's 27 joints to the engine's 26, the pinches to a hand's ray and press, planes and
meshes to room pieces, the cube map to a light estimate and the anchor requests.

**One pinch.** The system's spatial event (`onSpatialEvent`, in the Swift shell, queued by `fa_visionos_pinch`) is the
only press: it needs no permission, is there for every pinch and says when it is cancelled. `HandState::pinch` marks it,
and the joints then only give poses, the grip and an analog trigger that stays below what presses. The ray is the first
selection ray, moved as far as the fingers have since; a pinch that began and ended between two frames is held for one.

**The room in a mixed space** is shown by the picture's coverage (`EyeImages::covered`, `eye_copy_apple.mm`), as the
other headsets do with their blend mode; the depth (`Session::blends_by_depth` asks `EyeDepth::Prepass` with
`xr.depthLayer` "auto") is for the system to place the picture.

## Seeing through

The alpha of an eye's picture is how much the scene covers of the real world, the colour premultiplied by it. It is made
only in a frame that sees through (the headset can, and `XROrigin.background` is `passthrough` or an entity has a
`RealSurface`); every other frame records the passes and pipelines it always did (`renderer_see_through.cpp`).

- The main pass of an eye clears to transparent and skips the sky when the background is passthrough (else to alpha 1).
- After the opaque meshes and the fog, before anything blended: a triangle at the far plane writes alpha 1 where the
  depth says something is (materials may leave any alpha), and each `RealSurface` mesh is drawn again over itself,
  writing nothing (a hole) or black with the darkness of the sun's shadow as alpha.
- The alpha is copied aside at the end of the main pass, before the effects, which do not keep it. The copy of each
  eye's finished picture premultiplies its colour by that alpha, in display values; a pixel brighter than its coverage
  (a glow) keeps its coverage and adds its light.
- The window shows that picture over the simulated real world. The headset's sRGB images get it decoded as premultiplied
  colour, and the projection layer says `BLEND_TEXTURE_SOURCE_ALPHA`.

The session decides how once, and each frame whether: the blend mode `ALPHA_BLEND` if the runtime offers it, else
an `XR_FB_passthrough` layer (where the system says `supportsPassthrough`) under the projection layer, created the
first time it is needed and paused while it is not, else the mode `ADDITIVE` of a runtime that has no opaque one (clear glasses) (`xr_passthrough.cpp`). A browser composes an `immersive-ar` session by the layer's alpha itself.


## Depth and light of the surroundings

`fa::real_depth` and `fa::real_light` (`fa/platform/real_sense.h`) are what a device measures. They come with a frame's
`FrameData`, are neither simulated, recorded nor saved, and reach the renderer in `render::SeeThrough`.

- Depth: pictures in memory (the simulated headset, `web::Page`) or an image of the graphics API
  (`XR_META_environment_depth`, `xr_env_depth.cpp`; `GraphicsBinding::depth_images` imports its swapchain, on OpenGL,
  GLES and Vulkan). An image is first read into an `R32F` target in metres (`unpack`, one draw per eye).
- A full-screen triangle per eye, drawn twice for the soft edge, takes the coverage and colour out of the opaque picture
  where a real thing is in front and writes that thing's depth into the eye's depth buffer (`passthrough.glsl`,
  `depth`). It runs before anything blended, so the depth test hides glass and particles behind it (wherever any cover
  is, so they have no soft edge), and no material shader knows of it.
- Light: `RealLightShown` (`xr_real_sense.cpp`) smooths the estimate; `Renderer::Impl::room_ambient` and `room_sun`
  change the ambient colour and one directional light of the eyes' jobs. `SceneSettings` and the lights of the world are
  not touched.

A frame with neither records the passes, draws and uniforms it did before.

## The room

`fa::room` (`fa/platform/room.h`) is what a device reports: pieces with an id, a label, a pose, a size and an outline
or a mesh, in the tracking origin's space. `sanitize` drops what is broken and cuts to the limits before anything is
allocated from it; `update` keeps a piece that moved less than a centimetre as it was and returns the previous `RoomPtr`
when nothing changed, so a still room costs a pointer comparison. A source is the session's (`XrPlay::source_room`).

The real sources are `SessionPlanes` (`xr_planes.cpp`, `XR_EXT_plane_detection`: one detector, begun at most once a
second and read when it says done) and the page of a browser (`web::Page::room`, the room as JSON when it changed).
Both are asked only while `set_room_wanted` is on, which the engine sets from the enabled `RealRoom`s.

It reaches the simulation by the same rule as tracking: `XrPlay::feed_room` recentres it and calls `Input::on_xr_room`,
the recorder writes the frame's difference (`"room": {set, removed}` or `{gone}`), a replay applies it, and the rewind
ring keeps it with the rest of `Input`. Nothing else reads the device.

`update_room_entities` (`engine/runtime/src/xr_room_entities.cpp`) runs once per step before the physics sync. It holds
no state of its own that the simulation depends on: an entity says which piece and which version of it it was made from
(`RealPiece`), so a rewound or replayed step does what the first one did. The default pieces' meshes are hidden keyed
meshes of `MeshStore`, which no snapshot holds; `Engine::Impl::roomMeshes` says which piece each was made from, and the
next step makes a stale one again. The entities are `streamedProxy`, as a streamed cell's: no save, scene file or
network message holds them.

## Anchors

`fa::anchors` (`fa/platform/anchors.h`) splits them in two: the set a device keeps, which is simulation input
(`Input::on_xr_anchors`, recorded whole when it changes), and the requests the game makes, which are output (drained at
the end of a frame, not in a resimulation; a replay drops them). `from_json` checks what a page or a recording sends.

The real keepers are `SessionAnchors` (`xr_anchors_fb.cpp`: `XR_FB_spatial_entity`, `_storage` and `_query`) and the
page of a browser. In OpenXR every step answers with a later event: an anchor is created or queried by uuid, a
component is switched on (locatable after a load, storable before a save), and a late answer for an anchor that was
removed or replaced since is told apart by a serial and dropped, its space destroyed and what it saved erased.
