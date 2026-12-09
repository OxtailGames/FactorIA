# What's new in FactorIA

The editor shows these notes when it offers an update, and each release on GitHub uses its section. Newest first.

Older versions, one file per minor version with its patch releases: [0.48](changelog/0.48.md), [0.47](changelog/0.47.md), [0.46](changelog/0.46.md), [0.45](changelog/0.45.md), [0.44](changelog/0.44.md), [0.43](changelog/0.43.md), [0.42](changelog/0.42.md), [0.41](changelog/0.41.md), [0.40](changelog/0.40.md), [0.39](changelog/0.39.md), [0.38](changelog/0.38.md), [0.37](changelog/0.37.md), [0.36](changelog/0.36.md), [0.35](changelog/0.35.md), [0.34](changelog/0.34.md), [0.33](changelog/0.33.md), [0.32](changelog/0.32.md), [0.31](changelog/0.31.md), [0.30](changelog/0.30.md), [0.29](changelog/0.29.md), [0.28](changelog/0.28.md), [0.27](changelog/0.27.md), [0.26](changelog/0.26.md), [0.25](changelog/0.25.md), [0.24](changelog/0.24.md), [0.23](changelog/0.23.md), [0.22](changelog/0.22.md), [0.21](changelog/0.21.md), [0.20](changelog/0.20.md), [0.19](changelog/0.19.md), [0.18](changelog/0.18.md), [0.17](changelog/0.17.md), [0.16](changelog/0.16.md), [0.15](changelog/0.15.md), [0.14](changelog/0.14.md), [0.13](changelog/0.13.md), [0.12](changelog/0.12.md), [0.11](changelog/0.11.md), [0.10](changelog/0.10.md), [0.9](changelog/0.9.md), [0.8](changelog/0.8.md), [0.7](changelog/0.7.md), [0.6](changelog/0.6.md), [0.5](changelog/0.5.md), [0.4](changelog/0.4.md), [0.3](changelog/0.3.md), [0.2](changelog/0.2.md), [0.1](changelog/0.1.md).

## Unreleased

- A style reference says what it rules (M84): `style.references` entries are a path or `{path, authority, note}`, with
  `authority` a list of `look`, `palette`, `ui`, `motion` and `camera`; a video (`.mpg`) is a valid reference.
  `style.add_reference` adds or updates one. `assets.review` and the image generators send only the references that rule
  `look` or `palette` and say which they left out.
- `style.reference_brief {path?, frames?, overwrite?}` (M84): measures a style reference into `.factoria/references/<name>-<hash>/`:
  a contact sheet (a video's frames sampled evenly, with their times), the palette, the value range, the cut rhythm of a
  video (count, per minute, median shot) and a short summary written from the numbers. The artist and art critic prompts
  list each reference with its authority and that summary, or say how to make it.

## 0.49.0

Tests that read like a play session (M83): `play.to_test` turns a recorded session into a `factoria:test` file that replays it headless, with one step per input, a `game.settle` after each and the state it reached checked with `game.expectSeen`; it stops at the first step that never settles and names it. `game.settle` waits until the game is still (no tweens, no changing state) instead of a guessed frame count, `game.observe` captures what a step saw with a picture when it fails, `ui.state {within}` lists one widget and the widgets under it, and `ui.state` and `game.state` say whether the list is `complete`.

- **A session becomes a test (M83).** `play.to_test {session | input, out?, keys?, overwrite?}` (MCP `play_to_test`) replays a recorded session headless and writes a `factoria:test` file: one step per click, tap, key or action press (`game.click("<id>")` when a widget was hit, by position otherwise), each followed by `game.settle` and a `game.expectSeen` of the scene, the errors, the widgets that changed and the `game.state` keys asked for. A step that could not be observed completely stays in the test as a `throw` that names the step and how to fix it, and is counted in `incomplete`; the run stops there (`stoppedAt`), honours cancellation, writes `game.expectErrors` for errors the replay logged, and says that the time between inputs is not reproduced. docs/DEBUGGING.md, "From a session to a test".
- **`game.settle`, `game.observe`, `game.expectSeen` (M83).** Tests wait until the game is still instead of guessing a frame count (`game.settle({ timeoutMs })` counts engine time and names what kept moving on a timeout), read what the game shows (`game.observe`: widgets, chosen `game.state` keys, errors, with `complete` / `missing`) and assert it (`game.expectSeen`, only the fields given, a screenshot saved on failure). A tween that repeats forever does not hold settle back.
- `ui.state {within}` lists only one widget and the widgets under it; `ui.state` and `game.state` results gain `complete` (false when something was cut or could not be listed, so a test never reads it as "not there").
- `game.state {entities}` with an item that is not a string is an error naming `/entities/<i>` (it was skipped); `ui.state {within}` in a scene with no widgets says so; `ui.state`'s `complete` is always true today; `game.settle` ignores a finite tween while the game is paused.
