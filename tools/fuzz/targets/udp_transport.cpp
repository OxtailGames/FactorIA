// The real-time transport over UDP (fa/platform/net/udp_transport.h): the bytes anyone can send to its port
// (decode_handshake, and a whole server fed with them) and the frames of a peer that holds the keys (parse_frame,
// Connection::handle_frames).
//
// Input: byte 0 = what the rest is. Even: one datagram. Odd: the plaintext of datagrams, each with its length in two
// bytes (little-endian) before it. Properties: a handshake message that is read is read the same after being written
// again; a server never answers a datagram with more bytes than it received and takes no connection from it; what a
// connection delivers never holds more than what the peer sent.
#include <cstddef>
#include <cstdint>
#include <memory>
#include <span>
#include <vector>

#include "fa/platform/net/udp_transport.h"
#include "fuzz_support.h"
#include "net/connection.h"
#include "net/wire.h"

namespace {

using namespace fa;
using namespace fa::net;

const Address kServer = *Address::parse("10.0.0.1:1");
const Address kStranger = *Address::parse("10.0.0.2:2");

void handshake(std::span<const u8> datagram) {
    wire::Handshake first;
    if (!wire::decode_handshake(datagram, first)) return;
    std::vector<u8> written;
    wire::encode_handshake(first, written);
    wire::Handshake second;
    if (!wire::decode_handshake(written, second)) fa::fuzz::fail("a handshake message cannot be read again");
    if (second.type != first.type || second.protocol != first.protocol || second.clientNonce != first.clientNonce ||
        second.gameVersion != first.gameVersion || second.ephemeral != first.ephemeral || second.code != first.code ||
        second.cookie != first.cookie || second.identity != first.identity || second.signature != first.signature)
        fa::fuzz::fail("a handshake message changes when written again");
}

void server(const NetIdentity& identity, std::span<const u8> datagram) {
    MemoryNetwork network;
    std::size_t answered = 0;
    network.set_intercept([&](const Address& from, const Address&, std::vector<u8>& data) {
        if (from == kServer) answered += data.size();
        return true;
    });
    std::vector<std::unique_ptr<DatagramSocket>> sockets;
    sockets.push_back(network.open(kServer));
    auto transport = UdpTransport::listen(std::move(sockets), identity, {});
    if (!transport.ok()) fa::fuzz::fail("a server cannot listen");
    network.inject(kStranger, kServer, datagram);
    (*transport)->update(1'000'000);
    if (answered > datagram.size()) fa::fuzz::fail("an answer larger than the question");
    Event event;
    if ((*transport)->poll(event) || !(*transport)->peers().empty() || (*transport)->pending_count() != 0)
        fa::fuzz::fail("a connection from one datagram");
}

struct Discard final : Connection::Sender {
    void datagram(std::span<const u8>) override {}
};

void frames(std::span<const u8> in) {
    Connection connection(1, crypto::Key{}, crypto::Key{}, ConnectionConfig{}, 1'000'000);
    Discard out;
    u64 now = 1'000'000;
    // Something in flight, so that acknowledgements have what to acknowledge.
    const std::vector<u8> message(3000, 7);
    for (int i = 0; i < 4; ++i) {
        SendOptions options;
        options.delivery = Delivery(i);
        (void)connection.send(message, options, now);
    }
    connection.update(now, out);
    EventQueue events;
    std::size_t delivered = 0, sent = 0;
    wire::Reader reader{in};
    while (reader.ok && reader.left() > 0 && !connection.dead()) {
        const u16 size = reader.u16_();
        const std::span<const u8> plaintext = reader.take(std::min<std::size_t>(size, reader.left()));
        sent += plaintext.size();
        connection.handle_frames(plaintext, now, events);
        now += 20'000;
        connection.update(now, out);
    }
    for (const Event& e : events.events) delivered += e.data.size();
    if (delivered > sent) fa::fuzz::fail("more delivered than was sent");
    (void)connection.stats(now);
}

}  // namespace

extern "C" int LLVMFuzzerTestOneInput(const uint8_t* data, size_t size) {
    static const NetIdentity identity = [] {
        fa::fuzz::quiet();
        crypto::Ed25519Seed seed{};
        seed[0] = 1;
        return NetIdentity::from_seed(seed);
    }();
    if (size == 0 || size > (1u << 20)) return 0;
    const std::span<const u8> rest(data + 1, size - 1);
    if ((data[0] & 1) == 0) {
        handshake(rest);
        if (rest.size() <= kMaxDatagramBytes) server(identity, rest);
    } else {
        frames(rest);
    }
    return 0;
}
