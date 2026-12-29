// The Terrain, Foliage, Tilemap, Spline, Bone, Vehicle, Soft body and Model paint sections of the Inspector built headless with a
// fake host: a still one asks for no frame, a narrow one cuts no control, the modes and Clear reach the host, and the tileset palette draws the tiles in
// view, picks by click and drag, zooms with Ctrl and the wheel and takes the height its grip is dragged to.
#include <doctest.h>

#include <algorithm>
#include <array>
#include <chrono>
#include <filesystem>
#include <map>
#include <memory>
#include <string>
#include <thread>
#include <vector>

#include "bone_section.h"
#include "dressup_section.h"
#include "dressup_ui.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/scene/character_kit.h"
#include "fa/scene/components.h"
#include "fa/scene/vehicle.h"
#include "fa/scene/world.h"
#include "foliage_section.h"
#include "level_sections.h"
#include "shell.h"
#include "scene_paint_section.h"
#include "soft_body_section.h"
#include "spline_section.h"
#include "terrain_section.h"
#include "tilemap_section.h"
#include "tool_parts.h"
#include "tool_sections.h"
#include "vehicle_section.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using fa::Json;
using fa::Vec2;
using fa::editor::BoneHost;
using fa::editor::BoneSection;
using fa::editor::BoneTool;
using fa::editor::BoneUi;
using fa::editor::DressupHost;
using fa::editor::DressupSection;
using fa::editor::DressupUi;
using fa::editor::FoliageHost;
using fa::editor::FoliageMode;
using fa::editor::FoliageSection;
using fa::editor::FoliageUi;
using fa::editor::ScenePaintHost;
using fa::editor::ScenePaintSection;
using fa::editor::SoftBodyHost;
using fa::editor::SoftBodySection;
using fa::editor::SoftBodyUi;
using fa::editor::SplineHost;
using fa::editor::SplineSection;
using fa::editor::SplineUi;
using fa::editor::TerrainHost;
using fa::editor::TerrainMode;
using fa::editor::TerrainSection;
using fa::editor::TerrainUi;
using fa::editor::TilemapHost;
using fa::editor::TilemapMode;
using fa::editor::TilemapPaletteView;
using fa::editor::TilemapSection;
using fa::editor::TilemapUi;
using fa::editor::VehicleHost;
using fa::editor::VehiclePanelState;
using fa::editor::VehicleSection;
using toolui::InputEvent;

namespace {

struct Textures : fa::editor::PictureStore {
    std::uint64_t next = 0;
    std::uint64_t make(int, int) override { return ++next; }
    void update(std::uint64_t, int, int, int, int, const std::uint8_t*, int) override {}
    void destroy(std::uint64_t) override {}
    std::uint32_t view(std::uint64_t id) const override { return static_cast<std::uint32_t>(id); }
};

struct Window {
    double time = 10.0;
    stdfs::path dir;
    std::unique_ptr<fa::editor::Shell> shell;
    std::array<bool, fa::editor::kShellPanels> on{};
    std::array<bool*, fa::editor::kShellPanels> flags{};
    std::map<std::string, std::string> names;  // agent name -> node
    std::function<void(toolui::Ui&)> body;
    std::string area;
    float width = 360.0f, height = 860.0f;  // of the area, which scrolls what does not fit
    static constexpr float kWidth = 1024.0f, kHeight = 900.0f;

    Window() {
        dir = fa::fs::make_temp_dir("fa_tool_sections").value();
        shell = std::make_unique<fa::editor::Shell>(dir / "layout.json", dir / "missing.ini", nullptr);
        for (std::size_t i = 0; i < flags.size(); ++i) flags[i] = &on[i];
    }
    ~Window() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    fa::editor::ToolNamed named() {
        return [this](std::string_view name, std::string_view node) { names[std::string(name)] = std::string(node); };
    }
    void frame() {
        shell->sync(flags);
        shell->begin(int(kWidth), int(kHeight), 1.0f, 0.0f);
        toolui::Ui& ui = shell->ui();
        toolui::NodeDesc desc;
        desc.layout.height = height;
        desc.layout.scroll = toolui::ScrollAxis::Y;
        desc.input.focus = true;
        desc.input.keepsKeyboard = true;  // as the section of the Inspector: a press leaves the keyboard in it
        desc.layout.width = width;
        desc.layout.shrink = 0.0f;
        area = ui.child_id("tool-area");
        ui.open("tool-area", desc);
        body(ui);
        ui.close();
        shell->end(flags);
    }
    void settle() {
        for (int i = 0; i < 8; ++i) frame();
    }
    void send(const InputEvent& event) {
        (void)shell->ui().feed(event);
        frame();
        frame();
    }
    const toolui::Node* node(const std::string& name) {
        const auto found = names.find(name);
        return found == names.end() ? nullptr : shell->ui().find(found->second);
    }
    Vec2 middle(const std::string& name) {
        const toolui::Node* n = node(name);
        REQUIRE_MESSAGE(n, name);
        return {n->rect.x + n->rect.w * 0.5f, n->rect.y + n->rect.h * 0.5f};
    }
    void press(Vec2 p) {
        time += 2.0;
        send(InputEvent::move(p.x, p.y, time));
        send(InputEvent::down(p.x, p.y, time));
    }
    void release(Vec2 p) {
        send(InputEvent::up(p.x, p.y, time + 0.05));
        settle();
    }
    void click(Vec2 p) {
        press(p);
        release(p);
    }
    void click(const std::string& name) { click(middle(name)); }
    void drag(Vec2 from, Vec2 to) {
        press(from);
        send(InputEvent::move(to.x, to.y, time + 0.02));
        release(to);
    }
    bool still() {
        toolui::Ui& ui = shell->ui();
        const toolui::FrameNeed need = ui.next_frame(ui.now() + 100.0, {int(kWidth), int(kHeight), 1.0f});
        return !need.build && !need.draw && need.wakeIn < 0.0;
    }
    // Every node of the area that takes room lies inside its width.
    void check_nothing_cut() {
        const toolui::Ui& ui = shell->ui();
        const toolui::Node* root = ui.find(area);
        REQUIRE(root);
        const std::string under = area + "/";
        for (const toolui::Node& n : ui.nodes()) {
            if (std::string_view(n.id).substr(0, under.size()) != under) continue;
            CHECK_MESSAGE(std::string_view(n.kind) != "error", std::string(n.id));  // two things with one key
            if (!n.shown || n.rect.w <= 0.0f) continue;
            CHECK_MESSAGE(n.rect.x + n.rect.w <= root->rect.x + root->rect.w + 0.5f, std::string(n.id));
            CHECK_MESSAGE(n.rect.x >= root->rect.x - 0.5f, std::string(n.id));
        }
    }
};

struct Terrain {
    Window w;
    TerrainSection section;
    TerrainUi state;
    TerrainHost host;
    Json layers = Json::array({Json{{"albedo", "assets/terrain/a_rather_long_layer_name_of_grass.png"}},
                               Json{{"albedo", "assets/terrain/rock.png"}}});
    std::vector<TerrainMode> modes;

