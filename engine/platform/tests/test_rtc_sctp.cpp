// SCTP between our two ends, through losses, over DTLS as a data channel carries it, and against hostile chunks.
#include <doctest.h>

#include <algorithm>
#include <set>
#include <string>

#include "../src/net/rtc/dtls.h"
#include "../src/net/rtc/sctp.h"
#include "rtc_test_net.h"

using namespace fa::net::rtc;

namespace {

// A message that says which one it is.
Bytes message(std::uint32_t id, std::size_t size) {
    Bytes m(size, static_cast<std::uint8_t>(id * 31));
    for (std::size_t i = 0; i < 4; ++i) m[i] = static_cast<std::uint8_t>(id >> (8 * i));
    return m;
}
std::uint32_t id_of(const Bytes& m) {
    std::uint32_t id = 0;
    for (std::size_t i = 0; i < 4; ++i) id |= std::uint32_t(m[i]) << (8 * i);
    return id;
}

struct Pair {
    SctpAssociation client;
    SctpAssociation server;
    std::vector<Bytes> atServer, atClient;

    explicit Pair(std::optional<std::uint32_t> clientTsn = std::nullopt,
                  std::optional<std::uint32_t> serverTsn = std::nullopt)
        : client(true, clientTsn), server(false, serverTsn) {}

