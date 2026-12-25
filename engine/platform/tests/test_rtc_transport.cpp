// The transport with a data channel beside its connection: two native ends in memory, the connection on a socket that
// calls itself "websocket" and the channel on a network of its own.
#include <doctest.h>

#include <chrono>
#include <deque>
#include <map>
#include <thread>

#include "../src/net/rtc/path.h"
#include "../src/net/rtc/signal.h"
#include "../src/net/rtc/stun.h"
#include "../src/net/wire.h"
#include "fa/platform/net/udp_transport.h"

using namespace fa;
using namespace fa::net;

namespace {

// A socket of the memory network that says it is something else, so the channel does not share it.
class Named final : public DatagramSocket {
public:
    // With `delayUs`, what arrives is handed on that much later by the clock `now`: a slower way.
    Named(std::unique_ptr<DatagramSocket> inner, const char* kind, const u64* now = nullptr,
          const u64* delayUs = nullptr)
        : inner_(std::move(inner)), kind_(kind), now_(now), delayUs_(delayUs) {}
    Address local_address() const override { return inner_->local_address(); }
    bool send(const Address& to, std::span<const u8> data) override { return inner_->send(to, data); }
    bool receive(Address& from, std::vector<u8>& data) override {
        if (!delayUs_) return inner_->receive(from, data);
        while (inner_->receive(from, data)) held_.push_back({*now_ + *delayUs_, from, data});
        if (held_.empty() || held_.front().due > *now_) return false;
        from = held_.front().from;
        data = std::move(held_.front().data);
        held_.pop_front();
        return true;
    }
    std::string_view transport_kind() const override { return kind_; }

private:
    struct Held {
        u64 due;
        Address from;
        std::vector<u8> data;
    };
    std::unique_ptr<DatagramSocket> inner_;
    const char* kind_;
    const u64* now_;
    const u64* delayUs_;
    std::deque<Held> held_;
};

Address at(const char* host, u16 port) {
    Address a = Address::parse(host).value();
    a.port = port;
    return a;
}

struct Rig {
    MemoryNetwork main, side;
    std::unique_ptr<UdpTransport> server, client;
    u64 now = 1'000'000;
    u64 mainDelayUs = 0;
    int mainDatagrams = 0, sideDatagrams = 0;
    std::size_t largestSide = 0;
    bool sideDown = false;
    bool toClientDown = false;  // the channel, one way only
    int sideLoss = 0;           // percent
    u64 roll = 1;
    std::vector<std::string> atServer, atClient;
    PeerId peer = 0;
    bool clientConnected = false;
    int disconnects = 0;

    Rig(bool serverChannel, bool clientChannel, const char* mainKind = "websocket", bool onAdmission = false) {
        main.set_intercept([this](const Address&, const Address&, std::vector<u8>&) {
            ++mainDatagrams;
            return true;
        });
        side.set_intercept([this](const Address&, const Address& to, std::vector<u8>& data) {
            if (toClientDown && to.host() == "10.1.0.2") return false;
            ++sideDatagrams;
            largestSide = std::max(largestSide, data.size());
            roll = roll * 6364136223846793005ull + 1442695040888963407ull;
            return !sideDown && static_cast<int>((roll >> 33) % 100) >= sideLoss;
        });
        const NetIdentity identity = NetIdentity::generate().value();
        std::vector<std::unique_ptr<DatagramSocket>> sockets;
        sockets.push_back(std::make_unique<Named>(main.open(at("10.0.0.1", 1000)), mainKind, &now, &mainDelayUs));
        UdpConfig serving = config(serverChannel, "10.1.0.1");
        serving.webrtcOnAdmission = onAdmission;
        server = UdpTransport::listen(std::move(sockets), identity, serving).value();
        client = UdpTransport::connect(
                     std::make_unique<Named>(main.open(at("10.0.0.2", 2000)), mainKind, &now, &mainDelayUs),
                     at("10.0.0.1", 1000), identity.publicKey, config(clientChannel, "10.1.0.2"))
                     .value();
    }

