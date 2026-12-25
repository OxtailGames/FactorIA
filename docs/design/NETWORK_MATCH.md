# Rollback and lockstep: design and messages

The modes where every machine runs the whole game. Using them: [docs/MULTIPLAYER.md](../MULTIPLAYER.md#games-that-run-the-same-on-every-machine).
The session they are part of (links, lobby, reconnection): [NETWORK_REPLICATION.md](NETWORK_REPLICATION.md).

## Where the code is

| File | What |
|---|---|
| `engine/runtime/src/net_match.{h,cpp}` | `NetMatch`: the start, the steps of a frame, going back, inputs on the wire, a player that lags or leaves |
| `engine/runtime/src/net_match_feed.cpp` | the log of inputs, spectators, replay files |
| `engine/runtime/src/net_desync.cpp` | comparing states and naming a difference |
| `engine/runtime/src/net_sync_test.cpp` | `net.sync_test` |
| `engine/runtime/src/engine.cpp` | `Engine::Impl::match_step` |
| `engine/runtime/include/fa/runtime/replication.h` | `SessionMode`, `MatchOptions`, `command`, `sync_test`, `match_replay`, `play` |

The engine asks the hooks for `match_steps` in place of a frame's fixed steps. A match step is the fixed step plus what a
frame does besides drawing (UI, events, `onUpdate`, audio), each with the fixed time, so that nothing of the game depends
on how many frames a machine draws. Cameras are refreshed at the design size before it, and the camera effects do not
read the accessibility settings of the machine.

## Start

The session is an ordinary one (`Welcome` carries the mode). Before joining, a client's engine version, data hash
(`project_data_hash`: every script and data file the game can load, CR removed, and `factoria.json` without `export`,
`network` and `editor`; tool files and replays are left out, the latter by content; a pack carries the hash of the folder
it was made from in `.factoria-data-hash`), component schema and fixed step are compared with the host's. When `players - 1` clients are in, the host
sends `Start` (seed, players, delay, window, the player's number) and every machine, the host included, resets the script
modules, asks the world for canonical entity slots, loads the current scene from its file, with `time.scale` 1, and
reseeds the random generator.

Canonical slots: every slot, free or new, starts the match at the generation the `Start` message carries, a number from
2^19 to 2^20 that a host moves on by 1024 for each match. Two machines with other histories give equal handles, a handle
of before the match names nothing of it, and a handle stays exact as one JavaScript number.

Inputs go through the host. A mesh would save one hop and need every pair to reach each other, which home routers and
relays do not give; with 2 to 4 players the host's upload is small.

## One screen for every machine

A step, the scene load that starts the match and a change of scene run inside `Engine::Impl::MatchView`
(`match_view.cpp`): design size = the project's, no safe area, text scale 1, the project's `ui.scale` and default
language, the engine's own text measurer, no renderer behind the script API, and `set_in_match_step` for the guards. The
window keeps drawing its own layout; `to_match_space` moves the sampled pointers from it to the view's (the same widget
under them, else the same offset from the middle). The preset's cap of agents in a Crowd is
lifted while a match runs; what it caps of the drawing stays. Stingers with nothing playing are left out.

## Inputs

A `MatchFrame` is a player's `InputState` (every device of its machine, per action) and its commands. Frames travel
unreliably: each message repeats everything the other end has not acknowledged, encoded as differences. The message also
carries the sender's step (time sync), a time stamp echoed for the round trip, and how much of each player it has.
The delay is applied by the sender: a sample taken at step `s` is the frame of step `s + delay`.

## Rollback

A frame not yet here is guessed: the last one known, with its edges and commands cleared. Snapshots are the engine's
(`Engine::capture` / `restore`, in memory), taken before a step: every step, every fourth above 1500 entities (by size,
not by time, so that machines behave alike), and every 30 steps for checkpoints. When a frame differs from the guess,
the engine restores the snapshot at or before it and runs the steps again inside `Resimulation` (nothing leaves the
game). Audio keeps the one-shots of each step (`mark_step`, `redo_from`): one started again is not heard twice, one not
started again is faded out. A game that cannot be captured waits as lockstep does, and says why once.

A scene change asked by a step is held until every input before it is here, so it is never taken back.

Time sync: only clients move. A client more than 1.5 steps ahead of where it estimates the host is skips one step, more
than 1.5 behind adds one, at most once in 8 frames.

## Lockstep

The window is 0: a step runs when all its frames are here. The delay follows the slowest trip (the host tells each
client the slowest of the others), one step a second, between `inputDelay` and 30.

## Desyncs

Every 30 steps each machine takes `world_state_hash` (without runtime-only fields, portable across systems), and a
client sends it when the step is confirmed. On a difference the host sends that peer its per-entity hashes
(`DesyncAsk`); the peer finds the first entity that differs, restores its snapshot of that step for a moment, and sends
the entity's JSON (`DesyncDump`); the host does the same with its own and names the first component and field
(`DesyncResult` to everybody). Without an answer in time the step alone is reported. What scripts keep in memory is not
hashed: it shows once it reaches a component.

## The sync test

`net.sync_test` drives a `NetMatch` with every player local and no session (`SyncDriver`). Two checks, because they find
different things:

1. Each step is taken back and run again, as a rollback does it. Finds what a snapshot does not hold or a step reads
   from outside: state in a module outside the snapshot, the clock, an answer that arrives later.
2. The whole run is made again from the start, with the storage the first one left. Finds what is kept between runs or
   differs between two processes' worth of history: module caches, storage that moves the game, async loads.

A third run is made only on a difference of the second, to have the values to compare. Storage is in memory for the
test, and the scene that was loaded is loaded again afterwards, with the input settings, the language and the UI
scales as they were; a world with changes its file does not hold is refused before anything runs. The errors already
logged are forgotten first, so that one seen before fails the test too.

The clock guard (`factoria.js`) is the same in a match and in the test: inside a step `Date.now()`, `new Date()`,
`performance.now()` and `game.today()` throw, naming what to use.

## Spectators and replays

The host writes a log: per step, who leaves at it, the state's hash when it is a compared one, and every player's frame
as a difference from the previous. It holds confirmed steps only, up to 32 MiB. It serves three things:

- **Spectators.** A client that joins with `spectate` is sent `Joined`, then `Watch` (seed and options) and the log in
  `Feed` messages with at most 64 KiB unacknowledged, held back by its delay. It runs the steps from the start, up to 30
  a frame and silent while it is behind, and checks the hashes. 8 at most, on top of the players.
- **Replay files.** `net.replay_save` writes the log, with the scene, seed, options, actions, engine version and data
  hash, as the `match` of an input replay. `Replication::play` checks them and runs it as a spectator with no host.
- **Host migration**, not written. `NetMatch::handover()` says what a new host would need: the options with the seed,
  the steps each machine has settled (the new host starts from the lowest), who is in, and the log.

## Players that stop, leave and come back

The host drops a player that held the match for `dropSeconds` (10) or has not taken the others' inputs for 1200 steps: `Drop(player, step)` to
the others, whose frames from that step are neutral, and `netLeft` at that step. A lost connection is kept like a
replicating session's (`net_resume`): the match waits, and the client that returns goes on from its own state. A client
that was restarted has none, and can only watch. A spectator does not reconnect by itself.

## Messages

`Msg::Match` (client to host) and `Msg::MatchData` (host to client), then one byte:

| Sub | From | What |
|---|---|---|
| `Start` | host | seed, players, delay, window, your number |
| `Inputs` | both | frames and acknowledgements (unreliable) |
| `Drop` | host | a player and the step it is gone from |
| `Hash` | client | the state's hash before a step |
| `DesyncAsk`, `DesyncDump`, `DesyncResult` | | naming a difference |
| `Watch`, `Feed`, `FeedAck` | | the log to a spectator |

Every count and length is bounded before anything is allocated; a player that sends what cannot be read is dropped. The
`net_session` fuzz target covers these messages and the records of a replay.

## Tests

`engine/runtime/tests/net_match_tests.cpp`: both modes over links with up to 200 ms and 20 % loss with equal hashes, a
planted difference named by field, late spectators, 200 units, the `push-duel` example, machines that differ in window, text size,
language, preset and history, and the hash of a short match
committed so that the CI machines of every system compare it. Hostile messages are the fuzz target's.
