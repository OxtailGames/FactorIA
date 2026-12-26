// The relay and the two ends of a room (fa/tooling/relay_server.h, fa/platform/net/relay.h): meeting by code, hole punching
// behind the usual kinds of NAT, a relay that dies and comes back, what it refuses and hostile datagrams. Everything runs
// on a network in memory and the test's own clock, except the last two cases, which use the loopback.
#include <doctest.h>

#include <algorithm>
#include <chrono>
#include <map>
#include <set>
#include <string>
#include <thread>

#include "fa/core/command.h"
#include "fa/platform/net/relay.h"
#include "fa/platform/net/relay_protocol.h"
#include "fa/platform/net/websocket_transport.h"
#include "fa/tooling/relay_server.h"

using namespace fa;
using namespace fa::net;

namespace {

constexpr u64 kStepUs = 10'000;

Address at(const char* text) {
    auto a = Address::parse(text);
    REQUIRE_MESSAGE(a.ok(), text);
    return *a;
}
std::vector<u8> bytes(const std::string& s) { return std::vector<u8>(s.begin(), s.end()); }

enum class Nat { Open, FullCone, AddressRestricted, PortRestricted, Symmetric };

// A socket behind a router: what leaves has the router's address and a port of its own, and what arrives passes as that
// kind of NAT lets it.
class NatSocket final : public DatagramSocket {
public:
    NatSocket(MemoryNetwork& net, const Address& inside, const Address& outside, Nat kind)
        : net_(net), inside_(inside), outside_(outside), kind_(kind) {}
    Address local_address() const override { return inside_; }
    bool send(const Address& to, std::span<const u8> data) override {
        Mapping& m = maps_[kind_ == Nat::Symmetric ? to : Address{}];
        if (!m.socket) m.socket = net_.open(outside_);
        m.sentTo.insert(to);
        return m.socket->send(to, data);
    }
    bool receive(Address& from, std::vector<u8>& data) override {
        for (auto& [destination, m] : maps_) {
            while (m.socket->receive(from, data))
                if (passes(m, from)) return true;
        }
        return false;
    }

private:
    struct Mapping {
        std::unique_ptr<DatagramSocket> socket;
        std::set<Address> sentTo;
    };
    bool passes(const Mapping& m, const Address& from) const {
        switch (kind_) {
            case Nat::Open:
            case Nat::FullCone: return true;
            case Nat::AddressRestricted:
                return std::any_of(m.sentTo.begin(), m.sentTo.end(),
                                   [&](const Address& a) { return a.same_host(from); });
            case Nat::PortRestricted:
            case Nat::Symmetric: return m.sentTo.count(from) != 0;
        }
        return false;
    }

    MemoryNetwork& net_;
    Address inside_, outside_;
    Nat kind_;
    std::map<Address, Mapping> maps_;
};

struct End {
    std::unique_ptr<RelayTransport> t;
    std::vector<Event> events;
    bool stalled = false;  // its process does not run

    std::size_t count(Event::Type type) const {
        return std::size_t(std::count_if(events.begin(), events.end(), [&](const Event& e) { return e.type == type; }));
    }
    bool has(const std::string& message) const {
        return std::any_of(events.begin(), events.end(),
                           [&](const Event& e) { return e.type == Event::Type::Message && e.data == bytes(message); });
    }
    std::string why() const {
        for (const Event& e : events)
            if (e.type == Event::Type::Disconnected) return e.text;
        return {};
    }
};

struct World {
    MemoryNetwork net;
    Address relayAt = at("203.0.113.1:7778");
    std::unique_ptr<RelayServer> relay;
    std::vector<std::unique_ptr<End>> ends;
    NetIdentity identity = *NetIdentity::generate();
    UdpConfig config;
    u64 now = 1'000'000;
    int homes = 0;

    World() { start(); }
    // The transports say goodbye as they go, and by then what a test's filter looks at (its locals) is gone.
    ~World() { net.set_intercept({}); }

    void start(RelayConfig relayConfig = {}) {
        relay.reset();
        std::vector<std::unique_ptr<DatagramSocket>> entrances;
        entrances.push_back(net.open(relayAt));
        REQUIRE(entrances.front() != nullptr);
        auto made = RelayServer::make(relayConfig, std::move(entrances));
        REQUIRE_MESSAGE(made.ok(), made.error().message);
        relay = std::move(*made);
    }

    // How one peer reaches the network: a house of its own behind `kind` of router.
    RelayDialer home(Nat kind) {
        const int n = ++homes;
        const Address inside = at(("10.0." + std::to_string(n) + ".2:5000").c_str());
        const Address outside = at(("198.51.100." + std::to_string(n) + ":0").c_str());
        return RelayDialer{
            [this, inside, outside, kind](Address& relayAddress, std::string&) -> std::unique_ptr<DatagramSocket> {
                relayAddress = relayAt;
                return std::make_unique<NatSocket>(net, inside, outside, kind);
            }};
    }

    End& host(const RelayOptions& options = {}, Nat kind = Nat::PortRestricted) {
        auto made = host_via_relay(options, identity, config, home(kind));
        REQUIRE_MESSAGE(made.ok(), made.error().message);
        ends.push_back(std::make_unique<End>());
        ends.back()->t = std::move(*made);
        return *ends.back();
    }
    End& join(const std::string& code, Nat kind = Nat::PortRestricted, RelayOptions options = {}) {
        options.code = code;
        auto made = join_via_relay(options, identity.publicKey, config, home(kind));
        REQUIRE_MESSAGE(made.ok(), made.error().message);
        ends.push_back(std::make_unique<End>());
        ends.back()->t = std::move(*made);
        return *ends.back();
    }

    void step() {
        now += kStepUs;
        if (relay) relay->update(now);
        for (auto& end : ends) {
            if (!end->t || end->stalled) continue;
            end->t->update(now);
            Event e;
            while (end->t->poll(e)) end->events.push_back(e);
        }
    }
    void run(double seconds) {
        for (u64 i = 0; i < u64(seconds * 1e6) / kStepUs; ++i) step();
    }
    bool until(const std::function<bool()>& done, double seconds = 8) {
        for (u64 i = 0; i < u64(seconds * 1e6) / kStepUs; ++i) {
            if (done()) return true;
            step();
        }
        return done();
    }
    std::string code_of(End& server) {
        REQUIRE(until([&] { return !server.t->room_code().empty(); }));
        return server.t->room_code();
    }
    // The host's `n`th client, once the host knows it (the client learns first that it is connected).
    PeerId seen(End& server, std::size_t n = 0) {
        REQUIRE(until([&] { return server.t->peers().size() > n; }));
        return server.t->peers()[n];
    }
    // Both ways between a host and its client `peer`.
    bool talk(End& server, End& client, PeerId peer, const std::string& word) {
        if (!client.t->send(1, bytes(word + " up"), {}).ok()) return false;
        if (!server.t->send(peer, bytes(word + " down"), {}).ok()) return false;
        return until([&] { return server.has(word + " up") && client.has(word + " down"); });
    }
};

// A peer made of datagrams written by hand: it shakes hands with the relay and asks, as relay_link does.
struct Raw {
    World& w;
    Address address;
    std::unique_ptr<DatagramSocket> socket;
    u64 asked = 0;

