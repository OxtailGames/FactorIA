# Network prediction and judging hits in the past

The part of a session that runs per step (what a session is and what travels: [NETWORK_REPLICATION.md](NETWORK_REPLICATION.md);
what a game author reads: [Multiplayer](../MULTIPLAYER.md)). Three things, each asked for with a field of `Networked` or
needed by one: the input of each peer on the server, the client running its own entities ahead (`predict`) and the
server judging a player's queries at the time that player saw (`rewindHits`).

## Where the code is

| Path | What |
|---|---|
| `engine/platform/include/fa/platform/input_state.h` | `InputState`: what a game reads of the devices in one fixed step; a *framed* `Input` answers from one |
| `engine/runtime/include/fa/runtime/entity_input.h` | `EntityInputs`: which `Input` the C++ components of an entity read |
| `engine/runtime/src/net_input.{h,cpp}` | a frame on the wire, the server's jitter buffer, the client's clock |
| `engine/runtime/src/net_history.{h,cpp}` | `FrameHistory`: the last frames, restored and played again. It knows nothing of sessions |
| `engine/runtime/src/resimulation.h` | what is off while steps are played again (also `game.rewind`) |
| `engine/runtime/src/net_predict.{h,cpp}` | the per step work of both ends and the client's corrections |
| `engine/runtime/src/net_hits.{h,cpp}` | `HitHistory` and `Replication::past_begin/past_end` |

Without `predict` a client keeps no history and takes no snapshot. It does send its input, one small message per step,
once it owns an entity: that is what `input` answers with on the server. A server records poses only of entities with
`rewindHits`.

## Input

One place decides which devices an entity reads: `Replication::input_for(entity)`. While a behaviour of an entity with
`owner` P runs (every callback, and the timers and tweens it started), `input.*` answers with P's frame on the server
and with the local devices on P's machine; the C++ components that read actions (character, vehicles, follow camera)
ask `EntityInputs::of(entity)`, which is the same answer. An entity with no owner reads the server's devices. Code after
an `await` reads this machine's devices: there is no behaviour on the stack to tell whose it is.

- **A frame** has the actions, keys, mouse buttons, pointer (in the game's units) and touches of one fixed step. It is
  bit-packed against the previous frame; one that only loses its edges takes one bit. The receiver bounds every count
  and value. Gamepads travel as the actions they are bound to, not as raw readings; rumble, rebinding and
  `input.lastDevice` stay local.
- **The wire.** One `Input` message per client step (unreliable): a hash of the action names, the number of the first
  frame, and every frame the server has not acknowledged, at most 32. A loss costs nothing while one of the next 32
  arrives. A client whose action list differs from the server's is ignored, with a warning.
- **The server's buffer.** Each step takes one frame per peer. It starts with one frame waiting. A missing frame repeats
  the last one with its edges cleared (`underruns`); the presses of a frame that came after its step are given to the
  next one. However much a client sends, a step takes one: what piles up beyond 32 frames is left out, so sending faster
  moves nothing faster.
- **The clock.** `InputAck` says how many frames waited. A client that starves adds up to 8 steps at once; one whose
  frames waited more than 4 steps for a whole window of 30 acknowledgements leaves one out. A step's length never
  changes.

## History

`FrameHistory` keeps what is needed to take the game back and play it again: an `EngineSnapshot` every 4 steps (the
one of [rewind](../REWIND.md), without its refusals for the user) and per frame the input, `dt` and, for its owner,
whatever else happened to the game in that frame. Network prediction keeps the client's session state as it was and
every message the frame handled, and hands them over again in the same order when the frame is replayed: states,
spawns, despawns, owner changes and calls come out the same, and so do the entity handles.

While a frame is replayed, sound, speech, rumble, saved data, messages and logs are off (`Resimulation`), so a
predicted effect is heard once. A script's `net.call` is not sent twice.

A streamed world cannot be restored, so `predict` does nothing in one (one warning).

## Prediction

The client runs a predicted entity with its own scripts and physics. After each step it encodes the entity's replicated
fields and velocity, as the server does. The server's `InputAck` names the input it used (which numbers the client's
step) and carries the same encoding for the peer's predicted entities: every field, not a delta.

- Equal within 1.5 times the field's precision (velocity: 2 px/s and 3 deg/s in 2D, 0.05 m/s and 0.5 rad/s in 3D):
  nothing happens.
- Different: at the start of the next frame the game goes back to the snapshot before that step, the server's values
  are written after it and the frames up to now are played again.
- Older than 0.5 s, not in the history, or just after a correction that took more than 100 ms: no replay, the server's
  values are written as they are (`snapped`).

What is drawn does not jump: the difference between where the entity was drawn and where the simulation now has it is
kept as an offset of the drawn position (never of the simulation), halves in about 70 ms, and is dropped at once when it
is over 2 m (twice `pixelsPerMeter` for a 2D entity: one with no 3D body, collider or mesh that has a sprite or a 2D
body or collider, or else seen by an orthographic camera). The camera follows the simulation.

**Spawns.** A behaviour of a predicted entity that spawns a prefab with `Networked.predict` (a bullet) makes a
provisional entity, keyed by step, order and spawner. The server, running the same behaviour with the same input,
sends the key of what it spawned before the spawn itself, and the client's entity becomes that one. One not confirmed
within 90 acknowledged steps is destroyed in silence.

**Interpolated against predicted.** Bodies the client does not predict are kinematic for it (the component's C++ member `remote`): a
predicted body pushes against them and they do not give way until the server says they moved.

## Judging hits

Each server step `HitHistory` keeps the world matrix of every enabled collider of the entities with `rewindHits` and of
their children (up to a child with its own `Networked`), for the last 0.4 s.

A client tells, with each input frame, the server time it was drawing the others at (in eighths of a tick). When a
behaviour of an entity owned by that peer makes a raycast, shape cast or overlap on the server, the recorded poses at
that time, between two ticks in proportion, are handed to `Physics::set_query_past` for the length of that one query.
No body moves: the query leaves those entities out of the broad phase and asks each of their colliders at its old pose
on its own, so contacts, sleeping and the state hash are as before.

The time is clamped: at most the round trip the server measured, twice its variation, the send interval, the frames
waiting in the peer's buffer and 6 ticks of margin behind the present. A client cannot claim more.

What it covers and what it does not:

- Only queries made by behaviours (and `net.call` handlers) of the peer's entities. The `physics.raycast` command,
  contacts, joints and character controllers see the present.
- The shooter's own entities are seen where they are now, as its machine draws them.
- An entity destroyed since is gone; one with no record at that time is where it is now.
- `overlapBox2d` and the 3D box cast stay axis-aligned.
- A mesh, hull or heightfield collider is asked by every query; the others only when the query passes near them.

## What it costs

- A client that predicts takes a snapshot every 4 steps and keeps 0.5 s of them. In the runtime tests' small scene a
  capture and a restore take under 0.1 ms each (Debug `-O1`), a correction of about 10 steps about 1 ms, and the history
  reaches about 40 MB, nearly all of it script heap. There is no byte cap: it grows with the world.
- A correction replays the whole game, not only the predicted entity: in a large scene it costs that scene's steps.
- A peer's input is a few bytes per step when nothing changes.
- Measured once with the in-memory transport at 150 ms round trip (Apple M5, Debug `-O1`): a correction of 15 steps took
  about 1 ms in a scene of a few entities and 16 ms with 2500 sprites added; a server with 100 players, each in its own
  peer and running a script that moves it, took 2.5 ms a step.
