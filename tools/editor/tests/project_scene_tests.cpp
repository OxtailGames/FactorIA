// A project's own drawings, handles and brushes in the scene (project_scene.h), through the editor's frames. No window:
// the frames are run by hand, with the renderer on so the scene view has its picture.
#include <doctest.h>

#include <algorithm>
#include <atomic>
#include <chrono>
#include <filesystem>
#include <format>
#include <fstream>
#include <memory>
#include <random>
#include <string>
#include <thread>
#include <utility>
#include <vector>

#include "../../toolui/tests/raster.h"
#include "../../toolui/tests/widgets_test_support.h"
#include "editor_internal.h"
#include "fa/authoring/authoring.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components.h"
#include "fa/toolui/paint.h"
#include "fa/toolui/registry.h"
#include "fa/tooling/project_fs.h"
#include "fa/tooling/project_trust.h"
#include "fa/tooling/tooling.h"
#include "fa_test_paths.h"
#include "project_scene.h"
#include "scene_overlay.h"
#include "scene_shapes.h"
#include "shell.h"

using namespace fa;
using namespace fa::editor;
using fa::toolui::InputEvent;

namespace {

namespace stdfs = std::filesystem;

void put_file(const stdfs::path& file, const std::string& text) {
    stdfs::create_directories(file.parent_path());
    std::ofstream(file, std::ios::binary) << text;
}

// A project of `count` entities e0, e1... in a row, and the editor on it with the scene view as large as the window.
struct SceneRig {
    stdfs::path dir;
    std::unique_ptr<Editor> ed;
    double clock = 1.0;

    // `files`: {path in the project, text}, written before the editor looks.
    explicit SceneRig(int count, const std::vector<std::pair<std::string, std::string>>& files = {},
                      bool trusted = true, const std::string& extra = "") {
        dir = stdfs::temp_directory_path() / ("fa_scene_" + std::to_string(std::random_device{}()));
        stdfs::remove_all(dir);
        put_file(
            dir / "factoria.json",
            R"({"format":"factoria.project/1","name":"Scene","id":"com.example.scene","mainScene":"scenes/main.scene.json"})");
        std::string scene =
            R"({"format":"factoria.scene/1","entities":[{"id":"cam","components":{"Transform":{"position":[0,0,10]},"Camera":{}}})";
        for (int i = 0; i < count; ++i)
            scene += R"(,{"id":"e)" + std::to_string(i) + R"(","components":{"Transform":{"position":[)" +
                     std::to_string(i % 20) + "," + std::to_string(i / 20) + R"(,0]},"MeshRenderer":{}}})";
        put_file(dir / "scenes/main.scene.json", scene + extra + "]}");
        for (const auto& [path, text] : files) put_file(dir / path, text);
        ed = std::make_unique<Editor>(EditorOptions{});
        ed->autotest_ = true;  // the layout file stays inside the project
        ed->engine_ = std::make_unique<Engine>();
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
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
        settle();
        ed->shell_->layout().maximize("viewport");
        settle();
    }
    ~SceneRig() {
        ed->projectWindows_.reset();
        ed->shell_.reset();
        ed->engine_->shutdown();
        ed.reset();
        std::error_code ignored;
        stdfs::remove_all(dir, ignored);
    }

    // The editor's frame without its window. Returns how long the editor's part took, in milliseconds (not the
    // engine's picture).
    double frame() {
        ed->wakes_.begin_frame(ed->time_ += 1.0 / 60.0);
        ++ed->uiFrame_;
        ed->view_camera_sync();
        ed->engine_->redraw(1);  // as the window does: a moved camera is a new picture
        const auto from = std::chrono::steady_clock::now();
        auto flags = ed->panel_flags();
        ed->shell_->sync(flags);
        ed->sceneInput_.next(1.0f / 60.0f);
        if (ed->projectWindows_) ed->projectWindows_->frame();
        ed->sync_inspector();
        ed->shell_->begin(1280, 800, 1.0f, 0.0f);
        ed->shell_->declare_dock();
        ed->declare_status_bar();
        ed->shell_->end(flags);
        if (ed->projectWindows_) ed->projectWindows_->events();
        ed->draw_viewport();
        ed->queue_.pump([this](const std::string& name, const Json& args) { return ed->run_queued(name, args); }, 10.0);
        return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - from).count();
    }
    // Frames until nothing of the project's files is left to run.
    void settle() {
        for (int i = 0; i < 3; ++i) frame();
        const auto end = std::chrono::steady_clock::now() + std::chrono::seconds(60);
        while (ed->projectWindows_ && !ed->projectWindows_->idle() && std::chrono::steady_clock::now() < end) {
            std::this_thread::sleep_for(std::chrono::milliseconds(1));
            frame();
        }
        for (int i = 0; i < 4; ++i) frame();
    }
    // As the editor's window hands an event over.
    void send(const InputEvent& e) {
        const Routed to = ed->shell_->router().route(ed->shell_->ui(), e, PanelSide{});
        if (to.toPanels) ed->sceneInput_.push(e, 1.0f);
    }
    void press(Vec2 at, std::uint8_t mods = 0) {
        send(InputEvent::move(at.x, at.y, 0.0, mods));
        frame();
        send(InputEvent::down(at.x, at.y, 0.0, toolui::PointerButton::Primary, mods));
        frame();
    }
    void move_to(Vec2 at, std::uint8_t mods = 0) {
        send(InputEvent::move(at.x, at.y, 0.0, mods));
        frame();
    }
    void release(Vec2 at, std::uint8_t mods = 0) {
        send(InputEvent::up(at.x, at.y, 0.0, toolui::PointerButton::Primary, mods));
        frame();
        settle();
    }
    void key(toolui::UiKey k, std::uint8_t mods = 0) {
        send(InputEvent::key_down(k, mods));
        frame();
        send(InputEvent::key_up(k, mods));
        frame();
    }
    // editor.ui.<name> as an agent's thread asks for it: queued, and answered over the frames that follow.
    CommandResult ask(const std::string& name, const Json& args, const CapabilitySet& caps) {
        std::atomic<bool> done{false}, giveUp{false};
        CommandResult out;
        std::thread caller([&] {
            const CommandContextScope scope({CommandCaller::Agent, caps, nullptr});
            out = ed->queue_.call(name, args, &giveUp);
            done = true;
        });
        const auto end = std::chrono::steady_clock::now() + std::chrono::seconds(60);
        while (!done && std::chrono::steady_clock::now() < end) {
            frame();
            ed->agent_after_frame();
            std::this_thread::sleep_for(std::chrono::milliseconds(1));
        }
        giveUp = true;
        caller.join();
        return out;
    }
    // Waits, without a frame, until a command of a file's code is in the queue: moving the pointer on until it sends one.
    void until_queued(Vec2 from, float step = 40.0f) {
        const auto end = std::chrono::steady_clock::now() + std::chrono::seconds(60);
        for (int i = 1; ed->queue_.size() == 0 && std::chrono::steady_clock::now() < end; ++i) {
            move_to({from.x + step * float(i % 5), from.y});
            const auto soon = std::chrono::steady_clock::now() + std::chrono::milliseconds(200);
            while (ed->queue_.size() == 0 && std::chrono::steady_clock::now() < soon)
                std::this_thread::sleep_for(std::chrono::milliseconds(1));
        }
        REQUIRE(ed->queue_.size() > 0);
    }
    // Entities whose name is `name`.
    int named(const std::string& name) {
        World& world = ed->engine_->world();
        int n = 0;
        for (const Entity e : world.entities()) n += world.info(e).name == name ? 1 : 0;
        return n;
    }
    // The item of the scene's list whose id has `part`, null: none.
    Json item(const std::string& part) const {
        std::vector<Json> open{toolui::registry_json(ed->shell_->ui())};
        while (!open.empty()) {
            const Json at = std::move(open.back());
            open.pop_back();
            if (at.is_object()) {
                const auto id = at.find("id");
                if (id != at.end() && id->is_string() && id->get<std::string>().find(part) != std::string::npos)
                    return at;
            }
            if (at.is_structured())
                for (const Json& child : at) open.push_back(child);
        }
        return nullptr;
    }
    // The middle of an item, in the window's points.
    Vec2 middle(const std::string& part) const {
        const Json found = item(part);
        REQUIRE_MESSAGE(found.is_object(), "no item " << part);
        const Json& r = found["rect"];
        return {r[0].get<float>() + r[2].get<float>() * 0.5f, r[1].get<float>() + r[3].get<float>() * 0.5f};
    }
    // Looks down at the lamp from a little above.
    void look_at_lamp(float pitch = -40.0f) {
        ed->viewCam_.free = ed->viewCam_.placed = true;
        ed->viewCam_.camera.orthographic = false;
        ed->viewCam_.camera.pivot = {2.0, 0.0, 0.0};
        ed->viewCam_.camera.yaw = 0.0f;
        ed->viewCam_.camera.pitch = pitch;
        ed->viewCam_.camera.distance = 20.0;
        ++ed->viewCam_.cut;
        settle();
    }
    float range(const char* id = "lamp") {
        World& world = ed->engine_->world();
        const Light* light = world.get<Light>(world.find_by_id(id));
        REQUIRE(light);
        return light->range;
    }
    ProjectScene& scene() { return ed->projectWindows_->scene(); }
    std::string label(const char* file) {
        const SceneDrawing* d = scene().drawing(file);
        return d && !d->labels.empty() ? d->labels.front().text : std::string();
    }
    // The free camera, turned `degrees` around what it looks at.
    void orbit(float degrees) {
        ed->viewCam_.free = ed->viewCam_.placed = true;
        ed->viewCam_.camera.orthographic = false;
        ed->viewCam_.camera.yaw += degrees;
        ed->viewCam_.camera.distance = 30.0;
    }
};

