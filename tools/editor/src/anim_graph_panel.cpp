// The "Graph" tab of the Animation panel: the diagram of an animation graph, the inspector of what is selected on it, what
// the running game is doing with it and what anim.check says about it (docs/editor/EDITOR_ANIMATION_GRAPH.md). The logic is
// in anim_graph_model.cpp; every edit here is one call of it and one undo step.
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstring>
#include <format>
#include <set>

#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/scene/anim_blend.h"
#include "fa/scene/anim_clip.h"
#include "fa/scene/anim_graph.h"
#include "fa/scene/anim_layers.h"
#include "fa/scene/components.h"
#include "fa/scene/skeleton.h"
#include "imgui_internal.h"
#include "imgui_stdlib.h"

namespace fa::editor {
namespace {

constexpr int kMaxAutoCheckStates = 64;  // a bigger graph is checked when asked (anim.check samples its blends)
constexpr int kMaxListedFiles = 500;

const Json& get(const Json& j, const char* key) {
    static const Json none;
    if (!j.is_object()) return none;
    const auto it = j.find(key);
    return it == j.end() ? none : *it;
}
std::string text(const Json& j, const char* key) {
    const Json& v = get(j, key);
    return v.is_string() ? v.get<std::string>() : std::string();
}
float number(const Json& j, const char* key, float otherwise) {
    const Json& v = get(j, key);
    if (!v.is_number()) return otherwise;
    const double d = v.get<double>();
    return std::isfinite(d) ? float(std::clamp(d, -1.0e9, 1.0e9)) : otherwise;
}
bool flag(const Json& j, const char* key, bool otherwise = false) {
    const Json& v = get(j, key);
    return v.is_boolean() ? v.get<bool>() : otherwise;
}
double rounded(float v) { return std::round(double(v) * 1000.0) / 1000.0; }

void tip(const char* what) { ImGui::SetItemTooltip("%s", what); }

// A number that is written when the drag or the typing ends, so that it is one edit.
bool commit_float(const char* label, float current, float& out, float speed = 0.01f, float lo = 0.0f, float hi = 0.0f) {
    ImGuiStorage* store = ImGui::GetStateStorage();
    const ImGuiID id = ImGui::GetID(label);
    float* v = store->GetFloatRef(id, current);
    if (ImGui::GetActiveID() != id && ImGui::GetActiveID() != ImGui::GetID("##temp_input")) *v = current;
    ImGui::DragFloat(label, v, speed, lo, hi, "%.3g");
    if (!ImGui::IsItemDeactivatedAfterEdit()) return false;
    out = *v;
    return out != current;
}

// A text that is written on Enter or when the box is left.
bool commit_text(const char* label, std::string& buffer, const std::string& current, const char* hint = "") {
    ImGui::InputTextWithHint(label, hint, &buffer);
    return ImGui::IsItemDeactivatedAfterEdit() && buffer != current;
}

std::string join(const Json& list) {
    std::string out;
    if (list.is_array())
        for (const Json& v : list)
            if (v.is_string()) out += (out.empty() ? "" : ", ") + v.get<std::string>();
    return out;
}
Json split_list(const std::string& s) {
    Json out = Json::array();
    std::size_t from = 0;
    while (from <= s.size()) {
        std::size_t to = s.find(',', from);
        if (to == std::string::npos) to = s.size();
        std::string word = s.substr(from, to - from);
        while (!word.empty() && word.front() == ' ') word.erase(word.begin());
        while (!word.empty() && word.back() == ' ') word.pop_back();
        if (!word.empty()) out.push_back(word);
        from = to + 1;
    }
    return out;
}

void collect_states(const Json& states, int depth, int& count, std::set<std::string>& clips) {
    if (!states.is_object() || depth > 16) return;
    for (const Json& s : states) {
        ++count;
        if (const std::string c = text(s, "clip"); !c.empty()) clips.insert(c);
        for (const Json& p : get(get(s, "blend"), "points"))
            if (const std::string c = text(p, "clip"); !c.empty()) clips.insert(c);
        collect_states(get(s, "states"), depth + 1, count, clips);
    }
}

// What makes a transition the one it is: where from, where to and when.
std::string transition_key(const Json& t) {
    return Json::array(
               {get(t, "from"), get(t, "onExit"), get(t, "to"), get(t, "when"), get(t, "onFinish"), get(t, "exitTime")})
        .dump(-1, ' ', false, Json::error_handler_t::replace);
}

// What animator.get answers from for an Animator's inline fields: those, and the graph file under them.
std::string inline_stamp(World& w, const std::string& id, const std::string& projectDir) {
    const Animator* a = w.get<Animator>(w.find_by_id(id));
    if (!a) return "none";
    std::string out = Json::array({a->graph, a->params, a->states, a->transitions, a->layers, a->state})
                          .dump(-1, ' ', false, Json::error_handler_t::replace);
    if (!a->graph.empty()) {
        const std::filesystem::path file = fs::path_from_utf8(projectDir) / fs::path_from_utf8(a->graph);
        std::error_code ec;
        const auto time = std::filesystem::last_write_time(file, ec);
        if (!ec) out += " " + std::to_string(static_cast<long long>(time.time_since_epoch().count()));
        const std::uintmax_t size = std::filesystem::file_size(file, ec);
        if (!ec) out += " " + std::to_string(size);
    }
    return out;
}

// The names a condition reads on their own: what a script can raise with animator.trigger.
void collect_names(const AnimCondition& c, std::set<std::string>& out) {
    for (const AnimCondition::Node& n : c.nodes)
        if (n.kind == AnimCondition::Kind::Term && !n.lhs.constant && !n.lhs.text.empty()) out.insert(n.lhs.text);
}
void collect_triggers(const Json& level, int depth, std::set<std::string>& out) {
    if (depth > 16) return;
    for (const Json& t : get(level, "transitions"))
        if (const std::string when = text(t, "when"); !when.empty()) collect_names(*compile_anim_condition(when), out);
    for (const Json& s : get(level, "states"))
        if (get(s, "states").is_object()) collect_triggers(s, depth + 1, out);
}

std::vector<std::string> project_files(const std::string& projectDir, std::initializer_list<const char*> endings) {
    namespace stdfs = std::filesystem;
    std::vector<std::string> out;
    const stdfs::path root = fs::path_from_utf8(projectDir);
    std::error_code ec;
    int visited = 0;
    for (stdfs::recursive_directory_iterator it(root, stdfs::directory_options::skip_permission_denied, ec), end;
         !ec && it != end && ++visited < 20000 && int(out.size()) < kMaxListedFiles; it.increment(ec)) {
        const std::string name = fs::path_to_utf8(it->path().filename());
        if (it->is_directory(ec)) {
            if (name.starts_with(".") || name == "build" || name == "node_modules") it.disable_recursion_pending();
            continue;
        }
        for (const char* ending : endings)
            if (name.ends_with(ending)) {
                out.push_back(fs::path_to_utf8(it->path().lexically_relative(root)));
                break;
            }
    }
    std::sort(out.begin(), out.end());
    return out;
}

ImU32 node_fill(AnimNodeKind kind) {
    switch (kind) {
        case AnimNodeKind::Blend: return IM_COL32(52, 82, 74, 255);
        case AnimNodeKind::Machine: return IM_COL32(58, 66, 104, 255);
        case AnimNodeKind::Entry: return IM_COL32(48, 100, 60, 255);
        case AnimNodeKind::Any: return IM_COL32(100, 80, 46, 255);
        case AnimNodeKind::Exit: return IM_COL32(110, 56, 56, 255);
        default: return IM_COL32(64, 68, 76, 255);
    }
}
constexpr ImU32 kNodeText = IM_COL32(236, 238, 242, 255), kNodeDim = IM_COL32(180, 186, 198, 255);
constexpr ImU32 kSelected = IM_COL32(90, 170, 255, 255), kActive = IM_COL32(255, 196, 60, 255);
constexpr ImU32 kError = IM_COL32(235, 80, 70, 255), kWarning = IM_COL32(240, 185, 50, 255);

}  // namespace

// --------------------------------------------------------------------------------------------------------- the document --
void AnimGraphPanel::prepare_window() {
    if (!floatNext || !shown) return;
    floatNext = false;
    ImGuiWindow* w = ImGui::FindWindowByName("Animation");
    if (w && w->DockId == 0 && w->Size.y >= 520.0f) return;  // already floating and large
    const ImVec2 size = fit_work_area(ImVec2(1180, 760));
    ImGui::SetNextWindowDockID(0, ImGuiCond_Always);
    ImGui::SetNextWindowPos(ImVec2(ImGui::GetMainViewport()->WorkPos.x + 40, ImGui::GetMainViewport()->WorkPos.y + 20),
                            ImGuiCond_Always);
    ImGui::SetNextWindowSize(size, ImGuiCond_Always);
}

AnimGraphModel& AnimGraphPanel::ensure_model() {
    if (model_ && model_->project_dir() != ed_.projectDir_) {  // another project was opened
        model_.reset();
        liveEntity_.clear();
        status_.clear();
        forget_selection();
        findings_ = Json::array();
        live_ = Json();
        clips_ = Json::array();
        clipFiles_ = Json::object();
        checked_ = checkWanted_ = false;
        skeleton_.reset();
        skeletonPath_.clear();
        graphFiles_.clear();
        rigFiles_.clear();
        additive_.clear();
        editKey_.clear();
    }
    if (!model_) {
        model_ = std::make_unique<AnimGraphModel>(ed_.projectDir_, [this](const std::string& name, const Json& args) {
            CommandResult r = ed_.engine_->commands().call(name, args);
            ed_.after_command(name, args, r);
            return r;
        });
    }
    return *model_;
}

bool AnimGraphPanel::open(const std::string& graph, const std::string& entity, const std::string& live) {
    if (!ed_.engine_) return false;
    AnimGraphModel& m = ensure_model();
    const bool same = m.is_open() && m.graph() == graph && m.entity() == entity;
    liveEntity_ = live.empty() ? entity : live;
    forget_selection();
    findings_ = Json::array();
    checked_ = false;
    marks_.clear();
    edgeMarks_.clear();
    live_ = Json();
    scrubResult_ = Json();
    scrubState_.clear();
    status_.clear();
    editKey_.clear();
    const bool ok = m.open(graph, entity);
    if (!same) fitNext_ = true;
    shown = true;
    floatNext = true;
    ed_.showAnimation_ = true;
    ed_.focus_window("Animation");
    remember_file();
    polledAt_ = -100.0;
    checkWanted_ = ok;
    checkAt_ = ed_.time_ + 0.2;
    refresh_context();
    if (!ok) ed_.notify("Cannot open " + (graph.empty() ? "the Animator's graph" : graph) + ": " + m.error(), 2);
    return ok;
}

std::string AnimGraphPanel::blocked() const {
    if (!model_ || !model_->loaded()) return "No graph is open.";
    if (ed_.play_ != PlayState::Edit) return "The game is running: stop it to edit the graph.";
    if (readOnly_ && !model_->graph().empty()) return "The file is read-only.";
    return {};
}

void AnimGraphPanel::mark_scene(const Json& restoreArgs) {
    for (const Json& e : get(restoreArgs, "entities")) {
        ed_.dirty_ = true;
        ed_.note_cells_edit(text(e, "entity"));
    }
}

bool AnimGraphPanel::commit(const AnimGraphEdit& edit) {
    mark_scene(edit.undo);  // (a refused edit has one only when what it wrote could not be taken back)
    if (!edit.ok) {
        status_ = edit.error;
        ed_.notify(edit.error, 2);
        // The next look at the file must not replace the error, so what somebody wrote meanwhile is read now.
        if (file_changed()) model_->reload();
        remember_file();
        drop_stale_selection();
        return false;
    }
    status_.clear();
    if (!edit.warnings.empty()) {
        for (std::size_t i = 0; i < edit.warnings.size() && i < 5; ++i)
            status_ += (i ? "\nWarning: " : "Warning: ") + edit.warnings[i];
        const std::size_t more = edit.warnings.size() - 1;
        ed_.notify(edit.warnings.front() + (more ? std::format(" (and {} more)", more) : std::string()), 1);
    }
    if (!edit.undo.is_null()) {
        ed_.undo_.push_back(Json::object({{"$animgraph", edit.undo}}));
        ed_.redo_.clear();
        ed_.lastEditKey_.clear();
        after_change();
    }
    return true;
}

void AnimGraphPanel::after_change() {
    remember_file();  // our own write is not a change to read again
    checkWanted_ = true;
    checkAt_ = ed_.time_ + 0.5;
    ed_.project_files_changed();
}

void AnimGraphPanel::apply_undo(const Json& entry, bool forward) {
    AnimGraphModel& m = ensure_model();
    const AnimGraphEdit e = m.restore(entry["$animgraph"]);
    if (!e.ok) {
        // The step is gone from the history (kept, it would block every older one): say so.
        status_ = std::string("Could not ") + (forward ? "redo" : "undo") +
                  " a graph edit, so that step was dropped: " + e.error;
        ed_.notify(status_, 2);
        remember_file();  // the model has just read it again
        drop_stale_selection();
        return;
    }
    mark_scene(entry["$animgraph"]);
    if (!e.undo.is_null()) (forward ? ed_.undo_ : ed_.redo_).push_back(Json::object({{"$animgraph", e.undo}}));
    drop_stale_selection();
    after_change();
}

// Stamped as soon as the panel has read the file, so that a write from outside right after is still seen as one.
void AnimGraphPanel::remember_file() {
    fileKnown_ = false;
    entityStamp_.clear();
    file_changed();
}

bool AnimGraphPanel::file_changed() {
    if (model_->graph().empty()) return false;
    namespace stdfs = std::filesystem;
    const stdfs::path file = fs::path_from_utf8(ed_.projectDir_) / fs::path_from_utf8(model_->graph());
    std::error_code ec;
    const auto time = stdfs::last_write_time(file, ec);
    std::uintmax_t size = 0;
    if (!ec) size = stdfs::file_size(file, ec);
    const bool there = !ec;
    const bool changed = fileKnown_ && (there != fileThere_ || (there && (time != fileTime_ || size != fileSize_)));
    fileKnown_ = true;
    fileThere_ = there;
    fileTime_ = there ? time : stdfs::file_time_type{};
    fileSize_ = there ? size : 0;
    readOnly_ = false;
    if (there) {
        const stdfs::perms perms = stdfs::status(file, ec).permissions();
        readOnly_ = !ec && (perms & stdfs::perms::owner_write) == stdfs::perms::none;
    }
    return changed;
}

void AnimGraphPanel::poll_file() {
    AnimGraphModel& m = *model_;
    if (!ed_.files_due(polledAt_, seen_, 0.5)) return;
    if (!m.graph().empty()) {
        if (file_changed()) {
            m.reload();
            drop_stale_selection();
            status_ = fileThere_ ? std::string("The file changed on disk: read again.")
                                 : "The file is gone: " + m.graph() + " was deleted or renamed.";
            checkWanted_ = true;
            checkAt_ = ed_.time_ + 0.5;
        }
    } else if (!ImGui::GetIO().WantTextInput && ed_.play_ == PlayState::Edit) {
        // An Animator's inline fields: the Inspector or a tool may have changed them.
        readOnly_ = false;
        // animator.get judges the whole machine: ask only when what it reads is not what it was.
        std::string stamp = inline_stamp(ed_.world(), m.entity(), ed_.projectDir_);
        if (stamp == entityStamp_) return;
        entityStamp_ = std::move(stamp);
        const CommandResult r = ed_.engine_->commands().call("animator.get", Json::object({{"entity", m.entity()}}));
        if (!r.ok || text(r.result, "revision") != m.revision()) {
            m.reload();
            drop_stale_selection();
        }
    }
}

std::string AnimGraphPanel::live_entity() const {
    World& w = ed_.world();
    auto uses = [&](Entity e) {
        const Animator* a = e.is_null() ? nullptr : w.get<Animator>(e);
        return a && (model_->graph().empty() || a->graph == model_->graph());
    };
    if (!model_->entity().empty()) return uses(w.find_by_id(model_->entity())) ? model_->entity() : std::string();
    if (!liveEntity_.empty() && uses(w.find_by_id(liveEntity_))) return liveEntity_;
    if (const Entity sel = ed_.selected(); uses(sel)) return w.id_of(sel);
    std::string first;
    w.each<Animator>([&](Entity e, Animator& a) {
        if (first.empty() && a.graph == model_->graph()) first = w.id_of(e);
    });
    return first;
}

void AnimGraphPanel::poll_live() {
    if (ed_.play_ == PlayState::Edit) {
        live_ = Json();
        return;
    }
    const std::string id = live_entity();
    if (id.empty()) {
        live_ = Json();
        return;
    }
    const CommandResult r = ed_.engine_->commands().call("animator.state", Json::object({{"entity", id}}));
    live_ = r.ok ? r.result : Json::object({{"problem", command_error_text(r.error)}});
    if (live_.is_object()) live_["entity"] = id;
}

void AnimGraphPanel::refresh_context() {
    clips_ = Json::array();
    clipFiles_ = Json::object();
    inlineNote_.clear();
    additive_.clear();
    if (!model_ || !model_->is_open()) return;
    const std::string id = live_entity();
    if (id.empty()) return;
    World& w = ed_.world();
    const Entity e = w.find_by_id(id);
    const Animator* a = w.get<Animator>(e);
    if (!a) return;
    clipFiles_ = a->clips;
    const std::string name = w.info(e).name;
    if (model_->entity().empty()) {
        if (!a->states.empty() || !a->transitions.empty() || !a->params.empty() || !a->layers.empty())
            inlineNote_ = "'" + name + "' also has inline fields, which add to this file or replace it by name.";
    } else if (!a->graph.empty()) {
        inlineNote_ = "'" + name + "' uses " + a->graph + ": these are its inline fields on top of that file.";
    }
    const CommandResult r = ed_.engine_->commands().call("animator.get", Json::object({{"entity", id}}));
    if (r.ok && get(r.result, "clips").is_array()) clips_ = get(r.result, "clips");
}

std::vector<std::string> AnimGraphPanel::param_names(bool numbersOnly) const {
    std::vector<std::string> out;
    const Json& params = get(model_->doc(), "params");
    if (params.is_object())
        for (auto it = params.begin(); it != params.end(); ++it)
            if (!numbersOnly || it->is_number()) out.push_back(it.key());
    return out;
}

std::vector<std::string> AnimGraphPanel::clip_names() const {
    std::set<std::string> names;
    for (const Json& c : clips_)
        if (c.is_string()) names.insert(c.get<std::string>());
    if (clipFiles_.is_object())
        for (auto it = clipFiles_.begin(); it != clipFiles_.end(); ++it) names.insert(it.key());
    int count = 0;
    collect_states(get(model_->doc(), "states"), 0, count, names);
    return {names.begin(), names.end()};
}

const std::string& AnimGraphPanel::clip_file(const std::string& clip) const {
    static const std::string none;
    const Json& f = get(clipFiles_, clip.c_str());
    return f.is_string() ? f.get_ref<const std::string&>() : none;
}

bool AnimGraphPanel::clip_additive(const std::string& clip) {
    const std::string file = clip_file(clip);
    if (file.empty()) return false;
    if (const auto it = additive_.find(file); it != additive_.end()) return it->second;
    bool is = false;
    if (auto safe = fs::normalize_checked(file); safe.ok())
        if (auto body = fs::read_text(*safe); body.ok()) {
            const Json j = Json::parse(*body, nullptr, false);
            is = j.is_object() && j.contains("additive");
        }
    additive_[file] = is;
    return is;
}

// ------------------------------------------------------------------------------------------------------------ selection --
void AnimGraphPanel::forget_selection() {
    selected_.clear();
    transition_ = -1;
    drag_ = Drag::None;
    dragged_.clear();
    linkMode_ = false;
    linkFrom_.clear();
    blendPoint_ = -1;
    previewSet_ = false;
}

void AnimGraphPanel::drop_stale_selection() {
    const AnimView& v = model_->view();
    std::erase_if(selected_, [&](const std::string& n) { return v.find_name(n) < 0; });
    if (transition_ < 0) return;
    // The index may be another arrow's now, and Delete would take that one: find the transition again, or select none.
    const Json& all = model_->level_transitions();
    const int count = int(all.size());
    const auto only = [&](const auto& same) {  // the one transition that is `same`, or -1
        int found = -1, times = 0;
        for (int i = 0; i < count; ++i)
            if (same(all[std::size_t(i)])) {
                found = i;
                ++times;
            }
        return times == 1 ? found : -1;
    };
    const auto equal = [&](const Json& t) { return t == transitionWas_; };
    const std::string key = transition_key(transitionWas_);
    const auto alike = [&](const Json& t) { return transition_key(t) == key; };
    if (transition_ >= count || !equal(all[std::size_t(transition_)])) {
        int now = only(equal);
        if (now < 0) now = transition_ < count && alike(all[std::size_t(transition_)]) ? transition_ : only(alike);
        // An undo of its condition or its timing: still the same arrow while no other joins the same two states.
        if (now < 0)
            now = only([&](const Json& t) {
                return get(t, "from") == get(transitionWas_, "from") && get(t, "to") == get(transitionWas_, "to") &&
                       get(t, "onExit") == get(transitionWas_, "onExit");
            });
        transition_ = now;
    }
    stamp_selection();
}

void AnimGraphPanel::stamp_selection() {
    const Json& all = model_->level_transitions();
    transitionWas_ = transition_ >= 0 && transition_ < int(all.size()) ? all[std::size_t(transition_)] : Json();
}

void AnimGraphPanel::select(const std::string& node) {
    selected_ = {node};
    transition_ = -1;
    wantTab_ = int(Tab::Selection);
}

void AnimGraphPanel::select_transition(int index) {
    selected_.clear();
    transition_ = index;
    if (model_) stamp_selection();
    wantTab_ = int(Tab::Selection);
}

void AnimGraphPanel::enter_machine(const std::string& name) {
    if (!model_->show_machine(model_->state_path(name))) return;
    forget_selection();
    fitNext_ = true;
    marksGeneration_ = 0;
}

void AnimGraphPanel::go_up() {
    const std::string left = model_->machine();
    if (!model_->up()) return;
    forget_selection();
    selected_ = {left.substr(left.rfind('/') + 1)};
    fitNext_ = true;
}

// ---------------------------------------------------------------------------------------------------------------- edits --
void AnimGraphPanel::add_state(AnimNodeKind kind, Vec2 at) {
    if (!blocked().empty()) return;
    const std::vector<std::string> clips = clip_names();
    const std::string base = kind == AnimNodeKind::Machine ? "machine"
                             : kind == AnimNodeKind::Blend ? "blend"
                                                           : "state";
    const AnimGraphEdit e = model_->add_state(kind, base, clips.empty() ? std::string() : clips.front(), at);
    if (commit(e)) select(text(e.result, "state"));
}

void AnimGraphPanel::delete_selection() {
    if (!blocked().empty()) return;
    std::vector<std::string> states;
    const AnimView& v = model_->view();
    for (const std::string& n : selected_)
        if (const int i = v.find_name(n); i >= 0 && v.nodes[std::size_t(i)].is_state()) states.push_back(n);
    std::vector<int> transitions;
    if (transition_ >= 0) transitions.push_back(transition_);
    if (states.empty() && transitions.empty()) return;
    if (commit(model_->remove(states, transitions))) forget_selection();
}

void AnimGraphPanel::duplicate_selection() {
    if (!blocked().empty() || selected_.empty()) return;
    std::vector<std::string> made;
    if (commit(model_->duplicate(selected_, &made))) {
        selected_ = made;
        transition_ = -1;
    }
}

void AnimGraphPanel::copy_selection() {
    if (selected_.empty()) return;
    const std::string clip = model_->copy(selected_);
    if (clip.empty()) return;
    if (clip.size() + 1 >= kClipboardBytes) {  // sokol_app would cut it
        ed_.notify("Could not copy: the states are more text than the clipboard holds.", 2);
        return;
    }
    ImGui::SetClipboardText(clip.c_str());
}

void AnimGraphPanel::paste_at(Vec2 at) {
    if (!blocked().empty()) return;
    const char* clip = ImGui::GetClipboardText();
    std::vector<std::string> made;
    if (commit(model_->paste(clip ? clip : "", at, &made))) {
        selected_ = made;
        transition_ = -1;
    }
}

void AnimGraphPanel::open_rename(const std::string& name) {
    renameFrom_ = renameTo_ = name;
    openRename_ = true;
}

void AnimGraphPanel::start_link(const AnimViewNode& from) {
    linkFrom_ = from.name;
    linkFromEntry_ = from.kind == AnimNodeKind::Entry;
}

bool AnimGraphPanel::link_source(const AnimViewNode& n) const {
    return n.name == linkFrom_ && (n.kind == AnimNodeKind::Entry) == linkFromEntry_;
}

void AnimGraphPanel::finish_link(const std::string& target) {
    linkMode_ = false;
    const AnimView& v = model_->view();
    const int to = v.find_name(target);
    if (to < 0 || !blocked().empty()) return;
    const AnimViewNode& b = v.nodes[std::size_t(to)];
    if (linkFromEntry_) {
        if (b.is_state()) commit(model_->set_start(target));
        return;
    }
    if (v.find_name(linkFrom_) < 0) return;
    if (!b.is_state() && b.kind != AnimNodeKind::Exit) {
        ed_.notify("A transition ends in a state or in 'exit'.", 1);
        return;
    }
    linkTo_ = target;
    linkWhen_.clear();
    openLink_ = true;
}

// --------------------------------------------------------------------------------------------------------------- canvas --
Vec2 AnimGraphPanel::to_graph(float sx, float sy) const {
    const float z = zoom_ * scale_;
    return Vec2{panX_ + (sx - originX_) / z, panY_ + (sy - originY_) / z};
}

bool AnimGraphPanel::node_screen(const std::string& node, float fx, float fy, float& x, float& y) {
    if (!model_) return false;
    const AnimView& v = model_->view();
    const int i = v.find_name(node);
    if (i < 0) return false;
    const AnimViewNode& n = v.nodes[std::size_t(i)];
    const float z = zoom_ * scale_;
    x = originX_ + (n.x + n.w * fx - panX_) * z;
    y = originY_ + (n.y + n.h * fy - panY_) * z;
    return true;
}

void AnimGraphPanel::canvas_input(bool hovered) {
    ImGuiIO& io = ImGui::GetIO();
    const AnimView& v = model_->view();
    const float z = zoom_ * scale_;
    const Vec2 g = to_graph(io.MousePos.x, io.MousePos.y);
    const float portReach = std::max(9.0f, 8.0f * scale_ / z);
    int port = -1;
    for (std::size_t i = 0; hovered && i < v.nodes.size(); ++i) {
        const AnimViewNode& n = v.nodes[i];
        if (n.kind == AnimNodeKind::Exit) continue;
        const float dx = g.x - (n.x + n.w), dy = g.y - (n.y + n.h * 0.5f);
        if (dx * dx + dy * dy <= portReach * portReach) port = int(i);
    }
    const int node = hovered ? anim_hit_node(v, g.x, g.y) : -1;
    const int edge = hovered && node < 0 ? anim_hit_edge(v, g.x, g.y, 7.0f * scale_ / z) : -1;
    // An entry or exit node that shares its name with a state is not selected: its name means the state.
    const bool shadowed =
        node >= 0 && !v.nodes[std::size_t(node)].is_state() && v.find_name(v.nodes[std::size_t(node)].name) != node;
    hoverNode_ = port >= 0 ? v.nodes[std::size_t(port)].name : node >= 0 ? v.nodes[std::size_t(node)].name : "";

    if (hovered && io.MouseWheel != 0) {  // about the pointer
        zoom_ = std::clamp(zoom_ * std::pow(1.12f, io.MouseWheel), 0.15f, 2.5f);
        panX_ = g.x - (io.MousePos.x - originX_) / (zoom_ * scale_);
        panY_ = g.y - (io.MousePos.y - originY_) / (zoom_ * scale_);
    }
    if (hovered && io.MouseWheelH != 0) panX_ -= io.MouseWheelH * 30.0f / z;

    if (drag_ == Drag::None && hovered) {
        pressX_ = io.MousePos.x;
        pressY_ = io.MousePos.y;
        if (ImGui::IsMouseClicked(ImGuiMouseButton_Middle)) {
            drag_ = Drag::Pan;
            button_ = ImGuiMouseButton_Middle;
        } else if (ImGui::IsMouseClicked(ImGuiMouseButton_Right)) {
            drag_ = Drag::Press;
            button_ = ImGuiMouseButton_Right;
        } else if (ImGui::IsMouseClicked(ImGuiMouseButton_Left)) {
            button_ = ImGuiMouseButton_Left;
            status_.clear();  // what the last edit said is about something else now
            const std::string name = node >= 0 ? v.nodes[std::size_t(node)].name : std::string();
            if (linkMode_) {
                if (node >= 0 && !shadowed && !link_source(v.nodes[std::size_t(node)]))
                    finish_link(name);
                else
                    linkMode_ = false;
                return;
            }
            // A double click opens a machine, or the menu on the empty canvas. On anything else it is a press like any
            // other, so a quick click followed by a drag still drags.
            if (ImGui::IsMouseDoubleClicked(ImGuiMouseButton_Left)) {
                if (node >= 0 && v.nodes[std::size_t(node)].kind == AnimNodeKind::Machine) {
                    enter_machine(name);
                    return;
                }
                if (node < 0 && edge < 0) {
                    menuNode_.clear();
                    menuEdge_ = -1;
                    menuAt_ = g;
                    openMenu_ = true;
                    return;
                }
            }
            if (port >= 0) {
                drag_ = Drag::Link;
                start_link(v.nodes[std::size_t(port)]);
            } else if (shadowed) {
                selected_.clear();
                transition_ = -1;
            } else if (node >= 0) {
                const auto it = std::find(selected_.begin(), selected_.end(), name);
                if (io.KeyCtrl || io.KeyShift) {
                    if (it == selected_.end())
                        selected_.push_back(name);
                    else
                        selected_.erase(it);
                } else if (it == selected_.end()) {
                    selected_ = {name};
                }
                transition_ = -1;
                wantTab_ = int(Tab::Selection);
                dragged_.clear();
                for (const std::string& s : selected_)
                    if (const int i = v.find_name(s); i >= 0)
                        dragged_[v.nodes[std::size_t(i)].key] =
                            Vec2{v.nodes[std::size_t(i)].x, v.nodes[std::size_t(i)].y};
                dragDelta_ = Vec2{};
                drag_ = Drag::Move;
            } else if (edge >= 0) {
                const AnimViewEdge& e = v.edges[std::size_t(edge)];
                if (e.index >= 0)
                    select_transition(e.index);
                else if (const int i = v.find_name("entry"); i >= 0 && !v.nodes[std::size_t(i)].is_state())
                    select("entry");
            } else {
                if (!io.KeyShift && !io.KeyCtrl) {
                    selected_.clear();
                    transition_ = -1;
                }
                drag_ = Drag::Box;
            }
        }
    }

    const bool down = ImGui::IsMouseDown(button_);
    const float moved = std::max(std::fabs(io.MousePos.x - pressX_), std::fabs(io.MousePos.y - pressY_));
    switch (drag_) {
        case Drag::None: break;
        case Drag::Press:
            if (moved > 4.0f * scale_) {
                drag_ = Drag::Pan;
            } else if (!down) {
                drag_ = Drag::None;
                menuNode_ = node >= 0 && !shadowed ? v.nodes[std::size_t(node)].name : std::string();
                menuEdge_ = edge >= 0 ? v.edges[std::size_t(edge)].index : -1;
                menuAt_ = g;
                if (!menuNode_.empty() && std::find(selected_.begin(), selected_.end(), menuNode_) == selected_.end())
                    select(menuNode_);
                if (menuEdge_ >= 0) select_transition(menuEdge_);
                openMenu_ = true;
            }
            break;
        case Drag::Pan:
            panX_ -= io.MouseDelta.x / z;
            panY_ -= io.MouseDelta.y / z;
            if (!down) drag_ = Drag::None;
            break;
        case Drag::Move:
            if (blocked().empty() && moved > 4.0f * scale_)
                dragDelta_ = Vec2{(io.MousePos.x - pressX_) / z, (io.MousePos.y - pressY_) / z};
            if (!down) {
                drag_ = Drag::None;
                if (dragDelta_.x != 0 || dragDelta_.y != 0) {
                    std::map<std::string, Vec2> to;
                    for (const auto& [key, at] : dragged_)
                        to[key] = Vec2{std::round((at.x + dragDelta_.x) / 4.0f) * 4.0f,
                                       std::round((at.y + dragDelta_.y) / 4.0f) * 4.0f};
                    dragged_.clear();
                    dragDelta_ = Vec2{};
                    commit(model_->move_nodes(to));
                    return;
                }
                dragged_.clear();
            }
            break;
        case Drag::Link:
            if (!down) {
                drag_ = Drag::None;
                if (node >= 0 && !shadowed && !link_source(v.nodes[std::size_t(node)]))
                    finish_link(v.nodes[std::size_t(node)].name);
            }
            break;
        case Drag::Box:
            if (!down) {
                drag_ = Drag::None;
                if (moved > 4.0f * scale_) {
                    const Vec2 a = to_graph(pressX_, pressY_);
                    const float x0 = std::min(a.x, g.x), x1 = std::max(a.x, g.x), y0 = std::min(a.y, g.y),
                                y1 = std::max(a.y, g.y);
                    for (const AnimViewNode& n : v.nodes)
                        if (n.is_state() && n.x < x1 && x0 < n.x + n.w && n.y < y1 && y0 < n.y + n.h &&
                            std::find(selected_.begin(), selected_.end(), n.name) == selected_.end())
                            selected_.push_back(n.name);
                }
            }
            break;
    }
}

void AnimGraphPanel::draw_edges(ImDrawList& dl) {
    const AnimView& v = model_->view();
    const float z = zoom_ * scale_;
    const ImVec2 lo(originX_, originY_), hi(originX_ + width_, originY_ + height_);
    // The transition the running machine took last.
    std::string lastFrom, lastTo;
    if (const Json& log = get(live_, "transitions"); log.is_array() && !log.empty()) {
        lastFrom = text(log.back(), "from");
        lastTo = text(log.back(), "to");
    }
    std::vector<ImVec2> pts;
    for (const AnimViewEdge& e : v.edges) {
        const AnimViewNode& a = v.nodes[std::size_t(e.from)];
        const AnimViewNode& b = v.nodes[std::size_t(e.to)];
        const bool movesA = dragged_.contains(a.key), movesB = dragged_.contains(b.key);
        pts.clear();
        float minX = 1e30f, minY = 1e30f, maxX = -1e30f, maxY = -1e30f;
        for (std::size_t k = 0; k < e.path.size(); ++k) {
            Vec2 p = e.path[k];
            const bool first = k == 0, last = k + 1 == e.path.size();
            // while an end of a bowed arrow is dragged it is a straight line; the drop lays it out again
            if ((movesA || movesB) && e.from != e.to && !first && !last) continue;
            if ((movesA && (first || e.from == e.to)) || (movesB && (last || e.from == e.to))) {
                p.x += dragDelta_.x;
                p.y += dragDelta_.y;
            }
            const ImVec2 s(originX_ + (p.x - panX_) * z, originY_ + (p.y - panY_) * z);
            pts.push_back(s);
            minX = std::min(minX, s.x);
            minY = std::min(minY, s.y);
            maxX = std::max(maxX, s.x);
            maxY = std::max(maxY, s.y);
        }
        if (pts.size() < 2 || maxX < lo.x || minX > hi.x || maxY < lo.y || minY > hi.y) continue;
        const bool sel = e.index >= 0 && e.index == transition_;
        const bool ran = !lastFrom.empty() && e.index >= 0 && model_->state_path(a.name) == lastFrom &&
                         model_->state_path(b.name) == lastTo;
        ImU32 color = e.index < 0 ? IM_COL32(100, 160, 110, 200) : ImGui::GetColorU32(ImGuiCol_Text, 0.55f);
        if (const auto it = edgeMarks_.find(e.index); it != edgeMarks_.end())
            color = it->second.errors > 0 ? kError : kWarning;
        if (ran) color = kActive;
        if (sel) color = kSelected;
        const float thick = std::clamp((sel || ran ? 3.0f : 1.6f) * z, 1.0f, 5.0f);
        dl.AddPolyline(pts.data(), int(pts.size()), color, ImDrawFlags_None, thick);
        const ImVec2 tipAt = pts.back(), prev = pts[pts.size() - 2];
        float dx = tipAt.x - prev.x, dy = tipAt.y - prev.y;
        const float len = std::sqrt(dx * dx + dy * dy);
        if (len > 0.001f) {
            dx /= len;
            dy /= len;
            const float s = std::clamp(9.0f * z, 5.0f, 16.0f);
            dl.AddTriangleFilled(tipAt, ImVec2(tipAt.x - dx * s - dy * s * 0.5f, tipAt.y - dy * s + dx * s * 0.5f),
                                 ImVec2(tipAt.x - dx * s + dy * s * 0.5f, tipAt.y - dy * s - dx * s * 0.5f), color);
        }
        // the condition, staggered along the line so that arrows side by side do not cover each other
        const float t = float(e.slot + 1) / float(e.slots + 1);
        const std::size_t seg = std::min(pts.size() - 2, std::size_t(t * float(pts.size() - 1)));
        const float part = t * float(pts.size() - 1) - float(seg);
        const ImVec2 mid(pts[seg].x + (pts[seg + 1].x - pts[seg].x) * part,
                         pts[seg].y + (pts[seg + 1].y - pts[seg].y) * part);
        if (ed_.autotest_)
            ed_.at_track_at(e.index < 0 ? "ag:edge:entry" : "ag:edge:" + std::to_string(e.index), Vec2{mid.x, mid.y});
        if (z >= 0.55f && !e.label.empty()) {
            ImFont* font = ImGui::GetFont();
            const float fs = ImGui::GetFontSize() * std::min(zoom_, 1.2f) * 0.85f;
            const char* begin = e.label.c_str();
            const char* end = begin + std::min<std::size_t>(e.label.size(), 40);
            while (end > begin && *end != 0 && (static_cast<unsigned char>(*end) & 0xC0) == 0x80) --end;
            const ImVec2 size = font->CalcTextSizeA(fs, FLT_MAX, 0.0f, begin, end);
            const ImVec2 at(mid.x - size.x * 0.5f, mid.y - size.y * 0.5f);
            dl.AddRectFilled(ImVec2(at.x - 3, at.y - 1), ImVec2(at.x + size.x + 3, at.y + size.y + 1),
                             ImGui::GetColorU32(ImGuiCol_WindowBg, 0.92f), 3.0f);
            dl.AddText(font, fs, at, sel ? kSelected : ImGui::GetColorU32(ImGuiCol_Text), begin, end);
        }
    }
}

void AnimGraphPanel::draw_nodes(ImDrawList& dl) {
    const AnimView& v = model_->view();
    const float z = zoom_ * scale_;
    const ImVec2 lo(originX_, originY_), hi(originX_ + width_, originY_ + height_);
    ImFont* font = ImGui::GetFont();
    const float fs = ImGui::GetFontSize() * zoom_;
    // Where the running machine is, on the level on screen.
    std::string at;
    if (live_.is_object()) {
        if (model_->layer().empty())
            at = text(live_, "state");
        else
            for (const Json& l : get(live_, "layers"))
                if (text(l, "name") == model_->layer()) at = text(l, "state");
    }
    float fade = -1.0f;
    for (const Json& s : get(live_, "sources"))
        if (const Json& f = get(s, "fade"); f.is_object() && model_->layer().empty()) {
            const float duration = number(f, "duration", 0);
            fade = duration > 0 ? std::clamp(number(f, "elapsed", 0) / duration, 0.0f, 1.0f) : 1.0f;
        }
    const std::string scrubbed = follow_ ? text(scrubResult_, "state") : std::string();
    drawnNodes_ = 0;
    for (std::size_t i = 0; i < v.nodes.size(); ++i) {
        const AnimViewNode& n = v.nodes[i];
        Vec2 p{n.x, n.y};
        if (dragged_.contains(n.key)) {
            p.x += dragDelta_.x;
            p.y += dragDelta_.y;
        }
        const ImVec2 a(originX_ + (p.x - panX_) * z, originY_ + (p.y - panY_) * z), b(a.x + n.w * z, a.y + n.h * z);
        if (b.x < lo.x || a.x > hi.x || b.y < lo.y || a.y > hi.y) continue;
        ++drawnNodes_;
        const float round = (n.is_state() ? 6.0f : 14.0f) * z;
        dl.AddRectFilled(a, b, node_fill(n.kind), round);
        if (n.kind == AnimNodeKind::Machine)
            dl.AddRect(ImVec2(a.x + 3 * z, a.y + 3 * z), ImVec2(b.x - 3 * z, b.y - 3 * z), kNodeDim, round);
        const std::string path = model_->state_path(n.name);
        const bool active = n.is_state() && !at.empty() && (at == path || at.starts_with(path + "/"));
        const bool scrub = n.is_state() && !scrubbed.empty() && (scrubbed == path || scrubbed.starts_with(path + "/"));
        const bool sel = std::find(selected_.begin(), selected_.end(), n.name) != selected_.end();
        if (active) dl.AddRect(a, b, kActive, round, 0, std::max(2.0f, 4.0f * z));
        if (scrub) dl.AddRect(a, b, IM_COL32(190, 130, 240, 255), round, 0, std::max(2.0f, 3.0f * z));
        if (sel)
            dl.AddRect(ImVec2(a.x - 2, a.y - 2), ImVec2(b.x + 2, b.y + 2), kSelected, round, 0,
                       std::max(1.5f, 2.5f * z));
        if (z >= 0.4f) {
            const ImVec4 clip(a.x + 4 * z, a.y, b.x - 4 * z, b.y);
            const bool two = n.is_state() && !n.detail.empty();
            const ImVec2 size =
                font->CalcTextSizeA(fs, FLT_MAX, 0.0f, n.kind == AnimNodeKind::Any ? "any state" : n.name.c_str());
            const float x = n.is_state() ? a.x + 9 * z : a.x + std::max(4.0f, (n.w * z - size.x) * 0.5f);
            const float y = two ? a.y + 8 * z : a.y + (n.h * z - fs) * 0.5f;
            dl.AddText(font, fs, ImVec2(x, y), kNodeText, n.kind == AnimNodeKind::Any ? "any state" : n.name.c_str(),
                       nullptr, 0.0f, &clip);
            if (two) {
                const std::string detail = n.history ? n.detail + " (history)" : n.detail;
                dl.AddText(font, fs * 0.85f, ImVec2(x, y + fs * 1.2f), kNodeDim, detail.c_str(), nullptr, 0.0f, &clip);
            }
        }
        if (active && fade >= 0.0f && (at == path || at.starts_with(path + "/"))) {  // how far the fade has come
            const float h = std::max(3.0f, 5.0f * z);
            dl.AddRectFilled(ImVec2(a.x, b.y + 2), ImVec2(b.x, b.y + 2 + h), IM_COL32(0, 0, 0, 120));
            dl.AddRectFilled(ImVec2(a.x, b.y + 2), ImVec2(a.x + (b.x - a.x) * fade, b.y + 2 + h), kActive);
            if (ed_.autotest_) ed_.at_track_at("ag:fade", Vec2{(a.x + b.x) * 0.5f, b.y + 2 + h * 0.5f});
        }
        if (const auto it = marks_.find(n.name); n.is_state() && it != marks_.end()) {
            const Mark& mark = it->second;
            const float r = std::max(6.0f, 10.0f * z);
            const ImVec2 c(b.x - r * 0.4f, a.y + r * 0.4f);
            dl.AddCircleFilled(c, r, mark.errors > 0 ? kError : kWarning);
            const std::string count = std::to_string(mark.errors + mark.warnings);
            const ImVec2 ts = font->CalcTextSizeA(r * 1.5f, FLT_MAX, 0.0f, count.c_str());
            dl.AddText(font, r * 1.5f, ImVec2(c.x - ts.x * 0.5f, c.y - ts.y * 0.5f), IM_COL32(20, 20, 20, 255),
                       count.c_str());
            if (ed_.autotest_) ed_.at_track_at("ag:mark:" + n.name, Vec2{c.x, c.y});
        }
        const bool port = n.kind != AnimNodeKind::Exit && (hoverNode_ == n.name || (sel && selected_.size() == 1));
        if (port) {
            const ImVec2 c(b.x, a.y + n.h * z * 0.5f);
            dl.AddCircleFilled(c, std::max(4.0f, 6.0f * z), kSelected);
            if (ed_.autotest_) ed_.at_track_at("ag:port:" + n.name, Vec2{c.x, c.y});
        }
        if (ed_.autotest_) ed_.at_track_at("ag:node:" + n.name, Vec2{a.x + (b.x - a.x) * 0.4f, (a.y + b.y) * 0.5f});
    }
}

void AnimGraphPanel::canvas_keys() {
    const ImGuiIO& io = ImGui::GetIO();
    if (io.WantTextInput || !focused_) return;
    if (ImGui::IsPopupOpen("", ImGuiPopupFlags_AnyPopupId | ImGuiPopupFlags_AnyPopupLevel)) return;
    const auto pressed = [](ImGuiKey k) { return ImGui::IsKeyPressed(k, false); };
    const Vec2 mouse = to_graph(io.MousePos.x, io.MousePos.y);
    const bool inside = io.MousePos.x >= originX_ && io.MousePos.x < originX_ + width_ && io.MousePos.y >= originY_ &&
                        io.MousePos.y < originY_ + height_;
    const Vec2 here = inside ? mouse : to_graph(originX_ + width_ * 0.3f, originY_ + height_ * 0.4f);
    if (io.KeyCtrl) {
        if (pressed(ImGuiKey_C)) copy_selection();
        if (pressed(ImGuiKey_V)) paste_at(here);
        if (pressed(ImGuiKey_D)) duplicate_selection();
        if (pressed(ImGuiKey_A)) {
            selected_.clear();
            transition_ = -1;
            for (const AnimViewNode& n : model_->view().nodes)
                if (n.is_state()) selected_.push_back(n.name);
        }
        return;
    }
    if (pressed(ImGuiKey_Delete) || pressed(ImGuiKey_Backspace)) delete_selection();
    if (pressed(ImGuiKey_F)) fitNext_ = true;
    if (pressed(ImGuiKey_N)) add_state(AnimNodeKind::Clip, here);
    const AnimView& shownView = model_->view();
    const int one = selected_.size() == 1 ? shownView.find_name(selected_.front()) : -1;
    if (pressed(ImGuiKey_F2) && one >= 0 && shownView.nodes[std::size_t(one)].is_state())
        open_rename(selected_.front());
    if ((pressed(ImGuiKey_Enter) || pressed(ImGuiKey_KeypadEnter)) && selected_.size() == 1)
        enter_machine(selected_.front());
    if (pressed(ImGuiKey_T) && selected_.size() == 1) {
        const AnimView& v = model_->view();  // again: a key above may have changed the graph
        if (const int i = v.find_name(selected_.front());
            i >= 0 && v.nodes[std::size_t(i)].kind != AnimNodeKind::Exit) {
            start_link(v.nodes[std::size_t(i)]);
            linkMode_ = true;
        }
    }
    if (pressed(ImGuiKey_Escape)) {
        if (linkMode_ || drag_ == Drag::Link) {
            linkMode_ = false;
            drag_ = Drag::None;
        } else if (!selected_.empty() || transition_ >= 0) {
            selected_.clear();
            transition_ = -1;
        } else {
            go_up();
        }
    }
    const float step = io.KeyShift ? 40.0f : 8.0f;
    Vec2 nudge{};
    if (pressed(ImGuiKey_LeftArrow)) nudge.x = -step;
    if (pressed(ImGuiKey_RightArrow)) nudge.x = step;
    if (pressed(ImGuiKey_UpArrow)) nudge.y = -step;
    if (pressed(ImGuiKey_DownArrow)) nudge.y = step;
    if ((nudge.x != 0 || nudge.y != 0) && !selected_.empty() && blocked().empty()) {
        const AnimView& v = model_->view();
        std::map<std::string, Vec2> to;
        for (const std::string& s : selected_)
            if (const int i = v.find_name(s); i >= 0)
                to[v.nodes[std::size_t(i)].key] =
                    Vec2{v.nodes[std::size_t(i)].x + nudge.x, v.nodes[std::size_t(i)].y + nudge.y};
        if (!to.empty()) commit(model_->move_nodes(to));
    }
}

void AnimGraphPanel::canvas_menu() {
    if (openMenu_) {
        ImGui::OpenPopup("##agmenu");
        openMenu_ = false;
    }
    if (!ImGui::BeginPopup("##agmenu")) return;
    const bool can = blocked().empty();
    const AnimView& v = model_->view();
    const int i = menuNode_.empty() ? -1 : v.find_name(menuNode_);
    const auto item = [&](const char* label, const char* keys, bool enabled, const char* what, const char* track) {
        const bool hit = ImGui::MenuItem(label, keys, false, enabled);
        tip(what);
        ed_.at_track(track, enabled);
        return hit;
    };
    if (i >= 0 && v.nodes[std::size_t(i)].kind != AnimNodeKind::Exit) {
        const AnimViewNode n = v.nodes[std::size_t(i)];
        const bool entry = n.kind == AnimNodeKind::Entry;
        if (item(entry ? "Set the start state" : "Make transition", "T", can,
                 entry ? "Then click the state this level starts in." : "Then click the state it goes to.",
                 "ag:menu:link")) {
            start_link(n);
            linkMode_ = true;
        }
        if (n.is_state()) {
            if (n.kind == AnimNodeKind::Machine &&
                item("Open machine", "Enter", true, "Show the states inside it.", "ag:menu:open"))
                enter_machine(n.name);
            if (item("Set as start", nullptr, can && !n.start, "This level starts in this state.", "ag:menu:start"))
                commit(model_->set_start(n.name));
            if (item("Rename", "F2", can, "Every reference in the graph follows.", "ag:menu:rename"))
                open_rename(n.name);
            if (item("Duplicate", "Ctrl+D", can, "A copy of the selected states.", "ag:menu:duplicate"))
                duplicate_selection();
            if (item("Copy", "Ctrl+C", true, "The selected states as text, for this or another graph.", "ag:menu:copy"))
                copy_selection();
            if (item("Delete", "Del", can, "With its transitions. Undo brings them back.", "ag:menu:delete"))
                delete_selection();
        }
    } else if (menuEdge_ >= 0) {
        if (item("Try earlier", nullptr, can && menuEdge_ > 0, "Transitions are tried in order: move it up.",
                 "ag:menu:up") &&
            commit(model_->move_transition(menuEdge_, menuEdge_ - 1)))
            --transition_;
        if (item("Try later", nullptr, can && menuEdge_ + 1 < int(model_->level_transitions().size()),
                 "Transitions are tried in order: move it down.", "ag:menu:down") &&
            commit(model_->move_transition(menuEdge_, menuEdge_ + 1)))
            ++transition_;
        if (item("Delete transition", "Del", can, "Undo brings it back.", "ag:menu:delete")) delete_selection();
    } else {
        if (item("Add clip state", "N", can, "A state that plays one clip.", "ag:menu:clip"))
            add_state(AnimNodeKind::Clip, menuAt_);
        if (item("Add blend space", nullptr, can, "A state that mixes clips by parameters.", "ag:menu:blend"))
            add_state(AnimNodeKind::Blend, menuAt_);
        if (item("Add machine", nullptr, can, "A state with states of its own.", "ag:menu:machine"))
            add_state(AnimNodeKind::Machine, menuAt_);
        if (item("Paste", "Ctrl+V", can, "The states copied before.", "ag:menu:paste")) paste_at(menuAt_);
        if (item("Fit", "F", true, "Show the whole level.", "ag:menu:fit")) fitNext_ = true;
        if (item("Up one level", "Esc", !model_->machine().empty(), "Leave this machine.", "ag:menu:up-level")) go_up();
    }
    ImGui::EndPopup();
}

void AnimGraphPanel::draw_canvas(float width, float height) {
    const auto started = std::chrono::steady_clock::now();
    const ImVec2 p0 = ImGui::GetCursorScreenPos();
    scale_ = ImGui::GetFontSize() / 14.0f;
    originX_ = p0.x;
    originY_ = p0.y;
    width_ = width;
    height_ = height;
    ImGui::InvisibleButton("##agcanvas", ImVec2(width, height),
                           ImGuiButtonFlags_MouseButtonLeft | ImGuiButtonFlags_MouseButtonRight |
                               ImGuiButtonFlags_MouseButtonMiddle);
    ed_.at_track("ag:canvas");
    const bool hovered = ImGui::IsItemHovered() || (ImGui::IsItemActive() && drag_ != Drag::None);
    focused_ = ImGui::IsWindowFocused();

    if (fitNext_) {
        fitNext_ = false;
        const AnimView& v = model_->view();
        if (v.nodes.empty()) {
            zoom_ = 1.0f;
            panX_ = panY_ = -20.0f;
        } else {
            float x0 = 1e30f, y0 = 1e30f, x1 = -1e30f, y1 = -1e30f;
            for (const AnimViewNode& n : v.nodes) {
                x0 = std::min(x0, n.x);
                y0 = std::min(y0, n.y);
                x1 = std::max(x1, n.x + n.w);
                y1 = std::max(y1, n.y + n.h);
            }
            zoom_ = std::clamp(std::min(width / ((x1 - x0 + 80.0f) * scale_), height / ((y1 - y0 + 100.0f) * scale_)),
                               0.15f, 1.0f);
            panX_ = (x0 + x1) * 0.5f - width * 0.5f / (zoom_ * scale_);
            panY_ = (y0 + y1) * 0.5f - height * 0.5f / (zoom_ * scale_);
        }
    }
    canvas_input(hovered);

    ImDrawList& dl = *ImGui::GetWindowDrawList();
    const ImVec2 p1(p0.x + width, p0.y + height);
    dl.PushClipRect(p0, p1, true);
    dl.AddRectFilled(p0, p1, ImGui::GetColorU32(ImGuiCol_FrameBg, 0.45f));
    const float z = zoom_ * scale_;
    if (z >= 0.5f) {
        const float step = 48.0f * z;
        const ImU32 line = ImGui::GetColorU32(ImGuiCol_Text, 0.05f);
        for (float x = p0.x - std::fmod(panX_ * z, step); x < p1.x; x += step)
            dl.AddLine(ImVec2(x, p0.y), ImVec2(x, p1.y), line);
        for (float y = p0.y - std::fmod(panY_ * z, step); y < p1.y; y += step)
            dl.AddLine(ImVec2(p0.x, y), ImVec2(p1.x, y), line);
    }
    draw_edges(dl);
    draw_nodes(dl);
    const ImVec2 mouse = ImGui::GetIO().MousePos;
    if (drag_ == Drag::Link || linkMode_) {
        for (const AnimViewNode& n : model_->view().nodes) {
            if (!link_source(n)) continue;
            const ImVec2 dot(originX_ + (n.x + n.w - panX_) * z, originY_ + (n.y + n.h * 0.5f - panY_) * z);
            dl.AddLine(dot, mouse, kSelected, 2.0f);
        }
    }
    if (drag_ == Drag::Box) {
        dl.AddRectFilled(ImVec2(pressX_, pressY_), mouse, IM_COL32(90, 170, 255, 35));
        dl.AddRect(ImVec2(pressX_, pressY_), mouse, kSelected);
    }
    if (model_->view().nodes.size() <= 1)
        dl.AddText(ImVec2(p0.x + 12, p0.y + 8), ImGui::GetColorU32(ImGuiCol_TextDisabled),
                   "No states yet: right click, or press N.");
    if (linkMode_)
        dl.AddText(ImVec2(p0.x + 12, p1.y - ImGui::GetFontSize() - 8), kSelected,
                   linkFromEntry_ ? "Click the state this level starts in (Esc cancels)."
                                  : "Click the state the transition goes to (Esc cancels).");
    dl.PopClipRect();

    if (drag_ == Drag::None && !hoverNode_.empty())
        if (const auto it = marks_.find(hoverNode_); it != marks_.end())
            ImGui::SetTooltip("%s", it->second.text.c_str());
    canvas_menu();
    canvas_keys();
    drawMs_ = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - started).count();
}

