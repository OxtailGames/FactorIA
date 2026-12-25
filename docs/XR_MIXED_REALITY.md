# Mixed reality: the real world in a headset

A game in a headset can show the player's surroundings behind and inside its scene. Everything here has been tested only
with the simulated runtime of the engine's tests and with `xr.simulate`: no headset and no headset browser has run it.
Headsets in general: [XR.md](XR.md). How it is built: [design/XR.md](design/XR.md), "Seeing through".

## Passthrough

```json
{"id": "player", "components": {"Transform": {}, "XROrigin": {"background": "passthrough"}}}
```

`XROrigin.background` is `"scene"` (the default) or `"passthrough"`. With `"passthrough"` the sky and the scene's
background are not drawn: what no mesh, particle or other thing covers is the real world. Glass, particles, fog, bloom,
tonemapping and antialiasing keep their coverage, so they blend with the real world as they would with a background. A
glow (bloom, an additive particle) over empty space shows over the real world as light. A colour grade that lifts black
veils the real world the same way, and auto exposure counts what nothing covers as black.

### A hole, and shadows on the real floor

`RealSurface` on an entity with a `MeshRenderer` says that the mesh is not there to be seen:

| `show` | What the eyes get where the mesh is |
|---|---|
| `"hole"` (default) | the real world, hiding the scene behind it: a portal, a window onto the room, the player's desk |
| `"shadows"` | the real world, darkened where the directional light's shadows fall: a floor under virtual furniture |

`shadowStrength` (0 to 1, default 0.6) is how dark a full shadow is. Shadows need a directional `Light` with
`castShadows`. A `RealSurface` opens the real world even with the background `"scene"`. Terrain, impostors and skinned
meshes ignore it.

### Where the headset cannot show the real world

The game is drawn as if nothing had been asked: the sky is there and a `RealSurface` is the ordinary mesh it is, so give
it a material that reads well then, or hide it from a script when `xr.info` says `passthrough.available` is false.
`xr.info` also says whether it is on and how (`method`: the runtime's alpha blending, its passthrough layer, or the
additive display of clear glasses).

| System | How the real world is shown | Tried |
|---|---|---|
| Windows, Linux (OpenXR) | the runtime's `ALPHA_BLEND` mode, else `XR_FB_passthrough`, else `ADDITIVE` on clear glasses | simulated runtime only |
| Android headsets (OpenXR) | the same | simulated runtime only |
| Web | an `immersive-ar` session: `"export": {"web": {"xr": {"mode": "ar"}}}` | fake browser only |
| macOS | no headset runtime; `xr.simulate` | |

A Quest export declares Meta's passthrough feature as not required, so the headset lets the game ask for it.

An additive display (see-through glass) cannot darken: black is transparent there and shadows do not show.

### Testing without a headset

`xr.simulate {"realWorld": ...}` says what the simulated headset has around it: `"pattern"` (default: squares of two
colours), a colour (`"#406080"`), the project path of a picture, or `"none"` for a headset that cannot show the real
world. The window shows the left eye over it; `game.screenshot {"eye": "left"}` keeps the alpha, with the colour
premultiplied, so a test can check which pixels the scene covers.

## What recordings and saves contain

The picture of the real world never reaches the game: the headset or the browser composes it after the game's frame, so
no screenshot, recording, replay, save or network message holds it.
