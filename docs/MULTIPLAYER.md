# Multiplayer: one game for a server and its players

One engine, the **server**, runs the game and owns the world. The others, its **clients**, load the same scene and are
told what the entities with a `Networked` component are doing. A player that hosts is a server that also plays; a game
with no session is its own server, so **one code base** plays alone, hosted, joined and on a
[dedicated server](EXPORTING.md#a-server-of-its-own). It runs over the engine's
[real-time connections](NETWORKING_REALTIME.md) (UDP, encrypted).

**What it does not have yet:** rollback for deterministic games, and lobbies or matchmaking (a player types an
address).

This page: [a first game](#a-first-game) | [the model](#the-model) | [what runs where](#what-runs-where) |
[your own character without delay](#your-own-character-without-delay) | [who judges a hit](#who-judges-a-hit) |
[remote calls](#remote-calls) | [the component](#the-networked-component) | [who gets what](#who-gets-what) |
[cheating](#cheating-what-the-server-must-judge) | [commands and C++](#commands-and-c) | [what it costs](#what-it-costs)
| [limits](#limits). The example `gem-scrum` (`examples.get`) is a whole game built this way.

## A first game

**1. Give the component to what moves or counts.** A player is a prefab the server spawns:

```json
{"format": "factoria.prefab/1", "entity": {"name": "Player", "tags": ["player"], "components": {
  "Transform": {},
  "Sprite": {"size": [28, 28]},
  "Script": {"path": "scripts/player.js"},
  "Networked": {"fields": ["Transform.position", "Script.score"], "relevance": "always"}
}}}
```

**2. Let the server make a player for each who joins** (`scripts/rules.js`, on an entity of the scene):

```js
import { Behaviour, game, net, world } from "factoria";

export default class Rules extends Behaviour {
  static runsOn = "server";   // a client's copy of this script never starts
  onStart() {
    if (!net.dedicated) this.seat(0);   // the player at this screen
    for (const peer of net.peers) this.seat(peer);   // those who joined before this scene
    game.on("netJoined", ({ peer }) => this.seat(peer));
  }
  seat(peer) {
    const player = world.spawnPrefab("prefabs/player.prefab.json");   // appears on every client
    if (peer !== 0) net.setOwner(player, peer);
  }
}
```

**3. The owner asks, the server does** (`scripts/player.js`, on every machine):

```js
import { Behaviour, input, net } from "factoria";

export default class Player extends Behaviour {
  static calls = { steer: { from: "owner", perSecond: 100 } };
  score = 0;   // listed in Networked.fields: the server's value reaches everyone
  dir = 0;
  sent = 0;
  onUpdate() {
    if (!this.isMine) return;
    const dir = Math.round(input.axis("move_left", "move_right"));
    if (dir !== this.sent) this.call("steer", { dir: (this.sent = dir) });
  }
  steer({ dir }) {   // runs on the server; check what arrives
    this.dir = Math.max(-1, Math.min(1, Number(dir) || 0));
  }
  onFixedUpdate(dt) {
    if (net.isServer) this.entity.transform.position.x += this.dir * 170 * dt;
  }
}
```

**4. Host and join**, from a script (a menu, a key):

```js
net.host({ address: "*" });                          // this player hosts and plays, port 7777
net.join("203.0.113.7:7777").catch((e) => console.warn(e.message));
net.leave();
```

**5. Try it with a bad network** before anyone else does: `net.simulate {"delayMs": 100, "jitterMs": 20, "loss": 0.05}`.
`net.info` says who has joined, what each entity costs and which scripts are narrowed with `runsOn`.

`net.host` listens on `127.0.0.1` only unless `address` says otherwise. The answer has `publicKey`: a client that
passes it as `serverKey` (`net.join(address, { serverKey })`) accepts no other server. The key is new at every start.

## The model

- **The server is right.** What a client changes in a replicated field is overwritten by what the server says, and the
  log says so once per field. A client asks for things with [remote calls](#remote-calls).
- **Both ends must match.** The game version (`factoria.json`), the fixed step, the components and fields of the two
  builds and the replicated entities of the scene are compared when a client connects. A difference refuses the client
  and says what differs. A client that was refused or lost the connection logs why, and `net.info` keeps the reason in
  `disconnected` until the next session. A server whose world was loaded from JSON rather than from a scene file refuses
  clients whose scene file differs from it, and says so: save it with `scene.save` and give the clients that file.
- **Joining.** The client loads the server's scene (its scripts start from the beginning), is sent the whole world it is
  interested in (over several packets if it is large), and only then counts as joined: the promise of `net.join`
  resolves with `{peer}`. A scene change on the server takes the clients along.
- **Leaving.** A client that leaves removes what the session spawned and switches back on what it had switched off for
  being out of interest; its scripts narrowed to the server start then. When the server closes the session or the
  connection drops, `netDisconnected` says why; a game that wants a clean start loads its scene again.
- **Hosting twice.** `net.host` on a server listens on one more port. It takes the same radius, peer, byte and send
  options as the first time; others are refused.
- **A client that stops taking data** is disconnected: when a message that must arrive cannot be queued for it any more,
  the server drops it and logs why.
- **Spawns.** An entity with `Networked` that appears on the server (`world.spawn`, `world.spawnPrefab`, `this.spawn`)
  is created on the clients from the same prefab with what differs from it; destroying it destroys it there. Scene
  entities are matched by their stable id. A client cannot spawn a `Networked` entity (the error says to call the
  server); what has no `Networked` (sparks, sounds, menus) each machine makes for itself.
- **Trees.** A part of a spawned prefab that has its own `Networked` travels with its tree. Moved out of it, or left
  behind by its root, it stands on its own from then on. An entity that is replicated by itself and hangs from another is
  not destroyed with it on a client: without that parent it stays where it was until the server says where it is. A client
  whose copy of a prefab has fewer parts than the server's leaves the session and says so.
- **Handles.** An entity the server destroyed is a dead handle on the client (`entity.alive` is false), as anywhere.
- **Smoothness.** A client moves what it does not own between the states it received, a little behind the server; the
  delay grows with jitter and with the space between packets. What it owns (and `"interpolate": false`) takes each state
  as it arrives. A [predicted](#your-own-character-without-delay) entity does not wait at all.
- **Physics.** On a client, the bodies of replicated entities do not move by themselves: they go where the server says,
  and still collide with the rest. The saved `RigidBody` is not changed. Predicted entities are the exception.
- **Random numbers are each machine's own.** `rng` (and `Math.random`, which is the same generator) is not kept in step
  between machines: each draws from its own, so two that draw differently get different numbers. What must be the same
  for everybody (a drop, a spawn point, a shuffle) the server draws and replicates or sends.
- **Loss costs a resend, nothing more.** The server remembers what each client has; after a lost packet it sends the
  newest value of what was in it.
- **What arrives names only files of the project.** A client does not open a prefab, run a script or load a texture,
  sound or scene whose path is absolute, has a drive letter, a URL scheme, a backslash or a `..`: the value is not used
  and the log says which. That holds for every asset and string field that arrives, except the text a player reads
  (`Text.text`, button and widget labels, tooltips, `keyArgs`). A string inside a JSON field (`Script.props`) may be a chat
  command (`/help`), a web address or any text: there only what reads as a file outside the project (`/etc/passwd`,
  `C:/a.txt`, `file://...`, `../a.png`) is refused. What the project's own prefab files say is always used. Script fields
  (`this.score`) are the script's own data and are not checked.

## What runs where

`net.role` is `"off"`, `"server"` or `"client"`. `net.isServer` is true on the server **and with no session**.
`this.isMine` (and `net.owns(entity)`) is true for what this machine controls: everything with no session, what nobody
owns on the server, what the server gave it on a client.

**Every script runs on every machine**, on a client's copies too, unless its class narrows it:

| `static runsOn` | `onStart`, `onUpdate`, `onFixedUpdate`, timers and the other per-frame hooks run |
|---|---|
| `"everywhere"` (default) | on every machine |
| `"server"` | on the server and in a game with no session |
| `"owner"` | on the machine whose `this.isMine` is true |

Remote calls, `Script.<field>` replication and the methods below do not depend on `runsOn`: they reach a behaviour whose
`onStart` has not run here (narrowed, disabled or inactive), so make what they use in the constructor or in fields. A script that runs everywhere guards what only
the server does with `if (!net.isServer) return;`.

| You want to | Where | How |
|---|---|---|
| Read a player's keys | the owner and the server | `input` in a behaviour of an entity a player owns is that player's on both |
| Move, damage, score, spawn, change the scene | the server | `net.isServer`, or `static runsOn = "server"` |
| Ask the server to do something | a client (or the server itself) | `this.call("fire", args)`, `net.call("vote", args)` |
| Tell every screen something happened | the server | `this.call("boom", args, { to: "all" })` |
| Keep a value the same everywhere | the server writes it | list it in `Networked.fields` |
| Draw, play sounds, particles, HUD | every machine | from the replicated state and the calls |

### What a script is told

| Told with | Runs on | When |
|---|---|---|
| `game.on("netJoined", ({ peer }) => ...)` | the server (for each client) and that client | the client has the whole world |
| `game.on("netLeft", ({ peer }))` | the server | a client left or was dropped |
| `game.on("netSpawn", ({ entity, owner }))` | a client | the server made it, or it came back into interest |
| `game.on("netDespawn", ({ entity, id, irrelevant }))` | a client | destroyed, or (`irrelevant`) too far to matter |
| `game.on("netOwner", ({ entity, owner }))` | server and clients | the owner changed |
| `game.on("netDisconnected", ({ reason }))` | a client | the session ended without `net.leave` |
| method `onSpawnRemote()` | a client | a spawned copy appeared; after its `onStart`, when it has run |
| method `onOwnerChanged(peer)` | server and clients | this entity's owner changed |
| method `onReplicated(fields)` | a client | once a step, with the names of the script fields that changed (not their first values) |

The new values of replicated script fields are in place before that step's scripts run.

`net.localPeer` is this machine's number (0 on the server), `net.peers` the peers connected, `net.joined` whether this
client has the world, `net.dedicated` whether this is a server with no player. On the server, `net.setOwner(entity,
peer)`, `net.setTeam(peer, team)` and `net.setView(point)` (a client passes its own view for spectating; the server keeps the
cells of a streamed world around it loaded, wherever the client says it is).

A session cannot follow a world that goes back: `game.snapshot` and `game.restore` throw while one runs.

## Your own character without delay

With the calls of [a first game](#a-first-game) a player sees itself move a round trip after the key: it asks, the
server moves, the state comes back. `"predict": true` in `Networked` removes the wait: the machine of the owner runs
that entity, scripts and physics, the moment the key is pressed, and the server's result corrects it where they differ.
The script has no netcode, it is written as for one player:

```json
"Networked": {"fields": ["Transform.position", "Script.pushX", "Script.pushY"], "predict": true}
```

```js fragment
onFixedUpdate(dt) {
  if (!net.isServer && !this.isMine) return;          // a client runs only what it owns
  const move = input.vector("move_left", "move_right", "move_down", "move_up");  // the owner's, on both machines
  const p = this.entity.transform.position;
  p.x += (move.x * 170 + this.pushX) * dt;
  p.y += (move.y * 170 + this.pushY) * dt;
  this.pushX *= 0.85;                                 // the server sets it when somebody shoves: replicated
  this.pushY *= 0.85;
}
```

Give the player to its peer with `net.setOwner`, and that is all. The client sends its input every step; while a
behaviour of an entity with `owner` P runs, `input.*` answers with P's input on the server and with the local one on
P's machine, and character, vehicle and follow camera components read the input of their entity's owner too.

| | On the server | On the owner's machine | On other clients |
|---|---|---|---|
| **Predicted** (`predict`, has an owner) | simulated from the owner's input | simulated at once, corrected by the server | interpolated |
| **Interpolated** (default) | simulated | drawn a little behind, from received states | the same |
| **Simulated on each machine** (no `Networked`) | its own | its own | its own |

What a correction is: each time the server says which input it has used, it also says what the replicated fields of the
predicted entities were after it. If this machine had the same (within the field's precision), nothing happens. If not,
the game goes back to that step, takes the server's values and plays the steps since again, without sound, rumble,
messages or saves a second time. What is drawn slides to the new place in about 0.1 s; farther than 2 m (in 2D, 2 m are
twice `physics.pixelsPerMeter`: 200 units by default) it jumps.

In the code of a predicted entity:

- **List in `Networked.fields` everything that decides how it moves** and that somebody else may change (a shove, a
  stun, stamina). What is missing corrects it on almost every step, and the log names the field.
- **Move in `onFixedUpdate`, and read presses there.** A step of the server is a step of the client; a frame is not.
  Timers and tweens tick per frame, so count steps for what decides replicated state.
- **What changes other entities is the server's** (damage, pickups, a new owner, a scene change): guard it with
  `if (net.isServer)`. The same goes for anything that must happen once.
- **No `this.call` to say what you pressed**: the server runs the same lines with the same input.
- **Random numbers differ** between the server and the client. They are fine for looks (a spark, a sound's pitch). A
  random number that changes a replicated field gets corrected every time: let the server draw it.
- **What the client does not predict is in the past** there (interpolated), and kinematic: a predicted body pushes
  against it and it does not give way until the server says so.
- **A bullet** spawned by a predicted behaviour appears at once if its prefab has `predict` too; the server's becomes
  the same entity. One the server does not make disappears, and one your script destroyed stays gone.
  `onReplicated` is not called for predicted entities.
- **Read input before an `await`.** After it nothing says whose entity the code is of: on a server with players joined,
  `input.*` there reads nothing and warns. Keep the value in a variable, or read it in `onFixedUpdate` or `onUpdate`.
- A predicted part of a tree needs its own `predict`. A streamed world cannot be predicted (the log says so).

Try it with `net.simulate {"delayMs": 100, "jitterMs": 30, "loss": 0.05}`. `net.info` on the client has `prediction`:
corrections, corrections in the last second, steps played again, the time of the last one and the memory of the history.
A game that plays well corrects rarely; corrections every second while nothing hits the player point at the rules above.

With a server more than about half a second away, or a machine that takes long to play the steps again, a correction is
not replayed (`snapped`): your character moves by the difference the server found, keeping what you did since. The
server's result is the same either way.

Prediction needs a copy of the scripts' memory and a few tens of MB of history. In `factoria.json`:

```json
"network": {"prediction": true, "predictionHistoryMB": 96}
```

- `prediction`: `false` turns it off everywhere. The web, Android and iOS copy the scripts' memory only with `true`; an
  export writes it for you when a scene or prefab has `"predict": true`. Set it yourself if only a script sets `predict`.
- `predictionHistoryMB`: the most the history may take, 1 to 1024. Default 128, or 48 on the web, Android and iOS.

Where prediction cannot work (those two, a script debugger, a streamed world, a history too small for the round trip),
the character follows the server like any other entity, the log says why once and `net.info` has it in
`prediction.reason`.

## Who judges a hit

A player aims at what it sees, and what it sees of the others is a little old. `"rewindHits": true` in the `Networked`
of what is aimed at makes the server judge it where the shooter saw it: it keeps the colliders of that entity and its
children (hitboxes, bones) for the last 0.4 s, and a raycast, shape cast or overlap made by a behaviour of another
player's entity looks at them as that player's machine drew them.

```js fragment
onFixedUpdate() {
  if (!input.pressed("fire")) return;
  const hit = physics.raycast(this.muzzle(), this.aim());   // the same line on both machines
  if (!net.isServer) return this.flash(hit);                // the shooter sees it at once
  if (hit) hit.entity.behaviour?.damage(25);                // the server decides
}
```

The script is the one of a game with no network, and the query changes nothing: no body moves and nothing wakes up. The
client tells what time it was drawing; the server does not believe a time older than the connection it measured
explains (a client that delays all it sends looks like a slow connection, within the 0.4 s). Only queries of behaviours (and call handlers) of the shooter's entities look back; physics contacts, joints,
the `physics.raycast` command and the shooter's own entities see the present. Somebody who had just stepped behind a
wall can still be hit: that is the price of judging for the shooter, so keep it for what players aim at.

## Remote calls

A call has a name, JSON arguments and a receiver. Declare it on every machine that calls or handles it, which one script
that runs on all of them does:

```js
class Player extends Behaviour {
  static calls = { fire: { from: "owner", perSecond: 10, reliable: false } };
  fire(args, { from, entity }) { }          // runs on the server
}
// What belongs to no entity:
net.on("chat", { from: "any", perSecond: 2, maxBytes: 200 }, (args, { from }) => console.log(from, args.text));
net.call("chat", { text: "hello" });
```

| Option | Default | Meaning |
|---|---|---|
| `from` | `"server"` | Who may call: `"server"`, `"owner"` (of the entity) or `"any"` client. The server may always. |
| `perSecond` | 20 | Calls a second each caller may make (up to 1000; 2000 for all the names of one client together). More are dropped and logged. |
| `maxBytes` | 8192 | Size of the arguments as JSON (up to 65536). |
| `reliable` | true | Arrives, once and in order. `false` may be lost: for what the next call replaces. |

`this.call(name, args, { to, reliable })` is about the entity; `net.call(name, args, { to, entity, reliable })` is the
same without a behaviour. `to` is `"server"` (default), `"owner"`, `"all"` or a peer number; a client can only call the
server, which calls the others. A call the server makes to itself (and any call with no session) runs at once. A
handler runs once per reliable call. A name nothing on the calling machine declares is an error there, with a suggestion; a
handler that throws is logged and the session goes on. `net.on` returns the function that removes the handler; a
behaviour's handlers go with it.

The **receiver** checks who may call, the size and the rate. The server's calls reach the clients that have loaded the
scene: a call to one peer before that is an error, a call to all skips it. A call about an entity still on its way to a
client (spawned in the same step, or waiting for room in the budget) waits for it, and the reliable calls after it wait
behind it, for at most 600 fixed steps. One about an entity the client is not going to have (destroyed, out of its
interest) is not sent; the server logs it for a reliable call. An unreliable call never waits past the next send.

## The `Networked` component

| Field | Default | Meaning |
|---|---|---|
| `fields` | `[]` | What travels: `"Component.field"`, `"Component"` or `"Component.*"` for all of it, `"Script.score"` for `this.score` of the entity's script. Empty: `Transform.position` and `Transform.rotation`. At most 64 per entity. |
| `rate` | 20 | 1..120: how often its changes are sent at most. |
| `priority` | 1 | Its share when not everything fits the budget. |
| `owner` | 0 | The peer that controls it; 0 is the server. A client always receives what it owns. |
| `relevance` | `distance` | `distance`, `team`, `always` or `owner`. |
| `distance` | 0 | For `distance`; 0 is the session's radius. |
| `team` | 0 | For `team`. |
| `interpolate` | true | Smooth movement on clients. |
| `predict` | false | The owner's machine runs it at once and the server corrects it ([your own character](#your-own-character-without-delay)). |
| `rewindHits` | false | A player's queries see it where that player saw it ([who judges a hit](#who-judges-a-hit)). |
| `precision` | `{}` | Quantization step per field, `{"Transform.position": 0.01}`; 0 is exact. Defaults: position and scale 1/512, rotation 360/65536 degrees, colors 1/255, other numbers exact. |

A name that does not exist is an error when the scene loads and in `factoria validate`, with a suggestion. The name,
tags, active flag, parent and owner of an entity travel without being listed. Fields the engine computes for itself
(runtime state that is never saved) cannot be listed. A string is at most 4096 bytes, an array 4096 elements and a JSON
value 16 KB; a value over its limit does not travel and the server warns once.

The rate is rounded to what the server's send rate allows: with the default 30 sends a second, `"rate": 20` sends a
change every fourth step, 15 times a second.

## Who gets what

With `relevance: "distance"` a client gets the entities within the radius of what it owns, or of a view point the server
set for it (`net.setView`, for a spectator). A client with neither gets everything. The radius is `distance` of the
entity, else `radius` of `net.host`, else the camera load radius of a streamed world, else no limit. An entity leaves at
1.2 times the radius it entered at, so one on the border does not flicker.

A spawned entity that stops being relevant is destroyed on that client and made again when it returns. A scene entity is
switched off and on. A client that owns a part of a spawned tree gets the whole tree, wherever it is. When a client
leaves, what it owned returns to the server.

With a [streamed world](BIG_WORLDS_STREAMING.md), the server keeps loaded the cells around every player (what each
client owns, and its view point) and each client loads its own surroundings; what stands in a cell a client has not
loaded is out of its interest. A late joiner gets the cells near it only.

## Cheating: what the server must judge

A client's program is in the hands of its player, so whatever it sends may be made up.

- Take **intentions** (a direction, "shove", "buy this item"), never results (a position, a score, "I hit him").
- In the handler, check the arguments (type, range), and that the action is possible now: cooldown, distance, money.
- Keep `from: "owner"` for what a player does with its own entity, `"any"` only for what anyone may do.
- Set `perSecond` and `maxBytes` to what an honest player needs.
- What a client must not know, do not replicate: `relevance: "owner"` or `"team"` for a hand of cards or a hidden unit.
- The library checks who calls and how often. It cannot know your rules.

## Commands and C++

An agent (CLI, MCP) does what a script can: `net.host`, `net.join`, `net.leave`, `net.info`, `net.call`,
`net.set_owner`, and `net.simulate` for a bad network. `net.host` and `net.join` take the options of the script
functions.

```cpp
#include "fa/runtime/replication.h"

auto& net = fa::net::Replication::of(engine);
net.register_call("fire", {.permission = fa::net::CallPermission::Owner, .perSecond = 10},
                  [](const fa::net::RemoteCall& call) { /* call.from, call.entity, call.args */ });
net.add_listener([](const fa::net::NetEvent& e) { /* Joined, Left, Spawned, Despawned, Owner, ... */ });
net.set_owner(entity, peer);                                              // server
net.call("fire", {{"power", 3}}, fa::net::CallTarget::Server, 0, entity);  // client
```

`host` and `join` take any `fa::net::Transport`, so a test runs a server and its clients in one process over
`make_memory_pair()`. Only one engine of a process may hold graphics (`EngineConfig::graphics`).

## What it costs

A game that never hosts or joins does nothing per frame for this. Loading a scene lists its replicated entities
(about 0.2 ms for 10 000 entities without one).

A client that predicts keeps the last half second of the game (a snapshot every 4 steps), tens of MB, most of it the
scripts' memory, and a correction plays the whole game again for the steps it is behind, not only the predicted entity:
in a large scene that costs those steps.

Measured on an Apple M5 laptop, optimized build, every entity moving and rotating every step, transport in memory:

| Entities | Clients | Server per send | Bytes/s per client, 64 KB/s budget | Bytes/s per client, no budget |
|---|---|---|---|---|
| 100 | 1 | 0.16 ms | 43 000 | 43 000 |
| 100 | 16 | 1.4 ms | 43 000 | 43 000 |
| 1000 | 1 | 1.1 ms | 63 000 | 466 000 |
| 1000 | 16 | 4.2 ms | 63 000 | 466 000 |

The server sends up to 30 times a second. With the budget, what does not fit waits, the entities that waited longest
and matter most first. Entities that do not change cost no bytes (the same 1000, standing still: about 10 bytes a second
per client) but the server still looks at them: 0.8 ms per send for 1 client, 1.9 ms for 16. For comparison, the two
default fields of an entity take 10.7 bytes in this encoding and the entity as JSON takes 117.

## Limits

- Without `predict`, what a player controls answers after a round trip.
- A correction replays at most half a second; past that the difference with the server is applied to the present.
- Gamepads reach the server as the actions they are bound to: a behaviour that reads raw sticks reads none there.
- Replays record inputs, not what arrives from the network: a replay of a client does not reproduce a session.
- A session cannot follow a world that goes back: rewinding and the snapshots are refused while one runs.
- A client cannot change the scene; `scene.load` there is an error that says so.
- At most 65 536 replicated entities a client; a spawned entity tree travels as at most 64 KB of JSON.
- At most 4096 different lists of fields and precisions in a session: past that, an entity's fields do not travel and the
  server warns.
- Past about 16 MB of received values, a client keeps only the newest of each entity, and movement is less smooth. Past
  256 MB it leaves the session.
- No UDP in a browser: `net.host` and `net.join` are left out of the playable web player.
