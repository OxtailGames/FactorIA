Part of [RENDERING.md](../RENDERING.md): the screen-space effects of the post-processing stack that read the depth and normal prepass
(ambient occlusion, reflections, fog, sun shafts and the outline now).

# Rendering: screen-space effects

## Ambient occlusion

`ssaoEnabled` darkens creases and contact points of 3D meshes (GTAO: for a few directions on the screen the search looks up the
depth of the prepass and finds the highest horizon, then adds up how much of the hemisphere above the surface is open). `ssaoRadius` is in
world units (how far an occluder still counts), `ssaoIntensity` (0..4) is the power of the occlusion that multiplies the colour, and
`ssaoQuality` sets the cost: `low` (2 directions, 3 steps) and `medium` (3, 5) search at half the resolution of the camera's rectangle,
`high` (3, 6) and `ultra` (5, 8) at full resolution. `ssaoRadius` is limited to 0.01..20 (the field's range; a radius below 0.001
or an intensity of 0 switches the effect off). A blur that follows the surfaces (it does not mix a tap that is off the plane
of the pixel) removes the pattern of the search, and the apply pass of a half resolution search upsamples with the same weights.

- **Nothing is random.** The directions and steps are shifted by a fixed 4x4 pattern of the pixel, so the same scene gives the same picture on every run
  (golden screenshots do not flicker); an open flat floor keeps a few percent of error at a grazing angle, a crease is much darker.
- **In place, on the opaque picture only.** The occlusion is multiplied into the game image (a blend, `DST_COLOR`) by a draw inside the camera's
  main pass, right after the sky and the opaque meshes and before the rest: what is drawn after it is not darkened. Blended meshes (glass),
  sprites, particles, 3D text and the interface keep their own colour even where a crease of the opaque meshes lies behind them. A gamma
  scene gets the occlusion raised to `intensity * 1.5 / 2.2` and a linear scene to `intensity * 1.5`, which is the same linear result.
- **Where there is no occlusion.** Pixels with no opaque mesh (sky, sprites, background) are not changed; an intensity or radius of 0,
  the effect off, a frame with no opaque mesh, or a GPU without RGBA16F targets that blend and filter (the log says so once) make no
  pass and no image: the picture is the one without the effect. Each camera has its own passes (`camera:<n>/ssao-*`) and its own draw over its own rectangle.
- **Seeing it.** `render.debug_view {"view":"ao"}` paints the occlusion alone as a grey over the camera's rectangle (white where it is open or
  there is no mesh), with the camera's own settings or, when it has none, the defaults (the grey is drawn in place of the darkening). It is drawn inside the main pass, before the blended meshes, sprites and particles, so a
  blended surface in front of it covers the grey, as it covers the darkening.

## What the ambient occlusion costs

Per camera, counted by `render.frame_graph`; sizes are for a camera rectangle of 1280x720. All of it is returned to the pool when
the frame ends, and nothing is made while the effect is off.

| `ssaoQuality` | Search size | Directions x steps | Horizon steps per output pixel | Passes | Extra memory |
|---|---|---|---|---|---|
| `low` | half (640x360) | 2 x 3 | about 1.5 | 3 passes (`ssao-ao`, `ssao-blur-h`, `ssao-blur-v`) and one draw in the main pass + `prepass` | the prepass image and two RGBA16F images of 1.8 MB each |
| `medium` | half | 3 x 5 | about 3.75 | 3 + 1 draw + `prepass` | the same |
| `high` | full (1280x720) | 3 x 6 | about 18 | 3 + 1 draw + `prepass` | the prepass image and two RGBA16F images of 7.4 MB each |
| `ultra` | full | 5 x 8 | about 40 | 3 + 1 draw + `prepass` | the same |

The cost does not double from one level to the next: "horizon steps per output pixel" is directions x steps (each step reads both
sides), divided by 4 where the search is at half size; the blur and the apply pass cost one full-screen read at every level. The prepass is
shared with the outline, the depth of field and the motion blur of the same camera.

