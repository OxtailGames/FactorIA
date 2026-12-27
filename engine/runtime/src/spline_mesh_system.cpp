#include "fa/runtime/spline_mesh_system.h"

#include "spline_mesh_internal.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <format>

#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/core/reflect.h"
#include "fa/core/strings.h"
#include "fa/scene/components.h"
#include "fa/scene/gltf_mesh.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/model_game_ready.h"
#include "fa/scene/model_spline.h"
#include "fa/scene/spline.h"

namespace fa {

namespace {

using namespace spline_detail;

// What a build makes, in the space of the spline's entity.
struct Geometry {
    SplineMeshOptions opts;
    SplineCurve curve;
    MeshData mesh;
    std::vector<double> distance;  // per vertex, along the curve; empty for a cable
    double rangeStart = 0.0;       // where the mesh starts along the curve, junction trims included
};

// The metres the junctions cut from the two ends of a spline.
struct Trim {
    double start = 0.0, end = 0.0;
    bool operator==(const Trim&) const = default;
};

}  // namespace

struct SplineMeshSystem {
    // ---- the piece of a repeat
    static Result<MeshData> load_piece(World& world, SplineMeshCache::State& st, const std::string& path) {
        if (path.empty())
            return make_error("SplineMesh.piece is empty",
                              "Set `piece` to a .glb/.gltf, a *.model.json or a \"mesh:N\".");
        if (MeshStore::is_id(path)) {
            auto e = world.meshes().get(path);
            if (!e.ok()) return e.error();
            return MeshData((*e.value()).data);
        }
        const std::string lower = to_lower(path);
        const bool model = lower.ends_with(".model.json");
        const bool gltf = lower.ends_with(".glb") || lower.ends_with(".gltf");
        if (!model && !gltf)
            return make_error(std::format("SplineMesh.piece '{}' is not a model", path),
                              "Use a project-relative .glb/.gltf or *.model.json, or a \"mesh:N\" a script made.");
        const std::string key = std::format("{}@{}:{}", path, fs::modified_time(path), fs::file_size(path));
        if (st.pieceKey == key && !st.piece.positions.empty()) return st.piece;
        MeshData data;
        if (model) {
            auto doc = load_model_doc(path);
            if (!doc.ok()) return doc.error();
            auto built = evaluate_model(doc.value());
            if (!built.ok()) return built.error();
            data = std::move(built.value().data);
        } else {
            auto g = read_gltf_mesh(path, world.import_limits());
            if (!g.ok()) return g.error();
            data = std::move(g.value().data);
        }
        st.pieceKey = key;
        st.piece = data;
        return data;
    }

    // ---- the kernels
    static std::string build_geometry(World& world, SplineMeshCache::State& st, const SplineMesh& sm, const Spline& sp,
                                      Trim trim, Geometry& g) {
        st.waitPiece = false;
        auto opts = spline_mesh_options(sm);
        if (!opts.ok()) return opts.error().to_string();
        g.opts = std::move(opts.value());
        g.curve = build_spline_curve(sp);
        if (trim.start > 0.0 || trim.end > 0.0) {
            // A junction cuts the road back: the range of the kernels shrinks (a cable has no range and is not cut).
            const double len = g.curve.length;
            double& s0 = g.opts.kind == SplineMeshKind::Repeat ? g.opts.repeat.rangeStart : g.opts.extrude.rangeStart;
            double& s1 = g.opts.kind == SplineMeshKind::Repeat ? g.opts.repeat.rangeEnd : g.opts.extrude.rangeEnd;
            if (g.opts.kind != SplineMeshKind::Cable) {
                s0 = std::max(std::clamp(s0, 0.0, len), trim.start);
                s1 = (s1 < 0.0 ? len : std::min(s1, len)) - trim.end;
                if (!(s1 - s0 > 1e-3))
                    return std::format("the junctions cut {:.2f} m from the start and {:.2f} m from the end of a "
                                       "spline that is {:.2f} m long, "
                                       "nothing is left (hint: lower cornerRadius, or make the road longer)",
                                       trim.start, trim.end, len);
            }
        }
        g.rangeStart = g.opts.kind == SplineMeshKind::Repeat  ? g.opts.repeat.rangeStart
                       : g.opts.kind == SplineMeshKind::Cable ? 0.0
                                                              : g.opts.extrude.rangeStart;
        if (g.opts.kind == SplineMeshKind::Extrude) {
            auto m = spline_extrude(g.curve, g.opts.extrude, &g.distance);
            if (!m.ok()) return m.error().to_string();
            g.mesh = std::move(m.value());
        } else if (g.opts.kind == SplineMeshKind::Repeat) {
            auto piece = load_piece(world, st, g.opts.piece);
            if (!piece.ok()) {
                st.waitPiece = MeshStore::is_id(g.opts.piece) && !world.meshes().find(g.opts.piece);
                return piece.error().to_string();
            }
            auto m = spline_repeat(g.curve, piece.value(), g.opts.repeat, &g.distance);
            if (!m.ok()) return m.error().to_string();
            g.mesh = std::move(m.value());
        } else {
            auto m = spline_cable(g.curve, g.opts.cable);
            if (!m.ok()) return m.error().to_string();
            g.mesh = std::move(m.value());
        }
        return {};
    }

