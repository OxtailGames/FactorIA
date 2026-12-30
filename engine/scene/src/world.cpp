#include "fa/scene/world.h"

#include <algorithm>
#include <array>
#include <atomic>
#include <cmath>
#include <cstring>
#include <format>
#include <mutex>
#include <thread>
#include <unordered_map>
#include <utility>

#include "component_pool.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/scene/ground_fx.h"
#include "fa/scene/particle_store.h"
#include "fa/scene/character_appearance.h"
#include "fa/scene/puppet2d.h"
#include "fa/scene/water.h"
#include "fa/scene/weather.h"
#include "fa/scene/xr_origin.h"
#include "fa/scene/terrain.h"
#include "fa/scene/ui_rect.h"
#include "snapshot_world.h"

namespace fa {

namespace {

// Euler angles (pitch, yaw, roll degrees) of a rotation matrix built as Ry * Rx * Rz.
Vec3 euler_from_rotation(const Mat4& m) {
    auto r = [&](int row, int col) { return m.at(col, row); };
    float sinPitch = clamp(-r(1, 2), -1.0f, 1.0f);
    float pitch = det::asin(sinPitch), yaw, roll;
    if (std::fabs(sinPitch) < 0.9999f) {
        yaw = det::atan2(r(0, 2), r(2, 2));
        roll = det::atan2(r(1, 0), r(1, 1));
    } else {  // gimbal lock: fold roll into yaw
        yaw = det::atan2(-r(2, 0), r(0, 0));
        roll = 0.0f;
    }
    return {degrees(pitch), degrees(yaw), degrees(roll)};
}

// Splits a TRS matrix into position / euler degrees / scale. Exact for TRS matrices;
// shear (from non-uniform parent scale combined with rotation) is dropped.
void decompose(const Mat4& m, Vec3& position, Vec3& euler, Vec3& scale) {
    position = m.translation();
    Vec3 cx{m.at(0, 0), m.at(0, 1), m.at(0, 2)};
    Vec3 cy{m.at(1, 0), m.at(1, 1), m.at(1, 2)};
    Vec3 cz{m.at(2, 0), m.at(2, 1), m.at(2, 2)};
    scale = {length(cx), length(cy), length(cz)};
    // A negative determinant means a mirror: attribute it to the x scale.
    if (dot(cross(cx, cy), cz) < 0) scale.x = -scale.x;
    Mat4 rot;
    auto put = [&](int col, Vec3 v, float s) {
        if (std::fabs(s) < kEpsilon) return;
        rot.at(col, 0) = v.x / s;
        rot.at(col, 1) = v.y / s;
        rot.at(col, 2) = v.z / s;
    };
    put(0, cx, scale.x);
    put(1, cy, scale.y);
    put(2, cz, scale.z);
    euler = euler_from_rotation(rot);
}

Mat4 compose_bone_frame(const Mat4& target, const World::BoneFrame& f, const FeelPose* pose) {
    Vec3 offset = f.offset, rotation = f.rotation, scale = f.scale;
    if (pose) {  // the visual pose of game feel moves the attached entity about its place
        offset = offset + pose->position;
        rotation = rotation + pose->rotation;
        scale = scale * pose->scale;
    }
    const Mat4 bone = target * f.bone;
    if (f.inheritScale) return bone * Mat4::trs(offset, rotation, scale);
    // The place keeps the bone's scale (the hand of a giant is far from its wrist); the axes lose it.
    Mat4 m = bone * Mat4::trs(offset, rotation, {1.0f, 1.0f, 1.0f});
    Vec3 x{m.at(0, 0), m.at(0, 1), m.at(0, 2)}, y{m.at(1, 0), m.at(1, 1), m.at(1, 2)},
        z{m.at(2, 0), m.at(2, 1), m.at(2, 2)};
    // A bone scaled to nothing (to hide a hand) has no axes to keep: the turn is then the target's, without the bone's.
    if (length(x) < kEpsilon || length(y) < kEpsilon || length(z) < kEpsilon) {
        const Mat4 t = target * Mat4::trs(offset, rotation, {1.0f, 1.0f, 1.0f});
        x = {t.at(0, 0), t.at(0, 1), t.at(0, 2)};
        y = {t.at(1, 0), t.at(1, 1), t.at(1, 2)};
        z = {t.at(2, 0), t.at(2, 1), t.at(2, 2)};
    }
    const bool mirrored = dot(cross(x, y), z) < 0.0f;
    x = normalize(x);
    y = normalize(y - x * dot(x, y));
    const Vec3 third = mirrored ? cross(y, x) : cross(x, y);
    const Vec3 axes[3] = {x * scale.x, y * scale.y, third * scale.z};
    for (int i = 0; i < 3; ++i) {
        m.at(i, 0) = axes[i].x;
        m.at(i, 1) = axes[i].y;
        m.at(i, 2) = axes[i].z;
    }
    return m;
}

}  // namespace

struct World::Impl {
    using Slot = WorldSlot;
    std::uint64_t revClock = 0;
    std::uint64_t listClock = 0;  // World::list_revision()
    bool unedited = false;        // World::unedited

    // The hierarchy cache (docs/design/ARCHITECTURE_CORE.md, "The hierarchy cache"): per entity index, the world matrix and the
    // "active in hierarchy" answer, each with a valid bit. Invariant: a valid entry has valid ancestors, so an
    // invalidation stops at the first entry that is already invalid. Writers (a mutable access to Transform or
    // EntityInfo, set_parent, set_active, create) run on one thread at a time and never while jobs read the world;
    // readers may be on several threads: a valid entry is read without a lock (acquire), a missing one is filled under
    // `hlock` and published with a release store.
    static constexpr std::uint8_t kWorldValid = 1;
    static constexpr std::uint8_t kActiveValid = 2;
    static constexpr std::uint8_t kActiveValue = 4;
    struct HState {
        std::atomic<std::uint8_t> v{0};
        HState() = default;
        HState(const HState& o) : v(o.v.load(std::memory_order_relaxed)) {}
    };
    struct SpinLock {
        std::atomic_flag flag;
        void lock() {
            while (flag.test_and_set(std::memory_order_acquire)) std::this_thread::yield();
        }
        void unlock() { flag.clear(std::memory_order_release); }
    };
    mutable std::vector<HState> hstate;  // same size as `slots`
    mutable std::vector<Mat4> hworld;    // same size as `slots`
    mutable SpinLock hlock;
    mutable std::vector<Entity> hchain;  // scratch of the fill, under hlock
    std::atomic<std::uint64_t> hversion{0};
    // World::ui_layout_offset: entity bits -> where the UI layout put the entity. Written on the main thread only.
    std::unordered_map<std::uint64_t, Vec2> layoutOffsets;
    std::unordered_map<std::uint64_t, UiMotionPose> motionPoses;  // World::ui_motion_pose
    // World::set_bone_frame: entity bits -> its frame, and target index -> the entities that hang from it.
    std::unordered_map<std::uint64_t, BoneFrame> boneFrames;
    std::unordered_map<std::uint32_t, std::vector<Entity>> boneDependents;

