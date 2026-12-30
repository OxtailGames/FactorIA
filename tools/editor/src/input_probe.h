// FA_EDITOR_PROBE_INPUT=<seconds>, with FA_EDITOR_PROBE (scripts/editor-baseline --input): that long after the start the
// editor feeds its own window pointer and wheel events, one after each frame, and measures each from the event to the
// frame it caused being submitted. Four scenarios, one after another: the pointer over the Hierarchy, a splitter
// dragged, the Inspector's tab dragged into the Hierarchy's group and out again, the wheel over the Hierarchy.
#pragma once

#include <memory>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"

struct sapp_event;

namespace fa::toolui {
class Ui;
}

namespace fa::editor {

class InputProbe {
public:
    // Null without FA_EDITOR_PROBE_INPUT.
    static std::unique_ptr<InputProbe> from_env();
    // The first event is wanted `startAfter` seconds after this.
    explicit InputProbe(double startAfter);
    // When the first event is wanted, seconds after the start.
    double start_after() const { return startAfter_; }

    void frame_begins();
    // Time of the frame spent waiting for the display's picture: not part of the event's cost.
    void waited(double ms) { waitMs_ += ms; }
    // The frame was submitted: the event given before it gets its sample.
    void frame_ends();
    // The next event for the editor's window; false while it is too early and when all of them were given.
    bool next(const toolui::Ui& ui, sapp_event& out);
    // What the editor's event handler took with that event, between these two calls.
    void event_begins();
    void event_ends();
    // True once, when the last scenario has ended.
    bool take_finished();
    // {done, scenarios: {<name>: {events, wallMs: {median, p99, worst}, cpuMs: {...} or null} or {skipped}}}
    Json results() const;

private:
    struct Samples {
        std::vector<double> wall, cpu;
        std::string skipped;  // why the scenario did not run
    };
    static constexpr int kScenarios = 4;

    bool make(const toolui::Ui& ui, sapp_event& out);
    void end_scenario();

    double startAfter_ = 0.0;
    double started_ = 0.0;  // wall clock, ms
    Samples samples_[kScenarios];
    int scenario_ = 0, step_ = 0, gap_ = 0;
    bool done_ = false, told_ = false, sampled_ = false, pending_ = false;
    Vec2 pointer_{}, from_{}, to_{}, into_{}, below_{};
    double eventWall_ = 0.0, eventCpu_ = 0.0, frameWall_ = 0.0, frameCpu_ = 0.0, waitMs_ = 0.0, mark_ = 0.0,
           markCpu_ = 0.0;
};

}  // namespace fa::editor
