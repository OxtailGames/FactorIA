#include "frame_policy.h"

#include <algorithm>

namespace fa::editor {

FrameRequest frame_request(const EditorActivity& a) {
    FrameRequest r;
    r.work = a.waiting;
    r.animate = a.playing || a.held || a.background || a.moving;
    r.wakeIn = kPollSeconds;
    auto sooner = [&](double seconds) {
        if (seconds >= 0.0) r.wakeIn = std::min(r.wakeIn, seconds);
    };
    if (a.typing) sooner(kCaretSeconds);
    sooner(a.toastIn);
    sooner(a.wakeIn);
    return r;
}

}  // namespace fa::editor
