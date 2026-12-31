// The JavaScript of a project's windows (fa/tooling/window_runtime.h): no editor, no toolkit.
#include <doctest.h>

#include <atomic>
#include <chrono>
#include <condition_variable>
#include <filesystem>
#include <map>
#include <mutex>
#include <string>
#include <thread>
#include <vector>

#include "fa/tooling/window_runtime.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"

using fa::Json;
using fa::scan_window_head;
using fa::WindowCall;
using fa::WindowEvent;
using fa::WindowLimits;
using fa::WindowReply;
using fa::WindowRuntime;
using fa::WindowSource;
using fa::WindowState;

namespace {

// What the window's commands reach: each is noted; "wait" holds until release() or the window stops waiting.
struct Commands {
    std::mutex mutex;
    std::condition_variable cv;
    std::vector<std::pair<std::string, Json>> calls;
    std::vector<std::shared_ptr<const void>> causes;
    bool released = false;
    bool waiting = false;

    WindowCall fn() {
        return [this](const std::string& name, const Json& args, const std::shared_ptr<const void>& cause,
                      std::uint64_t, std::atomic<bool>& cancel) {
            std::unique_lock lock(mutex);
            calls.emplace_back(name, args);
            causes.push_back(cause);
            if (name == "refuse") return WindowReply{false, {}, "not allowed here", "Ask for less."};
            if (name == "wait") {
                waiting = true;
                cv.notify_all();
                while (!released && !cancel.load()) cv.wait_for(lock, std::chrono::milliseconds(5));
                waiting = false;
            }
            return WindowReply{true, Json{{"n", calls.size()}, {"got", args}}, "", ""};
        };
    }
    bool wait_waiting() {
        std::unique_lock lock(mutex);
        return cv.wait_for(lock, std::chrono::seconds(20), [&] { return waiting; });
    }
    void release() {
        const std::lock_guard lock(mutex);
        released = true;
        cv.notify_all();
    }
    std::size_t count() {
        const std::lock_guard lock(mutex);
        return calls.size();
    }
};

WindowSource source(std::string text, bool trusted = true) {
    WindowSource s;
    s.path = "tools/windows/t.js";
    s.text = std::move(text);
    s.trusted = [trusted] { return trusted; };
    return s;
}

struct Window {
    Commands commands;
    WindowRuntime runtime;
    explicit Window(const std::string& text, WindowLimits limits = {}, bool trusted = true,
                    std::shared_ptr<const Json> typed = nullptr, std::filesystem::path root = {})
        : runtime(
              [&] {
                  WindowSource s = source(text, trusted);
                  s.root = std::move(root);
                  return s;
              }(),
              std::move(typed), commands.fn(), {}, nullptr, limits) {
        REQUIRE(runtime.wait_idle(30));
    }
    WindowState send(const std::string& path, const std::string& event, Json value = nullptr) {
        runtime.send(WindowEvent{path, event, std::move(value), false, nullptr});
        REQUIRE(runtime.wait_idle(30));
        return runtime.state();
    }
    WindowState state() { return runtime.state(); }
};

const Json* node(const WindowState& s, const std::string& id) {
    if (!s.tree) return nullptr;
    std::vector<const Json*> stack{s.tree.get()};
    while (!stack.empty()) {
        const Json* n = stack.back();
        stack.pop_back();
        if (!n->is_object()) continue;
        if (n->value("id", "") == id) return n;
        if (n->contains("children"))
            for (const Json& c : (*n)["children"]) stack.push_back(&c);
    }
    return nullptr;
}

Json prop_of(const WindowState& s, const std::string& id, const char* name) {
    const Json* n = node(s, id);
    if (!n || !n->contains("props") || !(*n)["props"].contains(name)) return {};
    return (*n)["props"][name];
}

constexpr const char* kCounter = R"js(
export default {
  title: { en: "Counter", es: "Contador" },
  minSize: [320, 200],
  state: { presses: 0, last: "" },
  view(ctx) {
    return { kind: "column", id: "root", children: [
      { kind: "text", id: "count", props: { text: String(ctx.state.presses) + " " + ctx.state.last } },
      { kind: "button", id: "add", name: "Add" },
      { kind: "textField", id: "name", name: "Name", props: { value: "" } },
      { kind: "column", id: "group", children: [{ kind: "button", id: "ask", name: "Ask" }] },
    ] };
  },
  on: {
    add(ev, ctx) { ctx.state.presses++; ctx.state.last = ev.path + ":" + ev.event; },
    "root/group/ask"(ev, ctx) { ctx.state.last = "n" + ctx.call("do.it", { name: ctx.values.name }).n; },
    "*"(ev, ctx) { ctx.state.last = ev.id + "=" + ev.value; },
  },
};
)js";

}  // namespace

