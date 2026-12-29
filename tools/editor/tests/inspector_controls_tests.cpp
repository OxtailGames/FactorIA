// A project's own controls in the Inspector and its own actions (project_controls.h), through the editor's frames.
// No window: the frames are run by hand. The measures at the top are of the Inspector with no project file.
#include <doctest.h>

#include <algorithm>
#include <chrono>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <memory>
#include <random>
#include <string>
#include <thread>
#include <utility>
#include <vector>

#include "ai_runs.h"
#include "editor_internal.h"
#include "fa/authoring/authoring.h"
#include "fa_test_paths.h"
#include "file_kinds.h"
#include "fa/toolui/registry.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components.h"
#include "fa/tooling/project_fs.h"
#include "fa/tooling/project_trust.h"
#include "fa/tooling/tooling.h"
#include "settings_dock.h"

using namespace fa;
using namespace fa::editor;
using fa::toolui::InputEvent;

namespace {

namespace stdfs = std::filesystem;

void put(const stdfs::path& file, const std::string& text) {
    stdfs::create_directories(file.parent_path());
    std::ofstream(file, std::ios::binary) << text;
}

// A project of `count` entities e0, e1... with the same components, and the editor on it.
struct Rig {
    stdfs::path dir;
    std::unique_ptr<Editor> ed;
    double clock = 1.0;

    // `files`: {path in the project, text}, written before the editor looks.
    explicit Rig(int count, const std::vector<std::pair<std::string, std::string>>& files = {}, bool trusted = true) {
        dir = stdfs::temp_directory_path() / ("fa_controls_" + std::to_string(std::random_device{}()));
        stdfs::remove_all(dir);
        put(dir / "factoria.json",
            R"({"format":"factoria.project/1","name":"Controls","id":"com.example.controls","mainScene":"scenes/main.scene.json"})");
        std::string scene = R"({"format":"factoria.scene/1","entities":[)";
        for (int i = 0; i < count; ++i)
            scene += std::string(i ? "," : "") + R"({"id":"e)" + std::to_string(i) +
                     R"(","components":{"Transform":{"position":[)" + std::to_string(i) +
                     R"(,0,0]},"MeshRenderer":{}}})";
        put(dir / "scenes/main.scene.json", scene + "]}");
        for (const auto& [path, text] : files) put(dir / path, text);
        ed = std::make_unique<Editor>(EditorOptions{});
        ed->autotest_ = true;  // the layout file stays inside the project
        ed->engine_ = std::make_unique<Engine>();
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = false;
        c.hotReload = false;
        c.editorMode = true;
        std::string err;
        REQUIRE_MESSAGE(ed->engine_->init(c, nullptr, &err), err);
        register_fs_commands(ed->engine_->commands(), dir.generic_string());
        ed->projectDir_ = dir.generic_string();
        ed->sync_scene_path();
        if (trusted) {
            REQUIRE(grant_project_trust(dir, TrustMode::Folder).ok());
            ed->trustVerifiedDir_ = ed->projectDir_;
        }
        ed->build_shell();
        ed->showInspector_ = true;
        ed->open_panel("inspector");
        settle();
        ed->shell_->layout().maximize("inspector");
        settle();
    }
    // Frames until no file is being looked at and no control has anything left to run. The wait for the threads is
    // bounded far above what they take.
    void settle() {
        for (int i = 0; i < 3; ++i) frame();
        const auto end = std::chrono::steady_clock::now() + std::chrono::seconds(60);
        while (ed->projectWindows_ && !ed->projectWindows_->idle() && std::chrono::steady_clock::now() < end) {
            std::this_thread::sleep_for(std::chrono::milliseconds(1));
            frame();
        }
        for (int i = 0; i < 4; ++i) frame();
    }
    void reread() {
        ed->projectWindows_->look_again();
        settle();
    }

    toolui::Ui& ui() { return ed->shell_->ui(); }
    // The node whose id ends so.
    const toolui::Node* node(const std::string& end) {
        for (const toolui::Node& n : ui().nodes())
            if (std::string_view(n.id).ends_with(end)) return &n;
        return nullptr;
    }
    bool has(const std::string& end) { return node(end) != nullptr; }
    std::string said(const std::string& end) {
        const toolui::Node* n = node(end);
        if (!n) return "(no node " + end + ")";
        if (!n->name.empty()) return n->name;
        return n->value.is_string() ? n->value.get<std::string>() : n->value.dump();
    }
    void send(const InputEvent& event) {
        (void)ui().feed(event);
        frame();
    }
    // A press where the node is, by hand or by a chat's agent. What it starts is run.
    void click(const std::string& end) {
        INFO(end);
        const toolui::Node* n = node(end);
        REQUIRE(n);
        const Vec2 at{n->rect.x + n->rect.w * 0.5f, n->rect.y + n->rect.h * 0.5f};
        clock += 2.0;
        send(InputEvent::move(at.x, at.y, clock));
        send(InputEvent::down(at.x, at.y, clock));
        send(InputEvent::up(at.x, at.y, clock + 0.05));
        settle();
    }
    void select(const std::vector<std::string>& ids) {
        ed->select_ids(ids, ids.front());
        settle();
    }
    // The action's entry among those offered in `where` for the selection, or for `target`.
    std::vector<toolui::menus::Item> offered(const std::string& where) {
        return ed->projectWindows_->action_items(where, ed->projectWindows_->selection_target());
    }
    bool offers(const std::string& where, const std::string& name) {
        const std::vector<toolui::menus::Item> items = offered(where);
        return std::any_of(items.begin(), items.end(), [&](const auto& i) { return i.atName == "action:" + name; });
    }
    void run(const std::string& where, const std::string& name) {
        for (const toolui::menus::Item& item : offered(where))
            if (item.atName == "action:" + name) {
                REQUIRE_MESSAGE(item.enabled, item.reason);
                item.action();
                settle();
                return;
            }
        FAIL("not offered: " << name);
    }
    std::string told() const { return ed->toasts_.empty() ? std::string() : ed->english(ed->toasts_.back().text); }
    const MeshRenderer& mesh(const std::string& id) { return *ed->world().get<MeshRenderer>(ed->world().find(id)); }
    void set(const std::string& id, const std::string& component, const Json& fields) {
        const CommandResult r = ed->engine_->commands().call(
            "scene.set_component", Json{{"id", id}, {"component", component}, {"fields", fields}});
        REQUIRE_MESSAGE(r.ok, r.error.dump());
    }
    ~Rig() {
        ed->projectWindows_.reset();
        ed->shell_.reset();
        ed->engine_->shutdown();
        ed.reset();
        std::error_code ignored;
        stdfs::remove_all(dir, ignored);
    }

    // The toolkit's part of the editor's frame. Returns how long it took, in milliseconds.
    double frame() {
        const auto from = std::chrono::steady_clock::now();
        ed->wakes_.begin_frame(ed->time_ += 1.0 / 60.0);
        ++ed->uiFrame_;
        auto flags = ed->panel_flags();
        ed->shell_->sync(flags);
        if (ed->projectWindows_) ed->projectWindows_->frame();
        ed->sync_inspector();
        ed->shell_->begin(1280, 800, 1.0f, 0.0f);
        ed->shell_->declare_dock();
        ed->declare_status_bar();
        ed->shell_->end(flags);
        if (ed->projectWindows_) ed->projectWindows_->events();
        ed->queue_.pump([this](const std::string& name, const Json& args) { return ed->run_queued(name, args); }, 10.0);
        return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - from).count();
    }
};

double median(std::vector<double> v) {
    std::sort(v.begin(), v.end());
    return v.empty() ? 0.0 : v[v.size() / 2];
}

}  // namespace

