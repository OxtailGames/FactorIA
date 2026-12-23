# What's new in FactorIA

The editor shows these notes when it offers an update, and each release on GitHub uses its section. Newest first.

Older versions, one file per minor version with its patch releases: [0.75](changelog/0.75.md), [0.74](changelog/0.74.md), [0.73](changelog/0.73.md), [0.72](changelog/0.72.md), [0.71](changelog/0.71.md), [0.70](changelog/0.70.md), [0.69](changelog/0.69.md), [0.68](changelog/0.68.md), [0.67](changelog/0.67.md), [0.66](changelog/0.66.md), [0.65](changelog/0.65.md), [0.64](changelog/0.64.md), [0.63](changelog/0.63.md), [0.62](changelog/0.62.md), [0.61](changelog/0.61.md), [0.60](changelog/0.60.md), [0.59](changelog/0.59.md), [0.58](changelog/0.58.md), [0.57](changelog/0.57.md), [0.56](changelog/0.56.md), [0.55](changelog/0.55.md), [0.54](changelog/0.54.md), [0.53](changelog/0.53.md), [0.52](changelog/0.52.md), [0.51](changelog/0.51.md), [0.50](changelog/0.50.md), [0.49](changelog/0.49.md), [0.48](changelog/0.48.md), [0.47](changelog/0.47.md), [0.46](changelog/0.46.md), [0.45](changelog/0.45.md), [0.44](changelog/0.44.md), [0.43](changelog/0.43.md), [0.42](changelog/0.42.md), [0.41](changelog/0.41.md), [0.40](changelog/0.40.md), [0.39](changelog/0.39.md), [0.38](changelog/0.38.md), [0.37](changelog/0.37.md), [0.36](changelog/0.36.md), [0.35](changelog/0.35.md), [0.34](changelog/0.34.md), [0.33](changelog/0.33.md), [0.32](changelog/0.32.md), [0.31](changelog/0.31.md), [0.30](changelog/0.30.md), [0.29](changelog/0.29.md), [0.28](changelog/0.28.md), [0.27](changelog/0.27.md), [0.26](changelog/0.26.md), [0.25](changelog/0.25.md), [0.24](changelog/0.24.md), [0.23](changelog/0.23.md), [0.22](changelog/0.22.md), [0.21](changelog/0.21.md), [0.20](changelog/0.20.md), [0.19](changelog/0.19.md), [0.18](changelog/0.18.md), [0.17](changelog/0.17.md), [0.16](changelog/0.16.md), [0.15](changelog/0.15.md), [0.14](changelog/0.14.md), [0.13](changelog/0.13.md), [0.12](changelog/0.12.md), [0.11](changelog/0.11.md), [0.10](changelog/0.10.md), [0.9](changelog/0.9.md), [0.8](changelog/0.8.md), [0.7](changelog/0.7.md), [0.6](changelog/0.6.md), [0.5](changelog/0.5.md), [0.4](changelog/0.4.md), [0.3](changelog/0.3.md), [0.2](changelog/0.2.md), [0.1](changelog/0.1.md).

## Unreleased

## 0.76.0

Live edits: save a script, a scene or an asset on the computer and it changes in the game that is running on a phone, a
simulator or a desktop window, without a restart. One command builds, installs, pairs and launches the development app,
and the commands that read or drive a game, a bot's play included, run on that device too.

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
- **Assets reach the running game.** With `project.live` on, a saved texture, sound, model, font, material or shader
  (compiled on the computer for the device) is read again by the game in a development player, also where the exported
  app held a compressed texture, an atlas or a `.qoa` in its place. An asset the device cannot read keeps the old one
  and says why. A changed prefab also reaches the instances that still had its old values.
- **Commands on a device.** `game.state`, `game.step`, `game.input`, `game.screenshot`, `scene.set_component`,
  `script.eval` and the other commands that read or drive the running game take `device` to run in a linked game, with
  the same results and errors; `play.auto` plays the game open there, with the project's `scripts/autoplay.js`. The
  editor's Console and AI assistant run them without freezing the window. The Devices panel has a Screenshot button.
  (docs/LIVE_EDITS.md, "Commands on a device")
