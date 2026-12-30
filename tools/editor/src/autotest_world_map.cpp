// Autotest section WM: the World Map section of the Inspector (world_map_section.cpp, world_map_panel.cpp). A 1024 m
// terrain of 257 samples (two tiles a side) and a world map made by worldmap.create. The section opens the map and Build
// fills the terrain on the worker thread; a stroke dragged on the map's canvas (mouse events injected over it) changes
// only the terrain west of it, is ONE editor undo step that Ctrl+Z reverts to the exact bytes (the painted map goes back
// with it) and Redo gives back; a Sculpt stroke survives an elevation repaint over it; a stroke painted on the 3D terrain
// is a step too; Escape takes back a stroke and then the viewport brush; Save writes the pictures and loading them gives
// the same grids. The expected bytes are the bytes the same terrain had before (checksums), never a number tuned to this
// machine.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <memory>
#include <vector>

#include "autotest_common.h"
#include "editor_internal.h"
#include "fa/scene/terrain.h"
#include "fa/toolui/widgets/canvas.h"
#include "shell.h"
#include "sokol_app.h"

namespace fa::editor {

using namespace at_support;

namespace {

constexpr int kSamples = 257;
const char* kMapPath = "assets/maps/wm.worldmap.json";

const char* kWorldMapScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "wm_camera", "components": { "Transform": { "position": [0, 500, 500], "rotation": [-45, 0, 0] },
        "Camera": { "projection": "perspective", "fov": 60, "farPlane": 5000, "primary": true } } },
    { "id": "wm_sun", "components": { "Transform": { "position": [0, 20, 0], "rotation": [-50, 30, 0] }, "Light": { "intensity": 0.8 } } }
  ]
})";

std::uint64_t fnv(const std::uint8_t* p, std::size_t n, std::uint64_t h = 1469598103934665603ull) {
    for (std::size_t i = 0; i < n; ++i) {
        h ^= p[i];
        h *= 1099511628211ull;
    }
    return h;
}

// The heights of the columns [c0, c1) of every row.
std::uint64_t columns(const TerrainHeights& h, int c0, int c1) {
    std::uint64_t s = 1469598103934665603ull;
    for (int r = 0; r < h.samples; ++r)
        s = fnv(
            reinterpret_cast<const std::uint8_t*>(&h.data[std::size_t(r) * std::size_t(h.samples) + std::size_t(c0)]),
            std::size_t(c1 - c0) * sizeof(std::uint16_t), s);
    return s;
}

std::uint64_t all(const TerrainHeights& h) { return columns(h, 0, h.samples); }

struct WmState {
    std::uint64_t before = 0, after = 0, eastBefore = 0, westBefore = 0, sculpted = 0, repainted = 0;
    std::size_t undo0 = 0;
    int strokes0 = 0, tiles0 = 0;
    float sculptAt = 0;
    std::vector<std::uint16_t> data;
    float scale = 400.0f;
};

}  // namespace