TEST_CASE("inspector controls: the cost of the plain Inspector with no project file") {
    Rig rig(200);
    REQUIRE(rig.ed->shell_->shown("inspector"));
    std::vector<std::string> first, second;
    for (int i = 0; i < 100; ++i) {
        first.push_back("e" + std::to_string(i));
        second.push_back("e" + std::to_string(i + 100));
    }
    std::vector<double> one, many, still;
    for (int i = 0; i < 40; ++i) {
        rig.ed->select_id(i % 2 ? "e1" : "e0");
        one.push_back(rig.frame());
    }
    for (int i = 0; i < 20; ++i) {
        const std::vector<std::string>& ids = i % 2 ? second : first;
        rig.ed->select_ids(ids, ids.front());
        many.push_back(rig.frame());
    }
    for (int i = 0; i < 40; ++i) still.push_back(rig.frame());
    MESSAGE("frame after selecting one entity: " << median(one) << " ms; after selecting 100: " << median(many)
                                                 << " ms; a frame with 100 selected: " << median(still) << " ms");
    // Far above what it takes (a safety net, not the budget).
    CHECK(median(one) < 200.0);
    CHECK(median(many) < 400.0);
}

namespace {

constexpr const char* kDial = R"js(
export default {
  for: "MeshRenderer",
  fields: ["roughness", "metallic"],
  view(ctx) {
    if (ctx.values.roughness === 0.875) while (true) {}
    if (ctx.values.roughness === 0.625) throw new Error("no dial for this");
    return { kind: "column", id: "root", children: [
      { kind: "text", id: "rough", props: { text: "rough " + ctx.values.roughness +
          (ctx.mixed.includes("roughness") ? " mixed " : " ") + ctx.ids.join(",") } },
      { kind: "button", id: "up", name: "Up" },
      { kind: "button", id: "both", name: "Both" },
      { kind: "button", id: "try", name: "Try" },
      { kind: "field", id: "metallic" },
    ] };
  },
  on: {
    up(ev, ctx) { ctx.set("roughness", 0.25); },
    both(ev, ctx) { ctx.set("roughness", 0.75); ctx.set("metallic", 0.5); },
    try(ev, ctx) { ctx.preview("roughness", 0.125); },
  },
};
)js";

const std::string kDialRough = "/ctl-dial-MeshRenderer/tree/root/rough";
const std::string kDialUp = "/ctl-dial-MeshRenderer/tree/root/up";
const std::string kPlainRough = "/c-MeshRenderer/roughness";
const std::string kPlainMetal = "/c-MeshRenderer/metallic";

}  // namespace

TEST_CASE("inspector controls: a control stands for its fields and writes to the selection as one step of Undo") {
    Rig rig(3, {{"tools/inspector/dial.js", kDial}});
    rig.set("e1", "MeshRenderer", Json{{"roughness", 0.5}});
    const float first = rig.mesh("e0").roughness;
    rig.select({"e0", "e1"});
    INFO(rig.said(rig.node("/fault") ? "/fault" : "/c-MeshRenderer/title/header"));
    REQUIRE(rig.has(kDialRough));
    CHECK(rig.said(kDialRough).find(" mixed e0,e1") != std::string::npos);
    // The fields it names are its own; one of them it puts back where it wants; the rest are as always.
    CHECK_FALSE(rig.has(kPlainRough));
    CHECK_FALSE(rig.has(kPlainMetal));
    CHECK(rig.has("/ctl-dial-MeshRenderer/tree/root/metallic/metallic"));
    CHECK(rig.has("/c-MeshRenderer/color"));

    std::size_t depth = rig.ed->undo_depth();
    rig.click(kDialUp);
    CHECK(rig.mesh("e0").roughness == 0.25f);
    CHECK(rig.mesh("e1").roughness == 0.25f);
    CHECK(rig.ed->undo_depth() == depth + 1);
    CHECK(rig.said(kDialRough) == "rough 0.25 e0,e1");
    rig.ed->undo();
    rig.settle();
    CHECK(rig.mesh("e0").roughness == first);
    CHECK(rig.mesh("e1").roughness == 0.5f);

    // Two fields in one event: one step, and Undo brings both back.
    depth = rig.ed->undo_depth();
    const float metal = rig.mesh("e1").metallic;
    rig.click("/ctl-dial-MeshRenderer/tree/root/both");
    CHECK(rig.mesh("e1").roughness == 0.75f);
    CHECK(rig.mesh("e1").metallic == 0.5f);
    CHECK(rig.ed->undo_depth() == depth + 1);
    rig.ed->undo();
    rig.settle();
    CHECK(rig.mesh("e1").roughness == 0.5f);
    CHECK(rig.mesh("e1").metallic == metal);

    // A preview keeps the step open; the set that ends it is in the same one.
    depth = rig.ed->undo_depth();
    rig.click("/ctl-dial-MeshRenderer/tree/root/try");
    CHECK(rig.mesh("e0").roughness == 0.125f);
    rig.click(kDialUp);
    CHECK(rig.mesh("e0").roughness == 0.25f);
    CHECK(rig.ed->undo_depth() == depth + 1);
    rig.ed->undo();
    rig.settle();
    CHECK(rig.mesh("e0").roughness == first);
}

