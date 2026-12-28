// The Terrain, Foliage and Tilemap sections of the Inspector built headless with a fake host: a still one asks for no
// frame, a narrow one cuts no control, the modes and Clear reach the host, and the tileset palette draws the tiles in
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

#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "foliage_section.h"
#include "shell.h"
#include "terrain_section.h"
#include "tilemap_section.h"
#include "tool_sections.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;
using fa::Json;
using fa::Vec2;
using fa::editor::FoliageHost;
using fa::editor::FoliageMode;
using fa::editor::FoliageSection;
using fa::editor::FoliageUi;
using fa::editor::TerrainHost;
using fa::editor::TerrainMode;
using fa::editor::TerrainSection;
using fa::editor::TerrainUi;
using fa::editor::TilemapHost;
using fa::editor::TilemapMode;
using fa::editor::TilemapPaletteView;
using fa::editor::TilemapSection;
using fa::editor::TilemapUi;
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
    float width = 360.0f;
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
        desc.layout.height = 860.0f;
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
            if (std::string_view(n.id).substr(0, under.size()) != under || !n.shown || n.rect.w <= 0.0f) continue;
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
    double wake = -1.0;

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
        host.wake = [this](double seconds) { wake = seconds; };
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

}  // namespace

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

TEST_CASE("the Tilemap section: an animated tile in view asks to be built again, a still map does not") {
    Tiles t;
    CHECK(t.wake < 0.0);
    fa::TileAnimation animation;
    animation.frames = {{0, 100.0f}, {1, 100.0f}};
    animation.totalMs = 200.0f;
    t.state.paletteMarks.animations = {animation};
    t.state.paletteMarks.animationOf = {{0, 0}};
    t.w.shell->ui().invalidate();
    t.w.settle();
    CHECK(t.wake > 0.0);
    // scrolled away from it: nothing moves
    const Vec2 over = t.w.middle("tm:palette");
    t.w.send(InputEvent::wheel(over.x, over.y, 0.0f, 200.0f, true, t.w.time));
    t.w.settle();
    t.wake = -1.0;
    t.w.shell->ui().invalidate();
    t.w.settle();
    CHECK(t.wake < 0.0);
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
