# Replication: design and messages

How the world of one engine reaches the others. Using it: [docs/MULTIPLAYER.md](../MULTIPLAYER.md). The transport under
it: [NETWORK_PROTOCOL.md](NETWORK_PROTOCOL.md).

## Where the code is

| File | What |
|---|---|
| `engine/scene/src/networked.cpp` | the `Networked` component, its names resolved against reflection, the scene roster |
| `engine/scene/src/net_codec.cpp` | bit-packed values, field layouts, the component schema hash |
| `engine/runtime/include/fa/runtime/replication.h` | the C++ API: session, calls, events |
| `engine/runtime/src/net_session.cpp` | links, the engine hooks, remote calls |
| `engine/runtime/src/net_server.cpp` | tracking, interest, baselines, budget |
| `engine/runtime/src/net_client.cpp` | creating entities, interpolation |
| `engine/runtime/src/net_{input,history,predict,hits}.cpp` | peers' input, prediction, judging hits ([NETWORK_PREDICTION.md](NETWORK_PREDICTION.md)) |
| `engine/runtime/src/net_{match,match_feed,desync,sync_test}.cpp` | rollback and lockstep, spectators, desyncs ([NETWORK_MATCH.md](NETWORK_MATCH.md)) |
| `engine/runtime/src/net_resume.cpp` | the place kept for a lost connection, and coming back |
| `engine/runtime/src/net_{grab,rig}.cpp` | XR hands: what they take, and where each player's headset and hands are |
| `engine/runtime/src/net_migrate.cpp` | who takes the server's place, and taking it |
| `engine/runtime/src/net_discovery.cpp` | relay rooms and LAN discovery as ways into a session |
| `engine/runtime/src/net_lobby.cpp` | the engine's side of lobbies, and the session a lobby starts |
| `engine/services/src/lobby.cpp` | the lobby server (`fa::lobby::Book`), run by a relay and by the fake platform |
| `engine/runtime/src/net_commands.cpp` | `net.host`, `net.join`, `net.leave`, `net.info`, `net.call`, `net.set_owner`, `net.discover` |
| `engine/runtime/src/net_script.cpp`, `engine/script/src/script_net.cpp` | the session as scripts see it (`net` of the `factoria` module) |
| `engine/runtime/src/world_streamer.cpp` | which cells a server and a client load |
| `engine/runtime/src/server_runner.cpp` | the dedicated server's loop |
| `tools/common/src/export_server.cpp` | what a server's export leaves out |

The engine calls a `SessionHooks` it owns (`fa/runtime/internal/net_hooks.h`): `receive` once a frame, `before_step` and
`after_step` around each fixed step, `scene_loaded` before a new scene's scripts start. Without a session the pointer is
null. The server sends after a step; the client writes what it was told before one, then its scripts and physics run
(bodies marked `Networked::remote` follow their transforms). Interpolation writes components, on the client's fixed
step, from the server ticks the packets carry: the wall clock only drives the transport.

## Identity

The net id is separate from `Entity`. When a scene loads, `collect_net_roster` lists its entities with `Networked` by
stable id in byte order: they are 1..n on every machine, and a hash of the ids and what each replicates proves it. Spawned
and streamed entities get numbers from n+1, given by the server. A reference to an entity travels as a net id, or as the
stable id of a scene entity that is not replicated; one that is not known yet leaves the field as it was and is applied
when the entity is there.

## Encoding

Values are bit-packed (`BitWriter`/`BitReader`). Integers are varints, quantized numbers are a varint of value / step,
others 32-bit floats; enums are checked against their names; rotations are Euler degrees. A reader that runs past the
end, meets NaN, an infinity or a count over its limit fails and stays failed. `Transform.position` is sent in absolute
coordinates for a root, so two machines with different floating origins agree; a child's is local to its parent. A
position is held to within 1e12 of zero.

The **schema** is, per component, its serialized fields with their types, enum values and default steps, in name order,
and a hash of that. A client sends the hashes; a server that finds a difference answers with its signature of the
differing components, and the client says which field.

A **layout** is the list of (component, field, step) of an entity's replicated fields. The server numbers the layouts it
uses and tells a client each one once; values then travel as a mask and the values in layout order.

## Messages

Each starts with a type byte. Channel 0 carries what must arrive in order (a `State` too large for a datagram included),
channel 1 the state.

