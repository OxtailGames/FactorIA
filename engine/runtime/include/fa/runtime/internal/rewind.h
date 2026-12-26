// Turning a running game back (docs/REWIND.md): the snapshots play.snapshot keeps by name and the ring of
// runtime.rewind, which holds a capture every few fixed steps and the input of every frame since the oldest one. Any step
// it reaches is the capture before it restored plus the frames after it run again (Impl::resimulating).
#pragma once

#include <cstddef>
#include <cstdint>
#include <deque>
#include <map>
#include <memory>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/platform/input.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/snapshot.h"
#include "fa/script/snapshot.h"
#include "fa/ui/ui.h"

namespace fa {

// The scripts' part of a snapshot, which says how far back their record of the outside must reach (src/snapshot.cpp).
const ScriptImage& snapshot_scripts(const EngineSnapshot& snapshot);

class PlayRewind {
public:
    static constexpr std::size_t kMaxNamed = 32;
    static constexpr std::size_t kMaxNameLength = 64;

    explicit PlayRewind(Engine::Impl& engine) : I(engine) {}

    // ---- the loop (engine.cpp) ---------------------------------------------------------------------------------------
    void frame_starts();                                         // between frames: a capture when one is due
    void frame_input(double dt, int fixedSteps, bool bareStep);  // once this frame's input is in
    void frame_ran();  // between frames: what scripts asked for during the frame, and the ring's bounds
    void broken();     // the game was taken back by somebody else: the ring's past is not this game's any more

    // ---- play.snapshot, play.restore, play.snapshots, play.forget. From inside a frame (a script) a capture or a
    // restore is left for the end of the frame and the answer is {"pending": true}.
    Result<Json> snapshot(const std::string& name);
    Result<Json> restore(const std::string& name, bool keepLater = false);
    // keepLater: what was recorded after that step stays, so a later call can go forward again up to where the game was;
    // it is dropped when the game runs again, which goes on from the step looked at.
    Result<Json> restore_step(std::uint64_t step, bool keepLater = false);
    Result<Json> rewind(double seconds, bool keepLater = false);
    Json list();
    Result<Json> forget(const std::string& name, bool all);
    Result<Json> rename(const std::string& name, const std::string& to);
    // The ring a host keeps when the project keeps none (Engine::set_host_rewind); the game does not see it.
    void set_host(const std::optional<ProjectSettings::RewindSettings>& settings);

private:
    struct Frame {
        Input input;
        double dt = 0.0, interpAlpha = 0.0;
        int steps = 0;
        bool bare = false;     // a fixed step run on its own (Engine::simulate_step)
        bool partial = false;  // a frame a rewind stopped inside: its first `steps` steps, without the frame's end
    };
    struct Key {
        std::unique_ptr<EngineSnapshot> snapshot;
        std::uint64_t frame = 0;  // the first recorded frame after it
    };
    // The run of events the game is in, as a tree: going back and on again starts a new branch of it.
    struct Segment {
        std::uint64_t id = 0;
        std::uint64_t end = ~std::uint64_t{0};  // the last step of it that leads to what comes after
    };
    using Line = std::vector<Segment>;  // from the start to the branch the game is on
    struct Moment {                     // a snapshot by name
        std::unique_ptr<EngineSnapshot> snapshot;
        Line line;  // the run of events it was taken on
    };
    enum class Ask { Snapshot, Restore, Step, Rewind };
    struct Request {
        Ask ask;
        std::string name;
        double value = 0.0;
        bool keepLater = false;
    };

    bool on() const;    // a ring is kept: the project's, or else the host's
    bool seen() const;  // ... and whoever asks now may know of it (the game never sees the host's)
    const ProjectSettings::RewindSettings& settings() const;
    bool later(Ask ask, const std::string& name, double value,
               bool keepLater = false);  // left for the end of the frame
    Result<void> alone() const;          // refused while a network session runs
    void check_stale();                  // drops what a scene change or a reload of scripts or tools ended
    // A moment taken at `step` on `line` led to the game as it runs.
    bool on_line(const Line& line, std::uint64_t step) const;
    void branch(std::uint64_t step);  // the game goes on from `step`: what came after it is another run of events
    void drop_ring();
    void drop_oldest();
    std::size_t ring_bytes() const;
    void forget_record();  // the scripts' record drops what no snapshot kept here needs
    Result<Json> restore_named(const std::string& name, bool keepLater);
    Result<Json> to_step(std::uint64_t step, bool keepLater);
    Result<Json> to_present();  // back to the game kept by keepLater
    // Drops what the recorded past holds beyond its first `frames` frames and `keys` captures; `lastSteps` >= 0: the last
    // frame ran only that many of its steps.
    void cut(std::size_t frames, int lastSteps, std::size_t keys);
    void commit();  // the game goes on from the step looked at
    void replay(const Frame& frame);
    std::unique_ptr<EngineSnapshot> spare_snapshot();  // an image to capture into
    Json went_back(const Json& kept, Json result);     // kept state written back and game.on("restored")

    Engine::Impl& I;
    std::deque<Key> keys_;
    std::deque<std::unique_ptr<Frame>> frames_;
    std::uint64_t firstFrame_ = 0;  // the number of frames_.front()
    std::unique_ptr<EngineSnapshot> spareSnapshot_;
    std::unique_ptr<Frame> spareFrame_;
    std::map<std::string, Moment> named_;
    Line line_ = {Segment{}}, viewLine_;  // viewLine_: of the named moment looked at (viewKeys_ 0)
    std::uint64_t lines_ = 0;             // Segment ids handed out
    std::uint64_t reloads_ = 0;           // times a reload of scripts or tools ended something kept
    std::vector<Request> requests_;
    std::uint64_t scene_ = 0;     // Impl::sceneSerial everything kept here belongs to
    std::uint64_t revision_ = 0;  // World::revision() when the last frame ended
    bool captureDue_ = false;     // something else than the loop changed the game
    bool restoring_ = false;
    bool warnedBudget_ = false;
    std::string unavailable_;  // why the last capture of the ring was refused
    std::optional<ProjectSettings::RewindSettings> host_;
    // Looking at an earlier step with what came after it kept: the game as it was before (null when not), and which part
    // of the record is the past of the step looked at.
    std::unique_ptr<EngineSnapshot> present_;
    std::size_t viewFrames_ = 0, viewKeys_ = 0;
    int viewSteps_ = -1;
    Input liveInput_;  // the devices of now, kept over a replay
    UiSystem liveUi_;
};

}  // namespace fa
