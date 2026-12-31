// The work behind the World Map section of the Inspector (world_map_section.cpp draws it; docs/BIG_WORLDS_WORLDMAP.md "The
// World Map section"): paint the elevation, the rainfall and a hand-sculpt layer of a `*.worldmap.json` with a brush, on a
// canvas of the map or on the 3D terrain in the viewport, and watch the terrain follow (a stroke rebuilds only the tiles
// it touched). The data is world_map_model.h (the painted grids, the strokes, the history, the files), the workers are
// world_map_job.h (the terrain rebuild, the whole-map overlays) and world_map_tiles.h (the pictures of the canvas); this
// file is the glue to the editor. Nothing here blocks the UI thread: a stroke only stamps the brush on the model and hands
// the changed rectangle to the workers, and every frame `worldmap_update` takes what they finished.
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
#include "inspector_model.h"
#include "tool_sections.h"

namespace fa::editor {

using toolui::operator""_k;

namespace {

constexpr double kSendInterval =
    0.25;  // seconds between two terrain rebuilds while the mouse is down (each copies the painted map)
constexpr int kPiecesPerFrame = 4;  // stamps batches a frame applies (each up to kPiecePoints points)
constexpr std::size_t kPiecePoints = 128;
constexpr int kOverlayResolution = 129;  // the whole-map passes run at this size

WorldRect unite(WorldRect a, WorldRect b) {
    if (a.empty()) return b;
    if (b.empty()) return a;
    const int x0 = std::min(a.x, b.x), y0 = std::min(a.y, b.y);
    const int x1 = std::max(a.x + a.w, b.x + b.w), y1 = std::max(a.y + a.h, b.y + b.h);
    return WorldRect{x0, y0, x1 - x0, y1 - y0};
}

std::string error_text(const Error& e) { return e.hint.empty() ? e.message : e.message + " " + e.hint; }

int layer_index(MapLayer l) { return int(l); }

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
    W.overlayCopy.reset();
    W.built = false;
    W.openPath.clear();
    W.undoSerials.clear();
    W.redoSerials.clear();
    W.worker.reset();  // joins its thread
    W.tiles.reset();   // drops its textures: the frame being built may still draw them
    W.pyramid = MapPyramid{};
    W.rainWidth = W.rainHeight = 0;
    W.unseenSince = -1.0;
    W.paintFreed = W.loading = false;
    W.hasHover = W.hover3d = false;
    W.buildRunning = false;
    W.paint3d = false;
    ++W.drawRevision;
    W.lastRebuildMs = -1.0;
    W.rebuildStart = -1.0;
    W.tilesApplied = 0;
}

bool Editor::worldmap_open(
    std::string path) {  // by value: callers pass W.openPath / W.path, which closing the map clears
    WorldMapUi& W = worldMap_;
    if (!engine_) return false;
    W.error = {};
    W.note = {};
    int samples = 257;
    const Entity e = worldmap_target();
    if (!e.is_null()) {
        std::string problem;
        const std::shared_ptr<TerrainHeights> h = world().terrain().heights(world(), e, &problem);
        if (h && h->valid()) samples = h->samples;
    }
    auto m = WorldMapModel::load(path, samples);
    if (!m) {
        W.error =
            toolui::Text("editor.world_map.say.pathFailed"_k, Json{{"path", path}, {"why", error_text(m.error())}});
        return false;
    }
    worldmap_close_map();
    W.model = std::make_unique<WorldMapModel>(std::move(*m));
    W.job = std::make_unique<WorldMapJob>();
    W.job->set_copy_pixels(W.copyPixels);
    W.overlayJob = std::make_unique<WorldMapOverlayJob>();
    W.openPath = path;
    W.path = path;
    W.worker = std::make_unique<MapTileWorker>();
    W.tiles = std::make_unique<MapTileCache>([this](std::uint32_t image, std::uint32_t view) {
        retiredTextures_.push_back({uiFrame_, image, view});  // this frame may still draw it
        if (shell_) shell_->ui().invalidate();                // and no later one does: its picture is made again
    });
    W.view = toolui::CanvasView{};
    W.fitted = true;
    worldmap_send_whole();
    worldmap_send_look();
    W.overlaysStale = true;
    W.brush.radius = std::clamp(W.brush.radius, kBrushMinRadius, std::max(kBrushMinRadius, 0.5f * W.model->size()));
    W.note = toolui::Text("editor.world_map.say.opened"_k, Json{{"path", path},
                                                                {"width", W.model->elevation().w},
                                                                {"height", W.model->elevation().h},
                                                                {"size", std::format("{}", W.model->size())}});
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
        W.error = toolui::Text("editor.world_map.say.saveFailed"_k, Json{{"why", error_text(r.error())}});
        notify(W.error, 2);
        return false;
    }
    W.error = {};
    W.note = written.empty() ? toolui::Text("editor.world_map.say.nothingToSave"_k)
                             : toolui::Text("editor.world_map.say.savedFiles"_k, Json{{"count", written.size()}});
    if (!written.empty()) project_files_changed();
    return true;
}

