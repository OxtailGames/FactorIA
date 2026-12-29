#include "project_windows.h"

#include <algorithm>
#include <fstream>
#include <set>
#include <system_error>

#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/core/pubkey.h"
#include "fa/platform/app.h"
#include "fa/script/window_support.h"
#include "fa/tooling/project_trust.h"
#include "fa/toolui/data.h"
#include "fa/toolui/widgets/basic.h"

namespace fa::editor {

namespace {

namespace stdfs = std::filesystem;

constexpr std::size_t kMaxWindows = 64;
constexpr std::uintmax_t kMaxWindowFile = std::uintmax_t(1) << 20;
constexpr std::uintmax_t kMaxUndoBytes = std::uintmax_t(32) << 20;  // of the files one command changed
constexpr double kStillWorking = 0.5;                                // seconds before the window says so
constexpr std::string_view kPanelPrefix = "window.";
constexpr const char* kFilesKey = "$windowFiles";

bool window_id_ok(std::string_view id) {
    return !id.empty() && id.size() <= 64 && std::all_of(id.begin(), id.end(), [](char c) {
        return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_' || c == '-' ||
               c == '.';
    });
}

toolui::Text words(const char* en, const char* es) {
    return toolui::Text::localized(Json{{"en", en}, {"es", es}});
}

// The bytes of a file; nothing: it is not there. `tooBig` is set for one larger than `most`.
std::optional<std::string> read_bytes_of(const stdfs::path& file, std::uintmax_t most, bool& tooBig) {
    std::error_code ec;
    if (!stdfs::is_regular_file(file, ec)) return std::nullopt;
    const std::uintmax_t size = stdfs::file_size(file, ec);
    if (ec || size > most) {
        tooBig = true;
        return std::nullopt;
    }
    std::ifstream in(file, std::ios::binary);
    if (!in) return std::nullopt;
    std::string bytes(std::size_t(size), '\0');
    in.read(bytes.data(), std::streamsize(size));
    bytes.resize(std::size_t(std::max<std::streamsize>(in.gcount(), 0)));
    return bytes;
}

Json packed(const std::optional<std::string>& bytes) {
    if (!bytes) return Json();
    return crypto::base64url_encode(crypto::ByteView(reinterpret_cast<const std::uint8_t*>(bytes->data()), bytes->size()));
}

std::optional<std::string> unpacked(const Json& value) {
    if (!value.is_string()) return std::nullopt;
    const Result<crypto::Bytes> bytes = crypto::base64url_decode(value.get_ref<const std::string&>());
    if (!bytes.ok()) return std::nullopt;
    return std::string(bytes.value().begin(), bytes.value().end());
}

// The one spelling of a path: a command may write through the link that leads to a folder (macOS's /var) and the
// editor hold the other name of it.
stdfs::path spelled(const stdfs::path& file) {
    std::error_code ec;
    stdfs::path out = stdfs::weakly_canonical(stdfs::absolute(file, ec), ec);
    return ec ? file.lexically_normal() : out;
}

// What the files a command changes held before it did: what Undo writes back.
class FilesBefore {
public:
    explicit FilesBefore(const stdfs::path& root) : root_(spelled(root)) {}

    void note(const stdfs::path& changing) {
        std::error_code ec;
        const stdfs::path file = spelled(changing);
        if (!stdfs::is_directory(file, ec)) {
            one(file);
            return;
        }
        for (stdfs::recursive_directory_iterator it(file, ec), end; !ec && it != end && !tooMuch_; it.increment(ec))
            if (it->is_regular_file(ec)) one(it->path());
    }

    bool too_much() const { return tooMuch_; }

    // [{"path", "before", "after"}] of those that hold another thing now.
    Json changes() const {
        Json out = Json::array();
        for (const auto& [path, before] : files_) {
            bool tooBig = false;
            const std::optional<std::string> after =
                read_bytes_of(root_ / fs::path_from_utf8(path), kMaxUndoBytes, tooBig);
            if (tooBig || after == before) continue;
            out.push_back(Json{{"path", path}, {"before", packed(before)}, {"after", packed(after)}});
        }
        return out;
    }

private:
    void one(const stdfs::path& file) {
        const std::string path = fs::path_to_utf8(file.lexically_relative(root_));
        if (path.empty() || path == "." || path.starts_with("..") || fs::is_managed_path(path) ||
            fs::is_scratch_path(path) || files_.contains(path))
            return;
        bool tooBig = false;
        std::optional<std::string> bytes = read_bytes_of(file, kMaxUndoBytes, tooBig);
        total_ += bytes ? bytes->size() : 0;
        if (tooBig || total_ > kMaxUndoBytes || files_.size() >= 4096) {
            tooMuch_ = true;
            return;
        }
        files_.emplace(path, std::move(bytes));
    }

