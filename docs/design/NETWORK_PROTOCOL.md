# The real-time protocol

The wire formats and the rules of the transport of `engine/platform/src/net` (version 1): the protocol over UDP, the same
over WebSocket, the relay and LAN discovery. How to use it: [NETWORKING_REALTIME.md](../NETWORKING_REALTIME.md).

## Why it is in fa_platform

It needs sockets (platform code) and the crypto of `fa_core`, and replication, which the runtime holds, must reach it, so
`fa_platform` is the lowest module that fits. The namespace is `fa::net`.

| File | What it holds |
|---|---|
| `include/fa/platform/net/transport.h` | `Transport`, the only thing replication knows |
| `include/fa/platform/net/datagram.h`, `address.h` | `DatagramSocket`, `UdpSocket`, `MemoryNetwork`, addresses |
| `include/fa/platform/net/hub.h` | `NetHub`: the engine's named transports, for `net.stats` and `net.simulate` |
| `src/net/wire.h` | the layout below: the only code that reads hostile bytes before and after decryption |
| `src/net/connection.cpp` | one connection after the handshake |
| `src/net/udp_transport.cpp` | handshake, server and client, limits |
| `src/udp_socket_posix.cpp`, `_win32`, `_web` | the sockets |
| `include/fa/platform/net/stream.h`, `src/stream_socket_*.cpp`, `src/net/memory_stream.cpp` | TCP streams, real and in memory |
| `src/net/websocket_transport.cpp` | WebSocket server and client as datagram sockets |
| `src/net/udp_path.cpp`, `src/net/rtc/path.cpp`, `path_web.cpp` | the WebRTC data channel beside a connection |
| `src/net/rtc/stun, ice, dtls_wire, dtls, sctp, signal` | its protocols, each reading hostile bytes on its own |
| `include/fa/platform/net/relay_protocol.h`, `src/net/relay_link.cpp` | the relay's messages and a peer's link to it |
| `tools/common/src/relay_server.cpp` | the relay server |
| `src/net/lan.cpp` | LAN discovery |

There is no socket thread: `update()` receives, resends and sends on the caller's thread, with the caller's clock, so
tests need no sleeps. The one thread started is the detached one that looks up a host name.

## Datagrams

All integers are little-endian. The first byte is the type: `HELLO` 1, `CHALLENGE` 2, `CONNECT` 3, `ACCEPT` 4,
`REJECT` 5, `DATA` 6 (with `0x80` set in the odd key epochs). Datagrams over 2048 bytes are dropped. A text is a `u8`
length and its bytes.

## Handshake

Every handshake message starts with `u8 type, u32 magic "FAU1" (0x31554146), u16 protocol, 16 bytes clientNonce`.

| Message | From | Then |
|---|---|---|
| `HELLO` | client | text gameVersion (at most 32 bytes), 32 bytes X25519 key of the client, zeros up to 512 bytes |
| `CHALLENGE` | server | `u32 slot`, 16 bytes cookie |
| `CONNECT` | client | text gameVersion, `u32 slot`, 16 bytes cookie, 32 bytes X25519 key of the client, zeros up to 512 |
| `ACCEPT` | server | 32 bytes X25519 key of the server, 32 bytes Ed25519 identity, 64 bytes signature, `u8` features (only when not 0) |
| `REJECT` | server | `u8` reason (`DisconnectReason`), text gameVersion of the server |

- **Features**: bit 0 = this end can open a data channel, bit 1 = it is a browser. `HELLO` and `CONNECT` carry them in
  the last byte of their padding, `ACCEPT` after the signature. An end without them sends zeros or nothing and reads
  none of it, so neither offers the other a channel. They are not part of the transcript: whoever strips them only keeps
  the connection on its socket.
- **Cookie**: the first 16 bytes of `HMAC-SHA256(serverSecret, family u8 || ip 16 || port u16 || scope u32 ||
  clientNonce || client key || slot u32)`, where `slot` is the server's clock in steps of 10 s; the current and the previous slot are
  accepted. The server keeps nothing for a `HELLO`, and no answer is larger than what it answers.
- **Transcript**: `SHA-256(text "factoria udp v1" || u16 protocol || clientNonce || text gameVersion || client key ||
  server key || identity)`.
- **Signature**: Ed25519 by the server over `text "factoria udp v1 server" || transcript`. A client given a public key
  ends the attempt (`BadServer`) if the identity differs; a bad signature is ignored.