TEST_CASE("inspector controls: the runtime stays from one entity to the next, and nothing flashes") {
    Rig rig(3, {{"tools/inspector/dial.js", kDial}});
    rig.select({"e0"});
    const WindowRuntime* runtime = rig.ed->projectWindows_->runtime("inspector/dial@MeshRenderer");
    REQUIRE(runtime);
    rig.ed->select_id("e1");
    rig.frame();  // the first one of the new selection: the control stands, not the plain fields
    CHECK(rig.has(kDialUp));
    CHECK_FALSE(rig.has(kPlainRough));
    rig.settle();
    CHECK(rig.said(kDialRough).ends_with(" e1"));
    CHECK(rig.ed->projectWindows_->runtime("inspector/dial@MeshRenderer") == runtime);
}

TEST_CASE("inspector controls: late, failing, stopped and untrusted leave the plain fields") {
    {
        Rig rig(3, {{"tools/inspector/dial.js", kDial}});
        rig.set("e1", "MeshRenderer", Json{{"roughness", 0.875}});  // its view never returns for this one
        rig.set("e2", "MeshRenderer", Json{{"roughness", 0.625}});  // and throws for this one
        rig.select({"e0"});
        REQUIRE(rig.has(kDialUp));
        rig.ed->select_id("e1");
        for (int i = 0; i < 9; ++i) rig.frame();  // 150 ms of the editor's clock
        CHECK(rig.has(kPlainRough));
        CHECK(rig.has("/ctl-dial-MeshRenderer/late"));
        CHECK_FALSE(rig.has(kDialUp));
        for (int i = 0; i < 30; ++i) rig.frame();
        CHECK(rig.has("/ctl-dial-MeshRenderer/working"));
        rig.click("/ctl-dial-MeshRenderer/stop");
        CHECK(rig.has("/ctl-dial-MeshRenderer/fault"));
        CHECK(rig.has(kPlainRough));
        rig.select({"e2"});
        rig.click("/ctl-dial-MeshRenderer/restart");
        CHECK(rig.said("/ctl-dial-MeshRenderer/fault").find("no dial for this") != std::string::npos);
        CHECK(rig.has(kPlainRough));
    }
    Rig rig(1, {{"tools/inspector/dial.js", kDial}}, false);
    rig.select({"e0"});
    CHECK(rig.has("/ctl-dial-MeshRenderer/untrusted"));
    CHECK(rig.has(kPlainRough));
    CHECK(rig.ed->projectWindows_->runtime("inspector/dial@MeshRenderer") == nullptr);
}

TEST_CASE("inspector controls: the plain fields on demand, two files for one component, and files that change") {
    std::string other = kDial;
    other.replace(other.find("\"rough \""), 8, "\"other \"");
    Rig rig(2, {{"tools/inspector/dial.js", kDial}, {"tools/inspector/more.js", other}});
    rig.select({"e0"});
    CHECK(rig.said(kDialRough).starts_with("rough "));
    CHECK(rig.has("/two-inspector-MeshRenderer/says"));
    rig.click("/two-inspector-MeshRenderer/choose/more");
    CHECK(rig.said("/ctl-more-MeshRenderer/tree/root/rough").starts_with("other "));
    CHECK_FALSE(rig.has("/two-inspector-MeshRenderer/says"));
    std::ifstream in(rig.dir / "factoria.json", std::ios::binary);
    const std::string text(std::istreambuf_iterator<char>(in), {});
    CHECK(Json::parse(text)["editor"]["chosenExtensions"]["inspector"]["MeshRenderer"] == "more");

    rig.ed->projectWindows_->show_plain("MeshRenderer", true);
    rig.settle();
    CHECK(rig.has(kPlainRough));
    CHECK_FALSE(rig.has("/ctl-more-MeshRenderer/tree/root/up"));
    rig.ed->projectWindows_->show_plain("MeshRenderer", false);
    rig.settle();
    CHECK_FALSE(rig.has(kPlainRough));

    std::string changed = other;
    changed.replace(changed.find("\"other \""), 8, "\"newer \"");
    put(rig.dir / "tools/inspector/more.js", changed);
    rig.reread();
    CHECK(rig.said("/ctl-more-MeshRenderer/tree/root/rough").starts_with("newer "));
    std::filesystem::remove(rig.dir / "tools/inspector/more.js");
    std::filesystem::remove(rig.dir / "tools/inspector/dial.js");
    rig.reread();
    CHECK(rig.has(kPlainRough));
    CHECK_FALSE(rig.has("/ctl-more-MeshRenderer/tree/root/up"));
    CHECK(rig.ed->projectWindows_->runtime("inspector/more@MeshRenderer") == nullptr);
}