    Terrain() {
        host.state = &state;
        host.name = "a ground with a rather long name";
        host.layers = &layers;
        host.samples = 1025;
        host.maxRadius = 64.0f;
        host.setMode = [this](TerrainMode m) {
            modes.push_back(m);
            state.mode = m;
        };
        host.thumbnail = [](const std::string&) { return std::nullopt; };
        host.named = w.named();
        w.body = [this](toolui::Ui& ui) { section.declare(ui, host); };
        w.settle();
    }
};

struct Foliages {
    Window w;
    FoliageSection section;
    FoliageUi state;
    FoliageHost host;
    fa::Foliage component;
    std::vector<FoliageMode> modes;
    int clears = 0, scatters = 0;

    Foliages() {
        host.state = &state;
        host.id = "forest";
        host.name = "a forest with a rather long name";
        host.foliage = &component;
        host.hasGround = true;
        host.hasRule = true;
        host.maxRadius = 64.0f;
        host.setMode = [this](FoliageMode m) {
            modes.push_back(m);
            state.mode = m;
        };
        host.scatter = [this] { ++scatters; };
        host.clear = [this] { ++clears; };
        host.named = w.named();
        w.body = [this](toolui::Ui& ui) { section.declare(ui, host); };
        w.settle();
    }
};

struct Tiles {
    Window w;
    TilemapSection section;
    TilemapUi state;
    TilemapHost host;
    fa::Tilemap map;
    std::vector<fa::editor::TilemapLayerRow> layers{{"ground", "ground"}, {"above", "a layer with a long name"}};
    Textures textures;
    fa::Image pixels;
    fa::editor::ImagePicture picture{textures};
    fa::editor::ToolTileset tileset;
    std::vector<TilemapMode> modes;
    float height = TilemapPaletteView::kDefaultHeight;
    int brushes = 0;

    explicit Tiles(int side = 1024) {
        map.tileset = "assets/tiles.png";
        map.tileSize = {16.0f, 16.0f};
        pixels.width = pixels.height = side;
        pixels.rgba.assign(static_cast<std::size_t>(side) * side * 4, 200);
        picture.resize(side, side);
        picture.mark_all();
        picture.upload(pixels, pixels.rgba.size());
        tileset.picture = &picture;
        tileset.pixels = &pixels;
        tileset.width = tileset.height = side;
        tileset.serial = 1;
        state.paletteZoom = 2.0f;
        host.state = &state;
        host.id = "ground";
        host.name = "ground";
        host.map = &map;
        host.layers = &layers;
        host.tileset = &tileset;
        host.paletteHeight = height;
        host.setMode = [this](TilemapMode m) {
            modes.push_back(m);
            state.mode = m;
        };
        host.setLogic = [this](bool logic) { state.editLogic = logic; };
        host.selectLayer = [](const std::string&) {};
        host.setLocked = [](const std::string&, bool) {};
        host.useBrush = [this] { ++brushes; };
        host.pickTerrain = [](int) {};
        host.setPaletteHeight = [this](float h) { host.paletteHeight = height = h; };
        host.tileImage = [](int) { return std::nullopt; };
        host.named = w.named();
        w.body = [this](toolui::Ui& ui) { section.declare(ui, host); };
        w.settle();
    }
    Vec2 tile(int index) {
        const toolui::Node* canvas = w.node("tm:palette");
        REQUIRE(canvas);
        const auto at = section.palette().tile_middle(host, index);
        REQUIRE_MESSAGE(at, index);
        return {canvas->rect.x + at->x, canvas->rect.y + at->y};
    }
    std::size_t items() {
        std::vector<toolui::NodeItem> out;
        const toolui::NodeItems* list = w.shell->ui().items(section.palette().canvas_id());
        REQUIRE(list);
        list->items(out);
        return out.size();
    }
};

struct Splines {
    Window w;
    SplineSection section;
    SplineUi state;
    SplineHost host;
    fa::Spline component;
    fa::SplineCurve curve;
    Json points = Json::array();
    std::vector<std::string> written;  // "delete", "mode", "type width", "end", "cancel"

    explicit Splines(int count = 4) {
        for (int i = 0; i < count; ++i) points.push_back(Json{{"position", Json::array({i * 5.0, 0.0, 0.0})}});
        rebuild();
        host.state = &state;
        host.id = "road";
        host.name = "a road with a rather long name";
        host.spline = &component;
        host.curve = &curve;
        host.points = [this]() -> const Json& { return points; };
        host.setEditing = [this](bool on) { state.editing = on; };
        host.setField = [this](const char* field, const Json&) { written.emplace_back(field); };
        host.setPoints = [this](const char* what, const Json& next) {
            written.emplace_back(what);
            points = next;
            rebuild();
            return true;
        };
        host.typePoints = [this](const char* what, const Json& next) {
            written.push_back(std::string("type ") + what);
            points = next;
            rebuild();
        };
        host.typeEnd = [this](bool cancel) { written.emplace_back(cancel ? "cancel" : "end"); };
        host.named = w.named();
        w.body = [this](toolui::Ui& ui) { section.declare(ui, host); };
        w.settle();
    }
    void rebuild() {
        component.points = points;
        curve = fa::build_spline_curve(component);
        ++host.revision;
    }
    void changed() {
        w.shell->ui().invalidate();
        w.settle();
    }
    std::size_t count_of(const std::string& what) const {
        return static_cast<std::size_t>(std::count(written.begin(), written.end(), what));
    }
    void key(toolui::UiKey k) {
        w.send(InputEvent::key_down(k));
        w.send(InputEvent::key_up(k));
        w.settle();
    }
};

struct Bones {
    Window w;
    BoneSection section;
    BoneUi state;
    BoneHost host;
    std::vector<std::string> done;  // "tool 1", "finish", "bind", "auto", "autorig"...

    Bones() {
        host.state = &state;
        host.rig = true;
        host.parentName = "a hero with a rather long name";
        host.spriteName = "an arm with a rather long name";
        host.bones = {{"b1", "hero/a shoulder with a long name/an upper arm"}, {"b2", "hero/leg"}};
        host.skinName = "arm";
        host.skinBones = {{"0", "upper"}, {"1", "lower"}};
        host.chains = {"hand -> a target with a rather long name"};
        host.setTool = [this](BoneTool tool) {
            done.push_back("tool " + std::to_string(static_cast<int>(tool)));
            state.tool = tool;
            w.shell->ui().invalidate();
        };
        host.finish = [this] { done.emplace_back("finish"); };
        host.cancel = [this] { done.emplace_back("cancel"); };
        host.useSelected = [this] { done.emplace_back("use"); };
        host.bind = [this] { done.emplace_back("bind"); };
        host.autoWeights = [this] { done.emplace_back("auto"); };
        host.autorig = [this] { done.emplace_back("autorig"); };
        host.named = w.named();
        w.height = 880.0f;
        w.body = [this](toolui::Ui& ui) { section.declare(ui, host); };
        w.settle();
    }
    void changed() {
        w.names.clear();
        w.shell->ui().invalidate();
        w.settle();
    }
};

// A car with two axles that has been driven for a few seconds, and what its section asks of the editor.
struct Vehicles {
    Window w;
    VehicleSection section;
    VehiclePanelState state;
    VehicleHost host;
    fa::World world;
    fa::VehicleLayout layout;
    std::shared_ptr<fa::VehicleRecording> recording;
    std::vector<std::string> done;

