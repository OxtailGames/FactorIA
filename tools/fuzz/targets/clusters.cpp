// A mesh cluster file (.fclu): the header and tables, then a few pages and their clusters. A damaged file is an error; a
// header that claims a huge mesh must not allocate for it. The header's and tables' hashes are made right first, and the
// clusters are also decoded from bytes that no page hash vouched for, so the fuzzer reaches what reads them.
#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <span>
#include <vector>

#include "fa/scene/mesh_cluster_file.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    namespace clusters = fa::clusters;
    std::vector<std::uint8_t> file(data, data + size);
    if (file.size() >= clusters::kHeaderBytes) {
        std::uint32_t headerBytes = 0;
        std::memcpy(&headerBytes, file.data() + 8, 4);
        if (headerBytes >= clusters::kHeaderBytes && headerBytes <= file.size()) {
            const std::uint64_t tables = clusters::cluster_file_hash(
                std::span(file).subspan(clusters::kHeaderBytes, headerBytes - clusters::kHeaderBytes));
            std::memcpy(file.data() + 144, &tables, 8);
        }
        const std::uint64_t head = clusters::cluster_file_hash(std::span(file).first(152));
        std::memcpy(file.data() + 152, &head, 8);
    }
    const clusters::Reader read = fa::ktx2_memory_reader(file.data(), file.size());
    const auto info = clusters::read_cluster_info(read, file.size(), "fuzz.fclu");
    if (!info) return 0;
    if (info->slots.size() != info->clusters.size()) fa::fuzz::fail("read_cluster_info: a cluster has no place");
    const std::size_t pages = std::min<std::size_t>(info->pages.size(), 4);
    for (std::size_t p = 0; p < pages; ++p) {
        const auto page = clusters::read_cluster_page(read, *info, std::uint32_t(p), "fuzz.fclu");
        if (page && page->size() != info->pages[p].bytes) fa::fuzz::fail("read_cluster_page: not the page's size");
        const std::uint64_t at = info->pagesOffset + p * std::uint64_t(clusters::kPageBytes);
        if (at >= file.size()) continue;
        const std::span<const std::uint8_t> raw = std::span(file).subspan(
            std::size_t(at), std::min<std::size_t>(file.size() - std::size_t(at), info->pages[p].bytes));
        int decoded = 0;
        for (std::size_t c = 0; c < info->clusters.size() && decoded < 16; ++c) {
            if (info->slots[c].page != p) continue;
            ++decoded;
            const auto cluster = clusters::decode_cluster(*info, raw, std::uint32_t(c));
            if (!cluster) continue;
            if (cluster->positions.size() != info->clusters[c].vertexCount)
                fa::fuzz::fail("decode_cluster: not the cluster's vertices");
            for (const std::uint8_t i : cluster->triangles)
                if (i >= cluster->positions.size()) fa::fuzz::fail("decode_cluster: a triangle has no vertex");
        }
    }
    return 0;
}