double median_of(std::vector<double> v) {
    std::sort(v.begin(), v.end());
    return v.empty() ? 0.0 : v[v.size() / 2];
}

constexpr const char* kLamp =
    R"(,{"id":"lamp","components":{"Transform":{"position":[2,0,0]},"Light":{"type":"point","range":3}}})";

constexpr const char* kReach = R"js(
let drawn = 0;
export default {
  title: { en: "Reach", es: "Alcance" },
  for: "Light",
  draw(ctx) {
    drawn++;
    const r = ctx.values.range;
    return [
      { kind: "circle", at: [0, 0, 0], radius: r, normal: [0, 0, 1] },
      { kind: "text", at: [0, 1, 0], text: String(drawn) },
      { kind: "handle", id: "range", at: [r, 0, 0], axis: "x", on: "move" },
    ];
  },
  on: {
    move(drag, ctx) {
      ctx.set("range", Math.round(Math.abs(drag.local[0]) * 100) / 100, { id: drag.of });
    },
  },
};
)js";

constexpr const char* kScatter = R"js(
export default {
  title: "Scatter",
  for: "Light",
  brush: { radius: 1, spacing: 0.5, on: "plane" },
  on: {
    stroke(ctx, dabs) {
      ctx.set("range", ctx.values.range + dabs.length);
    },
  },
};
)js";

// A canvas the shapes are painted into, read back pixel by pixel: 400 x 300, a unit of the world is 100 of them.
struct Picture {
    std::shared_ptr<toolui::Canvas> canvas = std::make_shared<toolui::Canvas>();
    toolui_test::Stage stage{[this](toolui::Ui& ui) {
        toolui::NodeDesc node = toolui_test::box(400.0f, 300.0f);
        node.canvas = canvas;
        ui.leaf("scene", node);
    }};
    toolui::IconAtlas icons;
    render::UiGlyphAtlas glyphs;
    std::vector<render::UiGlyphQuad> scratch;
    toolui::DrawList list;

    // The most light within two pixels of (x, y) once `json` is drawn, seen by `camera`.
    toolui_test::Canvas draw(const Json& json, const SceneProjector& camera, bool flat) {
        icons.attach(5);
        SceneShapeBudget budget;
        SceneSpace space;
        space.flat = flat;
        SceneDrawing drawing;
        const std::string problem = resolve_scene_shapes(json, space, budget, drawing);
        REQUIRE_MESSAGE(problem.empty(), problem);
        SceneOverlay overlay;
        overlay.begin(*canvas, &stage.ui, {}, {400.0f, 300.0f}, 1.0f);
        paint_scene_drawing(drawing, camera, stage.ui.theme(), overlay);
        stage.frame();
        glyphs.begin_frame();
        icons.begin_frame();
        list.begin({stage.width, stage.height, stage.scale}, icons.white());
        toolui::paint(stage.ui, list, icons, glyphs, scratch);
        return toolui_test::raster(list.frame());
    }
};

// The brightest pixel within `reach` of (x, y).
float lit(const toolui_test::Canvas& c, int x, int y, int reach = 2) {
    float most = 0.0f;
    for (int j = y - reach; j <= y + reach; ++j)
        for (int i = x - reach; i <= x + reach; ++i)
            if (i >= 0 && j >= 0 && i < c.width && j < c.height)
                most = std::max({most, c.red(i, j), c.green(i, j), c.blue(i, j)});
    return most;
}

}  // namespace