TEST_CASE("project windows: a window's tree, title and events") {
    Window w(kCounter);
    WindowState s = w.state();
    REQUIRE_FALSE(s.fault);
    REQUIRE(s.tree);
    CHECK(s.title == Json{{"en", "Counter"}, {"es", "Contador"}});
    REQUIRE(s.minSize);
    CHECK((*s.minSize)[0] == 320.0f);
    CHECK(prop_of(s, "count", "text") == "0 ");

    s = w.send("root/add", "press");
    CHECK(prop_of(s, "count", "text") == "1 root/add:press");
    // An event that changes nothing keeps the revision, so the editor builds nothing for it.
    const std::uint64_t revision = s.revision;
    const std::shared_ptr<const Json> tree = s.tree;
    s = w.send("root/nothing", "dismiss");
    CHECK(prop_of(s, "count", "text") == "1 nothing=null");
    s = w.send("root/nothing", "dismiss");
    CHECK(s.revision == revision + 1);
    CHECK(s.tree != tree);
    const std::uint64_t same = s.revision;
    s = w.send("root/nothing", "dismiss");
    CHECK(s.revision == same);
}

TEST_CASE("project windows: commands go out with their cause and refusals stop the window with where and how") {
    Window w(kCounter);
    w.send("root/name", "set", "Ada");
    auto cause = std::make_shared<const int>(7);
    w.runtime.send(WindowEvent{"root/group/ask", "press", nullptr, false, cause});
    REQUIRE(w.runtime.wait_idle(30));
    REQUIRE(w.commands.count() == 1);
    CHECK(w.commands.calls[0].first == "do.it");
    CHECK(w.commands.calls[0].second == Json{{"name", "Ada"}});
    CHECK(w.commands.causes[0] == cause);
    CHECK(prop_of(w.state(), "count", "text") == "0 n1");

    Window bad(R"js(
export default {
  view() { return { kind: "button", id: "go", name: "Go" }; },
  on: { go() { fa.call("refuse", {}); } },
};
)js");
    const WindowState s = bad.send("go", "press");
    REQUIRE(s.fault);
    CHECK(s.fault->message.find("refuse: not allowed here") != std::string::npos);
    CHECK(s.fault->where.starts_with("tools/windows/t.js:4"));
    CHECK(s.fault->hint == "Ask for less.");
    CHECK_FALSE(s.fault->stoppedByPerson);
    // Stopped: nothing runs until it is loaded again.
    bad.send("go", "press");
    CHECK(bad.commands.count() == 1);
    bad.runtime.reload(source(kCounter), nullptr);
    REQUIRE(bad.runtime.wait_idle(30));
    CHECK_FALSE(bad.state().fault);
}

TEST_CASE("project windows: what was typed stays through a reload until the code gives another value") {
    const std::string text = R"js(
export default {
  state: { forced: "", n: 0 },
  view(ctx) {
    return { kind: "column", id: "root", children: [
      { kind: "textField", id: "a", name: "A", props: { value: ctx.state.forced } },
      { kind: "textField", id: "b", name: "B" },
      { kind: "text", id: "n", props: { text: "v1 " + ctx.values.b } },
    ] };
  },
  on: { force(ev, ctx) { ctx.state.forced = "by code"; } },
};
)js";
    Window w(text);
    w.send("root/a", "change", "typed a");
    w.send("root/b", "set", "typed b");
    WindowState s = w.state();
    CHECK(prop_of(s, "a", "value") == "typed a");
    CHECK(prop_of(s, "b", "value") == "typed b");
    REQUIRE(s.typed);
    CHECK((*s.typed)["root/a"] == "typed a");

    std::string second = text;
    second.replace(second.find("v1 "), 3, "v2 ");
    w.runtime.reload(source(second), nullptr);
    REQUIRE(w.runtime.wait_idle(30));
    s = w.state();
    CHECK(prop_of(s, "a", "value") == "typed a");
    CHECK(prop_of(s, "b", "value") == "typed b");
    CHECK(prop_of(s, "n", "text") == "v2 typed b");

    // A window opened again gets what was typed before.
    Window again(text, {}, true, s.typed);
    CHECK(prop_of(again.state(), "a", "value") == "typed a");

    s = w.send("root/force", "press");
    CHECK(prop_of(s, "a", "value") == "by code");
    CHECK_FALSE(s.typed->contains("root/a"));
    // A password is handed to the code and not kept.
    w.runtime.send(WindowEvent{"root/b", "set", "secret", true, nullptr});
    REQUIRE(w.runtime.wait_idle(30));
    CHECK((*w.state().typed)["root/b"] == "typed b");
}