    Raw(World& world, const std::string& from) : w(world), address(at(from.c_str())), socket(world.net.open(address)) {
        REQUIRE(socket != nullptr);
    }
    void say(const relay::Message& m) {
        std::vector<u8> out;
        relay::encode(m, out);
        socket->send(w.relayAt, out);
        w.relay->update(w.now);
    }
    // What has arrived, decoded; `sizes` takes the length of each datagram.
    std::vector<relay::Message> read(std::vector<std::size_t>* sizes = nullptr) {
        std::vector<relay::Message> out;
        Address from;
        std::vector<u8> raw;
        relay::Message m;
        while (socket->receive(from, raw)) {
            if (!relay::decode(raw, m)) continue;
            out.push_back(m);
            if (sizes) sizes->push_back(raw.size());
        }
        return out;
    }
    // The Welcome or Denied that answers a Create or a Join with a nonce of its own.
    relay::Message ask(relay::Type type, const std::string& code, u8 member, bool punch = false, int maxPeers = 32) {
        relay::Message hello;
        hello.type = relay::Type::Hello;
        ++asked;
        for (std::size_t i = 0; i < 8; ++i) hello.nonce[i] = u8(asked >> (8 * i));
        hello.nonce[8] = member;
        hello.nonce[9] = u8(address.port);
        say(hello);
        relay::Message m;
        for (const relay::Message& answer : read())
            if (answer.type == relay::Type::Challenge) m = answer;
        REQUIRE(m.type == relay::Type::Challenge);
        m.type = type;
        m.code = code;
        m.member.fill(member);
        m.punch = punch;
        m.maxPeers = u16(maxPeers);
        say(m);
        for (const relay::Message& answer : read())
            if (answer.type == relay::Type::Welcome || answer.type == relay::Type::Denied) return answer;
        FAIL("the relay did not answer");
        return {};
    }
};

relay::Denial refusal(const relay::Message& m) {
    REQUIRE(m.type == relay::Type::Denied);
    return relay::Denial(m.reason);
}

}  // namespace

TEST_CASE("relay: a hitch of seconds keeps the room, the places and the direct path") {
    World w;
    End& server = w.host();
    const std::string code = w.code_of(server);
    End& client = w.join(code);
    REQUIRE(w.until([&] { return client.count(Event::Type::Connected) == 1; }));
    const PeerId peer = w.seen(server);
    REQUIRE(w.until(
        [&] { return server.t->route(peer) == RelayRoute::Direct && client.t->route(1) == RelayRoute::Direct; }));
    w.run(2);
    const auto kept = [&] {
        CHECK(server.t->room_code() == code);
        CHECK(server.count(Event::Type::Disconnected) == 0);
        CHECK(client.count(Event::Type::Disconnected) == 0);
        CHECK(server.t->peers() == std::vector<PeerId>{peer});
        CHECK(w.relay->counts().rooms == 1);
        CHECK(w.relay->counts().peers == 1);
        CHECK(w.relay->counts().refused == 0);
    };

    // Everything stops at once, and nothing that was on its way is lost.
    w.now += 5'000'000;
    w.step();
    CHECK(server.t->route(peer) == RelayRoute::Direct);
    CHECK(client.t->route(1) == RelayRoute::Direct);
    w.run(1);
    CHECK(server.t->route(peer) == RelayRoute::Direct);
    CHECK(client.t->route(1) == RelayRoute::Direct);
    kept();

    // Only the host stops: the client hears nothing for five seconds and goes back through the relay, and both find the
    // straight path again.
    for (End* stopped : {&server, &client}) {
        stopped->stalled = true;
        w.run(5);
        stopped->stalled = false;
        CHECK(w.until(
            [&] { return server.t->route(peer) == RelayRoute::Direct && client.t->route(1) == RelayRoute::Direct; },
            3));
        w.run(1);
        CHECK(w.talk(server, client, peer, stopped == &server ? "after the host" : "after the client"));
        kept();
    }
}

TEST_CASE("relay: a request that is refused, or asked again, leaves the room alone") {
    World w;
    RelayConfig config;
    config.token = "a token of the relay";
    w.start(config);
    Raw host(w, "10.1.0.1:4000"), client(w, "10.2.0.1:4000"), other(w, "10.3.0.1:4000");
    const auto create = [&](Raw& from, const std::string& code, u8 member, const std::string& token) {
        relay::Message hello;
        hello.type = relay::Type::Hello;
        hello.nonce.fill(u8(++from.asked));
        from.say(hello);
        const auto challenge = from.read();
        REQUIRE(challenge.size() == 1);
        relay::Message m = challenge[0];
        m.type = relay::Type::Create;
        m.code = code;
        m.member.fill(member);
        m.maxPeers = 8;
        m.proof = relay::create_proof(token, m.cookie, m.nonce);
        from.say(m);
        std::vector<relay::Message> answers;
        for (const relay::Message& a : from.read())
            if (a.type != relay::Type::Peers) answers.push_back(a);
        return answers;
    };
    const auto made = create(host, "", 1, config.token);
    REQUIRE(made.size() == 1);
    const std::string code = made[0].code;
    REQUIRE(client.ask(relay::Type::Join, code, 2).type == relay::Type::Welcome);
    REQUIRE(create(other, "BCDFG", 3, config.token).size() == 1);
    host.read();

    // From the host's own address: a wrong token, the code of another room, and a join of its own room.
    auto answer = create(host, code, 1, "not the token");
    REQUIRE(answer.size() == 1);
    CHECK(refusal(answer[0]) == relay::Denial::BadToken);
    answer = create(host, "BCDFG", 1, config.token);
    REQUIRE(answer.size() == 1);
    CHECK(refusal(answer[0]) == relay::Denial::CodeTaken);
    CHECK(refusal(host.ask(relay::Type::Join, code, 1)) == relay::Denial::NoRoom);
    CHECK(w.relay->counts().rooms == 2);
    CHECK(w.relay->counts().peers == 1);
    CHECK(client.read().empty());

    // The host asks again from where it is, with and without the code it has: its room, its player still in it.
    for (const std::string& asked : {code, std::string()}) {
        answer = create(host, asked, 1, config.token);
        REQUIRE(answer.size() == 1);
        CHECK(answer[0].type == relay::Type::Welcome);
        CHECK(answer[0].code == code);
        CHECK(w.relay->counts().rooms == 2);
        CHECK(w.relay->counts().peers == 1);
        CHECK(client.read().empty());
    }
}

