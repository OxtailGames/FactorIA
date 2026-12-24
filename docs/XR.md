# Headsets (XR)

The engine finds the OpenXR runtime of the machine and runs a headset session. It does not draw to a headset yet, so a
game cannot be played in one. Everything below has been run only against the simulated runtime of the engine's tests:
never against a real runtime or a headset.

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
| `spaces`, `bounds` | the reference spaces and the play area in metres (only from runtimes with headless sessions) |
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
| Images in the headset | not built | not built | not built | not built | not built |
| A camera that follows the head | not built | not built | not built | not built | not built |
| Controllers, hands, gaze | not built | not built | not built | not built | not built |

A session made today has no images, which only a runtime with the `XR_MND_headless` extension can do. On any other
runtime `xr.info` still answers, without `spaces` and `bounds`.

The player of playable ads has no XR (the feature `XR` of the feature profiles).

How it works inside, for people changing the engine: `docs/design/XR.md` (repository only, not in the binary).
