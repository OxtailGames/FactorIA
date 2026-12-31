# Going back in a running game (snapshots and rewind)

The engine can keep the running game as it is and take it back there later: to try a jump again, to give the player a
"turn back time" move, or to look again at the step where something went wrong. This is not a save game (`storage` is
for that): it lives in memory while the scene runs.

Two ways, which work together:

- **Snapshots by name.** `play.snapshot` keeps this moment, `play.restore` comes back to it. Nothing to configure.
- **Rewind.** With `runtime.rewind` in `factoria.json` the engine keeps the last seconds, so the game can go back to
  any of their steps without having asked first.

## From the CLI, the editor and MCP

| Command | What it does |
|---|---|
| `play.snapshot {name}` | Keeps the game now. The answer has `step`, `time`, `bytes` and `issues` (below). At most 32 names. |
| `play.restore {name}` | Back to that snapshot. |
| `play.restore {secondsAgo}` or `{step}` | Back to any step the rewind still reaches. Needs `runtime.rewind`, or the past the editor keeps while playing. |
| `play.snapshots` | The names kept, and how far back the rewind goes (`oldestStep`, `reachSeconds`, `bytes` of the ring; each name has its own `bytes`). |
| `play.rename {name, to}` | Gives a snapshot another name. |
| `play.forget {name}` or `{all: true}` | Drops snapshots. |

With `keepLater: true`, `play.restore` only looks: the game as it was before the call is kept, so a later call can go
forward again (with `step`, up to `latestStep` of `play.snapshots`) until the game runs, which goes on from the moment
shown.

A name kept before the game went back to an earlier step and went on from there stays usable, and is marked
`otherRun`: it holds a run of events that the game as it is now never had.

They work the same in a live preview and headless (`factoria run --headless`, `serve`, MCP, tests).

## In the editor