TEST_CASE("relay: a player who starts over in a full room gets in, and one who comes back over and over waits") {
    World w;
    w.start({});
    Raw host(w, "10.1.0.1:4000"), client(w, "10.2.0.1:4000"), other(w, "10.3.0.1:4000");
    const relay::Message made = host.ask(relay::Type::Create, "", 1, false, 1);
    REQUIRE(made.type == relay::Type::Welcome);
    REQUIRE(client.ask(relay::Type::Join, made.code, 2).type == relay::Type::Welcome);
    CHECK(refusal(other.ask(relay::Type::Join, made.code, 3)) == relay::Denial::RoomFull);
    // The game was closed and opened again on the same port: another member, the same address.
    CHECK(client.ask(relay::Type::Join, made.code, 4).type == relay::Type::Welcome);
    CHECK(w.relay->counts().peers == 1);

    host.read();
    int answered = 0;
    for (int i = 0; i < 40; ++i) {
        relay::Message hello;
        hello.type = relay::Type::Hello;
        hello.nonce.fill(u8(++client.asked));
        client.say(hello);
        for (relay::Message m : client.read()) {
            if (m.type != relay::Type::Challenge) continue;
            m.type = relay::Type::Join;
            m.code = made.code;
            m.member.fill(4);
            client.say(m);
        }
        for (const relay::Message& m : client.read()) answered += m.type == relay::Type::Welcome ? 1 : 0;
    }
    CHECK(answered >= 5);
    CHECK(answered <= 7);
    CHECK(host.read().size() <= 8);
    CHECK(w.relay->counts().peers == 1);
}

TEST_CASE("relay: a player who comes back is not refused for what others behind its router tried") {
    World w;
    RelayConfig config;
    config.maxTriesPerMinute = 4;
    w.start(config);
    // One address for all: two of them share a limit one time in 256, by the relay's random secret.
    Raw host(w, "10.2.0.1:3999"), player(w, "10.2.0.1:4000");
    const relay::Message made = host.ask(relay::Type::Create, "", 1);
    REQUIRE(made.type == relay::Type::Welcome);
    REQUIRE(player.ask(relay::Type::Join, made.code, 2).type == relay::Type::Welcome);
    Raw neighbour(w, "10.2.0.1:4001");
    for (int i = 0; i < 2; ++i) CHECK(refusal(neighbour.ask(relay::Type::Join, "BCDFG", 9)) == relay::Denial::NoRoom);
    CHECK(refusal(neighbour.ask(relay::Type::Join, made.code, 9)) == relay::Denial::TooManyTries);
    Raw again(w, "10.2.0.1:4002");
    CHECK(again.ask(relay::Type::Join, made.code, 2).type == relay::Type::Welcome);
    CHECK(w.relay->counts().peers == 1);
}

TEST_CASE("relay: a long list of clients goes to the host in parts that need no fragments") {
    World w;
    RelayConfig config;
    config.maxPeersPerRoom = int(relay::kMaxRoomPeers);
    config.maxTriesPerMinute = 100;
    w.start(config);
    Raw host(w, "10.1.0.1:4000");
    const relay::Message made = host.ask(relay::Type::Create, "", 1);
    REQUIRE(made.type == relay::Type::Welcome);
    std::vector<std::unique_ptr<Raw>> clients;
    for (std::size_t i = 0; i < relay::kMaxRoomPeers; ++i) {
        clients.push_back(std::make_unique<Raw>(w, "10.2." + std::to_string(i) + ".1:4000"));
        REQUIRE(clients.back()->ask(relay::Type::Join, made.code, u8(i + 2), true).type == relay::Type::Welcome);
    }
    host.read();
    relay::Message ping;
    ping.type = relay::Type::Ping;
    ping.session = made.session;
    host.say(ping);
    std::vector<std::size_t> sizes;
    const auto parts = host.read(&sizes);
    REQUIRE(parts.size() == relay::kMaxPeerParts);
    std::set<u16> slots;
    for (std::size_t i = 0; i < parts.size(); ++i) {
        CHECK(parts[i].type == relay::Type::Peers);
        CHECK(parts[i].list == parts[0].list);
        CHECK(parts[i].part == i);
        CHECK(parts[i].parts == parts.size());
        CHECK(sizes[i] <= 1232);  // what every IPv6 path carries in one piece
        for (const relay::PeerEntry& e : parts[i].peers) slots.insert(e.slot);
    }
    CHECK(slots.size() == relay::kMaxRoomPeers);

    // A part that is none of the list's is not read.
    std::vector<u8> out;
    relay::Message bad = parts[0], in;
    bad.parts = u8(relay::kMaxPeerParts + 1);
    relay::encode(bad, out);
    CHECK_FALSE(relay::decode(out, in));
    bad.parts = 1;
    bad.part = 1;
    relay::encode(bad, out);
    CHECK_FALSE(relay::decode(out, in));
}

TEST_CASE("relay: it says which of its connections are in a room") {
    // An entrance that closes connections nobody claims (WebSocket) is told about each sender that has a session.
    struct Claims final : DatagramSocket {
        std::unique_ptr<DatagramSocket> inner;
        std::vector<Address>* claimed = nullptr;
        Address local_address() const override { return inner->local_address(); }
        bool send(const Address& to, std::span<const u8> data) override { return inner->send(to, data); }
        bool receive(Address& from, std::vector<u8>& data) override { return inner->receive(from, data); }
        void claim(const Address& peer) override { claimed->push_back(peer); }
    };
    World w;
    std::vector<Address> claimed;
    auto entrance = std::make_unique<Claims>();
    entrance->claimed = &claimed;
    w.relay.reset();
    entrance->inner = w.net.open(w.relayAt);
    std::vector<std::unique_ptr<DatagramSocket>> entrances;
    entrances.push_back(std::move(entrance));
    auto made = RelayServer::make({}, std::move(entrances));
    REQUIRE(made.ok());
    w.relay = std::move(*made);

    Raw host(w, "10.1.0.1:4000"), client(w, "10.2.0.1:4000"), stranger(w, "10.3.0.1:4000");
    const relay::Message room = host.ask(relay::Type::Create, "", 1);
    const relay::Message place = client.ask(relay::Type::Join, room.code, 2);
    CHECK(refusal(stranger.ask(relay::Type::Join, "BCDFG", 3)) == relay::Denial::NoRoom);
    CHECK(claimed == std::vector<Address>{host.address, client.address});
    claimed.clear();
    relay::Message ping;
    ping.type = relay::Type::Ping;
    ping.session = place.session;
    client.say(ping);
    ping.session = room.session;
    host.say(ping);
    stranger.say(ping);  // somebody else's session
    std::vector<u8> out;
    relay::encode_data(place.session, 0, std::vector<u8>(10, 1), out);
    client.socket->send(w.relayAt, out);
    w.relay->update(w.now);
    CHECK(claimed == std::vector<Address>{client.address, host.address, client.address});
}

