# What's new in FactorIA

The editor shows these notes when it offers an update, and each release on GitHub uses its section. Newest first.

Older versions, one file per minor version with its patch releases: [0.82](changelog/0.82.md), [0.81](changelog/0.81.md), [0.80](changelog/0.80.md), [0.79](changelog/0.79.md), [0.78](changelog/0.78.md), [0.77](changelog/0.77.md), [0.76](changelog/0.76.md), [0.75](changelog/0.75.md), [0.74](changelog/0.74.md), [0.73](changelog/0.73.md), [0.72](changelog/0.72.md), [0.71](changelog/0.71.md), [0.70](changelog/0.70.md), [0.69](changelog/0.69.md), [0.68](changelog/0.68.md), [0.67](changelog/0.67.md), [0.66](changelog/0.66.md), [0.65](changelog/0.65.md), [0.64](changelog/0.64.md), [0.63](changelog/0.63.md), [0.62](changelog/0.62.md), [0.61](changelog/0.61.md), [0.60](changelog/0.60.md), [0.59](changelog/0.59.md), [0.58](changelog/0.58.md), [0.57](changelog/0.57.md), [0.56](changelog/0.56.md), [0.55](changelog/0.55.md), [0.54](changelog/0.54.md), [0.53](changelog/0.53.md), [0.52](changelog/0.52.md), [0.51](changelog/0.51.md), [0.50](changelog/0.50.md), [0.49](changelog/0.49.md), [0.48](changelog/0.48.md), [0.47](changelog/0.47.md), [0.46](changelog/0.46.md), [0.45](changelog/0.45.md), [0.44](changelog/0.44.md), [0.43](changelog/0.43.md), [0.42](changelog/0.42.md), [0.41](changelog/0.41.md), [0.40](changelog/0.40.md), [0.39](changelog/0.39.md), [0.38](changelog/0.38.md), [0.37](changelog/0.37.md), [0.36](changelog/0.36.md), [0.35](changelog/0.35.md), [0.34](changelog/0.34.md), [0.33](changelog/0.33.md), [0.32](changelog/0.32.md), [0.31](changelog/0.31.md), [0.30](changelog/0.30.md), [0.29](changelog/0.29.md), [0.28](changelog/0.28.md), [0.27](changelog/0.27.md), [0.26](changelog/0.26.md), [0.25](changelog/0.25.md), [0.24](changelog/0.24.md), [0.23](changelog/0.23.md), [0.22](changelog/0.22.md), [0.21](changelog/0.21.md), [0.20](changelog/0.20.md), [0.19](changelog/0.19.md), [0.18](changelog/0.18.md), [0.17](changelog/0.17.md), [0.16](changelog/0.16.md), [0.15](changelog/0.15.md), [0.14](changelog/0.14.md), [0.13](changelog/0.13.md), [0.12](changelog/0.12.md), [0.11](changelog/0.11.md), [0.10](changelog/0.10.md), [0.9](changelog/0.9.md), [0.8](changelog/0.8.md), [0.7](changelog/0.7.md), [0.6](changelog/0.6.md), [0.5](changelog/0.5.md), [0.4](changelog/0.4.md), [0.3](changelog/0.3.md), [0.2](changelog/0.2.md), [0.1](changelog/0.1.md).

## Unreleased

- **The "cinematic" look no longer turns the picture almost black.** A gain or a gamma of the colour grading written as
  `[1.05, 1, 0.94]` was read as a colour in 0..255 and divided by 255, in the looks of `postprocess.apply_preset`, in
  scene files, in animation clips and in commands. Both fields are now read as they are written. A scene saved after
  that look was applied holds a gain of about 0.004: apply the look again, or set `colorGradingGain` to `[1, 1, 1]`.

## 0.83.0

The editor gets a camera of its own. While you edit you can look at the scene from anywhere, without touching the
camera the player will see.

- **A camera of its own in the editor.** While you edit, the Viewport can look from anywhere: pan, zoom at the pointer,
  orbit the selection, fly with WASD, front, side, top and perspective views, and F to frame what is selected. The game's
  camera is not touched, Play always shows it, and "Put game camera here" moves it to where you are looking as one Undo
  step. The place is kept per scene, outside the scene file (docs/editor/EDITOR_CAMERA.md).
- `game.screenshot` takes `view` ({from, to, fov} or {center, height}): a picture from another place without moving the
  game's camera or changing the scene.
