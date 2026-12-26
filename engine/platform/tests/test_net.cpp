// The real-time transport: addresses, the handshake, the channels over a bad network, hostile peers and real sockets on
// the loopback. Every clock here is the test's own: nothing sleeps except the last two cases, which use real sockets.
#include <doctest.h>

#include <algorithm>
#include <chrono>
#include <cstdio>
#include <map>
#include <set>
#include <string>
#include <thread>

#include "../src/net/connection.h"
#include "fa/core/crypto.h"
#include "fa/platform/net/udp_transport.h"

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
std::string text(const std::vector<u8>& b) { return std::string(b.begin(), b.end()); }

// A message of `size` bytes that says which one it is.
std::vector<u8> numbered(u32 n, std::size_t size = 8) {
    std::vector<u8> out(std::max<std::size_t>(size, 4));
    for (std::size_t i = 0; i < out.size(); ++i) out[i] = u8(n * 31 + i);
    for (int i = 0; i < 4; ++i) out[std::size_t(i)] = u8(n >> (8 * i));
    return out;
}
u32 number_of(const std::vector<u8>& b) {
    u32 n = 0;
    for (std::size_t i = 0; i < 4 && i < b.size(); ++i) n |= u32(b[i]) << (8 * i);
    return n;
}

struct End {
    std::unique_ptr<UdpTransport> transport;
    std::vector<Event> messages;
    std::vector<Event> connected, disconnected;

    void collect() {
        Event e;
        while (transport && transport->poll(e)) {
            if (e.type == Event::Type::Connected)
                connected.push_back(std::move(e));
            else if (e.type == Event::Type::Disconnected)
                disconnected.push_back(std::move(e));
            else
                messages.push_back(std::move(e));
        }
    }
    PeerId peer() const { return connected.empty() ? 0 : connected.back().peer; }
};

struct World {
    MemoryNetwork net;
    NetIdentity identity;
    Address serverAt = at("10.0.0.1:7777");
    End server, client;
    u64 now = 1'000'000;

    World() {
        crypto::Ed25519Seed seed{};
        seed[0] = 7;
        identity = NetIdentity::from_seed(seed);
    }
    // The transports say goodbye as they go, and by then what a test's filter looks at (its locals) is gone.
    ~World() { net.set_intercept({}); }
    void listen(const UdpConfig& config = {}) {
        std::vector<std::unique_ptr<DatagramSocket>> sockets;
        sockets.push_back(net.open(serverAt));
        auto s = UdpTransport::listen(std::move(sockets), identity, config);
        REQUIRE(s.ok());
        server.transport = std::move(*s);
    }
    std::unique_ptr<UdpTransport> make_client(const UdpConfig& config = {}, const char* from = "10.0.0.2:5000",
                                              bool pinned = true) {
        std::optional<crypto::Ed25519PublicKey> key;
        if (pinned) key = identity.publicKey;
        auto c = UdpTransport::connect(net.open(at(from)), serverAt, key, config);
        REQUIRE(c.ok());
        return std::move(*c);
    }
    void step() {
        now += kStepUs;
        if (client.transport) client.transport->update(now);
        if (server.transport) server.transport->update(now);
        client.collect();
        server.collect();
    }
    void run(double seconds) {
        for (u64 end = now + u64(seconds * 1e6); now < end;) step();
    }
    template <class Done>
    bool until(double seconds, Done done) {
        for (u64 end = now + u64(seconds * 1e6); now < end;) {
            step();
            if (done()) return true;
        }
        return false;
    }
    bool connect(const UdpConfig& config = {}) {
        listen(config);
        client.transport = make_client(config);
        return until(5, [&] { return !client.connected.empty() && !server.connected.empty(); });
    }
};

}  // namespace

TEST_CASE("net: addresses are parsed and written, names are not looked up") {
    CHECK(at("127.0.0.1:80").to_string() == "127.0.0.1:80");
    CHECK(at("[::1]:80").to_string() == "[::1]:80");
    CHECK(at("::1").to_string() == "[::1]:0");
    CHECK(at("[2001:db8:0:0:1:0:0:1]:5").to_string() == "[2001:db8::1:0:0:1]:5");
    CHECK(at("[::ffff:1.2.3.4]:9").to_string() == "[::ffff:102:304]:9");
    CHECK(at("[fe80::1%3]:9").scope == 3);
    CHECK(at("127.0.0.1:80") == Address::loopback(Address::Family::IPv4, 80));
    CHECK(at("[::1]:80") == Address::loopback(Address::Family::IPv6, 80));
    for (const char* bad : {"", "localhost:80", "1.2.3:4", "1.2.3.256", "01.2.3.4", "[::1", "[:::]",
                            "1:2:3:4:5:6:7:8:9", "127.0.0.1:65536", "127.0.0.1:x", "[::1]x"}) {
        CAPTURE(bad);
        CHECK_FALSE(Address::parse(bad).ok());
    }
    const auto named = split_host_port("play.example:7777");
    REQUIRE(named.ok());
    CHECK(named->host == "play.example");
    CHECK(named->port == 7777);
    CHECK(compare_versions("1.9", "1.10") < 0);
    CHECK(compare_versions("2.0", "1.10") > 0);
    CHECK(compare_versions("1.0", "1.0") == 0);
    CHECK(compare_versions("1.0", "1.0.1") < 0);
}

