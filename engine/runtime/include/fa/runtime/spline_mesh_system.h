// The live meshes of SplineMesh (fa/scene/spline_mesh.h, docs/modeling/MODELING_SPLINES.md): the runtime system.
//
// update_spline_meshes() keeps, for every enabled SplineMesh of a world, one derived child entity (streamedProxy: never saved, never
// listed, never picked) under the entity of the Spline, with a MeshRenderer on a procedural mesh the kernels of fa/scene/model_spline.h
// made. It runs in play and in the editor, every frame and at the start of every fixed step, and does nothing but compare numbers when
// nothing changed: it rebuilds an entity when World::entity_revision of the SplineMesh's entity or of the Spline's changed AND the data
// (the Spline and the SplineMesh, as JSON) differs from the data of the last build, so moving the entity or touching an unrelated
// component costs no rebuild. Whoever writes a Spline or a SplineMesh through a C++ reference calls World::bump_revision, as for any edit.
//
// A rebuild is one kernel run and one MeshStore::update of the SAME mesh id (its `version` grows; the renderer re-uploads). A build that
// fails (a spline with no length, a piece that cannot be read, too many vertices) keeps the last good mesh and records the teaching error
// in State::error (and logs it once); the next edit tries again, and so does the moment a repeat `piece` that is a "mesh:N" which did not
// exist yet comes to exist (a script that makes its piece after the scene loaded). The same failed data is never run through the kernels
// again every frame.
//
// Colliders (SplineMesh.collider): "mesh" gives the child a static RigidBody3D and a Collider3D of shape mesh over a SECOND store mesh that
// holds only the triangles; "pieces" gives it children, one static body with a convex Collider3D each, over hull meshes of the store. Both
// are refreshed in place by every rebuild (same entities, same mesh ids), so physics keeps its bodies. In the editor's edit view (paused,
// `editView`), where a drag makes a rebuild every frame, the render mesh follows every change but the colliders are rebuilt at most every
// kSplineMeshColliderEvery calls (counted, not timed, so the result does not depend on the speed of the machine: about 5 times a second at
// 60 fps) and as soon as an update finds nothing else changed. In play they are rebuilt with the mesh.
//
// A destroyed Spline entity or SplineMesh component (or enabled = false) removes the child and its colliders; their meshes are released
// once the entities are really gone. A repeat piece that is a file is read again when it changed on disk, at the next rebuild (a change of
// the piece alone does not start one: touch a field). No clock and no rand() decide anything: the same edits give the same meshes.
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/types.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/spline_mesh.h"
#include "fa/scene/world.h"

namespace fa {

inline constexpr int kSplineMeshColliderEvery =
    12;  // edit view: calls between two collider rebuilds while edits keep coming

class SplineMeshCache {
public:
    struct State {
        Entity owner = kNullEntity;   // the entity with the SplineMesh
        Entity spline = kNullEntity;  // the entity with the Spline (the owner itself when SplineMesh.spline is empty)
        Entity child = kNullEntity;   // the derived entity that draws the mesh (and holds the "mesh" collider)
        std::string meshId;           // the drawn mesh: "mesh:N" in the world's MeshStore
        std::string colliderMeshId;   // collider "mesh": the triangles only
        std::vector<Entity> pieceEntities;      // collider "pieces": one child of `child` each
        std::vector<std::string> pieceMeshIds;  // their hulls
        std::uint64_t ownerRevision = 0, splineRevision = 0;
        std::string signature;  // the data of the last build (what a rebuild compares)
        bool failed =
            false;  // the last build failed: it is not tried again until an edit (or waitPiece's mesh appears)
        bool waitPiece = false;  // it failed because the "mesh:N" piece is not in the store yet
        bool colliderDirty = false;
        std::uint64_t lastColliderCall = 0;
        std::string pieceKey;  // repeat: the piece read (path and file time), so an unchanged file is not read again
        MeshData piece;
        // What a test or a tool can read:
        std::string error;  // why the last build failed ("" = it did not)
        int rebuilds = 0;   // render meshes made since the component appeared
        int colliderRebuilds = 0;
        double lastBuildMs =
            0;  // milliseconds the last render rebuild took (the kernel and the store; a measure, never a decision)
        std::size_t vertices = 0, triangles = 0;
    };

    const State* find(Entity owner) const;
    int total_rebuilds() const;
    // Forgets everything (a world that was cleared released its entities and meshes itself).
    void clear();

private:
    friend struct SplineMeshSystem;
    friend void update_spline_meshes(World& world, SplineMeshCache& cache, bool editView);
    std::vector<State> states_;
    // Meshes whose entities were destroyed: released once every entity that used them is gone (the destroy is deferred to the flush).
    struct Grave {
        std::vector<Entity> entities;
        std::vector<std::string> meshes;
    };
    std::vector<Grave> graves_;
    std::uint64_t calls_ = 0;
};

// One look at every SplineMesh of `world`. `editView`: the editor's edit view (colliders are coalesced as the header says).
void update_spline_meshes(World& world, SplineMeshCache& cache, bool editView);

}  // namespace fa
