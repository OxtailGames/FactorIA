# Multiplayer: one game for a server and its players

One engine, the **server**, runs the game and owns the world. The others, its **clients**, load the same scene and are
told what the entities with a `Networked` component are doing. A player that hosts is a server that also plays; a game
with no session is its own server, so **one code base** plays alone, hosted, joined and on a
[dedicated server](EXPORTING.md#a-server-of-its-own). It runs over the engine's
[real-time connections](NETWORKING_REALTIME.md) (UDP, encrypted).

There is a second way for games that compute the same on every machine (fighting, strategy): each one runs the whole
game and only the players' inputs travel. See [games that run the same on every machine](#games-that-run-the-same-on-every-machine).

This page: [a first game](#a-first-game) | [the model](#the-model) | [what runs where](#what-runs-where) |
[your own character without delay](#your-own-character-without-delay) | [who judges a hit](#who-judges-a-hit) |
[games that run the same on every machine](#games-that-run-the-same-on-every-machine) |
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
  seated = new Set();
  onStart() {
    if (!net.dedicated) this.seat(0);   // the player at this screen
    for (const peer of net.peers) this.seat(peer);   // those who joined before this scene
    game.on("netJoined", ({ peer }) => this.seat(peer));
    game.on("netLeft", ({ peer }) => this.seated.delete(peer));
  }
  seat(peer) {
    if (this.seated.has(peer)) return;   // after a change of scene a peer can come both ways
    this.seated.add(peer);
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
| `game.on("netReconnecting", ({ peer }))`, `netReconnected` | the server and that client | [When somebody drops](#when-somebody-drops) |
| `game.on("netRoom", ({ code }))` | the server | its relay room has a code |
| `game.on("netHost", ({ peer, previous, wasLocal }))` | the new host and its clients | another player is the server now ([host migration](#host-migration)) |
| method `onSpawnRemote()` | a client | a spawned copy appeared; after its `onStart`, when it has run |
| method `onOwnerChanged(peer)` | server and clients | this entity's owner changed |
| method `onReplicated(fields)` | a client | once a step, with the names of the script fields that changed (not their first values). Also a new host, once, at a [take-over](#host-migration) |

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
scene: a call to one peer before that is an error, a call to all skips it (a client whose connection dropped is
different: [When somebody drops](#when-somebody-drops)). A call about an entity still on its way to a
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
| `onOwnerLeft` | `keep` | When its owner leaves for good: `keep` (the server's from then on) or `despawn`. |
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

## Finding each other

`net.host` alone listens on a UDP port of this machine only; `{address: "*"}` lets others connect to it. Two players
behind home routers cannot, so there are two more ways in, together with an address or alone:

```js
net.host({ relay: "wss://relay.example.com" });      // a room on your relay: netRoom gives its code
net.join({ relay: "wss://relay.example.com", room: code });

net.host({ lan: { name: "Ana's race" } });           // listed on the same local network
const games = await net.discover();                  // [{name, players, maxPlayers, version, extra, address}]
net.join(games[0].address);
```

- **A relay** ([Hosting a relay](NETWORKING_REALTIME.md#hosting-a-relay)): `net.host` returns `relay.room` empty, the
  code comes a moment later with `game.on("netRoom", ({ code }))` and in `net.info`. `token` is the relay's secret when
  it asks for one, `code` the code you would like. A session has one room. Without `port` or `address` the room is the
  only way in, and a web build can only join this way (by `wss://` on an `https` page).
- **The local network** ([On the local network](NETWORKING_REALTIME.md#on-the-local-network)): `lan` listens on every
  address unless `address` says otherwise. Android and iOS need `"network": {"lan": true}` in `factoria.json`. A list
  entry is what a stranger on the network says: pass `{serverKey}` to `net.join` to accept one server only.

The commands are `net.host`, `net.join` and `net.discover` (which waits for the answers, at most 10 s).

## Lobbies and matchmaking

A lobby is where players meet before a game: a name, a code of 6 letters and digits, a little data, members with their
name, data and "ready", a chat, and an owner who starts the game.

```js
// one player
const { lobby } = await net.lobby.create({ name: "Friday", maxPlayers: 4, player: "Ana", data: { mode: "race" } });
show(lobby.code);
game.on("netLobby", ({ lobby }) => draw(lobby.members));
// when everybody is ready
await net.lobby.start();

// the others
await net.lobby.join(code, { player: "Bo" });
await net.lobby.setReady();
game.on("netJoined", () => hideTheMenu());           // the game started

// or nobody types anything
const match = await net.quickMatch({ players: 2, data: { mode: "duel" } });
```

| Request (script; the command) | Who | What it does |
|---|---|---|
| `net.lobby.create(opts)`; `net.lobby.create` | anybody | `name`, `maxPlayers` (8; at most 64), `public` (true), `data`, `player`, `memberData`, `token`, `server` |
| `net.lobby.list({filter, limit})`; `net.lobby.list` | anybody | public lobbies of this game and version with room, at most 50 |
| `net.lobby.join(codeOrId)`; `net.lobby.join` | anybody | by the code, by the id of a listed one, or by an invitation (`{invite}`) |
| `net.lobby.invite()`; `net.lobby.invite` | a member | answers `{invite}`: what a friend joins with ([Invitations](#invitations)) |
| `net.quickMatch(opts)`; `net.quick_match` | anybody | the first public lobby that fits `data` and `players`, or a new one, in one step of the server |
| `net.lobby.leave()`; `net.lobby.leave` | a member | the lobby passes to its next member when its owner leaves |
| `net.lobby.setMember({name, data, ready})`, `setReady()`; `set_member`, `set_ready` | a member | |
| `net.lobby.setData({data, name, public})`; `set_data` | the owner | `data` is replaced whole |
| `net.lobby.kick(id)`; `net.lobby.kick` | the owner | who is kicked cannot come back to that lobby for a minute (with Steam, one who becomes its owner counts that minute again from then) |
| `net.lobby.chat(text)`; `net.lobby.chat` | a member | at most 512 bytes; everybody gets it, the sender too |
| `net.lobby.start(opts)`; `net.lobby.start` | the owner | hosts and tells the members how to join |
| `net.lobby.info()`; `net.lobby.info` | anybody | `{provider, server?, lobby, you, invite?}` |

Every script request but `info` answers with a Promise. A call that cannot be made (not in a lobby, not its owner, an
unknown option) throws; what the server refuses (no such lobby, full, a wrong token, too many requests) rejects.
`e.message` says what; a server's refusal also has `e.code`. A command waits for its answer.

A lobby's `data` is flat: at most 32 keys with strings, numbers and booleans, 2 KB as JSON (a member's: 512 bytes).

| Told with | When |
|---|---|
| `game.on("netLobby", ({ lobby, you }))` | a member came or went, data or readiness changed, or the owner is another |
| `game.on("netLobbyChat", ({ from, name, text }))` | somebody said something |
| `game.on("netLobbyLeft", ({ reason }))` | out without asking: `"kicked"`, `"expired"` or `"disconnected"` |
| `game.on("netLobbyStarted", ({ error }))` | the owner started the game and this engine is joining it (`netJoined` follows); `error` says why it could not try |
| `game.on("netInvite", ({ invite, from? }))` | this player was invited: by the platform, or the game was started with an invitation |

**Starting.** `net.lobby.start()` opens a room for the game on a relay (`{relay}`, else the lobby server, else
`network.relay`), waits for its code and tells the members, who join it with the host's key, so that nobody else passes
for the host. `maxPeers` is the lobby's size unless you say otherwise. To be reached directly, pass `{port, address,
advertise}`: the members join `advertise` (`"host:port"`, needed unless `address` and `port` already say it; an address
of every interface, `"*"`, `"0.0.0.0"` or `"::"`, does not). The lobby is gone once the members were told; a player who
was not in it then joins the room by its code. A start that fails (no room in 15 s, a lobby server that refuses it or is
gone) rejects, and ends the session it had opened; one that was already running stays.

**Whose lobbies.** `"network": {"lobbies": "relay" | "platform", "relay": "host:port"}` in `factoria.json`; without
`lobbies`, `"relay"` when `relay` is set, else the platform's. `{server}` in a request uses another lobby server.

- **Your relay** (`factoria relay --lobbies`, [Hosting a relay](NETWORKING_REALTIME.md#hosting-a-relay)). Lobbies live in
  its memory and end with their members: no accounts, nothing on disk, only the names players give, while they are there.
  It takes at most 1000 lobbies (`--max-lobbies`) and closes one nobody sends anything about for an hour. It limits how
  fast each player asks, how often one goes in and out of lobbies (once a second after ten in a row) or lists them (once
  a second after five), with a wider limit for all who share an address, and how often one address tries codes. A
  connection that has not said hello in 10 s, or has been in no lobby for two minutes, is closed; the game connects again
  with its next request. It knows a kicked player by its address, so whoever shares it is kept out of that lobby too.
  With a relay token, making a lobby asks for it (`token`); joining does not. **Over UDP the engine does not check the lobby server's identity**: on a network you do not trust, use
  `wss://`.
- **The platform's** (a store's lobbies): the fake backend of tests and development runs keeps them in memory, and the
  bundled [Steam plugin](platform/PLATFORM_BACKENDS.md#steam-steamworks) uses Steam's matchmaking. A backend with no
  lobbies (the others, and `none`) fails the request and says to set `network.relay`. A platform lobby is only where
  the players meet: the game itself still travels through a relay or a direct address, so give `network.relay`, or
  start with `{port, address, advertise}`.

A lobby's owner decides where the members connect to. Join lobbies of people you would join a game of.

### Invitations

`net.lobby.invite()` answers `{invite}`, a string to get to a friend. From your relay (and the fake platform) it is
`"lobby:ABC234"`, and you pass it on yourself. With Steam it is `"+connect_lobby <id>"`, and Steam's own dialog to
invite friends opens too.

Anybody can send the string of a relay invitation, so ask the player before joining. One that Steam brought was
already accepted by the player, in Steam's own window.

```js
// confirmJoin is your own "Join?" dialog: it calls its second argument when the player says yes.
const ask = ({ invite, from }) => confirmJoin(from, () => net.lobby.join({ invite }));
game.on("netInvite", ask);
const info = net.lobby.info();
if (info.invite) ask(info.invite);      // one that arrived before anybody listened
```

A game started with an invitation hears it as `netInvite` after it starts: the player reads `+connect_lobby <id>` (what
Steam adds to the command line) or `+net_invite <invite>` from its arguments. `net.lobby.info()` keeps the last one
until it is used. Nothing is joined unless your script or a command does it.

## When somebody drops

A connection that is lost (no goodbye: a tunnel, Wi-Fi, a sleeping phone) is waited for, `reconnectSeconds` of
`net.host` (20; 0 = not at all). The server keeps the client's number, its entities and its place among `maxPeers`; the
client connects again by itself. `game.on("netReconnecting", ({ peer }))` says so on both sides and
`game.on("netReconnected", ({ peer }))` that it is back; if the time runs out, `netLeft` on the server and
`netDisconnected` on the client. A client that left with `net.leave`, was refused or broke the protocol, and a server that
closed, are not waited for.

A client that is back is sent the world as somebody who joins late: it loads the server's scene again, so its scripts
start anew, and `netJoined` is not repeated there: what your `netJoined` handler sets up on a client (a HUD, the
camera's target), set up in `netReconnected` too. On the server `netJoined` comes again for that peer, before
`netReconnected`, only when the scene changed while it was away, so that the new scene's scripts make its player.

Reliable calls to it, or to `"all"`, made while it is away or coming back are kept and reach it in order once it is
back, and so are those sent while the connection was dying that it had not confirmed. At most 256 calls and 256 KB wait
for a client; past that the rest are dropped and the server logs it, with the name of the first. Unreliable calls are
lost, and so are calls about an entity when the scene changes meanwhile.

`net.joined` is false on that client while it connects again, and the characters it predicted stand still until it is
back. What it owned stays its own until it is given up; then
`Networked.onOwnerLeft` decides: `"keep"` (it becomes the server's) or `"despawn"`.

The client shows a secret it was given when it joined. Without `serverKey` it shows it to whoever answers at that
address.

**The host.** Without host migration (the default), when the server leaves or dies the session ends on every client
(`netDisconnected`).

## Host migration

With `"network": {"migration": "known"}` (or `net.host({ migration: "known" })`), another player takes the server's
place when it leaves or dies, and the others follow it. Only in `replicate` mode: a match of
[inputs](#games-that-run-the-same-on-every-machine) refuses it.

```js
game.on("netReconnecting", () => hud.show("The host left..."));
game.on("netHost", ({ peer, previous, wasLocal }) => {   // peer: the server now; previous: the one that left
  hud.hide();
  if (wasLocal) restartTheRoundClock();           // this machine is the server: rebuild what is not replicated
});
// The server ends the session for everybody instead of handing it over:
net.leave({ end: true });
```

| `migration` | What the next host knows | Cost |
|---|---|---|
| `"off"` (default) | the session ends with its server | none |
| `"known"` | what it was told: entities outside its interest are as its scene has them, spawned ones are gone | a few hundred bytes when the list of heirs or of players changes |
| `"full"` | everything: the first heir is sent every entity, wherever it is | that player's bandwidth and memory grow with the world |

**Who.** The server keeps the list of who comes next: the lowest measured delay first, then the lowest number, at most
8, and sends it to everybody when it changes. Nobody votes, so everybody who holds the same list agrees. On the list are
players that joined and can be a server: not spectators, not browsers except through a relay. `net.info` shows it
(`migration.heirs`). With direct connections a player whose own network fails can take over alone while the others
stay with the server: two games then run, and the lone one has nobody in `net.info().peers`.

**What happens.** The first on the list becomes the server with the world it has: network ids, peer numbers, owners and
teams stay, `net.localPeer` of the new host is the number it had, behaviours with `static runsOn = "server"` start
there, and `net.isServer` turns true. The others show `netReconnecting` and join it as a reconnection: they load the
server's scene again, keep their number and their entities, and get `netHost`. The place of each of them is kept for at
least 30 s; with `reconnectSeconds` 0 a player who drops at any other time still leaves at once. If the first cannot,
the next one takes its turn.

**The host that left.** `netHost` carries its number in `previous` (0 for the first host). What it owned follows
`Networked.onOwnerLeft`: `"despawn"` removes it, `"keep"` (the default) leaves it as the server's (owner 0). On a server
that took over, nobody's hands are on the entities of owner 0: their input reads as nothing pressed, so the new host
moves only the characters of its own number (`net.localPeer`). `this.isMine` is still true for them there, as they are
the server's.

**What is lost.** What only the old server knew: state that is not replicated (your script variables that are not in
`Networked.fields`: keep them there, or rebuild them in `netHost`), reliable calls waiting for a player that was away,
and, with `"known"`, what was outside the new host's interest. Replicated script fields keep their values: a behaviour
that starts on the new server runs `onStart`, then gets the last replicated values again, and `onReplicated` names those
`onStart` had changed. The new host stops predicting its own characters. A LAN
advertisement is not carried over.

**The way to it.** Through a [relay](NETWORKING_REALTIME.md#a-relay) the room and its code stay: the relay gives
the room only to a player the host named, about 8 s after the host is gone (at once when it left), and new players join
by the same code. Players that had reached a server with a room by its address are dropped. With direct connections the
next host listens on the port the old one used, at the address the old server saw it at: that works on a LAN or with
open ports, not behind a router that forwards to one machine only. A client first tries the old server again for 6 s,
then each heir for 6 s.

**Trust and privacy.** Whoever takes over is the server: a hostile successor can do what a hostile host can, and nothing
more. It is sent, with the list, only hashes of the others' reconnection tokens: they let it recognise them, not pose as
them. With direct connections **every player is told the addresses and public keys of the heirs**, and with `"full"`
the first heir receives every entity, also those only their owner or team may see: leave migration off where that
matters. Two lists can differ for a moment (a change in flight when the host dies): through a relay the newest one
decides; with direct connections two groups could go on apart, and a player whose own network failed may end up hosting
alone.

## Games that run the same on every machine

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

### In the scripts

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

### Rules of a script that runs on every machine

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

### Rollback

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

### Lockstep

A step runs when every player's input for it is here, so nothing is ever guessed or taken back: the cost does not grow
with the size of the game. The delay grows by itself to the slowest trip (up to 30 steps) and shrinks again.

### When the machines differ

Every 30 steps the machines compare a hash of the state (about 1.3 ms with 2 500 entities). A difference is reported
with the step, the entity, the component and the field, `netDesync` is raised and the match ends
(`desync: "continue"` goes on).

### Players that stop answering

The match waits and tells the others (`netLagging`). After 10 seconds the player is dropped: `netLeft` on every
machine at the same step, and the rest play on. A client that lost its connection and finds it again within that time
takes the match up where it was; one that was restarted can only watch. **The host** cannot be replaced: its leaving
ends the match.

### Spectators and replays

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

### Limits of these modes

- Only for games that keep the rules above. Physics, timers, tweens and the random generator do; what a script reads
  from its machine does not.
- The hash compares the entities and their components, not what scripts keep in their own memory: such a difference is
  named when it reaches a component.
- Across systems (Windows, macOS, Linux, ARM and x86) the engine compiles its simulation for the same results and a
  test compares a short match on each; a long game of yours is only proved by playing it on both.
- A match keeps 32 MB of inputs for spectators and replays (hours); past that it cannot be watched or saved.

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
`net.set_owner`, `net.discover`, `net.lobby.*`, `net.quick_match`, and `net.simulate` for a bad network. `net.host` and `net.join` take the options of the script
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
- A session cannot follow a world that goes back: rewinding and the snapshots are refused while one runs (a rollback
  match takes its own steps back, which is not `game.restore`).
- Without [host migration](#host-migration) a session ends with its server; with it, only in `replicate` mode.
- A client cannot change the scene; `scene.load` there is an error that says so.
- At most 65 536 replicated entities a client; a spawned entity tree travels as at most 64 KB of JSON.
- At most 4096 different lists of fields and precisions in a session: past that, an entity's fields do not travel and the
  server warns.
- Past about 16 MB of received values, a client keeps only the newest of each entity, and movement is less smooth. Past
  256 MB it leaves the session.
- No UDP in a browser: `net.host` and `net.join` are left out of the playable web player.