TEST_CASE("project scene: each shape, in a 2D view and in a 3D one, by the pixels of the canvas") {
    SceneProjector front{Mat4::identity(), {200.0f, 150.0f}, {100.0f, 100.0f}};
    SceneProjector top = front;
    top.viewProj = Mat4::rotate_x_deg(90.0f);  // (x, y, z) seen from above: z goes down the picture
    struct Case {
        const char* json;
        bool flat;
        Vec2 on, off;  // a pixel the shape lights and one it does not
    };
    const Case cases[] = {
        {R"([{"kind":"line","from":[-1,0.5],"to":[1,0.5]}])", true, {200, 100}, {200, 150}},
        {R"([{"kind":"polyline","points":[[-1,-0.5],[0,-0.8],[1,-0.5]]}])", true, {200, 230}, {200, 180}},
        {R"([{"kind":"circle","at":[0,0],"radius":1}])", true, {300, 150}, {200, 150}},
        {R"([{"kind":"arc","at":[0,0],"radius":1,"from":0,"to":90}])", true, {271, 79}, {129, 221}},
        {R"([{"kind":"disc","at":[0,0],"radius":1}])", true, {200, 150}, {320, 30}},
        {R"([{"kind":"rect","at":[0,0],"size":[1,0.6]}])", true, {250, 150}, {200, 150}},
        {R"([{"kind":"box","at":[0,0],"size":[1,0.6,0.4]}])", true, {200, 120}, {200, 150}},
        {R"([{"kind":"sphere","at":[0,0],"radius":1}])", true, {200, 50}, {200, 150}},
        {R"([{"kind":"cone","at":[0,0],"direction":[1,0],"angle":90,"length":1}])", true, {235, 115}, {150, 150}},
        {R"([{"kind":"circle","at":[0,0,0],"radius":1}])", false, {200, 250}, {200, 150}},
        {R"([{"kind":"disc","at":[0,0,0],"radius":1}])", false, {200, 220}, {320, 30}},
        {R"([{"kind":"arc","at":[0,0,0],"radius":1,"normal":[0,0,1],"from":0,"to":180}])",
         false,
         {300, 150},
         {200, 250}},
        {R"([{"kind":"box","at":[0,0,0],"size":[1,0.6,0.4]}])", false, {200, 170}, {200, 150}},
        {R"([{"kind":"sphere","at":[0,0,0],"radius":1}])", false, {200, 250}, {240, 190}},
        {R"([{"kind":"rect","at":[0,0,0],"size":[1,0.6],"fill":"ok"}])", false, {200, 150}, {200, 250}},
        {R"([{"kind":"cone","at":[0,0,0],"direction":[0,0,1],"angle":90,"length":1}])", false, {235, 185}, {200, 120}},
        {R"([{"kind":"text","at":[0,0],"text":"HHHH"}])", true, {205, 150}, {100, 50}},
        {R"([{"kind":"icon","at":[0,0],"icon":"play","size":32}])", true, {200, 150}, {100, 50}},
    };
    for (const Case& c : cases) {
        CAPTURE(c.json);
        CAPTURE(c.flat);
        Picture picture;
        const toolui_test::Canvas pixels = picture.draw(Json::parse(c.json), c.flat ? front : top, c.flat);
        const bool letters = std::string_view(c.json).find("\"text\"") != std::string_view::npos;
        CHECK(lit(pixels, int(c.on.x), int(c.on.y), letters ? 12 : 2) > 0.1f);
        CHECK(lit(pixels, int(c.off.x), int(c.off.y)) < 0.05f);
    }
}

TEST_CASE("project scene: a wrong shape says which and why, and the limits leave the rest out") {
    SceneShapeBudget budget;
    SceneSpace space;
    SceneDrawing out;
    const auto wrong = [&](const char* json) {
        budget = {};
        return resolve_scene_shapes(Json::parse(json), space, budget, out);
    };
    CHECK(wrong(R"({"kind":"line"})").find("a list of shapes") != std::string::npos);
    CHECK(wrong(R"([{"kind":"circel"}])").find("circle") != std::string::npos);
    CHECK(wrong(R"([{"kind":"circle","at":[0,0],"radious":1}])").find("draw(ctx)[0]") != std::string::npos);
    CHECK(wrong(R"([{"kind":"line","from":[0,0],"to":[1,0],"of":"nobody"}])").find("nobody") != std::string::npos);
    CHECK_FALSE(wrong(R"([{"kind":"handle","id":"a","at":[0,0]},{"kind":"handle","id":"a","at":[1,0]}])").empty());
    CHECK(out.handles.empty());  // nothing of a wrong list is kept

    Json many = Json::array();
    for (int i = 0; i < kSceneShapesPerFile + 25; ++i)
        many.push_back({{"kind", "line"}, {"from", {0, 0}}, {"to", {1, 0}}});
    budget = {};
    CHECK(resolve_scene_shapes(many, space, budget, out).empty());
    CHECK(out.shapes == kSceneShapesPerFile);
    CHECK(out.leftOut == 25);
}

TEST_CASE("project scene: a drawing follows the selection and its values, and a camera move asks the file nothing") {
    SceneRig rig(3, {{"tools/scene/reach.js", kReach}}, true, kLamp);
    rig.look_at_lamp();
    CHECK(rig.scene().drawing("scene/reach") == nullptr);  // nothing it is for is selected
    rig.ed->select_ids({"lamp"}, "lamp");
    rig.settle();
    REQUIRE(rig.label("scene/reach") == "1");
    REQUIRE(rig.scene().drawing("scene/reach")->handles.size() == 1);
    CHECK(rig.scene().drawing("scene/reach")->handles[0].at.x == doctest::Approx(5.0f));
    CHECK(rig.item("/handle:reach:range@lamp").is_object());
    // The file is not a JS tool of the project.
    for (const CommandInfo* command : rig.ed->engine_->commands().list())
        CHECK(command->name.find("reach") == std::string::npos);

    const int resolves = rig.scene().resolves(), pictures = rig.scene().pictures();
    for (int i = 0; i < 20; ++i) {
        rig.ed->viewCam_.camera.yaw += 2.0f;
        rig.frame();
    }
    CHECK(rig.scene().resolves() == resolves);
    CHECK(rig.scene().pictures() >= pictures + 19);
    CHECK(rig.label("scene/reach") == "1");

    // A still view: nothing is projected again and nothing asks for a frame.
    rig.settle();
    const int still = rig.scene().pictures();
    for (int i = 0; i < 10; ++i) rig.frame();
    CHECK(rig.scene().pictures() == still);
    // Only the editor's own look at the project's files (with no watcher, as here) still asks.
    const char* asker = rig.ed->wakes_.next().second;
    CHECK((asker == nullptr || std::string(asker) == "files"));

    // A value changed elsewhere: asked once more.
    World& world = rig.ed->engine_->world();
    world.get<Light>(world.find_by_id("lamp"))->range = 1.0f;
    world.bump_revision(world.find_by_id("lamp"));
    rig.settle();
    CHECK(rig.label("scene/reach") == "2");
    CHECK(rig.scene().drawing("scene/reach")->handles[0].at.x == doctest::Approx(3.0f));

    rig.ed->select_ids({}, "");
    rig.settle();
    CHECK(rig.scene().drawing("scene/reach") == nullptr);
    CHECK_FALSE(rig.item("/handle:reach").is_object());
}

