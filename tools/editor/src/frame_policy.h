#pragma once
// When the editor needs another frame: the answer it gives the platform loop (AppDesc::needs_frame, fa/platform/frame_pacer.h). The
// events and the wakes are the platform's business; here is what the editor knows: what waits, what moves, what has a deadline. Pure
// logic, tested headless; Editor::frame_activity fills it.
#include "fa/platform/frame_pacer.h"

namespace fa::editor {

struct EditorActivity {
    bool waiting = false;     // work to run now: a queued AI or MCP call, a sliced command, a step, a project to open
    bool playing = false;     // the game runs (not paused)
    bool held = false;        // a mouse button or a key is held down
    bool background = false;  // something runs on another thread and the screen shows how far it is
    bool moving = false;      // a panel, a preview or the edit view moves by itself
    bool typing = false;      // a text field has the keyboard: its caret blinks
    double toastIn = -1.0;    // seconds until a message goes away (< 0: there is none)
    double wakeIn = -1.0;     // the earliest time something else asked for (< 0: none)
};

// The editor's own polls (files on disk, the script errors, the device log, a worker that finished) look at most this often,
// so an idle editor draws two frames a second for them and nothing else.
inline constexpr double kPollSeconds = 0.5;
inline constexpr double kCaretSeconds = 0.2;
// The game running in a covered or minimised window keeps its speed; a loop without the display's wait is held to this.
inline constexpr double kPlaySeconds = 1.0 / 120.0;

FrameRequest frame_request(const EditorActivity& a);

}  // namespace fa::editor
