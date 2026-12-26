// Linux, macOS, iOS and Android. The web builds with this suffix too (it is not Windows), so the file is empty there.
#if !defined(__EMSCRIPTEN__)

#include "script_vmem.h"

#include <sys/mman.h>
#include <unistd.h>

#ifndef MAP_NORESERVE
#define MAP_NORESERVE 0
#endif

namespace fa::vmem {

std::size_t granularity() {
    const long n = ::sysconf(_SC_PAGESIZE);
    return n > 0 ? static_cast<std::size_t>(n) : 4096;
}

void* reserve(std::size_t bytes) {
    void* p = ::mmap(nullptr, bytes, PROT_NONE, MAP_PRIVATE | MAP_ANON | MAP_NORESERVE, -1, 0);
    return p == MAP_FAILED ? nullptr : p;
}

bool commit(void* base, std::size_t from, std::size_t to) {
    if (to <= from) return true;
    return ::mprotect(static_cast<char*>(base) + from, to - from, PROT_READ | PROT_WRITE) == 0;
}

void release(void* base, std::size_t bytes) {
    if (base) ::munmap(base, bytes);
}

}  // namespace fa::vmem

#endif