void Editor::worldmap_request_overlays() {
    WorldMapUi& W = worldMap_;
    W.overlaysStale = true;
    W.overlayCopy.reset();  // of the pixels as they were
    if (!W.model || !W.overlayJob) return;
    if (!(W.showBiomes || W.showRivers || W.showLakes)) return;  // the passes only run for what is shown
    if (W.stroke.active()) return;                               // asked again when the stroke ends
    auto q = std::make_unique<WorldMapOverlayRequest>();
    // The pictures are copied by worldmap_copy_maps: here only their sizes and room.
    const auto room = [](WorldGrid& to, const WorldGrid& from) {
        to.w = from.w;
        to.h = from.h;
        to.cellSize = from.cellSize;
        to.v.reserve(from.v.size());
    };
    room(q->elevation, W.model->elevation());
    room(q->rainfall, W.model->rainfall());
    q->sculptMetres = W.model->sculpt_metres_grid(kOverlayResolution);
    q->params = W.model->params();
    q->rules = W.model->rules();
    q->resolution = kOverlayResolution;
    W.overlayCopy = std::move(q);
    W.overlaysAsked = true;
    W.overlaysStale = false;
}

// What the workers need of the painted maps, at most kWorldMapCopyPixels a frame: the terrain first, then the overlays.
void Editor::worldmap_copy_maps() {
    WorldMapUi& W = worldMap_;
    if (!W.model) return;
    if (W.job && W.job->feeding()) {
        W.job->feed(W.model->elevation());
    } else if (W.overlayCopy && !W.stroke.active()) {
        std::size_t room = W.copyPixels;
        const auto copy = [&room](std::vector<float>& to, const std::vector<float>& from) {
            const std::size_t n = std::min(room, from.size() - std::min(from.size(), to.size()));
            const auto at = from.begin() + static_cast<std::ptrdiff_t>(to.size());
            to.insert(to.end(), at, at + static_cast<std::ptrdiff_t>(n));
            room -= n;
            return to.size() >= from.size();
        };
        const bool elevation = copy(W.overlayCopy->elevation.v, W.model->elevation().v);
        if (copy(W.overlayCopy->rainfall.v, W.model->rainfall().v) && elevation) {
            W.overlayJob->request(std::move(*W.overlayCopy));
            W.overlayCopy.reset();
        }
    }
}

