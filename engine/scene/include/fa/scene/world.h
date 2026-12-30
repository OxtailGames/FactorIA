// World: the entity-component store for one running scene.
//
// Design (simple on purpose — predictable for AIs and humans):
//   * Entities are handles (index + generation). Every entity always has
//     EntityInfo (id, name, tags, active) and Transform.
//   * Components are reflected structs (see components.h / reflect.h) stored in
//     one type-erased pool per type.
//   * POINTER STABILITY: a component pointer/reference stays valid until that
//     component or its entity is removed — adding other components or entities
//     never invalidates it.
//   * destroy() is DEFERRED until flush() (the engine flushes at the end of
//     every frame) so systems can destroy while iterating. Children are
//     destroyed with their parent.
//   * Iteration order is deterministic (component insertion order), which keeps
//     headless runs reproducible.
#pragma once

#include <cstddef>
#include <cstdint>
#include <functional>
#include <memory>
#include <set>
#include <string>
#include <string_view>
#include <tuple>
#include <type_traits>
#include <utility>
#include <vector>

#include "fa/core/import_limits.h"
#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/reflect.h"
#include "fa/scene/components.h"
#include "fa/scene/feel.h"
#include "fa/scene/interpolation.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/snapshot_access.h"
#include "fa/scene/ui_tooltip.h"

namespace fa {

// Physics (and later others) push events here; the script system dispatches
// them to behaviours (onCollisionEnter, onTriggerEnter...) and clears them.
struct CollisionEvent {
    enum class Phase : std::int32_t { Begin, End };
    Phase phase = Phase::Begin;
    Entity a, b;
    bool trigger = false;  // true if either collider is a trigger/sensor
    Vec3 point{};          // contact point (world), Begin only
    Vec3 normal{};         // from a to b, Begin only
    float impulse = 0.0f;  // approximate impact strength, Begin only
};

// Free-form gameplay events (scripts: world.emit("coin_collected", {...})).
struct GameEvent {
    std::string name;
    Json data;
    Entity source;
};

// A callback of one entity's behaviour (onGrab, onValue ...): method(other, value) on `self`.
struct EntityCall {
    std::string method;
    Entity self;
    Entity other;
    Json value;
};

struct WorldEvents {
    std::vector<CollisionEvent> collisions;
    std::vector<GameEvent> game;
    std::vector<EntityCall> calls;
    void clear() {
        collisions.clear();
        game.clear();
        calls.clear();
    }
};

class ComponentPool;             // defined in src/component_pool.h
class ParticleStore;             // scene/particle_store.h
struct GroundFx;                 // scene/ground_fx.h
class TerrainStore;              // scene/terrain.h
class Puppet2DStore;             // scene/puppet2d.h
class WeatherStore;              // scene/weather.h
class WaterRippleQueue;          // scene/water.h
class CharacterAppearanceStore;  // scene/character_appearance.h
namespace displacement {
struct ReliefQueue;  // scene/mesh_relief.h
}

class World {
public:
    World();
    ~World();
    World(const World&) = delete;
    World& operator=(const World&) = delete;

    // ------------------------------------------------------------ entities
    // id: stable string id; "" -> auto ("e" + counter). If the id is already
    // taken a numeric suffix is appended ("enemy" -> "enemy_2").
    Entity create(std::string_view name = {}, std::string_view id = {});
    // Deferred (see flush): the entity (and its children) stay in memory until flush(), but are
    // unregistered at once — find/find_by_id/find_by_tag no longer return them and their ids are
    // immediately reusable. Check pending_destroy() if you hold a handle.
    void destroy(Entity e);
    void destroy_immediate(Entity e);  // also destroys children; avoid during iteration
    void flush();                      // apply deferred destroys
    bool alive(Entity e) const;
    bool pending_destroy(Entity e) const;
    // The edit revision of `e` (0 for a dead or null entity): a number that changes whenever something changes that a command, the
    // editor or a script can change on that entity: a component added or removed, a reflected patch (patch_component, so
    // scene.set_component, entity.set and the Inspector), set_id, set_active (a real change), set_parent (a new parent or place) and bump_revision().
    // It is drawn from one counter of the world that never goes down, not from a counter per entity, so an entity created later at
    // the same index, or the same id, never shows a revision an older one had. Reading (const get, info, to_json) never moves it, and
    // neither does what the simulation writes every frame through a mutable reference (physics, animation, a script's field
    // assignment): a revision answers "did somebody edit this", not "did it move". Not saved in scene files; it costs one
    // increment, no allocation. A caller that writes component memory itself on behalf of an edit calls bump_revision(e).
    std::uint64_t entity_revision(Entity e) const;
    void bump_revision(Entity e);
    // Runs `change` without moving any revision: for what the engine itself makes and takes back for a headset (the hand
    // it draws, hiding what has no pose), which is no edit of the scene.
    template <class F>
    void unedited(F&& change) {
        struct Back {
            World& world;
            bool was;
            ~Back() { world.set_unedited(was); }
        } const back{*this, set_unedited(true)};
        change();
    }
    bool set_unedited(bool on);  // returns what it was
    // The last edit revision the world handed out: it moves when an entity is created and when any entity_revision() moves,
    // not when one is destroyed (entity_count() does). With scene_generation() it keys a cache of something read from the
    // whole scene, without walking it.
    std::uint64_t revision() const;
    // Moves when which entities there are, their ids or who is whose child (and in what order) changes, and only then: not
    // when a component is edited, so a list or a tree of the entities is read again only when it has to. It keys such a
    // cache together with scene_generation().
    std::uint64_t list_revision() const;
    std::size_t entity_count() const;
    std::size_t index_bound()
        const;  // highest Entity::index ever allocated + 1 (freed indices stay counted): the size of a table indexed by Entity::index
    std::vector<Entity> entities() const;  // alive entities, creation order
    void clear();                          // destroy everything immediately, reset settings
    // For a match that runs on every machine; 0 turns it off. While on, the next clear() leaves every free slot at
    // generation `floor` in one order (lowest first), and a new slot starts there too, so two worlds give the entities
    // made next the same handles, whatever each held before. A later clear() raises the floor above every handle given.
    // A `floor` above the generations given so far keeps a handle of before the match from naming an entity of it; a script
    // holds a handle as one number, exact while the generation is under 2^21. A `floor` below one of an earlier match brings
    // generations back: whoever keeps handles across matches lets go of them first.
    void set_canonical_slots(std::uint32_t floor);

