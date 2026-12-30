// The Model panel built headless: what a still one costs, its pictures drawn aside, the newest wish winning, orbiting,
// the controls by name, a narrow panel, and a gesture given up.
#include <doctest.h>

#include <array>
#include <chrono>
#include <filesystem>
#include <fstream>
#include <memory>
#include <string>
#include <thread>
#include <vector>

#include "alloc_count.h"
#include "fa/editor/agent_ui.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/tooling/asset_import.h"
#include "model_paint_tool.h"
#include "modeler_before_after.h"
#include "modeler_jobs.h"
#include "modeler_model.h"
#include "modeler_panel.h"
#include "modeler_view.h"
#include "shell.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using namespace fa;
using namespace fa::editor;
using toolui::InputEvent;
using toolui::UiKey;

namespace {

struct Textures : PictureStore {
    std::uint64_t next = 0, live = 0;
    std::uint64_t make(int, int) override {
        ++live;
        return ++next;
    }
    void update(std::uint64_t, int, int, int, int, const std::uint8_t*, int) override {}
    void destroy(std::uint64_t) override { --live; }
    std::uint32_t view(std::uint64_t id) const override { return std::uint32_t(id); }
};

constexpr const char* kModel = "assets/models/t.model.json";

struct Window {
    stdfs::path dir;
    CommandRegistry registry;
    fa::editor::Shell shell;
    Textures textures;
    ModelerUi state;
    std::unique_ptr<ModelerCompare> pair;
    std::unique_ptr<ModelPanel> panel;
    ModelPanelHost host;
    ModelFileLists files;
    std::array<bool, kShellPanels> on{};
    std::array<bool*, kShellPanels> flags{};
    std::vector<ModelerEditOutcome> edits;
    int saves = 0;
    bool baking = false;
    double time = 0.0;
    float width = 1200.0f;

    explicit Window(const char* name, bool threaded = false, float panelWidth = 1200.0f)
        : dir(stdfs::temp_directory_path() / name),
          shell((stdfs::remove_all(dir), stdfs::create_directories(dir), dir / "layout.json"), dir / "missing.ini", {}),
          width(panelWidth) {
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
        register_asset_commands(registry, dir.generic_string());
        CommandResult made = registry.call("model.create", Json::parse(R"({
            "path":"assets/models/t.model.json","bake":false,"nodes":[
            {"op":"box","id":"base","size":[1,0.2,1],"part":"base","align":"bottom"},
            {"op":"cylinder","id":"post","radius":0.2,"height":1,"position":[0,0.2,0],"part":"post","align":"bottom"}]})"));
        REQUIRE_MESSAGE(made.ok, made.error.dump());
        const auto call = [this](const std::string& n, const Json& args) { return registry.call(n, args); };
        state.model = std::make_unique<ModelerModel>(dir.generic_string(), call);
        state.model->set_async(false);
        state.model->set_debounce_ticks(0);
        state.paint = std::make_unique<ModelPaintTool>(dir.generic_string(), call);
        pair = std::make_unique<ModelerCompare>(dir.generic_string());
        pair->set_async(false);
        panel = std::make_unique<ModelPanel>(state, textures, threaded);
        files.documents = {kModel};
        files.models = {kModel};
        files.revision = 1;
        host.model = state.model.get();
        host.paint = [this]() -> ModelPaintTool& { return *state.paint; };
        host.pair = [this]() -> ModelerCompare& { return *pair; };
        host.files = [this]() -> const ModelFileLists& { return files; };
        host.notify = [](const toolui::Text&, int) {};
        host.edited = [this](const ModelerEditOutcome& out) { edits.push_back(out); };
        host.painted = [](const ModelPaintOutcome&) {};
        host.open = [](const std::string&) {};
        host.save = [this] { ++saves; };
        host.check = [] {};
        host.commandBusy = [] { return false; };
        host.baking = [this] { return baking; };
        host.tick = [this] { state.model->tick(); };
        host.editing = [] { return true; };
        host.startTree = host.cancelTree = host.cancelVariants = host.startCompare = host.cancelCompare = [] {};
        host.startVariants = [](const std::vector<std::string>&) {};
        host.treeSeconds = host.variantsSeconds = host.compareSeconds = [] { return 0.0; };
        REQUIRE_MESSAGE(state.model->open(kModel), state.model->error());
        state.model->settle();
        settle();
    }
    ~Window() {
        panel.reset();
        CHECK(textures.live == 0);
        state.model.reset();
        state.paint.reset();
        pair.reset();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }

    toolui::DrawSize size() const { return {1280, 800, 1.0f}; }
    void frame() {
        toolui::Ui& ui = shell.ui();
        if (panel->update(ui, host)) ui.invalidate();
        shell.sync(flags);
        shell.begin(1280, 800, 1.0f, 0.0f);
        toolui::NodeDesc area;
        area.layout.width = width;
        area.layout.height = 720.0f;
        area.layout.shrink = 0.0f;
        ui.open("model-area", area);
        panel->declare(ui, host);
        ui.close();
        shell.end(flags);
    }
    void settle() {
        for (int i = 0; i < 6; ++i) frame();
    }
    toolui::FrameNeed need() {
        toolui::Ui& ui = shell.ui();
        return ui.next_frame(ui.now(), size());
    }
    // Frames until the pictures asked for have arrived.
    void pictures() {
        const auto until = std::chrono::steady_clock::now() + std::chrono::seconds(60);
        while (panel->drawing() && std::chrono::steady_clock::now() < until) {
            std::this_thread::sleep_for(std::chrono::milliseconds(2));
            frame();
        }
        REQUIRE_FALSE(panel->drawing());
        settle();
    }
    void send(const InputEvent& event) {
        (void)shell.ui().feed(event);
        frame();
        frame();
    }
    const toolui::Node* node(const std::string& name) {
        const std::string id = panel->node(name);
        return id.empty() ? nullptr : shell.ui().find(id);
    }
    Vec2 centre(const std::string& name) {
        const toolui::Node* found = node(name);
        REQUIRE_MESSAGE(found, name);
        return {found->rect.x + found->rect.w * 0.5f, found->rect.y + found->rect.h * 0.5f};
    }
    void click_on(const std::string& name) {
        const Vec2 at = centre(name);
        time += 1.0;
        send(InputEvent::move(at.x, at.y, time));
        send(InputEvent::down(at.x, at.y, time));
        send(InputEvent::up(at.x, at.y, time));
        settle();
    }
    void press(UiKey key) {
        time += 1.0;
        send(InputEvent::key_down(key, 0, time));
        send(InputEvent::key_up(key, 0, time));
    }
};

}  // namespace

TEST_CASE("the Model panel: a still one asks for no frame, draws no picture and, unchanged, allocates nothing") {
    Window window("fa_model_ui_still", true);
    window.pictures();
    REQUIRE(window.state.hasPicture);
    const std::uint64_t drawn = window.state.renderCount;
    for (int i = 0; i < 20; ++i) {
        window.time += 0.5;
        (void)window.shell.ui().next_frame(window.time, window.size());
        window.frame();
    }
    CHECK(window.state.renderCount == drawn);
    const toolui::FrameNeed need = window.need();
    CHECK_FALSE(need.build);
    CHECK_FALSE(need.draw);
    // A rebuild for another reason draws the same picture no second time.
    window.shell.ui().invalidate();
    window.settle();
    CHECK_FALSE(window.panel->drawing());
    CHECK(window.state.renderCount == drawn);
    if constexpr (fa::editor::testing::kCountsAllocations) {
        const std::size_t before = fa::editor::testing::allocations();
        for (int i = 0; i < 50; ++i) (void)window.panel->update(window.shell.ui(), window.host);
        CHECK(fa::editor::testing::allocations() == before);
    }
}