// --------------------------------------------------------------------------------------------------------------- popups --
void AnimGraphPanel::draw_popups() {
    if (openRename_) {
        ImGui::OpenPopup("Rename state##ag");
        openRename_ = false;
    }
    if (ImGui::BeginPopupModal("Rename state##ag", nullptr, ImGuiWindowFlags_AlwaysAutoResize)) {
        if (ImGui::IsWindowAppearing()) ImGui::SetKeyboardFocusHere();
        const bool enter = ImGui::InputText("##agrename", &renameTo_, ImGuiInputTextFlags_EnterReturnsTrue);
        tip("The new name. Transitions and entries that name the state follow it.");
        ed_.at_track("ag:rename:name");
        const bool ok = !renameTo_.empty() && renameTo_.find('/') == std::string::npos;
        ImGui::BeginDisabled(!ok);
        if (ImGui::Button("Rename") || (enter && ok)) {
            if (renameTo_ != renameFrom_ && commit(model_->rename_state(renameFrom_, renameTo_))) select(renameTo_);
            ImGui::CloseCurrentPopup();
        }
        ImGui::EndDisabled();
        tip("Rename the state.");
        ed_.at_track("ag:rename:ok", ok);
        ImGui::SameLine();
        if (ImGui::Button("Cancel") || ImGui::IsKeyPressed(ImGuiKey_Escape, false)) ImGui::CloseCurrentPopup();
        tip("Keep the name.");
        ImGui::EndPopup();
    }

    if (openLink_) {
        ImGui::OpenPopup("##aglink");
        openLink_ = false;
    }
    if (ImGui::BeginPopup("##aglink")) {
        const AnimView& v = model_->view();
        const int from = v.find_name(linkFrom_);
        const bool machine = from >= 0 && v.nodes[std::size_t(from)].kind == AnimNodeKind::Machine;
        ImGui::Text("%s -> %s", linkFrom_ == "*" ? "any state" : linkFrom_.c_str(), linkTo_.c_str());
        ImGui::Separator();
        const auto make = [&](const Json& extra, bool onExit) {
            const int before = int(model_->level_transitions().size());
            if (commit(model_->add_transition(linkFrom_, linkTo_, extra, onExit))) select_transition(before);
            ImGui::CloseCurrentPopup();
        };
        ImGui::TextUnformatted("When");
        ImGui::SetNextItemWidth(220 * scale_);
        const bool typed =
            draw_condition("##aglinkwhen", linkWhen_, "") &&
            (ImGui::IsKeyPressed(ImGuiKey_Enter, false) || ImGui::IsKeyPressed(ImGuiKey_KeypadEnter, false));
        ImGui::BeginDisabled(linkWhen_.empty());
        if (ImGui::Button("Add with condition") || typed) make(Json::object({{"when", linkWhen_}}), false);
        ImGui::EndDisabled();
        tip("The transition is taken when the condition holds.");
        ed_.at_track("ag:link:ok", !linkWhen_.empty());
        ImGui::Separator();
        if (ImGui::Selectable("At the end of the clip (exit time 1)")) make(Json::object({{"exitTime", 1.0}}), false);
        tip("Taken when the source state has played one full cycle.");
        ed_.at_track("ag:link:exit");
        if (ImGui::Selectable("On finish")) make(Json::object({{"onFinish", true}}), false);
        tip("Taken when a clip that does not loop has ended.");
        ed_.at_track("ag:link:finish");
        if (machine) {
            if (ImGui::Selectable("When the machine exits (onExit)")) make(Json::object(), true);
            tip("Taken when a transition inside the machine goes to 'exit'.");
            ed_.at_track("ag:link:onexit");
        }
        ImGui::EndPopup();
    }
}

