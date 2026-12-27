// The live junctions of SplineJunction (fa/scene/spline_junction.h, fa/runtime/spline_mesh_system.h): builds the surface of each junction and
// the trims the roads are cut back by.
#include <algorithm>
#include <cstring>
#include <format>
#include <map>
#include <unordered_map>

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

    // The enabled SplineMesh (kind extrude) of every spline, found once per call of update_spline_junctions: a road and its kerb are
    // both there, so the width is their envelope.
    struct Roads {
        std::unordered_map<std::uint32_t, std::vector<Entity>>
            bySpline;  // spline entity index -> owners of an extrude SplineMesh
        const std::vector<Entity>& of(Entity spline) const {
            static const std::vector<Entity> none;
            const auto it = bySpline.find(spline.index);
            return it == bySpline.end() ? none : it->second;
        }
    };
    struct Resolved {
        Entity owner = kNullEntity;
        std::vector<Member> members;
        std::string error;
    };
    using Claims =
        std::map<std::pair<std::uint32_t, bool>, Entity>;  // (spline index, at end) -> the junction that has it

    static Roads find_roads(const World& world) {
        Roads roads;
        const TypeInfo* type = World::type_of_or_null<SplineMesh>();
        if (!type || world.count(type) == 0) return roads;
        for (Entity e : world.entities_with(type)) {
            if (!alive(world, e)) continue;
            const SplineMesh* sm = world.get<SplineMesh>(e);
            if (!sm || !sm->enabled || sm->kind != SplineMeshKind::Extrude) continue;
            roads.bySpline[(sm->spline.is_null() ? e : sm->spline).index].push_back(e);
        }
        return roads;
    }

    static void append(std::string& key, const void* data, std::size_t n) {
        key.append(static_cast<const char*>(data), n);
    }

    // Everything the surface depends on, as bytes (entity revisions and matrices, no JSON): compared with the last look, so a world that
    // does not change costs a few lookups.
    static std::string key_of(const World& world, Entity owner, const std::vector<Member>& members,
                              const Roads& roads) {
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
            append(key, &m.atEnd, sizeof(m.atEnd));
            append(key, &m.width, sizeof(m.width));
            if (m.spline.is_null() || !world.alive(m.spline)) continue;
            const Mat4 ms = world.world_matrix(m.spline);
            append(key, &ms, sizeof(ms));
            for (Entity mo : roads.of(m.spline)) put_entity(mo);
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

    // The half width of the road of `m` at `distance` along its curve: the width of the arm, else the envelope of the profiles of every
    // extrude SplineMesh on the spline (a kerb beside a road makes it wider), else half the width of the spline.
    static double half_width(const World& world, const Roads& roads, const Member& m, const SplineCurve& curve,
                             double distance) {
        if (m.width > 0.0) return m.width * 0.5;
        const double w = double(spline_sample(curve, distance).width);
        double lo = 0.0, hi = 0.0;
        bool any = false;
        for (Entity owner : roads.of(m.spline)) {
            const SplineMesh* sm = world.get<SplineMesh>(owner);
            auto opts = sm ? spline_mesh_options(*sm) : Result<SplineMeshOptions>(make_error("no SplineMesh", ""));
            if (!opts.ok() || opts.value().extrude.profile.size() < 2) continue;
            const double scale = opts.value().extrude.useWidth ? w / double(opts.value().extrude.referenceWidth) : 1.0;
            for (const Vec2& p : opts.value().extrude.profile) {
                lo = any ? std::min(lo, double(p.x) * scale) : double(p.x) * scale;
                hi = any ? std::max(hi, double(p.x) * scale) : double(p.x) * scale;
                any = true;
            }
        }
        // The mouth is symmetric about the spline, so an asymmetric profile gets its larger side on both.
        return any ? std::max(std::abs(lo), std::abs(hi)) : w * 0.5;
    }

    static void update_one(World& world, SplineMeshCache& cache, SplineJunctionState& st, const SplineJunction& sj,
                           const Resolved& res, const Roads& roads, const Claims& claims) {
        std::string rerr = res.error;
        if (rerr.empty())
            for (const Member& m : res.members) {
                const auto it = claims.find({m.spline.index, m.atEnd});
                if (it != claims.end() && it->second != st.owner) {
                    rerr = std::format("SplineJunction/arms: the {} of '{}' already belongs to the junction '{}' "
                                       "(hint: an end meets one "
                                       "junction; remove it from one of the two)",
                                       m.atEnd ? "end" : "start", world.id_of(m.spline), world.id_of(it->second));
                    break;
                }
            }
        if (!rerr.empty()) {
            // The data cannot be read: nothing to compare, but nothing to rebuild either until it changes.
            const std::string key = "E" + std::to_string(world.entity_revision(st.owner)) + rerr;
            if (key != st.key) {
                st.key = key;
                fail(world, cache, st, rerr);
            }
            return;
        }
        const std::vector<Member>& members = res.members;
        const std::string key = key_of(world, st.owner, members, roads);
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
            a.halfWidth = float(half_width(world, roads, m, curves.back(), m.atEnd ? curves.back().length : 0.0));
            arms.push_back(a);
        }
        auto built = spline_junction(arms, spline_junction_options(sj));
        // The road is as wide as it is where it is cut, not at its end: a second pass with the width found there (a road that narrows
        // gets a mouth as wide as the road). The cut moves a little with the width; one pass is made, not a fixed point.
        if (built.ok()) {
            bool changed = false;
            for (std::size_t i = 0; i < members.size(); ++i) {
                const float h = float(half_width(world, roads, members[i], curves[i], built.value().arms[i].distance));
                if (std::abs(h - arms[i].halfWidth) > 1e-4f) {
                    arms[i].halfWidth = h;
                    changed = true;
                }
            }
            if (changed) built = spline_junction(arms, spline_junction_options(sj));
        }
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
        const SplineMesh* first =
            roads.of(members[0].spline).empty() ? nullptr : world.get<SplineMesh>(roads.of(members[0].spline)[0]);
        mr.material = !sj.material.empty() ? sj.material : (first ? first->material : std::string());
        mr.texture = !sj.texture.empty() ? sj.texture : (first ? first->texture : std::string());
        mr.color = sj.color;
        mr.castShadows = sj.castShadows;
        mr.inGroundTexture = sj.inGroundTexture;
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
    const SplineJunctionSystem::Roads roads = SplineJunctionSystem::find_roads(world);
    // Every junction is read once; the first to name an end of a spline has it, a second one fails with a message that names the first.
    std::vector<SplineJunctionSystem::Resolved> all;
    SplineJunctionSystem::Claims claims;
    for (Entity owner : world.entities_with(type)) {
        if (!alive(world, owner)) continue;
        const SplineJunction* sj = world.get<SplineJunction>(owner);
        if (!sj || !sj->enabled) continue;
        SplineJunctionSystem::Resolved r;
        r.owner = owner;
        r.error = SplineJunctionSystem::resolve(world, *sj, r.members);
        if (r.error.empty())
            for (const SplineJunctionSystem::Member& m : r.members)
                claims.emplace(std::make_pair(m.spline.index, m.atEnd), owner);
        all.push_back(std::move(r));
    }
    for (const SplineJunctionSystem::Resolved& r : all) {
        const SplineJunction* sj = world.get<SplineJunction>(r.owner);
        SplineJunctionState* st = nullptr;
        for (SplineJunctionState& s : cache.junctions_)
            if (s.owner == r.owner) st = &s;
        if (!st) {
            cache.junctions_.emplace_back();
            st = &cache.junctions_.back();
            st->owner = r.owner;
        }
        SplineJunctionSystem::update_one(world, cache, *st, *sj, r, roads, claims);
    }
}

}  // namespace fa
