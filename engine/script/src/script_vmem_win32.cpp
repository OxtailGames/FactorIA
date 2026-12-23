#include "script_vmem.h"

#include <windows.h>

namespace fa::vmem {

std::size_t page_size() {
    SYSTEM_INFO info{};
    ::GetSystemInfo(&info);
    return info.dwPageSize;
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