    Vehicles() {
        const fa::Entity car = world.create("car", "car");
        world.add<fa::Vehicle>(car);
        std::vector<fa::VehicleRecording::WheelInfo> infos;
        int i = 0;
        for (const char* id : {"front left wheel with a long name", "fr", "rl", "rr"}) {
            const fa::Entity wheel = world.create(id, id);
            world.add<fa::Wheel>(wheel);
            infos.push_back({wheel, id, {}});
            fa::VehicleWheelLayout lw;
            lw.wheel = wheel;
            lw.centre = {i % 2 ? 0.8f : -0.8f, 0.0f, i < 2 ? -1.3f : 1.2f};
            lw.slot.axle = i < 2 ? 0 : 1;
            layout.wheels.push_back(lw);
            host.wheels.push_back({id, id, world.get<fa::Wheel>(wheel)});
            ++i;
        }
        recording = std::make_shared<fa::VehicleRecording>(infos, 600, 1.0f / 60.0f);
        for (int k = 0; k < 120; ++k) recording->sample(world, {}, car, 1.0f / 60.0f);
        host.state = &state;
        host.scene = host.worldScene = "scenes/road.scene.json";
        host.id = "car";
        host.vehicle = world.get<fa::Vehicle>(car);
        host.layout = &layout;
        host.recording = recording.get();
        host.component = [](const std::string&, const char* component) {
            return std::string(component) == "Vehicle" ? Json{{"finalDrive", 3.5}} : Json{{"tyreGrip", 1.1}};
        };
        host.nameOf = [](const std::string&) { return std::string("a car with a rather long name"); };
        host.tune = [this](const std::vector<std::string>& ids, const char* component, const char* field, float) {
            done.push_back("tune " + std::to_string(ids.size()) + " " + component + "." + field);
        };
        host.tuneEnd = [this](bool cancel) { done.emplace_back(cancel ? "cancel" : "end"); };
        host.apply = [this] { done.emplace_back("apply"); };
        host.discard = [this](const std::string& scene) {
            done.push_back("discard " + scene);
            state.edits.erase(scene);
        };
        host.check = [this] { done.emplace_back("check"); };
        host.named = w.named();
        w.height = 880.0f;
        w.body = [this](toolui::Ui& ui) { section.declare(ui, host); };
        w.settle();
    }
    void changed() {
        w.names.clear();
        w.shell->ui().invalidate();
        w.settle();
    }
    void reveal(const std::string& name) {
        const toolui::Node* n = w.node(name);
        REQUIRE_MESSAGE(n, name);
        (void)w.shell->reveal(std::string(n->id));
        w.settle();
    }
    void click(const std::string& name) {
        reveal(name);
        w.click(name);
    }
};

}  // namespace

TEST_CASE("the level's row: a press and Down reach the host, it shows the unsaved mark and still asks for no frame") {
    Window w;
    std::string node;
    bool unsaved = false, selected = false;
    int presses = 0, downs = 0;
    w.body = [&](toolui::Ui& ui) {
        const fa::editor::LevelRowResult r = fa::editor::level_row(ui, "arena", unsaved, selected);
        node = r.node;
        presses += r.pressed ? 1 : 0;
        downs += r.down ? 1 : 0;
        w.names["level"] = r.node;
    };
    w.settle();
    REQUIRE(w.node("level"));
    CHECK(w.node("level")->role == toolui::Role::TreeItem);
    CHECK(w.node("level")->name == "arena");
    CHECK_FALSE(w.node("level")->selected);
    CHECK(w.still());

    w.click(w.middle("level"));
    CHECK(presses == 1);
    CHECK(w.shell->ui().focus() == node);
    w.send(InputEvent::key_down(toolui::UiKey::Down));
    w.send(InputEvent::key_up(toolui::UiKey::Down));
    CHECK(downs == 1);
    w.send(InputEvent::key_down(toolui::UiKey::Enter));
    w.send(InputEvent::key_up(toolui::UiKey::Enter));
    CHECK(presses == 2);
    unsaved = selected = true;
    w.shell->ui().invalidate();
    w.settle();
    CHECK(w.node("level")->name == "arena *");
    CHECK(w.node("level")->selected);
    CHECK(w.still());
}

TEST_CASE("the Terrain section: still, it asks for no frame; a mode reaches the host and nothing is cut at 240 px") {
    Terrain t;
    CHECK(t.w.still());
    for (const char* name : {"ter:section", "ter:mode:sculpt", "ter:mode:paint", "ter:mode:holes"})
        CHECK_MESSAGE(t.w.node(name), name);
    t.w.click("ter:mode:sculpt");
    REQUIRE(t.modes.size() == 1);
    CHECK(t.modes[0] == TerrainMode::Sculpt);
    CHECK(t.w.node("ter:sculpt:raise"));
    CHECK(t.w.node("ter:radius"));
    for (const TerrainMode mode : {TerrainMode::Sculpt, TerrainMode::Paint, TerrainMode::Holes}) {
        t.state.mode = mode;
        t.w.width = 240.0f;
        t.w.shell->ui().invalidate();
        t.w.settle();
        t.w.check_nothing_cut();
    }
    // the mode that is on, pressed again, gives the tool up
    t.w.width = 360.0f;
    t.state.mode = TerrainMode::Sculpt;
    t.w.shell->ui().invalidate();
    t.w.settle();
    t.w.click("ter:mode:sculpt");
    CHECK(t.modes.back() == TerrainMode::Off);
}

TEST_CASE("the Foliage section: Clear asks first, a mode reaches the host and nothing is cut at 240 px") {
    Foliages f;
    CHECK(f.w.still());
    f.w.click("fol:mode:add");
    REQUIRE(f.modes.size() == 1);
    CHECK(f.modes[0] == FoliageMode::Add);
    f.w.click("fol:scatter");
    CHECK(f.scatters == 1);
    f.w.click("fol:clear");
    CHECK(f.clears == 0);
    CHECK(f.state.clearArmed);
    f.w.click("fol:clear");
    CHECK(f.clears == 1);
    CHECK_FALSE(f.state.clearArmed);
    f.w.width = 240.0f;
    f.w.shell->ui().invalidate();
    f.w.settle();
    f.w.check_nothing_cut();
    CHECK(f.w.still());
}