    const BoneFrame* bone_frame_of(Entity e) const {
        if (!slots[e.index].onBone) return nullptr;
        const auto it = boneFrames.find(e.bits());
        return it == boneFrames.end() ? nullptr : &it->second;
    }
    Entity transform_parent(Entity e) const {
        if (const BoneFrame* f = bone_frame_of(e)) return f->target;
        return slots[e.index].parent;
    }
    void drop_bone_frame(Entity e) {
        const auto it = boneFrames.find(e.bits());
        if (it == boneFrames.end()) return;
        if (const auto d = boneDependents.find(it->second.target.index); d != boneDependents.end()) {
            std::erase(d->second, e);
            if (d->second.empty()) boneDependents.erase(d);
        }
        boneFrames.erase(it);
        slots[e.index].onBone = false;
        dirty_world(e);
    }
    // After the parent or the target of `e` changed: when its matrix now depends on itself, the frames on that loop are
    // dropped (the hierarchy alone has no loop, so there is at least one).
    void break_bone_cycle(Entity e) {
        if (boneFrames.empty()) return;
        std::vector<Entity> path{e};
        for (Entity cur = transform_parent(e); !cur.is_null() && path.size() <= slots.size();
             cur = transform_parent(cur)) {
            if (cur == e) {
                for (Entity x : path) drop_bone_frame(x);
                return;
            }
            path.push_back(cur);
        }
    }

    std::vector<Slot> slots;
    std::vector<std::uint32_t> freeIndices;
    std::uint32_t slotFloor = 0;  // set_canonical_slots
    bool slotFloorFresh = false;  // no clear() since it was set
    std::size_t aliveCount = 0;
    std::vector<std::unique_ptr<ComponentPool>> pools;  // indexed by TypeId
    ComponentPool* infoPool = nullptr;
    ComponentPool* transformPool = nullptr;
    std::unordered_map<std::string, Entity> ids;
    std::uint64_t autoId = 1;
    std::vector<Entity> pending;
    std::vector<std::pair<int, EntityCallback>> observers;
    struct RemovalObserver {
        int id;
        TypeId type;
        EntityCallback cb;
    };
    std::vector<RemovalObserver> removalObservers;
    int nextObserver = 1;
    bool flushing = false;

    ComponentPool& pool(const TypeInfo& t) {
        if (pools.size() <= t.id) pools.resize(std::size_t(t.id) + 1);
        if (!pools[t.id]) pools[t.id] = std::make_unique<ComponentPool>(t);
        return *pools[t.id];
    }
    const ComponentPool* find_pool(const TypeInfo& t) const {
        return t.id < pools.size() ? pools[t.id].get() : nullptr;
    }
    bool alive(Entity e) const {
        return e.index < slots.size() && slots[e.index].alive && slots[e.index].generation == e.generation;
    }
    EntityInfo& info(Entity e) const { return *static_cast<EntityInfo*>(infoPool->get(e)); }
    // Removes the id from the lookup table, but only if it still maps to `e` (a destroyed entity's id may already
    // belong to a newer entity).
    void unregister_id(Entity e) {
        auto it = ids.find(info(e).id);
        if (it != ids.end() && it->second == e) ids.erase(it);
    }
    bool pending_destroy(Entity e) const { return alive(e) && slots[e.index].pendingTree; }

    // Clears `bit` of the entry of `idx` and of every descendant whose entry has it (the others have it clear already).
    void invalidate(std::uint32_t idx, std::uint8_t bit) {
        if (idx >= hstate.size()) return;
        const std::uint8_t clearMask = bit == kActiveValid ? std::uint8_t(kActiveValid | kActiveValue) : bit;
        if (!(hstate[idx].v.load(std::memory_order_relaxed) & bit))
            return;  // dropped already, and so is what hangs below it
        if (!(hstate[idx].v.fetch_and(std::uint8_t(~clearMask), std::memory_order_relaxed) & bit)) return;
        hversion.fetch_add(1, std::memory_order_relaxed);
        thread_local std::vector<std::uint32_t> stack;  // scratch: no allocation per call
        stack.clear();
        auto visit_children = [&](std::uint32_t i) {
            for (Entity c : slots[i].children)
                if (hstate[c.index].v.load(std::memory_order_relaxed) & bit) stack.push_back(c.index);
            if (bit != kWorldValid || boneDependents.empty()) return;  // what hangs from a bone of `i` follows it too
            if (const auto d = boneDependents.find(i); d != boneDependents.end())
                for (Entity c : d->second)
                    if (hstate[c.index].v.load(std::memory_order_relaxed) & bit) stack.push_back(c.index);
        };
        visit_children(idx);
        while (!stack.empty()) {
            std::uint32_t i = stack.back();
            stack.pop_back();
            hstate[i].v.fetch_and(std::uint8_t(~clearMask), std::memory_order_relaxed);
            visit_children(i);
        }
    }
    void dirty_world(Entity e) { invalidate(e.index, kWorldValid); }
    void dirty_active(Entity e) { invalidate(e.index, kActiveValid); }

    // The position a local matrix is built with: Transform.position plus the UI layout offset (World::ui_layout_offset).
    Vec3 effective_position(Entity e, Vec3 position) const {
        if (!layoutOffsets.empty())
            if (const auto it = layoutOffsets.find(e.bits()); it != layoutOffsets.end()) {
                position.x += it->second.x;
                position.y += it->second.y;
            }
        if (!motionPoses.empty())
            if (const auto it = motionPoses.find(e.bits()); it != motionPoses.end()) {
                position.x += it->second.offset.x;
                position.y += it->second.offset.y;
            }
        return position;
    }

    Mat4 local_matrix(Entity e) const {
        const auto* t = static_cast<const Transform*>(transformPool->get(e));
        Vec3 scale = t->scale;
        if (!motionPoses.empty())
            if (const auto it = motionPoses.find(e.bits()); it != motionPoses.end()) {
                scale.x *= it->second.scale.x;
                scale.y *= it->second.scale.y;
            }
        return Mat4::trs(effective_position(e, t->position), t->rotation, scale);
    }

    // parent's world matrix * local TRS, down from the root (the one definition of world_matrix).
    Mat4 world_cached(Entity e) const {
        if (hstate[e.index].v.load(std::memory_order_acquire) & kWorldValid) return hworld[e.index];
        std::lock_guard<SpinLock> lock(hlock);
        hchain.clear();
        Entity cur = e;
        for (; !cur.is_null(); cur = transform_parent(cur)) {
            if (hstate[cur.index].v.load(std::memory_order_acquire) & kWorldValid) break;
            hchain.push_back(cur);
        }
        const Mat4* base = cur.is_null() ? nullptr : &hworld[cur.index];
        for (auto it = hchain.rbegin(); it != hchain.rend(); ++it) {
            if (const BoneFrame* f = bone_frame_of(*it)) {
                hworld[it->index] = compose_bone_frame(base ? *base : Mat4::identity(), *f, nullptr);
            } else {
                const Mat4 local = local_matrix(*it);
                hworld[it->index] = base ? *base * local : local;
            }
            hstate[it->index].v.fetch_or(kWorldValid, std::memory_order_release);
            base = &hworld[it->index];
        }
        return hworld[e.index];
    }