TEST_CASE("relay: a host puts the parts of the list together") {
    World w;
    RelayConfig config;
    config.maxPeersPerRoom = 24;
    w.start(config);
    RelayOptions relayed;
    relayed.holePunching = false;
    relayed.maxPeers = 24;
    End& server = w.host(relayed);
    const std::string code = w.code_of(server);
    std::vector<End*> players;
    for (std::size_t i = 0; i < relay::kPeersPerPart + 2; ++i) players.push_back(&w.join(code, Nat::Open, relayed));
    REQUIRE(w.until([&] { return server.t->peers().size() == players.size(); }));
    for (End* player : players) REQUIRE(player->t->send(1, bytes("here"), {}).ok());
    REQUIRE(w.until([&] {
        return std::size_t(std::count_if(server.events.begin(), server.events.end(), [](const Event& e) {
                   return e.type == Event::Type::Message;
               })) == players.size();
    }));
    for (const PeerId peer : server.t->peers()) REQUIRE(server.t->send(peer, bytes("all"), {}).ok());
    CHECK(w.until(
        [&] { return std::all_of(players.begin(), players.end(), [](const End* e) { return e->has("all"); }); }));
}

TEST_CASE("relay: a client refused while its host is away asks less and less often") {
    World w;
    RelayOptions relayed;
    relayed.holePunching = false;
    End& server = w.host(relayed);
    End& client = w.join(w.code_of(server), Nat::Symmetric, relayed);
    REQUIRE(w.until([&] { return client.count(Event::Type::Connected) == 1; }));
    server.stalled = true;
    w.start();  // a relay that knows nothing: there is no room to join
    w.run(9);
    CHECK(w.relay->counts().refused >= 2);
    CHECK(w.relay->counts().refused <= 6);
}

TEST_CASE("relay: hole punching is offered within one address family") {
    World w;
    Raw host(w, "10.1.0.1:4000");
    const relay::Message made = host.ask(relay::Type::Create, "", 1, true);
    Raw same(w, "10.2.0.1:4000"), other(w, "[2001:db8::7]:4000");
    const relay::Message v4 = same.ask(relay::Type::Join, made.code, 2, true);
    const relay::Message v6 = other.ask(relay::Type::Join, made.code, 3, true);
    REQUIRE(v4.type == relay::Type::Welcome);
    REQUIRE(v6.type == relay::Type::Welcome);
    CHECK(v4.token != relay::Id{});
    CHECK(v6.token == relay::Id{});
    CHECK_FALSE(v6.other.valid());
}

TEST_CASE("relay: one client does not spend what its room may carry") {
    World w;
    RelayConfig config;
    config.maxBytesPerSecondPerRoom = 100'000;
    w.start(config);
    Raw host(w, "10.1.0.1:4000"), loud(w, "10.2.0.1:4000"), quiet(w, "10.3.0.1:4000");
    const relay::Message made = host.ask(relay::Type::Create, "", 1);
    const relay::Message a = loud.ask(relay::Type::Join, made.code, 2);
    const relay::Message b = quiet.ask(relay::Type::Join, made.code, 3);
    REQUIRE(b.type == relay::Type::Welcome);
    host.read();
    const std::vector<u8> big(1000, 1), small(400, 2);
    std::size_t sent = 0, fromLoud = 0, fromQuiet = 0;
    std::vector<u8> out;
    for (int i = 0; i < 500; ++i) {
        w.now += kStepUs;
        relay::encode_data(a.session, 0, big, out);
        loud.socket->send(w.relayAt, out);
        relay::encode_data(b.session, 0, small, out);
        quiet.socket->send(w.relayAt, out);
        ++sent;
        w.relay->update(w.now);
        for (const relay::Message& m : host.read()) {
            if (m.type != relay::Type::Data) continue;
            (m.payload.size() == big.size() ? fromLoud : fromQuiet) += 1;
        }
    }
    CHECK(fromQuiet == sent);  // 40 000 bytes a second of the 100 000
    CHECK(fromLoud >= 250);    // half of them, and the burst
    CHECK(fromLoud <= 320);
}

TEST_CASE("relay: an answer to a punch counts only from the host that was punched") {
    World w;
    // Somebody on the way who reads every punch and answers it from somewhere else, while the real answers are lost.
    const Address elsewhere = at("192.0.2.66:6666");
    auto away = w.net.open(elsewhere);
    int forged = 0;
    w.net.set_intercept([&](const Address& from, const Address&, std::vector<u8>& data) {
        relay::Message m;
        if (from == elsewhere || !relay::decode(data, m)) return true;
        if (m.type == relay::Type::Punch) {
            // First a punch of its own with the token it read: that must not make it the other end.
            std::vector<u8> own;
            relay::Message punch = m;
            punch.nonce.fill(7);
            relay::encode(punch, own);
            w.net.inject(elsewhere, from, own);
            relay::Message ack;
            ack.type = relay::Type::PunchAck;
            ack.token = m.token;
            ack.nonce = m.nonce;
            std::vector<u8> out;
            relay::encode(ack, out);
            ++forged;
            w.net.inject(elsewhere, from, out);
        }
        return m.type != relay::Type::PunchAck;
    });
    End& server = w.host({}, Nat::Open);
    End& client = w.join(w.code_of(server), Nat::Open);
    REQUIRE(w.until([&] { return client.count(Event::Type::Connected) == 1; }));
    const PeerId peer = w.seen(server);
    w.run(2);
    CHECK(forged > 0);
    CHECK(client.t->route(1) == RelayRoute::Relayed);
    CHECK(server.t->route(peer) == RelayRoute::Relayed);
    CHECK(w.talk(server, client, peer, "still"));
}

TEST_CASE("relay: a host and its clients meet by code and talk through the relay") {
    World w;
    RelayOptions relayed;
    relayed.holePunching = false;
    End& server = w.host(relayed);
    const std::string code = w.code_of(server);
    CHECK(code.size() == relay::kCodeLength);
    CHECK(server.t->kind() == "relay");
    std::string lower = code;
    for (char& c : lower) c = char(std::tolower(static_cast<unsigned char>(c)));
    End& one = w.join(lower, Nat::Symmetric, relayed);  // a code is not case-sensitive
    REQUIRE(w.until([&] { return one.count(Event::Type::Connected) == 1; }));
    End& two = w.join(code, Nat::Symmetric, relayed);
    REQUIRE(w.until([&] { return two.count(Event::Type::Connected) == 1; }));
    const PeerId first = w.seen(server, 0), second = w.seen(server, 1);
    CHECK(server.t->peers().size() == 2);
    CHECK(w.talk(server, one, first, "one"));
    CHECK(w.talk(server, two, second, "two"));
    CHECK_FALSE(one.has("two down"));

    SendOptions loose;
    loose.delivery = Delivery::Unreliable;
    REQUIRE(one.t->send(1, bytes("loose"), loose).ok());
    CHECK(w.until([&] { return server.has("loose"); }));

    CHECK(server.t->route(first) == RelayRoute::Relayed);
    CHECK(one.t->route(1) == RelayRoute::Relayed);
    CHECK(one.t->stats(1)->address.find("room " + code) != std::string::npos);
    CHECK(one.t->stats(1)->address.find("(relay)") != std::string::npos);
    CHECK(w.relay->counts().rooms == 1);
    CHECK(w.relay->counts().peers == 2);
    CHECK(w.relay->counts().forwardedBytes > 100);

    one.t->close("bye");
    CHECK(w.until([&] { return server.count(Event::Type::Disconnected) == 1; }));
    CHECK(server.why() == "bye");
    one.t.reset();
    CHECK(w.until([&] { return w.relay->counts().peers == 1; }));
    server.t->close("over");
    CHECK(w.until([&] { return two.count(Event::Type::Disconnected) == 1; }));
    CHECK(two.why() == "over");
    server.t.reset();
    CHECK(w.until([&] { return w.relay->counts().rooms == 0; }));
}

