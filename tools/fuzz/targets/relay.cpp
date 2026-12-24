// A relay (fa/tooling/relay_server.h) and a peer's link to one (fa/platform/net/relay.h), fed hostile datagrams.
//
// Input: one byte that says who is attacked, then datagrams, each with its length in two bytes (little-endian) and one
// byte of flags before it.
//   0  the relay, by a stranger that never proved anything. Properties: it never answers with more bytes than it received
//      and makes no room.
//   1  the relay, by peers that do shake hands: a CREATE or JOIN gets their cookie (and the token's proof, by a flag), so
//      that rooms, their lists and what is passed on are reached. Property: the rooms stay within their limits.
//   2, 3  a host's or a client's link, by its relay and by a stranger: nonces, sessions and tokens can be made to match
//      what the link said, by flags.
//   4  the relay's lobbies (fa/services/lobby.h), by four connections that say anything: a message that is JSON can get
//      the token's proof and a code that exists, by a flag. Properties: the lobbies and their members stay within their
//      limits and everything answered is a JSON object of a bounded size.
#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <deque>
#include <memory>
#include <string>
#include <utility>
#include <vector>

#include "fa/platform/net/relay.h"
#include "fa/platform/net/relay_protocol.h"
#include "fa/services/lobby.h"
#include "fa/tooling/relay_server.h"
#include "fuzz_support.h"