TEST_CASE("project windows: a list that says how many rows it has is asked for those in sight") {
    Window w(R"js(
export default {
  state: { asked: [], chosen: -1 },
  view(ctx) {
    return { kind: "column", id: "root", children: [
      { kind: "text", id: "t", props: { text: ctx.state.chosen + " of " + ctx.state.asked.join(",") } },
      { kind: "list", id: "rows", name: "Rows", props: { count: 100000 } },
    ] };
  },
  rows: {
    rows(first, n, ctx) {
      ctx.state.asked.push(first + "+" + n);
      return Array.from({ length: n }, (_, i) => "row " + (first + i));
    },
  },
  on: { rows(ev, ctx) { ctx.state.chosen = ev.value + 1; } },
};
)js");
    WindowState s = w.state();
    REQUIRE_FALSE(s.fault);
    CHECK(prop_of(s, "rows", "first") == 0);
    CHECK(prop_of(s, "rows", "items").size() == 200);
    s = w.send("root/rows", "range", Json{{"first", 50000}, {"count", 60}});
    CHECK(prop_of(s, "rows", "first") == 50000);
    REQUIRE(prop_of(s, "rows", "items").size() == 60);
    CHECK(prop_of(s, "rows", "items")[0].value("name", "") == "row 50000");
    CHECK(prop_of(s, "rows", "items")[0].value("id", "") == "50000");
    // The end, and more than a range may be.
    s = w.send("root/rows", "range", Json{{"first", 99990}, {"count", 5000}});
    CHECK(prop_of(s, "rows", "items").size() == 10);
    // Of such a list an event tells the row's place, as a number.
    s = w.send("root/rows", "set", "99995");
    CHECK(prop_of(s, "t", "text").get<std::string>().starts_with("99996 of "));
}

TEST_CASE("project windows: an untrusted project's window runs only when it asks for {read, state}") {
    const std::string wide = R"js(
fa.call("top.level", {});
export default { view() { return { kind: "text", id: "t", props: { text: "x" } }; } };
)js";
    Window w(wide, {}, false);
    WindowState s = w.state();
    REQUIRE(s.fault);
    CHECK(s.fault->message.find("not trusted") != std::string::npos);
    CHECK(s.fault->message.find("writeProject") != std::string::npos);
    CHECK_FALSE(s.fault->hint.empty());
    CHECK(w.commands.count() == 0);  // none of its code ran
    CHECK_FALSE(s.tree);

    Window trusted(wide, {}, true);
    CHECK_FALSE(trusted.state().fault);
    CHECK(trusted.commands.count() == 1);

    Window narrow(R"js(
export default { readOnly: true, view() { return { kind: "text", id: "t", props: { text: "x" } }; } };
)js",
                  {}, false);
    CHECK_FALSE(narrow.state().fault);
    CHECK(narrow.state().tree);
}