- **Keys**: `HKDF-SHA256(secret = X25519 shared, salt = transcript, info = "factoria udp v1 keys", 64 bytes)`: the first
  32 bytes protect what goes to the server, the last 32 what goes to the client. An all-zero shared secret is refused.
- **Versions**: a `HELLO` or `CONNECT` of another protocol version is read up to the game version and answered with
  `REJECT` (`VersionMismatch`), as is another game version; the client says which side is older.
- **Client**: `HELLO` is repeated after 200 ms, growing by half up to 1 s; 2 s without an `ACCEPT` goes back to `HELLO`;
  it gives up after the timeout. Once it has sent a `CONNECT` it takes the `ACCEPT` whenever it comes (its nonce and key
  do not change), so a round trip of more than those 2 s still connects. After `ACCEPT` it sends `PING` every 200 ms until the server's first datagram.
- **Server**: a valid `CONNECT` makes a pending connection that lasts 5 s (a repeated `CONNECT` gets the same
  `ACCEPT`); its first authentic `DATA` makes it a connection. A new connection from an address that has one replaces it.

## Data datagrams

`u8 type, u64 counter`, then the frames sealed with ChaCha20-Poly1305. The 9 bytes of the header are authenticated; the
nonce is 4 zero bytes and the counter. The counter never repeats under a key. A receiver remembers the last 1024
counters and refuses one it has seen or one older than that.

**Rekey.** After `rekeyAfterPackets` datagrams (2^24), and only once something of the current epoch was acknowledged,
the sender moves to `HKDF-SHA256(key, no salt, "factoria udp v1 rekey", 32 bytes)` and flips the `0x80` bit. The
receiver derives the next key when the bit changes, keeps it only if the datagram opens with it, and keeps the previous
key for datagrams sent before the change.

## Frames

The plaintext is a list of frames; the first byte is the type.

| Frame | Type | Body |
|---|---|---|
| `PADDING` | 0x00 | the rest of the datagram (MTU probes) |
| `ACK` | 0x01 | `u64 largest`, `u32 delayUs`, `u8 n` (at most 32), `n` bytes: bit `i` = datagram `largest - i - 1` received |
| `PING` | 0x02 | nothing |
| `CLOSE` | 0x03 | `u8 reason`, text (at most 200 bytes) |
| `SIGNAL` | 0x04 | `u16 length` (at most 1024), signalling of the data channel (below) |
| `MESSAGE` | 0x10 + delivery | `u8 channel` (under 8), `u32 seq`, `u16 length` (at most 1100), data |
| `FRAGMENT` | 0x14 + delivery | `u8 channel`, `u32 seq`, `u16 index`, `u16 count` (2 or more), `u16 length`, data |

Every fragment but the last carries 1100 bytes, so a message of 1 MiB has at most 954.

## Sending

| What | Value |
|---|---|
| Acknowledgement | at the first `update()` 50 ms or more after data, or at the first one after 128 datagrams that ask for one |
| Loss | 3 datagrams acknowledged after it, or older than 1.125 * max(smoothed, latest round trip) + 5 ms |
| Probe timeout | smoothed + max(4 * variation, 1 ms) + 50 ms, doubling up to 2 s |
| Congestion window | from 8 * 1200 bytes to 1 MiB; times 0.7 on loss |
| Pacing | never under 100 KB/s, at most 256 datagrams per update |
| Datagram size | 1200 bytes, then probes of 1452 and 1400; back to 1200 after 3 probe timeouts, or after datagrams larger than 1200 were lost in 3 round trips and none that size got through |
| Order | by priority; within one, unreliable and reliable messages take the first turn in alternate datagrams |
| Close | what is reliable and queued is sent for up to 2 s; then `CLOSE` every 100 ms, up to 10 times, until the peer answers with one |

## Bounds

A sender keeps at most 2048 reliable messages or 2 MiB unacknowledged per connection; a receiver accepts 4096 messages
or 6 MiB of them ahead of what it delivered, and 16 unreliable messages or 2 MiB being reassembled. Both count what has
arrived, not what a fragment announces: the pieces are kept and joined when the message is whole. A peer that breaks
a bound or sends a frame that cannot be read is closed with `ProtocolError`. The limits of a server are in `UdpConfig`:
connections (64), connections per address (4: per IPv4 address, or per /64 of IPv6, a link-local address counting
alone), datagrams per second from one peer (4000) and handshakes per second (100, plus 10 per second per group of
addresses). Only authentic datagrams count against a peer's 4000. The others, which anyone can send from its address,
have a budget of the same size; while that one is empty, only datagrams numbered just after the last authentic one (64
ahead at most) are still opened.