TEST_CASE("relay: a data channel is a straight path: none without hole punching, none before the player is let in") {
    for (const bool punching : {true, false}) {
        CAPTURE(punching);
        World w;
        MemoryNetwork straight;
        int channels = 0;
        w.config.webrtcBetweenNatives = true;
        w.config.webrtcOnAdmission = true;
        w.config.webrtcSockets = [&] {
            std::vector<std::unique_ptr<DatagramSocket>> out;
            out.push_back(straight.open(at(("10.9." + std::to_string(++channels) + ".1:7000").c_str())));
            return out;
        };
        RelayOptions options;
        options.holePunching = punching;
        End& server = w.host(options);
        End& client = w.join(w.code_of(server), Nat::PortRestricted, options);
        REQUIRE(w.until([&] { return client.count(Event::Type::Connected) == 1; }));
        const PeerId peer = w.seen(server);
        w.run(2);
        CHECK(channels == (punching ? 1 : 0));  // the client's: it chose this server
        CHECK_FALSE(client.t->stats(1)->dataChannel);
        server.t->admit(peer);
        w.run(2);
        CHECK(server.t->stats(peer)->dataChannel == punching);
        CHECK(client.t->stats(1)->dataChannel == punching);
        CHECK(channels == (punching ? 2 : 0));
        CHECK(w.talk(server, client, peer, "word"));
    }
}