    // Active = EntityInfo.active and all ancestors active. Answered from the hierarchy cache (see world_matrix). What hangs
    // from a bone (below) also needs what it hangs from to be active.
    bool active_in_hierarchy(Entity e) const;
    void set_active(Entity e, bool active);

    // ------------------------------------------------------ identity/lookup
    EntityInfo& info(Entity e);
    const EntityInfo& info(Entity e) const;
    const std::string& id_of(Entity e) const;
    Entity find_by_id(std::string_view id) const;
    Entity find(std::string_view idOrName) const;  // id first, then first entity with that name
    std::vector<Entity> find_all_by_name(std::string_view name) const;
    std::vector<Entity> find_by_tag(std::string_view tag) const;
    bool has_tag(Entity e, std::string_view tag) const;
    // Renames the stable id (fails if taken, or if the entity is being destroyed: its id is already free). Updates
    // lookup tables.
    Result<void> set_id(Entity e, std::string_view newId);

    // ------------------------------------------------------- typed components
    // A component type the player's profile did not register (core/features.h: a feature the profile leaves out) is a type
    // the world has no pool for: get<T>() answers null, has<T>() false, remove<T>() does nothing, count<T>() 0, any<T>()
    // false, entities_with<T>() nothing and each<T, ...>() visits nothing, in every build. So a system that a missed guard
    // lets run does nothing instead of crashing. Only add<T>() / set<T>() of such a type is a bug (a component cannot be
    // created without its type) and stops with a message that names the way out. The registered types pay one branch on the
    // type slot they already read.
    template <class T>
    T& add(Entity e) {
        const TypeInfo* t = type_of_or_null<T>();
        if (!t) [[unlikely]]
            add_unregistered();
        return *static_cast<T*>(add(e, *t));
    }
    template <class T>
    T& set(Entity e, T value) {
        T& c = add<T>(e);
        c = std::move(value);
        return c;
    }
    template <class T>
    T* get(Entity e) {
        const TypeInfo* t = type_of_or_null<T>();
        return t ? static_cast<T*>(get(e, *t)) : nullptr;
    }
    template <class T>
    const T* get(Entity e) const {
        const TypeInfo* t = type_of_or_null<T>();
        return t ? static_cast<const T*>(get(e, *t)) : nullptr;
    }
    template <class T>
    bool has(Entity e) const {
        const TypeInfo* t = type_of_or_null<T>();
        return t && get(e, *t) != nullptr;
    }
    template <class T>
    void remove(Entity e) {
        if (const TypeInfo* t = type_of_or_null<T>()) remove(e, *t);
    }

