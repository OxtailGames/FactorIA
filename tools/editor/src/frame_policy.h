#pragma once
// When the editor needs another frame: the answer it gives the platform loop (AppDesc::needs_frame, fa/platform/frame_pacer.h). The
// events and the wakes are the platform's business; here is what the editor knows: what waits, what moves, what has a deadline. Pure
// logic, tested headless; Editor::frame_activity fills it.
#include <array>
#include <cstdint>
#include <utility>
#include <vector>

#include "fa/platform/frame_pacer.h"

namespace fa::editor {

struct EditorActivity {
    bool waiting = false;  // work to run now: a queued AI or MCP call, a sliced command, a step, a project to open
    bool playing = false;  // the game runs (not paused)
    bool held = false;     // a mouse button or a key is held down
    bool moving = false;   // a panel, a preview or the edit view moves by itself
    // Something runs on another thread and the screen shows how far it is: its name (null: nothing). It wakes the loop
    // when it ends; until then a frame every kProgressSeconds.
    const char* job = nullptr;
    bool jobEnded = false;  // a job was running and none is now: one frame takes what it left
    double wakeIn = -1.0;   // the earliest time something else asked for (< 0: none)
    // Names for the record of why a frame ran (static strings; null: the app).
    const char* waitingFor = nullptr;
    const char* movingBy = nullptr;
    const char* wakeOwner = nullptr;
};

// Nothing here repeats by itself: an editor where nothing waits, moves or has a deadline draws no frame at all.
// Progress of work on another thread is drawn at most this often.
inline constexpr double kProgressSeconds = 0.1;
// The game running in a covered or minimised window keeps its speed; a loop without the display's wait is held to this.
inline constexpr double kPlaySeconds = 1.0 / 120.0;

FrameRequest frame_request(const EditorActivity& a);

// Whether a panel that shows files looks at them now (Editor::files_due), `age` seconds after its last look: when a
// file changed (kFilesFloorSeconds at most often) or `seconds` passed. `wakeIn` >= 0: it wants a frame then, which is
// how it keeps looking where nothing tells of changes (`watched` false) or how it takes a change that came too soon.
// A negative age (a look put off into the future) is never due.
struct FilesDue {
    bool due = false;
    double wakeIn = -1.0;
};
inline constexpr double kFilesFloorSeconds = 0.2;
FilesDue files_look(double age, bool changed, bool watched, double seconds);

// The picture of the scene in the edit view is a texture the editor keeps: a frame draws the world again only when the
// picture can have changed, so a pointer over a panel, a caret or a message does not pay for the scene. What the picture
// depends on and can be compared:
struct SceneKey {
    std::uint64_t world = 0, entities = 0, generation = 0, files = 0;
    std::uint64_t draws = 0;          // Engine::draw_count: a capture draws into the same target
    std::uint64_t hidden = 0;         // the layers the Tilemap tool hides
    int width = 0, height = 0;        // of the game's target
    int view = 0;                     // the viewport's debug view
    bool fxClock = false;             // "Animate effects in edit view": the renderer's effects clock runs or not
    std::array<double, 12> camera{};  // the free camera (all zero: the game's camera, which is part of the world)
    bool operator==(const SceneKey&) const = default;
};
class ScenePicture {
public:
    // Something that may change the picture without showing in the key: input that reaches the view or that a panel acts
    // on, a command, a job's result. The next frames draw, since the panels act after the scene of a frame was drawn.
    void touch() { left_ = kTouchedFrames; }
    // True: this frame draws the world. `moving`: whatever the key says (a preview, a held button, the game).
    // `always`: a frame that runs draws, but that alone is not a change: a paused game, whose picture still settles.
    bool wants(const SceneKey& key, bool moving, bool always = false) {
        asked_ = key;
        changed_ = moving || left_ > 0 || !(key == last_);
        if (!changed_ && still_ == 0 && !loading_) return always;
        if (left_ > 0)
            --left_;
        else if (!changed_ && still_ > 0)
            --still_;
        return true;
    }
    // The world was drawn: `key` as it is after the draw, `still` what the renderer says is left to do if nothing else
    // changes (Renderer::still_work().frames()). It counts from the last change: the frames drawn for it count it down.
    // `loading` (StillWork::loading): something arrives a step a frame, and each step is a change.
    void drawn(const SceneKey& key, int still = 0, bool loading = false) {
        last_ = key;
        if (changed_ || loading || loading_) still_ = still;
        loading_ = loading;
        // A file reloaded, or a scene loaded, at the end of that frame: after its draw, so the picture lacks it.
        lacking_ = key.files != asked_.files || key.generation != asked_.generation;
        if (lacking_) touch();
    }
    // The renderer still owes frames to a world that no longer changes, or the last picture lacks what its own frame
    // brought: the editor asks for frames meanwhile.
    bool settling() const { return still_ > 0 || loading_ || lacking_; }

private:
    static constexpr int kTouchedFrames = 3;
    SceneKey last_;
    SceneKey asked_;  // wants() was given: the key before the frame
    int left_ = kTouchedFrames;
    int still_ = 0;
    bool loading_ = false;
    bool changed_ = true;
    bool lacking_ = false;
};
// Whether a frame that ran for this cause draws the world: a wake from another thread or a panel's timer may bring or
// pose something, a caret or a message going away does not, nor the periodic look at the project's files.
bool wake_draws_scene(FrameCause cause, const char* owner);

// The two steps of a frame. `dt` is the loop's own, `real` the wall time since the frame before (< 0: there was none).
// The editor's clock (its timers: messages, retries, looks at files) takes all the time that passed, however long it
// drew nothing or the computer slept: whatever is due runs once. The scene tools' step (SceneInput::next) takes
// kUiStepCap at most. Not on demand, both are `dt`.
inline constexpr double kUiStepCap = 2.0;
struct FrameStep {
    double clock = 0.0;
    double ui = 0.0;
};
FrameStep frame_step(double dt, double real, bool onDemand);

// The frames asked for a later time (Editor::wake_in), by owner. A time stays, whoever draws meanwhile, until a frame
// runs at or after it, or its owner cancels it or asks again in a later frame (within one frame the earliest ask of an
// owner counts). Owners are static strings; times are of one clock that only goes forward.
class WakeList {
public:
    void begin_frame(double now);  // a frame runs: what is due by `now` is gone
    void ask(const char* owner, double at);
    void cancel(const char* owner);
    bool asked(const char* owner) const;  // it has a time that has not come
    // The earliest time and its owner; {-1, nullptr} without one.
    std::pair<double, const char*> next() const;

private:
    struct Wake {
        const char* owner;
        double at;
        std::uint64_t frame;
    };
    std::vector<Wake> wakes_;
    std::uint64_t frame_ = 0;
};

}  // namespace fa::editor