While you play, the toolbar has a time bar: drag it to take the game back, keep and name moments, F8 for one step back.
When Play fills the window, the bar is under Pause and Stop while the game is paused.
The editor keeps the last 10 seconds for it, without `runtime.rewind` and without touching `factoria.json`. See
[EDITOR_REVIEW.md](editor/EDITOR_REVIEW.md#going-back-while-you-play).

## From a script

```js
import { Behaviour, game, input } from "factoria";

export default class Player extends Behaviour {
  static keepOnRestore = ["tries"];   // these fields are not taken back

  onStart() {
    this.tries = 0;
    game.on("restored", ({ step }) => console.log("back at step", step, "try", this.tries));
  }

  onUpdate() {
    if (input.pressed("mark")) game.snapshot("mark");
    if (input.pressed("again")) { this.tries++; game.restore("mark"); }
  }
}
```

`game.snapshot(name)`, `game.restore(name)` and `game.rewind(seconds)` return nothing. **They happen at the end of the
frame**, after the last line of the frame has run: the code that asked cannot be the code that sees the result, since a
restore replaces the stack it would return to. To know that the game came back:

- `game.on("restored", ({ step, time, name }) => ...)` runs at the next frame, in the game as it was. `name` is there
  for a snapshot by name.
- `static keepOnRestore = ["field", ...]` on a behaviour names the fields a restore leaves as they are now: the number
  of rewinds left, the number of tries, the best distance so far. They hold plain data (numbers, strings, booleans,
  arrays, objects). An entity that did not exist at the point the game returns to is gone, and its fields with it.

A name that does not exist throws at the call. A refusal that only shows at the end of the frame is an error in the log
and the game goes on as it was.

A turn-back-time move:

```js
export default class Hero extends Behaviour {
  static keepOnRestore = ["rewinds"];
  onStart() { this.rewinds = 3; }
  onUpdate() {
    if (input.pressed("rewind") && this.rewinds > 0) { this.rewinds--; game.rewind(2); }
  }
}
```

## Rewind: keeping the last seconds

```json
{ "runtime": { "rewind": { "seconds": 10, "every": 30, "memoryMB": 128 } } }
```

| Key | Default | Meaning |
|---|---|---|
| `seconds` | 0 | How far back the game can return, in game seconds. 0: nothing is kept (snapshots by name still work). |
| `every` | 30 | A capture every this many fixed steps. Fewer makes going back faster and takes more memory. |
| `memoryMB` | 128 | The most the ring takes. When it is full the oldest go first, so it reaches less than `seconds`. |

`bytes`, and with it `memoryMB`, leaves out the text kept by component fields, the input, the UI and the scene's
properties, so a capture can take somewhat more. One capture larger than `memoryMB` is kept anyway.

The engine keeps a capture every `every` steps and the input of every frame between them. Going back restores the
nearest capture before the step and runs the frames again with the recorded input. Without `runtime.rewind` this costs
nothing.

A replayed frame repeats nothing that leaves the game: no log lines or script errors already shown (an error that only
the replay raises is logged), no one-shot sounds, no speech (`ui.speak`), no rumble, no requests (`platform`,
`http.fetch`, WebSocket messages, `storage` writes: the scripts get the recorded answers). `fa.call` of a command that
reaches outside the game (`platform.*`, or one that writes a file) is not run again and answers what it answered; the
others are part of the step and run again.

The sound goes on in real time, so a replayed step reads what the first run read from `audio.play` (the voice id),
`audio.setVoiceVolume` (whether the voice still played), `audio.activeVoices` and `onEnded`. A sound that ended after
the point the game returns to calls its `onEnded` again, once. A very long record of these answers drops its oldest, and
those steps read the sound as it is now. After the restore the loops that should be playing play, and the others stop.

`play.restore` by name empties the ring (what it held led to another game). Going back by step drops what came after.
With `keepLater` neither happens until the game runs again.

## What it costs

Measured in a Release build on an Apple M5 (other machines differ):

| Scene | Capture | Restore | Restore + 8 steps | One capture takes |
|---|---|---|---|---|
| 18 entities, 16 bodies, a script | 0.15 ms | 0.15 ms | 0.3 ms | 4 MB |
| 2,500 entities, 500 bodies, a crowd of 500, 50,000 script objects | 1.2 to 2.3 ms | 1.3 to 2.3 ms | 10 to 15 ms | 16 MB |

The script heap is most of a small capture. With the defaults (a capture every half second at 60 Hz, 128 MB) the small
scene keeps its 10 seconds in about 80 MB, and the large one reaches about 4 seconds: lower `seconds`, raise `every` or
raise `memoryMB`.

## Timers and tweens on the fixed clock

By default `this.every`, `this.after`, `this.wait` and tweens advance once per frame, so the step at which a timer fires
depends on the frame rate. Going back with the recorded input still repeats it (the frames are recorded too). A game that
must play the same on any machine from the same input sets:

```json
{ "runtime": { "scriptClock": "fixed" } }
```

With `"fixed"` they advance in the fixed step, before `onFixedUpdate`. Changing it changes when timers fire, so decide
it early.

## What goes back and what does not

**Goes back:** entities and components, physics (bodies, contacts, joints, ragdolls, vehicles, buoyancy), script
variables, closures, timers, tweens, promises and `wait()`, `rng`, the engine clock, particles, crowds, spline
followers, tile rules, the input, the focus and press of the UI, the looping sounds that scripts and `AudioSource`s
play. A loop that had stopped starts again from its beginning, at its place and with its filter.

**Does not go back:**

- what `storage` saved, and what was sent, bought or unlocked outside the game;
- one-shot sounds, the position of adaptive music, bus volumes and mix snapshots (and what a script reads of them);
- the loops of the weather and of vehicles are not kept: they follow the world as it is after the restore;
- the player's settings: language, graphics, volume;
- skid marks and splashes on the ground, what video players and live microphones are doing;
- a plugin's own state;
- a change made from outside (the console, an editor, a command) between two captures of the rewind: going back to a
  step before the next capture replays the game without it.

`play.snapshot` answers with `issues`: the lines of the loaded scripts that a replay would not repeat (reading
`Date.now()`, `new Date()` or `performance.now()`), each with its fix. Count time with `time.elapsed` or the `dt` of
`onFixedUpdate`.

## When it is refused

A restore happens whole or changes nothing. It is refused, with the reason:

- after a scene change (snapshots are dropped, and the rewind starts again). A game with several scenes marks points in
  the one that is running;
- after a script or a tool was hot reloaded: the captures are of the old code. The snapshots and the past are dropped
  at the reload (`reloads` in `play.snapshots` counts it); a game that was being looked at in its past goes on from the
  moment shown;
- while a `tilemap.generate`, a `level.assemble` or an async `scene.load` runs;
- with a debugger attached;
- in a network session, for `play.snapshot`, `play.restore` and the script calls: the other machines cannot be put back
  with this one. The ring forgets its past when a session starts. A match in `"rollback"` mode takes its own steps
  back with snapshots of its own, on every machine alike, without `restored`
  ([games that run the same on every machine](multiplayer/MULTIPLAYER_MATCH.md));
- inside a `factoria test`: the test is a script on the stack while it steps the game, and a restore would replace it.
  A game's rewind cannot be tested there; drive it with the `play.*` commands (MCP, `factoria serve`);
- in a scene with an enabled `StreamedWorld`;
- on the web and on phones without `runtime.rewind` in `factoria.json`: the scripts must know before they start. For
  snapshots by name only, write `"runtime": { "rewind": {} }`.

A restore while input is being recorded stops the recording, and the log says so.

## The C++ API

`Engine::capture(EngineSnapshot&)`, `Engine::restore(const EngineSnapshot&, RestoreOptions)` and
`Engine::simulate_step()` (`fa/runtime/engine.h`, `fa/runtime/snapshot.h`). A capture into an image that was used before
reuses its memory.