    // Calls fn(Entity, Ts&...) for every alive entity having all Ts (active or
    // not — systems check active_in_hierarchy themselves).
    //
    //  * The walk is in place (no copy of the owner list) and starts from the pool with the FEWEST owners among the
    //    Ts (the first one on a tie), so each<Sprite, Collider2D> costs what the colliders cost, not what the sprites
    //    cost. The order is therefore that pool's insertion order: with several Ts it is NOT always the first type's.
    //    Use entities_with(type) and get<T>() when the order of one given type matters.
    //  * Safe inside fn: add or remove components of any type (the driving one too), destroy() (deferred), and start
    //    another each over the same types. An entity that loses a component of the Ts before its turn is skipped. An
    //    entity that gains the driving component during the walk is not visited (the walk stops at the owners it had
    //    when it began); one that gains a component of the other Ts is visited if it reaches its turn with all of them.
    //  * Not safe: clear() (the walk ends, and the references given to fn dangle).
    template <class... Ts, class Fn>
    void each(Fn&& fn) {
        static_assert(sizeof...(Ts) > 0, "World::each needs at least one component type");
        const TypeInfo* types[] = {type_of_or_null<Ts>()...};
        for (const TypeInfo* t : types)
            if (!t) return;  // a type the profile did not register has no owners
        std::size_t driver = 0;
        std::size_t fewest = count(types[0]);
        for (std::size_t i = 1; i < sizeof...(Ts); ++i) {
            const std::size_t n = count(types[i]);
            if (n < fewest) {
                fewest = n;
                driver = i;
            }
        }
        if (fewest == 0) return;
        struct Ctx {
            World* world;
            std::remove_reference_t<Fn>* fn;
            std::size_t driver;
        } ctx{this, &fn, driver};
        walk_owners(*types[driver], &ctx, [](void* p, Entity e, void* driving) {
            Ctx& c = *static_cast<Ctx*>(p);
            if (!c.world->alive(e)) return;
            [&]<std::size_t... I>(std::index_sequence<I...>) {
                // The driving pool already gave its component; the others are looked up.
                const std::tuple<Ts*...> ptrs{
                    (I == c.driver ? static_cast<Ts*>(driving) : c.world->template get<Ts>(e))...};
                if ((!std::get<I>(ptrs) || ...)) return;
                (*c.fn)(e, *std::get<I>(ptrs)...);
            }(std::index_sequence_for<Ts...>{});
        });
    }

    // The walk behind each(): calls visit(ctx, entity, component) for every owner of `type`, in insertion order, in
    // place. Same rules as each (an owner added during the walk is not visited; removing is safe); it does not check
    // alive(). Nothing happens for a type nobody owns.
    void walk_owners(const TypeInfo& type, void* ctx, void (*visit)(void* ctx, Entity e, void* component));

    // -------------------------------------------------- reflected components
    void* add(Entity e, const TypeInfo& type);  // default-constructs, or returns the existing one
    void* get(Entity e, const TypeInfo& type);
    const void* get(Entity e, const TypeInfo& type) const;
    void remove(Entity e, const TypeInfo& type);                    // EntityInfo/Transform cannot be removed
    std::vector<const TypeInfo*> components_of(Entity e) const;     // registration order
    std::vector<Entity> entities_with(const TypeInfo* type) const;  // insertion order snapshot

    // How many entities own a component of `type`, in O(1) (the pool's live count; no copy like entities_with). It is
    // exactly entities_with(type).size(): an entity with a deferred destroy() still counts until flush() removes it.
    // 0 for a null type. Prefer these to entities_with(...).empty() / .size().
    std::size_t count(const TypeInfo* type) const;
    // True when at least one entity owns `type`: count(type) > 0.
    bool any(const TypeInfo* type) const { return count(type) > 0; }
    template <class T>
    std::size_t count() const {
        return count(type_of_or_null<T>());
    }
    template <class T>
    bool any() const {
        return count(type_of_or_null<T>()) > 0;
    }
    // The entities that own a T, in insertion order (a snapshot); empty for a type the profile did not register.
    template <class T>
    std::vector<Entity> entities_with() const {
        return entities_with(type_of_or_null<T>());
    }

    // ------------------------------------------------------------- hierarchy
    // keepWorldTransform: recompute the local Transform so the world pose is unchanged.
    // `index` is the place among the new parent's children (0 = first, after removing `child` from its old place when
    // the parent does not change); negative or past the end = last (clamped, never an error here: commands and scripts
    // check the range first). It is ignored for a null parent: top-level entities stay in creation order. An entity
    // being destroyed (destroy() ran, flush() has not; itself or an ancestor) is not moved and takes no new child: its
    // subtree is already unregistered and goes away at the flush. A refused move logs a warning and changes nothing;
    // call check_set_parent first to get the teaching error.
    void set_parent(Entity child, Entity parent, bool keepWorldTransform = false, int index = -1);
    // The error set_parent would refuse with (child dead, parent dead, child or parent being destroyed, a cycle), or
    // ok.
    Result<void> check_set_parent(Entity child, Entity parent) const;
    // "" when `index` is a valid place for `moving` (or a new entity: kNullEntity) among `parent`'s children, else a
    // sentence that says what is wrong and the valid range. Valid: 0 .. number of other children; a null parent takes
    // no index.
    std::string check_child_index(Entity parent, Entity moving, double index) const;
    Entity parent(Entity e) const;  // kNullEntity for roots
    const std::vector<Entity>& children(Entity e) const;
    std::vector<Entity> roots() const;  // creation order
    bool is_ancestor(Entity ancestor, Entity e) const;