bool Editor::worldmap_build() {
    WorldMapUi& W = worldMap_;
    if (!engine_ || !W.model) return false;
    const Entity e = worldmap_target();
    if (e.is_null()) {
        W.error = toolui::Text("editor.world_map.say.pickTarget"_k);
        return false;
    }
    std::string problem;
    const std::shared_ptr<TerrainHeights> h = world().terrain().heights(world(), e, &problem);
    const Terrain3D* tc = world().get<Terrain3D>(e);
    if (!h || !h->valid() || !tc) {
        W.error = problem.empty() ? toolui::Text("editor.world_map.say.noHeightmap"_k)
                                  : toolui::Text("editor.world_map.say.heightsUnusable"_k, Json{{"why", problem}});
        return false;
    }
    if (h->samples !=
        W.model->terrain_samples()) {  // the sculpt layer is made for one resolution: load the map again for this one
        if (W.model->unsaved()) {
            W.error = toolui::Text("editor.world_map.say.otherResolution"_k,
                                   Json{{"opened", W.model->terrain_samples()}, {"target", h->samples}});
            return false;
        }
        if (!worldmap_open(W.openPath)) return false;
    }
    W.built = false;
    const auto cfg = W.job->configure(W.model->params(), h->samples, HeightMapping{tc->heightOffset, tc->heightScale});
    if (!cfg) {
        W.error = toolui::Text("editor.world_map.say.buildFailed"_k, Json{{"why", error_text(cfg.error())}});
        return false;
    }
    W.job->begin_stroke();
    const auto r = W.job->rebuild_all(W.model->elevation());
    if (!r) {
        W.error = toolui::Text("editor.world_map.say.buildFailed"_k, Json{{"why", error_text(r.error())}});
        return false;
    }
    W.built = true;
    W.builtHeightsId = h->id;
    W.builtSamples = h->samples;
    W.builtOffset = tc->heightOffset;
    W.builtScale = tc->heightScale;
    W.builtSize = tc->size;
    W.rebuildStart = time_;
    W.error = {};
    W.note = toolui::Text("editor.world_map.say.building"_k);
    W.buildRunning = true;
    worldmap_arm(true);  // the brush goes to the viewport too
    return true;
}

bool Editor::worldmap_building() const { return worldMap_.buildRunning && worldMap_.built && worldMap_.job; }

void Editor::worldmap_cancel_build() {
    WorldMapUi& W = worldMap_;
    if (!worldmap_building()) return;
    worldmap_arm(false);
    W.job->cancel();  // a build of the whole map is applied in one piece, so none of it was
    W.built = W.buildRunning = false;
    W.rebuildStart = -1.0;
    W.unsent = WorldRect{};
    W.note = toolui::Text("editor.world_map.say.buildCancelled"_k);
}

// "Paint in the viewport": one tool of the viewport at a time, so what else had it gives it up.
void Editor::worldmap_arm(bool on) {
    WorldMapUi& W = worldMap_;
    if (!on) {
        if (W.stroke.active() && W.strokeFrom3d) worldmap_stroke_end();
        W.paint3d = false;
        return;
    }
    for (const ToolKind kind : kToolKindList)
        if (tool_armed(kind)) disarm_tool(kind);
    if (voxel_.toolMode != VoxelToolMode::Off) {
        voxel_tool_cancel();
        voxel_.toolMode = VoxelToolMode::Off;
    }
    level_.toolMode = LevelToolMode::Off;
    W.paint3d = true;
    W.armedFor = selection_peek().primary();
    W.otherTools = other_viewport_tools() & ~4u;
}

