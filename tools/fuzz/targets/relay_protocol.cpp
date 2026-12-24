// What a relay's two ends say to each other (fa/platform/net/relay_protocol.h): anyone can send these bytes to a relay or
// to a peer of one.
//
// Input: one datagram. Properties: a message that is read, written again and read says the same.
#include <cstddef>
#include <cstdint>
#include <vector>

#include "fa/platform/net/relay_protocol.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    using namespace fa::net;
    if (size > 4096) return 0;
    relay::Message first;
    if (!relay::decode({data, size}, first)) return 0;
    std::vector<fa::u8> written, again;
    relay::encode(first, written);
    relay::Message second;
    if (!relay::decode(written, second)) fa::fuzz::fail("a relay message cannot be read again");
    relay::encode(second, again);
    if (written != again) fa::fuzz::fail("a relay message changes when written again");
    return 0;
}
