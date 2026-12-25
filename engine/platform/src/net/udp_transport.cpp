// The handshake and the table of connections over the Connection of connection.h.
//
//   client                                server
//   HELLO (512 bytes)          ->         nothing kept: a cookie made from the address and a secret
//                              <-         CHALLENGE (cookie)
//   CONNECT (cookie, X25519)   ->         checks the cookie, the limits; keys; signs the exchange
//                              <-         ACCEPT (X25519, identity, signature)
//   DATA (first encrypted)     ->         only now the connection exists for the game
#include "fa/platform/net/udp_transport.h"

#include <algorithm>
#include <array>
#include <cstring>
#include <map>
#include <mutex>
#include <thread>

#include "connection.h"
#include "udp_path.h"
#include "fa/core/detail/ed25519_internal.h"
#include "fa/platform/net/lan.h"
#include "fa/platform/net/simulator.h"
#include "multicast_lock.h"
#include "wire.h"

namespace fa::net {
namespace {

constexpr u64 kPendingLifeUs = 5'000'000;
constexpr u64 kCookieSlotUs = 10'000'000;
constexpr std::size_t kMaxEventBytes = 32u << 20;  // beyond it the sockets are not read until the game polls
constexpr int kDatagramsPerSocket = 4096;          // per update
constexpr std::size_t kRateBuckets = 256;

constexpr std::string_view kTranscript = "factoria udp v1";
constexpr std::string_view kSigned = "factoria udp v1 server";
constexpr std::string_view kKeys = "factoria udp v1 keys";

struct Keys {
    crypto::Key toServer{}, toClient{};
};

struct Exchange {
    wire::Nonce16 clientNonce{};
    std::string_view gameVersion;
    crypto::X25519Key clientEphemeral{}, serverEphemeral{};
    crypto::Ed25519PublicKey identity{};
};

crypto::Digest transcript(const Exchange& x) {
    std::vector<u8> bytes;
    wire::Writer w{bytes};
    w.text(kTranscript);
    w.u16_(wire::kProtocolVersion);
    w.bytes(x.clientNonce);
    w.text(x.gameVersion);
    w.bytes(x.clientEphemeral);
    w.bytes(x.serverEphemeral);
    w.bytes(x.identity);
    return crypto::sha256(bytes);
}

std::vector<u8> signed_message(const crypto::Digest& hash) {
    std::vector<u8> bytes;
    wire::Writer w{bytes};
    w.text(kSigned);
    w.bytes(hash);
    return bytes;
}

Result<Keys> derive_keys(const crypto::X25519Key& shared, const crypto::Digest& hash) {
    auto material = crypto::hkdf_sha256(shared, hash, crypto::as_bytes(kKeys), 64);
    if (!material.ok()) return material.error();
    Keys keys;
    std::memcpy(keys.toServer.data(), material->data(), 32);
    std::memcpy(keys.toClient.data(), material->data() + 32, 32);
    crypto::secure_zero(material->data(), material->size());
    return keys;
}

ConnectionConfig connection_config(const UdpConfig& c) {
    ConnectionConfig out;
    out.timeoutUs = u64(std::clamp(c.timeoutSeconds, 0.1, 3600.0) * 1e6);
    out.keepAliveUs = u64(std::clamp(c.keepAliveSeconds, 0.05, 1800.0) * 1e6);
    out.maxQueuedBytes = std::max(c.maxQueuedBytes, kMaxMessageBytes);
    out.rekeyAfterPackets = std::max(c.rekeyAfterPackets, 2u);
    return out;
}

Result<void> check_config(const UdpConfig& c) {
    if (c.gameVersion.size() > wire::kMaxVersionBytes)
        return make_error("net: the game version '" + c.gameVersion + "' is longer than 32 bytes",
                          "Send a short one, as \"1.4.0\".");
    return {};
}

struct TokenBucket {
    double tokens = 0;
    u64 atUs = 0;
    bool used = false;

    bool has(u64 nowUs, double perSecond, double burst) {
        if (!used) {
            tokens = burst;
            atUs = nowUs;
            used = true;
        }
        tokens = std::min(burst, tokens + perSecond * double(nowUs - atUs) / 1e6);
        atUs = nowUs;
        return tokens >= 1;
    }
    bool take(u64 nowUs, double perSecond, double burst) {
        if (!has(nowUs, perSecond, burst)) return false;
        tokens -= 1;
        return true;
    }
};

// What a client's socket binds to: no other machine reaches it when the server is on this one.
Address bind_for(const Address& server) {
    return server.is_loopback() ? Address::loopback(server.family, 0) : Address::any(server.family, 0);
}

struct SocketSender final : Connection::Sender {
    SimulatedSocket& socket;
    const Address& to;
    PathLink* path;  // the connection's data channel, which takes what it can
    u64 nowUs;
    SocketSender(SimulatedSocket& s, const Address& a, PathLink* channel = nullptr, u64 now = 0)
        : socket(s), to(a), path(channel), nowUs(now) {}
    void datagram(std::span<const u8> data) override {
        if (!path || !path->send(data, nowUs)) socket.send(to, data);
    }
};

Event disconnected(PeerId peer, DisconnectReason reason, std::string text) {
    Event e;
    e.type = Event::Type::Disconnected;
    e.peer = peer;
    e.reason = reason;
    e.text = std::move(text);
    return e;
}

Event connected(PeerId peer) {
    Event e;
    e.type = Event::Type::Connected;
    e.peer = peer;
    return e;
}

// What both ends share: the sockets, the clock and the events.
class UdpBase : public UdpTransport {
public:
    std::string_view kind() const override { return sockets_.empty() ? "udp" : sockets_[0]->transport_kind(); }