// -------------------------------------------------------------------------------------------------------------- toolbar --
void AnimGraphPanel::draw_open_combo() {
    const std::string current = !model_ || !model_->is_open() ? "Open graph..."
                                : model_->graph().empty()     ? "Animator's inline graph"
                                                              : model_->graph();
    ImGui::SetNextItemWidth(std::min(ImGui::CalcTextSize(current.c_str()).x + ImGui::GetFrameHeight() * 2.0f,
                                     ImGui::GetContentRegionAvail().x * 0.45f));
    if (ImGui::BeginCombo("##agopen", current.c_str())) {
        if (ImGui::IsWindowAppearing()) graphFiles_ = project_files(ed_.projectDir_, {".animgraph.json"});
        if (graphFiles_.empty()) ImGui::TextDisabled("No *.animgraph.json in the project.");
        for (const std::string& f : graphFiles_) {
            if (ImGui::Selectable(f.c_str(), model_ && model_->graph() == f)) open(f, "");
            ed_.at_track("ag:open:" + f);
        }
        ImGui::EndCombo();
    }
    tip("The animation graph shown: a *.animgraph.json file of the project.");
    ed_.at_track("ag:open");
}

void AnimGraphPanel::draw_toolbar() {
    AnimGraphModel& m = *model_;
    draw_open_combo();
    // where: layer > machine > machine
    const std::string root = m.layer().empty() ? "Base" : "Layer " + m.layer();
    std::vector<std::pair<std::string, std::string>> crumbs{{root, ""}};
    for (std::size_t from = 0; from < m.machine().size();) {
        std::size_t to = m.machine().find('/', from);
        if (to == std::string::npos) to = m.machine().size();
        crumbs.emplace_back(m.machine().substr(from, to - from), m.machine().substr(0, to));
        from = to + 1;
    }
    for (std::size_t i = 0; i < crumbs.size(); ++i) {
        ImGui::PushID(int(i));
        fit_same_line(crumbs[i].first.c_str());
        if (i > 0) {
            ImGui::TextDisabled(">");
            ImGui::SameLine();
        }
        if (ImGui::SmallButton(crumbs[i].first.c_str()) && crumbs[i].second != m.machine()) {
            m.show_machine(crumbs[i].second);
            forget_selection();
            fitNext_ = true;
        }
        tip(i == 0 ? "The outermost level." : "Show this machine.");
        ed_.at_track("ag:crumb:" + std::to_string(i));
        ImGui::PopID();
    }
    const bool can = blocked().empty();
    fit_same_line("Add state");
    ImGui::BeginDisabled(!can);
    if (ImGui::Button("Add state")) ImGui::OpenPopup("##agadd");
    ImGui::EndDisabled();
    tip("A clip state, a blend space or a machine (N adds a clip state at the pointer).");
    ed_.at_track("ag:add", can);
    if (ImGui::BeginPopup("##agadd")) {
        const Vec2 at = to_graph(originX_ + width_ * 0.35f, originY_ + height_ * 0.45f);
        const std::pair<const char*, AnimNodeKind> kinds[] = {{"Clip state", AnimNodeKind::Clip},
                                                              {"Blend space", AnimNodeKind::Blend},
                                                              {"Machine", AnimNodeKind::Machine}};
        for (std::size_t i = 0; i < 3; ++i) {
            if (ImGui::Selectable(kinds[i].first)) add_state(kinds[i].second, at);
            tip(i == 0 ? "Plays one clip." : i == 1 ? "Mixes clips by parameters." : "Has states of its own.");
            ed_.at_track("ag:add:" + std::to_string(i));
        }
        ImGui::EndPopup();
    }
    fit_same_line("Fit");
    if (ImGui::Button("Fit")) fitNext_ = true;
    tip("Show the whole level (F).");
    ed_.at_track("ag:fit");
    int errors = 0, warnings = 0;
    for (const Json& f : findings_) (text(f, "severity") == "error" ? errors : warnings)++;
    const std::string check = !checked_ ? "Check" : std::format("Check ({} / {})", errors, warnings);
    fit_same_line(check.c_str());
    if (ImGui::Button((check + "###agcheck").c_str())) {
        run_check();
        wantTab_ = int(Tab::Check);
    }
    tip("anim.check: what would go wrong at run time (errors / warnings).");
    ed_.at_track("ag:check");
    if (ed_.play_ != PlayState::Edit) {
        const bool paused = ed_.play_ == PlayState::Paused;
        fit_same_line(paused ? "Resume" : "Pause");
        if (ImGui::Button(paused ? "Resume" : "Pause")) paused ? ed_.play() : ed_.pause();
        tip(paused ? "Let the game run again (F6)." : "Hold the game here (F6).");
        ed_.at_track("ag:pause");
        fit_same_line("Step");
        if (ImGui::Button("Step")) ed_.step_once();
        tip("One fixed step of the game (F10).");
        ed_.at_track("ag:step");
    }
}

