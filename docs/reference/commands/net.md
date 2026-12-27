[Back to the index](../README.md)

# Commands: net

## `net.call` (modifies state)

Since 0.81.0.

Calls another machine of the session as a script's net.call does.

Capabilities: read, state, network

Runs the call `name`, declared by `static calls` of the entity's behaviour or by net.on, with the checks a script gets: an unknown name, or one this machine may not call, fails. With no session, or for a call to the server made on the server, the handler runs at once. Returns {sent: true}; what the handler does is its own. Example: net.call {"name":"fire","entity":"player","args":{"power":3}}

See docs/MULTIPLAYER.md.

| Argument | Type | Required | Description |
|---|---|---|---|
| `name` | string | yes | The call's name. |
| `args` | any | no | What the handler gets, any JSON. |
| `to` | any | no | "server" (default), "owner" (whoever owns the entity), "all" or the number of a peer. |
| `entity` | string | no | The entity the call is about (id or name). |
| `reliable` | boolean | no | Arrives once and in order (default as the call declares). |

## `net.check`

Since 0.81.0.

Find what will break or cost too much in a multiplayer game: its files, and a session of play.auto {clients}.

Capabilities: read

Returns {findings: [{kind, severity, file?, line?, entity?, field?, why, fix}], total, checked, notes}. From the files: openCall (any client may make a call that writes a score or money), foreignWrite (a hook writes a replicated value on every machine), unseenSpawn (spawned on the server only, without Networked), shortRelevance (a distance shorter than the camera sees), unusedCall. With `session` also: desync, entityMismatch (one side lacks an entity), overBudget, noisyField, idleField, unsentField, and the values where a client ended apart from the server. Example: net.check {"session":"auto-1"}

The files are read, not run: scripts are searched for literal names, so a call or a prefab named at run time is not followed, and a script that asks isServer, isMine, owns or role anywhere is trusted. The findings are in a fixed order. See docs/MULTIPLAYER.md, "Finding out what goes wrong".

| Argument | Type | Required | Description |
|---|---|---|---|
| `session` | string | no | A session played by play.auto {clients}: its `session`. |
| `budget` | number | no | Bytes a second one entity may cost for one client (default 2048). |
| `limit` | integer | no | Findings listed at most (1..1000, default 200). |

## `net.command` (modifies state)

Since 0.81.0.

Gives a command of the game's to every machine of a rollback or lockstep match.

Capabilities: read, state

Every machine hears it in the same step, in the same order: game.on('netCommand', ({player, name, args}) => ...). Without a session it is heard at once, as player 0. Returns {sent: true}. Example: net.command {"name":"move","args":{"units":["u1"],"to":[4,2]}}

A command is what a player chose, not the state: a name of 1 to 64 bytes and at most 1024 bytes of JSON. See docs/MULTIPLAYER.md.

| Argument | Type | Required | Description |
|---|---|---|---|
| `name` | string | yes | What the command is. |
| `args` | any | no | What goes with it, any JSON of at most 1024 bytes. |

## `net.discover` (modifies state)

Since 0.81.0.

Looks for games of this project on the local network and lists those that answered.

Capabilities: read, state, network

Waits `seconds`, then returns {games: [{name, players, maxPlayers, version, extra, address}]}; `address` joins with net.join. A host answers when it was started with `lan`. Example: net.discover {}

Scripts have net.discover, which does not stop the game. A web build cannot search; phones need network.lan in factoria.json. See docs/NETWORKING_REALTIME.md.

| Argument | Type | Required | Description |
|---|---|---|---|
| `seconds` | number | no | How long to listen; default 1.5. |

## `net.host` (modifies state)

Since 0.81.0.

Makes this engine the server of a multiplayer session: its world is replicated to who joins.

Capabilities: read, state, network

Listens on UDP, opens a room on a relay (`relay`) or both; `lan` answers who searches the local network. Only entities with a Networked component travel. Without `address` only this machine can connect (127.0.0.1); "*" listens on every address of the machine. Returns {role, addresses, publicKey, relay?, lan?}: a client given the public key accepts no other server. Examples: net.host {"port":7777,"address":"*"}, net.host {"relay":"wss://relay.example.com"}

The server is the engine that runs the game: it simulates, and the clients are told. The key is new for each session. The room's code arrives when the relay answers: net.info gives it (relay.room) and the scripts get netRoom; a relay that refuses ends the session with the reason when nothing else lets players in. Calling net.host again on a running server adds a way in. See docs/MULTIPLAYER.md.