    bool poll(Event& out) override { return events_.pop(out); }

    bool can_simulate() const override { return true; }
    bool simulate(const Conditions& conditions, u64 seed) override {
        conditions_ = conditions;
        seed_ = seed;
        for (std::size_t i = 0; i < sockets_.size(); ++i) sockets_[i]->set_conditions(conditions, seed + i);
        return true;
    }

    std::vector<Address> local_addresses() const override {
        std::vector<Address> out;
        for (const auto& s : sockets_)
            for (const Address& a : s->local_addresses()) out.push_back(a);
        return out;
    }

    std::size_t pending_count() const override { return 0; }

protected:
    void add_socket(std::unique_ptr<DatagramSocket> socket) {
        sockets_.push_back(std::make_unique<SimulatedSocket>(std::move(socket)));
        if (conditions_.any()) sockets_.back()->set_conditions(conditions_, seed_ + sockets_.size() - 1);
    }
    void tick(u64 nowUs) {
        now_ = std::max(now_, nowUs);
        for (auto& s : sockets_) s->advance(now_);
    }
    void flush() {
        for (auto& s : sockets_) s->flush();
    }

    std::vector<std::unique_ptr<SimulatedSocket>> sockets_;
    EventQueue events_;
    u64 now_ = 0;
    Conditions conditions_;
    u64 seed_ = 0;
};

// ---- server --------------------------------------------------------------------------------------------------------

class Server final : public UdpBase {
public:
    Server(std::vector<std::unique_ptr<DatagramSocket>> sockets, const NetIdentity& identity, const UdpConfig& config,
           const std::array<u8, 32>& secret)
        : identity_(identity), config_(config), secret_(secret), paths_(config_) {
        for (auto& s : sockets) add_socket(std::move(s));
        for (const auto& s : sockets_)
            if (s->transport_kind() == "udp") paths_.share(*s);
    }

    ~Server() override {
        for (auto& [id, p] : peers_) {
            SocketSender out(*sockets_[p.socket], p.address);
            if (!p.connection->dead()) p.connection->abort(DisconnectReason::Remote, "the server closed", now_, out);
        }
        flush();
        crypto::secure_zero(identity_.seed);
        crypto::secure_zero(secret_);
    }

    void update(u64 nowUs) override {
        tick(nowUs);
        for (std::size_t i = 0; i < sockets_.size(); ++i) {
            Address from;
            for (int n = 0; n < kDatagramsPerSocket && events_.bytes < kMaxEventBytes; ++n) {
                if (!sockets_[i]->receive(from, datagram_)) break;
                handle(i, from);
            }
            gone_.clear();
            sockets_[i]->take_closed(gone_);
            for (const Address& a : gone_) drop(a);
        }
        paths_.advance(now_);
        {
            Address from;
            for (int n = 0; n < kDatagramsPerSocket && paths_.receive(from, datagram_); ++n) channel_udp(from);
        }
        for (auto it = peers_.begin(); it != peers_.end();) {
            Peer& p = it->second;
            update_path(p);
            SocketSender out(*sockets_[p.socket], p.address, p.path.get(), now_);
            p.connection->update(now_, out);
            it = p.connection->dead() ? erase(it) : std::next(it);
        }
        for (auto it = pending_.begin(); it != pending_.end();)
            it = now_ - it->second.createdUs > kPendingLifeUs ? pending_.erase(it) : std::next(it);
        flush();
        paths_.flush();
    }

    Result<void> send(PeerId peer, std::span<const u8> data, const SendOptions& options) override {
        const auto it = peers_.find(peer);
        if (it == peers_.end() || it->second.reported)
            return make_error("net: no connected peer " + std::to_string(peer));
        return it->second.connection->send(data, options, now_);
    }

    void admit(PeerId peer) override {
        const auto it = peers_.find(peer);
        if (it != peers_.end()) it->second.admitted = true;
    }

    void disconnect(PeerId peer, std::string_view text) override {
        const auto it = peers_.find(peer);
        if (it == peers_.end() || it->second.reported) return;
        Peer& p = it->second;
        p.connection->close(text, now_);
        p.reported = true;
        events_.push(disconnected(peer, DisconnectReason::Local, std::string(text)));
        SocketSender out(*sockets_[p.socket], p.address);
        p.connection->update(now_, out);  // the game may not call update() again
        flush();
    }

    bool simulate(const Conditions& conditions, u64 seed) override {
        // The simulator is on the sockets: nothing may go round it.
        if (conditions.any())
            for (auto& [id, p] : peers_) end_path(p);
        return UdpBase::simulate(conditions, seed);
    }

    void close(std::string_view text) override {
        closed_ = true;
        pending_.clear();
        for (const PeerId id : peers()) disconnect(id, text);
    }

    std::vector<PeerId> peers() const override {
        std::vector<PeerId> out;
        for (const auto& [id, p] : peers_)
            if (!p.reported) out.push_back(id);
        return out;
    }

