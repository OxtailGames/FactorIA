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
    double time = 0.0;
    float width = 1200.0f;

    explicit Window(const char* name, bool threaded = false, float panelWidth = 1200.0f)
        : dir(stdfs::temp_directory_path() / name),
          shell((stdfs::remove_all(dir), stdfs::create_directories(dir), dir / "layout.json"), dir / "missing.ini",
                {}),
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
        host.notify = [](const std::string&, int) {};
        host.edited = [this](const ModelerEditOutcome& out) { edits.push_back(out); };
        host.painted = [](const ModelPaintOutcome&) {};
        host.open = [](const std::string&) {};
        host.save = [this] { ++saves; };
        host.check = [] {};
        host.commandBusy = [] { return false; };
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
