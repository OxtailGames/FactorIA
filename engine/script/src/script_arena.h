// The script heap in one block of address space: a two-level segregated-fit allocator (TLSF) whose free lists and bounds
// live inside the block, so copying [base, base + used()) is the whole state of the allocator and of every object in it,
// and copying it back puts the heap back exactly (same addresses, same free lists, so the same future allocations).
// One runtime, one thread.
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <vector>

struct JSMallocFunctions;  // quickjs.h

namespace fa {

class ScriptArena {
public:
    // Reserves `reserveBytes` of address space; when the system refuses, half of it and so on down to 16 MB.
    // nullptr when not even that could be had.
    static std::unique_ptr<ScriptArena> create(std::size_t reserveBytes);
    ~ScriptArena();
    ScriptArena(const ScriptArena&) = delete;
    ScriptArena& operator=(const ScriptArena&) = delete;

    // The functions for JS_NewRuntime2, with `this` as their opaque.
    static const JSMallocFunctions& functions();

    void* allocate(std::size_t size);
    void* reallocate(void* ptr, std::size_t size);
    void free(void* ptr);
    static std::size_t usable_size(const void* ptr);

    // Bytes of the block in use, from its start to the end of the highest live allocation.
    std::size_t used() const;
    std::size_t reserved() const { return reserved_; }
    std::size_t committed() const { return committed_; }

    // Copies the used part into `out` (which keeps its capacity between calls).
    void capture(std::vector<std::uint8_t>& out) const;
    // Puts an image back. False when the pages it needs cannot be committed; the heap is then unchanged.
    bool restore(const std::vector<std::uint8_t>& image);

    // Walks every block and checks the invariants (tests). "" when the arena is sound.
    const char* check() const;

private:
    struct Block;
    struct Control;
    ScriptArena(std::uint8_t* base, std::size_t reserved) : base_(base), reserved_(reserved) {}
    bool init();
    bool ensure_committed(std::size_t end);
    Control& control() const;
    void insert(Block* b);
    void remove(Block* b);
    Block* find(std::size_t size);
    void release(Block* b);
    void trim(Block* b, std::size_t size);
    void link_next(Block* b);

    std::uint8_t* base_ = nullptr;
    std::size_t reserved_ = 0;
    std::size_t committed_ = 0;  // physical state, outside the image: it only grows
};

}  // namespace fa