    std::optional<PeerStats> stats(PeerId peer) const override {
        const auto it = peers_.find(peer);
        if (it == peers_.end() || it->second.reported) return std::nullopt;
        PeerStats s = it->second.connection->stats(now_);
        s.address = sockets_[it->second.socket]->describe(it->second.address);
        s.dataChannel = it->second.path && it->second.path->carrying(now_);
        return s;
    }

    double pressure(PeerId peer) const override {
        const auto it = peers_.find(peer);
        return it == peers_.end() ? 0.0 : it->second.connection->pressure();
    }

    std::size_t pending_count() const override { return pending_.size(); }
    Address peer_address(PeerId peer) const override {
        const auto it = peers_.find(peer);
        return it == peers_.end() || it->second.reported ? Address{} : it->second.address;
    }

private:
    struct Peer {
        Address address;
        std::size_t socket = 0;
        wire::Nonce16 clientNonce{};
        std::unique_ptr<Connection> connection;
        TokenBucket packets;  // authentic datagrams
        TokenBucket junk;     // the others, which anyone can send from the peer's address
        u8 features = 0;      // of the client's handshake
        bool channelTried = false;
        bool admitted = false;    // by the game (UdpConfig::webrtcOnAdmission)
        TokenBucket channelUdp;   // STUN and DTLS datagrams
        TokenBucket channelJunk;  // DTLS that proved to be nobody's
        std::unique_ptr<PathLink> path;
        bool reported = false;  // its Disconnected event is out; it lives on until the close is sent
    };
    struct Pending {
        std::size_t socket = 0;
        PeerId id = 0;
        wire::Nonce16 clientNonce{};
        u8 features = 0;
        std::vector<u8> accept;  // to answer a CONNECT that is sent again
        std::unique_ptr<Connection> connection;
        u64 createdUs = 0;
    };

    void end_path(Peer& p) {
        if (!p.path) return;
        p.path.reset();
        p.connection->limit_datagram(0);
    }

    // The peer's data channel: made once, dropped when it fails, and what came by it handled.
    void update_path(Peer& p) {
        const bool in = p.admitted || !config_.webrtcOnAdmission;
        if (!p.channelTried && !p.reported && in && !conditions_.any()) {
            p.channelTried = true;
            p.path = PathLink::make(config_, p.features, true, paths_);
        }
        if (!p.path) return;
        p.path->update(*p.connection, now_);
        SocketSender out(*sockets_[p.socket], p.address, p.path.get(), now_);
        const double rate = std::max(config_.maxPacketsPerSecond, 1);
        for (int n = 0; n < kDatagramsPerSocket && events_.bytes < kMaxEventBytes && !p.connection->dead(); ++n) {
            if (!p.path->receive(channelDatagram_)) break;
            if (p.packets.take(now_, rate, rate)) (void)p.connection->receive(channelDatagram_, now_, events_, out);
        }
        if (p.path->failed()) end_path(p);
    }

    // STUN or DTLS from a UDP socket: the channel it belongs to takes it; one that is nobody's is dropped.
    void channel_udp(const Address& from) {
        if (!is_channel_datagram(datagram_)) return;
        // Anyone can send these from a peer's address and checking them costs, so there are two budgets, as for the
        // datagrams of the socket: what is the peer's spends its own (twice the limit of its datagrams: each may come
        // with an acknowledgement of ours), and the rest another, without which only what looks like the peer's next
        // is looked at. A forger does not silence the channel.
        const double rate = std::max(config_.maxPacketsPerSecond, 1);
        for (auto& [id, p] : peers_) {
            if (!p.path || !p.channelUdp.has(now_, 2 * rate, 2 * rate)) continue;
            if (!p.channelJunk.has(now_, rate, rate) && !p.path->likely_udp(datagram_)) continue;
            const rtc::UdpInput was = p.path->input_udp(from, datagram_, now_);
            if (was == rtc::UdpInput::NotMine) continue;
            if (was == rtc::UdpInput::Mine)
                (void)p.channelUdp.take(now_, 2 * rate, 2 * rate);
            else
                (void)p.channelJunk.take(now_, rate, rate);
            return;
        }
    }

    std::map<PeerId, Peer>::iterator erase(std::map<PeerId, Peer>::iterator it) {
        Peer& p = it->second;
        if (!p.reported) events_.push(disconnected(it->first, p.connection->reason(), p.connection->reason_text()));
        const auto at = byAddress_.find(p.address);
        if (at != byAddress_.end() && at->second == it->first) byAddress_.erase(at);
        return peers_.erase(it);
    }

    // The link under a peer's address ended: the peer is gone with it. A peer that closed said so first; one that did
    // not was lost (Timeout), and a session waits for it to come back.
    void drop(const Address& address) {
        pending_.erase(address);
        const auto known = byAddress_.find(address);
        if (known == byAddress_.end()) return;
        const auto it = peers_.find(known->second);
        if (it == peers_.end()) return;
        if (!it->second.reported && !it->second.connection->dead()) {
            events_.push(disconnected(it->first, DisconnectReason::Timeout, "the peer's connection closed"));
            it->second.reported = true;
        }
        erase(it);
    }

    void reply(std::size_t socket, const Address& to, const wire::Handshake& m) {
        std::vector<u8> bytes;
        wire::encode_handshake(m, bytes);
        sockets_[socket]->send(to, bytes);
    }