TEST_CASE("project scene: draw(ctx) is told of a 2D view and of the running game") {
    const char* const tells = R"js(export default {
  title: "Tells",
  for: "Light",
  draw(ctx) {
    return [{ kind: "text", of: ctx.ids[0], at: [0, 0, 0], text: (ctx.flat ? "flat" : "deep") + " " + (ctx.playing ? "playing" : "editing") }];
  },
};
)js";
    SceneRig rig(1, {{"tools/scene/tells.js", tells}}, true, kLamp);
    rig.look_at_lamp();
    rig.ed->select_ids({"lamp"}, "lamp");
    rig.settle();
    CHECK(rig.label("scene/tells") == "deep editing");
    rig.ed->play_ = PlayState::Playing;  // the view is then the game's camera, which may be flat
    rig.settle();
    CHECK(rig.label("scene/tells").ends_with(" playing"));
    rig.ed->play_ = PlayState::Edit;
    rig.settle();
    CHECK(rig.label("scene/tells") == "deep editing");
    rig.ed->viewCam_.free = rig.ed->viewCam_.placed = true;
    rig.ed->viewCam_.camera.yaw = rig.ed->viewCam_.camera.pitch = 0.0f;
    rig.ed->viewCam_.camera.orthographic = true;  // straight down -z: 2D
    rig.settle();
    CHECK(rig.label("scene/tells") == "flat editing");
}

TEST_CASE("project scene: a handle is dragged, snaps as the move gizmo, is one step of Undo, and Esc puts back") {
    SceneRig rig(3, {{"tools/scene/reach.js", kReach}}, true, kLamp);
    rig.look_at_lamp();
    rig.ed->select_ids({"lamp"}, "lamp");
    rig.settle();
    const std::size_t steps = rig.ed->undo_.size();
    const Vec2 at = rig.middle("/handle:reach:range@lamp");

    rig.press(at);
    CHECK(rig.scene().holding());
    for (int i = 1; i <= 6; ++i) rig.move_to({at.x + 12.0f * float(i), at.y});
    rig.release({at.x + 72.0f, at.y});
    const float grown = rig.range();
    CHECK(grown > 3.2f);
    CHECK(rig.ed->undo_.size() == steps + 1);
    CHECK(rig.ed->selection().primary() == "lamp");  // the handle won over picking
    // The keyboard goes to the scene after the click, without set_focus: its keys reach the editor.
    rig.send(InputEvent::key_down(toolui::UiKey::Z, toolui::mods::kCtrl));
    rig.frame();
    CHECK(rig.ed->sceneInput_.pressed(toolui::UiKey::Z));
    rig.send(InputEvent::key_up(toolui::UiKey::Z, toolui::mods::kCtrl));
    rig.frame();
    rig.ed->undo();
    rig.settle();
    CHECK(rig.range() == 3.0f);
    CHECK(rig.ed->undo_.size() == steps);

    // Ctrl (Cmd on a Mac) snaps to the grid of the move gizmo.
    constexpr std::uint8_t kCommand = toolui::mods::kCtrl | toolui::mods::kSuper;
    const Vec2 again = rig.middle("/handle:reach:range@lamp");
    rig.press(again);
    rig.move_to({again.x + 40.0f, again.y}, kCommand);
    rig.move_to({again.x + 63.0f, again.y}, kCommand);
    rig.release({again.x + 63.0f, again.y}, kCommand);
    const float snapped = rig.range();
    CHECK(snapped > 3.0f);
    CHECK(std::abs(snapped * 4.0f - std::round(snapped * 4.0f)) < 1e-4f);  // 0.25, at whole x of the lamp

    // Esc in the middle: what was there, and no step.
    const std::size_t before = rig.ed->undo_.size();
    const Vec2 third = rig.middle("/handle:reach:range@lamp");
    rig.press(third);
    rig.move_to({third.x + 90.0f, third.y});
    rig.settle();
    CHECK(rig.range() != snapped);
    rig.key(toolui::UiKey::Escape);
    rig.release({third.x + 90.0f, third.y});
    CHECK(rig.range() == snapped);
    CHECK(rig.ed->undo_.size() == before);

    // Where the move gizmo and a handle overlap, the gizmo takes the press.
    rig.ed->gizmoMode_ = GizmoMode::Move;
    rig.ed->viewCam_.camera.distance = 80.0;  // the lamp's range is now a few pixels: under the gizmo's arrow
    ++rig.ed->viewCam_.cut;
    rig.settle();
    const Vec2 under = rig.middle("/handle:reach:range@lamp");
    rig.press(under);
    CHECK_FALSE(rig.scene().holding());
    rig.release(under);
    CHECK(rig.range() == snapped);
    rig.ed->gizmoMode_ = GizmoMode::Select;  // the same press with no gizmo takes the handle
    rig.settle();
    rig.press(under);
    CHECK(rig.scene().holding());
    rig.release(under);
    rig.ed->gizmoMode_ = GizmoMode::Move;
    rig.ed->viewCam_.camera.distance = 20.0;
    ++rig.ed->viewCam_.cut;
    rig.settle();

    // The press, the move and the release inside one frame.
    const Vec2 quick = rig.middle("/handle:reach:range@lamp");
    rig.move_to(quick);
    rig.send(InputEvent::down(quick.x, quick.y));
    rig.send(InputEvent::up(quick.x, quick.y));
    rig.frame();
    rig.settle();
    CHECK_FALSE(rig.scene().holding());
    CHECK(rig.range() == snapped);  // a click moves nothing
    CHECK(rig.ed->selection().primary() == "lamp");
}

TEST_CASE("project scene: a brush is armed like the editor's tools, and a stroke is one step of Undo") {
    SceneRig rig(3, {{"tools/scene/scatter.js", kScatter}}, true, kLamp);
    rig.look_at_lamp();
    CHECK(rig.scene().tools().empty());  // what it is for is not selected
    rig.ed->select_ids({"lamp"}, "lamp");
    rig.settle();
    REQUIRE(rig.scene().tools().size() == 1);
    CHECK(rig.scene().tools()[0].title == "Scatter");
    rig.scene().arm("scene/scatter");
    rig.settle();
    CHECK(rig.scene().armed());
    const Vec2 at = rig.middle("/brush:scatter");
    const std::size_t steps = rig.ed->undo_.size();

    const auto stroke = [&](float from) {
        rig.press({at.x + from, at.y});
        for (int i = 1; i <= 5; ++i) rig.move_to({at.x + from + 30.0f * float(i), at.y});
        rig.release({at.x + from + 150.0f, at.y});
    };
    stroke(-150.0f);
    const float one = rig.range();
    CHECK(one > 4.0f);
    CHECK(rig.ed->undo_.size() == steps + 1);
    stroke(0.0f);
    const float two = rig.range();
    CHECK(two > one);
    CHECK(rig.ed->undo_.size() == steps + 2);
    CHECK(rig.ed->selection().primary() == "lamp");  // a press of the brush picks nothing
    rig.ed->undo();
    rig.settle();
    CHECK(rig.range() == one);

    // Esc in the middle of a stroke puts back; a second Esc puts the brush down.
    rig.press(at);
    rig.move_to({at.x + 120.0f, at.y});
    rig.settle();
    rig.key(toolui::UiKey::Escape);
    rig.release({at.x + 120.0f, at.y});
    CHECK(rig.range() == one);
    CHECK(rig.scene().armed());
    rig.key(toolui::UiKey::Escape);
    CHECK_FALSE(rig.scene().armed());

    // [ and ] size the ring; the same button puts it down.
    rig.scene().arm("scene/scatter");
    rig.settle();
    rig.scene().arm("scene/scatter");
    CHECK_FALSE(rig.scene().armed());
}

