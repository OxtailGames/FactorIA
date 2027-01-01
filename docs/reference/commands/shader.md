[Back to the index](../README.md)

# Commands: shader

## `shader.compile` (modifies state)

Since 0.2.0.

Compile a custom material's GLSL snippet for the dialects of some platforms and report errors with file, line and fixes.

Capabilities: read, process

Checks the material file (*.material.json, schemas/material.schema.json) and compiles its snippet with sokol-shdc, injected into the engine's mesh, 2D (sprite), sky, post-process, light function or compute shader, for every shader dialect of the platforms asked (default: all six: hlsl5 for Windows, glsl430 for Linux, metal_macos, metal_ios and metal_sim for macOS and iOS, glsl300es for Android and web). Some errors exist in one dialect only (a gradient inside a loop is fine in GLSL and refused by HLSL), so compile for the platforms you ship. Returns {ok, material, dialects, errors: [{file, line, column, message, hint, source}], cached, kind, runsOn, notOn, skippedDialects}: `kind` is "mesh" (default), "sprite", "sky", "post", "compute" or "light". A snippet error is mapped to the line of your snippet, with the offending line in `source` and a fix in `hint` (an unknown field of Surface gets "did you mean albedo?", texture(waves, uv) gets the separate-sampler form); a mistake in the material file has a JSON `pointer` instead of a line. Fix the file and call again until ok, then look at the result with game.screenshot. Results are cached in .factoria/shader-cache by content, so an unchanged material compiles instantly.

`graph` {state, hint} is returned only when the material has a "graph" whose snippet is missing (state "missing"), older than the graph ("graph_changed") or unreadable ("unreadable"); `hint` says what to run, then compile again. A compute material (a snippet defining void compute(in ComputeInput i) over storage buffers, run by compute.dispatch) has no shader for android and web (GLES3 and WebGL2 have no compute shaders): `runsOn` and `notOn` list the platforms the kind has shaders for, asking for those platforms compiles nothing and lists glsl300es in `skippedDialects`. Needs sokol-shdc: the factoria downloads carry it next to factoria; otherwise `factoria setup shaders` installs it, or set SOKOL_SHDC.The snippet is GLSL 450 (Vulkan style) with no @ tags and no main: for a mesh material `void surface(in SurfaceInput i, inout Surface s)` is required and `void vertex(inout VertexData v)` optional; for a "sprite" material `void fragment(in QuadInput i, inout QuadSurface s)` is required and `void vertex(inout QuadVertex v)` optional; for a "sky" material `void sky(in SkyInput i, inout SkySurface s)` is required (no vertex()); for a "post" material `void post(in PostInput i, inout PostSurface s)` is required (no vertex()); for a "light" material (Light.function) `void mask(in LightInput i, inout LightMask m)` is required (no vertex()). Params are globals named like the JSON keys; textures are sampled with texture(sampler2D(name, name_smp), uv); names starting with fa_ are the engine's. Example: {"material": "materials/water.material.json", "platforms": ["windows", "web"]}

| Argument | Type | Required | Description |
|---|---|---|---|
| `material` | string | yes | Project-relative path of the material, e.g. materials/water.material.json (the .material.json suffix may be left out). |
| `platforms` | array | no | Platforms whose shader dialects to compile for. Omit for all. |

