# What's new in FactorIA

The editor shows these notes when it offers an update, and each release on GitHub uses its section. Newest first.

Older versions, one file per minor version with its patch releases: [0.74](changelog/0.74.md), [0.73](changelog/0.73.md), [0.72](changelog/0.72.md), [0.71](changelog/0.71.md), [0.70](changelog/0.70.md), [0.69](changelog/0.69.md), [0.68](changelog/0.68.md), [0.67](changelog/0.67.md), [0.66](changelog/0.66.md), [0.65](changelog/0.65.md), [0.64](changelog/0.64.md), [0.63](changelog/0.63.md), [0.62](changelog/0.62.md), [0.61](changelog/0.61.md), [0.60](changelog/0.60.md), [0.59](changelog/0.59.md), [0.58](changelog/0.58.md), [0.57](changelog/0.57.md), [0.56](changelog/0.56.md), [0.55](changelog/0.55.md), [0.54](changelog/0.54.md), [0.53](changelog/0.53.md), [0.52](changelog/0.52.md), [0.51](changelog/0.51.md), [0.50](changelog/0.50.md), [0.49](changelog/0.49.md), [0.48](changelog/0.48.md), [0.47](changelog/0.47.md), [0.46](changelog/0.46.md), [0.45](changelog/0.45.md), [0.44](changelog/0.44.md), [0.43](changelog/0.43.md), [0.42](changelog/0.42.md), [0.41](changelog/0.41.md), [0.40](changelog/0.40.md), [0.39](changelog/0.39.md), [0.38](changelog/0.38.md), [0.37](changelog/0.37.md), [0.36](changelog/0.36.md), [0.35](changelog/0.35.md), [0.34](changelog/0.34.md), [0.33](changelog/0.33.md), [0.32](changelog/0.32.md), [0.31](changelog/0.31.md), [0.30](changelog/0.30.md), [0.29](changelog/0.29.md), [0.28](changelog/0.28.md), [0.27](changelog/0.27.md), [0.26](changelog/0.26.md), [0.25](changelog/0.25.md), [0.24](changelog/0.24.md), [0.23](changelog/0.23.md), [0.22](changelog/0.22.md), [0.21](changelog/0.21.md), [0.20](changelog/0.20.md), [0.19](changelog/0.19.md), [0.18](changelog/0.18.md), [0.17](changelog/0.17.md), [0.16](changelog/0.16.md), [0.15](changelog/0.15.md), [0.14](changelog/0.14.md), [0.13](changelog/0.13.md), [0.12](changelog/0.12.md), [0.11](changelog/0.11.md), [0.10](changelog/0.10.md), [0.9](changelog/0.9.md), [0.8](changelog/0.8.md), [0.7](changelog/0.7.md), [0.6](changelog/0.6.md), [0.5](changelog/0.5.md), [0.4](changelog/0.4.md), [0.3](changelog/0.3.md), [0.2](changelog/0.2.md), [0.1](changelog/0.1.md).

## Unreleased

- **Live edits on a running game (desktop).** `project.live` serves the project on loopback (or the network with `lan`,
  which needs the publish capability) and `factoria_player_dev`, a development player built from source, dials it: a
  changed script, scene, table, locale or prefab reaches the running game, the scene as a patch that keeps whatever the
  game moved and the edit did not touch. `devices.list` says who is connected, what was applied and the script errors.
  The players that games ship with hold none of it (docs/LIVE_EDITS.md).
- **Live edits on a phone (Android and iOS).** `devices.deploy` (or **View > Devices > Run on this device** in the
  editor) builds a development app of the game, installs it on an Android phone or emulator, an iOS simulator or an
  iPhone, pairs it with the computer and launches it; from then on saved scripts and scenes arrive in the running game.
  `factoria export --platform android|ios --live` writes that app's project; a release export never carries the link.
  `devices.list` also names the attached devices that are not linked yet. The downloads include the development player
  for Android (two ABIs), iOS (device and simulator) and each desktop package (docs/LIVE_EDITS.md).
  One deploy of a project runs at a time. `devices.list` does not wait for `adb` and `xcrun`: it answers with the last
  list and says when that list is pending or how old it is; without `adb` it says how to install it.

## 0.75.0

Soft bodies in 2D: jelly, slime, balloons and tyres that squash, pile up, push and are pushed by the rest of the
physics, drawn with your own sprite or shape, with presets and an outline tool in the editor. Meshes under a mirrored
transform are drawn the right way round, files survive a power cut right after a save, and several checks and price
tables are corrected.

- Soft bodies in 2D: the new `SoftBody2D` component turns a closed outline (circle, box, capsule or your own points) into
  jelly, slime, a balloon or a tyre that falls, squashes, pushes rigid bodies and is pushed by them, rests on colliders,
  tilemaps and one-way platforms, piles up with other soft bodies and can keep dents. Raycasts, shape casts, overlaps,
  `isGrounded`, collision and trigger events, impulses, forces, velocities and knockback work with it, and it is
  deterministic (docs/SOFT_BODIES_2D.md).
- Soft bodies 2D are drawn: a `Sprite` on a `SoftBody2D` entity bends with the body without a `SpriteSkin`, and a
  `Shape2D` fills (or borders) its outline; bounds, normal maps, 2D shadows and interpolation on fast displays follow it
  (docs/SOFT_BODIES_2D.md).
- New command `softbody.outline_from_sprite`: takes the outline of a soft body from its sprite's alpha, keeping the
  picture where it is.
- Editor: **Create soft body** (jelly, slime, balloon, tyre) in the Hierarchy menu, a soft body tool to move, add and
  remove outline points, outlines under **Show colliders**, and picking inside the outline.
- The MCP server's `instructions` are under 2,000 characters, with the most important rules first, so clients that cut
  long instructions no longer lose them; the rest is in `factoria docs ai-guide`.
- Written files are flushed to disk before they take the target's name, so a power cut right after a save does not leave
  an empty file.
- The Claude price table is corrected (Opus 5, cache reads of Sonnet 5.5/5.6, long prompts of Haiku 5.5, Fable and the
  4.x models). A Claude model that is not listed counts at the highest known price, so the spending cap still applies, and
  the result says in `costNote` that the cost is an estimate.
- `project.validate` warns about a colour written 0..255 (`[255, 128, 0]`) and gives the 0..1 value. Emissive, ambient
  light and light colours are not warned.
- The Spanish README is translated again from the current English one.
- The broken links of the older changelogs are fixed, and the docs link test reads them.
- A `data:` picture in a glTF file whose base64 text is only padding no longer wraps its computed size.
- Fixed: a mesh under a mirroring transform (a negative scale on one axis, or a mirrored parent) is drawn from outside, as the mirror image of the plain one, instead of showing the inside of its one-sided surfaces. The scene paint brush follows the new picture.