    // ---- entities
    static Entity new_proxy(World& world, const char* name, Entity parent) {
        return new_proxy_entity(world, name, parent);
    }

    static void bury(SplineMeshCache& cache, SplineMeshCache::Grave g) {
        if (!g.entities.empty() || !g.meshes.empty()) cache.graves_.push_back(std::move(g));
    }

    static void kill(World& world, Entity e) {
        if (alive(world, e)) world.destroy(e);
    }

    // Removes the children and hands the meshes to the graveyard; the state keeps its identity and its counters.
    static void retire(World& world, SplineMeshCache& cache, SplineMeshCache::State& st) {
        SplineMeshCache::Grave g;
        for (Entity e : st.pieceEntities) {
            kill(world, e);
            g.entities.push_back(e);
        }
        kill(world, st.child);
        g.entities.push_back(st.child);
        for (const std::string& id : st.pieceMeshIds) g.meshes.push_back(id);
        if (!st.meshId.empty()) g.meshes.push_back(st.meshId);
        if (!st.colliderMeshId.empty()) g.meshes.push_back(st.colliderMeshId);
        bury(cache, std::move(g));
        st.pieceEntities.clear();
        st.pieceMeshIds.clear();
        st.meshId.clear();
        st.colliderMeshId.clear();
        st.child = kNullEntity;
        st.pieceKind = SplineMeshCollider::None;
        st.colliderDirty = false;
    }

    static void reap(World& world, SplineMeshCache& cache) {
        for (std::size_t i = 0; i < cache.graves_.size();) {
            SplineMeshCache::Grave& g = cache.graves_[i];
            const bool gone = std::none_of(g.entities.begin(), g.entities.end(),
                                           [&](Entity e) { return !e.is_null() && world.alive(e); });
            if (!gone) {
                ++i;
                continue;
            }
            for (const std::string& id : g.meshes)
                if (world.meshes().find(id)) (void)world.meshes().destroy(id);
            cache.graves_.erase(cache.graves_.begin() + std::ptrdiff_t(i));
        }
    }

    static void set_error(SplineMeshCache::State& st, const std::string& err) {
        if (err != st.error && !err.empty()) FA_WARN("spline", "SplineMesh on entity {}: {}", st.owner.index, err);
        st.error = err;
    }

    // ---- colliders
    static void drop_body(World& world, Entity e) {
        world.remove<Collider3D>(e);
        world.remove<RigidBody3D>(e);
    }
    static void static_body(World& world, Entity e, ColliderShape3D shape, const std::string& mesh) {
        world.add<RigidBody3D>(e).type = BodyType::Static;
        Collider3D& c = world.add<Collider3D>(e);
        c.shape = shape;
        c.mesh = mesh;
        world.bump_revision(e);
    }

