# What's new in FactorIA

The editor shows these notes when it offers an update, and each release on GitHub uses its section. Newest first.

Older versions, one file per minor version with its patch releases: [0.80](changelog/0.80.md), [0.79](changelog/0.79.md), [0.78](changelog/0.78.md), [0.77](changelog/0.77.md), [0.76](changelog/0.76.md), [0.75](changelog/0.75.md), [0.74](changelog/0.74.md), [0.73](changelog/0.73.md), [0.72](changelog/0.72.md), [0.71](changelog/0.71.md), [0.70](changelog/0.70.md), [0.69](changelog/0.69.md), [0.68](changelog/0.68.md), [0.67](changelog/0.67.md), [0.66](changelog/0.66.md), [0.65](changelog/0.65.md), [0.64](changelog/0.64.md), [0.63](changelog/0.63.md), [0.62](changelog/0.62.md), [0.61](changelog/0.61.md), [0.60](changelog/0.60.md), [0.59](changelog/0.59.md), [0.58](changelog/0.58.md), [0.57](changelog/0.57.md), [0.56](changelog/0.56.md), [0.55](changelog/0.55.md), [0.54](changelog/0.54.md), [0.53](changelog/0.53.md), [0.52](changelog/0.52.md), [0.51](changelog/0.51.md), [0.50](changelog/0.50.md), [0.49](changelog/0.49.md), [0.48](changelog/0.48.md), [0.47](changelog/0.47.md), [0.46](changelog/0.46.md), [0.45](changelog/0.45.md), [0.44](changelog/0.44.md), [0.43](changelog/0.43.md), [0.42](changelog/0.42.md), [0.41](changelog/0.41.md), [0.40](changelog/0.40.md), [0.39](changelog/0.39.md), [0.38](changelog/0.38.md), [0.37](changelog/0.37.md), [0.36](changelog/0.36.md), [0.35](changelog/0.35.md), [0.34](changelog/0.34.md), [0.33](changelog/0.33.md), [0.32](changelog/0.32.md), [0.31](changelog/0.31.md), [0.30](changelog/0.30.md), [0.29](changelog/0.29.md), [0.28](changelog/0.28.md), [0.27](changelog/0.27.md), [0.26](changelog/0.26.md), [0.25](changelog/0.25.md), [0.24](changelog/0.24.md), [0.23](changelog/0.23.md), [0.22](changelog/0.22.md), [0.21](changelog/0.21.md), [0.20](changelog/0.20.md), [0.19](changelog/0.19.md), [0.18](changelog/0.18.md), [0.17](changelog/0.17.md), [0.16](changelog/0.16.md), [0.15](changelog/0.15.md), [0.14](changelog/0.14.md), [0.13](changelog/0.13.md), [0.12](changelog/0.12.md), [0.11](changelog/0.11.md), [0.10](changelog/0.10.md), [0.9](changelog/0.9.md), [0.8](changelog/0.8.md), [0.7](changelog/0.7.md), [0.6](changelog/0.6.md), [0.5](changelog/0.5.md), [0.4](changelog/0.4.md), [0.3](changelog/0.3.md), [0.2](changelog/0.2.md), [0.1](changelog/0.1.md).

## Unreleased

## 0.81.0

Play together, and turn back time. Games made of scripts can host and join over the internet, the local network or a
relay with room codes, with prediction, rollback or lockstep, lobbies and a dedicated server. A running game can also be
taken back to any of its last seconds, by commands, by scripts and with a time bar in the editor.

- **Multiplayer for games made of scripts** (`docs/MULTIPLAYER.md`). The `Networked` component picks which components
  and fields of an entity travel; one machine is the server and owns the world, the others load its scene and follow it,
  with spawns and destroys, ownership, interest by distance or team, late join and smooth movement. The `factoria`
  module has `net`: `net.host`, `net.join`, `net.leave`, who this machine is (`net.role`, `net.isServer`,
  `net.localPeer`, `net.peers`), ownership (`this.isMine`, `net.setOwner`) and remote calls (`static calls`,
  `this.call`, `net.call` with `net.on`) that the receiver checks for who may call, how often and how large. `static
  runsOn = "server" | "owner"` narrows where a class runs. One code base plays alone, hosted and joined. The commands
  `net.host`, `net.join`, `net.leave`, `net.info`, `net.call` and `net.set_owner` do the same for agents.
- **Client prediction.** `"predict": true` in `Networked` runs a player's character or vehicle on that player's machine
  the moment the key is pressed, with the same script and physics as on the server, which corrects it where they differ;
  what a predicted behaviour spawns appears at once. No netcode in the script: `input.*` answers with the input of the
  entity's owner on the server too. `"rewindHits": true` makes a player's raycasts and overlaps on the server see an
  entity where that player's machine drew it, up to 0.4 s back. `factoria.json` `"network"` takes `prediction` (the web,
  Android and iOS need `true`; an export writes it when a scene or prefab has `predict`) and `predictionHistoryMB`.
- **Rollback and lockstep** ("Games that run the same on every machine"). `net.host` with `mode: "rollback"` or
  `"lockstep"` makes every machine run the whole game, and only inputs and commands travel, for 2 to 4 players. A game
  written for several players at one keyboard with `input.player(n)` plays over the network with no change in its
  scripts. Machines compare their state as they play; a difference ends the match naming the step, the entity, the
  component and the field, and `net.sync_test` finds, on one machine, what in a game would make two disagree. Spectators
  join a match at any time, and `net.replay_save` saves it as an input replay. A match does not depend on the machine:
  every step sees one screen size, language and text scale, `time.scale` starts at 1, and `game.today()` throws inside a
  step. `dropSeconds` is how long a player who went silent is waited for.