TEST_CASE("the Tilemap section: the palette draws what is in view, a click picks a tile and a drag a block") {
    Tiles t;
    CHECK(t.w.still());
    // 64 x 64 tiles of 16 px at zoom 2: only those of the canvas are items
    const toolui::Node* canvas = t.w.node("tm:palette");
    REQUIRE(canvas);
    const std::size_t most = static_cast<std::size_t>(canvas->rect.w / 32.0f + 2.0f) *
                             static_cast<std::size_t>(canvas->rect.h / 32.0f + 2.0f);
    CHECK(t.items() > 0);
    CHECK(t.items() <= most);
    CHECK(t.items() < 4096 / 8);

    t.w.click(t.tile(5));
    CHECK(t.state.tile == 5);
    CHECK(t.brushes == 1);
    CHECK(t.state.palettePicks == 1);

    t.w.drag(t.tile(1), t.tile(66));
    REQUIRE(!t.modes.empty());
    CHECK(t.modes.back() == TilemapMode::Stamp);
    CHECK(t.state.stamp.w == 2);
    CHECK(t.state.stamp.h == 2);
    CHECK(t.state.stamp.tiles == std::vector<int>{1, 2, 65, 66});
}

TEST_CASE("the Tilemap section: Ctrl and the wheel zoom the palette, the grip under it changes its height") {
    Tiles t;
    const Vec2 over = t.w.middle("tm:palette");
    const float zoom = t.state.paletteZoom;
    t.w.send(InputEvent::move(over.x, over.y, t.w.time));
    t.w.send(InputEvent::wheel(over.x, over.y, 0.0f, 1.0f, false, t.w.time));
    CHECK(t.state.paletteZoom == zoom);  // the wheel alone moves the picture
    t.w.send(InputEvent::wheel(over.x, over.y, 0.0f, -1.0f, false, t.w.time, toolui::mods::kCtrl));
    CHECK(t.state.paletteZoom > zoom);
    t.w.settle();

    const Vec2 grip = t.w.middle("tm:palette:grip");
    t.w.drag(grip, {grip.x, grip.y + 100.0f});
    CHECK(t.height == doctest::Approx(TilemapPaletteView::kDefaultHeight + 100.0f));
    const toolui::Node* canvas = t.w.node("tm:palette");
    REQUIRE(canvas);
    CHECK(canvas->rect.h == doctest::Approx(t.height));
    CHECK(t.w.still());
}

TEST_CASE("the Tilemap section: an animated tile that can be seen is due a frame, one out of sight is not") {
    Tiles t;
    const auto animating = [&] { return t.section.palette().animating(t.w.shell->ui()); };
    const auto again = [&] {
        t.w.shell->ui().invalidate();
        t.w.settle();
    };
    CHECK_FALSE(animating());
    fa::TileAnimation animation;
    animation.frames = {{0, 100.0f}, {1, 100.0f}};
    animation.totalMs = 200.0f;
    t.state.paletteMarks.animations = {animation};
    t.state.paletteMarks.animationOf = {{0, 0}};
    again();
    CHECK(animating());
    // the picture moved past the tile: nothing of it moves
    const Vec2 over = t.w.middle("tm:palette");
    t.w.send(InputEvent::wheel(over.x, over.y, 0.0f, 200.0f, true, t.w.time));
    t.w.settle();
    CHECK_FALSE(animating());
    t.w.send(InputEvent::wheel(over.x, over.y, 0.0f, -200.0f, true, t.w.time));
    t.w.settle();
    CHECK(animating());
    // the whole canvas is below the fold of what holds the section: nothing is seen of it
    t.w.height = 40.0f;
    again();
    const toolui::Node* canvas = t.w.node("tm:palette");
    REQUIRE(canvas);
    REQUIRE_FALSE(canvas->visible());
    CHECK_FALSE(animating());
    t.w.shell->ui().scroll_into_view(t.section.palette().canvas_id());
    again();
    CHECK(animating());
}

TEST_CASE("the Tilemap section: the palette gives the wheel up where it has nothing more that way, and keeps a zoom") {
    Tiles t;
    t.w.height = 300.0f;  // a short Inspector: the section scrolls
    t.w.shell->ui().invalidate();
    t.w.settle();
    toolui::Ui& ui = t.w.shell->ui();
    ui.scroll_into_view(t.section.palette().canvas_id());
    ui.invalidate();
    t.w.settle();
    const auto scrolled = [&] { return ui.scroll_offset(t.w.area).y; };
    const auto over = [&] {
        const toolui::Node* n = t.w.node("tm:palette");
        REQUIRE(n);
        return Vec2{n->rect.x + n->rect.w * 0.5f, std::max(n->rect.y, n->clip.y) + 20.0f};
    };
    const auto wheel = [&](float dy, std::uint8_t modifiers = 0) {
        const Vec2 at = over();
        t.w.send(InputEvent::wheel(at.x, at.y, 0.0f, dy, true, t.w.time, modifiers));
        t.w.settle();
    };
    const float start = scrolled();
    REQUIRE(start > 0.0f);
    wheel(20.0f);  // the picture has more below: it takes the wheel
    CHECK(scrolled() == start);
    wheel(-20.0f);
    CHECK(scrolled() == start);
    const float zoom = t.state.paletteZoom;
    wheel(-20.0f, toolui::mods::kCtrl);  // at the top, where a plain wheel would go on
    CHECK(t.state.paletteZoom > zoom);
    CHECK(scrolled() == start);
    wheel(-100000.0f);  // back to the top of the picture, however the zoom left it
    CHECK(scrolled() == start);
    wheel(-20.0f);  // nothing more up there: the section scrolls
    CHECK(scrolled() < start);

    Tiles few(64);  // the whole picture is in view
    few.w.height = 300.0f;
    few.w.shell->ui().invalidate();
    few.w.settle();
    toolui::Ui& other = few.w.shell->ui();
    other.scroll_into_view(few.section.palette().canvas_id());
    other.invalidate();
    few.w.settle();
    const float before = other.scroll_offset(few.w.area).y;
    const toolui::Node* n = few.w.node("tm:palette");
    REQUIRE(n);
    few.w.send(
        InputEvent::wheel(n->rect.x + 20.0f, std::max(n->rect.y, n->clip.y) + 20.0f, 0.0f, -20.0f, true, few.w.time));
    few.w.settle();
    CHECK(other.scroll_offset(few.w.area).y < before);
}

