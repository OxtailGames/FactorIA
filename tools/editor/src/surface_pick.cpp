#include "surface_pick.h"

#include <algorithm>
#include <cmath>

#include "fa/scene/components.h"
#include "fa/scene/mesh_relief.h"
#include "fa/scene/mesh_store.h"

namespace fa::editor {

namespace {

// The slab test of a ray against a box; true when the ray meets it somewhere in front of its origin.
bool ray_meets_box(Vec3 o, Vec3 d, Vec3 lo, Vec3 hi) {
    float t0 = 0.0f, t1 = 1.0e30f;
    const float oo[3] = {o.x, o.y, o.z}, dd[3] = {d.x, d.y, d.z}, l[3] = {lo.x, lo.y, lo.z}, h[3] = {hi.x, hi.y, hi.z};
    for (int i = 0; i < 3; ++i) {
        if (std::fabs(dd[i]) < 1.0e-12f) {
            if (oo[i] < l[i] || oo[i] > h[i]) return false;
        } else {
            float a = (l[i] - oo[i]) / dd[i], b = (h[i] - oo[i]) / dd[i];
            if (a > b) std::swap(a, b);
            t0 = std::max(t0, a);
            t1 = std::min(t1, b);
            if (t0 > t1) return false;
        }
    }
    return true;
}

bool is_level_cell(const World& w, Entity e) {
    const Entity p = w.parent(e);
    return !p.is_null() && w.has<LevelGeometry>(p);
}

}  // namespace

SurfaceScene collect_surface_scene(World& world, Entity root, std::size_t maxItems) {
    SurfaceScene scene;
    const ImportLimits limits = world.import_limits();
    const World& reader = world;  // reading through a const World does not count as a write to the hierarchy cache
    auto add = [&](Entity e) {
        if (scene.truncated || !reader.alive(e) || !reader.active_in_hierarchy(e)) return;
        if (reader.info(e).streamedProxy && !is_level_cell(reader, e)) return;
        const MeshRenderer* mr = reader.get<MeshRenderer>(e);
        if (!mr || mr->mesh.empty()) return;
        if (scene.items.size() >= maxItems) {
            scene.truncated = true;
            return;
        }
        // A click answers with what the entity is, so the relief is waited for.
        Result<std::shared_ptr<const MeshSurface>> loaded =
            displacement::relief_surface(world, *mr, displacement::Wait::Block);
        if (!loaded.value()) loaded = load_mesh_surface(world.meshes(), mr->mesh, limits);
        if (!loaded.ok()) scene.skipped = true;
        if (!loaded.ok() || !loaded.value() || loaded.value()->positions.empty() || loaded.value()->indices.size() < 3)
            return;
        SurfaceItem item;
        item.surface = loaded.value();
        item.entity = e;
        item.model = reader.world_matrix(e);
        item.inverse = item.model.inverse();
        if (const MeshStore::Entry* m = MeshStore::is_id(mr->mesh) ? world.meshes().find(mr->mesh) : nullptr) {
            item.lo = m->data.bmin;
            item.hi = m->data.bmax;
        } else {
            item.lo = item.surface->bmin;  // (measured once, when the mesh was read: this runs while the mouse moves)
            item.hi = item.surface->bmax;
        }
        const Vec3 pad{1.0e-3f, 1.0e-3f, 1.0e-3f};
        item.lo = item.lo - pad;
        item.hi = item.hi + pad;
        scene.items.push_back(std::move(item));
    };
    if (root.is_null()) {
        for (Entity e : reader.entities()) add(e);
    } else {
        std::vector<Entity> stack{root};
        while (!stack.empty() && !scene.truncated) {
            const Entity e = stack.back();
            stack.pop_back();
            add(e);
            const std::vector<Entity>& kids = reader.children(e);
            for (auto it = kids.rbegin(); it != kids.rend(); ++it) stack.push_back(*it);
        }
    }
    return scene;
}

std::optional<ScenePick> cast_surface_scene(const SurfaceScene& scene, Vec3 origin, Vec3 dir) {
    std::optional<ScenePick> best;
    for (const SurfaceItem& item : scene.items) {
        const Vec3 lo = item.inverse.transform_point(origin), ld = item.inverse.transform_dir(dir);
        if (!ray_meets_box(lo, ld, item.lo, item.hi)) continue;
        const auto hit = raycast_surface(*item.surface, item.model, origin, dir);
        if (!hit || (best && hit->distance >= best->t)) continue;
        ScenePick pick;
        pick.t = hit->distance;
        pick.point = origin + dir * hit->distance;
        pick.entity = item.entity;
        const std::vector<std::uint32_t>& ix = item.surface->indices;
        const std::size_t base = std::size_t(hit->triangle) * 3;
        if (base + 2 < ix.size() && ix[base] < item.surface->positions.size() &&
            ix[base + 1] < item.surface->positions.size() && ix[base + 2] < item.surface->positions.size()) {
            const Vec3 a = item.model.transform_point(item.surface->positions[ix[base]]);
            const Vec3 b = item.model.transform_point(item.surface->positions[ix[base + 1]]);
            const Vec3 c = item.model.transform_point(item.surface->positions[ix[base + 2]]);
            Vec3 n = cross(b - a, c - a);
            const float l = length(n);
            n = l > 1.0e-12f ? n * (1.0f / l) : Vec3{0, 1, 0};
            if (dot(n, dir) > 0.0f) n = n * -1.0f;
            pick.normal = n;
        }
        best = pick;
    }
    return best;
}

}  // namespace fa::editor