TEST_CASE("project scene: an agent moves a handle and paints with a brush by the ids of the list") {
    SceneRig rig(3, {{"tools/scene/reach.js", kReach}, {"tools/scene/scatter.js", kScatter}}, true, kLamp);
    rig.look_at_lamp();
    rig.ed->select_ids({"lamp"}, "lamp");
    rig.settle();
    const Json handle = rig.item("/handle:reach:range@lamp");
    REQUIRE(handle.is_object());
    CHECK(handle["value"] == Json::array({5.0, 0.0, 0.0}));
    const std::size_t steps = rig.ed->undo_.size();
    const std::string id = handle["id"];
    auto set = toolui::registry_set(rig.ed->shell_->ui(), id, Json::array({8, 0, 0}));
    REQUIRE_MESSAGE(set.ok(), set.error().message);
    rig.settle();
    CHECK(rig.range() == 6.0f);
    CHECK(rig.ed->undo_.size() == steps + 1);
    // A distance along the axis.
    REQUIRE(toolui::registry_set(rig.ed->shell_->ui(), id, 2.0).ok());
    rig.settle();
    CHECK(rig.range() == 2.0f);
    const auto bad = toolui::registry_set(rig.ed->shell_->ui(), id, "far away");
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("distance") != std::string::npos);

    rig.scene().arm("scene/scatter");
    rig.settle();
    const Json brush = rig.item("/brush:scatter");
    REQUIRE(brush.is_object());
    REQUIRE(toolui::registry_set(rig.ed->shell_->ui(), brush["id"].get<std::string>(),
                                 Json::parse("[[0,0,0],[1,0,0],[2,0,0]]"))
                .ok());
    rig.settle();
    CHECK(rig.range() == 5.0f);
}

TEST_CASE("project scene: a file that fails, or a project nobody trusted, draws nothing and says so") {
    constexpr const char* kBroken = R"js(
export default {
  for: "Light",
  draw(ctx) { if (ctx.values.range > 2) throw new Error("boom"); return []; },
};
)js";
    {
        SceneRig rig(3, {{"tools/scene/broken.js", kBroken}}, true, kLamp);
        rig.look_at_lamp();
        rig.ed->select_ids({"lamp"}, "lamp");
        rig.settle();
        CHECK(rig.scene().hint().find("tools/scene/broken.js stopped") != std::string::npos);
        CHECK_FALSE(rig.scene().holding());
    }
    {
        SceneRig rig(3, {{"tools/scene/reach.js", kReach}}, false, kLamp);
        rig.look_at_lamp();
        rig.ed->select_ids({"lamp"}, "lamp");
        rig.settle();
        CHECK(rig.scene().drawing("scene/reach") == nullptr);
        CHECK(rig.scene().hint().find("not trusted") != std::string::npos);
    }
}

TEST_CASE("project scene: an agent gets no more through a handle than its own rights, and only a person allows") {
    constexpr const char* kPublisher = R"js(
export default {
  title: "Publisher",
  for: "Light",
  capabilities: ["read", "state", "publish"],
  draw(ctx) { return [{ kind: "handle", id: "go", at: [3, 0, 0], on: "go" }]; },
  on: { go(drag, ctx) {
    ctx.call("test.reached", {});
    try { ctx.call("test.publish", {}); } catch (refused) {}
  } },
};
)js";
    // What is there at the first look is what the person trusted with the project: the text that asks comes after.
    SceneRig rig(3, {{"tools/scene/pub.js", "export default { for: 'Light', draw() { return []; } };"}}, true, kLamp);
    const auto runs = std::make_shared<int>(0);
    CommandInfo info;
    info.name = "test.publish";
    info.summary = "Count a publication.";
    info.description = "Counts its runs.";
    info.capabilities = {Capability::Publish};
    rig.ed->engine_->commands().add(std::move(info), [runs](const Json&) {
        ++*runs;
        return Json::object();
    });
    const auto reached = std::make_shared<int>(0);
    CommandInfo plain;
    plain.name = "test.reached";
    plain.summary = "Count a call.";
    plain.description = "Counts its runs.";
    plain.capabilities = {Capability::Read};
    rig.ed->engine_->commands().add(std::move(plain), [reached](const Json&) {
        ++*reached;
        return Json::object();
    });
    rig.look_at_lamp();
    rig.ed->select_ids({"lamp"}, "lamp");
    rig.settle();
    put_file(rig.dir / "tools/scene/pub.js", kPublisher);
    rig.ed->projectWindows_->look_again();
    rig.settle();
    REQUIRE(rig.scene().entries().size() == 1);
    CHECK(rig.scene().entries()[0].asks);
    CHECK(rig.scene().hint().find("asks for more than an agent gets") != std::string::npos);

    const auto move = [&rig](bool agent) {
        const Json item = rig.item("/handle:pub:go@lamp");
        REQUIRE(item.is_object());
        if (agent) rig.ed->heldCaps_ = capability_sets::agent();
        const auto set = toolui::registry_set(rig.ed->shell_->ui(), item.value("id", ""), Json::array({4.0, 0.0, 0.0}));
        rig.ed->heldCaps_.reset();
        CHECK(set.ok());
        rig.settle();
    };
    // Nobody said yes: not even the person's drag publishes, and an agent cannot say it.
    move(false);
    CHECK(*runs == 0);
    rig.ed->heldCaps_ = capability_sets::agent();
    rig.scene().allow("scene/pub");
    rig.ed->heldCaps_.reset();
    CHECK(rig.scene().entries()[0].asks);
    rig.scene().allow("scene/pub");
    rig.settle();
    CHECK_FALSE(rig.scene().entries()[0].asks);
    move(true);
    CHECK(*runs == 0);
    // And through the command an agent calls, which gives the item its value before any frame of the press.
    rig.ed->agent_install();
    const std::string go = rig.item("/handle:pub:go@lamp").value("id", "");
    const Json value = {{"id", go}, {"value", Json::array({4.0, 0.0, 0.0})}};
    const int before = *reached;
    const CommandResult narrow = rig.ask("editor.ui.set", value, capability_sets::agent());
    REQUIRE_MESSAGE(narrow.ok, narrow.error.dump());
    rig.settle();
    CHECK(*reached == before + 1);  // the handler ran,
    CHECK(*runs == 0);              // with no more than the agent that asked may do
    move(false);
    CHECK(*runs == 1);
}

