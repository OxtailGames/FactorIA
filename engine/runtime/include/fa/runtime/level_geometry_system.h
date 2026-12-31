// The live meshes of LevelGeometry (fa/scene/components.h, fa/scene/level_build.h, docs/modeling/MODELING_LEVELS.md): the runtime system.
//
// update_level_geometry() keeps, for every enabled LevelGeometry of a world, one derived child entity per column of the level
// (streamedProxy: never saved, never listed, never picked) under the entity of the component, with a MeshRenderer on a procedural mesh
// that level_build_cell made. The columns are in the space of the document, so moving the entity moves the whole level. With
// `collision` = mesh the column entity also has a static RigidBody3D and a Collider3D of shape mesh over the SAME mesh id (the physics
// shape is cached under id and version, so one mesh serves the picture and the floor); with `occluders` it has a child entity with an
// Occluder over a second mesh that holds only the large flat faces of the column.
//
// It runs in play and in the editor, every frame and at the start of every fixed step, and does nothing but compare numbers when nothing
// changed. The document is read again when `document` names another file, when the entity's revision (World::entity_revision) changed
// and `collision`, `occluders`, `baked` or the file's size or time differ from what was built, and every kLevelFilePollEvery calls when
// the file's size or time changed (counted, not timed: a result never depends on the speed of
// the machine). A read that gives the same document as the last one changes nothing; one that differs lists the columns
// level_dirty_cells says it touches, and only those are built again, kLevelCellsPerUpdate columns per fixed step (LevelGeometryCache::
// cellBudget, counted: the same level takes the same number of steps on every machine). The first build of a level (and the build
// after a new cellSize or `materials` table, which replaces every column at once) takes kLevelFirstBuildPerUpdate columns per call, so a
// level of up to that many columns appears whole, and the colliders of a bigger one appear together with its last column.
//
// BAKED. With `baked` set (LevelGeometry.baked, docs/modeling/MODELING_LEVELS.md, "Baking a level") the manifest in that folder is
// compared with the document (level_bake_check, file sizes only): while it is fresh each column's MeshRenderer draws the baked .glb, and
// the live mesh is built only for what needs it, the static collider (`collision` = mesh) and the occluder, so a level with neither draws
// from the files alone and builds nothing. A stale or missing bake falls back to the live build with ONE warning (State::bakeWarning,
// logged once per text). The bake is looked at again when the document, the manifest or `baked` changes.
//
// WHEN IT BUILDS. The backlog is built kLevelCellsPerUpdate columns per FIXED STEP (update_level_geometry with spendBudget true), so the
// number of steps a big edit takes does not depend on how many frames are drawn in between; the calls that settle a frame's visuals pass
// false, except in the editor's edit view (paused), where nothing steps and they spend it. The entity's own revision (a drag of the
// level in the editor) reads the file again only when the document's path, `collision`, `occluders`, `baked` or the files' size and
// time differ from what was built.
//
// A rebuild of a column is one level_build_cell and one MeshStore::update of the SAME mesh id (its `version` grows; the renderer
// re-uploads and the physics rebuilds the shape); a column whose new mesh is the one it has is not touched, so the mesh ids and
// versions of the columns an edit did not change stay as they are. A column that cannot be built (a brush the kernel refuses, a
// boolean that fails, the scene's mesh budget) keeps its last good mesh, records the teaching error in State::error (and logs it once),
// and is tried again at the next edit. A document that cannot be read or is not valid keeps the whole level as it was. A column an edit
// emptied loses its entity; so does every column of a level that was disabled, whose component was removed or whose entity was
// destroyed; the meshes are released once the entities are really gone (the destroy is deferred to the flush).
//
// The system keeps its state here, not in LevelGeometry::runtime (fa/scene/level_runtime.h): like SplineMesh, it belongs to the engine
// that runs it and is forgotten with the scene (Engine::finish_scene_load).
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/types.h"
#include "fa/scene/level_bake.h"
#include "fa/scene/level_build.h"
#include "fa/scene/level_doc.h"
#include "fa/scene/world.h"

