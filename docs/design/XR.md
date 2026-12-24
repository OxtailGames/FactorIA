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

A game that never calls `start` or `probe` pays nothing: no library is opened and nothing is allocated. Nothing in the
engine's loop calls them yet.

The head pose is for drawing: it is the runtime's prediction for this frame, in its own time. A game must not feed it
into the simulation, which has to replay (`docs/design/ARCHITECTURE.md`, "Design principles").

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