constexpr const char* kRocks = R"js(
export default {
  title: "Rocks",
  for: "Light",
  brush: { radius: 1, spacing: 0.5, on: "plane" },
  on: {
    stroke(ctx, dabs) {
      for (const dab of dabs)
        ctx.call("scene.spawn", { entity: { name: "rock", components: { Transform: { position: dab.point } } } });
    },
  },
};
)js";

constexpr const char* kMark = R"js(
export default {
  title: "Mark",
  for: "Light",
  draw(ctx) { return [{ kind: "handle", id: "at", at: [3, 0, 0], on: "move" }]; },
  on: { move(drag, ctx) { ctx.call("scene.spawn", { entity: { name: "mark" } }); } },
};
)js";

TEST_CASE("project scene: Esc takes back what ctx.call wrote, and runs nothing the stroke still asks for") {
    SceneRig rig(3, {{"tools/scene/rocks.js", kRocks}, {"tools/scene/mark.js", kMark}}, true, kLamp);
    rig.look_at_lamp();
    rig.ed->select_ids({"lamp"}, "lamp");
    rig.settle();
    // Something to redo, which a cancelled gesture leaves as it was.
    rig.ed->edit_command("test", "scene.spawn", {{"name", "undone"}}, nullptr, true, false);
    rig.ed->undo();
    const std::size_t redo = rig.ed->redo_.size(), steps = rig.ed->undo_.size();
    const bool dirty = rig.ed->dirty_;
    REQUIRE(redo == 1);

    rig.scene().arm("scene/rocks");
    rig.settle();
    const Vec2 at = rig.middle("/brush:rocks");
    rig.press(at);
    rig.until_queued(at);  // a command waits
    rig.key(toolui::UiKey::Escape);
    rig.release(at);
    CHECK(rig.named("rock") == 0);
    CHECK(rig.ed->undo_.size() == steps);
    CHECK(rig.ed->redo_.size() == redo);
    CHECK(rig.ed->dirty_ == dirty);

    // With rocks already placed.
    rig.press(at);
    rig.until_queued(at);
    rig.frame();
    REQUIRE(rig.named("rock") > 0);
    rig.until_queued(at, -40.0f);
    rig.key(toolui::UiKey::Escape);
    rig.release(at);
    CHECK(rig.named("rock") == 0);
    CHECK(rig.ed->undo_.size() == steps);
    CHECK(rig.ed->redo_.size() == redo);

    // A handle the same.
    rig.scene().disarm();
    rig.settle();
    const Vec2 handle = rig.middle("/handle:mark:at@lamp");
    rig.press(handle);
    rig.until_queued(handle, 15.0f);
    rig.frame();
    REQUIRE(rig.named("mark") > 0);
    rig.until_queued(handle, -15.0f);
    rig.key(toolui::UiKey::Escape);
    rig.release(handle);
    CHECK(rig.named("mark") == 0);
    CHECK(rig.ed->undo_.size() == steps);
    CHECK(rig.ed->redo_.size() == redo);
}

TEST_CASE("project scene: draw(ctx) reads the scene with ctx.call, which belongs to no gesture") {
    constexpr const char* kReads = R"js(
export default {
  title: "Reads",
  for: "Light",
  draw(ctx) {
    const lamp = ctx.call("scene.get_entity", { id: "lamp" });
    return [{ kind: "text", at: [0, 1, 0], text: lamp.dropped ? "dropped" : String(lamp.id) }];
  },
};
)js";
    SceneRig rig(3, {{"tools/scene/reads.js", kReads}}, true, kLamp);
    rig.look_at_lamp();
    rig.ed->select_ids({"lamp"}, "lamp");
    rig.settle();
    CHECK(rig.label("scene/reads") == "lamp");
}

TEST_CASE("project scene: a scene saved in the middle of a stroke is unsaved again after Esc") {
    SceneRig rig(3, {{"tools/scene/rocks.js", kRocks}}, true, kLamp);
    rig.look_at_lamp();
    rig.ed->select_ids({"lamp"}, "lamp");
    rig.settle();
    REQUIRE(rig.ed->save_scene_now());
    REQUIRE_FALSE(rig.ed->dirty_);
    rig.scene().arm("scene/rocks");
    rig.settle();
    const Vec2 at = rig.middle("/brush:rocks");
    rig.press(at);
    rig.until_queued(at);
    rig.frame();
    REQUIRE(rig.named("rock") > 0);
    REQUIRE(rig.ed->save_scene_now());
    rig.key(toolui::UiKey::Escape);
    rig.release(at);
    CHECK(rig.named("rock") == 0);
    CHECK(rig.ed->dirty_);  // the file holds the rocks
}

TEST_CASE("project scene: another's edit in the middle of a stroke stays when Esc comes") {
    SceneRig rig(3, {{"tools/scene/rocks.js", kRocks}}, true, kLamp);
    rig.look_at_lamp();
    rig.ed->select_ids({"lamp"}, "lamp");
    rig.settle();
    rig.scene().arm("scene/rocks");
    rig.settle();
    const Vec2 at = rig.middle("/brush:rocks");
    rig.press(at);
    rig.until_queued(at);
    rig.frame();
    const int before = rig.named("rock");
    REQUIRE(before > 0);
    rig.settle();
    rig.ed->edit_command("other", "scene.spawn", {{"name", "theirs"}}, nullptr, true, false);
    const int placed = rig.named("rock");
    rig.until_queued(at, -40.0f);
    rig.frame();
    rig.settle();
    REQUIRE(rig.named("rock") > placed);
    rig.key(toolui::UiKey::Escape);
    rig.release(at);
    CHECK(rig.named("theirs") == 1);
    CHECK(rig.named("rock") == placed);  // what lies under their edit is a step of Undo of its own
    CHECK(rig.ed->redo_.empty());
}