    // The parent's world matrix * the local TRS, from the root down (identity for a dead entity). It comes from a cache
    // that is filled on demand and kept until something that can change it is written, so reading the same entities
    // again costs a copy of 16 floats. THE RULES (docs/design/ARCHITECTURE_CORE.md, "The hierarchy cache"):
    //  * Every MUTABLE access to a Transform or an EntityInfo invalidates: World::get<T>(e) / get(e, type) / add /
    //    info(e) on a non-const World, a callback of each<Transform>, set_parent, set_world_position and set_active. So
    //    any way of writing (C++, reflection, scripts, commands, the inspector, animation) is seen, and a reader that
    //    only reads should hold a `const World&` (or call get through a const reference): reading through a mutable
    //    World counts as a write.
    //  * A Transform or EntityInfo reference KEPT from an earlier get and written to AFTER a world_matrix /
    //    active_in_hierarchy call is not seen (nothing marks that write): get it again after the read, or write before
    //    it.
    //  * Several threads may read (world_matrix, world_position, active_in_hierarchy, drawn_matrix) at once, a missing
    //    entry is filled under a small lock; none may write meanwhile (the usual rule for jobs: they read, the main
    //    thread writes). hierarchy_version() counts the invalidations that dropped a valid entry (one per write that
    //    found its entry valid, not one per entry of the subtree below it; create / destroy do not move it): equal
    //    values mean no cached value was dropped between two looks.
    Mat4 world_matrix(Entity e) const;
    Vec3 world_position(Entity e) const;
    // world_matrix() with the visual poses of the game feel effects (shake, squash; feel.h) multiplied into each entity
    // of the chain: what is DRAWN. Equal to world_matrix() while no such effect runs. Only drawing uses it; picking,
    // bounds, physics, audio and scripts read world_matrix() / the Transform, which an effect never changes.
    // With render interpolation (interpolation.h) each entity of the chain is also blended between its last two fixed steps.
    // blended = false leaves the render interpolation out (the game feel poses stay): what scripts, picking and UI hit tests
    // build their camera views from, so an answer never depends on how far past the last step the frame is.
    Mat4 drawn_matrix(Entity e, bool blended = true) const;
    // The LOCAL part of drawn_matrix: e's own matrix (position + layout offset, rotation, scale) with its visual pose, relative
    // to its parent. drawn_matrix(e) == drawn_matrix(parent) * drawn_local_matrix(e) in exact arithmetic; building it directly
    // never inverts the parent, so a parent that scales to zero cannot turn it into garbage. Identity for a dead entity.
    Mat4 drawn_local_matrix(Entity e, bool blended = true) const;
    // A local position and rotation that drawing uses instead of the Transform's (a headset's pose of this frame, newer
    // than the last step's). Never part of the game's state: not saved, not snapshotted, nothing but drawing reads it
    // (blended = false leaves it out). clear_drawn_poses() drops them all.
    void set_drawn_pose(Entity e, const Vec3& position, const Vec3& rotation);
    void clear_drawn_poses() { drawnPoses_.clear(); }
    bool drawn_pose(Entity e, Vec3& position, Vec3& rotation) const;
    // Converts into the parent's space. Does NOT move entity_revision(): physics and the feel system call it every frame; a caller
    // that makes an edit with it (a script setting a position, a command) calls bump_revision(e).
    void set_world_position(Entity e, Vec3 p);
    // How many writes dropped a cached world matrix or active-in-hierarchy answer that was valid (see world_matrix);
    // the entries below it that go with it are not counted one by one. It never goes down; reading through a const
    // World does not move it.
    std::uint64_t hierarchy_version() const;

    // ---- On a bone (BoneAttachment, bone_attachment.h) ----
    // Where an attached entity is drawn and simulated: its world matrix is the TARGET's world matrix times `bone` times its
    // offset, rotation and scale, instead of its parent's times its Transform, which is neither read nor written. Like the layout
    // offset below it only changes the matrix, so nothing of it is saved and children follow. It is composed when a matrix is
    // read, so a target that moves takes the entity with it at once; `bone` is as old as the last update_bone_attachments.
    struct BoneFrame {
        Entity target;
        Mat4 bone = Mat4::identity();  // the attach point in the target's space
        Vec3 offset{0, 0, 0};
        Vec3 rotation{0, 0, 0};  // degrees
        Vec3 scale{1, 1, 1};
        bool inheritScale = true;  // false: the scale of the target and of the bone is taken out, only `scale` is left
    };
    // False, with `e` left unattached, when it would make a cycle (the target hangs from `e` itself) or `target` is not alive.
    bool set_bone_frame(Entity e, const BoneFrame& frame);
    void clear_bone_frame(Entity e);
    const BoneFrame* bone_frame(Entity e) const;      // null: not attached
    std::vector<Entity> bone_frame_entities() const;  // the attached entities, sorted
    // The entity whose world matrix the one of `e` is built from: the target while attached, else the parent.
    Entity transform_parent(Entity e) const;
    // The Animators prepare_bone_attachments told to pose every step (so that the next call can take that back).
    std::vector<Entity>& bone_targets() { return boneTargets_; }

