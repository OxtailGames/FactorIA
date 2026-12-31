#pragma once
// Counts what the test program asks of the heap on this thread (alloc_count.cpp replaces operator new): what a test of
// "an unchanged frame asks for nothing" reads.
#include <cstddef>

// The sanitizers define operator new themselves and MSVC's debug containers ask the heap for their bookkeeping: there the
// count says nothing (kCountsAllocations) and operator new stays as it is under a sanitizer.
#if defined(__has_feature)
#if __has_feature(address_sanitizer) || __has_feature(thread_sanitizer) || __has_feature(memory_sanitizer)
#define FA_EDITOR_ALLOC_COUNT_OFF 1
#endif
#endif
#if !defined(FA_EDITOR_ALLOC_COUNT_OFF) && (defined(__SANITIZE_ADDRESS__) || defined(__SANITIZE_THREAD__))
#define FA_EDITOR_ALLOC_COUNT_OFF 1
#endif

namespace fa::editor::testing {
#if defined(FA_EDITOR_ALLOC_COUNT_OFF) || (defined(_ITERATOR_DEBUG_LEVEL) && _ITERATOR_DEBUG_LEVEL > 0)
inline constexpr bool kCountsAllocations = false;
#else
inline constexpr bool kCountsAllocations = true;
#endif
std::size_t allocations();  // since the program started, of the calling thread
}  // namespace fa::editor::testing
