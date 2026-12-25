# {{PROJECT_NAME}}

A small room made to be touched: two cubes and a ball, a drawer with a battery in it, a charger, a lever and a panel of
settings. Put the battery in the charger and pull the lever to turn the light on.

```bash
factoria validate
factoria run          # with a headset the game starts in it; without one it is a flat game
factoria test
factoria call xr.simulate '{}'   # a headset made of commands (docs/XR.md)
```

| | Headset | Flat |
|---|---|---|
| Look | your head | drag with the right mouse button |
| Move | push the right stick forward to aim a teleport | W A S D or the arrows; T jumps to the floor under the mouse |
| Take and hold | grip button or pinch, near or with the ray | hold the left mouse button on a thing |
| Drawer, lever | take and move them | hold and move the mouse |
| Settings panel | ray or finger tip | click |

- `scenes/main.scene.json` the room: the player (`XROrigin`, a head camera, two tracked hands), the things, the drawer
  and lever (`XRMechanism` on a `Joint3D`), the charger (`XRSocket`) and the two `WorldCanvas` panels.
- `scripts/player.js` the flat controls, and which grabbers work with and without a headset.
- `scripts/room.js` the goal: battery in the charger and lever pulled.
- `scripts/settings.js` turning, vignette and height, kept in the player's storage.
- `tests/room.test.js` plays the room to the end with `xr.simulate`.

Units are metres, +Y up, the player starts facing -Z. No asset files: everything is a built-in shape.