namespace {

// A drag that only previews, one that always writes, a text, and a handler that fails while it previews.
constexpr const char* kLoose = R"js(
export default {
  for: "MeshRenderer",
  fields: ["roughness"],
  view(ctx) {
    return { kind: "column", id: "root", children: [
      { kind: "text", id: "rough", props: { text: "rough " + ctx.values.roughness + " " + ctx.ids.join(",") } },
      { kind: "slider", id: "loose", name: "Loose", props: { value: ctx.values.roughness, min: 0, max: 1 } },
      { kind: "slider", id: "eager", name: "Eager", props: { value: ctx.values.roughness, min: 0, max: 1 } },
      { kind: "slider", id: "breaks", name: "Breaks", props: { value: ctx.values.roughness, min: 0, max: 1 } },
      { kind: "textField", id: "typed", name: "Typed", props: { value: "" } },
    ] };
  },
  on: {
    loose(ev, ctx) { if (ev.event === "change") ctx.preview("roughness", ev.value); },
    eager(ev, ctx) { ctx.set("roughness", typeof ev.value === "number" ? ev.value : 0.5); },
    breaks(ev, ctx) {
      if (ev.event === "change") { ctx.preview("roughness", ev.value); throw new Error("broke"); }
    },
    typed(ev, ctx) {
      if (ev.event === "commit") ctx.set("roughness", Number(ev.value) + (ctx.ids[0] === "e0" ? 0 : 0.5));
    },
  },
};
)js";

const std::string kLooseTree = "/ctl-loose-MeshRenderer/tree/root/";

// Presses the slider and moves; it is still held.
Vec2 hold(Rig& rig, const std::string& id) {
    const toolui::Node* slider = rig.node(kLooseTree + id);
    REQUIRE(slider);
    const Vec2 at{slider->rect.x + slider->rect.w * 0.5f, slider->rect.y + slider->rect.h * 0.5f};
    rig.clock += 2.0;
    rig.send(InputEvent::move(at.x, at.y, rig.clock));
    rig.send(InputEvent::down(at.x, at.y, rig.clock));
    rig.send(InputEvent::move(at.x - 30.0f, at.y, rig.clock + 0.1));
    rig.settle();
    return {at.x - 30.0f, at.y};
}

void type_and_leave(Rig& rig, const std::string& next) {
    rig.click(kLooseTree + "typed");
    rig.send(InputEvent::typed("0.25"));
    rig.settle();
    // The press that takes the keyboard away selects something else, as one in the scene does a frame later.
    const toolui::Node* rough = rig.node(kLooseTree + "rough");
    REQUIRE(rough);
    const Vec2 at{rough->rect.x + 2.0f, rough->rect.y + 2.0f};
    rig.clock += 2.0;
    rig.send(InputEvent::down(at.x, at.y, rig.clock));  // ends the edit
    rig.ed->select_id(next);                            // while the control has not answered it
    rig.send(InputEvent::up(at.x, at.y, rig.clock + 0.05));
    rig.settle();
}

}  // namespace

TEST_CASE("inspector controls: a drag that is cancelled, that breaks or that never writes leaves nothing") {
    Rig rig(2, {{"tools/inspector/loose.js", kLoose}});
    rig.select({"e0"});
    INFO(rig.said(rig.node("/fault") ? "/fault" : "/c-MeshRenderer/title/header"));
    const float first = rig.mesh("e0").roughness;
    const std::size_t depth = rig.ed->undo_depth();

    // Escape, with a handler that writes whatever the event is.
    Vec2 at = hold(rig, "eager");
    CHECK(rig.mesh("e0").roughness != first);
    rig.send(InputEvent::key_down(toolui::UiKey::Escape, 0));
    rig.settle();
    CHECK_FALSE(rig.has("/ctl-loose-MeshRenderer/fault"));
    CHECK(rig.mesh("e0").roughness == first);
    CHECK(rig.ed->undo_depth() == depth);
    rig.send(InputEvent::up(at.x, at.y, rig.clock + 0.3));
    rig.settle();

    // Ended with no ctx.set.
    at = hold(rig, "loose");
    CHECK(rig.mesh("e0").roughness != first);
    rig.send(InputEvent::up(at.x, at.y, rig.clock + 0.3));
    rig.settle();
    CHECK(rig.mesh("e0").roughness == first);
    CHECK(rig.ed->undo_depth() == depth);

    // In Play, where nothing is a step of Undo, too.
    rig.ed->play_ = PlayState::Playing;
    rig.settle();
    at = hold(rig, "loose");
    CHECK(rig.mesh("e0").roughness != first);
    rig.send(InputEvent::up(at.x, at.y, rig.clock + 0.3));
    rig.settle();
    CHECK(rig.mesh("e0").roughness == first);
    rig.ed->play_ = PlayState::Edit;
    rig.settle();

    at = hold(rig, "breaks");
    CHECK(rig.has("/ctl-loose-MeshRenderer/fault"));
    CHECK(rig.mesh("e0").roughness == first);
    CHECK(rig.ed->undo_depth() == depth);
    rig.send(InputEvent::up(at.x, at.y, rig.clock + 0.3));
    rig.settle();
    rig.click("/ctl-loose-MeshRenderer/restart");
    CHECK_FALSE(rig.has("/ctl-loose-MeshRenderer/fault"));
    INFO("after the restart: " << rig.said("/ctl-loose-MeshRenderer/fault"));

    // The file goes while the preview is on.
    (void)hold(rig, "loose");
    CHECK(rig.mesh("e0").roughness != first);
    std::filesystem::remove(rig.dir / "tools/inspector/loose.js");
    rig.reread();
    CHECK(rig.has(kPlainRough));
    CHECK(rig.mesh("e0").roughness == first);
    CHECK(rig.ed->undo_depth() == depth);
}