    static void drop_pieces(World& world, SplineMeshCache& cache, SplineMeshCache::State& st, std::size_t keep) {
        if (st.pieceEntities.size() <= keep) return;
        SplineMeshCache::Grave g;
        for (std::size_t i = keep; i < st.pieceEntities.size(); ++i) {
            kill(world, st.pieceEntities[i]);
            g.entities.push_back(st.pieceEntities[i]);
            g.meshes.push_back(st.pieceMeshIds[i]);
        }
        st.pieceEntities.resize(keep);
        st.pieceMeshIds.resize(keep);
        bury(cache, std::move(g));
    }

    // segments: one static mesh collider per stretch of the curve, over the triangles whose vertices are (on average) in that stretch. A stretch
    // whose triangles are the same as in the last build keeps its mesh (same id, same version) so physics does not rebuild its shape.
    static std::string build_segments(World& world, SplineMeshCache& cache, SplineMeshCache::State& st,
                                      const SplineMesh& sm, const Geometry& g) {
        (void)sm;
        const MeshData& m = g.mesh;
        const std::size_t nv = m.vertex_count();
        std::vector<double> dist = g.distance;
        if (dist.size() != nv) {  // a cable: no distances from the kernel, so the nearest point of the curve
            dist.resize(nv);
            for (std::size_t v = 0; v < nv; ++v)
                dist[v] = spline_nearest(g.curve, {m.positions[v * 3], m.positions[v * 3 + 1], m.positions[v * 3 + 2]})
                              .distance;
        }
        const double len = std::max(g.opts.collision.maxLength, g.curve.length / double(kSplineMeshMaxSegments - 1));
        const double from = std::clamp(g.rangeStart, 0.0, g.curve.length);
        std::vector<std::vector<std::uint32_t>> groups;  // triangles (as vertex indices), per segment
        for (std::size_t t = 0; t + 2 < m.indices.size(); t += 3) {
            const double d = (dist[m.indices[t]] + dist[m.indices[t + 1]] + dist[m.indices[t + 2]]) / 3.0;
            const std::size_t k =
                std::size_t(std::clamp(std::floor((d - from) / len), 0.0, double(kSplineMeshMaxSegments - 1)));
            if (groups.size() <= k) groups.resize(k + 1);
            groups[k].insert(groups[k].end(), {m.indices[t], m.indices[t + 1], m.indices[t + 2]});
        }
        std::erase_if(groups, [](const std::vector<std::uint32_t>& v) { return v.empty(); });
        drop_pieces(world, cache, st, groups.size());
        for (std::size_t i = 0; i < groups.size(); ++i) {
            // the vertices this segment uses, in the order of the mesh
            std::vector<std::uint32_t> remap(nv, 0xFFFFFFFFu), used;
            for (std::uint32_t v : groups[i])
                if (remap[v] == 0xFFFFFFFFu) {
                    remap[v] = 0;
                    used.push_back(v);
                }
            std::sort(used.begin(), used.end());
            for (std::size_t j = 0; j < used.size(); ++j) remap[used[j]] = std::uint32_t(j);
            MeshInput in;
            in.hasIndices = true;
            for (std::uint32_t v : used)
                in.positions.insert(in.positions.end(), m.positions.begin() + std::ptrdiff_t(v) * 3,
                                    m.positions.begin() + std::ptrdiff_t(v) * 3 + 3);
            for (std::uint32_t v : groups[i]) in.indices.push_back(remap[v]);

            const bool fresh = i >= st.pieceEntities.size();
            if (fresh) {
                st.pieceEntities.push_back(kNullEntity);
                st.pieceMeshIds.emplace_back();
            }
            const MeshStore::Entry* old =
                st.pieceMeshIds[i].empty() ? nullptr : world.meshes().find(st.pieceMeshIds[i]);
            const bool same = old && old->data.positions == in.positions && old->data.indices == in.indices;
            if (!same) {
                const std::string err = put_mesh(world, st.pieceMeshIds[i], in);
                if (!err.empty()) {
                    if (fresh) {
                        st.pieceEntities.pop_back();
                        st.pieceMeshIds.pop_back();
                    }
                    return "collider \"segments\": " + err;
                }
            }
            if (!alive(world, st.pieceEntities[i])) {
                st.pieceEntities[i] = new_proxy(world, "SplineCollider", st.child);
                static_body(world, st.pieceEntities[i], ColliderShape3D::Mesh, st.pieceMeshIds[i]);
            }
        }
        return {};
    }

