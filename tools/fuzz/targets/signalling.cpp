// The signalling of a WebRTC data channel (engine/platform/src/net/rtc/signal.h): the offer, the answer and the
// candidates the other end sends over the connection.
//
// Input: one message. Properties: what is read is within its limits, and written again it reads the same, byte for byte.
#include <algorithm>
#include <cstddef>
#include <cstdint>

#include "fuzz_support.h"
#include "net/rtc/signal.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    using namespace fa::net::rtc;
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    if (size > 8192) return 0;
    const auto first = parse_signal(ByteView(data, size));
    if (!first) return 0;
    if (first->count > kSignalCandidates || first->ufrag.size() > kSignalUfrag ||
        first->password.size() > kSignalPassword)
        fa::fuzz::fail("a signal over its limits");
    for (std::size_t i = 0; i < first->count; ++i)
        if (first->candidates[i].host.empty() || first->candidates[i].host.size() > kSignalHost)
            fa::fuzz::fail("a candidate over its limits");
    const Bytes written = encode_signal(*first);
    if (written.size() != size || !std::equal(written.begin(), written.end(), data))
        fa::fuzz::fail("a signal changes when written again");
    return 0;
}