// ----------------------------------------------------------------------------------------------------------------- side --
bool AnimGraphPanel::draw_name_combo(const char* label, const std::vector<std::string>& names,
                                     const std::string& current, std::string& out) {
    bool picked = false;
    if (ImGui::BeginCombo(label, current.empty() ? "(none)" : current.c_str())) {
        for (const std::string& n : names) {
            if (ImGui::Selectable(n.c_str(), n == current) && n != current) {
                out = n;
                picked = true;
            }
            ed_.at_track("ag:pick:" + n);
        }
        ImGui::Separator();
        std::string& typed = otherName_;  // any name: one the lists do not know
        if (ImGui::InputTextWithHint("##other", "another name, Enter", &typed, ImGuiInputTextFlags_EnterReturnsTrue) &&
            !typed.empty()) {
            out = typed;
            typed.clear();
            picked = true;
            ImGui::CloseCurrentPopup();
        }
        ImGui::EndCombo();
    }
    return picked;
}

bool AnimGraphPanel::draw_condition(const char* id, std::string& buffer, const std::string& stored) {
    const Json& paramJson = get(model_->doc(), "params");
    struct Complete {
        const Json* params;
        static int call(ImGuiInputTextCallbackData* d) {
            const auto* self = static_cast<Complete*>(d->UserData);
            const std::string now(d->Buf, std::size_t(d->BufTextLen));
            const std::vector<std::string> found = anim_condition_completions(now, *self->params);
            if (found.empty()) return 0;
            const std::string next = anim_apply_completion(now, found.front());
            d->DeleteChars(0, d->BufTextLen);
            d->InsertChars(0, next.c_str());
            return 0;
        }
    } complete{&paramJson};
    ImGui::InputTextWithHint(id, "speed > 0.1 && grounded", &buffer, ImGuiInputTextFlags_CallbackCompletion,
                             &Complete::call, &complete);
    tip("Parameters and triggers with > >= < <= == != && || ! and parentheses. Tab completes a name.");
    ed_.at_track(std::string("ag:when") + id);
    const bool editing = ImGui::IsItemActive();
    bool apply = ImGui::IsItemDeactivatedAfterEdit() && buffer != stored && !completionHover_;
    if (!buffer.empty()) {
        const std::shared_ptr<const AnimCondition> c = compile_anim_condition(buffer);
        if (!c->valid) {
            ImGui::PushStyleColor(ImGuiCol_Text, kError);
            ImGui::TextWrapped("Column %d: expected %s", c->column, c->expected.c_str());
            ImGui::PopStyleColor();
        } else {
            std::set<std::string> alone;
            for (const AnimCondition::Node& n : c->nodes)
                for (const AnimCondition::Operand* o : {&n.lhs, &n.rhs})
                    if (n.kind == AnimCondition::Kind::Compare && !o->constant && !o->text.empty() &&
                        !paramJson.contains(o->text))
                        alone.insert(o->text);
            for (const std::string& name : alone)
                ImGui::TextColored(ImVec4(1, 0.8f, 0.35f, 1), "'%s' is no parameter: it reads as 0.", name.c_str());
        }
    }
    bool hover = false;
    if (buffer != stored || editing || buffer.empty()) {
        int shownCount = 0;
        for (const std::string& name : anim_condition_completions(buffer, paramJson)) {
            if (++shownCount > 8) break;
            if (shownCount > 1) fit_same_line(name.c_str());
            if (ImGui::SmallButton(name.c_str())) {
                buffer = anim_apply_completion(buffer, name);
                apply = !stored.empty();
            }
            hover = hover || ImGui::IsMouseHoveringRect(ImGui::GetItemRectMin(), ImGui::GetItemRectMax(), false);
            tip("Put this parameter in the condition.");
            ed_.at_track("ag:complete:" + name);
        }
    }
    completionHover_ = hover;
    return apply;
}

void AnimGraphPanel::draw_state_inspector(const std::string& name) {
    AnimGraphModel& m = *model_;
    const std::string path = m.state_path(name);
    const Json* found = m.state_def(path);
    if (!found) {
        ImGui::TextDisabled("The state is gone.");
        return;
    }
    const Json def = *found;  // a copy: an edit below reloads the document
    const float labelW = ImGui::CalcTextSize("On enter  ").x;
    ImGui::PushItemWidth(std::max(80.0f, ImGui::GetContentRegionAvail().x - labelW));
    if (commit_text("Name", nameBuf_, name) && !nameBuf_.empty()) {
        const std::string to = nameBuf_;
        if (commit(m.rename_state(name, to))) select(to);
        ImGui::PopItemWidth();
        return;
    }
    tip("Enter renames it, and every transition that names it follows.");
    ed_.at_track("ag:state:name");

    const bool machine = get(def, "states").is_object(), blend = get(def, "blend").is_object();
    const char* kind = machine ? "Machine" : blend ? "Blend space" : "Clip";
    const std::vector<std::string> clips = clip_names();
    std::string firstClip = text(def, "clip");
    if (firstClip.empty() && blend && !get(get(def, "blend"), "points").empty())
        firstClip = text(get(get(def, "blend"), "points").front(), "clip");
    if (firstClip.empty()) firstClip = clips.empty() ? name : clips.front();
    if (ImGui::BeginCombo("Plays", kind)) {
        if (ImGui::Selectable("Clip", !machine && !blend) && (machine || blend))
            commit(m.set_state(name, Json::object({{"clip", firstClip},
                                                   {"blend", nullptr},
                                                   {"states", nullptr},
                                                   {"transitions", nullptr},
                                                   {"entry", nullptr},
                                                   {"history", nullptr}})));
        ed_.at_track("ag:state:as-clip");
        if (ImGui::Selectable("Blend space", blend) && !blend) {
            const std::vector<std::string> numbers = param_names(true);
            if (numbers.empty()) {
                ed_.notify("A blend space needs a number parameter: add one in the Parameters tab.", 1);
            } else {
                const Json points = Json::array({Json::object({{"clip", firstClip}, {"at", 0.0}}),
                                                 Json::object({{"clip", firstClip}, {"at", 1.0}})});
                commit(m.set_state(
                    name,
                    Json::object({{"blend", Json::object({{"type", "1d"}, {"x", numbers.front()}, {"points", points}})},
                                  {"clip", nullptr},
                                  {"states", nullptr},
                                  {"transitions", nullptr},
                                  {"entry", nullptr},
                                  {"history", nullptr}})));
            }
        }
        ed_.at_track("ag:state:as-blend");
        if (ImGui::Selectable("Machine", machine) && !machine) {
            const std::string inner = "idle";
            commit(m.set_state(name,
                               Json::object({{"states", Json::object({{inner, Json::object({{"clip", firstClip}})}})},
                                             {"entry", inner},
                                             {"clip", nullptr},
                                             {"blend", nullptr},
                                             {"loop", nullptr}})));
        }
        ed_.at_track("ag:state:as-machine");
        ImGui::EndCombo();
    }
    tip("A clip, a blend of clips by parameters, or states of its own.");
    ed_.at_track("ag:state:kind");

    if (machine) {
        if (ImGui::Button("Open machine")) enter_machine(name);
        tip("Show its states (double click, or Enter). Its entry and history are edited there.");
        ed_.at_track("ag:state:open");
    } else if (blend) {
        draw_blend(name, def);
    } else {
        const std::string clip = text(def, "clip");
        std::string to;
        if (draw_name_combo("Clip", clips, clip, to)) commit(m.set_state(name, Json::object({{"clip", to}})));
        tip("The clip it plays: an animation of the model or a key of Animator.clips.");
        ed_.at_track("ag:state:clip");
        if (const std::string file = clip_file(clip); !file.empty()) {
            ImGui::TextDisabled("%s%s", file.c_str(), clip_additive(clip) ? "  [additive]" : "");
            if (clip_additive(clip)) tip("An additive clip holds differences: play it on a layer with mode additive.");
            if (ImGui::SmallButton("Open clip")) ed_.open_anim3d_clip(file, "");
            tip("Edit the clip in the 3D bone clips view.");
            ed_.at_track("ag:state:openclip");
        }
    }
    if (!machine) {
        const Json& loop = get(def, "loop");
        const char* loopText = !loop.is_boolean() ? "The clip's own" : loop.get<bool>() ? "Loops" : "Plays once";
        if (ImGui::BeginCombo("Loop", loopText)) {
            if (ImGui::Selectable("The clip's own")) commit(m.set_state(name, Json::object({{"loop", nullptr}})));
            if (ImGui::Selectable("Loops")) commit(m.set_state(name, Json::object({{"loop", true}})));
            if (ImGui::Selectable("Plays once")) commit(m.set_state(name, Json::object({{"loop", false}})));
            ed_.at_track("ag:state:once");
            ImGui::EndCombo();
        }
        tip("Whether the clip starts again when it ends.");
        ed_.at_track("ag:state:loop");

        const Json speed = def.contains("speed") ? def["speed"] : Json(1.0);
        const int mode = speed.is_string() ? 1 : speed.is_object() ? 2 : 0;
        const char* modes[] = {"A number", "A parameter", "A scaled parameter"};
        const std::vector<std::string> numbers = param_names(true);
        if (ImGui::BeginCombo("Speed by", modes[mode])) {
            if (ImGui::Selectable(modes[0], mode == 0) && mode != 0)
                commit(m.set_state(name, Json::object({{"speed", nullptr}})));
            if (ImGui::Selectable(modes[1], mode == 1, numbers.empty() ? ImGuiSelectableFlags_Disabled : 0) &&
                mode != 1)
                commit(m.set_state(name, Json::object({{"speed", numbers.front()}})));
            if (ImGui::Selectable(modes[2], mode == 2, numbers.empty() ? ImGuiSelectableFlags_Disabled : 0) &&
                mode != 2)
                commit(m.set_state(
                    name, Json::object({{"speed", Json::object({{"param", numbers.front()}, {"scale", 1.0}})}})));
            ImGui::EndCombo();
        }
        tip("How fast it plays: fixed, or read from a parameter every step.");
        ed_.at_track("ag:state:speedby");
        float v = 0;
        std::string p;
        if (mode == 0) {
            if (commit_float("Speed", speed.is_number() ? speed.get<float>() : 1.0f, v))
                commit(m.set_state(name, Json::object({{"speed", rounded(v)}})));
            tip("1 is normal; 0 holds the pose; a negative speed plays a looping clip backwards.");
            ed_.at_track("ag:state:speed");
        } else if (mode == 1) {
            if (draw_name_combo("Parameter", numbers, speed.get<std::string>(), p))
                commit(m.set_state(name, Json::object({{"speed", p}})));
            tip("The parameter that is the speed.");
        } else {
            Json s = speed;
            if (draw_name_combo("Parameter", numbers, text(speed, "param"), p)) {
                s["param"] = p;
                commit(m.set_state(name, Json::object({{"speed", s}})));
            }
            tip("The parameter the speed comes from.");
            const std::pair<const char*, const char*> keys[] = {{"scale", "Scale"}, {"min", "Min"}, {"max", "Max"}};
            for (const auto& [key, label] : keys) {
                const float now = number(speed, key, key[0] == 's' ? 1.0f : 0.0f);
                if (commit_float(label, now, v)) {
                    s[key] = rounded(v);
                    commit(m.set_state(name, Json::object({{"speed", s}})));
                }
                tip(key[0] == 's' ? "The parameter is multiplied by this." : "The speed is held within min and max.");
            }
        }
    }
    const std::string enter = text(def, "onEnter"), leave = text(def, "onExit");
    if (commit_text("On enter", onEnterBuf_, enter, "event"))
        commit(m.set_state(name, Json::object({{"onEnter", onEnterBuf_.empty() ? Json() : Json(onEnterBuf_)}})));
    tip("The game event sent when the state is entered.");
    ed_.at_track("ag:state:onenter");
    if (commit_text("On exit", onExitBuf_, leave, "event"))
        commit(m.set_state(name, Json::object({{"onExit", onExitBuf_.empty() ? Json() : Json(onExitBuf_)}})));
    tip("The game event sent when the state is left.");
    ImGui::PopItemWidth();

    ImGui::Separator();
    const AnimView& v = m.view();
    const int at = v.find_name(name);
    const bool start = at >= 0 && v.nodes[std::size_t(at)].start;
    ImGui::BeginDisabled(start);
    if (ImGui::Button("Set as start")) commit(m.set_start(name));
    ImGui::EndDisabled();
    tip("This level starts in this state.");
    ed_.at_track("ag:state:start", !start);
    std::vector<std::string> targets;
    for (const AnimViewNode& n : v.nodes)
        if ((n.is_state() && n.name != name) || n.kind == AnimNodeKind::Exit) targets.push_back(n.name);
    ImGui::SetNextItemWidth(-1);
    if (ImGui::BeginCombo("##agto", "New transition to...")) {
        for (const std::string& t : targets) {
            if (ImGui::Selectable(t.c_str())) {
                linkFrom_ = name;
                linkFromEntry_ = false;
                finish_link(t);
            }
            ed_.at_track("ag:to:" + t);
        }
        ImGui::EndCombo();
    }
    tip("The same as dragging from the dot at the right of the state.");
    ed_.at_track("ag:state:newto");
    if (ImGui::Button("Duplicate")) duplicate_selection();
    tip("A copy of the state (Ctrl+D).");
    ed_.at_track("ag:state:duplicate");
    ImGui::SameLine();
    if (ImGui::Button("Delete")) delete_selection();
    tip("Removes the state and its transitions (Del). Undo brings them back.");
    ed_.at_track("ag:state:delete");
}

