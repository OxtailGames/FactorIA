#include "project_scene.h"
#include "project_windows.h"

#include <algorithm>
#include <cstdlib>
#include <fstream>
#include <set>
#include <system_error>
#include <unordered_map>

#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/platform/app.h"
#include "fa/script/window_support.h"
#include "fa/tooling/project_keys.h"
#include "fa/tooling/project_trust.h"
#include "fa/toolui/data.h"
#include "fa/toolui/widgets/basic.h"

namespace fa::editor {

using toolui::operator""_k;

namespace {

namespace stdfs = std::filesystem;

constexpr std::size_t kMaxWindows = 64;
// Of the files one command changes, what they held and what they hold, and how many: read on the main thread, so bounded
// to what reads in about a millisecond.
constexpr std::uintmax_t kMaxUndoBytes = std::uintmax_t(4) << 20;
constexpr std::size_t kMaxUndoFiles = 256;
constexpr std::size_t kMaxImports = 64;  // files one window imports, all of them
constexpr double kStillWorking = 0.5;    // seconds before the window says so
constexpr std::string_view kPanelPrefix = "window.";
constexpr const char* kFilesKey = "$windowFiles";

toolui::Text words(const char* en, const char* es) { return toolui::Text::localized(Json{{"en", en}, {"es", es}}); }

}  // namespace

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

// Whether `file` is in the project's folder once its links are followed.
bool inside_project(const stdfs::path& file, const stdfs::path& root) {
    return path_is_inside(fs::path_to_utf8(file), fs::path_to_utf8(root));
}

namespace {

// Kept as bytes: nothing of an Undo entry is written out as text.
Json packed(const std::optional<std::string>& bytes) {
    if (!bytes) return Json();
    return Json::binary(std::vector<std::uint8_t>(bytes->begin(), bytes->end()));
}

std::optional<std::string> unpacked(const Json& value) {
    if (!value.is_binary()) return std::nullopt;
    const auto& bytes = value.get_binary();
    return std::string(bytes.begin(), bytes.end());
}

// Says why a window's command was refused when what is missing is what the person has not allowed yet.
class AllowHint final : public CapabilityHintProvider {
public:
    std::string hint(const CapabilityDenial&) const override {
        return "The file of this window changed since the person let it run: until they press Allow in its panel, it "
               "gets no more than an agent does.";
    }
};

// The one spelling of a path: a command may write through the link that leads to a folder (macOS's /var) and the
// editor hold the other name of it.
stdfs::path spelled(const stdfs::path& file) {
    std::error_code ec;
    stdfs::path out = stdfs::weakly_canonical(stdfs::absolute(file, ec), ec);
    return ec ? file.lexically_normal() : out;
}

// Why a script a `for` or `when` names is not there, "": it is.
std::string missing_script(const stdfs::path& root, const std::string& script) {
    std::error_code ec;
    const stdfs::path file = root / fs::path_from_utf8(script);
    if (stdfs::is_regular_file(file, ec)) return {};
    std::vector<std::string> near_;
    for (stdfs::directory_iterator it(file.parent_path(), ec), end; !ec && it != end && near_.size() < 500;
         it.increment(ec))
        if (it->path().extension() == stdfs::path(".js"))
            near_.push_back(fs::path_to_utf8(it->path().lexically_relative(root)));
    std::string out = "the script " + script + " is not in the project";
    if (const std::string meant = did_you_mean(script, near_); !meant.empty()) out += ": " + meant;
    return out;
}

// factoria.json editor.chosenExtensions: which file answers what two have, by "group/key" (project_list.cpp).
std::map<std::string, std::string> chosen_extensions(const stdfs::path& root) {
    std::map<std::string, std::string> out;
    bool tooBig = false;
    std::optional<std::string> text = read_bytes_of(root / "factoria.json", std::uintmax_t(4) << 20, tooBig);
    if (!text) return out;
    const Json project = Json::parse(window_module_text(std::move(*text)), nullptr, false, true);
    if (!project.is_object() || !project.contains("editor") || !project["editor"].is_object()) return out;
    const Json& editor = project["editor"];
    if (!editor.contains("chosenExtensions") || !editor["chosenExtensions"].is_object()) return out;
    for (const auto& group : editor["chosenExtensions"].items())
        if (group.value().is_object())
            for (const auto& item : group.value().items())
                if (item.value().is_string())
                    out.emplace(group.key() + "/" + item.key(), item.value().get<std::string>());
    return out;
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

    // [{"path", "before", "after"}] of those that hold another thing now; empty when it is too much to keep.
    Json changes() {
        Json out = Json::array();
        // A folder that was moved here was noted as one name that was not there: its files are what was made.
        std::vector<std::string> arrived;
        for (const auto& [path, before] : files_) {
            std::error_code ec;
            const stdfs::path folder = root_ / fs::path_from_utf8(path);
            if (before || !stdfs::is_directory(folder, ec)) continue;
            for (stdfs::recursive_directory_iterator it(folder, ec), end; !ec && it != end; it.increment(ec))
                if (it->is_regular_file(ec) && arrived.size() <= kMaxUndoFiles)
                    arrived.push_back(fs::path_to_utf8(it->path().lexically_relative(root_)));
        }
        for (std::string& path : arrived) files_.try_emplace(std::move(path), std::nullopt);
        tooMuch_ = tooMuch_ || files_.size() > kMaxUndoFiles;
        for (const auto& [path, before] : files_) {
            if (tooMuch_) break;
            bool tooBig = false;
            const std::optional<std::string> after =
                read_bytes_of(root_ / fs::path_from_utf8(path), kMaxUndoBytes - total_, tooBig);
            total_ += after ? after->size() : 0;
            tooMuch_ = tooBig;
            if (tooBig || after == before) continue;
            out.push_back(Json{{"path", path}, {"before", packed(before)}, {"after", packed(after)}});
        }
        return tooMuch_ ? Json::array() : out;
    }

private:
    void one(const stdfs::path& file) {
        const std::string path = fs::path_to_utf8(file.lexically_relative(root_));
        // The temporary file of an atomic write, or of a move in progress, is nobody's file.
        if (fs::path_to_utf8(file.filename()).find(".fa-tmp") != std::string::npos) return;
        if (path.empty() || path == "." || path.starts_with("..") || fs::is_managed_path(path) ||
            fs::is_scratch_path(path) || files_.contains(path) || tooMuch_)
            return;
        bool tooBig = false;
        std::optional<std::string> bytes = read_bytes_of(file, kMaxUndoBytes - total_, tooBig);
        total_ += bytes ? bytes->size() : 0;
        if (tooBig || files_.size() >= kMaxUndoFiles) {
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

// What the file `path` of the project imports, and what that imports: path from the project -> SHA-256 of its text. The
// names are resolved as the loader does it (window_import_path).
ScriptModules project_imports(const stdfs::path& root, const std::string& path, const std::string& text,
                              const std::atomic<bool>& cancel) {
    ScriptModules out;
    std::vector<std::pair<std::string, std::string>> todo{{path, text}};
    while (!todo.empty() && !cancel.load()) {
        const auto [base, source] = std::move(todo.back());
        todo.pop_back();
        for (const std::string& spec : scan_imports(source).specifiers) {
            const std::optional<std::string> name = window_import_path(base, spec);
            if (!name || out.size() >= kMaxImports || out.contains(*name)) continue;
            const stdfs::path file = root / fs::path_from_utf8(*name);
            bool tooBig = false;
            std::optional<std::string> found = read_bytes_of(file, kMaxProjectScript, tooBig);
            if (!found || !inside_project(file, root)) continue;
            std::string module = window_module_text(std::move(*found));
            out.emplace(*name, sha256_hex(module));
            todo.emplace_back(*name, std::move(module));
        }
    }
    return out;
}

std::string script_key(const std::string& text, const ScriptModules& modules) {
    std::string all = sha256_hex(text);
    for (const auto& [name, hash] : modules) all += "\n" + hash + " " + name;
    return sha256_hex(all);
}

ProjectWindows::ProjectWindows(Editor& editor) : editor_(editor), gate_(std::make_shared<Gate>()) {
    gate_->queue = &editor.queue_;
    scene_ = std::make_unique<ProjectScene>(*this);
}

ProjectWindows::~ProjectWindows() {
    finish_saves();  // a file on its way to the disk is written before the project goes
    remove_editor_kinds();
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
    return std::all_of(windows_.begin(), windows_.end(), [](const auto& w) {
        const FileTab* tab = w.second.tab.get();
        if (tab && (tab->loading.valid() || tab->saving.valid() || tab->looking.running() || tab->checking.valid()))
            return false;
        return !w.second.runtime || w.second.runtime->idle();
    });
}

void ProjectWindows::look_again() {
    seen_ = kNever;
    for (auto& [id, w] : windows_)
        if (w.tab) {
            w.tab->lookedAt = -1.0e9;
            w.tab->filesSeen = kNever;
        }
}

const WindowRuntime* ProjectWindows::runtime(std::string_view id) const {
    const auto found = windows_.find(id);
    return found == windows_.end() ? nullptr : found->second.runtime.get();
}

// ---- The files ------------------------------------------------------------------------------------------------------

void ProjectWindows::scan() {
    scanning_ = true;
    job_.start("project windows", [root = fs::path_from_utf8(editor_.projectDir_)](const std::atomic<bool>& cancel) {
        // The .js files of tools/<folder>, sorted by name. A window's id is its name; the others' is "<folder>/<name>".
        const auto read_folder = [&root, &cancel](const char* folder, SourceKind kind, std::vector<File>& found) {
            std::error_code ec;
            for (stdfs::directory_iterator it(root / "tools" / folder, ec), end; !ec && it != end && !cancel.load();
                 it.increment(ec)) {
                std::error_code fec;
                if (!it->is_regular_file(fec) || it->path().extension() != stdfs::path(".js")) continue;
                File file;
                file.kind = kind;
                file.id = fs::path_to_utf8(it->path().stem());
                if (!window_id_ok(file.id)) continue;
                const std::string path = std::string("tools/") + folder + "/" + file.id + ".js";
                if (kind != SourceKind::Window) file.id = std::string(folder) + "/" + file.id;
                bool tooBig = false;
                std::optional<std::string> text = read_bytes_of(it->path(), kMaxProjectScript, tooBig);
                ExtensionHead head;
                if (!inside_project(it->path(), root))
                    file.problem =
                        std::string("it is a link that leads out of the project: put the file itself in tools/") +
                        folder;
                else if (!text)
                    file.problem = tooBig ? "the file is larger than 1 MB: move what it does into modules it imports"
                                          : "the file cannot be read";
                else {
                    if (kind == SourceKind::Window) file.head = scan_window_head(*text);
                    *text = window_module_text(std::move(*text));
                    if (kind == SourceKind::Editor) {
                        auto editor = std::make_shared<const EditorHead>(scan_editor_head(*text));
                        file.problem = editor->problem;
                        file.editor = std::move(editor);
                    } else if (kind != SourceKind::Window) {
                        head = scan_extension_head(*text, kind == SourceKind::Control  ? ExtensionKind::Control
                                                          : kind == SourceKind::Action ? ExtensionKind::Action
                                                                                       : ExtensionKind::Scene);
                        file.problem = head.problem;
                        for (const ControlTarget& target : head.targets)
                            if (file.problem.empty() && target.is_script())
                                file.problem = missing_script(root, target.script);
                        if (file.problem.empty() && !head.when.script.empty())
                            file.problem = missing_script(root, head.when.script);
                    }
                    file.declared = scan_declared_capabilities(*text, true);
                    Modules modules = project_imports(root, path, *text, cancel);
                    file.key = script_key(*text, modules);
                    file.modules = std::make_shared<const Modules>(std::move(modules));
                    file.text = std::make_shared<const std::string>(std::move(*text));
                }
                if (kind != SourceKind::Window && kind != SourceKind::Editor)
                    file.extension = std::make_shared<const ExtensionHead>(std::move(head));
                found.push_back(std::move(file));
            }
        };
        Found found;
        try {
            const auto by_id = [](const File& a, const File& b) { return a.id < b.id; };
            read_folder("windows", SourceKind::Window, found.windows);
            std::sort(found.windows.begin(), found.windows.end(), by_id);
            if (found.windows.size() > kMaxWindows) found.windows.resize(kMaxWindows);
            read_folder("inspector", SourceKind::Control, found.extensions);
            read_folder("actions", SourceKind::Action, found.extensions);
            read_folder("scene", SourceKind::Scene, found.extensions);
            std::sort(found.extensions.begin(), found.extensions.end(), by_id);
            if (found.extensions.size() > kMaxWindows) found.extensions.resize(kMaxWindows);
            read_folder("editors", SourceKind::Editor, found.editors);
            if (!found.extensions.empty() || !found.editors.empty()) found.chosen = chosen_extensions(root);
            std::sort(found.editors.begin(), found.editors.end(), by_id);
            if (found.editors.size() > kMaxWindows) found.editors.resize(kMaxWindows);
        } catch (const std::exception&) {  // no memory, a folder that went: what was read so far
        }
        return found;
    });
}

ProjectWindows::Window& ProjectWindows::window(const std::string& id) {
    Window& w = windows_[id];
    if (w.id.empty()) {
        w.id = w.file = id;
        w.panel = std::string(kPanelPrefix) + id;
        w.path = "tools/windows/" + id + ".js";
    }
    return w;
}

bool ProjectWindows::apply(Window& w, File& f) {
    const bool changed = !w.text || !f.text || w.key != f.key;
    w.text = std::move(f.text);
    w.problem = std::move(f.problem);
    w.head = std::move(f.head);
    w.declared = std::move(f.declared);
    w.key = std::move(f.key);
    w.modules = std::move(f.modules);
    // What the file declares, read as the trust dialog reads it; what cannot be read that way grants no more than
    // {read, state}.
    w.asks = capability_sets::test_script();
    if (w.declared.source != "unknown") {
        Json names = Json::array();
        for (const std::string& n : w.declared.names) names.push_back(n);
        if (const Result<CapabilitySet> parsed = CapabilitySet::parse(names, "/capabilities"); parsed.ok())
            w.asks = parsed.value();
    }
    return changed;
}

void ProjectWindows::reload(Window& w, const std::optional<Actor>& by) {
    if (!w.runtime) return;
    if (!w.text)
        close(w);
    else
        w.runtime->reload(source(w), w.kind == SourceKind::Window ? cause(w, ++steps_, by) : load_cause(w));
}

std::shared_ptr<const ProjectWindows::Cause> ProjectWindows::load_cause(const Window& w) {
    if (w.kind == SourceKind::Window) return cause(w, ++steps_, acting());
    auto out = std::make_shared<Cause>(*cause(w, ++steps_, std::nullopt));
    // What a control runs on its own (loading, showing) only reads: it writes in `on`, for who did the thing.
    out->context.capabilities = out->context.capabilities.intersect(capability_sets::reads());
    return out;
}

void ProjectWindows::take_extensions(std::vector<File> files) {
    std::map<std::string, File, std::less<>> now;
    for (File& f : files) {
        const auto before = extensions_.find(f.id);
        // Said once for each text: the Console is where whoever wrote the file looks.
        if (!f.problem.empty() && (before == extensions_.end() || before->second.problem != f.problem))
            FA_WARN("editor", "tools/{}.js: {}", f.id, f.problem);
        std::string id = f.id;
        now.emplace(std::move(id), std::move(f));
    }
    extensions_ = std::move(now);
    ++extensionsRevision_;
    for (auto it = windows_.begin(); it != windows_.end();) {
        Window& w = it->second;
        if (w.kind == SourceKind::Window || w.kind == SourceKind::Editor) {
            ++it;
            continue;
        }
        const auto file = extensions_.find(w.file);
        if (file == extensions_.end() || !file->second.text || !file->second.problem.empty()) {
            close(w);
            it = windows_.erase(it);
            continue;
        }
        File copy = file->second;
        if (apply(w, copy)) reload(w, acting());
        ++it;
    }
}

void ProjectWindows::take(Found found) {
    // The first look at this project's files is what the person opened and trusted.
    WindowAllowances& let = editor_.windowAllowances_[editor_.projectDir_];
    if (!let.taken) {
        for (const std::vector<File>* files : {&found.windows, &found.extensions, &found.editors})
            for (const File& f : *files)
                if (f.text) let.keys.emplace(f.id, f.key);
        let.taken = true;
    }
    chosen_ = std::move(found.chosen);
    take_extensions(std::move(found.extensions));
    take_editors(std::move(found.editors));
    std::set<std::string> there;
    for (File& f : found.windows) {
        there.insert(f.id);
        Window& w = window(f.id);
        if (apply(w, f)) reload(w, acting());
        show(w);
    }
    for (auto it = windows_.begin(); it != windows_.end();) {
        Window& w = it->second;
        if (w.kind != SourceKind::Window || there.contains(w.id)) {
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

bool ProjectWindows::verified() const {
    const std::string& at = editor_.trustVerifiedDir_;
    if (at.empty()) return false;
    std::error_code ec;
    return at == editor_.projectDir_ ||
           stdfs::equivalent(fs::path_from_utf8(at), fs::path_from_utf8(editor_.projectDir_), ec);
}

std::uint64_t ProjectWindows::revision() const { return editor_.files_revision() + editor_.projBrowser_.revision + 1; }

bool ProjectWindows::needs_allow(const Window& w) const { return editor_.file_needs_allow(w.file, w.asks, w.key); }

bool Editor::file_needs_allow(const std::string& id, const CapabilitySet& asks, const std::string& key) const {
    if (capability_sets::agent().has_all(asks)) return false;
    const auto let = windowAllowances_.find(projectDir_);
    if (let == windowAllowances_.end()) return true;
    const auto allowed = let->second.keys.find(id);
    return allowed == let->second.keys.end() || allowed->second != key;
}

void ProjectWindows::let_run_what_is_there() {
    const auto let = editor_.windowAllowances_.find(editor_.projectDir_);
    // Nothing looked at yet: the first look lets what it finds.
    if (let == editor_.windowAllowances_.end() || !let->second.taken) return;
    let->second.keys.clear();
    for (const auto& [id, w] : windows_)
        if (w.text && w.kind == SourceKind::Window) let->second.keys.emplace(id, w.key);
    for (const std::map<std::string, File, std::less<>>* files : {&extensions_, &editors_})
        for (const auto& [id, f] : *files)
            if (f.text) let->second.keys.emplace(id, f.key);
    verifiedFor_.clear();  // every window is loaded again, also when the project was trusted already
    look_again();
}

std::optional<ProjectWindows::Actor> ProjectWindows::acting() const {
    const std::optional<CapabilitySet> caps = editor_.heldCaps_ ? editor_.heldCaps_ : editor_.agent_acting();
    if (!caps) return std::nullopt;
    Actor out;
    out.caps = *caps;
    if (const AiRun* run = editor_.ai_run_of(editor_.heldRun_)) {
        out.chat = editor_.heldRun_;
        out.run = run;
        out.startMs = run->startMs.load();
    }
    return out;
}

WindowSource ProjectWindows::source(Window& w) {
    WindowSource out;
    out.load = ++loads_;
    // What this load may ask for, from the text it is made of; those of code that cannot run again go.
    if (w.runtime) w.loaded.erase(w.loaded.begin(), w.loaded.lower_bound(w.runtime->loaded()));
    w.loaded.emplace(out.load, Loaded{w.asks, w.key, !needs_allow(w)});
    out.kind = w.kind;
    if (w.control) out.context = w.control->context;
    if (w.tab) out.document = snapshot(*w.tab);
    if (w.sceneContext) out.context = w.sceneContext;
    out.path = w.path;
    out.text = w.text ? *w.text : std::string();
    out.root = fs::path_from_utf8(editor_.projectDir_);
    // A file that runs with more than an agent gets imports exactly what was looked at when it was let.
    if (!capability_sets::agent().has_all(w.asks) && !needs_allow(w)) out.modules = w.modules;
    // Asked on the window's thread: the record and the files are read there, never on the main one.
    out.trusted = [root = out.root, known = verified()] { return known && project_trusted(root); };
    return out;
}

// What a message is sent with: the most its commands may do. The trust and the allowance are looked at when each one
// runs (the window's thread and admit()).
std::shared_ptr<const ProjectWindows::Cause> ProjectWindows::cause(const Window& w, std::uint64_t step,
                                                                   const std::optional<Actor>& by) {
    auto out = std::make_shared<Cause>();
    out->step = step;
    out->context.caller = CommandCaller::User;
    out->context.capabilities = w.asks;
    if (!verified()) out->context.hint = untrusted_tool_hint();
    if (by) {
        out->context.capabilities = w.asks.intersect(by->caps);
        out->context.caller = CommandCaller::Agent;
        if (!by->chat.empty()) {
            const auto same = std::find_if(actors_.begin(), actors_.end(), [&by](const Actor& a) {
                return a.run == by->run && a.startMs == by->startMs && a.chat == by->chat && a.caps == by->caps;
            });
            out->actor = std::size_t(same - actors_.begin()) + 1;
            if (same == actors_.end()) actors_.push_back(*by);
        }
    }
    return out;
}

void ProjectWindows::start(Window& w) {
    WindowCall call = [gate = gate_, id = w.id, root = fs::path_from_utf8(editor_.projectDir_)](
                          const std::string& name, const Json& args, const std::shared_ptr<const void>& why,
                          std::uint64_t load, std::atomic<bool>& cancel) {
        const auto* cause = static_cast<const Cause*>(why.get());
        WindowReply reply;
        // In the queue's call until this goes, however it goes: the host waits for that before it lets go of the queue.
        struct Inside {
            Gate& gate;
            MainThreadQueue* queue = nullptr;
            explicit Inside(Gate& g) : gate(g) {
                const std::lock_guard lock(gate.mutex);
                queue = gate.queue;
                if (queue) ++gate.inside;
            }
            ~Inside() {
                if (!queue) return;
                {
                    const std::lock_guard lock(gate.mutex);
                    --gate.inside;
                }
                gate.left.notify_all();
            }
            Inside(const Inside&) = delete;
            Inside& operator=(const Inside&) = delete;
        } inside(*gate);
        if (!inside.queue || !cause) {
            reply.message = "the window is closing";
            return reply;
        }
        // More than {read, state} is for a project that is trusted now, not one that was when the event happened.
        CommandContext context = cause->context;
        std::uint64_t checked = 0;
        if (!capability_sets::test_script().has_all(context.capabilities)) {
            const std::uint64_t now = gate->revision.load();
            if (cause->checked != now) {
                cause->checked = now;
                cause->trusted = false;
                try {
                    cause->trusted = project_trusted(root);
                } catch (const std::exception&) {  // no memory, a folder that went: not trusted
                }
            }
            if (cause->trusted) {
                checked = now;
            } else {
                context.capabilities = context.capabilities.intersect(capability_sets::test_script());
                context.hint = untrusted_tool_hint();
            }
        }
        CommandResult r;
        {
            const CommandContextScope scope(context);
            r = inside.queue->call(name, args, &cancel,
                                   "window:" + std::to_string(cause->step) + ":" + std::to_string(cause->actor) + ":" +
                                       std::to_string(checked) + ":" + std::to_string(load) + ":" + id);
        }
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
    const std::shared_ptr<const Cause> why = load_cause(w);
    w.runtime =
        std::make_unique<WindowRuntime>(source(w), w.typed, std::move(call), [] { app_wake("project windows"); }, why);
}

void ProjectWindows::close(Window& w) {
    if (w.control) end_control_gesture(w);
    if (!w.runtime) return;
    // A window closed before it ran anything has nothing to say of what was typed: what was kept stays.
    if (std::shared_ptr<const Json> typed = w.runtime->state().typed) w.typed = std::move(typed);
    w.runtime.reset();
    w.loaded.clear();
    w.state = {};
    w.busySince = -1.0;
    w.gestures.clear();
    w.agentTyped.clear();
}

void ProjectWindows::frame() {
    if (scanning_ && job_.ready()) {
        scanning_ = false;
        take(job_.take());
    }
    if (std::exchange(reconcile_, false)) reconcile();
    if (!openSoon_.empty() && editor_.shell_->panels().find(openSoon_)) {  // the window "New window..." made
        editor_.open_panel(openSoon_);
        openSoon_.clear();
    }
    const bool anyOpen = std::any_of(windows_.begin(), windows_.end(),
                                     [this](const auto& w) {
                                         return w.second.tab || editor_.shell_->layout().contains(w.second.panel);
                                     }) ||
                         (!extensions_.empty() && editor_.shell_->layout().contains("inspector")) ||
                         (scene_->any() && editor_.shell_->layout().contains("viewport"));
    const std::uint64_t now = revision();
    gate_->revision.store(now);
    // With no window in the layout only a change that was noticed is looked at: nothing polls.
    bool due = now != seen_;
    if (anyOpen && editor_.files_due(lookedAt_, filesSeen_, 1.0)) due = true;
    if (due && !scanning_) {
        seen_ = now;
        scan();
    }
    if (editor_.trustVerifiedDir_ != verifiedFor_) {
        verifiedFor_ = editor_.trustVerifiedDir_;
        for (auto& [id, w] : windows_)
            if (w.text) reload(w, acting());
    }
    controls_frame();
    tabs_frame();
    scene_->frame();
    bool busy = false;
    for (auto it = windows_.begin(); it != windows_.end();) {
        Window& w = it->second;
        const bool panel = w.kind == SourceKind::Window;
        const bool open = !panel || editor_.shell_->layout().contains(w.panel);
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
            if (panel && (w.state.title != title || w.state.minSize != minSize)) show(w);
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
    actions_frame();
    if (!busy) editor_.cancel_wake("project windows");  // at rest nothing asks for a frame
}

// ---- "New window..." -------------------------------------------------------------------------------------------------

void ProjectWindows::ask_new() {
    naming_ = {true, {}, {}};
    editor_.shell_->ui().invalidate();
    editor_.wake_in(0.0, "panels");
}

void ProjectWindows::declare_dialogs() {
    if (!naming_.open) return;
    toolui::Ui& ui = editor_.shell_->ui();
    toolui::DialogProps props;
    props.title = "editor.newWindowTitle"_k;
    props.message = "editor.newWindowNote"_k;
    props.buttons = {{"create", "editor.create"_k, true}, {"cancel", "editor.cancel"_k, false, true}};
    toolui::DialogResult result = toolui::dialog_begin(ui, "newWindow", props);
    toolui::LabelProps caption;
    caption.text = "editor.windowName"_k;
    toolui::label(ui, "caption", caption);
    toolui::TextFieldProps field;
    field.name = "editor.windowName"_k;
    field.value = naming_.name;
    field.placeholder = toolui::Text::literal("level_check");
    field.error = toolui::Text::literal(naming_.error);
    field.reportsEdits = false;
    const toolui::TextFieldResult typed = toolui::text_field(ui, "name", field);
    if (typed.changed) {
        naming_.name = typed.value;
        naming_.error.clear();
    }
    result.submit = typed.submitted;
    toolui::dialog_end(ui, props, result);
    if (result.chosen.empty()) return;
    if (result.chosen == "create")
        create_new();
    else
        naming_ = {};
    ui.invalidate();
    editor_.wake_in(0.0, "panels");
}

void ProjectWindows::create_new() {
    std::string error;
    const CommandResult r = editor_.edit_command("windows:new:" + std::to_string(++steps_), "project.new_window",
                                                 Json{{"name", naming_.name}}, &error);
    if (!r.ok) {  // the dialog stays, and says why
        const std::string hint = r.error.is_object() ? r.error.value("hint", std::string()) : std::string();
        naming_.error = error + (hint.empty() ? std::string() : " " + hint);
        return;
    }
    const std::string file = r.result.value("file", std::string());
    openSoon_ = r.result.value("panel", std::string());
    naming_ = {};
    editor_.project_files_changed();
    look_again();
    // Another program is the person's to open: an agent that pressed gets the panel and the file's path.
    if (editor_.pressed_by_agent() || editor_.heldCaps_ || (editor_.autotest_ && !editor_.openText_)) return;
    const std::string full = fs::path_to_utf8(fs::path_from_utf8(editor_.projectDir_) / fs::path_from_utf8(file));
    const std::string why = editor_.openText_ ? editor_.openText_(full) : open_in_text_editor(full);
    if (!why.empty()) editor_.notify(why, 1);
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
    if (w.text && needs_allow(w) && verified() && editor_.declare_file_allow_bar(ui, w.path, w.asks)) allow(w);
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
        sentence("missing",
                 toolui::Text::localized(Json{{"en", w.path + " is not there. The window comes back with the file."},
                                              {"es", "No está " + w.path + ". La ventana vuelve con el archivo."}}));
    } else if (off("windows/" + w.id)) {
        sentence("off",
                 toolui::Text::localized(Json{{"en", w.path + " is turned off."}, {"es", w.path + " está apagada."}}));
        toolui::ButtonProps on;
        on.name = words("Turn on", "Encender");
        if (toolui::button(ui, "turnOn", on).clicked)
            if (const std::string why = set_off("windows/" + w.id, false); !why.empty()) editor_.notify(why, 1);
        editor_.at_track_node("turnOn:windows/" + w.id, ui.child_id("turnOn"));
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
            if (toolui::button(ui, "restart", again).clicked)
                w.runtime->reload(source(w), cause(w, ++steps_, acting()));
        } else if (w.state.tree) {
            // Another number for the tree of another runtime, whose own start again from one.
            toolui::build_from_data(ui, *w.state.tree, toolui::KindTable::standard(),
                                    (w.generation << 40) + w.state.revision + 1);
        }
    }
    ui.close();
}

void ProjectWindows::declare_allow(Window& w) {
    if (editor_.declare_file_allow_bar(editor_.shell_->ui(), w.path, w.asks)) allow(w);
}

// The bar over a panel whose file changed and asks for more than an agent gets: what it asks for, and the person's yes.
bool Editor::declare_file_allow_bar(toolui::Ui& ui, const std::string& path, const CapabilitySet& asks) {
    toolui::NodeDesc bar;
    bar.kind = "panel";
    bar.layout.paddingX = bar.layout.paddingY = toolui::Space::X8;
    bar.layout.gap = toolui::Space::X8;
    ui.open("allow", bar);
    std::string en, es;
    for (const std::string& name : asks.missing_from(capability_sets::agent()).names()) {
        const bool outside = name == capability_name(Capability::WriteAnywhere);
        const bool publish = name == capability_name(Capability::Publish);
        en += std::string(en.empty() ? "" : ", ") + (outside   ? "write files outside the project"
                                                     : publish ? "publish or upload builds"
                                                               : name.c_str());
        es += std::string(es.empty() ? "" : ", ") + (outside   ? "escribir archivos fuera del proyecto"
                                                     : publish ? "publicar o subir builds"
                                                               : name.c_str());
    }
    toolui::LabelProps says;
    says.text = toolui::Text::localized(
        Json{{"en", path + " changed since you let it run, and it asks to: " + en + ". Until you allow it, it cannot."},
             {"es", path + " cambió desde que lo dejaste correr y pide: " + es + ". Hasta que lo permitas no puede."}});
    says.wrap = true;
    toolui::label(ui, "says", says);
    toolui::ButtonProps yes;
    yes.name = words("Allow", "Permitir");
    yes.icon = toolui::Icon::Check;
    const bool pressed = toolui::button(ui, "yes", yes).clicked && !pressed_by_agent() && !heldCaps_;
    ui.close();
    return pressed;
}

void ProjectWindows::allow(Window& w) {
    editor_.windowAllowances_[editor_.projectDir_].keys[w.file] = w.key;
    reload(w, std::nullopt);
    editor_.shell_->ui().invalidate();
}

void ProjectWindows::log_mistakes(Window& w) {
    if (!w.runtime || w.logged == w.state.revision + 1) return;
    const std::string under = w.node + "/";
    bool any = false;
    int looked = 0;  // the file is searched for the first few only
    for (const toolui::UiError& e : editor_.shell_->ui().errors()) {
        if (!e.path.starts_with(under)) continue;
        any = true;
        const int line =
            w.text && w.state.tree && looked++ < 8 ? window_error_line(*w.text, *w.state.tree, e.pointer) : 0;
        FA_WARN("editor", "{}{}: {}: {}. {}", w.path, line ? ":" + std::to_string(line) : std::string(),
                e.path.substr(under.size()), e.message, e.hint);
    }
    if (any) w.logged = w.state.revision + 1;
}

void ProjectWindows::events() {
    if (windows_.empty()) return;
    for (auto& [id, w] : windows_) log_mistakes(w);
    const std::optional<Actor> now = acting();
    for (const toolui::UiEvent& e : editor_.shell_->ui().take_events()) {
        for (auto& [id, w] : windows_) {
            if (!w.runtime || w.node.empty() || !e.id.starts_with(w.node) || e.id.size() <= w.node.size() + 1 ||
                e.id[w.node.size()] != '/')
                continue;
            const std::string path = e.id.substr(w.node.size() + 1);
            if (w.control && !control_event(w, path, e.event)) break;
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
            // What an agent typed and is committed later, when the focus leaves, is still the agent's.
            const bool ends = e.event == "commit" || e.event == "cancel";
            std::optional<Actor> by = now;
            if (const auto typed = w.agentTyped.find(path); ends && typed != w.agentTyped.end()) {
                const CapabilitySet caps = by ? by->caps.intersect(typed->second.caps) : typed->second.caps;
                if (!by) by = typed->second;
                by->caps = caps;
            }
            if (ends)
                w.agentTyped.erase(path);
            else if (e.event == "begin" || e.event == "change") {
                if (now)
                    w.agentTyped[path] = *now;
                else
                    w.agentTyped.erase(path);
            }
            WindowEvent given{path, e.event, e.value, e.secret, cause(w, step, by), nullptr, nullptr, nullptr};
            if (w.control && w.control->shownContext < w.control->since) {  // of the selection before
                given.about = w.control->before.context;
                given.then = w.control->context;
            }
            w.runtime->send(std::move(given));
            if (w.busySince < 0.0) w.busySince = editor_.time_;
            editor_.wake_in(kStillWorking, "project windows");  // to say so if it is still at it then
            break;
        }
    }
}

// ---- What a window runs ----------------------------------------------------------------------------------------------

ProjectWindows::Admitted ProjectWindows::admit(const std::string& tag) {
    Admitted out;
    // "window:<step>:<actor>:<checked>:<load>:<id>"
    char* end = nullptr;
    out.step = std::strtoull(tag.c_str() + std::string_view("window:").size(), &end, 10);
    const std::size_t actor = *end == ':' ? std::size_t(std::strtoull(end + 1, &end, 10)) : 0;
    const std::uint64_t checked = *end == ':' ? std::strtoull(end + 1, &end, 10) : 0;
    const std::uint64_t load = *end == ':' ? std::strtoull(end + 1, &end, 10) : 0;
    const std::string id = *end == ':' ? std::string(end + 1) : std::string();
    const auto refuse = [&out](const char* code, const char* message, const char* hint) {
        out.refused.emplace();
        out.refused->error = Json{{"code", code}, {"message", message}, {"hint", hint}};
        return out;
    };
    const auto found = windows_.find(id);
    if (found == windows_.end() || !found->second.runtime)
        return refuse("window_closed", "the window that asked for this is closed", "Open it again.");
    const Window& w = found->second;
    // The rights are those of the text that asks, not of what the file holds by now.
    const auto asking = w.loaded.find(load);
    if (asking == w.loaded.end())
        return refuse("window_reloaded", "the window was loaded again since it asked for this", "Press it again.");
    const Loaded& code = asking->second;
    if (actor > 0 && actor <= actors_.size()) {
        const Actor& by = actors_[actor - 1];
        const AiRun* run = editor_.ai_run_of(by.chat);
        if (!run || run != by.run || run->startMs.load() != by.startMs || !run->active() || run->cancel.load())
            return refuse("run_ended", "the run of the assistant that pressed in this window has ended",
                          "Press it again from a run that is going.");
        out.chat = by.chat;
    }
    out.caps = code.asks;
    const std::uint64_t now = revision();
    gate_->revision.store(now);
    bool trusted = verified();
    // Files changed between the window's look at the trust and now: looked at here (rare).
    if (trusted && checked != 0 && checked != now) {
        try {
            trusted = project_trusted(fs::path_from_utf8(editor_.projectDir_));
        } catch (const std::exception&) {  // no memory, a folder that went: not trusted
            trusted = false;
        }
    }
    if (!trusted) {
        out.caps = out.caps.intersect(capability_sets::test_script());
        out.hint = untrusted_tool_hint();
    } else if (!code.let || editor_.file_needs_allow(w.file, code.asks, code.key)) {
        out.caps = out.caps.intersect(capability_sets::agent());
        static const std::shared_ptr<const CapabilityHintProvider> hint = std::make_shared<AllowHint>();
        out.hint = hint;
    }
    return out;
}

CommandResult ProjectWindows::run_command(const std::string& tag, const std::string& name, const Json& args) {
    CommandResult r;
    if (name.starts_with("editor.ui.")) {
        r.error = Json{{"code", "not_for_windows"},
                       {"message", name + " is for those who drive the editor from outside, not for a window in it"},
                       {"hint", "Change the window's own tree, or run the command that does what the press would do."}};
        return r;
    }
    char* end = nullptr;
    const std::uint64_t step = std::strtoull(tag.c_str() + std::string_view("window:").size(), &end, 10);
    if (name == "editor.edit") {  // ctx.edit of a file editor: the document is the editor's, not a command's
        std::size_t at = 0;
        for (int i = 0; i < 5; ++i) at = tag.find(':', at) + 1;
        const auto found = windows_.find(std::string_view(tag).substr(at));
        if (found == windows_.end() || !found->second.tab) {
            r.error = Json{{"code", "not_an_editor"},
                           {"message", "editor.edit is ctx.edit of a file editor"},
                           {"hint", "A window changes a file with fs.write_text."}};
            return r;
        }
        return edit_command(found->second, step, args);
    }
    if (name == "inspector.set") {  // ctx.set of a control: not a command of the registry, the Inspector's own edit
        const std::size_t actor = *end == ':' ? std::size_t(std::strtoull(end + 1, &end, 10)) : 0;
        std::size_t at = 0;  // "window:<step>:<actor>:<checked>:<load>:<id>"
        for (int i = 0; i < 5; ++i) at = tag.find(':', at) + 1;
        const auto found = windows_.find(std::string_view(tag).substr(at));
        if (found != windows_.end() && found->second.kind == SourceKind::Scene)
            return scene_->set(found->first, step, args);
        if (found == windows_.end() || !found->second.control) {
            r.error = Json{{"code", "not_a_control"},
                           {"message", "inspector.set is ctx.set of a control of the Inspector"},
                           {"hint", "A window changes a component with scene.set_component."}};
            return r;
        }
        return control_command(found->second, step, actor, args);
    }
    std::size_t at = 0;  // "window:<step>:<actor>:<checked>:<load>:<id>"
    for (int i = 0; i < 5; ++i) at = tag.find(':', at) + 1;
    if (const auto found = windows_.find(std::string_view(tag).substr(at));
        found != windows_.end() && found->second.kind == SourceKind::Scene) {
        // What a cancelled gesture, or one of another scene, still asks to change is not run (ctx.set does the same).
        // Reading is always answered: draw(ctx) and open(ctx) read too, and belong to no gesture.
        const CommandInfo* info = editor_.engine_->commands().info(name);
        if (info && !info->readOnly) {
            if (const char* why = scene_->why_dropped(step)) {
                r.ok = true;
                r.result = Json{{"dropped", why}};
                return r;
            }
            scene_->note_write(step);
        }
    }
    bool wrote = false;
    {
        const ScriptCodeScope code;  // the project's code asks, never the person
        r = editor_.run_as_one_step("window:" + std::to_string(step), step, name, args, &wrote);
    }
    if (wrote) gate_->revision.store(revision());  // the window's next command looks at the trust with these files in
    return r;
}

CommandResult Editor::run_as_one_step(const std::string& key, std::uint64_t step, const std::string& name,
                                      const Json& args, bool* wroteFiles) {
    (void)finish_aside_writes();  // a tool or a window reads what was typed, and does not write under it
    CommandResult r;
    const CommandInfo* info = engine_->commands().info(name);
    const bool mutating = info && !info->readOnly && command_edits_scene(name, args);
    FilesBefore files(fs::path_from_utf8(projectDir_));
    {
        const fs::WriteWatch watch([&files](const stdfs::path& p) { files.note(p); });
        if (mutating && play_ == PlayState::Edit) {
            // What one event changes is one entry, however long it takes.
            if (lastEditKey_ == key) lastEditTime_ = time_;
            r = edit_command(key, name, args, nullptr, true, false);
            if (lastEditKey_ == key && !undo_.empty() && undo_.back().kind == UndoEntry::Kind::Snapshot &&
                !undo_.back().group)
                undo_.back().group = step;
        } else {
            fx_preview_before_command(name);
            r = engine_->commands().call(name, args);
            after_command(name, args, r);
        }
    }
    Json changed = files.changes();
    if (files.too_much())
        FA_WARN("editor", "{}: {} changed more than {} MB or {} files: Undo does not bring them back", key, name,
                kMaxUndoBytes >> 20, kMaxUndoFiles);
    if (changed.empty()) return r;
    // The step's own entry on top takes more of them: a file keeps what it held before the first change.
    if (!undo_.empty() && undo_.back().group == step && undo_.back().kind == UndoEntry::Kind::Special &&
        undo_.back().is_special(kFilesKey)) {
        UndoEntry top = undo_.take_back();
        Json all = std::move(top.data[kFilesKey]);
        std::unordered_map<std::string, std::size_t> at;
        for (std::size_t i = 0; i < all.size(); ++i) at.emplace(all[i]["path"].get<std::string>(), i);
        for (Json& c : changed) {
            const auto same = at.find(c["path"].get<std::string>());
            if (same == at.end())
                all.push_back(std::move(c));
            else
                all[same->second]["after"] = std::move(c["after"]);
        }
        changed = std::move(all);
    }
    UndoEntry entry = UndoEntry::special(Json{{kFilesKey, std::move(changed)}, {"group", step}});
    entry.group = step;
    undo_.push_back(std::move(entry));
    redo_.clear();
    project_files_changed();
    if (wroteFiles) *wroteFiles = true;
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
        const std::optional<std::string> now = read_bytes_of(root / fs::path_from_utf8(path), kMaxUndoBytes, tooBig);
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