void Editor::at_section_WM(AtScript& at) {
    AT_SCRIPT_LOCALS(at)
    auto m = std::make_shared<WmState>();
    auto heights = [this]() -> std::shared_ptr<TerrainHeights> {
        const Entity e = world().find_by_id("wm_ground");
        return e.is_null() ? nullptr : world().terrain().find(e);
    };
    // Wait for the worker: its results are taken by the next frame's worldmap_update.
    auto settle = [this, &step]() {
        step(2, [this] {
            if (worldMap_.job) worldMap_.job->wait_idle();
        });
        step(3, [] {});
    };
    // A point of the map's canvas: `u` across the map (0 = west edge), on the middle row of the canvas (at_widget
    // scrolls the Inspector until it is in view).
    auto view_at = [this](float u) {
        const Vec2 c = at_widget("wm:view");
        const toolui::CanvasView& view = worldMap_.view;
        const double zoom = std::max(view.zoomX, 1e-9);
        const double mapSize = worldMap_.model ? static_cast<double>(worldMap_.model->size()) : 0.0;
        const double middle = view.x + worldMap_.viewWidth * 0.5 / zoom;
        const float logical = static_cast<float>((u * mapSize - middle) * zoom);
        return Vec2{c.x + logical * shell_->ui().scale() / dpi_, c.y};
    };
    auto drag2d = [this, &step, view_at](float u0, float u1) {
        step(2, [this, view_at, u0] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, view_at(u0)); });
        step(2, [this, view_at, u0] {
            at_check(worldMap_.hasHover, "the mouse is over the canvas");
            inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, view_at(u0));
        });
        for (int i = 1; i <= 6; ++i)
            step(2, [this, view_at, u0, u1, i] {
                inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, view_at(u0 + (u1 - u0) * float(i) / 6.0f));
            });
        step(3, [this] { at_check(worldMap_.stroke.active(), "the stroke is live while the button is down"); });
        step(2, [this, view_at, u1] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, view_at(u1)); });
        step(4, [] {});
    };
    auto panel_at = [this](float x, float z) {
        Renderer* r = engine_->renderer();
        float y = 0;
        (void)terrain_height_at(world(), world().find_by_id("wm_ground"), x, z, y, true);
        const Vec2 d = r->world_to_screen(Vec3{x, y, z});
        return Vec2{vpImageMin_.x + d.x / float(r->target_width()) * vpImageSize_.x,
                    vpImageMin_.y + d.y / float(r->target_height()) * vpImageSize_.y};
    };
    auto hold_ctrl = [this, &step](bool down) {
        step(2, [this, down] {
#if defined(__APPLE__)
            atMods_ = down ? SAPP_MODIFIER_SUPER : 0;
            inject_key(down ? SAPP_EVENTTYPE_KEY_DOWN : SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_LEFT_SUPER);
#else
            atMods_ = down ? SAPP_MODIFIER_CTRL : 0;
            inject_key(down ? SAPP_EVENTTYPE_KEY_DOWN : SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_LEFT_CONTROL);
#endif
        });
    };
    // ---- the scene and the map: a terrain of 1024 m x 1024 m at 257 samples (heightScale 400), a gentle island of 129 x 129 pixels
    step(2, [this, project_file, m] {
        stop();
        write_file(project_file(scenePath_), kWorldMapScene);
        reload_scene_from_disk();
        const CommandResult c = engine_->commands().call(
            "terrain.create",
            Json::parse(R"({"name":"wm_ground","size":[1024,1024],"resolution":257,"heightScale":400})"));
        at_check(c.ok, "terrain.create makes the terrain of the section: " + c.error.dump());
        const CommandResult w = engine_->commands().call(
            "worldmap.create", Json::parse(std::string(R"({"path":")") + kMapPath +
                                           R"(","size":1024,"resolution":129,"heightScale":400,"overwrite":true})"));
        at_check(w.ok, "worldmap.create makes the map: " + w.error.dump());
        select_id("wm_ground");
        worldMap_ = WorldMapUi{};
        worldMap_.brush = BrushSettings{40.0f, 1.0f, 1.0f};
        worldMap_.amount = {0.02f, 0.05f, 4.0f};
        worldMap_.path = kMapPath;
        dirty_ = false;
        m->undo0 = undo_depth();
    });
    open_panel_by_name("World map");
    step(3, [this] {
        at_check(worldMap_.sectionOpen && selection_.size() == 1 && at_visible("wm:section"),
                 "Panels > World map unfolds the section of the selected terrain");
    });
    step(2, [this] {
        at_check(at_visible("wm:open") && at_visible("wm:target") && at_visible("wm:layer:elevation"),
                 "the section shows Open, the target terrain and the brush layers");
        at_check(!at_enabled("wm:build") && !has_unsaved_world_map(), "with no map open Build is disabled");
    });

    // ---- open the map and build the terrain from it
    click("wm:open");
    step(4, [this] {
        at_check(worldMap_.model != nullptr, "Open loads the map: " + english(worldMap_.error));
        at_check(worldMap_.model && worldMap_.model->elevation().w == 129,
                 "...its elevation picture is 129 pixels wide");
        at_check(at_enabled("wm:build"), "Build is enabled now: the target terrain was picked (the only Terrain3D)");
        at_check(!worldMap_.built, "nothing is built into the terrain until Build");
        // terrain.create centres the height range on 0 (offset -200, scale 400): the map's high ground would be cut off.
        at_check(at_visible("wm:fit"), "the section warns that the Terrain's height range does not hold the map");
    });
    click("wm:fit");
    step(4, [this, m] {
        const Terrain3D* t = world().get<Terrain3D>(world().find_by_id("wm_ground"));
        at_check(t && t->heightOffset == 0.0f && t->heightScale >= 400.0f && t->size.x == 1024.0f,
                 "Fit sets the Terrain's offset to 0 and its scale to the map's, as terrain.from_map does");
        at_check(!at_visible("wm:fit"), "...and the warning goes");
        at_check(undo_depth() == m->undo0 + 1, "...as one undo step");
    });
    // The map was opened for another sample count than the target's (as when no terrain was picked at Open): Build opens it
    // again for this terrain, and the path of the map must survive that.
    step(2, [this] {
        auto other = WorldMapModel::load(kMapPath, 129);
        at_check(static_cast<bool>(other), "the map loads for another sample count");
        if (other) worldMap_.model = std::make_unique<WorldMapModel>(std::move(*other));
        at_check(worldMap_.model && worldMap_.model->terrain_samples() != kSamples, "...which is not the terrain's");
    });
    click("wm:build");
    step(3, [this] { at_check(at_visible("wm:confirm:yes"), "Build asks first (it replaces every height)"); });
    click("wm:confirm:yes");
    settle();
    step(3, [this] {
        at_check(worldMap_.openPath == kMapPath && worldMap_.path == kMapPath,
                 "Build that opened the map again kept its path: '" + worldMap_.openPath + "'");
        at_check(worldMap_.model && worldMap_.model->terrain_samples() == kSamples,
                 "...for the terrain's sample count");
        at_check(worldMap_.error.empty() && worldmap_save(), "...and Save works: " + english(worldMap_.error));
    });
    step(3, [this, heights, m] {
        const std::shared_ptr<TerrainHeights> h = heights();
        at_check(worldMap_.built && h && h->samples == kSamples,
                 "the terrain is built from the map: " + english(worldMap_.error));
        at_check(worldMap_.tilesApplied >= 1,
                 "...by the worker (" + std::to_string(worldMap_.tilesApplied) + " result)");
        at_check(worldMap_.job && worldMap_.job->pending_tiles() == 0, "...and no tile is pending");
        if (!h) return;
        const std::uint16_t mx = *std::max_element(h->data.begin(), h->data.end());
        at_check(mx > 1000, "...the island rises above the sea (highest sample " + std::to_string(mx) + ")");
        m->before = all(*h);
        m->eastBefore = columns(*h, 140, h->samples);
        m->westBefore = columns(*h, 0, 128);
        m->undo0 = undo_depth();
        m->strokes0 = worldMap_.strokes;
        m->tiles0 = worldMap_.tilesApplied;
        worldMap_.lastRebuildMs = -1.0;  // the stroke below must set it again
        at_check(!has_unsaved_world_map(), "...and the map is not changed by a build");
    });

    // ---- the wheel with the command key zooms the canvas; a stroke that Escape takes back leaves nothing
    step(2, [this, view_at] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, view_at(0.5f)); });
    hold_ctrl(true);
    step(3, [this, view_at] {
        const Vec2 at = view_at(0.5f);
        sapp_event ev{};
        ev.type = SAPP_EVENTTYPE_MOUSE_SCROLL;
        ev.mouse_x = at.x * dpi_;
        ev.mouse_y = at.y * dpi_;
        ev.scroll_y = 2.0f;
        ev.modifiers = atMods_;
        on_event(&ev);
    });
    hold_ctrl(false);
    step(3, [this, m] {
        at_check(!worldMap_.fitted, "Ctrl or Cmd with the wheel zooms the canvas");
        worldMap_.fitted = true;
        shell_->ui().invalidate();
        m->strokes0 = worldMap_.strokes;
    });
    step(2, [this, view_at] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, view_at(0.2f)); });
    step(2, [this, view_at] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, view_at(0.2f)); });
    step(2, [this, view_at] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, view_at(0.3f)); });
    step(3, [this] { at_check(worldMap_.stroke.active(), "a stroke is live"); });
    step(3, [this] { inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_ESCAPE); });
    step(3, [this] { inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_ESCAPE); });
    step(2, [this, view_at] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, view_at(0.3f)); });
    settle();
    step(3, [this, heights, m] {
        at_check(!worldMap_.stroke.active() && worldMap_.strokes == m->strokes0, "Escape takes the stroke back");
        at_check(heights() && all(*heights()) == m->before, "...the terrain is as it was");
        at_check(undo_depth() == m->undo0 && !has_unsaved_world_map(), "...and there is no undo step");
        at_check(worldmap_tool_active(), "...and that Escape leaves the viewport brush on");
        worldMap_.lastRebuildMs = -1.0;
        m->tiles0 = worldMap_.tilesApplied;
    });

    // ---- a Raise stroke dragged on the canvas, west of the middle
    drag2d(0.15f, 0.30f);
    settle();
    step(3, [this, heights, m] {
        const std::shared_ptr<TerrainHeights> h = heights();
        at_check(h != nullptr, "the heights are loaded");
        if (!h) return;
        m->after = all(*h);
        at_check(worldMap_.strokes == m->strokes0 + 1, "the stroke ended");
        at_check(columns(*h, 0, 128) != m->westBefore, "the stroke changed the terrain under it");
        at_check(columns(*h, 140, h->samples) == m->eastBefore, "...and not one height east of it (another tile)");
        at_check(worldMap_.tilesApplied > m->tiles0, "...by rebuilding the tiles it touched (" +
                                                         std::to_string(worldMap_.tilesApplied - m->tiles0) +
                                                         " results)");
        at_check(undo_depth() == m->undo0 + 1, "...and is ONE undo step of the editor");
        at_check(worldMap_.model && worldMap_.model->undo_depth() == 1, "...and one step of the map's history");
        at_check(has_unsaved_world_map() && has_unsaved_work() && dirty(), "...and the map and the scene are unsaved");
        at_check(worldMap_.lastRebuildMs >= 0.0, "...and the status line has the time of the rebuild");
        at_check(worldMap_.unsent.empty() && worldMap_.job && worldMap_.job->pending_tiles() == 0,
                 "...and the last piece of the stroke was rebuilt too (the drag sends at most every 0.25 s, the end "
                 "sends the rest)");
    });
    // Ctrl+Z through the keyboard shortcut
    hold_ctrl(true);
    step(3, [this] { inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_Z); });
    step(3, [this] { inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_Z); });
    hold_ctrl(false);
    settle();
    step(3, [this, heights, m] {
        at_check(heights() && all(*heights()) == m->before, "Ctrl+Z gives back the exact heights of before the stroke");
        at_check(undo_depth() == m->undo0 && redo_depth() == 1, "...and the redo stack holds the stroke");
        at_check(worldMap_.model && worldMap_.model->undo_depth() == 0 && worldMap_.model->redo_depth() == 1,
                 "...and the painted map's own history went back with it");
    });
    step(2, [this] { redo(); });
    settle();
    step(3, [this, heights, m] {
        at_check(heights() && all(*heights()) == m->after, "Redo gives back the exact heights of the stroke");
        at_check(undo_depth() == m->undo0 + 1 && redo_depth() == 0, "...and the undo stack holds it again");
    });

    // ---- a Sculpt stroke east, then an elevation repaint over it: the sculpt layer survives
    click("wm:layer:sculpt");
    step(3, [this] { at_check(worldMap_.layer == MapLayer::Sculpt, "the Sculpt layer is picked"); });
    step(2, [this, heights, m] {
        m->before = all(*heights());
        m->undo0 = undo_depth();
    });
    drag2d(0.65f, 0.80f);
    settle();
    step(3, [this, heights, m] {
        const std::shared_ptr<TerrainHeights> h = heights();
        if (!h || !worldMap_.model) return;
        m->sculpted = all(*h);
        at_check(m->sculpted != m->before, "the Sculpt stroke changed the terrain under it");
        at_check(undo_depth() == m->undo0 + 1, "...as one undo step");
        m->sculptAt = worldMap_.model->sculpt_metres(185, 128, kSamples);
        at_check(m->sculptAt > 0.5f,
                 "...and the sculpt layer holds metres there (" + std::to_string(m->sculptAt) + ")");
    });
    click("wm:layer:elevation");
    drag2d(0.60f, 0.85f);
    settle();
    step(3, [this, heights, m] {
        const std::shared_ptr<TerrainHeights> h = heights();
        if (!h || !worldMap_.model) return;
        m->repainted = all(*h);
        at_check(m->repainted != m->sculpted, "the elevation repaint over the sculpt changed the terrain");
        at_check(std::fabs(worldMap_.model->sculpt_metres(185, 128, kSamples) - m->sculptAt) < 1e-4f,
                 "...and left the sculpt layer as it was");
        undo();
    });
    settle();
    step(3, [this, heights, m] {
        at_check(heights() && all(*heights()) == m->sculpted,
                 "undoing the repaint gives the exact heights of the sculpt (the rebuild kept it)");
    });

    // ---- a stroke painted on the 3D terrain in the viewport
    step(2, [this, heights, m] {
        m->before = all(*heights());
        m->undo0 = undo_depth();
        m->strokes0 = worldMap_.strokes;
        at_check(worldMap_.layer == MapLayer::Elevation && worldmap_tool_active(),
                 "the viewport brush is on (the map is built and Paint in the viewport is on)");
    });
    step(2, [this, panel_at] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, panel_at(-250, 150)); });
    step(3, [this] {
        at_check(vpHovered_, "the mouse is over the viewport");
        at_check(worldMap_.hasHover && worldMap_.hover3d, "the brush finds the ground under the mouse");
        at_check(worldMap_.ringSegments > 0, "...and draws its ring on the terrain");
    });
    step(2, [this, panel_at] { inject_mouse(SAPP_EVENTTYPE_MOUSE_DOWN, panel_at(-250, 150)); });
    for (int i = 1; i <= 6; ++i)
        step(2,
             [this, panel_at, i] { inject_mouse(SAPP_EVENTTYPE_MOUSE_MOVE, panel_at(-250 + 30.0f * float(i), 150)); });
    step(3, [this] {
        at_check(worldMap_.stroke.active() && worldMap_.strokeFrom3d, "the 3D stroke is live while the button is down");
    });
    step(2, [this, panel_at] { inject_mouse(SAPP_EVENTTYPE_MOUSE_UP, panel_at(-70, 150)); });
    settle();
    step(3, [this, heights, m] {
        at_check(worldMap_.strokes == m->strokes0 + 1, "the 3D stroke ended");
        at_check(heights() && all(*heights()) != m->before, "...and changed the terrain");
        at_check(undo_depth() == m->undo0 + 1, "...as ONE undo step");
        undo();
    });
    settle();
    step(3, [this, heights, m] {
        at_check(heights() && all(*heights()) == m->before,
                 "Undo gives back the exact heights of before the 3D stroke");
    });

    step(3, [this] { inject_key(SAPP_EVENTTYPE_KEY_DOWN, SAPP_KEYCODE_ESCAPE); });
    step(3, [this] { inject_key(SAPP_EVENTTYPE_KEY_UP, SAPP_KEYCODE_ESCAPE); });
    step(3, [this] { at_check(!worldmap_tool_active(), "Escape gives the viewport brush up"); });

    // ---- Save writes the pictures; loading them gives the same grids
    step(2, [this] {
        at_check(has_unsaved_world_map(), "the map has unsaved strokes (the quit and the project switch ask)");
        at_check(worldmap_save(), "Save writes the map: " + english(worldMap_.error));
        at_check(!has_unsaved_world_map(), "...and the map is saved");
        if (!worldMap_.model) return;
        auto loaded = WorldMapModel::load(kMapPath, kSamples);
        at_check(loaded.ok(), "the saved map loads again");
        if (!loaded.ok()) return;
        const WorldGrid& a = worldMap_.model->elevation();
        const WorldGrid& b = loaded->elevation();
        float worst = 0;
        if (a.w == b.w && a.h == b.h)
            for (std::size_t i = 0; i < a.v.size(); ++i) worst = std::max(worst, std::fabs(a.v[i] - b.v[i]));
        at_check(a.w == b.w && a.h == b.h && worst < 2.0f / 65535.0f,
                 "the elevation picture round-trips (" + std::to_string(worst) + ")");
        at_check(std::fabs(loaded->sculpt_metres(185, 128, kSamples) -
                           worldMap_.model->sculpt_metres(185, 128, kSamples)) < 0.05f &&
                     loaded->sculpt_metres(185, 128, kSamples) > 0.5f,
                 "...and so does the sculpt picture");
    });

    // ---- Generate full world: terrain.from_map writes the heights with the mapping the job uses (offset 0, the map's height scale)
    step(2, [this, heights, m] {
        at_check(at_enabled("wm:generate"), "Generate full world is enabled (terrain.from_map is registered)");
        m->before = all(*heights());
        m->data = heights()->data;
        const Terrain3D* t = world().get<Terrain3D>(world().find_by_id("wm_ground"));
        m->scale = t ? t->heightScale : 400.0f;
        m->undo0 = undo_depth();
    });
    click("wm:generate");
    step(3, [this] { at_check(at_visible("wm:confirm:yes"), "Generate asks first"); });
    click("wm:confirm:yes");
    step(4, [this, heights, m] {
        at_check(worldMap_.error.empty(), "terrain.from_map ran: " + english(worldMap_.error));
        at_check(!worldMap_.built, "...and the section asks for a new Build before it paints again");
        at_check(undo_depth() > m->undo0, "...as an undo step of the editor");
        const std::shared_ptr<TerrainHeights> h = heights();
        const Terrain3D* t = world().get<Terrain3D>(world().find_by_id("wm_ground"));
        at_check(h && t && t->heightOffset == 0.0f && t->heightScale >= 400.0f,
                 "...with the Terrain's offset 0 and the map's height scale");
        if (!h) return;
        // The command carves the rivers it makes into the terrain, so only most of the samples are the same as the job's: with another
        // mapping (a scale or an offset off) next to none would be.
        std::size_t same = 0;
        // The command keeps the map's scale, or raises it (to whole metres) when the detail rose above it: compared in metres.
        const float scale = t ? t->heightScale : 400.0f;
        for (std::size_t i = 0; i < h->data.size() && i < m->data.size(); ++i)
            same += std::fabs(float(h->data[i]) * scale - float(m->data[i]) * m->scale) < 0.02f * 65535.0f ? 1 : 0;
        at_check(h->data.size() == m->data.size() && same * 10 >= h->data.size() * 7,
                 "...and its heights are the heights of the section's own build (scale " + std::to_string(scale) +
                     ", " + std::to_string(same) + " of " + std::to_string(h->data.size()) + " samples the same)");
    });

    // ---- the section's state goes with the project
    step(2, [this] {
        worldMap_ = WorldMapUi{};
        shell_->ui().invalidate();
    });
    step(3, [this] { at_check(!at_visible("wm:view"), "a folded section has no widgets"); });
}

}  // namespace fa::editor