TEST_CASE("project windows: a mistake names the file and the line, and says what a window is") {
    const auto fault_of = [](const std::string& text, WindowLimits limits = {}) {
        Window w(text, limits);
        const WindowState s = w.state();
        REQUIRE(s.fault);
        return *s.fault;
    };
    auto f = fault_of("export default {\n  view() {\n    return )\n  }\n};\n");
    CHECK(f.where.starts_with("tools/windows/t.js:3"));
    f = fault_of("export default {\n  view(ctx) {\n    return ctx.nothing.here;\n  }\n};\n");
    CHECK(f.where.starts_with("tools/windows/t.js:3"));
    f = fault_of("export default { run(args) { return 1; } };");
    CHECK(f.message.find("this is a tool, not a window") != std::string::npos);
    CHECK(f.hint.find("view(ctx)") != std::string::npos);
    f = fault_of("export const x = 1;");
    CHECK(f.message.find("no default export") != std::string::npos);
    f = fault_of("export default { view() {} };");
    CHECK(f.message.find("nothing") != std::string::npos);
    f = fault_of("export default { async view() { await new Promise(() => {}); } };");
    CHECK(f.message.find("never comes") != std::string::npos);
    f = fault_of("export default { view() { const a = { kind: 'column', id: 'r' }; a.children = [a]; return a; } };");
    CHECK(f.message.find("circular") != std::string::npos);
    // Imports stay in the project.
    f = fault_of("import x from '../../../outside.js'; export default { view() { return x; } };");
    CHECK(f.message.find("leaves the project") != std::string::npos);
    f = fault_of("import x from 'fs'; export default { view() { return x; } };");
    CHECK(f.message.find("relative path") != std::string::npos);
}

TEST_CASE("project windows: a window imports files of its project") {
    const auto made = fa::fs::make_temp_dir("fa_window_import");
    REQUIRE(made.ok());
    const std::filesystem::path root = made.value();
    std::filesystem::create_directories(root / "tools" / "windows" / "lib");
    REQUIRE(fa::fs::write_text(fa::fs::path_to_utf8(root / "tools" / "windows" / "lib" / "words.js"),
                               "export const word = 'imported';")
                .ok());
    {
        Window w("import { word } from './lib/words.js';\n"
                 "export default { view() { return { kind: 'text', id: 't', props: { text: word } }; } };",
                 {}, true, nullptr, root);
        CHECK(prop_of(w.state(), "t", "text") == "imported");
    }
    std::error_code ec;
    std::filesystem::remove_all(root, ec);
}

TEST_CASE("project windows: limits of time, memory, commands and the tree") {
    WindowLimits quick;
    quick.memoryBytes = std::size_t(16) << 20;
    quick.nodes = 50;
    quick.depth = 5;
    quick.textBytes = 1000;
    quick.treeBytes = std::size_t(64) << 10;
    quick.callsPerMessage = 20;
    // The processor time of an event is cut short only for the loops: the others reach their own limit, and filling
    // the memory takes longer than that on a slow build.
    WindowLimits loop = quick;
    loop.cpuSeconds = 0.2;
    const auto window = [&](const std::string& body) { return "export default { view(ctx) { " + body + " } };"; };
    const auto fault_of = [&](const std::string& text, const WindowLimits* limits = nullptr) {
        Window w(text, limits ? *limits : quick);
        const WindowState s = w.state();
        REQUIRE(s.fault);
        return *s.fault;
    };
    auto f = fault_of(window("for (;;) {}"), &loop);
    CHECK(f.message.find("processor time") != std::string::npos);
    CHECK(f.where.find("tools/windows/t.js") != std::string::npos);
    f = fault_of(window("const a = []; for (;;) a.push('x'.repeat(100000) + a.length);"));
    CHECK(f.message.find("memory") != std::string::npos);
    f = fault_of(window("for (;;) fa.call('look', {});"));
    CHECK(f.message.find("more than 20 commands") != std::string::npos);
    f = fault_of(window("return { kind: 'column', id: 'r', children: Array.from({ length: 80 }, (_, i) => "
                        "({ kind: 'text', id: 't' + i })) };"));
    CHECK(f.message.find("more than 50 nodes") != std::string::npos);
    CHECK(f.where.find(" r/t49") != std::string::npos);
    f = fault_of(window("let n = { kind: 'column', id: 'leaf' }; for (let i = 0; i < 8; i++) "
                        "n = { kind: 'column', id: 'c' + i, children: [n] }; return n;"));
    CHECK(f.message.find("5 nodes deep") != std::string::npos);
    CHECK(f.where.find("c7/c6/c5/c4/c3/c2") != std::string::npos);
    f = fault_of(window("return { kind: 'text', id: 't', props: { text: 'x'.repeat(2000) } };"));
    CHECK(f.message.find("longer than 1000 bytes") != std::string::npos);
    f = fault_of(window("return { kind: 'text', id: 't', props: { text: 'x'.repeat(200000) } };"));
    CHECK(f.message.find("bytes") != std::string::npos);
    f = fault_of(window("let a = []; for (let i = 0; i < 40; i++) a = [a]; return { kind: 'text', id: 't', d: a };"));
    CHECK(f.message.find("deep") != std::string::npos);
    f = fault_of(window("const g = () => g() + 1; return g();"));
    CHECK(f.hint.find("calls itself") != std::string::npos);
    // The catch of the code does not hold a window that ran out of time.
    f = fault_of(window("try { for (;;) {} } catch (e) { for (;;) {} }"), &loop);
    CHECK(f.message.find("processor time") != std::string::npos);
}