    UdpConfig config(bool channel, const char* host) {
        UdpConfig c;
        c.webrtc = channel;
        c.webrtcBetweenNatives = true;
        c.webrtcSockets = [this, host] {
            std::vector<std::unique_ptr<DatagramSocket>> out;
            out.push_back(side.open(at(host, 7000)));
            return out;
        };
        return c;
    }

    void step(int times = 1) {
        for (int i = 0; i < times; ++i) {
            now += 10'000;
            server->update(now);
            client->update(now);
            Event e;
            while (server->poll(e)) {
                if (e.type == Event::Type::Connected) peer = e.peer;
                if (e.type == Event::Type::Disconnected) ++disconnects;
                if (e.type == Event::Type::Message) atServer.emplace_back(e.data.begin(), e.data.end());
            }
            while (client->poll(e)) {
                if (e.type == Event::Type::Connected) clientConnected = true;
                if (e.type == Event::Type::Disconnected) ++disconnects;
                if (e.type == Event::Type::Message) atClient.emplace_back(e.data.begin(), e.data.end());
            }
        }
    }
    bool carrying() const {
        const auto a = server->stats(peer), b = client->stats(1);
        return a && b && a->dataChannel && b->dataChannel;
    }
    void say(int i, std::size_t size = 40) {
        std::string text = std::to_string(i) + " ";
        text.resize(size, 'x');
        const std::vector<u8> data(text.begin(), text.end());
        SendOptions options;
        options.delivery = Delivery::ReliableOrdered;
        CHECK(server->send(peer, data, options).ok());
        CHECK(client->send(1, data, options).ok());
    }
    // Every message said, once and in order, at both ends.
    void check_all(int count) const {
        REQUIRE(atServer.size() == static_cast<std::size_t>(count));
        REQUIRE(atClient.size() == static_cast<std::size_t>(count));
        for (int i = 0; i < count; ++i) {
            CHECK(std::stoi(atServer[static_cast<std::size_t>(i)]) == i);
            CHECK(std::stoi(atClient[static_cast<std::size_t>(i)]) == i);
        }
    }
};

}  // namespace