## Screen-space global illumination (`ssgi`)

`PostProcess.ssgiEnabled` gives one diffuse bounce of light taken from what the camera shows: a red wall tints the floor beside it,
a lit floor lights the ceiling, an emissive sign lights the wall around it, with nothing placed or baked. It is near-field detail on
top of whatever else lights the scene (ambient light, probes, RealtimeGI, lightmaps). It needs no compute and no ray tracing: the
passes are fragment shaders, on every backend.

| Field | Default | Meaning |
|---|---|---|
| `ssgiEnabled` | `false` | switches the effect on |
| `ssgiQuality` | `medium` | slices x steps of the search: `low` 1 x 8, `medium` 2 x 7, `high` 3 x 8 at half the resolution of the camera's rectangle; `ultra` 2 x 9 at full resolution. Phones, the web and GLES3 stop at `medium` |
| `ssgiIntensity` | `1` | 0..4: the strength of the bounce; 1 is the physical value, 0 draws nothing (no pass, no prepass) |
| `ssgiRadius` | `2` | world units: how far from a point the surfaces that light it are searched (0.01..50) |
| `ssgiThickness` | `0.5` | world units a surface seen on the screen is taken to be thick (0.01..10) |

Graphics presets turn it off on `low` and cap `ssgiQuality` at `low` on `medium` and at `high` on `high`
(`graphics.quality`: knobs `ssgi`, `ssgiQuality`).

### What it computes

- **The search.** For every pixel of an opaque mesh, a few directions on the screen are marched through the depth of the prepass (the
  horizon search of GTAO with a mask of covered sectors), far steps through copies of the depth and the colour at half and a quarter of
  the resolution. It gives the light that arrives from the surfaces found within the radius,
  `E`, and the share `c` of the cosine-weighted hemisphere they cover. The colour of a surface is read from this frame's opaque
  picture (the main pass is split: opaque meshes and sky, the effect, then the rest), so emissive and lit surfaces count, and
  transparent surfaces, particles and the HUD neither give nor take light. One sample is capped at 32 (a firefly guard). A surface
  seen from behind covers what is farther and gives nothing; the sky and a direction with no hit give nothing.
- **No light counted twice.** The picture already holds the ambient light `A` of every direction, so the bounce replaces that share
  instead of adding to it: `colour + fog * occlusion * albedo * (1 - metalness) * intensity * (E - A * c)`, never below zero. `A` is
  the scene's ambient light for the pixel's normal (flat colour or the spherical harmonics of the sky), as the lit shader computes it,
  and `occlusion` is the material's (its occlusion map), which weighs the ambient light of the picture and so the whole change. `fog` is
  what the scene's own fog left of the surface at that pixel (a camera's `PostProcess.fog*` and the volumetric fog are drawn later and
  dim the change with the rest of the picture). With `ssaoEnabled` on the same camera the darkening is the ambient occlusion's job and
  the `A * c` term is left out.
- **Over frames.** The result is accumulated over up to 32 frames (reprojected with the motion vectors, rejected by depth and normal,
  clamped to what the current frame shows around it, restarted short when the light around changes), smoothed along the surfaces and
  upsampled with the same weights. The noise is a fixed pattern of the pixel and the frame number: the same frames give the same
  picture on every run. A cut, a resize, a scene load or a floating-origin shift starts over; a step of the dynamic resolution
  carries the history over to the new size. Each camera and each eye of a headset has its own history.

### Cost and limits of `ssgi`

Per camera, counted by `render.frame_graph` and timed by `render.stats` (`<camera>/ssgi-levels-1`, `ssgi-levels-2`, `ssgi-trace`,
`ssgi-temporal`, `ssgi-blur-h`, `ssgi-blur-v`, `ssgi-upsample`, after a `game-opaque` pass), with the `prepass`, the `gbuffer` pass and the velocity image the
effect asks for. A camera without it declares no pass, makes no image and builds no shader, and its frame is the same bytes.

