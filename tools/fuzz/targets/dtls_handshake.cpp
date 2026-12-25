// The DTLS handshake of a WebRTC data channel (engine/platform/src/net/rtc/dtls.h, dtls_wire.h): the messages of an end
// nobody has checked yet, and a real handshake with bytes changed on the way.
//
// Input: byte 0 = what the rest is, modulo 8. 0 to 4: the body of a handshake message for one of the parsers. 5: datagrams
// (each with its length in two bytes, little-endian, before it) to a server and to a client. 6 and 7: changes to a real
// handshake, four bytes each: which datagram, where (two bytes) and the bits to flip. Properties: what a parser returns
// lies inside the body; a stranger is never connected; a handshake that does connect carries data both ways unchanged.
#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <deque>
#include <memory>
#include <span>
#include <utility>
#include <vector>

#include "fuzz_support.h"
#include "net/rtc/dtls.h"

namespace {

using namespace fa::net::rtc;

void inside(ByteView part, ByteView body) {
    if (part.empty()) return;
    if (part.data() < body.data() || part.data() + part.size() > body.data() + body.size())
        fa::fuzz::fail("a view outside the message");
}

void parsers(unsigned which, ByteView body) {
    if (which == 0) {
        if (const auto h = parse_client_hello(body))
            for (const ByteView v : {h->random, h->sessionId, h->cookie, h->cipherSuites, h->compression, h->groups,
                                     h->signatureAlgorithms})
                inside(v, body);
    } else if (which == 1) {
        if (const auto h = parse_server_hello(body)) inside(h->random, body);
        if (const auto v = parse_hello_verify(body)) inside(*v, body);
    } else if (which == 2) {
        if (const auto v = parse_certificate_message(body)) inside(*v, body);
    } else if (which == 3) {
        if (const auto k = parse_server_key_exchange(body)) {
            inside(k->publicKey, body);
            inside(k->params, body);
            inside(k->signature, body);
        }
    } else {
        if (const auto v = parse_client_key_exchange(body)) inside(*v, body);
        if (const auto v = parse_certificate_verify(body)) inside(v->signature, body);
    }
}

const std::shared_ptr<const DtlsIdentity>& identity() {
    static const std::shared_ptr<const DtlsIdentity> made = [] {
        auto result = make_dtls_identity();
        if (!result.ok()) fa::fuzz::fail("no certificate");
        return result.value();
    }();
    return made;
}

void stranger(ByteView in) {
    DtlsSession server(true, identity(), identity()->fingerprint);
    DtlsSession client(false, identity(), identity()->fingerprint);
    std::vector<Bytes> out, data;
    client.update(1'000'000, out);
    std::size_t received = 0, sent = 0;
    while (in.size() >= 2) {
        const std::size_t length = std::min<std::size_t>(std::size_t(in[0]) | (std::size_t(in[1]) << 8), in.size() - 2);
        const ByteView datagram = in.subspan(2, length);
        in = in.subspan(2 + length);
        out.clear();
        server.input(datagram, 1'000'000, out, data);
        for (const Bytes& b : out) sent += b.size();
        received += datagram.size();
        client.input(datagram, 1'000'000, out, data);
    }
    if (server.connected() || client.connected() || !data.empty()) fa::fuzz::fail("a stranger connected");
    // Before the cookie a server answers with less than it was sent.
    if (sent > received + 64) fa::fuzz::fail("an answer larger than the question");
}

void changed(ByteView in) {
    DtlsSession server(true, identity(), identity()->fingerprint);
    DtlsSession client(false, identity(), identity()->fingerprint);
    std::deque<std::pair<bool, Bytes>> wire;  // to the server?
    std::vector<Bytes> out, data;
    std::uint64_t now = 1'000'000;
    unsigned datagrams = 0;
    for (int step = 0; step < 40 && !(server.connected() && client.connected()); ++step, now += 250'000) {
        out.clear();
        client.update(now, out);
        for (Bytes& b : out) wire.emplace_back(true, std::move(b));
        out.clear();
        server.update(now, out);
        for (Bytes& b : out) wire.emplace_back(false, std::move(b));
        for (int handled = 0; !wire.empty() && handled < 64; ++handled) {
            auto [toServer, bytes] = std::move(wire.front());
            wire.pop_front();
            const unsigned number = datagrams++;
            for (std::size_t i = 0; i + 4 <= in.size(); i += 4) {
                const std::size_t at = std::size_t(in[i + 1]) | (std::size_t(in[i + 2]) << 8);
                if (in[i] == number && !bytes.empty()) bytes[at % bytes.size()] ^= in[i + 3];
            }
            out.clear();
            (toServer ? server : client).input(bytes, now, out, data);
            for (Bytes& b : out) wire.emplace_back(!toServer, std::move(b));
        }
    }
    if (!server.connected() || !client.connected()) return;
    const Bytes message{1, 2, 3, 4, 5};
    for (const bool toServer : {true, false}) {
        out.clear();
        data.clear();
        if (!(toServer ? client : server).send(message, out)) fa::fuzz::fail("a connected end cannot send");
        std::vector<Bytes> ignored;
        for (const Bytes& b : out) (toServer ? server : client).input(b, now, ignored, data);
        if (data.size() != 1 || data.front() != message)
            fa::fuzz::fail("data changed after a handshake that was touched");
    }
}

}  // namespace

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    if (size == 0 || size > 16384) return 0;
    const unsigned which = data[0] % 8;
    const ByteView rest(data + 1, size - 1);
    if (which < 5)
        parsers(which, rest);
    else if (which == 5)
        stranger(rest);
    else if (rest.size() <= 64)
        changed(rest);
    return 0;
}