TEST_CASE("the Tilemap section: the arrows move the choice, Shift makes it a block, Enter picks it") {
    Tiles t;  // 64 columns and rows of 16 px tiles
    const auto key = [&](toolui::UiKey k, std::uint8_t modifiers = 0) {
        t.w.send(InputEvent::key_down(k, modifiers, t.w.time));
        t.w.send(InputEvent::key_up(k, modifiers, t.w.time));
        t.w.settle();
    };
    t.w.click(t.tile(5));  // a press gives the palette the keyboard
    REQUIRE(t.state.tile == 5);
    key(toolui::UiKey::Right);
    CHECK(t.state.tile == 5);  // shown, not picked yet
    CHECK(t.state.paletteDragTo == 6);
    key(toolui::UiKey::Enter);
    CHECK(t.state.tile == 6);
    CHECK(t.state.palettePicks == 2);
    CHECK(t.state.paletteDragTo == -1);

    // Escape drops the choice
    key(toolui::UiKey::Down);
    CHECK(t.state.paletteDragTo == 70);
    key(toolui::UiKey::Escape);
    CHECK(t.state.paletteDragTo == -1);
    CHECK(t.state.tile == 6);

    key(toolui::UiKey::Down, toolui::mods::kShift);
    key(toolui::UiKey::Right, toolui::mods::kShift);
    CHECK(t.state.paletteDragFrom == 6);
    CHECK(t.state.paletteDragTo == 71);
    key(toolui::UiKey::Enter);
    CHECK(t.state.stamp.w == 2);
    CHECK(t.state.stamp.h == 2);
    CHECK(t.state.stamp.tiles == std::vector<int>({6, 7, 70, 71}));
    CHECK(t.state.mode == TilemapMode::Stamp);

    // far from the start, the chosen tile is brought into view
    for (int i = 0; i < 20; ++i) key(toolui::UiKey::Down);
    for (int i = 0; i < 20; ++i) key(toolui::UiKey::Right);
    REQUIRE(t.state.paletteDragTo >= 0);
    CHECK(t.section.palette().tile_middle(t.host, t.state.paletteDragTo));
}

TEST_CASE("the Tilemap section: the palette shows where its view is in the picture") {
    const auto marks = [](Tiles& t) {
        std::vector<toolui::CanvasOp> out;
        const toolui::Node* canvas = t.w.node("tm:palette");
        REQUIRE(canvas);
        REQUIRE(canvas->canvas);
        for (const toolui::CanvasOp& op : canvas->canvas->ops)
            if (op.radius > 0.0f) out.push_back(op);
        return out;
    };
    Tiles t;
    const std::vector<toolui::CanvasOp> before = marks(t);
    REQUIRE(before.size() == 2);  // there is more below and to the right
    const Vec2 over = t.w.middle("tm:palette");
    t.w.send(InputEvent::wheel(over.x, over.y, 0.0f, 500.0f, true, t.w.time));
    t.w.settle();
    const std::vector<toolui::CanvasOp> after = marks(t);
    REQUIRE(after.size() == 2);
    CHECK(after[0].p[0].y > before[0].p[0].y);  // the upright one went down
    CHECK(after[1].p[0].x == before[1].p[0].x);
    Tiles few(64);
    few.state.paletteZoom = 1.0f;
    few.w.shell->ui().invalidate();
    few.w.settle();
    CHECK(marks(few).empty());
}

TEST_CASE("a swatch's picture is made for its size: the first build of one asks for the next") {
    Window w;
    w.body = [](toolui::Ui&) {};
    w.settle();
    w.body = [](toolui::Ui& ui) { fa::editor::tool_swatch(ui, "swatch", std::nullopt, 24.0f); };
    toolui::Ui& ui = w.shell->ui();
    ui.invalidate();
    w.frame();
    CHECK(ui.next_frame(ui.now(), {int(Window::kWidth), int(Window::kHeight), 1.0f}).build);
    w.settle();
    CHECK(w.still());
}

TEST_CASE("the Tilemap section: nothing is cut at 240 px, in every mode and on the logic layer") {
    Tiles t;
    t.w.width = 240.0f;
    for (const TilemapMode mode : {TilemapMode::Brush, TilemapMode::Rect, TilemapMode::Fill, TilemapMode::Stamp}) {
        for (const bool logic : {false, true}) {
            t.state.mode = mode;
            t.state.editLogic = logic;
            t.w.shell->ui().invalidate();
            t.w.settle();
            t.w.check_nothing_cut();
        }
    }
}

TEST_CASE("tool pictures: a full tile atlas starts again, asks for one more frame and settles") {
    const auto made = fa::fs::make_temp_dir("fa-tool-pictures");
    REQUIRE(made.ok());
    const stdfs::path dir = made.value();
    fa::Image img;
    img.width = img.height = 256;
    img.rgba.assign(std::size_t(256) * 256 * 4, 200);
    const std::string root = fa::fs::path_to_utf8(dir);
    const std::string file = fa::fs::path_to_utf8(dir / "tiles.png");
    REQUIRE(fa::save_png(img, file).ok());
    {
        fa::editor::ToolPictures pictures;
        const fa::editor::ToolTileset* set = pictures.tileset(root, file, 1);
        REQUIRE(set);
        for (int i = 0; i < 4000 && set->loading; ++i) {
            std::this_thread::sleep_for(std::chrono::milliseconds(5));
            pictures.update();
        }
        REQUIRE_FALSE(set->loading);
        REQUIRE_MESSAGE(set->problem.empty(), set->problem);
        const fa::Tilemap tm;
        for (int i = 0; i < 80; ++i) (void)pictures.tile(tm, i, false);  // every cell but the preview's
        pictures.update();
        CHECK_FALSE(pictures.busy());
        (void)pictures.tile(tm, 80, false);  // one more than it holds
        CHECK(pictures.busy());
        CHECK(pictures.update());
        CHECK_FALSE(pictures.busy());
        for (int i = 40; i < 104; ++i) (void)pictures.tile(tm, i, false);  // the most a section shows fits again
        CHECK_FALSE(pictures.busy());
        CHECK_FALSE(pictures.update());
    }
    std::error_code ignored;
    stdfs::remove_all(dir, ignored);
}

TEST_CASE("the Spline section: still, it asks for no frame; the list follows the picked point and a row picks one") {
    Splines sp(200);
    CHECK(sp.w.still());
    for (const char* name :
         {"spl:section", "spl:editing", "spl:closed", "spl:space:3d", "spl:list", "spl:row:0", "spl:nopoint"})
        CHECK_MESSAGE(sp.w.node(name), name);
    CHECK_FALSE(sp.w.node("spl:row:150"));  // only the rows in view
    sp.w.click("spl:row:2");
    CHECK(sp.state.selected == 2);
    CHECK(sp.w.node("spl:width"));
    sp.state.selected = 150;  // as a press on the point in the viewport
    sp.changed();
    CHECK(sp.w.node("spl:row:150"));
    CHECK(sp.w.still());
    sp.w.click("spl:editing");
    CHECK(sp.state.editing);
    CHECK(sp.w.node("spl:armed"));
    CHECK(sp.written.empty());
}

