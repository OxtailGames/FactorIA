// The page cache of virtual texturing (docs/design/ARCHITECTURE_RENDERING_VIRTUAL.md): which pages of which textures are
// in the atlas, which to load next, which leave, and the page table the shader reads. CPU only, no GPU and no files: a
// texture is its levels and pages, and where a page's pixels come from is the caller's (a .fvt file, or a callback that
// composes them).
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <vector>

#include "fa/core/virtual_texture_file.h"

namespace fa::render {

// A page wanted in the last kVtKeepFrames frames is not evicted: the feedback pass looks at a different eighth of the
// pixels each frame, so a page a still camera needs comes back within them.
inline constexpr std::uint64_t kVtKeepFrames = 8;
inline constexpr int kVtTableWidth = 4;      // page table entries a texel of the light data texture holds
inline constexpr int kVtTableHeader = 8;     // texels before the entries: (first page, pages across) of 16 levels
inline constexpr int kVtMaxAtlasSlots = 64;  // a side, in pages (what an entry can name)

// One page to fill: `slot` of the atlas of `pool` is kept for it until loaded() or failed().
struct VtLoad {
    std::uint32_t texture = 0;
    int level = 0, x = 0, y = 0;
    int pool = 0, slot = 0;
    std::uint64_t serial = 0;  // of the slot: a load outlives its texture harmlessly
};

struct VtCacheStats {
    int textures = 0;
    int resident = 0;                        // pages in the atlases
    int loading = 0;                         // slots kept for a page on its way
    int capacity = 0;                        // slots of all atlases
    int wanted = 0;                          // pages the last frame asked for
    int missing = 0;                         // of them, not resident and not on their way
    std::uint64_t scans = 0;                 // times plan() looked through an atlas for a slot
    std::uint64_t evictions = 0, loads = 0;  // since the start
};

class VirtualCache {
public:
    // An atlas of `side` x `side` pages. Returns its index.
    int add_pool(int side);
    int pool_side(int pool) const { return pools_[std::size_t(pool)].side; }
    int pools() const { return int(pools_.size()); }

    // A texture whose pages live in `pool`. Its id is not 0. Its coarsest page is pinned once loaded.
    std::uint32_t add_texture(const VtGeometry& geometry, int pool);
    void remove_texture(std::uint32_t id);
    const VtGeometry* geometry(std::uint32_t id) const;
    // Its coarsest page is resident: it can be drawn, whatever else is missing.
    bool ready(std::uint32_t id) const;
    bool resident(std::uint32_t id, int level, int x, int y) const;
    // The atlas slot of a resident page, -1 when it is not resident.
    int slot(std::uint32_t id, int level, int x, int y) const;

    // Starts frame `frame` (more than the last one).
    void begin_frame(std::uint64_t frame);
    // The page, and the coarser ones over it, are needed now. Out-of-range values are clamped.
    void want(std::uint32_t id, int level, int x, int y);
    // The pages to load, coarsest first, at most `max`, each with a slot taken from the least recently wanted page. A page
    // wanted in the last kVtKeepFrames frames is not taken, so a set that does not fit stays put: the coarser pages stand
    // in. The reference is good until the next call.
    const std::vector<VtLoad>& plan(int max);
    // The page is in its slot: the table shows it. False when its texture left meanwhile.
    bool loaded(const VtLoad& load);
    void failed(const VtLoad& load);
    // Every resident page but the coarsest ones leaves (a budget or a device change).
    void clear();
    // Gives the atlas `side` x `side` slots: every page of it leaves, the coarsest ones and those on their way too, so
    // nothing planned before may be told as loaded() or failed() after it.
    void resize_pool(int pool, int side);

    // The table of a texture as the shader reads it: kVtTableHeader texels, then one value a page (level 0 first,
    // row-major): 1 + slot x + 64 * slot y + 4096 * level of the finest resident page over it, 0 before the coarsest. Always a whole number of texels.
    const std::vector<float>& table(std::uint32_t id) const;
    // Grows with every change of the table.
    std::uint64_t table_version(std::uint32_t id) const;

    VtCacheStats stats() const;

private:
    struct Page {
        std::int32_t slot = -1;  // in the atlas, resident or on its way
        bool resident = false;
        std::uint64_t wanted = 0;  // the last frame
    };
    struct Texture {
        VtGeometry geometry;
        int pool = 0;
        std::vector<Page> pages;
        std::vector<int> levelFirst;  // first page of each level
        std::vector<float> table;
        std::uint64_t version = 1;
    };
    struct Slot {
        std::uint32_t texture = 0;  // 0: free
        int level = 0, x = 0, y = 0;
        std::uint64_t serial = 0;
        bool loading = false;
    };
    struct Pool {
        int side = 0;
        std::vector<Slot> slots;
    };
    struct Request {
        std::uint32_t texture = 0;
        int level = 0, x = 0, y = 0;
        bool top = false;  // the coarsest page of its texture
    };

    Texture* find(std::uint32_t id);
    const Texture* find(std::uint32_t id) const;
    int take_slot(Pool& pool);
    void evict(Pool& pool, int slot);
    void show(Texture& t, int level, int x, int y, float entry);
    void hide(Texture& t, int level, int x, int y);

    std::vector<std::unique_ptr<Texture>> textures_;  // index = id - 1
    std::vector<Pool> pools_;
    std::vector<Request> requests_;  // of this frame, not resident
    std::vector<VtLoad> plan_;
    std::vector<int> pinned_;  // coarsest pages asked for, a pool
    std::vector<char> full_;   // the pools with no slot to give, in this plan()
    std::uint64_t scans_ = 0;
    std::uint64_t frame_ = 1, serial_ = 0, evictions_ = 0, loads_ = 0;
    int wanted_ = 0;
};

// The pages a part of a picture covers at one level.
struct VtPageRange {
    int level = 0, x0 = 0, y0 = 0, x1 = 0, y1 = 0;  // x1 and y1 are one past
    int count() const { return (x1 - x0) * (y1 - y0); }
};
inline constexpr int kVtAreaPages = 256;  // what one preloaded area asks for at most
// `uv` = {u0, v0, u1, v1}, clamped to the picture. `level` below 0: the finest at which the area is at most kVtAreaPages
// pages; a given level finer than that is raised to it.
VtPageRange vt_area_pages(const VtGeometry& geometry, const std::array<float, 4>& uv, int level);

// The mip level a surface needs: `dx` and `dy` are the steps of the texel coordinates of level 0 from one pixel to the
// next, anisotropy up to `maxAniso`. The shader (mesh_common.glsl fa_vt_level) does the same.
float vt_level_of(float dxu, float dxv, float dyu, float dyv, float maxAniso);

}  // namespace fa::render