TEST_CASE("the Model panel: every control has a name and a role, and a narrow one folds its side column") {
    Window window("fa_model_ui_names");
    for (const char* name : {"mod:doc", "mod:save", "mod:reload", "mod:view", "mod:wire", "mod:check", "mod:add",
                             "mod:node:0", "mod:enabled:0", "mod:part:base"}) {
        INFO(name);
        CHECK(window.node(name));
    }
    CHECK_FALSE(window.node("mod:side"));
    for (const auto& [name, id] : window.panel->nodes()) {
        const toolui::Node* found = window.shell.ui().find(id);
        if (!found || name.rfind("mod:part:", 0) == 0) continue;  // a part's mark is its label
        INFO(name, " ", id);
        CHECK(found->role != toolui::Role::None);
    }
    window.click_on("mod:save");
    CHECK(window.saves == 1);

    window.width = 520.0f;
    window.shell.ui().invalidate();
    window.settle();
    REQUIRE(window.node("mod:side"));
    CHECK_FALSE(window.node("mod:part:base"));
    CHECK(window.node("mod:node:0"));
    window.click_on("mod:side");
    CHECK(window.node("mod:part:base"));
    CHECK_FALSE(window.node("mod:node:0"));
}

TEST_CASE("the Model panel: orbiting draws a smaller picture while it moves and the full one at rest") {
    Window window("fa_model_ui_orbit");
    const int full = window.state.pictureWidth;
    REQUIRE(full > 0);
    const Vec2 at = window.centre("mod:view");
    const float yaw = window.state.yaw;
    window.time += 1.0;
    window.send(InputEvent::move(at.x, at.y, window.time));
    window.send(InputEvent::down(at.x, at.y, window.time));
    window.send(InputEvent::move(at.x + 20.0f, at.y, window.time));
    window.send(InputEvent::move(at.x + 40.0f, at.y, window.time));
    CHECK(window.state.yaw != yaw);
    CHECK(window.state.pictureWidth < full);
    window.send(InputEvent::up(at.x + 40.0f, at.y, window.time));
    window.settle();
    CHECK(window.state.pictureWidth == full);
}

TEST_CASE("the Model panel: the picture is drawn aside, a change does not wait for it") {
    Window window("fa_model_ui_aside", true);
    window.pictures();
    const std::uint64_t drawn = window.state.renderCount;
    window.state.yaw += 30.0f;
    window.shell.ui().invalidate();
    window.frame();
    // The build that asked for it did not draw it.
    CHECK(window.state.renderCount == drawn);
    CHECK(window.panel->drawing());
    CHECK(window.state.hasPicture);  // the last good one stays
    window.pictures();
    CHECK(window.state.renderCount == drawn + 1);
}

TEST_CASE("the Model panel: a value being dragged is given up with Escape or when the panel is left") {
    Window window("fa_model_ui_escape");
    window.click_on("mod:node:1");
    REQUIRE(window.state.selected == "/nodes/1");
    const Vec2 at = window.centre("mod:param:height");
    const std::size_t edits = window.edits.size();
    window.time += 1.0;
    window.send(InputEvent::move(at.x, at.y, window.time));
    window.send(InputEvent::down(at.x, at.y, window.time));
    window.send(InputEvent::move(at.x + 30.0f, at.y, window.time));
    CHECK(window.state.model->has_live());
    window.press(UiKey::Escape);
    window.settle();
    CHECK_FALSE(window.state.model->has_live());
    window.send(InputEvent::up(at.x + 30.0f, at.y, window.time));
    window.settle();
    CHECK(window.edits.size() == edits);

    const Vec2 again = window.centre("mod:param:height");
    window.time += 1.0;
    window.send(InputEvent::move(again.x, again.y, window.time));
    window.send(InputEvent::down(again.x, again.y, window.time));
    window.send(InputEvent::move(again.x + 30.0f, again.y, window.time));
    CHECK(window.state.model->has_live());
    window.panel->idle(window.host);
    CHECK_FALSE(window.state.model->has_live());
    CHECK(window.edits.size() == edits);
}