TEST_CASE("project windows: Stop ends a loop and a wait, and closing does not wait for them") {
    const std::string text = R"js(
export default {
  view() { return { kind: "column", id: "r", children: [{ kind: "button", id: "go", name: "Go" }] }; },
  on: {
    go() { try { fa.call("wait", {}); } catch (e) {} for (;;) {} },
    spin() { fa.call("spinning", {}); for (;;) {} },
  },
};
)js";
    WindowLimits long_;
    long_.cpuSeconds = 600;
    {
        Window w(text, long_);
        w.runtime.send(WindowEvent{"r/go", "press", nullptr, false, nullptr});
        REQUIRE(w.commands.wait_waiting());
        CHECK(w.state().busy);
        w.runtime.stop();
        REQUIRE(w.runtime.wait_idle(30));
        const WindowState s = w.state();
        REQUIRE(s.fault);
        CHECK(s.fault->stoppedByPerson);
        CHECK_FALSE(s.busy);
    }
    {
        Window w(text, long_);
        w.runtime.send(WindowEvent{"r/spin", "press", nullptr, false, nullptr});
        while (w.commands.count() == 0) std::this_thread::yield();
        w.runtime.stop();
        REQUIRE(w.runtime.wait_idle(30));
        REQUIRE(w.state().fault);
        CHECK(w.state().fault->stoppedByPerson);
    }
    for (const char* press : {"r/go", "r/spin"}) {
        Commands commands;
        auto runtime = std::make_unique<WindowRuntime>(source(text), nullptr, commands.fn(), std::function<void()>{},
                                                       nullptr, long_);
        REQUIRE(runtime->wait_idle(30));
        runtime->send(WindowEvent{press, "press", nullptr, false, nullptr});
        while (commands.count() == 0) std::this_thread::yield();
        const auto from = std::chrono::steady_clock::now();
        runtime.reset();
        // The destructor waits 100 ms at most; the margin is the scheduler's on a loaded machine.
        CHECK(std::chrono::steady_clock::now() - from < std::chrono::seconds(1));
        commands.release();
    }
}

TEST_CASE("project windows: an import does not leave the project through a link, and a pinned one holds its text") {
    const auto made = fa::fs::make_temp_dir("fa_window_links");
    REQUIRE(made.ok());
    const std::filesystem::path base = made.value(), root = base / "project";
    std::filesystem::create_directories(root / "tools" / "windows");
    REQUIRE(fa::fs::write_text(fa::fs::path_to_utf8(base / "outside.js"), "export const word = 'outside';").ok());
    REQUIRE(
        fa::fs::write_text(fa::fs::path_to_utf8(root / "tools" / "windows" / "lib.js"), "export const word = 'inside';")
            .ok());
    const char* text = "import { word } from './lib.js';\n"
                       "export default { view() { return { kind: 'text', id: 't', props: { text: word } }; } };";
    const auto run = [&](std::shared_ptr<const std::map<std::string, std::string>> modules) {
        Commands commands;
        WindowSource s = source(text);
        s.root = root;
        s.modules = std::move(modules);
        WindowRuntime runtime(std::move(s), nullptr, commands.fn(), {}, nullptr);
        REQUIRE(runtime.wait_idle(30));
        return runtime.state();
    };
    using Modules = std::map<std::string, std::string>;
    const auto pin = [](const std::string& content) {
        return std::make_shared<const Modules>(Modules{{"tools/windows/lib.js", fa::sha256_hex(content)}});
    };
    CHECK(prop_of(run(pin("export const word = 'inside';")), "t", "text") == "inside");
    for (const auto& modules : {pin("export const word = 'other';"), std::make_shared<const Modules>()}) {
        const WindowState s = run(modules);
        REQUIRE(s.fault);
        CHECK(s.fault->message.find("not as it was") != std::string::npos);
    }

    std::error_code ec;
    std::filesystem::remove(root / "tools" / "windows" / "lib.js", ec);
    std::filesystem::create_symlink(base / "outside.js", root / "tools" / "windows" / "lib.js", ec);
    if (!ec) {  // not every Windows account may make a link
        const WindowState s = run(nullptr);
        REQUIRE(s.fault);
        CHECK(s.fault->message.find("leads out of the project") != std::string::npos);
    }
    std::filesystem::remove_all(base, ec);
}