    void reject(std::size_t socket, const Address& to, const wire::Nonce16& nonce, DisconnectReason code) {
        wire::Handshake m;
        m.type = wire::kReject;
        m.protocol = wire::kProtocolVersion;
        m.clientNonce = nonce;
        m.code = u8(code);
        m.gameVersion = config_.gameVersion;
        reply(socket, to, m);
    }

    wire::Nonce16 cookie(const Address& from, const wire::Nonce16& nonce, const crypto::X25519Key& ephemeral,
                         u32 slot) const {
        std::vector<u8> bytes;
        wire::Writer w{bytes};
        w.u8_(u8(from.family));
        w.bytes(from.ip);
        w.u16_(from.port);
        w.u32_(from.scope);
        w.bytes(nonce);
        w.bytes(ephemeral);
        w.u32_(slot);
        const crypto::Digest mac = crypto::hmac_sha256(secret_, bytes);
        wire::Nonce16 out{};
        std::memcpy(out.data(), mac.data(), out.size());
        return out;
    }

    void handle(std::size_t socket, const Address& from) {
        if (datagram_.empty()) return;
        if ((datagram_[0] & ~wire::kKeyPhase) == wire::kData) {
            on_data(from);
            return;
        }
        if (is_channel_datagram(datagram_) && sockets_[socket]->transport_kind() == "udp") {
            channel_udp(from);
            return;
        }
        wire::Handshake m;
        if (closed_ || !wire::decode_handshake(datagram_, m) || (m.type != wire::kHello && m.type != wire::kConnect))
            return;
        if (m.protocol != wire::kProtocolVersion || m.gameVersion != config_.gameVersion) {
            reject(socket, from, m.clientNonce, DisconnectReason::VersionMismatch);
            return;
        }
        const u32 slot = u32(now_ / kCookieSlotUs);
        if (m.type == wire::kHello) {
            wire::Handshake challenge;
            challenge.type = wire::kChallenge;
            challenge.protocol = wire::kProtocolVersion;
            challenge.clientNonce = m.clientNonce;
            challenge.slot = slot;
            challenge.cookie = cookie(from, m.clientNonce, m.ephemeral, slot);
            reply(socket, from, challenge);
            return;
        }
        connect(socket, from, m, slot);
    }

    void connect(std::size_t socket, const Address& from, const wire::Handshake& m, u32 slot) {
        if (m.slot != slot && m.slot + 1 != slot) return;
        const wire::Nonce16 expected = cookie(from, m.clientNonce, m.ephemeral, m.slot);
        if (!crypto::constant_time_equal(expected, m.cookie)) return;
        // From here the sender is known to receive at this address.
        const auto waiting = pending_.find(from);
        if (waiting != pending_.end() && waiting->second.clientNonce == m.clientNonce) {
            sockets_[socket]->send(from, waiting->second.accept);
            return;
        }
        const auto known = byAddress_.find(from);
        if (known != byAddress_.end()) {
            const auto peer = peers_.find(known->second);
            if (peer != peers_.end() && peer->second.clientNonce == m.clientNonce) return;  // a late copy
        }
        std::size_t total = 0, sameHost = 0;
        for (const auto& [id, p] : peers_) {
            if (p.address == from) continue;  // it would be replaced
            ++total;
            sameHost += p.address.same_host(from) ? 1u : 0u;
        }
        for (const auto& [address, p] : pending_) {
            if (address == from) continue;
            ++total;
            sameHost += address.same_host(from) ? 1u : 0u;
        }
        if (total >= std::size_t(std::max(config_.maxConnections, 0)) ||
            sameHost >= std::size_t(std::max(config_.maxConnectionsPerAddress, 0))) {
            reject(socket, from, m.clientNonce, DisconnectReason::ServerFull);
            return;
        }
        // A fixed table: what an address can cost does not grow with the number of addresses.
        u64 host = u64(from.family);
        for (std::size_t i = 0; i < from.host_bytes(); ++i) host = (host ^ from.ip[i]) * 1099511628211ull;
        const double perSecond = std::max(config_.maxHandshakesPerSecond, 1);
        if (!hostRate_[std::size_t(host % kRateBuckets)].take(now_, 10, 20) ||
            !totalRate_.take(now_, perSecond, 2 * perSecond))
            return;

        Exchange x;
        x.clientNonce = m.clientNonce;
        x.gameVersion = config_.gameVersion;
        x.clientEphemeral = m.ephemeral;
        x.identity = identity_.publicKey;
        crypto::X25519Key ephemeral{};
        if (!crypto::random_bytes(ephemeral).ok()) return;
        x.serverEphemeral = crypto::x25519_public_key(ephemeral);
        auto shared = crypto::x25519_shared_secret(ephemeral, m.ephemeral);
        crypto::secure_zero(ephemeral);
        if (!shared.ok()) return;
        const crypto::Digest hash = transcript(x);
        auto keys = derive_keys(*shared, hash);
        crypto::secure_zero(*shared);
        if (!keys.ok()) return;

        wire::Handshake accept;
        accept.type = wire::kAccept;
        accept.protocol = wire::kProtocolVersion;
        accept.clientNonce = m.clientNonce;
        accept.ephemeral = x.serverEphemeral;
        accept.identity = x.identity;
        accept.signature = crypto::detail::ed25519_sign_with_seed(identity_.seed, signed_message(hash));
        accept.features = PathLink::features(config_);

        Pending p;
        p.socket = socket;
        p.id = nextPeer_++;
        p.clientNonce = m.clientNonce;
        p.features = m.features;
        p.createdUs = now_;
        wire::encode_handshake(accept, p.accept);
        p.connection =
            std::make_unique<Connection>(p.id, keys->toClient, keys->toServer, connection_config(config_), now_);
        sockets_[socket]->send(from, p.accept);
        pending_[from] = std::move(p);
    }

