#include "shadow_pages.h"

#include "shadow_light_pages.h"

#include <algorithm>
#include <bitset>
#include <cmath>

namespace fa::render {
namespace {
constexpr double kPageIndexMax = 1073741824.0;  // 2^30
constexpr double kDepthStep = 16.0;             // metres

double along(const DVec3& p, Vec3 axis) { return p.x * double(axis.x) + p.y * double(axis.y) + p.z * double(axis.z); }
std::uint64_t mix(std::uint64_t h, std::uint64_t v) {
    h ^= v + 0x9e3779b97f4a7c15ull + (h << 6) + (h >> 2);
    return h * 0x100000001b3ull;
}
bool same_box(const LightBox& a, const LightBox& b) {
    // 2 mm: a floating-origin shift rounds the local coordinates a box was made from in another last bit, and that moves nothing.
    constexpr double kSame = 0.002;
    return std::fabs(a.x0 - b.x0) <= kSame && std::fabs(a.y0 - b.y0) <= kSame && std::fabs(a.z0 - b.z0) <= kSame &&
           std::fabs(a.x1 - b.x1) <= kSame && std::fabs(a.y1 - b.y1) <= kSame && std::fabs(a.z1 - b.z1) <= kSame;
}
}  // namespace

ClipmapBasis clipmap_basis(Vec3 lightDir) {
    ClipmapBasis b;
    const float len = std::sqrt(dot(lightDir, lightDir));
    if (!(len > 1e-6f) || !std::isfinite(len)) return b;
    b.forward = lightDir * (1.0f / len);
    const Vec3 worldUp = std::fabs(b.forward.y) > 0.99f ? Vec3{0, 0, 1} : Vec3{0, 1, 0};
    b.right = normalize(cross(b.forward, worldUp));
    b.up = cross(b.right, b.forward);
    return b;
}

double page_metres(int level) { return std::ldexp(kShadowPageMetres0, std::clamp(level, 0, 30)); }
double page_texel_metres(int level) { return page_metres(level) / double(kShadowPageTexels); }

std::int32_t page_index(double metres, int level) {
    const double i = std::floor(metres / page_metres(level));
    if (std::isnan(i)) return 0;
    return std::int32_t(std::clamp(i, -kPageIndexMax, kPageIndexMax));
}

int wrap_page(std::int32_t index) { return int(std::uint32_t(index) & std::uint32_t(kShadowPageGrid - 1)); }

std::int32_t unwrap_page(std::int32_t origin, int wrapped) {
    return origin + std::int32_t(wrap_page(std::int32_t(wrapped - wrap_page(origin))));
}

PageWindow page_window(const ClipmapBasis& basis, const DVec3& camera, int level) {
    return PageWindow{page_index(along(camera, basis.right), level) - kShadowPageGrid / 2,
                      page_index(along(camera, basis.up), level) - kShadowPageGrid / 2};
}

PageWindows page_windows(const ClipmapBasis& basis, const DVec3& camera) {
    PageWindows w;
    for (int level = 0; level < kShadowSunLevels; ++level) w[std::size_t(level)] = page_window(basis, camera, level);
    return w;
}

int coarsest_page_level(float shadowDistance) {
    if (!std::isfinite(shadowDistance)) return kShadowSunLevels - 1;
    int level = 0;
    while (level < kShadowSunLevels - 1 && page_metres(level) < double(shadowDistance) * 0.5) ++level;
    return level;
}

int page_level(float footprint, float bias, int coarsest) {
    if (!(footprint > 0.0f)) return 0;
    const float level = std::floor(std::log2(footprint / float(page_texel_metres(0))) + bias);
    return int(std::clamp(level, 0.0f, float(std::clamp(coarsest, 0, kShadowSunLevels - 1))));
}

bool page_order(const ShadowPageKey& a, const ShadowPageKey& b) {
    if (a.level != b.level) return a.level > b.level;
    if (a.view != b.view) return a.view < b.view;
    if (a.light != b.light) return a.light < b.light;
    if (a.face != b.face) return a.face < b.face;
    if (a.y != b.y) return a.y < b.y;
    return a.x < b.x;
}

std::size_t ShadowPageKeyHash::operator()(const ShadowPageKey& k) const {
    std::uint64_t h = mix(std::uint64_t(k.light), (std::uint64_t(k.level) << 8) | std::uint64_t(k.face));
    h = mix(h, std::uint64_t(std::uint32_t(k.x)));
    h = mix(h, std::uint64_t(std::uint32_t(k.y)));
    h = mix(h, std::uint64_t(k.view));
    return std::size_t(h);
}

// ---- the pool ----

void ShadowPagePool::reset(int slots) {
    const int n = std::clamp(slots, 1, kShadowPageBudgetMax);
    pages_.assign(std::size_t(n), ShadowPage{});
    index_.clear();
    index_.reserve(std::size_t(n));
    free_.clear();
    free_.reserve(std::size_t(n));
    for (int s = n - 1; s >= 0; --s) free_.push_back(s);  // slot 0 is given first
    victims_.clear();
    victims_.reserve(std::size_t(n));
    victimFrame_ = 0;
    askedFrame_ = 0;
    askedCount_ = 0;
}

int ShadowPagePool::find(const ShadowPageKey& key) const {
    const auto it = index_.find(key);
    return it == index_.end() ? -1 : it->second;
}

int ShadowPagePool::request(const ShadowPageKey& key, std::uint64_t frame, int reserve) {
    if (askedFrame_ != frame) {
        askedFrame_ = frame;
        askedCount_ = asked_in(frame);
    }
    const bool full = reserve > 0 && askedCount_ >= size() - reserve;
    if (const int have = find(key); have >= 0) {
        ShadowPage& p = pages_[std::size_t(have)];
        if (p.asked != frame) {
            if (full) return -1;
            p.asked = frame;
            ++askedCount_;
        }
        return have;
    }
    if (full) return -1;
    int slot = -1;
    if (!free_.empty()) {
        slot = free_.back();
        free_.pop_back();
    } else {
        if (victimFrame_ != frame) {
            victimFrame_ = frame;
            victims_.clear();
            for (int s = 0; s < size(); ++s)
                if (pages_[std::size_t(s)].used && pages_[std::size_t(s)].asked < frame) victims_.push_back(s);
            // The next one to go is at the back: asked longest ago, then last in page_order (fine before coarse).
            std::sort(victims_.begin(), victims_.end(), [&](int a, int b) {
                const ShadowPage &p = pages_[std::size_t(a)], &q = pages_[std::size_t(b)];
                if (p.asked != q.asked) return p.asked > q.asked;
                return page_order(p.key, q.key);
            });
        }
        while (!victims_.empty() && slot < 0) {
            const int s = victims_.back();
            victims_.pop_back();
            const ShadowPage& p = pages_[std::size_t(s)];
            if (p.used && p.asked < frame) {
                index_.erase(p.key);
                slot = s;
            }
        }
        if (slot < 0) return -1;
    }
    ShadowPage made;
    made.key = key;
    made.asked = frame;
    made.used = true;
    made.dirty = true;
    pages_[std::size_t(slot)] = made;
    index_.emplace(key, slot);
    ++askedCount_;
    return slot;
}

void ShadowPagePool::set_drawn(int slot, std::uint64_t frame) {
    ShadowPage& p = pages_[std::size_t(slot)];
    p.drawnAt = frame;
    p.drawn = true;
    p.dirty = false;
}

void ShadowPagePool::set_dirty(int slot) { pages_[std::size_t(slot)].dirty = true; }

void ShadowPagePool::dirty_all() {
    for (ShadowPage& p : pages_)
        if (p.used) p.dirty = true;
}

void ShadowPagePool::lose_all() {
    for (ShadowPage& p : pages_)
        if (p.used) {
            p.dirty = true;
            p.drawn = false;
        }
}

void ShadowPagePool::lose_view(std::uint32_t view) {
    for (ShadowPage& p : pages_)
        if (p.used && p.key.view == view) {
            p.dirty = true;
            p.drawn = false;
        }
}

void ShadowPagePool::dirty_light(std::uint32_t light, std::uint32_t view, bool lose) {
    for (ShadowPage& p : pages_)
        if (p.used && p.key.light == light && p.key.view == view) {
            p.dirty = true;
            if (lose) p.drawn = false;
        }
}

void ShadowPagePool::release_view(std::uint32_t view) {
    for (int s = 0; s < size(); ++s)
        if (pages_[std::size_t(s)].used && pages_[std::size_t(s)].key.view == view) release(s);
}

void ShadowPagePool::release(int slot) {
    ShadowPage& p = pages_[std::size_t(slot)];
    if (!p.used) return;
    if (p.asked == askedFrame_ && askedCount_ > 0) --askedCount_;
    index_.erase(p.key);
    p = ShadowPage{};
    free_.push_back(slot);
}

void ShadowPagePool::release_light(std::uint32_t light) {
    for (int s = 0; s < size(); ++s)
        if (pages_[std::size_t(s)].used && pages_[std::size_t(s)].key.light == light) release(s);
}

int ShadowPagePool::asked_in(std::uint64_t frame) const {
    int n = 0;
    for (const ShadowPage& p : pages_) n += p.used && p.asked == frame ? 1 : 0;
    return n;
}

// ---- budget ----

bool step_page_bias(std::span<PageDemand> demands, int budget, int& cooldown) {
    if (cooldown > 0) {
        --cooldown;
        return false;
    }
    std::int64_t total = 0;
    for (PageDemand& d : demands) {
        total += d.asked;
        d.stepped = false;
    }
    bool changed = false;
    if (total > budget) {
        // Least important first, as many as it takes to fit: one a call would need seconds with a hundred lights. A step
        // is taken to halve what a demand asks beyond its floor (half a level coarser is half the pages of an area).
        while (total > budget) {
            PageDemand* pick = nullptr;
            for (PageDemand& d : demands)
                if (!d.stepped && d.asked > d.floor && d.bias < kShadowPageBiasMax &&
                    (!pick || d.importance < pick->importance))
                    pick = &d;
            if (!pick) break;
            pick->bias += kShadowPageBiasStep;
            pick->stepped = changed = true;
            total -= (pick->asked - pick->floor) - (pick->asked - pick->floor) / 2;
        }
        if (changed) cooldown = 3;
        return changed;
    }
    // Half a level sharper asks for twice the pages at most, so under 40 % of the budget it fits again.
    while (total * 5 < std::int64_t(budget) * 2) {
        PageDemand* pick = nullptr;
        for (PageDemand& d : demands)
            if (!d.stepped && d.bias > 0.0f && (!pick || d.importance > pick->importance)) pick = &d;
        if (!pick || (changed && (total + pick->asked) * 5 >= std::int64_t(budget) * 2)) break;
        total += pick->asked;
        pick->bias = std::max(0.0f, pick->bias - kShadowPageBiasStep);
        pick->stepped = changed = true;
    }
    if (changed) cooldown = 8;
    return changed;
}

// ---- dirty rectangles ----

void build_page_rects(ShadowPagePool& pool, std::uint64_t since, int maxPages, PageRects& out, std::uint32_t view,
                      int coarsest) {
    out.rects.clear();
    out.slots.clear();
    out.order.clear();
    out.service.clear();
    out.rounds = 0;
    const std::vector<ShadowPage>& pages = pool.pages();
    for (int s = 0; s < pool.size(); ++s) {
        const ShadowPage& p = pages[std::size_t(s)];
        if (!p.used || !p.dirty || (view != kShadowAnyView && p.key.view != view)) continue;
        if (p.asked < since) {
            pool.release(s);  // nobody looks at it: an old picture must not be there to fall back to
            continue;
        }
        out.order.push_back(s);
    }
    std::sort(out.order.begin(), out.order.end(),
              [&](int a, int b) { return page_order(pages[std::size_t(a)].key, pages[std::size_t(b)].key); });
    // A taken entry is stored as -1 - slot, so the list stays searchable.
    const auto slot_of = [](int v) { return v < 0 ? -1 - v : v; };
    const std::size_t n = out.order.size();
    // The index in `order` of the page `key` that is not taken yet, or n.
    const auto free_at = [&](const ShadowPageKey& key) {
        const auto it = std::lower_bound(out.order.begin(), out.order.end(), key, [&](int v, const ShadowPageKey& k) {
            return page_order(pages[std::size_t(slot_of(v))].key, k);
        });
        if (it == out.order.end() || *it < 0 || !(pages[std::size_t(*it)].key == key)) return n;
        return std::size_t(it - out.order.begin());
    };
    // Who goes first. `order` stays sorted by key, for free_at.
    for (std::size_t i = 0; i < n; ++i) out.service.push_back(int(i));
    std::sort(out.service.begin(), out.service.end(), [&](int a, int b) {
        const ShadowPage &p = pages[std::size_t(out.order[std::size_t(a)])],
                         &q = pages[std::size_t(out.order[std::size_t(b)])];
        const auto wide = [coarsest](const ShadowPageKey& k) {
            return int(k.level) >= (k.light == 0 ? coarsest : kShadowFaceMips - 1);
        };
        // Those with no picture first, the wide ones of them before the rest; then by age, whatever their size: a wide page
        // dirtied every frame waits its turn like any other.
        const int pc = p.drawn ? 2 : wide(p.key) ? 0 : 1, qc = q.drawn ? 2 : wide(q.key) ? 0 : 1;
        if (pc != qc) return pc < qc;
        if (p.drawnAt != q.drawnAt) return p.drawnAt < q.drawnAt;  // 0 = never
        return a < b;                                              // `order` is in page_order
    });
    // Lamps that jump every frame lose their pictures every frame: a quarter of the pages stays for those that keep one.
    const auto old = std::partition_point(out.service.begin(), out.service.end(),
                                          [&](int i) { return !pages[std::size_t(out.order[std::size_t(i)])].drawn; });
    const std::ptrdiff_t fresh = old - out.service.begin(), kept = out.service.end() - old;
    const std::ptrdiff_t most = std::max(maxPages, 0), reserve = std::min<std::ptrdiff_t>(most / 4, kept);
    if (fresh > most - reserve) std::rotate(out.service.begin() + (most - reserve), old, old + reserve);
    // Only the first `maxPages` of that line are drawn: a rectangle takes no neighbour from further back, which would be
    // one page less for those that have waited longer.
    for (std::size_t j = std::size_t(std::max(maxPages, 0)); j < n; ++j) {
        int& later = out.order[std::size_t(out.service[j])];
        later = -1 - later;
    }
    int left = maxPages;
    for (std::size_t j = 0; j < n && left > 0; ++j) {
        const std::size_t i = std::size_t(out.service[j]);
        if (out.order[i] < 0) continue;
        const ShadowPageKey first = pages[std::size_t(out.order[i])].key;
        ShadowPageKey k = first;
        int w = 1;
        while (w < kShadowPageMaxRect && w < left) {
            k.x = first.x + w;
            if (free_at(k) == n) break;
            ++w;
        }
        int h = 1;
        while (h < kShadowPageMaxRect && w * (h + 1) <= left) {
            bool whole = true;
            k.y = first.y + h;
            for (int c = 0; c < w && whole; ++c) {
                k.x = first.x + c;
                whole = free_at(k) != n;
            }
            if (!whole) break;
            ++h;
        }
        PageRect r;
        r.light = first.light;
        r.level = first.level;
        r.face = first.face;
        r.view = first.view;
        r.x = first.x;
        r.y = first.y;
        r.w = w;
        r.h = h;
        r.first = int(out.slots.size());
        for (int row = 0; row < h; ++row)
            for (int c = 0; c < w; ++c) {
                k.x = first.x + c;
                k.y = first.y + row;
                const std::size_t at = free_at(k);
                const int slot = out.order[at];
                out.slots.push_back(slot);
                out.order[at] = -1 - slot;
            }
        out.rects.push_back(r);
        left -= w * h;
    }
}

void pack_page_rects(PageRects& rects, int side) {
    int x = 0, y = 0, shelf = 0, round = 0;
    for (PageRect& r : rects.rects) {
        const int w = r.texels_w(), h = r.texels_h();
        if (x + w > side) {
            x = 0;
            y += shelf;
            shelf = 0;
        }
        if (y + h > side) {
            ++round;
            x = y = shelf = 0;
        }
        r.sx = x;
        r.sy = y;
        r.round = round;
        x += w;
        shelf = std::max(shelf, h);
    }
    rects.rounds = rects.rects.empty() ? 0 : round + 1;
}

// ---- casters ----

bool light_box(const ClipmapBasis& basis, const DVec3& origin, Vec3 bmin, Vec3 bmax, LightBox& out) {
    if (!(bmin.x <= bmax.x && bmin.y <= bmax.y && bmin.z <= bmax.z)) return false;
    const Vec3 c = (bmin + bmax) * 0.5f, e = (bmax - bmin) * 0.5f;
    const DVec3 centre = origin + DVec3{double(c.x), double(c.y), double(c.z)};
    double mid[3], reach[3];
    const Vec3 axes[3] = {basis.right, basis.up, basis.forward};
    for (int a = 0; a < 3; ++a) {
        mid[a] = along(centre, axes[a]);
        reach[a] = double(std::fabs(axes[a].x) * e.x + std::fabs(axes[a].y) * e.y + std::fabs(axes[a].z) * e.z);
        if (!std::isfinite(mid[a]) || !std::isfinite(reach[a])) return false;
    }
    out = LightBox{mid[0] - reach[0], mid[1] - reach[1], mid[2] - reach[2],
                   mid[0] + reach[0], mid[1] + reach[1], mid[2] + reach[2]};
    return true;
}

void slab_pages(const ClipmapBasis& basis, const DVec3& origin, const DepthRays& rays, float nearDepth, float farDepth,
                std::span<const LightBox> boxes, int level, const PageWindow& window, std::uint32_t view,
                std::vector<ShadowPageKey>& out) {
    if (!(farDepth > nearDepth) || boxes.empty() || level < 0 || level >= kShadowSunLevels) return;
    const Vec3 axes[3] = {basis.right, basis.up, basis.forward};
    double corner[8][3], centre[3] = {}, lo[3], hi[3];
    for (int i = 0; i < 8; ++i) {
        const float d = i < 4 ? nearDepth : farDepth;
        const Vec3 p = rays.at[i & 3] + rays.step[i & 3] * d;
        const DVec3 q = origin + DVec3{double(p.x), double(p.y), double(p.z)};
        for (int a = 0; a < 3; ++a) {
            corner[i][a] = along(q, axes[a]);
            if (!std::isfinite(corner[i][a])) return;
            centre[a] += corner[i][a] / 8.0;
            lo[a] = i == 0 ? corner[i][a] : std::min(lo[a], corner[i][a]);
            hi[a] = i == 0 ? corner[i][a] : std::max(hi[a], corner[i][a]);
        }
    }
    // The six faces of the slab as planes that point outwards. The sides take two far corners: at depth 0 the near ones are
    // all the eye.
    static constexpr int kFaces[6][3] = {{0, 1, 2}, {4, 5, 6}, {4, 5, 0}, {5, 6, 1}, {6, 7, 2}, {7, 4, 3}};
    double normal[6][3], at[6];
    for (int f = 0; f < 6; ++f) {
        const double *a = corner[kFaces[f][0]], *b = corner[kFaces[f][1]], *c = corner[kFaces[f][2]];
        double u[3], v[3];
        for (int k = 0; k < 3; ++k) {
            u[k] = b[k] - a[k];
            v[k] = c[k] - a[k];
        }
        double* n = normal[f];
        n[0] = u[1] * v[2] - u[2] * v[1];
        n[1] = u[2] * v[0] - u[0] * v[2];
        n[2] = u[0] * v[1] - u[1] * v[0];
        double inside = 0;
        for (int k = 0; k < 3; ++k) inside += n[k] * (centre[k] - a[k]);
        if (inside > 0)
            for (int k = 0; k < 3; ++k) n[k] = -n[k];
        at[f] = n[0] * a[0] + n[1] * a[1] + n[2] * a[2];
    }
    const double page = page_metres(level);
    std::bitset<kShadowPageLevelEntries> seen;
    for (const LightBox& box : boxes) {
        const double x0 = std::max(box.x0, lo[0]), y0 = std::max(box.y0, lo[1]), z0 = std::max(box.z0, lo[2]);
        const double x1 = std::min(box.x1, hi[0]), y1 = std::min(box.y1, hi[1]), z1 = std::min(box.z1, hi[2]);
        if (!(x0 <= x1 && y0 <= y1 && z0 <= z1)) continue;
        const std::int32_t px0 = std::max(page_index(x0, level), window.x);
        const std::int32_t py0 = std::max(page_index(y0, level), window.y);
        const std::int32_t px1 = std::min(page_index(x1, level), window.x + kShadowPageGrid - 1);
        const std::int32_t py1 = std::min(page_index(y1, level), window.y + kShadowPageGrid - 1);
        for (std::int32_t y = py0; y <= py1; ++y) {
            for (std::int32_t x = px0; x <= px1; ++x) {
                const std::size_t bit = std::size_t((y - window.y) * kShadowPageGrid + (x - window.x));
                if (seen[bit]) continue;
                const double from[3] = {double(x) * page, double(y) * page, z0};
                const double to[3] = {double(x + 1) * page, double(y + 1) * page, z1};
                bool outside = false;
                for (int f = 0; f < 6 && !outside; ++f) {
                    double least = 0;
                    for (int k = 0; k < 3; ++k) least += std::min(normal[f][k] * from[k], normal[f][k] * to[k]);
                    outside = least > at[f];
                }
                if (outside) continue;
                seen.set(bit);
                out.push_back(ShadowPageKey{0, std::uint8_t(level), 0, x, y, view});
            }
        }
    }
}

int dirty_pages(ShadowPagePool& pool, std::uint32_t light, std::span<const LightBox> boxes, std::uint32_t view) {
    if (boxes.empty()) return 0;
    std::array<std::int64_t, kShadowSunLevels> resident{};
    const auto mine = [&](const ShadowPage& p) {
        return p.used && p.key.light == light && (view == kShadowAnyView || p.key.view == view);
    };
    for (const ShadowPage& p : pool.pages())
        if (mine(p) && !p.dirty && p.key.level < kShadowSunLevels) ++resident[p.key.level];
    int turned = 0;
    const auto turn = [&](int slot) {
        const ShadowPage& p = pool.pages()[std::size_t(slot)];
        if (p.dirty) return;
        --resident[p.key.level];
        pool.set_dirty(slot);
        ++turned;
    };
    for (const LightBox& b : boxes) {
        for (int level = 0; level < kShadowSunLevels; ++level) {
            if (resident[std::size_t(level)] <= 0) continue;
            const double guard = page_texel_metres(level) * kShadowPageGuard;
            const std::int32_t x0 = page_index(b.x0 - guard, level), x1 = page_index(b.x1 + guard, level);
            const std::int32_t y0 = page_index(b.y0 - guard, level), y1 = page_index(b.y1 + guard, level);
            const std::int64_t wide = std::int64_t(x1) - x0 + 1, high = std::int64_t(y1) - y0 + 1;
            const std::int64_t have = resident[std::size_t(level)];
            if (view != kShadowAnyView && wide <= have && high <= have && wide * high <= have) {
                ShadowPageKey k{light, std::uint8_t(level), 0, 0, 0, view};
                for (std::int32_t y = y0; y <= y1; ++y)
                    for (std::int32_t x = x0; x <= x1; ++x) {
                        k.x = x;
                        k.y = y;
                        if (const int slot = pool.find(k); slot >= 0) turn(slot);
                    }
            } else {  // a caster larger than what is resident there: look at the pages instead
                for (int slot = 0; slot < pool.size(); ++slot) {
                    const ShadowPage& p = pool.pages()[std::size_t(slot)];
                    if (mine(p) && p.key.level == level && p.key.x >= x0 && p.key.x <= x1 && p.key.y >= y0 &&
                        p.key.y <= y1)
                        turn(slot);
                }
            }
        }
    }
    return turned;
}

bool update_depth_range(PageDepthRange& range, double casterMin, double casterMax) {
    if (!std::isfinite(casterMin) || !std::isfinite(casterMax) || casterMax < casterMin) return false;
    const double lo = std::floor(casterMin / kDepthStep) * kDepthStep - kDepthStep;
    const double hi = std::ceil(casterMax / kDepthStep) * kDepthStep + kDepthStep;
    if (range.set && lo >= range.near && hi <= range.far && range.far - range.near <= 4.0 * (hi - lo)) return false;
    range = PageDepthRange{lo, hi, true};
    return true;
}

void CasterTracker::begin() {
    ++frame_;
    seen_ = 0;
    last_.swap(now_);
    now_.clear();
}

void CasterTracker::add(std::uint64_t id, std::uint64_t signature, const LightBox& box, bool always) {
    const std::size_t at = now_.size();
    Caster* found = at < last_.size() && last_[at].first == id ? last_[at].second : nullptr;
    if (!found) found = &casters_.try_emplace(id).first->second;
    now_.emplace_back(id, found);
    Caster& c = *found;
    if (c.seen == frame_) {  // two casters with one id: one shadow that is both
        c.next = mix(c.next, signature);
        c.nextBox =
            LightBox{std::min(c.nextBox.x0, box.x0), std::min(c.nextBox.y0, box.y0), std::min(c.nextBox.z0, box.z0),
                     std::max(c.nextBox.x1, box.x1), std::max(c.nextBox.y1, box.y1), std::max(c.nextBox.z1, box.z1)};
        c.always = c.always || always;
        return;
    }
    c.seen = frame_;
    c.next = signature;
    c.nextBox = box;
    c.always = always;
    ++seen_;
}

void CasterTracker::end(std::vector<LightBox>& changed) {
    // The map is walked only when something left it. `now_` holds what was seen, so none of it goes here.
    if (seen_ != casters_.size())
        std::erase_if(casters_, [&](const auto& entry) {
            if (entry.second.seen == frame_) return false;
            changed.push_back(entry.second.box);
            return true;
        });
    for (const auto& entry : now_) {  // the order they were made in: close in memory, unlike the order of the map
        Caster& c = *entry.second;
        if (c.compared == frame_) continue;  // two casters with one id
        c.compared = frame_;
        const bool moved = !same_box(c.box, c.nextBox);
        if (c.fresh) {
            changed.push_back(c.nextBox);
        } else if (moved || c.signature != c.next || c.always) {
            changed.push_back(c.nextBox);
            if (moved) changed.push_back(c.box);
        }
        // The box the pages were drawn with stays until something is dirtied, so a slow creep adds up.
        if (c.fresh || moved || c.signature != c.next || c.always) c.box = c.nextBox;
        c.signature = c.next;
        c.fresh = false;
    }
}

void CasterTracker::clear() {
    casters_.clear();
    now_.clear();
    last_.clear();
    seen_ = 0;
}

// ---- the shader's table and the marks ----

void page_window_header(const ClipmapBasis& basis, const DVec3& origin, const PageWindows& windows, float* out) {
    const double ou = along(origin, basis.right), ov = along(origin, basis.up);
    for (int level = 0; level < kShadowSunLevels; ++level) {
        const PageWindow& w = windows[std::size_t(level)];
        float* head = out + std::size_t(level) * 4;
        head[0] = float(double(w.x) * page_metres(level) - ou);
        head[1] = float(double(w.y) * page_metres(level) - ov);
        head[2] = float(wrap_page(w.x));
        head[3] = float(wrap_page(w.y));
    }
}

void write_page_table(const ShadowPagePool& pool, const PageWindows& windows, float* texels, std::uint32_t view,
                      int coarsest) {
    std::fill(texels, texels + std::size_t(kShadowPageTableTexels) * 4, 0.0f);
    const std::vector<ShadowPage>& pages = pool.pages();
    for (int s = 0; s < pool.size(); ++s) {
        const ShadowPage& p = pages[std::size_t(s)];
        if (!p.used || !p.drawn || p.key.light != 0 || p.key.view != view || p.key.level >= kShadowSunLevels) continue;
        if (int(p.key.level) > coarsest || !windows[p.key.level].holds(p.key.x, p.key.y)) continue;
        const std::size_t row = std::size_t(p.key.level) * 1024 * 4;
        texels[row + std::size_t(wrap_page(p.key.y) * kShadowPageGrid + wrap_page(p.key.x))] =
            float(s + 1 + p.key.level * kShadowPageEntryLevel);
    }
    // An entry with no page takes its parent's, from the coarsest level down: it names the nearest drawn ancestor, so the
    // shader reads once. A level's window lies inside the next one's.
    for (int level = kShadowSunLevels - 2; level >= 0; --level) {
        const PageWindow& w = windows[std::size_t(level)];
        const PageWindow& up = windows[std::size_t(level) + 1];
        float* row = texels + std::size_t(level) * 1024 * 4;
        const float* above = row + 1024 * 4;
        for (int dy = 0; dy < kShadowPageGrid; ++dy) {
            const std::int32_t y = w.y + dy, py = y >> 1;  // >> of a negative page rounds down
            float* out = row + std::size_t(wrap_page(y)) * kShadowPageGrid;
            const float* in = above + std::size_t(wrap_page(py)) * kShadowPageGrid;
            for (int dx = 0; dx < kShadowPageGrid; ++dx) {
                const std::int32_t x = w.x + dx, px = x >> 1;
                float& e = out[wrap_page(x)];
                if (e == 0.0f && up.holds(px, py)) e = in[wrap_page(px)];
            }
        }
    }
}

void decode_page_marks(std::span<const std::uint32_t> marks, const PageWindows& windows,
                       std::vector<ShadowPageKey>& out, std::uint32_t view) {
    const std::size_t words = std::min(marks.size(), std::size_t(kShadowPageMarkWords));
    for (std::size_t i = 0; i < words; ++i) {
        std::uint32_t bits = marks[i];
        for (int b = 0; bits != 0; ++b, bits >>= 1u) {
            if (!(bits & 1u)) continue;
            const int at = int(i) * 32 + b;
            const int level = at / kShadowPageLevelEntries, entry = at % kShadowPageLevelEntries;
            const PageWindow& w = windows[std::size_t(level)];
            out.push_back(ShadowPageKey{0, std::uint8_t(level), 0, unwrap_page(w.x, entry % kShadowPageGrid),
                                        unwrap_page(w.y, entry / kShadowPageGrid), view});
        }
    }
}

void range_pages(const ClipmapBasis& basis, const DVec3& camera, int level, float radius,
                 std::vector<ShadowPageKey>& out, std::uint32_t view) {
    const double u = along(camera, basis.right), v = along(camera, basis.up);
    const double r = std::isfinite(radius) ? std::max(0.0, double(radius)) : 0.0;
    const std::int32_t x0 = page_index(u - r, level), y0 = page_index(v - r, level);
    // At the coarsest level of a range this is 5 pages a side at most (coarsest_page_level); 8 keeps any other use bounded.
    const std::int32_t x1 = std::min(page_index(u + r, level), x0 + 7), y1 = std::min(page_index(v + r, level), y0 + 7);
    for (std::int32_t y = y0; y <= y1; ++y)
        for (std::int32_t x = x0; x <= x1; ++x) out.push_back(ShadowPageKey{0, std::uint8_t(level), 0, x, y, view});
}

}  // namespace fa::render