    static std::string build_colliders(World& world, SplineMeshCache& cache, SplineMeshCache::State& st,
                                       const SplineMesh& sm, const Geometry& g) {
        st.colliderDirty = false;
        st.lastColliderCall = cache.calls_;
        ++st.colliderRebuilds;
        // A player without 3D physics (the playable profile) has no body or collider to make: the mesh alone is drawn.
        const bool physics = World::type_of_or_null<RigidBody3D>() && World::type_of_or_null<Collider3D>();
        const SplineMeshCollider want = physics ? sm.collider : SplineMeshCollider::None;
        if (want != SplineMeshCollider::Mesh && !st.colliderMeshId.empty()) {
            drop_body(world, st.child);
            bury(cache, {{}, {st.colliderMeshId}});
            st.colliderMeshId.clear();
        }
        const bool kids = want == SplineMeshCollider::Pieces || want == SplineMeshCollider::Segments;
        if (!kids || st.pieceKind != want) drop_pieces(world, cache, st, 0);  // another kind of child: start again
        st.pieceKind = kids ? want : SplineMeshCollider::None;
        if (want == SplineMeshCollider::None) return {};

        if (want == SplineMeshCollider::Mesh) {
            const std::string err = put_mesh(world, st.colliderMeshId, collision_input(g.mesh));
            if (!err.empty()) return "collider \"mesh\": " + err;
            static_body(world, st.child, ColliderShape3D::Mesh, st.colliderMeshId);
            return {};
        }

        if (want == SplineMeshCollider::Segments) return build_segments(world, cache, st, sm, g);

        // pieces: at most kSplineMeshMaxPieces, so a long road is cut into longer stretches rather than refused
        SplineCollisionOptions co = g.opts.collision;
        co.startDistance = std::clamp(g.rangeStart, 0.0, g.curve.length);
        co.maxLength = std::max(co.maxLength, g.curve.length / double(kSplineMeshMaxPieces - 1));
        auto pieces = g.distance.empty() ? spline_collision_pieces(g.curve, g.mesh, co)
                                         : spline_collision_pieces(g.curve, g.mesh, co, g.distance);
        if (!pieces.ok()) return "collider \"pieces\": " + pieces.error().to_string();
        std::vector<MeshData> hulls;
        for (const SplineCollisionPiece& p : pieces.value()) {
            MeshData h = model_hull_mesh(p.hull);
            if (!h.positions.empty()) hulls.push_back(std::move(h));
        }
        if (hulls.size() > std::size_t(kSplineMeshMaxPieces))
            return std::format("collider \"pieces\": {} pieces, more than the {} it keeps (hint: raise pieceLength)",
                               hulls.size(), kSplineMeshMaxPieces);
        drop_pieces(world, cache, st, hulls.size());
        for (std::size_t i = 0; i < hulls.size(); ++i) {
            const bool fresh = i >= st.pieceEntities.size();
            if (fresh) {
                st.pieceEntities.push_back(kNullEntity);
                st.pieceMeshIds.emplace_back();
            }
            const std::string err = put_mesh(world, st.pieceMeshIds[i], collision_input(hulls[i]));
            if (!err.empty()) {
                if (fresh) {
                    st.pieceEntities.pop_back();
                    st.pieceMeshIds.pop_back();
                }
                return "collider \"pieces\": " + err;
            }
            if (!alive(world, st.pieceEntities[i])) {
                st.pieceEntities[i] = new_proxy(world, "SplineCollider", st.child);
                static_body(world, st.pieceEntities[i], ColliderShape3D::Convex, st.pieceMeshIds[i]);
            }
        }
        return {};
    }

    // ---- one SplineMesh
    static std::string signature(const World& world, const SplineMesh& sm, const Spline& sp, Trim trim) {
        const TypeInfo* tm = World::type_of_or_null<SplineMesh>();
        const TypeInfo* ts = World::type_of_or_null<Spline>();
        (void)world;
        return object_to_json(*tm, &sm).dump() + "|" + object_to_json(*ts, &sp).dump() +
               std::format("|{:.6f},{:.6f}", trim.start, trim.end);
    }