TEST_CASE("project scene: what a gesture still has to write is dropped when its scene is another") {
    SceneRig rig(3, {{"tools/scene/reach.js", kReach}}, true, kLamp);
    rig.look_at_lamp();
    rig.ed->select_ids({"lamp"}, "lamp");
    rig.settle();
    const Vec2 at = rig.middle("/handle:reach:range@lamp");
    rig.press(at);
    rig.until_queued(at);  // ctx.set of the lamp's range waits
    std::string err;
    REQUIRE_MESSAGE(rig.ed->engine_->load_scene("scenes/main.scene.json", &err), err);  // read again: the same ids
    rig.ed->sync_scene_path();
    rig.frame();
    rig.release(at);
    CHECK(rig.range() == 3.0f);
    CHECK_FALSE(rig.scene().holding());

    // Another scene opened in the editor ends what is held first.
    rig.ed->select_ids({"lamp"}, "lamp");
    rig.settle();
    rig.press(rig.middle("/handle:reach:range@lamp"));
    REQUIRE(rig.scene().holding());
    REQUIRE(rig.ed->open_scene("scenes/main.scene.json"));
    CHECK_FALSE(rig.scene().holding());
}

TEST_CASE("project scene: an agent's points are the pointer's: the surface's entity and the tiles' cell") {
    constexpr const char* kTell = R"js(
export default {
  title: "Tell",
  for: "Light",
  brush: { radius: 1, spacing: 0.5, on: ["surface", "tiles"] },
  on: {
    stroke(ctx, dabs) {
      for (const dab of dabs)
        ctx.call("scene.spawn", { entity: { name: dab.cell ? "cell " + dab.cell.join(" ") : "on " + dab.entity } });
    },
  },
};
)js";
    const std::string map = std::string(kLamp) +
                            R"(,{"id":"map","components":{"Transform":{"position":[-4,1,0]},)"
                            R"("Tilemap":{"tileSize":[1,1],"width":2,"height":2,"tiles":[0,0,0,0]}}})";
    SceneRig rig(1, {{"tools/scene/tell.js", kTell}}, true, map);
    rig.look_at_lamp();
    rig.ed->select_ids({"lamp"}, "lamp");
    rig.settle();
    rig.scene().arm("scene/tell");
    rig.settle();
    const std::string brush = rig.item("/brush:tell").value("id", "");
    const auto paint = [&](const Json& points) { return toolui::registry_set(rig.ed->shell_->ui(), brush, points); };
    const auto set = paint(Json::parse("[[0,0,0.5],[-3.5,0.5,0]]"));
    REQUIRE_MESSAGE(set.ok(), set.error().message);
    rig.settle();
    CHECK(rig.named("on e0") == 1);
    CHECK(rig.named("cell 0 0") == 1);
    const auto nothing = paint(Json::parse("[[6,3,0]]"));
    REQUIRE_FALSE(nothing.ok());
    CHECK(nothing.error().message.find("lands on nothing") != std::string::npos);
}

TEST_CASE("project scene: many brushes are one button, and the list of items is made only when it changes") {
    std::vector<std::pair<std::string, std::string>> files;
    for (int i = 0; i < 6; ++i) {
        std::string brush = kRocks;  // each its own title: two of one title are one (project_list_tests.cpp)
        brush.replace(brush.find("\"Rocks\""), 7, "\"Rocks " + std::to_string(i) + "\"");
        files.push_back({"tools/scene/b" + std::to_string(i) + ".js", brush});
    }
    SceneRig rig(1, files, true, kLamp);
    rig.look_at_lamp();
    rig.ed->select_ids({"lamp"}, "lamp");
    rig.settle();
    REQUIRE(rig.scene().tools().size() == 6);
    CHECK(rig.item("viewHeader/brushes").is_object());
    CHECK_FALSE(rig.item("viewHeader/brush-b0").is_object());
    rig.scene().arm("scene/b3");
    rig.settle();
    REQUIRE(rig.item("/brush:b3").is_object());
    const int made = rig.scene().lists();
    for (int i = 0; i < 20; ++i) rig.frame();
    CHECK(rig.scene().lists() == made);
    rig.ed->viewCam_.camera.yaw = 20.0f;
    ++rig.ed->viewCam_.cut;
    rig.settle();
    CHECK(rig.scene().lists() > made);
}

TEST_CASE("project scene: a handler that never ends is stopped with a line, and the pointer is not stuck") {
    constexpr const char* kHang = R"js(
export default {
  title: "Hang",
  for: "Light",
  draw(ctx) { return [{ kind: "handle", id: "go", at: [3, 0, 0], on: "go" }]; },
  on: { go(drag, ctx) { for (;;) {} } },
};
)js";
    SceneRig rig(3, {{"tools/scene/hang.js", kHang}}, true, kLamp);
    rig.look_at_lamp();
    rig.ed->select_ids({"lamp"}, "lamp");
    rig.settle();
    const std::size_t steps = rig.ed->undo_.size();
    const Vec2 at = rig.middle("/handle:hang:go@lamp");
    rig.press(at);
    CHECK(rig.scene().holding());
    rig.move_to({at.x + 30.0f, at.y});
    rig.release({at.x + 30.0f, at.y});
    CHECK_FALSE(rig.scene().holding());
    CHECK(rig.scene().hint().find("tools/scene/hang.js stopped") != std::string::npos);
    CHECK(rig.ed->undo_.size() == steps);
}

TEST_CASE("project scene: a file saved in the middle of a drag, and the view's menu") {
    SceneRig rig(3, {{"tools/scene/reach.js", kReach}}, true, kLamp);
    rig.look_at_lamp();
    rig.ed->select_ids({"lamp"}, "lamp");
    rig.settle();
    const Vec2 at = rig.middle("/handle:reach:range@lamp");
    rig.press(at);
    rig.move_to({at.x + 40.0f, at.y});
    std::string next = kReach;
    next.replace(next.find("String(drawn)"), std::string("String(drawn)").size(), "\"new\"");
    put_file(rig.dir / "tools/scene/reach.js", next);
    const auto until = std::chrono::steady_clock::now() + std::chrono::seconds(60);
    float x = 40.0f;
    while (rig.label("scene/reach") != "new" && std::chrono::steady_clock::now() < until) {
        std::this_thread::sleep_for(std::chrono::milliseconds(5));
        rig.ed->time_ += 0.5;  // the editor looks at the folder now and then
        rig.move_to({at.x + (x = x == 40.0f ? 60.0f : 40.0f), at.y});
    }
    rig.release({at.x + x, at.y});
    CHECK_FALSE(rig.scene().holding());
    CHECK(rig.label("scene/reach") == "new");

    // Off from the view's menu: nothing drawn, no handle; kept for the person.
    rig.scene().show("scene/reach", false);
    rig.settle();
    CHECK(rig.scene().drawing("scene/reach") == nullptr);
    CHECK_FALSE(rig.item("/handle:reach").is_object());
    REQUIRE(rig.scene().entries().size() == 1);
    CHECK_FALSE(rig.scene().entries()[0].on);
    CHECK(rig.scene().entries()[0].title == "Reach");
    rig.scene().show("scene/reach", true);
    rig.scene().show_all(false);
    rig.settle();
    CHECK(rig.scene().drawing("scene/reach") == nullptr);
    rig.scene().show_all(true);
    rig.settle();
    CHECK(rig.scene().drawing("scene/reach") != nullptr);
}