    void on_data(const Address& from) {
        const auto known = byAddress_.find(from);
        if (known != byAddress_.end()) {
            const auto it = peers_.find(known->second);
            if (it != peers_.end()) {
                Peer& p = it->second;
                const double rate = std::max(config_.maxPacketsPerSecond, 1);
                // Only authentic datagrams spend the peer's budget, so that what a forger sends from its address does
                // not silence it. The rest have their own; while that one is empty only a datagram numbered as the
                // peer's next ones is still looked at.
                if (!p.packets.has(now_, rate, rate)) return;
                if (p.junk.has(now_, rate, rate) || p.connection->next_in_line(datagram_)) {
                    SocketSender out(*sockets_[p.socket], p.address);
                    if (p.connection->receive(datagram_, now_, events_, out)) {
                        (void)p.packets.take(now_, rate, rate);
                        if (p.connection->dead()) erase(it);
                        return;
                    }
                    (void)p.junk.take(now_, rate, rate);
                }
            }
        }
        const auto waiting = pending_.find(from);
        if (waiting == pending_.end()) return;
        Pending& pending = waiting->second;
        SocketSender out(*sockets_[pending.socket], from);
        EventQueue first;
        if (!pending.connection->receive(datagram_, now_, first, out)) return;
        // The client has the keys: the connection exists. It takes the place of an older one of the same address.
        const auto old = byAddress_.find(from);
        if (old != byAddress_.end()) {
            const auto it = peers_.find(old->second);
            if (it != peers_.end()) {
                if (!it->second.reported)
                    events_.push(disconnected(it->first, DisconnectReason::Timeout,
                                              "replaced by a new connection from the same address"));
                it->second.reported = true;
                erase(it);
            }
        }
        const PeerId id = pending.id;
        Peer peer;
        peer.address = from;
        peer.socket = pending.socket;
        peer.clientNonce = pending.clientNonce;
        peer.features = pending.features;
        peer.connection = std::move(pending.connection);
        pending_.erase(waiting);
        events_.push(connected(id));
        for (Event& e : first.events) events_.push(std::move(e));
        byAddress_[from] = id;
        const auto it = peers_.emplace(id, std::move(peer)).first;
        if (it->second.connection->dead()) erase(it);
    }

    NetIdentity identity_;
    UdpConfig config_;
    std::array<u8, 32> secret_;
    PathSockets paths_;  // before the peers, whose channels send through it
    std::vector<u8> channelDatagram_;
    std::map<PeerId, Peer> peers_;
    std::map<Address, PeerId> byAddress_;
    std::map<Address, Pending> pending_;
    std::array<TokenBucket, kRateBuckets> hostRate_{};
    TokenBucket totalRate_;
    PeerId nextPeer_ = 1;
    bool closed_ = false;
    std::vector<u8> datagram_;
    std::vector<Address> gone_;
};

// ---- client --------------------------------------------------------------------------------------------------------

struct Resolve {
    std::mutex mutex;
    bool done = false;
    std::vector<Address> addresses;
    std::string error;
};

class Client final : public UdpBase {
public:
    Client(const std::optional<crypto::Ed25519PublicKey>& serverKey, const UdpConfig& config)
        : serverKey_(serverKey), config_(config), paths_(config_) {}

    ~Client() override {
        abort("closed");
        flush();
        crypto::secure_zero(ephemeral_);
    }

    Result<void> start() {
        auto a = crypto::random_bytes(nonce_);
        if (!a.ok()) return a;
        auto b = crypto::random_bytes(ephemeral_);
        if (!b.ok()) return b;
        publicEphemeral_ = crypto::x25519_public_key(ephemeral_);
        return {};
    }
    void use(std::unique_ptr<DatagramSocket> socket, const Address& server) {
        add_socket(std::move(socket));
        server_ = server;
        state_ = State::Hello;
    }
    void resolve(const std::string& host, u16 port) {
        hostName_ = host;
        resolve_ = std::make_shared<Resolve>();
        std::thread([state = resolve_, host, port] {
            auto result = resolve_blocking(host, port);
            const std::lock_guard<std::mutex> lock(state->mutex);
            if (result.ok())
                state->addresses = std::move(*result);
            else
                state->error = result.error().message;
            state->done = true;
        }).detach();
    }

    void update(u64 nowUs) override {
        tick(nowUs);
        if (state_ == State::Closed) {
            flush();
            return;
        }
        if (!started_) {
            started_ = true;
            startUs_ = now_;
        }
        if (state_ == State::Resolving && !resolved()) return;
        Address from;
        for (int n = 0; n < kDatagramsPerSocket && events_.bytes < kMaxEventBytes; ++n) {
            if (state_ == State::Closed || !sockets_[0]->receive(from, datagram_)) break;
            if (from == server_) handle();
        }
        if (state_ != State::Closed) {
            const std::string why = sockets_[0]->broken();
            if (!why.empty()) {
                lost(why);
                flush();
                return;
            }
        }
        if (state_ == State::Open || state_ == State::Closing) {
            update_path();
            SocketSender out(*sockets_[0], server_, path_.get(), now_);
            connection_->update(now_, out);
            if (connection_->dead()) ended();
        } else if (state_ != State::Closed) {
            handshake_timers();
        }
        flush();
        paths_.flush();
    }