| Camera rectangle 1280x720 | History (kept) | Temporary (RGBA16F) |
|---|---|---|
| `low`, `medium`, `high` (640x360) | 7.4 MB | 3 x 1.8 MB, one of 7.4 MB and 4.6 MB of smaller copies |
| `ultra` (1280x720) | 29.5 MB | 4 x 7.4 MB and 4.6 MB of smaller copies |

Plus the G-buffer (two RGBA8 images, 7.4 MB) and the velocity image (3.7 MB), shared with whatever else asks for them. All
histories together take at most 384 MB; a camera that does not fit renders without the effect and the log says so.

Measured on an Apple M5 at 1920x1080 (Metal, a small scene, the frame with the effect minus the frame without it): `low` 3.3 ms,
`medium` 4.4 ms, `high` 5.8 ms, `ultra` 16 ms; `ssaoEnabled` alone measured 3.5 to 4.7 ms the same way. About 0.8 ms of each is drawing
the opaque meshes again for the prepass, the G-buffer and the velocity image, which every effect that asks for those images shares.
`ultra` costs about three times `high`: use it for stills and fast desktop GPUs.

- **Only the screen.** What is off screen, hidden behind something or behind the camera gives no light, so the bounce changes as the
  view turns. A wall seen at a steep angle is sampled coarsely: far contributions come out somewhat weaker than the geometry says
  (about 0.7 to 0.95 of the analytic value in the tests).
- **`A` is the scene's ambient.** On pixels lit by light probes, RealtimeGI or a lightmap (or by the ambient blend of a reflection
  probe) the pass does not know what lit them and uses the scene's ambient light: it takes away too much or too little there.
- **Receivers and givers.** Unlit surfaces give light and receive none. So do the surfaces the G-buffer holds nothing for (meshes
  placed by the GPU, a full-shader material with no prepass program, outline hulls). Scene fog is part of the colour it reads.
- **Where it does not run.** 2D cameras, render textures, `CameraView` and `camera.capture`, a frame drawn by the path tracer, and a
  GPU without RGBA16F targets that blend (the log says so once). One-pass stereo draws two passes while the effect is on.

### Which global illumination

| | Light from | Cost | Use it for |
|---|---|---|---|
| `ssgi` | what is on the screen, within the radius | some full-screen passes | contact colour and emissive light on detail and moving things |
| RealtimeGI (probe grid) | the whole scene around the grid, on screen or not | probe updates, any GPU | the base indirect light of a level with moving lights |
| Baked probes and lightmaps | the whole static scene | almost free at run time | static levels, small devices |
| Ray tracing | the whole scene | a ray tracing GPU | the best quality |

They combine: `ssgi` adds the small-scale bounce that a probe grid is too coarse for.

## Screen-space reflections (`ssr`)

`PostProcess.ssrEnabled` makes opaque 3D surfaces mirror what the camera shows: the floor under a lamp shows the lamp, a wet street
shows the cars. It is a post effect of the camera's own stack (or of a volume): it works on the 3D picture of that camera, in linear
scene light, after the ambient occlusion and before the fog, the exposure, depth of field, bloom and the final pass, so the
reflected colour is the one the camera saw (a bright lamp reflects bright, and blooms in its reflection).

| Field | Default | Meaning |
|---|---|---|
| `ssrEnabled` | `false` | switches the effect on |
| `ssrIntensity` | `0.5` | 0..1: how much of the reflection is mixed in (0 draws nothing: no pass, no prepass); a pixel is never more than 75 % reflection, even at 1 |
| `ssrMaxDistance` | `50` | world units a reflected ray travels (1..1000) |
| `ssrThickness` | `0.3` | world units behind a surface that still count as a hit (0.01..10); at least 0.2 % of the distance of the surface, because the prepass stores depth in half precision |
| `ssrSteps` | `32` | steps of the ray march, 8..128 (clamped; a NaN takes the default) |

