// Timeline panel (View > Timeline): the *.timeline.json of the selected entity's Timeline component, or of a file opened by hand, as a
// ruler with a playhead and one row per track: the keys of a property track, the items of a card, fade, sound, music, event, command or
// animation track. Select, drag, add and delete here; the inspector below edits the fields of the selected key or item; Check runs
// timeline.check and lists what is wrong. Nothing here writes the file itself: every edit is a timeline.* command run by
// Editor::timeline_edit (the path the Console and the AI use), whose `undo` is a step of the editor's stack ({"$timeline": ...}).
//
// A timeline file is not part of the scene. Scrubbing and playing the preview sample the document (sample_timeline) and write the
// values into the entities' fields without marking the scene changed and without an undo step; the rest values are kept here and
// timeline_unpose() gives them back before a save, a scene edit, Play or when the panel closes. Cards and fades are drawn over the
// viewport (timeline_draw_overlay). Nothing runs in the engine: the preview advances the playhead itself.
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <format>
#include <optional>

#include "anim_model.h"
#include "editor_internal.h"
#include "fa/audio/audio.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/components.h"
#include "imgui_internal.h"
#include "imgui_stdlib.h"

namespace fa::editor {

namespace {

constexpr float kLeft = 190.0f;  // width of the track names
constexpr float kRow = 24.0f;
constexpr float kRuler = 24.0f;
constexpr float kPick = 7.0f;      // pixels around a key that still hit it
constexpr float kEdge = 6.0f;      // pixels at the right end of an item that resize it
constexpr float kBottom = 170.0f;  // height of the Inspector / Check strip

const ImU32 kKeyColor = IM_COL32(215, 215, 220, 255);
const ImU32 kSelected = IM_COL32(255, 190, 60, 255);

long long tick_of(double t) { return std::llround(t * 1e4); }  // 0.1 ms, what the commands treat as the same time
double round_t(double t) { return clip_round_time(t); }

std::string normal_path(std::string p) {
    std::replace(p.begin(), p.end(), '\\', '/');
    while (p.rfind("./", 0) == 0) p.erase(0, 2);
    return p;
}

const char* const kKinds[] = {"property", "animation", "card", "fade", "sound", "music", "event", "command"};

bool has_items(TimelineTrackKind k) { return k != TimelineTrackKind::Property; }
bool has_length(TimelineTrackKind k) {
    return k == TimelineTrackKind::Card || k == TimelineTrackKind::Fade || k == TimelineTrackKind::Music;
}

ImU32 kind_color(TimelineTrackKind k, int alpha = 255) {
    switch (k) {
        case TimelineTrackKind::Property: return IM_COL32(120, 190, 255, alpha);
        case TimelineTrackKind::Animation: return IM_COL32(150, 220, 150, alpha);
        case TimelineTrackKind::Card: return IM_COL32(240, 200, 110, alpha);
        case TimelineTrackKind::Fade: return IM_COL32(170, 170, 190, alpha);
        case TimelineTrackKind::Sound: return IM_COL32(230, 130, 130, alpha);
        case TimelineTrackKind::Music: return IM_COL32(200, 130, 230, alpha);
        case TimelineTrackKind::Event: return IM_COL32(120, 220, 210, alpha);
        case TimelineTrackKind::Command: return IM_COL32(230, 160, 100, alpha);
    }
    return IM_COL32(200, 200, 200, alpha);
}

double item_end(const TimelineTrack& tr, const TimelineItem& it, double docDuration) {
    if (!has_length(tr.kind)) return it.at;
    if (it.duration <= 0.0) return docDuration;  // a music item without a length plays until the timeline ends
    return it.at + it.duration;
}

std::string item_label(const TimelineTrack& tr, const TimelineItem& it) {
    switch (tr.kind) {
        case TimelineTrackKind::Card: return it.text;
        case TimelineTrackKind::Fade: return std::format("{:g} -> {:g}", double(it.from), double(it.to));
        case TimelineTrackKind::Sound:
        case TimelineTrackKind::Music: return it.file;
        case TimelineTrackKind::Event: return it.name;
        case TimelineTrackKind::Command: return it.command;
        case TimelineTrackKind::Animation: return it.clip;
        default: return {};
    }
}

ImU32 to_u32(const Color& c, float alphaScale = 1.0f) {
    return ImGui::ColorConvertFloat4ToU32(ImVec4(std::clamp(c.r, 0.0f, 1.0f), std::clamp(c.g, 0.0f, 1.0f),
                                                 std::clamp(c.b, 0.0f, 1.0f),
                                                 std::clamp(c.a * alphaScale, 0.0f, 1.0f)));
}

// The channel a spelled field names ("rotation.z" -> "rotation", 2), -1 when it names the whole field.
std::pair<std::string, int> split_field(const std::string& spelled) {
    const std::size_t dot = spelled.find('.');
    if (dot == std::string::npos) return {spelled, -1};
    const std::string c = spelled.substr(dot + 1);
    int ch = -1;
    if (c == "x" || c == "r") ch = 0;
    if (c == "y" || c == "g") ch = 1;
    if (c == "z" || c == "b") ch = 2;
    if (c == "w" || c == "a") ch = 3;
    return {spelled.substr(0, dot), ch};
}

// The field as the entity has it now, in the form a key's `value` takes (a number for one channel).
std::optional<Json> live_value(World& w, Entity e, const std::string& component, const std::string& spelled) {
    const TypeInfo* type = TypeRegistry::global().find(component);
    if (!type || e.is_null() || !w.alive(e)) return std::nullopt;
    const auto [name, channel] = split_field(spelled);
    const FieldInfo* f = type->field(name);
    void* obj = w.get(e, *type);
    if (!f || !obj) return std::nullopt;
    if (channel >= 0) return Json(double(static_cast<float*>(f->ptr(obj))[channel]));
    return field_to_json(*f, obj);
}

// Puts back the rest values the pose replaced (the entities that are gone are skipped).
void restore_rest(World& w, const std::vector<TimelineUi::Saved>& saved) {
    for (const TimelineUi::Saved& sv : saved) {
        const Entity e = w.find_by_id(sv.entityId);
        if (e.is_null() || !w.alive(e)) continue;
        void* obj = w.get(e, *sv.type);
        if (!obj) continue;
        if (sv.stepped) {
            (void)field_from_json(*sv.info, obj, sv.restJson);
        } else {
            float* p = static_cast<float*>(sv.info->ptr(obj));
            if (sv.channel >= 0)
                p[sv.channel] = sv.rest[0];
            else
                for (int k = 0; k < sv.channels; ++k) p[k] = sv.rest[std::size_t(k)];
        }
    }
}

struct Hit {
    enum Kind { Key, Item, ItemEnd } kind = Key;
    int track = 0;
    long long tick = 0;
    int item = 0;
    ImVec2 a, b;  // Key: a is the centre; Item: the rectangle
};

// ---- the inspector's field widgets: a value lives in the box until it loses the focus, then it is ONE edit
std::string field_id(const TimelineUi& u, const char* name) {
    return std::format("{}@{}:{}:{}", name, u.path, u.track, u.item);
}

void label_column(const char* text) {
    ImGui::AlignTextToFramePadding();
    ImGui::TextUnformatted(text);
    ImGui::SameLine(110.0f);
}

std::optional<double> field_number(TimelineUi& u, const char* name, const char* label, double value, float speed,
                                   double lo, double hi, const char* fmt) {
    const std::string id = field_id(u, name);
    label_column(label);
    float f = u.editId == id ? u.editF[0] : float(value);
    ImGui::SetNextItemWidth(120);
    const float flo = float(lo), fhi = float(hi);
    if (ImGui::DragFloat(("##" + id).c_str(), &f, speed, flo, fhi, fmt)) {
        u.editId = id;
        u.editF[0] = f;
    }
    if (ImGui::IsItemDeactivatedAfterEdit() && u.editId == id) {
        u.editId.clear();
        return round_t(double(std::clamp(f, flo, fhi)));
    }
    return std::nullopt;
}

std::optional<std::string> field_text(TimelineUi& u, const char* name, const char* label, const std::string& value) {
    const std::string id = field_id(u, name);
    label_column(label);
    if (u.editId != id) u.editText = value;
    ImGui::SetNextItemWidth(260);
    if (ImGui::InputText(("##" + id).c_str(), &u.editText)) u.editId = id;
    if (ImGui::IsItemDeactivatedAfterEdit() && u.editId == id) {
        u.editId.clear();
        return u.editText;
    }
    return std::nullopt;
}

std::optional<bool> field_bool(TimelineUi& u, const char* name, const char* label, bool value) {
    const std::string id = field_id(u, name);
    label_column(label);
    bool b = value;
    if (ImGui::Checkbox(("##" + id).c_str(), &b)) return b;
    return std::nullopt;
}

std::optional<Json> field_color(TimelineUi& u, const char* name, const char* label, const Color& value) {
    const std::string id = field_id(u, name);
    label_column(label);
    float c[4] = {value.r, value.g, value.b, value.a};
    if (u.editId == id)
        for (int k = 0; k < 4; ++k) c[k] = u.editF[std::size_t(k)];
    ImGui::SetNextItemWidth(220);
    if (ImGui::ColorEdit4(("##" + id).c_str(), c)) {
        u.editId = id;
        for (int k = 0; k < 4; ++k) u.editF[std::size_t(k)] = c[k];
    }
    if (ImGui::IsItemDeactivatedAfterEdit() && u.editId == id) {
        u.editId.clear();
        auto r = [](float v) { return std::round(double(std::clamp(v, 0.0f, 1.0f)) * 1000.0) / 1000.0; };
        return Json::array({r(c[0]), r(c[1]), r(c[2]), r(c[3])});
    }
    return std::nullopt;
}

std::optional<Json> field_position(TimelineUi& u, const char* name, const char* label, Vec2 value) {
    const std::string id = field_id(u, name);
    label_column(label);
    float v[2] = {value.x, value.y};
    if (u.editId == id) {
        v[0] = u.editF[0];
        v[1] = u.editF[1];
    }
    ImGui::SetNextItemWidth(200);
    if (ImGui::DragFloat2(("##" + id).c_str(), v, 0.005f, 0.0f, 1.0f, "%.3f")) {
        u.editId = id;
        u.editF[0] = v[0];
        u.editF[1] = v[1];
    }
    if (ImGui::IsItemDeactivatedAfterEdit() && u.editId == id) {
        u.editId.clear();
        auto r = [](float x) { return std::round(double(std::clamp(x, 0.0f, 1.0f)) * 1000.0) / 1000.0; };
        return Json::array({r(v[0]), r(v[1])});
    }
    return std::nullopt;
}

// A JSON value the inspector shows as text (event data, command arguments).
std::optional<Json> field_json(TimelineUi& u, const char* name, const char* label, const Json& value,
                               std::string& problem) {
    const std::string id = field_id(u, name);
    label_column(label);
    if (u.editId != id) u.editText = value.is_null() ? std::string("{}") : value.dump();
    ImGui::SetNextItemWidth(260);
    if (ImGui::InputText(("##" + id).c_str(), &u.editText)) u.editId = id;
    if (ImGui::IsItemDeactivatedAfterEdit() && u.editId == id) {
        u.editId.clear();
        auto parsed = parse_json(u.editText, name);
        if (!parsed.ok()) {
            problem = std::string(name) + " is not valid JSON: " + parsed.error().to_string();
            return std::nullopt;
        }
        return *parsed;
    }
    return std::nullopt;
}

}  // namespace

// ------------------------------------------------------------------------------------------------------- which file --
bool Editor::open_timeline_document(const std::string& rel) {
    if (!engine_) return false;
    timeline_switch(rel, true);
    timeline_reload();
    showTimeline_ = true;
    focus_window("Timeline");
    if (!timeline_.doc) notify("Cannot open " + rel + " in the Timeline panel: " + timeline_.error, 2);
    return timeline_.doc != nullptr;
}

void Editor::timeline_switch(const std::string& rel, bool pinned) {
    TimelineUi& u = timeline_;
    timeline_unpose();
    timeline_stop_audio();
    u.path = normal_path(rel);
    u.pinned = pinned;
    u.doc.reset();
    u.raw = Json();
    u.reload = true;
    u.error.clear();
    u.playhead = 0.0;
    u.playing = false;
    u.preview = false;
    u.dirtyPose = false;
    u.track = u.item = -1;
    u.keys.clear();
    u.drag = TimelineUi::Drag::None;
    u.fitNext = true;
    u.issues.clear();
    u.checked = false;
    u.checkNote.clear();
    u.editId.clear();
}

// The file follows the selection: choosing an entity that has a Timeline (or a child of one) shows its file, unless a file was
// opened by hand and the selection did not change since.
void Editor::timeline_refresh_file() {
    TimelineUi& u = timeline_;
    if (!engine_) return;
    const std::string sel = selected_id();
    if (sel == u.seenSelection) return;
    u.seenSelection = sel;
    u.dirtyPose = u.preview;  // the tracks of "" follow the selection: pose the entity that is selected now
    World& w = world();
    for (Entity e = selected(); !e.is_null() && w.alive(e); e = w.parent(e)) {
        const Timeline* t = static_cast<const World&>(w).get<Timeline>(e);
        if (!t || t->path.empty()) continue;
        if (normal_path(t->path) != u.path) timeline_switch(t->path, false);
        return;
    }
}

void Editor::timeline_reload() {
    TimelineUi& u = timeline_;
    u.reload = false;
    u.checkedAt = time_;
    if (u.path.empty()) {
        u.doc.reset();
        return;
    }
    auto loaded = load_timeline(u.path);
    if (!loaded.ok()) {
        u.doc.reset();
        u.raw = Json();
        u.error = loaded.error().to_string();
        return;
    }
    if (u.doc != *loaded || u.raw.is_null()) {  // the file is read again only when the document changed
        if (u.doc && u.posed) u.dirtyPose = true;
        u.doc = *loaded;
        u.raw = Json();
        if (auto text = fs::read_text(u.path); text.ok())
            if (auto parsed = parse_json(*text, u.path); parsed.ok()) u.raw = *parsed;
    }
    u.error.clear();
    if (u.track >= int(u.doc->tracks.size())) u.track = -1;
    if (u.track < 0) {
        u.keys.clear();
        u.item = -1;
    } else if (u.item >= 0 && u.item >= int(u.doc->tracks[std::size_t(u.track)].items.size())) {
        u.item = -1;
    }
    u.playhead = std::clamp(u.playhead, 0.0, u.doc->duration);
}

Entity Editor::timeline_root() {
    if (!engine_) return kNullEntity;
    World& w = world();
    const std::string want = normal_path(timeline_.path);
    auto plays = [&](Entity e) {
        const Timeline* t = static_cast<const World&>(w).get<Timeline>(e);
        return t && normal_path(t->path) == want;
    };
    for (Entity e = selected(); !e.is_null() && w.alive(e); e = w.parent(e))
        if (plays(e)) return e;
    if (const TypeInfo* tt = TypeRegistry::global().find("Timeline"))
        for (Entity e : w.entities_with(tt))
            if (plays(e)) return e;
    const Entity sel = selected();  // no entity plays this file: "" tracks are read from the selected entity
    return !sel.is_null() && w.alive(sel) ? sel : kNullEntity;
}

// ----------------------------------------------------------------------------------------------------------- edits --
bool Editor::timeline_edit(const std::string& key, const std::vector<ModelCall>& calls, std::string* error) {
    TimelineUi& u = timeline_;
    auto fail = [&](const std::string& message) {
        u.error = message;
        if (error) *error = message;
        return false;
    };
    if (!engine_) return fail("No project is open.");
    if (play_ != PlayState::Edit) return fail("Stop the game to edit timelines.");
    Json undoArgs;
    std::string problem;
    for (const ModelCall& call : calls) {
        const CommandResult r = engine_->commands().call(call.first, call.second);
        if (!r.ok) {
            problem = call.first + ": " + command_error_text(r.error);
            break;
        }
        u.lastResult = r.result;
        if (undoArgs.is_null() && r.result.is_object() && r.result.contains("undo") &&
            r.result["undo"].contains("args"))
            undoArgs =
                r.result["undo"]["args"];  // the first call's undo holds the file as it was before the whole edit
    }
    if (!undoArgs.is_null()) {
        const bool coalesce = edit_coalesces(key, lastEditKey_, time_, lastEditTime_) && !undo_.empty() &&
                              undo_.back().is_special("$timeline");
        if (!coalesce) {
            undo_.push_back(Json::object({{"$timeline", undoArgs}}));
            redo_.clear();
        }
        lastEditKey_ = key;
        lastEditTime_ = time_;
        lastEditKind_ =
            UndoEntry::Kind::Special;  // a timeline entry: neither a snapshot nor a command edit merges into it
        u.dirtyPose = u.posed;
        timeline_reload();
    }
    if (!problem.empty()) return fail(problem);
    u.error.clear();
    return true;
}

void Editor::timeline_apply_undo(const Json& entry, bool forward) {
    const Json& args = entry["$timeline"];
    const CommandResult r = engine_->commands().call("timeline.restore", args);
    if (!r.ok) {
        notify("Could not " + std::string(forward ? "redo" : "undo") +
                   " the timeline edit: " + command_error_text(r.error),
               2);
        return;
    }
    if (r.result.is_object() && r.result.contains("undo") && r.result["undo"].contains("args")) {
        auto& other = forward ? undo_ : redo_;
        other.push_back(Json::object({{"$timeline", r.result["undo"]["args"]}}));
    }
    const std::string path = args.value("path", std::string());
    if (!path.empty() && normal_path(path) != timeline_.path)
        timeline_switch(path, true);  // show the file the step changed
    timeline_.dirtyPose = timeline_.posed;
    timeline_reload();
    project_files_changed();
}

// ----------------------------------------------------------------------------------------------------------- posing --
void Editor::timeline_set_playhead(double t) {
    TimelineUi& u = timeline_;
    const double hi = u.doc ? u.doc->duration : 0.0;
    t = std::clamp(round_t(t), 0.0, hi);
    u.preview = true;
    if (t == u.playhead && u.posed && !u.dirtyPose) return;
    if (t != u.playhead && u.audio.running)
        timeline_stop_audio();  // a jump is silent; a Play going on restarts the music at the new time
    u.playhead = t;
    u.dirtyPose = true;
}

void Editor::timeline_pose() {
    TimelineUi& u = timeline_;
    u.dirtyPose = false;
    if (!engine_ || play_ != PlayState::Edit || !u.doc) return;
    World& w = world();
    if (u.posed && u.posedGeneration != w.scene_generation()) {  // the world was replaced: what was saved is not in it
        u.saved.clear();
        u.posed = false;
    }
    restore_rest(w, u.saved);  // a track that stopped driving a field leaves it at rest
    const Entity root = timeline_root();
    const TimelineSample sample = sample_timeline(*u.doc, u.playhead);
    u.posedFields = 0;
    for (const TimelinePropertyValue& pv : sample.properties) {
        if (pv.track < 0 || std::size_t(pv.track) >= u.doc->tracks.size()) continue;
        const TimelineTrack& tr = u.doc->tracks[std::size_t(pv.track)];
        const ClipTrack& ct = tr.property;
        if (!ct.type || !ct.info) continue;
        const Result<Entity> ent = resolve_timeline_entity(w, root, tr.entity);
        if (!ent.ok()) continue;
        void* obj = w.get(*ent, *ct.type);
        if (!obj) continue;
        const std::string id = w.id_of(*ent);
        bool known = false;
        for (const TimelineUi::Saved& sv : u.saved)
            if (sv.entityId == id && sv.component == ct.component && sv.spelled == ct.spelled) known = true;
        if (!known) {
            TimelineUi::Saved sv;
            sv.entityId = id;
            sv.component = ct.component;
            sv.spelled = ct.spelled;
            sv.type = ct.type;
            sv.info = ct.info;
            sv.stepped = ct.stepped;
            sv.channel = ct.channel;
            sv.channels = std::clamp(ct.channels, 1, 4);
            if (ct.stepped) {
                sv.restJson = field_to_json(*ct.info, obj);
            } else {
                const float* p = static_cast<const float*>(ct.info->ptr(obj));
                if (ct.channel >= 0)
                    sv.rest[0] = p[ct.channel];
                else
                    for (int k = 0; k < sv.channels; ++k) sv.rest[std::size_t(k)] = p[k];
            }
            u.saved.push_back(std::move(sv));
        }
        if (ct.stepped) {
            if (pv.raw) (void)field_from_json(*ct.info, obj, *pv.raw);
        } else {
            float* p = static_cast<float*>(ct.info->ptr(obj));
            if (ct.channel >= 0)
                p[ct.channel] = pv.value[0];
            else
                for (int k = 0; k < std::clamp(ct.channels, 1, 4); ++k) p[k] = pv.value[std::size_t(k)];
        }
        ++u.posedFields;
    }
    u.posed = true;
    u.posedGeneration = w.scene_generation();
}

void Editor::timeline_unpose() {
    TimelineUi& u = timeline_;
    if (!u.posed) return;
    u.posed = false;
    if (engine_ && u.posedGeneration == world().scene_generation()) restore_rest(world(), u.saved);
    u.saved.clear();
    u.posedFields = 0;
}

// ------------------------------------------------------------------------------------------------------------ sound --
// The preview of a timeline sounds like the game for sounds and music files: each sound item the step crosses starts on the
// mixer, and the music item at the playhead plays with its fade gain. The mixer cannot start a music file in the middle, so
// pressing Play inside a music item plays the file from its beginning. Song files, events, commands and animation items
// are not played.
void Editor::timeline_audio_step(double from, double dt, bool loop) {
    TimelineUi& u = timeline_;
    if (!engine_ || !u.doc || play_ != PlayState::Edit) return;
    Audio& audio = engine_->audio();
    if (!u.audio.running) u.audio.note.clear();
    const TimelineStep st = step_timeline(*u.doc, from, dt, loop, !u.audio.running);
    u.audio.running = true;
    for (const TimelineFire& f : st.fires) {
        if (f.track < 0 || std::size_t(f.track) >= u.doc->tracks.size()) continue;
        const TimelineTrack& tr = u.doc->tracks[std::size_t(f.track)];
        if (tr.kind != TimelineTrackKind::Sound || f.item < 0 || std::size_t(f.item) >= tr.items.size()) continue;
        const TimelineItem& it = tr.items[std::size_t(f.item)];
        PlayParams pp;
        pp.volume = it.volume;
        pp.bus = it.bus;
        ++u.soundFires;
        const VoiceId v = audio.play(it.file, pp);
        if (v != 0) {
            std::erase_if(u.audio.voices,
                          [&](VoiceId old) { return !audio.is_playing(old); });  // only what still sounds is kept
            u.audio.voices.push_back(v);
        } else
            u.audio.note = "The preview could not play the sound '" + it.file + "'.";
    }
    if (st.wraps > 0 && !u.audio.musicFile.empty()) {  // a lap: the music item starts over
        audio.stop_music(0.0f);
        u.audio.musicFile.clear();
        u.audio.musicTrack = u.audio.musicItem = -1;
    }
    const TimelineSample sample = sample_timeline(*u.doc, st.time);
    if (!sample.music.empty()) {
        const TimelineMusicState& m = sample.music.front();
        if (m.track >= 0 && std::size_t(m.track) < u.doc->tracks.size() && m.item >= 0 &&
            std::size_t(m.item) < u.doc->tracks[std::size_t(m.track)].items.size()) {
            const TimelineItem& it = u.doc->tracks[std::size_t(m.track)].items[std::size_t(m.item)];
            const float gain = std::clamp(float(m.gain), 0.0f, 1.0f);
            if (ends_with(it.file, ".song.json")) {
                u.audio.note = "The preview does not play songs ('" + it.file + "'): the game does.";
            } else if (u.audio.musicTrack != m.track || u.audio.musicItem != m.item) {
                audio.play_music(it.file, gain, 0.0f, false);
                u.audio.musicFile = it.file;
                u.audio.musicTrack = m.track;
                u.audio.musicItem = m.item;
                u.audio.musicGain = gain;
                ++u.musicStarts;
            } else if (std::fabs(gain - u.audio.musicGain) > 0.002f) {  // the same file again only retunes its volume
                audio.play_music(it.file, gain, 0.0f, false);
                u.audio.musicGain = gain;
            }
        }
    } else if (!u.audio.musicFile.empty()) {
        audio.stop_music(0.0f);
        u.audio.musicFile.clear();
        u.audio.musicTrack = u.audio.musicItem = -1;
    }
}

void Editor::timeline_stop_audio(bool letSoundsFinish) {
    TimelineUi& u = timeline_;
    if (engine_) {
        Audio& audio = engine_->audio();
        if (!letSoundsFinish)
            for (const VoiceId v : u.audio.voices)
                if (audio.is_playing(v)) audio.stop(v);
        if (!u.audio.musicFile.empty()) audio.stop_music(0.0f);
    }
    const std::string note = u.audio.note;  // what could not play stays on screen until the next Play
    u.audio = TimelineUi::Audio{};
    u.audio.note = note;
}

void Editor::timeline_close() {
    TimelineUi& u = timeline_;
    timeline_stop_audio();
    u.playing = false;
    u.preview = false;
    timeline_unpose();
}

// ------------------------------------------------------------------------------------------------------------ check --
void Editor::timeline_run_check() {
    TimelineUi& u = timeline_;
    u.issues.clear();
    u.checked = true;
    u.checkNote.clear();
    if (!engine_ || u.path.empty()) return;
    Json args = Json::object({{"path", u.path}});
    if (const Entity root = timeline_root(); !root.is_null())
        args["root"] = world().id_of(root);  // the entity the panel reads
    const CommandResult r = engine_->commands().call("timeline.check", args);
    if (!r.ok) {
        u.checkNote = "timeline.check failed: " + command_error_text(r.error);
        return;
    }
    auto parse_pointer = [&](TimelineUi::Issue& is) {
        // "/tracks/2/items/0/at" -> track 2, item 0 (the file's index; the panel's items are sorted by `at`)
        std::vector<std::string> parts;
        std::size_t from = 1;
        while (from <= is.pointer.size() && !is.pointer.empty()) {
            const std::size_t slash = is.pointer.find('/', from);
            parts.push_back(is.pointer.substr(from, slash == std::string::npos ? std::string::npos : slash - from));
            if (slash == std::string::npos) break;
            from = slash + 1;
        }
        auto number = [](const std::string& s) {
            return !s.empty() && s.size() < 6 &&
                           std::all_of(
                               s.begin(), s.end(), [](char c) { return c >= '0' && c <= '9'; })
                       ? std::stoi(s)
                       : -1;
        };
        if (parts.size() >= 2 && parts[0] == "tracks") is.track = number(parts[1]);
        if (parts.size() >= 4 && is.track >= 0) {
            if (parts[2] == "items") is.item = number(parts[3]);
            if (parts[2] == "keys") is.key = number(parts[3]);
        }
    };
    for (const char* list : {"errors", "warnings"}) {
        if (!r.result.contains(list) || !r.result[list].is_array()) continue;
        for (const Json& j : r.result[list]) {
            TimelineUi::Issue is;
            is.error = std::string(list) == "errors";
            is.pointer = j.value("pointer", std::string());
            is.message = j.value("message", std::string());
            is.fix = j.value("fix", std::string());
            parse_pointer(is);
            u.issues.push_back(std::move(is));
        }
    }
    if (r.result.contains("entities") && r.result["entities"].is_object() &&
        !r.result["entities"].value("checked", false))
        u.checkNote =
            "The entities were not checked: " + r.result["entities"].value("reason", std::string("no scene")) + ".";
    else if (u.issues.empty())
        u.checkNote = "No problems found.";
}

void Editor::timeline_select_issue(const TimelineUi::Issue& issue) {
    TimelineUi& u = timeline_;
    if (!u.doc || issue.track < 0 || issue.track >= int(u.doc->tracks.size())) return;
    const TimelineTrack& tr = u.doc->tracks[std::size_t(issue.track)];
    u.track = issue.track;
    u.keys.clear();
    u.item = -1;
    if (issue.item >= 0)
        for (std::size_t i = 0; i < tr.items.size(); ++i)
            if (tr.items[i].source == issue.item) u.item = int(i);
    if (issue.key >= 0 && std::size_t(issue.key) < tr.property.keys.size())
        u.keys.insert(tick_of(double(tr.property.keys[std::size_t(issue.key)].t)));
    u.focusInspector = true;
}

// ------------------------------------------------------------------------------------------------------------ panel --
void Editor::draw_timeline_panel() {
    if (ImGuiWindow* anim = ImGui::FindWindowByName("Animation"); anim && anim->DockId != 0)
        ImGui::SetNextWindowDockID(anim->DockId, ImGuiCond_FirstUseEver);
    else if (ImGuiWindow* console = ImGui::FindWindowByName("Console"); console && console->DockId != 0)
        ImGui::SetNextWindowDockID(console->DockId, ImGuiCond_FirstUseEver);
    ImGui::SetNextWindowSize(ImVec2(980, 420), ImGuiCond_FirstUseEver);
    if (!ImGui::Begin("Timeline", &showTimeline_)) {
        // Hidden behind another tab or collapsed: nothing here advances, so the preview must not go on (music loops).
        ImGui::End();
        if (timeline_.posed || timeline_.preview || timeline_.playing || timeline_.audio.running) timeline_close();
        return;
    }
    TimelineUi& u = timeline_;
    if (!engine_) {
        ImGui::TextDisabled("Open a project to edit its timelines.");
        ImGui::End();
        return;
    }
    if (play_ != PlayState::Edit) {
        timeline_unpose();
        timeline_stop_audio();
        ImGui::TextDisabled(
            "The game is running. Stop it to edit timelines (a timeline file is not part of the running scene).");
        ImGui::End();
        return;
    }
    timeline_refresh_file();
    if (u.reload || files_due(u.checkedAt, u.seen, 0.5)) timeline_reload();

    // The preview plays by moving the playhead; nothing runs in the engine (the sounds and music go through the mixer).
    bool endedNow = false;  // the timeline reached its end this frame: the sounds it started finish, the music stops
    if (u.playing && u.doc) {
        keep_animating();
        const double before = u.playhead;
        const double dt = double(ImGui::GetIO().DeltaTime);
        endedNow = false;
        const Entity root = timeline_root();
        const Timeline* tl = root.is_null() ? nullptr : static_cast<const World&>(world()).get<Timeline>(root);
        const bool loops = tl ? tl->loop : u.loopPreview;
        double t = before + dt;
        if (t >= u.doc->duration) {
            if (loops && u.doc->duration > 0)
                t = std::fmod(t, u.doc->duration);
            else {
                t = u.doc->duration;
                u.playing = false;
                endedNow = true;
            }
        }
        timeline_audio_step(before, dt, loops);
        u.preview = true;
        u.playhead = round_t(t);
        u.dirtyPose = true;
    }
    if (!u.playing && u.audio.running) timeline_stop_audio(endedNow);  // paused, stopped, scrubbed or ended: silence

    draw_timeline_toolbar();
    if (u.doc) {
        draw_timeline_tracks();
        draw_timeline_bottom();
    } else if (!u.path.empty()) {
        ImGui::TextColored(ImVec4(1, 0.45f, 0.4f, 1), "%s", u.error.c_str());
        if (ImGui::Button("Create this file")) {
            std::string err;
            if (timeline_edit("tl:create:" + std::to_string(uiFrame_),
                              {{"timeline.create", Json::object({{"path", u.path}, {"duration", 10.0}})}}, &err)) {
                project_files_changed();
            }
        }
        at_track("tl:createfile");
        ImGui::SetItemTooltip("timeline.create: writes %s with a duration of 10 seconds and no tracks", u.path.c_str());
    } else {
        ImGui::TextWrapped(
            "Select an entity that has a Timeline component, pick a file above, or press New to make one "
            "(assets/timelines/<name>.timeline.json).");
    }
    if (!u.error.empty() && u.doc) ImGui::TextColored(ImVec4(1, 0.45f, 0.4f, 1), "%s", u.error.c_str());
    if (!u.audio.note.empty()) ImGui::TextDisabled("%s", u.audio.note.c_str());

    if (u.preview && u.doc && (u.dirtyPose || !u.posed || u.posedGeneration != world().scene_generation()))
        timeline_pose();
    ImGui::End();
}

static void tl_flow(float width) {
    const float right = ImGui::GetWindowPos().x + ImGui::GetWindowWidth() - ImGui::GetStyle().WindowPadding.x;
    if (ImGui::GetItemRectMax().x + ImGui::GetStyle().ItemSpacing.x + width <= right) ImGui::SameLine();
}
static float tl_button_width(const char* label) {
    return ImGui::CalcTextSize(label).x + ImGui::GetStyle().FramePadding.x * 2.0f;
}
static float tl_check_width(const char* label) {
    return ImGui::GetFrameHeight() + ImGui::GetStyle().ItemInnerSpacing.x + ImGui::CalcTextSize(label).x;
}

void Editor::draw_timeline_toolbar() {
    TimelineUi& u = timeline_;
    ImGui::SetNextItemWidth(300);
    if (ImGui::BeginCombo("##tlfile", u.path.empty() ? "Open a timeline..." : u.path.c_str())) {
        // The list is made only while the combo is open (it lowercases every file name of the project).
        std::vector<std::string> files;
        for (const BrowserFile& f : projBrowser_.listing.files)
            if (ends_with(to_lower(f.path), ".timeline.json")) files.push_back(f.path);
        std::sort(files.begin(), files.end());
        for (const std::string& f : files) {
            if (ImGui::Selectable(f.c_str(), normal_path(f) == u.path)) {
                timeline_switch(f, true);
                timeline_reload();
            }
            at_track("tl:file:" + f);
        }
        if (files.empty()) ImGui::TextDisabled("No timelines in the project yet. New makes one.");
        ImGui::EndCombo();
    }
    at_track("tl:open");
    ImGui::SetItemTooltip(
        "The timelines (*.timeline.json) of the project. Selecting an entity with a Timeline component shows its file; "
        "a double click in the Project panel opens one too.");
    tl_flow(tl_button_width("New"));
    if (ImGui::Button("New")) ImGui::OpenPopup("##tlnew");
    at_track("tl:new");
    ImGui::SetItemTooltip("timeline.create: a new assets/timelines/<name>.timeline.json with no tracks");
    if (ImGui::BeginPopup("##tlnew")) {
        ImGui::TextDisabled("New timeline");
        if (ImGui::IsWindowAppearing()) ImGui::SetKeyboardFocusHere();
        ImGui::SetNextItemWidth(200);
        ImGui::InputText("name", &u.newName);
        at_track("tl:new:name");
        ImGui::SetNextItemWidth(200);
        ImGui::DragFloat("seconds", &u.newDuration, 0.1f, 0.1f, 3600.0f, "%.1f");
        if (ImGui::Button("Create")) {
            std::string err;
            const std::string name = u.newName;
            if (name.empty() || name.find('/') != std::string::npos || name.find('\\') != std::string::npos) {
                u.error = "A timeline name is a plain word without '/': it becomes the file name.";
            } else {
                const std::string rel = "assets/timelines/" + name + ".timeline.json";
                if (timeline_edit("tl:new:" + std::to_string(uiFrame_),
                                  {{"timeline.create",
                                    Json::object({{"path", rel},
                                                  {"duration", double(std::clamp(u.newDuration, 0.1f, 3600.0f))}})}},
                                  &err)) {
                    project_files_changed();
                    timeline_switch(rel, true);
                    timeline_reload();
                    ImGui::CloseCurrentPopup();
                }
            }
        }
        at_track("tl:new:create");
        if (!u.error.empty()) ImGui::TextColored(ImVec4(1, 0.45f, 0.4f, 1), "%s", u.error.c_str());
        ImGui::EndPopup();
    }
    if (!u.doc) return;

    // An edit reloads u.doc and frees the document it replaced: this frame keeps its own copy, so the track and the
    // keys the rest of the toolbar points into stay valid after one (the next frame reads the new document).
    const std::shared_ptr<const TimelineDoc> hold = u.doc;
    const double duration = hold->duration;
    // ---- transport
    if (ImGui::Button(u.playing ? "Pause" : "Play")) {
        if (!u.playing && u.playhead >= duration - 1e-6) timeline_set_playhead(0);
        u.playing = !u.playing;
        u.preview = true;
        u.dirtyPose = true;
    }
    at_track("tl:play");
    ImGui::SetItemTooltip(
        "Preview: the playhead advances and the scene is posed at it (nothing is written to the scene)");
    tl_flow(tl_button_width("Stop"));  // every control below wraps to the next row when the panel is narrow
    if (ImGui::Button("Stop")) {
        u.playing = false;
        u.preview = false;
        u.playhead = 0.0;
        timeline_unpose();
    }
    at_track("tl:stop");
    ImGui::SetItemTooltip("Stop the preview: the playhead goes to 0 and every entity gets its own values back");
    tl_flow(ImGui::CalcTextSize("0000.00 / 0000.00 s").x);
    ImGui::AlignTextToFramePadding();
    ImGui::Text("%.2f / %.2f s", u.playhead, duration);
    tl_flow(tl_check_width("Loop"));
    {
        const Entity root = timeline_root();
        const Timeline* tl = root.is_null() ? nullptr : static_cast<const World&>(world()).get<Timeline>(root);
        bool loop = tl ? tl->loop : u.loopPreview;
        if (ImGui::Checkbox("Loop", &loop)) {
            if (tl)
                (void)edit_command("tl:loop:" + std::to_string(uiFrame_), "scene.set_component",
                                   field_edit_args(world().id_of(root), "Timeline", "loop", Json(loop), false));
            else
                u.loopPreview = loop;
        }
        at_track("tl:loop");
        ImGui::SetItemTooltip(
            tl ? "Timeline.loop of the entity that plays this file: start again when the timeline ends"
               : "No entity has a Timeline that plays this file: this only makes the preview loop");
    }
    tl_flow(tl_check_width("Snap"));
    ImGui::Checkbox("Snap", &u.snap);
    at_track("tl:snap");
    ImGui::SetItemTooltip("Snap the playhead, keys and items to frames of %d per second", u.fps);
    tl_flow(110.0f);
    ImGui::SetNextItemWidth(110);
    float dur = u.durActive ? u.durEdit : float(duration);
    if (ImGui::DragFloat("##tldur", &dur, 0.1f, 0.1f, float(kTimelineMaxDuration), "%.2f s")) {
        u.durActive = true;
        u.durEdit = dur;
    }
    if (ImGui::IsItemDeactivatedAfterEdit() && u.durActive) {
        u.durActive = false;
        (void)timeline_edit(
            "tl:duration:" + u.path,
            {{"timeline.set", Json::object({{"path", u.path}, {"duration", round_t(double(u.durEdit))}})}});
    }
    at_track("tl:duration");
    ImGui::SetItemTooltip("Duration of the timeline (timeline.set). Refused when a key or an item would end after it");

    // ---- add and delete
    tl_flow(tl_button_width("Add track"));
    if (ImGui::Button("Add track")) ImGui::OpenPopup("##tladdtrack");
    at_track("tl:addtrack");
    ImGui::SetItemTooltip(
        "timeline.add_track: a property track (keys on one field of one entity: a camera move is one) or a track "
        "of cards, fades, sounds, music, events, commands or animations");
    if (ImGui::BeginPopup("##tladdtrack")) {
        ImGui::TextDisabled("New track");
        ImGui::SetNextItemWidth(160);
        ImGui::Combo("kind", &u.addKind, kKinds, int(std::size(kKinds)));
        at_track("tl:addtrack:kind");
        ImGui::SetNextItemWidth(160);
        ImGui::InputText("name", &u.addName);
        at_track("tl:addtrack:name");
        const bool property = u.addKind == 0;
        if (property || u.addKind == 1) {
            ImGui::SetNextItemWidth(160);
            ImGui::InputText("entity", &u.addEntity);
            at_track("tl:addtrack:entity");
            ImGui::SetItemTooltip("An entity id, or names below the entity with the Timeline joined with '/'; empty = "
                                  "the Timeline's own entity");
        }
        if (property) {
            ImGui::SetNextItemWidth(160);
            ImGui::InputText("component", &u.addComponent);
            at_track("tl:addtrack:component");
            ImGui::SetNextItemWidth(160);
            ImGui::InputText("field", &u.addField);
            at_track("tl:addtrack:field");
            ImGui::SetItemTooltip("\"position\", \"rotation.z\", \"orthoSize\" (Camera) ...: the first key takes the "
                                  "value the field has now");
        }
        if (ImGui::Button("Add")) {
            Json args = Json::object({{"path", u.path}, {"kind", kKinds[std::clamp(u.addKind, 0, 7)]}});
            if (!u.addName.empty()) args["name"] = u.addName;
            bool ok = true;
            if (property || u.addKind == 1) {
                if (!u.addEntity.empty()) args["entity"] = u.addEntity;
            }
            if (property) {
                args["component"] = u.addComponent;
                args["field"] = u.addField;
                timeline_unpose();  // the first key takes the entity's own value, not the pose
                u.dirtyPose = u.preview;
                World& w = world();
                const Result<Entity> ent = resolve_timeline_entity(w, timeline_root(), u.addEntity);
                std::optional<Json> value;
                if (ent.ok()) value = live_value(w, *ent, u.addComponent, u.addField);
                if (!value) {
                    ok = false;
                    u.error = ent.ok() ? "The entity has no field " + u.addComponent + "." + u.addField + "."
                                       : ent.error().to_string();
                } else {
                    args["keys"] = Json::array({Json::object(
                        {{"t", u.snap ? snap_to_frames(u.playhead, u.fps) : u.playhead}, {"value", *value}})});
                }
            } else {
                args["items"] = Json::array();
            }
            std::string err;
            if (ok && timeline_edit("tl:addtrack:" + std::to_string(uiFrame_), {{"timeline.add_track", args}}, &err)) {
                u.track = u.lastResult.value("track", -1);
                u.keys.clear();
                u.item = -1;
                u.addName.clear();
                ImGui::CloseCurrentPopup();
            }
        }
        at_track("tl:addtrack:add");
        if (!u.error.empty()) ImGui::TextColored(ImVec4(1, 0.45f, 0.4f, 1), "%s", u.error.c_str());
        ImGui::EndPopup();
    }
    const bool trackSel = u.track >= 0 && u.track < int(hold->tracks.size());
    const TimelineTrack* tr = trackSel ? &hold->tracks[std::size_t(u.track)] : nullptr;
    tl_flow(tl_button_width("Add item"));
    ImGui::BeginDisabled(!tr);
    if (ImGui::Button(tr && has_items(tr->kind) ? "Add item" : "Add key")) {
        if (tr && has_items(tr->kind)) {
            u.addText.clear();
            ImGui::OpenPopup("##tladditem");
        } else if (tr) {
            const double t = std::clamp(u.snap ? snap_to_frames(u.playhead, u.fps) : u.playhead, 0.0, duration);
            const Json value = value_at(tr->property, t);
            if (timeline_edit(
                    "tl:addkey:" + std::to_string(uiFrame_),
                    {{"timeline.set_keys",
                      Json::object({{"path", u.path},
                                    {"track", u.track},
                                    {"keys", Json::array({Json::object({{"t", round_t(t)}, {"value", value}})})}})}}))
                u.keys = {tick_of(round_t(t))};
        }
    }
    at_track("tl:add");
    ImGui::SetItemTooltip(
        "A key at the playhead on the selected property track (it takes the value the curve has there), or an item "
        "of the selected track at the playhead");
    ImGui::EndDisabled();
    if (ImGui::BeginPopup("##tladditem")) {
        const TimelineTrack* t2 =
            u.track >= 0 && u.track < int(hold->tracks.size()) ? &hold->tracks[std::size_t(u.track)] : nullptr;
        const double at = std::clamp(u.snap ? snap_to_frames(u.playhead, u.fps) : u.playhead, 0.0, duration);
        if (t2) {
            ImGui::TextDisabled("New %s item at %.2f s", timeline_track_kind_name(t2->kind), at);
            Json item = Json::object({{"at", round_t(at)}});
            bool ready = true;
            const char* what = nullptr;
            switch (t2->kind) {
                case TimelineTrackKind::Card:
                    item["duration"] = 2.0;
                    what = "text";
                    item["text"] = u.addText.empty() ? "Text" : u.addText;
                    break;
                case TimelineTrackKind::Fade:
                    item["duration"] = 1.0;
                    item["color"] = "#000000";
                    item["from"] = 0.0;
                    item["to"] = 1.0;
                    break;
                case TimelineTrackKind::Sound:
                    what = "sound file";
                    item["sound"] = u.addText;
                    ready = !u.addText.empty();
                    break;
                case TimelineTrackKind::Music:
                    what = "music file";
                    item["music"] = u.addText;
                    ready = !u.addText.empty();
                    break;
                case TimelineTrackKind::Event:
                    what = "event name";
                    item["name"] = u.addText;
                    ready = !u.addText.empty();
                    break;
                case TimelineTrackKind::Animation:
                    what = "clip";
                    item["clip"] = u.addText;
                    ready = !u.addText.empty();
                    break;
                case TimelineTrackKind::Command:
                    item["command"] = u.addText;
                    ready = !u.addText.empty();
                    ImGui::SetNextItemWidth(220);
                    if (ImGui::BeginCombo("command", u.addText.empty() ? "pick one" : u.addText.c_str())) {
                        for (const std::string& c : timeline_allowed_commands())
                            if (ImGui::Selectable(c.c_str(), c == u.addText)) u.addText = c;
                        ImGui::EndCombo();
                    }
                    at_track("tl:additem:command");
                    break;
                default: break;
            }
            if (what) {
                ImGui::SetNextItemWidth(220);
                ImGui::InputText(what, &u.addText);
                at_track("tl:additem:text");
            }
            if (!ready) ImGui::BeginDisabled();
            if (ImGui::Button("Add")) {
                if (timeline_edit(
                        "tl:additem:" + std::to_string(uiFrame_),
                        {{"timeline.add_item",
                          Json::object(
                              {{"path", u.path}, {"track", u.track}, {"item", item}, {"extendDuration", true}})}})) {
                    u.item = u.lastResult.value("item", -1);
                    u.keys.clear();
                    ImGui::CloseCurrentPopup();
                }
            }
            at_track("tl:additem:add");
            if (!ready) ImGui::EndDisabled();
            if (!u.error.empty()) ImGui::TextColored(ImVec4(1, 0.45f, 0.4f, 1), "%s", u.error.c_str());
        }
        ImGui::EndPopup();
    }
    tl_flow(tl_button_width("Delete"));
    const bool anySel = tr && (!u.keys.empty() || u.item >= 0);
    ImGui::BeginDisabled(!anySel);
    auto delete_selection = [&]() {
        if (!tr) return;
        if (!u.keys.empty() && !has_items(tr->kind)) {
            Json times = Json::array();
            for (const ClipKey& k : tr->property.keys)
                if (u.keys.count(tick_of(double(k.t)))) times.push_back(round_t(double(k.t)));
            if (!times.empty() && times.size() < tr->property.keys.size()) {
                if (timeline_edit("tl:delkeys:" + std::to_string(uiFrame_),
                                  {{"timeline.remove_keys",
                                    Json::object({{"path", u.path}, {"track", u.track}, {"times", times}})}}))
                    u.keys.clear();
            } else if (!times.empty()) {
                u.error = "A property track keeps at least one key: remove the track instead (right-click it).";
            }
        } else if (u.item >= 0 && has_items(tr->kind)) {
            if (timeline_edit(
                    "tl:delitem:" + std::to_string(uiFrame_),
                    {{"timeline.remove_item", Json::object({{"path", u.path}, {"track", u.track}, {"item", u.item}})}}))
                u.item = -1;
        }
    };
    if (ImGui::Button("Delete")) delete_selection();
    at_track("tl:delete");
    ImGui::SetItemTooltip("Delete the selected keys or item (the Delete key does the same)");
    ImGui::EndDisabled();
    tl_flow(tl_button_width("Check"));
    if (ImGui::Button("Check")) {
        timeline_run_check();
        u.focusCheck = true;
    }
    at_track("tl:check");
    ImGui::SetItemTooltip(
        "timeline.check: lists every problem of the file with its JSON pointer and the fix; click one to select it");

    // The Delete key, Space, Home and the arrows work while the panel has the focus and nobody is typing.
    const ImGuiIO& io = ImGui::GetIO();
    if (ImGui::IsWindowFocused(ImGuiFocusedFlags_RootAndChildWindows) && !io.WantTextInput) {
        if (ImGui::IsKeyPressed(ImGuiKey_Space, false)) {
            if (!u.playing && u.playhead >= duration - 1e-6) timeline_set_playhead(0);
            u.playing = !u.playing;
            u.preview = true;
            u.dirtyPose = true;
        }
        if (ImGui::IsKeyPressed(ImGuiKey_Home, false)) timeline_set_playhead(0);
        if (ImGui::IsKeyPressed(ImGuiKey_LeftArrow)) {
            u.playing = false;
            timeline_set_playhead(std::round(u.playhead * u.fps) / u.fps - 1.0 / u.fps);
        }
        if (ImGui::IsKeyPressed(ImGuiKey_RightArrow)) {
            u.playing = false;
            timeline_set_playhead(std::round(u.playhead * u.fps) / u.fps + 1.0 / u.fps);
        }
        if (anySel && (ImGui::IsKeyPressed(ImGuiKey_Delete, false) || ImGui::IsKeyPressed(ImGuiKey_Backspace, false)))
            delete_selection();
    }
}

// ------------------------------------------------------------------------------------------------------ time area --
void Editor::draw_timeline_tracks() {
    TimelineUi& u = timeline_;
    // An edit reloads u.doc and frees the document it replaced: this frame keeps its own copy, so every track, key
    // and item referenced below stays valid after one (the next frame reads the new document).
    const std::shared_ptr<const TimelineDoc> hold = u.doc;
    const TimelineDoc& doc = *hold;
    const ImGuiIO& io = ImGui::GetIO();
    const ImVec2 origin = ImGui::GetCursorScreenPos();
    const ImVec2 avail = ImGui::GetContentRegionAvail();
    const float areaH = std::max(110.0f, avail.y - kBottom - ImGui::GetStyle().ItemSpacing.y);
    const float x0 = origin.x + kLeft, x1 = origin.x + std::max(avail.x, kLeft + 80.0f) - 4.0f;
    u.timeX0 = x0;
    u.timeX1 = x1;
    if (u.fitNext) {
        u.pps = std::clamp((x1 - x0 - 24.0f) / float(std::max(0.1, doc.duration)), 8.0f, 4000.0f);
        u.viewStart = -12.0 / double(u.pps);
        u.fitNext = false;
    }
    ImDrawList* wdl = ImGui::GetWindowDrawList();
    const float yRuler = origin.y, yRows = yRuler + kRuler;
    u.rulerY = yRuler + kRuler * 0.5f;
    u.rowsY0 = yRows;
    const ImVec2 mouse = io.MousePos;
    const double mouseT = timeline_x_to_time(mouse.x);
    auto snapped = [&](double t) { return u.snap ? snap_to_frames(t, u.fps) : t; };
    const TimelineTrack* sel =
        u.track >= 0 && u.track < int(doc.tracks.size()) ? &doc.tracks[std::size_t(u.track)] : nullptr;

    // ---- a drag in progress
    if (u.drag != TimelineUi::Drag::None &&
        std::fabs(mouse.x - u.dragStartX) + std::fabs(mouse.y - u.dragStartY) > 3.0f)
        u.dragMoved = true;
    switch (u.drag) {
        case TimelineUi::Drag::Scrub:
            if (io.MouseDown[0]) {
                u.playing = false;
                timeline_set_playhead(snapped(mouseT));
            }
            break;
        case TimelineUi::Drag::Keys: {
            double lo = 1e30, hi = 0;
            if (sel)
                for (const ClipKey& k : sel->property.keys)
                    if (u.keys.count(tick_of(double(k.t)))) {
                        lo = std::min(lo, double(k.t));
                        hi = std::max(hi, double(k.t));
                    }
            double off = 0.0;
            if (u.dragMoved && lo <= hi) {
                off = snapped(lo + (mouseT - u.dragPressT)) - lo;
                off = std::clamp(off, -lo, std::max(0.0, doc.duration - hi));
            }
            u.dragOffset = off;
            break;
        }
        case TimelineUi::Drag::Item: {
            const double len = sel && u.dragItem >= 0 && u.dragItem < int(sel->items.size())
                                   ? item_end(*sel, sel->items[std::size_t(u.dragItem)], doc.duration) - u.dragAnchor
                                   : 0.0;
            u.dragOffset = u.dragMoved ? std::clamp(snapped(u.dragAnchor + (mouseT - u.dragPressT)), 0.0,
                                                    std::max(0.0, doc.duration - len)) -
                                             u.dragAnchor
                                       : 0.0;
            break;
        }
        case TimelineUi::Drag::ItemEnd: {
            double at = 0;
            if (sel && u.dragItem >= 0 && u.dragItem < int(sel->items.size()))
                at = sel->items[std::size_t(u.dragItem)].at;
            const double end = std::clamp(snapped(u.dragAnchor + (mouseT - u.dragPressT)), at + 0.05,
                                          std::max(at + 0.05, doc.duration));
            u.dragOffset = u.dragMoved ? end - u.dragAnchor : 0.0;
            break;
        }
        case TimelineUi::Drag::Pan: u.viewStart -= double(io.MouseDelta.x) / double(u.pps); break;
        default: break;
    }
    if (u.drag == TimelineUi::Drag::Pan && !io.MouseDown[2]) u.drag = TimelineUi::Drag::None;

    // ---- zoom and pan with the mouse over the time area
    const bool overTime =
        mouse.x >= x0 && mouse.x <= x1 && mouse.y >= yRuler && mouse.y <= yRuler + areaH && ImGui::IsWindowHovered();
    if (overTime) {
        TimeAxis axis{x0, x1, u.pps, u.viewStart};
        if (time_axis_wheel(axis, mouse.x, io.MouseWheel, io.KeyCtrl, io.KeyShift)) {
            u.pps = axis.pps;
            u.viewStart = axis.start;
        }
        if (ImGui::IsMouseClicked(2) && u.drag == TimelineUi::Drag::None) {
            u.drag = TimelineUi::Drag::Pan;
            u.dragStartX = mouse.x;
            u.dragStartY = mouse.y;
        }
    }

    // ---- ruler and markers
    wdl->AddRectFilled(ImVec2(x0, yRuler), ImVec2(x1, yRows), IM_COL32(36, 38, 44, 255));
    wdl->AddRectFilled(ImVec2(origin.x, yRuler), ImVec2(x0, yRows), IM_COL32(30, 31, 36, 255));
    wdl->AddText(ImVec2(origin.x + 6, yRuler + 4), IM_COL32(150, 150, 160, 255), "Tracks");
    draw_time_ruler(wdl, TimeAxis{x0, x1, u.pps, u.viewStart}, yRuler, yRows - 1, yRows, u.fps, doc.duration);
    wdl->PushClipRect(ImVec2(x0, yRuler), ImVec2(x1, yRows), true);
    for (const TimelineMarker& m : doc.markers) {
        const float x = timeline_time_to_x(m.t);
        wdl->AddTriangleFilled(ImVec2(x - 4, yRows - 8), ImVec2(x + 4, yRows - 8), ImVec2(x, yRows - 1),
                               IM_COL32(120, 200, 255, 255));
        wdl->AddText(ImVec2(x + 6, yRows - 14), IM_COL32(120, 200, 255, 255), m.name.c_str());
    }
    wdl->PopClipRect();
    ImGui::SetCursorScreenPos(ImVec2(x0, yRuler));
    ImGui::InvisibleButton("##tlruler", ImVec2(std::max(1.0f, x1 - x0), kRuler));
    at_track_at("tl:ruler", Vec2{(x0 + x1) * 0.5f, yRuler + kRuler * 0.5f});
    if (ImGui::IsItemHovered() && ImGui::IsMouseClicked(0) && u.drag == TimelineUi::Drag::None) {
        u.drag = TimelineUi::Drag::Scrub;
        u.dragStartX = mouse.x;
        u.dragStartY = mouse.y;
        u.dragMoved = false;
        u.playing = false;
        timeline_set_playhead(snapped(mouseT));
    }
    ImGui::SetItemTooltip("Click or drag to scrub: the entities are posed in the viewport (the scene is not changed)");

    // ---- the rows
    ImGui::SetCursorScreenPos(ImVec2(origin.x, yRows));
    ImGui::BeginChild("##tlrows", ImVec2(std::max(1.0f, x1 + 4.0f - origin.x), areaH - kRuler), false,
                      ImGuiWindowFlags_NoMove);
    std::vector<Hit> hits;
    int clickRow = -1;
    {
        ImDrawList* dl = ImGui::GetWindowDrawList();
        const ImVec2 c0 = ImGui::GetCursorScreenPos();
        const float totalH = std::max(float(doc.tracks.size()) * kRow, 1.0f);
        ImGui::InvisibleButton("##tlarea",
                               ImVec2(std::max(1.0f, x1 + 4.0f - origin.x), std::max(totalH, areaH - kRuler - 2.0f)),
                               ImGuiButtonFlags_MouseButtonLeft | ImGuiButtonFlags_MouseButtonRight);
        const bool areaHover = ImGui::IsItemHovered();
        const bool leftClick = areaHover && ImGui::IsMouseClicked(0);
        const bool rightClick = areaHover && ImGui::IsMouseClicked(1);
        const ImVec2 clipMin = ImGui::GetWindowPos();
        const ImVec2 clipMax(clipMin.x + ImGui::GetWindowWidth(), clipMin.y + ImGui::GetWindowHeight());
        dl->PushClipRect(clipMin, clipMax, true);
        const double frame = 1.0 / double(std::max(1, u.fps));
        for (std::size_t i = 0; i < doc.tracks.size(); ++i) {
            const TimelineTrack& tr = doc.tracks[i];
            const float y = c0.y + float(i) * kRow;
            if (y + kRow < clipMin.y || y > clipMax.y) continue;
            const bool trackSel = int(i) == u.track;
            const ImU32 bg = trackSel ? IM_COL32(52, 56, 70, 255)
                                      : ((i & 1) ? IM_COL32(33, 35, 40, 255) : IM_COL32(37, 39, 45, 255));
            dl->AddRectFilled(ImVec2(c0.x, y), ImVec2(x1, y + kRow), bg);
            // names
            dl->PushClipRect(ImVec2(c0.x, y), ImVec2(x0 - 22, y + kRow), true);
            dl->AddRectFilled(ImVec2(c0.x, y + 4), ImVec2(c0.x + 4, y + kRow - 4),
                              kind_color(tr.kind, tr.muted ? 80 : 255));
            dl->AddText(ImVec2(c0.x + 10, y + 4),
                        tr.muted ? IM_COL32(120, 120, 130, 255) : IM_COL32(220, 220, 230, 255), tr.name.c_str());
            dl->PopClipRect();
            const ImVec2 mCentre(x0 - 12, y + kRow * 0.5f);
            dl->AddText(ImVec2(mCentre.x - 4, y + 4),
                        tr.muted ? IM_COL32(255, 120, 100, 255) : IM_COL32(110, 110, 120, 255), "M");
            at_track_at("tl:track:" + std::to_string(i), Vec2{c0.x + 60, y + kRow * 0.5f});
            at_track_at("tl:mute:" + std::to_string(i), Vec2{mCentre.x, mCentre.y});
            // time grid
            dl->PushClipRect(ImVec2(x0, std::max(y, clipMin.y)), ImVec2(x1, std::min(y + kRow, clipMax.y)), true);
            if (frame * double(u.pps) >= 8.0) {
                const long long f0 = std::max(0LL, (long long)std::floor(timeline_x_to_time(x0) / frame));
                for (long long f = f0; double(f) * frame <= timeline_x_to_time(x1); ++f) {
                    const float x = timeline_time_to_x(double(f) * frame);
                    dl->AddLine(ImVec2(x, y), ImVec2(x, y + kRow),
                                (f % std::max(1, u.fps) == 0) ? IM_COL32(255, 255, 255, 22)
                                                              : IM_COL32(255, 255, 255, 7));
                }
            }
            const float cy = y + kRow * 0.5f;
            if (tr.kind == TimelineTrackKind::Property) {
                const bool dragging = u.drag == TimelineUi::Drag::Keys && u.dragMoved && trackSel;
                for (const ClipKey& k : tr.property.keys) {
                    const float x = timeline_time_to_x(double(k.t));
                    if (x < x0 - 8 || x > x1 + 8) continue;
                    const long long tick = tick_of(double(k.t));
                    const bool keySel = trackSel && u.keys.count(tick) > 0;
                    const float r = 5.0f;
                    const ImU32 fill = tr.muted ? IM_COL32(110, 110, 118, 255) : (keySel ? kSelected : kKeyColor);
                    const bool stepKey = tr.property.stepped || k.interp == ClipInterp::Step;
                    if (stepKey) {
                        dl->AddRectFilled(ImVec2(x - r + 1, cy - r + 1), ImVec2(x + r - 1, cy + r - 1), fill);
                    } else if (k.interp == ClipInterp::Bezier) {
                        dl->AddCircleFilled(ImVec2(x, cy), r, fill);
                    } else {
                        dl->AddQuadFilled(ImVec2(x, cy - r), ImVec2(x + r, cy), ImVec2(x, cy + r), ImVec2(x - r, cy),
                                          fill);
                    }
                    hits.push_back({Hit::Key, int(i), tick, 0, ImVec2(x, cy), ImVec2(x, cy)});
                    at_track_at(std::format("tl:key:{}:{}", i, tick), Vec2{x, cy});
                    if (dragging && keySel) {
                        const float gx = timeline_time_to_x(double(k.t) + u.dragOffset);
                        dl->AddQuadFilled(ImVec2(gx, cy - r), ImVec2(gx + r, cy), ImVec2(gx, cy + r),
                                          ImVec2(gx - r, cy), IM_COL32(255, 190, 60, 110));
                    }
                }
            } else {
                for (std::size_t n = 0; n < tr.items.size(); ++n) {
                    const TimelineItem& it = tr.items[n];
                    const bool itemSel = trackSel && u.item == int(n);
                    const float xa = timeline_time_to_x(it.at);
                    if (!has_length(tr.kind)) {
                        if (xa < x0 - 8 || xa > x1 + 8) continue;
                        const float r = 5.0f;
                        const ImU32 fill = itemSel ? kSelected : kind_color(tr.kind, tr.muted ? 90 : 255);
                        dl->AddQuadFilled(ImVec2(xa, cy - r), ImVec2(xa + r, cy), ImVec2(xa, cy + r),
                                          ImVec2(xa - r, cy), fill);
                        const std::string label = item_label(tr, it);
                        dl->AddText(ImVec2(xa + 8, y + 4), IM_COL32(200, 200, 210, 200), label.c_str());
                        hits.push_back(
                            {Hit::Item, int(i), 0, int(n), ImVec2(xa - 6, y + 2), ImVec2(xa + 6, y + kRow - 2)});
                        at_track_at(std::format("tl:item:{}:{}", i, n), Vec2{xa, cy});
                        if (u.drag == TimelineUi::Drag::Item && u.dragMoved && itemSel) {
                            const float gx = timeline_time_to_x(it.at + u.dragOffset);
                            dl->AddQuadFilled(ImVec2(gx, cy - r), ImVec2(gx + r, cy), ImVec2(gx, cy + r),
                                              ImVec2(gx - r, cy), IM_COL32(255, 190, 60, 110));
                        }
                        continue;
                    }
                    const float xb = std::max(timeline_time_to_x(item_end(tr, it, doc.duration)), xa + 3.0f);
                    if (xb < x0 - 8 || xa > x1 + 8) continue;
                    const ImU32 fill = kind_color(tr.kind, tr.muted ? 70 : (itemSel ? 230 : 150));
                    dl->AddRectFilled(ImVec2(xa, y + 3), ImVec2(xb, y + kRow - 3), fill, 3.0f);
                    dl->AddRect(ImVec2(xa, y + 3), ImVec2(xb, y + kRow - 3),
                                itemSel ? kSelected : IM_COL32(20, 20, 24, 255), 3.0f, 0, itemSel ? 2.0f : 1.0f);
                    dl->PushClipRect(ImVec2(xa + 2, y), ImVec2(std::max(xa + 3, xb - 2), y + kRow), true);
                    dl->AddText(ImVec2(xa + 5, y + 4), IM_COL32(20, 20, 24, 255), item_label(tr, it).c_str());
                    dl->PopClipRect();
                    hits.push_back({Hit::Item, int(i), 0, int(n), ImVec2(xa, y + 3), ImVec2(xb, y + kRow - 3)});
                    at_track_at(std::format("tl:item:{}:{}", i, n), Vec2{xa + 6, cy});
                    at_track_at(std::format("tl:itemend:{}:{}", i, n), Vec2{xb - 2, cy});
                    if (u.drag == TimelineUi::Drag::Item && u.dragMoved && itemSel)
                        dl->AddRect(ImVec2(timeline_time_to_x(it.at + u.dragOffset), y + 3),
                                    ImVec2(timeline_time_to_x(it.at + u.dragOffset) + (xb - xa), y + kRow - 3),
                                    IM_COL32(255, 190, 60, 220));
                    if (u.drag == TimelineUi::Drag::ItemEnd && u.dragMoved && itemSel)
                        dl->AddRect(ImVec2(xa, y + 3),
                                    ImVec2(timeline_time_to_x(u.dragAnchor + u.dragOffset), y + kRow - 3),
                                    IM_COL32(255, 190, 60, 220));
                }
            }
            dl->PopClipRect();
        }
        // the playhead
        const float px = timeline_time_to_x(u.playhead);
        if (px >= x0 && px <= x1)
            dl->AddLine(ImVec2(px, clipMin.y), ImVec2(px, clipMax.y), IM_COL32(255, 80, 70, 230), 1.5f);
        dl->PopClipRect();

        // ---- clicks
        if (leftClick || rightClick) {
            const int row = int(std::floor((mouse.y - c0.y) / kRow));
            clickRow = row >= 0 && row < int(doc.tracks.size()) ? row : -1;
            if (mouse.x < x0) {
                if (clickRow >= 0) {
                    if (leftClick && mouse.x >= x0 - 22) {  // the M of the row
                        const TimelineTrack& tr = doc.tracks[std::size_t(clickRow)];
                        (void)timeline_edit(
                            "tl:mute:" + std::to_string(uiFrame_),
                            {{"timeline.set_track",
                              Json::object({{"path", u.path}, {"track", clickRow}, {"muted", !tr.muted}})}});
                    } else {
                        u.track = clickRow;
                        u.keys.clear();
                        u.item = -1;
                    }
                }
            } else if (mouse.x <= x1) {
                const Hit* hit = nullptr;
                for (auto it = hits.rbegin(); it != hits.rend() && !hit; ++it) {
                    if (it->kind == Hit::Key) {
                        if (std::fabs(it->a.x - mouse.x) <= kPick && std::fabs(it->a.y - mouse.y) <= kRow * 0.5f)
                            hit = &*it;
                    } else if (mouse.x >= it->a.x && mouse.x <= it->b.x && mouse.y >= it->a.y && mouse.y <= it->b.y) {
                        hit = &*it;
                    }
                }
                if (hit && hit->kind == Hit::Item && leftClick && u.drag == TimelineUi::Drag::None) {
                    const TimelineTrack& tr = doc.tracks[std::size_t(hit->track)];
                    const TimelineItem& item = tr.items[std::size_t(hit->item)];
                    u.track = hit->track;
                    u.item = hit->item;
                    u.keys.clear();
                    const bool onEdge = has_length(tr.kind) && mouse.x >= hit->b.x - kEdge;
                    u.drag = onEdge ? TimelineUi::Drag::ItemEnd : TimelineUi::Drag::Item;
                    u.dragItem = hit->item;
                    u.dragPressT = mouseT;
                    u.dragAnchor = onEdge ? item_end(tr, item, doc.duration) : item.at;
                    u.dragOffset = 0;
                    u.dragMoved = false;
                    u.dragStartX = mouse.x;
                    u.dragStartY = mouse.y;
                } else if (hit && hit->kind == Hit::Key && leftClick && u.drag == TimelineUi::Drag::None) {
                    if (u.track != hit->track) u.keys.clear();
                    u.track = hit->track;
                    u.item = -1;
                    if (io.KeyShift) {
                        if (!u.keys.erase(hit->tick)) u.keys.insert(hit->tick);
                    } else if (!u.keys.count(hit->tick)) {
                        u.keys = {hit->tick};
                    }
                    if (u.keys.count(hit->tick)) {
                        u.drag = TimelineUi::Drag::Keys;
                        u.dragTrack = hit->track;
                        u.dragPressT = mouseT;
                        u.dragOffset = 0;
                        u.dragMoved = false;
                        u.dragStartX = mouse.x;
                        u.dragStartY = mouse.y;
                    }
                } else if (hit && rightClick) {
                    u.track = hit->track;
                    if (hit->kind == Hit::Key) {
                        if (!u.keys.count(hit->tick)) u.keys = {hit->tick};
                        u.item = -1;
                    } else {
                        u.item = hit->item;
                        u.keys.clear();
                    }
                } else if (!hit && clickRow >= 0) {
                    u.track = clickRow;
                    u.keys.clear();
                    u.item = -1;
                    const TimelineTrack& tr = doc.tracks[std::size_t(clickRow)];
                    if (leftClick && ImGui::IsMouseDoubleClicked(0) && tr.kind == TimelineTrackKind::Property) {
                        const double t = std::clamp(snapped(mouseT), 0.0, doc.duration);
                        if (timeline_edit(
                                "tl:addkey:" + std::to_string(uiFrame_),
                                {{"timeline.set_keys",
                                  Json::object(
                                      {{"path", u.path},
                                       {"track", clickRow},
                                       {"keys", Json::array({Json::object(
                                                    {{"t", round_t(t)}, {"value", value_at(tr.property, t)}})})}})}}))
                            u.keys = {tick_of(round_t(t))};
                    }
                }
            }
            if (rightClick && clickRow >= 0) {
                u.ctxTrack = clickRow;
                if (u.track != clickRow) {
                    u.track = clickRow;
                    u.keys.clear();
                    u.item = -1;
                }
                ImGui::OpenPopup("##tlctx");
            }
        }
        if (ImGui::BeginPopup("##tlctx")) {
            if (u.ctxTrack >= 0 && u.ctxTrack < int(doc.tracks.size())) {
                const TimelineTrack& tr = doc.tracks[std::size_t(u.ctxTrack)];
                ImGui::TextDisabled("%s", tr.name.c_str());
                if (ImGui::MenuItem(tr.muted ? "Unmute" : "Mute")) {
                    (void)timeline_edit(
                        "tl:mute:" + std::to_string(uiFrame_),
                        {{"timeline.set_track",
                          Json::object({{"path", u.path}, {"track", u.ctxTrack}, {"muted", !tr.muted}})}});
                }
                at_track("tl:ctx:mute");
                if (ImGui::MenuItem("Remove track")) {
                    if (timeline_edit(
                            "tl:rmtrack:" + std::to_string(uiFrame_),
                            {{"timeline.remove_track", Json::object({{"path", u.path}, {"track", u.ctxTrack}})}})) {
                        u.track = -1;
                        u.keys.clear();
                        u.item = -1;
                    }
                }
                at_track("tl:ctx:remove");
                ImGui::SetItemTooltip(
                    "timeline.remove_track: the track with all its keys or items (undo brings it back)");
            }
            ImGui::EndPopup();
        }
    }
    ImGui::EndChild();

    // ---- the end of a drag: ONE command for the whole gesture
    if (u.drag != TimelineUi::Drag::None && u.drag != TimelineUi::Drag::Pan && !io.MouseDown[0]) {
        const TimelineUi::Drag d = u.drag;
        u.drag = TimelineUi::Drag::None;
        const std::string key = "tl:drag:" + std::to_string(uiFrame_);
        const bool track_ok = u.track >= 0 && u.track < int(doc.tracks.size());
        if (d == TimelineUi::Drag::Keys && u.dragMoved && std::fabs(u.dragOffset) > 1e-9 && track_ok) {
            const TimelineTrack& tr = doc.tracks[std::size_t(u.track)];
            Json times = Json::array();
            std::set<long long> after;
            for (const ClipKey& k : tr.property.keys)
                if (u.keys.count(tick_of(double(k.t)))) {
                    times.push_back(round_t(double(k.t)));
                    after.insert(tick_of(round_t(double(k.t) + u.dragOffset)));
                }
            const double offset = round_t(u.dragOffset);
            if (!times.empty() &&
                timeline_edit(
                    key,
                    {{"timeline.move_keys",
                      Json::object({{"path", u.path}, {"track", u.track}, {"times", times}, {"offset", offset}})}}))
                u.keys = after;
        } else if (d == TimelineUi::Drag::Item && u.dragMoved && std::fabs(u.dragOffset) > 1e-9 && track_ok) {
            const TimelineTrack& tr = doc.tracks[std::size_t(u.track)];
            if (u.dragItem >= 0 && u.dragItem < int(tr.items.size())) {
                const double at = round_t(tr.items[std::size_t(u.dragItem)].at + u.dragOffset);
                if (timeline_edit(key, {{"timeline.set_item", Json::object({{"path", u.path},
                                                                            {"track", u.track},
                                                                            {"item", u.dragItem},
                                                                            {"set", Json::object({{"at", at}})}})}}))
                    u.item = u.lastResult.value("item", u.dragItem);
            }
        } else if (d == TimelineUi::Drag::ItemEnd && u.dragMoved && std::fabs(u.dragOffset) > 1e-9 && track_ok) {
            const TimelineTrack& tr = doc.tracks[std::size_t(u.track)];
            if (u.dragItem >= 0 && u.dragItem < int(tr.items.size())) {
                const double at = tr.items[std::size_t(u.dragItem)].at;
                const double length = round_t(std::max(0.05, u.dragAnchor + u.dragOffset - at));
                (void)timeline_edit(
                    key, {{"timeline.set_item", Json::object({{"path", u.path},
                                                              {"track", u.track},
                                                              {"item", u.dragItem},
                                                              {"set", Json::object({{"duration", length}})}})}});
            }
        }
    }
    // the playhead over the ruler
    {
        const float px = timeline_time_to_x(u.playhead);
        if (px >= x0 && px <= x1) {
            wdl->AddLine(ImVec2(px, yRuler), ImVec2(px, yRows), IM_COL32(255, 80, 70, 230), 1.5f);
            wdl->AddTriangleFilled(ImVec2(px - 5, yRuler), ImVec2(px + 5, yRuler), ImVec2(px, yRuler + 9),
                                   IM_COL32(255, 80, 70, 255));
        }
    }
}

// --------------------------------------------------------------------------------------------- inspector and check --
void Editor::draw_timeline_bottom() {
    TimelineUi& u = timeline_;
    ImGui::BeginChild("##tlbottom", ImVec2(0, 0), true);
    if (ImGui::BeginTabBar("##tltabs")) {
        ImGuiTabItemFlags inspectorFlags = u.focusInspector ? ImGuiTabItemFlags_SetSelected : 0;
        u.focusInspector = false;
        if (ImGui::BeginTabItem("Inspector", nullptr, inspectorFlags)) {
            draw_timeline_inspector();
            ImGui::EndTabItem();
        }
        at_track("tl:tab:inspector");
        const std::string checkLabel =
            u.checked ? std::format("Check ({})##tlcheck", u.issues.size()) : std::string("Check##tlcheck");
        const ImGuiTabItemFlags checkFlags = u.focusCheck ? ImGuiTabItemFlags_SetSelected : 0;
        u.focusCheck = false;
        if (ImGui::BeginTabItem(checkLabel.c_str(), nullptr, checkFlags)) {
            draw_timeline_check();
            ImGui::EndTabItem();
        }
        at_track("tl:tab:check");
        ImGui::EndTabBar();
    }
    ImGui::EndChild();
}

void Editor::draw_timeline_check() {
    TimelineUi& u = timeline_;
    if (!u.checked) {
        ImGui::TextDisabled(
            "Press Check to look for problems: a click on one selects the track, key or item it names.");
        return;
    }
    if (!u.checkNote.empty()) ImGui::TextWrapped("%s", u.checkNote.c_str());
    for (std::size_t i = 0; i < u.issues.size(); ++i) {
        const TimelineUi::Issue& is = u.issues[i];
        ImGui::PushID(int(i));
        ImGui::PushStyleColor(ImGuiCol_Text, is.error ? ImVec4(1, 0.5f, 0.45f, 1) : ImVec4(1, 0.82f, 0.4f, 1));
        const std::string line = std::format("{} {}: {}", is.error ? "error" : "warning", is.pointer, is.message);
        const bool clicked = ImGui::Selectable(line.c_str());
        ImGui::PopStyleColor();
        at_track("tl:issue:" + std::to_string(i));
        if (!is.fix.empty()) ImGui::SetItemTooltip("%s", is.fix.c_str());
        if (clicked) {
            timeline_select_issue(is);
            u.focusInspector = true;
        }
        ImGui::PopID();
    }
}

void Editor::draw_timeline_inspector() {
    TimelineUi& u = timeline_;
    // An edit reloads u.doc and frees the document it replaced: this frame keeps its own copy, so every track, key
    // and item referenced below stays valid after one (the next frame reads the new document).
    const std::shared_ptr<const TimelineDoc> hold = u.doc;
    if (!hold) return;  // an edit of the track area can leave the panel without a document (the file went away)
    const TimelineDoc& doc = *hold;
    if (u.track < 0 || u.track >= int(doc.tracks.size())) {
        ImGui::TextDisabled("Click a track, a key or an item. Drag keys and items to move them; the right end of a "
                            "card, fade or music item "
                            "resizes it. Double click a property row to add a key.");
        return;
    }
    const TimelineTrack& tr = doc.tracks[std::size_t(u.track)];
    std::string problem;
    // ---- an item
    if (has_items(tr.kind) && u.item >= 0 && u.item < int(tr.items.size())) {
        const TimelineItem& it = tr.items[std::size_t(u.item)];
        ImGui::TextDisabled("%s item %d of '%s'", timeline_track_kind_name(tr.kind), u.item, tr.name.c_str());
        Json set = Json::object();
        auto put = [&](const char* k, Json v) { set[k] = std::move(v); };
        if (auto v = field_number(u, "at", "at (s)", it.at, 0.01f, 0.0, doc.duration, "%.3f")) put("at", *v);
        switch (tr.kind) {
            case TimelineTrackKind::Card: {
                if (auto v =
                        field_number(u, "duration", "duration (s)", it.duration, 0.01f, 0.05, doc.duration, "%.3f"))
                    put("duration", *v);
                if (auto v = field_text(u, "text", "text", it.text)) put("text", Json(*v));
                if (auto v = field_number(u, "fadeIn", "fade in (s)", it.fadeIn, 0.01f, 0.0, 60.0, "%.2f"))
                    put("fadeIn", *v);
                if (auto v = field_number(u, "fadeOut", "fade out (s)", it.fadeOut, 0.01f, 0.0, 60.0, "%.2f"))
                    put("fadeOut", *v);
                if (auto v = field_position(u, "position", "position", it.position)) put("position", *v);
                // the style is one object of the file: change one key of it, keep the rest
                const Json* raw = nullptr;
                if (u.raw.is_object() && u.raw.contains("tracks") && std::size_t(u.track) < u.raw["tracks"].size()) {
                    const Json& rt = u.raw["tracks"][std::size_t(u.track)];
                    if (rt.contains("items") && std::size_t(it.source) < rt["items"].size())
                        raw = &rt["items"][std::size_t(it.source)];
                }
                Json style =
                    raw && raw->contains("style") && (*raw)["style"].is_object() ? (*raw)["style"] : Json::object();
                if (auto v =
                        field_number(u, "style.size", "text size", double(it.style.size), 0.001f, 0.01, 0.5, "%.3f")) {
                    style["size"] = *v;
                    put("style", style);
                }
                if (auto v = field_color(u, "style.color", "text colour", it.style.color)) {
                    style["color"] = *v;
                    put("style", style);
                }
                if (!it.words.empty())
                    ImGui::TextDisabled(
                        "%zu words with their own timing (edit them in the file or with timeline.set_item)",
                        it.words.size());
                break;
            }
            case TimelineTrackKind::Fade:
                if (auto v =
                        field_number(u, "duration", "duration (s)", it.duration, 0.01f, 0.05, doc.duration, "%.3f"))
                    put("duration", *v);
                if (auto v = field_color(u, "color", "colour", it.color)) put("color", *v);
                if (auto v = field_number(u, "from", "from", double(it.from), 0.01f, 0.0, 1.0, "%.2f")) put("from", *v);
                if (auto v = field_number(u, "to", "to", double(it.to), 0.01f, 0.0, 1.0, "%.2f")) put("to", *v);
                break;
            case TimelineTrackKind::Sound:
                if (auto v = field_text(u, "sound", "sound file", it.file)) put("sound", Json(*v));
                if (auto v = field_number(u, "volume", "volume", double(it.volume), 0.01f, 0.0, 4.0, "%.2f"))
                    put("volume", *v);
                if (auto v = field_text(u, "bus", "bus", it.bus)) put("bus", Json(*v));
                break;
            case TimelineTrackKind::Music:
                if (auto v = field_text(u, "music", "music file", it.file)) put("music", Json(*v));
                if (auto v = field_number(u, "volume", "volume", double(it.volume), 0.01f, 0.0, 4.0, "%.2f"))
                    put("volume", *v);
                if (auto v = field_number(u, "duration", "duration (s)", it.duration, 0.01f, 0.0, doc.duration, "%.3f"))
                    put("duration", *v);
                if (auto v = field_number(u, "fadeIn", "fade in (s)", it.fadeIn, 0.01f, 0.0, 60.0, "%.2f"))
                    put("fadeIn", *v);
                if (auto v = field_number(u, "fadeOut", "fade out (s)", it.fadeOut, 0.01f, 0.0, 60.0, "%.2f"))
                    put("fadeOut", *v);
                break;
            case TimelineTrackKind::Event:
                if (auto v = field_text(u, "name", "event name", it.name)) put("name", Json(*v));
                if (auto v = field_json(u, "data", "data (JSON)", it.data, problem)) put("data", *v);
                break;
            case TimelineTrackKind::Command:
                if (auto v = field_text(u, "command", "command", it.command)) put("command", Json(*v));
                if (auto v = field_json(u, "args", "args (JSON)", it.data, problem)) put("args", *v);
                break;
            case TimelineTrackKind::Animation:
                if (auto v = field_text(u, "clip", "clip", it.clip)) put("clip", Json(*v));
                if (auto v = field_text(u, "entity", "entity", it.entity)) put("entity", Json(*v));
                if (auto v = field_number(u, "speed", "speed", double(it.speed), 0.01f, 0.01, 16.0, "%.2f"))
                    put("speed", *v);
                if (auto v = field_bool(u, "loop", "loop", it.loop)) put("loop", Json(*v));
                break;
            default: break;
        }
        if (!problem.empty()) u.error = problem;
        if (!set.empty()) {
            if (timeline_edit("tl:item:" + set.begin().key() + ":" + u.path + ":" + std::to_string(u.track),
                              {{"timeline.set_item",
                                Json::object({{"path", u.path}, {"track", u.track}, {"item", u.item}, {"set", set}})}}))
                u.item = u.lastResult.value("item", u.item);
        }
        return;
    }
    // ---- keys of a property track
    if (tr.kind == TimelineTrackKind::Property && !u.keys.empty()) {
        if (u.keys.size() > 1) {
            ImGui::TextDisabled("%zu keys of '%s' selected: drag one to move them all, Delete removes them.",
                                u.keys.size(), tr.name.c_str());
            return;
        }
        const ClipKey* key = nullptr;
        for (const ClipKey& k : tr.property.keys)
            if (u.keys.count(tick_of(double(k.t)))) key = &k;
        if (!key) return;
        const ClipTrack& ct = tr.property;
        ImGui::TextDisabled("key at %.3f s of '%s' (%s.%s)", double(key->t), tr.name.c_str(), ct.component.c_str(),
                            ct.spelled.c_str());
        if (auto v = field_number(u, "t", "time (s)", double(key->t), 0.01f, 0.0, doc.duration, "%.3f")) {
            const double offset = round_t(*v - double(key->t));
            if (std::fabs(offset) > 1e-9 &&
                timeline_edit("tl:keytime:" + u.path + ":" + std::to_string(u.track),
                              {{"timeline.move_keys", Json::object({{"path", u.path},
                                                                    {"track", u.track},
                                                                    {"times", Json::array({round_t(double(key->t))})},
                                                                    {"offset", offset}})}}))
                u.keys = {tick_of(round_t(*v))};
        }
        Json kj = key_json(ct, *key, double(key->t));
        // the value: one box per channel (a stepping field takes JSON)
        if (!ct.stepped) {
            const int n = std::clamp(ct.channels, 1, 4);
            const std::string id = field_id(u, "value");
            label_column("value");
            float v[4] = {key->value[0], key->value[1], key->value[2], key->value[3]};
            if (u.editId == id)
                for (int k = 0; k < 4; ++k) v[k] = u.editF[std::size_t(k)];
            ImGui::SetNextItemWidth(220);
            const char* chan[4] = {"x", "y", "z", "w"};
            bool changed = false;
            if (n == 1) {
                changed = ImGui::DragFloat(("##" + id).c_str(), v, 0.01f, 0.0f, 0.0f, "%.3f");
            } else {
                changed =
                    ImGui::DragScalarN(("##" + id).c_str(), ImGuiDataType_Float, v, n, 0.01f, nullptr, nullptr, "%.3f");
            }
            (void)chan;
            if (changed) {
                u.editId = id;
                for (int k = 0; k < 4; ++k) u.editF[std::size_t(k)] = v[k];
            }
            at_track("tl:value");
            if (ImGui::IsItemDeactivatedAfterEdit() && u.editId == id) {
                u.editId.clear();
                auto r = [](float x) { return std::round(double(x) * 1e5) / 1e5; };
                if (n == 1)
                    kj["value"] = r(v[0]);
                else {
                    Json arr = Json::array();
                    for (int k = 0; k < n; ++k) arr.push_back(r(v[k]));
                    kj["value"] = arr;
                }
                (void)timeline_edit(
                    "tl:keyvalue:" + u.path + ":" + std::to_string(u.track),
                    {{"timeline.set_keys",
                      Json::object({{"path", u.path}, {"track", u.track}, {"keys", Json::array({kj})}})}});
            }
        } else if (auto j = field_json(u, "value", "value (JSON)", key->raw, problem)) {
            kj["value"] = *j;
            (void)timeline_edit("tl:keyvalue:" + u.path + ":" + std::to_string(u.track),
                                {{"timeline.set_keys",
                                  Json::object({{"path", u.path}, {"track", u.track}, {"keys", Json::array({kj})}})}});
        }
        if (!problem.empty()) u.error = problem;
        if (!ct.stepped) {
            label_column("interpolation");
            std::vector<std::string> names = {"linear", "step", "bezier"};
            for (const std::string& e : clip_ease_names()) names.push_back(e);
            const std::string current = key_interp_name(*key);
            ImGui::SetNextItemWidth(160);
            if (ImGui::BeginCombo("##tlinterp", current.c_str())) {
                for (const std::string& n : names)
                    if (ImGui::Selectable(n.c_str(), n == current)) {
                        Json k2 = kj;
                        k2["interp"] = n;
                        (void)timeline_edit(
                            "tl:interp:" + std::to_string(uiFrame_),
                            {{"timeline.set_keys",
                              Json::object({{"path", u.path}, {"track", u.track}, {"keys", Json::array({k2})}})}});
                    }
                ImGui::EndCombo();
            }
            at_track("tl:interp");
            ImGui::SetItemTooltip("How the value gets from this key to the next one");
        }
        return;
    }
    // ---- the track itself
    ImGui::TextDisabled("%s track '%s'", timeline_track_kind_name(tr.kind), tr.name.c_str());
    if (auto v = field_text(u, "trackname", "name", tr.name))
        (void)timeline_edit(
            "tl:rename:" + u.path + ":" + std::to_string(u.track),
            {{"timeline.set_track", Json::object({{"path", u.path}, {"track", u.track}, {"name", *v}})}});
    if (tr.kind == TimelineTrackKind::Property || tr.kind == TimelineTrackKind::Animation) {
        if (auto v = field_text(u, "trackentity", "entity", tr.entity))
            (void)timeline_edit(
                "tl:aim:" + u.path + ":" + std::to_string(u.track),
                {{"timeline.set_track", Json::object({{"path", u.path}, {"track", u.track}, {"entity", *v}})}});
        ImGui::TextDisabled("empty = the entity that has the Timeline");
    }
    if (tr.kind == TimelineTrackKind::Property)
        ImGui::TextDisabled("%s.%s, %zu keys", tr.property.component.c_str(), tr.property.spelled.c_str(),
                            tr.property.keys.size());
    else
        ImGui::TextDisabled("%zu items", tr.items.size());
    if (auto v = field_bool(u, "muted", "muted", tr.muted))
        (void)timeline_edit(
            "tl:mute:" + std::to_string(uiFrame_),
            {{"timeline.set_track", Json::object({{"path", u.path}, {"track", u.track}, {"muted", *v}})}});
}

// --------------------------------------------------------------------------------------------------------- overlay --
// The cards and fades at the playhead, over the viewport picture (sizes are fractions of the picture, like the game's).
void Editor::timeline_draw_overlay(ImDrawList* dl, ImVec2 imgMin, ImVec2 size) {
    TimelineUi& u = timeline_;
    u.overlayCards = u.overlayFades = 0;
    if (!showTimeline_ || !u.doc || !u.preview || play_ != PlayState::Edit || size.x <= 1 || size.y <= 1) return;
    const TimelineSample sample = sample_timeline(*u.doc, u.playhead);
    const ImVec2 imgMax(imgMin.x + size.x, imgMin.y + size.y);
    dl->PushClipRect(imgMin, imgMax, true);
    for (const TimelineFadeState& f : sample.fades) {
        dl->AddRectFilled(imgMin, imgMax, to_u32(f.color));
        ++u.overlayFades;
    }
    ImFont* font = ImGui::GetFont();
    for (const TimelineCardState& c : sample.cards) {
        if (c.track < 0 || std::size_t(c.track) >= u.doc->tracks.size()) continue;
        const TimelineTrack& tr = u.doc->tracks[std::size_t(c.track)];
        if (c.item < 0 || std::size_t(c.item) >= tr.items.size() || c.text.empty()) continue;
        const TimelineItem& it = tr.items[std::size_t(c.item)];
        const float px = std::clamp(it.style.size * size.y, 6.0f, 400.0f);
        const ImVec2 ts = font->CalcTextSizeA(px, 1e9f, 0.0f, c.text.c_str());
        float x = imgMin.x + it.position.x * size.x;
        const float y = imgMin.y + it.position.y * size.y - ts.y * 0.5f;
        if (it.style.align == TimelineAlign::Center) x -= ts.x * 0.5f;
        if (it.style.align == TimelineAlign::Right) x -= ts.x;
        const float a = float(c.alpha);
        if (it.style.background.a > 0.0f)
            dl->AddRectFilled(ImVec2(x - px * 0.3f, y - px * 0.15f),
                              ImVec2(x + ts.x + px * 0.3f, y + ts.y + px * 0.15f), to_u32(it.style.background, a));
        dl->AddText(font, px, ImVec2(x, y), to_u32(it.style.color, a), c.text.c_str());
        ++u.overlayCards;
    }
    dl->PopClipRect();
}

}  // namespace fa::editor