namespace {

constexpr const char* kQueued = R"js(
export default {
  view() { return { kind: "column", id: "root", children: [
    { kind: "button", id: "hold", name: "Hold" }, { kind: "button", id: "tap", name: "Tap" },
    { kind: "textField", id: "note", name: "Note", props: { value: "" } } ] }; },
  on: {
    hold(ev, ctx) { ctx.call("wait", {}); },
    tap(ev, ctx) { ctx.call("tap", {}); },
    note(ev, ctx) { if (ev.event === "commit") { ctx.call("wait", {}); ctx.call("noted", { v: ev.value }); } },
  },
};
)js";

WindowEvent event_of(const char* path, const char* event, Json value = nullptr) {
    return WindowEvent{path, event, std::move(value), false, nullptr};
}

std::vector<std::string> names_of(Commands& commands) {
    const std::lock_guard lock(commands.mutex);
    std::vector<std::string> names;
    for (const auto& [name, args] : commands.calls) names.push_back(name);
    return names;
}

}  // namespace

TEST_CASE("project windows: a commit waits however full the queue is") {
    WindowLimits limits;
    limits.queued = 2;
    Window w(kQueued, limits);
    w.runtime.send(event_of("root/hold", "click"));
    REQUIRE(w.commands.wait_waiting());
    for (int i = 0; i < 4; ++i) w.runtime.send(event_of("root/tap", "click"));
    w.runtime.send(event_of("root/note", "commit", "kept"));
    w.commands.release();
    REQUIRE(w.runtime.wait_idle(30));
    CHECK(names_of(w.commands) == std::vector<std::string>{"wait", "tap", "tap", "wait", "noted"});
}

TEST_CASE("project windows: of what waited a reload keeps the commits, and a commit that runs is let finish") {
    {
        Window w(kQueued);
        w.runtime.send(event_of("root/hold", "click"));
        REQUIRE(w.commands.wait_waiting());
        w.runtime.send(event_of("root/tap", "click"));
        w.runtime.send(event_of("root/note", "commit", "kept"));
        w.runtime.reload(source(kQueued), nullptr);  // ends what runs, a click, while both still wait
        w.commands.release();
        REQUIRE(w.runtime.wait_idle(30));
        CHECK(names_of(w.commands) == std::vector<std::string>{"wait", "wait", "noted"});
    }
    {
        Window w(kQueued);
        w.runtime.send(event_of("root/note", "commit", "running"));
        REQUIRE(w.commands.wait_waiting());
        w.runtime.reload(source(kQueued), nullptr);
        w.commands.release();
        REQUIRE(w.runtime.wait_idle(30));
        CHECK(names_of(w.commands) == std::vector<std::string>{"wait", "noted"});
    }
}

TEST_CASE("project windows: a saved file replaces a window that is in a loop") {
    WindowLimits long_;
    long_.cpuSeconds = 600;
    Commands commands;
    WindowRuntime runtime(source("export default { view() { fa.call('started', {}); for (;;) {} } };"), nullptr,
                          commands.fn(), {}, nullptr, long_);
    while (commands.count() == 0) std::this_thread::yield();
    runtime.reload(source("export default { view() { return { kind: 'text', id: 'new' }; } };"), nullptr);
    REQUIRE(runtime.wait_idle(30));
    const WindowState s = runtime.state();
    CHECK_FALSE(s.fault);
    REQUIRE(s.tree);
    CHECK((*s.tree)["id"] == "new");
}

