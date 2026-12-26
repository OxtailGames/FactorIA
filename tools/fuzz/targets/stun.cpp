// STUN and the ICE agent that reads it (engine/platform/src/net/rtc/stun.h, ice.h): datagrams anyone can send to the
// port of a WebRTC data channel, and those of a peer that holds the password.
//
// Input: byte 0 = what the rest is. Even: one datagram from a stranger. Odd: the attributes of a message the target signs
// with the password, a request or (byte 1 odd) an answer to the agent's own check. Properties: a stranger gets no answer
// and is not taken for the peer; an answer is small; a message that is read keeps its integrity position inside it.
#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <span>
#include <string>
#include <vector>

#include "fuzz_support.h"
#include "net/rtc/ice.h"
#include "net/rtc/stun.h"

namespace {

using namespace fa;
using namespace fa::net;
using namespace fa::net::rtc;

const Address kPeer = *Address::parse("10.0.0.2:5000");
const IceCredentials kLocal{"local", "0123456789abcdefghijklmn"};
const IceCredentials kRemote{"remote", "nmlkjihgfedcba9876543210"};

void stranger(std::span<const u8> datagram) {
    if (const auto message = parse_stun(datagram)) {
        if (message->integrityAt != 0) {
            if (message->integrityAt + 24 > datagram.size()) fa::fuzz::fail("MESSAGE-INTEGRITY past the end");
            (void)stun_integrity_ok(datagram, *message, kLocal.password);
        }
    }
    IceAgent agent(false, kLocal, kRemote, 7);
    std::vector<Outgoing> out;
    agent.input(kPeer, datagram, 1'000'000, out);
    if (!out.empty() || agent.knows(kPeer) || agent.connected()) fa::fuzz::fail("a stranger was answered");
}

void peer(std::span<const u8> in) {
    IceAgent agent((in[0] & 2) != 0, kLocal, kRemote, 7);
    std::vector<Outgoing> out;
    agent.add_remote(kPeer);
    agent.update(1'000'000, out);
    const bool answer = (in[0] & 1) != 0;
    StunTransaction transaction{};
    if (answer) {
        if (out.empty() || out.front().bytes.size() < kStunHeader) return;
        std::copy_n(out.front().bytes.begin() + 8, transaction.size(), transaction.begin());
    }
    std::span<const u8> rest = in.subspan(1);
    StunWriter w(answer ? ((in[0] & 4) != 0 ? kStunBindingError : kStunBindingSuccess) : kStunBindingRequest,
                 transaction);
    if (!answer) w.username(kLocal.ufrag + ":" + kRemote.ufrag);
    while (rest.size() >= 3) {
        const u16 type = static_cast<u16>((rest[0] << 8) | rest[1]);
        const std::size_t length = std::min<std::size_t>(rest[2], rest.size() - 3);
        w.attribute(type, rest.subspan(3, length));
        rest = rest.subspan(3 + length);
    }
    const Bytes signedMessage = w.finish(answer ? kRemote.password : kLocal.password);
    out.clear();
    agent.input(kPeer, signedMessage, 1'010'000, out);
    agent.update(1'100'000, out);
    for (const Outgoing& o : out)
        if (o.bytes.size() > 160) fa::fuzz::fail("a large answer");
}

}  // namespace

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    if (size < 2 || size > 4096) return 0;
    const std::span<const u8> rest(data + 1, size - 1);
    if ((data[0] & 1) == 0)
        stranger(rest);
    else
        peer(rest);
    return 0;
}
