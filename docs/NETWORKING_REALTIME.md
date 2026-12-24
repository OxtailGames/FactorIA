# Real-time connections

The engine has a transport of its own over UDP for the traffic that a real-time game sends many times a second: a
connection stays open between a server and its clients, everything in it is encrypted, and each message is sent either so
that it arrives or so that it is never late. It uses no external library. For web requests and WebSocket connections see
[NETWORKING.md](NETWORKING.md).

**In this version it is C++ engine code.** Game scripts cannot open a connection, and nothing in the engine opens one by
itself. What scripts and tools can use today are the two commands [below](#seeing-and-breaking-the-network), which act on
the connections the engine holds (none, until some engine code adds one).

This page: [what it gives](#what-it-gives) | [using it from C++](#using-it-from-c)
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
it has: UDP, a pair joined in memory (`make_memory_pair()`), or either of them behind a simulated bad network.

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
datagrams. Try a game at 100 ms and 5 % loss before anyone else does. Both are development commands: the playable web
player leaves them out.

In C++ the same is `Transport::simulate`, `make_simulated_transport` (for a transport that cannot simulate by itself) and
`SimulatedSocket` (datagrams, under the protocol). `MemoryNetwork` gives sockets that never leave the process, for tests.

## Platforms

| Platform | UDP transport | What the game needs |
|---|---|---|
| Windows, macOS, Linux | yes | A server: the system's firewall may ask the player, and the port must be reachable. A sandboxed macOS app needs the `com.apple.security.network.client` entitlement (`.server` to listen). |
| Android | yes | The `INTERNET` permission: the export adds it to a game that declares `network.hosts`, otherwise list it in `export.android.permissions`. |
| iOS | yes | Talking to a device on the same network asks the player, and needs `NSLocalNetworkUsageDescription` in Info.plist: the export does not write it for this transport (a plugin's `infoPlist` can). iOS can take the socket of an app in the background away, and the transport does not notice: when the app comes back, create the transport again. |
| Web | no | A browser has no UDP: opening a socket returns an error that says so. Use [WebSocket](NETWORKING.md#8-websocket). |

`network.hosts` of `factoria.json` governs `http.fetch` and `websocket`; this transport does not read it.

## Limits

- The transport runs when `update()` is called (no thread of its own for sockets), so a frame can add up to a frame of
  time to the round trip, and a game that stops updating for longer than the timeout is disconnected.
- A client whose address changes (Wi-Fi to mobile data) is not followed: it connects again.
- On a path that loses much (30 %), the congestion window shrinks to its floor of 8 datagrams per round trip, about
  96 KB/s at 100 ms. Keep real-time traffic well under that.
- There is no discovery of servers on the local network, no relay and no hole punching: the client needs an address it
  can reach.