    bool simulate(const Conditions& conditions, u64 seed) override {
        if (conditions.any()) end_path();  // the simulator is on the socket: nothing may go round it
        return UdpBase::simulate(conditions, seed);
    }

    Result<void> send(PeerId peer, std::span<const u8> data, const SendOptions& options) override {
        if (peer != 1 || state_ != State::Open) return make_error("net: not connected to a server");
        return connection_->send(data, options, now_);
    }

    void disconnect(PeerId peer, std::string_view text) override {
        if (peer == 1) close(text);
    }

    void close(std::string_view text) override {
        if (state_ == State::Open) {
            events_.push(disconnected(1, DisconnectReason::Local, std::string(text)));
            state_ = State::Closing;
            connection_->close(text, now_);
            SocketSender out(*sockets_[0], server_);
            connection_->update(now_, out);  // the game may not call update() again
            flush();
        } else if (state_ != State::Closed && state_ != State::Closing) {
            fail(DisconnectReason::Local, std::string(text));
        }
    }

    std::vector<PeerId> peers() const override {
        return state_ == State::Open ? std::vector<PeerId>{1} : std::vector<PeerId>{};
    }
    Address peer_address(PeerId peer) const override {
        return peer == 1 && state_ == State::Open ? server_ : Address{};
    }
    std::optional<PeerStats> stats(PeerId peer) const override {
        if (peer != 1 || state_ != State::Open) return std::nullopt;
        PeerStats s = connection_->stats(now_);
        s.address = sockets_[0]->describe(server_);
        s.dataChannel = path_ && path_->carrying(now_);
        return s;
    }
    double pressure(PeerId peer) const override {
        return peer == 1 && state_ == State::Open ? connection_->pressure() : 0.0;
    }

private:
    enum class State : u8 { Resolving, Hello, Connect, Open, Closing, Closed };

    void end_path() {
        if (!path_) return;
        path_.reset();
        connection_->limit_datagram(0);
    }

    void update_path() {
        if (!channelTried_ && state_ == State::Open && !conditions_.any()) {
            channelTried_ = true;
            path_ = PathLink::make(config_, serverFeatures_, false, paths_);
        }
        if (!path_) return;
        paths_.advance(now_);
        Address from;
        for (int n = 0; n < kDatagramsPerSocket && paths_.receive(from, datagram_); ++n)
            if (is_channel_datagram(datagram_)) (void)path_->input_udp(from, datagram_, now_);
        path_->update(*connection_, now_);
        SocketSender out(*sockets_[0], server_, path_.get(), now_);
        for (int n = 0; n < kDatagramsPerSocket && events_.bytes < kMaxEventBytes && !connection_->dead(); ++n) {
            if (!path_->receive(datagram_)) break;
            (void)connection_->receive(datagram_, now_, events_, out);
        }
        if (path_->failed()) end_path();
    }

    void abort(std::string_view text) {
        if ((state_ != State::Open && state_ != State::Closing) || connection_->dead()) return;
        SocketSender out(*sockets_[0], server_);
        connection_->abort(DisconnectReason::Remote, text, now_, out);
    }
    void fail(DisconnectReason reason, std::string text) {
        state_ = State::Closed;
        events_.push(disconnected(1, reason, std::move(text)));
    }
    // The link under the connection ended (a stream that closed): no goodbye can be sent or will come.
    void lost(const std::string& why) {
        if (state_ == State::Open)
            events_.push(disconnected(1, DisconnectReason::Timeout, "the connection was lost: " + why));
        else if (state_ != State::Closing)
            events_.push(disconnected(1, DisconnectReason::Failed, why));
        state_ = State::Closed;
    }
    void ended() {
        if (state_ == State::Open) events_.push(disconnected(1, connection_->reason(), connection_->reason_text()));
        state_ = State::Closed;
    }

    bool resolved() {
        std::vector<Address> addresses;
        std::string error;
        {
            const std::lock_guard<std::mutex> lock(resolve_->mutex);
            if (resolve_->done) {
                addresses = resolve_->addresses;
                error = resolve_->error;
            } else if (now_ - startUs_ >= connection_config(config_).timeoutUs) {
                error = "cannot resolve the host '" + hostName_ + "': no answer from the name server";
            } else {
                return false;
            }
        }
        if (error.empty()) {
            // IPv4 first: a name with an IPv6 address on a machine without IPv6 would only time out.
            std::stable_sort(addresses.begin(), addresses.end(), [](const Address& a, const Address& b) {
                return a.family == Address::Family::IPv4 && b.family != Address::Family::IPv4;
            });
            auto socket = UdpSocket::open(bind_for(addresses.front()));
            if (socket.ok()) {
                use(std::move(*socket), addresses.front());
                return true;
            }
            error = socket.error().message;
        }
        fail(DisconnectReason::Failed, error);
        return false;
    }

