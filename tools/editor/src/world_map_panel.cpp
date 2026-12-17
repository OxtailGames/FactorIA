// The World Map panel (View > World Map; docs/BIG_WORLDS_WORLDMAP.md "The World Map panel"): paint the elevation, the rainfall and a
// hand-sculpt layer of a `*.worldmap.json` with a brush, in a 2D view of the map or on the 3D terrain in the viewport, and watch the
// terrain follow (a stroke rebuilds only the tiles it touched). The data is world_map_model.h (the painted grids, the strokes, the history, the files) and the work is
// world_map_job.h (the terrain rebuild on a worker thread, the whole-map overlays); this file is the user interface and the glue to the
// editor. Nothing here blocks the UI thread: a stroke only stamps the brush on the model and hands the changed rectangle to the job,
// and every frame `worldmap_update` takes what the workers finished.
//
// UNDO. One brush stroke is ONE entry of the editor's own stack ({"$worldmap": {serial, path}}, a Special entry like the document
// panels') whose Undo calls WorldMapModel::undo and rebuilds the rectangle it gives back. It is NOT `terrain.undo`: the heights the
// strokes write are a result of the painting (the painted map is the source of truth, saved as pictures), and putting the old heights
// back without the old painting would leave the two disagreeing, so the next stroke nearby would bring the undone change back. Undoing
// the painting and rebuilding gives the same bytes (the rebuild is deterministic: the tiles equal refine_detail of the painting). The
// stroke's heights are also one TerrainStep of the terrain's own history, which only `terrain.undo` (the Console) walks.
// The Build button replaces every height of the terrain and is not on the editor's stack for that reason (it is in the terrain's own
// history); it asks first.
#include <algorithm>
#include <cmath>
#include <format>

#include "brush_view.h"
#include "editor_internal.h"
#include "fa/scene/terrain.h"
#include "imgui_internal.h"
#include "imgui_stdlib.h"
#include "inspector_model.h"
#include "ui_backend.h"

