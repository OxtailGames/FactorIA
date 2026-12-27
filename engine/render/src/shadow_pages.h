// CPU side of the virtual shadow maps (SceneSettings.shadowMethod "virtual"), free of any GPU call so tests can look at it.
// The sun's map is a clipmap: kShadowSunLevels levels centred on the camera, each twice as wide as the one before, each a window of
// kShadowPageGrid x kShadowPageGrid pages of kShadowPageTexels texels. The page grid is fixed in ABSOLUTE light space (origin + local, in
// double), so a camera that moves keeps the pages that stay in the window and a floating-origin shift changes nothing. A page that is
// resident lives in one slot of the physical atlas; only the pages the screen asked for are resident (and a few coarse ones).
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <span>
#include <unordered_map>
#include <vector>

#include "fa/core/math.h"

namespace fa::render {

inline constexpr int kShadowPageTexels = 128;  // texels per side of a page
inline constexpr int kShadowPageGuard = 4;     // texels of the neighbours a page keeps around it, for the filter taps
inline constexpr int kShadowPageSlot = kShadowPageTexels + 2 * kShadowPageGuard;  // texels per side of a physical slot
inline constexpr int kShadowPageGrid = 64;                                        // pages per side of a level's window
inline constexpr int kShadowSunLevels = 12;
inline constexpr double kShadowPageMetres0 = 0.125;  // side of a page of level 0 (just under a millimetre per texel)
inline constexpr int kShadowPageBudgetMin = 64;
inline constexpr int kShadowPageBudgetMax = 3600;     // 60 x 60 slots: 8160 texels per side
inline constexpr int kShadowPageBudgetDefault = 900;  // 30 x 30 slots of R32F: 64 MB
inline constexpr int kShadowPageMaxRect = 7;          // pages per side of one rectangle view (7 * 128 + 8 = 904 texels)
inline constexpr int kShadowPageLevelEntries = kShadowPageGrid * kShadowPageGrid;
// One bit per page of every level's window: what the marking pass writes (uint32 words).
inline constexpr int kShadowPageMarkWords = kShadowSunLevels * kShadowPageLevelEntries / 32;
inline constexpr float kShadowPageBiasStep = 0.5f;
inline constexpr float kShadowPageBiasMax = 6.0f;

// The light's axes: `forward` is the direction the light travels, right and up span the pages.
struct ClipmapBasis {
    Vec3 right{1, 0, 0}, up{0, 1, 0}, forward{0, 0, -1};
};
// A zero or non-finite direction gives the default basis (light straight down -z).
ClipmapBasis clipmap_basis(Vec3 lightDir);

// Metres of a page's side, and of one of its texels, at `level`.
double page_metres(int level);
double page_texel_metres(int level);

// The page index floor(metres / page_metres(level)), clamped to +-2^30 (NaN: 0).
std::int32_t page_index(double metres, int level);
// The slot of the toroidal window a page index goes to: index mod kShadowPageGrid, never negative.
int wrap_page(std::int32_t index);
// The page index inside the window that starts at `origin` whose wrap_page is `wrapped`.
std::int32_t unwrap_page(std::int32_t origin, int wrapped);

// The window of one level for one camera: the lowest page index in x and y. It holds [x, x + kShadowPageGrid) x [y, ...).
struct PageWindow {
    std::int32_t x = 0, y = 0;
    bool holds(std::int32_t px, std::int32_t py) const {
        return px >= x && py >= y && px - x < kShadowPageGrid && py - y < kShadowPageGrid;
    }
    bool operator==(const PageWindow&) const = default;
};
// Centred on the camera (`camera` in ABSOLUTE metres: World::origin() + the local position).
PageWindow page_window(const ClipmapBasis& basis, const DVec3& camera, int level);
using PageWindows = std::array<PageWindow, kShadowSunLevels>;
PageWindows page_windows(const ClipmapBasis& basis, const DVec3& camera);

// The coarsest level a view uses: the finest one whose pages are at least half `shadowDistance` wide, so the pages that cover
// the whole range around the camera are at most 5 x 5. Those are always resident: what a lookup falls back to.
int coarsest_page_level(float shadowDistance);
// The level whose texels are no larger than `footprint` metres (a pixel's width there), plus `bias` levels, in 0..coarsest.
int page_level(float footprint, float bias, int coarsest);

// Which page of which map. light 0 = the sun; face is the face of a point light's cube; view is the camera whose casters are
// in it (each camera draws its own pages: what it culls, its levels of detail and its billboards are its own).
inline constexpr std::uint32_t kShadowAnyView = ~std::uint32_t(0);
struct ShadowPageKey {
    std::uint32_t light = 0;
    std::uint8_t level = 0, face = 0;
    std::int32_t x = 0, y = 0;
    std::uint32_t view = 0;
    bool operator==(const ShadowPageKey&) const = default;
};
// Coarser levels first, then by view, light, face, y, x: the order pages are given slots in and ties are broken by.
bool page_order(const ShadowPageKey& a, const ShadowPageKey& b);
struct ShadowPageKeyHash {
    std::size_t operator()(const ShadowPageKey& k) const;
};

struct ShadowPage {
    ShadowPageKey key;
    std::uint64_t asked = 0;    // the frame it was asked for last
    std::uint64_t drawnAt = 0;  // the frame its picture was drawn in
    bool used = false;          // the slot holds a page
    bool drawn = false;         // ... whose picture is in the atlas (the table only points at drawn ones)
    bool dirty = false;         // ... and is not the current one any more (or never was)
};

// The physical slots. No allocation after reset() while the same pages are asked for.
class ShadowPagePool {
public:
    // `slots` slots, all free (clamped to 1..kShadowPageBudgetMax).
    void reset(int slots);
    int size() const { return int(pages_.size()); }
    const std::vector<ShadowPage>& pages() const { return pages_; }
    int find(const ShadowPageKey& key) const;  // -1 = not resident
    // Asks for a page in `frame` (frames only grow): the slot it is in, or a free one, or the one asked for longest ago (ties: the
    // last in page_order). -1: every slot was asked for in this frame (nothing is evicted then). A new page is dirty and not drawn.
    // `reserve`: slots this request must leave unasked in this frame (-1 when it would not), for the views still to ask.
    int request(const ShadowPageKey& key, std::uint64_t frame, int reserve = 0);
    void set_drawn(int slot, std::uint64_t frame = 0);
    void set_dirty(int slot);
    void dirty_all();  // every page: its picture stays readable until it is drawn again
    // Forgets the picture of every page (the atlas was made again): nothing is readable until drawn.
    void lose_all();
    void lose_view(std::uint32_t view);
    // The pages of one light in a view: dirty (the picture stays readable until it is drawn again) or, with `lose`, forgotten.
    void dirty_light(std::uint32_t light, std::uint32_t view, bool lose);
    void release(int slot);
    void release_light(std::uint32_t light);
    void release_view(std::uint32_t view);
    int resident() const { return int(index_.size()); }
    int asked_in(std::uint64_t frame) const;

private:
    std::vector<ShadowPage> pages_;
    std::unordered_map<ShadowPageKey, int, ShadowPageKeyHash> index_;
    std::vector<int> free_;
    std::vector<int> victims_;  // slots not asked for in victimFrame_, the next one to go last
    std::uint64_t victimFrame_ = 0;
    std::uint64_t askedFrame_ = 0;  // the frame `askedCount_` counts
    int askedCount_ = 0;
};

// One light's claim on the pool in a frame.
struct PageDemand {
    int asked = 0;         // distinct pages it asked for
    float importance = 0;  // higher = keeps its sharpness longer
    float bias = 0;        // levels coarser than the pixel asks for (grown here when the pool is short)
    int floor = 0;  // pages no bias takes away (the coarsest ones): with no more than these it is not made coarser
    bool stepped = false;  // scratch of step_page_bias
};
// The deterministic budget step: over the budget, the demands that can still grow get coarser by kShadowPageBiasStep, the least
// important first (ties: the first), until the predicted total fits; under 40 % of it, those with a bias get sharper again, the
// most important first, while the predicted total stays under it. None moves twice in one call. `cooldown` counts the calls to
// wait after a change (the marks that show its effect arrive late). Returns true when a bias changed.
bool step_page_bias(std::span<PageDemand> demands, int budget, int& cooldown);

// The dirty pages of one level merged into filled rectangles of at most kShadowPageMaxRect pages a side.
struct PageRect {
    std::uint32_t light = 0;
    std::uint8_t level = 0, face = 0;
    std::uint32_t view = 0;
    std::int32_t x = 0, y = 0;  // the lowest page
    int w = 0, h = 0;           // in pages
    int first = 0;              // its w * h slots in `slots`, rows from y up
    int sx = 0, sy = 0;         // where its texels go in the scratch target, and in which round of it (pack_page_rects)
    int round = 0;
    int texels_w() const { return w * kShadowPageTexels + 2 * kShadowPageGuard; }
    int texels_h() const { return h * kShadowPageTexels + 2 * kShadowPageGuard; }
};
struct PageRects {
    std::vector<PageRect> rects;
    std::vector<int> slots;
    std::vector<int> order;    // scratch of build_page_rects: the dirty slots by page_order (to find neighbours)
    std::vector<int> service;  // ... and places of `order`, in the order they are served
    int rounds = 0;
};
// The dirty pages of `view` that were asked for since `since`, at most `maxPages` of them: the pages with no picture first
// (the wide ones before the rest: the sun's levels from `coarsest` up and the coarsest page of a light's face), then all the
// others, the ones drawn longest ago first (ties: page_order). So a page that keeps a picture is drawn again within as many
// calls as it takes to draw all the dirty ones, unless pages with no picture go before it. A dirty page of the view that was
// not asked for since then is released: nothing keeps its old picture.
void build_page_rects(ShadowPagePool& pool, std::uint64_t since, int maxPages, PageRects& out,
                      std::uint32_t view = kShadowAnyView, int coarsest = kShadowSunLevels);
// Places the rectangles on shelves of a `side` x `side` scratch target (side >= the largest rectangle), round after round.
void pack_page_rects(PageRects& rects, int side);

// A box in light space, absolute metres: x and y across the light, z along it.
struct LightBox {
    double x0 = 0, y0 = 0, z0 = 0, x1 = 0, y1 = 0, z1 = 0;
};
// The world box `bmin`..`bmax` (local, `origin` = World::origin()) seen by the light. False for a box that is not finite or
// is inside out: it casts nothing.
bool light_box(const ClipmapBasis& basis, const DVec3& origin, Vec3 bmin, Vec3 bmax, LightBox& out);
// The rays through the corners of a camera's picture, in order around it: the point of corner i at view depth d is
// at[i] + step[i] * d (local coordinates).
struct DepthRays {
    Vec3 at[4], step[4];
};
// What looks pages up without being in the depth prepass (blended meshes, water, the volumetric fog): appends, each once,
// the pages of `level` under the part of the boxes (light_box) between the view depths `nearDepth` and `farDepth`, inside
// the level's window.
void slab_pages(const ClipmapBasis& basis, const DVec3& origin, const DepthRays& rays, float nearDepth, float farDepth,
                std::span<const LightBox> boxes, int level, const PageWindow& window, std::uint32_t view,
                std::vector<ShadowPageKey>& out);
// Marks dirty every resident page of `light` (and of `view`) that one of the boxes touches (its guard border included).
// Returns how many turned dirty.
int dirty_pages(ShadowPagePool& pool, std::uint32_t light, std::span<const LightBox> boxes,
                std::uint32_t view = kShadowAnyView);

// The depth range along the light the pages are drawn with: whole steps of 16 m, kept while the casters fit in it and it is not
// four times too long, because a change of it redraws every page.
struct PageDepthRange {
    double near = 0, far = 0;
    bool set = false;
};
bool update_depth_range(PageDepthRange& range, double casterMin, double casterMax);  // true = it changed

// What casts, from one frame to the next: each caster has an id, a signature of everything that shapes its shadow, and a box. The
// boxes whose shadows changed (old and new) are what dirties pages. No allocation while the same casters come with the same
// signatures; an id that comes in the same place of the list as the last time is found without a search.
class CasterTracker {
public:
    void begin();
    // `always`: it changes with time (wind, a geometry animation, a vertex shader): its box is changed every frame it is
    // here.
    void add(std::uint64_t id, std::uint64_t signature, const LightBox& box, bool always);
    // Appends the boxes of what appeared, changed or went since the last end().
    void end(std::vector<LightBox>& changed);
    void clear();
    std::size_t size() const { return casters_.size(); }

private:
    struct Caster {
        std::uint64_t signature = 0, next = 0;
        LightBox box, nextBox;
        std::uint64_t seen = 0, compared = 0;
        bool always = false, fresh = true;
    };
    std::unordered_map<std::uint64_t, Caster>
        casters_;  // its elements never move, so the lists below can point at them
    // The ids of add() in its order, this frame and the last: every one of `last_` is still in the map.
    std::vector<std::pair<std::uint64_t, Caster*>> now_, last_;
    std::uint64_t frame_ = 0;
    std::size_t seen_ = 0;
};

// The table the shader reads, per view: per level kShadowPageLevelEntries floats, 4 to a texel, one row of 1024 texels per
// level. An entry is slot + 1 + level * kShadowPageEntryLevel of the drawn page of that place at that level or else at the
// nearest coarser one (0 = none).
inline constexpr int kShadowPageEntryLevel = 1 << 14;
static_assert(kShadowPageBudgetMax < kShadowPageEntryLevel);
inline constexpr int kShadowPageTableRows = kShadowSunLevels;
inline constexpr int kShadowPageTableTexels = kShadowPageTableRows * 1024;
// What the shader needs to find a position's page, into `out` (kShadowSunLevels * 4 floats): per level (u, v of the window's
// lower corner relative to the origin's own light coordinates, wrapped x, wrapped y of that corner). `origin`: World::origin().
void page_window_header(const ClipmapBasis& basis, const DVec3& origin, const PageWindows& windows, float* out);
// `texels` holds kShadowPageTableTexels * 4 floats. Only the pages of `view` are in it,
// and none coarser than `coarsest`: those may be left over from a longer shadowDistance and nobody draws them again.
void write_page_table(const ShadowPagePool& pool, const PageWindows& windows, float* texels, std::uint32_t view = 0,
                      int coarsest = kShadowSunLevels - 1);

// The pages the marks of a view ask for (bit level * 4096 + wy * 64 + wx, the toroidal slot), appended to `out`.
void decode_page_marks(std::span<const std::uint32_t> marks, const PageWindows& windows,
                       std::vector<ShadowPageKey>& out, std::uint32_t view = 0);
// The pages of `level` that cover the square of `radius` metres around the camera (absolute), appended to `out`.
void range_pages(const ClipmapBasis& basis, const DVec3& camera, int level, float radius,
                 std::vector<ShadowPageKey>& out, std::uint32_t view = 0);

}  // namespace fa::render