### What is reflected

- **The ray.** Every pixel of an opaque mesh sends the mirror image of its view ray into the scene (the normal comes from the
  prepass, so a normal-mapped material reflects with its own normal), for at most `ssrMaxDistance`. The ray is followed across the
  screen in the prepass depth in `ssrSteps` equal steps of screen distance (a small deterministic jitter moves the first step, the
  same pattern every frame and every run, so the picture does not shimmer between runs) and the depth of the ray is interpolated
  correctly for a perspective camera. A step is a hit when the ray went behind the surface the prepass shows and was in front of it
  (or less than `ssrThickness` behind it) one step before; six bisections then find where it crossed. A ray that leaves the screen,
  passes the near plane or goes behind an object by more than `ssrThickness` finds nothing.
- **What a miss draws.** Nothing: the pixel keeps its own colour. Only what is on the screen can be reflected: an object behind the
  camera, outside the frame or hidden behind another object is not in the mirror, and a reflection fades out near the border of the
  screen (over the outer tenth) instead of ending in a line. Blended meshes, sprites, particles and the HUD are not in the prepass:
  they are not reflected (and they do not receive reflections: a pixel the prepass has no opaque mesh for is left alone, and so is the
  sky).
- **Fades.** The mixed-in amount is `ssrIntensity * fresnel` times four fades that remove the artefacts of the method: a ray that
  goes back toward the camera (it would need what is behind the viewer), a hit on the back of a surface (its normal faces away from
  the ray), a hit near the border of the screen and a hit near the end of `ssrMaxDistance`. The reflection takes `NaN` and `Inf` of the picture as
  black and keeps a finite colour up to 65504, the same rule as the final pass.

### How reflective a surface is

The renderer has no roughness or metalness image for the post stack to read, so the reflectivity is not a material property: every
opaque surface gets the **fresnel term** of the angle between its normal and the view, `F = 0.2 + 0.8 * (1 - N.V)^5`, multiplied by
`ssrIntensity`. A surface seen head-on reflects 20 % of `ssrIntensity`, one seen at a grazing angle (a floor far away, the side of a
street) almost all of it, as water, glass and a polished floor do. The mix is capped at 75 % (`ssrIntensity` 1 reaches it), and the
default is 0.5: with no roughness image a matte wall can only be kept from looking like a mirror by never reflecting it completely. The result is a mix, `mix(scene, reflection, F * intensity)`: it
only takes colour from the picture itself, so a place with nothing bright to reflect does not get brighter. Choosing the reflectivity per surface (a roughness-driven blur, a mask) needs a material
image in the prepass and is not drawn yet; until then lower `ssrIntensity`, or put the effect in a volume (a box around the room with
the wet floor) so only that part of the world reflects.

### Cost and limits

- A frame without the effect (off, or `ssrIntensity` 0) declares no pass, makes no image and builds no shader, and draws the same
  bytes as before. The effect needs the prepass (`render.supports` answers `ssr` false and names the missing capability when the GPU cannot sample the depth or has no float targets) and
  float scene targets; where it is unsupported the stack still stores the fields and the game renders without it.
- Per camera, two passes: `<camera>/ssr-trace` (one full-screen pass of the camera's rectangle, `ssrSteps` depth reads per pixel at
  most, fewer where the ray leaves the screen early) and
  `<camera>/ssr-copy` (one copy back into the picture), and one image of the camera's size (the scene format, from the pool of the
  frame). `render.frame_graph` and the profiler panel list them with the other post-processing passes (the prefix `ssr`).
- A split screen traces each camera's rectangle on its own: a ray never leaves the rectangle of its camera, and each camera decides
  with its own stack.