namespace fa {

// The columns one fixed step's call of update_level_geometry builds, once the level has been built the first time.
inline constexpr int kLevelCellsPerUpdate = 16;
// The columns one call builds while a level is built for the first time (a few hundred columns is a whole level; the limit is a safety
// net against a document of thousands of columns freezing one frame).
inline constexpr int kLevelFirstBuildPerUpdate = 256;
// Calls between two looks at the document's size and time (about twice a second at 60 fps).
inline constexpr int kLevelFilePollEvery = 30;

class LevelGeometryCache {
public:
    // One built column.
    struct Cell {
        LevelCellCoord coord;
        Entity entity = kNullEntity;          // the child with the MeshRenderer (and the static body)
        Entity occluderEntity = kNullEntity;  // its child with the Occluder
        std::string
            meshId;  // the live mesh ("mesh:N" in the world's MeshStore): drawn unless `picture` is set, always collided; "" = not built
        std::string occluderMeshId;                      // the large flat faces; "" = none
        std::string picture;                             // the baked .glb the MeshRenderer draws ("" = it draws meshId)
        std::uint64_t renderHash = 0, occluderHash = 0;  // of the meshes as built: an identical rebuild is not written
        int rebuilds = 0;                                // times the render mesh was written (created or updated)
        std::size_t vertices = 0, triangles = 0;
    };
    // What the cache keeps for one LevelGeometry.
    struct State {
        Entity owner = kNullEntity;
        std::string document;  // the path the level below was read from
        std::string stamp;     // its size and time when it was read (and the bake manifest's, when `baked` is set)
        std::uint64_t ownerRevision = 0, lastPoll = 0;
        bool hasDoc = false;
        LevelDoc doc;                         // the last good document
        std::vector<LevelCell> cells;         // level_cells_of(doc)
        std::vector<Cell> built;              // sorted row by row
        std::vector<LevelCellCoord> pending;  // columns to build, sorted row by row
        std::vector<LevelCellCoord> failed;   // columns whose last build failed: tried again at the next edit
        bool builtOnce = false;               // the first build of the level is done (from then on the budget counts)
        int builtCollision = -1;              // what the columns were built with (a change rebuilds them all)
        bool builtOccluders = false;
        std::string builtBaked;  // LevelGeometry.baked the columns were built with
        std::string bakeSig;     // "live", or "fresh:<hash of the baked document>": what the columns draw from
        bool bakeFresh = false;  // the columns draw the baked files
        LevelBakeManifest bake;  // the manifest while bakeFresh
        std::string appliedKey;  // what the entities were last set to (collision, occluders, shadows)
        // What a test or a tool can read:
        std::string error;        // why the last read or build failed ("" = it did not)
        std::string bakeWarning;  // why `baked` is not used ("" = it is, or it is not set); logged once per text
        int reloads = 0;          // documents read that differed from the last one
        int cellBuilds = 0;       // times level_build_cell ran
        std::size_t pendingCells() const { return pending.size(); }
    };

    // Some level still has columns to build: the next call may change what is drawn.
    bool building() const {
        for (const State& s : states_)
            if (!s.pending.empty()) return true;
        return false;
    }
    const State* find(Entity owner) const;
    // Column (x, z) of the level `owner` has; null while it is not built.
    const Cell* find_cell(Entity owner, std::int32_t x, std::int32_t z) const;
    // How many times update_level_geometry has looked at the world (0 in a player without Mesh3D, which never calls it).
    std::uint64_t calls() const { return calls_; }
    std::size_t total_cell_builds() const;
    int cellBudget = kLevelCellsPerUpdate;
    int firstBuildBudget = kLevelFirstBuildPerUpdate;  // columns per call for the first build of a level
    // Forgets everything (a world that was cleared released its entities and meshes itself).
    void clear();

private:
    friend struct LevelGeometrySystem;
    friend class EngineSnapshot;  // fa/runtime/snapshot.h
    friend void update_level_geometry(World& world, LevelGeometryCache& cache, bool spendBudget);
    std::vector<State> states_;
    // Meshes whose entities were destroyed: released once every entity that used them is gone.
    struct Grave {
        std::vector<Entity> entities;
        std::vector<std::string> meshes;
    };
    std::vector<Grave> graves_;
    std::uint64_t calls_ = 0;
};

// One look at every LevelGeometry of `world`. `spendBudget` false builds nothing of a backlog (the first build of a level takes
// kLevelFirstBuildPerUpdate columns per call whatever it says); the fixed step passes true.
void update_level_geometry(World& world, LevelGeometryCache& cache, bool spendBudget = true);

}  // namespace fa