    void step(rtc_test::Wire& wire, std::uint64_t nowUs) {
        std::vector<Bytes> out;
        int to = 0;
        rtc_test::Bytes packet;
        while (wire.next(nowUs, to, packet)) {
            (to == 0 ? server : client).input(packet, nowUs, out, to == 0 ? atServer : atClient);
            wire.send_all(1 - to, out, nowUs);
        }
        server.update(nowUs, out);
        wire.send_all(1, out, nowUs);
        client.update(nowUs, out);
        wire.send_all(0, out, nowUs);
    }
    bool connect(rtc_test::Wire& wire, std::uint64_t& nowUs) {
        for (int i = 0; i < 3000 && !(client.established() && server.established()); ++i, nowUs += 10'000)
            step(wire, nowUs);
        return client.established() && server.established();
    }
};

// A packet of one chunk with a correct checksum.
Bytes packet(std::uint32_t tag, std::uint8_t type, std::uint8_t flags, const Bytes& value) {
    Bytes p{0x13, 0x88, 0x13, 0x88};
    for (int s = 24; s >= 0; s -= 8) p.push_back(static_cast<std::uint8_t>(tag >> s));
    p.resize(12);
    p.push_back(type);
    p.push_back(flags);
    p.push_back(static_cast<std::uint8_t>((value.size() + 4) >> 8));
    p.push_back(static_cast<std::uint8_t>(value.size() + 4));
    p.insert(p.end(), value.begin(), value.end());
    while (p.size() % 4) p.push_back(0);
    const std::uint32_t crc = crc32c(p);
    for (std::size_t i = 0; i < 4; ++i) p[8 + i] = static_cast<std::uint8_t>(crc >> (8 * i));
    return p;
}

}  // namespace

TEST_CASE("rtc sctp: CRC32c") {
    const std::string digits = "123456789";
    CHECK(crc32c(Bytes(digits.begin(), digits.end())) == 0xE3069283u);
    CHECK(crc32c(Bytes(32, 0)) == 0x8A9136AAu);  // RFC 3720, B.4
    CHECK(crc32c(Bytes(32, 0xFF)) == 0x62A8AB43u);
}

TEST_CASE("rtc sctp: associations open and carry unordered messages through losses, never twice") {
    std::size_t totalSent[5] = {}, totalArrived[5] = {};
    for (std::uint32_t seed = 0; seed < 2000; ++seed) {
        CAPTURE(seed);
        const int loss = static_cast<int>(seed % 5) * 8;
        Pair pair;
        rtc_test::Wire wire(seed, loss, 10, 40'000);
        std::uint64_t now = 1'000'000;
        REQUIRE(pair.connect(wire, now));
        std::uint32_t sent = 0;
        std::set<std::uint32_t> ids;
        for (int tick = 0; tick < 100; ++tick, now += 16'000) {
            std::vector<Bytes> out;
            if (pair.client.send(message(sent, 40 + (sent * 97) % 1100), now, out)) ++sent;
            wire.send_all(0, out, now);
            pair.step(wire, now);
        }
        for (int tick = 0; tick < 300; ++tick, now += 16'000) pair.step(wire, now);
        for (const Bytes& m : pair.atServer) {
            const std::uint32_t id = id_of(m);
            CHECK(ids.insert(id).second);
            CHECK(id < sent);
            CHECK(m == message(id, m.size()));
        }
        CHECK(sent > 20);
        if (seed == 159 || seed == 4) MESSAGE("sent " << sent << " got " << pair.atServer.size());
        // What the network lets through arrives: nothing waits for what was lost.
        CHECK(pair.atServer.size() >= sent * static_cast<std::uint32_t>(100 - loss - 30) / 100);
        totalSent[seed % 5] += sent;
        totalArrived[seed % 5] += pair.atServer.size();
        CHECK(pair.client.established());
        CHECK(pair.server.established());
    }
    for (std::size_t rate = 0; rate < 5; ++rate) {
        CAPTURE(rate);
        CHECK(totalArrived[rate] * 100 >= totalSent[rate] * (100 - rate * 8 - 2));
    }
}

TEST_CASE("rtc sctp: after losing everything for a while, sending works again") {
    Pair pair;
    rtc_test::Wire good(1, 0, 0, 0), cut(2, 100, 0, 0);
    std::uint64_t now = 1'000'000;
    REQUIRE(pair.connect(good, now));
    std::uint32_t sent = 0, refused = 0;
    for (int tick = 0; tick < 600; ++tick, now += 16'000) {
        std::vector<Bytes> out;
        if (!pair.client.send(message(sent++, 1100), now, out)) ++refused;
        cut.send_all(0, out, now);
        pair.step(cut, now);
    }
    CHECK(refused > 300);  // the window closed: what does not fit is dropped
    for (int tick = 0; tick < 100; ++tick, now += 16'000) pair.step(good, now);
    pair.atServer.clear();
    int accepted = 0;
    for (int tick = 0; tick < 100; ++tick, now += 16'000) {
        std::vector<Bytes> out;
        if (pair.client.send(message(sent++, 1100), now, out)) ++accepted;
        good.send_all(0, out, now);
        pair.step(good, now);
    }
    for (int tick = 0; tick < 20; ++tick, now += 16'000) pair.step(good, now);
    CHECK(accepted > 90);
    CHECK(pair.atServer.size() == static_cast<std::size_t>(accepted));
}

TEST_CASE("rtc sctp: hostile chunks: INIT floods, forged cookies, SACKs of what was never sent, fragments") {
    Pair pair;
    std::vector<Bytes> out, data;
    Bytes init{0, 0, 0, 7, 0, 1, 0, 0, 0, 1, 0, 1, 0, 0, 0, 9};
    for (int i = 0; i < 1000; ++i) pair.server.input(packet(0, 1, 0, init), 1'000'000, out, data);
    CHECK(out.size() == 1000);  // each answered, nothing kept
    CHECK_FALSE(pair.server.established());
    out.clear();
    pair.server.update(60'000'000, out);
    CHECK(out.empty());

    // A cookie that the server did not sign opens nothing.
    pair.server.input(packet(1, 10, 0, Bytes(40, 1)), 1'000'000, out, data);
    CHECK(out.empty());
    CHECK_FALSE(pair.server.established());

    rtc_test::Wire wire(1, 0, 0, 0);
    std::uint64_t now = 1'000'000;
    Pair live;
    // The tag each side expects is in the packets it receives.
    std::uint32_t serverTag = 0;
    for (int i = 0; i < 200 && !(live.client.established() && live.server.established()); ++i, now += 10'000) {
        int to = 0;
        rtc_test::Bytes p;
        while (wire.next(now, to, p)) {
            SctpPacket parsed;
            REQUIRE(parse_sctp_packet(p, parsed));
            if (to == 0 && parsed.tag != 0) serverTag = parsed.tag;
            (to == 0 ? live.server : live.client).input(p, now, out, data);
            wire.send_all(1 - to, out, now);
        }
        live.client.update(now, out);
        wire.send_all(0, out, now);
    }
    REQUIRE(live.server.established());
    REQUIRE(serverTag != 0);
    // A SACK of TSNs that were never sent changes nothing.
    Bytes sack(12, 0x7F);
    sack[8] = 0;
    sack[9] = 0;
    live.server.input(packet(serverTag, 3, 0, sack), now, out, data);
    CHECK(live.server.send(message(1, 100), now, out));
    out.clear();

    // Fragments: far beyond the cap, with no end, and overlapping in TSN; nothing is delivered and nothing grows.
    rtc_test::Wire random(11, 0, 0, 0);
    for (int i = 0; i < 20000; ++i) {
        Bytes chunk(13 + random.number() % 600, 0x33);
        const std::uint32_t tsn = random.number();
        for (std::size_t k = 0; k < 4; ++k) chunk[k] = static_cast<std::uint8_t>(tsn >> (24 - 8 * k));
        live.server.input(packet(serverTag, 0, static_cast<std::uint8_t>(random.number() & 2), chunk), now, out, data);
    }
    CHECK(data.empty());
    CHECK(live.server.established());

    // Any bytes at all.
    for (int i = 0; i < 20000; ++i) {
        Bytes value(random.number() % 100, 0);
        for (auto& b : value) b = static_cast<std::uint8_t>(random.number());
        const std::uint8_t type = static_cast<std::uint8_t>(random.number());
        if (type == 6 || type == 7 || type == 8 || type == 14) continue;  // those end it
        live.server.input(packet(serverTag, type, static_cast<std::uint8_t>(random.number()), value), now, out, data);
    }
    CHECK(live.server.established());
    Bytes broken = packet(serverTag, 6, 0, {});
    broken[8] ^= 1;
    live.server.input(broken, now, out, data);
    CHECK(live.server.established());  // a wrong checksum
    live.server.input(packet(serverTag + 2, 6, 0, {}), now, out, data);
    CHECK(live.server.established());  // a wrong tag
    live.server.input(packet(serverTag, 6, 0, {}), now, out, data);
    CHECK_FALSE(live.server.established());
}

TEST_CASE("rtc sctp: over DTLS, as a data channel runs") {
    for (std::uint32_t seed = 0; seed < 40; ++seed) {
        CAPTURE(seed);
        auto serverId = make_dtls_identity(), clientId = make_dtls_identity();
        REQUIRE(serverId.ok());
        REQUIRE(clientId.ok());
        DtlsSession serverTls(true, *serverId, (*clientId)->fingerprint);
        DtlsSession clientTls(false, *clientId, (*serverId)->fingerprint);
        Pair pair;
        rtc_test::Wire wire(seed, static_cast<int>(seed % 3) * 10, 5, 20'000);
        std::uint64_t now = 1'000'000;
        std::uint32_t sent = 0;
        for (int tick = 0; tick < 3000 && pair.atServer.size() < 50; ++tick, now += 16'000) {
            std::vector<Bytes> out, records, data;
            int to = 0;
            rtc_test::Bytes p;
            while (wire.next(now, to, p)) {
                DtlsSession& tls = to == 0 ? serverTls : clientTls;
                SctpAssociation& sctp = to == 0 ? pair.server : pair.client;
                tls.input(p, now, records, data);
                for (const Bytes& d : data) sctp.input(d, now, out, to == 0 ? pair.atServer : pair.atClient);
                for (const Bytes& o : out) tls.send(o, records);
                wire.send_all(1 - to, records, now);
                out.clear();
                data.clear();
            }
            clientTls.update(now, records);
            serverTls.update(now, out);
            wire.send_all(0, records, now);
            wire.send_all(1, out, now);
            out.clear();
            if (clientTls.connected()) {
                pair.client.update(now, out);
                if (pair.client.established() && pair.client.send(message(sent, 1100), now, out)) ++sent;
                for (const Bytes& o : out) clientTls.send(o, records);
                wire.send_all(0, records, now);
                out.clear();
            }
            if (serverTls.connected()) {
                pair.server.update(now, out);
                for (const Bytes& o : out) serverTls.send(o, records);
                wire.send_all(1, records, now);
            }
        }
        CHECK(pair.atServer.size() >= 50);
    }
}

TEST_CASE("rtc sctp: the message numbers go round past 2^32") {
    Pair pair(0xFFFFFFE0u, 0xFFFFFFF0u);
    rtc_test::Wire wire(5, 10, 10, 30'000);
    std::uint64_t now = 1'000'000;
    REQUIRE(pair.connect(wire, now));
    std::vector<Bytes> out;
    for (std::uint32_t i = 0; i < 400; ++i, now += 10'000) {
        if (pair.client.send(message(i, 40), now, out)) wire.send_all(0, out, now);  // 0 is the server
        if (pair.server.send(message(i, 40), now, out)) wire.send_all(1, out, now);
        pair.step(wire, now);
    }
    for (int i = 0; i < 300; ++i, now += 10'000) pair.step(wire, now);
    for (const auto* got : {&pair.atServer, &pair.atClient}) {
        std::set<std::uint32_t> ids;
        for (const Bytes& m : *got) CHECK(ids.insert(id_of(m)).second);
        CHECK(ids.size() > 250);
        CHECK(*ids.rbegin() > 350);  // still delivering long after the wrap
    }
}

TEST_CASE("rtc sctp: an acknowledgement with gaps does not make a full message's packet longer than the path") {
    Pair pair;
    rtc_test::Wire wire(1, 0, 0, 0);
    std::uint64_t now = 1'000'000;
    REQUIRE(pair.connect(wire, now));
    std::vector<Bytes> sent, out, got;
    for (std::uint32_t i = 0; i < 40; ++i) REQUIRE(pair.client.send(message(i, 8), now, sent));
    pair.server.input(sent[0], now, out, got);
    for (std::size_t i = 2; i < sent.size(); i += 2) pair.server.input(sent[i], now, out, got);
    // The first hole is filled: the acknowledgement of this one waits, with all the other holes to report.
    pair.server.input(sent[1], now, out, got);
    out.clear();
    REQUIRE(pair.server.send(message(99, 1150), now, out));
    REQUIRE(out.size() == 2);
    for (const Bytes& p : out) CHECK(p.size() <= kSctpPacketBytes);
    got.clear();
    std::vector<Bytes> back;
    for (const Bytes& p : out) pair.client.input(p, now, back, got);
    REQUIRE(got.size() == 1);
    CHECK(id_of(got[0]) == 99u);

    // A small one takes the acknowledgement with it.
    pair.server.input(sent[3], now, out, got);
    out.clear();
    REQUIRE(pair.server.send(message(100, 8), now, out));
    CHECK(out.size() == 1);
}