| Argument | Type | Required | Description |
|---|---|---|---|
| `port` | integer | no | UDP port; default 7777, 0 takes a free one. |
| `address` | string | no | Address to listen on; default 127.0.0.1 (this machine only), "*" every address. |
| `radius` | number | no | How far from a client's entities an entity with relevance distance still travels; 0 (default) is no limit, or the camera load radius of a streamed world. |
| `grabReach` | number | no | Replicate mode: how far (m) a grabbable may be from something a client owns for it to take it in an XR hand; 0 is no limit, default 6. |
| `rigMaxSpeed` | number | no | Replicate mode: the speed (m/s) a client may move its XROrigin at, with 1.5 seconds of it saved up for a teleport; 0 is no limit, default 20. |
| `rigMaxReach` | number | no | Replicate mode: how far (m) from its XROrigin a client may say its head and hands are; 0 is no limit, default 5. |
| `maxPeers` | integer | no | Clients at once; default 32. |
| `kilobytesPerSecond` | integer | no | State sent to each client at most; default 64. |
| `sendRate` | integer | no | State packets per second at most; default 30. |
| `migration` | string ["off","known","full"] | no | Whether a player takes the server's place when it leaves or dies (mode replicate): with what that player was told (known), or with everything, the first in line being told of it all (full). Default: network.migration of factoria.json; off on a dedicated server. |
| `reconnectSeconds` | integer | no | How long the place of a client whose connection was lost is kept, with its peer number and its entities; it connects again by itself. Default 20; 0 = not at all. |
| `relay` | string | no | A relay to open a room on (net.serve_relay): "host:port" (UDP), "ws://host:port" or "wss://host". Without port or address the room is the only way in. |
| `token` | string | no | The relay's secret, when it asks for one to make a room. |
| `code` | string | no | The room code wanted (6 letters and digits without 0, 1, I, O); default any. |
| `mode` | string ["replicate","rollback","lockstep"] | no | replicate (default): the server simulates and tells. rollback and lockstep: every machine runs the whole game and only inputs travel, for a deterministic game; rollback guesses the others' input and corrects, lockstep waits for it. |
| `players` | integer | no | Rollback and lockstep: players of the match, the host included; it starts when all are in. Default 2. |
| `inputDelay` | integer | no | Rollback: steps between an input and the step it reaches. Lockstep: the least of them, raised with the trip. Default 2. |
| `maxRollback` | integer | no | Rollback: steps that may be taken back before the game waits for the others. Default 8. |
| `seed` | integer | no | Rollback and lockstep: seed of the match's random numbers; 0 (default) takes any. |
| `desync` | string ["stop","continue"] | no | Rollback and lockstep: what happens when two machines' states differ; default stop. |
| `spectatorDelay` | number | no | Rollback and lockstep: seconds a spectator sees the match late, at least, so that nobody playing learns from one what the others do. Default 0. |
| `dropSeconds` | number | no | Rollback and lockstep: seconds the match waits for a player it hears nothing from before it goes on without it; 0 waits for ever. Default 10. |
| `lan` | object | no | Answer who searches the local network (net.discover). Listens on every address unless `address` says otherwise. |

## `net.info`

Since 0.81.0.

The multiplayer session: peers, replicated entities and the bytes each one and each field costs.

Capabilities: read

