// The page file of a virtual texture (.fvt): the header and directory, then a few of its pages. A damaged file is an error;
// a header that claims a huge picture must not allocate for it.
#include <algorithm>
#include <cstddef>
#include <cstdint>

#include "fa/core/virtual_texture_file.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    const fa::Ktx2Reader read = fa::ktx2_memory_reader(data, size);
    const auto info = fa::read_vt_info(read, size, "fuzz.fvt");
    if (!info) return 0;
    if (info->pages.size() != std::size_t(info->page_count())) fa::fuzz::fail("read_vt_info: a page is missing");
    const int count = int(std::min<std::size_t>(info->pages.size(), 8));
    for (int i = 0; i < count; ++i) {
        const auto page = fa::read_vt_page(read, *info, i, "fuzz.fvt");
        if (page && info->encoding == fa::VtEncoding::Rgba8Zstd && page->size() != fa::kVtPageBytes)
            fa::fuzz::fail("read_vt_page: not a page of pixels");
    }
    return 0;
}