TEST_CASE("project scene: the game's picture is the same with a project's drawings and without") {
    SceneRig rig(3, {{"tools/scene/reach.js", kReach}}, true, kLamp);
    rig.look_at_lamp();
    rig.ed->select_ids({"lamp"}, "lamp");
    const auto shot = [&] {
        rig.settle();
        const CommandResult r = rig.ed->engine_->commands().call("game.screenshot", Json::object());
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        Json out = r.result;
        out.erase("path");
        return out.dump();
    };
    const std::string with = shot();
    REQUIRE(rig.scene().drawing("scene/reach") != nullptr);
    rig.scene().show_all(false);
    const std::string without = shot();
    CHECK(with == without);
}

TEST_CASE("project scene: the cost of the scene view with no project file") {
    SceneRig rig(200);
    REQUIRE(rig.ed->shell_->shown("viewport"));
    REQUIRE(rig.ed->engine_->renderer()->game_target_texture().valid());
    rig.ed->select_ids({"e0", "e1", "e2"}, "e0");
    rig.settle();
    std::vector<double> turning, still;
    for (int i = 0; i < 120; ++i) {
        rig.orbit(1.0f);
        turning.push_back(rig.frame());
    }
    for (int i = 0; i < 120; ++i) still.push_back(rig.frame());
    MESSAGE("scene view, no tools/scene: a frame while orbiting " << median_of(turning) << " ms, a still one "
                                                                  << median_of(still) << " ms");
    const char* owner = rig.ed->wakes_.next().second;
    MESSAGE("frame asked for at rest by: " << std::string(owner ? owner : "nobody"));
    CHECK(median_of(turning) < 200.0);  // far above what it takes: a safety net, not the budget
}

TEST_CASE("project scene: the cost of 1,000 shapes, of a drag of a handle and of rest") {
    const char* kMany = R"js(export default {
  for: "Light",
  draw(ctx) {
    const out = [{ kind: "handle", id: "range", at: [ctx.values.range, 0, 0], axis: "x", on: "move" }];
    for (let i = 0; i < 900; i++) out.push({ kind: "line", from: [i % 30 / 10, 0, i / 300], to: [i % 30 / 10, 1, i / 300] });
    for (let i = 0; i < 100; i++) out.push({ kind: "circle", at: [0, i / 50, 0], radius: 2 });
    return out;
  },
  on: { move(drag, ctx) { ctx.set("range", Math.abs(drag.local[0]), { id: drag.of }); } },
};
)js";
    SceneRig rig(200, {{"tools/scene/many.js", kMany}}, true, kLamp);
    rig.look_at_lamp();
    rig.ed->select_ids({"lamp"}, "lamp");
    rig.settle();
    REQUIRE(rig.scene().drawing("scene/many"));
    CHECK(rig.scene().drawing("scene/many")->shapes == 1001);

    const int asked = rig.scene().resolves(), painted = rig.scene().pictures();
    std::vector<double> turning, still, dragging;
    for (int i = 0; i < 120; ++i) {
        rig.orbit(1.0f);
        turning.push_back(rig.frame());
    }
    CHECK(rig.scene().resolves() == asked);  // a camera that moves reads no list again
    CHECK(rig.scene().pictures() >= painted + 120);
    rig.look_at_lamp();
    for (int i = 0; i < 120; ++i) still.push_back(rig.frame());
    const char* owner = rig.ed->wakes_.next().second;
    CHECK_MESSAGE((!owner || std::string(owner) == "files"), "frame asked for at rest by: " << owner);

    const Vec2 at = rig.middle("/handle:many:range@lamp");
    rig.press(at);
    REQUIRE(rig.scene().holding());
    // A move of the pointer: all the main thread does until the value is written and drawn again.
    for (int i = 1; i <= 40; ++i) {
        rig.send(InputEvent::move(at.x + float(i), at.y));
        double spent = rig.frame();
        const auto end = std::chrono::steady_clock::now() + std::chrono::seconds(60);
        while (!rig.ed->projectWindows_->idle() && std::chrono::steady_clock::now() < end) {
            std::this_thread::sleep_for(std::chrono::milliseconds(1));
            spent += rig.frame();
        }
        spent += rig.frame();
        dragging.push_back(spent);
    }
    CHECK(rig.range() > 3.0f);
    CHECK(rig.scene().resolves() > asked);
    rig.release(at);
    MESSAGE("1,000 shapes: a frame while orbiting " << median_of(turning) << " ms, a still one " << median_of(still)
                                                    << " ms, a move of a dragged handle in all its frames "
                                                    << median_of(dragging) << " ms");
    CHECK(median_of(turning) < 200.0);  // safety nets
    CHECK(median_of(dragging) < 200.0);
}

TEST_CASE("project scene: the examples of docs/EXTENDING_EDITOR.md do what they say") {
    std::ifstream in(fs::path_from_utf8(FA_REPO_ROOT "/docs/EXTENDING_EDITOR.md"), std::ios::binary);
    std::string doc{std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>()};
    std::erase(doc, '\r');
    std::vector<std::pair<std::string, std::string>> files;
    for (std::size_t open = doc.find("```js\n"); open != std::string::npos; open = doc.find("```js\n", open + 1)) {
        const std::size_t from = open + 6;
        const std::string text = doc.substr(from, doc.find("```", from) - from);
        if (text.starts_with("// tools/scene/")) files.emplace_back(text.substr(3, text.find('\n') - 3), text);
    }
    REQUIRE(files.size() == 2);

    SceneRig rig(1, files, true, kLamp);
    rig.look_at_lamp();
    rig.ed->select_ids({"lamp"}, "lamp");
    rig.settle();
    const std::size_t steps = rig.ed->undo_.size();

    const Vec2 at = rig.middle("/handle:reach:range@lamp");
    rig.press(at);
    for (int i = 1; i <= 4; ++i) rig.move_to({at.x + 15.0f * float(i), at.y});
    rig.release({at.x + 60.0f, at.y});
    CHECK(rig.range() > 3.0f);
    CHECK(rig.ed->undo_.size() == steps + 1);

    // The brush has no `for`, so it is in the toolbar whatever is selected.
    rig.ed->projectWindows_->scene().arm("scene/scatter");
    rig.settle();
    REQUIRE(rig.scene().armed());
    const std::size_t before = rig.ed->engine_->world().entities().size();
    const Vec2 from = rig.ed->vpImageMin_ + Vec2{rig.ed->vpImageSize_.x * 0.3f, rig.ed->vpImageSize_.y * 0.7f};
    rig.press(from);
    rig.move_to({from.x + 80.0f, from.y});
    rig.release({from.x + 80.0f, from.y});
    CHECK(rig.ed->engine_->world().entities().size() > before);
    CHECK(rig.ed->undo_.size() == steps + 2);
}
