// thread_stack_left, fit_stack_budget and run_on_thread_with_stack (fa/core/thread_stack.h): stack bounds from the OS.
#if defined(_WIN32)
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#ifndef _WIN32_WINNT
#define _WIN32_WINNT 0x0A00  // GetCurrentThreadStackLimits (Windows 8 and later)
#endif
#include <windows.h>

#include <intrin.h>  // _AddressOfReturnAddress
#include <process.h>
#elif defined(__EMSCRIPTEN__)
#include <emscripten/stack.h>
#endif
#if !defined(_WIN32)
#include <limits.h>  // PTHREAD_STACK_MIN
#include <pthread.h>
#include <unistd.h>
#endif

#include <algorithm>
#include <cstdint>

#include "fa/core/thread_stack.h"

namespace fa {

namespace {

// The lowest address the calling thread's stack may grow down to, or 0 when the platform cannot tell. Every platform the
// engine runs on grows its stack downwards.
std::uintptr_t stack_low_end() {
#if defined(_WIN32)
    ULONG_PTR low = 0, high = 0;
    GetCurrentThreadStackLimits(&low, &high);  // the whole reservation, the guard pages at its low end included
    // Windows keeps the guard page and the stack guarantee (the room an overflow handler gets) at the low end: an access
    // there raises the stack overflow. SetThreadStackGuarantee with 0 reads the guarantee without changing it.
    ULONG guarantee = 0;
    SetThreadStackGuarantee(&guarantee);
    SYSTEM_INFO info{};
    GetSystemInfo(&info);
    return low == 0 ? 0 : std::uintptr_t(low) + guarantee + 2u * info.dwPageSize;
#elif defined(__EMSCRIPTEN__)
    return std::uintptr_t(emscripten_stack_get_end());  // the shadow stack in linear memory: STACK_SIZE at link time
#elif defined(__APPLE__)
    pthread_t self = pthread_self();
    const auto top = reinterpret_cast<std::uintptr_t>(pthread_get_stackaddr_np(self));  // the high end
    const std::size_t size = pthread_get_stacksize_np(self);
    return top > size ? top - size : 0;
#else
    // glibc and bionic: the stack below the guard pages; for the main thread, what its resource limit lets it grow to.
    pthread_attr_t attr;
    if (pthread_getattr_np(pthread_self(), &attr) != 0) return 0;
    void* addr = nullptr;
    std::size_t size = 0;
    const int failed = pthread_attr_getstack(&attr, &addr, &size);
    pthread_attr_destroy(&attr);
    return failed ? 0 : reinterpret_cast<std::uintptr_t>(addr);
#endif
}

#if defined(_WIN32)
unsigned __stdcall thread_entry(void* arg) {
    (*static_cast<const std::function<void()>*>(arg))();
    return 0;
}
#else
void* thread_entry(void* arg) {
    (*static_cast<const std::function<void()>*>(arg))();
    return nullptr;
}
#endif

}  // namespace

std::size_t thread_stack_left() {
    // This frame's address, as QuickJS reads its own: the address of a local would be on AddressSanitizer's fake stack
    // (on the heap) when it looks for uses after return.
#if defined(_MSC_VER) && !defined(__clang__)
    const auto sp = reinterpret_cast<std::uintptr_t>(_AddressOfReturnAddress());
#else
    const auto sp = reinterpret_cast<std::uintptr_t>(__builtin_frame_address(0));
#endif
    const std::uintptr_t low = stack_low_end();
    return low != 0 && sp > low ? std::size_t(sp - low) : 0;
}

std::size_t fit_stack_budget(std::size_t wanted, std::size_t reserve) {
    const std::size_t left = thread_stack_left();
    if (left == 0) return wanted;
    const std::size_t usable = left > 2 * reserve ? left - reserve : left / 2;
    return std::min(wanted, usable);
}

bool run_on_thread_with_stack(std::size_t stackBytes, const std::function<void()>& fn) {
    void* arg = const_cast<std::function<void()>*>(&fn);
#if defined(_WIN32)
    // The size is the reservation, not the first commit: without the flag a size under the executable's own reservation is
    // ignored.
    const auto handle = reinterpret_cast<HANDLE>(
        _beginthreadex(nullptr, unsigned(stackBytes), thread_entry, arg, STACK_SIZE_PARAM_IS_A_RESERVATION, nullptr));
    if (!handle) return false;
    WaitForSingleObject(handle, INFINITE);
    CloseHandle(handle);
    return true;
#else
    const long page = sysconf(_SC_PAGESIZE);
    const std::size_t pageBytes = page > 0 ? std::size_t(page) : 4096;
    std::size_t size = std::max<std::size_t>(stackBytes, PTHREAD_STACK_MIN);
    size = (size + pageBytes - 1) / pageBytes * pageBytes;  // macOS refuses a size that is not a whole number of pages
    pthread_attr_t attr;
    if (pthread_attr_init(&attr) != 0) return false;
    pthread_t thread{};
    const bool started =
        pthread_attr_setstacksize(&attr, size) == 0 && pthread_create(&thread, &attr, thread_entry, arg) == 0;
    pthread_attr_destroy(&attr);
    if (started) pthread_join(thread, nullptr);
    return started;
#endif
}

}  // namespace fa
