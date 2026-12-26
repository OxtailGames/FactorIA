// The SCTP of a WebRTC data channel (engine/platform/src/net/rtc/sctp.h): packets as the other end of the DTLS
// connection writes them, which signalling lets a stranger be.
//
// Input: byte 0 = who gets the packets. Even: an end waiting for a connection. Odd: an end of a connection that is up, with
// its tag written into each packet. Then packets, each with its length in two bytes (little-endian) before it; the target
// writes their checksum. Properties: no message larger than the limit, nothing delivered that was not sent, and answers
// stay within what an association may have in flight.
#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <span>
#include <utility>
#include <vector>

#include "fuzz_support.h"
#include "net/rtc/sctp.h"

namespace {

using namespace fa::net::rtc;

void checksum(Bytes& packet) {
    if (packet.size() < kSctpHeader) return;
    std::fill_n(packet.begin() + 8, 4, std::uint8_t(0));
    const std::uint32_t crc = crc32c(packet);
    for (std::size_t i = 0; i < 4; ++i) packet[8 + i] = static_cast<std::uint8_t>(crc >> (8 * i));
}

}  // namespace

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    if (size == 0 || size > 16384) return 0;
    const bool up = (data[0] & 1) != 0;
    ByteView in(data + 1, size - 1);
    {
        SctpPacket raw;
        if (parse_sctp_packet(in, raw)) {
            ByteView rest = raw.chunks;
            SctpChunk chunk;
            while (next_sctp_chunk(rest, chunk)) {
            }
        }
    }
    SctpAssociation listener(false);
    SctpAssociation initiator(true);
    std::vector<Bytes> out, back, messages;
    std::uint64_t now = 1'000'000;
    Bytes tagged;  // the common header of a packet the initiator sends to the listener
    if (up) {
        initiator.update(now, out);
        for (int round = 0; round < 4 && !out.empty(); ++round) {
            back.clear();
            for (const Bytes& p : out) listener.input(p, now, back, messages);
            out.clear();
            for (const Bytes& p : back) initiator.input(p, now, out, messages);
        }
        if (!initiator.established() || !listener.established()) fa::fuzz::fail("an association that does not come up");
        out.clear();
        if (!initiator.send(Bytes{1, 2, 3}, now, out) || out.empty()) fa::fuzz::fail("an association that cannot send");
        tagged = out.front();
    }
    std::size_t fed = 3, delivered = 0;
    while (in.size() >= 2 && !listener.closed()) {
        const std::size_t length = std::min<std::size_t>(std::size_t(in[0]) | (std::size_t(in[1]) << 8), in.size() - 2);
        Bytes packet(in.begin() + 2, in.begin() + 2 + static_cast<std::ptrdiff_t>(length));
        in = in.subspan(2 + length);
        if (up && packet.size() >= 8) std::copy_n(tagged.begin(), 8, packet.begin());
        checksum(packet);
        fed += packet.size();
        out.clear();
        messages.clear();
        now += 20'000;
        listener.input(packet, now, out, messages);
        listener.update(now, out);
        for (const Bytes& m : messages) {
            if (m.size() > kSctpMaxMessage) fa::fuzz::fail("a message over the limit");
            delivered += m.size();
        }
        std::size_t answered = 0;
        for (const Bytes& p : out) answered += p.size();
        if (answered > 8 * kSctpMtu + 4 * packet.size()) fa::fuzz::fail("answers out of proportion");
    }
    if (delivered > fed) fa::fuzz::fail("more delivered than was sent");
    return 0;
}
