#include "xr_anchor_entities.h"

#include <cmath>
#include <string>
#include <vector>

#include "fa/scene/real_world.h"
#include "fa/scene/xr_origin.h"

namespace fa {

namespace {

// The world rotation of an entity: its own and its parents'.
Quat turn_of(const World& world, Entity e) {
    Quat out;
    for (; e != kNullEntity; e = world.parent(e))
        if (const Transform* t = world.get<Transform>(e)) out = Quat::from_euler_deg(t->rotation) * out;
    return out;
}

bool near_enough(Vec3 a, Vec3 b, float by) {
    return std::fabs(a.x - b.x) <= by && std::fabs(a.y - b.y) <= by && std::fabs(a.z - b.z) <= by;
}

}  // namespace

void update_anchor_entities(World& world, const anchors::SetPtr& set, const xr::Tracking& tracking) {
    const World& read = world;
    if (!read.any<RealAnchor>()) return;
    const Entity origin = xr_active_origin(world);
    std::vector<Entity> entities;
    for (Entity e : read.entities_with<RealAnchor>())
        if (!read.pending_destroy(e)) entities.push_back(e);
    for (Entity e : entities) {
        const std::string& name = read.get<RealAnchor>(e)->anchor;
        const anchors::Anchor* a = set && !name.empty() ? set->find(name) : nullptr;
        // With no session there is nothing to say: what was tracked is lost.
        std::string state = a ? std::string(anchors::to_string(a->state)) : std::string("none");
        const std::string& was = read.get<RealAnchor>(e)->state;
        if (!set && (was == "tracked" || was == "lost")) state = "lost";
        if (read.get<RealAnchor>(e)->state != state) world.get<RealAnchor>(e)->state = state;
        if (!a || a->state != anchors::State::Tracked || origin == kNullEntity || !read.get<Transform>(e)) continue;
        const Mat4 place = xr_tracking_to_world(read, origin, tracking.floorOrigin);
        const Vec3 position = place.transform_point(a->position);
        const Quat turn = normalize(turn_of(read, origin) * a->orientation);
        const Vec3 rotation = normalize(turn_of(read, read.parent(e)).conjugate() * turn).to_euler_deg();
        // Written only when it moved: a write drops the cached matrices of everything below.
        if (near_enough(read.world_position(e), position, 1e-4f) &&
            near_enough(read.get<Transform>(e)->rotation, rotation, 1e-2f))
            continue;
        world.set_world_position(e, position);
        world.get<Transform>(e)->rotation = rotation;
        world.bump_revision(e);
    }
}

}  // namespace fa