    // The UI layout's placement of a laid-out child (Panel / ScrollList children, ui.h): where the slot is, as an offset in UI
    // units in the parent's layout space, kept OUT of Transform.position (the author's own offset from the slot). It is
    // part of the entity's local matrix, so world_matrix / world_position / drawn_matrix of the child and of everything
    // below it include it, and `set_world_position` / the editor's gizmo subtract it again; it is never saved, never
    // snapshotted and never read by scripts as a field (`entity.position` stays the author's offset). Written only by
    // UiSystem::layout every frame (it clears the offset of what it did not place), erased with the entity and by clear().
    // Zero (no entry) for everything else; reading costs nothing while no entry exists.
    Vec2 ui_layout_offset(Entity e) const;
    // Sets the offset (zero removes the entry). Drops the cached matrices of the entity and its subtree when it changes.
    void set_ui_layout_offset(Entity e, Vec2 offset);
    // Every entity with a non-zero offset, in no particular order.
    std::vector<Entity> ui_layout_offset_entities() const;
    // Removes every offset except those of the entities `keep` answers true for, in place (no list of the entities is built).
    // Returns how many it removed. The cached matrices of the removed entities and their subtrees are dropped.
    std::size_t clear_ui_layout_offsets_except(const std::function<bool(Entity)>& keep);

    // The pose a UiMotion transition puts on a UI element right now, on top of its Transform and Tint: a movement in UI units,
    // a scale factor on x and y (about the element's own origin, like Transform.scale) and an alpha factor that multiplies the
    // Tint of the element and of everything below it. Like the layout offset it is part of the local matrix (world_matrix of the
    // element and its subtree include it), never saved, never snapshotted, and the layout slot of a Panel ignores it. Written by
    // UiSystem every frame; identity (no entry) for everything else. Erased with the entity and by clear().
    struct UiMotionPose {
        Vec2 offset{0, 0};
        Vec2 scale{1, 1};
        float alpha = 1.0f;
        bool identity() const { return offset.x == 0 && offset.y == 0 && scale.x == 1 && scale.y == 1 && alpha == 1; }
    };
    UiMotionPose ui_motion_pose(Entity e) const;
    // Sets the pose (the identity removes the entry). Drops the cached matrices of the entity and its subtree when it changes.
    void set_ui_motion_pose(Entity e, const UiMotionPose& pose);
    // True while at least one entity has a pose: renderers use it to skip the lookups otherwise.
    bool any_ui_motion_pose() const;
    // Every entity with a pose, in no particular order.
    std::vector<Entity> ui_motion_pose_entities() const;

    // --------------------------------------------------------------- misc
    SceneSettings& settings() { return settings_; }
    const SceneSettings& settings() const { return settings_; }
    WorldEvents& events() { return events_; }
    Rng& rng() { return rng_; }
    const Rng& rng() const { return rng_; }
    // Game feel (feel.h): the running camera shakes, flashes, squashes, knockbacks and hit-stops, and the player's
    // reduce motion / reduced effects choices. clear() drops the effects and keeps the choices.
    FeelState& feel() { return feel_; }
    const FeelState& feel() const { return feel_; }
    // The project's importLimits (factoria.json), set by the runtime: the readers that decode a project picture or a model on their
    // own (terrain heightmaps, holes and splat maps, bone outlines, run-time glTF colliders, surfaces and skeletons) refuse a
    // file over them (fa/core/import_limits.h). Written on the main thread only (the runtime, when it reads or reloads factoria.json);
    // a background job that decodes a file takes a COPY of the limits when it is launched, never a reference to this member.
    // `import_limits_generation` counts the changes of the limits (setting the same values again is not one): a cache of something read
    // under the limits (a collider shape, a skeleton, a particle mesh, an occluder) keeps the generation it was made under and reads the
    // file again when it differs, so a model refused under low limits loads once they are raised and the other way round.
    const ImportLimits& import_limits() const { return importLimits_; }
    std::uint64_t import_limits_generation() const { return importLimitsGeneration_; }
    void set_import_limits(const ImportLimits& limits) {
        if (limits == importLimits_) return;
        importLimits_ = limits;
        ++importLimitsGeneration_;
    }
    // render.terrainDisplacementTriangles, set by the runtime: 0 = the layers of a Terrain do not move its ground.
    std::uint64_t terrain_relief_triangles() const { return terrainReliefTriangles_; }
    void set_terrain_relief_triangles(std::uint64_t limit) { terrainReliefTriangles_ = limit; }
    // render.displacementTriangles of factoria.json, set by the runtime (0: fa::displacement::kDefaultTriangles): the
    // limit of a displaced mesh is part of its file, so whoever makes that file (the renderer, a collider) uses the same.
    std::uint64_t displacement_triangles() const { return displacementTriangles_; }
    void set_displacement_triangles(std::uint64_t limit) {
        if (limit == displacementTriangles_) return;
        displacementTriangles_ = limit;
        ++importLimitsGeneration_;  // the colliders made under the old one are made again
    }
    // True in an exported game (the player), set by the runtime: its files are the ones the export packed, so nothing is
    // made from a source file there (Collider3D.meshError reads the packed cluster file).
    bool exported_game() const { return exportedGame_; }
    void set_exported_game(bool exported) { exportedGame_ = exported; }
    // Render interpolation (interpolation.h): the project default, the records of the interpolated entities and the poses
    // drawn_matrix blends this frame. clear() forgets the records and keeps the settings.
    InterpState& interp() { return interp_; }
    const InterpState& interp() const { return interp_; }
    // The pose `e` has now is a jump, not a move: the next draw shows it where it is instead of blending from where it was.
    void interp_teleport(Entity e);
    // How many times interp_teleport was called for `e`: a system that takes a velocity from two poses compares it.
    std::uint32_t teleport_count(Entity e) const;
    // Calls visit(ctx, entity, transform) for every Transform, in place, WITHOUT counting as a write (the hierarchy cache
    // keeps what it holds): for systems that only read every pose (render interpolation).
    void walk_transforms_readonly(void* ctx, void (*visit)(void* ctx, Entity e, const Transform& t)) const;
    // The part of the screen covered by a notch, rounded corners or system bars, in DESIGN pixels (the renderer's
    // target size, origin top-left). The windowed runtime sets it every frame from the device; a headless run or a test
    // sets it to try a "notched device". Anchored items with `safeArea` stay inside what is left (anchor_point,
    // ui_rect.h). Survives clear() and scene loads: it describes the device, not the scene.
    const EdgeInsets& safe_insets() const { return safeInsets_; }
    void set_safe_insets(const EdgeInsets& insets) { safeInsets_ = insets; }

