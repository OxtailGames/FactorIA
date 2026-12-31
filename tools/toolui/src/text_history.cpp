// The undo stack of a text (fa/toolui/text_history.h).
#include "fa/toolui/text_history.h"

#include <algorithm>

namespace fa::toolui {

// Whether `next` goes on the run of the last step: more typing where it ended, more deleting where it was.
bool TextHistory::extend(const Step& next) {
    if (!running_ || done_ == 0) return false;
    Step& last = steps_[done_ - 1];
    if (next.kind != last.kind) return false;
    if (next.kind == Kind::Typing) {
        if (!next.removed.empty() || next.inserted.empty() || next.at != last.at + last.inserted.size()) return false;
        // A word that begins is a step of its own.
        if (!last.inserted.empty() && last.inserted.back() == ' ' && next.inserted.front() != ' ') return false;
        last.inserted += next.inserted;
    } else if (next.kind == Kind::Deleting) {
        if (!next.inserted.empty() || !last.inserted.empty()) return false;
        if (next.at + next.removed.size() == last.at) {
            last.removed.insert(0, next.removed);
            last.at = next.at;
        } else if (next.at == last.at) {
            last.removed += next.removed;
        } else {
            return false;
        }
    } else {
        return false;
    }
    last.caretAfter = next.caretAfter;
    last.anchorAfter = next.anchorAfter;
    return true;
}

void TextHistory::record(const text_edit::State& before, const text_edit::State& after, Kind kind) {
    const std::string& a = before.text;
    const std::string& b = after.text;
    if (a == b) return;
    const std::size_t shorter = std::min(a.size(), b.size());
    std::size_t head = 0, tail = 0;
    while (head < shorter && a[head] == b[head]) ++head;
    while (tail < shorter - head && a[a.size() - 1 - tail] == b[b.size() - 1 - tail]) ++tail;

    while (steps_.size() > done_) {
        bytes_ -= steps_.back().removed.size() + steps_.back().inserted.size();
        steps_.pop_back();
    }
    Step next{head,
              a.substr(head, a.size() - head - tail),
              b.substr(head, b.size() - head - tail),
              before.caret,
              before.anchor,
              after.caret,
              after.anchor,
              kind};
    bytes_ += next.removed.size() + next.inserted.size();
    if (!extend(next)) {
        steps_.push_back(std::move(next));
        ++done_;
    }
    running_ = true;
    while (steps_.size() > 1 && (steps_.size() > kTextHistorySteps || bytes_ > kTextHistoryBytes)) {
        bytes_ -= steps_.front().removed.size() + steps_.front().inserted.size();
        steps_.erase(steps_.begin());
        --done_;
    }
}

bool TextHistory::undo(text_edit::State& state) {
    if (!can_undo()) return false;
    const Step& step = steps_[done_ - 1];
    if (step.at > state.text.size() || state.text.compare(step.at, step.inserted.size(), step.inserted) != 0) {
        clear();
        return false;
    }
    state.text.replace(step.at, step.inserted.size(), step.removed);
    state.caret = step.caretBefore;
    state.anchor = step.anchorBefore;
    --done_;
    running_ = false;
    return true;
}

bool TextHistory::redo(text_edit::State& state) {
    if (!can_redo()) return false;
    const Step& step = steps_[done_];
    if (step.at > state.text.size() || state.text.compare(step.at, step.removed.size(), step.removed) != 0) {
        clear();
        return false;
    }
    state.text.replace(step.at, step.removed.size(), step.inserted);
    state.caret = step.caretAfter;
    state.anchor = step.anchorAfter;
    ++done_;
    running_ = false;
    return true;
}

void TextHistory::clear() {
    steps_.clear();
    done_ = 0;
    bytes_ = 0;
    running_ = false;
}

}  // namespace fa::toolui