TEST_CASE("project windows: the title and size of a file are read without running it") {
    const auto head = scan_window_head(R"js(
// title: "not this"
const title = "nor this";
export default {
  view() { return { kind: "text", id: "t", props: { title: "nor this either" } }; },
  minSize: [ 400 , 300 ],
  title: "Level \"tools\"",
};
)js");
    CHECK(head.title == "Level \"tools\"");
    REQUIRE(head.minSize);
    CHECK((*head.minSize)[1] == 300.0f);
    CHECK(scan_window_head("export default { title: { en: 'A', 'es': 'B' } };").title ==
          Json{{"en", "A"}, {"es", "B"}});
    CHECK(scan_window_head("export default { title: name };").title.is_null());
    CHECK(scan_window_head("export default window;").title.is_null());
    CHECK(scan_window_head("export default { title: `x ${y}` };").title.is_null());
}

namespace {
constexpr const char* kJob = R"js(
export default {
  state: { done: 0, stopping: false },
  view(ctx) { return { kind: "column", id: "r", children: [
    { kind: "button", id: "start", name: "Start" }, { kind: "button", id: "halt", name: "Halt" },
    { kind: "text", id: "said", props: { text: String(ctx.state.done) } },
  ] }; },
  on: {
    start(ev, ctx) { ctx.state.done = 0; ctx.state.stopping = false; ctx.post("part", 3); },
    halt(ev, ctx) { ctx.state.stopping = true; },
    part(ev, ctx) {
      if (ctx.state.stopping) return;
      ctx.call(ctx.state.done === 0 ? "wait" : "do.part", { event: ev.event });
      ctx.state.done++;
      if (ctx.state.done < ev.value) ctx.post("part", ev.value);
    },
  },
};
)js";
}  // namespace

TEST_CASE("project windows: ctx.post does a job in parts, and a press comes between two of them") {
    Window w(kJob);
    auto cause = std::make_shared<const int>(7);
    w.commands.release();
    w.runtime.send(WindowEvent{"r/start", "press", nullptr, false, cause});
    REQUIRE(w.runtime.wait_idle(30));
    CHECK(prop_of(w.state(), "said", "text") == "3");
    REQUIRE(w.commands.count() == 3);
    CHECK(w.commands.calls[1].second == Json{{"event", "post"}});
    for (const auto& by : w.commands.causes) CHECK(by == cause);  // whoever pressed, for every part

    Window held(kJob);
    held.runtime.send(WindowEvent{"r/start", "press", nullptr, false, nullptr});
    REQUIRE(held.commands.wait_waiting());
    CHECK(held.state().busy);
    held.runtime.send(WindowEvent{"r/halt", "press", nullptr, false, nullptr});
    held.commands.release();
    REQUIRE(held.runtime.wait_idle(30));
    CHECK(prop_of(held.state(), "said", "text") == "1");
    CHECK(held.commands.count() == 1);
    CHECK_FALSE(held.state().busy);
}

TEST_CASE("project windows: ctx.post has an end, is not for view(ctx), and a post nobody takes is told") {
    WindowLimits few;
    few.posts = 5;
    Window endless(R"js(
export default {
  state: { n: 0 },
  open(ctx) { ctx.post("tick"); },
  view(ctx) { return { kind: "text", id: "n", props: { text: String(ctx.state.n) } }; },
  on: { tick(ev, ctx) { ctx.state.n++; ctx.post("tick"); } },
};
)js",
                   few);
    WindowState s = endless.state();
    REQUIRE(s.fault);
    CHECK(s.fault->message == "posted to itself 5 times in a row");

    Window drawing(R"js(
export default { view(ctx) { ctx.post("x"); return { kind: "text", id: "n", props: { text: "" } }; } };
)js");
    s = drawing.state();
    REQUIRE(s.fault);
    CHECK(s.fault->message.find("view(ctx)") != std::string::npos);

    Window lost(R"js(
export default {
  view() { return { kind: "button", id: "go", name: "Go" }; },
  on: { go(ev, ctx) { ctx.post("stpe"); }, step() {} },
};
)js");
    s = lost.send("go", "press");
    REQUIRE_FALSE(s.fault);
    REQUIRE(s.warnings.size() == 1);
    CHECK(s.warnings[0].find("ctx.post(\"stpe\") has no handler") != std::string::npos);
    CHECK(s.warnings[0].find("step") != std::string::npos);
}
