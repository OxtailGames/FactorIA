// The last frames of a game, so that it can be taken back a few steps and played again with other facts
// (docs/design/NETWORK_PREDICTION.md, "History"): a snapshot every few steps, and per frame the input and whatever its
// owner keeps with it. It knows nothing of sessions: network prediction uses it, and so can a rollback of
// deterministic games. Private to fa_runtime.
#pragma once

#include <cstdint>
#include <deque>
#include <functional>
#include <memory>
#include <string>

#include "fa/platform/input.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/snapshot.h"

namespace fa::net {

struct HistoryFrame {
    std::unique_ptr<EngineSnapshot> shot;  // the game before this frame; null on the frames between two captures
    std::uint64_t step = 0;                // fixed steps done before it
    Input input;
    bool hasInput = false;
    double dt = 0;
    double interpAlpha = 1;
    int steps = 0;
    std::shared_ptr<void> state;  // what the owner of the history keeps with the frame; recycled with it
};

class FrameHistory {
public:
    // The most steps between two snapshots.
    static constexpr std::uint64_t kCaptureEvery = 4;

    explicit FrameHistory(Engine::Impl& game) : game_(game) {}

    // Between two frames: notes the frame about to run, with a snapshot when one is due. `keep` steps of the past stay.
    // Null when a snapshot was due and the game refuses it (reason()): nothing before this moment is reached again.
    HistoryFrame* begin(double dt, int steps, std::uint64_t keep);
    void input_sampled();  // inside the frame, once its input is there
    HistoryFrame* current() { return current_; }
    bool replaying() const { return replaying_; }
    const std::string& reason() const { return reason_; }

    bool reaches(std::uint64_t step) const;  // the game can be taken back to before `step` steps were done, or earlier
    // Takes the game back to the newest snapshot with at most `step` steps done and plays every frame since again.
    // `restored` runs right after the restore; `before` before each frame, `captured` tells it that the frame's
    // snapshot was just taken again. False, with reason(): nothing changed.
    bool replay(std::uint64_t step, const std::function<void(HistoryFrame&)>& restored,
                const std::function<void(HistoryFrame&, bool captured)>& before);
    void clear();

    std::size_t bytes() const;

private:
    void drop_front();

    Engine::Impl& game_;
    std::deque<std::unique_ptr<HistoryFrame>> frames_;  // the first one always has a snapshot
    std::unique_ptr<HistoryFrame> spare_;
    std::unique_ptr<EngineSnapshot> spareShot_;
    HistoryFrame* current_ = nullptr;
    std::uint64_t lastShot_ = 0;
    std::uint64_t serial_ = 0;  // of the scene the frames are of
    bool replaying_ = false;
    std::string reason_;
};

}  // namespace fa::net
