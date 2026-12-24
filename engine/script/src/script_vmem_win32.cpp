#include "script_vmem.h"

#ifndef NOMINMAX
#define NOMINMAX
#endif
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>

namespace fa::vmem {

// VirtualAlloc reserves at multiples of the allocation granularity (64 KB); a smaller unit would leave holes.
std::size_t granularity() {
    SYSTEM_INFO info{};
    ::GetSystemInfo(&info);
    return info.dwAllocationGranularity;
}

void* reserve(std::size_t bytes) { return ::VirtualAlloc(nullptr, bytes, MEM_RESERVE, PAGE_NOACCESS); }

bool commit(void* base, std::size_t from, std::size_t to) {
    if (to <= from) return true;
    return ::VirtualAlloc(static_cast<char*>(base) + from, to - from, MEM_COMMIT, PAGE_READWRITE) != nullptr;
}

void release(void* base, std::size_t) {
    if (base) ::VirtualFree(base, 0, MEM_RELEASE);
}

}  // namespace fa::vmem
