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
//
// Collider "segments" gives the child one static body per `pieceLength` metres, each with a mesh collider over just the triangles of that
// stretch (at most kSplineMeshMaxSegments; a longer spline gets longer segments). A segment whose triangles did not change in a rebuild is left
// as it is (same mesh id, same version), so editing the end of a long road leaves the bodies of the rest alone.
//
// Junctions (SplineJunction, fa/scene/spline_junction.h): update_spline_meshes() first looks at every SplineJunction. For each one it builds the
// junction surface as one more derived child (under the junction's entity, in its local space) and tells every SplineMesh on a named spline
// to stop short of the junction: the trim is applied to the range of the mesh and to its colliders, and a change of the trim rebuilds the road.
// A junction that cannot be built (a missing spline, a road end too far from the others, a road shorter than its trim) has no surface and
// cuts nothing (the roads run whole), logs the teaching error once, keeps it in SplineJunctionState::error and tries again at the next edit of
// any member.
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

// What the cache keeps for one SplineJunction.
struct SplineJunctionState {
    struct ArmTrim {
        Entity spline = kNullEntity;
        bool atEnd = false;
        double trim = 0.0;  // metres of the spline's curve cut away at that end
    };
    Entity owner = kNullEntity;  // the entity with the SplineJunction
    Entity child = kNullEntity;  // the derived entity that draws the surface
    std::string meshId, colliderMeshId;
    std::string key;  // what the last look found (revisions and matrices of every member): a cheap "did anything move"
    std::vector<ArmTrim> trims;  // empty while the junction is not built
    std::string error;           // why the last build failed ("" = it did not)
    int rebuilds = 0;
    std::size_t vertices = 0, triangles = 0;
};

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
        SplineMeshCollider pieceKind =
            SplineMeshCollider::None;  // what pieceEntities hold now (convex "pieces" or mesh "segments")
        double trimStart = 0.0,
               trimEnd = 0.0;  // metres of the spline's two ends the junctions cut away, as of the last build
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
    const SplineJunctionState* find_junction(Entity owner) const;
    int total_rebuilds() const;
    // How many times update_spline_meshes has looked at the world (0 in a player without Mesh3D, which never calls it).
    std::uint64_t calls() const { return calls_; }
    // Forgets everything (a world that was cleared released its entities and meshes itself).
    void clear();

private:
    friend struct SplineMeshSystem;
    friend struct SplineJunctionSystem;
    friend class EngineSnapshot;  // fa/runtime/snapshot.h
    friend void update_spline_junctions(World& world, SplineMeshCache& cache);
    // The metres the junctions cut from the start and the end of the curve of `spline`.
    void trim_of(Entity spline, double& start, double& end) const;
    std::vector<SplineJunctionState> junctions_;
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

// One look at every SplineJunction of `world` (spline_junction_system.cpp): builds the junction surfaces and fills the trims the roads are
// built with. update_spline_meshes calls it first; it is public so that a test can look at the junctions alone.
void update_spline_junctions(World& world, SplineMeshCache& cache);

// One look at every SplineMesh of `world`. `editView`: the editor's edit view (colliders are coalesced as the header says).
void update_spline_meshes(World& world, SplineMeshCache& cache, bool editView);

}  // namespace fa
