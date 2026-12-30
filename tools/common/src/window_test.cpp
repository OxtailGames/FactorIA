#include "fa/tooling/window_test.h"

#include <algorithm>
#include <atomic>
#include <chrono>
#include <condition_variable>
#include <cstddef>
#include <filesystem>
#include <map>
#include <memory>
#include <mutex>
#include <optional>
#include <utility>
#include <vector>

#include "fa/core/capability.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/js_capability_scan.h"
#include "fa/core/strings.h"
#include "fa/script/window_support.h"
#include "fa/tooling/project_trust.h"
#include "fa/tooling/window_runtime.h"
#include "fa/toolui/data.h"
#include "fa/toolui/registry.h"
#include "fa/toolui/tree.h"

namespace fa {

namespace {

namespace stdfs = std::filesystem;

constexpr std::size_t kMaxSessions = 8;
constexpr std::size_t kMaxCalls = 1000;  // the newest, kept to be told
constexpr std::size_t kMaxNodes = 500;   // of one read
constexpr std::size_t kMaxErrorsTold = 20;
constexpr int kMaxRounds = 16;  // trees built for one action: a list asks for its rows, a handler changes the tree
constexpr auto kSafetyNet = std::chrono::seconds(120);  // the window has its own CPU limit per message
constexpr std::uint64_t kMaxWindowFile = 1 << 20;

// Where the window's thread leaves the command it wants run and takes the answer.
struct Channel {
    std::mutex mutex;
    std::condition_variable changed;
    bool asked = false, answered = false;
    std::string name;
    Json args;
    WindowReply reply;
};

struct Session {
    std::string id, path, source;
    stdfs::path root;
    CapabilitySet asks;
    Json answers = Json::object();
    Json calls = Json::array();  // the last kMaxCalls
    std::size_t callCount = 0;   // of all it made
    int width = 800, height = 600;
    double clock = 0.0;  // of the toolkit: apart from each other, two presses are not a double click
    toolui::Strings strings;
    toolui::Ui ui{"win", strings};
    std::shared_ptr<Channel> channel = std::make_shared<Channel>();
    std::unique_ptr<WindowRuntime> runtime;  // the last: it goes first
};

struct Sessions {
    std::map<std::string, std::unique_ptr<Session>> open;
    bool busy = false;  // a window is running: nothing of window_test may be called from inside it
};

struct Busy {
    Sessions& sessions;
    explicit Busy(Sessions& s) : sessions(s) {
        if (s.busy)
            throw CommandError("not_allowed", "a window cannot be driven from inside what it runs",
                               "Give that command a stand-in in `answers` of window_test.open.");
        s.busy = true;
    }
    ~Busy() { sessions.busy = false; }
    Busy(const Busy&) = delete;
    Busy& operator=(const Busy&) = delete;
};

void record_call(Session& s, Json record) {
    ++s.callCount;
    if (s.calls.size() >= kMaxCalls) s.calls.erase(s.calls.begin());
    s.calls.push_back(std::move(record));
}

WindowReply run_call(CommandRegistry& registry, Session& s, const std::string& name, const Json& args) {
    WindowReply reply;
    Json record = Json{{"command", name}, {"args", args}};
    if (const auto stand = s.answers.find(name); stand != s.answers.end()) {
        record["standIn"] = true;
        if (stand->contains("error")) {
            reply.message =
                (*stand)["error"].is_string() ? (*stand)["error"].get<std::string>() : (*stand)["error"].dump();
            reply.hint = stand->value("hint", std::string());
        } else {
            reply.ok = true;
            reply.result = stand->value("result", Json());
        }
    } else if (name.starts_with("window_test.") || name.starts_with("editor.") || name == "project.test") {
        reply.message = name + " is not for a window in a test";
        reply.hint = "Give it a stand-in in `answers` of window_test.open.";
    } else {
        CapabilitySet caps = s.asks;
        std::shared_ptr<const CapabilityHintProvider> hint;
        if (!capability_sets::test_script().has_all(caps.intersect(caller_capabilities())) &&
            !project_trusted(s.root)) {
            caps = caps.intersect(capability_sets::test_script());
            hint = untrusted_tool_hint();
        }
        CommandResult r;
        {
            const CommandCapabilityScope scope(caps, std::move(hint));
            const ScriptCodeScope code;  // the project's code asks, never the person
            r = registry.call(name, args);
        }
        reply.ok = r.ok;
        reply.result = std::move(r.result);
        if (!r.ok && r.error.is_object()) {
            reply.message = r.error.value("message", std::string());
            reply.hint = r.error.value("hint", std::string());
        }
    }
    record["ok"] = reply.ok;
    if (!reply.ok) record["error"] = reply.message;
    record_call(s, std::move(record));
    return reply;
}

// Runs the commands the window asks for until it has nothing left to do.
void pump(CommandRegistry& registry, Session& s) {
    const auto until = std::chrono::steady_clock::now() + kSafetyNet;
    Channel& c = *s.channel;
    std::unique_lock lock(c.mutex);
    for (;;) {
        if (c.asked) {
            const std::string name = std::move(c.name);
            const Json args = std::move(c.args);
            c.asked = false;
            lock.unlock();
            WindowReply reply = run_call(registry, s, name, args);
            lock.lock();
            c.reply = std::move(reply);
            c.answered = true;
            c.changed.notify_all();
            continue;
        }
        if (s.runtime->idle()) return;
        if (std::chrono::steady_clock::now() > until) {
            lock.unlock();
            s.runtime->stop();
            return;
        }
        c.changed.wait_for(lock, std::chrono::milliseconds(5));
    }
}

toolui::DrawSize frame_of(const Session& s) { return {s.width, s.height, 1.0f}; }

void build(Session& s, const WindowState& state) {
    s.clock += 1.0;
    s.ui.next_frame(s.clock, frame_of(s));
    s.ui.begin(frame_of(s), toolui::Theme::graphite());
    if (state.tree && !state.fault)
        toolui::build_from_data(s.ui, *state.tree, toolui::KindTable::standard(), state.revision + 1);
    s.ui.end();
}

// The path under the window of a node's id, as `on` and ctx.values name it.
std::string_view under(std::string_view id) { return id.starts_with("win/") ? id.substr(4) : id; }

// Hands the window what happened in its tree. Whether there was anything.
bool hand_over(Session& s) {
    const std::vector<toolui::UiEvent> events = s.ui.take_events();
    for (const toolui::UiEvent& e : events)
        s.runtime->send({std::string(under(e.id)), e.event, e.value, e.secret, nullptr});
    return !events.empty();
}

// Until the window is at rest and its tree is the one built here.
void settle(CommandRegistry& registry, Session& s) {
    for (int round = 0; round < kMaxRounds; ++round) {
        pump(registry, s);
        const WindowState state = s.runtime->state();
        build(s, state);
        if (state.fault) {
            (void)s.ui.take_events();
            return;
        }
        if (!hand_over(s)) return;
    }
    pump(registry, s);
    build(s, s.runtime->state());
}

// What a read or an action tells besides the nodes.
void tell(const Session& s, const WindowState& state, Json& out) {
    out["window"] = s.id;
    if (!state.title.is_null()) out["title"] = state.title;
    if (state.fault) out["fault"] = state.fault->text();
    Json errors = Json::array();
    for (const toolui::UiError& e : s.ui.errors()) {
        if (errors.size() >= kMaxErrorsTold) break;
        const int line = state.tree ? window_error_line(s.source, *state.tree, e.pointer) : 0;
        errors.push_back(Json{{"widget", std::string(under(e.path))},
                              {"message", e.message},
                              {"hint", e.hint},
                              {"at", line ? s.path + ":" + std::to_string(line) : s.path}});
    }
    if (!errors.empty()) out["errors"] = std::move(errors);
    if (!state.warnings.empty()) out["warnings"] = state.warnings;
}

// The calls made since there were `first` of them.
void tell_calls(const Session& s, std::size_t first, Json& out) {
    const std::size_t gone = s.callCount - s.calls.size();  // older than those that are kept
    Json calls = Json::array();
    for (std::size_t i = std::max(first, gone); i < s.callCount; ++i) calls.push_back(s.calls[i - gone]);
    out["calls"] = std::move(calls);
    if (gone > first) out["callsLeftOut"] = gone - first;
}

Session& session(Sessions& all, const std::string& id) {
    const auto found = all.open.find(id);
    if (found != all.open.end()) return *found->second;
    std::vector<std::string> names;
    for (const auto& [name, s] : all.open) names.push_back(name);
    throw CommandError("not_found", "the window '" + id + "' is not open here",
                       "Open it with window_test.open {\"window\": \"" + id + "\"}." +
                           (names.empty() ? std::string() : " " + did_you_mean(id, names)));
}

// A registry node without the toolkit's root in its ids.
Json told(Json node) {
    if (node.contains("id") && node["id"].is_string()) node["id"] = std::string(under(node["id"].get<std::string>()));
    return node;
}

// The id of the widget an action is for: `id`, or the only one with that `role` and `name`.
std::string target(const Session& s, const Json& a) {
    if (a.contains("id")) {
        const std::string id = a["id"].get<std::string>();
        return id.starts_with("win/") ? id : "win/" + id;
    }
    if (!a.contains("role") || !a.contains("name"))
        throw CommandError("invalid_argument", "say which widget: `id`, or `role` and `name`",
                           "window_test.read lists them.");
    const std::string role = a["role"].get<std::string>(), name = a["name"].get<std::string>();
    const Json found = toolui::registry_find(s.ui, role, name);
    if (found.size() == 1) return found[0]["id"].get<std::string>();
    std::vector<std::string> ids, names, roles;
    for (const Json& node : toolui::registry_json(s.ui)) {
        const std::string r = node.value("role", std::string());
        if (std::find(roles.begin(), roles.end(), r) == roles.end()) roles.push_back(r);
        if (r == role) names.push_back(node.value("name", std::string()));
    }
    for (const Json& node : found) ids.emplace_back(under(node["id"].get<std::string>()));
    if (!ids.empty())
        throw CommandError("invalid_argument",
                           std::to_string(ids.size()) + " widgets are a " + role + " named '" + name + "'",
                           "Say which by `id`: " + join(ids, ", ") + ".");
    const WindowState state = s.runtime->state();
    throw CommandError("not_found",
                       "window '" + s.id + "' has no " + role + " named '" + name + "'" +
                           (state.fault ? ": it stopped, " + state.fault->text() : std::string()),
                       names.empty() ? "It has no " + role + " at all. " + did_you_mean(role, roles)
                                     : did_you_mean(name, names));
}

// The window's file and what it declares.
std::unique_ptr<Session> start(const std::string& projectDir, const Json& a) {
    auto s = std::make_unique<Session>();
    s->id = a.at("window").get<std::string>();
    s->path = "tools/windows/" + s->id + ".js";
    s->root = fs::path_from_utf8(projectDir);
    const stdfs::path file = s->root / fs::path_from_utf8(s->path);
    std::error_code ec;
    if (!window_id_ok(s->id) || !stdfs::is_regular_file(file, ec)) {
        std::vector<std::string> names;
        for (auto it = stdfs::directory_iterator(s->root / "tools" / "windows", ec);
             !ec && it != stdfs::directory_iterator() && names.size() < 100; it.increment(ec))
            if (it->path().extension() == stdfs::path(".js")) names.push_back(fs::path_to_utf8(it->path().stem()));
        std::sort(names.begin(), names.end());
        throw CommandError("not_found", "there is no window '" + s->id + "' (" + s->path + ")",
                           names.empty() ? "The project has none yet: project.new_window makes one."
                                         : did_you_mean(s->id, names));
    }
    const std::uintmax_t size = stdfs::file_size(file, ec);
    Result<std::string> bytes = fs::read_text(fs::path_to_utf8(file));
    if (ec || size > kMaxWindowFile || !bytes.ok())
        throw CommandError("invalid_argument", s->path + " cannot be read, or is larger than 1 MB",
                           "Move what it does into modules it imports.");
    s->source = window_module_text(std::move(bytes.value()));
    s->width = a.value("width", 800);
    s->height = a.value("height", 600);
    if (const auto it = a.find("answers"); it != a.end()) s->answers = *it;
    // What it declares, read as the editor reads it; what cannot be read that way grants no more than {read, state}.
    s->asks = capability_sets::test_script();
    const DeclaredCapabilities declared = scan_declared_capabilities(s->source, true);
    if (declared.source != "unknown") {
        Json names = Json::array();
        for (const std::string& n : declared.names) names.push_back(n);
        if (const Result<CapabilitySet> parsed = CapabilitySet::parse(names, "/capabilities"); parsed.ok())
            s->asks = parsed.value();
    }

    WindowSource source;
    source.path = s->path;
    source.text = s->source;
    source.root = s->root;
    source.load = 1;
    // Who may do no more than a test runs any window: nothing its code asks for goes past that.
    const bool harmless = capability_sets::test_script().has_all(caller_capabilities());
    source.trusted = [root = s->root, harmless] { return harmless || project_trusted(root); };
    const std::shared_ptr<Channel> channel = s->channel;
    WindowCall call = [channel](const std::string& name, const Json& args, const std::shared_ptr<const void>&,
                                std::uint64_t, std::atomic<bool>& cancel) {
        std::unique_lock lock(channel->mutex);
        channel->name = name;
        channel->args = args;
        channel->asked = true;
        channel->answered = false;
        channel->changed.notify_all();
        while (!channel->answered) {
            if (cancel.load()) {
                channel->asked = false;
                WindowReply closing;
                closing.message = "the window is closing";
                return closing;
            }
            channel->changed.wait_for(lock, std::chrono::milliseconds(10));
        }
        channel->answered = false;
        return std::move(channel->reply);
    };
    s->runtime = std::make_unique<WindowRuntime>(
        std::move(source), nullptr, std::move(call), [channel] { channel->changed.notify_all(); }, nullptr);
    return s;
}

Json schema(const char* properties, const char* required) {
    Json out =
        Json::parse(std::string(R"({"type":"object","additionalProperties":false,"properties":)") + properties + "}");
    out["required"] = Json::parse(required);
    return out;
}

#define FA_WINDOW_WIDGET                                                                                               \
    R"("window":{"type":"string","description":"The window: the name of tools/windows/<window>.js."},)"                \
    R"("id":{"type":"string","description":"The widget, by the id window_test.read gives (\"root/form/apply\")."},)"   \
    R"("role":{"type":"string","description":"Or by role (\"button\", \"textField\"...), with `name`."},)"             \
    R"("name":{"type":"string","description":"Its accessible name: the words it shows."},)"

}  // namespace

