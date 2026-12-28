// The editor's side of the Timeline panel (timeline_panel.cpp, docs/editor/EDITOR_ANIMATION.md): which cutscene is shown,
// the commands and undo entries of an edit, the preview in the scene and over the viewport, and what wakes an editor that
// draws on demand.
#include <algorithm>
#include <cmath>
#include <format>

#include "editor_internal.h"
#include "fa/core/strings.h"
#include "imgui.h"
#include "timeline_panel.h"

namespace fa::editor {

namespace {

// A file bigger than this is read and parsed away from the main thread.
constexpr std::int64_t kReadAsideBytes = 128 * 1024;

std::string normal_path(std::string p) {
    std::replace(p.begin(), p.end(), '\\', '/');
    while (p.starts_with("./")) p.erase(0, 2);
    return p;
}

ImU32 to_u32(const Color& c, float alphaScale = 1.0f) {
    return ImGui::ColorConvertFloat4ToU32(ImVec4(std::clamp(c.r, 0.0f, 1.0f), std::clamp(c.g, 0.0f, 1.0f),
                                                 std::clamp(c.b, 0.0f, 1.0f),
                                                 std::clamp(c.a * alphaScale, 0.0f, 1.0f)));
}

}  // namespace

TimelineUi::TimelineUi() : panel(std::make_unique<TimelinePanel>()) {}
TimelineUi::~TimelineUi() = default;
TimelineUi& TimelineUi::operator=(TimelineUi&&) noexcept = default;

// ------------------------------------------------------------------------------------------------------- which file --

bool Editor::open_timeline_document(const std::string& rel) {
    if (!engine_) return false;
    timeline_switch(rel, true);
    timeline_reload();
    showTimeline_ = true;
    open_panel("timeline");
    const bool reading = timeline_.loading.running() || timeline_.loading.ready();
    if (!timeline_.model.doc() && !reading)
        notify("Cannot open " + rel + " in the Timeline panel: " + timeline_.model.error, 2);
    return timeline_.model.doc() != nullptr || reading;
}

void Editor::timeline_switch(const std::string& rel, bool pinned) {
    TimelineUi& u = timeline_;
    timeline_unpose();
    timeline_stop_audio();
    u.loading.cancel();
    u.model.reset();
    u.model.path = normal_path(rel);
    u.pinned = pinned;
    u.reload = true;
    u.preview.playhead = 0.0;
    u.preview.playing = false;
    u.preview.active = false;
    u.preview.dirty = false;
    u.issues.clear();
    ++u.issuesRevision;
    u.checked = false;
    u.checkNote.clear();
    u.panel->opened();
    wake_in(0.0, "timeline");
}

// The file follows the selection: choosing an entity that has a Timeline (or a child of one) shows its file, unless a file
// was opened by hand and the selection did not change since.
void Editor::timeline_refresh_file() {
    TimelineUi& u = timeline_;
    if (!engine_) return;
    const std::string sel = selected_id();
    if (sel == u.seenSelection) return;
    u.seenSelection = sel;
    u.preview.dirty = u.preview.active;  // the tracks of "" follow the selection: pose the entity that is selected now
    World& w = world();
    for (Entity e = selected(); !e.is_null() && w.alive(e); e = w.parent(e)) {
        const Timeline* t = static_cast<const World&>(w).get<Timeline>(e);
        if (!t || t->path.empty()) continue;
        if (normal_path(t->path) != u.model.path) timeline_switch(t->path, false);
        return;
    }
}

void Editor::timeline_reload(bool now) {
    TimelineUi& u = timeline_;
    u.reload = false;
    u.checkedAt = time_;
    u.loading.cancel();  // a newer read takes its place
    if (u.model.path.empty()) return;
    // The document on screen, when there is nothing left to read about it: an unchanged file is then only looked at.
    const std::shared_ptr<const TimelineDoc> known = u.model.raw().is_null() ? nullptr : u.model.shared();
    if (!now && fs::file_size(u.model.path) > kReadAsideBytes) {
        u.loadingPath = u.model.path;
        u.loading.start("timeline",
                        [path = u.model.path, known](const std::atomic<bool>&) { return read_cutscene(path, known); });
        return;
    }
    // load_timeline keeps what it read while the file does not change: the same document is not read twice.
    if (const auto loaded = load_timeline(u.model.path); loaded.ok() && *loaded == u.model.shared() && u.model.doc())
        return;
    timeline_take(read_cutscene(u.model.path));
}

void Editor::timeline_take(CutsceneFile file) {
    TimelineUi& u = timeline_;
    if (!u.model.take(std::move(file))) return;
    if (u.preview.posed) u.preview.dirty = true;
    if (u.model.doc()) u.preview.playhead = std::clamp(u.preview.playhead, 0.0, u.model.doc()->duration);
    wake_in(0.0, "timeline");
}

Entity Editor::timeline_root() {
    if (!engine_) return kNullEntity;
    World& w = world();
    const std::string want = normal_path(timeline_.model.path);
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

bool Editor::timeline_loops() {
    const Entity root = timeline_root();
    const Timeline* t = root.is_null() ? nullptr : static_cast<const World&>(world()).get<Timeline>(root);
    return t ? t->loop : timeline_.preview.loopWhenFree;
}

// ----------------------------------------------------------------------------------------------------------- edits --

bool Editor::timeline_edit(const std::string& key, const std::vector<ModelCall>& calls, std::string* error) {
    TimelineUi& u = timeline_;
    auto fail = [&](const std::string& message) {
        u.model.error = message;
        if (error) *error = message;
        wake_in(0.0, "timeline");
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
        // The first call's undo holds the file as it was before the whole edit.
        if (undoArgs.is_null() && r.result.is_object() && r.result.contains("undo") &&
            r.result["undo"].contains("args"))
            undoArgs = r.result["undo"]["args"];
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
        lastEditKind_ = UndoEntry::Kind::Special;  // neither a snapshot nor a command edit merges into it
        u.preview.dirty = u.preview.posed;
        timeline_reload(true);  // the next edit is made of what this one wrote
    }
    if (!problem.empty()) return fail(problem);
    u.model.error.clear();
    wake_in(0.0, "timeline");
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
    if (!path.empty() && normal_path(path) != timeline_.model.path) timeline_switch(path, true);  // show what changed
    timeline_.preview.dirty = timeline_.preview.posed;
    timeline_reload(true);
    project_files_changed();
}

void Editor::timeline_create(const std::string& rel, double seconds) {
    if (!timeline_edit("tl:new:" + std::to_string(uiFrame_),
                       {{"timeline.create", Json::object({{"path", rel}, {"duration", clip_round_time(seconds)}})}},
                       nullptr))
        return;
    project_files_changed();
    timeline_switch(rel, true);
    timeline_reload();
}

// ----------------------------------------------------------------------------------------------------- the preview --

void Editor::timeline_set_playhead(double t) {
    const TimelineDoc* doc = timeline_.model.doc();
    if (timeline_.preview.seek(t, doc ? doc->duration : 0.0)) timeline_stop_audio();
    wake_in(0.0, "timeline");
}

void Editor::timeline_toggle_play() {
    CutscenePreview& p = timeline_.preview;
    const TimelineDoc* doc = timeline_.model.doc();
    if (!doc || play_ != PlayState::Edit) return;
    if (!p.playing && p.playhead >= doc->duration - 1e-6) timeline_set_playhead(0);
    p.playing = !p.playing;
    p.active = true;
    p.dirty = true;
    wake_in(0.0, "timeline");
}

void Editor::timeline_stop() {
    CutscenePreview& p = timeline_.preview;
    p.playing = false;
    p.active = false;
    p.playhead = 0.0;
    timeline_unpose();
    wake_in(0.0, "timeline");
}

void Editor::timeline_pose() {
    if (!engine_ || play_ != PlayState::Edit || !timeline_.model.doc()) {
        timeline_.preview.dirty = false;
        return;
    }
    timeline_.preview.pose(world(), timeline_root(), *timeline_.model.doc());
    scenePicture_.touch();  // the preview writes the components themselves: no revision moves
}

void Editor::timeline_unpose() {
    if (timeline_.preview.unpose(engine_ ? &world() : nullptr)) scenePicture_.touch();
}

void Editor::timeline_stop_audio(bool letSoundsFinish) {
    timeline_.preview.stop_sound(engine_ ? &engine_->audio() : nullptr, letSoundsFinish);
}

void Editor::timeline_close() {
    timeline_stop_audio();
    timeline_.preview.playing = false;
    timeline_.preview.active = false;
    timeline_unpose();
}

// ------------------------------------------------------------------------------------------------------------ check --

void Editor::timeline_run_check() {
    TimelineUi& u = timeline_;
    u.issues.clear();
    ++u.issuesRevision;
    u.checked = true;
    u.checkNote.clear();
    wake_in(0.0, "timeline");
    if (!engine_ || u.model.path.empty()) return;
    Json args = Json::object({{"path", u.model.path}});
    if (const Entity root = timeline_root(); !root.is_null())
        args["root"] = world().id_of(root);  // the entity the panel reads
    const CommandResult r = engine_->commands().call("timeline.check", args);
    if (!r.ok) {
        u.checkNote = "timeline.check failed: " + command_error_text(r.error);
        return;
    }
    u.issues = cutscene_issues(r.result);
    if (r.result.contains("entities") && r.result["entities"].is_object() &&
        !r.result["entities"].value("checked", false))
        u.checkNote =
            "The entities were not checked: " + r.result["entities"].value("reason", std::string("no scene")) + ".";
    else if (u.issues.empty())
        u.checkNote = "No problems found.";
}

void Editor::timeline_select_issue(const CutsceneIssue& issue) {
    CutsceneModel& m = timeline_.model;
    const TimelineDoc* doc = m.doc();
    if (!doc || issue.track < 0 || std::size_t(issue.track) >= doc->tracks.size()) return;
    const TimelineTrack& tr = doc->tracks[std::size_t(issue.track)];
    m.select_track(issue.track);
    if (issue.item >= 0 && std::size_t(issue.item) < tr.items.size())
        m.select_clip(CutsceneModel::item_id(issue.track, issue.item));
    if (issue.key >= 0 && std::size_t(issue.key) < tr.property.keys.size())
        m.select_clip(CutsceneModel::key_id(issue.track, double(tr.property.keys[std::size_t(issue.key)].t)));
    timeline_.panel->show_tab("inspector");
    wake_in(0.0, "timeline");
}

// ------------------------------------------------------------------------------------------------------------ panel --

CutsceneHost Editor::timeline_host() {
    TimelineUi& u = timeline_;
    CutsceneHost host;
    host.model = &u.model;
    host.hasProject = engine_ != nullptr;
    host.canEdit = play_ == PlayState::Edit;
    host.files = &u.files;
    host.filesRevision = u.filesRevision;
    host.playhead = u.preview.playhead;
    host.playing = u.preview.playing;
    host.loop = engine_ ? timeline_loops() : true;
    host.audioNote = u.preview.sound.note;
    host.issues = &u.issues;
    host.issuesRevision = u.issuesRevision;
    host.checkNote = u.checkNote;
    host.open = [this](const std::string& rel) { open_timeline_document(rel); };
    host.create = [this](const std::string& rel, double seconds) { timeline_create(rel, seconds); };
    host.edit = [this](const std::string& key, const std::vector<ModelCall>& calls) {
        return timeline_edit(key, calls, nullptr);
    };
    host.seek = [this](double t) { timeline_set_playhead(t); };
    host.togglePlay = [this] { timeline_toggle_play(); };
    host.stop = [this] { timeline_stop(); };
    host.check = [this] { timeline_run_check(); };
    host.setLoop = [this](bool loop) {
        const Entity root = timeline_root();
        if (!root.is_null() && static_cast<const World&>(world()).get<Timeline>(root))
            (void)edit_command("tl:loop:" + std::to_string(uiFrame_), "scene.set_component",
                               field_edit_args(world().id_of(root), "Timeline", "loop", Json(loop), false));
        else
            timeline_.preview.loopWhenFree = loop;
        wake_in(0.0, "timeline");
    };
    host.showIssue = [this](const CutsceneIssue& issue) { timeline_select_issue(issue); };
    host.liveValue = [this](const std::string& entity, const std::string& component,
                            const std::string& field) -> std::optional<Json> {
        const Result<Entity> e = resolve_timeline_entity(world(), timeline_root(), entity);
        if (!e.ok()) return std::nullopt;
        return live_value(world(), *e, component, field);
    };
    host.notify = [this](const std::string& text, int level) { notify(text, level); };
    return host;
}

void Editor::declare_timeline_panel() {
    TimelineUi& u = timeline_;
    toolui::Ui& ui = shell_->ui();
    if (engine_) {
        if (!projBrowser_.scanned || projBrowser_.stale) projBrowser_.wanted = true;
        if (u.filesRevision != projBrowser_.revision + 1) {
            u.filesRevision = projBrowser_.revision + 1;
            u.files.clear();
            for (const BrowserFile& f : projBrowser_.listing.files)
                if (to_lower(f.path).ends_with(".timeline.json")) u.files.push_back(f.path);
            std::sort(u.files.begin(), u.files.end());
        }
    }
    if (shell_->take_keys("timeline") && !ui.focus().starts_with(ui.child_id(""))) u.panel->focus_tracks();
    u.panel->declare(ui, timeline_host());
}

// Once a frame, whether or not the panel is in front.
void Editor::update_timeline_panel() {
    TimelineUi& u = timeline_;
    if (!showTimeline_ || !shell_ || !engine_) return;  // closed: panel_closed() ends the preview
    if (u.loading.ready()) {
        CutsceneFile file = u.loading.take();
        if (u.loadingPath == u.model.path) timeline_take(std::move(file));
    }
    CutscenePreview& p = u.preview;
    if (!shell_->shown("timeline")) {
        // Behind another tab: nothing here advances, so the preview must not go on (music loops).
        if (p.posed || p.active || p.playing || p.sound.running) timeline_close();
        return;
    }
    if (play_ != PlayState::Edit) {
        timeline_unpose();
        timeline_stop_audio();
        return;
    }
    timeline_refresh_file();
    if (u.reload || (!u.loading.running() && files_due(u.checkedAt, u.seen, 0.5))) timeline_reload();

    // The preview plays by moving the playhead; nothing runs in the engine (the sounds and music go through the mixer).
    bool endedNow = false;  // the end was reached: the sounds it started finish, the music stops
    const TimelineDoc* doc = u.model.doc();
    if (p.playing && doc) {
        wake_in(0.0, "timeline");
        const double before = p.playhead;
        const double dt = double(ImGui::GetIO().DeltaTime);
        const bool loops = timeline_loops();
        double t = before + dt;
        if (t >= doc->duration) {
            if (loops && doc->duration > 0.0) {
                t = std::fmod(t, doc->duration);
            } else {
                t = doc->duration;
                p.playing = false;
                endedNow = true;
            }
        }
        p.step_sound(engine_->audio(), *doc, before, dt, loops);
        p.active = true;
        p.playhead = clip_round_time(t);
        p.dirty = true;
    }
    if (!p.playing && p.sound.running) timeline_stop_audio(endedNow);  // paused, stopped or ended: silence
    if (p.active && doc && (p.dirty || !p.posed || p.posedGeneration != world().scene_generation())) timeline_pose();
}

// The names the autotest (and an agent) clicks by: the controls the panel declared, the items of its open lists and
// menus, and the points of the canvas where the ruler, the keys and the items are.
void Editor::track_timeline() {
    if (!at_recording() || !shell_ || !showTimeline_ || shell_->stage()) return;
    toolui::Ui& ui = shell_->ui();
    const TimelinePanel& panel = *timeline_.panel;
    for (const auto& [name, node] : panel.nodes())
        if (ui.find(node)) at_track_node(name, node);
    for (const auto& [prefix, list] : panel.lists()) {
        const toolui::Node* rows = ui.find(list + "/rows");
        if (!rows) continue;
        std::vector<std::pair<std::string, std::string>> found;
        for (toolui::NodeIndex i = rows->firstChild; i != toolui::kNoNode; i = ui.nodes()[i].nextSibling) {
            const std::string_view id = ui.nodes()[i].id;
            const std::size_t at = id.rfind("/o:");
            if (at != std::string_view::npos) found.emplace_back(prefix + std::string(id.substr(at + 3)), id);
        }
        for (const auto& [name, node] : found) at_track_node(name, node);
    }
    at_track_menu(panel.menu());

    const toolui::Node* tracks = ui.find(panel.tracks_id());
    const CutsceneModel& m = timeline_.model;
    const TimelineDoc* doc = m.doc();
    if (!tracks || !doc) return;
    const Rect area = tracks->rect;
    const float scale = ui.scale();
    const float left = area.x + 200.0f * scale;  // the names column
    int recorded = 0;
    const auto put = [&](const std::string& name, Vec2 px) {
        const Vec2 at{px.x / dpi_, px.y / dpi_};
        const bool shown = px.x >= left && px.x < area.x + area.w && px.y >= area.y && px.y < area.y + area.h &&
                           px.x >= tracks->clip.x && px.y >= tracks->clip.y && px.x < tracks->clip.x + tracks->clip.w &&
                           px.y < tracks->clip.y + tracks->clip.h;
        atWidgets_[name] = at;
        atWidgetFrame_[name] = uiFrame_;
        atWidgetEnabled_[name] = tracks->enabled;
        atWidgetShown_[name] = shown;
        agent_record(name, Vec2{at.x - 4, at.y - 4}, Vec2{at.x + 4, at.y + 4}, tracks->enabled, shown);
        ++recorded;
    };
    if (const auto ruler = panel.time_px(ui, 0.0, -1)) put("tl:ruler", Vec2{(left + area.x + area.w) * 0.5f, ruler->y});
    for (std::size_t r = 0; r < m.rows().size() && recorded < 400; ++r) {
        const int i = m.rows()[r].track;
        if (i < 0 || std::size_t(i) >= doc->tracks.size()) continue;
        const TimelineTrack& tr = doc->tracks[std::size_t(i)];
        const auto at = [&](double t) { return panel.time_px(ui, t, int(r)); };
        const auto first = at(0.0);
        if (!first || first->y < area.y || first->y >= area.y + area.h) continue;  // not in view
        if (tr.kind == TimelineTrackKind::Property) {
            for (const ClipKey& k : tr.property.keys) {
                if (recorded >= 400) break;
                if (const auto px = at(double(k.t)); px && px->x >= left && px->x < area.x + area.w)
                    put(std::format("tl:key:{}:{}", i, std::llround(double(k.t) * 1e4)), *px);
            }
            continue;
        }
        for (std::size_t n = 0; n < tr.items.size() && recorded < 400; ++n) {
            const auto a = at(tr.items[n].at);
            const auto b = at(cutscene_item_end(*doc, tr.kind, tr.items[n]));
            if (!a || !b || b->x < left || a->x >= area.x + area.w) continue;
            if (cutscene_has_length(tr.kind)) {
                put(std::format("tl:item:{}:{}", i, n), Vec2{a->x + 6.0f * scale, a->y});
                put(std::format("tl:itemend:{}:{}", i, n), Vec2{b->x - 2.0f * scale, b->y});
            } else {
                put(std::format("tl:item:{}:{}", i, n), *a);
            }
        }
    }
}

// ----------------------------------------------------------------------------------------------- over the viewport --

void Editor::timeline_draw_overlay(ImDrawList* dl, ImVec2 imgMin, ImVec2 size) {
    TimelineUi& u = timeline_;
    CutscenePreview& p = u.preview;
    p.overlayCards = p.overlayFades = 0;
    const TimelineDoc* doc = u.model.doc();
    if (!showTimeline_ || !doc || !p.active || play_ != PlayState::Edit || size.x <= 1 || size.y <= 1) return;
    const TimelineSample sample = sample_timeline(*doc, p.playhead);
    const ImVec2 imgMax(imgMin.x + size.x, imgMin.y + size.y);
    dl->PushClipRect(imgMin, imgMax, true);
    for (const TimelineFadeState& f : sample.fades) {
        dl->AddRectFilled(imgMin, imgMax, to_u32(f.color));
        ++p.overlayFades;
    }
    ImFont* font = ImGui::GetFont();
    for (const TimelineCardState& c : sample.cards) {
        if (c.track < 0 || std::size_t(c.track) >= doc->tracks.size()) continue;
        const TimelineTrack& tr = doc->tracks[std::size_t(c.track)];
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
        ++p.overlayCards;
    }
    dl->PopClipRect();
}

}  // namespace fa::editor
