// The "Graph" view of the Animation panel: see anim_graph_panel.h. Here is the document (open, edit, undo, the files and
// the scene under it, the running machine) and the diagram with its toolbar, menus and keys.
#include "anim_graph_panel.h"
#include "anim_graph_parts.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <format>

#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/platform/clipboard.h"
#include "fa/scene/anim_graph.h"
#include "fa/scene/components.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"

namespace fa::editor {

using toolui::literal_text;
using toolui::operator""_k;
namespace menus = toolui::menus;
using animgraph::collect_names;
using animgraph::get;
using animgraph::note_line;
using animgraph::number;
using animgraph::row_layout;
using animgraph::text;

namespace {

constexpr int kMaxAutoCheckStates = 64;  // a bigger graph is checked when asked (anim.check samples its blends)
constexpr std::size_t kMaxGraphFiles = 500;
constexpr int kMaxVisitedFiles = 20000;
constexpr double kLiveEvery = 0.1;  // seconds between two looks at the running machine

void collect_clips(const Json& states, int depth, std::set<std::string>& clips) {
    if (!states.is_object() || depth > 16) return;
    for (const Json& s : states) {
        if (const std::string c = text(s, "clip"); !c.empty()) clips.insert(c);
        for (const Json& p : get(get(s, "blend"), "points"))
            if (const std::string c = text(p, "clip"); !c.empty()) clips.insert(c);
        collect_clips(get(s, "states"), depth + 1, clips);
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
        const std::filesystem::path file = std::filesystem::path(projectDir) / fs::path_from_utf8(a->graph);
        std::error_code ec;
        const auto time = std::filesystem::last_write_time(file, ec);
        if (!ec) out += " " + std::to_string(static_cast<long long>(time.time_since_epoch().count()));
        const std::uintmax_t size = std::filesystem::file_size(file, ec);
        if (!ec) out += " " + std::to_string(size);
    }
    return out;
}

toolui::Layout sized(float width) {
    toolui::Layout layout;
    layout.width = width;
    layout.shrink = 0.0f;
    return layout;
}

}  // namespace

AnimGraphPanel::AnimGraphPanel(Editor& ed) : ed_(ed), findings_(Json::array()) { view_.zoomX = view_.zoomY = 1.0; }
AnimGraphPanel::~AnimGraphPanel() = default;

void AnimGraphPanel::mark(const std::string& name, const toolui::Ui& ui, toolui::NodeIndex index) {
    if (index != toolui::kNoNode) nodes_.emplace_back(name, ui.node(index).id);
}

// --------------------------------------------------------------------------------------------------------- the document --
void AnimGraphPanel::ensure_model() {
    if (model_ && model_->project_dir() != ed_.projectDir_) {  // another project was opened
        model_.reset();
        liveEntity_.clear();
        status_.clear();
        forget_selection();
        findings_ = Json::array();
        live_ = Json();
        scrubResult_ = Json();
        scrubState_.clear();
        clips_.clear();
        clipFiles_.clear();
        additive_.clear();
        checked_ = checkWanted_ = false;
        skeleton_.reset();
        skeletonPath_.clear();
        openEntries_.clear();
        rigFiles_.clear();
        rigListedAt_.reset();
        nudgeStep_ = Json();
        editKey_.clear();
        diagramGeneration_ = 0;
        findKey_ = 0;
        marksKey_ = 0;
        renameFrom_.clear();
        linkFrom_.clear();
    }
    if (!model_) {
        model_ = std::make_unique<AnimGraphModel>(ed_.projectDir_, [this](const std::string& name, const Json& args) {
            const CommandResult r = ed_.engine_->commands().call(name, args);
            ed_.after_command(name, args, r);
            return r;
        });
    }
}

bool AnimGraphPanel::open(const std::string& graph, const std::string& entity, const std::string& live) {
    if (!ed_.engine_) return false;
    ensure_model();
    const bool same = model_->is_open() && model_->graph() == graph && model_->entity() == entity;
    liveEntity_ = live.empty() ? entity : live;
    ++external_;
    forget_selection();
    findings_ = Json::array();
    ++findingsRevision_;
    checked_ = false;
    live_ = Json();
    scrubResult_ = Json();
    scrubState_.clear();
    status_.clear();
    editKey_.clear();
    renameFrom_.clear();
    linkFrom_.clear();
    addOpen_ = openOpen_ = false;
    menu_.clear();
    const bool ok = model_->open(graph, entity);
    diagramGeneration_ = 0;
    if (!same) fitPending_ = true;
    shown = true;
    floatNext = true;
    ed_.showAnimation_ = true;
    ed_.focus_window("Animation");
    remember_file();
    polledAt_ = -100.0;
    livePolledAt_ = -100.0;
    checkWanted_ = ok;
    checkAt_ = ed_.time_ + 0.2;
    ed_.shell_->ui().invalidate();
    refresh_context();
    if (!ok)
        ed_.notify(toolui::Text(graph.empty() ? toolui::TextKey("editor.animGraph.say.cannotOpenAnimators"_k)
                                              : toolui::TextKey("editor.animGraph.say.cannotOpen"_k),
                                Json{{"graph", graph}, {"error", model_->error()}}),
                   2);
    ed_.wake_in(0.0, "graph opened");
    return ok;
}

toolui::Text AnimGraphPanel::blocked() const {
    if (!model_ || !model_->loaded()) return "editor.animgraph.noGraph"_k;
    if (ed_.play_ != PlayState::Edit) return "editor.animgraph.running"_k;
    if (readOnly_ && !model_->graph().empty()) return "editor.animgraph.readOnly"_k;
    return {};
}

void AnimGraphPanel::mark_scene(const Json& restoreArgs) {
    for (const Json& e : get(restoreArgs, "entities")) {
        ed_.note_scene_edit();
        ed_.note_cells_edit(text(e, "entity"));
    }
}

bool AnimGraphPanel::commit(const AnimGraphEdit& edit) {
    mark_scene(edit.undo);  // (a refused edit has one only when what it wrote could not be taken back)
    if (!edit.ok) {
        status_ = edit.error;
        ed_.notify(toolui::literal_text(edit.error), 2);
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
        ed_.notify(more ? toolui::Text("editor.animGraph.say.warningAndMore"_k,
                                       Json{{"warning", edit.warnings.front()}, {"number", more}})
                        : toolui::literal_text(edit.warnings.front()),
                   1);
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
    ensure_model();
    const AnimGraphEdit e = model_->restore(entry["$animgraph"]);
    if (!e.ok) {
        // The step is gone from the history (kept, it would block every older one): say so.
        status_ = std::string("Could not ") + (forward ? "redo" : "undo") +
                  " a graph edit, so that step was dropped: " + e.error;
        ed_.notify(toolui::literal_text(status_), 2);
        remember_file();  // the model has just read it again
        drop_stale_selection();
        return;
    }
    ++external_;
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
    if (!model_ || model_->graph().empty()) return false;
    namespace stdfs = std::filesystem;
    const stdfs::path file = stdfs::path(ed_.projectDir_) / fs::path_from_utf8(model_->graph());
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
    if (!ed_.files_due(polledAt_, seen_, 0.5)) return;
    if (!model_->graph().empty()) {
        const bool was = readOnly_;
        if (file_changed()) {
            model_->reload();
            drop_stale_selection();
            ++external_;
            status_ = fileThere_ ? std::string("The file changed on disk: read again.")
                                 : "The file is gone: " + model_->graph() + " was deleted or renamed.";
            checkWanted_ = true;
            checkAt_ = ed_.time_ + 0.5;
            ed_.shell_->ui().invalidate();
        } else if (was != readOnly_) {
            ed_.shell_->ui().invalidate();
        }
    } else if (!ed_.typing() && ed_.play_ == PlayState::Edit) {
        // An Animator's inline fields: the Inspector or a tool may have changed them.
        readOnly_ = false;
        // animator.get judges the whole machine: ask only when what it reads is not what it was.
        std::string stamp = inline_stamp(ed_.world(), model_->entity(), ed_.projectDir_);
        if (stamp == entityStamp_) return;
        entityStamp_ = std::move(stamp);
        const CommandResult r =
            ed_.engine_->commands().call("animator.get", Json::object({{"entity", model_->entity()}}));
        if (!r.ok || text(r.result, "revision") != model_->revision()) {
            model_->reload();
            drop_stale_selection();
            ++external_;
            ed_.shell_->ui().invalidate();
        }
    }
}

std::string AnimGraphPanel::live_entity() const {
    World& w = ed_.world();
    const auto uses = [&](Entity e) {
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

// The running machine, at most ten times a second; while the game is paused only after a step.
void AnimGraphPanel::poll_live() {
    if (ed_.play_ == PlayState::Edit) {
        if (live_.is_null()) return;
        live_ = Json();
        apply_live();
        ed_.shell_->ui().invalidate();
        return;
    }
    const std::uint64_t tick = ed_.engine_->frame_index();
    const double due = livePolledAt_ + kLiveEvery;
    if (ed_.time_ < due) {
        if (ed_.play_ == PlayState::Playing || tick != liveTick_) ed_.wake_in(due - ed_.time_, "graph live");
        return;
    }
    livePolledAt_ = ed_.time_;
    liveTick_ = tick;
    ++livePolls_;
    Json next;
    if (const std::string id = live_entity(); !id.empty()) {
        const CommandResult r = ed_.engine_->commands().call("animator.state", Json::object({{"entity", id}}));
        next = r.ok ? r.result : Json::object({{"problem", command_error_text(r.error)}});
        if (next.is_object()) next["entity"] = id;
    }
    if (next != live_) {
        live_ = std::move(next);
        apply_live();
        ed_.shell_->ui().invalidate();
    }
    if (ed_.play_ == PlayState::Playing) ed_.wake_in(kLiveEvery, "graph live");
}

void AnimGraphPanel::apply_live() {
    AnimDiagramLive live;
    if (model_) {
        if (live_.is_object()) {
            if (model_->layer().empty())
                live.active = text(live_, "state");
            else
                for (const Json& l : get(live_, "layers"))
                    if (text(l, "name") == model_->layer()) live.active = text(l, "state");
            if (const Json& log = get(live_, "transitions"); log.is_array() && !log.empty()) {
                live.ranFrom = text(log.back(), "from");
                live.ranTo = text(log.back(), "to");
            }
            if (model_->layer().empty())
                for (const Json& s : get(live_, "sources"))
                    if (const Json& f = get(s, "fade"); f.is_object()) {
                        const float duration = number(f, "duration", 0);
                        live.fade = duration > 0 ? std::clamp(number(f, "elapsed", 0) / duration, 0.0f, 1.0f) : 1.0f;
                    }
        }
        if (follow_) live.scrubbed = text(scrubResult_, "state");
    }
    diagram_.set_live(live);
}

void AnimGraphPanel::refresh_context() {
    clips_.clear();
    clipFiles_.clear();
    inlineNote_.clear();
    additive_.clear();
    if (!model_ || !model_->is_open()) return;
    const std::string id = live_entity();
    if (id.empty()) return;
    World& w = ed_.world();
    const Entity e = w.find_by_id(id);
    const Animator* a = w.get<Animator>(e);
    if (!a) return;
    if (a->clips.is_object())
        for (auto it = a->clips.begin(); it != a->clips.end(); ++it)
            clipFiles_[it.key()] = it->is_string() ? it->get<std::string>() : std::string();
    const std::string name = w.info(e).name;
    if (model_->entity().empty()) {
        if (!a->states.empty() || !a->transitions.empty() || !a->params.empty() || !a->layers.empty())
            inlineNote_ = "'" + name + "' also has inline fields, which add to this file or replace it by name.";
    } else if (!a->graph.empty()) {
        inlineNote_ = "'" + name + "' uses " + a->graph + ": these are its inline fields on top of that file.";
    }
    const CommandResult r = ed_.engine_->commands().call("animator.get", Json::object({{"entity", id}}));
    if (r.ok)
        for (const Json& c : get(r.result, "clips"))
            if (c.is_string()) clips_.push_back(c.get<std::string>());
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
    std::set<std::string> names(clips_.begin(), clips_.end());
    for (const auto& [name, file] : clipFiles_) names.insert(name);
    collect_clips(get(model_->doc(), "states"), 0, names);
    return {names.begin(), names.end()};
}

std::string AnimGraphPanel::clip_file(const std::string& clip) const {
    const auto it = clipFiles_.find(clip);
    return it == clipFiles_.end() ? std::string() : it->second;
}

bool AnimGraphPanel::clip_additive(const std::string& file) {
    if (file.empty()) return false;
    if (additiveAt_ != ed_.files_revision()) {
        additiveAt_ = ed_.files_revision();
        additive_.clear();
    }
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

std::vector<std::string> AnimGraphPanel::project_files(const std::vector<std::string>& endings) const {
    namespace stdfs = std::filesystem;
    std::vector<std::string> out;
    const stdfs::path root(ed_.projectDir_);
    std::error_code ec;
    int visited = 0;
    for (stdfs::recursive_directory_iterator it(root, stdfs::directory_options::skip_permission_denied, ec), end;
         !ec && it != end && ++visited < kMaxVisitedFiles && out.size() < kMaxGraphFiles; it.increment(ec)) {
        const std::string name = fs::path_to_utf8(it->path().filename());
        if (it->is_directory(ec)) {
            if (name.starts_with(".") || name == "build" || name == "node_modules") it.disable_recursion_pending();
            continue;
        }
        for (const std::string& ending : endings)
            if (name.ends_with(ending)) {
                out.push_back(fs::path_to_utf8(it->path().lexically_relative(root)));
                break;
            }
    }
    std::sort(out.begin(), out.end());
    return out;
}

bool AnimGraphPanel::big_graph() const {
    const Json& states = get(model_->doc(), "stateCount");  // of every layer, whichever is on screen
    return states.is_number() && states.get<double>() > kMaxAutoCheckStates;
}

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
    ++findingsRevision_;
    ed_.shell_->ui().invalidate();
}

void AnimGraphPanel::run_pending_check() {
    // A big graph is checked only when asked, so after an edit its findings are dropped: their paths name transitions by
    // index, and would show another arrow.
    if (checked_ && model_->loaded() && big_graph() && model_->revision() != checkedRevision_) {
        findings_ = Json::array();
        checked_ = false;
        ++findingsRevision_;
        ed_.shell_->ui().invalidate();
    }
    if (!checkWanted_) return;
    if (ed_.time_ < checkAt_) {
        ed_.wake_in(checkAt_ - ed_.time_, "graph check");
    } else if (ed_.play_ == PlayState::Edit && model_->loaded()) {
        if (big_graph())
            checkWanted_ = false;
        else
            run_check();
    }
}

void AnimGraphPanel::prepare_window() {
    if (!floatNext || !shown) return;
    floatNext = false;
    ed_.shell_->enlarge("animation", 520.0f);
}

// Once a frame while the view is shown.
void AnimGraphPanel::update(double) {
    if (!model_ || !model_->is_open()) return;
    if (model_->project_dir() != ed_.projectDir_) {  // another project: declare() forgets this one
        ed_.shell_->ui().invalidate();
        return;
    }
    poll_file();
    poll_live();
    run_pending_check();
}

void AnimGraphPanel::cancel() {
    tool_.cancel_link();
    if (moving_) {
        diagram_.end_move();
        moving_ = false;
    }
    wantsFocus_ = false;
}

// ------------------------------------------------------------------------------------------------- selection and diagram --
void AnimGraphPanel::sync_diagram() {
    if (!model_ || !model_->loaded()) return;
    const bool changed = diagramGeneration_ != model_->generation() || diagramMachine_ != model_->machine() ||
                         diagramLayer_ != model_->layer();
    if (changed) {
        const bool elsewhere = diagramMachine_ != model_->machine() || diagramLayer_ != model_->layer();
        diagramGeneration_ = model_->generation();
        diagramMachine_ = model_->machine();
        diagramLayer_ = model_->layer();
        diagram_.set(model_->view(), model_->machine());
        ++builds_;
        moving_ = false;
        marksKey_ = 0;
        if (elsewhere) tool_.cancel_link();
        apply_live();
        // Names that are gone leave the selection.
        std::vector<std::string> gone;
        for (const std::string& k : selection_.keys)
            if (diagram_.node_of(k) < 0 && diagram_.edge_of(k) < 0) gone.push_back(k);
        for (const std::string& k : gone) selection_.keys.erase(k);
        if (!gone.empty()) ++selectionRevision_;
    }
    rebuild_marks();
}

void AnimGraphPanel::rebuild_marks() {
    const std::uint64_t key = model_->generation() * 1000003u + findingsRevision_;
    if (marksKey_ == key) return;
    marksKey_ = key;
    std::map<std::string, AnimMark> marks;
    std::map<int, AnimMark> edgeMarks;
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
        const auto add = [&](AnimMark& into) {
            (error ? into.errors : into.warnings)++;
            if (into.text.size() < 600) into.text += (into.text.empty() ? "" : "\n") + text(f, "message");
        };
        if (index < 0 && !state.empty())
            add(marks[state]);
        else if (index >= 0 && !stale)
            add(edgeMarks[index]);
    }
    diagram_.set_marks(std::move(marks), std::move(edgeMarks));
}

void AnimGraphPanel::set_selection(std::vector<std::string> keys) {
    std::string cursor = keys.empty() ? std::string() : keys.front();
    selection_.keys = toolui::KeySet(toolui::KeySet::Set(keys.begin(), keys.end()));
    selection_.cursor = selection_.anchor = cursor;
    ++selectionRevision_;
    blendPoint_ = -1;
    previewSet_ = false;
    stamp_selection();
}

void AnimGraphPanel::forget_selection() {
    selection_.clear();
    ++selectionRevision_;
    transitionWas_.clear();
    tool_.cancel_link();
    blendPoint_ = -1;
    previewSet_ = false;
}

std::vector<std::string> AnimGraphPanel::selected() const {
    std::vector<std::string> out;
    for (const std::string& k : selection_.keys)
        if (k.starts_with("s:") || k.starts_with("p:")) out.push_back(k.substr(2));
    return out;
}

std::vector<std::string> AnimGraphPanel::selected_states() const {
    std::vector<std::string> out;
    for (const std::string& k : selection_.keys)
        if (k.starts_with("s:")) out.push_back(k.substr(2));
    return out;
}

std::string AnimGraphPanel::single_node() const {
    if (selection_.keys.size() != 1) return {};
    const std::string k = *selection_.keys.begin();
    return k.starts_with("s:") || k.starts_with("p:") ? k : std::string();
}

int AnimGraphPanel::selected_transition() const {
    for (const std::string& k : selection_.keys)
        if (k.starts_with("t:")) {
            int index = 0;
            for (std::size_t i = 2; i < k.size() && index < 100000000; ++i) index = index * 10 + (k[i] - '0');
            return index;
        }
    return -1;
}

void AnimGraphPanel::stamp_selection() {
    const int i = selected_transition();
    const Json* all = model_ && model_->loaded() ? &model_->level_transitions() : nullptr;
    transitionWas_.clear();
    if (all && i >= 0 && i < int(all->size()))
        transitionWas_ = (*all)[std::size_t(i)].dump(-1, ' ', false, Json::error_handler_t::replace);
}

// After the graph changed under the selection: the index of the selected transition may be another arrow's now, and
// Delete would take that one, so find the transition again, or select none.
void AnimGraphPanel::drop_stale_selection() {
    if (!model_ || !model_->loaded()) return;
    const AnimView& v = model_->view();
    std::vector<std::string> gone;
    for (const std::string& k : selection_.keys)
        if ((k.starts_with("s:") || k.starts_with("p:")) && v.find_name(k.substr(2)) < 0) gone.push_back(k);
    for (const std::string& k : gone) selection_.keys.erase(k);
    if (!gone.empty()) ++selectionRevision_;
    const int was = selected_transition();
    if (was < 0 || transitionWas_.empty()) return;
    const Json wanted = Json::parse(transitionWas_, nullptr, false);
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
    const auto equal = [&](const Json& t) { return t == wanted; };
    const std::string key = transition_key(wanted);
    const auto alike = [&](const Json& t) { return transition_key(t) == key; };
    int now = was;
    if (was >= count || !equal(all[std::size_t(was)])) {
        now = only(equal);
        if (now < 0) now = was < count && alike(all[std::size_t(was)]) ? was : only(alike);
        // An undo of its condition or its timing: still the same arrow while no other joins the same two states.
        if (now < 0)
            now = only([&](const Json& t) {
                return get(t, "from") == get(wanted, "from") && get(t, "to") == get(wanted, "to") &&
                       get(t, "onExit") == get(wanted, "onExit");
            });
    }
    if (now != was) {
        selection_.keys.erase("t:" + std::to_string(was));
        if (now >= 0) selection_.keys.insert("t:" + std::to_string(now));
        selection_.cursor = now >= 0 ? "t:" + std::to_string(now) : std::string();
        ++selectionRevision_;
    }
    stamp_selection();
}

void AnimGraphPanel::select(const std::string& name) {
    if (!model_) return;
    const AnimView& v = model_->view();
    const int i = v.find_name(name);
    if (i < 0) return;
    set_selection({(v.nodes[std::size_t(i)].is_state() ? "s:" : "p:") + name});
    tab_ = Tab::Selection;
    ed_.shell_->ui().invalidate();
}

void AnimGraphPanel::select_transition(int index) {
    set_selection({"t:" + std::to_string(index)});
    tab_ = Tab::Selection;
    ed_.shell_->ui().invalidate();
}

void AnimGraphPanel::show_tab(Tab tab) {
    tab_ = tab;
    ed_.shell_->ui().invalidate();
}

void AnimGraphPanel::fit() {
    view_.request = toolui::CanvasRequest::Fit;
    ed_.shell_->ui().invalidate();
}

void AnimGraphPanel::show_machine(const std::string& machine) {
    if (!model_->show_machine(machine)) return;
    forget_selection();
    fitPending_ = true;
}

void AnimGraphPanel::enter_machine(const std::string& name) { show_machine(model_->state_path(name)); }

void AnimGraphPanel::go_up() {
    const std::string left = model_->machine();
    if (!model_->up()) return;
    forget_selection();
    sync_diagram();
    set_selection({"s:" + left.substr(left.rfind('/') + 1)});
    fitPending_ = true;
}

void AnimGraphPanel::go_to(const std::string& part) {
    const AnimPlace place = anim_place_of(model_->doc(), part);
    if (!place.found) return;
    const bool elsewhere = place.layer != model_->layer() || place.machine != model_->machine();
    if (place.layer != model_->layer()) model_->show_layer(place.layer);
    if (place.machine != model_->machine()) model_->show_machine(place.machine);
    forget_selection();
    sync_diagram();
    if (place.transition >= 0)
        select_transition(place.transition);
    else if (!place.state.empty())
        select(place.state);
    const int i = place.state.empty() ? -1 : diagram_.node_of("s:" + place.state);
    if (i >= 0 && canvasRect_.w > 0) {
        toolui::canvas_center(view_, diagram_.node_rect(i), Vec2{canvasRect_.w, canvasRect_.h}, scale_);
        selection_.cursor = "s:" + place.state;
        fitPending_ = false;
    } else if (elsewhere) {
        fitPending_ = true;
    }
    ed_.shell_->ui().invalidate();
}

// -------------------------------------------------------------------------------------------------------------- where --
bool AnimGraphPanel::node_screen(const std::string& name, float fx, float fy, float& x, float& y) const {
    int i = diagram_.node_of("s:" + name);
    if (i < 0) i = diagram_.node_of("p:" + name);
    if (i < 0 || canvasRect_.w <= 0) return false;
    const toolui::CanvasRect r = diagram_.node_rect(i);
    const toolui::CanvasTransform t = toolui::canvas_transform(view_, Vec2{canvasRect_.w, canvasRect_.h}, scale_);
    const Vec2 p = t.to_px(toolui::CanvasPoint{r.x + r.w * double(fx), r.y + r.h * double(fy)});
    x = canvasRect_.x + p.x;
    y = canvasRect_.y + p.y;
    return true;
}

bool AnimGraphPanel::edge_screen(int transition, float& x, float& y) const {
    const std::string key = transition >= 0 ? "t:" + std::to_string(transition) : std::string("e:0");
    const int i = diagram_.edge_of(key);
    if (i < 0 || canvasRect_.w <= 0) return false;
    const toolui::CanvasTransform t = toolui::canvas_transform(view_, Vec2{canvasRect_.w, canvasRect_.h}, scale_);
    const Vec2 p = t.to_px(diagram_.label_at(i));
    x = canvasRect_.x + p.x;
    y = canvasRect_.y + p.y;
    return true;
}

bool AnimGraphPanel::port_screen(const std::string& name, float& x, float& y) const {
    return node_screen(name, 1.0f, 0.5f, x, y);
}

void AnimGraphPanel::track() {
    toolui::Ui& ui = ed_.shell_->ui();
    ed_.track_anim_nodes(nodes_, lists_, false);
    // A point of a blend diagram under the fold of the forms: the whole diagram is scrolled into view.
    if (!plotId_.empty() && ed_.atScrollTo_.starts_with("ag:blend:point") && ui.find(plotId_)) {
        toolui::NodeIndex clipped = toolui::kNoNode;
        if (ui.scroll_into_view(plotId_, &clipped) && clipped == toolui::kNoNode) ui.invalidate();
    }
    for (const auto& [name, rect] : plotPoints_)
        if (!plotId_.empty() && ui.find(plotId_)) ed_.at_track_rect(name, rect, plotId_);
    if (!menu_.empty()) ed_.at_track_menu(menu_);
    if (!model_ || !model_->loaded() || canvasId_.empty() || !ui.find(canvasId_)) return;
    ed_.at_track_rect("ag:canvas", canvasRect_, canvasId_);
    const auto point = [&](const std::string& name, float x, float y) {
        ed_.at_track_rect(name, Rect{x - 3, y - 3, 6, 6}, canvasId_);
    };
    float x = 0, y = 0;
    for (const AnimViewNode& n : diagram_.nodes()) {
        if (node_screen(n.name, 0.4f, 0.5f, x, y)) point("ag:node:" + n.name, x, y);
        if (n.kind != AnimNodeKind::Exit && port_screen(n.name, x, y)) point("ag:port:" + n.name, x, y);
        if (n.is_state() && diagram_.marked(n.name) && node_screen(n.name, 1.0f, 0.0f, x, y))
            point("ag:mark:" + n.name, x - 2 * scale_, y + 2 * scale_);
    }
    for (const AnimViewEdge& e : diagram_.edges())
        if (edge_screen(e.index, x, y))
            point(e.index >= 0 ? "ag:edge:" + std::to_string(e.index) : "ag:edge:entry", x, y);
    if (diagram_.live().fade >= 0.0f)
        for (const AnimViewNode& n : diagram_.nodes())
            if (n.is_state() && diagram_.live().active == model_->state_path(n.name) &&
                node_screen(n.name, 0.5f, 1.0f, x, y))
                point("ag:fade", x, y + 6 * scale_);
}

// ---------------------------------------------------------------------------------------------------------------- edits --
Vec2 AnimGraphPanel::new_place() const {
    toolui::CanvasPoint at = tool_.pointer;
    for (int tries = 0; tries < 50 && diagram_.node_at({at.x + 1, at.y + 1}) >= 0; ++tries) {
        at.x += 24;
        at.y += 24;
    }
    return Vec2{float(at.x), float(at.y)};
}

void AnimGraphPanel::add_state(AnimNodeKind kind, const std::string& clip, std::optional<Vec2> at) {
    if (!blocked().empty()) return;
    const std::vector<std::string> clips = clip_names();
    const std::string base = kind == AnimNodeKind::Machine ? "machine"
                             : kind == AnimNodeKind::Blend ? "blend"
                                                           : "state";
    const std::string plays = !clip.empty() ? clip : clips.empty() ? std::string() : clips.front();
    const AnimGraphEdit e = model_->add_state(kind, base, plays, at ? *at : new_place());
    if (commit(e)) {
        sync_diagram();
        select(text(e.result, "state"));
    }
}

void AnimGraphPanel::delete_selection() {
    if (!blocked().empty()) return;
    const std::vector<std::string> states = selected_states();
    std::vector<int> transitions;
    if (const int t = selected_transition(); t >= 0) transitions.push_back(t);
    if (states.empty() && transitions.empty()) return;
    if (commit(model_->remove(states, transitions))) forget_selection();
}

void AnimGraphPanel::duplicate() {
    const std::vector<std::string> names = selected();
    if (!blocked().empty() || names.empty()) return;
    std::vector<std::string> made;
    if (commit(model_->duplicate(names, &made))) {
        sync_diagram();
        for (std::string& m : made) m.insert(0, "s:");
        set_selection(std::move(made));
    }
}

void AnimGraphPanel::copy(toolui::Ui& ui) {
    const std::vector<std::string> names = selected();
    if (names.empty()) return;
    const std::string clip = model_->copy(names);
    if (clip.empty()) return;
    if (clip.size() + 1 >= kClipboardBytes) {  // sokol_app would cut it
        ed_.notify("editor.anim_graph.say.couldNotCopyTheStates"_k, 2);
        return;
    }
    ui.clipboard().set(clip);
}

void AnimGraphPanel::paste(toolui::Ui& ui, std::optional<Vec2> at) {
    if (!blocked().empty()) return;
    std::vector<std::string> made;
    if (commit(model_->paste(ui.clipboard().get(), at ? *at : new_place(), &made))) {
        sync_diagram();
        for (std::string& m : made) m.insert(0, "s:");
        set_selection(std::move(made));
    }
}

void AnimGraphPanel::open_rename(const std::string& name) {
    if (!blocked().empty()) return;
    renameFrom_ = renameTo_ = name;
}

void AnimGraphPanel::rename(const std::string& from, const std::string& to) {
    if (from == to || !blocked().empty()) return;
    if (commit(model_->rename_state(from, to))) {
        sync_diagram();
        select(to);
    }
}

void AnimGraphPanel::finish_link(const std::string& from, const std::string& to, bool fromEntry) {
    const AnimView& v = model_->view();
    const int target = v.find_name(to);
    if (target < 0 || !blocked().empty()) return;
    const AnimViewNode& b = v.nodes[std::size_t(target)];
    if (fromEntry) {
        if (b.is_state()) commit(model_->set_start(to));
        return;
    }
    if (v.find_name(from) < 0) return;
    if (!b.is_state() && b.kind != AnimNodeKind::Exit) {
        ed_.notify("editor.anim_graph.say.aTransitionEndsInA"_k, 1);
        return;
    }
    linkFrom_ = from;
    linkTo_ = to;
    linkWhen_.clear();
    whenError_.clear();
}

void AnimGraphPanel::link(const std::string& from, const std::string& to, const Json& extra, bool onExit) {
    const int before = int(model_->level_transitions().size());
    if (commit(model_->add_transition(from, to, extra, onExit))) {
        sync_diagram();
        select_transition(before);
    }
}

void AnimGraphPanel::nudge(double dx, double dy, bool repeat) {
    if (!blocked().empty()) return;
    std::map<std::string, Vec2> places;
    for (const std::string& k : selection_.keys)
        if (const int i = diagram_.node_of(k); i >= 0) {
            const AnimViewNode& n = diagram_.nodes()[std::size_t(i)];
            places[n.key] = Vec2{float(double(n.x) + dx), float(double(n.y) + dy)};
        }
    if (places.empty() || !commit(model_->move_nodes(places))) return;
    if (ed_.undo_.empty() || !ed_.undo_.back().is_special("$animgraph")) return;
    // The repeats of a held arrow are the step of Undo its press made: the newest one, if it is still that one.
    if (repeat && !nudgeStep_.is_null() && ed_.undo_.size() >= 2) {
        const UndoEntry last = ed_.undo_.take_back();
        if (ed_.undo_.back().data == nudgeStep_) {
            Json joined = nudgeStep_["$animgraph"];
            anim_merge_undo(joined, last.data["$animgraph"]);
            ed_.undo_.pop_back();
            ed_.undo_.push_back(Json::object({{"$animgraph", joined}}));
        } else {
            ed_.undo_.push_back(last);
        }
    }
    nudgeStep_ = ed_.undo_.back().data;
}

// 0 left edges, 1 top edges, 2 spread across, 3 spread down: of the selected nodes, in one step of Undo.
void AnimGraphPanel::align(int kind) {
    if (!blocked().empty()) return;
    std::vector<const AnimViewNode*> picked;
    for (const std::string& k : selection_.keys)
        if (const int i = diagram_.node_of(k); i >= 0) picked.push_back(&diagram_.nodes()[std::size_t(i)]);
    if (picked.size() < 2) return;
    const bool across = kind == 0 || kind == 2;
    std::stable_sort(picked.begin(), picked.end(), [&](const AnimViewNode* a, const AnimViewNode* b) {
        return kind >= 2 ? (across ? a->x < b->x : a->y < b->y) : false;
    });
    float low = across ? picked.front()->x : picked.front()->y, high = low;
    for (const AnimViewNode* n : picked) {
        low = std::min(low, across ? n->x : n->y);
        high = std::max(high, across ? n->x : n->y);
    }
    std::map<std::string, Vec2> places;
    for (std::size_t i = 0; i < picked.size(); ++i) {
        const AnimViewNode& n = *picked[i];
        const float along = kind < 2 ? low : std::round(low + (high - low) * float(i) / float(picked.size() - 1));
        places[n.key] = across ? Vec2{along, n.y} : Vec2{n.x, along};
    }
    commit(model_->move_nodes(places));
}

void AnimGraphPanel::run_asks(toolui::Ui& ui) {
    for (const AnimDiagramAsk& a : tool_.take()) {
        const Vec2 at{float(a.at.x), float(a.at.y)};
        switch (a.kind) {
            case AnimDiagramAsk::Kind::None: break;
            case AnimDiagramAsk::Kind::Copy: copy(ui); break;
            case AnimDiagramAsk::Kind::Paste: paste(ui, at); break;
            case AnimDiagramAsk::Kind::Duplicate: duplicate(); break;
            case AnimDiagramAsk::Kind::AddClip: add_state(AnimNodeKind::Clip, {}); break;
            case AnimDiagramAsk::Kind::Rename: open_rename(a.from); break;
            case AnimDiagramAsk::Kind::Link: finish_link(a.from, a.to, a.fromEntry); break;
            case AnimDiagramAsk::Kind::GoUp: go_up(); break;
            case AnimDiagramAsk::Kind::Nudge: nudge(a.dx, a.dy, a.repeat); break;
            case AnimDiagramAsk::Kind::Fit: view_.request = toolui::CanvasRequest::Fit; break;
        }
        ui.invalidate();
    }
}

// ------------------------------------------------------------------------------------------------------------- declare --
void AnimGraphPanel::declare(toolui::Ui& ui) {
    nodes_.clear();
    lists_.clear();
    plotPoints_.clear();
    plotId_.clear();
    if (!ed_.engine_) return;
    ensure_model();
    scale_ = ui.scale();
    toolui::Layout column;
    column.grow = 1.0f;
    column.minHeight = 0.0f;
    column.minWidth = 0.0f;
    column.gap = toolui::Space::X4;
    ui.column("graph", column);
    if (!model_->is_open()) {
        declare_empty(ui);
    } else {
        sync_diagram();
        declare_toolbar(ui);
        if (!model_->loaded()) {
            if (!status_.empty()) note_line(ui, "status", literal_text(status_), false);
            note_line(ui, "error", literal_text(model_->error()), false);
            toolui::ButtonProps again;
            again.name = "editor.animgraph.reload"_k;
            again.tooltip = "editor.animgraph.reloadTip"_k;
            again.layout.alignSelf = toolui::Align::Start;
            const auto r = toolui::button(ui, "reload", again);
            mark("ag:reload", ui, r.node);
            if (r.clicked) {
                status_.clear();
                model_->reload();
                remember_file();
                drop_stale_selection();
                ui.invalidate();
            }
        } else {
            declare_status(ui);
            const toolui::NodeIndex self = ui.open("main", [] {
                toolui::NodeDesc row;
                row.layout.direction = toolui::Direction::Row;
                row.layout.grow = 1.0f;
                row.layout.minHeight = 0.0f;
                row.layout.minWidth = 0.0f;
                row.layout.gap = toolui::Space::X8;
                return row;
            }());
            const float width = self == toolui::kNoNode ? 0.0f : ui.last_rect(ui.node(self).id).w / scale_;
            // The side takes its width from the frame before, so the diagram is fitted once that has stopped changing.
            sized_ = self == toolui::kNoNode || (width > 0.0f && width == mainWidth_);
            mainWidth_ = width;
            const float side = std::min(std::clamp(width * 0.36f, 250.0f, 390.0f), std::max(160.0f, width * 0.55f));
            declare_canvas(ui);
            toolui::Layout beside;
            beside.width = side;
            beside.shrink = 0.0f;
            beside.minHeight = 0.0f;
            ui.column("side", beside);
            declare_side(ui);
            ui.close();
            ui.close();  // main
            declare_menu(ui);
            declare_add(ui);
            declare_rename(ui);
            declare_link(ui);
        }
    }
    ui.close();
}

void AnimGraphPanel::declare_empty(toolui::Ui& ui) {
    note_line(ui, "intro", "editor.animgraph.intro"_k, true);
    ui.row("bar", row_layout());
    declare_open(ui);
    const Entity sel = ed_.selected();
    if (!sel.is_null())
        if (const Animator* a = ed_.world().get<Animator>(sel)) {
            const std::string id = ed_.world().id_of(sel);
            toolui::ButtonProps p;
            p.name =
                toolui::Text("editor.animgraph.openSelected"_k, Json::object({{"name", ed_.world().info(sel).name}}));
            p.tooltip = "editor.animgraph.openSelectedTip"_k;
            const auto r = toolui::button(ui, "selected", p);
            mark("ag:open:selected", ui, r.node);
            if (r.clicked) {
                const std::string graph = a->graph;  // open() reads the world again
                open(graph, graph.empty() ? id : std::string(), id);
                ui.invalidate();
            }
        }
    ui.close();
}

void AnimGraphPanel::declare_open(toolui::Ui& ui) {
    toolui::ButtonProps p;
    if (!model_->is_open())
        p.name = "editor.animgraph.openGraph"_k;
    else if (model_->graph().empty())
        p.name = "editor.animgraph.inline"_k;
    else
        p.name = literal_text(model_->graph());
    p.tooltip = "editor.animgraph.openTip"_k;
    const std::string anchor = ui.child_id("open");
    const auto r = toolui::button(ui, "open", p);
    mark("ag:open", ui, r.node);
    if (r.clicked) {
        openOpen_ = !openOpen_;
        openListedAt_.reset();
        ui.invalidate();
    }
    if (!openOpen_) return;
    if (openListedAt_ != ed_.files_revision()) {
        openListedAt_ = ed_.files_revision();
        openEntries_.clear();
        for (const std::string& f : project_files({".animgraph.json"})) {
            toolui::SearchEntry e;
            e.key = f;
            e.name = literal_text(f);
            openEntries_.push_back(std::move(e));
        }
        ++openRevision_;
    }
    toolui::PopoverProps pop;
    pop.name = "editor.animgraph.openGraph"_k;
    pop.anchor = anchor;
    std::string chosen;
    const auto state = toolui::popover(ui, "openlist", pop, [&] {
        if (openEntries_.empty()) {
            note_line(ui, "none", "editor.animgraph.noFiles"_k, true);
            return;
        }
        toolui::SearchBoxProps s;
        s.name = "editor.animgraph.openGraph"_k;
        s.placeholder = "editor.animgraph.openSearch"_k;
        s.entries = openEntries_;
        s.revision = openRevision_;
        s.inlineResults = true;
        s.layout.width = 320.0f;
        const auto found = toolui::search_box(ui, "files", s);
        mark("ag:open:search", ui, found.node);
        chosen = found.chosen;
    });
    if (!chosen.empty() || state.closed) {
        openOpen_ = false;
        ui.invalidate();
    }
    if (!chosen.empty()) open(chosen, {}, model_->entity().empty() ? liveEntity_ : model_->entity());
}

void AnimGraphPanel::declare_toolbar(toolui::Ui& ui) {
    const bool loaded = model_->loaded();
    const toolui::Text why = blocked();
    const auto button = [&](std::string_view key, const std::string& at, const toolui::Text& name,
                            const toolui::Text& tip, bool enabled, const toolui::Text& reason) {
        toolui::ButtonProps p;
        p.name = name;
        p.tooltip = tip;
        p.enabled = enabled;
        p.reason = reason;
        const auto r = toolui::button(ui, key, p);
        mark(at, ui, r.node);
        return r.clicked;
    };

    ui.row("bar", row_layout());
    declare_open(ui);
    // Where we are: the layer, then the machines down to the level on screen.
    if (loaded) {
        std::vector<std::string> parts;
        for (std::size_t from = 0; !model_->machine().empty() && from <= model_->machine().size();) {
            const std::size_t to = std::min(model_->machine().find('/', from), model_->machine().size());
            parts.push_back(model_->machine().substr(from, to - from));
            from = to + 1;
        }
        const toolui::Text base = model_->layer().empty() ? toolui::Text("editor.animgraph.base"_k)
                                                          : toolui::Text("editor.animgraph.layerNamed"_k,
                                                                         Json::object({{"name", model_->layer()}}));
        std::string path;
        for (std::size_t i = 0; i <= parts.size(); ++i) {
            if (i > 0) {
                path += (path.empty() ? "" : "/") + parts[i - 1];
                toolui::LabelProps gt;
                gt.text = literal_text(">");
                gt.dim = true;
                toolui::label(ui, "gt" + std::to_string(i), gt);
            }
            const std::string target = path;
            if (button("crumb" + std::to_string(i), "ag:crumb:" + std::to_string(i),
                       i == 0 ? base : literal_text(parts[i - 1]),
                       i == 0 ? "editor.animgraph.crumbBaseTip"_k : "editor.animgraph.crumbTip"_k, i < parts.size(),
                       "editor.animgraph.crumbHere"_k)) {
                show_machine(target);
                ui.invalidate();
            }
        }
        const std::string addId = ui.child_id("add");
        if (button("add", "ag:add", "editor.animgraph.addState"_k, "editor.animgraph.addStateTip"_k, why.empty(),
                   why)) {
            addOpen_ = !addOpen_;
            addAnchor_ = addId;
            addAtSet_ = false;
            ui.invalidate();
        }
        if (button("fit", "ag:fit", "editor.animgraph.fit"_k, "editor.animgraph.fitTip"_k, true, {})) {
            view_.request = toolui::CanvasRequest::Fit;
            ui.invalidate();
        }
        {
            std::size_t picked = 0;
            for (const std::string& k : selection_.keys)
                if (diagram_.node_of(k) >= 0) ++picked;
            const bool can = why.empty() && picked >= 2;
            const auto say = [&](const toolui::Text& t) { return ui.strings().resolve(t); };
            std::vector<menus::Item> items;
            const auto item = [&](const toolui::Text& name, const char* key, int kind, bool enabled) {
                menus::Item it = menus::action(say(name), [this, kind] { align(kind); }, enabled);
                it.key = key;
                items.push_back(std::move(it));
            };
            item("editor.animgraph.alignLeft"_k, "left", 0, can);
            item("editor.animgraph.alignTop"_k, "top", 1, can);
            item("editor.animgraph.spreadAcross"_k, "across", 2, can && picked >= 3);
            item("editor.animgraph.spreadDown"_k, "down", 3, can && picked >= 3);
            toolui::MenuButtonProps m;
            m.name = "editor.animgraph.align"_k;
            m.items = std::move(items);
            m.tooltip = "editor.animgraph.alignTip"_k;
            m.enabled = can;
            m.reason = why.empty() ? toolui::Text("editor.animgraph.alignNeeds"_k) : why;
            const auto r = toolui::menu_button(ui, "align", m);
            mark("ag:align", ui, r.node);
        }
        int errors = 0, warnings = 0;
        for (const Json& f : findings_) (text(f, "severity") == "error" ? errors : warnings)++;
        if (button("check", "ag:check",
                   checked_ && errors + warnings > 0
                       ? toolui::Text("editor.animgraph.checkCount"_k,
                                      Json::object({{"errors", errors}, {"warnings", warnings}}))
                       : toolui::Text("editor.animgraph.check"_k),
                   "editor.animgraph.checkTip"_k, true, {})) {
            run_check();
            tab_ = Tab::Check;
            ui.invalidate();
        }
        if (ed_.play_ != PlayState::Edit) {
            const bool paused = ed_.play_ == PlayState::Paused;
            if (button("pause", "ag:pause", paused ? "editor.animgraph.resume"_k : "editor.animgraph.pause"_k,
                       paused ? "editor.animgraph.resumeTip"_k : "editor.animgraph.pauseTip"_k, true, {})) {
                if (paused)
                    ed_.play();
                else
                    ed_.pause();
                ui.invalidate();
            }
            if (button("step", "ag:step", "editor.animgraph.step"_k, "editor.animgraph.stepTip"_k, true, {})) {
                ed_.step_once();
                ui.invalidate();
            }
        }
        declare_find(ui);
    }
    ui.close();
}

void AnimGraphPanel::declare_status(toolui::Ui& ui) {
    if (const toolui::Text why = blocked(); !why.empty()) note_line(ui, "blocked", why, false);
    if (!inlineNote_.empty()) note_line(ui, "inline", literal_text(inlineNote_), true);
    if (!status_.empty()) note_line(ui, "status", literal_text(status_), false);
}

void AnimGraphPanel::declare_canvas(toolui::Ui& ui) {
    const toolui::Text why = blocked();
    canvasId_ = ui.child_id("canvas");
    const Rect was = ui.last_rect(canvasId_);
    const Vec2 size{was.w, was.h};
    if (fitPending_ && sized_) {
        view_.request = toolui::CanvasRequest::Fit;
        fitPending_ = false;
    } else if (fitPending_) {
        ui.invalidate();
    }
    // What the tool needs to know before the keys of this build reach it.
    tool_.editable = why.empty();
    tool_.primary = ui.input_settings().mac ? toolui::mods::kSuper : toolui::mods::kCtrl;
    tool_.selectedNode = single_node();
    bool anyNode = false;
    for (const std::string& k : selection_.keys)
        if (diagram_.node_of(k) >= 0) anyNode = true;
    tool_.nodesSelected = anyNode;
    tool_.anySelected = !selection_.keys.empty();
    tool_.inMachine = !model_->machine().empty();
    tool_.zoom = view_.zoomX;
    if (size.x > 0.0f) {
        const toolui::CanvasTransform t = toolui::canvas_transform(view_, size, scale_);
        tool_.away = t.to_canvas(Vec2{size.x * 0.3f, size.y * 0.4f});
        if (!hovering_) tool_.pointer = tool_.away;
    }
    diagram_.anyText = ui.strings().resolve("editor.animgraph.anyState"_k);
    diagram_.historyText = ui.strings().resolve("editor.animgraph.historyMark"_k);
    diagram_.set_single(tool_.selectedNode);

    std::string hint;
    if (tool_.linking())
        hint = ui.strings().resolve(tool_.link_from_entry() ? "editor.animgraph.linkEntryHint"_k
                                                            : "editor.animgraph.linkHint"_k);
    else if (diagram_.nodes().size() <= 1)
        hint = ui.strings().resolve("editor.animgraph.emptyHint"_k);

    toolui::CanvasViewProps c;
    c.name = "editor.animgraph.canvas"_k;
    c.model = &diagram_;
    c.view = &view_;
    c.selection = &selection_;
    c.selectionRevision = selectionRevision_;
    c.limits.minZoomX = c.limits.minZoomY = 0.15;
    c.limits.maxZoomX = c.limits.maxZoomY = 2.5;
    c.movable = why.empty();
    c.tool = &tool_;
    c.overlay = [this, hint](toolui::CanvasPainter& p) {
        tool_.draw_overlay(p);
        if (hint.empty()) return;
        toolui::CanvasTextLook look;
        look.color = toolui::ColorRole::TextDim;
        look.font = toolui::FontStep::Body;
        p.px_text({10.0f * p.scale(), 8.0f * p.scale()}, hint, look);
    };
    c.drawRevision = diagram_.paint() * 2 + (hint.empty() ? 0 : 1) + tool_.drawn() * 1000003u;
    if (const int hot = diagram_.node_of(hotKey_); hot >= 0)
        if (const std::string mark = diagram_.mark_text(diagram_.nodes()[std::size_t(hot)].name); !mark.empty())
            c.tooltip = literal_text(mark);
    c.layout.grow = 1.0f;
    c.layout.minWidth = 100.0f;
    c.layout.minHeight = 0.0f;

    const std::vector<std::string> before(selection_.keys.begin(), selection_.keys.end());
    diagram_.reset_drawn();
    const auto started = std::chrono::steady_clock::now();
    const toolui::CanvasViewResult r = toolui::canvas_view(ui, "canvas", c);
    if (diagram_.drawn() > 0) {
        drawn_ = diagram_.drawn();
        drawMs_ = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - started).count();
    }
    mark("ag:canvas", ui, r.node);
    canvasRect_ = ui.last_rect(canvasId_);
    if (wantsFocus_) {
        ui.set_focus(canvasId_);
        wantsFocus_ = false;
    }
    after_canvas(r, ui, before);
}

void AnimGraphPanel::after_canvas(const toolui::CanvasViewResult& r, toolui::Ui& ui,
                                  const std::vector<std::string>& before) {
    hovering_ = r.hovered;
    if (r.hovered) {
        tool_.pointer = r.pointer;
        if (tool_.point(r.pointer)) ui.invalidate();
    }
    if (r.hot != hotKey_) {
        hotKey_ = r.hot;
        ui.invalidate();
    }
    if (r.changed) {
        // An arrow is selected alone; in a selection of several only the nodes count.
        std::vector<std::string> now(selection_.keys.begin(), selection_.keys.end()), added;
        for (const std::string& k : now)
            if (std::find(before.begin(), before.end(), k) == before.end()) added.push_back(k);
        if (added.size() == 1 && diagram_.edge_of(added.front()) >= 0) {
            set_selection({added.front()});
        } else if (now.size() > 1) {
            std::erase_if(now, [&](const std::string& k) { return diagram_.edge_of(k) >= 0; });
            if (now.size() != selection_.keys.size()) set_selection(std::move(now));
        }
        blendPoint_ = -1;
        previewSet_ = false;
        tab_ = Tab::Selection;
        stamp_selection();
        ui.invalidate();
    }
    if (r.move) {
        const toolui::CanvasMove& m = *r.move;
        if (m.started) {
            diagram_.begin_move(m.keys);
            moving_ = true;
        }
        if (m.cancelled) {
            diagram_.end_move();
            moving_ = false;
        } else {
            diagram_.move(m.dx, m.dy);
            if (m.ended) {
                const std::map<std::string, Vec2> places = diagram_.moved_places();
                diagram_.end_move();
                moving_ = false;
                if (!places.empty() && (m.dx != 0.0 || m.dy != 0.0) && blocked().empty())
                    commit(model_->move_nodes(places));
            }
        }
        ui.invalidate();
    }
    if (!r.remove.empty()) {
        delete_selection();
        ui.invalidate();
    }
    if (r.activated) {
        const int i = diagram_.node_of(*r.activated);
        if (i >= 0 && diagram_.nodes()[std::size_t(i)].kind == AnimNodeKind::Machine) {
            enter_machine(diagram_.nodes()[std::size_t(i)].name);
            ui.invalidate();
        }
    }
    if (r.doubleClicked && blocked().empty()) {
        addOpen_ = true;
        addAnchor_ = canvasId_;
        addAt_ = Vec2{float(r.doubleClicked->x), float(r.doubleClicked->y)};
        addAtSet_ = true;
        ui.invalidate();
    }
    if (r.context) {
        const std::string key = r.context->key;
        if (!key.empty() && !selection_.contains(key)) set_selection({key});
        contextKey_ = key;
        menuGeneration_ = model_->generation();
        contextAt_ = Vec2{float(r.context->at.x), float(r.context->at.y)};
        menuKeyboard_ = !r.hovered;
        menuAt_ = Rect{canvasRect_.x + 12.0f * scale_, canvasRect_.y + 12.0f * scale_, 1.0f, 1.0f};
        if (const auto at = ui.pointer(); at && r.hovered) menuAt_ = Rect{at->x, at->y, 1.0f, 1.0f};
        menu_ = {menus::Item{}};  // filled by declare_menu
        ui.invalidate();
    }
    run_asks(ui);
}

void AnimGraphPanel::declare_menu(toolui::Ui& ui) {
    if (menu_.empty()) return;
    if (menuGeneration_ != model_->generation()) {  // read again: an arrow's number may name another one now
        menu_.clear();
        ui.invalidate();
        return;
    }
    const toolui::Text why = blocked();
    const bool can = why.empty();
    const auto say = [&](const toolui::Text& t) { return ui.strings().resolve(t); };
    menu_.clear();
    const auto add = [&](const char* key, const toolui::Text& name, const toolui::Text& tip, const char* shortcut,
                         bool enabled, std::function<void()> run) {
        menus::Item it = menus::action(say(name), std::move(run), enabled);
        it.key = key;
        it.atName = std::string("ag:menu:") + key;
        it.tooltip = say(tip);
        it.shortcut = shortcut;
        if (!enabled && !can) it.reason = say(why);
        menu_.push_back(std::move(it));
    };
    const std::string key = contextKey_;
    const int hit = diagram_.node_of(key), edge = diagram_.edge_of(key);
    toolui::Ui* host = &ui;
    if (hit >= 0) {
        const AnimViewNode n = diagram_.nodes()[std::size_t(hit)];
        const std::string name = n.name;
        if (n.kind != AnimNodeKind::Exit) {
            if (n.kind == AnimNodeKind::Entry)
                add("start", "editor.animgraph.setStartState"_k, "editor.animgraph.setStartStateTip"_k, "T", can,
                    [this, key] { tool_.start_link(key); });
            else
                add("link", "editor.animgraph.makeTransition"_k, "editor.animgraph.makeTransitionTip"_k, "T", can,
                    [this, key] { tool_.start_link(key); });
        }
        if (n.is_state()) {
            if (n.kind == AnimNodeKind::Machine)
                add("open", "editor.animgraph.openMachine"_k, "editor.animgraph.openMachineTip"_k, "Enter", true,
                    [this, name] { enter_machine(name); });
            add("set-start", "editor.animgraph.setStart"_k, "editor.animgraph.setStartTip"_k, "", can && !n.start,
                [this, name] { commit(model_->set_start(name)); });
            add("rename", "editor.animgraph.rename"_k, "editor.animgraph.renameTip"_k, "F2", can,
                [this, name] { open_rename(name); });
            add("duplicate", "editor.animgraph.duplicate"_k, "editor.animgraph.duplicateTip"_k, "Mod+D", can,
                [this] { duplicate(); });
            add("copy", "editor.animgraph.copy"_k, "editor.animgraph.copyTip"_k, "Mod+C", true,
                [this, host] { copy(*host); });
            add("delete", "editor.animgraph.delete"_k, "editor.animgraph.deleteTip"_k, "Delete", can,
                [this] { delete_selection(); });
        }
    } else if (edge >= 0) {
        const int index = diagram_.edges()[std::size_t(edge)].index;
        const int count = int(model_->level_transitions().size());
        if (index >= 0) {
            add("up", "editor.animgraph.tryEarlier"_k, "editor.animgraph.tryEarlierTip"_k, "", can && index > 0,
                [this, index] {
                    if (commit(model_->move_transition(index, index - 1))) select_transition(index - 1);
                });
            add("down", "editor.animgraph.tryLater"_k, "editor.animgraph.tryLaterTip"_k, "", can && index + 1 < count,
                [this, index] {
                    if (commit(model_->move_transition(index, index + 1))) select_transition(index + 1);
                });
            add("delete", "editor.animgraph.deleteTransition"_k, "editor.animgraph.deleteTransitionTip"_k, "Delete",
                can, [this] { delete_selection(); });
        }
    } else {
        const Vec2 at = contextAt_;
        add("clip", "editor.animgraph.addClip"_k, "editor.animgraph.addClipTip"_k, "N", can,
            [this, at] { add_state(AnimNodeKind::Clip, {}, at); });
        add("blend", "editor.animgraph.addBlend"_k, "editor.animgraph.addBlendTip"_k, "", can,
            [this, at] { add_state(AnimNodeKind::Blend, {}, at); });
        add("machine", "editor.animgraph.addMachine"_k, "editor.animgraph.addMachineTip"_k, "", can,
            [this, at] { add_state(AnimNodeKind::Machine, {}, at); });
        add("named", "editor.animgraph.addNamed"_k, "editor.animgraph.addNamedTip"_k, "", can, [this, at] {
            addOpen_ = true;
            addAnchor_ = canvasId_;
            addAt_ = at;
            addAtSet_ = true;
        });
        add("paste", "editor.animgraph.paste"_k, "editor.animgraph.pasteTip"_k, "Mod+V", can,
            [this, host, at] { paste(*host, at); });
        add("fit", "editor.animgraph.fit"_k, "editor.animgraph.fitTip"_k, "F", true,
            [this] { view_.request = toolui::CanvasRequest::Fit; });
        add("up-level", "editor.animgraph.upLevel"_k, "editor.animgraph.upLevelTip"_k, "Escape",
            !model_->machine().empty(), [this] { go_up(); });
    }
    if (menu_.empty()) return;
    toolui::PopupMenuProps popup;
    popup.name = "editor.animgraph.canvas"_k;
    popup.items = menu_;
    popup.where.rect = menuAt_;
    popup.keyboard = menuKeyboard_;
    const auto r = toolui::popup_menu(ui, "menu", popup);
    if (r.closed) {
        menu_.clear();
        ui.invalidate();
    }
}

// The list of "Add state": every kind, and a clip state per clip, found by typing.
void AnimGraphPanel::declare_add(toolui::Ui& ui) {
    if (!addOpen_) return;
    addEntries_.clear();
    const auto entry = [&](const std::string& key, toolui::Text name, toolui::Text detail) {
        toolui::SearchEntry e;
        e.key = key;
        e.name = std::move(name);
        e.detail = std::move(detail);
        addEntries_.push_back(std::move(e));
    };
    entry("clip", "editor.animgraph.clipState"_k, "editor.animgraph.addClipTip"_k);
    entry("blend", "editor.animgraph.blendSpace"_k, "editor.animgraph.addBlendTip"_k);
    entry("machine", "editor.animgraph.machine"_k, "editor.animgraph.addMachineTip"_k);
    for (const std::string& clip : clip_names())
        entry("clip:" + clip, toolui::Text("editor.animgraph.clipOf"_k, Json::object({{"name", clip}})),
              toolui::Text());
    toolui::PopoverProps pop;
    pop.name = "editor.animgraph.addState"_k;
    pop.anchor = addAnchor_;
    if (addAnchor_ == canvasId_) pop.side = toolui::Side::Center;
    std::string chosen;
    const auto state = toolui::popover(ui, "addlist", pop, [&] {
        toolui::SearchBoxProps s;
        s.name = "editor.animgraph.addState"_k;
        s.placeholder = "editor.animgraph.addSearch"_k;
        s.entries = addEntries_;
        s.revision = model_->generation();
        s.inlineResults = true;
        s.layout.width = 260.0f;
        const auto found = toolui::search_box(ui, "kinds", s);
        mark("ag:add:search", ui, found.node);
        chosen = found.chosen;
    });
    if (!chosen.empty() || state.closed) {
        addOpen_ = false;
        ui.invalidate();
    }
    if (chosen.empty()) return;
    const std::optional<Vec2> at = addAtSet_ ? std::optional<Vec2>(addAt_) : std::nullopt;
    if (chosen.starts_with("clip:"))
        add_state(AnimNodeKind::Clip, chosen.substr(5), at);
    else
        add_state(chosen == "blend"     ? AnimNodeKind::Blend
                  : chosen == "machine" ? AnimNodeKind::Machine
                                        : AnimNodeKind::Clip,
                  {}, at);
}

// Every state of every layer and machine, found by name.
void AnimGraphPanel::declare_find(toolui::Ui& ui) {
    if (findKey_ != model_->generation()) {
        findKey_ = model_->generation();
        findEntries_.clear();
        const auto walk = [&](const auto& self, const Json& states, const std::string& layer, const std::string& path,
                              int depth) -> void {
            if (!states.is_object() || depth > 16) return;
            for (auto it = states.begin(); it != states.end() && findEntries_.size() < 20000; ++it) {
                const std::string part = path.empty() ? it.key() : path + "/" + it.key();
                toolui::SearchEntry e;
                e.key = layer.empty() ? part : "layer " + layer + ": " + part;
                e.name = literal_text(it.key());
                std::string where = layer;
                if (!path.empty()) where += (where.empty() ? "" : ": ") + path;
                e.detail = literal_text(where);
                findEntries_.push_back(std::move(e));
                self(self, get(it.value(), "states"), layer, part, depth + 1);
            }
        };
        const Json& doc = model_->doc();
        walk(walk, get(doc, "states"), {}, {}, 0);
        for (const Json& l : get(doc, "layers"))
            if (const std::string name = text(l, "name"); !name.empty()) walk(walk, get(l, "states"), name, {}, 0);
        ++findRevision_;
    }
    toolui::SearchBoxProps s;
    s.name = "editor.animgraph.find"_k;
    s.placeholder = "editor.animgraph.find"_k;
    s.tooltip = "editor.animgraph.findTip"_k;
    s.entries = findEntries_;
    s.revision = findRevision_;
    s.reset = findReset_;
    s.layout = sized(150.0f);
    const auto r = toolui::search_box(ui, "find", s);
    mark("ag:find", ui, r.node);
    if (!r.chosen.empty()) {
        ++findReset_;
        go_to(r.chosen);
        wantsFocus_ = true;
    }
}

void AnimGraphPanel::declare_rename(toolui::Ui& ui) {
    if (renameFrom_.empty()) return;
    if (!blocked().empty() || model_->view().find_name(renameFrom_) < 0) {  // gone or locked under the dialog
        renameFrom_.clear();
        ui.invalidate();
        return;
    }
    const bool ok = !renameTo_.empty() && renameTo_.find('/') == std::string::npos;
    toolui::DialogProps p;
    p.title = "editor.animgraph.renameTitle"_k;
    p.buttons = {{"cancel", "editor.animgraph.cancel"_k, false, true, false, true, {}, "editor.animgraph.keepTip"_k},
                 {"ok", "editor.animgraph.rename"_k, true, false, false, ok, "editor.animgraph.badName"_k,
                  "editor.animgraph.renameOkTip"_k}};
    const std::string dialogId = ui.child_id("rename");
    std::string nameId;
    const auto r = toolui::dialog(ui, "rename", p, [&](toolui::DialogResult& d) {
        toolui::TextFieldProps f;
        f.name = "editor.animgraph.name"_k;
        f.value = renameTo_;
        f.tooltip = "editor.animgraph.renameFieldTip"_k;
        const auto t = toolui::text_field(ui, "name", f);
        mark("ag:rename:name", ui, t.node);
        if (t.node != toolui::kNoNode) renameTo_ = t.value;
        if (t.submitted) d.submit = true;
    });
    if (ok) nodes_.emplace_back("ag:rename:ok", dialogId + "/buttons/ok");
    if (r.chosen.empty()) return;
    const std::string from = renameFrom_, to = renameTo_;
    renameFrom_.clear();
    if (r.chosen == "ok") rename(from, to);
    wantsFocus_ = true;
    ui.invalidate();
}

void AnimGraphPanel::declare_link(toolui::Ui& ui) {
    if (linkFrom_.empty()) return;
    const AnimView& v = model_->view();
    const int from = v.find_name(linkFrom_);
    if (!blocked().empty() || from < 0 || v.find_name(linkTo_) < 0) {
        linkFrom_.clear();
        ui.invalidate();
        return;
    }
    const bool machine = v.nodes[std::size_t(from)].kind == AnimNodeKind::Machine;
    toolui::DialogProps p;
    p.title = literal_text((linkFrom_ == "*" ? ui.strings().resolve("editor.animgraph.anyState"_k) : linkFrom_) +
                           " -> " + linkTo_);
    const bool condition = !linkWhen_.empty();
    p.buttons = {
        {"cancel", "editor.animgraph.cancel"_k, false, true},
        {"exit", "editor.animgraph.atExit"_k, false, false, false, true, {}, "editor.animgraph.atExitTip"_k},
        {"finish", "editor.animgraph.onFinish"_k, false, false, false, true, {}, "editor.animgraph.onFinishTip"_k},
        {"ok", "editor.animgraph.addWithCondition"_k, true, false, false, condition,
         "editor.animgraph.needsCondition"_k, "editor.animgraph.addWithConditionTip"_k}};
    if (machine)
        p.buttons.insert(
            p.buttons.begin() + 3,
            toolui::DialogButton{
                "onexit", "editor.animgraph.onExit"_k, false, false, false, true, {}, "editor.animgraph.onExitTip"_k});
    const std::string dialogId = ui.child_id("link");
    const auto r = toolui::dialog(ui, "link", p, [&](toolui::DialogResult& d) {
        bool submitted = false;
        declare_condition(ui, "ag:when-link", linkWhen_, {}, submitted);
        if (submitted) d.submit = true;
    });
    for (const toolui::DialogButton& b : p.buttons)
        if (b.enabled && b.key != "cancel") nodes_.emplace_back("ag:link:" + b.key, dialogId + "/buttons/" + b.key);
    if (r.chosen.empty()) return;
    const std::string a = linkFrom_, b = linkTo_, when = linkWhen_;
    linkFrom_.clear();
    wantsFocus_ = true;
    ui.invalidate();
    if (r.chosen == "ok" && !when.empty())
        link(a, b, Json::object({{"when", when}}), false);
    else if (r.chosen == "exit")
        link(a, b, Json::object({{"exitTime", 1.0}}), false);
    else if (r.chosen == "finish")
        link(a, b, Json::object({{"onFinish", true}}), false);
    else if (r.chosen == "onexit")
        link(a, b, Json::object(), true);
}

// A condition: what is typed, what is wrong with it and the parameters that complete its last word. True in the build
// where it is to be applied: the field was left or Enter pressed with another text than `stored`, or a name was picked.
bool AnimGraphPanel::declare_condition(toolui::Ui& ui, const std::string& trackName, std::string& buffer,
                                       const std::string& stored, bool& submitted) {
    bool apply = false;
    toolui::TextFieldProps f;
    f.name = "editor.animgraph.when"_k;
    f.value = buffer;
    f.placeholder = literal_text("speed > 0.1 && grounded");
    f.tooltip = "editor.animgraph.whenTip"_k;
    const toolui::Text why = blocked();
    f.enabled = why.empty();
    f.reason = why;
    // Tab completes a name that is partly typed; with nothing to complete it moves on, as everywhere else.
    const std::string fieldId = ui.child_id("when");
    const Json& paramList = get(model_->doc(), "params");
    const auto partial = [&] {
        return why.empty() && !buffer.empty() && !anim_condition_completions(buffer, paramList).empty() &&
               anim_apply_completion(buffer, "") != buffer;
    };
    for (const toolui::FieldInput& in : ui.response(fieldId).input)
        if (in.kind == toolui::FieldInput::Kind::Key && in.key == toolui::UiKey::Tab && in.modifiers == 0 &&
            partial()) {
            buffer = anim_apply_completion(buffer, anim_condition_completions(buffer, paramList).front());
            f.value = buffer;
            ++whenReset_;
            whenTabbed_ = fieldId;
            whenError_.clear();
            ui.invalidate();
        }
    f.takesTab = partial();
    f.reset = whenReset_;
    std::string error = whenError_;
    if (!buffer.empty()) {
        const auto compiled = compile_anim_condition(buffer);
        if (!compiled->valid) error = std::format("Column {}: expected {}", compiled->column, compiled->expected);
    }
    if (!error.empty()) f.error = literal_text(error);
    const auto t = toolui::text_field(ui, "when", f);
    mark(trackName, ui, t.node);
    if (t.node != toolui::kNoNode && t.value != buffer) {
        buffer = t.value;
        whenError_.clear();
        ui.invalidate();
    }
    submitted = t.submitted;
    // (a completion alone is no edit of the field's own: it is applied by Enter or on leaving, as typed text is)
    const bool left = whenTabbed_ == fieldId && !ui.response(fieldId).focused && !ui.response(fieldId).focusGained;
    if ((t.committed || t.submitted || left) && buffer != stored) apply = true;
    if (t.committed || t.submitted || left) whenTabbed_.clear();
    if (!buffer.empty()) {
        const auto compiled = compile_anim_condition(buffer);
        if (compiled->valid) {
            std::set<std::string> names;
            collect_names(*compiled, names);
            const Json& params = get(model_->doc(), "params");
            std::string unknown;
            for (const std::string& n : names)
                if (!params.is_object() || !params.contains(n)) {
                    if (!unknown.empty()) unknown += ", ";
                    unknown += n;
                }
            if (!unknown.empty())
                note_line(ui, "unknown",
                          toolui::Text("editor.animgraph.unknownNames"_k, Json::object({{"names", unknown}})), true);
        }
    }
    std::vector<std::string> offers = anim_condition_completions(buffer, get(model_->doc(), "params"));
    if (offers.size() > 8) offers.resize(8);
    if (!offers.empty()) {
        ui.row("complete", row_layout());
        for (const std::string& name : offers) {
            toolui::ButtonProps b;
            b.name = literal_text(name);
            b.tooltip = "editor.animgraph.completeTip"_k;
            b.enabled = why.empty();
            b.reason = why;
            const auto r = toolui::button(ui, menus::escaped_key(name), b);
            mark("ag:complete:" + name, ui, r.node);
            if (r.clicked) {
                buffer = anim_apply_completion(buffer, name);
                whenError_.clear();
                if (!stored.empty()) apply = true;
                ui.invalidate();
            }
        }
        ui.close();
    }
    return apply;
}

// ----------------------------------------------------------------------------------------------------- the editor's side --
AnimGraphPanel& Editor::anim_graph_panel() {
    if (!animGraph_) animGraph_ = std::make_shared<AnimGraphPanel>(*this);
    return *animGraph_;
}

void Editor::anim_graph_apply_undo(const Json& entry, bool forward) { anim_graph_panel().apply_undo(entry, forward); }

bool Editor::open_anim_graph(const std::string& graph, const std::string& entity, const std::string& live) {
    return anim_graph_panel().open(graph, entity, live);
}

}  // namespace fa::editor
