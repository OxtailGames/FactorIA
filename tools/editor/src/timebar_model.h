// What the editor's time bar knows and decides while a game plays, with no drawing in it: the preference of keeping
// the past, how far back it reaches, where the named moments are, what a drag asks the engine for and why the bar is
// off. timebar.cpp draws it and passes the clicks; editor_app.cpp carries out take().
#pragma once

#include <cstdint>
#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/json.h"

namespace fa::editor {

// The past the editor keeps while the game plays, for a project with no runtime.rewind of its own (whose values win).
struct TimebarPrefs {
    bool keep = true;
    double seconds = 10.0;
    double memoryMB = 128.0;
};

inline constexpr double kTimebarMinSeconds = 1.0, kTimebarMaxSeconds = 600.0;  // runtime.rewind's own ranges
inline constexpr double kTimebarMinMB = 8.0, kTimebarMaxMB = 2048.0;

TimebarPrefs timebar_clamped(TimebarPrefs prefs);
// The line of the editor's layout file: "Rewind=1,10,128" (keep, seconds, memory in MB).
std::string timebar_prefs_line(const TimebarPrefs& prefs);
// False, leaving `prefs` as it was, when `line` is not that line.
bool timebar_read_prefs(const char* line, TimebarPrefs& prefs);

// A snapshot taken by name (play.snapshot), where it is on the bar.
struct TimebarMark {
    std::string name;
    std::uint64_t step = 0;
    float at = 0.0f;          // 0 = the oldest step kept, 1 = the newest; a moment outside them sits at that end
    double secondsAgo = 0.0;  // before the newest moment; negative: after it (taken on a game that went on differently)
    bool beforeReach = false;  // older than anything the ring still holds
    bool otherRun = false;     // the game went back before it and went on differently: listed, not drawn on the bar
};

// What the bar asked for and the engine has not done yet.
struct TimebarRequest {
    bool byName = false;
    std::uint64_t step = 0;  // byName false
    std::string name;        // byName true
};

class TimebarModel {
public:
    struct Figures {
        std::string reach;                                          // reach_text()
        std::vector<std::pair<std::string, std::string>> moments;  // name and when() of each mark
    };
    // A new play session: nothing asked, nothing edited.
    void reset();
    // The engine's play.snapshots answer (Engine::rewind_status) of this frame.
    void update(const Json& status, double fixedDt);

    bool kept() const { return kept_; }  // the engine keeps a ring
    // There is a range to drag along.
    bool draggable() const { return kept_ && latest_ > oldest_; }
    // Why the past cannot be used now, in one line; "" when it can.
    const std::string& why() const { return why_; }
    std::uint64_t oldest() const { return oldest_; }
    std::uint64_t now() const { return now_; }        // the step on screen
    std::uint64_t latest() const { return latest_; }  // the newest moment there is
    // The engine holds a newer moment than the one on screen (which may be at the same step: a kept moment).
    bool looking_back() const { return behind_; }
    bool other_run() const { return otherRun_; }  // ... and what is on screen is of another run of events
    double reach_seconds() const { return static_cast<double>(latest_ - oldest_) * fixedDt_; }
    const std::vector<TimebarMark>& marks() const { return marks_; }

    float at_step(std::uint64_t step) const;  // 0..1
    std::uint64_t step_at(float at) const;
    // "now", "-3.2 s" or "+1.0 s": a step against the newest moment. "kept": a kept moment at the newest step is on
    // screen, not the newest moment.
    std::string when(std::uint64_t step) const;
    // How far back it reaches and what that costs, for the bar's tooltip.
    std::string reach_text() const;
    // "moment N", the smallest N no snapshot has.
    std::string free_name() const;

    // A drag or a click: only the newest asked for is kept, and take() hands it over once, so that the engine restores
    // at most once per editor frame. Asking for the step already on screen withdraws the request, unless looking back
    // (the newest moment may be at that very step).
    void ask_step(std::uint64_t step);
    void ask_mark(const std::string& name);
    // One step before what is on screen (or before what was just asked for). False when there is nothing older, or on
    // another run of events.
    bool ask_step_back();
    std::optional<TimebarRequest> take();

    // Edits made while the game plays are temporary (Stop drops them). These say what a jump does to them.
    void edited();       // one was made on the moment on screen
    void kept_moment();  // the game on screen was just kept by name
    void resumed();      // the game goes on from the moment on screen
    // After a jump to the moment now on screen (update() already saw it): what to tell the user, "" for nothing. Said
    // once until the newest moment is shown again.
    std::string jumped();
    // What update() found gone since the last call (a hot reload ends what was kept), "" for nothing.
    std::string take_note();

private:
    bool kept_ = false, behind_ = false, otherRun_ = false;
    std::uint64_t oldest_ = 0, now_ = 0, latest_ = 0;
    double fixedDt_ = 1.0 / 60.0;
    std::string why_, memory_;
    std::vector<TimebarMark> marks_;
    std::vector<std::string> names_;
    std::optional<TimebarRequest> asked_;
    std::vector<std::uint64_t> edits_;         // steps with an edit that is part of the newest moment
    std::optional<std::uint64_t> editedPast_;  // an edit made while looking back, on that step
    std::size_t keptEdits_ = 0;                // how many of edits_ the last moment kept holds
    bool told_ = false;
    std::optional<std::uint64_t> reloads_;  // the engine's count, as last seen
    std::string lost_, note_;               // why nothing is kept any more; what take_note() still has to say
};

}  // namespace fa::editor
