#include "fa/scene/level_piece.h"

#include <algorithm>
#include <memory>

#include "fa/scene/bounds.h"
#include "fa/scene/components.h"
#include "fa/scene/mesh_geometry.h"

namespace fa {

namespace {

// The root and its descendants, parents before children, children in order.
std::vector<Entity> subtree(const World& world, Entity root) {
    std::vector<Entity> out;
    std::vector<Entity> stack{root};
    while (!stack.empty()) {
        const Entity e = stack.back();
        stack.pop_back();
        out.push_back(e);
        const std::vector<Entity>& kids = world.children(e);
        for (auto it = kids.rbegin(); it != kids.rend(); ++it) stack.push_back(*it);
    }
    return out;
}

struct Box {
    bool any = false;
    bool anyZ = false;  // a 3D contribution set z
    Vec3 min{0, 0, 0}, max{0, 0, 0};
    void add_xy(float x, float y) {
        if (!any) {
            min.x = max.x = x;
            min.y = max.y = y;
            any = true;
            return;
        }
        min.x = std::min(min.x, x);
        max.x = std::max(max.x, x);
        min.y = std::min(min.y, y);
        max.y = std::max(max.y, y);
    }
    void add(Vec3 p) {
        add_xy(p.x, p.y);
        if (!anyZ) {
            min.z = max.z = p.z;
            anyZ = true;
        } else {
            min.z = std::min(min.z, p.z);
            max.z = std::max(max.z, p.z);
        }
    }
};

void add_corners(Box& box, const Mat4& m, Vec3 lo, Vec3 hi) {
    for (int i = 0; i < 8; ++i)
        box.add(m.transform_point({(i & 1) ? hi.x : lo.x, (i & 2) ? hi.y : lo.y, (i & 4) ? hi.z : lo.z}));
}

}  // namespace

std::optional<PieceBounds> piece_bounds(const World& world, Entity root) {
    if (!world.alive(root)) return std::nullopt;
    Box box;
    if (const LevelPiece* lp = world.get<LevelPiece>(root); lp && !lp->autoBounds) {
        const Vec3 lo{std::min(lp->boundsMin.x, lp->boundsMax.x), std::min(lp->boundsMin.y, lp->boundsMax.y),
                      std::min(lp->boundsMin.z, lp->boundsMax.z)};
        const Vec3 hi{std::max(lp->boundsMin.x, lp->boundsMax.x), std::max(lp->boundsMin.y, lp->boundsMax.y),
                      std::max(lp->boundsMin.z, lp->boundsMax.z)};
        add_corners(box, world.world_matrix(root), lo, hi);
    } else {
        for (Entity e : subtree(world, root)) {
            if (const std::optional<Rect> r = entity_world_rect(world, e)) {
                box.add_xy(r->x, r->y);
                box.add_xy(r->x + r->w, r->y + r->h);
            }
            const MeshRenderer* mr = world.get<MeshRenderer>(e);
            if (!mr || mr->mesh.empty()) continue;
            Vec3 lo{}, hi{};
            if (MeshStore::is_id(mr->mesh)) {
                const MeshStore::Entry* entry = world.meshes().find(mr->mesh);
                if (!entry) continue;
                lo = entry->data.bmin;
                hi = entry->data.bmax;
            } else {
                const Result<std::shared_ptr<const MeshGeometry>> g = load_mesh_geometry(mr->mesh);
                if (!g || !*g) continue;
                lo = (*g)->bmin;
                hi = (*g)->bmax;
            }
            add_corners(box, world.world_matrix(e), lo, hi);
        }
    }
    if (!box.any) return std::nullopt;
    return PieceBounds{box.min, box.max};
}

std::vector<PieceConnector> collect_connectors(const World& world, Entity root) {
    std::vector<PieceConnector> out;
    if (!world.alive(root)) return out;
    for (Entity e : subtree(world, root)) {
        const Connector* c = world.get<Connector>(e);
        if (!c) continue;
        const Mat4 m = world.world_matrix(e);
        PieceConnector pc;
        pc.entity = e;
        pc.position = m.transform_point({0, 0, 0});
        pc.facing = normalize(m.transform_dir(c->facing));
        pc.type = c->type;
        pc.size = c->size;
        out.push_back(std::move(pc));
    }
    return out;
}

}  // namespace fa