TEST_CASE("net: a client and a server connect and every kind of message goes both ways") {
    World w;
    REQUIRE(w.connect());
    CHECK(w.server.transport->pending_count() == 0);
    CHECK(w.client.peer() == 1);
    const PeerId id = w.server.peer();
    REQUIRE(id != 0);
    CHECK(w.server.transport->peers() == std::vector<PeerId>{id});

    const std::vector<u8> large = numbered(5, 300'000);
    for (int d = 0; d < 4; ++d) {
        SendOptions o;
        o.delivery = Delivery(d);
        o.channel = u8(d);
        CHECK(w.client.transport->send(1, bytes("to the server"), o).ok());
        CHECK(w.server.transport->send(id, bytes("to the client"), o).ok());
    }
    CHECK(w.client.transport->send(1, large).ok());
    CHECK(w.server.transport->send(id, {}).ok());
    REQUIRE(w.until(10, [&] { return w.server.messages.size() == 5 && w.client.messages.size() == 5; }));
    int biggest = 0;
    for (const Event& e : w.server.messages) {
        CHECK(e.peer == id);
        if (e.data.size() == large.size()) {
            CHECK(e.data == large);
            ++biggest;
        } else {
            CHECK(text(e.data) == "to the server");
            CHECK(e.channel == u8(e.delivery));
        }
    }
    CHECK(biggest == 1);
    w.run(2);
    const auto stats = w.client.transport->stats(1);
    REQUIRE(stats);
    CHECK(stats->address == "10.0.0.1:7777");
    CHECK(stats->rttMs > 0);
    CHECK(stats->rttMs < 100);
    CHECK(stats->mtu == 1452);
    CHECK(stats->queuedBytes == 0);
    CHECK(stats->inFlightBytes == 0);
    CHECK(stats->packetsLost == 0);
    CHECK_FALSE(w.server.transport->stats(99));
    CHECK_FALSE(w.client.transport->send(2, large).ok());
    CHECK_FALSE(w.client.transport->send(1, std::vector<u8>(kMaxMessageBytes + 1)).ok());
    SendOptions wrong;
    wrong.channel = 8;
    CHECK_FALSE(w.client.transport->send(1, large, wrong).ok());
}

TEST_CASE("net: with loss, duplicates, reordering and jitter every reliable message arrives once and in order") {
    World w;
    REQUIRE(w.connect());
    Conditions bad;
    bad.delayMs = 40;
    bad.jitterMs = 20;
    bad.loss = 0.3;
    bad.duplicate = 0.1;
    bad.reorder = 0.1;
    REQUIRE(w.client.transport->simulate(bad, 11));  // what it sends and what it receives
    constexpr u32 kCount = 400;
    for (u32 i = 0; i < kCount; ++i) {
        // Small and fragmented ones, on two ordered channels, one unordered and both unreliable. What is offered is
        // what a link this bad still carries: the unreliable messages are dropped by the link, not for waiting.
        const std::size_t size = i % 100 == 0 ? 5000 : 40;
        for (int d = 0; d < 4; ++d) {
            SendOptions o;
            o.delivery = Delivery(d);
            o.channel = u8(d == 0 ? i % 2 : 0);
            REQUIRE(w.client.transport->send(1, numbered(i, size), o).ok());
        }
        w.step();
    }
    const auto count = [&](Delivery d) {
        return std::size_t(std::count_if(w.server.messages.begin(), w.server.messages.end(),
                                         [d](const Event& e) { return e.delivery == d; }));
    };
    REQUIRE(w.until(120, [&] {
        return count(Delivery::ReliableOrdered) >= kCount && count(Delivery::ReliableUnordered) >= kCount;
    }));
    w.run(5);
    CHECK(count(Delivery::ReliableOrdered) == kCount);
    CHECK(count(Delivery::ReliableUnordered) == kCount);
    std::map<u8, u32> lastOrdered;
    std::set<u32> unordered, unreliable;
    i64 lastSequenced = -1;
    for (const Event& e : w.server.messages) {
        const u32 n = number_of(e.data);
        CHECK(e.data == numbered(n, n % 100 == 0 ? 5000 : 40));
        if (e.delivery == Delivery::ReliableOrdered) {
            CHECK(e.channel == n % 2);
            if (lastOrdered.count(e.channel) != 0)
                CHECK(n == lastOrdered[e.channel] + 2);
            else
                CHECK(n == e.channel);
            lastOrdered[e.channel] = n;
        } else if (e.delivery == Delivery::ReliableUnordered) {
            CHECK(unordered.insert(n).second);
        } else if (e.delivery == Delivery::Unreliable) {
            CHECK(unreliable.insert(n).second);  // never twice
        } else {
            CHECK(i64(n) > lastSequenced);
            lastSequenced = n;
        }
    }
    CHECK(unreliable.size() > kCount / 4);
    CHECK(unreliable.size() < kCount);
    CHECK(w.client.disconnected.empty());
    const auto stats = w.client.transport->stats(1);
    REQUIRE(stats);
    CHECK(stats->packetsLost > 0);
    CHECK(stats->rttMs >= 40);
    CHECK(stats->queuedBytes == 0);
}

TEST_CASE("net: keys change as packets are sent, and the traffic goes on") {
    World w;
    UdpConfig config;
    config.rekeyAfterPackets = 4;
    REQUIRE(w.connect(config));
    Conditions bad;
    bad.delayMs = 20;
    bad.jitterMs = 15;
    bad.loss = 0.1;
    bad.reorder = 0.2;
    REQUIRE(w.client.transport->simulate(bad, 5));
    for (u32 i = 0; i < 200; ++i) {
        REQUIRE(w.client.transport->send(1, numbered(i)).ok());
        REQUIRE(w.server.transport->send(w.server.peer(), numbered(i)).ok());
        w.step();
    }
    REQUIRE(w.until(30, [&] { return w.server.messages.size() == 200 && w.client.messages.size() == 200; }));
    CHECK(w.client.disconnected.empty());
    CHECK(w.server.disconnected.empty());
}

TEST_CASE("net: replayed, altered and cut datagrams change nothing") {
    World w;
    REQUIRE(w.connect());
    w.run(1);
    std::vector<std::vector<u8>> sent;
    const Address clientAt = at("10.0.0.2:5000");
    bool alter = false;
    w.net.set_intercept([&](const Address& from, const Address&, std::vector<u8>& data) {
        if (from == clientAt) {
            sent.push_back(data);
            if (alter) data[data.size() / 2] ^= 1;
        }
        return true;
    });
    REQUIRE(w.client.transport->send(1, bytes("once")).ok());
    w.run(0.2);
    REQUIRE(w.server.messages.size() == 1);
    const auto before = w.server.transport->stats(w.server.peer());
    const std::vector<std::vector<u8>> captured = sent;
    w.net.set_intercept({});
    REQUIRE_FALSE(captured.empty());
    for (const auto& d : captured) {
        if (d.empty()) continue;  // none is
        w.net.inject(clientAt, w.serverAt, d);
        std::vector<u8> flipped = d;
        flipped.back() ^= 0x80;
        w.net.inject(clientAt, w.serverAt, flipped);
        w.net.inject(clientAt, w.serverAt, std::span<const u8>(d).first(d.size() / 2));
    }
    w.server.transport->update(w.now);
    w.server.collect();
    CHECK(w.server.messages.size() == 1);
    CHECK(w.server.transport->stats(w.server.peer())->packetsReceived == before->packetsReceived);
    // Altered on the way: the message is sent again and arrives once.
    alter = true;
    w.net.set_intercept([&](const Address& from, const Address&, std::vector<u8>& data) {
        if (from == clientAt && alter && !data.empty()) data[data.size() / 2] ^= 1;
        return true;
    });
    REQUIRE(w.client.transport->send(1, bytes("again")).ok());
    w.run(0.5);
    CHECK(w.server.messages.size() == 1);
    alter = false;
    REQUIRE(w.until(10, [&] { return w.server.messages.size() == 2; }));
    w.run(2);
    CHECK(w.server.messages.size() == 2);
}

TEST_CASE("net: a disconnection sends what was queued, then says why") {
    World w;
    REQUIRE(w.connect());
    Conditions bad;
    bad.delayMs = 30;
    bad.loss = 0.2;
    REQUIRE(w.client.transport->simulate(bad, 3));
    for (u32 i = 0; i < 50; ++i) REQUIRE(w.client.transport->send(1, numbered(i, 2000)).ok());
    w.client.transport->close("leaving the match");
    CHECK(w.client.transport->peers().empty());
    CHECK_FALSE(w.client.transport->send(1, bytes("late")).ok());
    REQUIRE(w.until(8, [&] { return !w.server.disconnected.empty(); }));
    CHECK(w.server.messages.size() == 50);
    CHECK(w.server.disconnected[0].reason == DisconnectReason::Remote);
    CHECK(w.server.disconnected[0].text == "leaving the match");
    CHECK(w.server.transport->peers().empty());
    REQUIRE(w.client.disconnected.size() == 1);
    CHECK(w.client.disconnected[0].reason == DisconnectReason::Local);

    // And the server's side of it.
    World s;
    REQUIRE(s.connect());
    s.server.transport->disconnect(s.server.peer(), "kicked");
    REQUIRE(s.until(3, [&] { return !s.client.disconnected.empty(); }));
    CHECK(s.client.disconnected[0].reason == DisconnectReason::Remote);
    CHECK(s.client.disconnected[0].text == "kicked");
    CHECK(s.server.disconnected.size() == 1);
}

TEST_CASE("net: silence ends a connection, and a client with no server gives up") {
    World w;
    UdpConfig config;
    config.timeoutSeconds = 2;
    REQUIRE(w.connect(config));
    w.run(5);  // keep-alives hold an idle connection
    CHECK(w.client.disconnected.empty());
    CHECK(w.server.disconnected.empty());
    w.net.set_intercept([](const Address&, const Address&, std::vector<u8>&) { return false; });
    w.run(3);
    REQUIRE(w.client.disconnected.size() == 1);
    REQUIRE(w.server.disconnected.size() == 1);
    CHECK(w.client.disconnected[0].reason == DisconnectReason::Timeout);
    CHECK(w.server.disconnected[0].reason == DisconnectReason::Timeout);

    World alone;
    alone.client.transport = alone.make_client(config);
    alone.run(1.5);
    CHECK(alone.client.disconnected.empty());
    alone.run(1);
    REQUIRE(alone.client.disconnected.size() == 1);
    CHECK(alone.client.disconnected[0].reason == DisconnectReason::Timeout);
    CHECK(alone.client.disconnected[0].text.find("10.0.0.1:7777") != std::string::npos);
}

TEST_CASE("net: another game version or protocol is refused and says which side is old") {
    for (const auto& [serverVersion, clientVersion, expected] :
         {std::tuple<const char*, const char*, const char*>{"1.9", "1.10", "update the server"},
          {"2.0", "1.10", "update the game"},
          {"beta", "gamma", "update the server"}}) {
        CAPTURE(serverVersion);
        World w;
        UdpConfig serverConfig, clientConfig;
        serverConfig.gameVersion = serverVersion;
        clientConfig.gameVersion = clientVersion;
        w.listen(serverConfig);
        w.client.transport = w.make_client(clientConfig);
        REQUIRE(w.until(5, [&] { return !w.client.disconnected.empty(); }));
        CHECK(w.client.disconnected[0].reason == DisconnectReason::VersionMismatch);
        CHECK(w.client.disconnected[0].text.find(expected) != std::string::npos);
        CHECK(w.server.connected.empty());
        CHECK(w.server.transport->pending_count() == 0);
    }
    // A client of protocol 99: the answer carries the server's protocol and is smaller than the question.
    World w;
    w.listen();
    std::vector<u8> hello = {1, 0x46, 0x41, 0x55, 0x31, 99, 0};
    hello.resize(512, 0);
    std::vector<u8> answer;
    w.net.set_intercept([&](const Address& from, const Address&, std::vector<u8>& data) {
        if (from == w.serverAt) answer = data;
        return true;
    });
    w.net.inject(at("10.9.9.9:1"), w.serverAt, hello);
    w.run(0.1);
    REQUIRE(answer.size() > 7);
    CHECK(answer.size() < hello.size());
    CHECK(answer[0] == 5);  // REJECT
    CHECK(answer[5] == 1);  // the server's protocol

    UdpConfig longName;
    longName.gameVersion = std::string(33, 'v');
    std::vector<std::unique_ptr<DatagramSocket>> sockets;
    sockets.push_back(w.net.open(at("10.0.0.3:1")));
    CHECK_FALSE(UdpTransport::listen(std::move(sockets), w.identity, longName).ok());
}

TEST_CASE("net: a client only talks to the server whose key it was given") {
    World w;
    w.listen();
    crypto::Ed25519Seed other{};
    other[0] = 9;
    auto c =
        UdpTransport::connect(w.net.open(at("10.0.0.2:5000")), w.serverAt, NetIdentity::from_seed(other).publicKey, {});
    REQUIRE(c.ok());
    w.client.transport = std::move(*c);
    REQUIRE(w.until(5, [&] { return !w.client.disconnected.empty(); }));
    CHECK(w.client.disconnected[0].reason == DisconnectReason::BadServer);
    CHECK(w.client.connected.empty());
    w.run(6);  // the handshake the server answered expires
    CHECK(w.server.connected.empty());
    CHECK(w.server.transport->pending_count() == 0);

    World unpinned;
    unpinned.listen();
    unpinned.client.transport = unpinned.make_client({}, "10.0.0.2:5000", false);
    CHECK(unpinned.until(5, [&] { return !unpinned.server.connected.empty(); }));

    // The keys a host named for whoever takes its place count too.
    World handed;
    handed.listen();
    UdpConfig config;
    config.acceptKeys = {handed.identity.publicKey};
    auto next = UdpTransport::connect(handed.net.open(at("10.0.0.2:5000")), handed.serverAt,
                                      NetIdentity::from_seed(other).publicKey, config);
    REQUIRE(next.ok());
    handed.client.transport = std::move(*next);
    CHECK(handed.until(5, [&] { return !handed.server.connected.empty(); }));
}

TEST_CASE("net: ten thousand attempts from false addresses keep nothing") {
    World w;
    w.listen();
    std::vector<std::vector<u8>> seen;
    std::size_t largestAnswer = 0;
    w.net.set_intercept([&](const Address& from, const Address&, std::vector<u8>& data) {
        if (from == w.serverAt)
            largestAnswer = std::max(largestAnswer, data.size());
        else if (seen.size() < 4)
            seen.push_back(data);
        return true;
    });
    // A real client's HELLO, without a server answer reaching it.
    {
        auto probe = w.make_client({}, "10.0.0.2:5000");
        probe->update(w.now);
    }
    REQUIRE_FALSE(seen.empty());
    const std::vector<u8> hello = seen[0];
    CHECK(hello.size() == 512);
    for (int i = 0; i < 10'000; ++i) {
        Address from = at("172.16.0.0:1000");
        from.ip[2] = u8(i >> 8);
        from.ip[3] = u8(i);
        w.net.inject(from, w.serverAt, hello);
        // A CONNECT with a cookie that was never given.
        std::vector<u8> connect = hello;
        connect[0] = 3;
        connect[40] = u8(i);
        w.net.inject(from, w.serverAt, connect);
        std::vector<u8> data(40, u8(i));
        data[0] = 6;
        w.net.inject(from, w.serverAt, data);
        if (i % 500 == 0) w.step();
    }
    w.step();
    CHECK(largestAnswer > 0);
    CHECK(largestAnswer < 512);
    CHECK(w.server.transport->pending_count() == 0);
    CHECK(w.server.transport->peers().empty());
    CHECK(w.server.connected.empty());
    // A short HELLO gets no answer at all.
    largestAnswer = 0;
    w.net.inject(at("10.9.9.9:1"), w.serverAt, std::span<const u8>(hello).first(511));
    w.step();
    CHECK(largestAnswer == 0);
}

TEST_CASE("net: a server takes only so many connections, in all and from one address") {
    World w;
    UdpConfig config;
    config.maxConnectionsPerAddress = 2;
    config.maxConnections = 3;
    w.listen(config);
    std::vector<End> clients(5);
    const char* from[] = {"10.0.0.2:1", "10.0.0.2:2", "10.0.0.2:3", "10.0.0.3:1", "10.0.0.4:1"};
    for (std::size_t i = 0; i < clients.size(); ++i) {
        clients[i].transport = w.make_client({}, from[i]);
        for (int n = 0; n < 40; ++n) {
            w.step();
            for (End& c : clients) {
                if (c.transport) c.transport->update(w.now);
                c.collect();
            }
        }
    }
    CHECK(clients[0].connected.size() == 1);
    CHECK(clients[1].connected.size() == 1);
    CHECK(clients[3].connected.size() == 1);
    for (const std::size_t refused : {std::size_t(2), std::size_t(4)}) {
        REQUIRE(clients[refused].disconnected.size() == 1);
        CHECK(clients[refused].disconnected[0].reason == DisconnectReason::ServerFull);
    }
    CHECK(w.server.transport->peers().size() == 3);
}

TEST_CASE("net: a new connection from the same address takes the place of the old one") {
    World w;
    REQUIRE(w.connect());
    const PeerId first = w.server.peer();
    w.net.set_intercept([](const Address&, const Address&, std::vector<u8>&) { return false; });
    w.client.transport.reset();  // its goodbye is lost
    w.net.set_intercept({});
    w.client = End{};
    w.client.transport = w.make_client();
    REQUIRE(w.until(5, [&] { return w.server.connected.size() == 2; }));
    REQUIRE(w.server.disconnected.size() == 1);
    CHECK(w.server.disconnected[0].peer == first);
    CHECK(w.server.peer() != first);
    CHECK(w.server.transport->peers().size() == 1);
}

TEST_CASE("net: the send queue has a bound and says how full it is") {
    World w;
    UdpConfig config;
    config.maxQueuedBytes = 2u << 20;
    REQUIRE(w.connect(config));
    w.net.set_intercept([](const Address&, const Address&, std::vector<u8>&) { return false; });
    const std::vector<u8> half(512u << 10, 1);
    for (int i = 0; i < 4; ++i) CHECK(w.client.transport->send(1, half).ok());
    CHECK(w.client.transport->pressure(1) == doctest::Approx(1.0));
    const auto refused = w.client.transport->send(1, half);
    REQUIRE_FALSE(refused.ok());
    CHECK(refused.error().message.find("full") != std::string::npos);
    w.net.set_intercept({});
    REQUIRE(w.until(60, [&] { return w.server.messages.size() == 4; }));
    w.run(2);
    CHECK(w.client.transport->pressure(1) == 0.0);
}

TEST_CASE("net: the pair in memory and the simulator over it keep each delivery's promise") {
    auto [a, b] = make_memory_pair();
    Event e;
    REQUIRE(a->poll(e));
    CHECK(e.type == Event::Type::Connected);
    CHECK_FALSE(a->simulate({}, 1));
    CHECK(a->send(1, bytes("x")).ok());
    b->update(1);
    REQUIRE(b->poll(e));
    REQUIRE(b->poll(e));
    CHECK(text(e.data) == "x");

    auto [c, d] = make_memory_pair();
    std::unique_ptr<Transport> sim = make_simulated_transport(std::move(c));
    Conditions bad;
    bad.delayMs = 50;
    bad.jitterMs = 30;
    bad.loss = 0.3;
    bad.duplicate = 0.2;
    REQUIRE(sim->simulate(bad, 4));
    u64 now = 1'000'000;
    std::vector<Event> got, gotBack;
    const auto pump = [&](int steps) {
        for (int i = 0; i < steps; ++i) {
            now += kStepUs;
            sim->update(now);
            d->update(now);
            Event ev;
            while (d->poll(ev))
                if (ev.type != Event::Type::Connected) got.push_back(ev);
            while (sim->poll(ev))
                if (ev.type != Event::Type::Connected) gotBack.push_back(ev);
        }
    };
    pump(20);
    for (u32 i = 0; i < 100; ++i) {
        CHECK(sim->send(1, numbered(i)).ok());
        SendOptions unreliable;
        unreliable.delivery = Delivery::Unreliable;
        CHECK(sim->send(1, numbered(i), unreliable).ok());
        CHECK(d->send(1, numbered(i)).ok());
    }
    pump(1);
    CHECK(got.empty());  // nothing arrives before the delay
    pump(600);
    std::vector<u32> ordered;
    std::size_t lossy = 0;
    for (const Event& ev : got)
        if (ev.delivery == Delivery::ReliableOrdered)
            ordered.push_back(number_of(ev.data));
        else
            ++lossy;
    REQUIRE(ordered.size() == 100);
    for (u32 i = 0; i < 100; ++i) CHECK(ordered[i] == i);
    CHECK(lossy > 40);
    CHECK(lossy < 130);
    REQUIRE(gotBack.size() == 100);
    for (u32 i = 0; i < 100; ++i) CHECK(number_of(gotBack[i].data) == i);
    // The end of the connection comes after what was sent before it.
    got.clear();
    gotBack.clear();
    CHECK(d->send(1, bytes("last")).ok());
    d->disconnect(1, "bye");
    pump(400);
    REQUIRE(gotBack.size() == 2);
    CHECK(text(gotBack[0].data) == "last");
    CHECK(gotBack[1].type == Event::Type::Disconnected);
}

namespace {

// A fragment as it comes on the wire, on channel 0.
void fragment(std::vector<u8>& out, Delivery delivery, u32 seq, u16 index, u16 count, std::span<const u8> data) {
    wire::Writer w{out};
    w.u8_(u8(wire::kFragment + u8(delivery)));
    w.u8_(0);
    w.u32_(seq);
    w.u16_(index);
    w.u16_(count);
    w.u16_(u16(data.size()));
    w.bytes(data);
}

}  // namespace

TEST_CASE("net: what a fragmented message takes follows what arrived, not what it announces") {
    const crypto::Key key{};
    for (const Delivery delivery : {Delivery::Unreliable, Delivery::ReliableOrdered}) {
        CAPTURE(int(delivery));
        Connection c(1, key, key, ConnectionConfig{}, 1000);
        EventQueue events;
        // One datagram: the last byte of 155 messages, each of which says it has 954 fragments (1 MiB).
        std::vector<u8> datagram;
        const u8 one = 7;
        for (u32 seq = 1; seq <= 155; ++seq) fragment(datagram, delivery, seq, 953, 954, {&one, 1});
        REQUIRE(c.handle_frames(datagram, 1000, events));
        CHECK(c.held_bytes() < 64u << 10);
        CHECK(events.events.empty());
    }
    // The pieces are joined in their order, whatever order they came in.
    for (const Delivery delivery : {Delivery::Unreliable, Delivery::ReliableOrdered}) {
        CAPTURE(int(delivery));
        Connection c(1, key, key, ConnectionConfig{}, 1000);
        EventQueue events;
        const std::vector<u8> whole = numbered(5, 2500);
        const std::span<const u8> all(whole);
        for (const u16 index : {u16(2), u16(0), u16(1)}) {
            std::vector<u8> datagram;
            const std::size_t from = std::size_t(index) * 1100;
            fragment(datagram, delivery, 0, index, 3, all.subspan(from, std::min<std::size_t>(1100, 2500 - from)));
            REQUIRE(c.handle_frames(datagram, 1000, events));
        }
        Event e;
        REQUIRE(events.pop(e));
        CHECK(e.data == whole);
        CHECK(c.held_bytes() == 0);
        CHECK(events.bytes == 0);
    }
}

TEST_CASE("net: empty messages fill a queue too") {
    EventQueue events;
    events.push(Event{});
    CHECK(events.bytes >= sizeof(Event));
    Event e;
    REQUIRE(events.pop(e));
    CHECK(events.bytes == 0);

    auto [a, b] = make_memory_pair();
    std::size_t taken = 0;
    while (taken < 2'000'000 && a->send(1, {}).ok()) ++taken;
    CHECK(taken * sizeof(Event) <= 8u << 20);
    CHECK(taken > 1000);

    World w;
    UdpConfig config;
    config.maxQueuedBytes = 1u << 20;  // the smallest there is: a message of the largest size fits
    REQUIRE(w.connect(config));
    w.net.set_intercept([](const Address&, const Address&, std::vector<u8>&) { return false; });
    std::size_t queued = 0;
    while (queued < 100'000 && w.client.transport->send(1, {}).ok()) ++queued;
    CHECK(queued <= (1u << 20) / 128);  // each is charged 128 bytes at least
    CHECK(queued > 1000);
}

TEST_CASE("net: more unreliable messages than the path takes do not hold the reliable ones back for ever") {
    World w;
    REQUIRE(w.connect());
    Conditions bad;
    bad.delayMs = 20;
    bad.loss = 0.3;  // keeps the congestion window small
    REQUIRE(w.client.transport->simulate(bad, 5));
    SendOptions unreliable;
    unreliable.delivery = Delivery::Unreliable;
    const std::vector<u8> snapshot(1000, 1), important(3000, 2);
    bool arrived = false;
    for (int step = 0; step < 1000 && !arrived; ++step) {
        for (int i = 0; i < 20; ++i) (void)w.client.transport->send(1, snapshot, unreliable);
        if (step == 10) REQUIRE(w.client.transport->send(1, important).ok());
        w.step();
        for (const Event& e : w.server.messages) arrived = arrived || e.data == important;
        w.server.messages.clear();
    }
    CHECK(arrived);
}

TEST_CASE("net: a path that stops carrying large datagrams goes back to the base size") {
    World w;
    REQUIRE(w.connect());
    w.run(1);
    REQUIRE(w.client.transport->stats(w.client.peer())->mtu == 1452);
    w.net.set_intercept([](const Address&, const Address&, std::vector<u8>& data) { return data.size() <= 1280; });
    // Two full datagrams of them. Small datagrams go on passing and being acknowledged meanwhile: that says nothing
    // about the large ones.
    SendOptions unreliable;
    unreliable.delivery = Delivery::Unreliable;
    for (u32 i = 0; i < 24; ++i) REQUIRE(w.client.transport->send(1, numbered(i, 100)).ok());
    std::size_t arrived = 0;
    CHECK(w.until(20, [&] {
        (void)w.client.transport->send(1, bytes("tick"), unreliable);
        for (const Event& e : w.server.messages) arrived += e.data.size() == 100 ? 1 : 0;
        w.server.messages.clear();
        return arrived == 24;
    }));
    CHECK(w.client.transport->stats(w.client.peer())->mtu == 1200);
}

TEST_CASE("net: an IPv6 host is its /64") {
    CHECK(at("[2001:db8:1:2::1]:1").same_host(at("[2001:db8:1:2:ffff::9]:2")));
    CHECK_FALSE(at("[2001:db8:1:2::1]:1").same_host(at("[2001:db8:1:3::1]:1")));
    CHECK_FALSE(at("[fe80::1%3]:1").same_host(at("[fe80::2%3]:1")));
    CHECK_FALSE(at("10.0.0.1:1").same_host(at("10.0.0.2:1")));

    World w;
    w.serverAt = at("[2001:db8:9::1]:7777");
    UdpConfig config;
    config.maxConnectionsPerAddress = 2;
    w.listen(config);
    std::vector<End> clients(4);
    const char* from[] = {"[2001:db8::1]:1", "[2001:db8::2]:1", "[2001:db8::3]:1", "[2001:db8:0:1::1]:1"};
    for (std::size_t i = 0; i < clients.size(); ++i) {
        clients[i].transport = w.make_client({}, from[i]);
        for (int n = 0; n < 40; ++n) {
            w.step();
            for (End& c : clients) {
                if (c.transport) c.transport->update(w.now);
                c.collect();
            }
        }
    }
    CHECK(clients[0].connected.size() == 1);
    CHECK(clients[1].connected.size() == 1);
    CHECK(clients[3].connected.size() == 1);
    REQUIRE(clients[2].disconnected.size() == 1);
    CHECK(clients[2].disconnected[0].reason == DisconnectReason::ServerFull);
}

TEST_CASE("net: a round trip longer than the handshake's wait still connects") {
    World w;
    w.listen();
    w.client.transport = w.make_client();
    Conditions far;
    far.delayMs = 1200;
    REQUIRE(w.client.transport->simulate(far, 1));
    CHECK(w.until(9.5, [&] { return !w.client.connected.empty() && !w.server.connected.empty(); }));
    CHECK(w.client.disconnected.empty());
}

TEST_CASE("net: garbage sent from a peer's address does not silence it") {
    World w;
    UdpConfig config;
    config.maxPacketsPerSecond = 100;
    REQUIRE(w.connect(config));
    w.run(1);
    const Address clientAt = at("10.0.0.2:5000");
    std::vector<u8> junk(100, 0xEE);
    junk[0] = 6;  // a DATA datagram, numbered far from the peer's next one
    SendOptions unreliable;
    unreliable.delivery = Delivery::Unreliable;
    for (int step = 0; step < 300; ++step) {
        for (int i = 0; i < 20; ++i) w.net.inject(clientAt, w.serverAt, junk);
        if (step % 10 == 0 && step < 200) REQUIRE(w.client.transport->send(1, bytes("here"), unreliable).ok());
        w.step();
    }
    CHECK(w.server.messages.size() == 20);
    CHECK(w.server.disconnected.empty());
}

TEST_CASE("net: the cookie covers the client's key") {
    World w;
    w.listen();
    w.net.set_intercept([](const Address&, const Address&, std::vector<u8>& data) {
        wire::Handshake m;
        if (!data.empty() && data[0] == wire::kConnect && wire::decode_handshake(data, m)) {
            m.ephemeral[0] ^= 1;
            wire::encode_handshake(m, data);
        }
        return true;
    });
    w.client.transport = w.make_client();
    w.run(1);
    CHECK(w.server.transport->pending_count() == 0);
    CHECK(w.client.connected.empty());
    w.net.set_intercept({});
    CHECK(w.until(5, [&] { return !w.client.connected.empty(); }));
}

TEST_CASE("net: the peer's text is shown without control characters nor broken UTF-8") {
    World w;
    REQUIRE(w.connect());
    w.client.transport->close("hi\x1b\n\xff!");
    REQUIRE(w.until(3, [&] { return !w.server.disconnected.empty(); }));
    CHECK(w.server.disconnected[0].text == "hi\xef\xbf\xbd!");

    World v;
    UdpConfig theirs, ours;
    theirs.gameVersion = "1\x1b[2J";
    ours.gameVersion = "1";
    v.listen(theirs);
    v.client.transport = v.make_client(ours);
    REQUIRE(v.until(3, [&] { return !v.client.disconnected.empty(); }));
    CHECK(v.client.disconnected[0].reason == DisconnectReason::VersionMismatch);
    CHECK(v.client.disconnected[0].text.find('\x1b') == std::string::npos);
}

TEST_CASE("net: switching the simulation off lets nothing overtake what is held") {
    auto [a, b] = make_memory_pair();
    std::unique_ptr<Transport> sim = make_simulated_transport(std::move(b));
    Conditions slow;
    slow.delayMs = 500;
    REQUIRE(sim->simulate(slow, 1));
    u64 now = 1'000'000;
    sim->update(now);  // Connected is now held
    REQUIRE(sim->simulate({}, 1));
    CHECK(a->send(1, bytes("first")).ok());
    a->disconnect(1, "bye");
    sim->update(now += kStepUs);
    Event e;
    CHECK_FALSE(sim->poll(e));
    sim->update(now += 600'000);
    std::vector<Event::Type> types;
    while (sim->poll(e)) types.push_back(e.type);
    CHECK(types == std::vector<Event::Type>{Event::Type::Connected, Event::Type::Message, Event::Type::Disconnected});
}

TEST_CASE("net: a reliable message the transport below has no room for is tried again") {
    auto [a, b] = make_memory_pair();
    std::unique_ptr<Transport> sim = make_simulated_transport(std::move(a));
    Conditions slow;
    slow.delayMs = 10;
    REQUIRE(sim->simulate(slow, 1));
    u64 now = 1'000'000;
    sim->update(now);
    // More than the pair in memory holds (8 MiB), and the other end reads none of it for a while.
    for (u32 i = 0; i < 12; ++i) REQUIRE(sim->send(1, numbered(i, 1u << 20)).ok());
    for (int i = 0; i < 5; ++i) sim->update(now += kStepUs);
    std::vector<u32> got;
    for (int i = 0; i < 50; ++i) {
        b->update(now);
        Event e;
        while (b->poll(e))
            if (e.type == Event::Type::Message) got.push_back(number_of(e.data));
        sim->update(now += kStepUs);
    }
    REQUIRE(got.size() == 12);
    for (u32 i = 0; i < 12; ++i) CHECK(got[i] == i);
}

namespace {

// Real sockets on the loopback, real time. Generous limits: a busy 4-core CI machine runs this too.
void loopback_round_trip(Address::Family family) {
    auto probe = UdpSocket::open(Address::loopback(family, 0));
    if (!probe.ok()) {
        MESSAGE("skipped: this machine has no loopback for this family: ", probe.error().message);
        return;
    }
    probe->reset();
    const auto identity = NetIdentity::generate();
    REQUIRE(identity.ok());

    auto server = listen_udp({Address::loopback(family, 0)}, *identity, {});
    REQUIRE(server.ok());
    const Address address = (*server)->local_addresses().front();
    REQUIRE(address.port != 0);
    const std::string host = family == Address::Family::IPv4 ? "127.0.0.1" : "[::1]";
    auto client = connect_udp(host + ":" + std::to_string(address.port), identity->publicKey, {});
    REQUIRE(client.ok());
    CHECK((*client)->local_addresses().front().is_loopback());  // not a socket other machines reach
    std::size_t atServer = 0, atClient = 0;
    bool sent = false;
    const std::vector<u8> large = numbered(1, 200'000);
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(30);
    while ((atServer < 1 || atClient < 1) && std::chrono::steady_clock::now() < deadline) {
        (*client)->update(clock_us());
        (*server)->update(clock_us());
        Event e;
        while ((*server)->poll(e)) {
            if (e.type != Event::Type::Message) continue;
            ++atServer;
            CHECK(e.data == large);
            CHECK((*server)->send(e.peer, e.data).ok());
        }
        while ((*client)->poll(e)) {
            REQUIRE(e.type != Event::Type::Disconnected);
            if (e.type == Event::Type::Connected)
                sent = (*client)->send(e.peer, large).ok();
            else
                atClient += e.data == large ? 1 : 0;
        }
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    }
    CHECK(sent);
    CHECK(atServer == 1);
    CHECK(atClient == 1);
}

}  // namespace

TEST_CASE("net: over real UDP sockets on the loopback, IPv4") { loopback_round_trip(Address::Family::IPv4); }

TEST_CASE("net: over real UDP sockets on the loopback, IPv6") { loopback_round_trip(Address::Family::IPv6); }

TEST_CASE("net: a socket goes on after a datagram to a closed port") {
    auto a = UdpSocket::open(Address::loopback(Address::Family::IPv4, 0));
    auto b = UdpSocket::open(Address::loopback(Address::Family::IPv4, 0));
    if (!a.ok() || !b.ok()) {
        MESSAGE("skipped: this machine has no loopback");
        return;
    }
    const Address closed = (*b)->local_address();
    b->reset();
    const std::vector<u8> data = bytes("hello");
    (*a)->send(closed, data);
    (*a)->flush();
    std::this_thread::sleep_for(std::chrono::milliseconds(20));
    Address from;
    std::vector<u8> got;
    CHECK_FALSE((*a)->receive(from, got));
    (*a)->send((*a)->local_address(), data);
    (*a)->flush();
    bool arrived = false;
    for (int i = 0; i < 2000 && !arrived; ++i) {
        arrived = (*a)->receive(from, got);
        if (!arrived) std::this_thread::sleep_for(std::chrono::milliseconds(5));
    }
    CHECK(arrived);
    CHECK(got == data);
    CHECK(from == (*a)->local_address());
    CHECK((*a)->join_multicast(Address::loopback(Address::Family::IPv6, 0)).ok() == false);
}

TEST_CASE("net: a host name is resolved off the game thread") {
    auto probe = UdpSocket::open(Address::loopback(Address::Family::IPv4, 0));
    if (!probe.ok()) {
        MESSAGE("skipped: this machine has no loopback: ", probe.error().message);
        return;
    }
    const auto identity = NetIdentity::generate();
    REQUIRE(identity.ok());
    auto server = listen_udp({Address::loopback(Address::Family::IPv4, 0)}, *identity, {});
    REQUIRE(server.ok());
    auto client =
        connect_udp("localhost:" + std::to_string((*server)->local_addresses().front().port), identity->publicKey, {});
    REQUIRE(client.ok());
    bool connected = false;
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(30);
    while (!connected && std::chrono::steady_clock::now() < deadline) {
        (*client)->update(clock_us());
        (*server)->update(clock_us());
        Event e;
        while ((*client)->poll(e)) {
            REQUIRE_MESSAGE(e.type != Event::Type::Disconnected, e.text);
            connected = connected || e.type == Event::Type::Connected;
        }
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    }
    CHECK(connected);
    CHECK((*client)->local_addresses().front().is_loopback());
    CHECK_FALSE(connect_udp("localhost", std::nullopt, {}).ok());
}
