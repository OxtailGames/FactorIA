// The live junctions of SplineJunction (fa/scene/spline_junction.h, fa/runtime/spline_mesh_system.h): builds the surface of each junction and
// the trims the roads are cut back by.
#include <algorithm>
#include <cstring>
#include <format>

#include "fa/core/log.h"
#include "fa/core/reflect.h"
#include "fa/runtime/spline_mesh_system.h"
#include "fa/scene/components.h"
#include "fa/scene/spline.h"
#include "fa/scene/spline_junction.h"
#include "fa/scene/spline_mesh.h"
#include "spline_mesh_internal.h"

namespace fa {

using namespace spline_detail;

struct SplineJunctionSystem {
    struct Member {
        Entity spline = kNullEntity;
        bool atEnd = false;
        double width = 0.0;  // metres, 0 = from the road
        const Spline* data = nullptr;
    };

    // The first enabled SplineMesh (kind extrude) that follows `spline`.
    static const SplineMesh* mesh_of(const World& world, Entity spline, Entity* owner = nullptr) {
        const TypeInfo* type = World::type_of_or_null<SplineMesh>();
        if (!type) return nullptr;
        for (Entity e : world.entities_with(type)) {
            if (!alive(world, e)) continue;
            const SplineMesh* sm = world.get<SplineMesh>(e);
            if (!sm || !sm->enabled || sm->kind != SplineMeshKind::Extrude) continue;
            if ((sm->spline.is_null() ? e : sm->spline) != spline) continue;
            if (owner) *owner = e;
            return sm;
        }
        return nullptr;
    }

    static void append(std::string& key, const void* data, std::size_t n) {
        key.append(static_cast<const char*>(data), n);
    }

    // Everything the surface depends on, as bytes: compared with the last look, so a world that does not change costs a few lookups.
    static std::string key_of(const World& world, Entity owner, const std::vector<Member>& members) {
        std::string key;
        auto put_entity = [&](Entity e) {
            const std::uint64_t rev = e.is_null() || !world.alive(e) ? 0 : world.entity_revision(e);
            append(key, &e.index, sizeof(e.index));
            append(key, &rev, sizeof(rev));
        };
        put_entity(owner);
        const Mat4 mj = world.world_matrix(owner);
        append(key, &mj, sizeof(mj));
        for (const Member& m : members) {
            put_entity(m.spline);
            if (m.spline.is_null() || !world.alive(m.spline)) continue;
            const Mat4 ms = world.world_matrix(m.spline);
            append(key, &ms, sizeof(ms));
            Entity mo = kNullEntity;
            if (mesh_of(world, m.spline, &mo)) put_entity(mo);
        }
        return key;
    }

    static void retire(World& world, SplineMeshCache& cache, SplineJunctionState& st) {
        SplineMeshCache::Grave g;
        if (alive(world, st.child)) world.destroy(st.child);
        if (!st.child.is_null()) g.entities.push_back(st.child);
        if (!st.meshId.empty()) g.meshes.push_back(st.meshId);
        if (!st.colliderMeshId.empty()) g.meshes.push_back(st.colliderMeshId);
        if (!g.entities.empty() || !g.meshes.empty()) cache.graves_.push_back(std::move(g));
        st.child = kNullEntity;
        st.meshId.clear();
        st.colliderMeshId.clear();
        st.trims.clear();
        st.vertices = st.triangles = 0;
    }

    static void fail(World& world, SplineMeshCache& cache, SplineJunctionState& st, const std::string& err) {
        if (err != st.error) FA_WARN("spline", "SplineJunction on entity {}: {}", st.owner.index, err);
        st.error = err;
        retire(world, cache, st);  // no surface and the roads whole: the junction is either right or not there
    }

    static std::string resolve(World& world, const SplineJunction& sj, std::vector<Member>& out) {
        for (const WorldProblem& p : spline_junction_problems(sj))
            if (p.error) return std::format("SplineJunction{}: {} ({})", p.pointer, p.message, p.hint);
        for (std::size_t i = 0; i < sj.arms.size(); ++i) {
            const Json& a = sj.arms[i];
            const std::string id = a["spline"].get<std::string>();
            const Entity e = world.find(id);
            const std::string at = "/arms/" + std::to_string(i);
            if (e.is_null() || !alive(world, e))
                return std::format("SplineJunction{}/spline: there is no entity '{}' (hint: use the id or name of the "
                                   "entity with the Spline)",
                                   at, id);
            const Spline* sp = world.get<Spline>(e);
            if (!sp)
                return std::format(
                    "SplineJunction{}/spline: '{}' has no Spline component (hint: add one, or name another entity)", at,
                    id);
            if (sp->closed)
                return std::format("SplineJunction{}/spline: '{}' is a closed loop and has no ends (hint: open it, or "
                                   "split it with a second spline)",
                                   at, id);
            Member m;
            m.spline = e;
            m.atEnd = a["end"].get<std::string>() == "end";
            m.width = a.contains("width") && a["width"].is_number() ? a["width"].get<double>() : 0.0;
            m.data = sp;
            out.push_back(m);
        }
        return {};
    }

