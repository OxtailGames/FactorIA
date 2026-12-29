#include "tool_forms.h"

#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <fstream>
#include <system_error>

#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/platform/clipboard.h"
#include "fa/script/script.h"
#include "fa/tooling/project_keys.h"
#include "fa/toolui/data.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/feedback.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"
#include "fa/toolui/widgets/pickers.h"
#include "fa/toolui/widgets/text.h"

namespace fa::editor {

namespace {

namespace stdfs = std::filesystem;
using toolform::Field;
using toolform::Kind;

constexpr std::string_view kPanelPrefix = "project.";
constexpr std::size_t kMaxToolFiles = 256;
constexpr std::size_t kMaxTypedBytes = std::size_t(1) << 17;  // of one text box
constexpr std::size_t kMaxProgressLines = 50;
constexpr double kWidestSlider = 1000.0;
constexpr std::uint64_t kStepBase = std::uint64_t(1) << 40;  // above every step a window gives

toolui::Text words(const char* en, const char* es) { return toolui::Text::localized(Json{{"en", en}, {"es", es}}); }
toolui::Text said(std::string en, std::string es) {
    return toolui::Text::localized(Json{{"en", std::move(en)}, {"es", std::move(es)}});
}
// No text is no text: an empty literal would still mark a box as wrong or open an empty tooltip.
toolui::Text plain(std::string text) { return text.empty() ? toolui::Text() : toolui::Text::literal(std::move(text)); }

toolui::Layout grow() {
    toolui::Layout layout;
    layout.grow = 1.0f;
    layout.minWidth = 0.0f;
    return layout;
}

toolui::NodeDesc box(toolui::Space gap) {
    toolui::NodeDesc node;
    node.kind = "panel";
    node.layout.gap = gap;
    return node;
}

void sentence(toolui::Ui& ui, std::string_view key, toolui::Text text, bool dim = false) {
    toolui::LabelProps props;
    props.text = std::move(text);
    props.wrap = true;
    props.dim = dim;
    props.selectable = true;
    toolui::label(ui, key, props);
}

toolui::ButtonProps icon_button(toolui::Text name, toolui::Icon icon, bool enabled = true, toolui::Text why = {}) {
    toolui::ButtonProps props;
    props.name = name;
    props.tooltip = std::move(name);
    props.icon = icon;
    props.bare = true;
    props.enabled = enabled;
    props.reason = std::move(why);
    return props;
}

std::string node_key(const std::string& pointer) {
    if (pointer.size() > 100) return "f" + sha256_hex(pointer).substr(0, 24);
    std::string key = "f" + pointer;
    std::replace(key.begin(), key.end(), '/', ':');
    return key;
}

// The value at a JSON pointer, or null.
const Json* at_pointer(const Json& root, std::string_view pointer) {
    const Json* node = &root;
    while (!pointer.empty()) {
        pointer.remove_prefix(1);  // the '/'
        const std::size_t end = std::min(pointer.find('/'), pointer.size());
        std::string name(pointer.substr(0, end));
        pointer.remove_prefix(end);
        for (std::size_t i = 0; (i = name.find('~', i)) != std::string::npos; ++i)
            if (i + 1 < name.size()) name.replace(i, 2, name[i + 1] == '1' ? "/" : "~");
        if (node->is_object()) {
            const auto found = node->find(name);
            if (found == node->end()) return nullptr;
            node = &*found;
        } else if (node->is_array()) {
            const std::size_t index = std::size_t(std::strtoull(name.c_str(), nullptr, 10));
            if (name.empty() || index >= node->size()) return nullptr;
            node = &(*node)[index];
        } else {
            return nullptr;
        }
    }
    return node;
}

std::string as_text(const Json& value) {
    return value.is_string() ? value.get<std::string>() : value.dump(-1, ' ', false, Json::error_handler_t::replace);
}

// Says why a tool was refused something when what is missing is what the person has not allowed yet.
class AllowHint final : public CapabilityHintProvider {
public:
    std::string hint(const CapabilityDenial&) const override {
        return "The tool's file changed and asks for more than it was let to do: the person presses Allow on its "
               "panel.";
    }
};

bool tool_name_ok(std::string_view name) {
    return !name.empty() && name.size() <= 64 && std::all_of(name.begin(), name.end(), [](char c) {
        return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_' || c == '-' ||
               c == '.';
    });
}

// The text of a file of the project; nothing: it is not there, is too large or leads out of the project.
std::optional<std::string> script_text(const stdfs::path& root, const std::string& path) {
    const stdfs::path file = root / fs::path_from_utf8(path);
    std::error_code ec;
    if (!stdfs::is_regular_file(file, ec)) return std::nullopt;
    const std::uintmax_t size = stdfs::file_size(file, ec);
    if (ec || size > kMaxProjectScript || !path_is_inside(fs::path_to_utf8(file), fs::path_to_utf8(root)))
        return std::nullopt;
    std::ifstream in(file, std::ios::binary);
    if (!in) return std::nullopt;
    std::string bytes(std::size_t(size), '\0');
    in.read(bytes.data(), std::streamsize(size));
    bytes.resize(std::size_t(std::max<std::streamsize>(in.gcount(), 0)));
    return bytes;
}

// The hash the script system gives the tool it loads from this text: a byte order mark is not part of it.
std::string loaded_hash(std::string_view text) {
    if (text.starts_with("\xEF\xBB\xBF")) text.remove_prefix(3);
    return sha256_hex(text).substr(0, 16);
}

// Where an error says it happened: {file, line} of its data, else the "(at file:line)" its message ends with.
void error_place(const Json& data, const std::string& message, std::string& file, int& line, std::string& pointer) {
    if (data.is_object()) {
        for (const char* key : {"pointer", "field"}) {
            const auto found = data.find(key);
            if (found == data.end() || !found->is_string() || !pointer.empty()) continue;
            pointer = found->get<std::string>();
            if (!pointer.empty() && pointer.front() != '/') pointer = "/" + pointer;
        }
        if (const auto found = data.find("file"); found != data.end() && found->is_string())
            file = found->get<std::string>();
        if (const auto found = data.find("line"); found != data.end() && found->is_number())
            line = int(std::clamp(found->get<double>(), 0.0, 1e9));
    }
    if (!file.empty()) return;
    const std::size_t open = message.rfind("(at ");
    if (open == std::string::npos || message.back() != ')') return;
    std::string place = message.substr(open + 4, message.size() - open - 5);
    if (const std::size_t colon = place.rfind(':');
        colon != std::string::npos && colon + 1 < place.size() &&
        place.find_first_not_of("0123456789", colon + 1) == std::string::npos) {
        line = int(std::min<unsigned long long>(std::strtoull(place.c_str() + colon + 1, nullptr, 10), 1000000000ull));
        place.resize(colon);
    }
    file = std::move(place);
}

}  // namespace

ToolForms::ToolForms(Editor& editor) : editor_(editor) {}

toolform::State& ToolForms::state(const std::string& name) {
    return editor_.toolFormStates_[editor_.projectDir_][name];
}

bool ToolForms::verified() const {
    const std::string& at = editor_.trustVerifiedDir_;
    if (at.empty()) return false;
    std::error_code ec;
    return at == editor_.projectDir_ ||
           stdfs::equivalent(fs::path_from_utf8(at), fs::path_from_utf8(editor_.projectDir_), ec);
}

bool ToolForms::idle() const { return !scanning_ && !pressed_ && !request_ && formats_.empty(); }

std::string ToolForms::node(std::string_view tool, std::string_view what) const {
    const auto t = tools_.find(tool);
    if (t == tools_.end()) return {};
    const auto found = t->second.nodes.find(what);
    return found == t->second.nodes.end() ? std::string() : found->second;
}

// ---- The files and the panels ----------------------------------------------------------------------------------------

void ToolForms::scan() {
    scanning_ = true;
    job_.start("project tools", [root = fs::path_from_utf8(editor_.projectDir_)](const std::atomic<bool>& cancel) {
        Scanned found;
        try {
            std::error_code ec;
            for (stdfs::recursive_directory_iterator it(root / "tools", ec), end; !ec && it != end && !cancel.load();
                 it.increment(ec)) {
                std::error_code fec;
                if (!it->is_regular_file(fec) || it->path().extension() != stdfs::path(".js")) continue;
                const std::string path = fs::path_to_utf8(it->path().lexically_relative(root));
                if (path.starts_with("tools/windows/")) {
                    if (path.find('/', 14) == std::string::npos)
                        found.windows.insert(fs::path_to_utf8(it->path().stem()));
                    continue;
                }
                if (found.files.size() >= kMaxToolFiles) continue;
                if (const std::optional<std::string> text = script_text(root, path))
                    found.files.emplace(
                        path, File{loaded_hash(*text), script_key(*text, project_imports(root, path, *text, cancel))});
            }
        } catch (const std::exception&) {  // no memory, a folder that went: what was read so far
        }
        return found;
    });
}

std::optional<ToolForms::File> ToolForms::read_now(const std::string& path) const {
    const stdfs::path root = fs::path_from_utf8(editor_.projectDir_);
    const std::optional<std::string> text = script_text(root, path);
    if (!text) return std::nullopt;
    const std::atomic<bool> never{false};
    return File{loaded_hash(*text), script_key(*text, project_imports(root, path, *text, never))};
}

void ToolForms::take(Scanned found) {
    // The first look at this project's files is what the person opened and trusted.
    WindowAllowances& let = editor_.windowAllowances_[editor_.projectDir_];
    if (!let.toolsTaken) {
        for (const auto& [path, file] : found.files) let.keys.emplace("tool:" + path, file.key);
        let.toolsTaken = true;
    }
    if (scanned_) {
        apply_files(found);
        return;
    }
    scanned_ = true;
    // A tool that changed between the project's opening and this look is loaded again.
    bool stale = false;
    for (const LoadedTool& tool : editor_.engine_->scripts().loaded_tools()) {
        const auto file = found.files.find(tool.file);
        stale = stale || (file != found.files.end() && file->second.hash != tool.hash);
    }
    if (stale)
        apply_files(found);
    else
        files_ = std::move(found);
    toolsSeen_ = kNever;
}

void ToolForms::apply_files(const Scanned& found) {
    if (found.files != files_.files) {
        ScriptSystem& scripts = editor_.engine_->scripts();
        const std::uint64_t before = scripts.tools_revision();
        scripts.refresh_modules(false);  // modules a tool imports, and the tools themselves when one of those changed
        if (scripts.tools_revision() == before) scripts.reload_tools();  // a new file, or one that went
        toolsSeen_ = kNever;
    }
    if (found.windows != files_.windows) toolsSeen_ = kNever;
    files_ = found;
    editor_.shell_->ui().invalidate();
}

void ToolForms::sync_panels() {
    const ScriptSystem& scripts = editor_.engine_->scripts();
    toolsSeen_ = scripts.tools_revision();
    for (auto& [name, t] : tools_) t.there = false;
    const auto found = [this](const std::string& command) -> Tool* {
        if (!command.starts_with(kPanelPrefix)) return nullptr;
        const std::string name = command.substr(kPanelPrefix.size());
        if (!tool_name_ok(name) || files_.windows.contains(name)) return nullptr;
        Tool& t = tools_[name];
        t.name = name;
        t.panel = command;
        t.there = true;
        return &t;
    };
    for (const LoadedTool& loaded : scripts.loaded_tools()) {
        Tool* t = found(loaded.command);
        const CommandInfo* info = t ? editor_.engine_->commands().info(loaded.command) : nullptr;
        if (!info) continue;
        t->loaded = true;
        t->file = loaded.file;
        t->hash = loaded.hash;
        t->reason.clear();
        t->summary = info->summary;
        t->description = info->description;
        t->asks = info->capabilities;
        const bool reshaped = t->input != info->inputSchema;
        if (reshaped) {
            t->input = info->inputSchema;
            t->form = toolform::make_form(t->input);
            t->errors.clear();
            t->secrets.clear();
            t->secretsOfAgent.clear();
        }
        toolform::State& s = state(t->name);
        const Json fresh = toolform::initial_values(t->form);
        if (!s.seeded) {
            s.values = fresh;
            s.seeded = true;
        } else if (reshaped) {
            // What was typed stays where the new form still has the field.
            s.values = toolform::pruned(t->form, s.values).value_or(Json::object());
            if (fresh.is_object() && s.values.is_object())
                for (const auto& [key, value] : fresh.items())
                    if (!s.values.contains(key)) s.values[key] = value;
        }
    }
    for (const SkippedTool& skipped : scripts.skipped_tools()) {
        Tool* t = found(skipped.command);
        if (!t) continue;
        t->loaded = false;
        t->file = skipped.file;
        t->reason = skipped.reason;
        t->summary.clear();
        t->description.clear();
    }
    for (auto it = tools_.begin(); it != tools_.end();) {
        Tool& t = it->second;
        if (!t.there) {
            t.loaded = false;
            if (!editor_.shell_->layout().contains(t.panel)) {
                editor_.shell_->drop_run_time_panel(t.panel);
                it = tools_.erase(it);
                continue;
            }
        }
        register_panel(t);
        ++it;
    }
    add_missing_from_layout();
    editor_.shell_->ui().invalidate();
}

void ToolForms::add_missing_from_layout() {
    std::vector<std::string> missing;
    for (const toolui::PanelTab* tab : editor_.shell_->layout().tabs())
        if (tab->panel.starts_with(kPanelPrefix)) {
            const std::string name = tab->panel.substr(kPanelPrefix.size());
            if (tool_name_ok(name) && !tools_.contains(name)) missing.push_back(name);
        }
    for (const std::string& name : missing) {
        Tool& t = tools_[name];
        t.name = name;
        t.panel = std::string(kPanelPrefix) + name;
        t.file = "tools/" + name + ".js";
        register_panel(t);
    }
}

void ToolForms::register_panel(Tool& t) {
    toolui::PanelDef def;
    def.id = t.panel;
    def.name = plain(toolform::words_of(t.name));
    def.detail = plain(t.file);
    def.icon = toolui::Icon::Script;
    def.group = toolui::PanelGroup::Own;
    def.place = toolui::DockPlace::Right;
    def.scrolls = false;
    def.width = 320;
    def.height = 240;
    editor_.shell_->set_run_time_panel(std::move(def), [this, name = t.name] { declare(name); });
}

void ToolForms::let_run_what_is_there() {
    const auto let = editor_.windowAllowances_.find(editor_.projectDir_);
    if (let == editor_.windowAllowances_.end() || !let->second.toolsTaken) return;  // the first look lets what it finds
    std::erase_if(let->second.keys, [](const auto& entry) { return entry.first.starts_with("tool:"); });
    for (const auto& [path, file] : files_.files) let->second.keys.emplace("tool:" + path, file.key);
    look_again();
}

// ---- A frame ---------------------------------------------------------------------------------------------------------

void ToolForms::frame() {
    if (!editor_.engine_) return;
    if (scanning_ && job_.ready()) {
        scanning_ = false;
        take(job_.take());
    }
    for (auto it = formats_.begin(); it != formats_.end();) {
        if (!it->second.ready()) {
            ++it;
            continue;
        }
        toolform::Shown shown = it->second.take();
        if (const auto t = tools_.find(it->first); t != tools_.end() && t->second.last)
            t->second.last->shown = std::move(shown);
        it = formats_.erase(it);
        editor_.shell_->ui().invalidate();
    }
    const std::uint64_t now = editor_.files_revision() + editor_.projBrowser_.revision + 1;
    const bool anyOpen = std::any_of(tools_.begin(), tools_.end(), [this](const auto& t) {
        return editor_.shell_->layout().contains(t.second.panel);
    });
    // With no panel of a tool in the layout only a change that was noticed is looked at: nothing polls.
    bool due = now != seen_;
    if (anyOpen && editor_.files_due(lookedAt_, filesSeen_, 1.0)) due = true;
    if (due && !scanning_) {
        seen_ = now;
        scan();
    }
    if (scanned_ && editor_.engine_->scripts().tools_revision() != toolsSeen_) sync_panels();
    if (request_) {
        // Two frames: the one that says it runs is on screen before the tool takes the main thread.
        if (++request_->frames < 2) {
            editor_.shell_->ui().invalidate();
            editor_.wake_in(0.0, "tool run");
            return;
        }
        const Request request = *request_;
        request_.reset();
        if (const auto t = tools_.find(request.tool); t != tools_.end()) run(t->second, request.byAgent);
        editor_.shell_->ui().invalidate();
    }
}

void ToolForms::events() {
    if (!pressed_) return;
    if (pressed_->frames > 0) {  // a field has yet to write what it holds: after the next build
        --pressed_->frames;
        editor_.wake_in(0.0, "tool run");
        editor_.shell_->ui().invalidate();
        return;
    }
    const Request request = *pressed_;
    pressed_.reset();
    if (const auto t = tools_.find(request.tool); t != tools_.end()) press(t->second, request.byAgent);
    editor_.shell_->ui().invalidate();
}

// ---- A run -----------------------------------------------------------------------------------------------------------

std::optional<Json> ToolForms::arguments(Tool& t, bool byAgent) {
    const toolform::State& s = state(t.name);
    Json args = s.values;
    // An agent's run is never given a password the person typed.
    for (const auto& [pointer, secret] : t.secrets)
        if (!byAgent || t.secretsOfAgent.contains(pointer)) toolform::set_value(t.form, args, pointer, secret);
    t.errors = toolform::check(t.input, args);
    toolform::hide_secrets(t.errors, t.secrets);
    for (const auto& [pointer, text] : s.broken)
        t.errors.push_back({pointer, "This is not JSON yet: fix the text, or empty the box."});
    if (t.errors.empty()) return args;
    return std::nullopt;
}

// What an agent does in the editor is held to its set while it is fed (editor.ui.*): the project's windows ask the same.
bool ToolForms::by_agent() const { return editor_.pressed_by_agent() || editor_.heldCaps_.has_value(); }

void ToolForms::press(Tool& t, bool byAgent) {
    if (!t.loaded || request_) return;
    t.note.clear();
    if (!arguments(t, byAgent)) return;
    if (byAgent) {
        run(t, true);  // here: what an agent starts happens inside its own call
        return;
    }
    request_ = Request{t.name, false, 0};
    editor_.wake_in(0.0, "tool run");
}

void ToolForms::run(Tool& t, bool byAgent) {
    const std::string name = t.name;
    // What runs is the text on the disk: one that changed since the form was made is loaded and looked at first.
    const std::optional<File> now = read_now(t.file);
    const auto known = files_.files.find(t.file);
    if (!now || now->hash != t.hash || known == files_.files.end() || !(known->second == *now)) {
        Scanned next = files_;
        if (now)
            next.files[t.file] = *now;
        else
            next.files.erase(t.file);
        apply_files(next);
        sync_panels();
        if (const auto again = tools_.find(name); again != tools_.end())
            again->second.note = "The file changed just now: look at the form again and press Run.";
        return;
    }
    const std::optional<Json> args = arguments(t, byAgent);
    if (!args) return;
    std::vector<std::string> secrets;
    for (const auto& [pointer, secret] : t.secrets)
        if (!secret.empty()) secrets.push_back(secret);

    std::vector<std::string> progress;
    CommandResult r;
    const Json values = state(name).values;
    {
        std::optional<CommandCapabilityScope> held, unallowed;
        if (byAgent) held.emplace(editor_.heldCaps_ ? *editor_.heldCaps_ : capability_sets::agent());
        if (editor_.file_needs_allow("tool:" + t.file, t.asks, now->key))
            unallowed.emplace(capability_sets::agent(), std::make_shared<AllowHint>());
        const CommandProgressScope heard([&progress, &secrets](std::string_view message) {
            if (progress.size() < kMaxProgressLines)
                progress.push_back(toolform::scrubbed(toolform::cut_text(message, toolform::kMaxRowBytes), secrets));
            return true;
        });
        const std::uint64_t step = kStepBase + ++steps_;
        const std::string command = t.panel;
        r = editor_.run_as_one_step("tool:" + std::to_string(step), step, command, *args);
    }
    const auto after = tools_.find(name);
    if (after == tools_.end()) return;
    Tool& ran = after->second;
    ran.last = Outcome{};
    ran.last->progress = std::move(progress);
    record(ran, r, values, secrets);
    // A password is held for one run; what was typed is not a draft any more once the person ran it.
    if (byAgent) {
        for (const std::string& pointer : ran.secretsOfAgent) ran.secrets.erase(pointer);
    } else {
        ran.secrets.clear();
        state(name).byPerson.clear();
    }
    ran.secretsOfAgent.clear();
}

void ToolForms::record(Tool& t, const CommandResult& r, const Json& values, const std::vector<std::string>& secrets) {
    Outcome& out = *t.last;
    out.ok = r.ok;
    t.place.clear();
    formats_.erase(t.name);  // of the run before
    if (r.ok) {
        Json result = r.result;
        if (result.is_object()) result.erase("toolVersion");  // which file ran: said by the panel already
        formats_[t.name].start("tool result", [result = std::move(result), secrets](const std::atomic<bool>&) {
            return toolform::show_result(result, secrets);
        });
    } else {
        const auto text = [&r, &secrets](const char* key) {
            const auto found = r.error.is_object() ? r.error.find(key) : r.error.end();
            return found != r.error.end() && found->is_string()
                       ? toolform::scrubbed(toolform::cut_text(found->get<std::string>(), 4000), secrets)
                       : std::string();
        };
        out.code = text("code");
        out.message = text("message");
        out.hint = text("hint");
        const auto data = r.error.is_object() ? r.error.find("data") : r.error.end();
        error_place(data != r.error.end() ? *data : Json(), out.message, out.at, out.line, out.pointer);
        if (!out.pointer.empty()) t.errors = {{out.pointer, out.message}};
        if (!out.at.empty()) t.place.show(fs::path_from_utf8(editor_.projectDir_), out.at, std::string(), out.line, 0);
    }
    toolform::State& s = state(t.name);
    s.runs.push_back({++s.count, values, r.ok, toolform::cut_text(out.message, 120)});
    if (s.runs.size() > toolform::kMaxRuns) s.runs.erase(s.runs.begin());
}

// ---- The form --------------------------------------------------------------------------------------------------------

bool ToolForms::may_change(Tool& t, const std::string& pointer) {
    if (!by_agent() || !toolform::typed_at(state(t.name).byPerson, pointer)) return true;
    t.note = "The person typed this and has not run it yet: an agent does not change it.";
    editor_.shell_->ui().invalidate();
    return false;
}

bool ToolForms::write(Tool& t, const std::string& pointer, std::optional<Json> value) {
    if (!may_change(t, pointer)) return false;
    toolform::State& s = state(t.name);
    if (value)
        toolform::set_value(t.form, s.values, pointer, std::move(*value));
    else
        toolform::erase_value(t.form, s.values, pointer);
    if (!by_agent()) s.byPerson.insert(pointer);
    std::erase_if(t.errors, [&pointer](const toolform::FieldError& e) {
        return e.pointer == pointer || e.pointer.starts_with(pointer + "/");
    });
    t.claimed.assign(t.errors.size(), false);
    t.note.clear();
    editor_.shell_->ui().invalidate();
    return true;
}

// The messages of the field at `pointer`; `leaf`: of what is inside its value too.
void ToolForms::declare_errors(Tool& t, const std::string& pointer, bool leaf) {
    toolui::Ui& ui = editor_.shell_->ui();
    int told = 0;
    for (std::size_t i = 0; i < t.errors.size() && i < t.claimed.size(); ++i) {
        const toolform::FieldError& e = t.errors[i];
        if (t.claimed[i] || !(e.pointer == pointer || (leaf && e.pointer.starts_with(pointer + "/")))) continue;
        t.claimed[i] = true;
        const std::string key = node_key(pointer) + ":error" + std::to_string(told++);
        ui.open(key, box(toolui::Space::X4));
        toolui::BadgeProps badge;
        badge.text = words("Error", "Error");
        badge.tone = toolui::Tone::Error;
        toolui::badge(ui, "mark", badge);
        t.nodes[pointer + ":error"] = ui.child_id("text");
        sentence(ui, "text", plain((e.pointer == pointer ? std::string() : e.pointer + ": ") + e.message));
        ui.close();
    }
}

void ToolForms::declare_field(Tool& t, const Field& field, const std::string& pointer, bool item,
                              const std::string& title) {
    toolui::Ui& ui = editor_.shell_->ui();
    toolform::State& s = state(t.name);
    const std::string key = node_key(pointer);
    const std::string label = title + (field.required ? " *" : "");
    if (field.kind == Kind::Group) {
        toolui::SectionProps props;
        props.name = plain(label);
        props.tooltip = plain(field.hint);
        t.nodes[pointer] = ui.child_id(key);
        toolui::section(ui, key, props, [&] {
            for (const Field& child : field.children)
                declare_field(t, child, toolform::child_pointer(pointer, child.name), false, child.title);
        });
        declare_errors(t, pointer, false);
        return;
    }
    if (field.kind == Kind::List) {
        declare_list(t, field, pointer, label);
        return;
    }
    if (field.kind == Kind::Variant) {
        declare_variant(t, field, pointer, item, label);
        return;
    }
    const Json* value = at_pointer(s.values, pointer);
    const bool free = !busy(t);
    const toolui::Text why = words("The tool is about to run.", "La herramienta está a punto de ejecutarse.");
    const toolui::Text tip = plain(field.hint);
    const bool differs = value && (!field.fallback || *value != *field.fallback);
    // What an empty field stands for.
    const auto empty = [&]() -> std::optional<Json> {
        if (item) return toolform::new_item(field);
        if (field.required && !field.fallback) return toolform::initial_value(field);
        return std::nullopt;
    };

    toolui::FormRowProps row;
    row.name = plain(label);
    row.changed = differs;
    row.resettable = differs && field.kind != Kind::Constant;
    row.tooltip = tip;
    row.enabled = free;
    row.reason = why;
    std::string error;
    const auto take_error = [&] {
        for (std::size_t i = 0; i < t.errors.size() && i < t.claimed.size(); ++i)
            if (!t.claimed[i] && (t.errors[i].pointer == pointer || t.errors[i].pointer.starts_with(pointer + "/"))) {
                t.claimed[i] = true;
                error = t.errors[i].message;
                return;
            }
    };
    const auto text_box = [&](std::string now, bool password) {
        take_error();
        toolui::TextFieldProps props;
        props.name = plain(title);
        props.value = std::move(now);
        if (field.fallback && !password) props.placeholder = plain(as_text(*field.fallback));
        props.password = password;
        props.maxLength = kMaxTypedBytes;
        props.tooltip = tip;
        props.error = plain(error);
        props.enabled = free;
        props.reason = why;
        props.layout = grow();
        t.nodes[pointer] = ui.child_id("v");
        if (!error.empty()) t.nodes[pointer + ":error"] = t.nodes[pointer];
        return toolui::text_field(ui, "v", props);
    };
    const std::string now = value && value->is_string() ? value->get<std::string>() : std::string();
    const auto take_text = [&](const toolui::TextFieldResult& typed) {
        if (!typed.changed || typed.value == now) return;
        write(t, pointer, typed.value.empty() ? empty() : std::optional<Json>(typed.value));
    };

    const toolui::FormRowResult done = toolui::form_row(ui, key, row, [&] {
        switch (field.kind) {
            case Kind::Text: take_text(text_box(now, false)); break;
            case Kind::Password: {
                const auto held = t.secrets.find(pointer);
                const std::string secret = held == t.secrets.end() ? std::string() : held->second;
                const toolui::TextFieldResult typed = text_box(secret, true);
                if (typed.changed && typed.value != secret && may_change(t, pointer)) {
                    if (typed.value.empty())
                        t.secrets.erase(pointer);
                    else
                        t.secrets[pointer] = typed.value;
                    if (by_agent()) {
                        t.secretsOfAgent.insert(pointer);
                    } else {
                        t.secretsOfAgent.erase(pointer);
                        s.byPerson.insert(pointer);
                    }
                    ui.invalidate();
                }
                break;
            }
            case Kind::Path: {
                ui.row("line", box(toolui::Space::X4).layout);
                const std::string at = ui.child_id("v");
                take_text(text_box(now, false));
                if (const toolui::DropHover over = ui.drop_target(at); over.data && over.data->kind == "asset") {
                    if (free && over.data->data.is_string()) {
                        ui.drop_verdict(toolui::drop_accept());
                        if (over.dropped) write(t, pointer, over.data->data);
                    }
                }
                // The files are listed once somebody is at the list.
                const std::string pickId = ui.child_id("pick");
                t.nodes[pointer + ":pick"] = pickId;
                const toolui::Response on = ui.response(pickId);
                const bool looked =
                    t.openLists.contains(pointer) || on.hovered || on.clicked() || on.setValue || !on.input.empty();
                if (looked) {
                    editor_.projBrowser_.wanted = true;
                    if (fileOptionsOf_ != editor_.projBrowser_.revision) {
                        fileOptionsOf_ = editor_.projBrowser_.revision;
                        fileOptions_.clear();
                        for (const BrowserFile& file : editor_.projBrowser_.listing.files)
                            fileOptions_.push_back({.key = file.path, .name = plain(file.path)});
                    }
                }
                toolui::DropDownProps pick;
                pick.name = words("Pick a file", "Elegir un archivo");
                if (looked) pick.options = fileOptions_;
                pick.revision = looked ? (fileOptionsOf_ << 1) | 1u : 0u;
                pick.tooltip = pick.name;
                pick.enabled = free;
                pick.reason = why;
                pick.layout.width = ui.theme().size(toolui::Size::Control) * 2.0f;
                pick.layout.shrink = 0.0f;
                const toolui::DropDownResult picked = toolui::drop_down(ui, "pick", pick);
                if (picked.open != t.openLists.contains(pointer)) {
                    if (picked.open)
                        t.openLists.insert(pointer);
                    else
                        t.openLists.erase(pointer);
                    ui.invalidate();
                }
                if (picked.changed && !picked.value.empty()) write(t, pointer, Json(picked.value));
                if (!now.empty()) {
                    t.nodes[pointer + ":show"] = ui.child_id("show");
                    if (toolui::button(ui, "show",
                                       icon_button(words("Show the file", "Ver el archivo"), toolui::Icon::Search))
                            .clicked)
                        editor_.show_in_files(now);
                }
                ui.close();
                break;
            }
            case Kind::Entity: {
                take_error();
                ui.row("line", box(toolui::Space::X4).layout);
                const std::string at = ui.child_id("v");
                t.nodes[pointer] = at;
                const bool open = t.openLists.contains(pointer);
                std::vector<toolui::DropOption> one;
                toolui::DropDownProps props;
                props.name = plain(title);
                if (open) {
                    std::uint64_t revision = 0;
                    props.options = entities_.read(editor_.world(), editor_.time_, revision);
                    props.revision = revision | (std::uint64_t(1) << 63);
                } else {
                    if (!now.empty()) {
                        const Entity e = editor_.world().find_by_id(now);
                        one.push_back({.key = now,
                                       .name = plain(e ? editor_.world().info(e).name + " (" + now + ")"
                                                       : now + " (not in the scene)")});
                    }
                    props.options = one;
                }
                props.value = now;
                props.allowNone = true;
                props.tooltip = tip;
                props.enabled = free;
                props.reason = why;
                props.layout = grow();
                const toolui::DropDownResult r = toolui::drop_down(ui, "v", props);
                if (r.open != open) {
                    if (r.open)
                        t.openLists.insert(pointer);
                    else
                        t.openLists.erase(pointer);
                    ui.invalidate();
                }
                if (r.changed) write(t, pointer, r.value.empty() ? empty() : std::optional<Json>(r.value));
                if (const toolui::DropHover over = ui.drop_target(at); over.data && over.data->kind == "entity") {
                    if (free && over.data->data.is_string()) {
                        ui.drop_verdict(toolui::drop_accept());
                        if (over.dropped) write(t, pointer, over.data->data);
                    }
                }
                if (!now.empty()) {
                    t.nodes[pointer + ":show"] = ui.child_id("show");
                    if (toolui::button(
                            ui, "show",
                            icon_button(words("Select the entity", "Seleccionar la entidad"), toolui::Icon::Search))
                            .clicked)
                        editor_.select_id(now);
                }
                ui.close();
                break;
            }
            case Kind::Number:
            case Kind::Integer: {
                take_error();
                const bool whole = field.kind == Kind::Integer;
                const Json* from = value ? value : (field.fallback ? &*field.fallback : nullptr);
                const bool given = from && from->is_number();
                const double number = given ? from->get<double>() : 0.0;
                double typed = number;
                bool changed = false;
                ui.row("n", box(toolui::Space::X2).layout);  // in a row a number gives up width in a narrow panel
                t.nodes[pointer] = ui.child_id("v");
                if (field.min && field.max && *field.max > *field.min && *field.max - *field.min <= kWidestSlider) {
                    toolui::SliderProps props;
                    props.name = plain(title);
                    props.value = number;
                    props.mixed = !given;
                    props.min = *field.min;
                    props.max = *field.max;
                    props.step = field.step;
                    if (whole) props.decimals = 0;
                    props.tooltip = tip;
                    props.enabled = free;
                    props.reason = why;
                    props.layout = grow();
                    props.limitsTyped = false;
                    const toolui::NumberFieldResult r = toolui::slider(ui, "v", props);
                    t.typing = t.typing || r.typing;
                    changed = r.changed;
                    typed = r.value;
                } else {
                    toolui::NumberFieldProps props;
                    props.name = plain(title);
                    props.value = number;
                    props.mixed = !given;
                    if (field.min) props.min = *field.min;
                    if (field.max) props.max = *field.max;
                    props.step = field.step;
                    if (whole) props.decimals = 0;
                    props.tooltip = tip;
                    props.enabled = free;
                    props.reason = why;
                    props.layout = grow();
                    props.limitsTyped = false;
                    const toolui::NumberFieldResult r = toolui::number_field(ui, "v", props);
                    t.typing = t.typing || r.typing;
                    changed = r.changed;
                    typed = r.value;
                }
                ui.close();
                if (changed && (!given || typed != number || !value) && std::isfinite(typed)) {
                    // A whole number goes as one; 2.5 in a field for integers goes as typed, and the check says it.
                    if (whole && std::floor(typed) == typed && std::fabs(typed) < 9e18)
                        write(t, pointer, Json(static_cast<std::int64_t>(typed)));
                    else
                        write(t, pointer, Json(typed));
                }
                break;
            }
            case Kind::Toggle: {
                take_error();
                const Json* from = value ? value : (field.fallback ? &*field.fallback : nullptr);
                toolui::CheckboxProps props;
                props.name = plain(title);
                props.hideName = true;
                props.value = !from || !from->is_boolean() ? toolui::CheckState::Mixed
                              : from->get<bool>()          ? toolui::CheckState::On
                                                           : toolui::CheckState::Off;
                props.tooltip = tip;
                props.enabled = free;
                props.reason = why;
                t.nodes[pointer] = ui.child_id("v");
                const toolui::CheckResult r = toolui::checkbox(ui, "v", props);
                if (r.changed) write(t, pointer, Json(r.checked));
                break;
            }
            case Kind::Choice: {
                take_error();
                std::vector<toolui::DropOption> options;
                options.reserve(field.choices.size());
                const Json* from = value ? value : (field.fallback ? &*field.fallback : nullptr);
                std::string chosen;
                for (std::size_t i = 0; i < field.choices.size(); ++i) {
                    options.push_back({.key = std::to_string(i), .name = plain(as_text(field.choices[i]))});
                    if (from && *from == field.choices[i]) chosen = std::to_string(i);
                }
                toolui::DropDownProps props;
                props.name = plain(title);
                props.options = options;
                props.value = chosen;
                props.allowNone = !field.required && !field.fallback && !item;
                props.tooltip = tip;
                props.enabled = free;
                props.reason = why;
                props.layout = grow();
                t.nodes[pointer] = ui.child_id("v");
                const toolui::DropDownResult r = toolui::drop_down(ui, "v", props);
                if (r.changed && r.value != chosen) {
                    const std::size_t i = std::size_t(std::strtoull(r.value.c_str(), nullptr, 10));
                    if (r.value.empty())
                        write(t, pointer, empty());
                    else if (i < field.choices.size())
                        write(t, pointer, field.choices[i]);
                }
                break;
            }
            case Kind::Constant: {
                take_error();
                t.nodes[pointer] = ui.child_id("v");
                sentence(ui, "v", plain(field.choices.empty() ? std::string() : as_text(field.choices.front())), true);
                break;
            }
            case Kind::Color: {
                take_error();
                const Json* from = value ? value : (field.fallback ? &*field.fallback : nullptr);
                Color color{1.0f, 1.0f, 1.0f, 1.0f};
                if (from && from->is_string()) parse_color(from->get<std::string>(), color);
                if (from && from->is_array()) json_to(*from, color, nullptr);
                toolui::ColorFieldProps props;
                props.name = plain(title);
                props.value = color;
                props.tooltip = tip;
                props.enabled = free;
                props.reason = why;
                props.layout = grow();
                t.nodes[pointer] = ui.child_id("v");
                const toolui::ColorFieldResult r = toolui::color_field(ui, "v", props);
                if (r.changed) {
                    if (field.colorAsList) {
                        write(t, pointer, to_json(r.value));
                    } else {
                        const auto byte = [](float c) {
                            return static_cast<int>(std::lround(std::clamp(c, 0.0f, 1.0f) * 255.0f));
                        };
                        std::string hex =
                            std::format("#{:02X}{:02X}{:02X}", byte(r.value.r), byte(r.value.g), byte(r.value.b));
                        if (byte(r.value.a) != 255) hex += std::format("{:02X}", byte(r.value.a));
                        write(t, pointer, Json(hex));
                    }
                }
                break;
            }
            case Kind::LongText:
            case Kind::Json: {
                take_error();
                const bool json = field.kind == Kind::Json;
                const auto broken = s.broken.find(pointer);
                std::string text = now;
                if (json)
                    text = broken != s.broken.end() ? broken->second
                           : value                  ? value->dump(2, ' ', false, Json::error_handler_t::replace)
                                                    : std::string();
                toolui::TextAreaProps props;
                props.name = plain(title);
                props.value = text;
                if (field.fallback) props.placeholder = plain(as_text(*field.fallback));
                props.maxLength = kMaxTypedBytes;
                props.tooltip = tip;
                props.enabled = free;
                props.reason = why;
                props.layout = grow();
                // As wide as the other fields (an area's own width is its text's), and in a row so it gives some up.
                props.layout.width = ui.theme().size(toolui::Size::Field);
                ui.row("a", box(toolui::Space::X2).layout);
                t.nodes[pointer] = ui.child_id("v");
                const toolui::TextAreaResult r = toolui::text_area(ui, "v", props);
                ui.close();
                if (r.submitted) pressed_ = Request{t.name, by_agent(), 0};
                if (!r.changed || r.value == text) break;
                if (!json) {
                    write(t, pointer, r.value.empty() ? empty() : std::optional<Json>(r.value));
                } else if (r.value.empty()) {
                    if (write(t, pointer, empty())) s.broken.erase(pointer);
                } else {
                    Json parsed = Json::parse(r.value, nullptr, false);
                    if (parsed.is_discarded()) {
                        if (write(t, pointer, std::nullopt)) s.broken[pointer] = r.value;
                    } else if (write(t, pointer, std::move(parsed))) {
                        s.broken.erase(pointer);
                    }
                }
                break;
            }
            case Kind::Group:
            case Kind::List:
            case Kind::Variant: break;  // declared above
        }
    });
    if (done.reset && write(t, pointer, empty())) s.broken.erase(pointer);
    // What the control itself does not show goes under its row.
    const bool shows = field.kind == Kind::Text || field.kind == Kind::Path || field.kind == Kind::Password;
    if (!shows && !error.empty()) {
        t.nodes[pointer + ":error"] = ui.child_id(key + ":error");
        sentence(ui, key + ":error", plain(error));
    } else if (s.broken.contains(pointer)) {
        sentence(ui, key + ":broken", words("This is not JSON yet.", "Esto todavía no es JSON."), true);
    }
}

void ToolForms::declare_variant(Tool& t, const Field& field, const std::string& pointer, bool item,
                                const std::string& title) {
    toolui::Ui& ui = editor_.shell_->ui();
    toolform::State& s = state(t.name);
    if (field.children.empty()) return;
    const Json* value = at_pointer(s.values, pointer);
    const auto held = s.picked.find(pointer);
    const int found = held != s.picked.end() ? held->second : toolform::variant_of(field, value);
    const std::size_t picked = std::min(std::size_t(std::max(found, 0)), field.children.size() - 1);
    const std::string key = node_key(pointer) + ":form";
    toolui::FormRowProps row;
    row.name = plain(title);
    row.tooltip = plain(field.hint);
    toolui::form_row(ui, key, row, [&] {
        std::vector<toolui::DropOption> options;
        for (std::size_t i = 0; i < field.children.size(); ++i) {
            const std::string& name = field.children[i].title;
            options.push_back(
                {.key = std::to_string(i), .name = plain(name.empty() ? "Form " + std::to_string(i + 1) : name)});
        }
        toolui::DropDownProps props;
        props.name = plain(title);
        props.options = options;
        props.value = std::to_string(picked);
        props.tooltip = plain(field.hint);
        props.enabled = !busy(t);
        props.layout = grow();
        t.nodes[pointer + ":form"] = ui.child_id("v");
        const toolui::DropDownResult r = toolui::drop_down(ui, "v", props);
        const std::size_t i = std::size_t(std::strtoull(r.value.c_str(), nullptr, 10));
        if (r.changed && i != picked && i < field.children.size() && may_change(t, pointer)) {
            s.picked[pointer] = int(i);
            const Field& form = field.children[i];
            std::optional<Json> fits = value ? toolform::pruned(form, *value) : std::nullopt;
            if (!fits && (field.required || item)) fits = toolform::new_item(form);
            write(t, pointer, std::move(fits));
        }
    });
    Field form = field.children[picked];
    form.required = field.required;
    if (form.kind == Kind::Group) {
        // The chosen form of a value that must be there starts with what it must hold.
        if (field.required && !at_pointer(s.values, pointer))
            toolform::set_value(t.form, s.values, pointer, toolform::new_item(form));
        ui.open(node_key(pointer), box(toolui::Space::X4));
        for (const Field& child : form.children)
            declare_field(t, child, toolform::child_pointer(pointer, child.name), false, child.title);
        ui.close();
        declare_errors(t, pointer, false);
    } else {
        declare_field(t, form, pointer, item, title);
    }
}

void ToolForms::declare_list(Tool& t, const Field& field, const std::string& pointer, const std::string& title) {
    toolui::Ui& ui = editor_.shell_->ui();
    toolform::State& s = state(t.name);
    const Json* value = at_pointer(s.values, pointer);
    const std::size_t count = value && value->is_array() ? value->size() : 0;
    if (count > toolform::kMaxListRows || field.children.empty()) {
        Field typed = field;
        typed.kind = Kind::Json;
        typed.children.clear();
        declare_field(t, typed, pointer, false, title);
        return;
    }
    const std::string key = node_key(pointer);
    const bool free = !busy(t);
    const toolui::Text why = words("The tool is about to run.", "La herramienta está a punto de ejecutarse.");
    toolui::SectionProps props;
    props.name = plain(title + " (" + std::to_string(count) + ")");
    props.tooltip = plain(field.hint);
    t.nodes[pointer] = ui.child_id(key);
    toolui::section(ui, key, props, [&] {
        const Field& item = field.children.front();
        for (std::size_t i = 0; i < count; ++i) {
            const std::string at = pointer + "/" + std::to_string(i);
            ui.open("r" + std::to_string(i), box(toolui::Space::X4));
            declare_field(t, item, at, true, std::to_string(i + 1));
            ui.row("do", box(toolui::Space::X4).layout);
            const auto offer = [&](const char* id, const char* what, toolui::ButtonProps button, RowChange::Op op) {
                t.nodes[at + what] = ui.child_id(id);
                if (toolui::button(ui, id, button).clicked) changes_.push_back({pointer, i, op, &field});
            };
            offer("up", ":up",
                  icon_button(words("Move up", "Subir"), toolui::Icon::ChevronUp, free && i > 0,
                              free ? words("It is the first one.", "Es la primera.") : why),
                  RowChange::Op::Up);
            offer("down", ":down",
                  icon_button(words("Move down", "Bajar"), toolui::Icon::ChevronDown, free && i + 1 < count,
                              free ? words("It is the last one.", "Es la última.") : why),
                  RowChange::Op::Down);
            offer("remove", ":remove",
                  icon_button(words("Remove", "Quitar"), toolui::Icon::Remove, free && count > field.minItems,
                              free ? words("The list needs as many rows as it has.", "La lista necesita estas filas.")
                                   : why),
                  RowChange::Op::Remove);
            ui.close();
            ui.close();
        }
        toolui::ButtonProps add;
        add.name = words("Add", "Añadir");
        add.icon = toolui::Icon::Add;
        add.enabled = free && count < field.maxItems;
        add.reason = free ? words("The list is full.", "La lista está llena.") : why;
        t.nodes[pointer + ":add"] = ui.child_id("add");
        if (toolui::button(ui, "add", add).clicked) changes_.push_back({pointer, count, RowChange::Op::Add, &field});
    });
    declare_errors(t, pointer, false);
}

void ToolForms::apply(Tool& t, const RowChange& change) {
    toolform::State& s = state(t.name);
    const Json* value = at_pointer(s.values, change.list);
    Json list = value && value->is_array() ? *value : Json::array();
    const std::size_t row = change.row;
    if (change.op == RowChange::Op::Add) {
        list.push_back(toolform::new_item(change.field->children.front()));
        // What the person typed in the other rows stays theirs; the new row is nobody's yet.
        if (!by_agent()) s.byPerson.insert(change.list + "/" + std::to_string(row));
        toolform::set_value(t.form, s.values, change.list, std::move(list));
        t.note.clear();
        return;
    }
    const std::size_t other = change.op == RowChange::Op::Up     ? row - 1
                              : change.op == RowChange::Op::Down ? row + 1
                                                                 : row;
    if (row >= list.size() || other >= list.size()) return;
    // Removing or moving what the person typed is changing it.
    if (!may_change(t, change.list + "/" + std::to_string(row)) ||
        !may_change(t, change.list + "/" + std::to_string(other)))
        return;
    const auto to = [&change, row, other](std::size_t i) -> std::optional<std::size_t> {
        if (change.op == RowChange::Op::Remove) {
            if (i == row) return std::nullopt;
            return i > row ? i - 1 : i;
        }
        return i == row ? other : i == other ? row : i;
    };
    if (change.op == RowChange::Op::Remove)
        list.erase(list.begin() + std::ptrdiff_t(row));
    else
        std::swap(list[row], list[other]);
    toolform::remap_rows(s.byPerson, change.list, to);
    toolform::remap_rows(s.picked, change.list, to);
    toolform::remap_rows(s.broken, change.list, to);
    toolform::remap_rows(t.secrets, change.list, to);
    toolform::remap_rows(t.secretsOfAgent, change.list, to);
    t.openLists.clear();
    t.errors.clear();
    t.claimed.clear();
    if (list.empty() && !change.field->required)
        toolform::erase_value(t.form, s.values, change.list);
    else
        toolform::set_value(t.form, s.values, change.list, std::move(list));
    t.note.clear();
}

void ToolForms::declare_result(Tool& t) {
    toolui::Ui& ui = editor_.shell_->ui();
    if (!t.last) return;
    const Outcome& out = *t.last;
    ui.open("result", box(toolui::Space::X4));
    toolui::BadgeProps mark;
    mark.text = out.ok ? words("Done", "Hecho") : words("Failed", "Falló");
    mark.tone = out.ok ? toolui::Tone::Success : toolui::Tone::Error;
    t.nodes["outcome"] = ui.child_id("mark");
    toolui::badge(ui, "mark", mark);
    if (!out.progress.empty()) {
        std::string lines;
        for (const std::string& line : out.progress) lines += (lines.empty() ? "" : "\n") + line;
        sentence(ui, "progressName", words("Reported while it ran:", "Avisos mientras corría:"), true);
        t.nodes["progress"] = ui.child_id("progress");
        sentence(ui, "progress", plain(lines));
    }
    if (!out.ok) {
        t.nodes["message"] = ui.child_id("message");
        sentence(ui, "message", plain(out.message));
        if (!out.hint.empty()) sentence(ui, "hint", plain(out.hint), true);
        if (!out.pointer.empty()) sentence(ui, "pointer", plain(out.pointer), true);
        if (!out.at.empty()) {
            toolui::LabelProps link;
            link.text = plain(out.line > 0 ? out.at + ":" + std::to_string(out.line) : out.at);
            link.link = true;
            t.nodes["at"] = ui.child_id("at");
            if (toolui::label(ui, "at", link).clicked) editor_.show_in_files(out.at);
            if (t.place.shown) {
                toolui::TextEditorProps code;
                code.name = said("The code of " + out.at, "El código de " + out.at);
                code.readOnly = true;
                code.rows = 6;
                t.nodes["code"] = ui.child_id("code");
                toolui::text_editor(ui, "code", t.place.code, code);
            }
        }
        ui.close();
        return;
    }
    if (formats_.contains(t.name)) {
        sentence(ui, "reading", words("Reading the result...", "Leyendo el resultado..."), true);
        ui.close();
        return;
    }
    // The links: an id of an entity of the scene, a path of a file of the project.
    if (pathsOf_ != editor_.projBrowser_.revision) {
        pathsOf_ = editor_.projBrowser_.revision;
        paths_.clear();
        for (const BrowserFile& file : editor_.projBrowser_.listing.files) paths_.insert(file.path);
    }
    editor_.projBrowser_.wanted = true;
    for (std::size_t i = 0; i < out.shown.rows.size(); ++i) {
        const toolform::Row& row = out.shown.rows[i];
        ui.row("r" + std::to_string(i), box(toolui::Space::X8).layout);
        if (!row.key.empty()) {
            toolui::LabelProps name;
            name.text = plain(row.key);
            name.dim = true;
            toolui::label(ui, "k", name);
        }
        const bool entity = !row.name.empty() && bool(editor_.world().find_by_id(row.name));
        const bool file = !row.name.empty() && paths_.contains(row.name);
        toolui::LabelProps text;
        text.text = plain(row.text);
        text.wrap = true;
        text.link = entity || file;
        text.selectable = !text.link;
        text.layout = grow();
        t.nodes["result:" + std::to_string(i)] = ui.child_id("v");
        if (toolui::label(ui, "v", text).clicked && text.link) {
            if (entity)
                editor_.select_id(row.name);
            else
                editor_.show_in_files(row.name);
        }
        ui.close();
    }
    if (out.shown.more > 0)
        sentence(ui, "more",
                 said(std::to_string(out.shown.more) + " more values: Copy has them.",
                      std::to_string(out.shown.more) + " valores más: Copiar los tiene."),
                 true);
    if (out.shown.cut)
        sentence(ui, "cut",
                 words("The result is larger than 5 MB: the copy is cut there.",
                       "El resultado pasa de 5 MB: la copia se corta ahí."));
    if (!out.shown.copy.empty()) {
        toolui::ButtonProps copy;
        copy.name = words("Copy the result", "Copiar el resultado");
        copy.icon = toolui::Icon::Copy;
        t.nodes["copy"] = ui.child_id("copy");
        if (toolui::button(ui, "copy", copy).clicked) ui.clipboard().set(out.shown.copy);
    }
    ui.close();
}

void ToolForms::declare_runs(Tool& t) {
    toolui::Ui& ui = editor_.shell_->ui();
    toolform::State& s = state(t.name);
    if (s.runs.empty()) return;
    toolui::SectionProps props;
    props.name = words("Last runs", "Últimas ejecuciones");
    props.defaultOpen = false;
    t.nodes["runs"] = ui.child_id("runs");
    toolui::section(ui, "runs", props, [&] {
        for (auto run = s.runs.rbegin(); run != s.runs.rend(); ++run) {
            const std::string number = std::to_string(run->number);
            ui.row("n" + number, box(toolui::Space::X8).layout);
            toolui::LabelProps says;
            says.text = plain("#" + number + (run->ok ? "  ok  " : "  error  ") +
                              (run->ok ? toolform::cut_text(as_text(run->values), 120) : run->summary));
            says.layout = grow();
            t.nodes["run:" + number + ":says"] = ui.child_id("says");
            toolui::label(ui, "says", says);
            toolui::ButtonProps again = icon_button(words("Fill the form with it", "Rellenar el formulario con ella"),
                                                    toolui::Icon::Undo, !busy(t));
            t.nodes["run:" + number] = ui.child_id("again");
            if (toolui::button(ui, "again", again).clicked && may_change(t, std::string())) {
                s.values = toolform::pruned(t.form, run->values).value_or(Json::object());
                s.broken.clear();
                s.picked.clear();
                t.errors.clear();
                if (!by_agent() && s.values.is_object())
                    for (const auto& [key, value] : s.values.items())
                        s.byPerson.insert(toolform::child_pointer(std::string(), key));
                ui.invalidate();
            }
            ui.close();
        }
    });
}

void ToolForms::declare(const std::string& name) {
    const auto found = tools_.find(name);
    if (found == tools_.end()) return;
    Tool& t = found->second;
    toolui::Ui& ui = editor_.shell_->ui();
    t.nodes.clear();
    t.claimed.assign(t.errors.size(), false);
    changes_.clear();
    if (t.loaded && verified()) {
        const auto file = files_.files.find(t.file);
        if (file != files_.files.end() && editor_.file_needs_allow("tool:" + t.file, t.asks, file->second.key) &&
            editor_.declare_file_allow_bar(ui, t.file, t.asks)) {
            editor_.windowAllowances_[editor_.projectDir_].keys["tool:" + t.file] = file->second.key;
            ui.invalidate();
        }
    }
    if (t.there && !t.loaded) {
        toolui::NodeDesc bar = box(toolui::Space::X8);
        bar.layout.paddingX = bar.layout.paddingY = toolui::Space::X8;
        ui.open("trust", bar);
        sentence(ui, "says", plain(t.reason));
        toolui::ButtonProps open;
        open.name = words("Review and trust...", "Revisar y confiar...");
        open.icon = toolui::Icon::Lock;
        t.nodes["trust"] = ui.child_id("open");
        // The person's own press: an agent does not ask for trust on its own behalf.
        if (toolui::button(ui, "open", open).clicked && !by_agent()) {
            editor_.open_settings("trust");
            editor_.trust_check_start(Editor::TrustCheck::Menu);
        }
        ui.close();
    }
    toolui::NodeDesc body = box(toolui::Space::X8);
    body.layout.grow = 1.0f;
    body.layout.minHeight = 0.0f;
    body.layout.scroll = toolui::ScrollAxis::Y;
    body.layout.paddingX = body.layout.paddingY = toolui::Space::X8;
    body.input.keepsKeyboard = true;
    body.input.shortcutScope = true;
    body.input.focus = true;  // where a press beside the fields puts the keyboard: Mod+Enter still runs
    body.role = toolui::Role::Group;
    body.name = words("Form", "Formulario");
    t.nodes["form"] = ui.child_id("form");
    t.typing = false;
    ui.open("form", body);
    if (!t.there) {
        t.nodes["missing"] = ui.child_id("missing");
        sentence(ui, "missing",
                 files_.windows.contains(t.name)
                     ? said("tools/windows/" + t.name + ".js is the window of this tool: open that one.",
                            "tools/windows/" + t.name + ".js es la ventana de esta herramienta: abre esa.")
                     : said(t.file + " is not there. The panel comes back with the tool.",
                            "No está " + t.file + ". El panel vuelve con la herramienta."));
        ui.close();
        return;
    }
    if (!t.summary.empty() || !t.description.empty()) {
        ui.row("head", box(toolui::Space::X4).layout);
        toolui::LabelProps summary;
        summary.text = plain(t.summary);
        summary.wrap = true;
        summary.layout = grow();
        t.nodes["summary"] = ui.child_id("summary");
        toolui::label(ui, "summary", summary);
        if (!t.description.empty()) {
            t.nodes["about"] = ui.child_id("about");
            if (toolui::button(ui, "about",
                               icon_button(words("About this tool", "Sobre esta herramienta"), toolui::Icon::Help))
                    .clicked) {
                t.describing = !t.describing;
                ui.invalidate();
            }
        }
        ui.close();
        if (t.describing) sentence(ui, "description", plain(t.description), true);
    }
    if (t.loaded) {
        if (t.form.kind == Kind::Json) {
            declare_field(t, t.form, std::string(), false, "Arguments");
        } else {
            for (const Field& child : t.form.children)
                declare_field(t, child, toolform::child_pointer(std::string(), child.name), false, child.title);
        }
    }
    toolui::ButtonProps go;
    go.name = words("Run", "Ejecutar");
    go.icon = toolui::Icon::Play;
    go.shortcut = toolui::Shortcut{toolui::UiKey::Enter, true};
    go.enabled = t.loaded && !busy(t);
    go.reason = !t.loaded ? plain(t.reason) : words("It is about to run.", "Está a punto de ejecutarse.");
    t.nodes["run"] = ui.child_id("run");
    if (toolui::button(ui, "run", go).clicked) {
        // A number still being typed is written when the keyboard leaves it, which the next build sees.
        if (t.typing) ui.set_focus(t.nodes["form"]);
        pressed_ = Request{t.name, by_agent(), t.typing ? 1 : 0};
    }
    if (busy(t)) {
        t.nodes["running"] = ui.child_id("running");
        sentence(ui, "running", words("Running...", "Ejecutando..."));
        toolui::ButtonProps stop;
        stop.name = words("Stop", "Parar");
        stop.icon = toolui::Icon::Stop;
        t.nodes["stop"] = ui.child_id("stop");
        if (toolui::button(ui, "stop", stop).clicked) {
            request_.reset();
            t.note = "Stopped before it started.";
            ui.invalidate();
        }
    }
    if (!t.note.empty()) {
        t.nodes["note"] = ui.child_id("note");
        sentence(ui, "note", plain(t.note));
    }
    // What no field said.
    for (std::size_t i = 0; i < t.errors.size() && i < t.claimed.size(); ++i)
        if (!t.claimed[i]) {
            const std::string key = "error" + std::to_string(i);
            t.nodes[t.errors[i].pointer + ":error"] = ui.child_id(key);
            sentence(ui, key,
                     plain((t.errors[i].pointer.empty() ? "" : t.errors[i].pointer + ": ") + t.errors[i].message));
        }
    declare_result(t);
    declare_runs(t);
    ui.close();
    // Lists change once every field has written what it held.
    for (const RowChange& change : changes_) apply(t, change);
    if (!changes_.empty()) ui.invalidate();
    changes_.clear();
}

}  // namespace fa::editor