    // The interface scale `ui.scale` (1 = as written; ui_rect.h explains what it multiplies). The runtime sets it from
    // the project default and from `ui.scale = ...`; a test sets it directly. Survives clear() and scene loads, like
    // the safe insets: it is a setting of the player, not of the scene.
    float ui_scale() const { return uiScale_; }
    void set_ui_scale(float scale) { uiScale_ = scale; }

    // Tooltips (ui_tooltip.h): the project's delay and style (a setting of the game, so it survives clear() and scene
    // loads like ui_scale()) and the tooltip on screen now, which fa_ui writes every frame, fa_render draws and a scene
    // load removes.
    const UiTooltipSettings& ui_tooltip_settings() const { return tooltipSettings_; }
    void set_ui_tooltip_settings(const UiTooltipSettings& s) { tooltipSettings_ = s; }
    const UiTooltipView& ui_tooltip() const { return tooltip_; }
    UiTooltipView& ui_tooltip() { return tooltip_; }

    // True when the game's current language is written right to left. The runtime sets it with the language
    // (localization pass); Text align start / end and Panel direction auto read it; a test sets it to try a
    // right-to-left language. Survives clear() and scene loads, like the safe insets.
    bool rtl() const { return rtl_; }
    void set_rtl(bool rtl) { rtl_ = rtl; }
    // `ui.mirrorRtl` (factoria.json "ui": {"mirrorRtl"}, default true): in a right-to-left language the screen-space UI
    // is drawn mirrored (ui_rect.h, ui_mirrored). The runtime sets it from the project and from `ui.mirrorRtl = ...`;
    // survives clear() and scene loads, like rtl().
    bool ui_mirror_rtl() const { return uiMirrorRtl_; }
    void set_ui_mirror_rtl(bool on) { uiMirrorRtl_ = on; }
    // True when the UI is mirrored right now: ui_mirror_rtl() and rtl().
    bool ui_mirror() const { return uiMirrorRtl_ && rtl_; }
    // The game's current language tag ("" = English / localization off): what a Chart writes its axis labels in. Set by
    // the runtime with the language, like rtl(); survives clear() and scene loads.
    const std::string& language() const { return language_; }
    void set_language(std::string language) { language_ = std::move(language); }

    std::uint64_t frame() const { return frame_; }
    double time() const { return time_; }  // simulated seconds since scene start
    void advance_clock(double dt) {
        time_ += dt;
        ++frame_;
    }
    void reset_clock() {
        time_ = 0;
        frame_ = 0;
    }

    // Source scene path this world was loaded from ("" if built in code).
    const std::string& scene_path() const { return scenePath_; }
    void set_scene_path(std::string p) { scenePath_ = std::move(p); }
    // Counts the scene loads of this world: it grows by one on every load, also when the same scene is loaded again,
    // and clear() keeps it. The script API shows it as scene.generation.
    std::uint64_t scene_generation() const { return sceneGeneration_; }
    void bump_scene_generation() { ++sceneGeneration_; }

    // How many effects (Vfx) play or still hold child entities: what the `vfx.play` budget counts (kVfxMaxPlaying).
    // update_vfx recounts it every step and vfx_play adds the effect it starts; clear() sets it back to 0.
    int vfx_live() const { return vfxLive_; }
    void set_vfx_live(int n) { vfxLive_ = n < 0 ? 0 : n; }

    // The procedural meshes (mesh_store.h) scripts built with mesh.create: used as MeshRenderer.mesh by their "mesh:N"
    // id. clear() (every scene load that is not additive) releases them all.
    MeshStore& meshes() { return meshes_; }
    const MeshStore& meshes() const { return meshes_; }

    // The displacement reliefs being made for this world (mesh_relief.h); null until one is asked for without waiting.
    std::shared_ptr<displacement::ReliefQueue>& relief_queue() { return reliefs_; }
    const std::shared_ptr<displacement::ReliefQueue>& relief_queue() const { return reliefs_; }

