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
};

struct FramePacerSettings {
    int wakeFrames = 2;           // frames run after the one of a wake: a UI measures what appeared, then shows it
    int lingerFrames = 4;         // frames run after the last input event, at least
    double lingerSeconds = 0.75;  // and for at least this long: a UI settles, tooltips appear, double clicks are timed
    double hiddenSeconds = 0.25;  // hidden or minimised window: the shortest time between two frames that are not work
};

class FramePacer {
public:
    struct Step {
        bool draw = true;
        double wait = 0.0;  // draw false: sleep at most this long (< 0: until an event or a wake)
    };

    FramePacer() = default;
    explicit FramePacer(FramePacerSettings settings) : settings_(settings) {}

    // An input or window event arrived at `now`.
    void event(double now);
    // One turn of the loop. `woken`: a wake (app_wake) arrived since the last turn. `hidden`: the window is minimised or
    // covered. A `draw` answer counts as the frame being run.
    Step step(double now, const FrameRequest& request, bool woken, bool hidden);

private:
    FramePacerSettings settings_;
    int framesLeft_ = 0;          // of lingerFrames
    double lingerUntil_ = -1.0;   // end of lingerSeconds
    double deadline_ = -1.0;      // the earliest time the app asked for since the last frame (< 0: none)
    double lastFrame_ = -1.0e12;  // when the last frame ran
    bool woken_ = false;          // a wake that has not had its frame yet
};

}  // namespace fa