TEST_CASE(
    "the Spline section: a typed number is one gesture, Delete works from the list and nothing is cut at 240 px") {
    Splines sp(4);
    sp.state.selected = 1;
    sp.changed();
    sp.w.click("spl:width");
    sp.w.send(InputEvent::typed("7"));
    sp.key(toolui::UiKey::Enter);
    CHECK(sp.points[1].value("width", 0.0) == 7.0);
    CHECK(sp.count_of("end") == 1);
    CHECK(sp.count_of("cancel") == 0);
    CHECK_FALSE(sp.points[0].contains("width"));

    sp.w.click("spl:mode:bezier");
    CHECK(sp.count_of("mode") == 1);
    CHECK(sp.w.node("spl:tangentIn"));
    CHECK(sp.w.node("spl:tangentOut"));
    sp.w.width = 240.0f;
    sp.changed();
    sp.w.check_nothing_cut();
    CHECK(sp.w.still());

    sp.w.click("spl:row:2");
    sp.key(toolui::UiKey::Delete);
    CHECK(sp.count_of("delete") == 1);
    CHECK(sp.points.size() == 3);
    sp.w.click("spl:delete");  // two points are the fewest: the third goes, no more
    CHECK(sp.points.size() == 2);
    sp.w.click("spl:delete");
    CHECK(sp.points.size() == 2);
    CHECK(sp.count_of("delete") == 2);
}

TEST_CASE("the Spline section: what follows a spline offers to select it; in Play it offers nothing") {
    Splines sp(3);
    std::string shown;
    sp.host.spline = nullptr;
    sp.host.uses = {{"main", "the main road"}};
    sp.host.show = [&](const std::string& id) { shown = id; };
    sp.changed();
    sp.w.click("spl:use:0");
    CHECK(shown == "main");
    sp.host.playing = true;
    sp.w.names.clear();
    sp.changed();
    CHECK(sp.w.node("spl:playing"));
    CHECK_FALSE(sp.w.node("spl:use:0"));
}

TEST_CASE("the Bone section: still, it asks for no frame; a mode reaches the host and nothing is cut at 240 px") {
    Bones b;
    CHECK(b.w.still());
    for (const char* name : {"bone:section", "bone:tool:chain", "bone:tool:weights", "bone:tool:ik", "bone:bindroot",
                             "bone:bind", "bone:rig:open"})
        CHECK_MESSAGE(b.w.node(name), name);
    CHECK_FALSE(b.w.node("bone:armed"));
    CHECK_FALSE(b.w.node("bone:radius"));
    b.w.click("bone:tool:weights");
    CHECK(b.state.tool == BoneTool::Weights);
    b.changed();
    for (const char* name : {"bone:armed", "bone:radius", "bone:strength", "bone:weights:bone", "bone:autoweights"})
        CHECK_MESSAGE(b.w.node(name), name);
    b.w.click("bone:mode:set");
    CHECK(b.state.mode == 1);
    b.w.click("bone:autoweights");
    CHECK(b.done.back() == "auto");
    for (const BoneTool tool : {BoneTool::Chain, BoneTool::Weights, BoneTool::Ik}) {
        b.state.tool = tool;
        b.state.error = "skin.bind: a reason that is long enough to need more than one line in a narrow window";
        b.w.width = 240.0f;
        b.changed();
        b.w.check_nothing_cut();
        CHECK(b.w.still());
    }
    // the mode that is on, pressed again, gives the tool up
    b.w.width = 360.0f;
    b.state.tool = BoneTool::Ik;
    b.changed();
    b.w.click("bone:tool:ik");
    CHECK(b.state.tool == BoneTool::Off);
}

TEST_CASE("the Bone section: the chain's buttons wait for points, a name is typed and the root is picked from a list") {
    Bones b;
    b.state.tool = BoneTool::Chain;
    b.changed();
    b.w.click("bone:chain:finish");  // no points yet: greyed out
    b.w.click("bone:chain:cancel");
    CHECK(b.done.empty());
    b.state.chain = {{0.0f, 0.0f}, {0.0f, 10.0f}};
    b.changed();
    b.w.click("bone:chain:finish");
    b.w.click("bone:chain:cancel");
    CHECK(b.done == std::vector<std::string>{"finish", "cancel"});

    b.w.click("bone:chain:prefix");
    b.w.send(InputEvent::typed("x"));
    CHECK(b.state.chainPrefix != "bone");
    CHECK(b.state.chainPrefix.find('x') != std::string::npos);

    b.w.click("bone:bindroot");
    b.w.settle();
    REQUIRE(b.w.node("bone:bindroot:leg"));
    b.w.click("bone:bindroot:leg");
    CHECK(b.state.bindRoot == "b2");

    b.w.click("bone:bindselected");  // the selection is no bone: greyed out
    b.w.click("bone:bind");
    CHECK(b.done.back() == "bind");
    CHECK(std::count(b.done.begin(), b.done.end(), "use") == 0);
}

TEST_CASE("the Bone section: a sprite with no rig starts folded; in Play it offers nothing") {
    Bones b;
    b.host.rig = false;
    b.changed();
    CHECK(b.w.node("bone:section"));
    CHECK_FALSE(b.w.node("bone:tool:chain"));
    b.section.open();
    b.changed();
    CHECK(b.w.node("bone:tool:chain"));
    b.host.playing = true;
    b.changed();
    CHECK(b.w.node("bone:playing"));
    CHECK_FALSE(b.w.node("bone:tool:chain"));
    CHECK_FALSE(b.w.node("bone:bind"));
    b.host.playing = false;
    b.host.flat = false;  // a perspective view: the tools say so and keep the auto-rig link
    b.changed();
    CHECK(b.w.node("bone:notflat"));
    CHECK_FALSE(b.w.node("bone:tool:chain"));
    b.w.click("bone:rig:open");
    CHECK(b.done.back() == "autorig");
}

TEST_CASE("the Vehicle section: a fold at a time, still it asks for no frame, and nothing is cut at 240 px") {
    for (const float width : {360.0f, 240.0f}) {
        Vehicles v;
        CAPTURE(width);
        v.w.width = width;
        v.changed();
        CHECK(v.w.node("veh:graph:speed"));
        CHECK(v.w.node("veh:graph:wheel"));
        CHECK_FALSE(v.w.node("veh:top"));
        CHECK(v.section.live());
        CHECK(v.w.still());
        v.w.check_nothing_cut();

        v.click("veh:head:graphs");
        v.changed();
        CHECK_FALSE(v.w.node("veh:graph:speed"));
        CHECK_FALSE(v.section.live());
        for (const char* fold : {"wheels", "curves", "tune", "report"}) {
            CAPTURE(fold);
            v.click(std::string("veh:head:") + fold);
            CHECK(v.section.live() == (std::string_view(fold) == "wheels" || std::string_view(fold) == "curves"));
            CHECK(v.w.still());
            v.w.check_nothing_cut();
            v.click(std::string("veh:head:") + fold);
        }
        v.click("veh:head:wheels");
        v.changed();
        CHECK(v.w.node("veh:top"));
        v.click("veh:head:wheels");
        v.click("veh:head:curves");
        v.changed();
        CHECK(v.w.node("veh:curve:torque"));
        CHECK(v.w.node("veh:curve:across"));
        CHECK(v.w.node("veh:tyre_of"));
    }
    Vehicles none;
    none.host.recording = nullptr;
    none.changed();
    CHECK(none.w.node("veh:noRun"));
    CHECK_FALSE(none.w.node("veh:graph:speed"));
}