    stdfs::path root_;
    std::map<std::string, std::optional<std::string>> files_;
    std::uintmax_t total_ = 0;
    bool tooMuch_ = false;
};

}  // namespace

ProjectWindows::ProjectWindows(Editor& editor) : editor_(editor), gate_(std::make_shared<Gate>()) {
    gate_->queue = &editor.queue_;
}

ProjectWindows::~ProjectWindows() {
    for (auto& [id, w] : windows_)
        if (w.runtime) w.runtime->stop();  // all of them at once, before the first one is waited for
    for (auto& [id, w] : windows_) w.runtime.reset();
    // A thread still inside the queue's call comes out of it within milliseconds: its wait was cancelled.
    std::unique_lock lock(gate_->mutex);
    gate_->queue = nullptr;
    gate_->left.wait(lock, [this] { return gate_->inside == 0; });
}

bool ProjectWindows::takes(const std::string& name) {
    return name != "assets.move" && name != "game.step" && name != "game.input" && name != "project.test";
}

bool ProjectWindows::idle() const {
    if (scanning_) return false;
    return std::all_of(windows_.begin(), windows_.end(),
                       [](const auto& w) { return !w.second.runtime || w.second.runtime->idle(); });
}

const WindowRuntime* ProjectWindows::runtime(std::string_view id) const {
    const auto found = windows_.find(id);
    return found == windows_.end() ? nullptr : found->second.runtime.get();
}

// ---- The files ------------------------------------------------------------------------------------------------------

void ProjectWindows::scan() {
    scanning_ = true;
    job_.start("project windows", [root = fs::path_from_utf8(editor_.projectDir_)](const std::atomic<bool>& cancel) {
        std::vector<File> found;
        try {
            std::error_code ec;
            for (stdfs::directory_iterator it(root / "tools" / "windows", ec), end; !ec && it != end && !cancel.load();
                 it.increment(ec)) {
                std::error_code fec;
                if (!it->is_regular_file(fec) || it->path().extension() != stdfs::path(".js")) continue;
                File file;
                file.id = fs::path_to_utf8(it->path().stem());
                if (!window_id_ok(file.id)) continue;
                bool tooBig = false;
                std::optional<std::string> text = read_bytes_of(it->path(), kMaxWindowFile, tooBig);
                if (!text)
                    file.problem = tooBig ? "the file is larger than 1 MB: move what it does into modules it imports"
                                          : "the file cannot be read";
                else {
                    file.head = scan_window_head(*text);
                    file.declared = scan_declared_capabilities(*text, true);
                    file.text = std::make_shared<const std::string>(std::move(*text));
                }
                found.push_back(std::move(file));
            }
            std::sort(found.begin(), found.end(), [](const File& a, const File& b) { return a.id < b.id; });
            if (found.size() > kMaxWindows) found.resize(kMaxWindows);
        } catch (const std::exception&) {  // no memory, a folder that went: what was read so far
        }
        return found;
    });
}

ProjectWindows::Window& ProjectWindows::window(const std::string& id) {
    Window& w = windows_[id];
    if (w.id.empty()) {
        w.id = id;
        w.panel = std::string(kPanelPrefix) + id;
        w.path = "tools/windows/" + id + ".js";
    }
    return w;
}

void ProjectWindows::take(std::vector<File> files) {
    std::set<std::string> there;
    for (File& f : files) {
        there.insert(f.id);
        Window& w = window(f.id);
        const bool changed = !w.text || !f.text || *w.text != *f.text;
        w.text = std::move(f.text);
        w.problem = std::move(f.problem);
        w.head = std::move(f.head);
        w.declared = std::move(f.declared);
        if (w.runtime && changed) {
            if (w.text)
                w.runtime->reload(source(w), cause(w, ++steps_));
            else
                close(w);
        }
        show(w);
    }
    for (auto it = windows_.begin(); it != windows_.end();) {
        Window& w = it->second;
        if (there.contains(w.id)) {
            ++it;
            continue;
        }
        close(w);
        w.text.reset();
        w.problem.clear();
        w.head = {};
        if (!editor_.shell_->layout().contains(w.panel)) {
            editor_.shell_->drop_run_time_panel(w.panel);
            it = windows_.erase(it);
        } else {
            show(w);
            ++it;
        }
    }
    add_missing_from_layout();
    editor_.shell_->ui().invalidate();
}

// A layout that holds a window whose file is not there keeps its place, with a sentence saying so.
void ProjectWindows::add_missing_from_layout() {
    std::vector<std::string> missing;
    for (const toolui::PanelTab* tab : editor_.shell_->layout().tabs())
        if (tab->panel.starts_with(kPanelPrefix)) {
            const std::string id = tab->panel.substr(kPanelPrefix.size());
            if (window_id_ok(id) && !windows_.contains(id)) missing.push_back(id);
        }
    for (const std::string& id : missing) show(window(id));
}

void ProjectWindows::show(Window& w) {
    const Json& title = w.state.title.is_null() ? w.head.title : w.state.title;
    toolui::PanelDef def;
    def.id = w.panel;
    def.name = title.is_string()   ? toolui::Text::literal(title.get<std::string>())
               : title.is_object() ? toolui::Text::localized(title)
                                   : toolui::Text::literal(w.id);
    def.detail = toolui::Text::literal(w.path);
    def.icon = toolui::Icon::Script;
    def.group = toolui::PanelGroup::Own;
    def.place = toolui::DockPlace::Right;
    def.scrolls = false;
    const std::optional<std::array<float, 2>> size = w.state.minSize ? w.state.minSize : w.head.minSize;
    if (size) {
        def.minWidth = int(std::clamp((*size)[0], 0.0f, 4096.0f));
        def.minHeight = int(std::clamp((*size)[1], 0.0f, 4096.0f));
    }
    def.width = std::max(def.minWidth, 320);
    def.height = std::max(def.minHeight, 240);
    w.title = title;
    editor_.shell_->set_run_time_panel(std::move(def), [this, id = w.id] { declare(id); });
}

// ---- The runtimes ----------------------------------------------------------------------------------------------------

bool ProjectWindows::verified() const { return verified_; }

WindowSource ProjectWindows::source(const Window& w) const {
    WindowSource out;
    out.path = w.path;
    out.text = w.text ? *w.text : std::string();
    out.root = fs::path_from_utf8(editor_.projectDir_);
    // Asked on the window's thread: the record and the files are read there, never on the main one.
    out.trusted = [root = out.root, known = verified()] { return known && project_trusted(root); };
    return out;
}

std::shared_ptr<const ProjectWindows::Cause> ProjectWindows::cause(const Window& w, std::uint64_t step) const {
    auto out = std::make_shared<Cause>();
    out->step = step;
    // What the file declares, read as the trust dialog reads it; what cannot be read that way grants no more than
    // {read, state}.
    CapabilitySet granted = capability_sets::test_script();
    if (w.declared.source != "unknown") {
        Json names = Json::array();
        for (const std::string& n : w.declared.names) names.push_back(n);
        if (const Result<CapabilitySet> parsed = CapabilitySet::parse(names, "/capabilities"); parsed.ok())
            granted = parsed.value();
    }
    out->context.caller = CommandCaller::User;
    if (!verified()) {
        granted = granted.intersect(capability_sets::test_script());
        out->context.hint = untrusted_tool_hint();
    }
    if (const std::optional<CapabilitySet> agent = editor_.agent_acting()) {
        granted = granted.intersect(*agent);
        out->context.caller = CommandCaller::Agent;
    }
    out->context.capabilities = granted;
    return out;
}

void ProjectWindows::start(Window& w) {
    WindowCall call = [gate = gate_, id = w.id](const std::string& name, const Json& args,
                                                const std::shared_ptr<const void>& why, std::atomic<bool>& cancel) {
        const auto* cause = static_cast<const Cause*>(why.get());
        WindowReply reply;
        MainThreadQueue* queue = nullptr;
        {
            const std::lock_guard lock(gate->mutex);
            queue = gate->queue;
            if (queue) ++gate->inside;
        }
        if (!queue || !cause) {
            reply.message = "the window is closing";
            return reply;
        }
        CommandResult r;
        {
            const CommandContextScope scope(cause->context);
            r = queue->call(name, args, &cancel, "window:" + std::to_string(cause->step) + ":" + id);
        }
        {
            const std::lock_guard lock(gate->mutex);
            --gate->inside;
        }
        gate->left.notify_all();
        reply.ok = r.ok;
        reply.result = std::move(r.result);
        if (!r.ok && r.error.is_object()) {
            reply.message = r.error.value("message", std::string());
            reply.hint = r.error.value("hint", std::string());
        }
        return reply;
    };
    ++w.generation;
    w.state = {};
    w.logged = 0;
    w.runtime = std::make_unique<WindowRuntime>(
        source(w), w.typed, std::move(call), [] { app_wake("project windows"); }, cause(w, ++steps_));
}

void ProjectWindows::close(Window& w) {
    if (!w.runtime) return;
    w.typed = w.runtime->state().typed;
    w.runtime.reset();
    w.state = {};
    w.busySince = -1.0;
    w.gestures.clear();
}

void ProjectWindows::frame() {
    if (scanning_ && job_.ready()) {
        scanning_ = false;
        take(job_.take());
    }
    const bool anyOpen = std::any_of(windows_.begin(), windows_.end(), [this](const auto& w) {
        return editor_.shell_->layout().contains(w.second.panel);
    });
    const std::uint64_t revision = editor_.files_revision() + editor_.projBrowser_.revision;
    // With no window in the layout only a change that was noticed is looked at: nothing polls.
    bool due = revision != seen_;
    if (anyOpen && editor_.files_due(lookedAt_, filesSeen_, 1.0)) due = true;
    if (due && !scanning_) {
        seen_ = revision;
        scan();
    }
    if (editor_.trustVerifiedDir_ != verifiedFor_) {
        verifiedFor_ = editor_.trustVerifiedDir_;
        std::error_code ec;
        verified_ = !verifiedFor_.empty() &&
                    (verifiedFor_ == editor_.projectDir_ ||
                     stdfs::equivalent(fs::path_from_utf8(verifiedFor_), fs::path_from_utf8(editor_.projectDir_), ec));
        for (auto& [id, w] : windows_)
            if (w.runtime && w.text) w.runtime->reload(source(w), cause(w, ++steps_));
    }
    bool busy = false;
    for (auto it = windows_.begin(); it != windows_.end();) {
        Window& w = it->second;
        const bool open = editor_.shell_->layout().contains(w.panel);
        if (!open) close(w);
        if (!open && !w.text && w.problem.empty()) {  // its file is gone and so is its place
            editor_.shell_->drop_run_time_panel(w.panel);
            it = windows_.erase(it);
            continue;
        }
        ++it;
        if (!w.runtime) continue;
        if (w.runtime->serial() != w.state.serial) {
            const bool stopped = w.state.fault.has_value();
            const Json title = w.state.title;
            const auto minSize = w.state.minSize;
            w.state = w.runtime->state();
            if (w.state.fault && !stopped) FA_WARN("editor", "{}", w.state.fault->text());
            if (w.state.title != title || w.state.minSize != minSize) show(w);
            editor_.shell_->ui().invalidate();
        }
        if (w.runtime->idle()) {
            w.busySince = -1.0;
        } else {
            busy = true;
            if (w.busySince < 0.0) w.busySince = editor_.time_;
            const double left = w.busySince + kStillWorking - editor_.time_;
            if (left > 0.0) editor_.wake_in(left, "project windows");
        }
    }
    if (!busy) editor_.cancel_wake("project windows");  // at rest nothing asks for a frame
}

// ---- The panel -------------------------------------------------------------------------------------------------------

void ProjectWindows::declare(const std::string& id) {
    const auto found = windows_.find(id);
    if (found == windows_.end()) return;
    Window& w = found->second;
    toolui::Ui& ui = editor_.shell_->ui();
    toolui::NodeDesc body;
    body.kind = "panel";
    body.layout.grow = 1.0f;
    body.layout.minHeight = 0.0f;
    body.layout.scroll = toolui::ScrollAxis::Y;
    body.layout.paddingX = body.layout.paddingY = toolui::Space::X8;
    body.layout.gap = toolui::Space::X8;
    w.node = ui.child_id("win");
    ui.open("win", body);
    const auto sentence = [&ui](const char* key, toolui::Text text) {
        toolui::LabelProps props;
        props.text = std::move(text);
        props.wrap = true;
        toolui::label(ui, key, props);
    };
    if (!w.problem.empty()) {
        sentence("problem", toolui::Text::literal(w.path + ": " + w.problem));
    } else if (!w.text) {
        sentence("missing", toolui::Text::localized(Json{
                                {"en", w.path + " is not there. The window comes back with the file."},
                                {"es", "No está " + w.path + ". La ventana vuelve con el archivo."}}));
    } else {
        if (!w.runtime) start(w);
        if (w.busySince >= 0.0 && editor_.time_ - w.busySince >= kStillWorking) {
            sentence("working", words("Still working...", "Sigue trabajando..."));
            toolui::ButtonProps stop;
            stop.name = words("Stop", "Parar");
            stop.icon = toolui::Icon::Stop;
            if (toolui::button(ui, "stop", stop).clicked) w.runtime->stop();
        }
        if (w.state.fault) {
            sentence("fault", toolui::Text::literal(w.state.fault->text()));
            toolui::ButtonProps again;
            again.name = words("Start again", "Empezar de nuevo");
            again.icon = toolui::Icon::Refresh;
            if (toolui::button(ui, "restart", again).clicked) w.runtime->reload(source(w), cause(w, ++steps_));
        } else if (w.state.tree) {
            // Another number for the tree of another runtime, whose own start again from one.
            toolui::build_from_data(ui, *w.state.tree, toolui::KindTable::standard(),
                                    (w.generation << 40) + w.state.revision + 1);
        }
    }
    ui.close();
}

void ProjectWindows::log_mistakes(Window& w) {
    if (!w.runtime || w.logged == w.state.revision + 1) return;
    const std::string under = w.node + "/";
    bool any = false;
    for (const toolui::UiError& e : editor_.shell_->ui().errors()) {
        if (!e.path.starts_with(under)) continue;
        any = true;
        FA_WARN("editor", "{}: {}: {}. {}", w.path, e.path.substr(under.size()), e.message, e.hint);
    }
    if (any) w.logged = w.state.revision + 1;
}

void ProjectWindows::events() {
    if (windows_.empty()) return;
    for (auto& [id, w] : windows_) log_mistakes(w);
    for (const toolui::UiEvent& e : editor_.shell_->ui().take_events()) {
        for (auto& [id, w] : windows_) {
            if (!w.runtime || w.node.empty() || !e.id.starts_with(w.node) || e.id.size() <= w.node.size() + 1 ||
                e.id[w.node.size()] != '/')
                continue;
            const std::string path = e.id.substr(w.node.size() + 1);
            // One step of Undo for one event; a drag's or a typing's "begin", "change" and "commit" are one edit.
            std::uint64_t step = 0;
            if (e.event == "change" || e.event == "commit" || e.event == "cancel") {
                const auto going = w.gestures.find(path);
                if (going != w.gestures.end()) step = going->second;
            }
            if (!step) step = ++steps_;
            if (e.event == "begin" || e.event == "change")
                w.gestures[path] = step;
            else if (e.event == "commit" || e.event == "cancel")
                w.gestures.erase(path);
            w.runtime->send({path, e.event, e.value, e.secret, cause(w, step)});
            if (w.busySince < 0.0) w.busySince = editor_.time_;
            editor_.wake_in(kStillWorking, "project windows");  // to say so if it is still at it then
            break;
        }
    }
}

// ---- What a window runs ----------------------------------------------------------------------------------------------

CommandResult ProjectWindows::run_command(const std::string& tag, const std::string& name, const Json& args) {
    CommandResult r;
    if (name.starts_with("editor.ui.")) {
        r.error = Json{{"code", "not_for_windows"},
                       {"message", name + " is for those who drive the editor from outside, not for a window in it"},
                       {"hint", "Change the window's own tree, or run the command that does what the press would do."}};
        return r;
    }
    const std::uint64_t step = std::strtoull(tag.c_str() + std::string_view("window:").size(), nullptr, 10);
    const CommandInfo* info = editor_.engine_->commands().info(name);
    const bool mutating = info && !info->readOnly && editor_.command_edits_scene(name, args);
    FilesBefore files(fs::path_from_utf8(editor_.projectDir_));
    {
        const fs::WriteWatch watch([&files](const stdfs::path& p) { files.note(p); });
        const ScriptCodeScope code;  // the project's code asks, never the person
        if (mutating && editor_.play_ == PlayState::Edit) {
            const std::string key = "window:" + std::to_string(step);
            // What one event changes is one entry, however long it takes.
            if (editor_.lastEditKey_ == key) editor_.lastEditTime_ = editor_.time_;
            r = editor_.edit_command(key, name, args, nullptr, true, false);
            if (editor_.lastEditKey_ == key && !editor_.undo_.empty() &&
                editor_.undo_.back().kind == UndoEntry::Kind::Snapshot && !editor_.undo_.back().group)
                editor_.undo_.back().group = step;
        } else {
            editor_.fx_preview_before_command(name);
            r = editor_.engine_->commands().call(name, args);
            editor_.after_command(name, args, r);
        }
    }
    if (files.too_much())
        FA_WARN("editor", "{}: {} changed more than {} MB of files: Undo does not bring them back", tag, name,
                kMaxUndoBytes >> 20);
    Json changed = files.too_much() ? Json::array() : files.changes();
    if (changed.empty()) return r;
    UndoStack& undo = editor_.undo_;
    // The step's own entry on top takes more of them: a file keeps what it held before the first change.
    if (!undo.empty() && undo.back().group == step && undo.back().kind == UndoEntry::Kind::Special &&
        undo.back().is_special(kFilesKey)) {
        UndoEntry top = undo.take_back();
        Json all = std::move(top.data[kFilesKey]);
        for (Json& c : changed) {
            auto same = std::find_if(all.begin(), all.end(), [&c](const Json& a) { return a["path"] == c["path"]; });
            if (same == all.end())
                all.push_back(std::move(c));
            else
                (*same)["after"] = std::move(c["after"]);
        }
        changed = std::move(all);
    }
    UndoEntry entry = UndoEntry::special(Json{{kFilesKey, std::move(changed)}, {"group", step}});
    entry.group = step;
    undo.push_back(std::move(entry));
    editor_.redo_.clear();
    editor_.project_files_changed();
    return r;
}

// Undo or redo of the files a window's event changed: only those that still hold what it left.
void Editor::window_files_apply_undo(const Json& data, bool forward) {
    const stdfs::path root = fs::path_from_utf8(projectDir_);
    Json kept = Json::array();
    for (const Json& change : data[kFilesKey]) {
        const std::string path = change.value("path", std::string());
        const std::optional<std::string> from = unpacked(change[forward ? "before" : "after"]);
        const std::optional<std::string> to = unpacked(change[forward ? "after" : "before"]);
        bool tooBig = false;
        const std::optional<std::string> now =
            read_bytes_of(root / fs::path_from_utf8(path), kMaxUndoBytes, tooBig);
        if (tooBig || now != from) {
            notify(path + " was changed since: it is left as it is.", 1);
            continue;
        }
        Result<void> wrote;
        if (to) {
            wrote = fs::write_text(fs::path_to_utf8(root / fs::path_from_utf8(path)), *to);
        } else {
            std::error_code ec;
            fs::remove_file(root / fs::path_from_utf8(path), ec);
            if (ec) wrote = Error{ec.message(), ""};
        }
        if (!wrote) {
            notify(path + ": " + wrote.error().message, 2);
            continue;
        }
        kept.push_back(change);
    }
    if (!kept.empty()) {
        const std::uint64_t group = data.value("group", std::uint64_t(0));
        UndoEntry entry = UndoEntry::special(Json{{kFilesKey, std::move(kept)}, {"group", group}});
        entry.group = group;
        (forward ? undo_ : redo_).push_back(std::move(entry));
    }
    project_files_changed();
}

}  // namespace fa::editor
