// The World Map section of the Inspector: the tiles of its picture (world_map_tiles.h: the pyramid, the worker thread and
// the textures), and the section itself in a headless Editor: what is still asks for no frame, a narrow one cuts no
// control, a build is cancelled and the viewport brush is given up with another selection.
#include <doctest.h>

#include <chrono>
#include <cstdint>
#include <filesystem>
#include <fstream>
#include <memory>
#include <random>
#include <set>
#include <string>
#include <string_view>
#include <thread>
#include <utility>
#include <vector>

#include "editor_internal.h"
#include "fa/core/fs.h"
#include "fa/tooling/asset_import.h"
#include "fa/toolui/draw_list.h"
#include "fa/toolui/icons.h"
#include "fa/toolui/paint.h"
#include "shell.h"
#include "ui_backend.h"
#include "world_map_tiles.h"

namespace stdfs = std::filesystem;
namespace toolui = fa::toolui;

namespace fa::editor {
namespace {

MapPaint flat_paint(int side, std::uint16_t value) {
    MapPaint paint;
    paint.w = paint.h = side;
    paint.elevation.assign(static_cast<std::size_t>(side) * static_cast<std::size_t>(side), value);
    return paint;
}

struct Rig {
    stdfs::path dir;
    std::unique_ptr<Editor> ed;
    int width = 1024, height = 1400;
    double inputTime = 0.0;

    Rig() {
        dir = stdfs::temp_directory_path() / ("fa_world_map_section_" + std::to_string(std::random_device{}()));
        stdfs::create_directories(dir / "scenes");
        std::ofstream(dir / "factoria.json", std::ios::binary)
            << R"({"format":"factoria.project/1","name":"Map","id":"com.example.map",)"
            << R"("mainScene":"scenes/main.scene.json"})";
        std::ofstream(dir / "scenes" / "main.scene.json", std::ios::binary)
            << R"({"format":"factoria.scene/1","entities":[)"
            << R"({"id":"ground","components":{"Transform":{},"Terrain":{}}},)"
            << R"({"id":"other","components":{"Transform":{}}}]})";

        ed = std::make_unique<Editor>(EditorOptions{});
        ed->engine_ = std::make_unique<Engine>();
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = false;
        c.hotReload = false;
        c.editorMode = true;
        std::string err;
        REQUIRE_MESSAGE(ed->engine_->init(c, nullptr, &err), err);
        ed->projectDir_ = dir.generic_string();
        register_asset_commands(ed->engine_->commands(), c.projectDir);  // worldmap.create
        ed->install_command_overrides();
        ed->autotest_ = true;  // the widgets are noted by their names
        ed->shell_ = std::make_unique<Shell>(dir / ".factoria" / "layout.json", dir / ".factoria" / "imgui.ini",
                                             [](std::size_t) {});
        ed->shell_->set_panel_body("inspector", [this] { ed->declare_inspector_panel(); });
        ed->showInspector_ = true;
        ed->open_panel("inspector");
        settle();
        ed->shell_->layout().maximize("inspector");
        settle();
    }
    ~Rig() {
        ed->worldmap_close_map();
        ed->shell_.reset();
        ed->engine_->shutdown();
        ed.reset();
        std::error_code ignored;
        stdfs::remove_all(dir, ignored);
    }

    toolui::Ui& ui() { return ed->shell_->ui(); }
    WorldMapUi& map() { return ed->worldMap_; }

