# Multiplayer: replicating a game's world

One engine, the **server**, runs the game and owns the world. The others, its **clients**, load the same scene and are
told what the entities with a `Networked` component are doing. It runs over the engine's
[real-time connections](NETWORKING_REALTIME.md) (UDP, encrypted).

**What this version has:** the component, the session in C++ (`fa/runtime/replication.h`) and four commands
(`net.host`, `net.join`, `net.leave`, `net.info`). **What it does not have yet:** a script API (game scripts cannot
host, join or make remote calls), client-side prediction, rollback and a dedicated server export.

This page: [a first game](#a-first-game) | [the model](#the-model) | [the component](#the-networked-component) |
[who gets what](#who-gets-what) | [from C++](#from-c) | [what it costs](#what-it-costs) | [limits](#limits).

## A first game

Give the component to what moves, in the scene or in a prefab:

```json
{"format": "factoria.scene/1", "entities": [
  {"id": "ball", "components": {
    "Transform": {"position": [0, 3, 0]},
    "Sprite": {},
    "RigidBody2D": {},
    "Collider2D": {"shape": "circle"},
    "Networked": {"relevance": "always"}
  }}
]}
```

Then, with two engines running this project, one command on each:

```
net.host {"port": 7777}                    on the server: {role, addresses, publicKey}
net.join {"server": "127.0.0.1:7777"}      on the client
net.info {}                                on either: who has joined, and what each entity costs
```

The ball falls on the server; on the client the same ball follows it. `net.host` listens on `127.0.0.1` only: pass
`"address": "*"` to let other machines in, and give the client the `publicKey` as `serverKey` so that it accepts no
other server. Test with a bad network before anyone else does:
`net.simulate {"delayMs": 100, "jitterMs": 20, "loss": 0.05}`.

## The model

- **The server is right.** What a client changes in a replicated field is overwritten by what the server says. A client
  asks for things with remote calls.
- **Both ends must match.** The game version (`factoria.json`), the fixed step, the components and fields of the two
  builds and the replicated entities of the scene are compared when a client connects. A difference refuses the client
  and says what differs. A client that was refused or lost the connection logs why, and `net.info` keeps the reason in
  `disconnected` until the next session. A server whose world was loaded from JSON rather than from a scene file refuses
  clients whose scene file differs from it, and says so: save it with `scene.save` and give the clients that file.
- **Leaving.** A client that leaves removes what the session spawned and switches back on what it had switched off for
  being out of interest.
- **Hosting twice.** `net.host` on a server listens on one more port. It takes the same radius, peer, byte and send
  options as the first time; others are refused.
- **A client that stops taking data** is disconnected: when a message that must arrive cannot be queued for it any more,
  the server drops it and logs why.
- **Joining.** The client loads the server's scene, is sent the whole world it is interested in (over several packets if
  it is large), and only then counts as joined. A scene change on the server takes the clients along.
- **Spawns.** An entity with `Networked` that appears on the server (a script's `world.spawn` or `world.spawnPrefab`) is created on
  the clients from the same prefab with what differs from it; destroying it destroys it there. Scene entities are matched
  by their stable id.
- **Trees.** A part of a spawned prefab that has its own `Networked` travels with its tree. Moved out of it, or left
  behind by its root, it stands on its own from then on. An entity that is replicated by itself and hangs from another is
  not destroyed with it on a client: without that parent it stays where it was until the server says where it is. A client
  whose copy of a prefab has fewer parts than the server's leaves the session and says so.
- **Smoothness.** A client moves what it does not own between the states it received, a little behind the server; the
  delay grows with jitter and with the space between packets. What it owns (and `"interpolate": false`) takes each state
  as it arrives.
- **Physics.** On a client, the bodies of replicated entities do not move by themselves: they go where the server says,
  and still collide with the rest. The saved `RigidBody` is not changed.
- **Loss costs a resend, nothing more.** The server remembers what each client has; after a lost packet it sends the
  newest value of what was in it.
- **What arrives names only files of the project.** A client does not open a prefab, run a script or load a texture,
  sound or scene whose path is absolute, has a drive letter, a URL scheme, a backslash or a `..`: the value is not used
  and the log says which. That holds for every asset and string field that arrives, except the text a player reads
  (`Text.text`, button and widget labels, tooltips, `keyArgs`). A string inside a JSON field (`Script.props`) may be a chat
  command (`/help`), a web address or any text: there only what reads as a file outside the project (`/etc/passwd`,
  `C:/a.txt`, `file://...`, `../a.png`) is refused. What the project's own prefab files say is always used. Script fields
  (`"Script.score"`) are the script's own data and are not checked.
- **Scripts run on every machine**, on a client's copies too. A script that moves or damages something should run its
  logic on the server only; scripts cannot ask which machine they are on yet.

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
| `precision` | `{}` | Quantization step per field, `{"Transform.position": 0.01}`; 0 is exact. Defaults: position and scale 1/512, rotation 360/65536 degrees, colors 1/255, other numbers exact. |

A name that does not exist is an error when the scene loads and in `factoria validate`, with a suggestion. The name, tags,
active flag, parent and owner of an entity travel without being listed. Fields the engine computes for itself (runtime
state that is never saved) cannot be listed. A string is at most 4096 bytes, an array 4096 elements and a JSON value
16 KB; a value over its limit does not travel and the server warns once.

The rate is rounded to what the server's send rate allows: with the default 30 sends a second, `"rate": 20` sends a
change every fourth step, 15 times a second.

## Who gets what

With `relevance: "distance"` a client gets the entities within the radius of what it owns, or of a view point it set
(`set_view`, for a spectator). A client with neither gets everything. The radius is `distance` of the entity, else
`radius` of `net.host`, else the camera load radius of a streamed world, else no limit. An entity leaves at 1.2 times
the radius it entered at, so one on the border does not flicker.

A spawned entity that stops being relevant is destroyed on that client and made again when it returns. A scene entity is
switched off and on. The game can tell this from a real destroy (`NetEvent::Irrelevant` and `Despawned`).

A client that owns a part of a spawned tree gets the whole tree, wherever it is.

When a client leaves, what it owned returns to the server.

## From C++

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

A call has a name (1 to 64 bytes), JSON arguments and a target: a client can only call the server; the server can call
the owner of an entity, one peer or all. The **receiver** checks who may call (`server`, `owner`, `any`), the size (8 KB
unless the registration says otherwise, never over 64 KB) and the rate (20 a second per caller unless it says
otherwise). The server may always call. Unreliable calls may be lost.

The server's calls reach the clients that have loaded the scene: a call to one peer before that returns an error, a call
to all skips it. A call about an entity that is still on its way to a client (spawned in the same step, or waiting for
room in the budget) waits for it, and the reliable calls made after it wait behind it, for at most 600 fixed steps. One
about an entity the client is not going to have (destroyed, out of its interest) is not sent; the server logs it for a
reliable call. An unreliable call never waits past the server's next send.

## What it costs

A game that never hosts or joins does nothing per frame for this. Loading a scene lists its replicated entities
(about 0.2 ms for 10 000 entities without one).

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

- No prediction: what a player controls answers after a round trip.
- Replays record inputs, not what arrives from the network: a replay of a client does not reproduce a session.
- A session cannot follow a world that goes back: leave before rewinding (`fa::net::rewind_refusal`).
- A client that loads another scene by itself leaves the session. Entities it destroys by itself stay destroyed there.
- At most 65 536 replicated entities a client; a spawned entity tree travels as at most 64 KB of JSON.
- At most 4096 different lists of fields and precisions in a session: past that, an entity's fields do not travel and the
  server warns.
- Past about 16 MB of received values, a client keeps only the newest of each entity, and movement is less smooth. Past
  256 MB it leaves the session.
- No UDP in a browser: `net.host` and `net.join` are left out of the playable web player.
