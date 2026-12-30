#include "fa/editor/agent_ui.h"

#include <algorithm>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <optional>

#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/toolui/registry.h"

namespace fa::editor {

namespace {

constexpr std::size_t kMaxTyped = 4096;  // bytes of one editor.ui.type
constexpr int kDefaultLimit = 100, kMaxLimit = 500;
constexpr double kDefaultWaitMs = 5000.0, kMaxWaitMs = 60000.0;
constexpr int kMaxPictureSide = 2560;
// Frames a step is given before it is an error: deterministic counts, far above what a window needs.
constexpr int kFindFrames = 4, kScrollFrames = 8, kFocusFrames = 6, kDrainFrames = 120, kCaptureFrames = 6;

std::string text_of(const Json& args, const char* key) {
    const auto it = args.find(key);
    return it != args.end() && it->is_string() ? it->get<std::string>() : std::string();
}

bool flag_of(const Json& args, const char* key) {
    const auto it = args.find(key);
    return it != args.end() && it->is_boolean() && it->get<bool>();
}

double number_of(const Json& args, const char* key, double fallback, double low, double high) {
    const auto it = args.find(key);
    if (it == args.end() || !it->is_number()) return fallback;
    const double v = it->get<double>();
    return std::isfinite(v) ? std::clamp(v, low, high) : fallback;
}

std::string lower(std::string_view s) {
    std::string out(s);
    for (char& c : out)
        if (c >= 'A' && c <= 'Z') c = char(c - 'A' + 'a');
    return out;
}

// The second part of a node's id: "toolbar" of "editor/toolbar/panels". In the dock, the panel: "hierarchy" of
// "editor/dock/panel/hierarchy/...".
std::string_view node_panel(std::string_view id) {
    constexpr std::string_view kDocked = "editor/dock/panel/";
    if (id.starts_with(kDocked)) {
        const std::string_view rest = id.substr(kDocked.size());
        return rest.substr(0, rest.find_first_of("/@"));  // "@...": which file of a panel of files
    }
    const std::size_t a = id.find('/');
    if (a == std::string_view::npos) return id;
    const std::size_t b = id.find('/', a + 1);
    return id.substr(a + 1, b == std::string_view::npos ? std::string_view::npos : b - a - 1);
}

Json rect_json(const Rect& r) {
    auto whole = [](float v) { return std::isfinite(v) ? int(std::lround(std::clamp(v, -1.0e9f, 1.0e9f))) : 0; };
    return Json::array({whole(r.x), whole(r.y), whole(r.w), whole(r.h)});
}

Vec2 centre(const Rect& r) { return {std::floor(r.x + r.w * 0.5f), std::floor(r.y + r.h * 0.5f)}; }

// The valid UTF-8 `s` as code points.
std::u32string code_points(std::string_view s) {
    std::u32string out;
    for (std::size_t i = 0; i < s.size();) {
        const auto c = static_cast<unsigned char>(s[i]);
        const int more = c < 0x80 ? 0 : c < 0xE0 ? 1 : c < 0xF0 ? 2 : 3;
        char32_t v = more == 0 ? c : char32_t(c & (0x3F >> more));
        for (int k = 1; k <= more && i + k < s.size(); ++k)
            v = (v << 6) | char32_t(static_cast<unsigned char>(s[i + k]) & 0x3F);
        out += v;
        i += std::size_t(more) + 1;
    }
    return out;
}

// The part of `src` inside `area`, averaged down to `scale` pixels of the source per pixel.
Image shrink(const Image& src, const Rect& area, float scale) {
    const int x0 = std::clamp(int(std::floor(area.x)), 0, src.width);
    const int y0 = std::clamp(int(std::floor(area.y)), 0, src.height);
    const int x1 = std::clamp(int(std::ceil(area.x + area.w)), x0, src.width);
    const int y1 = std::clamp(int(std::ceil(area.y + area.h)), y0, src.height);
    Image out;
    if (x1 <= x0 || y1 <= y0) return out;
    float by = std::max(1.0f, scale);
    by = std::max(by, float(std::max(x1 - x0, y1 - y0)) / float(kMaxPictureSide));
    out.width = std::max(1, int(std::lround(float(x1 - x0) / by)));
    out.height = std::max(1, int(std::lround(float(y1 - y0) / by)));
    out.rgba.resize(std::size_t(out.width) * std::size_t(out.height) * 4);
    for (int y = 0; y < out.height; ++y) {
        const int top = std::min(y1 - 1, y0 + int(float(y) * by));
        const int bottom = std::clamp(y0 + int(std::ceil(float(y + 1) * by)), top + 1, y1);
        for (int x = 0; x < out.width; ++x) {
            const int left = std::min(x1 - 1, x0 + int(float(x) * by));
            const int right = std::clamp(x0 + int(std::ceil(float(x + 1) * by)), left + 1, x1);
            unsigned sum[4] = {0, 0, 0, 0};
            for (int sy = top; sy < bottom; ++sy)
                for (int sx = left; sx < right; ++sx)
                    for (int c = 0; c < 4; ++c)
                        sum[c] += src.rgba[(std::size_t(sy) * std::size_t(src.width) + std::size_t(sx)) * 4 + c];
            const unsigned n = unsigned((bottom - top) * (right - left));
            for (int c = 0; c < 4; ++c)
                out.rgba[(std::size_t(y) * std::size_t(out.width) + std::size_t(x)) * 4 + c] = std::uint8_t(sum[c] / n);
        }
    }
    return out;
}

void paint_over(Image& img, const Rect& r) {
    const int x0 = std::clamp(int(std::floor(r.x)), 0, img.width);
    const int y0 = std::clamp(int(std::floor(r.y)), 0, img.height);
    const int x1 = std::clamp(int(std::ceil(r.x + r.w)), x0, img.width);
    const int y1 = std::clamp(int(std::ceil(r.y + r.h)), y0, img.height);
    for (int y = y0; y < y1; ++y)
        for (int x = x0; x < x1; ++x) {
            const std::size_t at = (std::size_t(y) * std::size_t(img.width) + std::size_t(x)) * 4;
            img.rgba[at] = img.rgba[at + 1] = img.rgba[at + 2] = 64;
            img.rgba[at + 3] = 255;
        }
}

// The beginning of a field's text, never half a character, and always UTF-8 (a file may have filled the field).
std::string shown_text(const std::string& text) {
    std::size_t end = std::min(text.size(), kMaxTyped);
    while (end < text.size() && end > 0 && (static_cast<unsigned char>(text[end]) & 0xC0) == 0x80) --end;
    return valid_utf8(text.substr(0, end));
}

// Fields whose Enter hands what they hold to an assistant.
bool sends_a_message(std::string_view name) {
    return name == "ai:input" || name == "ask:field" || name.starts_with("editor/status/ask");
}

// The same of a node of the toolkit, which such a name may stand for.
bool sends_from(const std::map<std::string, std::string>& aliases, std::string_view node) {
    for (const auto& [legacy, id] : aliases)
        if (id == node && sends_a_message(legacy)) return true;
    return sends_a_message(node);
}

bool pressable(toolui::Role role) {
    using enum toolui::Role;
    return role == Button || role == MenuItem || role == Link || role == Canvas;
}

// What the window knows of the node at this moment, over what its name says.
AgentAccess as_it_stands(AgentAccess access, const AgentHost& host, std::string_view id) {
    if (host.node_replaces(id)) {
        access.classified = true;
        access.person = "as it stands it writes over a file";
    }
    return access;
}

AgentAccess node_access(const AgentHost& host, const toolui::Node& node, std::string_view alias) {
    const bool danger = node.decor.skin == toolui::Skin::Danger;
    // What a control of the project declares (tools/inspector): a press of it runs the project's code, held to the
    // control's capabilities and the caller's at once, as in a window. The Inspector's own editors that it places are
    // not from its data, and keep the rule of their name.
    if (!danger && node.fromData && node.id.find("/panel/inspector/") != std::string_view::npos &&
        node.id.find("/ctl-") != std::string_view::npos)
        return {true, nullptr, Capability::Read};
    return as_it_stands(agent_node_access(node.id, alias, pressable(node.role), danger), host, node.id);
}

// A node, or an item a node shows, by its id.
AgentAccess id_access(const AgentHost& host, const toolui::Ui& ui, const std::string& id, std::string_view alias) {
    if (const toolui::Node* node = ui.find(id)) return node_access(host, *node, alias);
    const Json item = toolui::registry_find(ui, id);
    const std::string role = item.is_object() ? text_of(item, "role") : std::string();
    return as_it_stands(agent_node_access(id, alias, role == "button" || role == "menuItem" || role == "link", false),
                        host, id);
}

bool is_png(const std::filesystem::path& path) {
    std::ifstream in(path, std::ios::binary);
    char head[8] = {};
    constexpr char kSignature[8] = {'\x89', 'P', 'N', 'G', '\r', '\n', '\x1a', '\n'};
    return in.read(head, sizeof head) && std::equal(std::begin(head), std::end(head), std::begin(kSignature));
}

// A panel's widget by its name and by what it does at this moment.
AgentAccess widget_access(const std::string& name, const PanelWidget& widget) {
    AgentAccess access = agent_access(name);
    if (widget.replaces) {
        access.classified = true;
        access.person = "as it stands it writes over a file";
    }
    return access;
}

}  // namespace

struct AgentUi::Job {
    enum class Kind { List, Press, Type, Set, Wait, Screenshot };
    Kind kind = Kind::List;
    std::string command;
    Json args;
    Reply reply;
    bool done = false;
    std::uint64_t born = 0, seen = 0;  // the host's frame when it was launched, and when it was last worked on
    int stage = 0;
    int tries = 0;  // frames given to the step in course
    int looks = 0;  // and to finding the widget at all
    int clicks = 0, times = 1;
    bool secondary = false;
    Vec2 at{};
    std::u32string chars;
    double deadline = 0.0, timeout = 0.0;  // seconds
    std::string path;                      // of the picture, resolved while the caller's set was in force
    CapabilitySet caps;                    // the caller's
    std::string run;                       // and its run, for the folder locks
    std::function<bool()> cancelled;
    bool down = false;       // the pointer was pressed and not yet released
    bool draining = false;   // that press was cancelled: the window is still taking that in, under the caller's set
    std::size_t typed = 0;   // characters of `chars` already fed
    bool cleared = false;    // the field was emptied
    bool modifier = false;   // the key that makes the click type into a slider is held (AgentHost::type_modifier)
    std::string dialogThen;  // the dialog open when the field was given the keyboard
};

struct AgentUi::Target {
    std::string name;                     // what it was found by
    std::string nodeId;                   // a node of the toolkit (or an item of one); "" for a panel's widget
    const PanelWidget* widget = nullptr;  // else the panel's widget
};

AgentUi::AgentUi(AgentHost& host) : host_(host) {}
AgentUi::~AgentUi() = default;

void AgentUi::accept(bool on) {
    accepting_ = on;
    if (on) pending_.reset();
}

bool AgentUi::pending() const { return pending_ != nullptr; }

bool AgentUi::listening() const { return pending_ || !actions_.empty() || !others_.empty(); }

bool AgentUi::wants_frame() const {
    return !actions_.empty() ||
           std::any_of(others_.begin(), others_.end(), [](const auto& j) { return j->kind != Job::Kind::Wait; });
}

std::optional<double> AgentUi::next_deadline() const {
    std::optional<double> out;
    for (const auto& job : others_)
        if (job->kind == Job::Kind::Wait && (!out || job->deadline < *out)) out = job->deadline;
    return out;
}

Json AgentUi::invoke(const std::string& command, const Json& args) {
    if (!accepting_)
        throw CommandError("unavailable",
                           command + " answers after the editor's next frames: it cannot be called here.",
                           "Call it from an AI chat of the editor, or from an MCP client attached to one.");
    auto job = std::make_unique<Job>();
    job->command = command;
    job->args = args;
    const std::string what = command.substr(command.rfind('.') + 1);
    auto bad = [&](const std::string& message, const std::string& hint) {
        return CommandError("invalid_argument", command + ": " + message, hint);
    };
    auto need_id = [&] {
        if (text_of(args, "id").empty()) throw bad("\"id\" is missing", "editor.ui.list gives the ids.");
    };
    if (what == "list") {
        job->kind = Job::Kind::List;
        const std::string cursor = text_of(args, "cursor");
        if (cursor.size() > 9 || cursor.find_first_not_of("0123456789") != std::string::npos)
            throw bad("\"cursor\" is not one a list gave", "Pass the \"nextCursor\" of the answer before, as it is.");
    } else if (what == "press") {
        job->kind = Job::Kind::Press;
        need_id();
        job->secondary = text_of(args, "button") == "menu";
        job->times = int(number_of(args, "times", 1.0, 1.0, 2.0));
    } else if (what == "type") {
        job->kind = Job::Kind::Type;
        need_id();
        const std::string text = text_of(args, "text");
        if (text.empty() && !flag_of(args, "clear"))
            throw bad("there is nothing to type", "Give \"text\", or \"clear\": true to empty the field.");
        if (text.size() > kMaxTyped)
            throw bad("the text is over " + std::to_string(kMaxTyped) + " bytes", "Type it a part at a time.");
        if (!is_valid_utf8(text)) throw bad("the text is not UTF-8", "Send it as UTF-8.");
        job->chars = code_points(text);
        for (const char32_t c : job->chars)
            if ((c < 32 && c != U'\n') || c == 127)
                throw bad("the text holds a control character", "Only \"\\n\" (the Enter key) is taken.");
    } else if (what == "set") {
        job->kind = Job::Kind::Set;
        need_id();
        if (!args.contains("value")) throw bad("\"value\" is missing", "editor.ui.list shows what each one holds.");
    } else if (what == "wait") {
        job->kind = Job::Kind::Wait;
        const bool forDialog = args.contains("dialog");
        if (forDialog == !text_of(args, "id").empty())
            throw bad("give either \"id\" or \"dialog\"", "editor.ui.wait {\"id\": \"...\"} or {\"dialog\": false}.");
        if (text_of(args, "state") == "value" && !args.contains("value"))
            throw bad("\"state\": \"value\" needs \"value\"", "Give the value to wait for.");
        job->timeout = number_of(args, "timeoutMs", kDefaultWaitMs, 0.0, kMaxWaitMs) / 1000.0;
    } else {
        job->kind = Job::Kind::Screenshot;
        if (!text_of(args, "panel").empty() && !text_of(args, "id").empty())
            throw bad("give \"panel\" or \"id\", not both", "Without either the whole window is taken.");
        if (const std::string path = text_of(args, "path"); !path.empty()) {
            if (!lower(path).ends_with(".png")) throw bad("\"path\" must end in .png", "A PNG picture is written.");
            (void)resolve_caller_write_path(path, command);  // writeProject
            // Inside the project whatever else the caller may write.
            const auto resolved = fs::resolve_for_write(path, fs::WriteRoot::Project, false);
            if (!resolved) throw bad(resolved.error().message, resolved.error().hint);
            std::error_code ec;
            if (std::filesystem::exists(*resolved, ec) && !is_png(*resolved))
                throw bad("\"path\" names a file that is not a PNG picture", "Give a name that is free.");
            job->path = fs::path_to_utf8(*resolved);
            if (const std::string held = host_.locked_for(host_.calling_run(), job->path); !held.empty())
                throw CommandError("folder_locked", command + ": " + held, "Write it in another folder.");
        }
    }
    job->caps = caller_capabilities();
    job->run = host_.calling_run();
    pending_ = std::move(job);
    return nullptr;
}

void AgentUi::launch(Reply reply, double now, std::function<bool()> cancelled) {
    if (!pending_) return;
    std::unique_ptr<Job> job = std::move(pending_);
    job->reply = std::move(reply);
    job->cancelled = std::move(cancelled);
    job->born = job->seen = host_.frame();
    job->deadline = now + job->timeout;
    const bool acts = job->kind == Job::Kind::Press || job->kind == Job::Kind::Type || job->kind == Job::Kind::Set;
    if (acts)
        actions_.push_back(std::move(job));
    else
        others_.push_back(std::move(job));
}

std::optional<CapabilitySet> AgentUi::acting_capabilities() const {
    if (actions_.empty()) return std::nullopt;
    const Job& job = *actions_.front();
    if (!job.draining && (job.done || job.stage == 0)) return std::nullopt;
    return job.caps;
}

std::string AgentUi::acting_run() const { return acting_capabilities() ? actions_.front()->run : std::string(); }

// A press left half done is cancelled: letting the button go over the widget would be the click.
void AgentUi::release(Job& job) {
    if (std::exchange(job.modifier, false)) host_.type_modifier(false);
    if (!job.down) return;
    job.down = false;
    job.draining = true;
    job.tries = 0;
    CommandCapabilityScope held(job.caps);
    host_.pointer(AgentPointer::Cancel, job.at, job.secondary);
}

void AgentUi::reap() {
    auto give_up = [&](Job& job) {
        if (job.done || !job.cancelled || !job.cancelled()) return;
        release(job);  // what was pressed is let go, unclicked
        fail(job, "cancelled", job.command + ": the call was given up: nothing more of it was done", "");
    };
    for (const auto& job : actions_) give_up(*job);
    for (const auto& job : others_) give_up(*job);
    const auto answered = [](const std::unique_ptr<Job>& job) { return job->done && !job->draining; };
    std::erase_if(actions_, answered);
    std::erase_if(others_, answered);
}

void AgentUi::step(double now) {
    reap();
    const std::uint64_t frame = host_.frame();
    for (std::size_t i = 0; i < others_.size();) {
        Job& job = *others_[i];
        if (frame > job.seen) {
            job.seen = frame;
            advance(job, now);
        }
        if (job.done)
            others_.erase(others_.begin() + std::ptrdiff_t(i));
        else
            ++i;
    }
    if (!actions_.empty()) {
        Job& job = *actions_.front();
        if (frame > job.seen) {
            job.seen = frame;
            if (job.draining) {
                if (host_.input_drained() || ++job.tries >= kDrainFrames) job.draining = false;
            } else {
                CommandCapabilityScope held(job.caps);  // what an input does at once is held to the caller's set
                advance(job, now);
            }
        }
        if (job.done) release(job);
        if (job.done && !job.draining) actions_.pop_front();
    }
}

void AgentUi::abort(const std::string& why) {
    auto answer = [&](Job& job) {
        release(job);
        if (!job.done) fail(job, "unavailable", job.command + " did not finish: " + why, "Repeat the call.");
    };
    for (auto& job : actions_) answer(*job);
    for (auto& job : others_) answer(*job);
    if (!actions_.empty()) host_.scroll_to("");
    actions_.clear();
    others_.clear();
}

void AgentUi::finish(Job& job, Json result) {
    job.done = true;
    CommandResult r;
    r.ok = true;
    r.result = std::move(result);
    if (job.reply) job.reply(std::move(r));
}

void AgentUi::fail(Job& job, const std::string& code, const std::string& message, const std::string& hint) {
    job.done = true;
    if (job.kind == Job::Kind::Press || job.kind == Job::Kind::Type || job.kind == Job::Kind::Set) host_.scroll_to("");
    CommandResult r;
    r.ok = false;
    r.error = Json::object({{"code", code}, {"message", message}, {"hint", hint}});
    if (job.reply) job.reply(std::move(r));
}

std::optional<AgentUi::Target> AgentUi::resolve(const std::string& id) const {
    toolui::Ui* ui = host_.window_ui();
    // The Inspector's row was listed by its own id while it was off the screen: now that it has a control, that is it.
    if (const toolui::Node* row = ui ? ui->find(id) : nullptr; row && row->kind == "formRow") {
        const std::span<const toolui::Node> nodes = ui->nodes();
        if (const toolui::Node* control = ui->find(id + "/control"))
            for (auto i = std::size_t(control - nodes.data()) + 1; i < nodes.size() && nodes[i].depth > control->depth;
                 ++i)
                if (nodes[i].input.focus || nodes[i].input.text) return Target{id, std::string(nodes[i].id), nullptr};
    }
    if (ui && (ui->find(id) || !toolui::registry_find(*ui, id).is_null())) return Target{id, id, nullptr};
    const auto& aliases = host_.node_aliases();
    if (const auto alias = aliases.find(id); ui && alias != aliases.end() && ui->find(alias->second))
        return Target{id, alias->second, nullptr};
    const auto& widgets = host_.panel_widgets();
    if (const auto it = widgets.find(id); it != widgets.end() && it->second.frame == host_.frame())
        return Target{id, {}, &it->second};
    return std::nullopt;
}

namespace {

std::vector<std::string> known_names(const AgentHost& host, toolui::Ui* ui) {
    std::vector<std::string> out;
    if (ui)
        for (const toolui::Node& node : ui->nodes())
            if (node.role != toolui::Role::None) out.emplace_back(node.id);
    for (const auto& [name, widget] : host.panel_widgets())
        if (widget.frame == host.frame()) out.push_back(name);
    if (ui)  // a ported panel's widgets also answer to the names they were recorded under
        for (const auto& [legacy, node] : host.node_aliases())
            if (ui->find(node)) out.push_back(legacy);
    return out;
}

std::string not_there_hint(const AgentHost& host, toolui::Ui* ui, const std::string& id) {
    const std::vector<std::string> names = known_names(host, ui);
    return did_you_mean(id.substr(0, 256), names) +
           " editor.ui.list shows what is on screen: a closed panel or a folded section has nothing in it, open it "
           "first (the \"toolbar:panels\" button).";
}

}  // namespace

Json AgentUi::dialog() const {
    if (const std::string title = host_.modal(); !title.empty()) return Json::object({{"name", title}});
    const toolui::Ui* ui = host_.window_ui();
    return ui ? toolui::registry_dialog(*ui) : Json(nullptr);
}

Json AgentUi::list(const Json& args, const CapabilitySet& caps) const {
    toolui::Ui* ui = host_.window_ui();
    const std::string panel = text_of(args, "panel"), role = text_of(args, "role"), id = text_of(args, "id");
    const std::string name = lower(text_of(args, "name"));
    const auto& widgets = host_.panel_widgets();
    std::map<std::string_view, std::string_view> aliasOf;  // node id -> the legacy name of it
    for (const auto& [legacy, node] : host_.node_aliases()) aliasOf.emplace(node, legacy);

    struct Row {
        const toolui::Node* node = nullptr;
        std::string item;  // of a node that shows things that are not nodes
        const std::pair<const std::string, PanelWidget>* widget = nullptr;
    };
    std::vector<Row> rows;
    auto wanted = [&](std::string_view itsPanel, std::string_view itsRole, std::string_view itsName,
                      std::string_view itsId, std::string_view itsAlias) {
        if (!panel.empty() && itsPanel != panel) return false;
        if (!role.empty() && itsRole != role) return false;
        if (!id.empty() && itsId != id && itsAlias != id) return false;
        return name.empty() || lower(itsName).find(name) != std::string::npos ||
               lower(itsAlias).find(name) != std::string::npos;
    };
    // Words said early (a menu entry, a sentence put together) keep no Text: their English is looked up in the
    // tables, once a call. Never for what may be a person's own data (a field, a row).
    std::map<std::string, std::string, std::less<>> englishKnown;
    const auto english_of_name = [&](const toolui::Node& node) -> const std::string& {
        static const std::string none;
        using Role = toolui::Role;
        const bool words = node.role == Role::Button || node.role == Role::Menu || node.role == Role::MenuItem ||
                           node.role == Role::Text || node.role == Role::Tab || node.role == Role::Checkbox;
        if (!node.saidName.empty() || !words || ui->strings().language() == "en") return none;
        auto found = englishKnown.find(node.name);
        if (found == englishKnown.end())
            found = englishKnown.emplace(node.name, ui->strings().english_of_shown(node.name)).first;
        return found->second;
    };
    std::vector<toolui::NodeItem> items;
    if (ui) {
        for (const toolui::Node& node : ui->nodes()) {
            if (node.role == toolui::Role::None || node.parent == toolui::kNoNode) continue;  // the window's root
            const toolui::Node& parent = ui->node(node.parent);  // a control's own label is not a second entry
            if (node.role == toolui::Role::Text && parent.role != toolui::Role::None && parent.name == node.name)
                continue;
            const auto alias = aliasOf.find(node.id);
            const std::string_view old = alias == aliasOf.end() ? std::string_view() : alias->second;
            // Found by the name on screen or by the English one, which is the one listed.
            if (wanted(node_panel(node.id), toolui::node_role_name(node.role), node.name, node.id, old) ||
                (!node.saidName.empty() && wanted(node_panel(node.id), toolui::node_role_name(node.role),
                                                  ui->strings().resolve_english(node.saidName), node.id, old)) ||
                (!name.empty() && !english_of_name(node).empty() &&
                 wanted(node_panel(node.id), toolui::node_role_name(node.role), english_of_name(node), node.id, old)))
                rows.push_back({&node, {}, nullptr});
            const toolui::NodeItems* held = node.visible() ? ui->items(node.id) : nullptr;
            if (!held) continue;
            items.clear();
            held->items(items);
            for (const toolui::NodeItem& item : items) {
                const Rect &r = item.rect, &n = node.rect, &c = node.clip;
                const bool seen = r.x < std::min(n.x + n.w, c.x + c.w) && r.x + r.w > std::max(n.x, c.x) &&
                                  r.y < std::min(n.y + n.h, c.y + c.h) && r.y + r.h > std::max(n.y, c.y);
                if (seen && wanted(node_panel(node.id), toolui::node_role_name(item.role), item.name, item.id, {}))
                    rows.push_back({nullptr, item.id, nullptr});
            }
        }
    }
    const std::size_t nodes = rows.size();
    for (const auto& entry : widgets) {
        const auto& [legacy, widget] = entry;
        if (widget.frame != host_.frame() || host_.node_aliases().count(legacy)) continue;
        if (wanted(widget.panel, "legacy", legacy, legacy, {})) rows.push_back({nullptr, {}, &entry});
    }
    // The panels' widgets as they are read: by panel, then top to bottom and left to right.
    std::sort(rows.begin() + std::ptrdiff_t(nodes), rows.end(), [](const Row& a, const Row& b) {
        const PanelWidget &x = a.widget->second, &y = b.widget->second;
        if (x.panel != y.panel) return x.panel < y.panel;
        if (x.rect.y != y.rect.y) return x.rect.y < y.rect.y;
        if (x.rect.x != y.rect.x) return x.rect.x < y.rect.x;
        return a.widget->first < b.widget->first;
    });

    const std::string cursor = text_of(args, "cursor");
    const std::size_t from = cursor.empty() ? 0 : std::size_t(std::stoul(cursor));
    const std::size_t limit = std::size_t(number_of(args, "limit", kDefaultLimit, 1, kMaxLimit));
    // What a press of it would be refused for, as refusal() says it.
    const auto needs = [&caps](Json& entry, const AgentAccess& access) {
        if (access.person)
            entry["needsPerson"] = access.person;
        else if (access.need != Capability::Read && !caps.has(access.need))
            entry["needsCapability"] = std::string(capability_name(access.need));
    };
    Json out = Json::array();
    for (std::size_t i = from; i < rows.size() && i - from < limit; ++i) {
        const Row& row = rows[i];
        Json entry;
        if (row.node) {
            entry = toolui::registry_node(*row.node);
            const auto english = [&](const char* key, const toolui::Text& said) {
                if (!said.empty() && entry.contains(key)) entry[key] = ui->strings().resolve_english(said);
            };
            english("name", row.node->saidName);
            if (const std::string& said = english_of_name(*row.node); !said.empty() && entry.contains("name"))
                entry["name"] = said;
            english("tooltip", row.node->saidTooltip);
            english("reason", row.node->saidReason);
            const auto alias = aliasOf.find(row.node->id);
            const std::string_view older =
                alias == aliasOf.end() ? std::string_view() : std::string_view(alias->second);
            if (!older.empty()) entry["alias"] = std::string(older);
            needs(entry, node_access(host_, *row.node, older));
        } else if (!row.item.empty()) {
            entry = toolui::registry_find(*ui, row.item);
            needs(entry, id_access(host_, *ui, row.item, {}));
        } else {
            const auto& [legacy, widget] = *row.widget;
            entry = Json::object({{"id", legacy},
                                  {"role", "legacy"},
                                  {"name", legacy},
                                  {"panel", widget.panel},
                                  {"rect", rect_json(widget.rect)},
                                  {"enabled", widget.enabled},
                                  {"shown", widget.shown}});
            if (host_.secret_widget(widget)) entry["secret"] = true;
            if (host_.has_keyboard(widget)) entry["focused"] = true;
            if (!host_.secret_widget(widget))
                if (const std::optional<std::string> text = host_.keyboard_text(widget))
                    entry["value"] = shown_text(*text);
            if (host_.secret_widget(widget))
                entry["needsPerson"] = "a secret is typed by the person";
            else
                needs(entry, widget_access(legacy, widget));
            if (widget.takesText) entry["takesText"] = true;
        }
        out.push_back(std::move(entry));
    }
    Json result = Json::object({{"items", std::move(out)}, {"total", rows.size()}});
    if (from + limit < rows.size()) result["nextCursor"] = std::to_string(from + limit);
    if (Json open = dialog(); !open.is_null()) result["dialog"] = std::move(open);
    return result;
}

// Where a press on the target goes. True: `at` holds it. False: it is being scrolled into view, ask again after the
// next frame. Nothing: it cannot be pressed, and the caller has been told why.
std::optional<bool> AgentUi::aim(Job& job, Vec2& at, const Target& target) {
    toolui::Ui* ui = host_.window_ui();
    const std::string head = job.command + ", '" + target.name.substr(0, 256) + "': ";
    auto refuse = [&](const std::string& why, const std::string& hint) -> std::optional<bool> {
        fail(job, "blocked", head + why, hint);
        return std::nullopt;
    };
    const std::string modal = host_.modal();
    const std::string answer = "Answer it or close it first: editor.ui.list shows its buttons and \"dialog\" names it.";
    if (!target.widget) {
        const auto button = job.secondary ? toolui::PointerButton::Secondary : toolui::PointerButton::Primary;
        if (!modal.empty()) return refuse("the dialog '" + modal + "' is open", answer);
        const Result<Vec2> point = toolui::registry_point(*ui, target.nodeId, button);
        if (!point) {
            // Out of sight: the areas around it scroll (refused behind a dialog, and then the first error stands).
            if (job.tries++ < kFindFrames && toolui::registry_scroll_to(*ui, target.nodeId)) return false;
            return refuse(point.error().message, point.error().hint);
        }
        // The toolkit's menus are painted over the panels' windows; the rest of it is under them.
        const toolui::NodeIndex hit = ui->target_at(point.value().x, point.value().y);
        if (hit != toolui::kNoNode && ui->node(hit).layer == 0)
            if (const std::string over = host_.panel_window_at(point.value()); !over.empty())
                return refuse("it is covered by the panel window '" + over + "'", "Move or close that window first.");
        at = point.value();
        return true;
    }
    const PanelWidget& widget = *target.widget;
    if (!modal.empty() && !host_.in_modal(widget)) return refuse("the dialog '" + modal + "' is open", answer);
    if (ui)
        if (const Json open = toolui::registry_dialog(*ui); !open.is_null())
            return refuse("the dialog '" + text_of(open, "id") + "' is open", answer);
    if (!widget.enabled)
        return refuse("it is off", "The panel says why beside it or in its tooltip; do first what turns it on.");
    if (!widget.shown) {
        if (job.tries++ < kScrollFrames) {
            host_.scroll_to(target.name);
            return false;
        }
        return refuse("it is out of sight and no scrolling shows it",
                      "Unfold the section that holds it, or make its panel bigger.");
    }
    at = centre(widget.rect);
    if (const std::string over = host_.covering(widget, at); !over.empty())
        return refuse("it is covered by '" + over + "'", "Close or move what is over it, or bring its panel forward.");
    if (ui) {
        const toolui::NodeIndex hit = ui->target_at(at.x, at.y);
        if (hit != toolui::kNoNode && ui->node(hit).layer > 0)
            return refuse("it is covered by '" + std::string(ui->node(hit).id) + "'",
                          "Close what is over it first (press outside it).");
    }
    return true;
}

std::string AgentUi::refusal(const Job& job, const AgentAccess& access, std::string& code) const {
    if (access.person) {
        code = "needs_person";
        return std::string("only the person at the editor does this: ") + access.person;
    }
    if (access.need != Capability::Read && !job.caps.has(access.need)) {
        code = "capability_denied";
        return std::string("it needs the capability '") + capability_name(access.need) +
               "', which this caller is not granted: the person presses it";
    }
    return {};
}

AgentAccess AgentUi::access_of(const Target& target, const std::string& id) const {
    if (target.widget) return widget_access(target.name, *target.widget);
    std::string_view alias = id == target.nodeId ? std::string_view() : std::string_view(id);
    if (alias.empty())
        for (const auto& [legacy, node] : host_.node_aliases())
            if (node == id) alias = legacy;
    return id_access(host_, *host_.window_ui(), target.nodeId, alias);
}

bool AgentUi::locked(Job& job) {
    const std::string held = host_.locked_for(job.run, {});
    if (held.empty()) return false;
    fail(job, "folder_locked", job.command + ": " + held,
         "Use the command that writes where you mean to (it is held to the folder, not the whole editor), or wait.");
    return true;
}

// The press goes where the pointer is, not to a name: what is there is judged too.
bool AgentUi::allowed_under(Job& job, const Target& target) {
    const std::string head = job.command + ", '" + target.name.substr(0, 256) + "': ";
    std::string code, there, why;
    auto judge = [&](const std::string& name, const AgentAccess& access) {
        if (!why.empty()) return;
        why = refusal(job, access, code);
        if (!why.empty()) there = name;
    };
    toolui::Ui* ui = host_.window_ui();
    if (!target.widget) {
        std::map<std::string_view, std::string_view> aliasOf;
        for (const auto& [legacy, node] : host_.node_aliases()) aliasOf.emplace(node, legacy);
        auto alias_of = [&](std::string_view node) {
            const auto it = aliasOf.find(node);
            return it == aliasOf.end() ? std::string_view() : it->second;
        };
        const toolui::NodeIndex hit = ui->target_at(job.at.x, job.at.y);
        if (hit != toolui::kNoNode) {
            const toolui::Node& node = ui->node(hit);
            if (const toolui::NodeItems* held = ui->items(node.id))
                if (const std::string item = held->at(job.at); !item.empty() && item != target.nodeId)
                    judge(item, id_access(host_, *ui, item, {}));
            // Up to the target, or to what does not take a press.
            for (toolui::NodeIndex i = hit; i != toolui::kNoNode; i = ui->node(i).parent) {
                const toolui::Node& on = ui->node(i);
                if (on.id == target.nodeId) break;
                if (on.input.click) judge(std::string(on.id), node_access(host_, on, alias_of(on.id)));
            }
        }
    } else {
        const PanelWidget& widget = *target.widget;
        if (const std::string other = host_.other_under(widget); !other.empty()) {
            code = "blocked";
            why = "another control is at its middle and would take the press";
            there = other;
        }
        const float area = widget.rect.w * widget.rect.h;
        for (const auto& [name, at] : host_.panel_widgets()) {
            if (&at == &widget || at.frame != host_.frame() || at.window != widget.window) continue;
            const Rect& r = at.rect;
            if (job.at.x < r.x || job.at.y < r.y || job.at.x >= r.x + r.w || job.at.y >= r.y + r.h) continue;
            if (r.w * r.h <= area) judge(name, widget_access(name, at));
        }
    }
    if (why.empty()) return true;
    fail(job, code, head + "at its middle is '" + there.substr(0, 256) + "': " + why,
         "Ask the person, or use the command that does what you mean.");
    return false;
}

// One step of typing a frame, each after checking that the field still has the keyboard: what is typed lands nowhere
// else. True: it answered.
bool AgentUi::type_step(Job& job, const Target* target) {
    if (!host_.input_drained()) {
        if (++job.tries < kDrainFrames) return false;
        fail(job, "failed", job.command + ": the window does not take its input", "Repeat the call.");
        return true;
    }
    job.tries = 0;
    const bool toClear = flag_of(job.args, "clear") && !job.cleared;
    if (!toClear && job.typed >= job.chars.size()) {
        host_.scroll_to("");
        Json result = Json::object({{"ok", true}, {"id", text_of(job.args, "id")}});
        if (Json open = dialog(); !open.is_null()) result["dialog"] = std::move(open);
        finish(job, std::move(result));
        return true;
    }
    toolui::Ui* ui = host_.window_ui();
    const bool focus =
        target && (target->widget ? host_.has_keyboard(*target->widget) : ui && ui->focus() == target->nodeId);
    if (!focus || dialog().dump() != job.dialogThen) {
        fail(job, "blocked",
             job.command + ": " + (focus ? "a dialog opened or closed" : "the field lost the keyboard") + " after " +
                 (job.cleared ? "it was emptied and " : "") + std::to_string(job.typed) + " of " +
                 std::to_string(job.chars.size()) + " characters",
             "Look at it with editor.ui.list before going on.");
        return true;
    }
    if (locked(job)) return true;
    if (toClear) {
        if (job.stage == 10) {
            host_.key(AgentKey::SelectAll);
            job.stage = 11;
        } else {
            host_.key(AgentKey::Backspace);
            job.cleared = true;
        }
    } else if (job.chars[job.typed] == U'\n') {
        host_.key(AgentKey::Enter);
        ++job.typed;
    } else {
        while (job.typed < job.chars.size() && job.chars[job.typed] != U'\n') host_.character(job.chars[job.typed++]);
    }
    return false;
}

bool AgentUi::advance(Job& job, double now) {
    switch (job.kind) {
        case Job::Kind::List: finish(job, list(job.args, job.caps)); return true;
        case Job::Kind::Wait: return advance_wait(job, now);
        case Job::Kind::Screenshot: return advance_screenshot(job);
        default: return advance_action(job);
    }
}

bool AgentUi::advance_action(Job& job) {
    toolui::Ui* ui = host_.window_ui();
    const std::string id = text_of(job.args, "id");
    const std::string head = job.command + ", '" + id.substr(0, 256) + "': ";
    auto done_result = [&] {
        host_.scroll_to("");
        Json result = Json::object({{"ok", true}, {"id", id}});
        if (Json open = dialog(); !open.is_null()) result["dialog"] = std::move(open);
        return result;
    };
    const std::optional<Target> target = resolve(id);

    // The first look: is it there, and may an agent use it at all?
    if (job.stage == 0) {
        if (!target) {
            if (ui) {  // a row of a long list is only there once the list shows it
                std::string key;
                if (!ui->virtual_view(id, &key).empty() && job.looks < kFindFrames) {
                    ++job.looks;
                    const Result<void> scrolled = toolui::registry_scroll_to(*ui, id);
                    if (scrolled) return false;
                    fail(job, "blocked", head + scrolled.error().message, scrolled.error().hint);
                    return true;
                }
            }
            if (job.looks++ < kFindFrames) {
                host_.scroll_to(id);
                return false;
            }
            fail(job, "not_found", head + "there is no such widget on screen", not_there_hint(host_, ui, id));
            return true;
        }
        const toolui::Node* node = !target->widget && ui ? ui->find(target->nodeId) : nullptr;
        AgentAccess access = access_of(*target, id);
        const bool secret = target->widget ? host_.secret_widget(*target->widget) : node && node->secret;
        if (!access.person && secret && job.kind != Job::Kind::Press) access.person = "a secret is typed by the person";
        std::string code;
        if (const std::string why = refusal(job, access, code); !why.empty()) {
            fail(
                job, code, head + why,
                "Ask the person to do it (docs/editor/EDITOR_AGENT_INTERFACE.md says what is theirs and which commands "
                "do the same).");
            return true;
        }
        if (locked(job)) return true;
        const bool enter = job.chars.find(U'\n') != std::u32string::npos;
        if (enter && !dialog().is_null()) {
            fail(job, "needs_person", head + "Enter would answer the open dialog",
                 "Leave \"\\n\" out and press the button you mean.");
            return true;
        }
        if (enter && (sends_a_message(id) || sends_a_message(target->name) ||
                      sends_from(host_.node_aliases(), target->nodeId))) {
            fail(job, "needs_person", head + "Enter would send a message to an AI: the person sends it",
                 "Leave \"\\n\" out.");
            return true;
        }
        // A row off the screen has no control yet: it comes into view first, and the next look finds the control.
        if (node && node->kind == "lightRow" && job.looks++ < kFindFrames &&
            toolui::registry_scroll_to(*ui, target->nodeId))
            return false;
    } else if (!target && job.stage < 3 && !job.down) {
        fail(job, "not_found", head + "it left the screen before it could be pressed", "Repeat the call.");
        return true;
    }

    if (job.kind == Job::Kind::Set) {
        if (job.stage == 1) {
            Json result = done_result();
            if (ui)
                if (const Json node = toolui::registry_find(*ui, target ? target->nodeId : id);
                    !node.is_null() && node.contains("value"))
                    result["value"] = node["value"];
            finish(job, std::move(result));
            return true;
        }
        if (target->widget) {
            fail(job, "invalid_argument", head + "a panel's widget takes no value this way",
                 "Use editor.ui.type on a field, editor.ui.press on a button, a box or a list's row.");
            return true;
        }
        if (const std::string modal = host_.modal(); !modal.empty()) {
            fail(job, "blocked", head + "the dialog '" + modal + "' is open", "Answer it or close it first.");
            return true;
        }
        if (sends_from(host_.node_aliases(), target->nodeId)) {
            fail(job, "invalid_argument", head + "it is typed into, not set", "Use editor.ui.type.");
            return true;
        }
        if (locked(job)) return true;
        // A list's item (a handle or a brush of the scene) acts inside this call, not in the frames that come after.
        std::optional<Result<toolui::InputResult>> done;
        host_.held(job.caps, job.run, [&] { done = toolui::registry_set(*ui, target->nodeId, job.args["value"]); });
        const Result<toolui::InputResult>& set = *done;
        if (!set) {
            if (job.tries++ < kFindFrames && toolui::registry_scroll_to(*ui, target->nodeId)) return false;
            fail(job, "blocked", head + set.error().message, set.error().hint);
            return true;
        }
        job.stage = 1;
        return false;
    }

    auto focused = [&] {
        if (!target) return false;
        return target->widget ? host_.has_keyboard(*target->widget) : ui && ui->focus() == target->nodeId;
    };
    auto start_typing = [&] {
        job.stage = 10;
        job.tries = 0;
        job.dialogThen = dialog().dump();
        return false;
    };
    switch (job.stage) {
        case 0:
            if (job.kind == Job::Kind::Type) {
                const toolui::Node* node = target->widget || !ui ? nullptr : ui->find(target->nodeId);
                if (target->widget ? !target->widget->takesText : !node || !node->input.text) {
                    fail(job, "invalid_argument", head + "it takes no text",
                         node && node->input.set
                             ? "Give it its value with editor.ui.set {\"id\", \"value\"}."
                             : "Type into a field (\"takesText\" or the action \"type\" in the list). A widget of "
                               "several numbers takes none: the command that sets what it edits does.");
                    return true;
                }
                if (focused()) return start_typing();
            }
            [[fallthrough]];
        case 1:
            if (job.stage == 0 || job.clicks > 0) {  // the pointer goes there first, and again for a second click
                Vec2 at{};
                const std::optional<bool> aimed = aim(job, at, *target);
                if (!aimed) return true;
                if (!*aimed) return false;
                job.at = at;
                host_.pointer(AgentPointer::Move, job.at, job.secondary);
                // A click with that key held types into a slider or a dragged number; without it the click would give
                // it another value first. A frame ahead of the press, so that the press is taken with the key down, and
                // after the move: ImGui takes a move that follows a key one frame late.
                if (job.kind == Job::Kind::Type && target->widget) {
                    job.modifier = true;
                    host_.type_modifier(true);
                }
                job.stage = 2;
                return false;
            }
            job.stage = 2;
            [[fallthrough]];
        case 2:
            // Right before the press: what is under the pointer now, and whether somebody took a folder meanwhile.
            if (locked(job) || !allowed_under(job, *target)) return true;
            host_.pointer(AgentPointer::Down, job.at, job.secondary);
            job.down = true;
            job.stage = 3;
            return false;
        case 3:
            // The release is what clicks: the folder, the target's class and what is under the pointer are judged again.
            // What left the screen under its own press cannot be clicked any more.
            if (target) {
                if (locked(job)) return true;
                std::string code;
                if (const std::string why = refusal(job, access_of(*target, id), code); !why.empty()) {
                    fail(job, code, head + "as it was about to be released: " + why, "Ask the person to do it.");
                    return true;
                }
                if (!allowed_under(job, *target)) return true;
            }
            host_.pointer(AgentPointer::Up, job.at, job.secondary);
            job.down = false;
            if (std::exchange(job.modifier, false)) host_.type_modifier(false);
            if (++job.clicks < job.times) {
                job.stage = 2;
                return false;
            }
            job.stage = 4;
            job.tries = 0;
            return false;
        case 4:
            if (job.kind == Job::Kind::Press) {
                finish(job, done_result());
                return true;
            }
            if (focused()) return start_typing();
            if (++job.tries < kFocusFrames) return false;
            // A number that is dragged takes the keyboard on a double click.
            if (target && target->widget && job.times == 1) {
                job.times = 2;
                job.clicks = 0;
                job.tries = 0;
                job.stage = 2;
                return false;
            }
            fail(job, "blocked", head + "it did not take the keyboard", "Look at it with editor.ui.list.");
            return true;
        case 10:
        case 11: return type_step(job, target ? &*target : nullptr);
        default:  // a value was set
            finish(job, done_result());
            return true;
    }
}

bool AgentUi::advance_wait(Job& job, double now) {
    const std::string id = text_of(job.args, "id");
    std::string state = text_of(job.args, "state");
    if (state.empty()) state = "shown";
    bool met = false;
    std::string found = "there";
    toolui::Ui* ui = host_.window_ui();
    if (job.args.contains("dialog")) {
        const bool open = !dialog().is_null();
        met = open == flag_of(job.args, "dialog");
        found = open ? "a dialog open" : "no dialog open";
    } else if (const std::optional<Target> target = resolve(id); !target) {
        met = state == "absent";
        found = "not on screen";
    } else {
        bool shown = false, enabled = false;
        Json value;
        if (target->widget) {
            shown = target->widget->shown;
            enabled = target->widget->enabled;
            if (!host_.secret_widget(*target->widget))
                if (const std::optional<std::string> text = host_.keyboard_text(*target->widget))
                    value = shown_text(*text);
            if (state == "value" && value.is_null()) {
                fail(job, "invalid_argument",
                     job.command + ", '" + id.substr(0, 256) + "': this panel's widget tells no value now",
                     "Only a text field with the keyboard does. Wait for \"present\", \"shown\" or \"enabled\", or "
                     "read what it edits with that thing's commands.");
                return true;
            }
        } else if (const Json node = toolui::registry_find(*ui, target->nodeId); !node.is_null()) {
            shown = node.value("shown", false);
            enabled = node.value("enabled", false);
            if (node.contains("value")) value = node["value"];
        }
        met = state == "present" || (state == "shown" && shown) || (state == "enabled" && enabled) ||
              (state == "disabled" && !enabled) || (state == "value" && value == job.args["value"]);
        found = std::string(shown ? "shown" : "out of sight") + (enabled ? ", on" : ", off") +
                (value.is_null() ? std::string() : ", value " + value.dump().substr(0, 200));
    }
    if (met) {
        Json result = Json::object({{"ok", true}});
        if (!id.empty()) result["id"] = id;
        if (Json open = dialog(); !open.is_null()) result["dialog"] = std::move(open);
        finish(job, std::move(result));
        return true;
    }
    if (now < job.deadline) return false;
    std::string hint = "What is there now: " + found + ".";
    if (found == "not on screen") hint += " " + not_there_hint(host_, ui, id);
    fail(job, "timeout",
         job.command + (id.empty() ? ", the dialog: " : ", '" + id.substr(0, 256) + "' " + state + ": ") +
             "it did not happen in " + std::to_string(int(std::lround(job.timeout * 1000.0))) + " ms",
         hint);
    return true;
}

bool AgentUi::advance_screenshot(Job& job) {
    const std::string panel = text_of(job.args, "panel"), id = text_of(job.args, "id");
    std::optional<Rect> area;
    if (!panel.empty()) {
        area = host_.panel_rect(panel);
        if (!area) {
            fail(job, "not_found", job.command + ": no panel '" + panel.substr(0, 256) + "' is in sight",
                 did_you_mean(panel.substr(0, 256), host_.panel_ids()) + " Open it, or bring it in front of its tabs.");
            return true;
        }
    } else if (!id.empty()) {
        const std::optional<Target> target = resolve(id);
        if (!target) {
            fail(job, "not_found", job.command + ": there is no '" + id.substr(0, 256) + "' on screen",
                 not_there_hint(host_, host_.window_ui(), id));
            return true;
        }
        if (target->widget)
            area = target->widget->rect;
        else if (const toolui::Node* node = host_.window_ui()->find(target->nodeId))
            area = node->rect;
    }
    if (job.stage == 0) {  // the next frame is drawn so that it can be read back
        host_.prepare_capture();
        job.stage = 1;
        return false;
    }
    Image window;
    if (!host_.capture(window)) {
        if (++job.tries < kCaptureFrames) return false;
        fail(job, "unavailable", job.command + ": the window's picture cannot be read",
             "A minimised or wholly covered window draws nothing: bring the editor in sight.");
        return true;
    }
    for (const Rect& r : host_.secret_rects()) paint_over(window, r);
    if (const toolui::Ui* ui = host_.window_ui())
        for (const toolui::Node& node : ui->nodes())
            if (node.secret && node.visible()) paint_over(window, node.rect);
    const Rect whole{0.0f, 0.0f, float(window.width), float(window.height)};
    const Image picture = shrink(window, area ? *area : whole, host_.scale());
    if (picture.width <= 0) {
        fail(job, "blocked", job.command + ": nothing of it is inside the window", "Scroll to it first.");
        return true;
    }
    Json result = Json::object({{"width", picture.width}, {"height", picture.height}});
    if (!job.path.empty()) {
        if (const std::string held = host_.locked_for(job.run, job.path); !held.empty()) {
            fail(job, "folder_locked", job.command + ": " + held, "Write it in another folder.");
            return true;
        }
        if (const Result<void> saved = save_png(picture, job.path); !saved) {
            fail(job, "failed", job.command + ": " + saved.error().message, saved.error().hint);
            return true;
        }
        result["path"] = job.path;
    } else {
        const std::vector<std::uint8_t> png = encode_png(picture);
        result["$image"] = Json::object({{"mimeType", "image/png"}, {"base64", base64_encode(png.data(), png.size())}});
    }
    finish(job, std::move(result));
    return true;
}

void register_agent_ui_commands(CommandRegistry& registry, AgentUi* ui, Editor* editor) {
    auto add = [&](const char* name, bool readOnly, const char* summary, const char* description, const char* schema) {
        CommandInfo info;
        info.name = name;
        info.category = "editor";
        info.readOnly = readOnly;
        info.summary = summary;
        info.description = description;
        info.inputSchema = Json::parse(schema);
        // A picture writes a file when given a path: not read only, though reading is all it takes without one.
        if (info.name == "editor.ui.screenshot") {
            info.capabilities = CapabilitySet{Capability::Read};
            info.capabilitiesDeclared = true;
        }
        registry.add(info, [ui, command = std::string(name)](const Json& args) -> Json {
            if (!ui)
                throw CommandError("unavailable", command + " works on an open editor window: there is none here.",
                                   "Open the editor (`factoria edit`) and call it from its AI chat.");
            return ui->invoke(command, args);
        });
    };
    add("editor.ui.list", true, "What is on the editor's screen, as a list to act on.",
        "Returns {items, total, nextCursor?, dialog?}. An item has id, role, name, rect (pixels), enabled, shown, and "
        "where they apply value, reason (why it is off), actions, secret, needsPerson, needsCapability (a right this "
        "caller lacks: a press of it is refused). What a canvas draws for itself "
        "and can be pressed (handles over the scene) gives role \"legacy\": its id is the name it records, with its "
        "panel and a rect, no value. Only what is drawn is listed: open a panel to see inside it. Filter to keep "
        "answers short. Example: editor.ui.list {\"panel\":\"inspector\"}.",
        R"({"type":"object","properties":{
            "panel":{"type":"string","description":"Only of this panel (\"inspector\", \"toolbar\")."},
            "role":{"type":"string","description":"Only of this role (\"button\", \"textField\", \"legacy\")."},
            "name":{"type":"string","description":"Only names holding this text, whatever its case."},
            "id":{"type":"string","description":"Only this one."},
            "limit":{"type":"integer","description":"Items at most (default 100, up to 500)."},
            "cursor":{"type":"string","description":"nextCursor of the answer before."}}})");
    add("editor.ui.press", false, "Press a button, tab, row or box of the editor, as a person's click.",
        "Sends real pointer events to the widget and returns {ok, id, dialog?} once they are taken. It scrolls to what "
        "is out of sight, and refuses with the reason what is off, covered, behind a dialog or absent. It presses only "
        "what is classified as an agent's: what grants, spends, sends, installs, deletes for good, discards or "
        "overwrites is the person's (needsPerson), and so is a control nobody classified. Refused while another chat "
        "holds a folder lock. Example: editor.ui.press {\"id\":\"toolbar:panels\"}.",
        R"({"type":"object","required":["id"],"properties":{
            "id":{"type":"string","description":"The id editor.ui.list gives."},
            "button":{"type":"string","enum":["primary","menu"],"description":"\"menu\": the context menu."},
            "times":{"type":"integer","description":"2 for a double click."}}})");
    add("editor.ui.type", false, "Type text into a field of the editor.",
        "Only what takes text is typed into (editor.ui.list: takesText, or the action \"type\"; a number of the "
        "toolkit takes editor.ui.set). Gives "
        "it the keyboard with a click when it has not got it, then types. \"\\n\" is the Enter key "
        "(refused while a dialog is open and where it would send a message to an AI). Secrets are never typed. "
        "Example: editor.ui.type {\"id\":\"ask:field\",\"text\":\"save\",\"clear\":true}.",
        R"({"type":"object","required":["id"],"properties":{
            "id":{"type":"string","description":"The field's id."},
            "text":{"type":"string","description":"UTF-8, 4096 bytes at most."},
            "clear":{"type":"boolean","description":"Select all and delete it first."}}})");
    add("editor.ui.set", false, "Give a widget of the toolkit its value (a slider, a choice, a box).",
        "For items whose actions hold \"set\". Returns {ok, id, value}. The panels' widgets (role \"legacy\") take "
        "no value: type into them or press them. Example: editor.ui.set {\"id\":\"<id>\",\"value\":true}.",
        R"({"type":"object","required":["id","value"],"properties":{
            "id":{"type":"string","description":"The widget's id."},
            "value":{"description":"Of the kind the list shows in \"value\"."}}})");
    add("editor.ui.wait", true, "Wait until something on the editor's screen is so.",
        "Answers when it is, at once or after a later frame; error \"timeout\" says what was there instead. Nothing "
        "is polled: a still editor draws nothing meanwhile. Example: editor.ui.wait {\"id\":\"insp:add\","
        "\"state\":\"enabled\"} or {\"dialog\":false}.",
        R"({"type":"object","properties":{
            "id":{"type":"string","description":"The widget to look at."},
            "state":{"type":"string","enum":["shown","present","absent","enabled","disabled","value"],
                     "description":"Default shown."},
            "value":{"description":"With state \"value\": what it must hold."},
            "dialog":{"type":"boolean","description":"Instead of id: until a dialog is (true) or is not (false) open."},
            "timeoutMs":{"type":"number","description":"Default 5000, up to 60000."}}})");
    add("editor.ui.screenshot", false, "A picture of the editor's window, of one panel or of one widget.",
        "At the window's logical size, secret fields painted over. Returns the image, or with \"path\" writes a .png "
        "inside the project (needs writeProject; held to the folder locks, never over a file that is not a PNG). "
        "Example: editor.ui.screenshot {\"panel\":\"inspector\"}.",
        R"({"type":"object","properties":{
            "panel":{"type":"string","description":"A panel's id, as in the list."},
            "id":{"type":"string","description":"Or one widget."},
            "path":{"type":"string","x-fa-path":"write","description":"PNG file to write, relative to the project."}}})");
    using enum Capability;
    const CapabilitySet look{Read};
    const CapabilitySet act{State, WriteProject, Network, Process, Spend};  // what a button can set going
    declare_command_capabilities(registry, {{"editor.ui.list", look},
                                            {"editor.ui.press", act},
                                            {"editor.ui.type", act},
                                            {"editor.ui.set", act},
                                            {"editor.ui.wait", look}});
    register_editor_extensions_command(registry, editor);
}

}  // namespace fa::editor