Returns {role: "off"} without a session, with `disconnected` (why) when the last one ended without net.leave: refused, or the connection lost. A server: {role, tick, peer (its own number: 0, or the one it had when it took a host's place), peers: [{id, joined, team, entities, stateBytes, worldBytes, resentFields, refusedCalls, violations, ackMs, path, transport, connection}], entities: [{netId, id, owner, bytes, fields: [{field, bytes}]}]}. A client: {role, tick, joined, peer, stateBytes, worldBytes, bufferedBytes, rttMs, path, delayTicks, entities: [{netId, id, owner, relevant, bytes}]}. With host migration, both have migration: {mode, heirs, host}. Example: net.info {}

Bytes are the bits of values sent since the session started, rounded up. rttMs and ackMs are measurements, not part of the deterministic simulation. bufferedBytes is about the memory of the values received and not shown yet. path is how that connection's datagrams travel now, as in net.stats: "webrtc" once a web player's data channel carries it. transport and connection name that peer's row of net.stats (the transport and the id of the connection in it). See docs/MULTIPLAYER.md.

| Argument | Type | Required | Description |
|---|---|---|---|
| `device` | any | no | Run it on a game linked to project.live: a devices.list id or ref, or "any". |

## `net.join` (modifies state)

Since 0.81.0.

Joins a multiplayer session: loads the server's scene and follows its world.

Capabilities: read, state, network

Returns {role, server} at once: the connection is made while the game steps, and net.info says when this client has `joined`. Example: net.join {"server":"192.168.1.20:7777"}

Both ends need the same game version, scene and components, or the server refuses and says what differs. See docs/MULTIPLAYER.md.

| Argument | Type | Required | Description |
|---|---|---|---|
| `server` | any | yes | "host:port", "1.2.3.4:port" or "[::1]:port"; or a room of a relay, {"relay": "wss://host", "room": "ABC234"}. |
| `serverKey` | string | no | The publicKey net.host returned (64 hex digits): accept only that server. |
| `spectate` | boolean | no | A rollback or lockstep match: watch instead of play. The inputs since the start are sent and the game is run here, fast until it has caught up. |
| `delay` | number | no | spectate: seconds behind the match, at least. |

## `net.leave` (modifies state)

Since 0.81.0.

Ends the multiplayer session of this engine, as server or client.

Capabilities: read, state

Returns {left}: false when no session was running. A server's clients are disconnected, or go on with one of them as server when it was hosted with migration. Example: net.leave {}

| Argument | Type | Required | Description |
|---|---|---|---|
| `end` | boolean | no | A server with host migration: end the session for everyone instead of handing it over. Default false. |

## `net.lobby.chat` (modifies state)

Since 0.81.0.

Says something to everybody in the lobby.

Capabilities: read, state, network

Returns {}; every member, this one too, gets netLobbyChat. Example: net.lobby.chat {"text":"hi"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `text` | string | yes | 1 to 512 bytes, without control characters. |

## `net.lobby.create` (modifies state)

Since 0.81.0.

Makes a lobby, where players meet before a game, and enters it.

Capabilities: read, state, network

Returns {lobby: {id, code, name, public, maxPlayers, data, owner, members: [{id, name, data, ready}]}, you}. The lobbies are the platform's or your own server's (factoria.json network.lobbies and network.relay). Example: net.lobby.create {"name":"Ana's","maxPlayers":4}

Scripts have net.lobby.create, which answers with a Promise and tells what happens in the lobby by events. See docs/MULTIPLAYER.md.

| Argument | Type | Required | Description |
|---|---|---|---|
| `name` | string | no | The lobby's name, 1 to 64 bytes; default "Lobby". |
| `maxPlayers` | integer | no | Players at most; default 8. |
| `public` | boolean | no | Listed by net.lobby.list and found by net.quick_match; default true. A private one is joined by its code. |
| `data` | object | no | The game's own, seen by who lists it: flat, strings, numbers and booleans, at most 2 KB. |
| `player` | string | no | This player's name in the lobby, 1 to 64 bytes; default "Player". |
| `memberData` | object | no | This player's own data, at most 512 bytes. |
| `server` | string | no | A lobby server instead of factoria.json's: "host:port", "ws://..." or "wss://...". |
| `token` | string | no | The server's secret, when it asks for one to make a lobby. |

## `net.lobby.info`

Since 0.81.0.

The lobby this game is in.

Capabilities: read

Returns {provider, server?, lobby, you, invite?}; lobby is null in none, invite is the last invitation not used yet ({invite, from?}). Example: net.lobby.info {}

## `net.lobby.invite` (modifies state)

Since 0.81.0.

An invitation to this lobby: a text to share, or sent to a friend.

Capabilities: read, state, network

Returns {invite, sent?}: the text another player joins with (net.lobby.join {invite}). On Steam, without `friend` its invite dialog opens in the overlay, and sent says whether it could (or whether the friend was sent it). Example: net.lobby.invite {}

A lobby server of your own has no friends list: share the text. See docs/MULTIPLAYER.md.

| Argument | Type | Required | Description |
|---|---|---|---|
| `friend` | string | no | A friend of the platform to send it to (Steam: the SteamID, 17 digits). |

## `net.lobby.join` (modifies state)

Since 0.81.0.

Enters a lobby by its code or its id.

Capabilities: read, state, network

Returns {lobby, you}. A private lobby is entered by its code only. Example: net.lobby.join {"code":"KQ7RTM"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `code` | string | no | The lobby's code, 6 letters and digits. |
| `id` | integer | no | Or its id, from net.lobby.list. |
| `invite` | string | no | Or an invitation: what net.lobby.invite or a netInvite event gave. |
| `player` | string | no | This player's name in the lobby. |
| `memberData` | object | no | This player's own data, at most 512 bytes. |
| `server` | string | no | A lobby server instead of factoria.json's. |

## `net.lobby.kick` (modifies state)

Since 0.81.0.

Puts a member out of the lobby (owner only).

Capabilities: read, state, network

Returns {}. Example: net.lobby.kick {"member":2}

| Argument | Type | Required | Description |
|---|---|---|---|
| `member` | integer | yes | The id of a member of net.lobby.info. |

## `net.lobby.leave` (modifies state)

Since 0.81.0.

Leaves the lobby.

Capabilities: read, state, network

Returns {}. A lobby passes to its next member when its owner leaves. Example: net.lobby.leave {}

## `net.lobby.list` (modifies state)

Since 0.81.0.

The public lobbies of this game and version that have room.

Capabilities: read, state, network

Returns {lobbies: [{id, code, name, players, maxPlayers, data}]}, at most 50. Example: net.lobby.list {"filter":{"mode":"race"}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `filter` | object | no | Only lobbies whose data has these keys with these values. |
| `limit` | integer | no | Lobbies at most; default 50. |
| `server` | string | no | A lobby server instead of factoria.json's. |

## `net.lobby.set_data` (modifies state)

Since 0.81.0.

Changes the lobby's data, name or visibility (owner only).

Capabilities: read, state, network

Returns {}; every member is told. Example: net.lobby.set_data {"data":{"map":"docks"}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `data` | object | no | The new data, whole. |
| `name` | string | no | The new name. |
| `public` | boolean | no | Whether it is listed. |

## `net.lobby.set_member` (modifies state)

Since 0.81.0.

Changes this player's name, data or readiness in the lobby.

Capabilities: read, state, network

Returns {}; every member is told. Example: net.lobby.set_member {"data":{"car":"red"}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `name` | string | no | The new name. |
| `data` | object | no | The new data, whole, at most 512 bytes. |
| `ready` | boolean | no | Ready to play. |

## `net.lobby.set_ready` (modifies state)

Since 0.81.0.

Says this player is ready to play, or not yet.

Capabilities: read, state, network

Returns {}; every member is told. Example: net.lobby.set_ready {}

| Argument | Type | Required | Description |
|---|---|---|---|
| `ready` | boolean | no | Default true. |

## `net.lobby.start` (modifies state)

Since 0.81.0.

Turns the lobby into a game: this engine hosts and every member joins (owner only).

Capabilities: read, state, network

Hosts through the relay (the lobby server, network.relay or `relay`), or listens on `address` and `port` and gives the members `advertise`. Returns {} once the members were told; the lobby is then gone. Example: net.lobby.start {}

The members join with the server's key, so nobody else passes for it. A server already running is used as it is. See docs/MULTIPLAYER.md.

| Argument | Type | Required | Description |
|---|---|---|---|
| `relay` | string | no | A relay to open the game's room on. |
| `token` | string | no | That relay's secret. |
| `code` | string | no | The room code wanted. |
| `port` | integer | no | Reached directly: the UDP port to listen on (default 7777). |
| `address` | string | no | Reached directly: the address to listen on (default "*"). |
| `advertise` | string | no | Reached directly: the "host:port" the members join, when address does not say it. |
| `radius` | number | no | As in net.host. |
| `grabReach` | number | no | As in net.host. |
| `rigMaxSpeed` | number | no | As in net.host. |
| `rigMaxReach` | number | no | As in net.host. |
| `maxPeers` | integer | no | As in net.host; default the lobby's players. |
| `kilobytesPerSecond` | integer | no | As in net.host. |
| `sendRate` | integer | no | As in net.host. |
| `reconnectSeconds` | integer | no | As in net.host. |

## `net.quick_match` (modifies state)

Since 0.81.0.

Enters the first public lobby that fits, or makes one.

Capabilities: read, state, network

Returns {lobby, you, created}. A lobby fits when its data has the keys of `data` with the same values and, with `players`, holds that many. It is one step of the server: two who ask at once meet. Example: net.quick_match {"players":2,"data":{"mode":"duel"}}

| Argument | Type | Required | Description |
|---|---|---|---|
| `data` | object | no | What the lobby's data has to say; a lobby made has it. |
| `players` | integer | no | The lobby's size; any when left out (8 for a new one). |
| `player` | string | no | This player's name in the lobby. |
| `memberData` | object | no | This player's own data, at most 512 bytes. |
| `server` | string | no | A lobby server instead of factoria.json's. |
| `token` | string | no | The server's secret, when it asks for one to make a lobby. |

## `net.replay_save` (modifies state)

Since 0.81.0.

Saves the rollback or lockstep match being played or watched as an input replay.

Capabilities: read, state, writeProject

The replay holds every player's input and commands since the match started, and is what `factoria run --headless --input <file>` plays: the same project and engine give the same game, and the states they are compared by every 30 steps are checked. Returns {steps, replay, path?}. Example: net.replay_save {"path":"replays/final.json"}

| Argument | Type | Required | Description |
|---|---|---|---|
| `path` | string | no | Also write the replay to this project-relative file (e.g. replays/final.json; absolute paths need writeAnywhere). Path the command writes; the write rules apply (docs/CLI.md, "Paths"). |

## `net.serve_relay` (modifies state)

Since 0.81.0.

Run a relay: rooms by code for games whose host and players cannot reach each other.

Capabilities: read, network

Starts the relay of docs/NETWORKING_REALTIME.md ("A relay") in this process. A host makes a room and is given a code; clients join with it; the relay passes on their datagrams, which are sealed between host and client: when the client pins the host's key (serverKey), the relay cannot read or change them. Two entrances share the rooms: UDP (desktop and mobile games, which also try a straight path to each other: hole punching) and WebSocket (web games, and networks without UDP). The WebSocket one is plain ws: put a TLS terminator in front of it for wss. Returns {running, host, port, webPort, lobbies, tokenRequired, warnings, rooms, peers, forwardedBytes, droppedOverLimit, refused} (and lobbyCount, lobbyPlayers with lobbies). {stop:true} stops it.

The relay lives in the process that runs it: `factoria relay` runs it in the foreground until Ctrl+C; a one-shot `factoria call` ends it when the call returns. A host other than 127.0.0.1 or ::1 needs the publish capability. With a token (tokenEnv or tokenFile) only a host that knows it can make a room; joining needs the room's code. A game that lets players host has to carry the token, so it keeps nobody out who takes the game apart. Each address may hold maxConnectionsPerAddress places and try to make or join 30 rooms a minute; a peer silent for idleSeconds leaves, and a room closes with its host. Calling it again starts over: every room is lost, and the hosts make theirs again with the same code.

| Argument | Type | Required | Description |
|---|---|---|---|
| `host` | string | no | IP address to listen on. 127.0.0.1 (the default) accepts only this computer; 0.0.0.0 every IPv4 interface; * every interface, IPv4 and IPv6. Anything but a loopback address needs the publish capability. Default "127.0.0.1". |
| `port` | integer | no | UDP port. 0 (the default) picks a free one: the result says which. Default 0. |
| `webPort` | integer | no | TCP port of the WebSocket entrance. 0 (the default) picks a free one. Default 0. |
| `web` | boolean | no | false: no WebSocket entrance (web games cannot use this relay). Default true. |
| `tokenEnv` | string | no | Name of the environment variable with the secret a host needs to make a room. It is never printed. |
| `tokenFile` | string | no | File whose first line is that secret (instead of tokenEnv). |
| `origins` | array | no | Web origins whose pages may use the WebSocket entrance ("https://game.example"; "*" for any). Empty: only pages of this computer. Programs that are not web pages are always accepted. |
| `trustedProxies` | array | no | Addresses of TLS terminators in front of the WebSocket entrance: from them the client's address is the one in X-Forwarded-For. Default: the loopback addresses when host is one, else none. |
| `maxRooms` | integer | no | Rooms at a time. Default 100. |
| `maxPeersPerRoom` | integer | no | Clients of one room. Default 16. |
| `maxConnectionsPerAddress` | integer | no | Hosts and clients of one IPv4 address or IPv6 /64. Default 8. |
| `maxKilobytesPerSecondPerRoom` | integer | no | What the relay passes on for one room; the rest is dropped. Default 1024. |
| `idleSeconds` | integer | no | A peer not heard from for this long leaves its room. Default 30. |
| `lobbies` | boolean | no | true: also serve lobbies on the same ports (net.lobby.*, net.quickMatch of games with "network": {"lobbies": "relay"}). In memory only; with a token, only who knows it makes a lobby. Default false. |
| `maxLobbies` | integer | no | Lobbies at a time. Default 1000. |
| `stop` | boolean | no | Stop the relay (instead of starting it). Cannot be combined with the other arguments. Default false. |

## `net.set_owner` (modifies state)

Since 0.81.0.

Gives a replicated entity to a peer of the session (server only).

Capabilities: read, state, network

The entity needs a Networked component. 0 gives it back to the server. Returns {entity, owner}. Example: net.set_owner {"entity":"player-2","peer":2}

| Argument | Type | Required | Description |
|---|---|---|---|
| `entity` | string | yes | The entity (id or name). |
| `peer` | integer | yes | A peer of net.info, or 0 for the server. |

## `net.simulate` (modifies state)

Since 0.81.0.

Makes the engine's real-time network bad on purpose: delay, jitter, loss, duplicates, reorder, bandwidth.

Capabilities: read, state

The conditions are replaced by the ones passed (what is left out is 0, so {} ends the simulation). Delays are one way and apply to what this engine sends and receives, so the round trip grows by twice delayMs; loss, duplicate and reorder are chances from 0 to 1, drawn from `seed`. Without `transport` it applies to every connection, those opened later too. Returns {simulated, transports: [names]}. Example: net.simulate {"delayMs":60,"jitterMs":15,"loss":0.05}

Over UDP the datagrams are lost and delayed under the protocol, which resends, measures and slows down as it would on a real network. Over a transport in memory, whole messages are: a lost reliable message arrives late. Simulate one end: both ends of a connection add up. See docs/NETWORKING_REALTIME.md.

| Argument | Type | Required | Description |
|---|---|---|---|
| `delayMs` | number | no | One-way delay in milliseconds. |
| `jitterMs` | number | no | The delay varies by up to this many milliseconds either way. |
| `loss` | number | no | Chance that a datagram is lost, 0..1. |
| `duplicate` | number | no | Chance that it arrives twice, 0..1. |
| `reorder` | number | no | Chance that it is held back behind later ones, 0..1. |
| `bandwidthKbps` | number | no | Kilobits per second in each direction; 0 is unlimited. |
| `seed` | integer | no | The same seed loses and delays the same way. Default 0. |
| `transport` | string | no | Only this transport (its name in net.stats); without it, all and later ones. |

## `net.stats`

Since 0.81.0.

The engine's real-time connections: who is connected, round trip, loss, bytes, send queue.

Capabilities: read

Returns {transports: [{name, kind, simulated, peers: [{id, address, rttMs, jitterMs, lossPercent, bytesSent, bytesReceived, packetsSent, packetsReceived, packetsLost, queuedBytes, inFlightBytes, congestionWindowBytes, mtu, path, pressure, connectedSeconds}]}]}. `pressure` is how full a send queue is, 0..1. `path` is how this connection's datagrams travel now: "webrtc" for a data channel, else the transport's kind ("udp", "websocket", "relay", "memory"). A number a transport does not measure is 0. `simulated` is what net.simulate set. An empty list means the game has no connection open. Example: net.stats {}

The numbers are measurements of the machine's clock: they are not part of the deterministic simulation, game.state or replays. See docs/NETWORKING_REALTIME.md.

| Argument | Type | Required | Description |
|---|---|---|---|
| `transport` | string | no | Only this transport (its name); without it, all. |
| `device` | any | no | Run it on a game linked to project.live: a devices.list id or ref, or "any". |

## `net.sync_test` (modifies state)

Since 0.81.0.

Runs a scene the way a rollback or lockstep match does and reports what would make two machines disagree.

Capabilities: read, state

Each step is taken back and run again (what a rollback does), and then the whole run is made a second time: the first step, entity, component and field that differ are named, with the likely reasons. Returns {ok, rollback: {checked, ok, step, difference}, twoRuns: {ok, step, difference}, scriptErrors, finalHash, ms}. Example: net.sync_test {"steps": 600, "seed": 7}

The scene that was loaded is loaded again afterwards. Without inputs the players press the game's actions at random. finalHash is the same on every machine and platform for the same project, scene, seed and inputs. The player's saves are neither read nor written: the first run starts with an empty storage kept in memory, the second with what the first one saved, and what was only in memory before is gone. ok is false too when a script threw. See docs/MULTIPLAYER.md.

| Argument | Type | Required | Description |
|---|---|---|---|
| `scene` | string | no | The scene file to run; default the current one. |
| `steps` | integer | no | Fixed steps to run (default 600). |
| `seed` | integer | no | Of the random numbers and of the random input (default 1). |
| `players` | integer | no | How many players press (default 2). |
| `rollback` | boolean | no | Also take every step back and run it again (default true). |
| `random` | boolean | no | Without inputs: the players press at random (default true). |
| `inputs` | array | no | What is pressed, instead of random input. |

