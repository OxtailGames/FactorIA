# Real-time connections

The engine has a transport of its own for the traffic that a real-time game sends many times a second: a connection
stays open between a server and its clients, everything in it is encrypted, and each message is sent either so that it
arrives or so that it is never late. It runs over UDP, over WebSocket (which a web build has) or through a relay that
brings together players behind routers, and hosts on the same network can be found without typing an address. It uses no
external library. For web requests and plain WebSocket connections see [NETWORKING.md](NETWORKING.md).

**In this version it is C++ engine code.** Game scripts cannot open a connection. What uses it in the engine is
[multiplayer replication](MULTIPLAYER.md), started by `net.host` or `net.join`. Tools also have the two commands
[below](#seeing-and-breaking-the-network), which act on the connections the engine holds.

This page: [what it gives](#what-it-gives) | [using it from C++](#using-it-from-c)
| [over WebSocket](#over-websocket) | [web players over WebRTC](#web-players-over-webrtc) | [a relay](#a-relay) | [on the local network](#on-the-local-network)
| [seeing and breaking the network](#seeing-and-breaking-the-network) | [platforms](#platforms) | [limits](#limits).

## What it gives

**Four ways to send**, each with 8 channels (order is kept per delivery and channel) and 4 priorities:

| `Delivery` | Arrives | Order | Use it for |
|---|---|---|---|
| `ReliableOrdered` | always, once | the order it was sent | chat, spawning, anything that must happen |
| `ReliableUnordered` | always, once | as soon as it can | independent facts: a score, a pickup |
| `Unreliable` | maybe, never twice | any | effects, voice |
| `UnreliableSequenced` | maybe, never twice | an old one is dropped | positions, where only the newest matters |

A message may be up to 1 MiB; one larger than a datagram is split and put together again. A reliable message is sent
again until it is acknowledged; an unreliable one that could not be sent for half a second is thrown away.

**The network is treated as what it is.** The transport measures the round trip and its variation, finds what was lost,
slows down when the path is full (a congestion window) and spreads what it sends over time, looks for the largest
datagram the path carries, keeps a quiet connection alive, ends a silent one (10 s by default) and says why a connection
ended: closed here or there, timeout, another version (and which side is older), the wrong server, server full, a broken
protocol, or a connection that could not start.

**Security.** Every datagram after the handshake is encrypted and authenticated, a datagram sent again is refused, and
the keys are replaced as the connection goes on. A server has a key of its own (`NetIdentity`): **give the client the
public key**. Without it the client accepts any server, so someone on the path can put themselves in the middle. A
server keeps nothing for an address until it has proved it receives there, its answer is never larger than the question,
and it limits connections per address, packets per second and the memory of each connection.

The [wire format](design/NETWORK_PROTOCOL.md) is a design document (repository only, not in the binary).

## Using it from C++

Code that moves messages works with a `fa::net::Transport` (`fa/platform/net/transport.h`) and does not know which one
it has: UDP, WebSocket, a room on a relay, a pair joined in memory (`make_memory_pair()`), or any of them behind a
simulated bad network.

```cpp
#include "fa/platform/net/udp_transport.h"

fa::net::UdpConfig config;
config.gameVersion = "1.2.0";  // both ends must run the same one
auto identity = fa::net::NetIdentity::generate();  // keep the seed with the server
auto server = fa::net::listen_udp({fa::net::Address::any(fa::net::Address::Family::IPv4, 7777)}, *identity, config);
auto client = fa::net::connect_udp("play.example.com:7777", identity->publicKey, config);
fa::net::PeerId serverPeer = 0;

// Once a frame, on one thread:
(*client)->update(fa::net::clock_us());
fa::net::Event event;
while ((*client)->poll(event)) {
    if (event.type == fa::net::Event::Type::Connected) serverPeer = event.peer;
}
std::array<fa::u8, 12> position{};
if (serverPeer != 0)
    (*client)->send(serverPeer, position, {.delivery = fa::net::Delivery::UnreliableSequenced, .channel = 1});
```

`NetIdentity::generate`, `listen_udp`, `connect_udp` and `send` return a `Result`: check it before using the value.
`connect_udp` never waits: a host name is looked up on a thread of its own, and a name that does not resolve or a server
that does not answer arrives as a `Disconnected` event. `send` fails when the peer's queue is full (8 MiB by default); `pressure(peer)` says how full it is, from 0 to 1, so that what can wait is
held back before that.

## Over WebSocket

A web build has no UDP. The same protocol (handshake, encryption, server key, channels, messages) also runs over
WebSocket, one datagram in each binary message, with a server of the engine's own:

```cpp
#include "fa/platform/net/websocket_transport.h"

fa::net::WebSocketServerOptions web;
web.origins = {"https://game.example"};  // the pages that may connect; none = only pages of this computer
auto server = fa::net::listen_websocket({fa::net::Address::any(fa::net::Address::Family::IPv4, 7779)}, web, *identity,
                                        config);
auto client = fa::net::connect_websocket("wss://game.example/play", identity->publicKey, config);  // web too
```

**What TCP changes.** Everything written arrives, in order, so nothing is lost on the way; it is delayed behind the older
bytes. To keep that delay short, old unreliable messages are dropped from the sender's own queue before they are written:
while the connection takes no more, the transport treats it as a full path, slows down, and an unreliable message not sent
within half a second is thrown away, as over UDP. A lost packet on the real path still holds everything behind it, so use
UDP wherever there is one.

The server limits connections (256), connections per address (8), the time to finish the handshake (10 s) and the bytes
a client that does not read may leave unsent (1 MiB, then it is disconnected); it pings every 10 s and closes a
connection silent for 30 s. It speaks plain `ws://`. A page served over `https` can only open `wss://`: put a TLS
terminator (your web server or load balancer) in front, and list its address in `trustedProxies` so that the limits per
address count the client's (`X-Forwarded-For`) and not the terminator's: without it every web player shares the 8 places
of one address, and the log says so when that happens to a loopback or private one. A native client may use `ws://` or
`wss://`. A connection that has sent no message 10 s after it opened is closed, whatever pings it answers.

## Web players over WebRTC

A web player starts on WebSocket, and a moment later its connection moves to a **WebRTC data channel**: real datagrams
between the browser and the host, without order or retransmission, so a lost packet no longer holds what follows. It
needs nothing from the game. (The small web player of playable ads leaves it out.) It is the same connection, with the same keys and channels: nothing is lost in the move, and
if the channel does not open within 5 s (of running time: a long load does not count), or goes quiet, the datagrams go
by WebSocket; a quiet one that speaks again within 10 s carries again. It works when a browser
is at either end: a web client with a native host or dedicated server, and a native client with a web host.

`net.info` and `net.stats` give each connection's `path`: `webrtc`, or the transport's kind (`relay`, `websocket`,
`udp`). Turn it off for a game with:

```json
"network": {"webrtc": "off"}
```

**Whether a direct path exists** depends on the network. The browser must be able to reach the host's UDP port, or the
host the browser: a host or dedicated server with a public address, or two machines of one network. Behind routers, name
STUN servers of your choice so that each end learns the address it is seen at (none are named by default):

```json
"network": {"iceServers": ["stun:stun.example.com:3478"]}
```

**Who learns which addresses.** The two ends of a channel are told each other's, inside the encrypted connection, so
a relay cannot read them. A native end sends the addresses of its network cards, a public one among them when it has
one, and with a STUN server the address that one saw it at. A browser hides its cards' addresses behind `.local` names,
but whoever its packets reach sees the address they come from. So two players who meet through a relay can learn each
other's IP address, also with no STUN server named; a STUN server learns it too. A host sends its addresses only to a
player its session has let in, never to one it refuses. Say this in your privacy policy. `"webrtc": "off"` takes away only the data
channel: two native players who meet through a relay still try to reach each other directly and see each other's
address. In C++ `holePunching = false` turns off both, and leaves the addresses to the relay.

Where no direct path exists (a symmetric NAT, a firewall that blocks UDP) the connection stays on the relay. There is no
TURN: the relay already does that job. A host that receives the players needs its UDP port open (its own port when it
listens on UDP, otherwise one the system chose), and the system's firewall may ask.

## A relay

Two players behind home routers usually cannot reach each other. A relay is a program on a public address that both
connect out to: the host asks it for a room and gets a code of 6 letters and digits, the players join with that code, and
the relay passes their datagrams on. What passes is the transport's own encryption: give the clients the host's public
key (`serverKey`), as with a direct connection, and the relay cannot read or change it. A client that does not pin the
key accepts whoever answers as the host, and a dishonest relay could put itself in between.

```cpp
#include "fa/platform/net/relay.h"

fa::net::RelayOptions options;
options.server = "relay.example.com:7778";  // UDP; "wss://relay.example.com" on the web
auto server = fa::net::host_via_relay(options, *identity, config);
// (*server)->room_code() once it is there: show it to the player who hosts.

options.code = "K7PQ2M";  // what the other player typed
auto client = fa::net::join_via_relay(options, hostPublicKey, config);
```

Over UDP the two ends also try to reach each other straight (hole punching: the relay tells each the address it sees the
other at, and both send to it). Where the routers allow it the traffic leaves the relay; where they do not (a symmetric
NAT on either side), it keeps going through it. `route(peer)` says which, and so does the `address` in `net.stats`. A web
peer is always relayed (its datagrams may still take a [data channel](#web-players-over-webrtc) around the relay). Punching and data channels show each player the other's IP address: `holePunching = false` turns both off and keeps them hidden.

If the relay stops answering, both ends try again for `reconnectSeconds` (30) and get their room and their place back
when it returns, also after a restart. The connection between the players is the transport's, and ends after
`timeoutSeconds` (10) with nothing from the other end: that one rules. A relay back with a few of those seconds to spare (coming back into the room takes one to
three) goes unnoticed by the game;
after a longer outage the players have been disconnected, the host still has the room with its code, and they join again
with `join_via_relay`. Peers that reach each other straight stay connected without the relay. A hitch of one end (a long
load) is not counted as the others' silence.

### Hosting a relay

```
FACTORIA_RELAY_TOKEN="a long random text" factoria relay --host "*" --origins https://game.example
```

`factoria relay` listens on UDP 7778 and WebSocket 7779 until Ctrl+C or SIGTERM; a script or an AI runs the command
`net.serve_relay` (and stops it with `{"stop": true}`). It listens on 127.0.0.1 unless `host` says otherwise. It is a
tool of the engine: no game ships with it.

- Open UDP 7778 in the firewall. For the web, put TLS in front of port 7779 (`wss://`) and say where the terminator
  connects from. One on the same machine:

  ```
  factoria relay --host "*" --origins https://game.example --trusted-proxies 127.0.0.1,::1
  ```

  Without `--trusted-proxies`, on a relay that listens beyond 127.0.0.1, every web player counts as the terminator's
  address and they share its 8 places.
- With a token (`--token-env`, `--token-file` or `FACTORIA_RELAY_TOKEN`), only a host that knows it makes rooms; joining
  needs the code only. The token is never printed. A game that lets its players host has to carry the token, so anyone
  who takes it out of the game can make rooms on your relay: it keeps strangers out, not determined ones. Change it if it
  is abused.
- Limits, all adjustable: 100 rooms, 16 players per room (at most 32), 8 hosts and clients per address, 1 MiB/s passed on
  per room (one client gets half of it while others send), 30 attempts per minute from one address, an IPv6 one counted
  by its /64, a link-local one whole (so that codes cannot be guessed by trying; a player coming back to their own place is not counted), 30 s of
  silence before a peer leaves. A WebSocket connection in no room for 15 s is closed. A room ends when its host leaves,
  unless the game uses [host migration](MULTIPLAYER.md#host-migration): then, if one of
  the players the host named is in it, it waits up to a minute for one of them, and counts as one of the 8 places of the
  address that made it.

- `--lobbies` (command: `lobbies`) also runs [lobbies](MULTIPLAYER.md#lobbies-and-matchmaking) on the same two
  ports, at most `--max-lobbies` (1000) of them. A game names the relay in `"network": {"relay": "host:port"}`; for that
  an Android export asks for `INTERNET` and a Mac App Store signature for `com.apple.security.network.client`.
  `net.serve_relay {"status": true}` counts lobbies and their players.

## On the local network

A host can be listed by the others on the same network, with no server and no address to type:

```cpp
#include "fa/platform/net/lan.h"

fa::net::lan::Advert advert;
advert.name = "Ana's race";
advert.version = "1.2.0";
advert.players = 1;
advert.maxPlayers = 4;
advert.port = 7777;  // where listen_udp listens
auto host = fa::net::lan::Host::open("com.example.race", advert);  // the `id` of factoria.json
(*host)->update(fa::net::clock_us());                              // once a frame

auto browser = fa::net::lan::Browser::open("com.example.race");  // when the list opens; drop it when it closes
(*browser)->update(fa::net::clock_us());
for (const fa::net::lan::FoundHost& found : (*browser)->hosts())
    show(found.advert.name, found.address.to_string());  // connect_udp takes the address
```

The browser asks about once a second by multicast and broadcast on every network card (16 at most, IPv4 first), over
IPv4 and IPv6 (UDP port 47777), and forgets a host silent for 5 s. It lists at most 64 hosts and at most 4 from one
address, and keeps showing one address of a host while that one answers. A host announces nothing on its own: it answers questions for its game's id, only to
private and link-local addresses, about 20 answers per second at most and never with more bytes than the question. A name is at
most 64 bytes, a version 32 and `extra` 256; text with control characters or bad UTF-8 is refused. **A list entry is what
a stranger on the network says**: it proves nothing about who runs that server. To be sure, ship the server's public key
or exchange it some other way.

`Host::open` and `Browser::open` look at the network cards again every 5 s and follow what changed (Wi-Fi turned on after
the game started). After 2 s without an `update` they open their sockets anew, because iOS takes away those of an app in
the background without saying so. On Android each holds a Wi-Fi multicast lock for as long as it exists, which costs
battery: drop the object when the app is paused (the engine's app events `Suspended` and `Resumed`) and open it again.

In `factoria.json`, a game that does this says so:

```json
"network": { "lan": true }
```

That makes an Android export ask for `INTERNET` and `CHANGE_WIFI_MULTICAST_STATE`, and an iOS or macOS export say why the
game looks on the local network (`NSLocalNetworkUsageDescription`: `network.lanPurpose`, or "Finds players of this game
on your local network."; `network.purpose` belongs to the privacy policy and is not used). For the Mac App Store
`sign.macos` adds the sandbox entitlements `com.apple.security.network.client` and `.server`; without them a sandboxed
app finds nobody and says nothing about it. On iOS it also
asks for the entitlement `com.apple.developer.networking.multicast`, which Apple grants on request for one App ID: a
device build signed without the grant fails. `"lanIosMulticast": false` leaves it out, and then an iOS device neither
finds nor is found (a player can still type an address or a relay code). Guest networks and some routers stop multicast
and broadcast between devices: offer a way in by address or code too. A web build cannot do any of this.

**Android 17.** An app with `export.android.targetSdk` 37 or higher may not touch the local network until the player
allows it (the permission `ACCESS_LOCAL_NETWORK`, shown with the other "nearby devices" permissions). With `network.lan`
the export declares it, and on an Android 17 device `Host::open`, `Browser::open`, `listen_udp` and a `connect_udp` to a
numeric address of the local network show the system's dialog when it is not granted (a host name does not: it is not
known yet to be local). They do not wait for the answer. If the player says no, the list stays empty, nobody finds the host, and a
connection to an address of the local network fails too; a connection over the internet, such as through a relay,
still works. A game that connects to a machine of the local network by its address also needs `network.lan` there. With
a lower `targetSdk` (the default is 36) Android asks nothing and nothing changes.

## Seeing and breaking the network

A transport added to the engine's `NetHub` (`engine.net_hub().add("game", std::move(transport))`) is measured and can be
made bad on purpose:

```
net.stats {}
net.simulate {"delayMs": 60, "jitterMs": 15, "loss": 0.05, "seed": 7}
net.simulate {}
```

`net.stats` lists each transport and each of its connections: round trip, jitter, loss, bytes and datagrams, what waits
to be sent, the congestion window, the datagram size found and how full the send queue is. `net.simulate` sets the delay,
jitter, loss, duplicates, reorder and bandwidth of what this engine sends and receives (the delay is one way, so the
round trip grows by twice `delayMs`); `{}` puts the real network back. The same seed, traffic and clock lose the same
datagrams. A connection's [data channel](#web-players-over-webrtc) is closed for the rest of that connection, so that
all of it goes through the bad network. Try a game at 100 ms and 5 % loss before anyone else does. Both are development commands: the playable web
player leaves them out.

In C++ the same is `Transport::simulate`, `make_simulated_transport` (for a transport that cannot simulate by itself) and
`SimulatedSocket` (datagrams, under the protocol). `MemoryNetwork` gives sockets that never leave the process, for tests.

## Platforms

| Platform | UDP | WebSocket | Relay | LAN discovery | What the game needs |
|---|---|---|---|---|---|
| Windows, macOS, Linux | yes | client and server | UDP or WebSocket | yes | The system's firewall may ask the player; a server's port must be reachable. A sandboxed macOS app needs the `com.apple.security.network.client` entitlement (`.server` to listen): `sign.macos` adds them for `network.hosts`, `network.relay` and `network.lan`. |
| Android | yes | client and server | UDP or WebSocket | yes | The `INTERNET` permission: the export adds it for `network.hosts`, `network.relay` or `network.lan`, otherwise list it in `export.android.permissions`. The local network with `targetSdk` 37: see "On the local network". |
| iOS | yes | client and server | UDP or WebSocket | yes, with Apple's grant | Talking to a device on the same network asks the player (`NSLocalNetworkUsageDescription`, written for `network.lan`). |
| Web | WebRTC data channel only | client | WebSocket, then a data channel when one opens | no | A server or relay reachable by `wss://` when the page is `https`. A content security policy that limits the page must allow WebRTC. |

iOS can take the sockets of an app in the background away. A connection over WebSocket or a relay then ends or is made
again (a relay gets the room back); a UDP socket opened by `connect_udp` or `listen_udp` is not reopened: when the app
comes back, create the transport again.

`network.hosts` of `factoria.json` governs `http.fetch` and `websocket`; the transports here do not read it
(`network.relay` only says where lobbies and game rooms are).

## Limits

- The transport runs when `update()` is called (no thread of its own for sockets), so a frame can add up to a frame of
  time to the round trip, and a game that stops updating for longer than the timeout is disconnected.
- A client whose address changes (Wi-Fi to mobile data) is not followed: it connects again.
- On a path that loses much (30 %), the congestion window shrinks to its floor of 8 datagrams per round trip, about
  96 KB/s at 100 ms. Keep real-time traffic well under that.
- There are no accounts and no ratings: [lobbies](MULTIPLAYER.md#lobbies-and-matchmaking) list public games and match
  players, a room is known by its code only.
- A web player whose network lets no data channel through stays on WebSocket, over TCP.
- A data channel carries datagrams of up to 1150 bytes, and each costs 57 to 65 bytes more than over UDP (the headers
  of SCTP and DTLS).
