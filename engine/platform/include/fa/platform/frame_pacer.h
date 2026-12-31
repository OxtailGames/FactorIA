// Draw on demand (AppDesc::needs_frame): the decision of each turn of a window's loop, "run a frame or sleep, and for how
// long". Pure: it has no clock and no window of its own, the caller passes the time in seconds, so a test drives it with a
// fake clock. A game never makes one.
#pragma once

namespace fa {

// What the app says it needs, asked on each turn of the loop.
struct FrameRequest {
    bool always = false;   // a frame on every turn and no sleep (the app's switch is off): as without needs_frame
    bool work = false;     // something waits to be done inside a frame (a queued command): a frame now,
                           // also while the window is hidden
    bool animate = false;  // something moves on screen: frames at the display's rate, at the hidden rate while hidden
    double hiddenSeconds =
        -1.0;              // while hidden, the shortest time between two frames of `animate` (a running game keeps
                           // its speed); < 0: FramePacerSettings::hiddenSeconds
    double wakeIn = -1.0;  // seconds until the app wants a frame when nothing else happens (< 0: none)
    // Who asks, for the record of why a frame ran (FramePacer::Step::owner). Static strings; null: the app.
    const char* workOwner = nullptr;
    const char* animateOwner = nullptr;
    const char* wakeOwner = nullptr;
};

// Why a turn of the loop ran a frame. Of several reasons, the first of this list.
enum class FrameCause {
    None,      // no frame
    Always,    // the app's switch is off: every turn
    Work,      // FrameRequest::work
    Wake,      // app_wake()
    Animate,   // FrameRequest::animate
    Settle,    // the frames a wake or an input event leaves behind
    Deadline,  // FrameRequest::wakeIn came
};
const char* frame_cause_name(FrameCause cause);  // "none", "always", "work", "wake", "animate", "settle", "deadline"

struct FramePacerSettings {
    int wakeFrames = 2;           // frames run after the one of a wake: a UI measures what appeared, then shows it
    int lingerFrames = 4;         // frames run after the last input event, at least
    int glanceFrames = 2;         // frames after a glance (focus, appearance, a pointer that only crosses)
    double lingerSeconds = 0.75;  // and for at least this long: a UI settles, tooltips appear, double clicks are timed
    double hiddenSeconds = 0.25;  // hidden or minimised window: the shortest time between two frames that are not work
};

class FramePacer {
public:
    struct Step {
        bool draw = true;
        double wait = 0.0;  // draw false: sleep at most this long (< 0: until an event or a wake)
        FrameCause cause = FrameCause::None;
        const char* owner = "";  // who: the FrameRequest's owner, the event's or the wake's name
    };

    FramePacer() = default;
    explicit FramePacer(FramePacerSettings settings) : settings_(settings) {}

    // An input or window event arrived at `now`: frames for a while (lingerFrames and lingerSeconds).
    void event(double now, const char* owner = "input");
    // An event that changes the picture once (the window's focus, the system's appearance, a pointer that only crosses):
    // glanceFrames frames. `settled`: the linger of the events before it ends here.
    void glance(double now, const char* owner, bool settled = false);
    // One turn of the loop. `woken`: a wake (app_wake) arrived since the last turn, `wokenBy` its name. `hidden`: the
    // window is minimised or covered. A `draw` answer counts as the frame being run.
    Step step(double now, const FrameRequest& request, bool woken, bool hidden, const char* wokenBy = "app");

private:
    FramePacerSettings settings_;
    int framesLeft_ = 0;          // of lingerFrames
    double lingerUntil_ = -1.0;   // end of lingerSeconds
    double deadline_ = -1.0;      // the earliest time the app asked for since the last frame (< 0: none)
    double lastFrame_ = -1.0e12;  // when the last frame ran
    bool woken_ = false;          // a wake that has not had its frame yet
    const char* wokenBy_ = "";
    const char* settleBy_ = "";  // who the frames left behind are for
    const char* deadlineBy_ = "";
};

}  // namespace fa
