// The plain forms of operator new, counted. The aligned ones stay the library's, with their own delete.
#include "alloc_count.h"

#include <cstdlib>
#include <new>

#if defined(__GNUC__) && !defined(__clang__)
#pragma GCC diagnostic ignored "-Wmismatched-new-delete"  // these are the pair: GCC sees free() in one
#endif

namespace {
thread_local std::size_t g_allocations = 0;

[[maybe_unused]] void* counted(std::size_t size) noexcept {
    ++g_allocations;
    return std::malloc(size ? size : 1);
}
}  // namespace

namespace fa::editor::testing {
std::size_t allocations() { return g_allocations; }
}  // namespace fa::editor::testing

#if !defined(FA_EDITOR_ALLOC_COUNT_OFF)
void* operator new(std::size_t size) {
    if (void* p = counted(size)) return p;
    throw std::bad_alloc();
}
void* operator new[](std::size_t size) { return operator new(size); }
void* operator new(std::size_t size, const std::nothrow_t&) noexcept { return counted(size); }
void* operator new[](std::size_t size, const std::nothrow_t&) noexcept { return counted(size); }
void operator delete(void* p) noexcept { std::free(p); }
void operator delete[](void* p) noexcept { std::free(p); }
void operator delete(void* p, std::size_t) noexcept { std::free(p); }
void operator delete[](void* p, std::size_t) noexcept { std::free(p); }
void operator delete(void* p, const std::nothrow_t&) noexcept { std::free(p); }
void operator delete[](void* p, const std::nothrow_t&) noexcept { std::free(p); }
#endif
