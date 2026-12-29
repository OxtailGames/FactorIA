// Work of the editor that reads the disk, on a thread of its own: the handle starts it, the UI thread asks whether it
// is done and takes the result. Nothing here ever waits on the UI thread: cancel() (and starting again) sets the flag
// the work checks and lets go of it. Only the destructor waits, up to kCloseWaitMs, so that quitting does not tear the
// process down under a thread that is still reading.
#pragma once

#include <atomic>
#include <chrono>
#include <memory>
#include <thread>
#include <utility>

#include "fa/platform/app.h"

namespace fa::editor {

template <class Result>
class BackgroundJob {
public:
    BackgroundJob() = default;
    BackgroundJob(const BackgroundJob&) = delete;
    BackgroundJob& operator=(const BackgroundJob&) = delete;
    BackgroundJob(BackgroundJob&& o) noexcept : state_(std::move(o.state_)) {}
    BackgroundJob& operator=(BackgroundJob&& o) noexcept {
        if (this != &o) {
            cancel();
            state_ = std::move(o.state_);
        }
        return *this;
    }
    ~BackgroundJob() {
        if (!state_) return;
        state_->cancel.store(true);
        const auto deadline = std::chrono::steady_clock::now() + std::chrono::milliseconds(kCloseWaitMs);
        while (!state_->done.load(std::memory_order_acquire) && std::chrono::steady_clock::now() < deadline)
            std::this_thread::sleep_for(std::chrono::milliseconds(2));
    }

    static constexpr int kCloseWaitMs = 300;

    // Runs `work(cancel)` (any work in flight is cancelled). It owns copies of all it reads. `owner` names it to the
    // app, which is woken when it ends, and must outlive the run (a literal).
    template <class Work>
    void start(const char* owner, Work work) {
        cancel();
        state_ = std::make_shared<State>();
        std::thread([state = state_, work = std::move(work), owner]() mutable {
            const AppWakeOnExit wake(owner);
            state->result = work(std::as_const(state->cancel));
            state->done.store(true, std::memory_order_release);
        }).detach();
    }
    // As start(), for a check that runs again and again: the app is woken only when `news(result)` says there is
    // something to show. Otherwise the result waits for the next frame something else asks for.
    template <class Work, class News>
    void start_quiet(const char* owner, Work work, News news) {
        cancel();
        state_ = std::make_shared<State>();
        std::thread([state = state_, work = std::move(work), news = std::move(news), owner]() mutable {
            state->result = work(std::as_const(state->cancel));
            const bool wake = news(std::as_const(state->result));
            state->done.store(true, std::memory_order_release);
            if (wake) app_wake(owner);
        }).detach();
    }
    bool valid() const { return state_ != nullptr; }
    bool running() const { return state_ && !state_->done.load(std::memory_order_acquire); }
    bool ready() const { return state_ && state_->done.load(std::memory_order_acquire); }
    // Until the run in flight ends: for what must be done before going on (a file being written at close).
    void wait() const {
        while (running()) std::this_thread::sleep_for(std::chrono::milliseconds(1));
    }
    // The finished result (ready() is true); the handle is empty afterwards.
    Result take() {
        if (!state_) return Result{};
        Result out = std::move(state_->result);
        state_.reset();
        return out;
    }
    void cancel() {
        if (state_) state_->cancel.store(true);
        state_.reset();
    }

private:
    struct State {
        std::atomic<bool> cancel{false};
        std::atomic<bool> done{false};  // `result` is complete (it is written before this is set)
        Result result{};
    };
    std::shared_ptr<State> state_;
};

}  // namespace fa::editor
