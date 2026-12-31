#include <fa/platform/loop_waker.h>

#include <algorithm>
#include <cmath>

#if defined(_WIN32)
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#elif !defined(__EMSCRIPTEN__)
#include <fcntl.h>
#include <poll.h>
#include <unistd.h>
#endif

namespace fa {

const char* LoopWaker::owner() const { return owner_.load(); }

namespace {
#if !defined(__EMSCRIPTEN__)
// Whole milliseconds, rounded up (a deadline is never waited short of), for up to a day; < 0: no limit.
int wait_ms(double seconds) {
    if (!(seconds >= 0.0)) return -1;
    return static_cast<int>(std::ceil(std::min(seconds, 86400.0) * 1000.0));
}
#endif
}  // namespace

#if defined(_WIN32)

LoopWaker::LoopWaker() : event_(CreateEventW(nullptr, FALSE, FALSE, nullptr)) {}

LoopWaker::~LoopWaker() {
    if (event_) CloseHandle(static_cast<HANDLE>(event_));
}

bool LoopWaker::wake(const char* owner) {
    if (!pending_.load()) owner_.store(owner);
    if (pending_.exchange(true)) return false;
    if (event_) SetEvent(static_cast<HANDLE>(event_));
    return true;
}

bool LoopWaker::take() { return pending_.exchange(false); }

void LoopWaker::wait(double seconds, int inputFd) {
    (void)inputFd;
    if (pending_.load()) return;
    const int ms = wait_ms(seconds);
    const DWORD limit = ms < 0 ? INFINITE : static_cast<DWORD>(ms);
    HANDLE handle = static_cast<HANDLE>(event_);
    // MWMO_INPUTAVAILABLE: also returns for messages that were queued before the call and not read yet.
    MsgWaitForMultipleObjectsEx(handle ? 1u : 0u, &handle, limit, QS_ALLINPUT, MWMO_INPUTAVAILABLE);
}

#elif defined(__EMSCRIPTEN__)

LoopWaker::LoopWaker() = default;
LoopWaker::~LoopWaker() = default;
bool LoopWaker::wake(const char* owner) {
    if (!pending_.load()) owner_.store(owner);
    return !pending_.exchange(true);
}
bool LoopWaker::take() { return pending_.exchange(false); }
void LoopWaker::wait(double, int) {}

#else

LoopWaker::LoopWaker() {
    if (pipe(pipe_) != 0) {
        pipe_[0] = pipe_[1] = -1;
        return;
    }
    for (const int fd : pipe_) {
        fcntl(fd, F_SETFL, fcntl(fd, F_GETFL, 0) | O_NONBLOCK);
        fcntl(fd, F_SETFD, FD_CLOEXEC);
    }
}

LoopWaker::~LoopWaker() {
    for (const int fd : pipe_)
        if (fd >= 0) close(fd);
}

bool LoopWaker::wake(const char* owner) {
    if (!pending_.load()) owner_.store(owner);
    if (pending_.exchange(true)) return false;
    const char byte = 1;
    // A full pipe already wakes the loop, so a write that does not fit is not an error.
    if (pipe_[1] >= 0 && write(pipe_[1], &byte, 1) < 0) return true;
    return true;
}

bool LoopWaker::take() {
    // Drained first: a wake that comes in between leaves at most a byte behind (one wait that returns early), never a
    // pending wake without its byte.
    char bytes[64];
    while (pipe_[0] >= 0 && read(pipe_[0], bytes, sizeof(bytes)) > 0) {
    }
    return pending_.exchange(false);
}

void LoopWaker::wait(double seconds, int inputFd) {
    if (pending_.load()) return;
    int ms = wait_ms(seconds);
    if (pipe_[0] < 0 && (ms < 0 || ms > 50)) ms = 50;  // no pipe (out of descriptors): look for a wake now and then
    pollfd fds[2] = {{pipe_[0], POLLIN, 0}, {inputFd, POLLIN, 0}};  // poll() ignores a negative descriptor
    (void)poll(fds, 2, ms);
}

#endif

LoopWaker& app_loop_waker() {
    static auto* waker = new LoopWaker();  // never destroyed: a detached thread may wake while the process exits
    return *waker;
}

}  // namespace fa
