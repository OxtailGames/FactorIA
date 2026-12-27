#include "soft_world.h"

#include <algorithm>
#include <cmath>
#include <cstring>

#include "fa/core/jobs.h"

namespace fa::render::soft {

namespace {

constexpr float kError = 0.87f;    // the trilinear error of a field, in voxels (half the diagonal of a cell)
constexpr float kMinStep = 0.13f;  // the shortest step of a march, in voxels
constexpr int kTraceSteps = 128;

float voxel_of(int level) { return kVoxel * float(1 << level); }
double page_size(int level) { return double(voxel_of(level)) * kPageCells; }
std::int64_t page_of(double v, double size) { return std::int64_t(std::floor(v / size)); }

int entry_of(int level, std::int64_t x, std::int64_t y, std::int64_t z) {
    const int m = kGrid - 1;
    return level * kLevelEntries + ((int(z) & m) * kGrid + (int(y) & m)) * kGrid + (int(x) & m);
}

float box_distance(const DVec3& lo, const DVec3& hi, const DVec3& olo, const DVec3& ohi) {  // between two boxes
    const double dx = std::max({lo.x - ohi.x, olo.x - hi.x, 0.0}), dy = std::max({lo.y - ohi.y, olo.y - hi.y, 0.0}),
                 dz = std::max({lo.z - ohi.z, olo.z - hi.z, 0.0});
    return float(std::sqrt(dx * dx + dy * dy + dz * dz));
}

bool same(Vec3 a, Vec3 b, float tolerance) {
    return std::fabs(a.x - b.x) <= tolerance && std::fabs(a.y - b.y) <= tolerance && std::fabs(a.z - b.z) <= tolerance;
}

std::uint32_t float_bits(float f) {
    std::uint32_t u = 0;
    std::memcpy(&u, &f, 4);
    return u;
}

std::uint32_t encode_distance(float voxels, std::uint32_t id) {
    const float unit = (std::clamp(voxels, -kRangeVoxels, kRangeVoxels) + kRangeVoxels) / (2.0f * kRangeVoxels);
    return std::uint32_t(std::floor(unit * 65535.0f)) | (id << 16);
}

float decode_distance(std::uint32_t word) {
    return float(word & 0xffffu) / 65535.0f * (2.0f * kRangeVoxels) - kRangeVoxels;
}

}  // namespace

ClipWorld::ClipWorld() {
    order_.resize(kLevelEntries);
    for (int i = 0; i < kLevelEntries; ++i) order_[std::size_t(i)] = std::uint16_t(i);
    const auto middle = [](std::uint16_t i) {  // twice the offset from the middle, squared
        const int x = 2 * (i % kGrid) - (kGrid - 1), y = 2 * (i / kGrid % kGrid) - (kGrid - 1),
                  z = 2 * (i / (kGrid * kGrid)) - (kGrid - 1);
        return x * x + y * y + z * z;
    };
    std::stable_sort(order_.begin(), order_.end(),
                     [&](std::uint16_t a, std::uint16_t b) { return middle(a) < middle(b); });
    table_.assign(kTableEntries, -1);
    dirty_.assign(kTableEntries, 0);
}

void ClipWorld::clear() {
    records_.clear();
    freeRecords_.clear();
    byId_.clear();
    instanceWords_.clear();
    grounds_.clear();
    lights_.clear();
    sunDirection_ = Vec3{0, 1, 0};
    sunColor_ = Vec3{0, 0, 0};
    std::fill(table_.begin(), table_.end(), -1);
    std::fill(dirty_.begin(), dirty_.end(), std::uint8_t(0));
    dirtyCount_ = 0;
    for (bool& set : windowSet_) set = false;
    pool_.clear();
    pages_.clear();
    freePages_.clear();
    rewritten_.clear();
    headers_.clear();
    fresh_.clear();
    lightList_.clear();
    tableChanged_ = instancesChanged_ = lightsChanged_ = true;
    sceneChanged_ = false;
    unsettled_ = 0;
}

void ClipWorld::begin(const DVec3& origin, Vec3 eye) {
    ++frame_;
    origin_ = origin;
    eye_ = origin + DVec3{double(eye.x), double(eye.y), double(eye.z)};
    rewritten_.clear();
    headers_.clear();
    fresh_.clear();
    tableChanged_ = instancesChanged_ = lightsChanged_ = false;
    updated_ = dropped_ = lost_ = 0;
    for (int level = 0; level < kLevels; ++level) move_window(level);
}

void ClipWorld::move_window(int level) {
    const double size = page_size(level);
    const std::int64_t at[3] = {page_of(eye_.x, size) - kGrid / 2, page_of(eye_.y, size) - kGrid / 2,
                                page_of(eye_.z, size) - kGrid / 2};
    const bool moved = !windowSet_[level] || at[0] != windowPage_[level][0] || at[1] != windowPage_[level][1] ||
                       at[2] != windowPage_[level][2];
    std::int64_t old[3] = {windowPage_[level][0], windowPage_[level][1], windowPage_[level][2]};
    const bool had = windowSet_[level];
    for (int i = 0; i < 3; ++i) windowPage_[level][i] = at[i];
    windowSet_[level] = true;
    windowMin_[level] = Vec3{float(double(at[0]) * size - origin_.x), float(double(at[1]) * size - origin_.y),
                             float(double(at[2]) * size - origin_.z)};
    for (int i = 0; i < 3; ++i) windowBase_[level][i] = int(at[i]) & (kGrid - 1);
    if (!moved || !had) return;  // a first window holds nothing: every box added now marks its pages
    const auto was_inside = [&](std::int64_t x, std::int64_t y, std::int64_t z) {
        return x >= old[0] && x < old[0] + kGrid && y >= old[1] && y < old[1] + kGrid && z >= old[2] &&
               z < old[2] + kGrid;
    };
    for (std::int64_t z = at[2]; z < at[2] + kGrid; ++z)
        for (std::int64_t y = at[1]; y < at[1] + kGrid; ++y)
            for (std::int64_t x = at[0]; x < at[0] + kGrid; ++x) {
                if (was_inside(x, y, z)) continue;
                const int entry = entry_of(level, x, y, z);
                release(level, entry);
                if (dirty_[std::size_t(entry)]) {
                    dirty_[std::size_t(entry)] = 0;
                    --dirtyCount_;
                }
            }
    // The pages that came in are composed where a box reaches them.
    const auto mark = [&](const DVec3& lo, const DVec3& hi) {
        const double band = double(voxel_of(level)) * kBandVoxels;
        const std::int64_t x0 = std::max(page_of(lo.x - band, size), at[0]),
                           x1 = std::min(page_of(hi.x + band, size), at[0] + kGrid - 1),
                           y0 = std::max(page_of(lo.y - band, size), at[1]),
                           y1 = std::min(page_of(hi.y + band, size), at[1] + kGrid - 1),
                           z0 = std::max(page_of(lo.z - band, size), at[2]),
                           z1 = std::min(page_of(hi.z + band, size), at[2] + kGrid - 1);
        for (std::int64_t z = z0; z <= z1; ++z)
            for (std::int64_t y = y0; y <= y1; ++y)
                for (std::int64_t x = x0; x <= x1; ++x) {
                    const int entry = entry_of(level, x, y, z);
                    if (was_inside(x, y, z) || dirty_[std::size_t(entry)]) continue;
                    dirty_[std::size_t(entry)] = 1;
                    ++dirtyCount_;
                }
    };
    for (const Record& r : records_)
        if (r.used) mark(r.lo, r.hi);
    for (const GroundRecord& g : grounds_) mark(g.lo, g.hi);
}

void ClipWorld::dirty_box(const DVec3& lo, const DVec3& hi) {
    for (int level = 0; level < kLevels; ++level) {
        if (!windowSet_[level]) continue;
        const double size = page_size(level), band = double(voxel_of(level)) * kBandVoxels;
        const std::int64_t* at = windowPage_[level];
        const std::int64_t x0 = std::max(page_of(lo.x - band, size), at[0]),
                           x1 = std::min(page_of(hi.x + band, size), at[0] + kGrid - 1),
                           y0 = std::max(page_of(lo.y - band, size), at[1]),
                           y1 = std::min(page_of(hi.y + band, size), at[1] + kGrid - 1),
                           z0 = std::max(page_of(lo.z - band, size), at[2]),
                           z1 = std::min(page_of(hi.z + band, size), at[2] + kGrid - 1);
        for (std::int64_t z = z0; z <= z1; ++z)
            for (std::int64_t y = y0; y <= y1; ++y)
                for (std::int64_t x = x0; x <= x1; ++x) {
                    const int entry = entry_of(level, x, y, z);
                    if (dirty_[std::size_t(entry)]) continue;
                    dirty_[std::size_t(entry)] = 1;
                    ++dirtyCount_;
                }
    }
}

void ClipWorld::write_instance(std::size_t index) {
    const Record& r = records_[index];
    std::uint32_t* w = &instanceWords_[index * kInstanceWords];
    const Vec3 t = r.inverse.transform_point(Vec3{0, 0, 0}), x = r.inverse.transform_dir(Vec3{1, 0, 0}),
               y = r.inverse.transform_dir(Vec3{0, 1, 0}), z = r.inverse.transform_dir(Vec3{0, 0, 1});
    const float rows[12] = {x.x, y.x, z.x, t.x, x.y, y.y, z.y, t.y, x.z, y.z, z.z, t.z};
    for (int i = 0; i < 12; ++i) w[i] = float_bits(rows[i]);
    w[12] = r.field ? r.fieldOffset : kNoField;
    w[13] = float_bits(r.minScale);
    const Vec3 centre = (r.bmin + r.bmax) * 0.5f, half = (r.bmax - r.bmin) * 0.5f;
    const float tail[15] = {centre.x,      centre.y,     centre.z,      half.x,        half.y,
                            half.z,        r.axisScale.x, r.axisScale.y, r.axisScale.z, r.albedo.x,
                            r.albedo.y,    r.albedo.z,   r.emissive.x,  r.emissive.y,  r.emissive.z};
    for (int i = 0; i < 15; ++i) w[14 + i] = float_bits(tail[i]);
    w[29] = r.field ? 1u : 0u;
    w[30] = w[31] = 0;
    instancesChanged_ = true;
}

void ClipWorld::add(const Source& s) {
    const Vec3 t = s.model.transform_point(Vec3{0, 0, 0});
    const Vec3 cols[3] = {s.model.transform_dir(Vec3{1, 0, 0}), s.model.transform_dir(Vec3{0, 1, 0}),
                          s.model.transform_dir(Vec3{0, 0, 1})};
    const DVec3 position = origin_ + DVec3{double(t.x), double(t.y), double(t.z)};
    Vec3 lo{1e30f, 1e30f, 1e30f}, hi{-1e30f, -1e30f, -1e30f};
    for (int c = 0; c < 8; ++c) {
        const Vec3 p = s.model.transform_point(
            Vec3{c & 1 ? s.bmax.x : s.bmin.x, c & 2 ? s.bmax.y : s.bmin.y, c & 4 ? s.bmax.z : s.bmin.z});
        lo = fa::min(lo, p);
        hi = fa::max(hi, p);
    }
    // A NaN or endless transform would mark the whole window every frame: such a mesh is left out.
    const float reach = std::fabs(lo.x) + std::fabs(lo.y) + std::fabs(lo.z) + std::fabs(hi.x) + std::fabs(hi.y) +
                        std::fabs(hi.z);
    if (!std::isfinite(reach) || reach > 1e9f) return;
    std::uint32_t index = 0;
    bool added = false;
    if (const auto it = byId_.find(s.id); it != byId_.end()) {
        index = it->second;
    } else {
        if (!freeRecords_.empty()) {
            index = freeRecords_.back();
            freeRecords_.pop_back();
        } else if (records_.size() < std::size_t(kMaxInstances)) {
            index = std::uint32_t(records_.size());
            records_.emplace_back();
            instanceWords_.resize(records_.size() * kInstanceWords, 0);
        } else {
            ++lost_;
            return;
        }
        byId_[s.id] = index;
        added = true;
    }
    Record& r = records_[index];
    r.seen = frame_;
    bool shaped = added || r.shape != s.shape || r.fieldOffset != s.fieldOffset ||
                  std::fabs(position.x - r.position.x) > 0.005 || std::fabs(position.y - r.position.y) > 0.005 ||
                  std::fabs(position.z - r.position.z) > 0.005;
    for (int c = 0; c < 3 && !shaped; ++c)
        shaped = !same(cols[c], Vec3{r.basis[c * 3], r.basis[c * 3 + 1], r.basis[c * 3 + 2]}, 1e-5f);
    const bool repainted = !added && (!same(r.albedo, s.albedo, 1e-4f) || !same(r.emissive, s.emissive, 1e-4f));
    const bool shifted = !shaped && !same(r.model.transform_point(Vec3{0, 0, 0}), t, 1e-4f);
    r.field = s.field;
    if (!shaped && !repainted && !shifted) return;
    if (shaped && !added) dirty_box(r.lo, r.hi);
    r.used = true;
    r.id = s.id;
    r.shape = s.shape;
    r.albedo = s.albedo;
    r.emissive = s.emissive;
    r.bmin = s.bmin;
    r.bmax = s.bmax;
    r.fieldOffset = s.fieldOffset;
    r.model = s.model;
    r.inverse = s.model.inverse();
    r.axisScale = Vec3{length(cols[0]), length(cols[1]), length(cols[2])};
    r.minScale = std::min({r.axisScale.x, r.axisScale.y, r.axisScale.z});
    if (shaped) {
        r.position = position;
        for (int c = 0; c < 3; ++c) {
            r.basis[c * 3] = cols[c].x;
            r.basis[c * 3 + 1] = cols[c].y;
            r.basis[c * 3 + 2] = cols[c].z;
        }
        r.lo = origin_ + DVec3{double(lo.x), double(lo.y), double(lo.z)};
        r.hi = origin_ + DVec3{double(hi.x), double(hi.y), double(hi.z)};
        dirty_box(r.lo, r.hi);
    }
    if (shaped || repainted) sceneChanged_ = true;
    write_instance(index);
}

void ClipWorld::add_ground(const Ground& g, Vec3 albedo) {
    groundAlbedo_ = albedo;
    GroundRecord* found = nullptr;
    for (GroundRecord& r : grounds_)
        if (r.g.id == g.id) found = &r;
    const DVec3 lo = origin_ + DVec3{double(g.bmin.x), double(g.bmin.y), double(g.bmin.z)},
                hi = origin_ + DVec3{double(g.bmax.x), double(g.bmax.y), double(g.bmax.z)};
    bool changed = !found;
    if (found)
        changed = found->g.version != g.version || std::fabs(found->lo.x - lo.x) > 0.01 ||
                  std::fabs(found->lo.y - lo.y) > 0.01 || std::fabs(found->lo.z - lo.z) > 0.01 ||
                  std::fabs(found->hi.x - hi.x) > 0.01 || std::fabs(found->hi.y - hi.y) > 0.01 ||
                  std::fabs(found->hi.z - hi.z) > 0.01;
    if (!found) found = &grounds_.emplace_back();
    found->seen = frame_;
    found->g = g;  // the sampler is this frame's
    if (!changed) return;
    if (found->hi.x > found->lo.x) dirty_box(found->lo, found->hi);
    found->lo = lo;
    found->hi = hi;
    dirty_box(lo, hi);
    sceneChanged_ = true;
}

void ClipWorld::page_lights(const Page& p, std::uint32_t* header) const {
    const double size = page_size(p.level);
    const Vec3 lo{float(double(p.x) * size - origin_.x), float(double(p.y) * size - origin_.y),
                  float(double(p.z) * size - origin_.z)};
    const Vec3 hi = lo + Vec3{float(size), float(size), float(size)};
    int ids[kPageList] = {};
    float weights[kPageList] = {};
    int count = 0;
    for (std::size_t i = 0; i < lights_.size(); ++i) {
        const Light& l = lights_[i];
        const float d = length(l.position - fa::max(lo, fa::min(l.position, hi)));
        if (!(d < l.range)) continue;
        // The strongest at the page stay when more than a header holds reach it.
        const float weight = -(l.color.x + l.color.y + l.color.z) / (1.0f + d * d);
        int at = count;
        while (at > 0 && weights[at - 1] > weight) --at;
        if (at >= kPageList) continue;
        for (int k = std::min(count, kPageList - 1); k > at; --k) {
            ids[k] = ids[k - 1];
            weights[k] = weights[k - 1];
        }
        ids[at] = int(i);
        weights[at] = weight;
        count = std::min(count + 1, kPageList);
    }
    header[9] = std::uint32_t(count);
    for (int k = 0; k < 4; ++k)
        header[10 + k] = std::uint32_t(ids[2 * k]) | (std::uint32_t(ids[2 * k + 1]) << 16);
}

void ClipWorld::set_lights(std::span<const Light> lights, Vec3 sunDirection, Vec3 sunColor) {
    const std::size_t n = std::min(lights.size(), std::size_t(kMaxLights));
    const bool sunSame = same(sunDirection, sunDirection_, 1e-4f) && same(sunColor, sunColor_, 1e-4f);
    const bool same_list = n == lights_.size() &&
                           (n == 0 || std::memcmp(lights.data(), lights_.data(), n * sizeof(Light)) == 0);
    if (sunSame && same_list) return;
    sunDirection_ = sunDirection;
    sunColor_ = sunColor;
    lightsChanged_ = true;
    if (!same_list) {
        lights_.assign(lights.begin(), lights.begin() + std::ptrdiff_t(n));
        for (std::size_t slot = 0; slot < pages_.size(); ++slot) {
            if (!pages_[slot].used) continue;
            std::uint32_t* header = &pool_[slot * kPageWords];
            std::uint32_t next[kHeaderWords];
            std::memcpy(next, header, sizeof next);
            page_lights(pages_[slot], next);
            if (std::memcmp(next, header, sizeof next) == 0) continue;
            std::memcpy(header, next, sizeof next);
            headers_.push_back(int(slot));
        }
    }
    relight();
}

void ClipWorld::relight() {
    for (Page& p : pages_) {
        if (!p.used) continue;
        p.todo = kCacheUpdates;
        p.age = std::min(p.age, 1);  // the next update takes half: what is there may be out of date
    }
}

void ClipWorld::release(int level, int entry) {
    (void)level;
    const std::int32_t slot = table_[std::size_t(entry)];
    if (slot < 0) return;
    pages_[std::size_t(slot)].used = false;
    freePages_.push_back(slot);
    table_[std::size_t(entry)] = -1;
    tableChanged_ = true;
}

float ClipWorld::instance_distance(const Record& r, Vec3 local) const {
    const Vec3 q = r.inverse.transform_point(local);
    if (r.field) return r.field->sample(q) * r.minScale;
    const Vec3 centre = (r.bmin + r.bmax) * 0.5f, half = (r.bmax - r.bmin) * 0.5f;
    const float dx = (std::fabs(q.x - centre.x) - half.x) * r.axisScale.x,
                dy = (std::fabs(q.y - centre.y) - half.y) * r.axisScale.y,
                dz = (std::fabs(q.z - centre.z) - half.z) * r.axisScale.z;
    const Vec3 out{std::max(dx, 0.0f), std::max(dy, 0.0f), std::max(dz, 0.0f)};
    return length(out) + std::min(std::max({dx, dy, dz}), 0.0f);
}

void ClipWorld::compose(int maxPages) {
    // What was not added again is gone.
    for (std::size_t i = 0; i < records_.size(); ++i) {
        Record& r = records_[i];
        if (!r.used || r.seen == frame_) continue;
        dirty_box(r.lo, r.hi);
        byId_.erase(r.id);
        r = Record{};
        freeRecords_.push_back(std::uint32_t(i));
        sceneChanged_ = true;
    }
    for (std::size_t i = 0; i < grounds_.size();) {
        if (grounds_[i].seen == frame_) {
            ++i;
            continue;
        }
        dirty_box(grounds_[i].lo, grounds_[i].hi);
        grounds_.erase(grounds_.begin() + std::ptrdiff_t(i));
        sceneChanged_ = true;
    }
    if (sceneChanged_) relight();  // a wall that moved lights pages that did not
    sceneChanged_ = false;
    if (dirtyCount_ == 0) return;

    struct Job {
        int slot, entry, level;
        std::uint32_t first, count;  // its candidates
        bool isNew, ground;
        float nearest;  // the smallest |value|, in voxels
    };
    std::vector<Job> jobsList;
    candidates_.clear();
    for (int level = 0; level < kLevels && int(jobsList.size()) < maxPages && dirtyCount_ > 0; ++level) {
        const double size = page_size(level);
        const float h = voxel_of(level);
        for (const std::uint16_t offset : order_) {
            if (int(jobsList.size()) >= maxPages || dirtyCount_ == 0) break;
            const std::int64_t x = windowPage_[level][0] + offset % kGrid,
                               y = windowPage_[level][1] + offset / kGrid % kGrid,
                               z = windowPage_[level][2] + offset / (kGrid * kGrid);
            const int entry = entry_of(level, x, y, z);
            if (!dirty_[std::size_t(entry)]) continue;
            dirty_[std::size_t(entry)] = 0;
            --dirtyCount_;
            const DVec3 lo{double(x) * size, double(y) * size, double(z) * size}, hi = lo + DVec3{size, size, size};
            const std::size_t first = candidates_.size();
            bool reached = false;
            for (std::size_t i = 0; i < records_.size(); ++i) {
                const Record& r = records_[i];
                if (!r.used) continue;
                const float d = box_distance(lo, hi, r.lo, r.hi);
                if (d > h * kBandVoxels) continue;
                candidates_.push_back(int(i));
                reached = reached || d <= h * kReachVoxels;
            }
            bool ground = false;
            for (const GroundRecord& g : grounds_) {
                if (box_distance(lo, hi, g.lo, g.hi) > h * kReachVoxels || !g.g.sampler) continue;
                float low = 1e30f, high = -1e30f;
                for (int sz = 0; sz <= 4; ++sz)
                    for (int sx = 0; sx <= 4; ++sx) {
                        TerrainSample s;
                        if (!g.g.sampler->sample(float(lo.x + size * sx / 4 - origin_.x),
                                                 float(lo.z + size * sz / 4 - origin_.z), s))
                            continue;
                        low = std::min(low, s.height);
                        high = std::max(high, s.height);
                    }
                const float y0 = float(lo.y - origin_.y), y1 = float(hi.y - origin_.y);
                if (high >= low && y1 >= low - 2.0f * h && y0 <= high + 2.0f * h) ground = true;
            }
            const std::int32_t had = table_[std::size_t(entry)];
            if (!reached && !ground) {
                candidates_.resize(first);
                release(level, entry);
                continue;
            }
            int slot = had;
            if (slot < 0) {
                if (!freePages_.empty()) {
                    slot = freePages_.back();
                    freePages_.pop_back();
                } else if (pages_.size() < std::size_t(kMaxPages)) {
                    slot = int(pages_.size());
                    pages_.emplace_back();
                    pool_.resize(pages_.size() * kPageWords, 0);
                } else {
                    candidates_.resize(first);
                    ++dropped_;
                    continue;
                }
                Page& p = pages_[std::size_t(slot)];
                p = Page{true, level, x, y, z, 0, 0};
                table_[std::size_t(entry)] = slot;
                tableChanged_ = true;
            }
            jobsList.push_back({slot, entry, level, std::uint32_t(first), std::uint32_t(candidates_.size() - first),
                                had < 0, ground, 0.0f});
        }
    }
    if (jobsList.empty()) return;

    const auto fill = [&](std::size_t index) {
        Job& job = jobsList[index];
        const Page& p = pages_[std::size_t(job.slot)];
        const double size = page_size(job.level);
        const float h = voxel_of(job.level);
        const Vec3 lo{float(double(p.x) * size - origin_.x), float(double(p.y) * size - origin_.y),
                      float(double(p.z) * size - origin_.z)};
        std::uint32_t* values = &pool_[std::size_t(job.slot) * kPageWords + kHeaderWords];
        float distance[kPageValues];
        std::uint32_t id[kPageValues];
        std::fill(distance, distance + kPageValues, h * kRangeVoxels);
        std::fill(id, id + kPageValues, kNoId);
        for (std::uint32_t c = 0; c < job.count; ++c) {
            const Record& r = records_[std::size_t(candidates_[job.first + c])];
            const Vec3 blo{float(r.lo.x - origin_.x), float(r.lo.y - origin_.y), float(r.lo.z - origin_.z)},
                bhi{float(r.hi.x - origin_.x), float(r.hi.y - origin_.y), float(r.hi.z - origin_.z)};
            for (int i = 0; i < kPageValues; ++i) {
                const Vec3 at = lo + Vec3{float(i % kPageSamples), float(i / kPageSamples % kPageSamples),
                                          float(i / (kPageSamples * kPageSamples))} *
                                         h;
                // The box is a lower bound of the distance: a mesh farther than what is known is not asked.
                const Vec3 gap = at - fa::max(blo, fa::min(at, bhi));
                if (dot(gap, gap) > 0.0f && length(gap) >= distance[i]) continue;
                const float d = instance_distance(r, at);
                if (d < distance[i]) {
                    distance[i] = d;
                    id[i] = std::uint32_t(candidates_[job.first + c]);
                }
            }
        }
        if (job.ground)
            for (const GroundRecord& g : grounds_) {
                if (!g.g.sampler) continue;
                for (int sz = 0; sz < kPageSamples; ++sz)
                    for (int sx = 0; sx < kPageSamples; ++sx) {
                        TerrainSample s;
                        if (!g.g.sampler->sample(lo.x + float(sx) * h, lo.z + float(sz) * h, s)) continue;
                        for (int sy = 0; sy < kPageSamples; ++sy) {
                            const int i = (sz * kPageSamples + sy) * kPageSamples + sx;
                            const float d = (lo.y + float(sy) * h - s.height) * s.normal.y;
                            if (d < distance[i]) {
                                distance[i] = d;
                                id[i] = kTerrainId;
                            }
                        }
                    }
            }
        float nearest = kRangeVoxels;
        for (int i = 0; i < kPageValues; ++i) {
            values[i] = encode_distance(distance[i] / h, id[i]);
            nearest = std::min(nearest, std::fabs(distance[i] / h));
        }
        job.nearest = nearest;
    };
    const auto run = jobs::parallel_for("softrays.compose", jobsList.size(), 1, [&](const jobs::Chunk& chunk) {
        for (std::size_t i = chunk.begin; i < chunk.end; ++i) fill(i);
    });
    if (!run)
        for (std::size_t i = 0; i < jobsList.size(); ++i) fill(i);

    for (const Job& job : jobsList) {
        // No corner within two voxels of a surface: none crosses the page, and it gives its slot back.
        if (job.nearest > 2.0f) {
            release(job.level, job.entry);
            continue;
        }
        Page& p = pages_[std::size_t(job.slot)];
        p.todo = kCacheUpdates;
        p.age = std::min(p.age, 1);
        const double size = page_size(job.level), reachNear = double(voxel_of(job.level)) * kNearVoxels;
        const DVec3 lo{double(p.x) * size, double(p.y) * size, double(p.z) * size}, hi = lo + DVec3{size, size, size};
        near_.clear();
        bool complete = !job.ground;
        for (std::uint32_t c = 0; c < job.count; ++c) {
            const Record& r = records_[std::size_t(candidates_[job.first + c])];
            if (double(box_distance(lo, hi, r.lo, r.hi)) > reachNear) continue;
            if (near_.size() == std::size_t(kPageList) || (r.field && r.fieldOffset == kNoField)) {
                complete = false;
                continue;
            }
            near_.push_back(candidates_[job.first + c]);
        }
        write_header(job.slot, near_, complete);
        rewritten_.push_back(job.slot);
        if (job.isNew) fresh_.push_back(job.slot);
        ++updated_;
    }
}

void ClipWorld::write_header(int slot, std::span<const int> list, bool complete) {
    std::uint32_t* header = &pool_[std::size_t(slot) * kPageWords];
    std::fill(header, header + kHeaderWords, 0u);
    header[0] = std::uint32_t(list.size()) | (complete ? 0x80000000u : 0u);
    for (std::size_t i = 0; i < list.size(); ++i) header[1 + i] = std::uint32_t(list[i]);
    page_lights(pages_[std::size_t(slot)], header);
}

std::span<const CacheEntry> ClipWorld::light_pages(int maxPages) {
    constexpr int kBuckets = (kCacheUpdates + 1) * kLevels;
    const auto bucket = [](const Page& p) { return std::min(p.age, kCacheUpdates) * kLevels + p.level; };
    int start[kBuckets + 1] = {};
    int waiting = 0;
    for (const Page& p : pages_)
        if (p.used && p.todo > 0) {
            ++start[bucket(p) + 1];
            ++waiting;
        }
    lightList_.clear();
    unsettled_ = waiting;
    if (waiting == 0 || maxPages <= 0) return {};
    for (int i = 0; i < kBuckets; ++i) start[i + 1] += start[i];
    const int taken = std::min(waiting, maxPages);
    lightList_.resize(std::size_t(taken));
    for (std::size_t slot = 0; slot < pages_.size(); ++slot) {
        const Page& p = pages_[slot];
        if (!p.used || p.todo <= 0) continue;
        const int at = start[bucket(p)]++;
        if (at >= taken) continue;
        const double size = page_size(p.level);
        lightList_[std::size_t(at)] = CacheEntry{{float(double(p.x) * size - origin_.x),
                                                  float(double(p.y) * size - origin_.y),
                                                  float(double(p.z) * size - origin_.z)},
                                                 voxel_of(p.level),
                                                 std::uint32_t(slot),
                                                 std::uint32_t(p.age),
                                                 std::uint32_t(p.level),
                                                 0};
    }
    for (const CacheEntry& e : lightList_) {
        Page& p = pages_[e.slot];
        ++p.age;
        --p.todo;
        if (p.todo == 0) --unsettled_;
    }
    return lightList_;
}

bool ClipWorld::sample(Vec3 p, float& distance, int& level) const {
    for (level = 0; level < kLevels; ++level) {
        if (!windowSet_[level]) continue;
        const float size = float(page_size(level));
        const Vec3 rel = (p - windowMin_[level]) * (1.0f / size);
        if (rel.x < 0 || rel.y < 0 || rel.z < 0 || rel.x >= kGrid || rel.y >= kGrid || rel.z >= kGrid) continue;
        const int cx = int(rel.x), cy = int(rel.y), cz = int(rel.z);
        const std::int32_t slot = table_[std::size_t(
            entry_of(level, windowBase_[level][0] + cx, windowBase_[level][1] + cy, windowBase_[level][2] + cz))];
        if (slot < 0) return false;
        const std::uint32_t* values = page_words(slot) + kHeaderWords;
        const float fx = (rel.x - float(cx)) * kPageCells, fy = (rel.y - float(cy)) * kPageCells,
                    fz = (rel.z - float(cz)) * kPageCells;
        const int x = std::min(int(fx), kPageCells - 1), y = std::min(int(fy), kPageCells - 1),
                  z = std::min(int(fz), kPageCells - 1);
        const float u = fx - float(x), v = fy - float(y), w = fz - float(z);
        float total = 0.0f;
        for (int c = 0; c < 8; ++c) {
            const int i = ((z + (c >> 2)) * kPageSamples + y + ((c >> 1) & 1)) * kPageSamples + x + (c & 1);
            total += decode_distance(values[i]) * (c & 1 ? u : 1.0f - u) * (c & 2 ? v : 1.0f - v) *
                     (c & 4 ? w : 1.0f - w);
        }
        distance = total * voxel_of(level);
        return true;
    }
    level = -1;
    return false;
}

bool ClipWorld::trace(Vec3 from, Vec3 dir, float tmax, float& t) const {
    t = 0.0f;
    for (int i = 0; i < kTraceSteps; ++i) {
        if (t > tmax) return false;
        const Vec3 p = from + dir * t;
        float d = 0.0f;
        int level = 0;
        if (!sample(p, d, level)) {
            if (level < 0) return false;  // beyond the last window
            // An empty page holds no surface: on to where the ray leaves it.
            const float size = float(page_size(level));
            const Vec3 rel = (p - windowMin_[level]) * (1.0f / size);
            float exit = 1e30f;
            const float o[3] = {rel.x, rel.y, rel.z}, v[3] = {dir.x, dir.y, dir.z};
            for (int a = 0; a < 3; ++a) {
                if (std::fabs(v[a]) < 1e-6f) continue;
                const float edge = v[a] > 0 ? std::floor(o[a]) + 1.0f : std::floor(o[a]);
                exit = std::min(exit, (edge - o[a]) * size / v[a]);
            }
            t += std::max(exit, 0.0f) + 0.05f * voxel_of(level);
            continue;
        }
        const float h = voxel_of(level);
        // A ray that leaves a surface starts near it: the threshold grows with the distance marched.
        if (d <= std::min(h, 0.1f * h + 0.15f * t)) return true;
        t += std::max(d - kError * h, kMinStep * h);
    }
    return true;  // out of steps: taken as a hit, so light never passes what the march could not cross
}

Counts ClipWorld::counts() const {
    Counts c;
    c.instances = int(records_.size() - freeRecords_.size());
    c.pages = int(pages_.size() - freePages_.size());
    c.updated = updated_;
    c.pending = dirtyCount_;
    c.dropped = dropped_;
    c.unsettled = unsettled_;
    c.instancesLost = lost_;
    return c;
}

std::size_t ClipWorld::bytes() const {
    return pool_.capacity() * 4 + instanceWords_.capacity() * 4 + records_.capacity() * sizeof(Record) +
           table_.capacity() * 4 + dirty_.capacity() + pages_.capacity() * sizeof(Page) +
           candidates_.capacity() * sizeof(int);
}

}  // namespace fa::render::soft