void register_window_test_commands(CommandRegistry& registry, const std::string& projectDir) {
    const auto all = std::make_shared<Sessions>();
    CommandRegistry* commands = &registry;  // holds these commands, so it outlives them
    const auto add = [&registry](const char* name, bool readOnly, const char* summary, const char* description,
                                 Json input, CommandHandler run) {
        CommandInfo info;
        info.name = name;
        info.category = "project";
        info.readOnly = readOnly;
        info.summary = summary;
        info.description = description;
        info.inputSchema = std::move(input);
        registry.add(info, std::move(run));
        declare_command_capabilities(registry, {{name, capability_sets::test_script()}});
    };

    add("window_test.open", false, "Open a window of the project (tools/windows/<id>.js) without the editor.",
        "Loads the window's file, runs its `open` and `view`, and keeps it for window_test.read, press, type and set "
        "until window_test.close (opening it again starts it anew). Its commands run for real, with your rights, no "
        "wider "
        "than the window declares; a command named in `answers` is not run: the window gets that answer. A project "
        "that "
        "is not trusted runs a window that asks for more than {read, state} only for who has no more than that (a "
        "test). "
        "Returns {window, title?, fault?, errors?[], warnings?[], calls[], callsLeftOut?}: what the window called "
        "while "
        "it opened (the last 1000; `callsLeftOut` counts those before them). "
        "Example: {\"window\": \"level_check\", \"answers\": {\"project.validate\": {\"result\": {\"errors\": []}}}}.",
        schema(R"({
          "window":{"type":"string","description":"The window: the name of tools/windows/<window>.js."},
          "width":{"type":"integer","minimum":100,"maximum":4096,"default":800,"description":"Of the panel, in points."},
          "height":{"type":"integer","minimum":100,"maximum":4096,"default":600,"description":"Of the panel, in points."},
          "answers":{"type":"object","additionalProperties":{"type":"object","additionalProperties":false,"properties":{
              "result":{"description":"What the command returns to the window."},
              "error":{"type":"string","description":"The command is refused with this message."},
              "hint":{"type":"string","description":"The hint of the refusal."}}},
            "description":"Stand-in answers by command name: those commands do not run."}
        })",
               R"(["window"])"),
        [all, projectDir, commands](const Json& a) {
            const Busy busy(*all);
            const std::string id = a.at("window").get<std::string>();
            all->open.erase(id);
            if (all->open.size() >= kMaxSessions)
                throw CommandError("limit", "8 windows are open already", "Close one with window_test.close.");
            std::unique_ptr<Session> made = start(projectDir, a);
            Session& s = *made;
            all->open[id] = std::move(made);
            settle(*commands, s);
            Json out = Json::object();
            tell(s, s.runtime->state(), out);
            tell_calls(s, 0, out);
            return out;
        });

    add("window_test.read", false,
        "The tree of a window opened with window_test.open: what a person sees, by role and name.",
        "Returns {window, title?, fault?, errors?[{widget, message, hint, at}], warnings?[], nodes[], more?}. A node "
        "is "
        "{id, role, name, value?, enabled, reason?, shown, actions?}; `role` and `name` narrow the list. `at` of an "
        "error "
        "is the line of the window's file, as near as it can be told. Example: {\"window\": \"level_check\", \"role\": "
        "\"button\"}.",
        schema(R"({
          "window":{"type":"string","description":"The window: the name of tools/windows/<window>.js."},
          "role":{"type":"string","description":"Only the nodes of this role (\"button\", \"textField\", \"listItem\"...)."},
          "name":{"type":"string","description":"Only the nodes with this name."}
        })",
               R"(["window"])"),
        [all, commands](const Json& a) {
            const Busy busy(*all);
            Session& s = session(*all, a.at("window").get<std::string>());
            settle(*commands, s);
            Json out = Json::object();
            tell(s, s.runtime->state(), out);
            const std::string role = a.value("role", std::string()), name = a.value("name", std::string());
            Json nodes = Json::array();
            std::size_t more = 0;
            for (Json& node : toolui::registry_json(s.ui)) {
                if (!role.empty() && node.value("role", std::string()) != role) continue;
                if (!name.empty() && node.value("name", std::string()) != name) continue;
                node.erase("rect");
                if (nodes.size() < kMaxNodes)
                    nodes.push_back(told(std::move(node)));
                else
                    ++more;
            }
            out["nodes"] = std::move(nodes);
            if (more) out["more"] = more;
            return out;
        });

    // Does `act` on the widget, hands the window what came of it and tells what it did about it.
    const auto action = [all, commands](const Json& a, const auto& act) {
        const Busy busy(*all);
        Session& s = session(*all, a.at("window").get<std::string>());
        settle(*commands, s);
        const std::size_t first = s.callCount;
        if (const std::optional<WindowFault> fault = s.runtime->state().fault)
            throw CommandError("window_stopped", "the window stopped: " + fault->text(),
                               "Fix its file and open it again with window_test.open.");
        s.clock += 1.0;
        s.ui.next_frame(s.clock, frame_of(s));
        const std::string id = target(s, a);
        // Scrolled to first, as a person would; what cannot be is told by the action itself.
        if (toolui::registry_scroll_to(s.ui, id)) {
            build(s, s.runtime->state());
            (void)hand_over(s);
            settle(*commands, s);
        }
        if (const Result<void> done = act(s, id); !done)
            throw CommandError("invalid_argument", done.error().message, done.error().hint);
        (void)hand_over(s);
        settle(*commands, s);
        Json out = Json::object();
        tell(s, s.runtime->state(), out);
        tell_calls(s, first, out);
        return out;
    };

    add("window_test.press", false, "Press a widget of a window opened with window_test.open.",
        "By `id`, or by `role` and `name` (window_test.read gives them). A widget that is off, hidden or covered is an "
        "error that says why, as for a person. Returns {window, fault?, errors?, warnings?, calls[]}: what the window "
        "called because of it. Example: {\"window\": \"level_check\", \"role\": \"button\", \"name\": "
        "\"Check\"}.",
        schema("{" FA_WINDOW_WIDGET R"(
          "button":{"type":"string","enum":["primary","secondary","middle"],"default":"primary","description":"secondary: the context menu."},
          "times":{"type":"integer","minimum":1,"maximum":3,"default":1,"description":"2: a double click."}
        })",
               R"(["window"])"),
        [action](const Json& a) {
            return action(a, [&a](Session& s, const std::string& id) -> Result<void> {
                const std::string button = a.value("button", std::string("primary"));
                const Result<toolui::InputResult> done =
                    toolui::registry_press(s.ui, id,
                                           button == "secondary" ? toolui::PointerButton::Secondary
                                           : button == "middle"  ? toolui::PointerButton::Middle
                                                                 : toolui::PointerButton::Primary,
                                           a.value("times", 1));
                if (!done) return done.error();
                return {};
            });
        });

    add("window_test.type", false, "Type a text into a field of a window opened with window_test.open.",
        "The field's text is replaced with `text`, as typed by a person; with `submit` Enter is pressed after it. By "
        "`id`, or by `role` and `name`. Returns {window, fault?, errors?, warnings?, calls[]}. Example: {\"window\": "
        "\"table\", \"role\": \"textField\", \"name\": \"Search\", \"text\": \"sword\"}.",
        schema("{" FA_WINDOW_WIDGET R"(
          "text":{"type":"string","description":"What the field holds afterwards."},
          "submit":{"type":"boolean","default":false,"description":"Press Enter after it."}
        })",
               R"(["window","text"])"),
        [action](const Json& a) {
            return action(a, [&a](Session& s, const std::string& id) -> Result<void> {
                // Focused first, then all of it selected, so what is typed takes its place.
                const Result<toolui::InputResult> focused = toolui::registry_type(s.ui, id, "");
                if (!focused) return focused.error();
                const std::uint8_t mod = s.ui.input_settings().mac ? toolui::mods::kSuper : toolui::mods::kCtrl;
                s.ui.feed(toolui::InputEvent::key_down(toolui::UiKey::A, mod, s.ui.now()));
                s.ui.feed(toolui::InputEvent::key_up(toolui::UiKey::A, mod, s.ui.now()));
                const std::string text = a.at("text").get<std::string>();
                if (text.empty()) {
                    s.ui.feed(toolui::InputEvent::key_down(toolui::UiKey::Delete, 0, s.ui.now()));
                    s.ui.feed(toolui::InputEvent::key_up(toolui::UiKey::Delete, 0, s.ui.now()));
                } else if (const Result<toolui::InputResult> typed = toolui::registry_type(s.ui, id, text); !typed) {
                    return typed.error();
                }
                if (a.value("submit", false)) {
                    s.ui.feed(toolui::InputEvent::key_down(toolui::UiKey::Enter, 0, s.ui.now()));
                    s.ui.feed(toolui::InputEvent::key_up(toolui::UiKey::Enter, 0, s.ui.now()));
                }
                return {};
            });
        });

    add("window_test.set", false, "Give a value to a widget of a window opened with window_test.open.",
        "For what is not pressed or typed: a slider or a number (a number), a checkbox or a switch (true/false), a "
        "choice (its id). By `id`, or by `role` and `name`; the widget's \"actions\" say \"set\". Returns {window, "
        "fault?, errors?, warnings?, calls[]}. Example: {\"window\": \"batch\", \"role\": \"slider\", \"name\": "
        "\"Quality\", \"value\": 0.5}.",
        schema("{" FA_WINDOW_WIDGET R"(
          "value":{"description":"The value, as the widget reports it in an event."}
        })",
               R"(["window","value"])"),
        [action](const Json& a) {
            return action(a, [&a](Session& s, const std::string& id) -> Result<void> {
                const Result<toolui::InputResult> done = toolui::registry_set(s.ui, id, a.at("value"));
                if (!done) return done.error();
                return {};
            });
        });

    add("window_test.close", false, "Close a window opened with window_test.open.", "Returns {closed}.",
        schema(R"({"window":{"type":"string","description":"The window."}})", R"(["window"])"), [all](const Json& a) {
            const Busy busy(*all);
            return Json{{"closed", all->open.erase(a.at("window").get<std::string>()) > 0}};
        });
}

}  // namespace fa
