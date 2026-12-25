// DTLS 1.2 between our two ends, through losses, and against hostile bytes.
#include <doctest.h>

#include <algorithm>
#include <memory>
#include <string>

#include "../src/net/rtc/dtls.h"
#include "fa/core/pubkey.h"
#include "rtc_test_net.h"

using namespace fa::net::rtc;

namespace {

std::shared_ptr<const DtlsIdentity> identity() {
    auto made = make_dtls_identity();
    REQUIRE(made.ok());
    return *made;
}

struct Pair {
    std::shared_ptr<const DtlsIdentity> serverId = identity(), clientId = identity();
    DtlsSession server{true, serverId, clientId->fingerprint};
    DtlsSession client{false, clientId, serverId->fingerprint};
    std::vector<Bytes> atServer, atClient;  // application data received

    // Runs until both are connected, one failed, or the time is up.
    void handshake(rtc_test::Wire& wire, std::uint64_t& nowUs, std::uint64_t durationUs = 120'000'000) {
        const std::uint64_t end = nowUs + durationUs;
        for (; nowUs < end; nowUs += 20'000) {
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
            if (server.failed() || client.failed() || (server.connected() && client.connected())) return;
        }
    }

    void exchange(const Bytes& payload) {
        std::vector<Bytes> out, back, data;
        REQUIRE(client.send(payload, out));
        for (const Bytes& d : out) server.input(d, 0, back, data);
        REQUIRE(data.size() == 1);
        CHECK(data[0] == payload);
        out.clear();
        data.clear();
        REQUIRE(server.send(payload, out));
        for (const Bytes& d : out) client.input(d, 0, back, data);
        REQUIRE(data.size() == 1);
        CHECK(data[0] == payload);
        CHECK(back.empty());
    }
};

Bytes text(const char* s) { return Bytes(s, s + std::char_traits<char>::length(s)); }

}  // namespace

TEST_CASE("rtc dtls: the certificate is a self-signed P-256 one that our parser reads and verifies") {
    const auto id = identity();
    const auto parsed = fa::crypto::parse_certificate(id->certificate);
    REQUIRE(parsed.ok());
    CHECK(parsed->key.kind == fa::crypto::KeyKind::EcP256);
    CHECK(fa::crypto::verify_certificate_signature(*parsed, parsed->key).ok());
    CHECK(id->certificate.size() < 600);
    CHECK(identity()->fingerprint != id->fingerprint);
}

TEST_CASE("rtc dtls: client and server connect with each suite and group and exchange data") {
    for (const std::uint16_t suite : {kCipherChacha20, kCipherAes128Gcm}) {
        for (const std::uint16_t group : {kGroupX25519, kGroupP256}) {
            CAPTURE(suite);
            CAPTURE(group);
            Pair pair;
            pair.client.offer_only(suite, group);
            rtc_test::Wire wire(1, 0, 0, 0);
            std::uint64_t now = 1'000'000;
            pair.handshake(wire, now);
            CAPTURE(pair.server.error());
            CAPTURE(pair.client.error());
            REQUIRE(pair.server.connected());
            REQUIRE(pair.client.connected());
            CHECK(pair.client.cipher_suite() == suite);
            CHECK(pair.server.cipher_suite() == suite);
            pair.exchange(text("hello"));
            pair.exchange(Bytes(1150, 0x5A));
        }
    }
}

