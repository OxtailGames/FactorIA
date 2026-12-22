#include "fa/runtime/level_geometry_system.h"

#include "spline_mesh_internal.h"

#include <algorithm>
#include <cstring>
#include <format>

#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/scene/components.h"

namespace fa {

namespace {

using spline_detail::alive;
using spline_detail::new_proxy_entity;
using spline_detail::put_mesh;

using Cache = LevelGeometryCache;
using State = LevelGeometryCache::State;
using Cell = LevelGeometryCache::Cell;

// FNV-1a over what the store is given: two builds with the same hash wrote the same mesh.
std::uint64_t hash_bytes(std::uint64_t h, const void* data, std::size_t n) {
    const auto* p = static_cast<const unsigned char*>(data);
    for (std::size_t i = 0; i < n; ++i) h = (h ^ p[i]) * 1099511628211ull;
    return h;
}
template <class T>
std::uint64_t hash_vector(std::uint64_t h, const std::vector<T>& v) {
    const std::uint64_t n = v.size();
    h = hash_bytes(h, &n, sizeof n);
    return v.empty() ? h : hash_bytes(h, v.data(), v.size() * sizeof(T));
}
std::uint64_t hash_input(const MeshInput& in) {
    std::uint64_t h = 14695981039346656037ull;
    h = hash_vector(h, in.positions);
    h = hash_vector(h, in.normals);
    h = hash_vector(h, in.uvs);
    h = hash_vector(h, in.indices);
    for (const MeshSubmesh& s : in.submeshes) {
        h = hash_bytes(h, &s.start, sizeof s.start);
        h = hash_bytes(h, &s.count, sizeof s.count);
        h = hash_bytes(h, s.material.name.data(), s.material.name.size());
        h = hash_bytes(h, &s.material.color, sizeof s.material.color);
        for (MeshMap map : kMeshMaps) {
            const std::string& texture = mesh_map_path(s.material, map);
            h = hash_bytes(h, texture.data(), texture.size() + 1);  // with its NUL, so two maps cannot run together
        }
        const float mr[2] = {s.material.metallic.value_or(-1.0f), s.material.roughness.value_or(-1.0f)};
        h = hash_bytes(h, mr, sizeof mr);
        h = hash_bytes(h, &s.material.blend, sizeof s.material.blend);
    }
    return h;
}

std::string stamp_of(const std::string& path) {
    return std::format("{}:{}", fs::modified_time(path), fs::file_size(path));
}

// The size and time of the document and, with `baked` set, of the bake's manifest: what a poll compares.
std::string full_stamp(const std::string& document, const std::string& baked) {
    std::string out = stamp_of(document);
    if (!baked.empty()) out += "|" + stamp_of(level_bake_manifest_path(baked, document));
    return out;
}

// What LevelGeometry.baked says about the document read now.
struct BakeView {
    bool fresh = false;
    std::string warning;  // why the bake is not used ("" = it is, or `baked` is empty)
    std::string sig = "live";
    LevelBakeManifest manifest;
};

BakeView look_at_bake(const LevelGeometry& lg, const LevelDoc& doc, const std::vector<LevelCell>& cells) {
    BakeView v;
    if (lg.baked.empty()) return v;
    const std::string rebake = std::format(
        "Bake it again with: factoria call level.bake '{{\"path\":\"{}\"{}}}'", lg.document,
        lg.baked == level_bake_default_folder(lg.document) ? std::string() : std::format(",\"out\":\"{}\"", lg.baked));
    auto manifest = load_level_bake_manifest(level_bake_manifest_path(lg.baked, lg.document));
    if (!manifest.ok()) {
        v.warning = std::format("the baked level '{}' cannot be used ({}): the level is built live. {}", lg.baked,
                                manifest.error().message, rebake);
        return v;
    }
    const LevelBakeCheck check = level_bake_check(doc, cells, &*manifest, lg.baked);
    if (!check.fresh) {
        v.warning = std::format("the bake in '{}' is not current ({}): the level is built live. {}", lg.baked,
                                check.reason, rebake);
        return v;
    }
    v.fresh = true;
    v.sig = "fresh:" + manifest->docHash;
    v.manifest = std::move(*manifest);
    return v;
}

}  // namespace

struct LevelGeometrySystem {
    // ---- entities
    static void kill(World& world, Entity e) {
        if (alive(world, e)) world.destroy(e);
    }