void AnimGraphPanel::draw_blend(const std::string& name, const Json& def) {
    AnimGraphModel& m = *model_;
    Json blend = blendPoint_ >= 0 ? blendDrag_ : def["blend"];
    const bool two = text(blend, "type") == "2d";
    const std::string space = two ? (text(blend, "space").empty() ? "cartesian" : text(blend, "space")) : "";
    const auto write = [&](const Json& b) { commit(m.set_state(name, Json::object({{"blend", b}}))); };
    Json points = get(blend, "points").is_array() ? get(blend, "points") : Json::array();
    const auto at_of = [](const Json& p) {
        const Json& at = get(p, "at");
        if (at.is_number()) return Vec2{at.get<float>(), 0.0f};
        if (at.is_array() && at.size() == 2 && at[0].is_number() && at[1].is_number())
            return Vec2{at[0].get<float>(), at[1].get<float>()};
        return Vec2{};
    };
    const std::vector<std::string> numbers = param_names(true), clips = clip_names();

    if (ImGui::BeginCombo("Kind", two ? "2D" : "1D")) {
        if (ImGui::Selectable("1D (a ruler)", !two) && two) {
            Json b = blend;
            b["type"] = "1d";
            b.erase("y");
            b.erase("space");
            std::vector<Json> list(points.begin(), points.end());
            std::stable_sort(list.begin(), list.end(),
                             [&](const Json& a, const Json& c) { return at_of(a).x < at_of(c).x; });
            b["points"] = Json::array();
            float last = -1e30f;
            for (Json p : list) {
                float x = at_of(p).x;
                if (x <= last) x = last + 1.0f;  // no two points of a ruler at one place
                last = x;
                p["at"] = rounded(x);
                b["points"].push_back(p);
            }
            write(b);
        }
        if (ImGui::Selectable("2D (a plane)", two) && !two && !numbers.empty()) {
            Json b = blend;
            b["type"] = "2d";
            b["y"] = numbers.size() > 1 && numbers[0] == text(blend, "x") ? numbers[1] : numbers[0];
            for (std::size_t i = 0; i < b["points"].size(); ++i)  // not all on one line
                b["points"][i]["at"] = Json::array({rounded(at_of(points[i]).x), double(i % 2)});
            write(b);
        }
        ed_.at_track("ag:blend:2d");
        ImGui::EndCombo();
    }
    tip("One parameter (a ruler) or two (a plane).");
    ed_.at_track("ag:blend:kind");
    std::string p;
    if (draw_name_combo(two ? "X" : "By", numbers, text(blend, "x"), p)) {
        Json b = blend;
        b["x"] = p;
        write(b);
    }
    tip("The parameter that moves along the horizontal axis.");
    if (two) {
        if (draw_name_combo("Y", numbers, text(blend, "y"), p)) {
            Json b = blend;
            b["y"] = p;
            write(b);
        }
        tip("The parameter that moves along the vertical axis.");
        if (ImGui::BeginCombo("Space", space.c_str())) {
            for (const char* s : {"cartesian", "directional", "grid"}) {
                if (ImGui::Selectable(s, space == s) && space != s) {
                    Json b = blend;
                    b["space"] = s;
                    write(b);
                }
                ed_.at_track(std::string("ag:blend:space:") + s);
            }
            ImGui::EndCombo();
        }
        tip("cartesian: points anywhere. directional: by angle and length (movement). grid: a full grid (aim).");
        ed_.at_track("ag:blend:space");
    }
    bool sync = flag(blend, "sync");
    if (ImGui::Checkbox("Sync phases", &sync)) {
        Json b = blend;
        b["sync"] = sync;
        write(b);
    }
    tip("All clips at the same place of their cycle, so feet do not slide.");
    ed_.at_track("ag:blend:sync");

    AnimBlendDef parsed;
    const std::vector<AnimGraphIssue> issues = read_anim_blend(blend, "", parsed);

    // the plane, or the ruler
    const float w = std::max(120.0f, ImGui::GetContentRegionAvail().x);
    const float h = two ? std::min(w, 220.0f * scale_) : 64.0f * scale_;
    float x0 = 0, x1 = 0, y0 = 0, y1 = 0;
    for (const Json& pt : get(def["blend"], "points")) {  // the frame does not move under a drag
        const Vec2 a = at_of(pt);
        x0 = std::min(x0, a.x);
        x1 = std::max(x1, a.x);
        y0 = std::min(y0, a.y);
        y1 = std::max(y1, a.y);
    }
    const float padX = std::max(0.5f, (x1 - x0) * 0.12f), padY = std::max(0.5f, (y1 - y0) * 0.12f);
    x0 -= padX;
    x1 += padX;
    y0 -= padY;
    y1 += padY;
    const ImVec2 p0 = ImGui::GetCursorScreenPos(), p1(p0.x + w, p0.y + h);
    ImGui::InvisibleButton("##agblend", ImVec2(w, h));
    ed_.at_track("ag:blend:plot");
    const auto screen = [&](Vec2 v) {
        return ImVec2(p0.x + (v.x - x0) / (x1 - x0) * w, two ? p1.y - (v.y - y0) / (y1 - y0) * h : p0.y + h * 0.5f);
    };
    const auto world = [&](ImVec2 s) {
        return Vec2{x0 + (s.x - p0.x) / w * (x1 - x0), two ? y0 + (p1.y - s.y) / h * (y1 - y0) : 0.0f};
    };
    const ImVec2 mouse = ImGui::GetIO().MousePos;
    if (ImGui::IsItemActivated()) {
        blendPoint_ = -1;
        float best = 10.0f * scale_ * 10.0f * scale_;
        for (std::size_t i = 0; i < points.size() && blocked().empty(); ++i) {
            const ImVec2 s = screen(at_of(points[i]));
            const float d = (s.x - mouse.x) * (s.x - mouse.x) + (s.y - mouse.y) * (s.y - mouse.y);
            if (d < best) {
                best = d;
                blendPoint_ = int(i);
            }
        }
        blendDrag_ = blend;
    }
    if (ImGui::IsItemActive()) {
        Vec2 v = world(mouse);
        v.x = std::clamp(std::round(v.x * 20.0f) / 20.0f, x0, x1);
        v.y = std::clamp(std::round(v.y * 20.0f) / 20.0f, y0, y1);
        if (blendPoint_ >= 0 && std::size_t(blendPoint_) < get(def["blend"], "points").size() &&
            ImGui::IsMouseDragging(ImGuiMouseButton_Left, 3.0f)) {  // (the file may have changed under the drag)
            const Vec2 was = at_of(def["blend"]["points"][std::size_t(blendPoint_)]);
            Json b = def["blend"];
            for (std::size_t i = 0; i < b["points"].size(); ++i) {
                Vec2 a = at_of(b["points"][i]);
                if (int(i) == blendPoint_)
                    a = v;
                else if (space == "grid") {  // a grid stays full: its column and its row go along
                    if (a.x == was.x) a.x = v.x;
                    if (a.y == was.y) a.y = v.y;
                } else {
                    continue;
                }
                b["points"][i]["at"] = two ? Json::array({rounded(a.x), rounded(a.y)}) : Json(rounded(a.x));
            }
            blendDrag_ = b;
        } else if (blendPoint_ < 0) {
            previewX_ = v.x;
            previewY_ = v.y;
            previewSet_ = true;
        }
    }
    if (ImGui::IsItemDeactivated() && blendPoint_ >= 0) {
        const int point = blendPoint_;
        blendPoint_ = -1;
        if (blendDrag_ != def["blend"] && std::size_t(point) < points.size()) {
            Json b = blendDrag_;
            if (!two) {  // a ruler's points are written by ascending position
                std::vector<Json> list(b["points"].begin(), b["points"].end());
                std::stable_sort(list.begin(), list.end(),
                                 [&](const Json& a, const Json& c) { return at_of(a).x < at_of(c).x; });
                b["points"] = Json(list);
            }
            write(b);
            return;
        }
    }
    ImDrawList& dl = *ImGui::GetWindowDrawList();
    dl.PushClipRect(p0, p1, true);
    dl.AddRectFilled(p0, p1, ImGui::GetColorU32(ImGuiCol_FrameBg));
    const ImU32 faint = ImGui::GetColorU32(ImGuiCol_Text, 0.25f);
    const ImVec2 zero = screen(Vec2{});
    dl.AddLine(ImVec2(p0.x, zero.y), ImVec2(p1.x, zero.y), faint);
    dl.AddLine(ImVec2(zero.x, p0.y), ImVec2(zero.x, p1.y), faint);
    if (space == "grid")
        for (const Json& pt : points) {
            const ImVec2 s = screen(at_of(pt));
            dl.AddLine(ImVec2(s.x, p0.y), ImVec2(s.x, p1.y), ImGui::GetColorU32(ImGuiCol_Text, 0.12f));
            dl.AddLine(ImVec2(p0.x, s.y), ImVec2(p1.x, s.y), ImGui::GetColorU32(ImGuiCol_Text, 0.12f));
        }
    // the weights at the preview point, or at the parameters of the running game
    Vec2 probe{previewX_, previewY_};
    const Json& values = get(live_, "values");
    if (!previewSet_ && values.is_object())
        probe = Vec2{number(values, text(blend, "x").c_str(), 0), number(values, text(blend, "y").c_str(), 0)};
    std::vector<float> weights;
    if (parsed.points.size() == points.size() && !points.empty() && points.size() <= std::size_t(kMaxBlendPoints) &&
        issues.empty()) {
        weights.resize(points.size());
        anim_blend_weights(parsed, probe.x, probe.y, weights.data());
    }
    for (std::size_t i = 0; i < points.size(); ++i) {
        const ImVec2 s = screen(at_of(points[i]));
        const float weight = i < weights.size() ? weights[i] : 0.0f;
        dl.AddCircleFilled(s, (4.0f + 6.0f * weight) * scale_, int(i) == blendPoint_ ? kSelected : kNodeDim);
        const std::string label = weights.empty() ? text(points[i], "clip")
                                                  : std::format("{} {:.0f}%", text(points[i], "clip"), weight * 100.0f);
        dl.AddText(ImVec2(s.x + 6 * scale_, s.y - ImGui::GetFontSize() - 2), ImGui::GetColorU32(ImGuiCol_Text),
                   label.c_str());
        if (ed_.autotest_) ed_.at_track_at("ag:blend:point" + std::to_string(i), Vec2{s.x, s.y});
    }
    const ImVec2 ps = screen(probe);
    const float r = 6.0f * scale_;
    dl.AddQuadFilled(ImVec2(ps.x, ps.y - r), ImVec2(ps.x + r, ps.y), ImVec2(ps.x, ps.y + r), ImVec2(ps.x - r, ps.y),
                     kActive);
    dl.PopClipRect();
    ImGui::TextDisabled("Preview at %.2f%s. Drag a point, or the plot to try a value.", double(probe.x),
                        two ? std::format(", {:.2f}", probe.y).c_str() : "");
    for (const AnimGraphIssue& issue : issues) {
        ImGui::PushStyleColor(ImGuiCol_Text, issue.warning ? kWarning : kError);
        ImGui::TextWrapped("%s: %s", issue.pointer.c_str(), issue.message.c_str());
        ImGui::PopStyleColor();
    }

    // the points as rows
    for (std::size_t i = 0; i < points.size(); ++i) {
        ImGui::PushID(int(i));
        const float cell = std::max(60.0f, (ImGui::GetContentRegionAvail().x - ImGui::GetFrameHeight() * 2) / 3.0f);
        ImGui::SetNextItemWidth(cell);
        std::string clip;
        if (draw_name_combo("##clip", clips, text(points[i], "clip"), clip)) {
            Json b = blend;
            b["points"][i]["clip"] = clip;
            write(b);
        }
        tip("The clip of this point.");
        ImGui::SameLine();
        const Vec2 a = at_of(points[i]);
        float v = 0;
        ImGui::SetNextItemWidth(two ? cell * 0.55f : cell);
        if (commit_float("##x", a.x, v)) {
            Json b = blend;
            b["points"][i]["at"] = two ? Json::array({rounded(v), rounded(a.y)}) : Json(rounded(v));
            write(b);
        }
        tip("Position along X.");
        if (two) {
            ImGui::SameLine();
            ImGui::SetNextItemWidth(cell * 0.55f);
            if (commit_float("##y", a.y, v)) {
                Json b = blend;
                b["points"][i]["at"] = Json::array({rounded(a.x), rounded(v)});
                write(b);
            }
            tip("Position along Y.");
        }
        ImGui::SameLine();
        ImGui::SetNextItemWidth(cell * 0.55f);
        if (commit_float("##speed", number(points[i], "speed", 1.0f), v, 0.01f, 0.01f, 100.0f)) {
            Json b = blend;
            b["points"][i]["speed"] = rounded(v);
            write(b);
        }
        tip("Playback speed of this point (0.01 to 100).");
        ImGui::SameLine();
        ImGui::BeginDisabled(points.size() <= 1);
        if (ImGui::SmallButton("x")) {
            Json b = blend;
            b["points"].erase(i);
            write(b);
        }
        ImGui::EndDisabled();
        tip("Remove this point (undo brings it back).");
        ed_.at_track("ag:blend:remove" + std::to_string(i), points.size() > 1);
        ImGui::PopID();
    }
    const std::string clip = clips.empty() ? name : clips.front();
    const bool room = points.size() < std::size_t(kMaxBlendPoints);
    const auto axis = [&](bool y) {
        std::set<float> values;
        for (const Json& pt : points) values.insert(y ? at_of(pt).y : at_of(pt).x);
        return values;
    };
    ImGui::BeginDisabled(!room || !blocked().empty());
    if (space == "grid") {
        for (const bool row : {false, true}) {
            if (row) ImGui::SameLine();
            if (ImGui::Button(row ? "Add row" : "Add column")) {
                Json b = blend;
                const std::set<float> mine = axis(row), other = axis(!row);
                const float next = mine.empty() ? 0.0f : *mine.rbegin() + 1.0f;
                for (const float o : other)
                    b["points"].push_back(Json::object({{"clip", clip},
                                                        {"at", row ? Json::array({rounded(o), rounded(next)})
                                                                   : Json::array({rounded(next), rounded(o)})}}));
                write(b);
            }
            tip("A grid needs a point at every crossing: this adds a full line of them.");
        }
    } else {
        if (ImGui::Button("Add point")) {
            Json b = blend;
            const std::set<float> xs = axis(false);
            const float next = xs.empty() ? 0.0f : *xs.rbegin() + 1.0f;
            b["points"].push_back(
                Json::object({{"clip", clip}, {"at", two ? Json::array({rounded(next), 0.0}) : Json(rounded(next))}}));
            write(b);
        }
        tip("Another clip in the blend.");
    }
    ImGui::EndDisabled();
    ed_.at_track("ag:blend:add", room);
}

