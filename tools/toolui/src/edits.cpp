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
        if (!e.target.empty()) item["target"] = e.target;
        if (e.secret)
            item["secret"] = true;
        else if (!e.value.is_null())
            item["value"] = e.value;
        out.push_back(std::move(item));
    }
    return out;
}

namespace {

// Adds a step to the queue (a change replaces the change before it) and, for a node from data, its event.
void queue(InputState& io, bool fromData, bool secret, std::string_view id, EditPhase phase, const Json& value,
           const std::string& target) {
    Edit edit{std::string(id), phase, value, secret, target};
    const std::string name(edit_phase_name(phase));
    if (fromData) {
        if (phase == EditPhase::Change && !io.events.empty() && io.events.back().id == edit.id &&
            io.events.back().event == name) {
            io.events.back().value = value;
            io.events.back().secret = io.events.back().secret || secret;
        } else {
            if (io.events.size() >= kMaxQueued) io.events.erase(io.events.begin());
            io.events.push_back({edit.id, name, value, secret, target});
        }
    }
    if (phase == EditPhase::Change && !io.editQueue.empty() && io.editQueue.back().id == edit.id &&
        io.editQueue.back().phase == phase) {
        io.editQueue.back().value = value;
        io.editQueue.back().secret = io.editQueue.back().secret || secret;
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
    const auto entry = retained_.find(id);
    const bool secret = entry != retained_.end() && entry->second.secret;
    const std::string target(edit_target());
    io_->edits.emplace(std::string(id), OpenEdit{value, value, secret, target});
    queue(*io_, entry != retained_.end() && entry->second.fromData, secret, id, EditPhase::Begin, value, target);
}

void Ui::edit_change(std::string_view id, const Json& value) {
    const auto it = io_->edits.find(id);
    if (it == io_->edits.end()) return;
    const Json clean = clean_value(value);
    if (clean == it->second.last) return;
    it->second.last = clean;
    const auto entry = retained_.find(id);
    it->second.secret = it->second.secret || (entry != retained_.end() && entry->second.secret);
    queue(*io_, entry != retained_.end() && entry->second.fromData, it->second.secret, id, EditPhase::Change, clean,
          it->second.target);
}

void Ui::edit_commit(std::string_view id, const Json& value) {
    const auto it = io_->edits.find(id);
    if (it == io_->edits.end()) return;
    const Json clean = clean_value(value);
    const std::string key = it->first;  // `id` may be the key that is erased
    const bool secret = it->second.secret;
    const std::string target = std::move(it->second.target);
    io_->edits.erase(it);
    const auto entry = retained_.find(key);
    queue(*io_, entry != retained_.end() && entry->second.fromData,
          secret || (entry != retained_.end() && entry->second.secret), key, EditPhase::Commit, clean, target);
}

void Ui::edit_cancel(std::string_view id) {
    const auto it = io_->edits.find(id);
    if (it != io_->edits.end()) edit_cancel(id, Json(it->second.before));
}

void Ui::edit_cancel(std::string_view id, const Json& now) {
    const auto it = io_->edits.find(id);
    if (it == io_->edits.end()) return;
    const std::string key = it->first;
    const Json value = clean_value(now);
    const bool secret = it->second.secret;
    const std::string target = std::move(it->second.target);
    io_->edits.erase(it);
    const auto entry = retained_.find(key);
    queue(*io_, entry != retained_.end() && entry->second.fromData,
          secret || (entry != retained_.end() && entry->second.secret), key, EditPhase::Cancel, value, target);
}

void Ui::note_submit(std::string_view id, const Json& value) {
    const auto entry = retained_.find(id);
    if (entry == retained_.end() || !entry->second.fromData) return;
    if (io_->events.size() >= kMaxQueued) io_->events.erase(io_->events.begin());
    io_->events.push_back(
        {std::string(id), "submit", clean_value(value), entry->second.secret, std::string(edit_target())});
    io_->again = true;
}

void Ui::note_choice(std::string_view id, const Json& value) {
    const auto entry = retained_.find(id);
    if (entry == retained_.end() || !entry->second.fromData) return;
    if (io_->events.size() >= kMaxQueued) io_->events.erase(io_->events.begin());
    io_->events.push_back({std::string(id), "choose", clean_value(value), false, std::string(edit_target())});
    io_->again = true;
}

void Ui::note_range(std::string_view id, std::size_t first, std::size_t count) {
    const auto entry = retained_.find(id);
    if (entry == retained_.end() || !entry->second.fromData) return;
    if (io_->events.size() >= kMaxQueued) io_->events.erase(io_->events.begin());
    io_->events.push_back({std::string(id), "range", Json{{"first", first}, {"count", count}}, false, {}});
}

void Ui::edit_set(std::string_view id, const Json& before, const Json& value) {
    edit_begin(id, before);
    edit_commit(id, value);
}

bool Ui::editing(std::string_view id) const { return io_->edits.find(id) != io_->edits.end(); }

std::vector<Edit> Ui::take_edits() { return std::exchange(io_->editQueue, {}); }

std::vector<UiEvent> Ui::take_events() { return std::exchange(io_->events, {}); }

}  // namespace fa::toolui