## Over WebSocket

The subprotocol is `factoria.net.v1`; each datagram above is one binary message. The layers above see a
`DatagramSocket`, so nothing else changes. A socket tells them what it is (`transport_kind`), that its connection ended
(`broken`) and which of its addresses closed (`take_closed`): the protocol then ends that peer without waiting for its
timeout. A server's addresses are the client's IP with a number of the connection as its port. A datagram is refused
(as lost) while the unwritten bytes of its connection pass the soft limit, and at the hard limit the connection is closed.
A connection is also closed when it has sent no message 10 s after it opened and, in a relay, when it has been in no room
for 15 s (`DatagramSocket::claim` says which are).

## Over a WebRTC data channel

A connection with a browser at one end (and both `features` bit 0) keeps its socket and gets a second way for its
datagrams: a data channel with `ordered: false`, `maxRetransmits: 0`, `negotiated: true`, id 0 (SCTP stream 0). Each message of the
channel is one datagram of this protocol, unchanged: keys, counters, acknowledgements and channels are the
connection's, so changing way loses nothing and needs no handshake. There is no second reliability layer.

A server offers the channel, and with it its addresses, only to a peer the game has admitted (`Transport::admit`,
which the engine's sessions call when they send their welcome; `UdpConfig::webrtcOnAdmission`, off for a transport used
on its own). Signalling that arrives before waits in the connection (4 messages at most).

**Signalling** travels in `SIGNAL` frames of the connection itself, encrypted and authenticated, over the WebSocket or
relay it opened: nothing of it is read before the handshake is done. Integers here are big-endian:
`u8 version 1, u8 kind` (1 offer, 2 answer, 3 more candidates); an offer or answer has `u8 setup` (1 active, 2 passive,
3 actpass), ufrag, password and the 32 bytes of the certificate's SHA-256; then `u8 count` (at most 8) of
`u8 type` (0 host, 1 server-reflexive, 2 relayed), host (an address or a `.local` name), `u16 port`. A text is a `u8`
length (ufrag 64, password 128, host 64) of a restricted set of characters. The browser side builds the SDP the browser
wants from these fields; nothing else parses SDP from the other end. The browser makes the offer (the client, between two
browsers); the offer is repeated every second until answered, and the answer is sent again when the offer comes again.

**The native end** (`src/net/rtc`) is:

| Layer | What it does |
|---|---|
| STUN (RFC 8489), ICE (RFC 8445) | answers checks authenticated by the password; checks up to 7 candidates signalled (never a `.local` name, which is left to the browser's own check) and, in the eighth place, the address a check came from; a native end signals its cards' IPv4, then IPv6, then loopback, as many as leave room for the STUN servers' answers; consent (RFC 7675) ends it after 30 s; `network.iceServers` are asked where the socket is seen from |
| DTLS 1.2 (RFC 6347) | `ECDHE_ECDSA` with ChaCha20-Poly1305 or AES-128-GCM, X25519 or P-256, extended master secret, `HelloVerifyRequest` before any state; a self-signed P-256 certificate made per connection, checked against the signalled fingerprint both ways; no renegotiation, tickets or compression |
| SCTP (RFC 9260, 8831) | one association, unordered `DATA`, `SACK`, `FORWARD-TSN` for what was lost, `HEARTBEAT`, signed cookie, CRC32c; the RFC's congestion window: what does not fit is dropped, not queued |

A browser may offer DTLS 1.3 as well; it is answered with 1.2, which browsers accept.

**One UDP port** serves both on a native server that listens on UDP: a datagram of this protocol starts with 1 to 6 or
0x86, a STUN message with 0 or 1 and the magic cookie `0x2112A442` at byte 4, a DTLS record with 20 to 63 (RFC 7983).
Where the connection runs over a relay or WebSocket, the native end opens UDP sockets of its own for the channel.

**Choosing the way.** The channel carries while it is open and something arrived by it in the last 3 s; otherwise
datagrams go by the socket. One datagram every 5 s, and every second while an open channel is quiet, goes both ways, and
the replay window drops the second copy: the socket's so that a relay or proxy does not let the connection go (alone on
the slower way it would be taken for lost), the channel's so that a quiet channel is heard again. A datagram over 1150 bytes never goes by the channel, and MTU probing stops there while it is open: with
SCTP, DTLS, UDP and IPv6 around it that stays under 1280 bytes. A path not open after 5 s (each update counts 100 ms at
most, and the answering end counts from the offer on), silent for 10 s, or failed in ICE, DTLS or SCTP is given up for
good: the connection goes on over its socket. A simulated bad network
(`net.simulate`) is on the sockets, so it drops the channels, which are not opened again for those connections. What
STUN and DTLS bring to a server's peer has the rate limit of its datagrams (`maxPacketsPerSecond`), counted apart.