    bool active_cached(Entity e) const {
        std::uint8_t s = hstate[e.index].v.load(std::memory_order_acquire);
        if (s & kActiveValid) return (s & kActiveValue) != 0;
        std::lock_guard<SpinLock> lock(hlock);
        hchain.clear();
        Entity cur = e;
        for (; !cur.is_null(); cur = slots[cur.index].parent) {
            if (hstate[cur.index].v.load(std::memory_order_acquire) & kActiveValid) break;
            hchain.push_back(cur);
        }
        bool value = cur.is_null() ? true : (hstate[cur.index].v.load(std::memory_order_acquire) & kActiveValue) != 0;
        for (auto it = hchain.rbegin(); it != hchain.rend(); ++it) {
            value = value && info(*it).active;
            hstate[it->index].v.fetch_or(std::uint8_t(kActiveValid | (value ? kActiveValue : 0)),
                                         std::memory_order_release);
        }
        return value;
    }

    // What hangs from a bone of something disabled is disabled too, like the children of a disabled parent. Outside the
    // cache: the chain of `e` and the chains of the targets of the attachments on it, each target looked at once (targets
    // and parents together may loop, which the places alone cannot).
    bool targets_active(Entity e) const {
        std::array<Entity, 32> todo{e};
        std::size_t count = 1;
        for (std::size_t next = 0; next < count; ++next)
            for (Entity x = todo[next]; !x.is_null(); x = slots[x.index].parent) {
                const BoneFrame* f = bone_frame_of(x);
                if (!f || !alive(f->target)) continue;
                if (!active_cached(f->target)) return false;
                const auto end = todo.begin() + std::ptrdiff_t(count);
                if (count < todo.size() && std::find(todo.begin(), end, f->target) == end) todo[count++] = f->target;
            }
        return true;
    }
};

World::World()
    : impl_(std::make_unique<Impl>()), particles_(std::make_unique<ParticleStore>()),
      groundFx_(std::make_unique<GroundFx>()), puppets2d_(std::make_unique<Puppet2DStore>()),
      weather_(std::make_unique<WeatherStore>()), waterRipples_(std::make_unique<WaterRippleQueue>()),
      characterAppearances_(std::make_unique<CharacterAppearanceStore>()), terrain_(std::make_unique<TerrainStore>()) {
    ensure_builtin_components();
    impl_->infoPool = &impl_->pool(type_of<EntityInfo>());
    impl_->transformPool = &impl_->pool(type_of<Transform>());
}

World::~World() {
    impl_->observers.clear();  // don't call observers while the world is torn down
    impl_->removalObservers.clear();
    for (auto& p : impl_->pools)
        if (p) p->clear();
}

// ------------------------------------------------------------- entities --
Entity World::create(std::string_view name, std::string_view id) {
    Impl& d = *impl_;
    Entity e;
    if (!d.freeIndices.empty()) {
        e.index = d.freeIndices.back();
        d.freeIndices.pop_back();
        e.generation = d.slots[e.index].generation;
    } else {
        e.index = std::uint32_t(d.slots.size());
        e.generation = d.slotFloor;
        d.slots.emplace_back().generation = d.slotFloor;
        d.hstate.emplace_back();
        d.hworld.emplace_back();
    }
    d.hstate[e.index].v.store(0, std::memory_order_relaxed);  // a reused index starts with nothing cached
    Impl::Slot& slot = d.slots[e.index];
    slot.alive = true;
    slot.pending = false;
    slot.pendingTree = false;
    slot.parent = kNullEntity;
    slot.children.clear();
    slot.revision = ++d.revClock;
    ++d.listClock;
    ++d.aliveCount;

    std::string finalId;
    if (id.empty()) {
        do {
            finalId = "e" + std::to_string(d.autoId++);
        } while (d.ids.count(finalId));
    } else {
        finalId = std::string(id);
        for (int n = 2; d.ids.count(finalId); ++n) finalId = std::string(id) + "_" + std::to_string(n);
    }
    d.ids[finalId] = e;

    auto* inf = static_cast<EntityInfo*>(d.infoPool->add(e));
    inf->id = std::move(finalId);
    inf->name = std::string(name);
    d.transformPool->add(e);
    return e;
}

bool World::alive(Entity e) const { return impl_->alive(e); }

std::uint64_t World::entity_revision(Entity e) const { return impl_->alive(e) ? impl_->slots[e.index].revision : 0; }

void World::bump_revision(Entity e) {
    if (impl_->alive(e) && !impl_->unedited) impl_->slots[e.index].revision = ++impl_->revClock;
}

bool World::set_unedited(bool on) { return std::exchange(impl_->unedited, on); }

bool World::pending_destroy(Entity e) const { return impl_->pending_destroy(e); }

std::uint64_t World::revision() const { return impl_->revClock; }

std::uint64_t World::list_revision() const { return impl_->listClock; }

std::size_t World::entity_count() const { return impl_->aliveCount; }

std::size_t World::index_bound() const { return impl_->slots.size(); }

std::vector<Entity> World::entities() const { return impl_->infoPool->entities(); }

void World::destroy(Entity e) {
    if (!alive(e)) return;
    Impl::Slot& s = impl_->slots[e.index];
    if (s.pending) return;
    s.pending = true;
    ++impl_->listClock;
    impl_->pending.push_back(e);
    // The entity (and its children) stop being findable right away and their ids become reusable; the memory and
    // components live until flush() so systems can keep iterating.
    std::vector<Entity> subtree{e};
    for (std::size_t i = 0; i < subtree.size(); ++i)
        for (Entity c : impl_->slots[subtree[i].index].children) subtree.push_back(c);
    for (Entity x : subtree) {
        impl_->unregister_id(x);
        // No child enters a pending subtree (check_set_parent refuses it), so the flag stays true until the flush.
        impl_->slots[x.index].pendingTree = true;
    }
}

void World::destroy_immediate(Entity e) {
    Impl& d = *impl_;
    if (!alive(e)) return;

    ++d.listClock;

    // Collect the subtree (parents before children).
    std::vector<Entity> subtree{e};
    for (std::size_t i = 0; i < subtree.size(); ++i)
        for (Entity c : d.slots[subtree[i].index].children) subtree.push_back(c);

    // Observers run while everything is still intact.
    std::vector<EntityCallback> observers;
    for (auto& [id, cb] : d.observers) observers.push_back(cb);
    for (Entity x : subtree)
        for (auto& cb : observers)
            if (cb) cb(x);

    // Detach the root of the subtree from its parent.
    Entity parent = d.slots[e.index].parent;
    if (!parent.is_null() && d.alive(parent)) {
        auto& siblings = d.slots[parent.index].children;
        siblings.erase(std::remove(siblings.begin(), siblings.end(), e), siblings.end());
    }

    // Erase children first so a half-destroyed hierarchy is never observable.
    for (auto it = subtree.rbegin(); it != subtree.rend(); ++it) {
        Entity x = *it;
        Impl::Slot& s = d.slots[x.index];
        d.unregister_id(x);
        for (auto& p : d.pools)
            if (p) p->remove(x);
        d.layoutOffsets.erase(x.bits());
        d.motionPoses.erase(x.bits());
        d.drop_bone_frame(x);
        if (const auto dep = d.boneDependents.find(x.index); dep != d.boneDependents.end()) {
            const std::vector<Entity> hanging = dep->second;  // they stay at their parents
            for (Entity h : hanging) {
                d.drop_bone_frame(h);
                d.break_bone_cycle(h);
            }
        }
        s.alive = false;
        s.pending = false;
        s.pendingTree = false;
        s.parent = kNullEntity;
        s.children.clear();
        ++s.generation;
        d.freeIndices.push_back(x.index);
        --d.aliveCount;
    }
}

void World::flush() {
    Impl& d = *impl_;
    if (d.flushing) return;
    d.flushing = true;
    // Observers may queue more destroys; keep going until the queue is empty.
    while (!d.pending.empty()) {
        std::vector<Entity> batch = std::move(d.pending);
        d.pending.clear();
        for (Entity e : batch) destroy_immediate(e);
    }
    d.flushing = false;
}

void World::set_canonical_slots(std::uint32_t floor) {
    impl_->slotFloor = floor;
    impl_->slotFloorFresh = floor != 0;
}

void World::clear() {
    Impl& d = *impl_;
    for (Entity e : roots()) destroy_immediate(e);
    d.pending.clear();
    if (d.slotFloor != 0) {
        // The first time the floor is the one given, the same everywhere: what the slots held before is this machine's.
        if (!d.slotFloorFresh) {
            for (const auto& s : d.slots) d.slotFloor = std::max(d.slotFloor, s.generation);
            ++d.slotFloor;
        }
        d.slotFloorFresh = false;
        for (auto& s : d.slots)
            if (!s.alive) s.generation = d.slotFloor;
        std::sort(d.freeIndices.begin(), d.freeIndices.end(), [](const auto a, const auto b) { return a > b; });
    }
    d.ids.clear();
    d.autoId = 1;
    settings_ = SceneSettings{};
    events_.clear();
    scenePath_.clear();
    tooltip_ = UiTooltipView{};
    meshes_.clear();
    feel_.clear_scene();
    interp_.clear_scene();
    drawnPoses_.clear();
    vfxLive_ = 0;
    particles_->clear();
    groundFx_->clear();
    puppets2d_->clear();
    weather_->clear();
    waterRipples_->clear();
    characterAppearances_->clear();
    terrain_->clear();
    warnedSpriteClips_.clear();
    const DVec3 oldOrigin = origin_;
    origin_ = DVec3{};
    rebaseCount_ = 0;
    // After everything is cleared: an observer that reads the world finds it empty, not half-cleared.
    if (oldOrigin.x != 0.0 || oldOrigin.y != 0.0 || oldOrigin.z != 0.0) {
        const DVec3 change = DVec3{} - oldOrigin;
        for (const auto& [id, cb] : originObservers_) cb(change);
    }
}

void World::set_origin(const DVec3& origin) {
    const DVec3 change = origin - origin_;
    origin_ = origin;
    if (change.x != 0.0 || change.y != 0.0 || change.z != 0.0)
        for (const auto& [id, cb] : originObservers_) cb(change);
}

bool World::active_in_hierarchy(Entity e) const {
    return alive(e) && impl_->active_cached(e) && (impl_->boneFrames.empty() || impl_->targets_active(e));
}

void World::set_active(Entity e, bool active) {
    if (!alive(e)) return;
    const bool changed = impl_->info(e).active != active;
    impl_->info(e).active = active;
    // The game's word on `active` is final: what a headset hid is no longer the engine's to bring back.
    if (XRTracked* tracked = get<XRTracked>(e)) tracked->hiddenByXr = false;
    if (XRHand* hand = get<XRHand>(e)) hand->hiddenByXr = false;
    impl_->dirty_active(e);
    if (changed) bump_revision(e);
}

// ------------------------------------------------------ identity/lookup --
EntityInfo& World::info(Entity e) {
    FA_ASSERT(alive(e), "World::info on a dead or null entity");
    impl_->dirty_active(e);  // a mutable reference may write `active`
    return impl_->info(e);
}
const EntityInfo& World::info(Entity e) const {
    FA_ASSERT(alive(e), "World::info on a dead or null entity");
    return impl_->info(e);
}

const std::string& World::id_of(Entity e) const { return info(e).id; }

Entity World::find_by_id(std::string_view id) const {
    auto it = impl_->ids.find(std::string(id));
    if (it == impl_->ids.end() || impl_->pending_destroy(it->second)) return kNullEntity;
    return it->second;
}

Entity World::find(std::string_view idOrName) const {
    if (Entity e = find_by_id(idOrName); !e.is_null()) return e;
    for (Entity e : impl_->infoPool->entities())
        if (impl_->info(e).name == idOrName && !impl_->pending_destroy(e)) return e;
    return kNullEntity;
}

std::vector<Entity> World::find_all_by_name(std::string_view name) const {
    std::vector<Entity> out;
    for (Entity e : impl_->infoPool->entities())
        if (impl_->info(e).name == name && !impl_->pending_destroy(e)) out.push_back(e);
    return out;
}

std::vector<Entity> World::find_by_tag(std::string_view tag) const {
    std::vector<Entity> out;
    for (Entity e : impl_->infoPool->entities())
        if (has_tag(e, tag) && !impl_->pending_destroy(e)) out.push_back(e);
    return out;
}

bool World::has_tag(Entity e, std::string_view tag) const {
    if (!alive(e)) return false;
    const auto& tags = impl_->info(e).tags;
    return std::find(tags.begin(), tags.end(), tag) != tags.end();
}

Result<void> World::set_id(Entity e, std::string_view newId) {
    if (!alive(e)) return make_error("Cannot rename the id of a dead entity", "Check world.alive(entity) first.");
    if (newId.empty())
        return make_error("Entity id must not be empty",
                          "Use a short unique string such as \"player\" or \"enemy_1\".");
    EntityInfo& inf = impl_->info(e);
    if (impl_->pending_destroy(e))
        return make_error("Cannot rename '" + inf.id +
                              "': the entity is being destroyed (destroy() ran this frame and flush() has not yet)",
                          "Its id is already free for a new entity; rename it before destroying it, or create the "
                          "replacement with the id you want.");
    if (inf.id == newId) return {};
    if (auto it = impl_->ids.find(std::string(newId)); it != impl_->ids.end())
        return make_error("Entity id '" + std::string(newId) + "' is already used by another entity",
                          "Choose a different id, e.g. '" + std::string(newId) + "_2'.");
    impl_->unregister_id(e);
    inf.id = std::string(newId);
    impl_->ids[inf.id] = e;
    ++impl_->listClock;
    bump_revision(e);
    return {};
}

// ------------------------------------------------------------ components --
void World::add_unregistered() {
    detail::assert_fail(
        "TypeRegistry::global().of<T>() != nullptr",
        "add<T>() of a component this player did not register: its feature is not in the player's profile "
        "(core/features.h, TypeRegistry::unavailable()). Guard the call with player_features().has(<Feature>), "
        "or call ensure_builtin_components() first if the type was never registered",
        __FILE__, __LINE__);
}

void* World::add(Entity e, const TypeInfo& type) {
    FA_ASSERT(alive(e), "World::add on a dead or null entity");
    note_mutable_access(e, type);
    ComponentPool& p = impl_->pool(type);
    if (!p.get(e)) bump_revision(e);  // add() of a component the entity has returns it: not a change
    return p.add(e);
}

void World::note_mutable_access(Entity e, const TypeInfo& type) {
    if (type.id == impl_->transformPool->type().id)
        impl_->dirty_world(e);
    else if (type.id == impl_->infoPool->type().id)
        impl_->dirty_active(e);
}

std::uint64_t World::hierarchy_version() const { return impl_->hversion.load(std::memory_order_relaxed); }

void* World::get(Entity e, const TypeInfo& type) {
    if (!alive(e)) return nullptr;
    const ComponentPool* p = impl_->find_pool(type);
    if (!p) return nullptr;
    note_mutable_access(e, type);
    return p->get(e);
}

const void* World::get(Entity e, const TypeInfo& type) const {
    if (!alive(e)) return nullptr;
    const ComponentPool* p = impl_->find_pool(type);
    return p ? p->get(e) : nullptr;
}

void World::remove(Entity e, const TypeInfo& type) {
    if (!alive(e)) return;
    if (type.id == impl_->infoPool->type().id || type.id == impl_->transformPool->type().id) {
        FA_WARN("scene", "{} cannot be removed from an entity (every entity has one)", type.name);
        return;
    }
    if (ComponentPool* p = type.id < impl_->pools.size() ? impl_->pools[type.id].get() : nullptr) {
        if (p->has(e) && !impl_->removalObservers.empty()) {
            std::vector<EntityCallback> observers;  // a copy: a callback may register or drop observers
            for (const auto& o : impl_->removalObservers)
                if (o.type == type.id) observers.push_back(o.cb);
            for (auto& cb : observers)
                if (cb) cb(e);
        }
        if (p->remove(e)) bump_revision(e);
    }
}

std::vector<const TypeInfo*> World::components_of(Entity e) const {
    std::vector<const TypeInfo*> out;
    if (!alive(e)) return out;
    for (const auto& p : impl_->pools)
        if (p && p->has(e)) out.push_back(&p->type());
    return out;  // pools are indexed by TypeId, i.e. registration order
}

std::vector<Entity> World::entities_with(const TypeInfo* type) const {
    if (!type) return {};
    const ComponentPool* p = impl_->find_pool(*type);
    return p ? p->entities() : std::vector<Entity>{};
}

void World::walk_owners(const TypeInfo& type, void* ctx, void (*visit)(void*, Entity, void*)) {
    ComponentPool* p = type.id < impl_->pools.size() ? impl_->pools[type.id].get() : nullptr;
    if (!p) return;
    if (type.id != impl_->transformPool->type().id && type.id != impl_->infoPool->type().id) {
        p->walk(visit, ctx);
        return;
    }
    // The callback gets a mutable reference to a Transform or an EntityInfo: it counts as a write, entity by entity.
    struct Wrap {
        Impl* impl;
        void* inner;
        void (*visit)(void*, Entity, void*);
    } wrap{impl_.get(), ctx, visit};
    // A dead handle only drops an entry nobody reads.
    if (type.id == impl_->transformPool->type().id) {
        p->walk(
            [](void* c, Entity e, void* component) {
                Wrap& w = *static_cast<Wrap*>(c);
                w.impl->dirty_world(e);
                w.visit(w.inner, e, component);
            },
            &wrap);
    } else {
        p->walk(
            [](void* c, Entity e, void* component) {
                Wrap& w = *static_cast<Wrap*>(c);
                w.impl->dirty_active(e);
                w.visit(w.inner, e, component);
            },
            &wrap);
    }
}

std::size_t World::count(const TypeInfo* type) const {
    if (!type) return 0;
    const ComponentPool* p = impl_->find_pool(*type);
    return p ? p->size() : 0;
}

// ------------------------------------------------------------- hierarchy --
Result<void> World::check_set_parent(Entity child, Entity parent) const {
    const Impl& d = *impl_;
    if (!alive(child))
        return make_error("Cannot move an entity that was destroyed", "Check world.alive(entity) first.");
    if (!parent.is_null() && !alive(parent))
        return make_error("The new parent entity is not alive",
                          "Check world.alive(parent) first, or pass a null parent for the top level.");
    if (d.pending_destroy(child))
        return make_error(
            "Cannot move '" + id_of(child) +
                "': it is being destroyed (destroy() ran this frame and flush() has not yet)",
            "Move it before destroying it, or leave it: its whole subtree goes away at the end of the frame. "
            "To keep the entity, do not destroy it.");
    if (!parent.is_null() && d.pending_destroy(parent))
        return make_error(
            "Cannot make '" + id_of(child) + "' a child of '" + id_of(parent) + "': '" + id_of(parent) +
                "' is being destroyed (itself or one of its ancestors), so the child would be destroyed with it",
            "Pick a parent that is not being destroyed, or create the child after the frame's flush.");
    if (parent == child || (!parent.is_null() && is_ancestor(child, parent)))
        return make_error("Making '" + id_of(child) + "' a child of '" + id_of(parent) + "' would create a cycle",
                          "Pick a parent that is not the entity or one of its descendants.");
    return {};
}

void World::set_parent(Entity child, Entity parent, bool keepWorldTransform, int index) {
    Impl& d = *impl_;
    if (!alive(child)) return;
    if (auto r = check_set_parent(child, parent); !r) {
        FA_WARN("scene", "set_parent: {}; ignoring. {}", r.error().message, r.error().hint);
        return;
    }
    Mat4 oldWorld;
    if (keepWorldTransform) oldWorld = world_matrix(child);
    // Being let go (its BoneAttachment disabled or removed, the place on the bone not yet dropped): "keep the world" keeps
    // the place it has on the bone, so the frame goes now and the Transform takes it over, whatever the parent.
    bool letGo = false;
    if (keepWorldTransform && d.bone_frame_of(child)) {
        const BoneAttachment* a = std::as_const(*this).get<BoneAttachment>(child);
        letGo = !a || !a->enabled;
        if (letGo) {
            d.drop_bone_frame(child);
            interp_teleport(child);  // its Transform was not where it stood: nothing to blend from
        }
    }

    Entity oldParent = d.slots[child.index].parent;
    std::ptrdiff_t oldPos = -1;  // where the child stood among its old parent's children
    if (!oldParent.is_null()) {
        auto& sib = d.slots[oldParent.index].children;
        oldPos = std::find(sib.begin(), sib.end(), child) - sib.begin();
        sib.erase(std::remove(sib.begin(), sib.end(), child), sib.end());
    }
    d.slots[child.index].parent = parent;
    d.break_bone_cycle(child);  // a target that moved under what hangs from it
    std::ptrdiff_t newPos = -1;
    if (!parent.is_null()) {
        auto& sib = d.slots[parent.index].children;
        if (index < 0 || static_cast<std::size_t>(index) >= sib.size()) {
            newPos = std::ptrdiff_t(sib.size());
            sib.push_back(child);
        } else {
            newPos = index;
            sib.insert(sib.begin() + index, child);
        }
    }
    d.dirty_world(child);
    d.dirty_active(child);
    if (oldParent != parent || oldPos != newPos) {
        ++d.listClock;
        bump_revision(child);  // putting it back where it was is not an edit
    }
    // Only a move to ANOTHER parent changes where the child is. Re-inserting under the same parent (reordering the
    // children of a Panel, scene.set_parent with an index) leaves the layout offset and the Transform alone: the world
    // does not change.
    if (oldParent == parent && !letGo) return;
    if (letGo) bump_revision(child);
    // The layout's placement belongs to the old parent: drop it now, so world_position is not stale until the next
    // layout pass (a new Panel parent gives the child a new offset on that pass). With keepWorldTransform the world
    // matrix computed above held the placement too, so the whole of it goes into the local position below.
    set_ui_layout_offset(child, {0.0f, 0.0f});

    if (keepWorldTransform && !d.bone_frame_of(child)) {  // on a bone the Transform does not place it: it is left alone
        Mat4 parentWorld = parent.is_null() ? Mat4::identity() : world_matrix(parent);
        Mat4 local = parentWorld.inverse() * oldWorld;
        auto* t = static_cast<Transform*>(d.transformPool->get(child));
        decompose(local, t->position, t->rotation, t->scale);
        // A new parent that lays its children out puts the child in its slot, as it always did (the position it had
        // relative to the old parent means nothing here): x and y go to 0 (the author's offset from the slot), rotation,
        // scale and z stay.
        if (ui_layout_places(*this, parent, child)) t->position.x = t->position.y = 0.0f;
    }
}

std::string World::check_child_index(Entity parent, Entity moving, double index) const {
    if (parent.is_null() || !alive(parent))
        return "An index needs a parent: top-level entities stay in creation order. Pass a parent, or leave the index "
               "out.";
    if (index != std::floor(index) || index < 0)
        return std::format("The index must be a whole number from 0, got {}.", index);
    const auto& sib = impl_->slots[parent.index].children;
    long long n = static_cast<long long>(sib.size());
    if (!moving.is_null() && std::find(sib.begin(), sib.end(), moving) != sib.end()) --n;
    if (index > static_cast<double>(n))
        return std::format("The index {} is past the end: '", index) + id_of(parent) + "' has " + std::to_string(n) +
               " other child" + (n == 1 ? "" : "ren") + ", so the index goes from 0 to " + std::to_string(n) + " (" +
               std::to_string(n) + " = last). Leave the index out to append.";
    return {};
}

Entity World::parent(Entity e) const { return alive(e) ? impl_->slots[e.index].parent : kNullEntity; }

const std::vector<Entity>& World::children(Entity e) const {
    static const std::vector<Entity> none;
    return alive(e) ? impl_->slots[e.index].children : none;
}

std::vector<Entity> World::roots() const {
    std::vector<Entity> out;
    for (Entity e : impl_->infoPool->entities())
        if (impl_->slots[e.index].parent.is_null()) out.push_back(e);
    return out;
}

bool World::is_ancestor(Entity ancestor, Entity e) const {
    if (!alive(e)) return false;
    for (Entity cur = impl_->slots[e.index].parent; !cur.is_null(); cur = impl_->slots[cur.index].parent)
        if (cur == ancestor) return true;
    return false;
}

Mat4 World::world_matrix(Entity e) const {
    if (!alive(e)) return Mat4::identity();
    return impl_->world_cached(e);
}

Mat4 World::drawn_matrix(Entity e, bool blended) const {
    const InterpState* ip = blended && interp_.poseCount > 0 ? &interp_ : nullptr;
    const bool late = blended && !drawnPoses_.empty();
    if (feel_.poseCount == 0 && !ip && !late) return world_matrix(e);
    if (!alive(e)) return Mat4::identity();
    // The same product as world_matrix (down from the root), with the visual pose of each entity of the chain; not cached
    // (the poses change every frame). The chain sits on the stack up to 32 levels; a chain with no pose in it is world_matrix.
    constexpr std::size_t kInline = 32;
    Entity inlineChain[kInline];
    std::vector<Entity> longChain;
    std::size_t n = 0;
    bool anyPose = false;
    for (Entity cur = e; !cur.is_null(); cur = impl_->transform_parent(cur)) {
        Vec3 position, rotation;
        anyPose = anyPose || feel_.pose_of(cur) != nullptr || (ip && ip->pose_of(cur) != nullptr) ||
                  (late && drawn_pose(cur, position, rotation));
        if (n < kInline) {
            inlineChain[n] = cur;
        } else {
            if (longChain.empty()) longChain.assign(inlineChain, inlineChain + kInline);
            longChain.push_back(cur);
        }
        ++n;
    }
    if (!anyPose) return world_matrix(e);
    const Entity* chain = n <= kInline ? inlineChain : longChain.data();
    Mat4 m = Mat4::identity();
    bool first = true;
    for (std::size_t k = n; k-- > 0;) {
        if (const BoneFrame* f = impl_->bone_frame_of(chain[k])) {
            m = compose_bone_frame(m, *f, feel_.pose_of(chain[k]));
        } else {
            const Mat4 local = drawn_local(chain[k], ip, late);
            m = first ? local : m * local;
        }
        first = false;
    }
    return m;
}

void World::set_drawn_pose(Entity e, const Vec3& position, const Vec3& rotation) {
    if (!alive(e)) return;
    for (DrawnPose& pose : drawnPoses_)
        if (pose.bits == e.bits()) {
            pose.position = position;
            pose.rotation = rotation;
            return;
        }
    drawnPoses_.push_back({e.bits(), position, rotation});
}

bool World::drawn_pose(Entity e, Vec3& position, Vec3& rotation) const {
    for (const DrawnPose& pose : drawnPoses_)
        if (pose.bits == e.bits()) {
            position = pose.position;
            rotation = pose.rotation;
            return true;
        }
    return false;
}

Mat4 World::drawn_local(Entity e, const InterpState* ip, bool late) const {
    const auto* t = static_cast<const Transform*>(impl_->transformPool->get(e));
    if (const Transform* bp = ip ? ip->pose_of(e) : nullptr) t = bp;  // the blend between the last two fixed steps
    Transform held;
    if (late && !drawnPoses_.empty()) {
        held = *t;
        if (drawn_pose(e, held.position, held.rotation)) t = &held;
    }
    if (const FeelPose* p = feel_.pose_of(e))
        return Mat4::trs(impl_->effective_position(e, t->position + p->position), t->rotation + p->rotation,
                         {t->scale.x * p->scale.x, t->scale.y * p->scale.y, t->scale.z * p->scale.z});
    return Mat4::trs(impl_->effective_position(e, t->position), t->rotation, t->scale);
}

Entity World::transform_parent(Entity e) const { return alive(e) ? impl_->transform_parent(e) : kNullEntity; }

bool World::set_bone_frame(Entity e, const BoneFrame& frame) {
    if (!alive(e)) return false;
    Impl& d = *impl_;
    bool cycle = !alive(frame.target) || frame.target == e;
    std::size_t depth = 0;
    for (Entity cur = frame.target; !cycle && !cur.is_null() && depth <= d.slots.size(); ++depth) {
        cur = d.transform_parent(cur);
        cycle = cur == e;
    }
    if (cycle) {
        d.drop_bone_frame(e);
        return false;
    }
    const auto it = d.boneFrames.find(e.bits());
    if (it != d.boneFrames.end() && it->second.target == frame.target) {
        BoneFrame& o = it->second;
        if (std::memcmp(o.bone.m, frame.bone.m, sizeof o.bone.m) == 0 && o.offset == frame.offset &&
            o.rotation == frame.rotation && o.scale == frame.scale && o.inheritScale == frame.inheritScale)
            return true;  // the same place: the cached matrices stay
        o = frame;
    } else {
        d.drop_bone_frame(e);
        d.boneFrames.emplace(e.bits(), frame);
        d.slots[e.index].onBone = true;
        d.boneDependents[frame.target.index].push_back(e);
    }
    d.dirty_world(e);
    return true;
}

void World::clear_bone_frame(Entity e) {
    if (!alive(e)) return;
    impl_->drop_bone_frame(e);
    impl_->break_bone_cycle(e);
}

const World::BoneFrame* World::bone_frame(Entity e) const { return alive(e) ? impl_->bone_frame_of(e) : nullptr; }

std::vector<Entity> World::bone_frame_entities() const {
    std::vector<Entity> out;
    out.reserve(impl_->boneFrames.size());
    for (const auto& [bits, f] : impl_->boneFrames) out.push_back(Entity::from_bits(bits));
    std::sort(out.begin(), out.end(), [](Entity a, Entity b) { return a.bits() < b.bits(); });
    return out;
}

Mat4 World::drawn_local_matrix(Entity e, bool blended) const {
    if (!alive(e)) return Mat4::identity();
    return drawn_local(e, blended && interp_.poseCount > 0 ? &interp_ : nullptr, blended);
}

std::uint32_t World::teleport_count(Entity e) const { return alive(e) ? impl_->slots[e.index].teleports : 0; }

void World::interp_teleport(Entity e) {
    if (alive(e)) ++impl_->slots[e.index].teleports;
    if (e.index < interp_.slots.size() && interp_.slots[e.index] != 0 &&
        interp_.records[interp_.slots[e.index] - 1].bits == e.bits())
        interp_.records[interp_.slots[e.index] - 1].teleport = true;
}

void World::walk_transforms_readonly(void* ctx, void (*visit)(void*, Entity, const Transform&)) const {
    // The pool's walk gives a mutable pointer; nothing here writes it and no dirty mark is made.
    struct Pair {
        void* ctx;
        void (*visit)(void*, Entity, const Transform&);
    } pair{ctx, visit};
    impl_->transformPool->walk(
        [](void* c, Entity e, void* component) {
            Pair& p = *static_cast<Pair*>(c);
            p.visit(p.ctx, e, *static_cast<const Transform*>(component));
        },
        &pair);
}

Vec3 World::world_position(Entity e) const { return world_matrix(e).translation(); }

void World::set_world_position(Entity e, Vec3 p) {
    if (!alive(e)) return;
    Entity par = impl_->slots[e.index].parent;
    Vec3 local = par.is_null() ? p : world_matrix(par).inverse().transform_point(p);
    impl_->dirty_world(e);
    const Vec2 off = ui_layout_offset(e);  // the layout's placement is not part of the author's position
    static_cast<Transform*>(impl_->transformPool->get(e))->position = {local.x - off.x, local.y - off.y, local.z};
}

Vec2 World::ui_layout_offset(Entity e) const {
    if (impl_->layoutOffsets.empty()) return {0, 0};
    const auto it = impl_->layoutOffsets.find(e.bits());
    return it == impl_->layoutOffsets.end() ? Vec2{0, 0} : it->second;
}

void World::set_ui_layout_offset(Entity e, Vec2 offset) {
    if (!alive(e)) return;
    Impl& d = *impl_;
    const bool zero = offset.x == 0.0f && offset.y == 0.0f;
    const auto it = d.layoutOffsets.find(e.bits());
    if (it == d.layoutOffsets.end()) {
        if (zero) return;
        d.layoutOffsets.emplace(e.bits(), offset);
    } else if (zero) {
        d.layoutOffsets.erase(it);
    } else {
        if (it->second.x == offset.x && it->second.y == offset.y) return;
        it->second = offset;
    }
    d.dirty_world(e);
}

std::vector<Entity> World::ui_layout_offset_entities() const {
    std::vector<Entity> out;
    out.reserve(impl_->layoutOffsets.size());
    for (const auto& [bits, off] : impl_->layoutOffsets) out.push_back(Entity::from_bits(bits));
    return out;
}

World::UiMotionPose World::ui_motion_pose(Entity e) const {
    if (impl_->motionPoses.empty()) return {};
    const auto it = impl_->motionPoses.find(e.bits());
    return it == impl_->motionPoses.end() ? UiMotionPose{} : it->second;
}

void World::set_ui_motion_pose(Entity e, const UiMotionPose& pose) {
    if (!alive(e)) return;
    Impl& d = *impl_;
    const auto it = d.motionPoses.find(e.bits());
    if (pose.identity()) {
        if (it == d.motionPoses.end()) return;
        d.motionPoses.erase(it);
    } else if (it == d.motionPoses.end()) {
        d.motionPoses.emplace(e.bits(), pose);
    } else {
        const UiMotionPose& o = it->second;
        if (o.offset.x == pose.offset.x && o.offset.y == pose.offset.y && o.scale.x == pose.scale.x &&
            o.scale.y == pose.scale.y && o.alpha == pose.alpha)
            return;
        it->second = pose;
    }
    d.dirty_world(e);
}

bool World::any_ui_motion_pose() const { return !impl_->motionPoses.empty(); }

std::vector<Entity> World::ui_motion_pose_entities() const {
    std::vector<Entity> out;
    out.reserve(impl_->motionPoses.size());
    for (const auto& [bits, pose] : impl_->motionPoses) out.push_back(Entity::from_bits(bits));
    return out;
}

std::size_t World::clear_ui_layout_offsets_except(const std::function<bool(Entity)>& keep) {
    Impl& d = *impl_;
    std::size_t removed = 0;
    for (auto it = d.layoutOffsets.begin(); it != d.layoutOffsets.end();) {
        const Entity e = Entity::from_bits(it->first);
        if (keep && keep(e)) {
            ++it;
            continue;
        }
        it = d.layoutOffsets.erase(it);
        d.dirty_world(e);
        ++removed;
    }
    return removed;
}

// ------------------------------------------------------------- observers --
int World::on_destroy(EntityCallback cb) {
    int id = impl_->nextObserver++;
    impl_->observers.emplace_back(id, std::move(cb));
    return id;
}

int World::on_component_removed(const TypeInfo& type, EntityCallback cb) {
    const int id = impl_->nextObserver++;
    impl_->removalObservers.push_back({id, type.id, std::move(cb)});
    return id;
}

int World::on_origin_shifted(OriginCallback cb) {
    const int id = nextOriginObserver_++;
    originObservers_.emplace_back(id, std::move(cb));
    return id;
}

void World::remove_origin_observer(int id) {
    originObservers_.erase(
        std::remove_if(originObservers_.begin(), originObservers_.end(), [&](const auto& p) { return p.first == id; }),
        originObservers_.end());
}

void World::remove_observer(int id) {
    auto& o = impl_->observers;
    o.erase(std::remove_if(o.begin(), o.end(), [&](auto& p) { return p.first == id; }), o.end());
    auto& r = impl_->removalObservers;
    r.erase(std::remove_if(r.begin(), r.end(), [&](const auto& p) { return p.id == id; }), r.end());
}

void decompose_trs(const Mat4& m, Vec3& position, Vec3& eulerDeg, Vec3& scale) {
    decompose(m, position, eulerDeg, scale);
}

// ------------------------------------------------------------------------------------------------- snapshots --
namespace snap {
namespace {

struct ComponentCopy {
    const TypeInfo* type;
    ArrayStamps* stamps;
};

void copy_component(void* ctx, Entity, void* dst, const void* src) {
    const auto& c = *static_cast<const ComponentCopy*>(ctx);
    assign_component(*c.type, dst, src, c.stamps);
}

// Every pool of `to` holds what the pool of the same type of `from` holds.
void mirror_pools(const std::vector<std::unique_ptr<ComponentPool>>& from,
                  std::vector<std::unique_ptr<ComponentPool>>& to, ArrayStamps& stamps) {
    if (to.size() < from.size()) to.resize(from.size());
    for (std::size_t i = 0; i < to.size(); ++i) {
        const ComponentPool* src = i < from.size() ? from[i].get() : nullptr;
        if (!src) {
            if (to[i]) to[i]->clear();  // a type that had no component yet: the pool stays, empty
            continue;
        }
        if (!to[i]) to[i] = std::make_unique<ComponentPool>(src->type());
        ComponentCopy c{&src->type(), &stamps};
        to[i]->mirror(*src, &copy_component, &c);
    }
}

}  // namespace

void Access<World>::capture(const World& world, WorldState& out, ArrayStamps& stamps) {
    const World::Impl& d = *world.impl_;
    out.slots = d.slots;
    out.freeIndices = d.freeIndices;
    out.aliveCount = d.aliveCount;
    mirror_pools(d.pools, out.pools, stamps);
    assign(out.ids, d.ids);
    out.autoId = d.autoId;
    out.pending = d.pending;
    assign(out.layoutOffsets, d.layoutOffsets);
    assign(out.motionPoses, d.motionPoses);
    assign(out.boneFrames, d.boneFrames);
    assign(out.boneDependents, d.boneDependents);
    assign(out.settings, world.settings_);
    assign(out.events, world.events_);
    out.rng = world.rng_;
    assign(out.feel, world.feel_);
    assign(out.interp, world.interp_);
    out.boneTargets = world.boneTargets_;
    assign(out.tooltip, world.tooltip_);
    out.frame = world.frame_;
    out.time = world.time_;
    out.scenePath = world.scenePath_;
    out.sceneGeneration = world.sceneGeneration_;
    out.vfxLive = world.vfxLive_;
    out.origin = world.origin_;
    out.rebaseCount = world.rebaseCount_;
}

void Access<World>::restore(const WorldState& in, World& world, ArrayStamps& stamps) {
    World::Impl& d = *world.impl_;
    const std::size_t count = in.slots.size();
    d.slots.resize(count);
    for (std::size_t i = 0; i < count; ++i) {
        WorldSlot& live = d.slots[i];
        const WorldSlot& was = in.slots[i];
        // An entity nobody edited since keeps its revision; any other gets one no cache has seen.
        const bool same = live.alive && was.alive && live.generation == was.generation && live.revision == was.revision;
        live = was;
        if (!same && live.alive) live.revision = ++d.revClock;
    }
    ++d.revClock;  // World::revision() moves: something read from the whole scene is read again
    ++d.listClock;
    // The hierarchy cache is filled again as it is read.
    d.hstate.clear();
    d.hstate.resize(count);
    d.hworld.resize(count);
    d.hversion.fetch_add(1, std::memory_order_relaxed);
    d.freeIndices = in.freeIndices;
    d.aliveCount = in.aliveCount;
    mirror_pools(in.pools, d.pools, stamps);
    assign(d.ids, in.ids);
    d.autoId = in.autoId;
    d.pending = in.pending;
    assign(d.layoutOffsets, in.layoutOffsets);
    assign(d.motionPoses, in.motionPoses);
    assign(d.boneFrames, in.boneFrames);
    assign(d.boneDependents, in.boneDependents);
    assign(world.settings_, in.settings);
    assign(world.events_, in.events);
    world.rng_ = in.rng;
    assign(world.feel_, in.feel);
    assign(world.interp_, in.interp);
    world.boneTargets_ = in.boneTargets;
    assign(world.tooltip_, in.tooltip);
    world.frame_ = in.frame;
    world.time_ = in.time;
    world.scenePath_ = in.scenePath;
    world.sceneGeneration_ = in.sceneGeneration;
    world.vfxLive_ = in.vfxLive;
    world.rebaseCount_ = in.rebaseCount;
}

void Access<World>::restore_origin(const WorldState& in, World& world) { world.set_origin(in.origin); }

}  // namespace snap

}  // namespace fa