// ------------------------------------------------------------------------------------------------------------------ strokes --
void Editor::worldmap_stroke_begin(Vec2 at, bool from3d) {
    WorldMapUi& W = worldMap_;
    if (!W.model || W.stroke.active() || play_ != PlayState::Edit) return;
    const int li = layer_index(W.layer);
    W.strokeBrush = MapBrush{W.layer, W.tool, W.brush, W.amount[std::size_t(li)], W.value[std::size_t(li)]};
    brush_clamp(W.strokeBrush.brush, std::max(kBrushMinRadius, 0.5f * W.model->size()));
    W.model->begin_stroke(W.layer);
    if (W.overlayCopy) {  // half copied: asked for again when the stroke ends
        W.overlayCopy.reset();
        W.overlaysStale = true;
    }
    if (W.job) W.job->begin_stroke();
    W.stroke.begin(at, W.strokeBrush.brush.radius);
    W.strokeFrom3d = from3d;
    W.strokeChanged = false;
    W.unsent = WorldRect{};
    W.error = {};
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
        worldmap_send_paint(W.strokeBrush.layer, rect);
        if (W.strokeBrush.layer == MapLayer::Elevation) {
            W.unsent = unite(W.unsent, rect);
        } else if (W.strokeBrush.layer == MapLayer::Sculpt && heights && W.job) {
            const auto r = W.job->apply_sculpt(*heights, *W.model, rect);
            if (!r)
                W.error = toolui::Text("editor.world_map.say.sculptFailed"_k, Json{{"why", error_text(r.error())}});
            else if (*r > 0) {
                mark_dirty();
                world().bump_revision(worldmap_target());
            }
        }
    }
    // The terrain follows while the mouse is down, but only when the last rebuild is done and at most every kSendInterval: every
    // call copies the painted map (64 MB at 4096 x 4096) and obsoletes the tiles still in flight, and the rectangles it has not
    // given yet wait (they are united) for a later frame. The stroke's end sends what is left, without waiting.
    const double now = time_;
    if (W.built && W.job && !W.unsent.empty() && W.job->pending_tiles() == 0 && now - W.lastSend >= kSendInterval) {
        const auto r = W.job->rebuild_region(W.model->elevation(), W.unsent);
        if (!r)
            W.error = toolui::Text("editor.world_map.say.rebuildFailed"_k, Json{{"why", error_text(r.error())}});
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
        if (!r) W.error = toolui::Text("editor.world_map.say.rebuildFailed"_k, Json{{"why", error_text(r.error())}});
        W.rebuildStart = time_;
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
    ++W.drawRevision;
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
    if (!rect.empty()) worldmap_send_paint(layer, rect);
    ++W.drawRevision;
    W.unsent = WorldRect{};
    if (rect.empty() || !W.job || !W.built) return;
    W.job->begin_stroke();
    if (layer == MapLayer::Elevation) {
        const auto r = W.job->rebuild_region(W.model->elevation(), rect);
        if (!r) W.error = toolui::Text("editor.world_map.say.rebuildFailed"_k, Json{{"why", error_text(r.error())}});
        W.rebuildStart = time_;
    } else if (layer == MapLayer::Sculpt) {
        const Entity e = worldmap_target();
        const std::shared_ptr<TerrainHeights> h = e.is_null() ? nullptr : world().terrain().find(e);
        if (h) (void)W.job->apply_sculpt(*h, *W.model, rect);
    }
}