## Relay

Every message starts with `'F' 'R', u8 version 1, u8 type`. `Data` is `u64 session, u16 peer, payload`: 14 bytes around
a datagram of the protocol above, which the relay copies without reading. The rest, in `relay_protocol.h`:

| Step | Messages |
|---|---|
| A stranger | `HELLO` (padded to 512 bytes) → `CHALLENGE`: a cookie, the HMAC of the address, nonce and a time slot under a key of this run. Nothing is kept yet |
| Host | `CREATE` with the cookie and, when the relay has a token, HMAC-SHA256(token, cookie, nonce) → `WELCOME` or `DENIED`. The token is never sent |
| Client | `JOIN` with the cookie and the room's code → `WELCOME` or `DENIED` |
| Living | `PING` every second (`PONG` to a client); `PEERS` tells the host who is in the room, in parts of at most 16 clients (list number, part, parts) so that no datagram needs IP fragments; the host applies a list once it has every part; `LEAVE` |
| Handover | `HEIRS` (session, list number, at most 8 member ids), from the host only: who may `CREATE` the room's code once it is gone (silent 8 s, or left), one every 4 s in order, without the token; the room waits 60 s ([host migration](NETWORK_REPLICATION.md#host-migration)) |
| Hole punching | each side is told the address the relay sees the other at and a token; both send `PUNCH` (token, nonce) there and answer `PUNCHACK` with the same nonce. A side sends its data straight only after its own nonce came back, from the host it punched (the port may differ). Offered only between two addresses of one family |

The relay keeps a session per peer by its number, which only that peer was told, and checks that it comes from the same
address. A peer that lost the relay greets again with the same `member` id and gets its place back; nothing it had is
removed before the new request has passed every check. An update that comes more than a second late counts as one second
of silence, and a straight path that went quiet for 3 s is punched again.

With `lobbies`, the relay also listens with the protocol above on its own entrances: a datagram that does not start
`'F' 'R'` (the protocol's types are 1 to 6, never `'F'`) goes to that transport, with a generated key, whose
`gameVersion` is `lobby 1`. Each message is one JSON object: `{"op", "rid", ...}` from a client, answered by `ok` or
`error` with the same `rid`; `lobby`, `chat`, `left` and `started` arrive on their own. A connection with no `hello`
after 10 s, or in no lobby for 120 s, is disconnected.

## LAN discovery

`'F' 'L', u8 version 1, u8 type (1 query, 2 answer), u64 nonce, text game id`. A query is padded to 512 bytes. An answer
adds `u64 instance, u16 port, u16 players, u16 maxPlayers, text name, text version, u16 length, extra`, and is never
longer than the query. A host answers its game's id to private, link-local and loopback addresses; a browser takes
answers with the nonce of one of its last 8 questions, asks every 0.9 to 1.1 s, lists at most 64 hosts and at most 4
from one address (an IPv6 /64, a link-local one whole), and when the list is full gives a newcomer the place of the address that holds the most.
Port 47777, groups 239.255.70.65 and ff02::4641.

## Testing

`engine/platform/tests/test_net.cpp` runs the protocol over `MemoryNetwork` with `SimulatedSocket` and a clock of its
own, and once over real sockets on 127.0.0.1 and ::1; `test_net_websocket.cpp`, `test_net_lan.cpp` and
`tools/common/tests/relay_test.cpp` (with a NAT in memory) do the same for the rest, never beyond the loopback.
`tools/fuzz/targets/` has `udp_transport`, `websocket`, `relay_protocol`, `relay`, `lan`, and for the data channel
`stun`, `dtls_record`, `dtls_handshake`, `sctp` and `signalling`. `test_rtc_*.cpp` check each layer against published
vectors and our two ends against each other through a lossy, reordering network in memory, and the path change with
nothing lost.