TEST_CASE("inspector controls: what was typed is written where it was typed, whatever the press selects") {
    Rig rig(3, {{"tools/inspector/loose.js", kLoose}});
    rig.ed->world().remove(rig.ed->world().find("e2"), *TypeRegistry::global().find("MeshRenderer"));
    rig.select({"e0"});
    const float other = rig.mesh("e1").roughness;
    const std::size_t depth = rig.ed->undo_depth();
    type_and_leave(rig, "e1");
    CHECK_FALSE(rig.has("/ctl-loose-MeshRenderer/fault"));
    CHECK(rig.mesh("e0").roughness == 0.25f);
    CHECK(rig.mesh("e1").roughness == other);
    CHECK(rig.ed->undo_depth() == depth + 1);
    CHECK(rig.said(kLooseTree + "rough").ends_with(" e1"));
    rig.ed->undo();
    rig.settle();
    CHECK(rig.mesh("e0").roughness == other);

    // The next one has no such component: the control is gone from the panel.
    rig.select({"e0"});
    type_and_leave(rig, "e2");
    CHECK(rig.mesh("e0").roughness == 0.25f);
    rig.select({"e1"});
    CHECK_FALSE(rig.has("/ctl-loose-MeshRenderer/fault"));
}

TEST_CASE("inspector controls: an agent does not write in the person's drag") {
    Rig rig(1, {{"tools/inspector/loose.js", kLoose}, {"tools/inspector/dial.js", kDial}});
    rig.ed->aiRuns_.push_back(std::make_unique<AiRun>("chat"));
    rig.ed->aiRuns_.back()->running = true;
    rig.ed->aiTouch_.begin("chat");
    rig.select({"e0"});
    rig.click("/two-inspector-MeshRenderer/choose/dial");
    rig.click("/ctl-dial-MeshRenderer/tree/root/try");  // the person's preview, still open
    CHECK(rig.mesh("e0").roughness == 0.125f);
    rig.ed->agent_held(capability_sets::agent(), "chat", [&] { rig.click(kDialUp); });
    rig.settle();
    CHECK(rig.mesh("e0").roughness == 0.125f);
    CHECK_FALSE(rig.has("/ctl-dial-MeshRenderer/fault"));
    rig.click(kDialUp);
    CHECK(rig.mesh("e0").roughness == 0.25f);
}

TEST_CASE("inspector controls: an agent writes with its own rights") {
    Rig rig(1, {{"tools/inspector/dial.js", kDial}});
    rig.ed->aiRuns_.push_back(std::make_unique<AiRun>("chat"));
    rig.ed->aiRuns_.back()->running = true;
    rig.ed->aiTouch_.begin("chat");
    rig.select({"e0"});
    const float first = rig.mesh("e0").roughness;
    const auto press = [&](CapabilitySet caps) {
        rig.ed->agent_held(caps, "chat", [&] { rig.click(kDialUp); });
        rig.settle();
    };
    press(capability_sets::reads());
    CHECK(rig.mesh("e0").roughness == first);
    // A refused command is a fault, as in a window: the plain fields, and the person starts the control again.
    CHECK(rig.said("/ctl-dial-MeshRenderer/fault").find("not granted") != std::string::npos);
    CHECK(rig.has(kPlainRough));
    rig.click("/ctl-dial-MeshRenderer/restart");
    press(capability_sets::agent());
    CHECK(rig.mesh("e0").roughness == 0.25f);
}

namespace {

constexpr const char* kShine = R"js(
export default {
  title: { en: "Shine", es: "Brillo" },
  where: ["hierarchy", "scene", "search"],
  when: { all: ["MeshRenderer"], count: { min: 2 }, playing: false },
  run(ctx) {
    ctx.call("scene.set_components", { component: "MeshRenderer",
      entities: ctx.selection.ids.map((id) => ({ id, fields: { roughness: 0.25 } })) });
    ctx.call("scene.set_components", { component: "MeshRenderer",
      entities: [{ id: ctx.selection.ids[0], fields: { metallic: 0.5 } }] });
  },
};
)js";

constexpr const char* kNote = R"js(
export default {
  title: "Note the files",
  where: ["files", "search"],
  when: { fileKinds: ["scene"], path: "scenes/*" },
  run(ctx) { ctx.call("fs.write", { path: "made/noted.txt", content: ctx.selection.paths.join(",") }); },
};
)js";

constexpr const char* kForever = R"js(
export default { title: "Forever", where: ["hierarchy"], run(ctx) { while (true) {} } };
)js";

}  // namespace

TEST_CASE("project actions: offered when `when` holds, and one run is one step of Undo") {
    Rig rig(3, {{"tools/actions/shine.js", kShine}, {"tools/actions/note.js", kNote}});
    rig.select({"e0"});
    CHECK_FALSE(rig.offers("hierarchy", "shine"));  // two or more
    rig.select({"e0", "e1"});
    CHECK(rig.offers("hierarchy", "shine"));
    CHECK(rig.offers("scene", "shine"));
    CHECK_FALSE(rig.offers("files", "shine"));
    CHECK_FALSE(rig.offers("hierarchy", "note"));
    CHECK(rig.offered("hierarchy").front().label == "Shine");
    // In the menu of a row and in the search field, by its words.
    const auto entries = [](const std::vector<toolui::menus::Item>& tree) {
        std::string out;
        for (const toolui::menus::ActionRef& a : toolui::menus::actions(tree)) out += a.item->atName + " ";
        return out;
    };
    CHECK(entries(rig.ed->entity_menu_items("e0")).find("action:shine") != std::string::npos);
    CHECK(entries(rig.ed->quick_actions()).find("action:shine") != std::string::npos);

    const std::size_t depth = rig.ed->undo_depth();
    const float rough = rig.mesh("e1").roughness, metal = rig.mesh("e0").metallic;
    rig.run("hierarchy", "shine");
    CHECK(rig.mesh("e0").roughness == 0.25f);
    CHECK(rig.mesh("e1").roughness == 0.25f);
    CHECK(rig.mesh("e0").metallic == 0.5f);
    CHECK(rig.mesh("e2").roughness == rough);
    CHECK(rig.ed->undo_depth() == depth + 1);
    rig.ed->undo();
    CHECK(rig.mesh("e1").roughness == rough);
    CHECK(rig.mesh("e0").metallic == metal);

    // A component taken away takes the action with it.
    REQUIRE(rig.ed->engine_->commands()
                .call("scene.remove_component", Json{{"id", "e1"}, {"component", "MeshRenderer"}})
                .ok);
    CHECK_FALSE(rig.offers("hierarchy", "shine"));

    const std::vector<toolui::menus::Item> files =
        rig.ed->projectWindows_->action_items("files", {{}, {"scenes/main.scene.json"}, true});
    REQUIRE(files.size() == 1);
    CHECK(rig.ed->projectWindows_->action_items("files", {{}, {"factoria.json"}, true}).empty());
    files.front().action();
    rig.settle();
    std::ifstream in(rig.dir / "made" / "noted.txt", std::ios::binary);
    CHECK(std::string(std::istreambuf_iterator<char>(in), {}) == "scenes/main.scene.json");
}