    // The state of this world's ParticleEmitters (particle_store.h): the live particles, their random sequences and
    // what the renderer draws. Owned by the world, so two worlds that have entities with the same handle (the editor's
    // scene and its Play session) never see each other's emitters. clear() empties it.
    ParticleStore& particles() { return *particles_; }
    const ParticleStore& particles() const { return *particles_; }
    // Skid marks and sprays of the vehicles (ground_fx.h): presentation, not saved and not hashed. clear() empties it.
    GroundFx& ground_fx() { return *groundFx_; }
    const GroundFx& ground_fx() const { return *groundFx_; }
    // The heights of this world's Terrain components (terrain.h): loaded from their heightmaps the first time the renderer, physics or
    // a script asks, and shared by all of them. clear() releases them.
    TerrainStore& terrain() { return *terrain_; }
    const TerrainStore& terrain() const { return *terrain_; }
    // The "entity|clip" pairs update_sprite_animators() already warned about (a SpriteAnimator.clip its sheet does not
    // have), so each is said once per scene. clear() forgets them.
    std::set<std::string>& warned_sprite_clips() { return warnedSpriteClips_; }

    // ------------------------------------------------- whose machine this is (multiplayer)
    // The peer this machine is in a network session (0: the server that started it), -1 without one. The session says it.
    // A fact of the machine, not of the world: kept across clear(), never saved, hashed or put in a snapshot.
    std::int32_t net_peer() const { return netPeer_; }
    void set_net_peer(std::int32_t peer) { netPeer_ = peer; }

    // ------------------------------------------------- floating origin (M75.4, docs/BIG_WORLDS.md)
    // The world position, in double precision, of the engine's local (0, 0, 0): (0, 0, 0) unless a rebase moved it. Transform stays a
    // float, so the engine keeps what is near the camera near (0, 0, 0) by shifting every root entity by -offset and adding the offset
    // here. The absolute position of an entity is origin() + its local world position (absolute_position); scene files, saves and
    // network snapshots store absolute positions or the origin next to the locals. Set by a scene load and by rebase(); clear()
    // puts it back to (0, 0, 0).
    const DVec3& origin() const { return origin_; }
    // Sets the origin without moving anything (a scene load: the entities it creates carry the locals of the file). The origin
    // observers are called with the change (origin - the old origin) when it is not zero, as for a rebase: what an observer keeps in
    // world space stays where it is in absolute space. clear() does the same when it puts the origin back to (0, 0, 0).
    void set_origin(const DVec3& origin);
    // How many times rebase() moved the origin since the scene was loaded (clear() resets it).
    std::uint64_t rebase_count() const { return rebaseCount_; }
    // origin() + world_position(e), added in double: exact to about a micrometre at 10 000 km. (0, 0, 0) for a dead entity's local part.
    DVec3 absolute_position(Entity e) const { return origin_ + to_dvec3(world_position(e)); }
    // The local position the absolute position `p` has now: float(p - origin()). Precise near the origin, rounded to a float far from it.
    Vec3 to_local(const DVec3& p) const { return to_vec3(p - origin_); }
    // The absolute position of a local position: origin() + local.
    DVec3 to_absolute(Vec3 local) const { return origin_ + to_dvec3(local); }
    // Moves the origin by `offset` (world metres; 2D: pixels) and shifts everything the World holds so nothing moves in the world:
    // the position of every ROOT entity -= offset (children follow through the hierarchy; a root with a UI widget or a screen-space
    // Sprite, Shape2D, Text or ParticleEmitter is screen-space and stays), the render interpolation records of those roots, the
    // live particles and trails of world-space emitters, queued game feel spawns and screen effects at a world point, and the
    // world-space points components hold (Joint2D/Joint3D connectedAnchor with no `connected`, NavLink3D.end, LightProbeGroup.points).
    // Then every origin observer is called with the offset. Main thread, between fixed steps (Engine::rebase_origin does the
    // physics, audio and navigation in the same call). `offset` should be a whole multiple of the project's floatingOrigin.step on
    // every axis (a power of two: the shift of a position that is far from 0 is then exact in float and the origin, a sum of
    // multiples, stays exact in double and reversible); rebase itself accepts any finite offset.
    void rebase(Vec3 offset);
    // Called by rebase() after the world shifted, with the offset (and by set_origin() / clear() with the change of the origin). The renderer registers one to shift what it keeps in world space
    // (motion-vector history, shadow snapping, probes...). Returns an id for remove_origin_observer.
    using OriginCallback = std::function<void(const DVec3& offset)>;
    int on_origin_shifted(OriginCallback cb);
    void remove_origin_observer(int id);
    // Expires when this World is destroyed: a system that registered an origin observer and may outlive the world (the renderer, which
    // serves whatever world it is given) asks it before remove_origin_observer, so it never touches a dead world.
    std::weak_ptr<const void> lifetime() const { return lifetime_; }

