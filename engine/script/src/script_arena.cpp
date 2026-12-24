#include "script_arena.h"

#include <quickjs.h>

#include <algorithm>
#include <bit>
#include <cstring>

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

// At the start of the arena, so it is part of every image.
struct alignas(16) ScriptArena::Control {
    std::uint8_t* top = nullptr;  // end of the last block; everything from here on is unused
    Block* last = nullptr;        // the highest block (always in use), or null
    std::uint64_t flMap = 0;
    std::uint32_t slMap[kFlCount] = {};
    Block* heads[kFlCount][kSlCount] = {};
};

ScriptArena::Control& ScriptArena::control() const { return *reinterpret_cast<Control*>(base_); }

std::unique_ptr<ScriptArena> ScriptArena::create(std::size_t reserveBytes) {
    const std::size_t page = vmem::page_size();
    constexpr std::size_t kFloor = 16u << 20;
    for (std::size_t bytes = std::max(reserveBytes, kFloor);; bytes /= 2) {
        const std::size_t rounded = bytes / page * page;
        if (void* p = vmem::reserve(rounded)) {
            std::unique_ptr<ScriptArena> a(new ScriptArena(static_cast<std::uint8_t*>(p), rounded));
            if (a->init()) return a;
        }
        if (bytes / 2 < kFloor) return nullptr;
    }
}

bool ScriptArena::init() {
    if (!ensure_committed(sizeof(Control))) return false;
    Control* c = new (base_) Control();
    c->top = base_ + round_up(sizeof(Control), kAlign);
    return true;
}

ScriptArena::~ScriptArena() { vmem::release(base_, reserved_); }

bool ScriptArena::ensure_committed(std::size_t end) {
    if (end <= committed_) return true;
    if (end > reserved_) return false;
    const std::size_t to = std::min(reserved_, round_up(end, std::max(kCommitStep, vmem::page_size())));
    if (!vmem::commit(base_, committed_, to)) return false;
    committed_ = to;
    return true;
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

void ScriptArena::link_next(Block* b) {
    Control& c = control();
    if (b->end() < c.top)
        reinterpret_cast<Block*>(b->end())->prevPhys = b;
    else
        c.last = b;
}

// Frees `b` (in no list): joins it with free neighbours, and lowers the top when it is the highest block.
void ScriptArena::release(Block* b) {
    Control& c = control();
    if (b->end() < c.top) {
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
    if (b->end() >= c.top) {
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
    if (size > reserved_) return nullptr;
    size = round_up(std::max(size, kMinPayload), kAlign);
    Control& c = control();
    if (Block* b = find(size)) {
        remove(b);
        b->sizeFlags = b->size();
        trim(b, size);
        return b->payload();
    }
    const std::size_t at = static_cast<std::size_t>(c.top - base_);
    if (size + sizeof(Block) > reserved_ - at || !ensure_committed(at + sizeof(Block) + size)) return nullptr;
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
    if (size > reserved_) return nullptr;
    const std::size_t want = round_up(std::max(size, kMinPayload), kAlign);
    Control& c = control();
    Block* b = Block::of(ptr);
    const std::size_t have = b->size();
    if (want <= have) {
        trim(b, want);
        return ptr;
    }
    if (b->end() >= c.top) {  // the highest block grows in place
        const std::size_t at = static_cast<std::size_t>(b->payload() - base_);
        if (want > reserved_ - at || !ensure_committed(at + want)) return nullptr;
        b->sizeFlags = want;
        c.top = b->end();
        return ptr;
    }
    if (Block* next = reinterpret_cast<Block*>(b->end());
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

std::size_t ScriptArena::used() const { return static_cast<std::size_t>(control().top - base_); }

void ScriptArena::capture(std::vector<std::uint8_t>& out) const {
    out.resize(used());
    std::memcpy(out.data(), base_, out.size());
}

bool ScriptArena::restore(const std::vector<std::uint8_t>& image) {
    if (image.size() < sizeof(Control) || !ensure_committed(image.size())) return false;
    std::memcpy(base_, image.data(), image.size());
    return true;
}

const char* ScriptArena::check() const {
    Control& c = control();
    std::uint8_t* at = base_ + round_up(sizeof(Control), kAlign);
    Block* prev = nullptr;
    std::size_t freeBlocks = 0;
    while (at < c.top) {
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
    if (at != c.top) return "the last block passes the top";
    if (c.last != prev) return "last is not the highest block";
    if (prev && prev->is_free()) return "the highest block is free";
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
