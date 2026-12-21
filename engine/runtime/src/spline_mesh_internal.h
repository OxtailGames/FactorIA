// What the live systems of SplineMesh and SplineJunction share (spline_mesh_system.cpp, spline_junction_system.cpp): the proxy entities and
// the store meshes they keep. Private to engine/runtime.
#pragma once

#include <format>
#include <string>

#include "fa/scene/mesh_store.h"
#include "fa/scene/world.h"

namespace fa::spline_detail {

inline bool alive(const World& world, Entity e) { return !e.is_null() && world.alive(e) && !world.pending_destroy(e); }

// The mesh a kernel made, as the store takes it. Every array is passed every time, so an update never keeps stale uvs or colours of the
// old mesh: only a mesh that HAD colours and has none now needs white ones (the store keeps the old colours and would refuse a count).
inline MeshInput render_input(const MeshData& d, const MeshData* base) {
    MeshInput in;
    in.positions = d.positions;
    in.normals = d.normals;
    in.uvs = d.uvs;
    in.tangents = d.tangents;
    in.colors = d.colors;
    if (in.colors.empty() && base && !base->colors.empty()) in.colors.assign(d.vertex_count() * 4, 1.0f);
    in.indices = d.indices;
    in.hasIndices = true;
    in.submeshes = d.submeshes;
    return in;
}

// The triangles only: what a collider reads.
inline MeshInput collision_input(const MeshData& d) {
    MeshInput in;
    in.positions = d.positions;
    in.indices = d.indices;
    in.hasIndices = true;
    return in;
}

// Creates the mesh `id` names, or updates it in place (same id, the version grows). Returns the error, "" when it worked.
inline std::string put_mesh(World& world, std::string& id, const MeshInput& in) {
    MeshStore& store = world.meshes();
    if (!id.empty() && store.find(id)) {
        auto r = store.update(id, in);
        return r.ok() ? std::string() : r.error().to_string();
    }
    if (store.size() >= kMaxProceduralMeshes)
        return std::format(
            "the scene already has {} procedural meshes, the most it keeps (hint: destroy the ones a script no longer "
            "uses; each SplineMesh needs one, two with a collider \"mesh\", one per piece with \"pieces\" (up to 64) "
            "and one per segment "
            "with \"segments\" (up to 128), each SplineJunction one, two with a collider, and each cell of a "
            "LevelGeometry one or two)",
            store.size());
    auto r = store.create(in);
    if (!r.ok()) return r.error().to_string();
    id = r.value();
    return {};
}

// A derived child: never saved, never listed, never picked.
inline Entity new_proxy_entity(World& world, const char* name, Entity parent) {
    const Entity e = world.create(name);
    world.info(e).streamedProxy = true;
    world.set_parent(e, parent);
    return e;
}

}  // namespace fa::spline_detail
