// The steps of an edit, so that a drag is one step of the host's Undo, and the events of trees that came from data
// (docs/design/TOOLUI.md, "Edits and Undo").
#include <utility>

#include "clean_value.h"
#include "fa/toolui/tree.h"
#include "input_state.h"

namespace fa::toolui {

std::string_view edit_phase_name(EditPhase phase) {
    switch (phase) {
        case EditPhase::Begin: return "begin";
        case EditPhase::Change: return "change";
        case EditPhase::Commit: return "commit";
        case EditPhase::Cancel: return "cancel";
    }
    return "";
}

Json events_json(const std::vector<UiEvent>& events) {
    Json out = Json::array();
    for (const UiEvent& e : events) {
        Json item = {{"id", e.id}, {"event", e.event}};
        if (!e.value.is_null()) item["value"] = e.value;
        out.push_back(std::move(item));
    }
    return out;
}

namespace {

// Adds a step to the queue (a change replaces the change before it) and, for a node from data, its event.
void queue(InputState& io, bool fromData, std::string_view id, EditPhase phase, const Json& value) {
    Edit edit{std::string(id), phase, value};
    const std::string name(edit_phase_name(phase));
    if (fromData) {
        if (phase == EditPhase::Change && !io.events.empty() && io.events.back().id == edit.id &&
            io.events.back().event == name) {
            io.events.back().value = value;
        } else {
            if (io.events.size() >= kMaxQueued) io.events.erase(io.events.begin());
            io.events.push_back({edit.id, name, value});
        }
    }
    if (phase == EditPhase::Change && !io.editQueue.empty() && io.editQueue.back().id == edit.id &&
        io.editQueue.back().phase == phase) {
        io.editQueue.back().value = value;
    } else {
        if (io.editQueue.size() >= kMaxQueued) io.editQueue.erase(io.editQueue.begin());
        io.editQueue.push_back(std::move(edit));
    }
    io.again = true;
}

}  // namespace

void Ui::edit_begin(std::string_view id, const Json& before) {
    if (id.empty() || io_->edits.find(id) != io_->edits.end()) return;
    const Json value = clean_value(before);
    io_->edits.emplace(std::string(id), OpenEdit{value, value});
    const auto entry = retained_.find(id);
    queue(*io_, entry != retained_.end() && entry->second.fromData, id, EditPhase::Begin, value);
}

void Ui::edit_change(std::string_view id, const Json& value) {
    const auto it = io_->edits.find(id);
    if (it == io_->edits.end()) return;
    const Json clean = clean_value(value);
    if (clean == it->second.last) return;
    it->second.last = clean;
    const auto entry = retained_.find(id);
    queue(*io_, entry != retained_.end() && entry->second.fromData, id, EditPhase::Change, clean);
}

void Ui::edit_commit(std::string_view id, const Json& value) {
    const auto it = io_->edits.find(id);
    if (it == io_->edits.end()) return;
    const Json clean = clean_value(value);
    const std::string key = it->first;  // `id` may be the key that is erased
    io_->edits.erase(it);
    const auto entry = retained_.find(key);
    queue(*io_, entry != retained_.end() && entry->second.fromData, key, EditPhase::Commit, clean);
}

void Ui::edit_cancel(std::string_view id) {
    const auto it = io_->edits.find(id);
    if (it == io_->edits.end()) return;
    const std::string key = it->first;
    const Json before = it->second.before;
    io_->edits.erase(it);
    const auto entry = retained_.find(key);
    queue(*io_, entry != retained_.end() && entry->second.fromData, key, EditPhase::Cancel, before);
}

void Ui::edit_set(std::string_view id, const Json& before, const Json& value) {
    edit_begin(id, before);
    edit_commit(id, value);
}

bool Ui::editing(std::string_view id) const { return io_->edits.find(id) != io_->edits.end(); }

std::vector<Edit> Ui::take_edits() { return std::exchange(io_->editQueue, {}); }

std::vector<UiEvent> Ui::take_events() { return std::exchange(io_->events, {}); }

}  // namespace fa::toolui
