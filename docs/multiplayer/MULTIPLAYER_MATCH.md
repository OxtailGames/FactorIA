# Games that run the same on every machine

[Back to multiplayer](../MULTIPLAYER.md)

`net.host({ mode: "rollback" })` or `"lockstep"` changes what travels. There is no server's world to copy: **every
machine runs the whole game** from the same scene and the same random seed, and sends only what its player presses.
A game written for two at one keyboard, with `input.player(n)`, plays like this with no change. The example
`push-duel` (`examples.get`) is one.

| Mode | A player's own input | For | What it costs |
|---|---|---|---|
| `"replicate"` (default) | after a round trip, or at once with `predict` | most games | what moves, in bytes |
| `"rollback"` | after `inputDelay` steps (2) | fighting, sports, action for 2 to 4 | steps run again when a guess was wrong |
| `"lockstep"` | after the trip to the others | strategy, hundreds of units, few commands | waiting for the slowest |

```js
net.host({ mode: "rollback", players: 2, address: "*" });    // or { relay: "wss://..." }
net.join("203.0.113.7:7777");                                // as in any session
```

`players` is 2 to 4, one each machine. The match starts when all of them are connected: every machine loads the host's
scene from its beginning. `Networked` components do nothing in these modes. A client with another engine version, other
scripts or data (every script, `.json`, `.tmj`, `.tsj` and `.csv` the game can load: not the tests, `tools/`,
`replays/`, recorded inputs, `scripts/autoplay.js`, the feedback and performance budget files; of `factoria.json`, all
but its export, network and editor settings), other components or another fixed step is refused with the reason. An
exported build carries the hash of the folder it was made from, so it joins the project that is open in the editor.

## In the scripts

- **Who presses.** `input.player(n)` reads player `n` on every machine (the host is 0; `net.localPeer` is yours).
  Every key, pad and finger of a machine is its player's, whatever device or scheme `use` gave it. `input.down(...)`
  without a player is true when anybody presses; the pointer, its position and its mouse buttons, is player 0's, so
  the widgets of a match answer to the host's clicks and touches (another player's reach the game as a command).
- **What only this machine knows** (a click on a menu, a drag) becomes the game's as a command:

```js fragment
game.on("netSample", () => {                      // on this machine only, when it reads its input
  if (input.mouse.pressed) net.command("move", { to: camera.screenToWorld(input.mouse.position) });
});
game.on("netCommand", ({ player, name, args }) => this.order(player, args));   // everywhere, the same step
```

  A command has a name (64 bytes) and JSON arguments (1024 bytes), four per step and machine. Check them: they come
  from another player. With no session a command is raised at once, so the same code plays alone.
- **What runs outside the steps** runs on one machine: `netSample`, `netLagging`, `netDesync`, the handlers of
  `suspend`, `blur`, `focus`, Back and gamepads, and the answers of stores and promises they wait for. There, change
  settings (bindings, the cursor, sound) or entities tagged `local`, and send anything else with `net.command`; the log
  warns once when such a handler adds or changes entities during a match (a value assigned to a field is not seen). A
  rebind made by a button's handler happens on every machine, since every machine sees the host's press: there, do it
  only if `net.localPeer` is the player it is for.
- **Events.** `netStart ({ player })` in the first step and `netLeft ({ peer })` when a player is gone (its input reads
  nothing from then on) happen on every machine in the same step. `netLagging ({ player })` (the match waits for one)
  and `netDesync ({ reason })` happen on this machine only, as `netSample` does: show them, do not change the world,
  and do not let `netStart`'s `player` (different on each machine) change it either. `net.call` runs on every machine by
  itself, so it is made from inside a step.
- **Scene changes** happen at the same step everywhere, without `async`.
- `net.info().match` has `player`, `step`, `confirmed`, `inputDelay`, `rollbacks`, `stalls` and the costs in ms.

## Rules of a script that runs on every machine

A step computes **only** from the scene, the entities' fields, what the scripts keep in memory, the input and
`Math.random` (or `rng`). One machine computing something else is a desync.

- No clock of the machine: `Date.now()`, `new Date()`, `performance.now()` and `game.today()` throw inside a step.
  Count `time.elapsed` or the `dt` of `onFixedUpdate`. `time.scale` is 1 when the match starts, what a step sets it to
  is the same everywhere, and a machine that goes to the background does not stop the match's clock.