void AnimGraphPanel::draw_transition_inspector(int index) {
    AnimGraphModel& m = *model_;
    const Json& all = m.level_transitions();
    if (index < 0 || index >= int(all.size())) return;
    const Json t = all[std::size_t(index)];  // a copy: an edit reloads the document
    const auto set = [&](const Json& fields) {
        const AnimGraphEdit e = m.set_transition(index, fields);
        const bool ok = commit(e);
        whenError_ = ok ? std::string() : e.error;
        return ok;
    };
    const std::string onExit = text(t, "onExit");
    const std::string from = !onExit.empty() ? onExit : text(t, "from").empty() ? "*" : text(t, "from");
    ImGui::TextWrapped("%s -> %s", from == "*" ? "any state" : from.c_str(), text(t, "to").c_str());
    if (!onExit.empty()) ImGui::TextDisabled("Taken when the machine '%s' exits.", onExit.c_str());
    ImGui::TextDisabled("Tried %d of %d of this level.", index + 1, int(all.size()));
    ImGui::BeginDisabled(index == 0);
    if (ImGui::Button("Try earlier") && commit(m.move_transition(index, index - 1))) transition_ = index - 1;
    ImGui::EndDisabled();
    tip("The first transition that holds is taken: move this one up.");
    ed_.at_track("ag:trans:up", index > 0);
    ImGui::SameLine();
    ImGui::BeginDisabled(index + 1 >= int(all.size()));
    if (ImGui::Button("Try later") && commit(m.move_transition(index, index + 1))) transition_ = index + 1;
    ImGui::EndDisabled();
    tip("Move this one down.");
    ed_.at_track("ag:trans:down", index + 1 < int(all.size()));

    const float labelW = ImGui::CalcTextSize("Exit time  ").x;
    ImGui::PushItemWidth(std::max(80.0f, ImGui::GetContentRegionAvail().x - labelW));
    std::vector<std::string> targets;
    for (const AnimViewNode& n : m.view().nodes)
        if (n.is_state() || n.kind == AnimNodeKind::Exit) targets.push_back(n.name);
    if (!m.machine().empty()) {
        if (std::find(targets.begin(), targets.end(), "exit") == targets.end()) targets.push_back("exit");
        const Json& top = get(m.doc(), "states");
        if (top.is_object())
            for (auto it = top.begin(); it != top.end(); ++it) targets.push_back("/" + it.key());
    }
    std::string to;
    if (draw_name_combo("To", targets, text(t, "to"), to)) set(Json::object({{"to", to}}));
    tip("Where it goes: a state of this level, 'exit', or a path from the outermost level with a leading /.");
    ed_.at_track("ag:trans:to");

    ImGui::TextUnformatted("When");
    const std::string stored = text(t, "when");
    ImGui::SetNextItemWidth(-1);
    if (draw_condition("##agwhen", whenBuf_, stored))
        set(Json::object({{"when", whenBuf_.empty() ? Json() : Json(whenBuf_)}}));
    if (!whenError_.empty()) {
        ImGui::PushStyleColor(ImGuiCol_Text, kError);
        ImGui::TextWrapped("%s", whenError_.c_str());
        ImGui::PopStyleColor();
    }
    bool finish = flag(t, "onFinish");
    if (ImGui::Checkbox("On finish", &finish)) set(Json::object({{"onFinish", finish ? Json(true) : Json()}}));
    tip("Taken when a clip that does not loop has ended.");
    ed_.at_track("ag:trans:finish");
    bool exit = t.contains("exitTime");
    float v = 0;
    if (ImGui::Checkbox("Exit time", &exit)) set(Json::object({{"exitTime", exit ? Json(1.0) : Json()}}));
    tip("Only after the source has played this many cycles (1 = one full clip).");
    ed_.at_track("ag:trans:exittime");
    if (exit) {
        ImGui::SameLine();
        ImGui::SetNextItemWidth(-1);
        if (commit_float("##exit", number(t, "exitTime", 1.0f), v, 0.01f, 0.0f, 100.0f))
            set(Json::object({{"exitTime", rounded(v)}}));
        tip("Cycles since the source was entered: 0.75, or 1.5 for the middle of the second.");
        ed_.at_track("ag:trans:exitvalue");
    }

    ImGui::SeparatorText("Fade");
    const Json& fade = get(t, "fade");
    const float time = fade.is_number() ? fade.get<float>() : number(fade, "time", 0.2f);
    const bool frozen = text(fade, "from") == "frozen";
    std::string curve = text(t, "curve");
    if (curve.empty()) curve = text(fade, "curve");
    if (curve.empty()) curve = "linear";
    const auto set_fade = [&](float seconds, const std::string& shape, bool hold) {
        set(Json::object(
            {{"fade", hold ? Json::object({{"time", rounded(seconds)}, {"from", "frozen"}}) : Json(rounded(seconds))},
             {"curve", shape == "linear" ? Json() : Json(shape)}}));
    };
    if (commit_float("Seconds", time, v, 0.005f, 0.0f, 60.0f)) set_fade(v, curve, frozen);
    tip("How long the two states are mixed.");
    ed_.at_track("ag:trans:fade");
    if (ImGui::BeginCombo("Curve", curve.c_str())) {
        for (const std::string& name : clip_ease_names()) {
            if (ImGui::Selectable(name.c_str(), name == curve) && name != curve) set_fade(time, name, frozen);
            ed_.at_track("ag:curve:" + name);
        }
        ImGui::EndCombo();
    }
    tip("How the weight goes from 0 to 1.");
    ed_.at_track("ag:trans:curve");
    {  // the curve drawn
        const float w = std::max(60.0f, ImGui::CalcItemWidth()), h = 32.0f * scale_;
        const ImVec2 p0 = ImGui::GetCursorScreenPos();
        ImGui::Dummy(ImVec2(w, h));
        ImDrawList& dl = *ImGui::GetWindowDrawList();
        dl.AddRectFilled(p0, ImVec2(p0.x + w, p0.y + h), ImGui::GetColorU32(ImGuiCol_FrameBg));
        const std::vector<std::string>& names = clip_ease_names();
        const auto found = std::find(names.begin(), names.end(), curve);
        const int ease = found == names.end() ? 0 : int(found - names.begin());
        ImVec2 line[33];
        for (int i = 0; i <= 32; ++i) {
            const float x = float(i) / 32.0f;
            line[i] = ImVec2(p0.x + x * w, p0.y + h - std::clamp(clip_ease(ease, x), -0.2f, 1.2f) * h);
        }
        dl.PushClipRect(p0, ImVec2(p0.x + w, p0.y + h), true);
        dl.AddPolyline(line, 33, kActive, ImDrawFlags_None, 1.5f);
        dl.PopClipRect();
    }
    bool hold = frozen;
    if (ImGui::Checkbox("From a frozen pose", &hold)) set_fade(time, curve, hold);
    tip("Fade from the pose on screen, which stops moving: no jump when a fade is cut.");
    ed_.at_track("ag:trans:frozen");
    bool sync = flag(t, "sync");
    if (ImGui::Checkbox("Sync", &sync)) set(Json::object({{"sync", sync ? Json(true) : Json()}}));
    tip("The target starts where the source was in its cycle (by sync markers).");
    ed_.at_track("ag:trans:sync");
    ImGui::BeginDisabled(sync);
    if (commit_float("Offset", number(t, "offset", 0.0f), v, 0.01f, 0.0f, 100.0f))
        set(Json::object({{"offset", v == 0.0f ? Json() : Json(rounded(v))}}));
    ImGui::EndDisabled();
    tip("The new state starts this many cycles in (not with sync).");
    ed_.at_track("ag:trans:offset", !sync);
    const std::string interrupt = text(t, "interrupt").empty() ? "destination" : text(t, "interrupt");
    if (ImGui::BeginCombo("Cut by", interrupt.c_str())) {
        for (const char* i : {"destination", "source", "any", "none"}) {
            if (ImGui::Selectable(i, interrupt == i) && interrupt != i)
                set(Json::object({{"interrupt", std::strcmp(i, "destination") == 0 ? Json() : Json(i)}}));
            ed_.at_track(std::string("ag:interrupt:") + i);
        }
        ImGui::EndCombo();
    }
    tip("Which transitions may interrupt this fade: the new state's, the old state's, both or none.");
    ed_.at_track("ag:trans:interrupt");
    ImGui::PopItemWidth();
    ImGui::Separator();
    if (ImGui::Button("Delete transition")) delete_selection();
    tip("Removes it (Del). Undo brings it back.");
    ed_.at_track("ag:trans:delete");
}

void AnimGraphPanel::draw_level_inspector() {
    AnimGraphModel& m = *model_;
    const std::string machine = m.machine();
    if (machine.empty())
        ImGui::TextUnformatted(m.layer().empty() ? "Base machine" : ("Layer " + m.layer()).c_str());
    else
        ImGui::Text("Machine %s", machine.c_str());
    std::vector<std::string> states;
    for (const AnimViewNode& n : m.view().nodes)
        if (n.is_state()) states.push_back(n.name);
    ImGui::TextDisabled("%d states, %d transitions. Click one to edit it.", int(states.size()),
                        int(m.level_transitions().size()));

    const Json entry = m.level_entry();
    if (!machine.empty() && entry.is_array()) {  // tried in order; the last has no condition
        ImGui::SeparatorText("Entry choices");
        for (std::size_t i = 0; i < entry.size(); ++i) {
            ImGui::PushID(int(i));
            std::string when = text(entry[i], "when");
            ImGui::SetNextItemWidth(ImGui::GetContentRegionAvail().x * 0.5f);
            if (commit_text("##when", when, text(entry[i], "when"), "otherwise")) {
                Json e = entry;
                if (when.empty())
                    e[i].erase("when");
                else
                    e[i]["when"] = when;
                commit(m.set_machine(Json::object({{"entry", e}})));
            }
            tip("The condition of this choice; the last one has none.");
            ImGui::SameLine();
            ImGui::SetNextItemWidth(-ImGui::GetFrameHeight() - 4);
            std::string to;
            if (draw_name_combo("##to", states, text(entry[i], "to"), to)) {
                Json e = entry;
                e[i]["to"] = to;
                commit(m.set_machine(Json::object({{"entry", e}})));
            }
            tip("Where the machine starts when the condition holds.");
            ImGui::SameLine();
            if (ImGui::SmallButton("x")) {
                Json e = entry;
                e.erase(i);
                commit(
                    m.set_machine(Json::object({{"entry", e.size() == 1 && !e[0].contains("when") ? e[0]["to"] : e}})));
            }
            tip("Remove this choice.");
            ImGui::PopID();
        }
        if (ImGui::Button("Add choice") && !states.empty()) {
            Json e = entry;
            const std::vector<std::string> numbers = param_names();
            e.insert(e.begin(),
                     Json::object({{"when", numbers.empty() ? "go" : numbers.front()}, {"to", states.front()}}));
            commit(m.set_machine(Json::object({{"entry", e}})));
        }
        tip("Another conditional start, tried before the others.");
    } else if (!states.empty()) {
        std::string start;
        for (const AnimViewNode& n : m.view().nodes)
            if (n.start) start = n.name;
        std::string to;
        if (draw_name_combo(machine.empty() ? "Start" : "Entry", states, start, to)) commit(m.set_start(to));
        tip("The state this level starts in.");
        ed_.at_track("ag:level:start");
        if (!machine.empty() && ImGui::Button("Choose by conditions")) {
            const std::vector<std::string> names = param_names();
            commit(m.set_machine(Json::object(
                {{"entry", Json::array({Json::object({{"when", names.empty() ? "go" : names.front()}, {"to", start}}),
                                        Json::object({{"to", start}})})}})));
        }
        if (!machine.empty()) {
            tip("Start in one state or another by conditions.");
            ed_.at_track("ag:level:conditions");
        }
    }
    if (!machine.empty()) {
        const Json* def = m.state_def(machine);
        bool history = def && flag(*def, "history");
        if (ImGui::Checkbox("History", &history))
            commit(m.set_machine(Json::object({{"history", history ? Json(true) : Json()}})));
        tip("The machine starts in the state that was last left, once it has been in one.");
        ed_.at_track("ag:level:history");
        if (ImGui::Button("Up one level")) go_up();
        tip("Leave this machine (Esc).");
        ed_.at_track("ag:level:up");
    }
    ImGui::Separator();
    const Vec2 at = to_graph(originX_ + width_ * 0.35f, originY_ + height_ * 0.45f);
    if (ImGui::Button("Add clip state")) add_state(AnimNodeKind::Clip, at);
    tip("A state that plays one clip (N).");
    ed_.at_track("ag:level:clip");
    fit_same_line("Add blend space");
    if (ImGui::Button("Add blend space")) add_state(AnimNodeKind::Blend, at);
    tip("A state that mixes clips by parameters.");
    ed_.at_track("ag:level:blend");
    fit_same_line("Add machine");
    if (ImGui::Button("Add machine")) add_state(AnimNodeKind::Machine, at);
    tip("A state with states of its own.");
    ed_.at_track("ag:level:machine");

    ImGui::Separator();
    if (!m.entity().empty()) {
        if (extractPath_.empty()) {
            const Entity e = ed_.world().find_by_id(m.entity());
            std::string stem = e.is_null() ? "graph" : lower_str(ed_.world().info(e).name);
            for (char& c : stem)
                if (!std::isalnum(static_cast<unsigned char>(c))) c = '_';
            extractPath_ = "anim/" + stem + ".animgraph.json";
        }
        ImGui::TextWrapped("To share this machine between entities, move it to a graph file.");
        ImGui::SetNextItemWidth(-1);
        ImGui::InputText("##agextract", &extractPath_);
        tip("The new *.animgraph.json, in the project.");
        ed_.at_track("ag:extract:path");
        if (ImGui::Button("Move to a graph file")) {
            const std::string graph = extractPath_, entity = m.entity();
            if (commit(m.run("animator.extract", Json::object({{"entity", entity}, {"graph", graph}}))))
                open(graph, "", entity);
        }
        tip("animator.extract: writes the file, points the Animator at it and empties the inline fields.");
        ed_.at_track("ag:extract");
    } else if (const std::string id = live_entity(); !id.empty()) {
        const Entity e = ed_.world().find_by_id(id);
        if (ImGui::Button("Edit the entity's inline fields")) {
            open("", id);
            return;
        }
        tip(("What '" + ed_.world().info(e).name + "' adds to this file or replaces by name.").c_str());
        ed_.at_track("ag:level:inline");
    }
}

void AnimGraphPanel::draw_selection_tab() {
    if (transition_ >= 0) {
        draw_transition_inspector(transition_);
        return;
    }
    if (selected_.size() == 1) {
        const AnimView& v = model_->view();
        const int i = v.find_name(selected_.front());
        if (i >= 0 && v.nodes[std::size_t(i)].is_state()) {
            draw_state_inspector(std::string(selected_.front()));
            return;
        }
        if (i >= 0 && v.nodes[std::size_t(i)].kind == AnimNodeKind::Entry) {
            ImGui::TextWrapped("Where this level starts. Drag from its dot to a state to start there.");
            return;
        }
        if (i >= 0 && v.nodes[std::size_t(i)].kind == AnimNodeKind::Any) {
            ImGui::TextWrapped("Transitions from 'any state' are tried whatever state of this level plays. Drag from "
                               "its dot to a state to add one.");
            return;
        }
        if (i >= 0 && v.nodes[std::size_t(i)].kind == AnimNodeKind::Exit) {
            ImGui::TextWrapped("A transition to 'exit' leaves this machine; the level above says where to with a "
                               "transition made from the machine's node ('When the machine exits').");
            return;
        }
    }
    if (selected_.size() > 1) {
        ImGui::Text("%d states selected", int(selected_.size()));
        if (ImGui::Button("Duplicate")) duplicate_selection();
        tip("Copies of them, with the transitions among them (Ctrl+D).");
        ImGui::SameLine();
        if (ImGui::Button("Copy")) copy_selection();
        tip("As text, for this or another graph (Ctrl+C).");
        ImGui::SameLine();
        if (ImGui::Button("Delete")) delete_selection();
        tip("Removes them and their transitions (Del). Undo brings them back.");
        ed_.at_track("ag:many:delete");
        return;
    }
    draw_level_inspector();
}

// ----------------------------------------------------------------------------------------------------------- parameters --
void AnimGraphPanel::draw_params_tab() {
    AnimGraphModel& m = *model_;
    const bool running = ed_.play_ != PlayState::Edit && live_.is_object();
    const std::string live = running ? text(live_, "entity") : std::string();
    const Json params = get(m.doc(), "params").is_object() ? get(m.doc(), "params") : Json::object();
    if (params.empty()) ImGui::TextDisabled("No parameters yet.");
    const float nameW = ImGui::GetContentRegionAvail().x * 0.42f;
    for (auto it = params.begin(); it != params.end(); ++it) {
        const std::string name = it.key();
        ImGui::PushID(name.c_str());
        ImGui::AlignTextToFramePadding();
        ImGui::TextUnformatted(name.c_str());
        ImGui::SameLine(nameW);
        ImGui::SetNextItemWidth(-ImGui::GetFrameHeight() - ImGui::GetStyle().ItemSpacing.x * 2);
        if (running) {  // the value the game has now
            const Json& values = get(live_, "values");
            const Json now = values.is_object() && values.contains(name) ? values[name] : it.value();
            Json next;
            if (it->is_boolean()) {
                bool b = now.is_boolean() ? now.get<bool>() : now.is_number() && now.get<double>() != 0;
                if (ImGui::Checkbox("##v", &b)) next = b;
            } else {
                float v = now.is_number() ? now.get<float>() : 0.0f;
                if (ImGui::DragFloat("##v", &v, 0.05f)) next = rounded(v);
            }
            tip("The running game's value (animator.set): not saved.");
            ed_.at_track("ag:param:" + name);
            if (!next.is_null()) {
                const CommandResult r = ed_.engine_->commands().call(
                    "animator.set", Json::object({{"entity", live}, {"name", name}, {"value", next}}));
                if (!r.ok) ed_.notify(command_error_text(r.error), 2);
            }
        } else {
            ImGui::BeginDisabled(!blocked().empty());
            if (it->is_boolean()) {
                bool b = it->get<bool>();
                if (ImGui::Checkbox("##v", &b)) commit(m.set_param(name, b));
            } else {
                float v = 0;
                if (commit_float("##v", it->is_number() ? it->get<float>() : 0.0f, v, 0.05f))
                    commit(m.set_param(name, rounded(v)));
            }
            tip("The value it starts with.");
            ed_.at_track("ag:param:" + name);
            ImGui::SameLine();
            if (ImGui::SmallButton("x")) commit(m.remove_param(name));
            tip("Remove it. Refused while something reads it.");
            ed_.at_track("ag:param:remove:" + name);
            ImGui::EndDisabled();
        }
        ImGui::PopID();
    }
    if (running) {
        std::set<std::string> triggers;
        collect_triggers(m.doc(), 0, triggers);
        for (auto it = params.begin(); it != params.end(); ++it) triggers.erase(it.key());
        ImGui::SeparatorText("Triggers");
        const auto fire = [&](const std::string& name) {
            const CommandResult r =
                ed_.engine_->commands().call("animator.trigger", Json::object({{"entity", live}, {"name", name}}));
            if (!r.ok) ed_.notify(command_error_text(r.error), 2);
        };
        for (const std::string& t : triggers) {
            fit_same_line(t.c_str());
            if (ImGui::Button(t.c_str())) fire(t);
            tip("Raise this trigger in the next step (animator.trigger).");
            ed_.at_track("ag:trigger:" + t);
        }
        return;
    }
    ImGui::Separator();
    ImGui::BeginDisabled(!blocked().empty());
    ImGui::SetNextItemWidth(nameW);
    ImGui::InputTextWithHint("##agnewparam", "new parameter", &newParam_);
    tip("A name for conditions, speeds and blend spaces.");
    ed_.at_track("ag:param:name");
    ImGui::SameLine();
    ImGui::Checkbox("Boolean", &newParamBool_);
    tip("On/off instead of a number.");
    ImGui::SameLine();
    const bool can = !newParam_.empty() && !params.contains(newParam_);
    ImGui::BeginDisabled(!can);
    if (ImGui::Button("Add") && commit(m.set_param(newParam_, newParamBool_ ? Json(false) : Json(0.0))))
        newParam_.clear();
    ImGui::EndDisabled();
    tip("Declare the parameter.");
    ed_.at_track("ag:param:add", can);
    ImGui::EndDisabled();
}