TEST_CASE("the Vehicle section: a tuned number is one gesture, the kept changes are applied or asked about") {
    Vehicles v;
    v.click("veh:head:graphs");
    v.click("veh:head:tune");
    v.reveal("veh:tune:Vehicle.finalDrive");
    const Vec2 from = v.w.middle("veh:tune:Vehicle.finalDrive");
    v.w.drag(from, {from.x + 40.0f, from.y});
    REQUIRE(v.done.size() >= 2);
    CHECK(v.done.front() == "tune 1 Vehicle.finalDrive");
    CHECK(std::count(v.done.begin(), v.done.end(), "end") == 1);
    CHECK(v.done.back() == "end");
    // A value of an axle goes to both of its wheels.
    v.done.clear();
    v.reveal("veh:tune:Wheel.tyreGrip:1");
    const Vec2 wheel = v.w.middle("veh:tune:Wheel.tyreGrip:1");
    v.w.drag(wheel, {wheel.x + 40.0f, wheel.y});
    REQUIRE_FALSE(v.done.empty());
    CHECK(v.done.front() == "tune 2 Wheel.tyreGrip");

    v.click("veh:head:tune");
    v.done.clear();
    v.state.edits[v.host.scene].set("car", "Vehicle", "finalDrive", 4.0);
    v.changed();
    v.click("veh:apply");
    CHECK(v.done == std::vector<std::string>{"apply"});
    v.done.clear();
    v.click("veh:discard");
    v.changed();
    CHECK(v.done.empty());
    v.click("veh:discard:no");
    CHECK(v.done.empty());
    v.click("veh:discard");
    v.click("veh:discard:yes");
    CHECK(v.done == std::vector<std::string>{"discard scenes/road.scene.json"});
    CHECK(v.state.edits.empty());

    v.done.clear();
    v.click("veh:head:report");
    v.click("veh:check");
    CHECK(v.done == std::vector<std::string>{"check"});
}

TEST_CASE("the Soft body section: still, it asks for no frame; Delete waits for a point and a fourth one") {
    Window w;
    SoftBodySection section;
    SoftBodyUi state;
    SoftBodyHost host;
    std::vector<std::string> done;
    host.state = &state;
    host.id = "blob";
    host.shape = static_cast<int>(fa::SoftBody2DShape::Circle);
    host.points = 10;
    host.setEditing = [&](bool on) { state.editing = on; };
    host.removePoint = [&] { done.emplace_back("remove"); };
    host.fromSprite = [&] { done.emplace_back("trace"); };
    host.named = w.named();
    w.body = [&](toolui::Ui& ui) { section.declare(ui, host); };
    const auto changed = [&] {
        w.names.clear();
        w.shell->ui().invalidate();
        w.settle();
    };
    w.settle();

    CHECK(w.still());
    for (const char* name : {"sb:section", "sb:edit", "sb:shape", "sb:firstedit", "sb:delete"})
        CHECK_MESSAGE(w.node(name), name);
    CHECK_FALSE(w.node("sb:alpha"));  // no sprite
    CHECK_FALSE(w.node("sb:armed"));
    w.click("sb:edit");
    CHECK(state.editing);
    CHECK(w.node("sb:armed"));
    w.click("sb:delete");  // no point picked
    CHECK(done.empty());
    state.selected = 2;
    changed();
    w.click("sb:delete");
    CHECK(done == std::vector<std::string>{"remove"});
    host.points = 3;  // the fewest an outline keeps
    changed();
    w.click("sb:delete");
    CHECK(done.size() == 1);

    host.hasSprite = true;
    host.shape = static_cast<int>(fa::SoftBody2DShape::Polygon);
    changed();
    CHECK_FALSE(w.node("sb:firstedit"));
    w.click("sb:alpha");
    CHECK(done.back() == "trace");
    w.width = 240.0f;
    changed();
    w.check_nothing_cut();
    CHECK(w.still());

    host.playing = true;
    changed();
    CHECK(w.node("sb:playing"));
    CHECK_FALSE(w.node("sb:edit"));
}

TEST_CASE("the Model paint section: folded it asks for nothing; armed it shows the brush, still and whole at 240 px") {
    Window w;
    ScenePaintSection section;
    ScenePaintHost host;
    std::vector<bool> armed;
    int controls = 0;
    host.name = "a crate with a rather long name of its own, painted";
    host.document = "assets/models/a_rather_long_folder_name/a_crate_of_many_planks.model.json";
    host.notes = {{"texture", toolui::literal_text("MeshRenderer.texture is set and is drawn instead of the model's."),
                   true}};
    host.setArmed = [&](bool on) {
        armed.push_back(on);
        host.armed = on;
    };
    host.controls = [&](toolui::Ui&) { ++controls; };
    host.named = w.named();
    w.body = [&](toolui::Ui& ui) { section.declare(ui, host); };
    w.settle();
    CHECK(w.node("scenepaint:section"));
    CHECK_FALSE(w.node("scenepaint:paint"));  // folded
    CHECK(w.still());

    section.open();
    w.shell->ui().invalidate();
    w.settle();
    CHECK(w.node("scenepaint:target"));
    CHECK(controls == 0);  // the brush's controls come with the arming
    w.click("scenepaint:paint");
    w.shell->ui().invalidate();
    w.settle();
    CHECK(armed == std::vector<bool>{true});
    CHECK(controls > 0);
    CHECK(w.still());
    w.width = 240.0f;
    w.shell->ui().invalidate();
    w.settle();
    w.check_nothing_cut();

    host.document.clear();
    host.why = "Nothing made this mesh from a model document. Bake one with model.bake.";
    w.names.clear();
    w.shell->ui().invalidate();
    w.settle();
    CHECK(w.node("scenepaint:why"));
    w.check_nothing_cut();

    host.playing = true;
    w.names.clear();
    w.shell->ui().invalidate();
    w.settle();
    CHECK(w.node("scenepaint:playing"));
    CHECK_FALSE(w.node("scenepaint:paint"));
}

namespace {

const char* const kDressKit = R"({"format":"factoria.kit/1","mode":"frames","sheet":"assets/body.png",
  "slots":[{"id":"body","order":0,"required":true,"default":"body_a"},{"id":"top","order":2},{"id":"hair","order":3},
           {"id":"hat","order":4}],
  "items":[
    {"id":"body_a","slot":"body","sheet":"assets/body.png"},
    {"id":"shirt","slot":"top","sheet":"assets/shirt.png",
     "ramps":{"red":["#200000","#a02020","#ff8080"],"blue":["#000020","#2020a0","#8080ff"]}},
    {"id":"vest","slot":"top","sheet":"assets/vest.png"},
    {"id":"hair_short","slot":"hair","sheet":"assets/hair.png"},
    {"id":"helmet","slot":"hat","sheet":"assets/helmet.png","hides":["hair"]}]})";

