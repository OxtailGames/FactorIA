// The World snapshot (fa/scene/world_snapshot.h): the World's own part (world.cpp) and the stores beside it, the full hash
// and the first difference between two snapshots.
#include "fa/scene/world_snapshot.h"

#include <algorithm>
#include <bit>
#include <map>

#include "fa/scene/ground_fx.h"
#include "fa/scene/terrain.h"
#include "fa/scene/voxel_volume.h"
#include "snapshot_world.h"

namespace fa {

namespace snap {

bool json_same(const Json& a, const Json& b) {
    if (a.type() != b.type()) return false;
    if (a.is_object()) {
        if (a.size() != b.size()) return false;
        for (auto i = a.begin(), j = b.begin(); i != a.end(); ++i, ++j)
            if (i.key() != j.key() || !json_same(i.value(), j.value())) return false;
        return true;
    }
    if (a.is_array()) {
        if (a.size() != b.size()) return false;
        for (std::size_t i = 0; i < a.size(); ++i)
            if (!json_same(a[i], b[i])) return false;
        return true;
    }
    if (a.is_number_float())
        return std::bit_cast<std::uint64_t>(a.get<double>()) == std::bit_cast<std::uint64_t>(b.get<double>());
    return a == b;
}

namespace {

// A hidden mesh id (MeshStore::create_hidden: the engine's presentation, ground marks) has 13 digits or more.
bool hidden_mesh(const std::string& id) { return id.size() >= 17; }

// ---- procedural meshes: copied when their version moved ----
struct MeshCopy {
    std::string id;
    std::shared_ptr<const MeshData> data;
    std::uint64_t version = 0;  // the version of the live entry that holds this data
};
struct MeshState {
    std::vector<MeshCopy> entries;  // sorted by id
    std::uint64_t next = 1;
};

// ---- terrain: copied when an edit moved one of its versions ----
struct TerrainKey {
    std::uint64_t id = 0, version = 0, holes = 0, splat0 = 0, splat1 = 0, serial0 = 0, serial1 = 0;
    bool operator==(const TerrainKey&) const = default;
};
TerrainKey key_of(const TerrainHeights& h) {
    return {h.id,
            h.version,
            h.holesVersion,
            h.splat[0].version,
            h.splat[1].version,
            h.splat[0].serial,
            h.splat[1].serial};
}
struct TerrainCopy {
    std::uint64_t entity = 0;
    std::unique_ptr<TerrainHeights> heights;  // with the id and the versions of the live ones
    std::string key, problem;
    bool loaded = false;
};

// ---- the stores that list the runtime state behind a component's shared pointer ----
template <class R>
struct OwnedState {
    std::vector<std::uint64_t> owners;        // in the store's order; 0 = the state of a component that is gone
    std::vector<std::unique_ptr<R>> orphans;  // the content of those, parallel to `owners`
};

}  // namespace
}  // namespace snap

struct WorldSnapshot::Impl {
    bool filled = false;
    std::uint64_t world = 0;  // MeshStore::serial() of the captured World
    snap::WorldState state;
    snap::ArrayStamps stamps;
    snap::MeshState meshes;
    std::vector<snap::TerrainCopy> terrains;  // sorted by entity
    std::unordered_map<std::uint64_t, ParticleEmitterState> particles;
    std::vector<WaterRippleRequest> ripples;
    std::uint64_t ripplesDropped = 0;
    WeatherStore weather;
    snap::OwnedState<Puppet2DRuntime> puppets;
    std::uint64_t puppetReleases = 0;
    snap::OwnedState<CharacterAppearanceRuntime> characters;
    std::unordered_map<std::uint32_t, CharacterRigMark> rigMarks;
    // Scratch.
    std::vector<std::pair<const void*, std::uint64_t>> owners;
};

struct SnapshotImplAccess {
    static WorldSnapshot::Impl* get(const WorldSnapshot& s) { return s.impl_.get(); }
    static WorldSnapshot::Impl& make(WorldSnapshot& s) {
        if (!s.impl_) s.impl_ = std::make_unique<WorldSnapshot::Impl>();
        return *s.impl_;
    }
};

namespace snap {

template <>
struct Access<MeshStore> {
    static void capture(const MeshStore& store, MeshState& out) {
        std::size_t n = 0;
        bool sameIds = true;
        for (const auto& [id, e] : store.entries_) {
            if (hidden_mesh(id)) continue;
            if (n >= out.entries.size() || out.entries[n].id != id) {
                sameIds = false;
                break;
            }
            ++n;
        }
        if (!sameIds || n != out.entries.size()) {
            std::vector<MeshCopy> next;
            for (const auto& [id, e] : store.entries_) {
                if (hidden_mesh(id)) continue;
                const auto it = std::lower_bound(out.entries.begin(), out.entries.end(), id,
                                                 [](const MeshCopy& c, const std::string& k) { return c.id < k; });
                if (it != out.entries.end() && it->id == id && it->data)
                    next.push_back(
                        {id, it->data, it->version});  // copied, not moved: the search goes on over the old list
                else
                    next.push_back({id, nullptr, 0});
            }
            out.entries = std::move(next);
        }
        std::size_t i = 0;
        for (const auto& [id, e] : store.entries_) {
            if (hidden_mesh(id)) continue;
            MeshCopy& c = out.entries[i++];
            if (c.data && c.version == e->version) continue;
            c.data = std::make_shared<const MeshData>(e->data);
            c.version = e->version;
        }
        out.next = store.next_;
    }