    static void rebuild(World& world, SplineMeshCache& cache, SplineMeshCache::State& st, const SplineMesh& sm,
                        const Spline& sp, Trim trim, std::string sig, bool editView) {
        const auto t0 = std::chrono::steady_clock::now();
        st.signature = std::move(sig);  // also when the build fails: the same data is not tried again until it changes
        Geometry g;
        st.trimStart = trim.start;
        st.trimEnd = trim.end;
        std::string err = build_geometry(world, st, sm, sp, trim, g);
        if (!err.empty()) {
            st.ownerRevision = world.entity_revision(st.owner);
            st.splineRevision = world.entity_revision(st.spline);
            st.failed = true;
            set_error(st, err);
            return;
        }
        // A child that was lost (a script destroyed it): its leftovers go, and everything is made again.
        if (!alive(world, st.child) && (!st.meshId.empty() || !st.pieceMeshIds.empty() || !st.colliderMeshId.empty()))
            retire(world, cache, st);

        const MeshData* base = nullptr;
        if (!st.meshId.empty())
            if (const MeshStore::Entry* e = world.meshes().find(st.meshId)) base = &e->data;
        err = put_mesh(world, st.meshId, render_input(g.mesh, base));
        if (!err.empty()) {
            st.ownerRevision = world.entity_revision(st.owner);
            st.splineRevision = world.entity_revision(st.spline);
            st.failed = true;
            set_error(st, err);
            return;
        }
        if (!alive(world, st.child))
            st.child = new_proxy(world, "SplineMesh", st.spline);
        else if (world.parent(st.child) != st.spline)
            world.set_parent(st.child, st.spline);
        MeshRenderer& mr = world.add<MeshRenderer>(st.child);
        mr.mesh = st.meshId;
        mr.material = sm.material;
        mr.texture = sm.texture;
        mr.color = sm.color;
        mr.castShadows = sm.castShadows;
        mr.inGroundTexture = sm.inGroundTexture;
        world.bump_revision(st.child);

        st.vertices = g.mesh.vertex_count();
        st.triangles = g.mesh.triangle_count();
        ++st.rebuilds;
        st.failed = false;
        st.error.clear();

        // Colliders: with the mesh in play; in the edit view at most every kSplineMeshColliderEvery calls (and when edits stop).
        st.colliderDirty = true;
        const bool due = !editView || st.rebuilds == 1 ||
                         cache.calls_ - st.lastColliderCall >= std::uint64_t(kSplineMeshColliderEvery);
        if (due) {
            const std::string cerr = build_colliders(world, cache, st, sm, g);
            if (!cerr.empty()) set_error(st, cerr);
        }
        st.ownerRevision = world.entity_revision(st.owner);
        st.splineRevision = world.entity_revision(st.spline);
        st.lastBuildMs = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t0).count();
    }