- With multisampling the reflected colour is read from the resolved picture (one sample per pixel), and the result is written back to every sample.
- `ssrSteps` trades quality for time: with fewer steps a thin object can fall between two steps and its reflection breaks up; 32 is
  enough for floors and walls at the design resolution, 64..128 for thin railings.
- An orthographic 3D camera is traced too (the depth of the ray is then linear on the screen); a camera that draws into a texture has no
  stack, so no reflections.

```json
{ "type": "PostProcess", "ssrEnabled": true, "ssrIntensity": 0.8, "ssrMaxDistance": 30, "ssrSteps": 48 }
```

## Fog

`fogEnabled` fades what is far (and what is low) into `fogColor`, drawn from the depth of the prepass. Along the view ray from `fogStart`
to the surface (`L` world units long) the optical thickness is

    tau = (fogDensity * L)^2  +  L * (average height density along the ray)        f = 1 - exp(-tau)

and the pixel becomes `mix(scene, fogColor, f)`. The first term is the law of `SceneSettings.fogDensity` (exponential squared), so a scene
that moves its fog into the stack keeps its look; `fogDensity` is limited to 0..10. The height term is a layer of density
`fogHeightDensity` (0..10) that is constant at and below `fogHeightBase` (a world y) and thins above it as `exp(-fogHeightFalloff * (y - base))`
(`fogHeightFalloff` 0..10; 0 = a flat layer up to infinity); it is integrated exactly along the straight view ray, so a cube below the base
is thicker in fog than one above it at the same distance, and a camera inside the layer looking down sees more of it than one looking up.
A fog with no distance and no height density draws nothing.

- **The sky is not fogged.** Pixels where the prepass saw no opaque mesh (the sky, 2D, the background, the clear colour) are left as they are,
  as the forward fog of the mesh shader does not fog them either; so a scene's horizon does not have to match `fogColor`, and the sun
  shafts below still see the sky.
- **Not drawn twice.** A camera whose stack fog is drawn replaces `SceneSettings.fogColor` / `fogDensity` for the frame (the mesh shader's
  fog is switched off for it); a camera whose stack fog draws nothing (no density, or the effect off) keeps the scene's fog. A scene
  with no `fog` in its stack is byte for byte the frame it was.
- **What it covers.** The opaque 3D meshes are fogged by a draw in the main pass, using each mesh's own depth from the prepass, right after
  the sky and the opaque meshes; the sky is left alone. What is drawn after it fogs itself, with the same law and the same numbers, by its
  OWN distance from the camera: blended meshes, sprites, particles and 3D text (an alpha quad fades to `fogColor`, an additive one to
  nothing and a multiplying one to no change). So a pane of glass in front of a far, fogged wall shows the fog of its own distance and not
  the wall's, and a blended mesh against the sky is fogged too. The interface and the debug lines are never fogged. While the stack's fog
  is drawn the scene's forward fog is off. Set `fogColor` to the sky's colour to hide the seam between the fogged meshes and the sky.
- **Colour space.** `fogColor` is a display colour in both modes; a linear scene blends in linear light with the colour converted, so a
  thick fog shows exactly `fogColor` on the screen.
- **Per camera.** Each camera of a split screen fogs its own rectangle, with its own position and projection; an orthographic camera
  measures the distance along its view direction. The meshes' fog is one full-screen draw inside the main pass that reads only the prepass
  (it makes no copy of the picture and no pass of its own); off, or with nothing to draw, it adds no pass and no prepass.

## Sun shafts

`sunShaftsEnabled` draws light streaming from the sun through the gaps of the scene. The sun is the directional `Light` of slot 0 of the
lighting (the one that casts shadows, otherwise the brightest directional light), in the direction the lighting uses, seen from each
camera; with no directional light, a sun of intensity 0, or when the camera lights by the studio rig, there are no shafts. Per camera:

