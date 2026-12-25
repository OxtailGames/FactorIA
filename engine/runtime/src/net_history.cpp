#include "net_history.h"

#include <algorithm>

#include "fa/runtime/internal/engine_impl.h"
#include "fa/runtime/internal/rewind.h"
#include "fa/script/snapshot.h"
#include "fa/ui/ui.h"
#include "resimulation.h"

namespace fa::net {

void FrameHistory::clear() {
    while (!frames_.empty()) drop_front();
    current_ = nullptr;
    capped_ = false;
}

void FrameHistory::drop_front() {
    std::unique_ptr<HistoryFrame> f = std::move(frames_.front());
    frames_.pop_front();
    if (current_ == f.get()) current_ = nullptr;
    if (f->shot) {
        spareShot_ = std::move(f->shot);
        spareShotFrame_ = std::move(f);
    } else {
        spare_ = std::move(f);
    }
}

void FrameHistory::drop_segment() {
    do drop_front();
    while (!frames_.empty() && !frames_.front()->shot);
    if (!frames_.empty()) ScriptSnapshotAccess::forget_before(game_.scripts, snapshot_scripts(*frames_.front()->shot));
}

HistoryFrame* FrameHistory::begin(double dt, int steps, std::uint64_t keep, std::size_t capBytes) {
    current_ = nullptr;
    // Frames that do not follow each other (a scene change, a step run outside a frame, a restore) lead nowhere.
    if (!frames_.empty() &&
        (serial_ != game_.sceneSerial ||
         frames_.back()->step + static_cast<std::uint64_t>(frames_.back()->steps) != game_.fixedStep))
        clear();
    serial_ = game_.sceneSerial;
    // What is older than the oldest step anyone asks for goes, a snapshot and the frames that hang from it at a time.
    while (true) {
        std::size_t next = 1;
        while (next < frames_.size() && !frames_[next]->shot) ++next;
        if (next >= frames_.size() || frames_[next]->step + keep > game_.fixedStep) break;
        drop_segment();
    }
    const bool due = frames_.empty() || game_.fixedStep >= lastShot_ + kCaptureEvery;
    std::unique_ptr<HistoryFrame>& spare = due && spareShotFrame_ ? spareShotFrame_ : spare_;
    std::unique_ptr<HistoryFrame> f = spare ? std::move(spare) : std::make_unique<HistoryFrame>();
    f->step = game_.fixedStep;
    f->dt = dt;
    f->steps = steps;
    f->hasInput = false;
    if (due) {
        f->shot = spareShot_ ? std::move(spareShot_) : std::make_unique<EngineSnapshot>();
        if (Result<void> ok = game_.self->capture(*f->shot); !ok) {
            reason_ = ok.error().message;
            clear();
            return nullptr;
        }
        lastShot_ = game_.fixedStep;
    }
    reason_.clear();
    current_ = f.get();
    frames_.push_back(std::move(f));
    while (bytes() > capBytes &&
           std::any_of(frames_.begin() + 1, frames_.end(), [](const auto& g) { return g->shot != nullptr; })) {
        drop_segment();
        capped_ = true;
    }
    return current_;
}

void FrameHistory::input_sampled() {
    if (!current_ || replaying_) return;
    current_->input = game_.input;
    current_->interpAlpha = game_.interpAlpha;
    current_->hasInput = true;
}

bool FrameHistory::reaches(std::uint64_t step) const {
    return !frames_.empty() && serial_ == game_.sceneSerial && frames_.front()->step <= step;
}

bool FrameHistory::replay(std::uint64_t step, const std::function<void(HistoryFrame&)>& restored,
                          const std::function<bool(HistoryFrame&, bool captured)>& before) {
    if (!reaches(step)) {
        reason_ = "the history does not reach that far back";
        return false;
    }
    std::size_t at = frames_.size() - 1;
    while (at > 0 && (!frames_[at]->shot || frames_[at]->step > step)) --at;
    Input live = game_.input;
    UiSystem ui;
    ui.copy_state_from(game_.ui);
    const double alpha = game_.interpAlpha;
    const std::uint64_t scene = game_.sceneSerial;
    game_.audio.set_replaying(true);  // the restore then keeps the loops it would stop, for the replay to take up
    RestoreOptions options;
    options.keepRecording = true;
    if (Result<void> ok = game_.self->restore(*frames_[at]->shot, options); !ok) {
        game_.audio.set_replaying(false);
        reason_ = ok.error().message;
        return false;
    }
    restored(*frames_[at]);
    {
        const Resimulation again(game_);
        replaying_ = true;
        for (std::size_t i = at; i < frames_.size() && game_.sceneSerial == scene; ++i) {
            HistoryFrame& f = *frames_[i];
            bool captured = false;
            if (f.shot && i != at) {
                captured = static_cast<bool>(game_.self->capture(*f.shot));
                if (!captured) f.shot.reset();
            }
            current_ = &f;
            if (!before(f, captured) || game_.hasPendingScene) break;
            if (f.hasInput) game_.input = f.input;
            game_.interpAlpha = f.interpAlpha;
            game_.run_frame(f.dt, f.steps);
        }
        replaying_ = false;
        current_ = nullptr;
    }
    game_.input = live;
    game_.ui.copy_state_from(ui);
    game_.interpAlpha = alpha;
    game_.input.stop_all_rumble();
    return true;
}

std::size_t FrameHistory::bytes() const {
    std::size_t n = 0;
    for (const auto& f : frames_) n += sizeof(HistoryFrame) + (f->shot ? f->shot->bytes() : 0);
    return n;
}

}  // namespace fa::net
