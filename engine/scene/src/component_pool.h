// Type-erased storage for one component type.
//
//  * Elements live in fixed-size pages, so a component pointer stays valid
//    until that component is removed (adding others never moves it).
//  * Freed slots are reused LIFO through a free list.
//  * `order_` lists (entity, slot) in insertion order and drives iteration.
//    Removal leaves a tombstone instead of swap-and-pop, so order never changes;
//    the list is compacted when tombstones dominate. Determinism over speed.
//  * walk() visits the owners in place, by index over `order_`. While a walk runs
//    compaction is held back (a counter, so walks nest), so the indices stay valid
//    whatever the callback adds or removes; the last walk to end compacts.
//  * Main thread only: walking_ and generation_ are plain integers (jobs read through World, they never add or remove).
#pragma once

#include <cstddef>
#include <memory>
#include <vector>

#include "fa/core/reflect.h"

namespace fa {

class ComponentPool {
public:
    explicit ComponentPool(const TypeInfo& type);
    ~ComponentPool();
    ComponentPool(const ComponentPool&) = delete;
    ComponentPool& operator=(const ComponentPool&) = delete;

    const TypeInfo& type() const { return *type_; }
    std::size_t size() const { return count_; }

    // Default-constructs a component for `e`, or returns the existing one.
    void* add(Entity e);
    void* get(Entity e) const;  // nullptr if `e` has none (or the handle is stale)
    bool has(Entity e) const { return get(e) != nullptr; }
    bool remove(Entity e);  // false if there was nothing to remove
    void clear();

    // Makes this pool hold what `src` (a pool of the same type) holds: the same owners in the same slots and order, the
    // same free list. A component whose slot keeps its owner is the same object before and after (its pointer and what it
    // owns stay); the others are constructed again. `copy` fills every component. Allocates nothing once this pool has had
    // the size of `src`.
    using Copy = void (*)(void* ctx, Entity e, void* dst, const void* src);
    void mirror(const ComponentPool& src, Copy copy, void* ctx);

    // Snapshot of owners in insertion order.
    std::vector<Entity> entities() const;

    // Calls visit(ctx, entity, component) for every owner, in insertion order, without copying the list. Safe while
    // `visit` adds or removes components of ANY type (this one included), destroys entities or starts another walk of
    // this pool. Owners added during the walk are not visited (it stops at the end the list had when it began); an
    // owner removed before its turn is skipped (also when it is added again: that is a new entry, past the end).
    // clear() during the walk ends it.
    using Visit = void (*)(void* ctx, Entity e, void* component);
    void walk(Visit visit, void* ctx);

private:
    static constexpr std::size_t kPageSize = 64;
    static constexpr std::uint32_t kNone = UINT32_MAX;

    struct OrderEntry {
        Entity entity;  // null = tombstone
        std::uint32_t slot;
    };

    void* slot_ptr(std::uint32_t slot) const;
    void add_page();
    void owners_by_slot(std::vector<Entity>& out) const;
    void compact();
    void compact_if_needed();

    const TypeInfo* type_;
    struct PageDeleter {
        std::align_val_t align;
        void operator()(std::byte* p) const { ::operator delete(p, align); }
    };
    std::vector<std::unique_ptr<std::byte, PageDeleter>> pages_;
    std::vector<std::uint32_t> freeSlots_;
    std::uint32_t nextSlot_ = 0;
    std::vector<OrderEntry> order_;
    std::vector<std::uint32_t> posByEntity_;  // entity.index -> position in order_ (kNone if absent)
    std::size_t count_ = 0;
    std::size_t tombstones_ = 0;
    std::uint32_t walking_ = 0;                      // walks in progress: compaction waits for 0
    std::uint32_t generation_ = 0;                   // bumped by clear() and mirror(): a walk in progress ends
    std::vector<Entity> mineBySlot_, theirsBySlot_;  // scratch of mirror()
};

}  // namespace fa