namespace fa::editor {

namespace {

constexpr double kSendInterval =
    0.25;  // seconds between two terrain rebuilds while the mouse is down (each copies the painted map)
constexpr int kPiecesPerFrame = 4;  // stamps batches a frame applies (each up to kPiecePoints points)
constexpr std::size_t kPiecePoints = 128;
constexpr int kOverlayResolution = 129;  // the whole-map passes run at this size (the 2D view shows 96 cells)
constexpr int kMaxRiversDrawn = 300;
constexpr int kMaxRiverPoints = 80;  // points of one river drawn (a longer one is thinned)
constexpr std::size_t kMaxLakeSegments = 6000;
constexpr float kViewMaxSide = 440.0f;

WorldRect unite(WorldRect a, WorldRect b) {
    if (a.empty()) return b;
    if (b.empty()) return a;
    const int x0 = std::min(a.x, b.x), y0 = std::min(a.y, b.y);
    const int x1 = std::max(a.x + a.w, b.x + b.w), y1 = std::max(a.y + a.h, b.y + b.h);
    return WorldRect{x0, y0, x1 - x0, y1 - y0};
}

std::string error_text(const Error& e) { return e.hint.empty() ? e.message : e.message + " " + e.hint; }

int layer_index(MapLayer l) { return int(l); }

constexpr ImU32 kBiomePalette[] = {
    IM_COL32(40, 70, 150, 255),   IM_COL32(230, 215, 150, 255), IM_COL32(245, 245, 250, 255),
    IM_COL32(170, 190, 180, 255), IM_COL32(130, 130, 135, 255), IM_COL32(220, 180, 90, 255),
    IM_COL32(20, 110, 50, 255),   IM_COL32(40, 140, 60, 255),   IM_COL32(120, 180, 70, 255),
    IM_COL32(150, 100, 60, 255),  IM_COL32(200, 90, 90, 255),   IM_COL32(170, 90, 190, 255)};

ImU32 biome_colour(int id) { return kBiomePalette[std::size_t(std::max(id, 0)) % std::size(kBiomePalette)]; }

struct Rgb {
    float r, g, b;
};

Rgb mix(Rgb a, Rgb b, float t) { return Rgb{a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t}; }

// A height 0..1 as a map colour: sea blue below the sea level, then green, brown and white.
Rgb height_colour(float e, float sea) {
    if (e <= sea)
        return mix(Rgb{0.08f, 0.16f, 0.45f}, Rgb{0.2f, 0.4f, 0.7f}, sea > 0 ? std::clamp(e / sea, 0.0f, 1.0f) : 1.0f);
    const float t = std::clamp((e - sea) / std::max(1.0f - sea, 1e-3f), 0.0f, 1.0f);
    if (t < 0.35f) return mix(Rgb{0.78f, 0.74f, 0.5f}, Rgb{0.25f, 0.55f, 0.25f}, t / 0.35f);
    if (t < 0.7f) return mix(Rgb{0.25f, 0.55f, 0.25f}, Rgb{0.5f, 0.38f, 0.26f}, (t - 0.35f) / 0.35f);
    return mix(Rgb{0.5f, 0.38f, 0.26f}, Rgb{0.97f, 0.97f, 1.0f}, (t - 0.7f) / 0.3f);
}

ImU32 to_col(Rgb c) {
    auto b = [](float v) { return int(std::clamp(v, 0.0f, 1.0f) * 255.0f + 0.5f); };
    return IM_COL32(b(c.r), b(c.g), b(c.b), 255);
}

Rgb from_col(ImU32 c) {
    return Rgb{float(c & 255) / 255.0f, float((c >> 8) & 255) / 255.0f, float((c >> 16) & 255) / 255.0f};
}

}  // namespace

// ------------------------------------------------------------------------------------------------------------------ helpers --
Entity Editor::worldmap_target() {
    if (!engine_) return Entity{};
    WorldMapUi& W = worldMap_;
    if (!W.targetId.empty()) {
        const Entity e = world().find_by_id(W.targetId);
        return (!e.is_null() && world().has<Terrain3D>(e)) ? e : Entity{};
    }
    const Entity sel = selected();
    if (!sel.is_null() && world().has<Terrain3D>(sel)) return sel;
    const std::vector<Entity> all = world().entities_with<Terrain3D>();
    return all.size() == 1 ? all[0] : Entity{};
}

bool Editor::has_unsaved_world_map() { return worldMap_.model && worldMap_.model->unsaved(); }

namespace {
// The 2D position of a point of the viewport's ground in map metres: through the entity's matrix to the terrain's local space, then
// scaled by how many metres of the map one metre of the Terrain3D is.
Vec2 ground_to_map(const World& w, Entity e, Vec3 hit, float mapSize) {
    const Terrain3D* t = w.get<Terrain3D>(e);
    const Vec3 l = w.world_matrix(e).inverse().transform_point(hit);
    const float sx = (t && t->size.x > 0.0f) ? mapSize / t->size.x : 1.0f;
    const float sz = (t && t->size.y > 0.0f) ? mapSize / t->size.y : 1.0f;
    return terrain_local_to_map(Vec2{l.x * sx, l.z * sz}, mapSize);
}
}  // namespace

void Editor::worldmap_close_map() {
    WorldMapUi& W = worldMap_;
    worldmap_stroke_end();
    W.model.reset();
    W.job.reset();  // joins its thread
    W.overlayJob.reset();
    W.overlays.reset();
    W.overlaysAsked = false;
    W.built = false;
    W.openPath.clear();
    W.undoSerials.clear();
    W.redoSerials.clear();
    W.viewDirty = true;
    W.lastRebuildMs = -1.0;
    W.rebuildStart = -1.0;
    W.tilesApplied = 0;
}

bool Editor::worldmap_open(
    std::string path) {  // by value: callers pass W.openPath / W.path, which closing the map clears
    WorldMapUi& W = worldMap_;
    if (!engine_) return false;
    W.error.clear();
    W.note.clear();
    int samples = 257;
    const Entity e = worldmap_target();
    if (!e.is_null()) {
        std::string problem;
        const std::shared_ptr<TerrainHeights> h = world().terrain().heights(world(), e, &problem);
        if (h && h->valid()) samples = h->samples;
    }
    auto m = WorldMapModel::load(path, samples);
    if (!m) {
        W.error = path + ": " + error_text(m.error());
        return false;
    }
    worldmap_close_map();
    W.model = std::make_unique<WorldMapModel>(std::move(*m));
    W.job = std::make_unique<WorldMapJob>();
    W.overlayJob = std::make_unique<WorldMapOverlayJob>();
    W.openPath = path;
    W.path = path;
    W.viewDirty = true;
    W.overlaysStale = true;
    W.brush.radius = std::clamp(W.brush.radius, kBrushMinRadius, std::max(kBrushMinRadius, 0.5f * W.model->size()));
    W.note = std::format("Opened {} ({} x {} pixels, {} m).", path, W.model->elevation().w, W.model->elevation().h,
                         W.model->size());
    worldmap_request_overlays();
    return true;
}

bool Editor::worldmap_save() {
    WorldMapUi& W = worldMap_;
    if (!W.model) return false;
    worldmap_stroke_end();
    std::vector<std::string> written;
    const auto r = W.model->save(W.openPath, &written);
    if (!r) {
        W.error = "Save: " + error_text(r.error());
        notify(W.error, 2);
        return false;
    }
    W.error.clear();
    W.note = written.empty() ? "Nothing to save." : std::format("Saved {} file(s).", written.size());
    if (!written.empty()) project_files_changed();
    return true;
}

void Editor::worldmap_request_overlays() {
    WorldMapUi& W = worldMap_;
    W.overlaysStale = true;
    if (!W.model || !W.overlayJob) return;
    if (!(W.showBiomes || W.showRivers || W.showLakes)) return;  // the passes only run for what is shown
    if (W.stroke.active()) return;                               // asked again when the stroke ends
    WorldMapOverlayRequest q;
    q.elevation = W.model->elevation();
    q.rainfall = W.model->rainfall();
    q.sculptMetres = W.model->sculpt_metres_grid(kOverlayResolution);
    q.params = W.model->params();
    q.rules = W.model->rules();
    q.resolution = kOverlayResolution;
    W.overlayJob->request(std::move(q));
    W.overlaysAsked = true;
    W.overlaysStale = false;
}

bool Editor::worldmap_build() {
    WorldMapUi& W = worldMap_;
    if (!engine_ || !W.model) return false;
    const Entity e = worldmap_target();
    if (e.is_null()) {
        W.error = "Pick a target: an entity with a Terrain3D component (terrain.create makes one).";
        return false;
    }
    std::string problem;
    const std::shared_ptr<TerrainHeights> h = world().terrain().heights(world(), e, &problem);
    const Terrain3D* tc = world().get<Terrain3D>(e);
    if (!h || !h->valid() || !tc) {
        W.error =
            "The heights of the target cannot be used: " + (problem.empty() ? std::string("no heightmap") : problem);
        return false;
    }
    if (h->samples !=
        W.model->terrain_samples()) {  // the sculpt layer is made for one resolution: load the map again for this one
        if (W.model->unsaved()) {
            W.error = std::format(
                "The map was opened for a terrain of {} samples a side and the target has {}. Save the map, then press "
                "Build again: it is opened again for this terrain.",
                W.model->terrain_samples(), h->samples);
            return false;
        }
        if (!worldmap_open(W.openPath)) return false;
    }
    W.built = false;
    const auto cfg = W.job->configure(W.model->params(), h->samples, HeightMapping{tc->heightOffset, tc->heightScale});
    if (!cfg) {
        W.error = "Build: " + error_text(cfg.error());
        return false;
    }
    W.job->begin_stroke();
    const auto r = W.job->rebuild_all(W.model->elevation());
    if (!r) {
        W.error = "Build: " + error_text(r.error());
        return false;
    }
    W.built = true;
    W.builtHeightsId = h->id;
    W.builtSamples = h->samples;
    W.builtOffset = tc->heightOffset;
    W.builtScale = tc->heightScale;
    W.builtSize = tc->size;
    W.rebuildStart = ImGui::GetTime();
    W.error.clear();
    W.note = "Building the terrain from the map...";
    return true;
}

// ------------------------------------------------------------------------------------------------------------------ strokes --
void Editor::worldmap_stroke_begin(Vec2 at, bool from3d) {
    WorldMapUi& W = worldMap_;
    if (!W.model || W.stroke.active() || play_ != PlayState::Edit) return;
    const int li = layer_index(W.layer);
    W.strokeBrush = MapBrush{W.layer, W.tool, W.brush, W.amount[std::size_t(li)], W.value[std::size_t(li)]};
    brush_clamp(W.strokeBrush.brush, std::max(kBrushMinRadius, 0.5f * W.model->size()));
    W.model->begin_stroke(W.layer);
    if (W.job) W.job->begin_stroke();
    W.stroke.begin(at, W.strokeBrush.brush.radius);
    W.strokeFrom3d = from3d;
    W.strokeChanged = false;
    W.unsent = WorldRect{};
    W.error.clear();
}

bool Editor::worldmap_stroke_flush() {
    WorldMapUi& W = worldMap_;
    if (!W.stroke.active() || !W.model) return true;
    std::shared_ptr<TerrainHeights> heights;
    if (W.built && W.strokeBrush.layer == MapLayer::Sculpt) {
        const Entity e = worldmap_target();
        if (!e.is_null()) heights = world().terrain().find(e);
    }
    for (int piece = 0; piece < kPiecesPerFrame && W.stroke.pending() > 0; ++piece) {
        std::vector<Vec2> pts;
        W.stroke.take_pending(pts, kPiecePoints);
        const WorldRect rect = W.model->stamp(W.strokeBrush, pts);
        if (rect.empty()) continue;
        W.strokeChanged = true;
        W.viewDirty = true;
        if (W.strokeBrush.layer == MapLayer::Elevation) {
            W.unsent = unite(W.unsent, rect);
        } else if (W.strokeBrush.layer == MapLayer::Sculpt && heights && W.job) {
            const auto r = W.job->apply_sculpt(*heights, *W.model, rect);
            if (!r)
                W.error = "Sculpt: " + error_text(r.error());
            else if (*r > 0) {
                mark_dirty();
                world().bump_revision(worldmap_target());
            }
        }
    }
    // The terrain follows while the mouse is down, but only when the last rebuild is done and at most every kSendInterval: every
    // call copies the painted map (64 MB at 4096 x 4096) and obsoletes the tiles still in flight, and the rectangles it has not
    // given yet wait (they are united) for a later frame. The stroke's end sends what is left, without waiting.
    const double now = ImGui::GetTime();
    if (W.built && W.job && !W.unsent.empty() && W.job->pending_tiles() == 0 && now - W.lastSend >= kSendInterval) {
        const auto r = W.job->rebuild_region(W.model->elevation(), W.unsent);
        if (!r)
            W.error = "Rebuild: " + error_text(r.error());
        else
            W.unsent = WorldRect{};
        W.lastSend = now;
    }
    return true;
}

void Editor::worldmap_stroke_end() {
    WorldMapUi& W = worldMap_;
    if (!W.stroke.active()) return;
    while (W.stroke.pending() > 0 && W.model) {
        const std::size_t before = W.stroke.pending();
        worldmap_stroke_flush();
        if (W.stroke.pending() >= before) break;
    }
    W.stroke.end();
    if (!W.model) return;
    const MapLayer layer = W.strokeBrush.layer;
    const WorldRect rect = W.model->end_stroke();
    if (rect.empty() && !W.strokeChanged) return;
    if (layer == MapLayer::Elevation && W.built && W.job) {
        const auto r = W.job->rebuild_region(W.model->elevation(), unite(W.unsent, rect));
        if (!r) W.error = "Rebuild: " + error_text(r.error());
        W.rebuildStart = ImGui::GetTime();
    }
    W.unsent = WorldRect{};
    const std::uint64_t serial = W.nextSerial++;
    W.undoSerials.push_back(serial);
    W.redoSerials.clear();
    while (W.undoSerials.size() > W.model->undo_depth()) W.undoSerials.erase(W.undoSerials.begin());
    undo_.push_back(Json::object({{"$worldmap", Json::object({{"serial", double(serial)}, {"path", W.openPath}})}}));
    redo_.clear();
    lastEditKey_ = "worldmap:stroke:" + std::to_string(uiFrame_);
    lastEditTime_ = time_;
    lastEditKind_ = UndoEntry::Kind::Special;  // neither a snapshot nor a command edit merges into it
    ++W.strokes;
    W.viewDirty = true;
    worldmap_request_overlays();
}

// Esc: the stroke goes back and nothing is recorded.
void Editor::worldmap_stroke_cancel() {
    WorldMapUi& W = worldMap_;
    if (!W.stroke.active()) return;
    W.stroke.end();
    if (!W.model) return;
    const MapLayer layer = W.strokeBrush.layer;
    const WorldRect rect = W.model->cancel_stroke();
    W.viewDirty = true;
    W.unsent = WorldRect{};
    if (rect.empty() || !W.job || !W.built) return;
    W.job->begin_stroke();
    if (layer == MapLayer::Elevation) {
        const auto r = W.job->rebuild_region(W.model->elevation(), rect);
        if (!r) W.error = "Rebuild: " + error_text(r.error());
        W.rebuildStart = ImGui::GetTime();
    } else if (layer == MapLayer::Sculpt) {
        const Entity e = worldmap_target();
        const std::shared_ptr<TerrainHeights> h = e.is_null() ? nullptr : world().terrain().find(e);
        if (h) (void)W.job->apply_sculpt(*h, *W.model, rect);
    }
}

// What an undo or a redo of the model changed, given to the terrain: a rebuild of the painted pixels, or the sculpt rewritten.
void Editor::worldmap_apply_change(const MapChange& c) {
    WorldMapUi& W = worldMap_;
    W.viewDirty = true;
    if (c.layer != MapLayer::Rainfall && W.built && W.job) {
        W.job->begin_stroke();  // the change is one TerrainStep of its own
        if (c.layer == MapLayer::Elevation) {
            const auto r = W.job->rebuild_region(W.model->elevation(), c.rect);
            if (!r) W.error = "Rebuild: " + error_text(r.error());
            W.rebuildStart = ImGui::GetTime();
        } else {
            const Entity e = worldmap_target();
            const std::shared_ptr<TerrainHeights> h = e.is_null() ? nullptr : world().terrain().find(e);
            if (h) {
                const auto r = W.job->apply_sculpt(*h, *W.model, c.rect);
                if (!r)
                    W.error = "Sculpt: " + error_text(r.error());
                else if (*r > 0) {
                    mark_dirty();
                    world().bump_revision(e);
                }
            }
        }
    }
    worldmap_request_overlays();
}

// The editor's Undo / Redo reached a stroke ({"$worldmap": {serial, path}}): the model takes its newest step back (or forward) and the
// terrain follows. The entry is pushed on the other stack again, as the document panels do.
void Editor::worldmap_apply_undo(const Json& entry, bool forward) {
    WorldMapUi& W = worldMap_;
    const Json& p = entry["$worldmap"];
    const std::uint64_t serial =
        p.contains("serial") && p["serial"].is_number() ? std::uint64_t(p["serial"].get<double>()) : 0;
    const std::string path = p.contains("path") && p["path"].is_string() ? p["path"].get<std::string>() : std::string();
    worldmap_stroke_end();
    std::vector<std::uint64_t>& from = forward ? W.redoSerials : W.undoSerials;
    std::vector<std::uint64_t>& to = forward ? W.undoSerials : W.redoSerials;
    if (!W.model || W.openPath != path || from.empty() || from.back() != serial) {
        notify("That World Map stroke cannot be " + std::string(forward ? "redone" : "undone") +
                   ": its map is not open any more or its history was dropped.",
               1);
        return;
    }
    const std::optional<MapChange> change = forward ? W.model->redo() : W.model->undo();
    from.pop_back();
    if (!change) {
        notify("The World Map has no stroke to " + std::string(forward ? "redo" : "undo") + ".", 1);
        return;
    }
    to.push_back(serial);
    (forward ? undo_ : redo_).push_back(entry);
    worldmap_apply_change(*change);
}

// ------------------------------------------------------------------------------------------------------------------- update --
// Every frame, whether the panel is open or not: takes the overlays and the terrain tiles the workers finished.
void Editor::worldmap_update() {
    WorldMapUi& W = worldMap_;
    if (!engine_ || !W.model) return;
    if (W.stroke.active() &&
        (play_ != PlayState::Edit || !showWorldMap_ ||
         (!W.strokeFrom3d && !ImGui::GetIO().MouseDown[0])))  // a collapsed panel never sees the release
        worldmap_stroke_end();
    if (W.overlayJob && W.overlaysAsked) {
        std::string err;
        std::shared_ptr<const WorldMapOverlays> o = W.overlayJob->take(&err);
        if (o) {
            W.overlays = std::move(o);
            W.viewDirty = true;
            if (!W.overlayJob->busy()) W.overlaysAsked = false;
        } else if (!err.empty() && err.find("cancelled") == std::string::npos) {
            W.error = "Overlays: " + err;
            W.overlaysAsked = false;
        }
    }
    if (W.overlaysStale && !W.stroke.active()) worldmap_request_overlays();
    if (!W.built || !W.job) return;
    const Entity e = worldmap_target();
    const std::shared_ptr<TerrainHeights> h = e.is_null() ? nullptr : world().terrain().find(e);
    const Terrain3D* tc = e.is_null() ? nullptr : world().get<Terrain3D>(e);
    // another terrain, the terrain was loaded again, or its range or size changed (Ctrl+Z of Fit, the Inspector): the job was
    // configured with the old mapping
    if (!h || !tc || h->id != W.builtHeightsId || h->samples != W.builtSamples || tc->heightOffset != W.builtOffset ||
        tc->heightScale != W.builtScale || tc->size.x != W.builtSize.x || tc->size.y != W.builtSize.y) {
        W.built = false;
        W.job->cancel();
        W.note = "The terrain changed: press Build to build it from the map again.";
        return;
    }
    const WorldMapPoll poll = W.job->poll(*h, *W.model);
    if (poll.tilesApplied > 0) {
        W.tilesApplied += poll.tilesApplied;
        world().bump_revision(e);
        mark_dirty();
    }
    if (!poll.error.empty()) W.error = "Terrain: " + poll.error;
    if (W.rebuildStart >= 0.0 && W.job->pending_tiles() == 0 && !W.job->busy() && !W.stroke.active()) {
        W.lastRebuildMs = std::round((ImGui::GetTime() - W.rebuildStart) * 1000.0);
        W.rebuildStart = -1.0;
        if (W.note.rfind("Building", 0) == 0) W.note = "The terrain is built from the map.";
    }
}

// ----------------------------------------------------------------------------------------------------------------- viewport --
bool Editor::worldmap_tool_active() {
    const WorldMapUi& W = worldMap_;
    if (!showWorldMap_ || !W.paint3d || !W.model || !W.built || !engine_ || play_ != PlayState::Edit) return false;
    return !worldmap_target().is_null();
}

bool Editor::worldmap_tool_frame(Renderer& r, ImVec2 imgMin, ImVec2 size, bool hovered) {
    WorldMapUi& W = worldMap_;
    if (!engine_ || !W.model || r.target_width() <= 0) return false;
    const Entity e = worldmap_target();
    if (e.is_null()) return false;
    ImGuiIO& io = ImGui::GetIO();
    const bool mine = W.stroke.active() && W.strokeFrom3d;
    if (vpHovered_ || vpFocused_) {
        if (!io.WantTextInput) {
            auto steps = [&](ImGuiKey k) { return ImGui::IsKeyPressed(k, true) ? 1 : 0; };
            const int up = steps(ImGuiKey_RightBracket), down = steps(ImGuiKey_LeftBracket);
            if (up || down) {
                if (io.KeyShift)
                    brush_step_strength(W.brush, up - down);
                else
                    brush_step_radius(W.brush, up - down, std::max(kBrushMinRadius, 0.5f * W.model->size()));
            }
            if (mine && ImGui::IsKeyPressed(ImGuiKey_Escape, false)) {
                worldmap_stroke_cancel();
                return true;
            }
        }
    }
    const ViewMap map{&r, imgMin, size};
    Vec3 hit{};
    const bool over = hovered || mine;
    const bool has = over && terrain_under_mouse(world(), e, map, io.MousePos, hit);
    W.hasHover = has;
    W.hover3d = has;
    if (has) {
        W.hoverWorld = hit;
        W.hover = ground_to_map(world(), e, hit, W.model->size());
    }
    if (mine) {
        if (!io.MouseDown[0]) {
            worldmap_stroke_end();
            return true;
        }
        if (has) W.stroke.add(W.hover);
        worldmap_stroke_flush();
        if (W.stroke.full() && W.stroke.pending() == 0) worldmap_stroke_end();
        return true;
    }
    if (W.stroke.active()) return false;  // the 2D view has the brush
    if (hovered && has && ImGui::IsMouseClicked(ImGuiMouseButton_Left)) {
        worldmap_stroke_begin(W.hover, true);
        worldmap_stroke_flush();
        return true;
    }
    return false;
}

void Editor::worldmap_tool_draw(ImDrawList* dl, Renderer& r, ImVec2 imgMin, ImVec2 size) {
    WorldMapUi& W = worldMap_;
    W.ringSegments = 0;
    if (!W.hover3d || !W.hasHover || !worldmap_tool_active()) return;
    const bool mine = W.stroke.active() && W.strokeFrom3d;
    if (!(vpHovered_ || mine)) return;
    const Entity e = worldmap_target();
    const Terrain3D* t = world().get<Terrain3D>(e);
    if (!t || !W.model || !(W.model->size() > 0.0f)) return;
    const ViewMap map{&r, imgMin, size};
    const BrushSettings& b = mine ? W.strokeBrush.brush : W.brush;
    const float radius = b.radius * t->size.x / W.model->size();  // map metres to the terrain's metres
    ImU32 col = IM_COL32(255, 210, 70, 255);
    if (W.layer == MapLayer::Rainfall) col = IM_COL32(90, 170, 255, 255);
    if (W.layer == MapLayer::Sculpt) col = IM_COL32(255, 140, 70, 255);
    const std::vector<Vec2> pts = brush_ring(Vec2{W.hoverWorld.x, W.hoverWorld.z}, radius, 64);
    std::vector<ImVec2> screen;
    screen.reserve(pts.size());
    for (const Vec2& p : pts) {
        float y = W.hoverWorld.y;
        (void)terrain_height_at(world(), e, p.x, p.y, y, true);
        screen.push_back(map.to_screen(Vec3{p.x, y + 0.02f, p.y}));
    }
    dl->AddPolyline(screen.data(), int(screen.size()), IM_COL32(0, 0, 0, 160), ImDrawFlags_Closed, 3.6f);
    dl->AddPolyline(screen.data(), int(screen.size()), col, ImDrawFlags_Closed, 1.6f);
    dl->AddCircleFilled(map.to_screen(Vec3{W.hoverWorld.x, W.hoverWorld.y + 0.02f, W.hoverWorld.z}), 2.5f, col);
    W.ringSegments = int(screen.size());
}

// ----------------------------------------------------------------------------------------------------------------- 2D view --
namespace {

void rebuild_view(WorldMapUi& W) {
    const int n = kWorldMapViewCells;
    W.cellColours.assign(std::size_t(n) * std::size_t(n), IM_COL32(40, 40, 40, 255));
    W.viewDirty = false;
    if (!W.model) return;
    const WorldGrid& elev = W.model->elevation();
    const WorldGrid& rain = W.model->rainfall();
    const float sea = W.model->params().seaLevel;
    const WorldMapOverlays* ov = W.overlays.get();
    const float step = 1.0f / float(n);
    for (int r = 0; r < n; ++r)
        for (int c = 0; c < n; ++c) {
            const float u = (float(c) + 0.5f) * step, v = (float(r) + 0.5f) * step;
            const float e = elev.sample(u, v);
            // Light from the north-west: the ground that faces it is lighter.
            const float slope = elev.sample(u - step, v - step) - elev.sample(u + step, v + step);
            const float shade = std::clamp(1.0f + slope * 28.0f, 0.65f, 1.35f);
            Rgb col = height_colour(e, sea);
            col = Rgb{col.r * shade, col.g * shade, col.b * shade};
            if (W.showBiomes && ov && ov->resolution > 0 && !ov->biomes.empty()) {
                const int ox = std::clamp(int(u * float(ov->resolution)), 0, ov->resolution - 1);
                const int oy = std::clamp(int(v * float(ov->resolution)), 0, ov->resolution - 1);
                const int id = ov->biomes[std::size_t(oy) * std::size_t(ov->resolution) + std::size_t(ox)];
                col = mix(col, from_col(biome_colour(id)), 0.55f);
            }
            if (W.showRain) {
                const float rv = rain.empty() ? kDefaultRainfall : rain.sample(u, v);
                col = mix(col, Rgb{0.1f, 0.35f, 1.0f}, std::clamp(rv, 0.0f, 1.0f) * 0.6f);
            }
            W.cellColours[std::size_t(r) * std::size_t(n) + std::size_t(c)] = to_col(col);
        }
}

}  // namespace

// A project switch (or a close to the welcome screen) builds a new engine and drops the open map: with unsaved strokes it waits here.
void Editor::draw_world_map_project_ask() {
    const bool waiting = (!pendingOpen_.empty() || pendingWelcome_) && has_unsaved_world_map();
    if (waiting) ImGui::OpenPopup("Unsaved world map##project");
    ImGui::SetNextWindowPos(ImGui::GetMainViewport()->GetCenter(), ImGuiCond_Appearing, ImVec2(0.5f, 0.5f));
    if (!ImGui::BeginPopupModal("Unsaved world map##project", nullptr, ImGuiWindowFlags_AlwaysAutoResize)) return;
    if (!waiting) {  // answered some other way (the map was saved or the switch dropped)
        ImGui::CloseCurrentPopup();
        ImGui::EndPopup();
        return;
    }
    ImGui::TextWrapped("The world map %s has strokes that are not saved. The project is about to close.",
                       worldMap_.openPath.c_str());
    if (ImGui::Button("Save and continue")) {
        if (worldmap_save()) ImGui::CloseCurrentPopup();  // the next frame switches
    }
    at_track("wm:project:save");
    ImGui::SameLine();
    if (ImGui::Button("Discard and continue")) {
        worldMap_ = WorldMapUi{};
        ImGui::CloseCurrentPopup();
    }
    at_track("wm:project:discard");
    ImGui::SameLine();
    if (ImGui::Button("Cancel")) {
        pendingOpen_.clear();
        pendingWelcome_ = false;
        ImGui::CloseCurrentPopup();
    }
    at_track("wm:project:cancel");
    ImGui::EndPopup();
}

// ------------------------------------------------------------------------------------------------------------------- panel --
void Editor::draw_world_map_panel() {
    if (ImGuiWindow* insp = ImGui::FindWindowByName("Inspector"); insp && insp->DockId != 0)
        ImGui::SetNextWindowDockID(insp->DockId, ImGuiCond_FirstUseEver);
    ImGui::SetNextWindowSize(ImVec2(470, 760), ImGuiCond_FirstUseEver);
    if (!ImGui::Begin("World Map", &showWorldMap_)) {
        ImGui::End();
        return;
    }
    WorldMapUi& W = worldMap_;
    if (!engine_) {
        ImGui::TextDisabled("Open a project first.");
        ImGui::End();
        return;
    }
    if (play_ != PlayState::Edit) {
        ImGui::TextDisabled("Stop the game to edit the map: the brush changes the terrain.");
        ImGui::End();
        return;
    }
    if (W.targetId.empty()) {  // follows the selection until the user picks one
        const Entity e = worldmap_target();
        if (!e.is_null() && W.model) W.targetId = world().id_of(e);
    }
    enum { kNone = 0, kBuild, kDiscardOpen, kGenerate };
    int ask = kNone;

    // ---- the map file
    ImGui::SeparatorText("Map");
    ImGui::SetNextItemWidth(std::max(120.0f, ImGui::GetContentRegionAvail().x - 160.0f));
    ImGui::InputText("##wmpath", &W.path);
    at_track("wm:path");
    ImGui::SetItemTooltip("The project path of a *.worldmap.json, such as assets/maps/island.worldmap.json.");
    ImGui::SameLine();
    if (ImGui::Button("Open")) {
        if (W.model && W.model->unsaved())
            ask = kDiscardOpen;
        else
            worldmap_open(W.path);
    }
    at_track("wm:open");
    ImGui::SetItemTooltip("Load the map and its pictures. Nothing is built into the terrain until Build.");
    ImGui::SameLine();
    if (ImGui::BeginCombo("##wmmaps", "Maps", ImGuiComboFlags_WidthFitPreview)) {
        int shown = 0;
        for (const BrowserFile& f : projBrowser_.listing.files) {
            if (!f.path.ends_with(".worldmap.json")) continue;
            ++shown;
            if (ImGui::Selectable(f.path.c_str())) W.path = f.path;
        }
        if (shown == 0) ImGui::TextDisabled("No *.worldmap.json in the project.");
        ImGui::EndCombo();
    }
    at_track("wm:maps");
    ImGui::SetItemTooltip("The world maps of the project (the Project panel's last scan).");
    if (ImGui::TreeNode("New map...")) {
        ImGui::SetNextItemWidth(220);
        ImGui::InputText("path", &W.newPath);
        at_track("wm:new:path");
        ImGui::SetNextItemWidth(120);
        ImGui::DragFloat("size (m)", &W.newSize, 10.0f, 1.0f, 1000000.0f, "%.0f");
        at_track("wm:new:size");
        ImGui::SetNextItemWidth(120);
        ImGui::DragInt("seed", &W.newSeed, 1.0f, 0, 1000000000);
        ImGui::SetNextItemWidth(120);
        ImGui::DragInt("pixels", &W.newResolution, 1.0f, 2, 4096);
        at_track("wm:new:pixels");
        ImGui::SetItemTooltip(
            "Pixels a side of the blank elevation picture (a gentle island) the command writes next to the document.");
        ImGui::Checkbox("replace existing files", &W.newOverwrite);
        if (ImGui::Button("Create")) {
            const Json args = Json::object({{"path", W.newPath},
                                            {"size", double(W.newSize)},
                                            {"seed", std::clamp(W.newSeed, 0, 1000000000)},
                                            {"resolution", std::clamp(W.newResolution, 2, 4096)},
                                            {"overwrite", W.newOverwrite}});
            const CommandResult res = engine_->commands().call("worldmap.create", args);
            after_command("worldmap.create", args, res);
            if (!res.ok) {
                W.error = "worldmap.create: " + command_error_text(res.error);
            } else {
                project_files_changed();
                W.path = W.newPath;
                if (W.model && W.model->unsaved())
                    W.note =
                        "Created " + W.newPath + ". Press Open to switch to it (the open map has unsaved strokes).";
                else
                    worldmap_open(W.path);
            }
        }
        at_track("wm:create");
        ImGui::SetItemTooltip(
            "worldmap.create: writes the document and a blank 16-bit elevation picture, then opens it.");
        ImGui::TreePop();
    }
    if (W.model) {
        const WorldMapModel& m = *W.model;
        ImGui::Text("%s", W.openPath.c_str());
        ImGui::TextDisabled("%d x %d pixels, %.0f m, seed %llu, height scale %.0f m%s", m.elevation().w,
                            m.elevation().h, m.size(), (unsigned long long)m.doc().seed, m.doc().heightScale,
                            m.unsaved() ? "  (unsaved)" : "");
        ImGui::BeginDisabled(!m.unsaved());
        if (ImGui::Button("Save")) worldmap_save();
        ImGui::EndDisabled();
        at_track("wm:save", m.unsaved());
        ImGui::SetItemTooltip("Write the painted pictures that changed and the document. The terrain's own heights are "
                              "saved with the scene.");
    } else {
        ImGui::TextDisabled("No map is open. Open one, or make a new one.");
    }

    // ---- the target terrain
    ImGui::SeparatorText("Target terrain");
    {
        const std::vector<Entity> terrains = world().entities_with<Terrain3D>();
        const Entity cur = worldmap_target();
        const std::string curName = cur.is_null() ? std::string("(none)") : world().info(cur).name;
        ImGui::SetNextItemWidth(220);
        if (ImGui::BeginCombo("##wmtarget", curName.c_str())) {
            for (Entity t : terrains) {
                const bool on = !cur.is_null() && t == cur;
                if (ImGui::Selectable((world().info(t).name + "##" + world().id_of(t)).c_str(), on)) {
                    const std::string id = world().id_of(t);
                    if (id != W.targetId) {
                        W.targetId = id;
                        W.built = false;
                        if (W.job) W.job->cancel();
                    }
                }
            }
            if (terrains.empty()) ImGui::TextDisabled("No entity has a Terrain3D. terrain.create makes one.");
            ImGui::EndCombo();
        }
        at_track("wm:target");
        ImGui::SetItemTooltip("The Terrain3D entity the map builds and the viewport brush paints on.");
        ImGui::SameLine();
        if (ImGui::Button("Use selected")) {
            const Entity sel = selected();
            if (!sel.is_null() && world().has<Terrain3D>(sel)) {
                W.targetId = world().id_of(sel);
                W.built = false;
                if (W.job) W.job->cancel();
            }
        }
        at_track("wm:target:selected");
        ImGui::SetItemTooltip("Take the entity selected in the Hierarchy as the target (it needs a Terrain3D).");
        if (!cur.is_null()) {
            std::string problem;
            const std::shared_ptr<TerrainHeights> h = world().terrain().heights(world(), cur, &problem);
            const Terrain3D* tc = world().get<Terrain3D>(cur);
            if (h && tc)
                ImGui::TextDisabled("%d x %d samples, %.0f x %.0f m, height scale %.0f m", h->samples, h->samples,
                                    tc->size.x, tc->size.y, tc->heightScale);
            else
                ImGui::TextWrapped("The heights cannot be used: %s",
                                   problem.empty() ? "no heightmap" : problem.c_str());
            if (W.model && tc && h) {
                const WorldMapParams& params = W.model->params();
                const float want = default_height_mapping(params).scale;
                const bool sizeOff =
                    std::fabs(tc->size.x - W.model->size()) > 0.5f || std::fabs(tc->size.y - W.model->size()) > 0.5f;
                // terrain.create puts the range at -scale/2 .. +scale/2: the heights of the map (0 .. its height scale) would clip at the top.
                const bool rangeOff =
                    tc->heightOffset > 0.5f || tc->heightOffset + tc->heightScale < params.heightScale * 0.99f;
                if (sizeOff || rangeOff) {
                    ImGui::PushStyleColor(ImGuiCol_Text, ImVec4(1.0f, 0.8f, 0.4f, 1.0f));
                    ImGui::TextWrapped(
                        "%s", sizeOff ? "The terrain is not the size of the map: the map is stretched over it."
                                      : "The terrain's height range (Terrain.heightOffset to heightOffset + "
                                        "heightScale) does not hold the map's "
                                        "heights (0 to its height scale): the highest ground would be cut off.");
                    ImGui::PopStyleColor();
                    if (ImGui::Button("Fit the terrain to the map")) {
                        // The same Terrain fields terrain.from_map sets: the map's size, an offset of 0 and a scale with room for the detail.
                        const Json fields =
                            Json::object({{"size", Json::array({double(W.model->size()), double(W.model->size())})},
                                          {"heightScale", double(std::max(tc->heightScale, want))},
                                          {"heightOffset", 0.0}});
                        std::string err;
                        edit_command(
                            "worldmap:fit", "scene.set_component",
                            Json::object({{"id", world().id_of(cur)}, {"component", "Terrain"}, {"fields", fields}}),
                            &err);
                        if (!err.empty()) W.error = "Fit: " + err;
                        W.built = false;  // the mapping of the build changed: build again
                    }
                    at_track("wm:fit");
                    ImGui::SetItemTooltip(
                        "Set the Terrain's size to the map's, heightOffset 0 and a heightScale with room for the "
                        "detail (one undo step), as terrain.from_map does. Build again after.");
                }
            }
        }
        const bool canBuild = W.model && !cur.is_null();
        ImGui::BeginDisabled(!canBuild);
        if (ImGui::Button(W.built ? "Rebuild terrain from the map..." : "Build terrain from the map...")) ask = kBuild;
        ImGui::EndDisabled();
        at_track("wm:build", canBuild);
        ImGui::SetItemTooltip(
            "Replace every height of the target with the painted map plus its detail, on a worker. Until then "
            "strokes only change the 2D map. The build is in the terrain's own history (Console: terrain.undo), not on "
            "Ctrl+Z.");
    }

    // ---- the brush
    ImGui::SeparatorText("Brush");
    {
        bool first = true;
        auto layer_button = [&](const char* label, MapLayer l, const char* id, const char* tip) {
            if (!first) ImGui::SameLine();
            first = false;
            const bool on = W.layer == l;
            if (on) ImGui::PushStyleColor(ImGuiCol_Button, ImVec4(0.24f, 0.42f, 0.70f, 1));
            if (ImGui::Button(label)) W.layer = l;
            if (on) ImGui::PopStyleColor();
            at_track(id);
            ImGui::SetItemTooltip("%s", tip);
        };
        layer_button("Elevation", MapLayer::Elevation, "wm:layer:elevation",
                     "Paint the elevation (0..1 of the height scale): the terrain follows.");
        layer_button(
            "Rainfall", MapLayer::Rainfall, "wm:layer:rainfall",
            "Paint the rainfall (0..1): it changes the moisture, so the biomes and the rain shadow, not the heights.");
        layer_button("Sculpt", MapLayer::Sculpt, "wm:layer:sculpt",
                     "Sculpt in metres on top of the generated terrain: repainting the elevation keeps it.");
        first = true;
        auto tool_button = [&](const char* label, MapTool t, const char* id, const char* tip) {
            if (!first) ImGui::SameLine();
            first = false;
            const bool on = W.tool == t;
            if (on) ImGui::PushStyleColor(ImGuiCol_Button, ImVec4(0.24f, 0.42f, 0.70f, 1));
            if (ImGui::Button(label)) W.tool = t;
            if (on) ImGui::PopStyleColor();
            at_track(id);
            ImGui::SetItemTooltip("%s", tip);
        };
        tool_button("Raise", MapTool::Raise, "wm:tool:raise", "Add `amount` under the brush.");
        tool_button("Lower", MapTool::Lower, "wm:tool:lower", "Subtract `amount` under the brush.");
        tool_button("Smooth", MapTool::Smooth, "wm:tool:smooth", "Move each pixel towards the mean of its neighbours.");
        tool_button("Set", MapTool::Set, "wm:tool:set",
                    "Move each pixel towards `value` (with strength 1 and no falloff: to it).");
        const float maxR = W.model ? std::max(kBrushMinRadius, 0.5f * W.model->size()) : kBrushMaxRadius;
        brush_clamp(W.brush, std::min(maxR, kBrushMaxRadius));
        ImGui::SetNextItemWidth(200);
        ImGui::SliderFloat("radius (m)", &W.brush.radius, kBrushMinRadius, std::min(maxR, kBrushMaxRadius), "%.1f",
                           ImGuiSliderFlags_Logarithmic);
        at_track("wm:radius");
        ImGui::SetItemTooltip("Metres of the MAP (not of the terrain). [ and ] change it in the viewport.");
        ImGui::SetNextItemWidth(200);
        ImGui::SliderFloat("strength", &W.brush.strength, 0.01f, 1.0f, "%.2f");
        at_track("wm:strength");
        ImGui::SetNextItemWidth(200);
        ImGui::SliderFloat("falloff", &W.brush.falloff, 0.0f, 1.0f, "%.2f");
        at_track("wm:falloff");
        const int li = layer_index(W.layer);
        const bool metres = W.layer == MapLayer::Sculpt;
        if (W.tool == MapTool::Raise || W.tool == MapTool::Lower) {
            ImGui::SetNextItemWidth(200);
            if (metres)
                ImGui::DragFloat("amount (m)", &W.amount[std::size_t(li)], 0.05f, 0.001f, 100.0f, "%.3f",
                                 ImGuiSliderFlags_Logarithmic);
            else
                ImGui::DragFloat("amount", &W.amount[std::size_t(li)], 0.002f, 0.001f, 1.0f, "%.3f",
                                 ImGuiSliderFlags_Logarithmic);
            at_track("wm:amount");
            ImGui::SetItemTooltip(
                "Per stamp at full strength: 0..1 of the height scale (or rainfall), or metres for the sculpt layer.");
        }
        if (W.tool == MapTool::Set) {
            ImGui::SetNextItemWidth(200);
            if (metres)
                ImGui::DragFloat("value (m)", &W.value[std::size_t(li)], 0.1f, -1000.0f, 1000.0f, "%.2f");
            else
                ImGui::SliderFloat("value", &W.value[std::size_t(li)], 0.0f, 1.0f, "%.3f");
            at_track("wm:value");
            ImGui::SetItemTooltip("What Set moves towards: 0..1, or metres above (+) or below (-) the generated "
                                  "terrain for the sculpt layer (0 gives it back).");
        }
        ImGui::Checkbox("Paint in the viewport", &W.paint3d);
        at_track("wm:paint3d");
        ImGui::SetItemTooltip("While the terrain is built, a click in the viewport paints on the target terrain and "
                              "does not select. Turn it off to "
                              "select, or to use the Terrain tool.");
    }

    // ---- the 2D view
    ImGui::SeparatorText("Map view");
    {
        bool changed = false;
        auto toggle = [&](const char* label, bool& v, const char* id, const char* tip) {
            if (ImGui::Checkbox(label, &v)) changed = true;
            at_track(id);
            ImGui::SetItemTooltip("%s", tip);
            ImGui::SameLine();
        };
        toggle("Rain", W.showRain, "wm:ov:rain", "Tint the map with the painted rainfall.");
        toggle("Biomes", W.showBiomes, "wm:ov:biomes",
               "Colour each cell with its biome (computed on a worker at a reduced size).");
        toggle("Rivers", W.showRivers, "wm:ov:rivers", "Draw the rivers (computed on a worker at a reduced size).");
        bool dummy = false;
        (void)dummy;
        if (ImGui::Checkbox("Lakes", &W.showLakes)) changed = true;
        at_track("wm:ov:lakes");
        ImGui::SetItemTooltip("Draw the outline of every lake (computed on a worker at a reduced size).");
        if (changed) {
            W.viewDirty = true;
            worldmap_request_overlays();
        }
        if (W.model && W.overlays && !W.overlays->problems.empty()) {
            ImGui::PushStyleColor(ImGuiCol_Text, ImVec4(1.0f, 0.8f, 0.4f, 1.0f));
            ImGui::TextWrapped("%s", W.overlays->problems.front().c_str());
            ImGui::PopStyleColor();
        }
        const float side = std::clamp(ImGui::GetContentRegionAvail().x, 160.0f, kViewMaxSide);
        if (!W.model) {
            ImGui::TextDisabled("Open a map to see it here.");
        } else {
            if (W.viewDirty ||
                W.cellColours.size() != std::size_t(kWorldMapViewCells) * std::size_t(kWorldMapViewCells))
                rebuild_view(W);
            const ImVec2 p0 = ImGui::GetCursorScreenPos();
            W.viewMin = Vec2{p0.x, p0.y};
            W.viewSide = side;
            ImGui::InvisibleButton("##wmview", ImVec2(side, side), ImGuiButtonFlags_MouseButtonLeft);
            at_track("wm:view");
            const bool hovered = ImGui::IsItemHovered();
            ImDrawList* dl = ImGui::GetWindowDrawList();
            const int n = kWorldMapViewCells;
            const float cell = side / float(n);
            for (int r = 0; r < n; ++r)
                for (int c = 0; c < n; ++c)
                    dl->AddRectFilled(ImVec2(p0.x + float(c) * cell, p0.y + float(r) * cell),
                                      ImVec2(p0.x + float(c + 1) * cell, p0.y + float(r + 1) * cell),
                                      W.cellColours[std::size_t(r) * std::size_t(n) + std::size_t(c)]);
            if (W.overlays && W.overlays->resolution > 1) {
                const WorldMapOverlays& ov = *W.overlays;
                const float k = side / float(ov.resolution - 1);
                if (W.showLakes) {
                    std::size_t drawn = 0;
                    for (const LakeOutline& lake : ov.lakeOutlines)
                        for (const auto& s : lake.segments) {
                            if (++drawn > kMaxLakeSegments) break;
                            dl->AddLine(ImVec2(p0.x + s.first.x * k, p0.y + s.first.y * k),
                                        ImVec2(p0.x + s.second.x * k, p0.y + s.second.y * k),
                                        IM_COL32(60, 200, 255, 255), 1.5f);
                        }
                }
                if (W.showRivers) {
                    int rivers = 0;
                    for (const RiverPath& river : ov.rivers) {
                        if (++rivers > kMaxRiversDrawn) break;
                        const std::size_t count = river.points.size();
                        if (count < 2) continue;
                        const std::size_t stride =
                            std::max<std::size_t>(1, (count + kMaxRiverPoints - 1) / kMaxRiverPoints);
                        std::vector<ImVec2> line;
                        for (std::size_t i = 0; i < count; i += stride)
                            line.push_back(ImVec2(p0.x + river.points[i].x * k, p0.y + river.points[i].y * k));
                        line.push_back(ImVec2(p0.x + river.points.back().x * k, p0.y + river.points.back().y * k));
                        dl->AddPolyline(line.data(), int(line.size()), IM_COL32(40, 120, 255, 255), 0,
                                        rivers <= 8 ? 2.0f : 1.2f);
                    }
                }
            }
            dl->AddRect(p0, ImVec2(p0.x + side, p0.y + side), IM_COL32(255, 255, 255, 80));
            ImGuiIO& io = ImGui::GetIO();
            const float mapSize = W.model->size();
            auto to_map = [&](ImVec2 m) { return Vec2{(m.x - p0.x) / side * mapSize, (m.y - p0.y) / side * mapSize}; };
            const bool mine = W.stroke.active() && !W.strokeFrom3d;
            if (hovered || mine) {
                W.hover = to_map(io.MousePos);
                W.hasHover = true;
                W.hover3d = false;
                const BrushSettings& b = mine ? W.strokeBrush.brush : W.brush;
                dl->AddCircle(io.MousePos, std::max(2.0f, b.radius / mapSize * side), IM_COL32(255, 220, 90, 255), 48,
                              1.5f);
            }
            if (mine) {
                if (!io.MouseDown[0]) {
                    worldmap_stroke_end();
                } else {
                    W.stroke.add(W.hover);
                    worldmap_stroke_flush();
                    if (W.stroke.full() && W.stroke.pending() == 0) worldmap_stroke_end();
                }
                if (ImGui::IsKeyPressed(ImGuiKey_Escape, false)) worldmap_stroke_cancel();
            } else if (hovered && !W.stroke.active() && ImGui::IsMouseClicked(ImGuiMouseButton_Left)) {
                worldmap_stroke_begin(to_map(io.MousePos), false);
                worldmap_stroke_flush();
            }
            if (hovered) {
                const float u = std::clamp(W.hover.x / mapSize, 0.0f, 1.0f),
                            v = std::clamp(W.hover.y / mapSize, 0.0f, 1.0f);
                ImGui::SetTooltip("%.0f, %.0f m   elevation %.3f", W.hover.x, W.hover.y,
                                  W.model->elevation().sample(u, v));
            }
            if (W.showBiomes && W.model) {
                const BiomesDoc& bd = W.model->biomes();
                for (std::size_t i = 0; i < bd.biomes.size(); ++i) {
                    if (i > 0) {
                        const ImVec2 last = ImGui::GetItemRectMax();
                        const float w = ImGui::CalcTextSize(bd.biomes[i].name.c_str()).x;
                        if (last.x + ImGui::GetStyle().ItemSpacing.x + w + 14.0f <
                            ImGui::GetWindowPos().x + ImGui::GetWindowContentRegionMax().x)
                            ImGui::SameLine();
                    }
                    const ImVec4 c = ImGui::ColorConvertU32ToFloat4(biome_colour(int(i)));
                    ImGui::TextColored(c, "%s", bd.biomes[i].name.c_str());
                }
            }
        }
    }

    // ---- history, status, generate
    ImGui::SeparatorText("History");
    {
        ImGui::BeginDisabled(undo_.empty());
        if (ImGui::Button("Undo")) undo();
        ImGui::EndDisabled();
        at_track("wm:undo", !undo_.empty());
        ImGui::SetItemTooltip("The editor's Undo (Ctrl+Z): the newest step, a stroke of this panel or anything else.");
        ImGui::SameLine();
        ImGui::BeginDisabled(redo_.empty());
        if (ImGui::Button("Redo")) redo();
        ImGui::EndDisabled();
        at_track("wm:redo", !redo_.empty());
        ImGui::SetItemTooltip("The editor's Redo (Ctrl+Y).");
        if (W.model) {
            const int pending = W.job ? W.job->pending_tiles() : 0;
            std::string status = std::format("{} strokes, {} undoable", W.strokes, W.undoSerials.size());
            if (!W.built)
                status += "; terrain not built";
            else if (pending > 0)
                status += std::format("; {} tiles pending", pending);
            else
                status += "; terrain up to date";
            if (W.lastRebuildMs >= 0.0) status += std::format("; last rebuild {:.0f} ms", W.lastRebuildMs);
            ImGui::TextDisabled("%s", status.c_str());
            at_track("wm:status");
        }
        if (!W.error.empty()) {
            ImGui::PushStyleColor(ImGuiCol_Text, ImVec4(1.0f, 0.45f, 0.4f, 1.0f));
            ImGui::TextWrapped("%s", W.error.c_str());
            ImGui::PopStyleColor();
            at_track("wm:error");
        } else if (!W.note.empty()) {
            ImGui::TextDisabled("%s", W.note.c_str());
        }
        const CommandInfo* gen = engine_->commands().info("terrain.from_map");
        const bool canGen = gen && W.model && !worldmap_target().is_null();
        ImGui::BeginDisabled(!canGen);
        if (ImGui::Button("Generate full world...")) ask = kGenerate;
        ImGui::EndDisabled();
        at_track("wm:generate", canGen);
        if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled | ImGuiHoveredFlags_ForTooltip))
            ImGui::SetTooltip("%s", gen ? "Save the map and run terrain.from_map on the target: the whole terrain, its "
                                          "layers, rivers, lakes and scatter, in one go."
                                        : "terrain.from_map is not registered in this build of the engine.");
    }

    // ---- the questions
    if (ask != kNone) {
        W.confirm = ask;
        ImGui::OpenPopup("World Map##confirm");
    }
    if (ImGui::BeginPopupModal("World Map##confirm", nullptr, ImGuiWindowFlags_AlwaysAutoResize)) {
        bool yes = false, close = false;
        switch (W.confirm) {
            case kBuild:
                ImGui::TextWrapped("Replace every height of the target terrain with the map? The terrain keeps the "
                                   "result in its own history "
                                   "(Console: terrain.undo), not on Ctrl+Z.");
                break;
            case kDiscardOpen:
                ImGui::TextWrapped("The open map has unsaved strokes. Discard them and open '%s'?", W.path.c_str());
                break;
            case kGenerate:
                ImGui::TextWrapped("Save the map and replace the target terrain with the whole generated world "
                                   "(terrain.from_map)? Ctrl+Z "
                                   "removes the entities it makes; the heights come back with terrain.undo (Console).");
                break;
            default: close = true; break;
        }
        if (ImGui::Button("Yes")) yes = close = true;
        at_track("wm:confirm:yes");
        ImGui::SameLine();
        if (ImGui::Button("Cancel")) close = true;
        at_track("wm:confirm:cancel");
        if (yes) {
            if (W.confirm == kBuild) {
                worldmap_build();
            } else if (W.confirm == kDiscardOpen) {
                worldmap_open(W.path);
            } else if (W.confirm == kGenerate && worldmap_save()) {
                std::string err;
                const Json args = Json::object({{"entity", world().id_of(worldmap_target())}, {"map", W.openPath}});
                edit_command("worldmap:generate", "terrain.from_map", args, &err, true);
                if (!err.empty()) {
                    W.error = "terrain.from_map: " + err;
                } else {
                    W.note = "terrain.from_map ran. Press Build to paint on the terrain again.";
                    W.built = false;
                    if (W.job) W.job->cancel();
                }
            }
        }
        if (close) {
            W.confirm = kNone;
            ImGui::CloseCurrentPopup();
        }
        ImGui::EndPopup();
    }
    ImGui::End();
}

}  // namespace fa::editor
