#include "virtual_texture.h"

#include <algorithm>
#include <cmath>

namespace fa::render {
namespace {

constexpr float kEntryLevel = 4096.0f;
int entry_level(float entry) { return int(entry) / 4096; }

// The pages of level `level - down` under page (x, y) of `level`, as [x0, x1) x [y0, y1). The last page of a level also
// covers the ones past twice its index (sides that halve with a remainder).
struct Under {
    int x0, x1, y0, y1;
};
Under under(const VtGeometry& g, int level, int x, int y, int down) {
    const int to = level - down;
    Under u{x << down, (x + 1) << down, y << down, (y + 1) << down};
    if (x == g.pages_x(level) - 1) u.x1 = g.pages_x(to);
    if (y == g.pages_y(level) - 1) u.y1 = g.pages_y(to);
    u.x1 = std::min(u.x1, g.pages_x(to));
    u.y1 = std::min(u.y1, g.pages_y(to));
    return u;
}

}  // namespace

VtPageRange vt_area_pages(const VtGeometry& g, const std::array<float, 4>& uv, int level) {
    VtPageRange r;
    for (r.level = std::clamp(level, 0, g.levels() - 1);; ++r.level) {
        const auto range = [](float from, float to, int texels, int pages, int& first, int& end) {
            const float a = std::clamp(from, 0.0f, 1.0f), b = std::clamp(to, 0.0f, 1.0f);
            first = std::min(int(a * float(texels)) / kVtPageSize, pages - 1);
            end = std::clamp(int(std::ceil(b * float(texels) / float(kVtPageSize))), first + 1, pages);
        };
        range(uv[0], uv[2], g.level_width(r.level), g.pages_x(r.level), r.x0, r.x1);
        range(uv[1], uv[3], g.level_height(r.level), g.pages_y(r.level), r.y0, r.y1);
        if (r.count() <= kVtAreaPages || r.level == g.levels() - 1) return r;
    }
}

float vt_level_of(float dxu, float dxv, float dyu, float dyv, float maxAniso) {
    const float a = std::sqrt(dxu * dxu + dxv * dxv), b = std::sqrt(dyu * dyu + dyv * dyv);
    const float major = std::max(a, b), minor = std::min(a, b);
    return std::log2(std::max(std::max(minor, major / maxAniso), 1e-6f));
}

int VirtualCache::add_pool(int side) {
    Pool pool;
    pool.side = std::clamp(side, 1, kVtMaxAtlasSlots);
    pool.slots.resize(std::size_t(pool.side) * pool.side);
    pools_.push_back(std::move(pool));
    return int(pools_.size()) - 1;
}

VirtualCache::Texture* VirtualCache::find(std::uint32_t id) {
    return id >= 1 && id <= textures_.size() ? textures_[id - 1].get() : nullptr;
}
const VirtualCache::Texture* VirtualCache::find(std::uint32_t id) const {
    return id >= 1 && id <= textures_.size() ? textures_[id - 1].get() : nullptr;
}

std::uint32_t VirtualCache::add_texture(const VtGeometry& geometry, int pool) {
    auto t = std::make_unique<Texture>();
    t->geometry = geometry;
    t->pool = pool;
    const int levels = geometry.levels(), count = geometry.page_count();
    t->pages.resize(std::size_t(count));
    const int texels = kVtTableHeader + (count + kVtTableWidth - 1) / kVtTableWidth;
    t->table.assign(std::size_t(texels) * 4, 0.0f);
    for (int l = 0; l < 16; ++l) {
        const int at = std::min(l, levels - 1);
        t->table[std::size_t(l) * 2] = float(geometry.first_page(at));
        t->table[std::size_t(l) * 2 + 1] = float(geometry.pages_x(at));
    }
    for (int l = 0; l < levels; ++l) t->levelFirst.push_back(geometry.first_page(l));
    std::size_t i = 0;
    while (i < textures_.size() && textures_[i]) ++i;
    if (i == textures_.size()) textures_.emplace_back();
    textures_[i] = std::move(t);
    return std::uint32_t(i + 1);
}

void VirtualCache::remove_texture(std::uint32_t id) {
    Texture* t = find(id);
    if (!t) return;
    for (Slot& s : pools_[std::size_t(t->pool)].slots)
        if (s.texture == id) s = Slot{};
    std::erase_if(requests_, [id](const Request& r) { return r.texture == id; });
    textures_[id - 1].reset();
}

const VtGeometry* VirtualCache::geometry(std::uint32_t id) const {
    const Texture* t = find(id);
    return t ? &t->geometry : nullptr;
}

bool VirtualCache::ready(std::uint32_t id) const {
    const Texture* t = find(id);
    return t && t->pages.back().resident;
}

bool VirtualCache::resident(std::uint32_t id, int level, int x, int y) const {
    const Texture* t = find(id);
    if (!t || level < 0 || level >= int(t->levelFirst.size()) || x < 0 || y < 0 || x >= t->geometry.pages_x(level) ||
        y >= t->geometry.pages_y(level))
        return false;
    return t->pages[std::size_t(t->levelFirst[std::size_t(level)] + y * t->geometry.pages_x(level) + x)].resident;
}

int VirtualCache::slot(std::uint32_t id, int level, int x, int y) const {
    if (!resident(id, level, x, y)) return -1;
    const Texture* t = find(id);
    return t->pages[std::size_t(t->levelFirst[std::size_t(level)] + y * t->geometry.pages_x(level) + x)].slot;
}

void VirtualCache::begin_frame(std::uint64_t frame) {
    if (frame <= frame_) return;
    frame_ = frame;
    wanted_ = 0;
    requests_.clear();
}

void VirtualCache::want(std::uint32_t id, int level, int x, int y) {
    Texture* t = find(id);
    if (!t) return;
    const VtGeometry& g = t->geometry;
    const int levels = int(t->levelFirst.size());
    level = std::clamp(level, 0, levels - 1);
    x = std::clamp(x, 0, g.pages_x(level) - 1);
    y = std::clamp(y, 0, g.pages_y(level) - 1);
    for (;;) {
        Page& p = t->pages[std::size_t(t->levelFirst[std::size_t(level)] + y * g.pages_x(level) + x)];
        if (p.wanted == frame_) return;  // and so are the ones over it
        p.wanted = frame_;
        ++wanted_;
        if (p.slot < 0) requests_.push_back({id, level, x, y, level == levels - 1});
        if (++level >= levels) return;
        x = std::min(x >> 1, g.pages_x(level) - 1);
        y = std::min(y >> 1, g.pages_y(level) - 1);
    }
}

void VirtualCache::show(Texture& t, int level, int x, int y, float entry) {
    const VtGeometry& g = t.geometry;
    float* values = t.table.data() + kVtTableHeader * 4;
    for (int down = 0; down <= level; ++down) {
        const Under u = under(g, level, x, y, down);
        const int to = level - down, across = g.pages_x(to), first = t.levelFirst[std::size_t(to)];
        for (int py = u.y0; py < u.y1; ++py)
            for (int px = u.x0; px < u.x1; ++px) {
                const std::size_t i = std::size_t(first + py * across + px);
                // Pages under it that show a finer one keep it. An entry is its value plus 1: 0 is "nothing yet".
                if (down == 0 || values[i] == 0.0f || entry_level(values[i] - 1.0f) > level) values[i] = entry + 1.0f;
            }
    }
    ++t.version;
}

void VirtualCache::hide(Texture& t, int level, int x, int y) {
    const VtGeometry& g = t.geometry;
    const int levels = int(t.levelFirst.size());
    float* values = t.table.data() + kVtTableHeader * 4;
    const std::size_t self = std::size_t(t.levelFirst[std::size_t(level)] + y * g.pages_x(level) + x);
    const float old = values[self];
    float parent = 0.0f;
    if (level + 1 < levels) {
        const int px = std::min(x >> 1, g.pages_x(level + 1) - 1), py = std::min(y >> 1, g.pages_y(level + 1) - 1);
        parent = values[std::size_t(t.levelFirst[std::size_t(level) + 1] + py * g.pages_x(level + 1) + px)];
    }
    for (int down = 0; down <= level; ++down) {
        const Under u = under(g, level, x, y, down);
        const int to = level - down, across = g.pages_x(to), first = t.levelFirst[std::size_t(to)];
        for (int py = u.y0; py < u.y1; ++py)
            for (int px = u.x0; px < u.x1; ++px) {
                float& v = values[std::size_t(first + py * across + px)];
                if (v == old) v = parent;
            }
    }
    ++t.version;
}

void VirtualCache::evict(Pool& pool, int slot) {
    Slot& s = pool.slots[std::size_t(slot)];
    if (Texture* t = find(s.texture)) {
        Page& p = t->pages[std::size_t(t->levelFirst[std::size_t(s.level)] + s.y * t->geometry.pages_x(s.level) + s.x)];
        if (p.resident) hide(*t, s.level, s.x, s.y);
        p.resident = false;
        p.slot = -1;
        ++evictions_;
    }
    s = Slot{};
}

int VirtualCache::take_slot(Pool& pool) {
    int best = -1;
    std::uint64_t oldest = ~std::uint64_t(0);
    for (std::size_t i = 0; i < pool.slots.size(); ++i) {
        const Slot& s = pool.slots[i];
        if (s.texture == 0) return int(i);
        if (s.loading) continue;
        const Texture* t = find(s.texture);
        if (s.level == int(t->levelFirst.size()) - 1) continue;  // the coarsest page never leaves
        const std::uint64_t wanted =
            t->pages[std::size_t(t->levelFirst[std::size_t(s.level)] + s.y * t->geometry.pages_x(s.level) + s.x)]
                .wanted;
        if (wanted + kVtKeepFrames > frame_) continue;
        if (wanted < oldest) {
            oldest = wanted;
            best = int(i);
        }
    }
    if (best >= 0) evict(pool, best);
    return best;
}

const std::vector<VtLoad>& VirtualCache::plan(int max) {
    plan_.clear();
    // The pinned coarsest pages take half of an atlas at most (in the order the textures came): the rest is what the
    // picture can be read at. A texture past that has none yet and is drawn from its whole copy.
    std::vector<int>& pinned = pinned_;
    pinned.assign(pools_.size(), 0);
    for (std::uint32_t id = 1; id <= textures_.size(); ++id) {
        const Texture* t = textures_[id - 1].get();
        if (!t ||
            pinned[std::size_t(t->pool)]++ >= pools_[std::size_t(t->pool)].side * pools_[std::size_t(t->pool)].side / 2)
            continue;
        if (t->pages.back().slot < 0) want(id, int(t->levelFirst.size()) - 1, 0, 0);
    }
    // The coarsest pages first (without one nothing of the texture can be drawn), then coarse to fine; the same requests
    // give the same order.
    std::sort(requests_.begin(), requests_.end(), [](const Request& a, const Request& b) {
        if (a.top != b.top) return a.top;
        if (a.level != b.level) return a.level > b.level;
        if (a.texture != b.texture) return a.texture < b.texture;
        return a.y != b.y ? a.y < b.y : a.x < b.x;
    });
    // A pool with no slot to give has none for the rest of this plan: nothing leaves while it runs.
    full_.assign(pools_.size(), 0);
    for (const Request& r : requests_) {
        if (int(plan_.size()) >= max) break;
        Texture* t = find(r.texture);
        if (!t) continue;
        Page& p = t->pages[std::size_t(t->levelFirst[std::size_t(r.level)] + r.y * t->geometry.pages_x(r.level) + r.x)];
        if (p.slot >= 0) continue;
        if (full_[std::size_t(t->pool)]) continue;
        Pool& pool = pools_[std::size_t(t->pool)];
        ++scans_;
        const int slot = take_slot(pool);
        if (slot < 0) {
            full_[std::size_t(t->pool)] = 1;
            continue;
        }
        p.slot = slot;
        Slot& s = pool.slots[std::size_t(slot)];
        s = Slot{r.texture, r.level, r.x, r.y, ++serial_, true};
        plan_.push_back({r.texture, r.level, r.x, r.y, t->pool, slot, s.serial});
    }
    return plan_;
}

bool VirtualCache::loaded(const VtLoad& load) {
    Slot& s = pools_[std::size_t(load.pool)].slots[std::size_t(load.slot)];
    if (s.serial != load.serial || !s.loading) return false;
    Texture* t = find(s.texture);
    Page& p = t->pages[std::size_t(t->levelFirst[std::size_t(s.level)] + s.y * t->geometry.pages_x(s.level) + s.x)];
    s.loading = false;
    p.resident = true;
    ++loads_;
    const int side = pools_[std::size_t(load.pool)].side;
    show(*t, s.level, s.x, s.y,
         float(load.slot % side) + 64.0f * float(load.slot / side) + kEntryLevel * float(s.level));
    return true;
}

void VirtualCache::failed(const VtLoad& load) {
    Slot& s = pools_[std::size_t(load.pool)].slots[std::size_t(load.slot)];
    if (s.serial != load.serial || !s.loading) return;
    Texture* t = find(s.texture);
    t->pages[std::size_t(t->levelFirst[std::size_t(s.level)] + s.y * t->geometry.pages_x(s.level) + s.x)].slot = -1;
    s = Slot{};
}

void VirtualCache::clear() {
    for (Pool& pool : pools_)
        for (std::size_t i = 0; i < pool.slots.size(); ++i) {
            const Slot& s = pool.slots[i];
            const Texture* t = find(s.texture);
            if (t && s.level != int(t->levelFirst.size()) - 1) evict(pool, int(i));
        }
    requests_.clear();
}

void VirtualCache::resize_pool(int pool, int side) {
    Pool& p = pools_[std::size_t(pool)];
    for (std::size_t i = 0; i < p.slots.size(); ++i)
        if (p.slots[i].texture) evict(p, int(i));
    p.side = std::clamp(side, 1, kVtMaxAtlasSlots);
    p.slots.assign(std::size_t(p.side) * p.side, Slot{});
}

const std::vector<float>& VirtualCache::table(std::uint32_t id) const {
    static const std::vector<float> kNone;
    const Texture* t = find(id);
    return t ? t->table : kNone;
}

std::uint64_t VirtualCache::table_version(std::uint32_t id) const {
    const Texture* t = find(id);
    return t ? t->version : 0;
}

VtCacheStats VirtualCache::stats() const {
    VtCacheStats out;
    out.scans = scans_;
    for (const auto& t : textures_)
        if (t) ++out.textures;
    for (const Pool& pool : pools_) {
        out.capacity += pool.side * pool.side;
        for (const Slot& s : pool.slots)
            if (s.texture) ++(s.loading ? out.loading : out.resident);
    }
    out.wanted = wanted_;
    for (const Request& r : requests_) {
        const Texture* t = find(r.texture);
        if (t &&
            t->pages[std::size_t(t->levelFirst[std::size_t(r.level)] + r.y * t->geometry.pages_x(r.level) + r.x)].slot <
                0)
            ++out.missing;
    }
    out.evictions = evictions_;
    out.loads = loads_;
    return out;
}

}  // namespace fa::render