TEST_CASE("the model's picture maker: the newest wish wins, the one in flight is let go") {
    ModelPictureMaker maker(true);
    auto mesh = std::make_shared<MeshData>();
    mesh->positions = {0, 0, 0, 1, 0, 0, 0, 1, 0};
    mesh->normals = {0, 0, 1, 0, 0, 1, 0, 0, 1};
    mesh->uvs.assign(6, 0.0f);
    mesh->indices = {0, 1, 2};
    for (std::uint64_t key = 1; key <= 5; ++key) {
        ModelPictureRequest r;
        r.key = key;
        r.subject = 7;
        r.hold = mesh;
        r.mesh = mesh.get();
        r.options.width = r.options.height = 64;
        maker.want(std::move(r));
    }
    CHECK(maker.busy());
    maker.settle();
    CHECK_FALSE(maker.busy());
    REQUIRE(maker.picture());
    CHECK(maker.picture()->key == 5);
    CHECK(maker.drawn() == 2);  // the first, which was in flight, and the last; none between
}

TEST_CASE("the model's file commands: run aside, the result is taken when it has ended, an inline one when asked") {
    Window window("fa_model_ui_jobs");
    for (const bool inline_ : {false, true}) {
        INFO("inline ", inline_);
        FileCommandJob job;
        CHECK_FALSE(job.take());
        job.start(window.dir.generic_string(), "model.check", Json{{"path", kModel}}, inline_);
        CHECK(job.running());
        const std::optional<FileCommandDone> done = job.finish();
        REQUIRE(done);
        CHECK(done->name == "model.check");
        CHECK_MESSAGE(done->result.ok, done->result.error.dump());
        CHECK_FALSE(job.running());
        CHECK_FALSE(job.take());
    }
}

TEST_CASE("the Model panel: what overwrites, deletes or throws work away is the person's, under its real nodes") {
    Window window("fa_model_ui_person");
    const auto person = [&](const std::string& name) {
        const std::string id = window.panel->node(name);
        REQUIRE_MESSAGE(!id.empty(), name);
        INFO(name, " ", id);
        return agent_node_access("editor/dock/panel/model/area/" + id, name, true, false).person != nullptr;
    };
    CHECK(person("mod:overwrite"));
    CHECK(person("mod:reload"));
    CHECK_FALSE(person("mod:save"));
    CHECK_FALSE(person("mod:check"));
    CHECK_FALSE(person("mod:add"));
    CHECK_FALSE(person("mod:node:0"));
}

TEST_CASE("the Model panel: what is typed for one operation is not written into another") {
    Window window("fa_model_ui_target");
    window.click_on("mod:node:0");
    REQUIRE(window.state.selected == "/nodes/0");
    const std::size_t edits = window.edits.size();
    window.click_on("mod:param:part");
    window.time += 1.0;
    window.send(InputEvent::typed("zzz", window.time));
    // The choice changes under the box (an agent, a finding picked): what was being typed is given up.
    window.state.selected = "/nodes/1";
    window.shell.ui().invalidate();
    window.settle();
    window.press(UiKey::Enter);
    window.settle();
    CHECK(window.edits.size() == edits);
    REQUIRE(window.state.model->node("/nodes/1"));
    CHECK(window.state.model->node("/nodes/1")->value("part", std::string()) == "post");
    // With the choice left alone, the same keys do write (so the box above was really typed into).
    window.click_on("mod:node:0");
    window.click_on("mod:param:part");
    window.time += 1.0;
    window.send(InputEvent::typed("zzz", window.time));
    window.press(UiKey::Enter);
    window.settle();
    CHECK(window.edits.size() == edits + 1);
}