TEST_CASE("project actions: the rights of who presses, Stop, and a project that is not trusted") {
    {
        Rig rig(2, {{"tools/actions/shine.js", kShine}, {"tools/actions/forever.js", kForever}});
        rig.ed->aiRuns_.push_back(std::make_unique<AiRun>("chat"));
        rig.ed->aiRuns_.back()->running = true;
        rig.ed->aiTouch_.begin("chat");
        rig.select({"e0", "e1"});
        const float rough = rig.mesh("e0").roughness;
        rig.ed->agent_held(capability_sets::reads(), "chat", [&] { rig.run("hierarchy", "shine"); });
        rig.settle();
        CHECK(rig.mesh("e0").roughness == rough);
        CHECK(rig.told().find("not granted") != std::string::npos);
        rig.ed->agent_held(capability_sets::agent(), "chat", [&] { rig.run("hierarchy", "shine"); });
        rig.settle();
        CHECK(rig.mesh("e0").roughness == 0.25f);

        // One that does not end: the status bar says so after half a second, with Stop.
        for (const toolui::menus::Item& item : rig.offered("hierarchy"))
            if (item.atName == "action:forever") item.action();
        CHECK_FALSE(rig.has("/status/stop-forever"));
        for (int i = 0; i < 40; ++i) rig.frame();
        REQUIRE(rig.has("/status/stop-forever"));
        for (const toolui::menus::Item& item : rig.offered("hierarchy"))
            if (item.atName == "action:forever") CHECK_FALSE(item.enabled);
        rig.click("/status/stop-forever");
        CHECK_FALSE(rig.has("/status/stop-forever"));
        CHECK(rig.offered("hierarchy").size() == 2);
    }
    Rig rig(2, {{"tools/actions/shine.js", kShine}}, false);
    rig.select({"e0", "e1"});
    const std::vector<toolui::menus::Item> items = rig.offered("hierarchy");
    REQUIRE(items.size() == 1);
    CHECK_FALSE(items.front().enabled);
    CHECK_FALSE(items.front().reason.empty());
}

TEST_CASE("inspector controls: a write is a prefab override, and the header's menu turns the control off") {
    authoring::install();  // prefab.overrides and prefab.revert
    Rig rig(1, {{"tools/inspector/dial.js", kDial},
                {"prefabs/box.prefab.json", R"({"format":"factoria.prefab/1","entity":{"name":"Box",)"
                                            R"("components":{"Transform":{},"MeshRenderer":{"roughness":0.5}}}})"}});
    const CommandResult spawned =
        rig.ed->engine_->commands().call("scene.spawn", Json{{"prefab", "prefabs/box.prefab.json"}});
    REQUIRE_MESSAGE(spawned.ok, spawned.error.dump());
    const std::string id = spawned.result.value("id", std::string());
    rig.select({id});
    const auto overrides = [&] {
        const CommandResult r = rig.ed->engine_->commands().call("prefab.overrides", Json{{"id", id}});
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result.value("count", -1);
    };
    const int before = overrides();
    rig.click(kDialUp);
    CHECK(rig.mesh(id).roughness == 0.25f);
    CHECK(overrides() == before + 1);
    const auto press = [&](const std::string& end) {
        const toolui::Node* n = rig.node(end);
        REQUIRE_MESSAGE(n, end);
        const Result<toolui::InputResult> pressed = toolui::registry_press(rig.ui(), std::string(n->id));
        REQUIRE_MESSAGE(pressed.ok(), end << ": " << pressed.error().message);
        rig.settle();
    };
    press("/c-MeshRenderer/title/menu~1");
    press("/list/revert");
    CHECK(rig.mesh(id).roughness == 0.5f);
    CHECK(overrides() == before);
    CHECK(rig.said(kDialRough) == "rough 0.5 " + id);
    press("/c-MeshRenderer/title/menu~1");
    press("/list/plain");
    CHECK_FALSE(rig.has(kDialRough));
    CHECK(rig.has(kPlainRough));
    press("/c-MeshRenderer/title/menu~1");
    press("/list/project");
    CHECK(rig.said(kDialRough) == "rough 0.5 " + id);
}