    static void restore(MeshState& in, MeshStore& store) {
        std::uint64_t floor = std::max(store.versionFloor_, store.highest_);
        for (const auto& [id, e] : store.entries_) floor = std::max(floor, e->version);
        for (const MeshCopy& c : in.entries) floor = std::max(floor, c.version);
        for (auto it = store.entries_.begin(); it != store.entries_.end();) {
            const bool kept = hidden_mesh(it->first) ||
                              std::binary_search(in.entries.begin(), in.entries.end(), MeshCopy{it->first, nullptr, 0},
                                                 [](const MeshCopy& a, const MeshCopy& b) { return a.id < b.id; });
            it = kept ? std::next(it) : store.entries_.erase(it);
        }
        for (MeshCopy& c : in.entries) {
            auto& live = store.entries_[c.id];
            if (live && live->version == c.version) continue;
            if (!live) {
                live = std::make_unique<MeshStore::Entry>();
                live->id = c.id;
            }
            live->data = *c.data;
            live->version = ++floor;  // a number nobody has seen: whoever keeps a copy takes it again
            c.version = live->version;
        }
        store.versionFloor_ = floor;
        store.next_ = in.next;
        store.totalVertices_ = store.totalIndices_ = 0;
        for (const auto& [id, e] : store.entries_) {
            store.totalVertices_ += e->data.vertex_count();
            store.totalIndices_ += e->data.indices.size();
        }
    }
};

template <>
struct Access<TerrainStore> {
    static void capture(const TerrainStore& store, std::vector<TerrainCopy>& out) {
        const std::lock_guard<std::mutex> lock(store.mutex_);
        const bool same = out.size() == store.entries_.size() &&
                          std::all_of(out.begin(), out.end(),
                                      [&](const TerrainCopy& c) { return store.entries_.contains(c.entity); });
        if (!same) {
            std::vector<TerrainCopy> next;
            next.reserve(store.entries_.size());
            for (const auto& [entity, e] : store.entries_) {
                TerrainCopy c;
                for (TerrainCopy& old : out)
                    if (old.entity == entity) c = std::move(old);
                c.entity = entity;
                next.push_back(std::move(c));
            }
            std::sort(next.begin(), next.end(),
                      [](const TerrainCopy& a, const TerrainCopy& b) { return a.entity < b.entity; });
            out = std::move(next);
        }
        for (TerrainCopy& c : out) {
            const TerrainStore::Entry& e = store.entries_.at(c.entity);
            if (!e.heights) {
                c.heights.reset();
            } else if (!c.heights || !(key_of(*e.heights) == key_of(*c.heights))) {
                if (!c.heights) c.heights = std::make_unique<TerrainHeights>();
                Access<TerrainHeights>::copy(*c.heights, *e.heights);
            }
            c.key = e.key;
            c.problem = e.problem;
            c.loaded = e.loaded;
        }
    }

