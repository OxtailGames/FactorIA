// fa/core/thread_stack.h: the calling thread's stack left, and a recursion budget that fits it.
#include <doctest.h>

#include <algorithm>
#include <cstring>

#include "fa/core/thread_stack.h"

using namespace fa;

// AddressSanitizer looking for uses after return moves the locals whose address is taken to a fake stack on the heap: the
// blocks below then spend no real stack.
#if defined(__SANITIZE_ADDRESS__)
#define FA_TEST_FAKE_STACK 1
#elif defined(__has_feature)
#if __has_feature(address_sanitizer)
#define FA_TEST_FAKE_STACK 1
#endif
#endif

namespace {

// Spends about `bytes` of stack, then measures what is left.
std::size_t left_below(std::size_t bytes) {
    volatile char block[16 * 1024];
    std::memset(const_cast<char*>(block), 1, sizeof block);
    const std::size_t left = bytes > sizeof block ? left_below(bytes - sizeof block) : thread_stack_left();
    return left + block[bytes % sizeof block] - 1;  // the block is used after the call: no tail call, no elision
}

}  // namespace

TEST_CASE("thread_stack_left: the calling thread's stack, smaller deeper in the call stack") {
    const std::size_t here = thread_stack_left();
#if defined(__EMSCRIPTEN__) || defined(_WIN32) || defined(__APPLE__) || defined(__linux__)
    REQUIRE(here > 0);  // every platform the engine ships on can tell
#endif
    if (here == 0) return;
    CHECK(here < std::size_t(1) << 32);  // a stack, not an address
    const std::size_t deeper = left_below(64 * 1024);
    CHECK(deeper < here);
#if !defined(FA_TEST_FAKE_STACK)
    CHECK(here - deeper >= 64 * 1024);
    CHECK(here - deeper < 256 * 1024);
#endif
}

TEST_CASE("fit_stack_budget: what is wanted, or less on a stack that cannot hold it with the reserve to spare") {
    const std::size_t here = thread_stack_left();
    if (here == 0) {
        CHECK(fit_stack_budget(12345) == 12345);  // the platform cannot tell: what was asked
        return;
    }
    CHECK(fit_stack_budget(64 * 1024) == 64 * 1024);  // the main thread holds a small budget
    const std::size_t huge = fit_stack_budget(std::size_t(1) << 40);
    CHECK(huge < here);
    CHECK(here - huge >= kDefaultStackReserve - 4096);  // the reserve stays free (less the frames between the calls)

    // A thread of 1 MB (an iOS main thread, an Android app thread): 2 MB do not fit, what does leaves the reserve free.
    std::size_t left = 0, budget = 0, smallLeft = 0, smallBudget = 0;
    const bool ran = run_on_thread_with_stack(1024 * 1024, [&] {
        left = thread_stack_left();
        budget = fit_stack_budget(2 * 1024 * 1024);
    });
#if !defined(__EMSCRIPTEN__)
    REQUIRE(ran);
#endif
    if (!ran) return;
    CHECK(left > 900 * 1024);
    // What the thread really has can be more than it asked for (macOS adds a few pages; glibc may reuse the larger stack
    // of a thread that ended), so the budget is checked against `left`: the reserve below it, at most what was wanted.
    CHECK(budget <= 2 * 1024 * 1024);
    CHECK(budget + kDefaultStackReserve <= left + 4096);
    CHECK(budget + 4096 >= std::min<std::size_t>(2 * 1024 * 1024, left - kDefaultStackReserve));
    // A thread smaller than twice the reserve gets half of what it has.
    REQUIRE(run_on_thread_with_stack(256 * 1024, [&] {
        smallLeft = thread_stack_left();
        smallBudget = fit_stack_budget(2 * 1024 * 1024);
    }));
    CHECK(smallLeft > 200 * 1024);
    // glibc may hand the new thread a cached stack of a thread that ended (up to four times the size asked for), so the
    // budget is checked against what the thread really has, not against what was asked.
    if (smallLeft < 2 * kDefaultStackReserve) {
        CHECK(smallBudget <= smallLeft / 2 + 4096);
        CHECK(smallBudget >= smallLeft / 2 - 4096);
    } else {
        CHECK(smallBudget + kDefaultStackReserve <= smallLeft + 4096);
    }
}