TEST_CASE("inspector controls: the examples of docs/EXTENDING_EDITOR.md do what they say") {
    std::ifstream in(fs::path_from_utf8(FA_REPO_ROOT "/docs/EXTENDING_EDITOR.md"), std::ios::binary);
    std::string doc{std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>()};
    std::erase(doc, '\r');
    // Every ```js block, under the file its first line names.
    std::vector<std::pair<std::string, std::string>> files;
    for (std::size_t open = doc.find("```js\n"); open != std::string::npos; open = doc.find("```js\n", open + 1)) {
        const std::size_t from = open + 6;
        const std::size_t end = doc.find("```", from);
        REQUIRE(end != std::string::npos);
        const std::string text = doc.substr(from, end - from);
        REQUIRE(text.starts_with("// tools/"));
        if (text.starts_with("// tools/editors/")) continue;  // project_file_editors_tests.cpp runs those
        files.emplace_back(text.substr(3, text.find('\n') - 3), text);
    }
    REQUIRE(files.size() == 4);  // the two of tools/scene are run by project_scene_tests.cpp

    Rig r(2, files);
    r.select({"e0"});
    CHECK(r.has("/tree/root/presets/matte"));
    CHECK_FALSE(r.has("/c-MeshRenderer/f-roughness"));  // the control stands for it
    r.click("/presets/mirror");
    CHECK(r.mesh("e0").roughness == 0.0f);
    CHECK(r.mesh("e0").metallic == 1.0f);
    CHECK(r.ed->undo_depth() == 1);
    r.click("/presets/matte");
    CHECK(r.mesh("e0").roughness == 1.0f);
    CHECK(r.ed->undo_depth() == 2);

    // A drag of the slider: previews, then the write, one step.
    r.select({"e0", "e1"});
    const toolui::Node* slider = r.node("/tree/root/roughness");
    REQUIRE(slider);
    const Vec2 at{slider->rect.x + slider->rect.w * 0.5f, slider->rect.y + slider->rect.h * 0.5f};
    r.clock += 2.0;
    r.send(InputEvent::move(at.x, at.y, r.clock));
    r.send(InputEvent::down(at.x, at.y, r.clock));
    r.send(InputEvent::move(at.x - 12.0f, at.y, r.clock + 0.1));
    r.settle();
    r.send(InputEvent::move(at.x - 24.0f, at.y, r.clock + 0.2));
    r.settle();
    r.send(InputEvent::up(at.x - 24.0f, at.y, r.clock + 0.3));
    r.settle();
    CHECK(r.ed->undo_depth() == 3);
    CHECK(r.mesh("e0").roughness == r.mesh("e1").roughness);
    CHECK(r.mesh("e0").roughness < 1.0f);
    r.ed->undo();
    r.settle();
    CHECK(r.mesh("e0").roughness == 1.0f);
    CHECK(r.mesh("e1").roughness == 0.6f);  // what the component starts with

    CHECK(r.offers("hierarchy", "polish"));
    r.run("hierarchy", "polish");
    CHECK(r.mesh("e0").roughness == 0.1f);
    CHECK(r.mesh("e1").roughness == 0.1f);
    CHECK(r.ed->undo_depth() == 3);
    r.ed->undo();
    CHECK(r.mesh("e0").roughness == 1.0f);
}

TEST_CASE("inspector controls: the cost of changing the selection with a control") {
    Rig r(200, {{"tools/inspector/dial.js", kDial}});
    std::vector<std::string> first, second;
    for (int i = 0; i < 100; ++i) {
        first.push_back("e" + std::to_string(i));
        second.push_back("e" + std::to_string(i + 100));
    }
    r.select({"e0"});
    REQUIRE(r.has(kDialRough));
    // The first frame after the change is the main thread's; the runtime answers on its own.
    std::vector<double> one, many;
    for (int i = 0; i < 20; ++i) {
        r.ed->select_id(i % 2 ? "e1" : "e0");
        one.push_back(r.frame());
        r.settle();
    }
    for (int i = 0; i < 10; ++i) {
        const std::vector<std::string>& ids = i % 2 ? second : first;
        r.ed->select_ids(ids, ids.front());
        many.push_back(r.frame());
        r.settle();
    }
    CHECK(r.has(kDialRough));
    // At rest the control asks for no frame.
    for (int i = 0; i < 120; ++i) r.frame();
    CHECK_FALSE(r.ed->wakes_.asked("project windows"));
    MESSAGE("with a control, frame after selecting one entity: " << median(one) << " ms; after selecting 100: "
                                                                 << median(many) << " ms");
    // Far above what it takes (a safety net, not the budget).
    CHECK(median(one) < 200.0);
    CHECK(median(many) < 400.0);
}

TEST_CASE("inspector controls and actions: what project.new_control and new_action write runs as it is") {
    Rig r(2);
    register_scaffold_commands(r.ed->engine_->commands(), r.dir.generic_string());
    for (const auto& [command, args] :
         {std::pair<std::string, Json>{"project.new_control", {{"name", "surface"}, {"for", "MeshRenderer"}}},
          {"project.new_action", {{"name", "snap"}, {"title", "Snap"}}}}) {
        const CommandResult made = r.ed->engine_->commands().call(command, args);
        REQUIRE_MESSAGE(made.ok, made.error.dump());
    }
    r.reread();
    r.select({"e1"});
    CHECK(r.said("/tree/root/selection_info") == "1 selected, 0 of its fields differ");
    CHECK(r.has("/ctl-surface-MeshRenderer/tree/root/metallic/metallic"));
    CHECK(r.has("/ctl-surface-MeshRenderer/tree/root/roughness/roughness"));
    CHECK(r.ui().errors().empty());

    r.set("e1", "Transform", {{"position", {1.4, 0.6, 0.0}}});
    r.select({"e1"});
    const std::size_t depth = r.ed->undo_depth();
    r.run("hierarchy", "snap");
    const Transform& at = *r.ed->world().get<Transform>(r.ed->world().find("e1"));
    CHECK(at.position.x == 1.0f);
    CHECK(at.position.y == 1.0f);
    CHECK(r.ed->undo_depth() == depth + 1);
}