    static void retire_cell(World& world, Cache& cache, Cell& c) {
        Cache::Grave g;
        for (Entity e : {c.occluderEntity, c.entity}) {
            if (e.is_null()) continue;
            kill(world, e);
            g.entities.push_back(e);
        }
        if (!c.meshId.empty()) g.meshes.push_back(c.meshId);
        if (!c.occluderMeshId.empty()) g.meshes.push_back(c.occluderMeshId);
        if (!g.entities.empty() || !g.meshes.empty()) cache.graves_.push_back(std::move(g));
        c.entity = c.occluderEntity = kNullEntity;
        c.picture.clear();
        c.meshId.clear();
        c.occluderMeshId.clear();
    }

    static void retire_all(World& world, Cache& cache, State& st) {
        for (Cell& c : st.built) retire_cell(world, cache, c);
        st.built.clear();
        st.pending.clear();
        st.failed.clear();
        st.cells.clear();
        st.hasDoc = false;
        st.doc = LevelDoc{};
        st.builtOnce = false;
        st.bakeFresh = false;
        st.bake = LevelBakeManifest{};
        st.bakeSig = "live";
        st.builtBaked.clear();
        st.appliedKey.clear();
    }

    static void reap(World& world, Cache& cache) {
        for (std::size_t i = 0; i < cache.graves_.size();) {
            Cache::Grave& g = cache.graves_[i];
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

    static void set_error(State& st, const std::string& err) {
        if (!err.empty() && err != st.error) FA_WARN("level", "LevelGeometry on entity {}: {}", st.owner.index, err);
        st.error = err;
    }

    static void set_bake_warning(State& st, const std::string& text) {
        if (!text.empty() && text != st.bakeWarning)
            FA_WARN("level", "LevelGeometry on entity {}: {}", st.owner.index, text);
        st.bakeWarning = text;
    }

    // ---- the entities of one column, from what the component says
    static std::string settings_key(const LevelGeometry& lg, bool physics) {
        return std::format("{}|{}|{}|{}", int(lg.collision), lg.occluders ? 1 : 0, lg.castShadows ? 1 : 0,
                           physics ? 1 : 0);
    }

    static void drop_occluder(World& world, Cache& cache, Cell& c) {
        if (c.occluderEntity.is_null() && c.occluderMeshId.empty()) return;
        Cache::Grave g;
        if (!c.occluderEntity.is_null()) {
            kill(world, c.occluderEntity);
            g.entities.push_back(c.occluderEntity);
        }
        if (!c.occluderMeshId.empty()) g.meshes.push_back(c.occluderMeshId);
        cache.graves_.push_back(std::move(g));
        c.occluderEntity = kNullEntity;
        c.occluderMeshId.clear();
        c.occluderHash = 0;
    }

    static void apply_cell(World& world, Cache& cache, State& st, Cell& c, const LevelGeometry& lg, bool physics) {
        if (!alive(world, c.entity)) {
            c.entity = new_proxy_entity(world, "LevelCell", st.owner);
            c.occluderEntity = kNullEntity;
        } else if (world.parent(c.entity) != st.owner) {
            world.set_parent(c.entity, st.owner);
        }
        MeshRenderer& mr = world.add<MeshRenderer>(c.entity);
        mr.mesh = c.picture.empty() ? c.meshId : c.picture;
        mr.castShadows = lg.castShadows;
        if (physics && lg.collision == LevelCollision::Mesh && !c.meshId.empty()) {
            world.add<RigidBody3D>(c.entity).type = BodyType::Static;
            Collider3D& col = world.add<Collider3D>(c.entity);
            col.shape = ColliderShape3D::Mesh;
            col.mesh = c.meshId;
        } else if (physics) {
            world.remove<Collider3D>(c.entity);
            world.remove<RigidBody3D>(c.entity);
        }
        world.bump_revision(c.entity);
        // the occluder
        if (lg.occluders && !c.occluderMeshId.empty()) {
            if (!alive(world, c.occluderEntity)) c.occluderEntity = new_proxy_entity(world, "LevelOccluder", c.entity);
            Occluder& oc = world.add<Occluder>(c.occluderEntity);
            oc.shape = OccluderShape::Mesh;
            oc.mesh = c.occluderMeshId;
            world.bump_revision(c.occluderEntity);
        } else {
            drop_occluder(world, cache, c);
        }
    }

    // ---- one column
    static Cell* find_built(State& st, LevelCellCoord coord) {
        auto it = std::lower_bound(st.built.begin(), st.built.end(), coord,
                                   [](const Cell& c, LevelCellCoord k) { return c.coord < k; });
        return it != st.built.end() && it->coord == coord ? &*it : nullptr;
    }

    static Cell& insert_built(State& st, LevelCellCoord coord) {
        auto it = std::lower_bound(st.built.begin(), st.built.end(), coord,
                                   [](const Cell& c, LevelCellCoord k) { return c.coord < k; });
        it = st.built.insert(it, Cell{});
        it->coord = coord;
        return *it;
    }

    static const LevelCell* find_listed(const State& st, LevelCellCoord coord) {
        auto it = std::lower_bound(st.cells.begin(), st.cells.end(), coord,
                                   [](const LevelCell& c, LevelCellCoord k) { return c.coord < k; });
        return it != st.cells.end() && it->coord == coord ? &*it : nullptr;
    }

    // Builds the column and writes its meshes. Returns the error ("" = it worked); on an error the column keeps what it had.
    static std::string build_cell(World& world, Cache& cache, State& st, const LevelGeometry& lg, LevelCellCoord coord,
                                  bool physics) {
        const LevelCell* listed = find_listed(st, coord);
        Cell* existing = find_built(st, coord);
        if (!listed) {  // the document has nothing in this column any more
            if (existing) {
                retire_cell(world, cache, *existing);
                st.built.erase(st.built.begin() + (existing - st.built.data()));
            }
            return {};
        }
        // A fresh bake draws the column from its file; the live mesh is then only built for the collider and the occluder.
        const LevelBakeCell* baked = st.bakeFresh ? st.bake.find(coord.x, coord.z) : nullptr;
        if (baked && baked->file.empty()) baked = nullptr;
        const std::string picture = baked ? level_bake_file_path(lg.baked, baked->file) : std::string();
        const bool needLive = !baked || lg.occluders || (physics && lg.collision == LevelCollision::Mesh);
        if (baked && !needLive) {
            Cell& c = existing ? *existing : insert_built(st, coord);
            if (!c.meshId.empty()) {  // it was built live before: release it
                Cache::Grave g;
                g.meshes.push_back(c.meshId);
                cache.graves_.push_back(std::move(g));
            }
            c.meshId.clear();
            c.renderHash = 0;
            c.picture = picture;
            c.vertices = std::size_t(baked->vertices);
            c.triangles = std::size_t(baked->triangles);
            apply_cell(world, cache, st, c, lg, physics);
            return {};
        }
        ++st.cellBuilds;
        auto m = level_build_cell(st.doc, *listed);
        if (!m.ok()) return m.error().to_string();
        if (m->empty()) {  // everything in it was cut away
            if (existing) {
                retire_cell(world, cache, *existing);
                st.built.erase(st.built.begin() + (existing - st.built.data()));
            }
            return {};
        }
        const bool fresh = existing == nullptr;
        Cell& c = fresh ? insert_built(st, coord) : *existing;
        auto drop_fresh = [&]() {
            if (fresh) st.built.erase(st.built.begin() + (&c - st.built.data()));
        };
        // the picture and the floor
        const std::uint64_t h = hash_input(m->render);
        if (c.meshId.empty() || !world.meshes().find(c.meshId) || h != c.renderHash) {
            const std::string err = put_mesh(world, c.meshId, m->render);
            if (!err.empty()) {
                drop_fresh();
                return std::format("level column ({}, {}): {}", coord.x, coord.z, err);
            }
            c.renderHash = h;
            ++c.rebuilds;
        }
        c.vertices = m->vertices;
        c.triangles = m->triangles;
        c.picture = picture;
        // the occluder
        if (lg.occluders && !m->occluder.indices.empty()) {
            const std::uint64_t oh = hash_input(m->occluder);
            if (c.occluderMeshId.empty() || !world.meshes().find(c.occluderMeshId) || oh != c.occluderHash) {
                const std::string err = put_mesh(world, c.occluderMeshId, m->occluder);
                if (!err.empty()) {
                    c.occluderMeshId.clear();
                    c.occluderHash = 0;
                    return std::format("level column ({}, {}) occluder: {}", coord.x, coord.z, err);
                }
                c.occluderHash = oh;
            }
        } else {
            drop_occluder(world, cache, c);
        }
        apply_cell(world, cache, st, c, lg, physics);
        return {};
    }

    // ---- reading the document
    static void sorted_insert(std::vector<LevelCellCoord>& v, LevelCellCoord c) {
        auto it = std::lower_bound(v.begin(), v.end(), c);
        if (it == v.end() || !(*it == c)) v.insert(it, c);
    }

    static void reload(World& world, Cache& cache, State& st, const LevelGeometry& lg) {
        const std::string stamp = full_stamp(lg.document, lg.baked);
        const bool otherFile = lg.document != st.document;
        if (otherFile) retire_all(world, cache, st);
        st.document = lg.document;
        st.stamp = stamp;
        auto loaded = load_level_doc(lg.document);
        if (!loaded.ok()) {
            set_error(st, loaded.error().to_string());
            return;
        }
        auto cells = level_cells_of(*loaded);
        if (!cells.ok()) {
            set_error(st, std::format("{}: {}", lg.document, cells.error().to_string()));
            return;
        }
        // A new grid (cellSize) or slot table (materials) changes every column: the old columns go at once and the level is built again
        // like a new one, so no frame shows columns of the old grid next to columns of the new one.
        if (st.hasDoc && (loaded->cellSize != st.doc.cellSize || loaded->materials != st.doc.materials))
            retire_all(world, cache, st);
        BakeView bake = look_at_bake(lg, *loaded, *cells);
        set_bake_warning(st, bake.warning);
        const bool settingsChanged =
            st.hasDoc && (st.builtCollision != int(lg.collision) || st.builtOccluders != lg.occluders ||
                          st.builtBaked != lg.baked || st.bakeSig != bake.sig);
        st.bakeFresh = bake.fresh;
        st.bakeSig = bake.sig;
        st.builtBaked = lg.baked;
        st.bake = std::move(bake.manifest);
        if (st.hasDoc && *loaded == st.doc && !settingsChanged) {
            // the same document: nothing to rebuild, but a column that failed is tried again (the scene's budget may have room now)
            for (const LevelCellCoord& c : st.failed) sorted_insert(st.pending, c);
            if (!st.failed.empty()) st.error.clear();  // the next failure of a column is reported again
            st.failed.clear();
            if (st.pending.empty()) set_error(st, {});
            return;
        }
        std::vector<LevelCellCoord> dirty;
        if (!st.hasDoc || settingsChanged) {
            for (const LevelCell& c : *cells) dirty.push_back(c.coord);
        } else {
            dirty = level_dirty_cells(st.doc, *loaded);
        }
        st.doc = std::move(*loaded);
        st.cells = std::move(*cells);
        st.hasDoc = true;
        ++st.reloads;
        set_error(st, {});
        // the columns the document no longer has
        for (std::size_t i = 0; i < st.built.size();) {
            if (find_listed(st, st.built[i].coord)) {
                ++i;
                continue;
            }
            retire_cell(world, cache, st.built[i]);
            st.built.erase(st.built.begin() + std::ptrdiff_t(i));
        }
        // what is still to build: the old backlog, what failed (tried again at every edit), what the edit touched, what was never built
        std::vector<LevelCellCoord> pending;
        for (const LevelCellCoord& c : st.pending) sorted_insert(pending, c);
        for (const LevelCellCoord& c : st.failed) sorted_insert(pending, c);
        for (const LevelCellCoord& c : dirty) sorted_insert(pending, c);
        for (const LevelCell& c : st.cells)
            if (!find_built(st, c.coord)) sorted_insert(pending, c.coord);
        st.failed.clear();
        st.pending = std::move(pending);
        st.builtCollision = int(lg.collision);
        st.builtOccluders = lg.occluders;
    }

    static void update_one(World& world, Cache& cache, State& st, const LevelGeometry& lg, bool physics,
                           bool spendBudget) {
        const std::uint64_t rev = world.entity_revision(st.owner);
        const bool pollDue = cache.calls_ - st.lastPoll >= std::uint64_t(kLevelFilePollEvery);
        bool load = lg.document != st.document;
        if (!load && rev != st.ownerRevision && !st.document.empty()) {
            // The entity was edited (a drag of the level in the editor bumps the revision every frame): the file is read again only
            // when something that decides what is built differs from what was built, a column failed (an edit tries it again), or
            // the files' size or time changed.
            load = st.builtCollision != int(lg.collision) || st.builtOccluders != lg.occluders ||
                   st.builtBaked != lg.baked || !st.failed.empty() || full_stamp(st.document, lg.baked) != st.stamp;
        }
        if (!load && pollDue && !st.document.empty()) load = full_stamp(st.document, lg.baked) != st.stamp;
        if (pollDue || load) st.lastPoll = cache.calls_;
        if (lg.document.empty()) {
            if (!st.document.empty() || st.hasDoc) retire_all(world, cache, st);
            st.document.clear();
            st.stamp.clear();
            set_error(st, {});
            set_bake_warning(st, {});
            st.ownerRevision = rev;
            return;
        }
        if (load) reload(world, cache, st, lg);

        // the backlog, a deterministic number of columns per call
        // The first build of a level takes up to cache.firstBuildBudget columns per call (a level of a few hundred columns appears whole
        // in the call that finds it; a huge one does not freeze a frame for minutes), and the colliders appear together with the last
        // of them, not column by column.
        const bool firstBuild = !st.builtOnce;
        const std::size_t budget = firstBuild
                                       ? std::min(st.pending.size(), std::size_t(std::max(cache.firstBuildBudget, 1)))
                                       : (spendBudget ? std::size_t(std::max(cache.cellBudget, 1)) : std::size_t(0));
        const bool physicsNow = physics && (!firstBuild || st.pending.size() <= budget);
        std::size_t done = 0;
        while (done < budget && done < st.pending.size()) {
            const LevelCellCoord coord = st.pending[done];
            ++done;
            const std::string err = build_cell(world, cache, st, lg, coord, physicsNow);
            if (!err.empty()) {
                sorted_insert(st.failed, coord);
                set_error(st, err);
            }
        }
        st.pending.erase(st.pending.begin(), st.pending.begin() + std::ptrdiff_t(done));
        if (st.pending.empty() && st.hasDoc) st.builtOnce = true;

        // a column whose entity a script destroyed, or whose settings the component changed since it was applied
        const std::string key = settings_key(lg, physicsNow);
        const bool settingsDiffer = key != st.appliedKey;
        for (Cell& c : st.built) {
            if (c.meshId.empty() && c.picture.empty()) continue;
            if (settingsDiffer || !alive(world, c.entity)) apply_cell(world, cache, st, c, lg, physicsNow);
        }
        st.appliedKey = key;
        st.ownerRevision = world.entity_revision(st.owner);  // what the system itself wrote does not count as an edit
    }
};

const LevelGeometryCache::State* LevelGeometryCache::find(Entity owner) const {
    for (const State& s : states_)
        if (s.owner == owner) return &s;
    return nullptr;
}

const LevelGeometryCache::Cell* LevelGeometryCache::find_cell(Entity owner, std::int32_t x, std::int32_t z) const {
    const State* st = find(owner);
    if (!st) return nullptr;
    for (const Cell& c : st->built)
        if (c.coord.x == x && c.coord.z == z) return &c;
    return nullptr;
}

std::size_t LevelGeometryCache::total_cell_builds() const {
    std::size_t n = 0;
    for (const State& s : states_) n += std::size_t(s.cellBuilds);
    return n;
}

void LevelGeometryCache::clear() {
    states_.clear();
    graves_.clear();
    calls_ = 0;
}

void update_level_geometry(World& world, LevelGeometryCache& cache, bool spendBudget) {
    const TypeInfo* type = World::type_of_or_null<LevelGeometry>();
    if (!type || !World::type_of_or_null<MeshRenderer>())
        return;  // not in this player (the playable profile has no 3D meshes)
    ++cache.calls_;
    if (cache.states_.empty() && cache.graves_.empty() && world.count(type) == 0) return;
    LevelGeometrySystem::reap(world, cache);
    // A component that went (or is off), an entity that died: the columns go with it.
    for (std::size_t i = 0; i < cache.states_.size();) {
        State& st = cache.states_[i];
        const LevelGeometry* lg = alive(world, st.owner) ? world.get<LevelGeometry>(st.owner) : nullptr;
        if (lg && lg->enabled) {
            ++i;
            continue;
        }
        LevelGeometrySystem::retire_all(world, cache, st);
        cache.states_.erase(cache.states_.begin() + std::ptrdiff_t(i));
    }
    if (world.count(type) == 0) return;
    const bool physics = World::type_of_or_null<RigidBody3D>() && World::type_of_or_null<Collider3D>();
    for (Entity owner : world.entities_with(type)) {
        if (!alive(world, owner)) continue;
        const LevelGeometry* lg = world.get<LevelGeometry>(owner);
        if (!lg || !lg->enabled) continue;
        State* st = nullptr;
        for (State& s : cache.states_)
            if (s.owner == owner) st = &s;
        if (!st) {
            cache.states_.emplace_back();
            st = &cache.states_.back();
            st->owner = owner;
            st->lastPoll = cache.calls_;
        }
        LevelGeometrySystem::update_one(world, cache, *st, *lg, physics, spendBudget);
    }
}

}  // namespace fa
