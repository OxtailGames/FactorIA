#include "script_arena.h"

#include <quickjs.h>

#include <algorithm>
#include <bit>
#include <cstddef>
#include <cstring>
#include <new>

#include "script_vmem.h"

namespace fa {

namespace {
constexpr std::size_t kAlign = 16;
constexpr std::size_t kMinPayload = 16;
constexpr int kSlLog2 = 4;
constexpr int kSlCount = 1 << kSlLog2;
constexpr std::size_t kSmall = 256;  // payloads below this are listed by exact size (fl 0)
constexpr int kFlShift = 8;          // log2(kSmall)
constexpr int kFlCount = 40;         // payloads up to 2^47
constexpr std::size_t kCommitStep = 1u << 20;
[[maybe_unused]] constexpr std::size_t kFloor = 16u << 20;  // the least address space a range is worth (not the web)
constexpr std::size_t kMaxChunks = 512;
constexpr std::size_t kFree = 1;

constexpr std::size_t round_up(std::size_t n, std::size_t to) { return (n + to - 1) / to * to; }

int log2_of(std::size_t n) { return static_cast<int>(std::bit_width(n)) - 1; }

void mapping(std::size_t size, int& fl, int& sl) {
    if (size < kSmall) {
        fl = 0;
        sl = static_cast<int>(size / kAlign);
        return;
    }
    const int top = log2_of(size);
    fl = top - kFlShift + 1;
    sl = static_cast<int>(size >> (top - kSlLog2)) ^ kSlCount;
}
}  // namespace

// 16 bytes on every platform, so payloads are 16-aligned. A free block keeps its list links in its payload.
struct alignas(16) ScriptArena::Block {
    std::size_t sizeFlags = 0;  // payload bytes (a multiple of 16) | kFree
    Block* prevPhys = nullptr;  // the block before this one in memory