// --------------------------------------------------------------------------------------------------------------- layers --
void AnimGraphPanel::draw_layers_tab() {
    AnimGraphModel& m = *model_;
    const Json layers = get(m.doc(), "layers").is_array() ? get(m.doc(), "layers") : Json::array();
    const auto show = [&](const std::string& name) {
        if (name == m.layer()) return;
        m.show_layer(name);
        forget_selection();
        fitNext_ = true;
        checkWanted_ = false;
        marksGeneration_ = 0;
    };
    ImGui::TextDisabled("Applied from the top down, each over the one before.");
    if (ImGui::Selectable("Base", m.layer().empty())) show("");
    tip("The base machine of the Animator.");
    ed_.at_track("ag:layer:base");
    const bool can = blocked().empty();  // a layer can always be looked at; only changing the list needs this
    for (std::size_t i = 0; i < layers.size(); ++i) {
        const std::string name =
            text(layers[i], "name").empty() ? "layer" + std::to_string(i) : text(layers[i], "name");
        ImGui::PushID(int(i));
        const std::string mode = text(layers[i], "mode").empty() ? "override" : text(layers[i], "mode");
        const Json& weight = get(layers[i], "weight");
        const Json& mask = get(layers[i], "mask");
        const std::string summary =
            std::format("{}  [{}, {}, {}]", name, mode,
                        weight.is_string() ? weight.get<std::string>()
                                           : std::format("{:.2f}", weight.is_number() ? weight.get<double>() : 1.0),
                        mask.is_string() ? mask.get<std::string>()
                        : mask.is_null() ? "all bones"
                                         : "own mask");
        const float buttons = ImGui::GetFrameHeight() * 3 + ImGui::GetStyle().ItemSpacing.x * 3;
        if (ImGui::Selectable(summary.c_str(), m.layer() == name, ImGuiSelectableFlags_None,
                              ImVec2(ImGui::GetContentRegionAvail().x - buttons, 0)))
            show(name);
        tip("Show this layer's machine and settings: name [mode, weight, mask].");
        ed_.at_track("ag:layer:" + name);
        ImGui::SameLine();
        ImGui::BeginDisabled(!can || i == 0);
        if (ImGui::ArrowButton("up", ImGuiDir_Up)) commit(m.move_layer(name, int(i) - 1));
        ImGui::EndDisabled();
        tip("Apply earlier.");
        ImGui::SameLine();
        ImGui::BeginDisabled(!can || i + 1 >= layers.size());
        if (ImGui::ArrowButton("down", ImGuiDir_Down)) commit(m.move_layer(name, int(i) + 1));
        ImGui::EndDisabled();
        tip("Apply later, over the ones before.");
        ImGui::SameLine();
        ImGui::BeginDisabled(!can);
        if (ImGui::SmallButton("x")) commit(m.remove_layer(name));
        ImGui::EndDisabled();
        tip("Remove the layer (undo brings it back).");
        ed_.at_track("ag:layer:remove:" + name, can);
        ImGui::PopID();
    }
    ImGui::SetNextItemWidth(ImGui::GetContentRegionAvail().x * 0.6f);
    ImGui::BeginDisabled(!can);
    ImGui::InputTextWithHint("##agnewlayer", "new layer", &newLayer_);
    ImGui::EndDisabled();
    tip("The name scripts use in playLayer and setLayerWeight.");
    ed_.at_track("ag:layer:name");
    ImGui::SameLine();
    bool taken = newLayer_.empty();
    for (const Json& l : layers) taken = taken || text(l, "name") == newLayer_;
    ImGui::BeginDisabled(!can || taken);
    if (ImGui::Button("Add layer")) {
        const std::vector<std::string> clips = clip_names();
        const std::string name = newLayer_;
        if (commit(m.set_layer(name, Json::object({{"clip", clips.empty() ? name : clips.front()}})))) {
            newLayer_.clear();
            show(name);
        }
    }
    ImGui::EndDisabled();
    tip("A new layer over the others, playing a clip.");
    ed_.at_track("ag:layer:add", can && !taken);

    if (!m.layer().empty()) {
        const Json def = m.layer_def();
        if (def.is_object()) {
            ImGui::BeginDisabled(!blocked().empty());
            draw_layer(def);
            ImGui::EndDisabled();
        }
    }
}

void AnimGraphPanel::draw_layer(const Json& layer) {
    AnimGraphModel& m = *model_;
    const std::string name = m.layer();
    const auto set = [&](const Json& fields) { commit(m.set_layer(name, fields)); };
    ImGui::SeparatorText(name.c_str());
    const float labelW = ImGui::CalcTextSize("Weight by  ").x;
    ImGui::PushItemWidth(std::max(80.0f, ImGui::GetContentRegionAvail().x - labelW));
    std::string rename = name;
    if (commit_text("Name", rename, name) && !rename.empty()) set(Json::object({{"name", rename}}));
    tip("Renames the layer.");
    const std::string mode = text(layer, "mode").empty() ? "override" : text(layer, "mode");
    if (ImGui::BeginCombo("Mode", mode.c_str())) {
        for (const char* o : {"override", "additive"}) {
            if (ImGui::Selectable(o, mode == o) && mode != o) set(Json::object({{"mode", o}}));
            ed_.at_track(std::string("ag:layer:mode:") + o);
        }
        ImGui::EndCombo();
    }
    tip("override replaces the pose below; additive adds its change on top.");
    ed_.at_track("ag:layer:mode");
    const std::string space = text(layer, "space").empty() ? "local" : text(layer, "space");
    if (ImGui::BeginCombo("Space", space.c_str())) {
        for (const char* o : {"local", "model"})
            if (ImGui::Selectable(o, space == o) && space != o) set(Json::object({{"space", o}}));
        ImGui::EndCombo();
    }
    tip("local turns with the body below; model keeps pointing where the clip says.");
    const Json& weight = get(layer, "weight");
    const std::vector<std::string> params = param_names();
    if (ImGui::BeginCombo("Weight by", weight.is_string() ? weight.get<std::string>().c_str() : "a number")) {
        if (ImGui::Selectable("a number", !weight.is_string()) && weight.is_string())
            set(Json::object({{"weight", 1.0}}));
        for (const std::string& p : params)
            if (ImGui::Selectable(p.c_str(), weight.is_string() && weight.get<std::string>() == p))
                set(Json::object({{"weight", p}}));
        ImGui::EndCombo();
    }
    tip("A fixed weight, or a parameter's value.");
    float v = 0;
    if (!weight.is_string()) {
        if (commit_float("Weight", number(layer, "weight", 1.0f), v, 0.01f, 0.0f, 1.0f))
            set(Json::object({{"weight", rounded(std::clamp(v, 0.0f, 1.0f))}}));
        tip("0 is off, 1 full.");
        ed_.at_track("ag:layer:weight");
    }
    if (commit_float("Speed", number(layer, "speed", 1.0f), v)) set(Json::object({{"speed", rounded(v)}}));
    tip("Playback speed of the layer.");
    const std::string sync = text(layer, "sync");
    if (ImGui::BeginCombo("Sync to", sync.empty() ? "(its own time)" : sync.c_str())) {
        if (ImGui::Selectable("(its own time)", sync.empty()) && !sync.empty()) set(Json::object({{"sync", nullptr}}));
        if (ImGui::Selectable("base", sync == "base")) set(Json::object({{"sync", "base"}}));
        for (const Json& other : get(m.doc(), "layers"))
            if (const std::string n = text(other, "name"); !n.empty() && n != name)
                if (ImGui::Selectable(n.c_str(), sync == n)) set(Json::object({{"sync", n}}));
        ImGui::EndCombo();
    }
    tip("Copy the place in the cycle of the base or of another layer.");
    const bool machine = get(layer, "states").is_object() && !get(layer, "states").empty();
    if (!machine && !get(layer, "blend").is_object()) {
        std::string clip;
        if (draw_name_combo("Clip", clip_names(), text(layer, "clip"), clip)) set(Json::object({{"clip", clip}}));
        tip("The clip the layer plays; none waits for playLayer.");
        if (clip_additive(text(layer, "clip"))) ImGui::TextDisabled("An additive clip.");
        if (ImGui::Button("Make it a state machine")) {
            const std::vector<std::string> clips = clip_names();
            const std::string first = !text(layer, "clip").empty() ? text(layer, "clip")
                                      : clips.empty()              ? "idle"
                                                                   : clips.front();
            set(Json::object(
                {{"states", Json::object({{"idle", Json::object({{"clip", first}})}})}, {"clip", nullptr}}));
        }
        tip("States and transitions of its own, on the diagram.");
        ed_.at_track("ag:layer:machine");
    } else {
        ImGui::TextDisabled(machine ? "Its states are on the diagram." : "It plays a blend.");
    }
    bool loop = flag(layer, "loop", true);
    if (ImGui::Checkbox("Loop", &loop)) set(Json::object({{"loop", loop}}));
    tip("Whether its clip loops; unset, the clip's own.");
    ImGui::SameLine();
    bool root = flag(layer, "root");
    if (ImGui::Checkbox("Root motion", &root)) set(Json::object({{"root", root ? Json(true) : Json()}}));
    tip("Its root motion replaces the base's, by its weight.");
    ImGui::PopItemWidth();
    draw_mask(layer);
}

void AnimGraphPanel::draw_mask(const Json& layer) {
    AnimGraphModel& m = *model_;
    const std::string name = m.layer();
    const Json masks = get(m.doc(), "masks").is_object() ? get(m.doc(), "masks") : Json::object();
    const Json value = get(layer, "mask");
    const std::string named = value.is_string() ? value.get<std::string>() : std::string();
    ImGui::SeparatorText("Bone mask");
    const std::string current = value.is_null() ? "every bone" : named.empty() ? "this layer's own" : named;
    ImGui::SetNextItemWidth(-1);
    if (ImGui::BeginCombo("##agmask", current.c_str())) {
        if (ImGui::Selectable("every bone", value.is_null()) && !value.is_null())
            commit(m.set_layer(name, Json::object({{"mask", nullptr}})));
        if (ImGui::Selectable("this layer's own", !value.is_null() && named.empty()) && !named.empty())
            commit(m.set_layer(name, Json::object({{"mask", get(masks, named.c_str())}})));
        ed_.at_track("ag:mask:own");
        for (auto it = masks.begin(); it != masks.end(); ++it) {
            if (ImGui::Selectable(it.key().c_str(), named == it.key()) && named != it.key())
                commit(m.set_layer(name, Json::object({{"mask", it.key()}})));
            ed_.at_track("ag:mask:" + it.key());
        }
        ImGui::EndCombo();
    }
    tip("The bones this layer drives: all of them, a named mask of the file or one of its own.");
    ed_.at_track("ag:mask");

    Json mask = !named.empty() ? get(masks, named.c_str()) : value;
    if (mask.is_null()) mask = Json::object();
    if (mask.is_array()) mask = Json::object({{"bones", mask}});
    if (!mask.is_object()) return;
    const auto write = [&](const Json& next) {
        if (!named.empty())
            commit(m.set_mask(named, next));
        else
            commit(m.set_layer(name, Json::object({{"mask", next}})));
    };
    if (!named.empty()) ImGui::TextDisabled("A named mask: every layer that uses it changes.");

    // the model whose bones are listed: the watched entity's, else one picked here
    std::string rig;
    if (const std::string id = live_entity(); !id.empty()) {
        World& w = ed_.world();
        const Entity e = w.find_by_id(id);
        const Animator* a = w.get<Animator>(e);
        if (a && !a->model.empty()) rig = a->model;
        if (rig.empty() && a) rig = a->rt.skeletonPath;
        if (const MeshRenderer* mesh = w.get<MeshRenderer>(e); rig.empty() && mesh)
            if (mesh->mesh.ends_with(".glb") || mesh->mesh.ends_with(".gltf")) rig = mesh->mesh;
    }
    if (rig.empty()) {
        rig = skeletonPath_;
        ImGui::SetNextItemWidth(-1);
        if (ImGui::BeginCombo("##agrig", rig.empty() ? "Pick a model to list its bones" : rig.c_str())) {
            if (ImGui::IsWindowAppearing()) rigFiles_ = project_files(ed_.projectDir_, {".glb", ".gltf"});
            for (const std::string& f : rigFiles_) {
                if (ImGui::Selectable(f.c_str(), f == rig)) skeletonPath_ = f;
                ed_.at_track("ag:rig:" + f);
            }
            ImGui::EndCombo();
        }
        tip("The rigged model whose bones the tree lists.");
        ed_.at_track("ag:rig");
        rig = skeletonPath_;
    }
    if (!rig.empty() && (rig != skeletonPath_ || (!skeleton_ && skeletonError_.empty()))) {
        skeletonPath_ = rig;
        skeleton_.reset();
        skeletonError_.clear();
        if (auto safe = fs::normalize_checked(rig); safe.ok()) {
            if (auto loaded = load_skeleton(*safe); loaded.ok())
                skeleton_ = *loaded;
            else
                skeletonError_ = loaded.error().to_string();
        } else {
            skeletonError_ = safe.error().to_string();
        }
    }
    if (!skeletonError_.empty()) ImGui::TextWrapped("%s", skeletonError_.c_str());

    if (skeleton_) {
        const SkeletonAsset& sk = *skeleton_;
        AnimMaskDef def;
        read_anim_mask(mask, "", def);
        std::vector<float> weights;
        const std::vector<AnimGraphIssue> issues = anim_mask_weights(sk, def, "", weights);
        const std::size_t count = std::min(sk.nodes.size(), weights.size());
        std::vector<std::vector<int>> children(count);
        std::vector<int> roots;
        for (std::size_t i = 0; i < count; ++i) {
            const int parent = sk.nodes[i].parent;
            if (parent >= 0 && std::size_t(parent) < count)
                children[std::size_t(parent)].push_back(int(i));
            else
                roots.push_back(int(i));
        }
        // how many bones of each subtree are in
        std::vector<int> in(count), total(count);
        const std::function<void(int, int)> sum = [&](int i, int depth) {
            const auto at = std::size_t(i);
            total[at] = 1;
            in[at] = weights[at] > 0 ? 1 : 0;
            if (depth > 256) return;
            for (const int c : children[at]) {
                sum(c, depth + 1);
                total[at] += total[std::size_t(c)];
                in[at] += in[std::size_t(c)];
            }
        };
        for (const int r : roots) sum(r, 0);
        const auto names_under = [&](int i) {
            std::set<std::string> out;
            std::vector<int> stack{i};
            while (!stack.empty() && out.size() <= count) {
                const int at = stack.back();
                stack.pop_back();
                out.insert(sk.nodes[std::size_t(at)].name);
                for (const int c : children[std::size_t(at)]) stack.push_back(c);
            }
            return out;
        };
        const auto without_names = [](const Json& list, const std::set<std::string>& names) {
            Json out = Json::array();
            if (list.is_array())
                for (const Json& e : list)
                    if (!e.is_string() || !names.contains(e.get<std::string>())) out.push_back(e);
            return out;
        };
        const auto toggle = [&](int i, bool include) {
            const std::set<std::string> under = names_under(i);
            const std::string bone = sk.nodes[std::size_t(i)].name;
            Json next = mask;
            const auto weight_of = [&](const Json& candidate) {
                AnimMaskDef d;
                read_anim_mask(candidate, "", d);
                std::vector<float> w;
                anim_mask_weights(sk, d, "", w);
                return std::size_t(i) < w.size() ? w[std::size_t(i)] : 0.0f;
            };
            const bool children_too = flag(mask, "children", true);
            if (include) {
                if (next.contains("without")) next["without"] = without_names(next["without"], under);
                if (weight_of(next) <= 0) {
                    if (!next.contains("bones")) next["bones"] = Json::array();
                    if (children_too)
                        next["bones"].push_back(bone);
                    else
                        for (const std::string& n : under) next["bones"].push_back(n);
                }
                if (weight_of(next) <= 0) ed_.notify("'" + bone + "' is still left out by a pattern in Without.", 1);
            } else {
                if (next.contains("bones")) {
                    const Json left = without_names(next["bones"], under);
                    if (!left.empty()) next["bones"] = left;  // an empty list would mean every bone
                }
                if (next.contains("weights") && next["weights"].is_object())
                    for (const std::string& n : under) next["weights"].erase(n);
                if (weight_of(next) > 0) {
                    if (!next.contains("without")) next["without"] = Json::array();
                    if (children_too)
                        next["without"].push_back(bone);
                    else
                        for (const std::string& n : under) next["without"].push_back(n);
                }
            }
            for (const char* key : {"bones", "without"})
                if (next.contains(key) && next[key].empty()) next.erase(key);
            write(next);
        };
        ImGui::BeginChild("##agbones", ImVec2(0, std::max(140.0f, 240.0f * scale_)), ImGuiChildFlags_Borders);
        const std::function<void(int, int)> row = [&](int i, int depth) {
            const auto at = std::size_t(i);
            ImGui::PushID(i);
            bool on = total[at] > 0 && in[at] == total[at];
            const bool mixed = in[at] > 0 && in[at] < total[at];
            if (mixed) ImGui::PushItemFlag(ImGuiItemFlags_MixedValue, true);
            if (ImGui::Checkbox("##on", &on)) toggle(i, mixed || on);
            if (mixed) ImGui::PopItemFlag();
            tip("In the mask (with its children). A dash: some of them.");
            ed_.at_track("ag:bone:" + sk.nodes[at].name);
            ImGui::SameLine();
            const std::string label = std::format("{}  {:.2f}###bone", sk.nodes[at].name, weights[at]);
            bool open = false;
            const ImGuiTreeNodeFlags flags = ImGuiTreeNodeFlags_OpenOnArrow |
                                             (children[at].empty() ? ImGuiTreeNodeFlags_Leaf : 0) |
                                             (depth < 3 || mixed ? ImGuiTreeNodeFlags_DefaultOpen : 0) |
                                             (maskBone_ == sk.nodes[at].name ? ImGuiTreeNodeFlags_Selected : 0);
            open = ImGui::TreeNodeEx(label.c_str(), flags);
            if (ImGui::IsItemClicked()) maskBone_ = sk.nodes[at].name;
            tip("The number is the bone's weight. Click to set it below.");
            if (open) {
                if (depth < 64)
                    for (const int c : children[at]) row(c, depth + 1);
                ImGui::TreePop();
            }
            ImGui::PopID();
        };
        for (const int r : roots) row(r, 0);
        ImGui::EndChild();
        if (!maskBone_.empty()) {
            const Json& own = get(mask, "weights");
            float v = 0;
            const float now = number(own, maskBone_.c_str(), 1.0f);
            ImGui::SetNextItemWidth(ImGui::GetContentRegionAvail().x * 0.4f);
            if (commit_float("##boneweight", now, v, 0.01f, 0.0f, 1.0f)) {
                Json next = mask;
                next["weights"][maskBone_] = rounded(std::clamp(v, 0.0f, 1.0f));
                write(next);
            }
            tip("The exact weight of this bone (not of its children).");
            ImGui::SameLine();
            ImGui::TextUnformatted(maskBone_.c_str());
            if (own.is_object() && own.contains(maskBone_)) {
                ImGui::SameLine();
                if (ImGui::SmallButton("clear")) {
                    Json next = mask;
                    next["weights"].erase(maskBone_);
                    if (next["weights"].empty()) next.erase("weights");
                    write(next);
                }
                tip("Back to the weight the mask gives it.");
            }
        }
        for (const AnimGraphIssue& issue : issues) {
            ImGui::PushStyleColor(ImGuiCol_Text, issue.warning ? kWarning : kError);
            ImGui::TextWrapped("%s", issue.message.c_str());
            ImGui::PopStyleColor();
        }
    }
    int feather = int(std::clamp(number(mask, "feather", 0.0f), 0.0f, 64.0f));
    float v = 0;
    ImGui::SetNextItemWidth(ImGui::GetContentRegionAvail().x * 0.4f);
    if (commit_float("Feather", float(feather), v, 0.1f, 0.0f, 16.0f)) {
        Json next = mask;
        next["feather"] = int(std::lround(std::clamp(v, 0.0f, 16.0f)));
        write(next);
    }
    tip("The weight ramps over this many bones at the start of each chain.");
    ImGui::SameLine();
    bool withChildren = flag(mask, "children", true);
    if (ImGui::Checkbox("Children", &withChildren)) {
        Json next = mask;
        next["children"] = withChildren;
        write(next);
    }
    tip("A listed bone takes what hangs from it.");
    for (const char* key : {"bones", "without", "morphs"}) {
        const std::string now = join(get(mask, key));
        std::string buffer = now;
        ImGui::SetNextItemWidth(-ImGui::CalcTextSize("without  ").x);
        ImGui::PushID(key);
        if (commit_text(key, buffer, now, key[0] == 'b' ? "every node" : "none")) {
            Json next = mask;
            const Json list = split_list(buffer);
            if (list.empty())
                next.erase(key);
            else
                next[key] = list;
            write(next);
        }
        tip(key[0] == 'm' ? "Morph targets the layer drives (names, *), separated by commas."
                          : "Bone names, names with * or rig roles (role:arm_upper.L), separated by commas.");
        ed_.at_track(std::string("ag:mask:") + key);
        ImGui::PopID();
    }
    if (named.empty() && !value.is_null() && !m.graph().empty()) {
        ImGui::SetNextItemWidth(ImGui::GetContentRegionAvail().x * 0.5f);
        ImGui::InputTextWithHint("##agmaskname", "mask name", &maskName_);
        tip("A name, to use this mask on other layers.");
        ed_.at_track("ag:mask:name");
        ImGui::SameLine();
        ImGui::BeginDisabled(maskName_.empty() || masks.contains(maskName_));
        if (ImGui::Button("Name it")) {
            if (commit(m.name_mask(name, maskName_, mask))) maskName_.clear();
        }
        ImGui::EndDisabled();
        tip("Keep it in the file's masks and point this layer at it.");
    }
}

