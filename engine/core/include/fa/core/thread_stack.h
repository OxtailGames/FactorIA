// How much native stack the calling thread has left, for code that recurses deeply and must stop before it runs out (the
// QuickJS runtimes: their call stack limit has to fit the stack of the thread that runs them).
#pragma once

#include <cstddef>
#include <functional>

namespace fa {

// What fit_stack_budget keeps free below the recursion's limit by default: the native code that runs between two of the
// recursion's own checks (an engine function a script calls, a JSON writer, a regular expression), and the guard pages.
inline constexpr std::size_t kDefaultStackReserve = std::size_t(256) * 1024;

// Bytes of stack the calling thread has left below the caller's frame, down to the lowest address it may use (the guard
// pages are not counted where the platform reports them). 0 when the platform cannot tell.
std::size_t thread_stack_left();

// How much stack a deep recursion that starts here may use (QuickJS's JS_SetMaxStackSize, set right after its
// JS_NewRuntime or JS_UpdateStackTop on the thread that will run it): `wanted`, or less when the calling thread's stack
// cannot hold it and still keep `reserve` bytes free below it. A thread whose whole stack left is under twice `reserve`
// gets half of what it has left. `wanted` when the platform cannot tell how big the stack is.
std::size_t fit_stack_budget(std::size_t wanted, std::size_t reserve = kDefaultStackReserve);

// Runs `fn` on a new thread whose stack is `stackBytes` (rounded up to what the platform accepts) and waits for it. False,
// with `fn` not run, when the thread could not be started (a build without threads, such as the web one).
bool run_on_thread_with_stack(std::size_t stackBytes, const std::function<void()>& fn);

}  // namespace fa
