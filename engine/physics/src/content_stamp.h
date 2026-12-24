// Private: a number that names one content of something big that changes rarely (a heightfield's grid, a navigation grid),
// so the snapshot copies it only when it differs. Never handed out twice in a process, never restored and never part of
// the simulation: two equal stamps mean equal contents.
#pragma once

#include <atomic>
#include <cstdint>

namespace fa::detail {

inline std::uint64_t next_content_stamp() {
    static std::atomic<std::uint64_t> last{0};
    return last.fetch_add(1, std::memory_order_relaxed) + 1;
}

}  // namespace fa::detail