- Inside a step every machine has **one screen**: `screen.size` is the project's `display` size, with no safe area, at
  `ui.textScale` 1 and the project's `ui.scale`; the language is the project's default one (write visible text with
  `textKey`, which each machine draws in its own, not with `i18n.t` kept in a field); `game.device` reads as in a
  headless run, `game.accessibility` its defaults and `i18n.systemLanguages` is empty. The host still draws for its
  own window, and its press on a button it draws is a press on that button in the step; a pointer anywhere else is
  where it is relative to the middle of the screen. A setting a step changes (`ui.textScale = 2` in a button's handler)
  is applied on every machine.
- What the graphics preset lowers is only drawn: a `Crowd` has all its agents on every machine.
- Nothing else of one machine may move the game: `storage`, `game.graphics.preset()`, `game.platform`, the window, what
  is loaded so far. Music and sound are each machine's own: `music.status()`, `isPlaying` and the events of a sound that
  ended or a beat differ, so use them to draw and to play. In a step, `music.playStinger` with nothing playing yet does
  nothing, `music.goToSection` on a song that has not started leaves `startSection` as it is, and a section the song
  does not have is logged, not thrown. A `LipSync` with a `source` follows the machine's sound and what it writes is
  part of the match's state: use one without a `source` in a match.
- No answer that arrives when it arrives: a promise or `await` on the network, `fetch`, WebSocket, an async scene load.
- Do not order by entity handle, and do not keep game state outside the world and the scripts' own objects.

`factoria call net.sync_test '{"steps": 900}'` checks it on one machine: it runs the scene with random input, takes
every step back and runs it again, and runs the whole thing twice. It names the first step, entity, component and field
that differ, and fails on any script error. Run it from the command line after a change of the game's rules (it runs
the game itself, so a test or a JS tool cannot call it). It loads the scene that was running again when it ends, and
is refused while the world has changes its scene file does not hold (`scene.reload` first, or `scene.save` to keep them).

## Rollback

The game does not wait for the others: it guesses that they keep holding what they held (with no new press). When an
input turns out different, the game goes back to before that step, takes the right one and plays up to the present
within the same frame. Sounds and effects of steps played again are not started twice, and `restored` is not raised.

- `inputDelay` (0 to 8 steps, default 2): the more delay, the fewer and shorter corrections.
- `maxRollback` (1 to 16, default 8): how far it guesses. Past that the game waits.
- A machine that runs ahead of the others skips a step now and then, so that nobody is always the one corrected.
- A correction has to fit in a frame: a snapshot, a restore and up to `maxRollback` steps. The log says once which part
  does not. In a game of more than 1500 entities a snapshot is taken every fourth step.

On an Apple M5 laptop (a build with assertions, `-O1`): with 2 500 entities a snapshot and a restore take about 0.4 ms
each and seven steps played again about 7 ms. The example duel takes 0.2 ms and 1 ms.

## Lockstep

A step runs when every player's input for it is here, so nothing is ever guessed or taken back: the cost does not grow
with the size of the game. The delay grows by itself to the slowest trip (up to 30 steps) and shrinks again.

## When the machines differ

Every 30 steps the machines compare a hash of the state (about 1.3 ms with 2 500 entities). A difference is reported
with the step, the entity, the component and the field, `netDesync` is raised and the match ends
(`desync: "continue"` goes on).

## Players that stop answering

The match waits and tells the others (`netLagging`). After 10 seconds the player is dropped: `netLeft` on every
machine at the same step, and the rest play on. A client that lost its connection and finds it again within that time
takes the match up where it was; one that was restarted can only watch. **The host** cannot be replaced: its leaving
ends the match.

## Spectators and replays

```js
net.join(address, { spectate: true, delay: 5 });   // 5 seconds behind
```

A spectator joins at any time, on top of `players` (8 at most). It is sent the inputs since the start, runs the game
from its beginning, fast until it has caught up, and takes no part in it. `spectatorDelay` in `net.host` keeps every
spectator at least that many seconds behind, so that a player cannot learn from one what the others do.

`factoria call net.replay_save` writes the match so far as an input replay, with every player, which
`factoria run --headless --input <file>` plays to the same state. It is only inputs: it needs the engine version and the
scripts and data that recorded it (saving the replay inside the project changes neither). A machine that only watches, a
spectator or a replay, writes no storage, achievements or scores of its player.

## Limits of these modes

- Only for games that keep the rules above. Physics, timers, tweens and the random generator do; what a script reads
  from its machine does not.
- The hash compares the entities and their components, not what scripts keep in their own memory: such a difference is
  named when it reaches a component.
- Across systems (Windows, macOS, Linux, ARM and x86) the engine compiles its simulation for the same results and a
  test compares a short match on each; a long game of yours is only proved by playing it on both.
- A match keeps 32 MB of inputs for spectators and replays (hours); past that it cannot be watched or saved.