TEST_CASE("rtc: a connection moves to the data channel, back when it dies, and loses nothing") {
    Rig rig(true, true);
    rig.step(100);
    REQUIRE(rig.clientConnected);
    REQUIRE(rig.peer != 0);
    CHECK(rig.carrying());
    int said = 0;
    // Once it carries, the socket only says enough to stay alive.
    const int before = rig.mainDatagrams;
    for (int i = 0; i < 300; ++i) {
        rig.say(said++);
        rig.step();
    }
    rig.step(50);
    CHECK(rig.mainDatagrams - before < 30);
    CHECK(rig.sideDatagrams > 600);
    rig.check_all(said);

    // Large messages: nothing on the channel is over what a path of 1280 bytes takes (1232 bytes of UDP payload).
    for (int i = 0; i < 5; ++i) rig.say(said++, 20'000);
    rig.step(200);
    rig.check_all(said);
    CHECK(rig.largestSide > 1100);
    CHECK(rig.largestSide <= 1232);

    rig.sideDown = true;
    for (int i = 0; i < 1500; ++i) {  // 15 s: heard nothing for 3, given up after 10
        if (i % 10 == 0) rig.say(said++);
        rig.step();
    }
    rig.step(200);
    CHECK_FALSE(rig.carrying());
    CHECK(rig.disconnects == 0);
    rig.check_all(said);
}

TEST_CASE("rtc: the channel with loss") {
    Rig rig(true, true);
    rig.sideLoss = 20;
    rig.step(500);
    CHECK(rig.carrying());
    int said = 0;
    for (int i = 0; i < 300; ++i) {
        rig.say(said++, 200);
        rig.step();
    }
    rig.step(600);
    rig.check_all(said);
    CHECK(rig.disconnects == 0);
}

TEST_CASE("rtc: a socket slower than the channel costs nothing, what keeps it alive goes both ways") {
    Rig rig(true, true);
    rig.mainDelayUs = 100'000;
    rig.step(300);
    REQUIRE(rig.carrying());
    int said = 0;
    // The move itself puts later datagrams before earlier ones, once.
    for (int i = 0; i < 200; ++i) {
        rig.say(said++, 200);
        rig.step();
    }
    const PeerStats server = *rig.server->stats(rig.peer), client = *rig.client->stats(1);
    const int sockets = rig.mainDatagrams;
    for (int i = 0; i < 2000; ++i) {
        rig.say(said++, 200);
        rig.step();
    }
    rig.step(50);
    CHECK(rig.mainDatagrams > sockets);  // the socket is not forgotten
    CHECK(rig.server->stats(rig.peer)->packetsLost == server.packetsLost);
    CHECK(rig.client->stats(1)->packetsLost == client.packetsLost);
    CHECK(rig.server->stats(rig.peer)->congestionWindowBytes >= server.congestionWindowBytes);
    CHECK(rig.client->stats(1)->congestionWindowBytes >= client.congestionWindowBytes);
    rig.check_all(said);
}

TEST_CASE("rtc: a channel that was quiet for a while carries again") {
    Rig rig(true, true);
    rig.step(100);
    REQUIRE(rig.carrying());
    int said = 0;
    rig.sideDown = true;
    for (int i = 0; i < 600; ++i) {  // 6 s: quiet after 3, given up only after 10
        if (i % 10 == 0) rig.say(said++);
        rig.step();
    }
    CHECK_FALSE(rig.carrying());
    rig.sideDown = false;
    for (int i = 0; i < 1200; ++i) {
        if (i % 10 == 0) rig.say(said++);
        rig.step();
    }
    CHECK(rig.carrying());
    rig.check_all(said);
    CHECK(rig.disconnects == 0);
}

TEST_CASE("rtc: a channel that delivers one way only leaves the datagrams to the socket") {
    Rig rig(true, true);
    rig.step(100);
    REQUIRE(rig.carrying());
    int said = 0;
    rig.toClientDown = true;
    std::size_t late = 0;  // the most the client was behind once the server had time to notice
    for (int i = 0; i < 2500; ++i) {
        if (i % 10 == 0) rig.say(said++);
        rig.step();
        if (i > 400) late = std::max(late, static_cast<std::size_t>(said) - rig.atClient.size());
    }
    CHECK(late <= 2);
    CHECK_FALSE(rig.carrying());
    rig.step(50);
    rig.check_all(said);
    CHECK(rig.disconnects == 0);
}

TEST_CASE("rtc: a loop that stands still does not use up the time a channel has to open") {
    Rig rig(true, true);
    rig.sideDown = true;
    rig.step(20);
    REQUIRE(rig.clientConnected);
    rig.now += 6'000'000;  // a scene's load
    rig.step(2);
    rig.sideDown = false;
    rig.step(300);
    CHECK(rig.carrying());
}

TEST_CASE("rtc: a server that waits for the game to let a peer in offers it nothing before") {
    Rig rig(true, true, "websocket", true);
    rig.step(300);
    REQUIRE(rig.peer != 0);
    CHECK(rig.sideDatagrams == 0);
    CHECK_FALSE(rig.carrying());
    rig.server->admit(rig.peer);
    rig.step(200);
    CHECK(rig.carrying());
}

TEST_CASE("rtc: the addresses of a path leave room for what the STUN servers will say") {
    rtc::PathOptions options;
    options.offerer = true;
    options.server = true;
    options.iceServers = {"stun:10.9.9.9:3478"};
    for (int i = 1; i <= 12; ++i) options.hostCandidates.push_back(at("10.2.0.1", static_cast<u16>(9000 + i)));
    std::vector<u8> asked;
    options.sendUdp = [&](const Address& to, rtc::ByteView datagram) {
        if (to == at("10.9.9.9", 3478)) asked.assign(datagram.begin(), datagram.end());
    };
    const auto path = rtc::make_peer_path(options);
    REQUIRE(path);
    rtc::Bytes first;
    REQUIRE(path->next_signal(first));
    const auto offer = rtc::parse_signal(first);
    REQUIRE(offer);
    CHECK(offer->count == 6);  // of the 8 a peer takes: one for the server's answer, one for where checks come from
    u64 now = 1'000'000;
    for (int i = 0; i < 3000 && asked.empty(); ++i) {  // the name is looked up on a thread
        path->update(now += 1'000);
        std::this_thread::sleep_for(std::chrono::milliseconds(1));
    }
    const auto request = rtc::parse_stun(asked);
    REQUIRE(request);
    rtc::StunWriter answer(rtc::kStunBindingSuccess, request->transaction);
    answer.xor_mapped(at("198.51.100.7", 4444));
    CHECK(path->input_udp(at("10.9.9.9", 3478), answer.finish({}), now) == rtc::UdpInput::Mine);
    std::size_t told = 0;
    bool mapped = false;
    rtc::Bytes bytes;
    path->update(now += 1'000'000);  // the offer is said again
    while (path->next_signal(bytes)) {
        const auto s = rtc::parse_signal(bytes);
        REQUIRE(s);
        told = std::max<std::size_t>(told, s->count);
        for (std::size_t i = 0; i < s->count; ++i) mapped = mapped || s->candidates[i].port == 4444;
    }
    CHECK(mapped);
    CHECK(told == 7);
}

TEST_CASE("rtc: without a channel on both ends, or one that never opens, the socket goes on alone") {
    for (const int which : {0, 1, 2}) {
        CAPTURE(which);
        Rig rig(which != 0, which != 1);
        rig.sideDown = which == 2;
        rig.step(100);
        REQUIRE(rig.clientConnected);
        rig.say(0);
        rig.step(700);  // past the 5 s a channel has to open
        CHECK_FALSE(rig.server->stats(rig.peer)->dataChannel);
        CHECK_FALSE(rig.client->stats(1)->dataChannel);
        rig.check_all(1);
        CHECK(rig.disconnects == 0);
        if (which != 2) CHECK(rig.sideDatagrams == 0);
        // Given up: nothing more is tried.
        const int tried = rig.sideDatagrams;
        rig.step(300);
        CHECK(rig.sideDatagrams == tried);
    }
}

TEST_CASE("rtc: a server on UDP shares its port with the channel") {
    MemoryNetwork net;
    int channel = 0;
    net.set_intercept([&](const Address&, const Address& to, std::vector<u8>& data) {
        if (to.port == 1000 && !data.empty() && (data[0] <= 1 || (data[0] >= 20 && data[0] <= 63))) ++channel;
        return true;
    });
    const NetIdentity identity = NetIdentity::generate().value();
    UdpConfig config;
    config.webrtcBetweenNatives = true;
    config.webrtcSockets = [&] {
        std::vector<std::unique_ptr<DatagramSocket>> out;
        out.push_back(net.open(at("10.0.0.2", 7000)));
        return out;
    };
    std::vector<std::unique_ptr<DatagramSocket>> sockets;
    sockets.push_back(net.open(at("10.0.0.1", 1000)));
    auto server = UdpTransport::listen(std::move(sockets), identity, config).value();
    auto client = UdpTransport::connect(net.open(at("10.0.0.2", 2000)), at("10.0.0.1", 1000), {}, config).value();
    u64 now = 1'000'000;
    PeerId peer = 0;
    for (int i = 0; i < 200; ++i) {
        now += 10'000;
        server->update(now);
        client->update(now);
        Event e;
        while (server->poll(e))
            if (e.type == Event::Type::Connected) peer = e.peer;
        while (client->poll(e)) {
        }
    }
    REQUIRE(peer != 0);
    CHECK(server->stats(peer)->dataChannel);
    CHECK(client->stats(1)->dataChannel);
    CHECK(channel > 5);

    // Somebody else sends what looks like DTLS from the client's address, far over the limit of a peer. The channel
    // goes on carrying: datagrams that prove to be nobody's do not spend what the player's may.
    const PeerStats before = *client->stats(1);
    std::vector<u8> forged(60, 0);
    const u8 header[] = {23, 0xfe, 0xfd, 0, 1, 0, 0, 0x10, 0, 0, 0, 0, 47};
    std::copy(std::begin(header), std::end(header), forged.begin());
    int received = 0;
    const int said = 300;
    for (int i = 0; i < said; ++i) {
        now += 10'000;
        for (int k = 0; k < 200; ++k)
            net.inject(at("10.0.0.2", 7000), at("10.0.0.1", 1000), k % 2 ? forged : std::vector<u8>{40});
        SendOptions options;
        options.delivery = Delivery::Unreliable;
        CHECK(client->send(1, std::vector<u8>{1, 2, 3}, options).ok());
        client->update(now);
        server->update(now);
        Event e;
        while (server->poll(e))
            if (e.type == Event::Type::Message) ++received;
        while (client->poll(e)) {
        }
    }
    CHECK(received >= said - 2);
    CHECK(client->stats(1)->packetsLost <= before.packetsLost + 2);
    CHECK(server->stats(peer)->dataChannel);
}

TEST_CASE("rtc: the signalling format") {
    rtc::Signal s;
    s.kind = rtc::SignalKind::Offer;
    s.setup = rtc::Setup::ActPass;
    s.ufrag = "abcd";
    s.password = "0123456789abcdefghij+/";
    s.fingerprint.fill(7);
    s.candidates[0] = {0, "10.0.0.1", 5000};
    s.candidates[1] = {1, "0e5ff0b5-1c1c-4a7e.local", 65535};
    s.count = 2;
    const rtc::Bytes bytes = rtc::encode_signal(s);
    const auto back = rtc::parse_signal(bytes);
    REQUIRE(back);
    CHECK(back->setup == rtc::Setup::ActPass);
    CHECK(back->ufrag == "abcd");
    CHECK(back->password == s.password);
    CHECK(back->fingerprint == s.fingerprint);
    REQUIRE(back->count == 2);
    CHECK(back->candidates[1].host == s.candidates[1].host);
    CHECK(back->candidates[1].port == 65535);
    CHECK(rtc::encode_signal(*back) == bytes);
    // Cut short, or with a byte more, it is nothing.
    for (std::size_t n = 0; n < bytes.size(); ++n) CHECK_FALSE(rtc::parse_signal(rtc::ByteView(bytes).first(n)));
    rtc::Bytes longer = bytes;
    longer.push_back(0);
    CHECK_FALSE(rtc::parse_signal(longer));
    // A text that would add a line to an SDP is refused.
    for (const char* bad : {"ab\r\na=x", "a b", ""}) {
        rtc::Signal t = s;
        t.ufrag = bad;
        CHECK_FALSE(rtc::parse_signal(rtc::encode_signal(t)));
        t = s;
        t.candidates[0].host = bad;
        CHECK_FALSE(rtc::parse_signal(rtc::encode_signal(t)));
    }
    // Every damaged byte either parses or does not, and never reads past the end.
    for (std::size_t i = 0; i < bytes.size(); ++i)
        for (const int value : {0, 1, 3, 64, 127, 255}) {
            rtc::Bytes damaged = bytes;
            damaged[i] = static_cast<u8>(value);
            const auto parsed = rtc::parse_signal(damaged);
            if (parsed) CHECK(parsed->count <= rtc::kSignalCandidates);
        }
}

TEST_CASE("rtc: what a handshake says of the channel, which an older end does not read") {
    wire::Handshake m;
    m.type = wire::kConnect;
    m.protocol = wire::kProtocolVersion;
    m.gameVersion = "1.0";
    m.features = wire::kFeatureDataChannel | wire::kFeatureBrowser;
    std::vector<u8> bytes;
    wire::encode_handshake(m, bytes);
    CHECK(bytes.size() == wire::kPaddedHandshake);
    wire::Handshake back;
    REQUIRE(wire::decode_handshake(bytes, back));
    CHECK(back.features == m.features);
    m.type = wire::kAccept;
    wire::encode_handshake(m, bytes);
    REQUIRE(wire::decode_handshake(bytes, back));
    CHECK(back.features == m.features);
    bytes.pop_back();  // as an older server sends it
    REQUIRE(wire::decode_handshake(bytes, back));
    CHECK(back.features == 0);
}
