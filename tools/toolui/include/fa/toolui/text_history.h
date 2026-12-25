// Undo and redo of a text being typed (docs/design/TOOLUI_WIDGETS.md, "Fields"): a bounded stack of the ranges that
// changed, with the caret and the selection at both sides of each. A run of typing, or of deleting, is one step. The text
// field uses it; an editor of several lines can use it as it is, or keep a history of its own.
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/text_edit.h"

namespace fa::toolui {

inline constexpr std::size_t kTextHistorySteps = 100;
inline constexpr std::size_t kTextHistoryBytes = 64 * 1024;  // of the text removed and inserted by the steps

class TextHistory {
public:
    enum class Kind : std::uint8_t {
        Typing,    // goes on the run of typing before it, up to the next word
        Deleting,  // goes on the run of deleting before it
        Replace,   // a paste, a cut, a value set: a step of its own
    };

    // A change from `before` to `after`; nothing when the text is the same. What could be redone is forgotten. Past the
    // limits the oldest steps go, never the newest.
    void record(const text_edit::State& before, const text_edit::State& after, Kind kind);
    // The caret was moved by hand: the next change is a step of its own.
    void end_run() { running_ = false; }

    bool can_undo() const { return done_ > 0; }
    bool can_redo() const { return done_ < steps_.size(); }
    // Puts `state` as it was before the last step done, or after the next one. False when there is none, and when the
    // text is not the one the step left: the history is emptied then.
    bool undo(text_edit::State& state);
    bool redo(text_edit::State& state);
    void clear();
    std::size_t steps() const { return steps_.size(); }

private:
    struct Step {
        std::size_t at = 0;  // bytes
        std::string removed, inserted;
        std::int32_t caretBefore = 0, anchorBefore = 0, caretAfter = 0, anchorAfter = 0;
        Kind kind = Kind::Replace;
    };
    bool extend(const Step& next);

    std::vector<Step> steps_;
    std::size_t done_ = 0;   // the steps applied: the ones after it can be redone
    std::size_t bytes_ = 0;  // of removed and inserted
    bool running_ = false;   // the last step done can grow
};

}  // namespace fa::toolui