    static void restore(const std::vector<TerrainCopy>& in, TerrainStore& store) {
        const std::lock_guard<std::mutex> lock(store.mutex_);
        // What was loaded since the capture is forgotten: it is read from its file again.
        std::erase_if(store.entries_, [&](const auto& entry) {
            return std::none_of(in.begin(), in.end(), [&](const TerrainCopy& c) { return c.entity == entry.first; });
        });
        for (const TerrainCopy& c : in) {
            TerrainStore::Entry& e = store.entries_[c.entity];
            if (!c.heights) {
                e.heights.reset();
            } else if (!e.heights || !(key_of(*e.heights) == key_of(*c.heights))) {
                // Other heights (loaded again, or put there by a command) stay as they are for whoever holds them.
                if (!e.heights || e.heights->id != c.heights->id) e.heights = std::make_shared<TerrainHeights>();
                Access<TerrainHeights>::rewind(*e.heights, *c.heights);
            }
            e.key = c.key;
            e.problem = c.problem;
            e.loaded = c.loaded;
        }
    }
};

template <>
struct Access<ParticleStore> {
    using States = std::unordered_map<std::uint64_t, ParticleEmitterState>;
    // Emitters that stay are assigned in place, so a warm snapshot allocates nothing.
    static void mirror(const States& from, States& to) {
        std::erase_if(to, [&](const auto& entry) { return !from.contains(entry.first); });
        for (const auto& [entity, state] : from) snap::assign(to[entity], state);
    }
    static void capture(const ParticleStore& store, States& out) { mirror(store.states_, out); }
    static void restore(const States& in, ParticleStore& store) { mirror(in, store.states_); }
};

template <>
struct Access<WaterRippleQueue> {
    static void capture(const WaterRippleQueue& q, std::vector<WaterRippleRequest>& requests, std::uint64_t& dropped) {
        const std::lock_guard<std::mutex> lock(q.mutex_);
        requests = q.requests_;
        dropped = q.dropped_;
    }
    static void restore(const std::vector<WaterRippleRequest>& requests, std::uint64_t dropped, WaterRippleQueue& q) {
        const std::lock_guard<std::mutex> lock(q.mutex_);
        q.requests_ = requests;
        q.dropped_ = dropped;
    }
};

namespace {

template <class C, class R>
void capture_owned(World& world, const std::vector<std::shared_ptr<R>>& all, OwnedState<R>& out,
                   std::vector<std::pair<const void*, std::uint64_t>>& owners) {
    owners.clear();
    if (!all.empty())
        world.each<C>([&](Entity e, C& c) {
            if (c.rt) owners.emplace_back(c.rt.get(), e.bits());
        });
    std::sort(owners.begin(), owners.end());
    out.owners.resize(all.size());
    out.orphans.resize(all.size());
    for (std::size_t i = 0; i < all.size(); ++i) {
        const void* rt = all[i].get();
        const auto it = std::lower_bound(owners.begin(), owners.end(), std::pair<const void*, std::uint64_t>{rt, 0});
        const bool owned = it != owners.end() && it->first == rt;
        out.owners[i] = owned ? it->second : 0;
        if (owned) {
            out.orphans[i].reset();
        } else {
            if (!out.orphans[i]) out.orphans[i] = std::make_unique<R>();
            snap::assign(*out.orphans[i], *all[i]);
        }
    }
}

// The list is rebuilt from the objects the restored components hold.
template <class C, class R>
void restore_owned(World& world, const OwnedState<R>& in, std::vector<std::shared_ptr<R>>& all) {
    std::vector<std::shared_ptr<R>> next;
    next.reserve(in.owners.size());
    for (std::size_t i = 0; i < in.owners.size(); ++i) {
        if (in.owners[i] != 0) {
            if (const C* c = world.get<C>(Entity::from_bits(in.owners[i])); c && c->rt) next.push_back(c->rt);
        } else if (in.orphans[i]) {
            auto orphan = std::make_shared<R>();
            snap::assign(*orphan, *in.orphans[i]);
            next.push_back(std::move(orphan));
        }
    }
    all = std::move(next);
}

const ComponentPool* voxel_pool(const WorldState& s) {
    const TypeInfo* t = TypeRegistry::global().of<VoxelVolume>();
    return t && t->id < s.pools.size() ? s.pools[t->id].get() : nullptr;
}

// The skid marks are presentation and are not captured: a restore to an earlier time cuts off what was drawn after it.
void trim_ground(World& world, const WorldState& in) {
    GroundFx& fx = world.ground_fx();
    const DVec3 change = in.origin - world.origin();
    if (change.x != 0.0 || change.y != 0.0 || change.z != 0.0) fx.shift(to_vec3(change));
    if (in.time >= world.time()) return;
    fx.sprays.clear();
    std::erase_if(fx.marks, [&](const std::unique_ptr<GroundMark>& m) {
        if (std::erase_if(m->points, [&](const GroundMarkPoint& p) { return p.born > in.time; }) == 0) return false;
        m->dirty = true;
        if (m->points.size() >= 2) {
            m->oldest = m->newest = m->points.front().born;
            for (const GroundMarkPoint& p : m->points) {
                m->oldest = std::min(m->oldest, p.born);
                m->newest = std::max(m->newest, p.born);
            }
            return false;
        }
        if (!m->mesh.empty()) (void)world.meshes().destroy(m->mesh);
        return true;
    });
}

// ---- the hash ----

// Names of the entities of a snapshot for the report: "entity 'hero' (#3)".
struct Names {
    std::map<std::uint32_t, std::string> ids;
    explicit Names(const WorldState& s, bool wanted) {
        if (wanted)
            for (const auto& [id, e] : s.ids) ids.emplace(e.index, id);
    }
    std::string of(std::uint64_t bits) const {
        const std::uint32_t index = Entity::from_bits(bits).index;
        const auto it = ids.find(index);
        return "entity " + (it == ids.end() ? std::string() : "'" + it->second + "' ") + "(#" + std::to_string(index) +
               ")";
    }
};

template <class T>
void value(StateWriter& w, std::string_view name, const T& v) {
    const auto scope = w.field(name);
    snap::describe(w, v);
}

template <class R>
void describe_owned(StateWriter& w, const OwnedState<R>& s) {
    w.count(s.owners.size());
    for (std::size_t i = 0; i < s.owners.size(); ++i) {
        const auto scope = w.index(i);
        value(w, "owner", s.owners[i]);
        if (s.orphans[i]) value(w, "state", *s.orphans[i]);
    }
}

void describe_snapshot(StateWriter& w, const WorldSnapshot::Impl& s) {
    const WorldState& st = s.state;
    const Names names(st, w.recording());
    value(w, "frame", st.frame);
    value(w, "time", st.time);
    value(w, "sceneGeneration", st.sceneGeneration);
    value(w, "scenePath", st.scenePath);
    value(w, "rng", st.rng);
    value(w, "origin", st.origin);
    value(w, "rebaseCount", st.rebaseCount);
    value(w, "vfxLive", st.vfxLive);
    value(w, "aliveCount", st.aliveCount);
    value(w, "autoId", st.autoId);
    value(w, "freeSlots", st.freeIndices);
    value(w, "pendingDestroy", st.pending);
    {
        const auto scope = w.field("slot");
        w.count(st.slots.size());
        for (std::size_t i = 0; i < st.slots.size(); ++i) {
            const auto item = w.index(i);
            const WorldSlot& slot = st.slots[i];
            value(w, "generation", slot.generation);
            value(w, "alive", slot.alive);
            value(w, "pending", slot.pending);
            value(w, "pendingTree", slot.pendingTree);
            value(w, "onBone", slot.onBone);
            value(w, "teleports", slot.teleports);
            value(w, "parent", slot.parent);
            value(w, "children", slot.children);
        }
    }
    value(w, "ids", st.ids);
    value(w, "layoutOffsets", st.layoutOffsets);
    value(w, "motionPoses", st.motionPoses);
    value(w, "boneFrames", st.boneFrames);
    value(w, "boneDependents", st.boneDependents);
    value(w, "settings", st.settings);
    value(w, "events", st.events);
    value(w, "feel", st.feel);
    value(w, "interpolation", st.interp);
    value(w, "boneTargets", st.boneTargets);
    value(w, "tooltip", st.tooltip);

    // Components by type name (type ids differ between runs), each pool in its iteration order.
    std::map<std::string_view, const ComponentPool*> pools;
    for (const auto& pool : st.pools)
        if (pool && pool->size() != 0) pools.emplace(pool->type().name, pool.get());
    for (const auto& [type, pool] : pools) {
        const std::vector<Entity> entities = pool->entities();
        {
            const auto scope = w.field(type);
            w.count(entities.size());
        }
        for (const Entity e : entities) {
            std::string label = w.recording() ? names.of(e.bits()) : std::string();
            if (w.recording()) label.append(" ").append(type);
            const auto scope = w.field(label);
            const std::uint64_t bits = e.bits();
            w.leaf(&bits, sizeof bits, [] { return std::string("present"); });
            describe_component(w, pool->type(), pool->get(e));
        }
    }

    {
        const auto scope = w.field("meshes");
        value(w, "next", s.meshes.next);
        w.count(s.meshes.entries.size());
        for (const MeshCopy& c : s.meshes.entries) {
            const auto item = w.key(c.id);
            value(w, "id", c.id);
            snap::describe(w, *c.data);
        }
    }
    w.count(s.terrains.size());
    for (const TerrainCopy& t : s.terrains) {
        const auto scope = w.field(w.recording() ? "terrain of " + names.of(t.entity) : std::string());
        value(w, "entity", t.entity);
        value(w, "key", t.key);
        value(w, "problem", t.problem);
        value(w, "loaded", t.loaded);
        value(w, "present", t.heights != nullptr);
        if (!t.heights) continue;
        const TerrainHeights& h = *t.heights;
        value(w, "samples", h.samples);
        value(w, "eightBit", h.eightBit);
        value(w, "heights", h.data);
        value(w, "holes", h.holes);
        for (const TerrainSplat& splat : h.splat) {
            const auto item = w.field("splat");
            value(w, "size", splat.size);
            value(w, "rgba", splat.rgba);
        }
    }
    {
        std::vector<std::uint64_t> emitters;
        emitters.reserve(s.particles.size());
        for (const auto& [entity, state] : s.particles) emitters.push_back(entity);
        std::sort(emitters.begin(), emitters.end());
        w.count(emitters.size());
        for (const std::uint64_t entity : emitters) {
            const auto scope = w.field(w.recording() ? "particles of " + names.of(entity) : std::string());
            value(w, "entity", entity);
            snap::describe(w, s.particles.at(entity));
        }
    }
    value(w, "waterRipples", s.ripples);
    value(w, "waterRipplesDropped", s.ripplesDropped);
    value(w, "weather", s.weather);
    {
        const auto scope = w.field("puppets");
        describe_owned(w, s.puppets);
        value(w, "releases", s.puppetReleases);
    }
    {
        const auto scope = w.field("characters");
        describe_owned(w, s.characters);
        value(w, "rigMarks", s.rigMarks);
    }
}

}  // namespace
}  // namespace snap

WorldSnapshot::WorldSnapshot() = default;
WorldSnapshot::~WorldSnapshot() = default;
WorldSnapshot::WorldSnapshot(WorldSnapshot&&) noexcept = default;
WorldSnapshot& WorldSnapshot::operator=(WorldSnapshot&&) noexcept = default;

bool WorldSnapshot::empty() const { return !impl_ || !impl_->filled; }

std::size_t WorldSnapshot::bytes() const {
    if (empty()) return 0;
    const Impl& s = *impl_;
    std::size_t n = sizeof(Impl) + s.state.slots.size() * sizeof(WorldSlot);
    for (const auto& pool : s.state.pools)
        if (pool) n += pool->size() * pool->type().size;
    for (const snap::TerrainCopy& t : s.terrains) {
        if (!t.heights) continue;
        n += t.heights->data.size() * sizeof(std::uint16_t) + t.heights->holes.size();
        for (const TerrainSplat& splat : t.heights->splat) n += splat.rgba.size();
    }
    for (const auto& [entity, p] : s.particles) n += sizeof(p) + p.sim.particles.size() * sizeof(Particle);
    return n;
}

void capture(const World& world, WorldSnapshot& out) {
    WorldSnapshot::Impl& s = SnapshotImplAccess::make(out);
    World& live = const_cast<World&>(world);  // each() has no const form; nothing below writes to the World
    if (s.world != world.meshes().serial()) {
        // Another World: nothing it holds can be taken for unchanged.
        s.meshes = {};
        s.terrains.clear();
        s.stamps.clear();
        s.world = world.meshes().serial();
    }
    snap::Access<World>::capture(world, s.state, s.stamps);
    if (const ComponentPool* pool = snap::voxel_pool(s.state))
        live.each<VoxelVolume>([&](Entity e, VoxelVolume& v) {
            if (auto* copy = static_cast<VoxelVolume*>(pool->get(e))) snap::voxel_runtime_follow(v, *copy);
        });
    snap::Access<MeshStore>::capture(world.meshes(), s.meshes);
    snap::Access<TerrainStore>::capture(world.terrain(), s.terrains);
    snap::Access<ParticleStore>::capture(world.particles(), s.particles);
    snap::Access<WaterRippleQueue>::capture(water_ripple_queue(world), s.ripples, s.ripplesDropped);
    snap::assign(s.weather, weather_store(world));
    const Puppet2DStore& puppets = puppet2d_store(world);
    snap::capture_owned<Puppet2D>(live, puppets.all, s.puppets, s.owners);
    s.puppetReleases = puppets.releases;
    const CharacterAppearanceStore& characters = character_appearance_store(world);
    snap::capture_owned<CharacterAppearance>(live, characters.all, s.characters, s.owners);
    snap::assign(s.rigMarks, characters.rigMarks);
    s.filled = true;
}

Result<void> restore(const WorldSnapshot& snapshot, World& world) {
    WorldSnapshot::Impl* s = SnapshotImplAccess::get(snapshot);
    if (!s || !s->filled)
        return make_error("cannot restore: the WorldSnapshot holds nothing",
                          "Call fa::capture(world, snapshot) first.");
    if (s->world != world.meshes().serial())
        return make_error("cannot restore: the WorldSnapshot was captured from another World",
                          "Restore it into the World it was captured from.");
    snap::trim_ground(world, s->state);
    snap::Access<World>::restore(s->state, world, s->stamps);
    snap::Access<MeshStore>::restore(s->meshes, world.meshes());
    snap::Access<TerrainStore>::restore(s->terrains, world.terrain());
    snap::Access<ParticleStore>::restore(s->particles, world.particles());
    snap::Access<WaterRippleQueue>::restore(s->ripples, s->ripplesDropped, water_ripple_queue(world));
    snap::assign(weather_store(world), s->weather);
    Puppet2DStore& puppets = puppet2d_store(world);
    snap::restore_owned<Puppet2D>(world, s->puppets, puppets.all);
    puppets.releases = static_cast<std::size_t>(s->puppetReleases);
    CharacterAppearanceStore& characters = character_appearance_store(world);
    snap::restore_owned<CharacterAppearance>(world, s->characters, characters.all);
    snap::assign(characters.rigMarks, s->rigMarks);
    if (const ComponentPool* pool = snap::voxel_pool(s->state))
        world.each<VoxelVolume>([&](Entity e, VoxelVolume& v) {
            if (const auto* copy = static_cast<const VoxelVolume*>(pool->get(e))) snap::voxel_runtime_follow(*copy, v);
            snap::voxel_runtime_skip_undone(v);
        });
    snap::Access<World>::restore_origin(s->state, world);
    return {};
}

std::uint64_t world_full_hash(const WorldSnapshot& snapshot) {
    const WorldSnapshot::Impl* s = SnapshotImplAccess::get(snapshot);
    if (!s || !s->filled) return 0;
    snap::StateWriter w;
    snap::describe_snapshot(w, *s);
    return w.hash();
}

std::uint64_t world_full_hash(const World& world) {
    WorldSnapshot s;
    capture(world, s);
    return world_full_hash(s);
}

std::string first_difference(const WorldSnapshot& a, const WorldSnapshot& b) {
    if (a.empty() || b.empty()) return a.empty() == b.empty() ? "" : "one of the two snapshots holds nothing";
    std::vector<snap::StateWriter::Leaf> x, y;
    snap::StateWriter wx(&x), wy(&y);
    snap::describe_snapshot(wx, *SnapshotImplAccess::get(a));
    snap::describe_snapshot(wy, *SnapshotImplAccess::get(b));
    for (std::size_t i = 0; i < x.size() && i < y.size(); ++i) {
        if (x[i].path != y[i].path)
            return "the two hold different things from here: " + x[i].path + " (" + x[i].text + ") in the first, " +
                   y[i].path + " (" + y[i].text + ") in the second";
        if (x[i].hash != y[i].hash) return x[i].path + ": " + x[i].text + " != " + y[i].text;
    }
    if (x.size() != y.size()) {
        const auto& longer = x.size() > y.size() ? x : y;
        return "only one snapshot holds " + longer[std::min(x.size(), y.size())].path;
    }
    return "";
}

}  // namespace fa