// What an undo or a redo of the model changed, given to the terrain: a rebuild of the painted pixels, or the sculpt rewritten.
void Editor::worldmap_apply_change(const MapChange& c) {
    WorldMapUi& W = worldMap_;
    worldmap_send_paint(c.layer, c.rect);
    ++W.drawRevision;
    if (c.layer != MapLayer::Rainfall && W.built && W.job) {
        W.job->begin_stroke();  // the change is one TerrainStep of its own
        if (c.layer == MapLayer::Elevation) {
            const auto r = W.job->rebuild_region(W.model->elevation(), c.rect);
            if (!r)
                W.error = toolui::Text("editor.world_map.say.rebuildFailed"_k, Json{{"why", error_text(r.error())}});
            W.rebuildStart = time_;
        } else {
            const Entity e = worldmap_target();
            const std::shared_ptr<TerrainHeights> h = e.is_null() ? nullptr : world().terrain().find(e);
            if (h) {
                const auto r = W.job->apply_sculpt(*h, *W.model, c.rect);
                if (!r)
                    W.error = toolui::Text("editor.world_map.say.sculptFailed"_k, Json{{"why", error_text(r.error())}});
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
        notify(toolui::Text("editor.world_map.say.thatWorldMapStrokeCannot"_k,
                            Json{{"forward", std::string(forward ? "redone" : "undone")}}),
               1);
        return;
    }
    const std::optional<MapChange> change = forward ? W.model->redo() : W.model->undo();
    from.pop_back();
    if (!change) {
        notify(toolui::Text("editor.world_map.say.theWorldMapHasNo"_k,
                            Json{{"forward", std::string(forward ? "redo" : "undo")}}),
               1);
        return;
    }
    to.push_back(serial);
    (forward ? undo_ : redo_).push_back(entry);
    worldmap_apply_change(*change);
}

// ------------------------------------------------------------------------------------------------------------------- canvas --
bool Editor::worldmap_canvas_press(Vec2 at) {
    WorldMapUi& W = worldMap_;
    if (!W.model || play_ != PlayState::Edit || W.stroke.active()) return false;
    const float size = W.model->size();
    if (at.x < 0.0f || at.y < 0.0f || at.x > size || at.y > size) return false;
    worldmap_stroke_begin(at, false);
    worldmap_stroke_flush();
    return W.stroke.active();
}

void Editor::worldmap_canvas_drag(Vec2 at, bool ended, bool cancelled) {
    WorldMapUi& W = worldMap_;
    if (!W.stroke.active() || W.strokeFrom3d) return;  // Escape took it back and the button is still down
    if (cancelled) {
        worldmap_stroke_cancel();
        return;
    }
    W.hover = at;
    W.hasHover = true;
    W.hover3d = false;
    W.stroke.add(at);
    worldmap_stroke_flush();
    if (ended || (W.stroke.full() && W.stroke.pending() == 0)) worldmap_stroke_end();
}

bool Editor::worldmap_canvas_key(const toolui::FieldInput& in) {
    WorldMapUi& W = worldMap_;
    if (in.kind != toolui::FieldInput::Kind::Key || !W.model) return false;
    if (in.key == toolui::UiKey::Escape) {
        if (!W.stroke.active() || W.strokeFrom3d) return false;
        worldmap_stroke_cancel();
        return true;
    }
    if (in.key != toolui::UiKey::LeftBracket && in.key != toolui::UiKey::RightBracket) return false;
    const int step = in.key == toolui::UiKey::RightBracket ? 1 : -1;
    if ((in.modifiers & toolui::mods::kShift) != 0)
        brush_step_strength(W.brush, step);
    else
        brush_step_radius(W.brush, step, std::max(kBrushMinRadius, 0.5f * W.model->size()));
    ++W.drawRevision;
    return true;
}

// ------------------------------------------------------------------------------------------------------------------- update --
// Every frame, whether the section is shown or not: what ends with it, and what the workers finished.
void Editor::worldmap_update() {
    WorldMapUi& W = worldMap_;
    if (!engine_) return;
    if (W.paint3d) {
        const bool escape = sceneInput_.pressed(toolui::UiKey::Escape) && !typing() && !popup_open();
        const std::uint32_t others = other_viewport_tools() & ~4u;
        const bool taken = (others & ~W.otherTools) != 0;
        W.otherTools = others;
        const Selection& selection = selection_peek();
        // Closing the Inspector gives the tool up, as with the tools of its other sections. An Escape during a stroke
        // only takes the stroke back.
        if (play_ != PlayState::Edit || !showInspector_ || taken || selection.size() > 1 ||
            selection.primary() != W.armedFor || (escape && !W.stroke.active() && !W.strokeSeen))
            worldmap_arm(false);
    }
    W.strokeSeen = W.stroke.active();
    if (!W.model) return;
    const bool inSight = worldmap_in_sight();
    if (W.stroke.active()) {
        if (play_ != PlayState::Edit || (!W.strokeFrom3d && !inSight)) {
            worldmap_stroke_end();
        } else if (!W.strokeFrom3d) {
            worldmap_stroke_flush();  // held still: what is painted goes to the terrain when the last rebuild is done
            if (!W.unsent.empty()) wake_in(kSendInterval, "inspector");
        }
    }
    if (!inSight) W.confirm = WorldMapAsk::None;
    if (W.worker && W.tiles) {
        const std::uint64_t before = W.tiles->revision();
        W.tiles->retire();
        for (const MapTileImage& image : W.worker->take()) W.tiles->put(image, W.draws);
        if (W.tiles->revision() != before) ++W.drawRevision;
        // The worker's copy of the maps (2 bytes a pixel) is given up when the picture has not been seen for a while.
        if (inSight) {
            W.unseenSince = -1.0;
            if (W.paintFreed || W.loading) worldmap_load_paint();
            if (W.loading) wake_in(0.0, "inspector");
        } else if (!W.paintFreed && !W.stroke.active()) {
            if (W.unseenSince < 0.0) W.unseenSince = time_;
            const double left = W.unseenSince + kWorldMapPaintKept - time_;
            if (left > 0.0) {
                wake_in(left, "world map paint");
            } else {
                W.worker->release();
                W.paintFreed = true;
                W.loading = false;
            }
        }
    }
    if (W.overlayJob && W.overlaysAsked) {
        std::string err;
        std::shared_ptr<const WorldMapOverlays> o = W.overlayJob->take(&err);
        if (o) {
            W.overlays = std::move(o);
            worldmap_send_look();
            if (!W.overlayJob->busy() && !W.overlayCopy) W.overlaysAsked = false;
        } else if (!err.empty() && err.find("cancelled") == std::string::npos) {
            W.error = toolui::Text("editor.world_map.say.overlaysFailed"_k, Json{{"why", err}});
            W.overlaysAsked = false;
        }
    }
    if (W.overlaysStale && !W.stroke.active()) worldmap_request_overlays();
    worldmap_copy_maps();
    if ((W.job && W.job->feeding()) || (W.overlayCopy && !W.stroke.active())) wake_in(0.0, "world map copy");
    worldmap_follow_terrain();
    if (!inSight || !shell_) return;
    const std::size_t shown = worldmap_shown();
    if (shown != W.shown) {
        W.shown = shown;
        shell_->ui().invalidate();
        wake_in(0.0, "inspector");
    }
}

bool Editor::worldmap_in_sight() {
    if (!shell_ || !showInspector_ || !worldMap_.sectionOpen || !shell_->shown("inspector")) return false;
    if (selection_.size() == 0) return level_selected();
    const Entity e = selected();
    return selection_.size() == 1 && !e.is_null() && world().has<Terrain3D>(e);
}

// What the section says: another value builds it again (the canvas makes its picture again when drawRevision moves).
std::size_t Editor::worldmap_shown() {
    const WorldMapUi& W = worldMap_;
    std::size_t shown = 0;
    const auto mix = [&shown](std::size_t v) { shown ^= v + 0x9E3779B9u + (shown << 6) + (shown >> 2); };
    mix(static_cast<std::size_t>(world().revision()));
    mix(static_cast<std::size_t>(sceneEdits_));
    mix(undo_depth());
    mix(redo_depth());
    mix(static_cast<std::size_t>(files_revision()));
    mix(static_cast<std::size_t>(selection_.revision()));
    mix(static_cast<std::size_t>(play_));
    mix(static_cast<std::size_t>(W.drawRevision));
    mix(static_cast<std::size_t>((W.paint3d ? 1 : 0) | (W.built ? 2 : 0) | (W.model->unsaved() ? 4 : 0)));
    mix(static_cast<std::size_t>(W.job ? W.job->pending_tiles() : 0));
    mix(W.undoSerials.size());
    mix(std::hash<std::string_view>{}(W.note.value()));
    mix(std::hash<const void*>{}(&W.note.extra()));  // the address: a dump would allocate every frame
    mix(std::hash<std::string_view>{}(W.error.value()));
    mix(std::hash<const void*>{}(&W.error.extra()));
    if (worldmap_building()) mix(static_cast<std::size_t>(W.job->progress() * 100.0f));
    return shown;
}

// The terrain follows the painted map: the tiles the job finished go into the heights.
void Editor::worldmap_follow_terrain() {
    WorldMapUi& W = worldMap_;
    if (!W.built || !W.job) return;
    const Entity e = worldmap_target();
    const std::shared_ptr<TerrainHeights> h = e.is_null() ? nullptr : world().terrain().find(e);
    const Terrain3D* tc = e.is_null() ? nullptr : world().get<Terrain3D>(e);
    // another terrain, the terrain was loaded again, or its range or size changed (Ctrl+Z of Fit, the Inspector): the job was
    // configured with the old mapping
    if (!h || !tc || h->id != W.builtHeightsId || h->samples != W.builtSamples || tc->heightOffset != W.builtOffset ||
        tc->heightScale != W.builtScale || tc->size.x != W.builtSize.x || tc->size.y != W.builtSize.y) {
        W.built = W.buildRunning = false;
        W.job->cancel();
        W.note = toolui::Text("editor.world_map.say.terrainChanged"_k);
        return;
    }
    const WorldMapPoll poll = W.job->poll(*h, *W.model);
    if (poll.tilesApplied > 0) {
        W.tilesApplied += poll.tilesApplied;
        world().bump_revision(e);
        mark_dirty();
    }
    if (!poll.error.empty()) W.error = toolui::Text("editor.world_map.say.terrainFailed"_k, Json{{"why", poll.error}});
    if (W.buildRunning && W.job->pending_tiles() == 0 && !W.job->busy()) W.buildRunning = false;
    if (W.rebuildStart >= 0.0 && W.job->pending_tiles() == 0 && !W.job->busy() && !W.stroke.active()) {
        W.lastRebuildMs = std::round((time_ - W.rebuildStart) * 1000.0);
        W.rebuildStart = -1.0;
        if (W.note.value() == "editor.world_map.say.building") W.note = toolui::Text("editor.world_map.say.built"_k);
    }
}

// ----------------------------------------------------------------------------------------------------------------- viewport --
bool Editor::worldmap_tool_active() {
    const WorldMapUi& W = worldMap_;
    if (!showInspector_ || !W.paint3d || !W.model || !W.built || !engine_ || play_ != PlayState::Edit) return false;
    return !worldmap_target().is_null();
}

bool Editor::worldmap_tool_frame(Renderer& r, Vec2 imgMin, Vec2 size, bool hovered) {
    WorldMapUi& W = worldMap_;
    if (!engine_ || !W.model || r.target_width() <= 0) return false;
    const Entity e = worldmap_target();
    if (e.is_null()) return false;
    const bool mine = W.stroke.active() && W.strokeFrom3d;
    if (vpHovered_ || vpFocused_) {
        if (!typing()) {
            auto steps = [&](toolui::UiKey k) { return sceneInput_.pressed(k, true) ? 1 : 0; };
            const int up = steps(toolui::UiKey::RightBracket), down = steps(toolui::UiKey::LeftBracket);
            if (up || down) {
                if (sceneInput_.shift)
                    brush_step_strength(W.brush, up - down);
                else
                    brush_step_radius(W.brush, up - down, std::max(kBrushMinRadius, 0.5f * W.model->size()));
            }
        }
    }
    if (mine && (sceneInput_.abandoned ||
                 ((vpHovered_ || vpFocused_) && !typing() && sceneInput_.pressed(toolui::UiKey::Escape)))) {
        worldmap_stroke_cancel();
        return true;
    }
    const ViewMap map{&r, imgMin, size};
    Vec3 hit{};
    const bool over = hovered || mine;
    const bool has = over && terrain_under_mouse(world(), e, map, sceneInput_.mouse, hit);
    if (has || W.hover3d) {  // over the canvas the hover is the canvas's
        W.hasHover = has;
        W.hover3d = has;
    }
    if (has) {
        W.hoverWorld = hit;
        W.hover = ground_to_map(world(), e, hit, W.model->size());
    }
    if (mine) {
        if (!sceneInput_.down[0]) {
            worldmap_stroke_end();
            return true;
        }
        if (has) W.stroke.add(W.hover);
        worldmap_stroke_flush();
        if (W.stroke.full() && W.stroke.pending() == 0) worldmap_stroke_end();
        return true;
    }
    if (W.stroke.active()) return false;  // the 2D view has the brush
    if (hovered && has && sceneInput_.clicked[0]) {
        worldmap_stroke_begin(W.hover, true);
        worldmap_stroke_flush();
        return true;
    }
    return false;
}

void Editor::worldmap_tool_draw(SceneOverlay& dl, Renderer& r, Vec2 imgMin, Vec2 size) {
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
    Color col = Color::rgba8(255, 210, 70, 255);
    if (W.layer == MapLayer::Rainfall) col = Color::rgba8(90, 170, 255, 255);
    if (W.layer == MapLayer::Sculpt) col = Color::rgba8(255, 140, 70, 255);
    const std::vector<Vec2> pts = brush_ring(Vec2{W.hoverWorld.x, W.hoverWorld.z}, radius, 64);
    std::vector<Vec2> screen;
    screen.reserve(pts.size());
    for (const Vec2& p : pts) {
        float y = W.hoverWorld.y;
        (void)terrain_height_at(world(), e, p.x, p.y, y, true);
        screen.push_back(map.to_screen(Vec3{p.x, y + 0.02f, p.y}));
    }
    dl.polyline(screen, Color::rgba8(0, 0, 0, 160), 3.6f, true);
    dl.polyline(screen, col, 1.6f, true);
    dl.circle_filled(map.to_screen(Vec3{W.hoverWorld.x, W.hoverWorld.y + 0.02f, W.hoverWorld.z}), 2.5f, col);
    W.ringSegments = int(screen.size());
}

}  // namespace fa::editor