    // Observers (physics/audio/script systems release resources, editor refreshes).
    using EntityCallback = std::function<void(Entity)>;
    int on_destroy(EntityCallback cb);  // called right before an entity is erased
    // Called right before World::remove(e, type) (remove<T>, the commands, undo) takes a `type` component off an entity that
    // stays alive, while the component and the entity's other components are still intact: a system that took something from
    // them gives it back here (LipSync and Face, see Engine). Not called when the entity is destroyed, for a component that is
    // not there, or for the components a clear() drops. The callback must not add components, nor remove any of `e` or of
    // `type` (Ragdoll takes back a joint it lent to another entity). Returns an id for remove_observer.
    int on_component_removed(const TypeInfo& type, EntityCallback cb);
    void remove_observer(int id);  // either kind of observer

    // The registered type of T, or null when this player's profile left it out (see the note at add<T>()).
    template <class T>
    static const TypeInfo* type_of_or_null() {
        return TypeRegistry::global().of<T>();
    }
    // The registered type of T. For a caller that has already checked the feature (or a type every player registers:
    // Transform, Sprite...): stops with a message when T is not registered. A system that may run in a player without T
    // asks type_of_or_null<T>() or uses get<T>() / each<T>() / entities_with<T>(), which are null-safe.
    template <class T>
    static const TypeInfo& type_of() {
        const TypeInfo* t = TypeRegistry::global().of<T>();
        FA_ASSERT(t != nullptr,
                  "component type not registered (did you call ensure_builtin_components / register it?)");
        return *t;
    }

private:
    // capture() and restore() (world_snapshot.h).
    template <class>
    friend struct snap::Access;
    // update_puppets2d (puppet2d.h) keeps the runtime state of every Puppet2D in puppets2d_; clear() empties it.
    friend Puppet2DStore& puppet2d_store(World& w);
    friend const Puppet2DStore& puppet2d_store(const World& w);
    // update_weather keeps what Weather wrote and published in weather_; clear() empties it.
    friend WeatherStore& weather_store(World& w);
    friend const WeatherStore& weather_store(const World& w);
    // water.ripple (fa/scene/water.h) queues the ripples a script asks for in waterRipples_; the water renderer takes them each frame; clear() empties it.
    friend WaterRippleQueue& water_ripple_queue(World& w);
    friend const WaterRippleQueue& water_ripple_queue(const World& w);
    // update_character_appearance keeps the runtime state of every CharacterAppearance in characterAppearances_; clear() empties it.
    friend CharacterAppearanceStore& character_appearance_store(World& w);
    friend const CharacterAppearanceStore& character_appearance_store(const World& w);
    struct Impl;
    // add<T>() of a type the profile did not register: stops with a message that says what to do.
    [[noreturn]] static void add_unregistered();
    // A mutable reference to a component of `type` of `e` is about to be given out: drops what the hierarchy cache
    // keeps when it is a Transform or an EntityInfo.
    void note_mutable_access(Entity e, const TypeInfo& type);
    // The local matrix of `e` with its game feel and (when `ip` is not null) render interpolation poses.
    // `late`: with the pose of set_drawn_pose.
    Mat4 drawn_local(Entity e, const InterpState* ip, bool late) const;
    struct DrawnPose {
        std::uint64_t bits = 0;
        Vec3 position, rotation;
    };
    std::vector<DrawnPose> drawnPoses_;  // a few at most: a headset's camera and hands
    std::unique_ptr<Impl> impl_;
    SceneSettings settings_;
    WorldEvents events_;
    Rng rng_;
    FeelState feel_;
    InterpState interp_;
    std::vector<Entity> boneTargets_;
    ImportLimits importLimits_;
    std::uint64_t importLimitsGeneration_ = 0;
    std::uint64_t displacementTriangles_ = 0;
    std::uint64_t terrainReliefTriangles_ = 500'000;
    bool exportedGame_ = false;
    EdgeInsets safeInsets_;
    float uiScale_ = 1.0f;
    UiTooltipSettings tooltipSettings_;
    UiTooltipView tooltip_;
    bool rtl_ = false;
    bool uiMirrorRtl_ = true;
    std::string language_;
    std::uint64_t frame_ = 0;
    double time_ = 0.0;
    std::string scenePath_;
    std::uint64_t sceneGeneration_ = 0;
    int vfxLive_ = 0;
    MeshStore meshes_;
    std::shared_ptr<displacement::ReliefQueue> reliefs_;
    std::unique_ptr<ParticleStore> particles_;
    std::unique_ptr<GroundFx> groundFx_;
    std::unique_ptr<Puppet2DStore> puppets2d_;
    std::unique_ptr<WeatherStore> weather_;
    std::unique_ptr<WaterRippleQueue> waterRipples_;
    std::unique_ptr<CharacterAppearanceStore> characterAppearances_;
    std::unique_ptr<TerrainStore> terrain_;
    std::set<std::string> warnedSpriteClips_;
    DVec3 origin_;
    std::int32_t netPeer_ = -1;
    std::uint64_t rebaseCount_ = 0;
    std::vector<std::pair<int, OriginCallback>> originObservers_;
    int nextOriginObserver_ = 1;
    std::shared_ptr<const void> lifetime_ = std::make_shared<char>(0);
};

}  // namespace fa
