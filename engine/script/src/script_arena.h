// The script heap in memory of our own: a two-level segregated-fit allocator (TLSF) whose free lists and bounds live inside
// that memory, so copying the used part of it is the whole state of the allocator and of every object in it, and copying
// it back puts the heap back exactly (same addresses, same free lists, so the same future allocations).
// Two shapes: one range of address space reserved once and committed as it grows (desktop and mobile), or a chain of chunks
// taken one at a time (the web, where reserving address space takes the memory). No allocation crosses two chunks, and a
// chunk, once taken, is never given back: an image's addresses stay good for the life of the arena.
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
    static constexpr std::size_t kWebChunk = 4u << 20;

    // The arena of this platform, holding at most about `capacity` bytes. One range: reserves `capacity` of address space;
    // when the system refuses, half of it and so on down to 16 MB. The web: chunks of kWebChunk (or one allocation's size).
    // nullptr when not even the start could be had.
    static std::unique_ptr<ScriptArena> create(std::size_t capacity);
    // The chunked shape on any platform (the web's; tests use it natively).
    static std::unique_ptr<ScriptArena> create_chunked(std::size_t chunkBytes, std::size_t capacity);
    ~ScriptArena();
    ScriptArena(const ScriptArena&) = delete;
    ScriptArena& operator=(const ScriptArena&) = delete;

    // The functions for JS_NewRuntime2, with `this` as their opaque.
    static const JSMallocFunctions& functions();

    void* allocate(std::size_t size);
    void* reallocate(void* ptr, std::size_t size);
    void free(void* ptr);
    static std::size_t usable_size(const void* ptr);

    // Bytes an image of the heap takes: what is in use, from the start of each chunk to the end of its highest block.
    std::size_t used() const;
    std::size_t capacity() const { return capacity_; }
    std::size_t committed() const { return committed_; }  // memory taken from the system; it only grows
    std::size_t chunks() const { return chunks_.size(); }

    // Copies the used part into `out` (which keeps its capacity between calls).
    void capture(std::vector<std::uint8_t>& out) const;
    // Puts an image back. False when the pages it needs cannot be committed or it is not an image of this arena; the
    // heap is then unchanged.
    bool prepare_restore(const std::vector<std::uint8_t>& image);  // checks it and commits its memory
    bool restore(const std::vector<std::uint8_t>& image);

    // Walks every block and checks the invariants (tests). "" when the arena is sound.
    const char* check() const;

private:
    struct Block;
    struct Control;
    struct Chunk {
        std::uint8_t* base;
        std::size_t size;
    };
    ScriptArena(std::size_t capacity, std::size_t chunkBytes) : capacity_(capacity), chunkBytes_(chunkBytes) {}
    bool init(std::size_t firstBytes);
    bool add_chunk(std::size_t bytes);
    bool ensure_committed(std::size_t end);  // one range only: [0, end) of it
    bool next_chunk(std::size_t need);
    void close_chunk();
    Control& control() const;
    bool is_top(const Block* b) const;
    void insert(Block* b);
    void remove(Block* b);
    Block* find(std::size_t size);
    void release(Block* b);
    void trim(Block* b, std::size_t size);
    void link_next(Block* b);

    std::vector<Chunk> chunks_;  // the physical memory, outside every image; chunks_[0] starts with the Control
    std::size_t capacity_ = 0;
    std::size_t chunkBytes_ = 0;  // 0: one range
    std::size_t committed_ = 0;
};

}  // namespace fa