- **Ways in.** `net.host` can open a room on a relay (`relay`, `token`, `code`) and answer the local network (`lan`),
  `net.join` takes `{relay, room}`, and `net.discover` lists the games of the local network. A client that loses its
  connection is waited for (`reconnectSeconds`) and comes back by itself with its peer number and its entities. Lobbies
  and quick match (`net.lobby`, `net.quickMatch`): create, list, join by code, data, ready, chat, kick and start.
- **A relay of your own** (`factoria relay`, `net.serve_relay`): host and players behind routers meet there by room
  code, over UDP or WebSocket. It passes on sealed packets, unreadable to it when the client pins the server's key, has
  limits on rooms, peers, bytes and idle time, and runs the lobbies with `--lobbies`. Over UDP the two ends also try to
  reach each other directly.
- **Dedicated server.** `factoria export --server` (`project.export {"server": true}`, Linux, Windows and macOS) writes
  the game as a server with no window, graphics or sound that hosts by itself (`"net": {"server"}` in `factoria.json`),
  logs to standard output and ends cleanly on Ctrl+C or SIGTERM. `net.server.keep` names what it ships whole.
  `factoria_player <project> --server` runs one from a project folder. It keeps the cells of a streamed world loaded
  around every player.
- **The transport.** Encrypted connections over UDP, WebSocket and, for web players, a WebRTC data channel (unordered,
  without retransmission, and back to WebSocket when it does not open or stops carrying): reliable, unreliable and
  sequenced messages, congestion control, limits against a hostile peer, and no external library
  (`docs/NETWORKING_REALTIME.md`). `net.stats` measures connections and `net.simulate` adds delay, jitter and loss on
  purpose, the same way every run. The two ends of a WebRTC channel learn each other's IP address, also behind a relay;
  `"network": {"webrtc": "off"}` leaves the channel out, and `iceServers` names STUN servers (none by default).
- **Games of the local network** ask for what they need: with `"network": {"lan": true}` an export adds the Android
  permissions, the iOS and macOS prompt text (`network.lanPurpose`) and the iOS multicast entitlement, which Apple has
  to grant (`lanIosMulticast: false` leaves it out). `sign.macos` with `distribution: "appStore"` gives the sandbox its
  network entitlements, for `network.hosts` as well.
- **When the host leaves** another player can take its place, with the world it last received, and the rest join it,
  through a relay room or directly: `"network": {"migration": "known"}` or `"full"`, or `net.host({migration})`. Scripts
  hear `netHost`, and `net.leave({end: true})` finishes the session for everybody. Off by default: it changes who a
  player trusts. For `replicate` games, not for rollback or lockstep.
- **Lobbies of the platform.** The Steam plugin offers the same `net.lobby` over Steam's matchmaking, with rich presence
  and invitations (`net.lobby.invite()`, `net.lobby.join({invite})`, the `netInvite` event, `+connect_lobby <id>` or
  `+net_invite <invite>` on the player's command line); any backend plugin can (plugin ABI 7, older plugins load as
  before). Tried against a mock of Steam's library only.
- **Trying it with several players on one machine.** `play.auto` takes `clients` (with `mode` and `net`, a bad network):
  it plays the server and its clients in one process, with one bot per player, and answers with what differs between
  their worlds. Tests have `net.testSession`. The Profiler has a Network tab (bytes, round trip, loss, corrections and
  rollbacks, per peer, entity and field), also for a linked device, where `net.info` and `net.stats` run too.
  `net.check` reads the project and such a session, and lists what will break or cost too much, each with its fix.
- **Turn back time in a running game** (`docs/REWIND.md`). `play.snapshot`, `play.restore`, `play.snapshots`,
  `play.rename` and `play.forget` keep a moment of the game in memory and go back to it, with entities, physics,
  scripts, timers and input. With `runtime.rewind` in the project the game also records its recent past, so
  `play.restore` can go to any step or `secondsAgo` of it, and forward again with `keepLater`. Scripts have
  `game.snapshot`, `game.restore`, `game.rewind(seconds)`, the `restored` event and `static keepOnRestore` for what must
  survive a restore. Some things do not go back (the page lists them), and it is refused while a network session runs.
- **A time bar in the editor**, next to Play, Pause, Step and Stop: drag it to see any moment still kept, press Play to
  go on from there, keep moments under a name and press F8 for one step back. The editor keeps the last 10 seconds
  without any change to the project (Play > Keep the past while playing). A hot reload drops what was kept, and going
  back ends the recording of input of that play session (`inputEnds`).
- New project setting `runtime.scriptClock`: `"fixed"` advances script timers and tweens with the fixed step, so they
  fire at the same step at any frame rate. The default, `"frame"`, behaves as before.
- New examples: `gem-scrum`, where one to four players collect gems and shove each other, from a lobby, hosted or
  on a dedicated server; and `push-duel`, where two push each other at one keyboard or over the network with rollback.
- C++: `Physics::set_query_past` asks queries about poses of the past; `RaycastOptions` has `only` and `without`;
  `fa::crypto` has X25519; `fa/scene/world_snapshot.h` copies, restores and hashes a running world.
- On desktop the script heap lives in a memory block of the engine's own, at no cost in the script benchmarks, and the
  2D physics visits its bodies in one fixed order.
- Fixed: importing, from a behaviour, a name a module does not export no longer makes the engine abort when it closes.
- Fixed: two engines in one process: the second is refused with a reason, where it used to draw with a graphics context
  that died with the first.