    wire::Handshake message(u8 type) const {
        wire::Handshake m;
        m.type = type;
        m.protocol = wire::kProtocolVersion;
        m.clientNonce = nonce_;
        m.gameVersion = config_.gameVersion;
        m.ephemeral = publicEphemeral_;
        m.features = PathLink::features(config_);
        return m;
    }

    void send_handshake() {
        sockets_[0]->send(server_, request_);
        nextSendUs_ = now_ + intervalUs_;
        intervalUs_ = std::min<u64>(intervalUs_ * 3 / 2, 1'000'000);
    }

    void handshake_timers() {
        if (now_ - startUs_ >= connection_config(config_).timeoutUs) {
            fail(DisconnectReason::Timeout, "no answer from " + sockets_[0]->describe(server_));
            return;
        }
        // The cookie may have expired or the server restarted: ask again from the start.
        if (state_ == State::Connect && now_ - connectUs_ >= 2'000'000) {
            state_ = State::Hello;
            request_.clear();
        }
        if (state_ == State::Hello && request_.empty()) {
            wire::encode_handshake(message(wire::kHello), request_);
            intervalUs_ = 200'000;
            nextSendUs_ = now_;
        }
        if (now_ >= nextSendUs_) send_handshake();
    }

    void handle() {
        if (datagram_.empty()) return;
        if ((datagram_[0] & ~wire::kKeyPhase) == wire::kData) {
            if (state_ != State::Open && state_ != State::Closing) return;
            SocketSender out(*sockets_[0], server_);
            connection_->receive(datagram_, now_, events_, out);
            if (connection_->dead()) ended();
            return;
        }
        wire::Handshake m;
        if ((state_ != State::Hello && state_ != State::Connect) || !wire::decode_handshake(datagram_, m) ||
            m.clientNonce != nonce_)
            return;
        if (m.type == wire::kReject) {
            rejected(m);
        } else if (m.type == wire::kChallenge && state_ == State::Hello) {
            wire::Handshake c = message(wire::kConnect);
            c.slot = m.slot;
            c.cookie = m.cookie;
            wire::encode_handshake(c, request_);
            state_ = State::Connect;
            askedToConnect_ = true;
            connectUs_ = now_;
            intervalUs_ = 200'000;
            send_handshake();
        } else if (m.type == wire::kAccept && askedToConnect_) {
            // Also one that answers an earlier CONNECT, after the client went back to HELLO: with a round trip of more
            // than the wait, no other would ever be in time. Every CONNECT has the same nonce and ephemeral key.
            accepted(m);
        }
    }

    void rejected(const wire::Handshake& m) {
        if (m.code == u8(DisconnectReason::ServerFull)) {
            fail(DisconnectReason::ServerFull, "the server takes no more connections");
            return;
        }
        if (m.code != u8(DisconnectReason::VersionMismatch)) return;
        const std::string theirs = wire::printable_text(m.gameVersion), ours = config_.gameVersion;
        std::string text;
        if (m.protocol != wire::kProtocolVersion) {
            const std::string numbers =
                "server " + std::to_string(m.protocol) + ", this game " + std::to_string(wire::kProtocolVersion);
            text = m.protocol < wire::kProtocolVersion
                       ? "the server runs an older network protocol (" + numbers + "): update the server"
                       : "this game runs an older network protocol (" + numbers + "): update the game";
        } else {
            const int order = compare_versions(theirs, ours);
            const std::string both = "server version '" + theirs + "', this game '" + ours + "'";
            text = order < 0   ? "the server is older than this game (" + both + "): update the server"
                   : order > 0 ? "this game is older than the server (" + both + "): update the game"
                               : "the versions differ (" + both + "): both must run the same one";
        }
        fail(DisconnectReason::VersionMismatch, text);
    }

    void accepted(const wire::Handshake& m) {
        if (serverKey_ && m.identity != *serverKey_ &&
            std::find(config_.acceptKeys.begin(), config_.acceptKeys.end(), m.identity) == config_.acceptKeys.end()) {
            fail(DisconnectReason::BadServer,
                 "the server's key is " + crypto::hex_encode(m.identity) + ", not the one expected");
            return;
        }
        Exchange x;
        x.clientNonce = nonce_;
        x.gameVersion = config_.gameVersion;
        x.clientEphemeral = publicEphemeral_;
        x.serverEphemeral = m.ephemeral;
        x.identity = m.identity;
        const crypto::Digest hash = transcript(x);
        // A signature that does not fit is someone else's doing: keep waiting for the server's own answer.
        if (!crypto::ed25519_verify(m.identity, signed_message(hash), m.signature)) return;
        auto shared = crypto::x25519_shared_secret(ephemeral_, m.ephemeral);
        if (!shared.ok()) return;
        auto keys = derive_keys(*shared, hash);
        crypto::secure_zero(*shared);
        if (!keys.ok()) return;
        connection_ = std::make_unique<Connection>(1, keys->toServer, keys->toClient, connection_config(config_), now_);
        connection_->confirm();
        serverFeatures_ = m.features;
        state_ = State::Open;
        events_.push(connected(1));
    }

