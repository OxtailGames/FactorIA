// What a loop that draws on demand sleeps on: a wake from any thread, coalesced, the input of the window system and a
// time limit. Desktop only (on the web wait() returns at once).
#pragma once

#include <atomic>

namespace fa {

class LoopWaker {
public:
    LoopWaker();
    ~LoopWaker();
    LoopWaker(const LoopWaker&) = delete;
    LoopWaker& operator=(const LoopWaker&) = delete;

    // Any thread. True when no wake was pending: only that call signals the loop, the others are folded into it.
    // `owner` (a static string) names who woke it; the name of the first of a folded group is kept.
    bool wake(const char* owner = "app");
    // The loop's thread, after take() answered true: who woke it.
    const char* owner() const;
    // The loop's thread: true when wake() was called since the last take().
    bool take();
    // The loop's thread: returns when a wake is pending, when `inputFd` can be read (Linux, macOS; -1: none), when a
    // window message is queued for the thread (Windows), or after `seconds` (< 0: no limit). It may also return early.
    void wait(double seconds, int inputFd = -1);

private:
    std::atomic<bool> pending_{false};
    std::atomic<const char*> owner_{"app"};
#if defined(_WIN32)
    void* event_ = nullptr;
#elif !defined(__EMSCRIPTEN__)
    int pipe_[2] = {-1, -1};
#endif
};

// The waker of the window's loop (app_wake signals it). A test may sleep on it in a loop of its own.
LoopWaker& app_loop_waker();

}  // namespace fa