TEST_CASE("relay: net.simulate delays and loses what goes through a relay") {
    World w;
    RelayOptions relayed;
    relayed.holePunching = false;
    End& server = w.host(relayed);
    End& client = w.join(w.code_of(server), Nat::Symmetric, relayed);
    REQUIRE(w.until([&] { return client.count(Event::Type::Connected) == 1; }));
    w.seen(server);
    Conditions slow;
    slow.delayMs = 300;
    slow.loss = 0.2;
    REQUIRE(client.t->can_simulate());
    REQUIRE(client.t->simulate(slow, 3));
    const u64 sentAt = w.now;
    REQUIRE(client.t->send(1, bytes("late"), {}).ok());
    REQUIRE(w.until([&] { return server.has("late"); }, 20));  // reliable: it arrives in spite of the loss
    CHECK(w.now - sentAt >= 300'000);
}

TEST_CASE("relay: what is sent before the room is joined waits for it") {
    World w;
    End& server = w.host();
    End& client = w.join(w.code_of(server));
    CHECK(client.t->room_code().empty());
    REQUIRE(w.until([&] { return client.count(Event::Type::Connected) == 1; }, 2));
}

TEST_CASE("relay: hole punching goes straight where the routers allow it and stays in the relay where not") {
    struct Pair {
        Nat host, client;
        bool direct;
    };
    const Pair pairs[] = {
        {Nat::Open, Nat::Open, true},
        {Nat::FullCone, Nat::FullCone, true},
        {Nat::AddressRestricted, Nat::AddressRestricted, true},
        {Nat::PortRestricted, Nat::PortRestricted, true},
        {Nat::FullCone, Nat::Symmetric, true},
        {Nat::Symmetric, Nat::FullCone, true},
        {Nat::AddressRestricted, Nat::Symmetric, true},
        {Nat::PortRestricted, Nat::Symmetric, false},
        {Nat::Symmetric, Nat::PortRestricted, false},
        {Nat::Symmetric, Nat::Symmetric, false},
    };
    for (const Pair& p : pairs) {
        CAPTURE(int(p.host));
        CAPTURE(int(p.client));
        World w;
        End& server = w.host({}, p.host);
        End& client = w.join(w.code_of(server), p.client);
        REQUIRE(w.until([&] { return client.count(Event::Type::Connected) == 1; }));
        const PeerId peer = w.seen(server);
        w.run(5);
        const RelayRoute route = p.direct ? RelayRoute::Direct : RelayRoute::Relayed;
        CHECK(client.t->route(1) == route);
        CHECK(server.t->route(peer) == route);
        CHECK(client.t->stats(1)->address.find(p.direct ? "(direct)" : "(relay)") != std::string::npos);
        const u64 before = w.relay->counts().forwardedBytes;
        CHECK(w.talk(server, client, peer, "hello"));
        w.run(3);
        CHECK((w.relay->counts().forwardedBytes == before) == p.direct);
        CHECK(client.count(Event::Type::Disconnected) == 0);
        CHECK(server.count(Event::Type::Disconnected) == 0);
    }
}

TEST_CASE("relay: a relay that dies and comes back gets its room and its players again") {
    World w;
    RelayOptions relayed;
    relayed.holePunching = false;
    End& server = w.host(relayed);
    const std::string code = w.code_of(server);
    End& client = w.join(code, Nat::Symmetric, relayed);
    REQUIRE(w.until([&] { return client.count(Event::Type::Connected) == 1; }));
    const PeerId peer = w.seen(server);
    REQUIRE(w.talk(server, client, peer, "before"));

    w.relay.reset();
    w.run(5);
    w.start();
    REQUIRE(w.until([&] { return w.relay->counts().rooms == 1 && w.relay->counts().peers == 1; }));
    CHECK(server.t->room_code() == code);
    CHECK(w.talk(server, client, peer, "after"));
    CHECK(server.t->peers() == std::vector<PeerId>{peer});
    CHECK(server.count(Event::Type::Disconnected) == 0);
    CHECK(client.count(Event::Type::Disconnected) == 0);
}

TEST_CASE("relay: players who reached each other do not need the relay any more") {
    World w;
    End& server = w.host();
    End& client = w.join(w.code_of(server));
    REQUIRE(w.until([&] { return client.count(Event::Type::Connected) == 1; }));
    const PeerId peer = w.seen(server);
    REQUIRE(w.until([&] { return server.t->route(peer) == RelayRoute::Direct; }));
    w.relay.reset();
    w.run(45);  // longer than reconnectSeconds
    CHECK(w.talk(server, client, peer, "alone"));
    CHECK(server.count(Event::Type::Disconnected) == 0);
    CHECK(client.count(Event::Type::Disconnected) == 0);
}

TEST_CASE("relay: a host still notices that the relay died after a player who reached it has left") {
    World w;
    End& server = w.host();
    End& client = w.join(w.code_of(server));
    REQUIRE(w.until([&] { return client.count(Event::Type::Connected) == 1; }));
    const PeerId peer = w.seen(server);
    REQUIRE(w.until([&] { return server.t->route(peer) == RelayRoute::Direct; }));
    client.t->close("bye");
    REQUIRE(w.until([&] { return server.count(Event::Type::Disconnected) == 1; }));
    client.t.reset();
    w.relay.reset();
    w.run(45);  // longer than reconnectSeconds
    REQUIRE(server.count(Event::Type::Disconnected) == 2);
    CHECK(server.events.back().reason == DisconnectReason::Failed);
    // A relay that closes says so on the way out (Busy); with none left to answer, that is what the host keeps.
    CHECK(server.events.back().text == relay::denial_text(relay::Denial::Busy));
}

TEST_CASE("relay: a relay that never answers or stays away is said") {
    World w;
    w.relay.reset();
    RelayOptions patient;
    patient.reconnectSeconds = 3;
    w.config.timeoutSeconds = 5;
    End& server = w.host(patient);
    End& client = w.join("ABCD");
    w.run(6);
    CHECK(server.count(Event::Type::Disconnected) == 1);
    CHECK(server.why().find("no answer from the relay") != std::string::npos);
    CHECK(client.count(Event::Type::Disconnected) == 1);
    CHECK(client.count(Event::Type::Connected) == 0);
}

TEST_CASE("relay: a wrong token, an unknown code, a full room, a taken code and too many tries are refused") {
    World w;
    RelayConfig strict;
    strict.token = "a-long-secret-for-the-relay";
    strict.maxTriesPerMinute = 100;
    w.start(strict);
    RelayOptions wrong;
    wrong.token = "a-long-secret-for-the-relay!";
    End& refused = w.host(wrong);
    CHECK(w.until([&] { return refused.count(Event::Type::Disconnected) == 1; }));
    CHECK(refused.why() == relay::denial_text(relay::Denial::BadToken));
    refused.t.reset();

    RelayOptions right;
    right.token = strict.token;
    right.code = "PARTY";
    right.maxPeers = 1;
    End& server = w.host(right);
    CHECK(w.code_of(server) == "PARTY");

    End& lost = w.join("NNNN");
    CHECK(w.until([&] { return lost.count(Event::Type::Disconnected) == 1; }));
    CHECK(lost.why() == relay::denial_text(relay::Denial::NoRoom));

    End& first = w.join("PARTY");
    REQUIRE(w.until([&] { return first.count(Event::Type::Connected) == 1; }));
    End& second = w.join("PARTY");
    CHECK(w.until([&] { return second.count(Event::Type::Disconnected) == 1; }));
    CHECK(second.why() == relay::denial_text(relay::Denial::RoomFull));

    End& thief = w.host(right);
    CHECK(w.until([&] { return thief.count(Event::Type::Disconnected) == 1; }));
    CHECK(thief.why() == relay::denial_text(relay::Denial::CodeTaken));
    CHECK(w.relay->counts().refused >= 4);

    RelayConfig few;
    few.maxTriesPerMinute = 1;
    w.ends.clear();
    w.homes = 0;
    w.start(few);
    End& again = w.join("NNNN");
    REQUIRE(w.until([&] { return again.count(Event::Type::Disconnected) == 1; }));
    w.homes = 0;  // the same house asks again
    End& often = w.join("NNNN");
    CHECK(w.until([&] { return often.count(Event::Type::Disconnected) == 1; }));
    CHECK(often.why() == relay::denial_text(relay::Denial::TooManyTries));
}

TEST_CASE("relay: the options that cannot work are refused at once") {
    RelayOptions o;
    o.server = "relay.example";
    auto host = host_via_relay(o, *NetIdentity::generate(), {});
    REQUIRE_FALSE(host.ok());
    CHECK(host.error().message.find("no port") != std::string::npos);
    o.server = "127.0.0.1:7778";
    auto join = join_via_relay(o, std::nullopt, {});
    REQUIRE_FALSE(join.ok());
    CHECK(join.error().message.find("needs its code") != std::string::npos);
    o.code = "no such code";
    auto bad = join_via_relay(o, std::nullopt, {});
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("not a room code") != std::string::npos);
}