// ---------------------------------------------------------------------------------------------------------------- check --
void AnimGraphPanel::run_check() {
    checkWanted_ = false;
    if (!model_ || !model_->loaded()) return;
    const Json args = model_->graph().empty() ? Json::object({{"entity", model_->entity()}})
                                              : Json::object({{"graph", model_->graph()}});
    const CommandResult r = ed_.engine_->commands().call("anim.check", args);
    findings_ = r.ok && get(r.result, "findings").is_array() ? get(r.result, "findings") : Json::array();
    checked_ = r.ok;
    checkedRevision_ = model_->revision();
    if (!r.ok) status_ = command_error_text(r.error);
    marksGeneration_ = 0;
}

void AnimGraphPanel::rebuild_marks() {
    if (marksGeneration_ == model_->generation()) return;
    marksGeneration_ = model_->generation();
    marks_.clear();
    edgeMarks_.clear();
    const bool stale = model_->revision() != checkedRevision_;  // edited since: an index names another arrow
    for (const Json& f : findings_) {
        if (text(f, "kind") == "param_never_set") continue;  // about a parameter, not about a node
        const AnimPlace place = anim_place_of(model_->doc(), text(f, "part"));
        if (!place.found || place.layer != model_->layer()) continue;
        std::string state = place.state;
        int index = place.transition;
        if (place.machine != model_->machine()) {  // inside a machine of this level: mark the machine
            const std::string prefix = model_->machine().empty() ? "" : model_->machine() + "/";
            if (!place.machine.starts_with(prefix) || place.machine.size() <= prefix.size()) continue;
            state = place.machine.substr(prefix.size());
            state = state.substr(0, state.find('/'));
            index = -1;
        }
        const bool error = text(f, "severity") == "error";
        const auto add = [&](Mark& mark) {
            (error ? mark.errors : mark.warnings)++;
            if (mark.text.size() < 600) mark.text += (mark.text.empty() ? "" : "\n") + text(f, "message");
        };
        if (index < 0 && !state.empty())
            add(marks_[state]);
        else if (index >= 0 && !stale)
            add(edgeMarks_[index]);
    }
}

void AnimGraphPanel::go_to(const std::string& part) {
    const AnimPlace place = anim_place_of(model_->doc(), part);
    if (!place.found) return;
    if (place.layer != model_->layer()) model_->show_layer(place.layer);
    if (place.machine != model_->machine()) model_->show_machine(place.machine);
    forget_selection();
    marksGeneration_ = 0;
    if (place.transition >= 0)
        select_transition(place.transition);
    else if (!place.state.empty())
        select(place.state);
    const AnimView& v = model_->view();
    if (const int i = place.state.empty() ? -1 : v.find_name(place.state); i >= 0 && width_ > 0) {
        const float z = zoom_ * scale_;
        panX_ = v.nodes[std::size_t(i)].x + v.nodes[std::size_t(i)].w * 0.5f - width_ * 0.5f / z;
        panY_ = v.nodes[std::size_t(i)].y + v.nodes[std::size_t(i)].h * 0.5f - height_ * 0.5f / z;
    } else {
        fitNext_ = true;
    }
}

void AnimGraphPanel::draw_check_tab() {
    if (ImGui::Button("Check now")) run_check();
    tip("anim.check on this graph.");
    ed_.at_track("ag:check:now");
    if (!checked_) {
        ImGui::TextWrapped("Not checked yet. A large graph is checked only when asked.");
        return;
    }
    if (findings_.empty()) ImGui::TextDisabled("Nothing found.");
    const Json all = findings_;  // a fix changes the list
    for (std::size_t i = 0; i < all.size(); ++i) {
        const Json& f = all[i];
        ImGui::PushID(int(i));
        const bool error = text(f, "severity") == "error";
        ImGui::PushStyleColor(ImGuiCol_Text, error ? kError : kWarning);
        ImGui::TextUnformatted(error ? "Error" : "Warning");
        ImGui::PopStyleColor();
        ImGui::SameLine();
        ImGui::TextDisabled("%s", text(f, "part").c_str());
        ImGui::PushTextWrapPos();
        ImGui::TextUnformatted(text(f, "message").c_str());
        if (const std::string hint = text(f, "hint"); !hint.empty()) ImGui::TextDisabled("%s", hint.c_str());
        ImGui::PopTextWrapPos();
        if (ImGui::SmallButton("Show")) {
            if (text(f, "kind") == "param_never_set")
                wantTab_ = int(Tab::Parameters);
            else
                go_to(text(f, "part"));
        }
        tip("Select what it is about.");
        ed_.at_track("ag:finding:show" + std::to_string(i));
        // A blend space with a hole comes with a clip still to be chosen: it is filled in the blend editor, not by a button.
        if (const Json& fix = get(f, "fix"); fix.is_object() && !text(fix, "command").empty() &&
                                             get(fix, "args").dump().find("<the clip") == std::string::npos) {
            ImGui::SameLine();
            ImGui::BeginDisabled(!blocked().empty());
            if (ImGui::SmallButton("Fix") && commit(model_->run(text(fix, "command"), get(fix, "args")))) {
                drop_stale_selection();  // a fix may remove transitions
                run_check();
            }
            ImGui::EndDisabled();
            const std::string command = text(fix, "command");
            tip(((command.starts_with("animator.") ? "" : "Writes a file that Undo does not take back. ") + command +
                 " " + get(fix, "args").dump())
                    .c_str());
            ed_.at_track("ag:finding:fix" + std::to_string(i), blocked().empty());
        }
        ImGui::Separator();
        ImGui::PopID();
    }
}

// ----------------------------------------------------------------------------------------------------------------- live --
void AnimGraphPanel::draw_scrub() {
    const std::string id = live_entity();
    if (id.empty()) {
        ImGui::TextDisabled("No entity uses this graph in the scene.");
        return;
    }
    std::vector<std::string> states;
    for (const Json& s : get(model_->doc(), "statePaths"))
        if (s.is_string()) states.push_back(s.get<std::string>());
    bool changed = false;
    std::string to;
    if (draw_name_combo("State##scrub", states, scrubState_, to)) {
        scrubState_ = to;
        changed = true;
    }
    tip("The state to look at, without touching the game.");
    ed_.at_track("ag:scrub:state");
    changed = ImGui::DragFloat("Seconds##scrub", &scrubTime_, 0.01f, 0.0f, 600.0f, "%.2f") || changed;
    tip("Time into the state.");
    ed_.at_track("ag:scrub:time");
    const Json& params = get(model_->doc(), "params");
    if (params.is_object())
        for (auto it = params.begin(); it != params.end(); ++it) {
            if (!it->is_number()) continue;
            float v = number(scrubValues_, it.key().c_str(),
                             number(get(live_, "values"), it.key().c_str(), it->get<float>()));
            if (ImGui::DragFloat((it.key() + "##scrub").c_str(), &v, 0.05f)) {
                scrubValues_[it.key()] = rounded(v);
                changed = true;
            }
            tip("A value to try, for blend spaces.");
        }
    ImGui::Checkbox("Mark it on the diagram", &follow_);
    tip("Outline the scrubbed state in violet.");
    if (changed && !scrubState_.empty()) {
        follow_ = true;
        Json args = Json::object({{"entity", id}, {"state", scrubState_}, {"time", rounded(scrubTime_)}});
        if (!scrubValues_.empty()) args["values"] = scrubValues_;
        const CommandResult r = ed_.engine_->commands().call("animator.scrub", args);
        scrubResult_ = r.ok ? r.result : Json::object({{"problem", command_error_text(r.error)}});
    }
    if (const std::string problem = text(scrubResult_, "problem"); !problem.empty())
        ImGui::TextWrapped("%s", problem.c_str());
    if (const std::string clip = text(scrubResult_, "clip"); !clip.empty())
        ImGui::Text("Plays %s at %.2f s", clip.c_str(), double(number(scrubResult_, "time", 0)));
    for (const Json& s : get(scrubResult_, "sources"))
        ImGui::BulletText("%s  %.0f%%", text(s, "clip").c_str(), double(number(s, "weight", 0) * 100.0f));
}

void AnimGraphPanel::draw_live_tab() {
    if (ed_.play_ == PlayState::Edit) {
        ImGui::TextWrapped("Press Play (F5) to watch the machine run: the active state, fades, layer weights and why "
                           "each transition was taken.");
    } else if (!live_.is_object()) {
        ImGui::TextDisabled("No running entity uses this graph.");
    } else {
        const Entity e = ed_.world().find_by_id(text(live_, "entity"));
        if (!e.is_null()) ImGui::Text("Watching %s", ed_.world().info(e).name.c_str());
        if (const std::string problem = text(live_, "problem"); !problem.empty())
            ImGui::TextWrapped("%s", problem.c_str());
        ImGui::Text("State %s", text(live_, "state").c_str());
        ImGui::Text("Clip %s at %.2f s", text(live_, "clip").c_str(), double(number(live_, "time", 0)));
        for (const Json& s : get(live_, "sources")) {
            const std::string clip = text(s, "clip");
            ImGui::BulletText("%s  %.0f%%%s", clip.c_str(), double(number(s, "weight", 0) * 100.0f),
                              flag(s, "frozen") ? " (frozen)" : "");
            if (const Json& f = get(s, "fade"); f.is_object()) {
                const float duration = number(f, "duration", 0);
                ImGui::ProgressBar(duration > 0 ? std::clamp(number(f, "elapsed", 0) / duration, 0.0f, 1.0f) : 1.0f,
                                   ImVec2(-1, 0), "fading");
            }
        }
        for (const Json& l : get(live_, "layers"))
            ImGui::Text("Layer %s: %.0f%% %s %s", text(l, "name").c_str(), double(number(l, "weight", 0) * 100.0f),
                        text(l, "state").c_str(), text(l, "clip").c_str());
        ImGui::SeparatorText("Last transitions");
        const Json& log = get(live_, "transitions");
        if (log.is_array()) {
            int listed = 0;
            for (auto it = log.rbegin(); it != log.rend() && listed < 12; ++it, ++listed) {
                const std::string layer = text(*it, "layer");
                ImGui::TextWrapped("step %.0f%s%s: %s -> %s (%s)", double(number(*it, "step", 0)),
                                   layer.empty() ? "" : " ", layer.c_str(), text(*it, "from").c_str(),
                                   text(*it, "to").c_str(), text(*it, "reason").c_str());
            }
        }
    }
    ImGui::SeparatorText("Scrub");
    draw_scrub();
}

void AnimGraphPanel::draw_side() {
    const std::string key = model_->layer() + "|" + model_->machine() + "|" +
                            (selected_.size() == 1 ? selected_.front() : std::string()) + "|" +
                            std::to_string(transition_) + "|" + std::to_string(model_->generation());
    if (key != editKey_) {
        editKey_ = key;
        const std::string name = selected_.size() == 1 ? selected_.front() : std::string();
        const Json* def = name.empty() ? nullptr : model_->state_def(model_->state_path(name));
        nameBuf_ = name;
        onEnterBuf_ = def ? text(*def, "onEnter") : "";
        onExitBuf_ = def ? text(*def, "onExit") : "";
        const Json& all = model_->level_transitions();
        whenBuf_ = transition_ >= 0 && transition_ < int(all.size()) ? text(all[std::size_t(transition_)], "when") : "";
        whenError_.clear();
    }
    int errors = 0, warnings = 0;
    for (const Json& f : findings_) (text(f, "severity") == "error" ? errors : warnings)++;
    if (!ImGui::BeginTabBar("##agtabs", ImGuiTabBarFlags_FittingPolicyScroll)) return;
    const auto tab = [&](Tab which, const char* label, const char* track, const char* what) {
        const bool open = ImGui::BeginTabItem(
            label, nullptr, wantTab_ == int(which) ? ImGuiTabItemFlags_SetSelected : ImGuiTabItemFlags_None);
        tip(what);
        ed_.at_track(track);
        return open;
    };
    const std::string check =
        errors + warnings > 0 ? std::format("Check {}###agchecktab", errors + warnings) : "Check###agchecktab";
    if (tab(Tab::Selection, "Edit", "ag:tab:sel", "What is selected, or the level on screen.")) {
        ImGui::BeginChild("##agsel");
        ImGui::PushTextWrapPos(0.0f);
        ImGui::BeginDisabled(!blocked().empty());
        draw_selection_tab();
        ImGui::EndDisabled();
        ImGui::PopTextWrapPos();
        ImGui::EndChild();
        ImGui::EndTabItem();
    }
    if (tab(Tab::Parameters, "Params", "ag:tab:params", "The parameters conditions read; triggers while running.")) {
        ImGui::BeginChild("##agpar");
        ImGui::PushTextWrapPos(0.0f);
        draw_params_tab();
        ImGui::PopTextWrapPos();
        ImGui::EndChild();
        ImGui::EndTabItem();
    }
    if (tab(Tab::Layers, "Layers", "ag:tab:layers", "Layers over the base, and their bone masks.")) {
        ImGui::BeginChild("##aglay");
        ImGui::PushTextWrapPos(0.0f);
        draw_layers_tab();
        ImGui::PopTextWrapPos();
        ImGui::EndChild();
        ImGui::EndTabItem();
    }
    if (tab(Tab::Check, check.c_str(), "ag:tab:check", "What anim.check found.")) {
        ImGui::BeginChild("##agchk");
        ImGui::PushTextWrapPos(0.0f);
        draw_check_tab();
        ImGui::PopTextWrapPos();
        ImGui::EndChild();
        ImGui::EndTabItem();
    }
    if (tab(Tab::Live, "Live", "ag:tab:live", "The running machine, and scrubbing a state.")) {
        ImGui::BeginChild("##aglive");
        ImGui::PushTextWrapPos(0.0f);
        draw_live_tab();
        ImGui::PopTextWrapPos();
        ImGui::EndChild();
        ImGui::EndTabItem();
    }
    wantTab_ = -1;
    ImGui::EndTabBar();
}

// ------------------------------------------------------------------------------------------------------------ the panel --
void AnimGraphPanel::draw() {
    AnimGraphModel& m = ensure_model();
    scale_ = ImGui::GetFontSize() / 14.0f;
    if (!m.is_open()) {
        ImGui::TextWrapped("The animation graph of an Animator, as a diagram. Double click a *.animgraph.json in the "
                           "Project panel, use \"Open graph\" on an Animator in the Inspector, or pick one here.");
        draw_open_combo();
        const Entity sel = ed_.selected();
        if (!sel.is_null())
            if (const Animator* a = ed_.world().get<Animator>(sel)) {
                const std::string id = ed_.world().id_of(sel);
                const std::string label = "Open the graph of " + ed_.world().info(sel).name;
                if (ImGui::Button(label.c_str())) open(a->graph, a->graph.empty() ? id : std::string(), id);
                tip("Its graph file, or its inline states.");
                ed_.at_track("ag:open:selected");
            }
        return;
    }
    poll_file();
    poll_live();
    // A big graph is checked only when asked, so after an edit its findings are dropped: their paths name transitions by
    // index, and would show another arrow.
    if (checked_ && m.loaded() && m.revision() != checkedRevision_ && big_graph()) {
        findings_ = Json::array();
        checked_ = false;
        marksGeneration_ = 0;
    }
    if (checkWanted_ && ed_.time_ >= checkAt_ && ed_.play_ == PlayState::Edit && m.loaded()) {
        if (big_graph())
            checkWanted_ = false;
        else
            run_check();
    } else if (checkWanted_ && ed_.time_ < checkAt_) {
        ed_.wake_in(checkAt_ - ed_.time_, "graph check");
    }
    draw_toolbar();
    if (!m.loaded()) {
        if (!status_.empty()) ImGui::TextWrapped("%s", status_.c_str());
        ImGui::TextWrapped("%s", m.error().c_str());
        if (ImGui::Button("Read again")) {
            status_.clear();
            m.reload();
            remember_file();
            drop_stale_selection();
        }
        tip("Read the graph from disk again.");
        ed_.at_track("ag:reload");
        return;
    }
    rebuild_marks();
    if (const std::string why = blocked(); !why.empty())
        ImGui::TextColored(ImVec4(1, 0.8f, 0.35f, 1), "%s", why.c_str());
    if (!inlineNote_.empty()) ImGui::TextDisabled("%s", inlineNote_.c_str());
    if (!status_.empty()) {
        ImGui::PushStyleColor(ImGuiCol_Text, ImVec4(1, 0.8f, 0.35f, 1));
        ImGui::TextWrapped("%s", status_.c_str());
        ImGui::PopStyleColor();
    }
    const ImVec2 avail = ImGui::GetContentRegionAvail();
    const float side = std::min(std::clamp(avail.x * 0.36f, 250.0f * scale_, 390.0f * scale_), avail.x * 0.55f);
    const float canvas = std::max(100.0f, avail.x - side - ImGui::GetStyle().ItemSpacing.x);
    const float height = std::max(160.0f, avail.y);
    draw_canvas(canvas, height);
    ImGui::SameLine();
    ImGui::BeginChild("##agside", ImVec2(0, height));
    draw_side();
    ImGui::EndChild();
    draw_popups();
    stamp_selection();
}

bool AnimGraphPanel::big_graph() const {
    const Json& states = get(model_->doc(), "stateCount");  // of every layer, whichever is on screen
    return states.is_number() && states.get<double>() > kMaxAutoCheckStates;
}

// ---------------------------------------------------------------------------------------------------------- the Editor --
AnimGraphPanel& Editor::anim_graph_panel() {
    if (!animGraph_) animGraph_ = std::make_unique<AnimGraphPanel>(*this);
    return *animGraph_;
}

void Editor::anim_graph_apply_undo(const Json& entry, bool forward) { anim_graph_panel().apply_undo(entry, forward); }

bool Editor::open_anim_graph(const std::string& graph, const std::string& entity, const std::string& live) {
    return anim_graph_panel().open(graph, entity, live);
}

}  // namespace fa::editor