    std::size_t size() const { return sizeFlags & ~kFree; }
    bool is_free() const { return (sizeFlags & kFree) != 0; }
    std::uint8_t* payload() { return reinterpret_cast<std::uint8_t*>(this) + sizeof(Block); }
    std::uint8_t* end() { return payload() + size(); }
    static Block* of(const void* p) {
        return reinterpret_cast<Block*>(const_cast<std::uint8_t*>(static_cast<const std::uint8_t*>(p)) - sizeof(Block));
    }
};

namespace {
struct FreeLinks {
    void* next;
    void* prev;
};
}  // namespace

#ifdef _MSC_VER
#pragma warning(push)
#pragma warning(disable : 4324)  // padded because of alignas: that is the point
#endif
// At the start of the arena, so it is part of every image.
struct alignas(16) ScriptArena::Control {
    std::uint8_t* top = nullptr;    // end of the last block of the chunk being filled; from here on it is unused
    std::uint8_t* limit = nullptr;  // where blocks of that chunk may reach (a chain keeps room for the end marker)
    Block* last = nullptr;          // the highest block of that chunk (always in use), or null
    std::size_t chunks = 1;         // chunks in use: the last of them is the one being filled
    std::size_t lengths[kMaxChunks] = {};  // bytes in use of each chunk that was closed, its end marker included
    std::uint64_t flMap = 0;
    std::uint32_t slMap[kFlCount] = {};
    Block* heads[kFlCount][kSlCount] = {};
};
#ifdef _MSC_VER
#pragma warning(pop)
#endif

ScriptArena::Control& ScriptArena::control() const { return *reinterpret_cast<Control*>(chunks_.front().base); }

std::unique_ptr<ScriptArena> ScriptArena::create(std::size_t capacity) {
#if defined(__EMSCRIPTEN__)
    return create_chunked(kWebChunk, capacity);
#else
    const std::size_t unit = vmem::granularity();
    for (std::size_t bytes = std::max(capacity, kFloor);; bytes /= 2) {
        const std::size_t rounded = bytes / unit * unit;
        std::unique_ptr<ScriptArena> a(new ScriptArena(rounded, 0));
        if (a->init(rounded)) return a;
        if (bytes / 2 < kFloor) return nullptr;
    }
#endif
}

std::unique_ptr<ScriptArena> ScriptArena::create_chunked(std::size_t chunkBytes, std::size_t capacity) {
    chunkBytes = round_up(std::max(chunkBytes, sizeof(Control) + 2 * sizeof(Block) + kMinPayload), vmem::granularity());
    std::unique_ptr<ScriptArena> a(new ScriptArena(std::max(capacity, chunkBytes), chunkBytes));
    if (!a->init(chunkBytes)) return nullptr;
    return a;
}

// One more chunk of physical memory: a range is reserved (committed as it fills), a chunk of a chain is committed whole.
bool ScriptArena::add_chunk(std::size_t bytes) {
    void* p = vmem::reserve(bytes);
    if (!p) return false;
    if (chunkBytes_ && !vmem::commit(p, 0, bytes)) {
        vmem::release(p, bytes);
        return false;
    }
    chunks_.push_back({static_cast<std::uint8_t*>(p), bytes});
    if (chunkBytes_) committed_ += bytes;
    return true;
}

bool ScriptArena::init(std::size_t firstBytes) {
    chunks_.reserve(chunkBytes_ ? kMaxChunks : 1);
    if (!add_chunk(firstBytes)) return false;
    if (!chunkBytes_ && !ensure_committed(sizeof(Control))) return false;
    std::uint8_t* base = chunks_.front().base;
    Control* c = new (base) Control();
    c->top = base + round_up(sizeof(Control), kAlign);
    c->limit = base + firstBytes - (chunkBytes_ ? sizeof(Block) : 0);
    return true;
}

ScriptArena::~ScriptArena() {
    for (const Chunk& k : chunks_) vmem::release(k.base, k.size);
}

bool ScriptArena::ensure_committed(std::size_t end) {
    if (chunkBytes_ || end <= committed_) return true;  // a chain's chunks are committed whole
    const Chunk& range = chunks_.front();
    if (end > range.size) return false;
    const std::size_t to = std::min(range.size, round_up(end, std::max(kCommitStep, vmem::granularity())));
    if (!vmem::commit(range.base, committed_, to)) return false;
    committed_ = to;
    return true;
}

// Ends the chunk being filled: what is left of it becomes a free block, and after it an end marker (a block of size 0 that
// is never free) stops any join or walk at the edge of the chunk.
void ScriptArena::close_chunk() {
    Control& c = control();
    const std::size_t room = static_cast<std::size_t>(c.limit - c.top);
    Block* marker = reinterpret_cast<Block*>(c.top);
    Block* tail = nullptr;
    Block* before = c.last;
    if (room >= sizeof(Block) + kMinPayload) {
        tail = reinterpret_cast<Block*>(c.top);
        tail->sizeFlags = (room - sizeof(Block)) | kFree;
        tail->prevPhys = c.last;
        marker = reinterpret_cast<Block*>(c.limit);
        before = tail;
    }
    marker->sizeFlags = 0;
    marker->prevPhys = before;
    c.lengths[c.chunks - 1] =
        static_cast<std::size_t>(reinterpret_cast<std::uint8_t*>(marker) - chunks_[c.chunks - 1].base) + sizeof(Block);
    if (tail) insert(tail);
}

// Moves on to a chunk with room for a block of `need` bytes (header included). Changes nothing when it cannot.
bool ScriptArena::next_chunk(std::size_t need) {
    if (!chunkBytes_) return false;
    std::size_t k = control().chunks;
    while (k < chunks_.size() && chunks_[k].size < need + sizeof(Block)) ++k;
    if (k == chunks_.size()) {
        if (k >= kMaxChunks || need > capacity_) return false;
        const std::size_t bytes = round_up(std::max(chunkBytes_, need + sizeof(Block)), vmem::granularity());
        std::size_t taken = 0;
        for (const Chunk& x : chunks_) taken += x.size;
        if (bytes > capacity_ || taken > capacity_ - bytes || !add_chunk(bytes)) return false;
    }
    // Chunks too small for this block, taken before a restore, are filled with one free block each on the way.
    for (;;) {
        close_chunk();
        Control& c = control();
        const Chunk& next = chunks_[c.chunks];
        c.top = next.base;
        c.limit = next.base + next.size - sizeof(Block);
        c.last = nullptr;
        if (c.chunks++ == k) return true;
    }
}

void ScriptArena::insert(Block* b) {
    Control& c = control();
    int fl = 0, sl = 0;
    mapping(b->size(), fl, sl);
    auto* links = reinterpret_cast<FreeLinks*>(b->payload());
    links->prev = nullptr;
    links->next = c.heads[fl][sl];
    if (c.heads[fl][sl]) reinterpret_cast<FreeLinks*>(c.heads[fl][sl]->payload())->prev = b;
    c.heads[fl][sl] = b;
    c.flMap |= std::uint64_t(1) << fl;
    c.slMap[fl] |= 1u << sl;
}

void ScriptArena::remove(Block* b) {
    Control& c = control();
    int fl = 0, sl = 0;
    mapping(b->size(), fl, sl);
    auto* links = reinterpret_cast<FreeLinks*>(b->payload());
    Block* next = static_cast<Block*>(links->next);
    Block* prev = static_cast<Block*>(links->prev);
    if (next) reinterpret_cast<FreeLinks*>(next->payload())->prev = prev;
    if (prev)
        reinterpret_cast<FreeLinks*>(prev->payload())->next = next;
    else {
        c.heads[fl][sl] = next;
        if (!next) {
            c.slMap[fl] &= ~(1u << sl);
            if (!c.slMap[fl]) c.flMap &= ~(std::uint64_t(1) << fl);
        }
    }
}

// A free block that holds at least `size` bytes, or null. Looks only in lists whose every block is large enough.
ScriptArena::Block* ScriptArena::find(std::size_t size) {
    Control& c = control();
    std::size_t want = size;
    if (want >= kSmall) want += (std::size_t(1) << (log2_of(want) - kSlLog2)) - 1;
    int fl = 0, sl = 0;
    mapping(want, fl, sl);
    std::uint32_t slBits = c.slMap[fl] & (~0u << sl);
    if (!slBits) {
        const std::uint64_t flBits = fl + 1 < 64 ? c.flMap & (~std::uint64_t(0) << (fl + 1)) : 0;
        if (!flBits) return nullptr;
        fl = std::countr_zero(flBits);
        slBits = c.slMap[fl];
    }
    return c.heads[fl][std::countr_zero(slBits)];
}

// The highest block of the chunk being filled: nothing follows it. (Every other block has a next one: an end marker at
// least.) Compared for equality, since chunks are separate ranges.
bool ScriptArena::is_top(const Block* b) const { return const_cast<Block*>(b)->end() == control().top; }

void ScriptArena::link_next(Block* b) {
    if (is_top(b))
        control().last = b;
    else
        reinterpret_cast<Block*>(b->end())->prevPhys = b;
}

// Frees `b` (in no list): joins it with free neighbours, and lowers the top when it is the highest block.
void ScriptArena::release(Block* b) {
    Control& c = control();
    if (!is_top(b)) {
        Block* next = reinterpret_cast<Block*>(b->end());
        if (next->is_free()) {
            remove(next);
            b->sizeFlags = b->size() + sizeof(Block) + next->size();
        }
    }
    if (Block* prev = b->prevPhys; prev && prev->is_free()) {
        remove(prev);
        prev->sizeFlags = prev->size() + sizeof(Block) + b->size();
        b = prev;
    }
    if (is_top(b)) {
        c.top = reinterpret_cast<std::uint8_t*>(b);
        c.last = b->prevPhys;
        return;
    }
    b->sizeFlags = b->size() | kFree;
    link_next(b);
    insert(b);
}

// Cuts the block in use `b` down to `size` bytes when what is left over can be a block of its own.
void ScriptArena::trim(Block* b, std::size_t size) {
    if (b->size() < size + sizeof(Block) + kMinPayload) return;
    Block* rest = reinterpret_cast<Block*>(b->payload() + size);
    rest->sizeFlags = b->size() - size - sizeof(Block);
    rest->prevPhys = b;
    b->sizeFlags = size;
    link_next(rest);
    release(rest);
}

void* ScriptArena::allocate(std::size_t size) {
    if (size > capacity_) return nullptr;
    size = round_up(std::max(size, kMinPayload), kAlign);
    Control& c = control();
    if (Block* b = find(size)) {
        remove(b);
        b->sizeFlags = b->size();
        trim(b, size);
        return b->payload();
    }
    if (size + sizeof(Block) > static_cast<std::size_t>(c.limit - c.top) && !next_chunk(size + sizeof(Block)))
        return nullptr;
    if (!chunkBytes_ &&
        !ensure_committed(static_cast<std::size_t>(c.top - chunks_.front().base) + sizeof(Block) + size))
        return nullptr;
    Block* b = reinterpret_cast<Block*>(c.top);
    b->sizeFlags = size;
    b->prevPhys = c.last;
    c.last = b;
    c.top += sizeof(Block) + size;
    return b->payload();
}

void ScriptArena::free(void* ptr) {
    if (ptr) release(Block::of(ptr));
}

void* ScriptArena::reallocate(void* ptr, std::size_t size) {
    if (!ptr) return allocate(size);
    if (size == 0) {
        free(ptr);
        return nullptr;
    }
    if (size > capacity_) return nullptr;
    const std::size_t want = round_up(std::max(size, kMinPayload), kAlign);
    Control& c = control();
    Block* b = Block::of(ptr);
    const std::size_t have = b->size();
    if (want <= have) {
        trim(b, want);
        return ptr;
    }
    if (is_top(b)) {  // the highest block grows in place, when its chunk has the room
        if (want <= static_cast<std::size_t>(c.limit - b->payload())) {
            if (!chunkBytes_ && !ensure_committed(static_cast<std::size_t>(b->payload() - chunks_.front().base) + want))
                return nullptr;
            b->sizeFlags = want;
            c.top = b->end();
            return ptr;
        }
    } else if (Block* next = reinterpret_cast<Block*>(b->end());
               next->is_free() && have + sizeof(Block) + next->size() >= want) {
        remove(next);
        b->sizeFlags = have + sizeof(Block) + next->size();
        link_next(b);
        trim(b, want);
        return ptr;
    }
    void* moved = allocate(size);
    if (!moved) return nullptr;
    std::memcpy(moved, ptr, have);
    free(ptr);
    return moved;
}

std::size_t ScriptArena::usable_size(const void* ptr) { return ptr ? Block::of(ptr)->size() : 0; }

std::size_t ScriptArena::used() const {
    const Control& c = control();
    std::size_t total = static_cast<std::size_t>(c.top - chunks_[c.chunks - 1].base);
    for (std::size_t i = 0; i + 1 < c.chunks; ++i) total += c.lengths[i];
    return total;
}

void ScriptArena::capture(std::vector<std::uint8_t>& out) const {
    const Control& c = control();
    out.resize(used());
    std::size_t at = 0;
    for (std::size_t i = 0; i < c.chunks; ++i) {
        const std::size_t n = i + 1 < c.chunks ? c.lengths[i] : static_cast<std::size_t>(c.top - chunks_[i].base);
        std::memcpy(out.data() + at, chunks_[i].base, n);
        at += n;
    }
}

bool ScriptArena::prepare_restore(const std::vector<std::uint8_t>& image) {
    if (image.size() < sizeof(Control)) return false;
    // The image's own bounds, read from the Control at its start.
    std::uint8_t* top = nullptr;
    std::size_t count = 0;
    std::memcpy(&top, image.data() + offsetof(Control, top), sizeof(top));
    std::memcpy(&count, image.data() + offsetof(Control, chunks), sizeof(count));
    if (count == 0 || count > chunks_.size()) return false;
    std::size_t total = 0, first = 0;
    for (std::size_t i = 0; i < count; ++i) {
        std::size_t size = 0;
        if (i + 1 < count)
            std::memcpy(&size, image.data() + offsetof(Control, lengths) + i * sizeof(std::size_t),
                        sizeof(std::size_t));
        else
            size = static_cast<std::size_t>(top - chunks_[i].base);
        if (size > chunks_[i].size) return false;
        total += size;
        if (i == 0) first = size;
    }
    return total == image.size() && ensure_committed(first);
}

bool ScriptArena::restore(const std::vector<std::uint8_t>& image) {
    if (!prepare_restore(image)) return false;
    std::uint8_t* top = nullptr;
    std::size_t count = 0;
    std::memcpy(&top, image.data() + offsetof(Control, top), sizeof(top));
    std::memcpy(&count, image.data() + offsetof(Control, chunks), sizeof(count));
    std::size_t at = 0;
    for (std::size_t i = 0; i < count; ++i) {
        // The length of each chunk but the last is in the image's Control; the last one runs to its top.
        std::size_t size = 0;
        if (i + 1 < count)
            std::memcpy(&size, image.data() + offsetof(Control, lengths) + i * sizeof(std::size_t),
                        sizeof(std::size_t));
        else
            size = static_cast<std::size_t>(top - chunks_[i].base);
        std::memcpy(chunks_[i].base, image.data() + at, size);
        at += size;
    }
    return true;
}

const char* ScriptArena::check() const {
    Control& c = control();
    std::size_t freeBlocks = 0;
    for (std::size_t i = 0; i < c.chunks; ++i) {
        const bool filling = i + 1 == c.chunks;
        std::uint8_t* at = chunks_[i].base + (i == 0 ? round_up(sizeof(Control), kAlign) : 0);
        std::uint8_t* end = filling ? c.top : chunks_[i].base + c.lengths[i] - sizeof(Block);
        Block* prev = nullptr;
        while (at < end) {
            Block* b = reinterpret_cast<Block*>(at);
            if (b->prevPhys != prev) return "a block does not point at the one before it";
            if (b->size() < kMinPayload || b->size() % kAlign) return "a block has a bad size";
            if (b->is_free()) {
                ++freeBlocks;
                if (prev && prev->is_free()) return "two free blocks side by side";
            }
            prev = b;
            at = b->end();
        }
        if (at != end) return "the last block passes the end";
        if (filling) {
            if (c.last != prev) return "last is not the highest block";
            if (prev && prev->is_free()) return "the highest block is free";
        } else {
            const Block* marker = reinterpret_cast<Block*>(end);
            if (marker->sizeFlags != 0 || marker->prevPhys != prev) return "a closed chunk has no end marker";
        }
    }
    std::size_t listed = 0;
    for (int fl = 0; fl < kFlCount; ++fl)
        for (int sl = 0; sl < kSlCount; ++sl)
            for (Block* b = c.heads[fl][sl]; b;
                 b = static_cast<Block*>(reinterpret_cast<FreeLinks*>(b->payload())->next)) {
                int f = 0, s = 0;
                mapping(b->size(), f, s);
                if (!b->is_free() || f != fl || s != sl) return "a listed block is in the wrong list";
                ++listed;
            }
    return listed == freeBlocks ? "" : "the free lists and the free blocks differ";
}

// ---- the functions QuickJS calls ------------------------------------------------------------------------------------
namespace {
void* arena_calloc_fn(void* opaque, std::size_t count, std::size_t size) {
    if (size && count > SIZE_MAX / size) return nullptr;
    void* p = static_cast<ScriptArena*>(opaque)->allocate(count * size);
    if (p) std::memset(p, 0, count * size);
    return p;
}
void* arena_malloc_fn(void* opaque, std::size_t size) { return static_cast<ScriptArena*>(opaque)->allocate(size); }
void arena_free_fn(void* opaque, void* ptr) { static_cast<ScriptArena*>(opaque)->free(ptr); }
void* arena_realloc_fn(void* opaque, void* ptr, std::size_t size) {
    return static_cast<ScriptArena*>(opaque)->reallocate(ptr, size);
}
std::size_t arena_usable_fn(const void* ptr) { return ScriptArena::usable_size(ptr); }
}  // namespace

const JSMallocFunctions& ScriptArena::functions() {
    static const JSMallocFunctions f{arena_calloc_fn, arena_malloc_fn, arena_free_fn, arena_realloc_fn,
                                     arena_usable_fn};
    return f;
}

}  // namespace fa