TEST_CASE("relay: hostile datagrams get nothing from the relay and reach no room") {
    World w;
    RelayOptions relayed;
    relayed.holePunching = false;
    End& server = w.host(relayed);
    End& client = w.join(w.code_of(server), Nat::PortRestricted, relayed);
    REQUIRE(w.until([&] { return client.count(Event::Type::Connected) == 1; }));
    auto stranger = w.net.open(at("192.0.2.9:4000"));
    std::size_t answered = 0, answeredBytes = 0, sentBytes = 0;
    const auto throw_at = [&](const std::vector<u8>& datagram) {
        stranger->send(w.relayAt, datagram);
        sentBytes += datagram.size();
        w.step();
        Address from;
        std::vector<u8> in;
        while (stranger->receive(from, in)) {
            ++answered;
            answeredBytes += in.size();
        }
    };
    u32 seed = 1;
    const auto random = [&] { return u8((seed = seed * 1103515245u + 12345u) >> 16); };
    for (int i = 0; i < 2000; ++i) {
        std::vector<u8> junk(std::size_t(i % 600));
        for (u8& b : junk) b = random();
        if (junk.size() >= 4) {
            junk[0] = 'F';
            junk[1] = 'R';
            junk[2] = 1;
            junk[3] = u8(1 + i % 13);
        }
        throw_at(junk);
    }
    // A made-up cookie, a made-up session and data nobody asked for.
    relay::Message m;
    std::vector<u8> out;
    m.type = relay::Type::Join;
    m.code = server.t->room_code();
    relay::encode(m, out);
    for (int i = 0; i < 50; ++i) throw_at(out);
    const u64 beforeForged = w.relay->counts().forwardedBytes;
    relay::encode_data(12345, 1, bytes("forged"), out);
    throw_at(out);
    for (u64 session = 0; session < 100; ++session) {
        relay::encode_data(session, 1, std::vector<u8>(1200, 7), out);
        throw_at(out);
    }
    // 120000 bytes of made-up data: what passed meanwhile is the room's own keep-alives.
    CHECK(w.relay->counts().forwardedBytes - beforeForged < 20'000);
    m.type = relay::Type::Leave;
    m.session = 1;
    relay::encode(m, out);
    throw_at(out);
    // Whatever it answered (a cookie to a well-formed hello) is smaller than what was sent.
    CHECK(answeredBytes <= sentBytes);
    CHECK(answered < 2000);
    m.type = relay::Type::Hello;
    relay::encode(m, out);
    CHECK(out.size() >= relay::kPaddedHello);
    const std::size_t was = answeredBytes;
    throw_at(out);
    CHECK(answeredBytes - was < out.size() / 4);
    CHECK(w.relay->counts().rooms == 1);
    CHECK(w.relay->counts().peers == 1);
    CHECK_FALSE(server.has("forged"));
    CHECK(w.talk(server, client, w.seen(server), "still"));
}

TEST_CASE("relay: a room's rate and the peers that leave it") {
    World w;
    RelayConfig tight;
    tight.maxBytesPerSecondPerRoom = 20'000;
    tight.idleSeconds = 5;
    w.start(tight);
    RelayOptions relayed;
    relayed.holePunching = false;
    End& server = w.host(relayed);
    const std::string code = w.code_of(server);
    End& client = w.join(code, Nat::PortRestricted, relayed);
    REQUIRE(w.until([&] { return client.count(Event::Type::Connected) == 1; }));
    SendOptions loose;
    loose.delivery = Delivery::Unreliable;
    for (int i = 0; i < 300; ++i) {
        (void)client.t->send(1, std::vector<u8>(1000, 7), loose);
        w.step();
    }
    CHECK(w.relay->counts().droppedOverLimit > 0);
    CHECK(w.relay->counts().forwardedBytes < 200'000);  // 3 s at 20 kB/s, and the burst of 64 kB

    client.t.reset();  // it left; its host stays and the room with it
    CHECK(w.until([&] { return w.relay->counts().peers == 0; }, 8));
    w.run(12);
    CHECK(w.relay->counts().rooms == 1);
    server.t.reset();
    CHECK(w.until([&] { return w.relay->counts().rooms == 0; }, 8));
}

TEST_CASE("relay: a web client over WebSocket reaches a desktop host over UDP, on the loopback") {
    std::vector<std::unique_ptr<DatagramSocket>> entrances;
    auto udp = UdpSocket::open(at("127.0.0.1:0"));
    REQUIRE(udp.ok());
    const u16 port = (*udp)->local_address().port;
    entrances.push_back(std::move(*udp));
    std::vector<std::unique_ptr<StreamListener>> listeners;
    auto listener = listen_tcp(at("127.0.0.1:0"));
    REQUIRE(listener.ok());
    const u16 webPort = (*listener)->local_address().port;
    listeners.push_back(std::move(*listener));
    auto web = websocket_server_socket(std::move(listeners), {});
    REQUIRE(web.ok());
    entrances.push_back(std::move(*web));
    auto relayServer = RelayServer::make({}, std::move(entrances));
    REQUIRE(relayServer.ok());

    const NetIdentity identity = *NetIdentity::generate();
    RelayOptions hosting;
    hosting.server = "127.0.0.1:" + std::to_string(port);
    auto server = host_via_relay(hosting, identity, {});
    REQUIRE_MESSAGE(server.ok(), server.error().message);

    std::unique_ptr<RelayTransport> byWeb, byUdp;
    std::string atServer, atWeb;
    bool udpConnected = false;
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(20);
    while (std::chrono::steady_clock::now() < deadline) {
        const u64 now = clock_us();
        (*relayServer)->update(now);
        (*server)->update(now);
        Event e;
        while ((*server)->poll(e))
            if (e.type == Event::Type::Message) {
                atServer = std::string(e.data.begin(), e.data.end());
                CHECK((*server)->send(e.peer, bytes("echo " + atServer), {}).ok());
            }
        if (!byWeb && !(*server)->room_code().empty()) {
            RelayOptions joining;
            joining.code = (*server)->room_code();
            joining.server = "ws://127.0.0.1:" + std::to_string(webPort);
            auto made = join_via_relay(joining, identity.publicKey, {});
            REQUIRE_MESSAGE(made.ok(), made.error().message);
            byWeb = std::move(*made);
            joining.server = hosting.server;
            auto second = join_via_relay(joining, identity.publicKey, {});
            REQUIRE_MESSAGE(second.ok(), second.error().message);
            byUdp = std::move(*second);
        }
        for (RelayTransport* client : {byWeb.get(), byUdp.get()}) {
            if (!client) continue;
            client->update(now);
            while (client->poll(e)) {
                INFO(e.text);
                CHECK(e.type != Event::Type::Disconnected);
                if (e.type == Event::Type::Connected && client == byWeb.get())
                    CHECK(client->send(1, bytes("from the web"), {}).ok());
                if (e.type == Event::Type::Connected && client == byUdp.get()) udpConnected = true;
                if (e.type == Event::Type::Message) atWeb = std::string(e.data.begin(), e.data.end());
            }
        }
        if (atWeb == "echo from the web" && udpConnected && byUdp->route(1) == RelayRoute::Direct) break;
        std::this_thread::sleep_for(std::chrono::milliseconds(1));
    }
    CHECK(atServer == "from the web");
    CHECK(atWeb == "echo from the web");
    REQUIRE(byUdp);
    CHECK(byUdp->route(1) == RelayRoute::Direct);
    CHECK(byWeb->route(1) == RelayRoute::Relayed);
}

TEST_CASE("relay: net.serve_relay runs one on the loopback, says where and stops") {
    CommandRegistry registry;
    register_relay_commands(registry);
    Json args = Json::object();
    const CommandResult started = registry.call("net.serve_relay", args);
    REQUIRE_MESSAGE(started.ok, started.error.dump());
    CHECK(started.result.value("running", false));
    CHECK(started.result.value("host", std::string()) == "127.0.0.1");
    const int port = started.result.value("port", 0);
    CHECK(port > 0);
    CHECK(started.result.value("webPort", 0) > 0);
    CHECK_FALSE(started.result.value("tokenRequired", true));

    const NetIdentity identity = *NetIdentity::generate();
    RelayOptions hosting;
    hosting.server = "127.0.0.1:" + std::to_string(port);
    auto server = host_via_relay(hosting, identity, {});
    REQUIRE(server.ok());
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(20);
    while ((*server)->room_code().empty() && std::chrono::steady_clock::now() < deadline) {
        (*server)->update(clock_us());
        std::this_thread::sleep_for(std::chrono::milliseconds(1));
    }
    CHECK_FALSE((*server)->room_code().empty());

    args["stop"] = true;
    const CommandResult stopped = registry.call("net.serve_relay", args);
    REQUIRE(stopped.ok);
    CHECK(stopped.result.value("stopped", false));
    CHECK_FALSE(relay_status().value("running", true));

    Json bad = Json::object({{"host", "relay.example"}});
    const CommandResult refused = registry.call("net.serve_relay", bad);
    CHECK_FALSE(refused.ok);
    CHECK(refused.error.value("message", std::string()).find("/host") != std::string::npos);
    bad = Json::object({{"tokenEnv", "FACTORIA_NO_SUCH_VARIABLE"}});
    CHECK_FALSE(registry.call("net.serve_relay", bad).ok);
    bad = Json::object({{"stop", true}, {"port", 1}});
    CHECK_FALSE(registry.call("net.serve_relay", bad).ok);
}

TEST_CASE("relay: a room goes only to the players its host named, in order, once the host is gone") {
    World w;
    Raw host(w, "198.51.100.1:5000"), first(w, "198.51.100.2:5000"), second(w, "198.51.100.3:5000"),
        other(w, "198.51.100.4:5000");
    const relay::Message room = host.ask(relay::Type::Create, "ABC234", 1);
    REQUIRE(room.type == relay::Type::Welcome);
    const relay::Message guest = other.ask(relay::Type::Join, "ABC234", 4);
    REQUIRE(guest.type == relay::Type::Welcome);

    relay::Message list;
    list.type = relay::Type::Heirs;
    list.session = room.session;
    list.list = 2;
    list.heirs = {relay::Id{}, relay::Id{}};
    list.heirs[0].fill(2);
    list.heirs[1].fill(3);
    host.say(list);
    // One on its way for longer than a later one changes nothing, and only the host has a say.
    list.list = 1;
    list.heirs[0].fill(4);
    host.say(list);
    list.session = guest.session;
    list.list = 9;
    other.say(list);

    CHECK(refusal(first.ask(relay::Type::Create, "ABC234", 2)) == relay::Denial::CodeTaken);   // the host is here
    w.run(9);                                                                                  // and now it is not
    CHECK(refusal(other.ask(relay::Type::Create, "ABC234", 4)) == relay::Denial::CodeTaken);   // claims to be next
    CHECK(refusal(second.ask(relay::Type::Create, "ABC234", 3)) == relay::Denial::CodeTaken);  // not its turn yet
    CHECK(first.ask(relay::Type::Create, "ABC234", 2).type == relay::Type::Welcome);
    CHECK(refusal(second.ask(relay::Type::Create, "ABC234", 3)) == relay::Denial::CodeTaken);  // taken
    CHECK(w.relay->counts().rooms == 1);
}

TEST_CASE("relay: the second heir takes a room the first did not come for") {
    World w;
    Raw host(w, "198.51.100.1:5000"), second(w, "198.51.100.3:5000");
    const relay::Message room = host.ask(relay::Type::Create, "ABC234", 1);
    REQUIRE(room.type == relay::Type::Welcome);
    REQUIRE(second.ask(relay::Type::Join, "ABC234", 3).type == relay::Type::Welcome);
    relay::Message list;
    list.type = relay::Type::Heirs;
    list.session = room.session;
    list.list = 1;
    list.heirs = {relay::Id{}, relay::Id{}};
    list.heirs[0].fill(2);
    list.heirs[1].fill(3);
    host.say(list);
    // The host leaves: the room waits for them.
    relay::Message leave;
    leave.type = relay::Type::Leave;
    leave.session = room.session;
    host.say(leave);
    CHECK(w.relay->counts().rooms == 1);
    CHECK(refusal(second.ask(relay::Type::Create, "ABC234", 3)) == relay::Denial::CodeTaken);
    w.run(5);
    CHECK(second.ask(relay::Type::Create, "ABC234", 3).type == relay::Type::Welcome);
}

TEST_CASE("relay: a room whose host left waits only for a named heir who is in it, and counts against its maker") {
    World w;
    RelayConfig config;
    config.maxConnectionsPerAddress = 4;
    w.start(config);
    Raw host(w, "198.51.100.1:5000");
    // A room of `maker` that names `heir` and is left by its host.
    const auto abandon = [&](Raw& maker, const std::string& code, u8 heir, bool heirHere, Raw& guest) {
        const relay::Message room = maker.ask(relay::Type::Create, code, 1);
        if (room.type != relay::Type::Welcome) return false;
        if (heirHere) REQUIRE(guest.ask(relay::Type::Join, code, heir).type == relay::Type::Welcome);
        relay::Message m;
        m.type = relay::Type::Heirs;
        m.session = room.session;
        m.list = 1;
        m.heirs = {relay::Id{}};
        m.heirs[0].fill(heir);
        maker.say(m);
        m.type = relay::Type::Leave;
        maker.say(m);
        return true;
    };

    // Heirs who are not there: nothing stays behind, however often.
    for (int i = 0; i < 20; ++i) REQUIRE(abandon(host, "ABC234", 9, false, host));
    CHECK(w.relay->counts().rooms == 0);

    // With the heir there the room waits, and it and the heir are each one of the maker's address's four.
    Raw one(w, "198.51.100.2:5000"), two(w, "198.51.100.3:5000"), back(w, "198.51.100.1:5001"),
        more(w, "198.51.100.1:5002"), last(w, "198.51.100.1:5003");
    REQUIRE(abandon(host, "BCD234", 2, true, one));
    REQUIRE(abandon(back, "CDE234", 3, true, two));
    CHECK(w.relay->counts().rooms == 2);
    CHECK(more.ask(relay::Type::Create, "DEF234", 4).type == relay::Type::Welcome);
    CHECK(last.ask(relay::Type::Create, "EFG234", 5).type == relay::Type::Welcome);
    Raw over(w, "198.51.100.1:5004");
    CHECK(refusal(over.ask(relay::Type::Create, "FGH234", 6)) == relay::Denial::Busy);
    CHECK(w.relay->counts().rooms == 4);
}

TEST_CASE("relay: who takes a room over numbers its lists of heirs from the start") {
    World w;
    Raw host(w, "198.51.100.1:5000"), first(w, "198.51.100.2:5000"), second(w, "198.51.100.3:5000");
    const relay::Message room = host.ask(relay::Type::Create, "ABC234", 1);
    REQUIRE(room.type == relay::Type::Welcome);
    REQUIRE(first.ask(relay::Type::Join, "ABC234", 2).type == relay::Type::Welcome);
    REQUIRE(second.ask(relay::Type::Join, "ABC234", 3).type == relay::Type::Welcome);
    relay::Message list;
    list.type = relay::Type::Heirs;
    list.session = room.session;
    list.list = 50;
    list.heirs = {relay::Id{}};
    list.heirs[0].fill(2);
    host.say(list);
    list.type = relay::Type::Leave;
    host.say(list);
    const relay::Message taken = first.ask(relay::Type::Create, "ABC234", 2);
    REQUIRE(taken.type == relay::Type::Welcome);
    list.type = relay::Type::Heirs;
    list.session = taken.session;
    list.list = 1;
    list.heirs[0].fill(3);
    first.say(list);
    list.type = relay::Type::Leave;
    first.say(list);
    CHECK(w.relay->counts().rooms == 1);  // the second is named, and here
    CHECK(second.ask(relay::Type::Create, "ABC234", 3).type == relay::Type::Welcome);
}