| Message | From | Delivery | Content |
|---|---|---|---|
| `Hello` | client | reliable | magic, protocol, game version, component hashes; when coming back, the peer number, its secret and the newest reliable call it has had; whether it could be a host, and its public key |
| `Welcome` | server | reliable | peer id, generation, scene, roster hash, fixed step, whether the world came from JSON, seconds a lost place is kept and the secret to take it back; the peer number of the host |
| `Reject` | server | reliable | why, signatures of up to 8 components |
| `Ready` | client | reliable | generation, roster hash |
| `World` | server | reliable | sequence, tick, operations: `Layout`, `Spawn`, `Update`, `Despawn`, `Detach`, `Gone` |
| `State` | server | unreliable | sequence, tick, records: net id, layout, bit length, mask, values |
| `Ack` | client | unreliable | newest sequence and a mask of the 64 before it |
| `View` | client | unreliable, sequenced | a point of interest |
| `Joined` | server | reliable | the client has the whole world |
| `Call`, `ServerCall` | either | either | name, arguments as JSON text, the entity it is about; `ServerCall` then the number of a reliable call (0 of an unreliable one) |
| `CallsSeen` | client | unreliable | the number of the newest reliable call it has had |
| `Input` | client | unreliable | every step: hash of the action names, the unacknowledged frames of input |
| `InputAck` | server | unreliable | the input used, how many wait, every value of the peer's predicted entities |
| `SpawnKeys` | server | reliable | which entities about to be spawned the client has already made |
| `Heirs` | server | reliable | who takes its place, and for them what it takes ([host migration](#host-migration)) |
| `Grab` | client | reliable; a pose unreliable, sequenced | generation, kind (ask, move, drop), net id; a move: sequence, whether it flies, pose; a drop: a pose if it moved (`net_grab.cpp`) |
| `GrabRefused` | server | reliable | generation, net id: no. A yes is the entity's new owner |
| `Rig` | client | unreliable, sequenced; "off" reliable | generation, epoch, sequence, net id of the origin, headset on; on: origin position (64-bit) and rotation, the parts (`net_rig.cpp`) |
| `RigPose` | server | unreliable | generation, tick, net id, the parts: what the other players see |
| `RigPlace` | server | reliable | generation, net id, epoch, position, rotation: where the owner's rig is now |

`generation` counts the server's scene loads, so an answer about a scene that is gone is ignored. A `Spawn` names its
entity in one of five ways: an entry of the roster, a stable id (streamed), a part of a spawned tree (root and position),
a prefab path with the differences, or the whole tree as JSON.

A part is numbered depth first in the tree **as the client was given it**: the server keeps, per client and spawned root,
the entities that the spawn's JSON held (streamed content and entities replicated by themselves are left out), and the
client the entities it made. A part that is not in that list (added since) is sent to that client as a tree of its own.
A part that leaves its tree, or whose root is no longer tracked, becomes a tree of its own with the same net id; `Detach`
says so before any `Despawn` of the message, and a client that destroys a tree first moves out of it everything with
another net id. A client that has the tree and was not told of the part yet gets its `Spawn` as a part first. A part back
in its tree keeps its own spawn, so that tree goes as whole JSON from then on: the differences from the prefab cannot
leave it out.

## Ways in, reconnection, lobbies

A session has one identity, made the first time, for its listening ports, its one relay room and the lobby that starts
it. A way in that fails ends the session only when there is no other and nobody is connected.

**Reconnection.** `Welcome` carries `reconnectSeconds` and 128 random bits. Only a timeout is waited for (a goodbye, a
rejection and a broken protocol are not; a UDP link that drops without one is a timeout). The server keeps the peer
number, the ownership and the place among `maxPeers`; the client keeps its world, connects again once a second and shows
number and secret in `Hello`, which the server compares in constant time and replaces in the next `Welcome`. A client
that notices first takes over its own connection. What follows is a late join: the scene is loaded again, so there is no
state to reconcile. The secret is only as private as the link: without a pinned server key it goes to whoever answers.

- **Events.** `Reconnecting` is not said again before there has been a `Reconnected`. The server says `Joined` again,
  before `Reconnected`, when the scene generation of the Welcome differs from that of the peer's last `Joined`: a scene
  loaded while it was away did not find it among the peers. The client does not repeat `Joined`.
- **Calls.** A lost link loses what was on it, and the server notices only after the timeout, so it keeps each reliable
  call until the client's `CallsSeen` covers it and sends the rest again when the client is back, before those that were
  still queued and those made while it was away. The bound (256 calls, 256 KB a client) covers both; past it calls are
  dropped with one log line. Calls about an entity go when the scene changes.
- **Ways in.** A session whose ways in have all failed ends as soon as nobody is connected: a client that is away
  cannot come back through them.

**Lobbies** are messages of their own (`fa/services/lobby.h`), JSON, one server (`Book`) with two hosts: a relay, over the
transport on the relay's ports (datagrams that do not start `'F' 'R'`), and the fake platform, in memory. A store backend
carries the same messages (`lobby.send` in, the event `lobby` out; the Steam plugin's `lobby.cpp`). Decisions:

- Everything is bounded before it is read: message size and depth, names, data keys, members, lobbies, replies. Each
  connection has a message rate and each lobby a change rate, because a change is sent to all. Entering or leaving a
  lobby and listing them, which send the most, have a rate per connection and per address, apart from the join tries.
  The address slots are picked with a secret, so nobody chooses whom to share one with.
- A connection is a place out of 1024: the relay closes one with no `hello` after 10 s, or in no lobby for 120 s
  (`Book::overdue`; the fake platform has no such limit).
- A request that is refused changes nothing: token and room for a new lobby are checked before the player is taken out
  of the one it is in, and a `quick` that already fits where it is does nothing.
- `kick` bars the address for 60 s. It is all the server can check: names are free and there are no accounts.
- A code is 6 of 32 letters. Lobbies are kept apart by game id and version, which the client says: they separate games,
  they do not protect them.
- `quick` is one step of the server, so two who ask at once meet.
- The lobby connection does not pin a server key (there is none to ship yet): over UDP it can be impersonated; `wss` is
  checked by the system.
- `start` hands the members what `net.join` takes plus the host's key; they validate its shape and join. The lobby ends
  there: the session has its own membership. A start that fails ends the session it opened; losing the lobby server
  answers it like any pending request.
- A platform's lobbies are a backend service, `lobbies` (plugin ABI 7), not one of `platform.*`: no new member in the
  plugin's table, so an older plugin loads as it did, and a plugin lists the service only to an engine that knows it.
- An invitation is a string of at most 128 bytes, `lobby:<code>` or `+connect_lobby <id>`, so it fits a command line
  and a store's "join" field. Receiving one joins nothing: the game decides. One with no `from` that repeats the last is
  dropped, because a game started by an invitation hears it from its command line and from the platform.
- The Steam plugin answers messages one at a time (its calls are asynchronous, and each answer must keep its order),
  gives each a deadline, and bounds and checks all lobby and member data, which other people's computers wrote.
- A server that answers `noHello` has forgotten the client (the fake platform after a reset): the client takes the
  connection as lost. Commands that wait (`net.lobby.*`, `net.discover`) keep serving the open session.

## Host migration

`net_migrate.cpp`; the user's side is in [MULTIPLAYER.md](../MULTIPLAYER.md#host-migration). Replicate mode only.

- **The order is data, not an election.** The server evaluates the candidates a few times a second (round trip in steps
  of 6 ticks, then peer id), reorders at most once a second, and sends `Heirs` reliably when the bytes change: a list
  number, the mode, up to 8 heirs (peer; with direct connections address and public key) and, to the heirs only, the
  *estate*: next peer and network id numbers, the server's options, and per player its number, team and the hash of its
  reconnection token.
- **The relay** learns the list from the connection that holds the room (its own `Heirs` message: member ids), never
  from a client. A room whose host is silent for 8 s, or left, goes to a `Create` of the same code by the first member
  listed; each next one 4 s later. It waits 60 s for one, and an older list number changes nothing. The old host that
  wakes up after somebody took over is told so and ends its session.
- **Taking over** (`take_over`): the client's remotes become the server's entities with their ids, kinds and layout
  numbers; entities it had hidden come back; networked entities it was never told of get new ids; everybody else gets
  an *away* place, the same one a reconnection uses, so the others resync by that road and no second protocol exists.
  What a hand had on loan (`Msg::Grab`) is its owner's again: what the heirs are told lists each such thing with that
  owner, and is sent as soon as something is lent. A hand that still holds it asks the new server.
  `Welcome` names the peer number of the host, which is how a client knows it changed (`netHost`).
- **Telling a dead host from a dead line.** A client treats a timeout, or a server that closed without ending the
  session, as the host being gone; a polite `net.leave` says so, `end: true` does not. With direct connections the
  client retries the old server first, so a short cut of its own line ends in a plain reconnection.
- **Threat model.** A successor is trusted as a host is. The estate gives it no secret of another player (token hashes).
  A client cannot name itself: the list comes from the host, and the relay checks it. What migration discloses is in
  the user's page.
- **Not covered.** Rollback and lockstep matches (every machine has everything; `NetMatch::handover()` says what a new
  host would need); a direct session across routers that forward to one machine only; a partition with direct
  connections, which can leave two servers.

## Headset rigs

`net_rig.cpp`; the user's side is in [XR_INTERACTION.md](../XR_INTERACTION.md#over-the-network). A rig is an `XROrigin`
with `Networked` whose owner is a client (or the host's own). Its owner simulates it: the server's values of the origin's
position and rotation and of the parts are not written there, and it is not replayed by prediction. The *parts* are the
head camera, the `XRTracked` entities and the `XRHand` wrists below the origin, one slot per role (head, each track and
point, each wrist: 15), with bits for which exist and which are tracked, positions in the origin in millimetres
(±32.767 m) and rotations as the smallest three of the quaternion.

- The server writes what it accepts before its step, so its physics, scripts and reach checks see it, and marks the
  origin `remote`. The origin then replicates as any `Transform`; the parts go in `RigPose`, when they change and once a
  second, and are interpolated by server tick.
- **Space.** The origin's pose goes, is measured and is written from its nearest ancestor with a net id, in that one's
  turn and in metres (not scaled), else in the world (absolute). `Rig` and `RigPlace` name it. A pose from another space
  than the server has the rig in gives only its parts; a client does not take a placement from another than its own and
  asks again.
- **Placement.** The server notes the origin's `Transform` as it left it. Another one at the next step is the game's: it
  takes a new *epoch* and sends `RigPlace`, and a pose of an older epoch gives only its parts. A change of space is one
  too; a shift of the floating origin is not. On a predicted rig only a step of more than 1 m is one. An owner asks for
  its epoch with epoch 0.
- **Checks.** Finite and in range, a part within `rigMaxReach` of the origin, the origin within a budget that refills at
  `rigMaxSpeed` and holds 1.5 s of it. Only time refills it: it is whole when the server makes the rig's record and when
  the game places the rig (with the headset off too), never for epoch 0 or a refused pose. A refused pose is a
  placement, warned about once per peer. No wall or collision is checked.
- **Rate.** `Rig` messages from a peer past three times the rig's rate (at least 60 a second) are dropped and counted
  in its `refusedCalls`.
- A migration needs nothing of its own: the new server has no rigs, and each owner asks again.

## Baselines and loss

Per client and entity the server keeps, per field, the version it sent and the state packet that carried it. A version
that differs from the entity's is sent again. A state packet that is not acknowledged within a few round trips marks its
fields unsent, unless a newer packet carried them since. A client does not acknowledge a packet that names an entity or
a layout it does not have yet. Structure travels reliably and needs none of this. An acknowledgement of a packet already
given up still measures the round trip, so one longer than the first guess is learnt. A reliable message that cannot be
queued would be noted as sent and never go again: the server drops that peer.

A state packet stays under 1100 bytes, one datagram: a lost one loses nothing else. A record larger than that goes by
itself, reliably and in order on channel 0, behind the `Spawn` and `Layout` it speaks of. Each send has a byte budget (the client's share per second, a quarter of it when the transport's queue
is half full, nothing when it is nearly full); candidates are ordered by priority x steps waiting x closeness, then net
id, so the order is total and none starves.

A `ServerCall` waits in a queue of its peer and goes after the structure of a send, so that the entity it is about is
there. What still has none then waits for a later send (reliable ones, in order, 600 ticks and 1024 calls at most) or is
dropped. On a scene change the queue is sent before the `Welcome`, without the calls whose entity never got a net id.

A client's samples share the values that did not change; the memory they hold is estimated and, past 16 MB, the oldest
samples of an entity go as new ones arrive. The newest of each entity always stays; when those alone pass 256 MB the
client leaves the session.

## Hostile input

A client sends only `Hello`, `Ready`, `Ack`, `View`, `Input`, `Call` and, from a headset, `Grab` and `Rig`; it sends
state only through those two, for what the server has given it or is its own rig (checked as above). A message of an impossible size, one that
cannot be read, or one out of place counts against the peer, and 8 of them disconnect it. Calls are checked by the
receiver (registered, permission, size, rate). Everything a client reads from a server is bounded too: spawn JSON is at
most 64 KB, layouts and remotes are capped. Fuzz targets: `net_codec`, `net_session` (`tools/fuzz/`).

`Grab` is judged by the server: only an entity with an enabled `XRGrabbable` (not one that is climbed) and
`Networked`, not in a locked socket, free or passed on as `secondHand` allows, within `grabReach` of something the peer
owns that is not itself in a hand; at most 8 at once and 20 asks a second. A pose counts only for a thing the peer has,
with finite numbers, newer than the last, within reach while held and no farther than 50 m/s (and 5 m once) allows from
where it was let go while flying; catching it again, or asking for it, needs it within reach. Velocities are capped.
Silence for 2 s, or a flight of 10 s, takes the thing back. A leaver's grips end, and what another player has on loan
from it becomes the server's (or goes, with `onOwnerLeft: despawn`).

No path from the other machine leaves the project (`net_path_problem`: absolute, UNC, drive letter, URL scheme,
backslash, `..`, NUL). The welcome's scene and a spawn's prefab are checked before they are opened; spawn JSON is loaded
with `entity_from_network` / `instantiate_prefab_from_network`, which hold nested `prefab` keys, overrides and component
fields to the rule; `decode_value` marks a replicated field that breaks it and `apply_field` leaves it alone
(`net_field_problem` says which fields are text and exempt). Strings inside a Json field may be anything, so a laxer rule
holds there (`any_text_problem`: a rooted path, a drive, a scheme other than http(s), a `..` segment), and what the
project's own prefab file says always passes. Script files are read from the project only, so a client
runs no script it does not have.

## Scripts

The script library never calls the session directly: the engine implements `ScriptHost::net_*`, and what a script asks
(`net.host`, a call, an owner) goes through the same code as the commands. What arrives for scripts (calls, events, the
names of replicated script fields that changed) is queued as JSON in `Replication::State::scriptEvents` and delivered at
the start of a frame or before a step, through the script inbox, so it is recorded like any other input of the scripts.
What the last session still had queued is marked stale by a new `join`, so it cannot settle the new `net.join`.

A declared call (`static calls`, `net.on`) is registered with `set_call_fallback`: the receiver asks the script system
for the spec of a name it does not know (`net_call_spec`), and checks permission, size and rate as for a C++ call. A call
a script makes to its own machine (the server to itself, a game with no session) runs at once, without the session.

`static runsOn` is checked where the lifecycle and per-frame hooks run, not where calls and hooks about replication do.
A write to a replicated component field or script field on a client is reported once per field (`net_replaces`).

## Streamed worlds

The server streams around its own anchors and around the points of its clients (what each owns, and its view point); a
client streams around what it owns and ignores the anchors of the others. The entities of a cell keep their scene ids,
so a client matches them by id and nothing appears twice. An entity of a cell the client has not loaded is out of its
interest. A cell entity that gameplay destroyed on the server is remembered by id (4096 at most): `Gone` tells each
client, so that loading the cell does not bring it back, and tells it again when the server reads the cell anew.

## The dedicated server

`factoria_player --server` (or the file `fa_server.txt` beside the player) makes an engine with no graphics and no audio
device, hosts from `"net": {"server"}` and the command line, and steps at the fixed rate, sleeping until the next one.
It is the ordinary player, so there is no second binary to build or ship per platform.

## What comes on top

Prediction and judging hits are in [NETWORK_PREDICTION.md](NETWORK_PREDICTION.md). Rollback and lockstep for
deterministic games are in [NETWORK_MATCH.md](NETWORK_MATCH.md): a rollback match takes steps back with the engine's
snapshots. Whatever else puts a world back in time (the user's `play.restore`, `game.rewind`) still refuses with
`rewind_refusal`.