    static void update_one(World& world, SplineMeshCache& cache, SplineJunctionState& st, const SplineJunction& sj) {
        std::vector<Member> members;
        const std::string rerr = resolve(world, sj, members);
        if (!rerr.empty()) {
            // The data cannot be read: nothing to compare, but nothing to rebuild either until it changes.
            const std::string key = "E" + std::to_string(world.entity_revision(st.owner)) + rerr;
            if (key != st.key) {
                st.key = key;
                fail(world, cache, st, rerr);
            }
            return;
        }
        const std::string key = key_of(world, st.owner, members) + sj.arms.dump() + "|" +
                                object_to_json(*World::type_of_or_null<SplineJunction>(), &sj).dump();
        if (key == st.key && st.error.empty() && !st.child.is_null() && alive(world, st.child) &&
            world.meshes().find(st.meshId))
            return;
        if (key == st.key && !st.error.empty())
            return;  // the same data failed the same way: not tried again until something changes
        st.key = key;

        // ---- the ends of the roads
        std::vector<SplineCurve> curves;
        curves.reserve(members.size());
        std::vector<SplineJunctionArm> arms;
        const Mat4 inverse = world.world_matrix(st.owner).inverse();
        for (const Member& m : members) {
            curves.push_back(build_spline_curve(*m.data));
            SplineJunctionArm a;
            a.curve = &curves.back();
            a.atEnd = m.atEnd;
            a.toJunction = inverse * world.world_matrix(m.spline);
            const SplineSample end = spline_sample(curves.back(), m.atEnd ? curves.back().length : 0.0);
            double half = double(end.width) * 0.5;
            if (m.width > 0.0) {
                half = m.width * 0.5;
            } else if (const SplineMesh* sm = mesh_of(world, m.spline)) {
                auto opts = spline_mesh_options(*sm);
                if (opts.ok() && opts.value().extrude.profile.size() >= 2) {
                    float lo = opts.value().extrude.profile[0].x, hi = lo;
                    for (const Vec2& p : opts.value().extrude.profile) {
                        lo = std::min(lo, p.x);
                        hi = std::max(hi, p.x);
                    }
                    const double scale = opts.value().extrude.useWidth
                                             ? double(end.width) / double(opts.value().extrude.referenceWidth)
                                             : 1.0;
                    half = 0.5 * double(hi - lo) * scale;
                }
            }
            a.halfWidth = float(half);
            arms.push_back(a);
        }
        auto built = spline_junction(arms, spline_junction_options(sj));
        if (!built.ok()) {
            fail(world, cache, st, "SplineJunction: " + built.error().to_string());
            return;
        }
        const SplineJunctionResult& r = built.value();

        // ---- the surface
        if (!alive(world, st.child) && (!st.meshId.empty() || !st.colliderMeshId.empty())) retire(world, cache, st);
        std::string err = put_mesh(world, st.meshId, render_input(r.mesh, nullptr));
        if (!err.empty()) {
            fail(world, cache, st, "SplineJunction: " + err);
            return;
        }
        if (!alive(world, st.child))
            st.child = new_proxy_entity(world, "SplineJunction", st.owner);
        else if (world.parent(st.child) != st.owner)
            world.set_parent(st.child, st.owner);
        MeshRenderer& mr = world.add<MeshRenderer>(st.child);
        mr.mesh = st.meshId;
        const SplineMesh* first = mesh_of(world, members[0].spline);
        mr.material = !sj.material.empty() ? sj.material : (first ? first->material : std::string());
        mr.texture = !sj.texture.empty() ? sj.texture : (first ? first->texture : std::string());
        mr.color = sj.color;
        mr.castShadows = sj.castShadows;
        world.bump_revision(st.child);
        if (sj.collider && World::type_of_or_null<RigidBody3D>() && World::type_of_or_null<Collider3D>()) {
            err = put_mesh(world, st.colliderMeshId, collision_input(r.mesh));
            if (!err.empty()) {
                fail(world, cache, st, "SplineJunction collider: " + err);
                return;
            }
            world.add<RigidBody3D>(st.child).type = BodyType::Static;
            Collider3D& c = world.add<Collider3D>(st.child);
            c.shape = ColliderShape3D::Mesh;
            c.mesh = st.colliderMeshId;
            world.bump_revision(st.child);
        } else if (!st.colliderMeshId.empty()) {
            world.remove<Collider3D>(st.child);
            world.remove<RigidBody3D>(st.child);
            SplineMeshCache::Grave g;
            g.meshes.push_back(st.colliderMeshId);
            cache.graves_.push_back(std::move(g));
            st.colliderMeshId.clear();
        }

        st.trims.clear();
        for (std::size_t i = 0; i < members.size(); ++i)
            st.trims.push_back({members[i].spline, members[i].atEnd, r.arms[i].trim});
        st.vertices = r.mesh.vertex_count();
        st.triangles = r.mesh.triangle_count();
        ++st.rebuilds;
        st.error.clear();
    }
};

void update_spline_junctions(World& world, SplineMeshCache& cache) {
    const TypeInfo* type = World::type_of_or_null<SplineJunction>();
    if (!type || !World::type_of_or_null<MeshRenderer>())
        return;  // not in this player (the playable profile has no 3D meshes)
    if (cache.junctions_.empty() && world.count(type) == 0) return;

    for (std::size_t i = 0; i < cache.junctions_.size();) {
        SplineJunctionState& st = cache.junctions_[i];
        const SplineJunction* sj = alive(world, st.owner) ? world.get<SplineJunction>(st.owner) : nullptr;
        if (sj && sj->enabled) {
            ++i;
            continue;
        }
        SplineJunctionSystem::retire(world, cache, st);
        cache.junctions_.erase(cache.junctions_.begin() + std::ptrdiff_t(i));
    }
    if (world.count(type) == 0) return;
    for (Entity owner : world.entities_with(type)) {
        if (!alive(world, owner)) continue;
        const SplineJunction* sj = world.get<SplineJunction>(owner);
        if (!sj || !sj->enabled) continue;
        SplineJunctionState* st = nullptr;
        for (SplineJunctionState& s : cache.junctions_)
            if (s.owner == owner) st = &s;
        if (!st) {
            cache.junctions_.emplace_back();
            st = &cache.junctions_.back();
            st->owner = owner;
        }
        SplineJunctionSystem::update_one(world, cache, *st, *sj);
    }
}

}  // namespace fa