    static void update_one(World& world, SplineMeshCache& cache, SplineMeshCache::State& st, const SplineMesh& sm,
                           bool editView) {
        st.spline = sm.spline.is_null() ? st.owner : sm.spline;
        const Spline* sp = alive(world, st.spline) ? world.get<Spline>(st.spline) : nullptr;
        if (!sp) {
            if (!st.meshId.empty() || !st.child.is_null()) retire(world, cache, st);
            st.signature.clear();
            set_error(st, std::format("the entity {} has no Spline",
                                      st.spline.is_null() ? std::string("(none)") : std::to_string(st.spline.index)));
            return;
        }
        const std::uint64_t orev = world.entity_revision(st.owner), srev = world.entity_revision(st.spline);
        const bool unchanged = orev == st.ownerRevision && srev == st.splineRevision;
        // A child or a mesh a script took away is made again, but data that already failed waits for an edit (no kernel run every frame);
        // a "mesh:N" piece that did not exist yet is tried again as soon as it does.
        const bool broken = !st.meshId.empty() && (!alive(world, st.child) || !world.meshes().find(st.meshId)) &&
                            !(st.failed && unchanged);
        const bool retry = st.failed && st.waitPiece && unchanged && world.meshes().find(sm.piece) != nullptr;
        Trim trim;
        cache.trim_of(st.spline, trim.start, trim.end);
        const bool trimmed = trim.start != st.trimStart || trim.end != st.trimEnd;  // a junction moved
        bool quiet = true;
        if (broken || retry || trimmed || st.signature.empty() || !unchanged) {
            std::string sig = signature(world, sm, *sp, trim);
            if (broken || retry || sig != st.signature) {
                rebuild(world, cache, st, sm, *sp, trim, std::move(sig), editView);
                quiet = false;
            } else {
                st.ownerRevision = orev;
                st.splineRevision = srev;
                st.trimStart = trim.start;
                st.trimEnd = trim.end;
            }
        }
        // The colliders the edit view held back: when the edits stop, or now and then while they go on.
        if (st.colliderDirty && alive(world, st.child) &&
            (quiet || cache.calls_ - st.lastColliderCall >= std::uint64_t(kSplineMeshColliderEvery))) {
            if (quiet || editView) {
                Geometry g;
                const std::string err = build_geometry(world, st, sm, *sp, trim, g);
                if (err.empty()) {
                    const std::string cerr = build_colliders(world, cache, st, sm, g);
                    if (!cerr.empty()) set_error(st, cerr);
                    st.ownerRevision = world.entity_revision(st.owner);
                    st.splineRevision = world.entity_revision(st.spline);
                } else {
                    st.colliderDirty = false;
                    set_error(st, err);
                }
            }
        }
    }
};

const SplineMeshCache::State* SplineMeshCache::find(Entity owner) const {
    for (const State& s : states_)
        if (s.owner == owner) return &s;
    return nullptr;
}

const SplineJunctionState* SplineMeshCache::find_junction(Entity owner) const {
    for (const SplineJunctionState& j : junctions_)
        if (j.owner == owner) return &j;
    return nullptr;
}

void SplineMeshCache::trim_of(Entity spline, double& start, double& end) const {
    start = end = 0.0;
    for (const SplineJunctionState& j : junctions_)
        for (const SplineJunctionState::ArmTrim& a : j.trims)
            if (a.spline == spline) (a.atEnd ? end : start) += a.trim;
}

int SplineMeshCache::total_rebuilds() const {
    int n = 0;
    for (const State& s : states_) n += s.rebuilds;
    return n;
}

void SplineMeshCache::clear() {
    states_.clear();
    junctions_.clear();
    graves_.clear();
    calls_ = 0;
}

void update_spline_meshes(World& world, SplineMeshCache& cache, bool editView) {
    const TypeInfo* type = World::type_of_or_null<SplineMesh>();
    if (!type || !World::type_of_or_null<MeshRenderer>())
        return;  // not in this player (the playable profile has no 3D meshes)
    ++cache.calls_;
    update_spline_junctions(world, cache);  // first: the trims the roads below are built with
    if (cache.states_.empty() && cache.graves_.empty() && world.count(type) == 0) return;
    SplineMeshSystem::reap(world, cache);

    // A component that went (or is off), an entity that died: the child and its colliders go with it.
    for (std::size_t i = 0; i < cache.states_.size();) {
        SplineMeshCache::State& st = cache.states_[i];
        const SplineMesh* sm = alive(world, st.owner) ? world.get<SplineMesh>(st.owner) : nullptr;
        if (sm && sm->enabled) {
            ++i;
            continue;
        }
        SplineMeshSystem::retire(world, cache, st);
        cache.states_.erase(cache.states_.begin() + std::ptrdiff_t(i));
    }
    if (world.count(type) == 0) return;

    for (Entity owner : world.entities_with(type)) {
        if (!alive(world, owner)) continue;
        const SplineMesh* sm = world.get<SplineMesh>(owner);
        if (!sm || !sm->enabled) continue;
        SplineMeshCache::State* st = nullptr;
        for (SplineMeshCache::State& s : cache.states_)
            if (s.owner == owner) st = &s;
        if (!st) {
            cache.states_.emplace_back();
            st = &cache.states_.back();
            st->owner = owner;
        }
        SplineMeshSystem::update_one(world, cache, *st, *sm, editView);
    }
}

}  // namespace fa
