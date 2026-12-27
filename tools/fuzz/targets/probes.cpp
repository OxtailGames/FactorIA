// The baked light probe file of a scene (decode_probe_set): groups, positions, spherical harmonics and validity flags, and
// since version 2 the chunks of the probe volumes. Every
// count is checked against the size of the file before anything is allocated. A set that decodes must encode again to a set
// that decodes.
#include <cstddef>
#include <cstdint>
#include <vector>

#include "fa/scene/light_probes.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    auto set = fa::decode_probe_set(data, size, "fuzz.probes");
    // The same bytes read in parts: the header and directory, then each chunk the directory lists.
    auto bytes = fa::probe_header_bytes(data, size, size, "fuzz.probes");
    bool parts = false;
    if (bytes.ok() && bytes.value() <= size) {
        auto directory = fa::decode_probe_directory(data, std::size_t(bytes.value()), size, "fuzz.probes");
        parts = directory.ok();
        if (parts)
            for (const fa::ProbeVolumeData& v : directory->volumes)
                for (const fa::ProbeChunkInfo& c : v.chunks) {
                    auto chunk = fa::decode_probe_chunk(v, c, data + std::size_t(c.offset), std::size_t(c.size),
                                                        "fuzz.probes");
                    if (!chunk.ok() && set.ok()) fa::fuzz::fail("a chunk of a probe file that decodes does not decode");
                }
    }
    if (!set.ok()) return 0;
    if (!parts) fa::fuzz::fail("a probe file that decodes has no directory that decodes");
    const std::vector<std::uint8_t> again = fa::encode_probe_set(*set);
    if (!fa::decode_probe_set(again.data(), again.size(), "again.probes").ok())
        fa::fuzz::fail("a probe set that decoded does not decode again after encode_probe_set");
    return 0;
}