TEST_CASE("the Model panel: a whole click in one frame does not lose the text being typed") {
    Window window("fa_model_ui_one_frame");
    std::string partWhenSaved;
    window.host.save = [&] {
        ++window.saves;
        partWhenSaved = window.state.model->node("/nodes/0")->value("part", std::string());
    };
    const auto type = [&](const char* text) {
        window.click_on("mod:param:part");
        window.time += 1.0;
        window.send(InputEvent::typed(text, window.time));
    };
    const auto click_at_once = [&](const char* name) {
        const Vec2 at = window.centre(name);
        window.time += 1.0;
        toolui::Ui& ui = window.shell.ui();
        (void)ui.feed(InputEvent::move(at.x, at.y, window.time));
        (void)ui.feed(InputEvent::down(at.x, at.y, window.time));
        (void)ui.feed(InputEvent::up(at.x, at.y, window.time));
        window.settle();
    };
    window.click_on("mod:node:0");
    type("abc");
    click_at_once("mod:node:1");  // the tree, declared before the fields
    CHECK(window.state.selected == "/nodes/1");
    CHECK(window.state.model->node("/nodes/0")->value("part", std::string()).find("abc") != std::string::npos);
    CHECK(window.state.model->node("/nodes/1")->value("part", std::string()) == "post");
    window.click_on("mod:node:0");
    type("xyz");
    click_at_once("mod:save");
    CHECK(window.saves == 1);
    CHECK(partWhenSaved.find("xyz") != std::string::npos);
}

TEST_CASE("the Model panel: nothing changes the model while Save reads it") {
    Window window("fa_model_ui_baking");
    window.click_on("mod:node:0");
    REQUIRE(window.node("mod:param:part"));
    CHECK(window.node("mod:param:part")->enabled);
    CHECK(window.node("mod:reload")->enabled);
    window.baking = true;
    window.settle();
    CHECK_FALSE(window.node("mod:param:part")->enabled);
    CHECK_FALSE(window.node("mod:enabled:0")->enabled);
    CHECK_FALSE(window.node("mod:reload")->enabled);
    window.baking = false;
    window.settle();
    CHECK(window.node("mod:param:part")->enabled);
}

TEST_CASE("the Model panel: a press on one of its buttons leaves the keyboard with the outline being drawn") {
    Window window("fa_model_ui_keys");
    window.click_on("mod:draw");
    REQUIRE(window.state.outline.on);
    window.click_on("mod:outline:new");
    const Vec2 at = window.centre("mod:view");
    for (const float dx : {-60.0f, 60.0f}) {
        window.time += 1.0;
        window.send(InputEvent::move(at.x + dx, at.y, window.time));
        window.send(InputEvent::down(at.x + dx, at.y, window.time));
        window.send(InputEvent::up(at.x + dx, at.y, window.time));
        window.settle();
    }
    REQUIRE(window.state.outline.tool.draft().size() == 2);
    window.click_on("mod:outline:frame");
    window.press(UiKey::Backspace);
    CHECK(window.state.outline.tool.draft().size() == 1);
}

TEST_CASE("the Model panel: a picture dropped from the Project panel is the reference, a model a side of the pair") {
    Window window("fa_model_ui_drop");
    const auto drop = [&](const std::string& onto, const std::string& path) {
        const Vec2 to = window.centre(onto);
        toolui::DragData data;
        data.kind = "asset";
        data.data = path;
        window.shell.ui().drag_external(std::move(data), to.x, to.y);
        for (int i = 0; i < 3; ++i) window.frame();
        window.shell.ui().drop_external();
        window.settle();
    };
    window.click_on("mod:compare");
    REQUIRE(window.node("mod:compare:image"));
    drop("mod:compare:image", "references/door.png");
    REQUIRE(window.state.compareChoice.count(kModel) == 1);
    CHECK(window.state.compareChoice.at(kModel).image == "references/door.png");
    drop("mod:compare:image", "assets/sounds/a.wav");
    CHECK(window.state.compareChoice.at(kModel).image == "references/door.png");
    window.click_on("mod:show:pair");
    REQUIRE(window.node("cmp:before"));
    drop("cmp:before:text", kModel);
    CHECK(window.state.pickBefore == kModel);
}