    std::optional<crypto::Ed25519PublicKey> serverKey_;
    UdpConfig config_;
    Address server_;
    State state_ = State::Resolving;
    std::shared_ptr<Resolve> resolve_;
    std::string hostName_;
    bool started_ = false;
    u64 startUs_ = 0, connectUs_ = 0, nextSendUs_ = 0, intervalUs_ = 200'000;
    wire::Nonce16 nonce_{};
    crypto::X25519Key ephemeral_{}, publicEphemeral_{};
    bool askedToConnect_ = false;
    std::vector<u8> request_;
    std::unique_ptr<Connection> connection_;
    PathSockets paths_;
    std::unique_ptr<PathLink> path_;  // after paths_, which it sends through
    u8 serverFeatures_ = 0;
    bool channelTried_ = false;
    std::vector<u8> datagram_;
};

}  // namespace

Result<NetIdentity> NetIdentity::generate() {
    crypto::Ed25519Seed made{};
    auto ok = crypto::random_bytes(made);
    if (!ok.ok()) return ok.error();
    return from_seed(made);
}

NetIdentity NetIdentity::from_seed(const crypto::Ed25519Seed& secretSeed) {
    return NetIdentity{secretSeed, crypto::detail::ed25519_public_from_seed(secretSeed)};
}

int compare_versions(std::string_view a, std::string_view b) {
    const auto digit = [](char c) { return c >= '0' && c <= '9'; };
    std::size_t i = 0, j = 0;
    while (i < a.size() && j < b.size()) {
        if (digit(a[i]) && digit(b[j])) {
            std::size_t x = i, y = j;
            while (x < a.size() && digit(a[x])) ++x;
            while (y < b.size() && digit(b[y])) ++y;
            std::string_view m = a.substr(i, x - i), n = b.substr(j, y - j);
            while (m.size() > 1 && m.front() == '0') m.remove_prefix(1);
            while (n.size() > 1 && n.front() == '0') n.remove_prefix(1);
            if (m.size() != n.size()) return m.size() < n.size() ? -1 : 1;
            if (m != n) return m < n ? -1 : 1;
            i = x;
            j = y;
        } else {
            if (a[i] != b[j]) return a[i] < b[j] ? -1 : 1;
            ++i;
            ++j;
        }
    }
    const bool aLeft = i < a.size(), bLeft = j < b.size();
    return aLeft == bLeft ? 0 : (aLeft ? 1 : -1);
}

Result<std::unique_ptr<UdpTransport>> UdpTransport::listen(std::vector<std::unique_ptr<DatagramSocket>> sockets,
                                                           const NetIdentity& identity, const UdpConfig& config) {
    auto ok = check_config(config);
    if (!ok.ok()) return ok.error();
    if (sockets.empty() || std::any_of(sockets.begin(), sockets.end(), [](const auto& s) { return s == nullptr; }))
        return make_error("net: a server needs a socket");
    std::array<u8, 32> secret{};
    auto random = crypto::random_bytes(secret);
    if (!random.ok()) return random.error();
    return std::unique_ptr<UdpTransport>(std::make_unique<Server>(std::move(sockets), identity, config, secret));
}

Result<std::unique_ptr<UdpTransport>> UdpTransport::connect(std::unique_ptr<DatagramSocket> socket,
                                                            const Address& server,
                                                            const std::optional<crypto::Ed25519PublicKey>& serverKey,
                                                            const UdpConfig& config) {
    auto ok = check_config(config);
    if (!ok.ok()) return ok.error();
    if (!socket || !server.valid() || server.port == 0) return make_error("net: a client needs a socket and a server");
    auto client = std::make_unique<Client>(serverKey, config);
    auto started = client->start();
    if (!started.ok()) return started.error();
    client->use(std::move(socket), server);
    return std::unique_ptr<UdpTransport>(std::move(client));
}

Result<std::unique_ptr<UdpTransport>> listen_udp(const std::vector<Address>& addresses, const NetIdentity& identity,
                                                 const UdpConfig& config) {
    std::vector<std::unique_ptr<DatagramSocket>> sockets;
    if (std::any_of(addresses.begin(), addresses.end(), [](const Address& a) { return !a.is_loopback(); }))
        lan::ask_local_network_permission();
    for (const Address& a : addresses) {
        auto s = UdpSocket::open(a);
        if (!s.ok()) return s.error();
        sockets.push_back(std::move(*s));
    }
    return UdpTransport::listen(std::move(sockets), identity, config);
}

Result<std::unique_ptr<UdpTransport>> connect_udp(std::string_view server,
                                                  const std::optional<crypto::Ed25519PublicKey>& serverKey,
                                                  const UdpConfig& config) {
    auto ok = check_config(config);
    if (!ok.ok()) return ok.error();
    auto target = split_host_port(server);
    if (!target.ok()) return target.error();
    if (target->port == 0)
        return make_error("net: '" + std::string(server) + "' has no port", "Write it as \"host:7777\".");
    const Result<Address> numeric = Address::parse(server);
    if (numeric.ok()) {
        if (lan::local_network(*numeric) && !numeric->is_loopback()) lan::ask_local_network_permission();
        auto socket = UdpSocket::open(bind_for(*numeric));
        if (!socket.ok()) return socket.error();
        return UdpTransport::connect(std::move(*socket), *numeric, serverKey, config);
    }
    if (!UdpSocket::supported()) return UdpSocket::open(Address::any(Address::Family::IPv4, 0)).error();
    auto client = std::make_unique<Client>(serverKey, config);
    auto started = client->start();
    if (!started.ok()) return started.error();
    client->resolve(target->host, target->port);
    return std::unique_ptr<UdpTransport>(std::move(client));
}

}  // namespace fa::net