TEST_CASE("project actions: what run posts is run too, in the same step of Undo") {
    const char* parts = R"js(export default {
  where: ["hierarchy"],
  run(ctx) {
    ctx.call("scene.set_component", { id: "e0", component: "MeshRenderer", fields: { roughness: 0.25 } });
    ctx.post("rest");
  },
  on: {
    rest(event, ctx) {
      ctx.call("scene.set_component", { id: "e0", component: "MeshRenderer", fields: { metallic: 0.75 } });
    },
  },
};
)js";
    Rig r(1, {{"tools/actions/parts.js", parts}});
    r.select({"e0"});
    const std::size_t depth = r.ed->undo_depth();
    r.run("hierarchy", "parts");
    CHECK(r.mesh("e0").roughness == 0.25f);
    CHECK(r.mesh("e0").metallic == 0.75f);
    CHECK(r.ed->undo_depth() == depth + 1);
}

namespace {

// A file's tab of the project's beside the Inspector (project_file_editors.h).
constexpr const char* kTally = R"js(
export default {
  kind: { endings: [".tally.json"], name: "Tally" },
  view(ctx) {
    return { kind: "column", id: "root", children: [
      { kind: "text", id: "count", props: { text: "n " + ctx.doc.n } },
      { kind: "button", id: "add", name: "Add" },
    ] };
  },
  on: { add(ev, ctx) { ctx.edit("/n", ctx.doc.n + 1); } },
};
)js";

const std::string kTallyFile = "a.tally.json";
const std::string kTallyText = "{\"n\": 0}\n";

// Opens the file in a tab beside the Inspector and edits it once: the tab has the keyboard and a step of its own.
void edit_tally(Rig& rig) {
    rig.ed->shell_->layout().restore();
    rig.settle();
    REQUIRE(rig.ed->open_project_file(kTallyFile, file_type_of(*file_kinds(), kTallyFile)));
    rig.settle();
    rig.click("/win/root/add");
    REQUIRE(rig.ed->shell_->focused_file());
}

const toolui::Node* tab_header(Rig& rig, const std::string& file) {
    for (const toolui::Node& n : rig.ui().nodes())
        if (n.role == toolui::Role::Tab && std::string(n.name).find(file) != std::string::npos) return &n;
    return nullptr;
}

int tally(Rig& rig) {
    const FileTab* tab = rig.ed->projectWindows_->tab_of(kTallyFile);
    REQUIRE(tab);
    return tab->document.doc().value("n", -1);
}

std::string read(const stdfs::path& file) {
    std::ifstream in(file, std::ios::binary);
    return std::string(std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>());
}

}  // namespace

TEST_CASE("inspector controls: a press on the Inspector takes Undo and Save away from a file's tab") {
    Rig rig(1, {{"tools/editors/tally.js", kTally}, {kTallyFile, kTallyText}});
    rig.select({"e0"});
    edit_tally(rig);
    const std::size_t depth = rig.ed->undo_depth();

    // A menu opened from the tab, and a press in it, keep it.
    const toolui::Node* header = tab_header(rig, kTallyFile);
    REQUIRE(header);
    const Vec2 at{header->rect.x + header->rect.w * 0.5f, header->rect.y + header->rect.h * 0.5f};
    rig.clock += 2.0;
    rig.send(InputEvent::move(at.x, at.y, rig.clock));
    rig.send(InputEvent::down(at.x, at.y, rig.clock, toolui::PointerButton::Secondary));
    rig.send(InputEvent::up(at.x, at.y, rig.clock + 0.05, toolui::PointerButton::Secondary));
    rig.settle();
    CHECK(rig.ed->shell_->focused_file());
    const toolui::Node* item = nullptr;
    for (const toolui::Node& n : rig.ui().nodes())
        if (n.role == toolui::Role::MenuItem && std::string_view(n.id).ends_with("/maximize")) item = &n;
    REQUIRE(item);
    rig.click(std::string(item->id));
    CHECK(rig.ed->shell_->focused_file());
    rig.ed->shell_->layout().restore();
    rig.settle();

    // A checkbox takes no keyboard: the focus of the tab only empties. No set_focus here.
    const toolui::Node* box = nullptr;
    for (const toolui::Node& n : rig.ui().nodes())
        if (n.role == toolui::Role::Checkbox && std::string_view(n.id).ends_with("/active")) box = &n;
    REQUIRE(box);
    rig.click(std::string(box->id));
    CHECK_FALSE(rig.ed->shell_->focused_file());
    REQUIRE(rig.ed->undo_depth() == depth + 1);
    rig.ed->undo();
    rig.settle();
    CHECK(rig.ed->undo_depth() == depth);
    CHECK(tally(rig) == 1);
    rig.ed->redo();
    rig.settle();
    CHECK(rig.ed->undo_depth() == depth + 1);

    const std::string scene = read(rig.dir / "scenes/main.scene.json");
    rig.ed->save_focused_document();
    rig.settle();
    CHECK(read(rig.dir / "scenes/main.scene.json") != scene);
    CHECK(read(rig.dir / kTallyFile) == kTallyText);
}

TEST_CASE("inspector controls: a cancelled drag takes back the scene's step, whatever tab has the keyboard") {
    Rig rig(2, {{"tools/inspector/loose.js", kLoose}, {"tools/editors/tally.js", kTally}, {kTallyFile, kTallyText}});
    rig.select({"e0"});
    edit_tally(rig);
    const float first = rig.mesh("e0").roughness;
    const std::size_t depth = rig.ed->undo_depth();

    const Vec2 at = hold(rig, "eager");
    CHECK(rig.mesh("e0").roughness != first);
    // The tab gets the keyboard while the drag is held, as with F6.
    const toolui::Node* header = tab_header(rig, kTallyFile);
    REQUIRE(header);
    rig.ui().set_focus(header->id);
    rig.settle();
    REQUIRE(rig.ed->shell_->focused_file());
    rig.send(InputEvent::key_down(toolui::UiKey::Escape, 0));
    rig.settle();
    CHECK(tally(rig) == 1);
    CHECK(rig.mesh("e0").roughness == first);
    CHECK(rig.ed->undo_depth() == depth);
    rig.send(InputEvent::up(at.x, at.y, rig.clock + 0.3));
    rig.settle();
}
