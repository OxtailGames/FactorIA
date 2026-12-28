#include "timeline_model.h"

#include <algorithm>
#include <charconv>
#include <cmath>
#include <format>
#include <numeric>

#include "fa/core/fs.h"

namespace fa::editor {

using toolui::operator""_k;

namespace {

constexpr double kShortestItem = 0.05;  // seconds: a card, fade or music item cannot be trimmed shorter

std::int64_t tick_of(double t) { return std::llround(t * 1e4); }  // 0.1 ms: what a key or a clip is told apart by

template <class T>
bool number(std::string_view& text, T& out) {
    const auto [end, err] = std::from_chars(text.data(), text.data() + text.size(), out);
    if (err != std::errc{}) return false;
    text.remove_prefix(std::size_t(end - text.data()));
    return true;
}

// The index of `k` in the raw array of a track ("keys" or "items"), or -1.
int raw_key_index(const Json& keys, double t) {
    for (std::size_t i = 0; i < keys.size(); ++i)
        if (keys[i].is_object() && keys[i].contains("t") && keys[i]["t"].is_number() &&
            std::fabs(keys[i]["t"].get<double>() - t) < 1e-4)
            return int(i);
    return -1;
}

Json* raw_track_list(Json& doc, int track, const char* list) {
    if (!doc.is_object() || !doc.contains("tracks") || !doc["tracks"].is_array()) return nullptr;
    Json& tracks = doc["tracks"];
    if (track < 0 || std::size_t(track) >= tracks.size() || !tracks[std::size_t(track)].is_object()) return nullptr;
    Json& t = tracks[std::size_t(track)];
    if (!t.contains(list) || !t[list].is_array()) return nullptr;
    return &t[list];
}

}  // namespace

CutsceneFile read_cutscene(const std::string& path, const std::shared_ptr<const TimelineDoc>& known) {
    CutsceneFile out;
    auto loaded = load_timeline(path);
    if (!loaded.ok()) {
        out.error = loaded.error().to_string();
        return out;
    }
    out.doc = *loaded;
    if (known && out.doc == known) {
        out.unchanged = true;
        return out;
    }
    if (auto text = fs::read_text(path); text.ok())
        if (auto parsed = parse_json(*text, path); parsed.ok()) out.raw = std::move(*parsed);
    return out;
}

std::vector<CutsceneIssue> cutscene_issues(const Json& result) {
    std::vector<CutsceneIssue> out;
    if (!result.is_object()) return out;
    for (const char* list : {"errors", "warnings"}) {
        if (!result.contains(list) || !result[list].is_array()) continue;
        for (const Json& j : result[list]) {
            CutsceneIssue is;
            is.error = std::string_view(list) == "errors";
            is.pointer = j.value("pointer", std::string());
            is.message = j.value("message", std::string());
            is.fix = j.value("fix", std::string());
            // "/tracks/2/items/0/at" -> track 2, item 0 (the file's indices)
            std::string_view rest = is.pointer;
            auto step = [&rest](std::string_view name) {
                if (!rest.starts_with(name)) return -1;
                rest.remove_prefix(name.size());
                int n = -1;
                if (!number(rest, n) || n < 0) return -1;
                return n;
            };
            is.track = step("/tracks/");
            if (is.track >= 0) {
                if (rest.starts_with("/items/"))
                    is.item = step("/items/");
                else if (rest.starts_with("/keys/"))
                    is.key = step("/keys/");
            }
            out.push_back(std::move(is));
        }
    }
    return out;
}

bool cutscene_has_items(TimelineTrackKind k) { return k != TimelineTrackKind::Property; }
bool cutscene_has_length(TimelineTrackKind k) {
    return k == TimelineTrackKind::Card || k == TimelineTrackKind::Fade || k == TimelineTrackKind::Music;
}

double cutscene_item_end(const TimelineDoc& doc, TimelineTrackKind k, const TimelineItem& item) {
    if (!cutscene_has_length(k)) return item.at;
    if (item.duration <= 0.0) return std::max(item.at, doc.duration);  // music without a length: to the end
    return item.at + item.duration;
}

std::string cutscene_item_label(TimelineTrackKind k, const TimelineItem& item) {
    switch (k) {
        case TimelineTrackKind::Card: return item.text;
        case TimelineTrackKind::Fade: return std::format("{:g} -> {:g}", double(item.from), double(item.to));
        case TimelineTrackKind::Sound:
        case TimelineTrackKind::Music: return item.file;
        case TimelineTrackKind::Event: return item.name;
        case TimelineTrackKind::Command: return item.command;
        case TimelineTrackKind::Animation: return item.clip;
        default: return {};
    }
}

// ------------------------------------------------------------------------------------------------------------ the document

void CutsceneModel::reset() {
    path.clear();
    error.clear();
    doc_.reset();
    raw_ = Json();
    rows_.clear();
    groups_.clear();
    itemIndex_.clear();
    marks_.clear();
    folded_.clear();
    selection.clear();
    selectedTrack = -1;
    selectedItem = -1;
    ++revision_;
}

bool CutsceneModel::take(CutsceneFile file) {
    if (file.unchanged) {  // nothing to take; a document that loads again has no problem to say
        if (file.doc == doc_) error.clear();
        return false;
    }
    const bool same = file.doc == doc_ && (file.doc ? raw_.is_null() == file.raw.is_null() : error == file.error);
    error = std::move(file.error);
    if (same) return false;
    doc_ = std::move(file.doc);
    raw_ = std::move(file.raw);
    index_items();
    build_rows();
    if (!doc_ || selectedTrack >= int(doc_->tracks.size())) selectedTrack = -1;
    prune_selection();
    if (selectedTrack < 0 || !item_at(selectedTrack, selectedItem)) selectedItem = -1;
    return true;
}

void CutsceneModel::index_items() {
    itemIndex_.clear();
    if (!doc_) return;
    itemIndex_.resize(doc_->tracks.size());
    for (std::size_t t = 0; t < doc_->tracks.size(); ++t) {
        const auto& items = doc_->tracks[t].items;
        itemIndex_[t].assign(items.size(), -1);
        for (std::size_t i = 0; i < items.size(); ++i)
            if (items[i].source >= 0 && std::size_t(items[i].source) < items.size())
                itemIndex_[t][std::size_t(items[i].source)] = int(i);
    }
}

void CutsceneModel::prune_selection() {
    std::vector<std::string> gone;
    for (const std::string& k : selection.keys)
        if (!ref(k)) gone.push_back(k);
    for (const std::string& k : gone) selection.keys.erase(k);
    if (selection.keys.empty()) selection.clear();
}

// ------------------------------------------------------------------------------------------------------------------ rows

void CutsceneModel::build_rows() {
    rows_.clear();
    groups_.clear();
    marks_.clear();
    ++revision_;
    if (!doc_) return;
    const auto& tracks = doc_->tracks;
    auto entity_of = [](const TimelineTrack& t) -> const std::string* {
        const bool aimed = t.kind == TimelineTrackKind::Property || t.kind == TimelineTrackKind::Animation;
        return aimed && !t.entity.empty() ? &t.entity : nullptr;
    };
    for (std::size_t i = 0; i < tracks.size(); ++i)
        if (const std::string* e = entity_of(tracks[i])) groups_[*e].push_back(int(i));
    std::erase_if(groups_, [](const auto& g) { return g.second.size() < 2; });
    for (std::size_t i = 0; i < tracks.size(); ++i) {
        const std::string* e = entity_of(tracks[i]);
        const auto group = e ? groups_.find(*e) : groups_.end();
        if (group == groups_.end()) {
            rows_.push_back({int(i), {}});
            continue;
        }
        if (group->second.front() != int(i)) continue;  // it went in with the first of its group
        rows_.push_back({-1, *e});
        if (folded(*e)) continue;
        for (int member : group->second) rows_.push_back({member, *e});
    }
    // What a folded group shows: where the keys and items of its tracks are.
    marks_.resize(rows_.size());
    for (std::size_t r = 0; r < rows_.size(); ++r) {
        if (rows_[r].track >= 0 || !folded(rows_[r].group)) continue;
        for (int t : groups_[rows_[r].group]) {
            const TimelineTrack& track = tracks[std::size_t(t)];
            const std::size_t n = cutscene_has_items(track.kind) ? track.items.size() : track.property.keys.size();
            for (std::size_t k = 0; k < n; ++k) marks_[r].push_back({t, int(k)});
        }
    }
}

void CutsceneModel::set_folded(const std::string& group, bool fold) {
    if (folded(group) == fold) return;
    if (fold)
        folded_.insert(group);
    else
        folded_.erase(group);
    build_rows();
}

int CutsceneModel::row_of(int track) const {
    if (track < 0) return -1;
    for (std::size_t r = 0; r < rows_.size(); ++r)
        if (rows_[r].track == track) return int(r);
    return -1;
}

// ------------------------------------------------------------------------------------------------------------ the widget

std::string CutsceneModel::row_key(int track) { return "t" + std::to_string(track); }
std::string CutsceneModel::group_key(const std::string& entity) { return "g:" + entity; }
std::string CutsceneModel::key_id(int track, double t) {
    return "k/" + std::to_string(track) + "/" + std::to_string(tick_of(t));
}
std::string CutsceneModel::item_id(int track, int source) {
    return "i/" + std::to_string(track) + "/" + std::to_string(source);
}

toolui::TimelineTrack CutsceneModel::track(std::size_t i) const {
    const Row& row = rows_[i];
    if (row.track < 0) return {group_key(row.group), row.group};
    return {row_key(row.track), doc_->tracks[std::size_t(row.track)].name};
}

std::size_t CutsceneModel::clip_count(std::size_t r) const {
    const Row& row = rows_[r];
    if (row.track < 0) return marks_[r].size();
    const TimelineTrack& t = doc_->tracks[std::size_t(row.track)];
    return cutscene_has_items(t.kind) ? t.items.size() : t.property.keys.size();
}

toolui::TimelineClip CutsceneModel::clip(std::size_t r, std::size_t k) const {
    const Row& row = rows_[r];
    const int track = row.track >= 0 ? row.track : marks_[r][k].first;
    const std::size_t at = row.track >= 0 ? k : std::size_t(marks_[r][k].second);
    const TimelineTrack& t = doc_->tracks[std::size_t(track)];
    toolui::TimelineClip out;
    if (cutscene_has_items(t.kind)) {
        const TimelineItem& item = t.items[at];
        out.key = item_id(track, item.source);
        out.name = cutscene_item_label(t.kind, item);
        out.start = item.at;
        out.length = cutscene_item_end(*doc_, t.kind, item) - item.at;
        out.trimmable = cutscene_has_length(t.kind);
    } else {
        out.start = double(t.property.keys[at].t);
        out.key = key_id(track, out.start);
        out.trimmable = false;
    }
    if (row.track < 0) {  // a mark of a folded group: it shows, and nothing more
        out.key = "g/" + std::to_string(r) + "/" + std::to_string(k);
        out.name.clear();
        out.movable = false;
        out.trimmable = false;
    }
    return out;
}

toolui::TimelineMarker CutsceneModel::marker(std::size_t i) const {
    return {doc_->markers[i].name, doc_->markers[i].t};
}

std::optional<toolui::Text> CutsceneModel::refuses(std::string_view clip, std::string_view track) const {
    const std::optional<ClipRef> r = ref(clip);
    if (!r || track != row_key(r->track)) return toolui::Text("editor.timeline.oneTrack"_k);
    return std::nullopt;
}

std::optional<CutsceneModel::ClipRef> CutsceneModel::ref(std::string_view clip) const {
    if (!doc_ || clip.size() < 2 || (clip[0] != 'k' && clip[0] != 'i') || clip[1] != '/') return std::nullopt;
    ClipRef out;
    out.item = clip[0] == 'i';
    clip.remove_prefix(2);
    std::int64_t n = 0;
    if (!number(clip, out.track) || out.track < 0 || std::size_t(out.track) >= doc_->tracks.size()) return std::nullopt;
    if (clip.empty() || clip[0] != '/') return std::nullopt;
    clip.remove_prefix(1);
    if (!number(clip, n) || !clip.empty()) return std::nullopt;
    const TimelineTrack& t = doc_->tracks[std::size_t(out.track)];
    if (out.item != cutscene_has_items(t.kind)) return std::nullopt;
    if (out.item) {
        if (n < 0 || n >= std::int64_t(itemIndex_[std::size_t(out.track)].size())) return std::nullopt;
        const TimelineItem* item = item_at(out.track, int(n));
        if (!item) return std::nullopt;
        out.source = int(n);
        out.t = item->at;
        return out;
    }
    const auto& keys = t.property.keys;
    auto it = std::lower_bound(keys.begin(), keys.end(), n,
                               [](const ClipKey& k, std::int64_t tick) { return tick_of(double(k.t)) < tick; });
    if (it == keys.end() || tick_of(double(it->t)) != n) return std::nullopt;
    out.t = double(it->t);
    return out;
}

// ------------------------------------------------------------------------------------------------------------- selection

const TimelineItem* CutsceneModel::item_at(int track, int source) const {
    if (!doc_ || track < 0 || std::size_t(track) >= itemIndex_.size() || source < 0 ||
        std::size_t(source) >= itemIndex_[std::size_t(track)].size())
        return nullptr;
    const int at = itemIndex_[std::size_t(track)][std::size_t(source)];
    return at < 0 ? nullptr : &doc_->tracks[std::size_t(track)].items[std::size_t(at)];
}

const ClipKey* CutsceneModel::key_near(int track, double t) const {
    if (!doc_ || track < 0 || std::size_t(track) >= doc_->tracks.size()) return nullptr;
    for (const ClipKey& k : doc_->tracks[std::size_t(track)].property.keys)
        if (std::fabs(double(k.t) - t) < 1e-3) return &k;
    return nullptr;
}

void CutsceneModel::select_track(int track) {
    selection.clear();
    selectedTrack = doc_ && track >= 0 && std::size_t(track) < doc_->tracks.size() ? track : -1;
    selectedItem = -1;
}

void CutsceneModel::select_clip(const std::string& clip) {
    selection.select(clip);
    selection_changed();
}

void CutsceneModel::selection_changed() {
    selectedItem = -1;
    std::optional<ClipRef> r = selection.contains(selection.cursor) ? ref(selection.cursor) : std::nullopt;
    for (auto it = selection.keys.begin(); !r && it != selection.keys.end(); ++it) r = ref(*it);
    if (!r) return;
    selectedTrack = r->track;
    if (r->item) selectedItem = r->source;
}

std::vector<double> CutsceneModel::selected_key_times(int track) const {
    std::vector<double> out;
    for (const std::string& k : selection.keys)
        if (const std::optional<ClipRef> r = ref(k); r && !r->item && r->track == track) out.push_back(r->t);
    std::sort(out.begin(), out.end());
    return out;
}

// ----------------------------------------------------------------------------------------------------------------- edits

ModelCall CutsceneModel::call(const char* command, Json args) const {
    args["path"] = path;
    return {command, std::move(args)};
}

std::vector<ModelCall> CutsceneModel::move(const std::vector<std::string>& clips, double seconds,
                                           std::vector<std::string>* moved) const {
    std::vector<ClipRef> refs;
    double lo = duration(), hi = 0.0;
    for (const std::string& c : clips) {
        const std::optional<ClipRef> r = ref(c);
        if (!r) continue;
        double end = r->t;
        if (r->item) {
            const TimelineItem& item = *item_at(r->track, r->source);
            if (item.duration > 0.0 && cutscene_has_length(doc_->tracks[std::size_t(r->track)].kind))
                end += item.duration;
        }
        lo = std::min(lo, r->t);
        hi = std::max(hi, end);
        refs.push_back(*r);
    }
    if (refs.empty() || !std::isfinite(seconds)) return {};
    const double offset = clip_round_time(std::clamp(seconds, -lo, std::max(0.0, duration() - hi)));
    if (offset == 0.0) return {};
    auto new_key = [&](const ClipRef& r) {
        if (moved) moved->push_back(key_id(r.track, clip_round_time(r.t + offset)));
    };
    const bool keysOfOneTrack = std::all_of(refs.begin(), refs.end(),
                                            [&](const ClipRef& r) { return !r.item && r.track == refs.front().track; });
    if (keysOfOneTrack) {
        Json times = Json::array();
        for (const ClipRef& r : refs) {
            times.push_back(r.t);
            new_key(r);
        }
        return {call("timeline.move_keys",
                     Json::object({{"track", refs.front().track}, {"times", std::move(times)}, {"offset", offset}}))};
    }
    // The items' new indices: the file is written in the order of their times, equal times in the order they had.
    Json edited = raw_;
    std::map<int, std::vector<std::pair<int, double>>> itemsByTrack;  // track -> (index, new time)
    std::map<int, std::vector<std::pair<int, double>>> keysByTrack;
    for (const ClipRef& r : refs) {
        if (r.item) {
            itemsByTrack[r.track].push_back({r.source, clip_round_time(r.t + offset)});
            continue;
        }
        Json* keys = raw_track_list(edited, r.track, "keys");
        const int at = keys ? raw_key_index(*keys, r.t) : -1;
        if (at < 0) return {};
        keysByTrack[r.track].push_back({at, clip_round_time(r.t + offset)});
        new_key(r);
    }
    for (const auto& [track, list] : keysByTrack) {
        Json& keys = *raw_track_list(edited, track, "keys");
        for (const auto& [at, t] : list) keys[std::size_t(at)]["t"] = t;
    }
    for (const auto& [track, list] : itemsByTrack) {
        Json* items = raw_track_list(edited, track, "items");
        if (!items) return {};
        std::vector<double> at(items->size(), 0.0);
        for (std::size_t i = 0; i < items->size(); ++i) {
            const TimelineItem* item = item_at(track, int(i));
            if (item) at[i] = item->at;
        }
        for (const auto& [index, t] : list) {
            if (std::size_t(index) >= items->size()) return {};
            (*items)[std::size_t(index)]["at"] = t;
            at[std::size_t(index)] = t;
        }
        if (!moved) continue;
        std::vector<int> order(at.size()), rank(at.size());
        std::iota(order.begin(), order.end(), 0);
        std::stable_sort(order.begin(), order.end(),
                         [&at](int a, int b) { return at[std::size_t(a)] < at[std::size_t(b)]; });
        for (std::size_t i = 0; i < order.size(); ++i) rank[std::size_t(order[i])] = int(i);
        for (const auto& [index, t] : list) moved->push_back(item_id(track, rank[std::size_t(index)]));
    }
    if (refs.size() == 1) {  // one item: its own command
        const ClipRef& r = refs.front();
        return {
            call("timeline.set_item", Json::object({{"track", r.track},
                                                    {"item", r.source},
                                                    {"set", Json::object({{"at", clip_round_time(r.t + offset)}})}}))};
    }
    return {call("timeline.restore", Json::object({{"timeline", std::move(edited)}}))};
}

std::vector<ModelCall> CutsceneModel::trim(std::string_view clip, double start, double length,
                                           std::vector<std::string>* moved) const {
    const std::optional<ClipRef> r = ref(clip);
    if (!r || !r->item || !std::isfinite(start) || !std::isfinite(length)) return {};
    const TimelineTrack& track = doc_->tracks[std::size_t(r->track)];
    if (!cutscene_has_length(track.kind)) return {};
    const TimelineItem& item = *item_at(r->track, r->source);
    const double at = clip_round_time(std::clamp(start, 0.0, std::max(0.0, duration() - kShortestItem)));
    const double span = clip_round_time(std::clamp(length, kShortestItem, std::max(kShortestItem, duration() - at)));
    Json set = Json::object();
    if (std::fabs(at - item.at) > 1e-6) set["at"] = at;
    if (std::fabs(span - (cutscene_item_end(*doc_, track.kind, item) - item.at)) > 1e-6) set["duration"] = span;
    if (set.empty()) return {};
    if (moved) {
        int before = 0;  // the items that will sit before it in the file
        for (const TimelineItem& other : track.items)
            if (other.source != item.source && (other.at < at || (other.at == at && other.source < item.source)))
                ++before;
        moved->push_back(item_id(r->track, before));
    }
    return set_item(r->track, r->source, set);
}

std::vector<ModelCall> CutsceneModel::remove(const std::vector<std::string>& clips, std::string* why) const {
    std::map<int, std::vector<double>> keys;
    std::map<int, std::vector<int>> items;
    std::size_t count = 0;
    for (const std::string& c : clips) {
        const std::optional<ClipRef> r = ref(c);
        if (!r) continue;
        ++count;
        if (r->item)
            items[r->track].push_back(r->source);
        else
            keys[r->track].push_back(r->t);
    }
    if (count == 0) return {};
    for (const auto& [track, times] : keys)
        if (times.size() >= doc_->tracks[std::size_t(track)].property.keys.size()) {
            if (why) *why = "A property track keeps at least one key: remove the track instead (right-click it).";
            return {};
        }
    if (items.empty() && keys.size() == 1)
        return {call("timeline.remove_keys",
                     Json::object({{"track", keys.begin()->first}, {"times", keys.begin()->second}}))};
    if (count == 1)
        return {call("timeline.remove_item",
                     Json::object({{"track", items.begin()->first}, {"item", items.begin()->second.front()}}))};
    Json edited = raw_;
    for (const auto& [track, times] : keys) {
        Json* list = raw_track_list(edited, track, "keys");
        if (!list) return {};
        std::vector<int> at;
        for (double t : times)
            if (const int i = raw_key_index(*list, t); i >= 0) at.push_back(i);
        std::sort(at.rbegin(), at.rend());
        for (int i : at) list->erase(std::size_t(i));
    }
    for (auto& [track, at] : items) {
        Json* list = raw_track_list(edited, track, "items");
        if (!list) return {};
        std::sort(at.rbegin(), at.rend());
        for (int i : at)
            if (std::size_t(i) < list->size()) list->erase(std::size_t(i));
    }
    return {call("timeline.restore", Json::object({{"timeline", std::move(edited)}}))};
}

std::vector<ModelCall> CutsceneModel::set_key(int track, const Json& key) const {
    return {call("timeline.set_keys", Json::object({{"track", track}, {"keys", Json::array({key})}}))};
}

std::vector<ModelCall> CutsceneModel::replace_keys(int track, Json keys) const {
    Json edited = raw_;
    Json* list = raw_track_list(edited, track, "keys");
    if (!list || !keys.is_array() || keys.empty() || *list == keys) return {};
    *list = std::move(keys);
    return {call("timeline.restore", Json::object({{"timeline", std::move(edited)}}))};
}

std::vector<ModelCall> CutsceneModel::move_key(int track, double from, double to) const {
    const double offset = clip_round_time(std::clamp(to, 0.0, duration()) - from);
    if (offset == 0.0) return {};
    return {call("timeline.move_keys",
                 Json::object({{"track", track}, {"times", Json::array({from})}, {"offset", offset}}))};
}

std::vector<ModelCall> CutsceneModel::add_item(int track, const Json& item) const {
    return {call("timeline.add_item", Json::object({{"track", track}, {"item", item}, {"extendDuration", true}}))};
}

std::vector<ModelCall> CutsceneModel::set_item(int track, int source, const Json& set) const {
    return {call("timeline.set_item", Json::object({{"track", track}, {"item", source}, {"set", set}}))};
}

std::vector<ModelCall> CutsceneModel::set_track(int track, const char* field, const Json& value) const {
    return {call("timeline.set_track", Json::object({{"track", track}, {field, value}}))};
}

std::vector<ModelCall> CutsceneModel::remove_track(int track) const {
    return {call("timeline.remove_track", Json::object({{"track", track}}))};
}

std::vector<ModelCall> CutsceneModel::set_duration(double seconds) const {
    return {call("timeline.set", Json::object({{"duration", clip_round_time(seconds)}}))};
}

// --------------------------------------------------------------------------------------------------------------- markers

Json CutsceneModel::markers_json() const {
    Json out = Json::array();
    if (doc_)
        for (const TimelineMarker& m : doc_->markers) out.push_back(Json::object({{"t", m.t}, {"name", m.name}}));
    return out;
}

std::vector<ModelCall> CutsceneModel::markers_call(Json list) const {
    return {call("timeline.set", Json::object({{"markers", std::move(list)}}))};
}

std::vector<ModelCall> CutsceneModel::add_marker(double t, const std::string& name) const {
    if (!doc_) return {};
    Json list = markers_json();
    list.push_back(Json::object({{"t", clip_round_time(std::clamp(t, 0.0, duration()))}, {"name", name}}));
    return markers_call(std::move(list));
}

std::vector<ModelCall> CutsceneModel::rename_marker(int marker, const std::string& name) const {
    Json list = markers_json();
    if (marker < 0 || std::size_t(marker) >= list.size() || list[std::size_t(marker)]["name"] == name) return {};
    list[std::size_t(marker)]["name"] = name;
    return markers_call(std::move(list));
}

std::vector<ModelCall> CutsceneModel::move_marker(int marker, double t) const {
    Json list = markers_json();
    if (marker < 0 || std::size_t(marker) >= list.size()) return {};
    const double to = clip_round_time(std::clamp(t, 0.0, duration()));
    if (std::fabs(list[std::size_t(marker)]["t"].get<double>() - to) < 1e-6) return {};
    list[std::size_t(marker)]["t"] = to;
    return markers_call(std::move(list));
}

std::vector<ModelCall> CutsceneModel::remove_marker(int marker) const {
    Json list = markers_json();
    if (marker < 0 || std::size_t(marker) >= list.size()) return {};
    list.erase(std::size_t(marker));
    return markers_call(std::move(list));
}

}  // namespace fa::editor
