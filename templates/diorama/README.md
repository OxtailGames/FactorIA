# {{PROJECT_NAME}}

A FactorIA 3D diorama: a small slab of ground seen from above at an angle, with 2D sprites standing in it. Four things make the look,
and each is one component you can change. Build the game with an AI agent (read `AGENTS.md`) or yourself:

```bash
factoria validate
factoria run
factoria run --headless --frames 120 --screenshot-at 119
factoria test
```

- `scenes/main.scene.json` the scene: the ground (a stack of boxes, a path, a pond, two rocks), a house, three trees, a lamp and a hero
- `assets/` four tiny pixel-art PNGs (`hero`, `tree`, `lamp`, `house`); replace them with your own art and keep the names, or change `Sprite.texture`
- `scripts/` behaviours, `tests/` headless tests (`*.test.js`), `tools/` project tools: empty for now
- `factoria.json` input actions `move_forward/back/left/right` (WASD, arrows) for a character you add

Units are meters, +Y up. The camera is at (0, 8.5, 8.5), turned down 45 degrees.

## What makes the look

| What | Where | In this project | What it does |
|---|---|---|---|
| A narrow lens | `Camera.fov` | 28 degrees | A long lens flattens the perspective, so the scene reads like a model photographed from far away. Move the camera back and narrow the fov further for a flatter picture. |
| Tilt-shift blur | `PostProcess` on the camera: `depthOfFieldMode: "tiltShift"` | centre 0.55, band 0.12, far blur 10 | The picture is sharp in a band across the screen and blurs above and below it, which is what makes a scene look small. `depthOfFieldTiltCenter` moves the band down the screen, `depthOfFieldTiltBand` is half its height, `depthOfFieldTiltAngle` turns it. Docs: `factoria docs read rendering-postprocess`. |
| Sprites standing in 3D | `Sprite` + `Billboard` | `mode: "cylindrical"` | The sprite is a picture on a quad that stays upright and turns about the vertical axis to face the camera. It is lit, hidden by meshes in front of it and hides what is behind it. Set `Sprite.size` (meters): without it the size is the picture's pixels divided by `Billboard.pixelsPerUnit`. Docs: `factoria docs read rendering-billboards`. |
| A sun that moves | `Light` (directional, `castShadows`) and `TimeOfDay` | `time` 15.5, one day in 240 s | The `TimeOfDay` entity aims the sun, tints it and the ambient light and darkens the night. Set `dayLength` to 0 to freeze the hour, or `time` to pick it. Docs: `factoria docs read outdoors`. |

## Shadows of the sprites

A billboard casts a shadow with the shape of its alpha, from the quad that faces the camera. That shadow changes as the camera moves
and gets thin when the sun is to the side of the sprite (the quad is edge-on to it). For a shadow that never changes, give the sprite
`mode: "none"` and turn it with its own `Transform.rotation`, or add a mesh (a flat disc) under it as a blob shadow and set
`castShadows: false` on the sprite.

In the editor click a sprite in the 3D view to select it: the quad is picked and outlined the way the camera sees it.

## Ideas

- Move the hero: a script that reads `move_forward/back/left/right` and sets `Transform.position` on the `hero` entity.
- Add a `SpriteAnimator` to the hero for a walk cycle (the engine animates the frame; the billboard follows it).
- Raise `depthOfFieldFarBlur` or lower `depthOfFieldTiltBand` for a stronger miniature; set `depthOfFieldEnabled` to false to compare.