1. `shafts-rays` makes a half resolution, one channel image. For each pixel it takes 48 taps along the screen line toward the sun
   (`sunShaftsLength`, 0..1, is the longest line, in screen heights; the taps are shifted by a fixed noise of the pixel, so the picture is the
   same on every run). A tap adds light only where the prepass saw no mesh (the sky) and the brightness of the scene colour there, as the
   screen shows it, is above `sunShaftsThreshold`; the light is `(brightness - threshold) / (1 - threshold)` times a glow that is strongest
   near the sun. Whatever stands between a pixel and the sun's sky blocks the taps behind it, so the rays stream away from the silhouettes.
2. `shafts-add` multiplies the rays by `sunShaftsColor * sunShaftsIntensity` (0..2) and adds the result onto the camera's rectangle.

- **Fades.** The sun's place on the screen is the projection of its direction. The shafts fade out smoothly as the sun leaves the screen (gone a
  little outside its edge) and as it passes the side of the camera; with the sun behind the camera there is no pass and the picture is the
  one without the effect. The same holds for an intensity or length of 0, or a threshold above the sky's brightness (the rays are 0).
- **Perspective cameras only.** A sun at infinity has no place on an orthographic camera, so none is drawn there.
- **Fixed cost.** 48 taps per half resolution pixel, whatever the settings; two passes and a half resolution one channel image per camera
  (RGBA16F), made only while the effect draws.
- **With the fog.** The fog leaves the sky alone, so the sky keeps the brightness the shafts need; both run before the exposure, depth of
  field and bloom, in this order: `ssao`, `ssr`, `fog`, `sunShafts`. The underwater view of a camera in a `Water` runs right after them
  (docs/rendering/RENDERING_3D_WATER.md, "The underwater view").

## The outline

`outlineWidth` is in design pixels (it follows the render scale, minimum 0.5), `outlineColor` is the line's colour and its alpha is the
opacity (alpha 0, width 0 or an unmet need below draw nothing: the frame is the one without the stack, byte for byte).

- **Depth mode (3D).** An edge is a pixel whose neighbours (a Roberts cross: two diagonal pairs of prepass texels, at most
  `ceil(width / 2)` texels from the pixel, so the line straddles the edge) differ by a silhouette (a mesh next to no mesh), by a relative depth jump larger than
  `outlineDepthThreshold` (divided by how face-on the surface is, so a floor seen at a grazing angle is not full of lines) or by a change
  of the view-space normal larger than `outlineNormalThreshold` (the length of the difference of the two unit normals, 0 to 2, so 0.4 is
  about 23 degrees). It reads the depth and normal prepass ("Depth and normals"): a stack with the outline on turns it on. Sprites,
  shapes, text, particles, the sky, blended meshes and the HUD are not in it, so they get no depth outline.
- **Sprite mode (2D).** A line of `outlineWidth` pixels **outside** the border of the 2D world, where the coverage rises above
  `outlineAlphaThreshold`. The source is a transient `sprite-coverage` pass: the quads of the world (sprites, tiles, shapes, text,
  particles) drawn once more into an RGBA8 image with alpha blending, so the image's alpha is the union of what they cover; additive and
  multiply quads add nothing. Why not the game picture's alpha: it is cleared to 1 (the picture is opaque), so it cannot tell a sprite from
  the background. Cost: one RGBA8 image of the frame size and one more draw of the 2D batches (vertex work and a plain fill), only while
  a sprite outline is on. 3D models and the clear colour are not outlined; translucent sprites (alpha below the threshold) get no line.
- **Where it is skipped.** The prepass needs a GPU that can sample a float image: where it cannot, `render.supports {"feature":
  "outline"}` is false with the reason (for both modes: the row is one per effect, and the coverage image is read the same way); a
  depth outline in a frame without opaque meshes is dropped too (the log says so once). In a split screen or with a viewport smaller
  than the screen each camera that has the outline makes its own prepass or coverage image, the size of its rectangle, and its final
  pass maps each pixel to that image by the camera-local top-left coordinates (flipped on OpenGL, where the images are stored
  bottom-up).