struct Dresses {
    Window w;
    DressupSection section;
    DressupUi state;
    DressupHost host;
    fa::CharacterAppearance worn;
    std::vector<std::string> kits{"assets/hero.kit.json", "assets/other.kit.json"};
    std::vector<std::string> done;
    bool lastHeld = false;

    Dresses() {
        auto parsed = fa::parse_kit(Json::parse(kDressKit), "assets/hero.kit.json");
        REQUIRE(parsed.ok());
        state.kit = parsed.value();
        worn.kit = "assets/hero.kit.json";
        worn.items = Json{{"body", "body_a"}, {"top", "shirt"}, {"hair", "hair_short"}};
        worn.ramps = Json{{"top", "red"}};
        refresh();
        host.state = &state;
        host.id = "hero";
        host.worn = &worn;
        host.kits = &kits;
        host.write = [this](const std::string& what, const Json& fields, bool held) {
            done.push_back(what);
            lastHeld = held;
            if (fields.contains("items")) worn.items = fields["items"];
            if (fields.contains("ramps")) worn.ramps = fields["ramps"];
            if (fields.contains("seed")) worn.seed = fields["seed"].get<int>();
            refresh();
            return true;
        };
        host.dress = [this](const std::string& kit) { done.push_back("dress " + kit); };
        host.bake = [this] { done.emplace_back("bake"); };
        host.cancelBake = [this] { done.emplace_back("cancel"); };
        host.named = w.named();
        w.height = 880.0f;
        w.body = [this](toolui::Ui& ui) { section.declare(ui, host); };
        w.settle();
    }
    void refresh() {
        state.view = fa::editor::dressup_view(worn, fa::Result<std::shared_ptr<const fa::KitDoc>>(state.kit));
        state.viewValid = true;
        ++state.serial;
    }
    void changed() {
        w.names.clear();
        w.shell->ui().invalidate();
        w.settle();
    }
    void click(const std::string& name) {
        const toolui::Node* n = w.node(name);
        REQUIRE_MESSAGE(n, name);
        (void)w.shell->reveal(std::string(n->id));
        w.settle();
        w.click(name);
        changed();  // the names are those of what is shown now
    }
    void key(toolui::UiKey k, bool repeat = false) {
        w.send(InputEvent::key_down(k, 0, 0.0, repeat));
        w.send(InputEvent::key_up(k));
        w.settle();
    }
    std::string top() const { return worn.items.value("top", std::string()); }
};

}  // namespace

TEST_CASE("the Dress-up section: a piece picked writes once, an arrow held goes on with its step, ramps and Random") {
    Dresses d;
    CHECK(d.w.still());
    CHECK(d.w.node("dress:slot:body"));
    CHECK(d.w.node("dress:slot:hat"));
    CHECK_FALSE(d.w.node("dress:item:body:none"));  // a required slot
    CHECK(d.done.empty());

    d.click("dress:slot:top");
    CHECK(d.done.empty());  // choosing a slot writes nothing
    CHECK(d.w.node("dress:item:top:none"));
    CHECK(d.w.node("dress:ramp:top:red"));
    d.click("dress:item:top:vest");
    CHECK(d.done == std::vector<std::string>{"item:top"});
    CHECK(d.top() == "vest");
    CHECK_FALSE(d.lastHeld);
    CHECK_FALSE(d.w.node("dress:ramp:top:red"));  // the vest has no colours

    // The keyboard stays with the grid after the click: an arrow wears the next piece, and one that repeats says so.
    d.key(toolui::UiKey::Left);
    CHECK(d.top() == "shirt");
    CHECK_FALSE(d.lastHeld);
    d.key(toolui::UiKey::Left, true);
    CHECK(d.top().empty());
    CHECK(d.lastHeld);
    CHECK(d.done.size() == 3);

    d.click("dress:item:top:shirt");
    d.click("dress:ramp:top:blue");
    CHECK(d.done.back() == "ramp:top");
    CHECK(d.worn.ramps.value("top", std::string()) == "blue");
    const std::size_t writes = d.done.size();
    d.click("dress:ramp:top:blue");  // already so
    CHECK(d.done.size() == writes);

    d.click("dress:slot:hat");
    CHECK_FALSE(d.w.node("dress:hidden:hair"));
    d.click("dress:item:hat:helmet");
    CHECK(d.w.node("dress:hidden:hair"));
    d.click("dress:random");
    CHECK(d.done.back() == "random");
    CHECK(d.state.randoms == 1);
    CHECK(d.worn.seed == 1);

    d.w.width = 240.0f;
    d.changed();
    d.w.check_nothing_cut();
    CHECK(d.w.still());
}

TEST_CASE("the Dress-up section: bake, a kit that does not load, a bare entity and Play") {
    Dresses d;
    d.click("dress:as:prefab");
    CHECK(d.state.bakeAs == 1);
    CHECK(d.state.bakeOut.ends_with(".prefab.json"));
    CHECK_FALSE(d.w.node("dress:bake-replace"));
    d.click("dress:overwrite");
    CHECK(d.state.bakeOverwrite);
    CHECK_FALSE(d.w.node("dress:bake"));  // another name while it replaces: the person's to press
    d.click("dress:bake-replace");
    CHECK(d.done.back() == "bake");
    d.host.baking = true;
    d.changed();
    CHECK(d.w.node("dress:baking"));
    const std::size_t asked = d.done.size();
    d.click("dress:bake-replace");  // disabled meanwhile
    CHECK(d.done.size() == asked);
    d.click("dress:cancel");
    CHECK(d.done.back() == "cancel");
    d.w.width = 240.0f;
    d.changed();
    d.w.check_nothing_cut();

    d.host.baking = false;
    d.host.playing = true;
    d.changed();
    CHECK(d.w.node("dress:playing"));
    const std::size_t before = d.done.size();
    d.click("dress:random");
    CHECK(d.done.size() == before);

    d.host.playing = false;
    d.state.view = fa::editor::dressup_view(d.worn, fa::Error{"the kit is gone", "put it back"});
    d.changed();
    CHECK(d.w.node("dress:kiterror"));
    CHECK_FALSE(d.w.node("dress:random"));
    CHECK_FALSE(d.w.node("dress:slot:top"));

    d.host.worn = nullptr;
    d.changed();
    CHECK(d.w.node("dress:nothing"));
    CHECK(d.w.node("dress:kitpick"));
    d.click("dress:add");  // disabled with no kit chosen
    CHECK(d.done.size() == before);
    d.state.newKit = "assets/hero.kit.json";
    d.changed();
    d.click("dress:add");
    CHECK(d.done.back() == "dress assets/hero.kit.json");
    d.w.check_nothing_cut();
    CHECK(d.w.still());
}
