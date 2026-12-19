#include "fa/scene/level_piece.h"

#include <algorithm>
#include <cmath>
#include <memory>
#include <unordered_map>

#include "fa/scene/bounds.h"
#include "fa/scene/mesh_geometry.h"

namespace fa {

namespace {

// The root and its active descendants, parents before children, children in order. A dead root gives nothing.
std::vector<Entity> subtree(const World& world, Entity root) {
    std::vector<Entity> out;
    if (!world.alive(root)) return out;
    std::vector<Entity> stack{root};
    while (!stack.empty()) {
        const Entity e = stack.back();
        stack.pop_back();
        out.push_back(e);
        const std::vector<Entity>& kids = world.children(e);
        for (auto it = kids.rbegin(); it != kids.rend(); ++it)
            if (world.alive(*it) && world.info(*it).active) stack.push_back(*it);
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

std::string who(const World& world, Entity e) { return "entity '" + world.info(e).id + "'"; }

struct MeshBox {
    bool ok = false;
    Vec3 lo{}, hi{};
    std::string error;
};

// `base` turns world matrices into the space measured in (identity: world; the inverse of the root's matrix: root space).
std::optional<PieceBounds> measure(const World& world, Entity root, const Mat4& base,
                                   std::vector<std::string>* problems) {
    if (!world.alive(root)) return std::nullopt;
    Box box;
    bool is3D = false;
    if (const LevelPiece* lp = world.get<LevelPiece>(root); lp && !lp->autoBounds) {
        const Vec3 lo{std::min(lp->boundsMin.x, lp->boundsMax.x), std::min(lp->boundsMin.y, lp->boundsMax.y),
                      std::min(lp->boundsMin.z, lp->boundsMax.z)};
        const Vec3 hi{std::max(lp->boundsMin.x, lp->boundsMax.x), std::max(lp->boundsMin.y, lp->boundsMax.y),
                      std::max(lp->boundsMin.z, lp->boundsMax.z)};
        add_corners(box, base * world.world_matrix(root), lo, hi);
        is3D = lo.z != hi.z;
    } else {
        std::unordered_map<std::string, MeshBox> meshes;  // one read per mesh name in this call
        for (Entity e : subtree(world, root)) {
            for (const VisualFootprint& part : visual_footprints(world, e, {}, false)) {
                if (part.space != RenderSpace::World) continue;
                const Mat4 m = base * visual_world_matrix(world, e);
                for (const Vec2& p : part.hull) {
                    const Vec3 q = m.transform_point({p.x, p.y, 0.0f});
                    box.add_xy(q.x, q.y);
                }
            }
            const MeshRenderer* mr = world.get<MeshRenderer>(e);
            if (!mr || mr->mesh.empty()) continue;
            auto it = meshes.find(mr->mesh);
            if (it == meshes.end()) {
                MeshBox mb;
                if (MeshStore::is_id(mr->mesh)) {
                    if (const MeshStore::Entry* entry = world.meshes().find(mr->mesh)) {
                        mb.ok = true;
                        mb.lo = entry->data.bmin;
                        mb.hi = entry->data.bmax;
                    } else {
                        mb.error = "no procedural mesh with that id is alive";
                    }
                } else {
                    const Result<std::shared_ptr<const MeshGeometry>> g =
                        load_mesh_geometry(mr->mesh, world.import_limits());
                    if (g && *g) {
                        mb.ok = true;
                        mb.lo = (*g)->bmin;
                        mb.hi = (*g)->bmax;
                    } else {
                        mb.error = g ? "it has no geometry" : g.error().message;
                    }
                }
                it = meshes.emplace(mr->mesh, std::move(mb)).first;
            }
            const MeshBox& mb = it->second;
            if (!mb.ok) {
                if (problems)
                    problems->push_back(
                        who(world, e) + ": MeshRenderer.mesh '" + mr->mesh + "' cannot be measured (" + mb.error +
                        "), so it is left out of the piece's bounds. Fix the mesh name or path (a primitive, "
                        "a project-relative .gltf/.glb, or a live \"mesh:N\" id), or set LevelPiece.autoBounds "
                        "to false and give the box by hand.");
                continue;
            }
            add_corners(box, base * world.world_matrix(e), mb.lo, mb.hi);
            is3D = true;
        }
    }
    if (!box.any) return std::nullopt;
    return PieceBounds{box.min, box.max, is3D};
}

std::vector<PieceConnector> gather(const World& world, Entity root, const Mat4& base,
                                   std::vector<std::string>* problems) {
    std::vector<PieceConnector> out;
    for (Entity e : subtree(world, root)) {
        const Connector* c = world.get<Connector>(e);
        if (!c) continue;
        const Mat4 m = base * world.world_matrix(e);
        const Vec3 dir = m.transform_dir(c->facing);
        const float len = length(dir);
        if (!(len > 1e-6f) || !std::isfinite(len)) {
            if (problems)
                problems->push_back(
                    who(world, e) + ": Connector.facing " +
                    "has no direction (zero, or collapsed by the "
                    "scale), so it can never join and is left out. Set facing to a non-zero vector such as "
                    "[1, 0, 0].");
            continue;
        }
        if (!(c->size > 0.0f) || !std::isfinite(c->size)) {
            if (problems)
                problems->push_back(who(world, e) +
                                    ": Connector.size must be above 0 (an opening width in world units), so "
                                    "it is left out. Set size to the width of the opening, such as 1.");
            continue;
        }
        PieceConnector pc;
        pc.entity = e;
        pc.id = world.info(e).id;
        pc.position = m.transform_point({0, 0, 0});
        pc.facing = dir * (1.0f / len);
        pc.type = c->type;
        pc.size = c->size;
        out.push_back(std::move(pc));
    }
    return out;
}

// The root-space measures divide by the root's matrix: a root whose scale has a zero component has no inverse.
bool root_invertible(const World& world, Entity root, std::vector<std::string>* problems) {
    const Mat4 m = world.world_matrix(root);
    const Vec3 axes[3] = {{1, 0, 0}, {0, 1, 0}, {0, 0, 1}};
    const char* names[3] = {"x", "y", "z"};
    for (int i = 0; i < 3; ++i) {
        const float len = length(m.transform_dir(axes[i]));
        if (!(len > 1e-6f) || !std::isfinite(len)) {
            if (problems)
                problems->push_back(who(world, root) + ": the piece root's scale is zero on " + names[i] +
                                    " (or not finite), so its local bounds and connectors cannot be measured. Set "
                                    "Transform.scale to a non-zero value on every axis (for example [1, 1, 1]).");
            return false;
        }
    }
    return true;
}

}  // namespace

std::optional<PieceBounds> piece_bounds(const World& world, Entity root, std::vector<std::string>* problems) {
    return measure(world, root, Mat4::identity(), problems);
}

std::optional<PieceBounds> piece_bounds_local(const World& world, Entity root, std::vector<std::string>* problems) {
    if (!world.alive(root)) return std::nullopt;
    if (!root_invertible(world, root, problems)) return std::nullopt;
    return measure(world, root, world.world_matrix(root).inverse(), problems);
}

PieceBounds transform_bounds(const PieceBounds& box, const Mat4& m) {
    Box b;
    add_corners(b, m, box.min, box.max);
    return PieceBounds{b.min, b.max, box.is3D};
}

bool bounds_overlap(const PieceBounds& a, const PieceBounds& b, float margin, bool ignoreZ) {
    auto axis = [&](float amin, float amax, float bmin, float bmax) {
        return std::min(amax, bmax) - std::max(amin, bmin) > margin;
    };
    if (!axis(a.min.x, a.max.x, b.min.x, b.max.x)) return false;
    if (!axis(a.min.y, a.max.y, b.min.y, b.max.y)) return false;
    return ignoreZ || axis(a.min.z, a.max.z, b.min.z, b.max.z);
}

bool bounds_overlap(const PieceBounds& a, const PieceBounds& b, float margin) {
    return bounds_overlap(a, b, margin, !a.is3D && !b.is3D);
}

std::vector<PieceConnector> collect_connectors(const World& world, Entity root, std::vector<std::string>* problems) {
    return gather(world, root, Mat4::identity(), problems);
}

std::vector<PieceConnector> collect_connectors_local(const World& world, Entity root,
                                                     std::vector<std::string>* problems) {
    if (!world.alive(root)) return {};
    if (!root_invertible(world, root, problems)) return {};
    return gather(world, root, world.world_matrix(root).inverse(), problems);
}

PieceConnector transform_connector(const PieceConnector& c, const Mat4& m) {
    PieceConnector out = c;
    out.position = m.transform_point(c.position);
    const Vec3 d = m.transform_dir(c.facing);
    const float len = length(d);
    out.facing = len > 1e-6f ? d * (1.0f / len) : c.facing;
    return out;
}

bool connectors_match(const PieceConnector& a, const PieceConnector& b, const ConnectorMatchOptions& options) {
    if (a.type != b.type) {
        bool listed = false;
        for (const auto& p : options.compatibleTypes)
            if ((p.first == a.type && p.second == b.type) || (p.first == b.type && p.second == a.type)) listed = true;
        if (!listed) return false;
    }
    if (std::fabs(a.size - b.size) > options.sizeTolerance) return false;
    return dot(a.facing, b.facing) <= -(1.0f - options.facingTolerance);
}

std::vector<std::string> piece_tags(const LevelPiece& piece) {
    std::vector<std::string> out;
    if (!piece.tags.is_array()) return out;
    for (const Json& t : piece.tags)
        if (t.is_string()) out.push_back(t.get<std::string>());
    return out;
}

}  // namespace fa