    void frame() {
        ed->wakes_.begin_frame(ed->time_ += 1.0 / 60.0);
        ++ed->uiFrame_;  // as the editor's frame does, before it builds
        ed->free_retired_textures();
        auto flags = ed->panel_flags();
        ed->shell_->sync(flags);
        ed->shell_->begin(width, height, 1.0f, 0.0f);
        ed->sync_inspector();
        ed->shell_->declare_dock();
        ed->shell_->end(flags);
        ed->update_level_sections();
        ed->worldmap_update();
        if (ed->pendingFocus_) {  // as the editor's frame does: once the panel is in the layout
            ed->shell_->show_window(ed->pendingFocus_);
            ed->pendingFocus_ = nullptr;
        }
    }
    void settle() {
        for (int i = 0; i < 8; ++i) frame();
    }
    // Frames until the workers have nothing left and what they made is on screen.
    void finish() {
        for (int i = 0; i < 3000; ++i) {
            frame();
            const bool busy = (map().worker && map().worker->busy()) || map().loading || ed->worldmap_building() ||
                              (map().job && map().jobWasBusy) || map().overlaysAsked;
            if (!busy && i > 4) break;
            std::this_thread::sleep_for(std::chrono::milliseconds(2));
        }
        settle();
    }
    bool still() {
        const toolui::FrameNeed need = ui().next_frame(ui().now() + 100.0, {width, height, 1.0f});
        return !need.build && !need.draw && need.wakeIn < 0.0;
    }
    // Whether the Inspector has a control of that name (the names the autotest and the agents use).
    bool has(const std::string& name) {
        ed->atWidgets_.clear();
        ed->track_inspector();
        return ed->atWidgets_.count(name) != 0;
    }
    // The mouse on the control of that name: the press, its frames, and the release with NO frame after it.
    void press_and_release(const std::string& name) {
        REQUIRE_MESSAGE(has(name), name);
        const Vec2 p = ed->atWidgets_[name];
        inputTime += 1.0;
        (void)ui().feed(toolui::InputEvent::move(p.x, p.y, inputTime));
        (void)ui().feed(toolui::InputEvent::down(p.x, p.y, inputTime, toolui::PointerButton::Primary));
        frame();
        (void)ui().feed(toolui::InputEvent::up(p.x, p.y, inputTime, toolui::PointerButton::Primary));
    }
    // The pictures the draw list of the last build names, of those make_texture() made (from `first` up).
    std::set<std::uint32_t> drawn_views(std::uint32_t first) {
        toolui::IconAtlas icons(1.5f, true);
        icons.attach(1);
        render::UiGlyphAtlas glyphs;
        std::vector<render::UiGlyphQuad> scratch;
        toolui::DrawList list;
        glyphs.begin_frame();
        icons.begin_frame();
        list.begin({width, height, 1.0f}, icons.white());
        toolui::paint(ui(), list, icons, glyphs, scratch);
        list.resolve_pages([](int) { return std::uint32_t(2); });
        std::set<std::uint32_t> out;
        const render::UiFrame& frame = list.frame();
        for (int l = 0; l < frame.listCount; ++l)
            for (int c = 0; c < frame.lists[l].commandCount; ++c)
                if (frame.lists[l].commands[c].view >= first) out.insert(frame.lists[l].commands[c].view);
        return out;
    }
    // Of the level's sections and `ground`'s: the values of the Scene settings and of components are drawn by the
    // Inspector's drawers, whose fields keep their width, and are not this test's.
    void check_nothing_cut() {
        int seen = 0;
        for (const toolui::Node& n : ui().nodes()) {
            const std::string_view id = n.id;
            if (id.find("/inspector/") == std::string_view::npos) continue;
            if (id.find("section-sceneSettings") != std::string_view::npos || id.find("/c-") != std::string_view::npos)
                continue;
            CHECK_MESSAGE(std::string_view(n.kind) != "error", std::string(id));  // two things with one key
            if (!n.shown || n.rect.w <= 0.0f) continue;
            ++seen;
            CHECK_MESSAGE(n.rect.x >= -0.5f, std::string(id));
            CHECK_MESSAGE(n.rect.x + n.rect.w <= float(width) + 0.5f, std::string(id));
        }
        CHECK(seen > 10);
        for (const toolui::Node& n : ui().nodes())
            if (std::string_view(n.id).ends_with("/inspector/area/inspector/body"))
                MESSAGE("body " << n.rect.x << " " << n.rect.w);
    }
    void create_map() {
        map().newSize = 512.0f;
        map().newResolution = 65;
        ed->worldmap_create();
        REQUIRE_MESSAGE(map().model, map().error);
    }
};

}  // namespace

TEST_CASE("world map tiles: the level follows the zoom and the tiles in view come from the middle out") {
    const MapPyramid pyramid{4096};
    CHECK(pyramid.top() == 5);
    CHECK(pyramid.level_for(128.0f) == 5);
    CHECK(pyramid.level_for(600.0f) == 3);
    CHECK(pyramid.level_for(100000.0f) == 0);
    CHECK(MapPyramid{65}.top() == 0);

    const std::vector<MapTileKey> all = map_tiles_in(pyramid, 3, MapArea{});
    CHECK(all.size() == 16);
    CHECK((all.front().x == 1 || all.front().x == 2));
    CHECK((all.front().y == 1 || all.front().y == 2));
    CHECK(map_tiles_in(pyramid, 0, MapArea{}).size() == kMapTilesWanted);
    const std::vector<MapTileKey> corner = map_tiles_in(pyramid, 0, MapArea{0.0f, 0.0f, 0.01f, 0.01f});
    REQUIRE(corner.size() == 1);
    CHECK(corner.front() == MapTileKey{0, 0, 0});

    WorldGrid grid = make_world_grid(4, 4, 1.0f, 1.0f);
    CHECK(map_quantize(grid, WorldRect{1, 1, 2, 2}) == std::vector<std::uint16_t>(4, 65535));
    CHECK(map_quantize(grid, WorldRect{3, 3, 2, 2}).empty());  // out of the map
}

TEST_CASE("world map tiles: the worker makes what is asked, a change makes it old and closing joins it") {
    const MapPyramid pyramid{300};
    MapTileCache cache([](std::uint32_t, std::uint32_t) {});  // no painter: there are no textures to free
    MapTileWorker worker;
    const std::uint64_t first = worker.set_paint(flat_paint(300, 20000));
    cache.touched(pyramid, MapArea{}, first);
    const std::vector<MapTileKey> keys = map_tiles_in(pyramid, 0, MapArea{});
    REQUIRE(keys.size() == 9);
    CHECK(cache.missing(keys, 1).size() == 9);
    worker.want(pyramid, keys);
    worker.wait_idle();
    const std::vector<MapTileImage> made = worker.take();
    REQUIRE(made.size() == 9);
    for (const MapTileImage& image : made) {
        CHECK(image.rgba.size() == static_cast<std::size_t>(image.width * image.height * 4));
        CHECK(image.serial == first);
        cache.put(image, 1);
    }
    CHECK(cache.missing(keys, 2).empty());

    // A stroke in one corner: only the tiles that read it are made again.
    const std::uint64_t second = worker.patch(false, WorldRect{0, 0, 2, 2}, std::vector<std::uint16_t>(4, 65535));
    CHECK(second > first);
    cache.touched(pyramid, MapArea{0.0f, 0.0f, 0.01f, 0.01f}, second);
    const std::vector<MapTileKey> again = cache.missing(keys, 3);
    REQUIRE(again.size() == 1);
    CHECK(again.front() == MapTileKey{0, 0, 0});

    // Old tiles past the limit are dropped.
    const MapPyramid big{4096};
    (void)cache.missing(map_tiles_in(big, 0, MapArea{0.0f, 0.0f, 0.5f, 0.5f}), 4);
    (void)cache.missing(map_tiles_in(big, 0, MapArea{0.5f, 0.5f, 1.0f, 1.0f}), 5);
    CHECK(cache.size() > kMapTilesKept);
    cache.retire();
    CHECK(cache.size() == kMapTilesKept);

    MapTileWorker busy;
    (void)busy.set_paint(flat_paint(2048, 100));
    busy.want(MapPyramid{2048}, map_tiles_in(MapPyramid{2048}, 0, MapArea{}));
}  // the destructor stops it with tiles still to make

TEST_CASE("world map section: the map is drawn, still it asks for no frame and nothing is cut at 240 px") {
    Rig rig;
    REQUIRE(rig.ed->open_level_section("worldMap"));
    rig.settle();
    CHECK(rig.has("wm:section"));
    CHECK(rig.has("wm:open"));
    CHECK_FALSE(rig.has("wm:view"));  // no map yet

    rig.create_map();
    rig.finish();
    REQUIRE(rig.has("wm:view"));
    REQUIRE(rig.has("wm:save"));
    CHECK(rig.map().tiles->size() > 0);
    CHECK(rig.still());

    rig.width = 240;
    rig.map().sectionOpen = true;
    rig.ed->postFx_.sectionOpen = rig.ed->cellsUi_.sectionOpen = rig.ed->levelGenUi_.sectionOpen = true;
    rig.finish();
    for (const char* name :
         {"wm:open", "wm:save", "wm:target", "wm:tool:raise", "wm:paint3d", "wm:ov:lakes", "wm:view", "wm:generate"}) {
        CAPTURE(name);
        CHECK(rig.has(name));
    }
    rig.check_nothing_cut();
    rig.ed->selection_.set({"ground"}, "ground");
    rig.finish();
    rig.check_nothing_cut();

    // Folded, the section does no work: what changes waits until it is opened again.
    rig.map().sectionOpen = false;
    rig.ui().invalidate();
    rig.finish();
    CHECK_FALSE(rig.has("wm:view"));
    const std::uint64_t draws = rig.map().draws;
    rig.settle();
    CHECK(rig.map().draws == draws);
    CHECK(rig.still());
}

TEST_CASE("world map section: a build is cancelled, and another selection or Play give the viewport brush up") {
    Rig rig;
    rig.ed->selection_.set({"ground"}, "ground");
    REQUIRE(rig.ed->open_level_section("worldMap"));
    CHECK(rig.ed->selection_.size() == 1);  // a terrain keeps the selection
    rig.create_map();
    rig.finish();
    REQUIRE_MESSAGE(rig.ed->worldmap_build(), rig.map().error);
    rig.ed->worldmap_cancel_build();
    CHECK_FALSE(rig.ed->worldmap_building());
    rig.finish();

    REQUIRE_MESSAGE(rig.ed->worldmap_build(), rig.map().error);
    rig.finish();
    CHECK_FALSE(rig.ed->worldmap_building());
    rig.ed->worldmap_arm(true);
    rig.settle();
    CHECK(rig.map().paint3d);
    rig.ed->selection_.set({"other"}, "other");
    rig.settle();
    CHECK_FALSE(rig.map().paint3d);
    CHECK_FALSE(rig.has("wm:section"));  // another entity has no map

    rig.ed->selection_.set({"ground"}, "ground");
    rig.settle();
    rig.ed->worldmap_arm(true);
    rig.settle();
    CHECK(rig.map().paint3d);
    rig.ed->play_ = PlayState::Playing;
    rig.ui().invalidate();
    rig.settle();
    CHECK_FALSE(rig.map().paint3d);
    CHECK_FALSE(rig.has("wm:view"));
    rig.ed->play_ = PlayState::Edit;
}

TEST_CASE("world map section: a press on the map leaves the keys on it: Escape takes the stroke back") {
    Rig rig;
    rig.height = 2200;  // the whole map is in sight: the press is on its middle
    rig.ed->selection_.set({"ground"}, "ground");
    REQUIRE(rig.ed->open_level_section("worldMap"));
    rig.create_map();
    rig.finish();
    REQUIRE_MESSAGE(rig.has("wm:view"), "the map");
    const Vec2 p = rig.ed->atWidgets_["wm:view"];
    (void)rig.ui().feed(toolui::InputEvent::move(p.x, p.y, 1.0));
    rig.frame();
    (void)rig.ui().feed(toolui::InputEvent::down(p.x, p.y, 1.0, toolui::PointerButton::Primary));
    rig.frame();
    CHECK(rig.map().stroke.active());
    const float radius = rig.map().brush.radius;
    (void)rig.ui().feed(toolui::InputEvent::key_down(toolui::UiKey::RightBracket));
    (void)rig.ui().feed(toolui::InputEvent::key_up(toolui::UiKey::RightBracket));
    rig.frame();
    CHECK(rig.map().brush.radius > radius);
    (void)rig.ui().feed(toolui::InputEvent::key_down(toolui::UiKey::Escape));
    (void)rig.ui().feed(toolui::InputEvent::key_up(toolui::UiKey::Escape));
    rig.frame();
    CHECK_FALSE(rig.map().stroke.active());
    (void)rig.ui().feed(toolui::InputEvent::up(p.x, p.y, 1.0, toolui::PointerButton::Primary));
    rig.finish();
}

TEST_CASE("world map section: an answer that closes the map frees no picture that the same frame draws") {
    constexpr std::uint32_t kFirst = 1000;
    std::uint32_t last = kFirst;
    std::set<std::uint32_t> alive;
    struct Painterless {
        ~Painterless() { ui::set_test_textures({}, {}); }
    } painterless;  // before the editor: its pictures go to these until it is gone
    ui::set_test_textures(
        [&](std::uint32_t& image, std::uint32_t& view) {
            image = view = ++last;
            alive.insert(view);
            return true;
        },
        [&](std::uint32_t, std::uint32_t view) { alive.erase(view); });

    Rig rig;
    rig.height = 4200;  // the whole section on screen: the canvas draws only there
    REQUIRE(rig.ed->open_level_section("worldMap"));
    rig.create_map();
    rig.finish();
    rig.ed->worldmap_stroke_begin(Vec2{256.0f, 256.0f}, false);
    rig.ed->worldmap_stroke_end();
    REQUIRE(rig.map().model->unsaved());
    rig.finish();
    const std::set<std::uint32_t> before = rig.drawn_views(kFirst);
    REQUIRE_FALSE(before.empty());  // the canvas is in sight and draws its tiles

    rig.press_and_release("wm:open");
    rig.settle();
    REQUIRE(rig.map().confirm == WorldMapAsk::DiscardOpen);
    rig.press_and_release("wm:confirm:yes");
    for (int i = 0; i < 6; ++i) {
        rig.frame();  // the first one answers: it declares the canvas and then closes the map
        for (const std::uint32_t view : rig.drawn_views(kFirst)) {
            CAPTURE(view);
            CHECK(alive.count(view) == 1);
        }
    }
    REQUIRE_FALSE(rig.map().model->unsaved());  // the map was closed and opened again, without the stroke

    // And nothing is kept for good: what the closed map had goes a few frames later.
    rig.finish();
    CHECK(rig.ed->retiredTextures_.empty());
    CHECK(alive.size() <= rig.map().tiles->size());
}

TEST_CASE("world map section: the maps of the project are looked for when the list of files changes, not every build") {
    Rig rig;
    REQUIRE(rig.ed->open_level_section("worldMap"));
    rig.create_map();
    rig.finish();
    const int found = rig.map().mapsFound;
    REQUIRE(found > 0);
    for (int i = 0; i < 5; ++i) {  // as a dragged brush does
        ++rig.map().drawRevision;
        rig.ui().invalidate();
        rig.frame();
    }
    CHECK(rig.map().mapsFound == found);

    BrowserFile file;
    file.path = "assets/maps/other.worldmap.json";
    rig.ed->projBrowser_.listing.files.push_back(file);
    ++rig.ed->projBrowser_.revision;  // as when the Project panel's read lands
    rig.ui().invalidate();
    rig.settle();
    CHECK(rig.map().mapsFound == found + 1);
    REQUIRE(rig.map().maps.size() >= 1);
    CHECK(rig.map().maps.back().key == file.path);

    // A map renamed with the Project panel out of sight: the section asks for the list itself.
    rig.ed->projBrowser_.stale = true;
    rig.ed->projBrowser_.wanted = false;
    rig.ui().invalidate();
    rig.frame();
    CHECK(rig.ed->projBrowser_.wanted);
}

TEST_CASE("world map section: a project closed with its map open leaves no picture for the next painter to free") {
    std::uint32_t last = 0;
    std::set<std::uint32_t> alive;
    struct Painterless {
        ~Painterless() { ui::set_test_textures({}, {}); }
    } painterless;
    const auto make = [&](std::uint32_t& image, std::uint32_t& view) {
        image = view = ++last;
        alive.insert(view);
        return true;
    };
    const auto destroy = [&](std::uint32_t, std::uint32_t view) { alive.erase(view); };
    ui::set_test_textures(make, destroy);

    Rig rig;
    rig.height = 4200;
    REQUIRE(rig.ed->open_level_section("worldMap"));
    rig.create_map();
    rig.finish();
    REQUIRE(rig.map().tiles->size() > 0);
    REQUIRE_FALSE(alive.empty());

    // What boot() does: the shell goes, then every picture while the painter is still there.
    rig.ed->drop_shell();
    rig.ed->release_painter_pictures();
    CHECK(alive.empty());
    CHECK(rig.ed->retiredTextures_.empty());

    // The next painter gives the same numbers: nothing of the old project frees them.
    last = 0;
    std::uint32_t image = 0, view = 0;
    REQUIRE(ui::make_texture(1, 1, nullptr, image, view));
    rig.ed->forget_project();
    for (int i = 0; i < 4; ++i) {
        ++rig.ed->uiFrame_;
        rig.ed->free_retired_textures();
    }
    CHECK(alive.count(view) == 1);
}

TEST_CASE("world map tiles: a tile in hand or not yet taken is not made again") {
    const MapPyramid pyramid{512};
    const std::vector<MapTileKey> keys = map_tiles_in(pyramid, 0, MapArea{});
    MapTileWorker worker;
    (void)worker.set_paint(flat_paint(512, 30000));
    worker.want(pyramid, keys);
    while (worker.busy()) worker.want(pyramid, keys);  // as a canvas that is built again while they are made
    worker.wait_idle();
    worker.want(pyramid, keys);  // and before the UI thread took them
    worker.wait_idle();
    CHECK(worker.take().size() == keys.size());
    worker.want(pyramid, keys);  // taken: asked for again, they are made again
    worker.wait_idle();
    CHECK(worker.take().size() == keys.size());
}

TEST_CASE("world map tiles: a copy given up and filled again by bands makes the same tiles") {
    WorldGrid grid = make_world_grid(300, 300, 1.0f, 0.0f);
    for (std::size_t i = 0; i < grid.v.size(); ++i) grid.v[i] = static_cast<float>((i * 7919) % 1000) / 999.0f;
    WorldGrid rain = make_world_grid(300, 300, 1.0f, kDefaultRainfall);
    for (int x = 0; x < 40; ++x) rain.v[static_cast<std::size_t>(x)] = 0.9f;
    const MapPyramid pyramid{300};
    const std::vector<MapTileKey> keys = map_tiles_in(pyramid, 0, MapArea{});
    const auto look = std::make_shared<MapLook>();
    look->rain = true;

    MapTileWorker worker;
    MapPaint paint;
    paint.w = paint.h = paint.rainW = paint.rainH = 300;
    paint.elevation = map_quantize(grid, WorldRect{0, 0, 300, 300});
    paint.rain = map_quantize(rain, WorldRect{0, 0, 300, 300});
    (void)worker.set_paint(std::move(paint));
    (void)worker.set_look(look);
    worker.want(pyramid, keys);
    worker.wait_idle();
    const std::vector<MapTileImage> before = worker.take();
    REQUIRE(before.size() == keys.size());
    CHECK(worker.paint_bytes() == 2 * 2 * 300 * 300);

    worker.release();
    worker.want(pyramid, keys);
    worker.wait_idle();
    CHECK(worker.take().empty());  // nothing to make them of
    CHECK(worker.paint_bytes() == 0);

    (void)worker.blank(false, 300, 300, 0);
    // The rainfall as it appears under a first stroke: all default, then the pixels the stroke changed.
    (void)worker.blank(true, 300, 300, map_quantize_value(kDefaultRainfall));
    (void)worker.patch(true, WorldRect{0, 0, 40, 1}, map_quantize(rain, WorldRect{0, 0, 40, 1}));
    for (int y = 0; y < 300; y += 128) {
        const WorldRect band{0, y, 300, std::min(128, 300 - y)};
        (void)worker.patch(false, band, map_quantize(grid, band));
    }
    worker.resume();
    worker.wait_idle();
    const std::vector<MapTileImage> after = worker.take();
    REQUIRE(after.size() == keys.size());
    for (std::size_t i = 0; i < after.size(); ++i) {
        CHECK(after[i].key == before[i].key);
        CHECK(after[i].rgba == before[i].rgba);
    }
}

TEST_CASE("world map section: the worker's copy is given up out of sight, and filled again when it is back") {
    Rig rig;
    REQUIRE(rig.ed->open_level_section("worldMap"));
    rig.create_map();
    rig.finish();
    const auto pixels = static_cast<std::size_t>(rig.map().model->elevation().w) *
                        static_cast<std::size_t>(rig.map().model->elevation().h);
    REQUIRE(rig.map().worker->paint_bytes() == 2 * pixels);
    // The first stroke on a map without rainfall adds that layer, without sending all of the map again.
    rig.ed->worldMap_.layer = MapLayer::Rainfall;
    rig.ed->worldmap_stroke_begin(Vec2{256.0f, 256.0f}, false);
    rig.ed->worldmap_stroke_end();
    rig.finish();
    CHECK(rig.map().wholeSends == 1);
    CHECK(rig.map().worker->paint_bytes() == 4 * pixels);

    rig.ed->select(rig.ed->world().find("other"));  // the section is not shown for it
    for (int i = 0; i < 150; ++i) rig.frame();      // 2.5 s
    rig.map().worker->wait_idle();
    CHECK_FALSE(rig.map().paintFreed);
    for (int i = 0; i < 60; ++i) rig.frame();
    rig.map().worker->wait_idle();
    CHECK(rig.map().paintFreed);
    CHECK(rig.map().worker->paint_bytes() == 0);
    CHECK_FALSE(rig.ed->wakes_.asked("world map paint"));
    // Painted while the copy is gone (as from the viewport with the section folded).
    rig.ed->worldmap_stroke_begin(Vec2{512.0f, 512.0f}, true);
    rig.ed->worldmap_stroke_end();
    rig.frame();
    CHECK(rig.map().paintFreed);

    REQUIRE(rig.ed->open_level_section("worldMap"));  // the level again
    rig.finish();
    CHECK_FALSE(rig.map().paintFreed);
    CHECK_FALSE(rig.map().loading);
    CHECK(rig.map().worker->paint_bytes() == 4 * pixels);
    CHECK(rig.map().wholeSends == 1);
    CHECK_FALSE(rig.map().worker->busy());
    CHECK(rig.still());
}

TEST_CASE("world map section: the maps are copied for the overlays a slice a frame, and a stroke in between counts") {
    Rig rig;
    REQUIRE(rig.ed->open_level_section("worldMap"));
    rig.map().copyPixels = 500;  // of 65 x 65
    rig.map().showBiomes = true;
    rig.create_map();
    rig.finish();
    REQUIRE(rig.map().overlays);
    rig.ed->worldmap_stroke_begin(Vec2{512.0f, 512.0f}, false);
    rig.ed->worldmap_stroke_end();
    rig.frame();
    REQUIRE(rig.map().overlayCopy);  // the release copies a slice of it, not all
    CHECK(rig.map().overlayCopy->elevation.v.size() == 500);
    rig.ed->worldmap_stroke_begin(Vec2{700.0f, 700.0f}, false);  // before the copy is whole
    CHECK_FALSE(rig.map().overlayCopy);
    rig.ed->worldmap_stroke_end();
    rig.finish();
    CHECK_FALSE(rig.map().overlayCopy);
    CHECK(rig.still());

    const WorldMapModel& model = *rig.map().model;
    WorldMapOverlayRequest q;
    q.elevation = model.elevation();
    q.rainfall = model.rainfall();
    q.sculptMetres = model.sculpt_metres_grid(rig.map().overlays->resolution);
    q.params = model.params();
    q.rules = model.rules();
    q.resolution = rig.map().overlays->resolution;
    const auto want = compute_world_map_overlays(q, {});
    REQUIRE(want.ok());
    CHECK(rig.map().overlays->heights.v == want->heights.v);
    CHECK(rig.map().overlays->biomes == want->biomes);
}

}  // namespace fa::editor