namespace {

using namespace fa;
using namespace fa::net;

constexpr const char* kToken = "only the host knows this";

struct Datagram {
    u8 flags = 0;
    std::vector<u8> bytes;
};

std::vector<Datagram> datagrams(const std::uint8_t* data, std::size_t size) {
    std::vector<Datagram> out;
    std::size_t at = 1;
    while (out.size() < 256 && at + 3 <= size) {
        const std::size_t length = std::min<std::size_t>(data[at] | std::size_t(data[at + 1]) << 8, size - at - 3);
        Datagram d;
        d.flags = data[at + 2];
        d.bytes.assign(data + at + 3, data + at + 3 + length);
        out.push_back(std::move(d));
        at += 3 + length;
    }
    return out;
}

std::unique_ptr<RelayServer> make_relay(MemoryNetwork& network, const Address& relayAt) {
    std::vector<std::unique_ptr<DatagramSocket>> entrances;
    entrances.push_back(network.open(relayAt));
    RelayConfig config;
    config.token = kToken;
    config.maxRooms = 3;
    config.maxPeersPerRoom = 3;
    auto made = RelayServer::make(config, std::move(entrances));
    if (!made.ok()) fa::fuzz::fail("a relay cannot start");
    return std::move(*made);
}

void stranger_at_the_relay(const std::vector<Datagram>& input) {
    const Address relayAt = *Address::parse("10.0.0.1:1");
    const Address stranger = *Address::parse("10.0.0.2:2");
    MemoryNetwork network;
    std::size_t received = 0, answered = 0;
    network.set_intercept([&](const Address& from, const Address&, std::vector<u8>& bytes) {
        if (from == relayAt) answered += bytes.size();
        return true;
    });
    const auto server = make_relay(network, relayAt);
    u64 now = 1'000'000;
    for (const Datagram& d : input) {
        network.inject(stranger, relayAt, d.bytes);
        received += d.bytes.size();
        now += 10'000;
        server->update(now);
    }
    if (answered > received) fa::fuzz::fail("an answer larger than the question");
    if (server->counts().rooms != 0) fa::fuzz::fail("a room without the token");
}

void peers_at_the_relay(const std::vector<Datagram>& input) {
    const Address relayAt = *Address::parse("10.0.0.1:1");
    MemoryNetwork network;
    const auto server = make_relay(network, relayAt);
    struct Peer {
        std::unique_ptr<DatagramSocket> socket;
        u64 session = 0;
    };
    std::array<Peer, 4> peers;
    for (std::size_t i = 0; i < peers.size(); ++i)
        peers[i].socket = network.open(*Address::parse("10.0.1." + std::to_string(i + 1) + ":2"));
    std::string code;
    relay::Id challenge{};
    u32 slot = 0;
    u64 now = 1'000'000;
    std::vector<u8> out, raw;
    relay::Message m, in;
    const auto hear = [&] {
        Address from;
        for (Peer& p : peers) {
            while (p.socket->receive(from, raw)) {
                if (!relay::decode(raw, in)) continue;
                if (in.type == relay::Type::Challenge) {
                    challenge = in.cookie;
                    slot = in.cookieSlot;
                } else if (in.type == relay::Type::Welcome) {
                    p.session = in.session;
                    code = in.code;
                }
            }
        }
    };
    for (const Datagram& d : input) {
        Peer& p = peers[d.flags & 3];
        now += (d.flags & 0x80) != 0 ? 4'000'000 : 10'000;
        out = d.bytes;
        if (relay::decode(d.bytes, m)) {
            if (m.type == relay::Type::Create || m.type == relay::Type::Join) {
                relay::Message hello;
                hello.type = relay::Type::Hello;
                hello.nonce = m.nonce;
                relay::encode(hello, raw);
                p.socket->send(relayAt, raw);
                server->update(now);
                hear();
                m.cookie = challenge;
                m.cookieSlot = slot;
                if ((d.flags & 4) != 0) m.proof = relay::create_proof(kToken, m.cookie, m.nonce);
                if ((d.flags & 16) != 0) m.code = code;
                relay::encode(m, out);
            } else if ((d.flags & 8) != 0) {
                m.session = p.session;
                relay::encode(m, out);
            }
        }
        p.socket->send(relayAt, out);
        server->update(now);
        hear();
        const RelayCounts counts = server->counts();
        if (counts.rooms > 3 || counts.peers > 9) fa::fuzz::fail("more rooms or peers than the relay takes");
    }
}

// The socket a link thinks is its way to the relay.
struct Wire {
    std::deque<std::pair<Address, std::vector<u8>>> arriving;
    relay::Id nonce{}, punch{};  // what the link said last
    relay::Message in;
};

class Fed final : public DatagramSocket {
public:
    explicit Fed(Wire& wire) : wire_(wire) {}
    Address local_address() const override { return Address::loopback(Address::Family::IPv4, 5); }
    bool send(const Address&, std::span<const u8> data) override {
        if (!relay::decode(data, wire_.in)) return true;
        const relay::Type type = wire_.in.type;
        if (type == relay::Type::Hello || type == relay::Type::Create || type == relay::Type::Join)
            wire_.nonce = wire_.in.nonce;
        if (type == relay::Type::Punch) wire_.punch = wire_.in.nonce;
        return true;
    }
    bool receive(Address& from, std::vector<u8>& data) override {
        if (wire_.arriving.empty()) return false;
        from = wire_.arriving.front().first;
        data = std::move(wire_.arriving.front().second);
        wire_.arriving.pop_front();
        return true;
    }

private:
    Wire& wire_;
};

void relay_at_a_link(const std::vector<Datagram>& input, bool host) {
    static const NetIdentity identity = *NetIdentity::generate();
    const Address relayAt = *Address::parse("10.0.0.1:1");
    const Address stranger = *Address::parse("10.0.0.2:2");
    Wire wire;
    RelayDialer dialer{[&](Address& at, std::string&) -> std::unique_ptr<DatagramSocket> {
        at = relayAt;
        return std::make_unique<Fed>(wire);
    }};
    RelayOptions options;
    if (!host) options.code = "BCDFGH";
    auto made =
        host ? host_via_relay(options, identity, {}, dialer) : join_via_relay(options, std::nullopt, {}, dialer);
    if (!made.ok()) fa::fuzz::fail("a link cannot start");
    u64 now = 1'000'000;
    u64 session = 0;
    relay::Id token{};
    std::vector<u8> out;
    relay::Message m;
    Event event;
    const auto step = [&](u64 us) {
        now += us;
        (*made)->update(now);
        while ((*made)->poll(event)) {
        }
    };
    step(10'000);
    for (const Datagram& d : input) {
        out = d.bytes;
        if (relay::decode(d.bytes, m)) {
            if ((d.flags & 2) != 0) {
                m.nonce = m.type == relay::Type::PunchAck ? wire.punch : wire.nonce;
                if (m.type == relay::Type::Welcome)
                    session = m.session;
                else
                    m.session = session;
            }
            if ((d.flags & 4) != 0) {
                if (m.type == relay::Type::Punch || m.type == relay::Type::PunchAck) m.token = token;
                if (m.type == relay::Type::Welcome) token = m.token;
                if (m.type == relay::Type::Peers && !m.peers.empty()) token = m.peers.front().token;
            }
            relay::encode(m, out);
        }
        wire.arriving.emplace_back((d.flags & 1) != 0 ? stranger : relayAt, out);
        step((d.flags & 0x80) != 0 ? 4'000'000 : 200'000);
        for (const PeerId peer : (*made)->peers()) {
            (void)(*made)->route(peer);
            (void)(*made)->send(peer, out, {});
        }
        (void)(*made)->room_code();
    }
}

void players_at_the_lobbies(const std::vector<Datagram>& input) {
    lobby::Config config;
    config.maxLobbies = 3;
    config.token = kToken;
    lobby::Book book(config);
    std::array<std::string, 4> nonces;
    std::string code;
    u64 now = 1'000'000;
    const auto hear = [&] {
        for (const lobby::Outgoing& o : book.take()) {
            if (o.text.size() > lobby::kMaxReplyBytes) fa::fuzz::fail("a lobby reply beyond its limit");
            const Json reply = Json::parse(o.text, nullptr, false);
            if (!reply.is_object() || !reply.contains("op")) fa::fuzz::fail("a lobby reply that is no message");
            if (reply.contains("nonce") && reply["nonce"].is_string() && o.connection >= 1 && o.connection <= 4)
                nonces[static_cast<std::size_t>(o.connection - 1)] = reply["nonce"].get<std::string>();
            const auto found = reply.find("lobby");
            if (found == reply.end() || !found->is_object()) continue;
            code = found->value("code", code);
            if ((*found)["members"].size() > static_cast<std::size_t>(lobby::kMaxPlayers))
                fa::fuzz::fail("more members than a lobby takes");
        }
        if (book.lobbies() > 3) fa::fuzz::fail("more lobbies than the server takes");
    };
    for (std::size_t i = 0; i < nonces.size(); ++i) book.connect(i + 1, "10.0.2." + std::to_string(i + 1), now);
    for (const Datagram& d : input) {
        const std::size_t who = d.flags & 3;
        now += (d.flags & 0x80) != 0 ? 600'000'000 : 100'000;
        if ((d.flags & 4) != 0) {
            book.disconnect(who + 1, now);
            book.connect(who + 1, "10.0.2.9", now);
        }
        std::string text(d.bytes.begin(), d.bytes.end());
        if ((d.flags & 8) != 0) {
            Json message = Json::parse(text, nullptr, false);
            if (message.is_object()) {
                message["proof"] = lobby::token_proof(kToken, nonces[who]);
                if (message.contains("code")) message["code"] = code;
                text = message.dump(-1, ' ', false, Json::error_handler_t::replace);
            }
        }
        book.receive(who + 1, {reinterpret_cast<const u8*>(text.data()), text.size()}, now);
        book.update(now);
        hear();
    }
}

}  // namespace

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    if (size == 0 || size > (1u << 16)) return 0;
    const std::vector<Datagram> input = datagrams(data, size);
    switch (data[0] % 5) {
        case 0: stranger_at_the_relay(input); break;
        case 1: peers_at_the_relay(input); break;
        case 2: relay_at_a_link(input, true); break;
        case 3: relay_at_a_link(input, false); break;
        default: players_at_the_lobbies(input); break;
    }
    return 0;
}