TEST_CASE("rtc dtls: the handshake finishes through losses, repeats and reordering") {
    int failures = 0;
    for (std::uint32_t seed = 0; seed < 300; ++seed) {
        CAPTURE(seed);
        Pair pair;
        rtc_test::Wire wire(seed, static_cast<int>(seed % 4) * 10, 15, 80'000);
        std::uint64_t now = 1'000'000;
        pair.handshake(wire, now);
        // What is still on the wire (the server's last flight may have been lost) keeps arriving.
        for (int i = 0; i < 200 && !(pair.server.connected() && pair.client.connected()); ++i)
            pair.handshake(wire, now, 500'000);
        if (!pair.server.connected() || !pair.client.connected()) ++failures;
        CHECK(pair.atServer.empty());
        CHECK(pair.atClient.empty());
    }
    CHECK(failures == 0);
}

TEST_CASE("rtc dtls: a certificate other than the announced one ends the handshake") {
    for (const bool wrongServer : {false, true}) {
        CAPTURE(wrongServer);
        const auto serverId = identity(), clientId = identity(), other = identity();
        Pair pair;
        DtlsSession server(true, serverId, wrongServer ? clientId->fingerprint : other->fingerprint);
        DtlsSession client(false, clientId, wrongServer ? other->fingerprint : serverId->fingerprint);
        std::vector<Bytes> toServer, toClient, data;
        for (std::uint64_t now = 1'000'000; now < 20'000'000; now += 100'000) {
            client.update(now, toServer);
            server.update(now, toClient);
            for (const Bytes& d : toServer) server.input(d, now, toClient, data);
            toServer.clear();
            for (const Bytes& d : toClient) client.input(d, now, toServer, data);
            toClient.clear();
        }
        CHECK_FALSE((server.connected() && client.connected()));
        CHECK((wrongServer ? client : server).failed());
        CHECK_FALSE((wrongServer ? client : server).connected());
    }
}

TEST_CASE("rtc dtls: a server keeps nothing for a ClientHello without its cookie, and survives any bytes") {
    Pair pair;
    std::vector<Bytes> hello, answer, data;
    pair.client.update(1'000'000, hello);
    REQUIRE(hello.size() == 1);
    // Every ClientHello without a cookie gets the same small answer and leaves the server as it was.
    for (int i = 0; i < 100; ++i) {
        answer.clear();
        pair.server.input(hello[0], 1'000'000, answer, data);
        REQUIRE(answer.size() == 1);
        CHECK(answer[0].size() < hello[0].size());
    }
    answer.clear();
    pair.server.update(60'000'000, answer);
    CHECK(answer.empty());  // no flight, no timer
    CHECK_FALSE(pair.server.failed());

    rtc_test::Wire random(7, 0, 0, 0);
    for (int i = 0; i < 20000; ++i) {
        Bytes damaged = hello[0];
        if (i % 4 == 0) {
            damaged.assign(random.number() % 200, 0);
            for (auto& b : damaged) b = static_cast<std::uint8_t>(random.number());
        } else {
            for (std::uint32_t changes = 1 + random.number() % 6; changes > 0; --changes)
                damaged[random.number() % damaged.size()] = static_cast<std::uint8_t>(random.number());
        }
        answer.clear();
        pair.server.input(damaged, 1'000'000, answer, data);
        CHECK_FALSE(pair.server.connected());
        CHECK_FALSE(pair.server.failed());
    }
    CHECK(data.empty());
    rtc_test::Wire wire(3, 0, 0, 0);
    std::uint64_t now = 2'000'000;
    pair.handshake(wire, now);
    CHECK(pair.server.connected());
}

TEST_CASE("rtc dtls: repeated, forged and plaintext records change nothing once connected") {
    Pair pair;
    rtc_test::Wire wire(1, 0, 0, 0);
    std::uint64_t now = 1'000'000;
    pair.handshake(wire, now);
    REQUIRE(pair.server.connected());
    std::vector<Bytes> out, back, data;
    REQUIRE(pair.client.send(text("once"), out));
    pair.server.input(out[0], now, back, data);
    pair.server.input(out[0], now, back, data);
    CHECK(data.size() == 1);

    data.clear();
    out.clear();
    REQUIRE(pair.client.send(text("twice"), out));
    Bytes forged = out[0];
    forged.back() ^= 1;
    pair.server.input(forged, now, back, data);
    Bytes farAway = out[0];
    farAway[5] = 0x7F;  // the top byte of the sequence number
    pair.server.input(farAway, now, back, data);
    CHECK(data.empty());
    pair.server.input(out[0], now, back, data);
    CHECK(data.size() == 1);  // the forgeries did not move the replay window

    Bytes plainAlert;
    const std::uint8_t fatal[2] = {2, 40};
    write_dtls_record(plainAlert, kDtlsAlert, 0, 100, fatal);
    pair.server.input(plainAlert, now, back, data);
    Bytes plainData;
    write_dtls_record(plainData, kDtlsData, 0, 101, fatal);
    pair.server.input(plainData, now, back, data);
    CHECK(pair.server.connected());
    CHECK(data.size() == 1);

    // A handshake fragment in the clear with any message number, the next one too: each end stays connected.
    for (std::uint16_t number = 0; number < 16; ++number) {
        for (const int type : {0, 1, 2, 11, 16, 20}) {
            DtlsWriter w;
            w.u8_(static_cast<std::uint8_t>(type));
            w.u24_(4);
            w.u16_(number);
            w.u24_(0);
            w.u24_(4);
            w.bytes(Bytes(4, 0));
            Bytes record;
            write_dtls_record(record, kDtlsHandshake, 0, 200u + number, w.out);
            pair.server.input(record, now, back, data);
            pair.client.input(record, now, back, data);
        }
    }
    CHECK(pair.server.connected());
    CHECK(pair.client.connected());
    CHECK_FALSE(pair.server.failed());
    CHECK_FALSE(pair.client.failed());

    out.clear();
    pair.client.close(out);
    REQUIRE(out.size() == 1);
    pair.server.input(out[0], now, back, data);
    CHECK(pair.server.failed());
    CHECK_FALSE(pair.server.send(text("late"), back));
}

namespace {

// The handshake message of a datagram in pieces of a datagram each, as a browser cuts a ClientHello that does not fit.
std::vector<Bytes> cut(const Bytes& datagram, std::uint32_t size, std::uint64_t& record) {
    std::size_t used = 0, fragmentUsed = 0;
    const auto r = parse_dtls_record(datagram, used);
    REQUIRE(r.has_value());
    const auto f = parse_dtls_fragment(r->fragment, fragmentUsed);
    REQUIRE(f.has_value());
    std::vector<Bytes> pieces;
    for (std::uint32_t from = 0; from < f->length; from += size) {
        const std::uint32_t length = std::min<std::uint32_t>(size, f->length - from);
        DtlsWriter w;
        w.u8_(f->type);
        w.u24_(f->length);
        w.u16_(f->sequence);
        w.u24_(from);
        w.u24_(length);
        w.bytes(f->data.subspan(from, length));
        Bytes piece;
        write_dtls_record(piece, kDtlsHandshake, 0, record++, w.out);
        pieces.push_back(std::move(piece));
    }
    return pieces;
}

}  // namespace

TEST_CASE("rtc dtls: a ClientHello that takes several datagrams, with and without its cookie") {
    Pair pair;
    std::vector<Bytes> toServer, toClient, data;
    std::uint64_t record = 100;
    pair.client.update(1'000'000, toServer);
    REQUIRE(toServer.size() == 1);
    const std::vector<Bytes> first = cut(toServer[0], 30, record);
    REQUIRE(first.size() > 2);
    // Without the start there is nothing to put together.
    for (std::size_t i = 1; i < first.size(); ++i) pair.server.input(first[i], 1'000'000, toClient, data);
    CHECK(toClient.empty());
    for (const Bytes& d : first) pair.server.input(d, 1'000'000, toClient, data);
    REQUIRE(toClient.size() == 1);  // HelloVerifyRequest
    toServer.clear();
    pair.client.input(toClient[0], 1'000'000, toServer, data);
    REQUIRE(toServer.size() == 1);
    toClient.clear();
    for (const Bytes& d : cut(toServer[0], 30, record)) pair.server.input(d, 1'000'000, toClient, data);
    CHECK_FALSE(toClient.empty());  // the server's flight
    toServer.clear();
    for (const Bytes& d : toClient) pair.client.input(d, 1'000'000, toServer, data);
    toClient.clear();
    for (const Bytes& d : toServer) pair.server.input(d, 1'000'000, toClient, data);
    for (const Bytes& d : toClient) pair.client.input(d, 1'000'000, toServer, data);
    CHECK(pair.server.connected());
    CHECK(pair.client.connected());
}

TEST_CASE("rtc dtls: overlapping and oversized handshake fragments") {
    Pair pair;
    std::vector<Bytes> toServer, toClient, data;
    pair.client.update(1'000'000, toServer);
    for (const Bytes& d : toServer) pair.server.input(d, 1'000'000, toClient, data);
    toServer.clear();
    for (const Bytes& d : toClient) pair.client.input(d, 1'000'000, toServer, data);  // HelloVerifyRequest
    toClient.clear();
    for (const Bytes& d : toServer) pair.server.input(d, 1'000'000, toClient, data);
    toServer.clear();
    // The server's flight reaches the client cut into overlapping pieces of 60 bytes, each in a record of its own.
    std::uint64_t record = 100;
    for (const Bytes& datagram : toClient) {
        for (std::size_t at = 0; at < datagram.size();) {
            std::size_t used = 0;
            const auto r = parse_dtls_record(ByteView(datagram).subspan(at), used);
            REQUIRE(r.has_value());
            at += used;
            std::size_t fragmentUsed = 0;
            const auto f = parse_dtls_fragment(r->fragment, fragmentUsed);
            REQUIRE(f.has_value());
            for (std::uint32_t from = 0; from < f->length; from += 40) {
                const std::uint32_t size = std::min<std::uint32_t>(60, f->length - from);
                DtlsWriter w;
                w.u8_(f->type);
                w.u24_(f->length);
                w.u16_(f->sequence);
                w.u24_(from);
                w.u24_(size);
                w.bytes(f->data.subspan(from, size));
                Bytes piece;
                write_dtls_record(piece, kDtlsHandshake, 0, record++, w.out);
                pair.client.input(piece, 1'000'000, toServer, data);
            }
            if (f->length == 0)
                pair.client.input(ByteView(datagram).subspan(at - used, used), 1'000'000, toServer, data);
        }
    }
    CHECK_FALSE(toServer.empty());  // the client answered with its own flight
    toClient.clear();
    for (const Bytes& d : toServer) pair.server.input(d, 1'000'000, toClient, data);
    for (const Bytes& d : toClient) pair.client.input(d, 1'000'000, toServer, data);
    CHECK(pair.server.connected());
    CHECK(pair.client.connected());

    // A message longer than the cap is not reassembled.
    DtlsWriter w;
    w.u8_(kHsCertificate);
    w.u24_(0xFFFFFF);
    w.u16_(9);
    w.u24_(0);
    w.u24_(4);
    w.u24_(0);
    w.u8_(0);
    Bytes huge;
    write_dtls_record(huge, kDtlsHandshake, 0, 200, w.out);
    Pair fresh;
    std::vector<Bytes> out;
    fresh.client.update(1'000'000, out);
    fresh.client.input(huge, 1'000'000, out, data);
    CHECK_FALSE(fresh.client.failed());
}

TEST_CASE("rtc dtls: a signature by another key than the certificate's fails the handshake") {
    for (const bool badServer : {true, false}) {
        CAPTURE(badServer);
        Pair good;
        auto forged = std::make_shared<DtlsIdentity>(*(badServer ? good.serverId : good.clientId));
        forged->key = identity()->key;  // the certificate, and so its fingerprint, stay
        const std::shared_ptr<const DtlsIdentity> other = forged;
        DtlsSession server(true, badServer ? other : good.serverId, good.clientId->fingerprint);
        DtlsSession client(false, badServer ? good.clientId : other, good.serverId->fingerprint);
        std::vector<Bytes> toServer, toClient, data;
        std::uint64_t now = 1'000'000;
        for (int i = 0; i < 100 && !server.failed() && !client.failed(); ++i, now += 20'000) {
            server.update(now, toClient);
            client.update(now, toServer);
            for (const Bytes& d : toClient) client.input(d, now, toServer, data);
            toClient.clear();
            for (const Bytes& d : toServer) server.input(d, now, toClient, data);
            toServer.clear();
        }
        CHECK((badServer ? client : server).failed());
        CHECK_FALSE(server.connected());
    }
}

TEST_CASE("rtc dtls: a ServerHello may only carry an empty renegotiation_info") {
    for (const int length : {0, 1, 2}) {  // 2 = an empty one with a byte after it
        CAPTURE(int(length));
        DtlsWriter w;
        w.u16_(0xfefd);
        w.bytes(Bytes(32, 7));
        w.u8_(0);  // no session id
        w.u16_(0xc02b);
        w.u8_(0);
        DtlsWriter info;
        info.u8_(static_cast<std::uint8_t>(length == 2 ? 0 : length));
        info.bytes(Bytes(static_cast<std::size_t>(length == 2 ? 1 : length), 9));
        DtlsWriter extensions;
        extensions.u16_(0xff01);
        extensions.vector16(info.out);
        w.vector16(extensions.out);
        CHECK(parse_server_hello(w.out).has_value() == (length == 0));
    }
}
