// The record and fragment layer of the DTLS of a WebRTC data channel (engine/platform/src/net/rtc/dtls_wire.h): the
// first bytes of every datagram anyone can send.
//
// Input: one datagram. Properties: each record and fragment lies inside it and takes at least a header; a record written
// again reads the same.
#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <span>

#include "fuzz_support.h"
#include "net/rtc/dtls_wire.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    using namespace fa::net::rtc;
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    if (size > 65536) return 0;
    ByteView rest(data, size);
    while (!rest.empty()) {
        std::size_t used = 0;
        const auto record = parse_dtls_record(rest, used);
        if (!record) break;
        if (used < kDtlsRecordHeader || used > rest.size() || record->fragment.size() != used - kDtlsRecordHeader)
            fa::fuzz::fail("a record past the datagram");
        Bytes written;
        write_dtls_record(written, record->type, record->epoch, record->sequence, record->fragment);
        std::size_t again = 0;
        const auto second = parse_dtls_record(written, again);
        if (!second || second->type != record->type || second->epoch != record->epoch ||
            second->sequence != record->sequence || !std::equal(second->fragment.begin(), second->fragment.end(),
                                                                 record->fragment.begin(), record->fragment.end()))
            fa::fuzz::fail("a record changes when written again");
        ByteView fragments = record->fragment;
        while (record->type == kDtlsHandshake && !fragments.empty()) {
            std::size_t took = 0;
            const auto fragment = parse_dtls_fragment(fragments, took);
            if (!fragment) break;
            if (took < kDtlsHandshakeHeader || took > fragments.size() ||
                std::uint64_t(fragment->offset) + fragment->data.size() > fragment->length)
                fa::fuzz::fail("a fragment past its message");
            fragments = fragments.subspan(took);
        }
        rest = rest.subspan(used);
    }
    return 0;
}
