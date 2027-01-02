#include "soft_world.h"

#include <algorithm>
#include <cmath>
#include <cstring>

#include "fa/core/features.h"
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

bool same_light(const Light& a, const Light& b) {
    return a.id == b.id && a.type == b.type && a.range == b.range && same(a.position, b.position, 1e-4f) &&
           same(a.color, b.color, 1e-4f) && same(a.direction, b.direction, 1e-4f) && a.cosOuter == b.cosOuter &&
           a.cosInner == b.cosInner;
}

// Whether the ray from `from` along `dir` (unit) meets the box before `reach`.
bool ray_meets(const DVec3& from, Vec3 dir, double reach, const DVec3& lo, const DVec3& hi) {
    const double o[3] = {from.x, from.y, from.z}, d[3] = {dir.x, dir.y, dir.z}, a[3] = {lo.x, lo.y, lo.z},
                 b[3] = {hi.x, hi.y, hi.z};
    double near0 = 0.0, far0 = reach;
    for (int i = 0; i < 3; ++i) {
        if (std::fabs(d[i]) < 1e-6) {
            if (o[i] < a[i] || o[i] > b[i]) return false;
            continue;
        }
        const double t0 = (a[i] - o[i]) / d[i], t1 = (b[i] - o[i]) / d[i];
        near0 = std::max(near0, std::min(t0, t1));
        far0 = std::min(far0, std::max(t0, t1));
    }
    return near0 <= far0;
}

}  // namespace

ClipWorld::ClipWorld(int maxPages) : maxPages_(std::clamp(maxPages, 1, kMaxPages)) {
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
    dirtyAt_.assign(kTableEntries, 0);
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
    dirtyCount_ = waiting_ = 0;
    boxes_.clear();
    spheres_.clear();
    relightAll_ = false;
    for (bool& set : windowSet_) set = false;
    pool_.clear();
    pages_.clear();
    freePages_.clear();
    rewritten_.clear();
    headers_.clear();
    fresh_.clear();
    lightList_.clear();
    tableChanged_ = instancesChanged_ = lightsChanged_ = surfacesChanged_ = true;
    unsettled_ = 0;
}

void ClipWorld::begin(const DVec3& origin, Vec3 eye) {
    ++frame_;
    origin_ = origin;
    eye_ = origin + DVec3{double(eye.x), double(eye.y), double(eye.z)};
    rewritten_.clear();
    headers_.clear();
    fresh_.clear();
    tableChanged_ = instancesChanged_ = lightsChanged_ = surfacesChanged_ = bigChange_ = relinked_ = moved_ = false;
    jumps_.clear();
    updated_ = lost_ = 0;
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
                    --(dirty_[std::size_t(entry)] == 1 ? dirtyCount_ : waiting_);
                    dirty_[std::size_t(entry)] = 0;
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
                    dirtyAt_[std::size_t(entry)] = std::uint32_t(frame_);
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
                    if (dirty_[std::size_t(entry)] == 1) continue;
                    if (dirty_[std::size_t(entry)] == 2) --waiting_;
                    dirty_[std::size_t(entry)] = 1;
                    dirtyAt_[std::size_t(entry)] = std::uint32_t(frame_);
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
    // A box is traced as it is (centre, half size, the scale of its axes); a field has its own shape.
    const float tail[15] = {centre.x,   centre.y,      centre.z,      half.x,        half.y,
                            half.z,     r.axisScale.x, r.axisScale.y, r.axisScale.z, r.albedo.x,
                            r.albedo.y, r.albedo.z,    r.emissive.x,  r.emissive.y,  r.emissive.z};
    for (int i = 0; i < 15; ++i) w[14 + i] = float_bits(tail[i]);
    w[29] = !r.field ? kInstanceBox : r.fieldOffset == kNoField ? kInstanceAway : kInstanceField;
    w[30] = float_bits(float(r.light + 1));
    w[31] = 0;
    instancesChanged_ = true;
}

bool ClipWorld::add(const Source& s) {
    if (!feature_on(player_features(), Feature::Lighting3D)) return false;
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
    const float reach =
        std::fabs(lo.x) + std::fabs(lo.y) + std::fabs(lo.z) + std::fabs(hi.x) + std::fabs(hi.y) + std::fabs(hi.z);
    if (!std::isfinite(reach) || reach > 1e9f) return false;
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
            return false;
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
    const bool repainted =
        !added && (!same(r.albedo, s.albedo, 1e-4f) || !same(r.emissive, s.emissive, 1e-4f) || r.sampled != s.sampled);
    const bool shifted = !shaped && !same(r.model.transform_point(Vec3{0, 0, 0}), t, 1e-4f);
    r.field = s.field;
    if (!shaped && !repainted && !shifted) return true;
    moved_ = moved_ || shaped || shifted;
    // What it sent by itself before and after, where no light of the grid stands for it.
    const float had = added || r.sampled ? 0.0f : power_of(r, r.emissive);
    if (shaped && !added) {
        dirty_box(r.lo, r.hi);
        changed(r.lo, r.hi);
    }
    r.used = true;
    r.id = s.id;
    r.shape = s.shape;
    r.albedo = s.albedo;
    r.emissive = s.emissive;
    r.sampled = s.sampled;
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
    if (added || repainted) {
        const float has = r.sampled ? 0.0f : power_of(r, r.emissive);
        if (has != had) jumps_.emplace_back(had, has);
    }
    if (shaped || repainted) changed(r.lo, r.hi);
    surfacesChanged_ = surfacesChanged_ || added || repainted;
    write_instance(index);
    return true;
}

void ClipWorld::add_ground(const Ground& g, Vec3 albedo) {
    groundAlbedo_ = albedo;
    GroundRecord* found = nullptr;
    for (GroundRecord& r : grounds_)
        if (r.g.id == g.id) found = &r;
    const DVec3 lo = origin_ + DVec3{double(g.bmin.x), double(g.bmin.y), double(g.bmin.z)},
                hi = origin_ + DVec3{double(g.bmax.x), double(g.bmax.y), double(g.bmax.z)};
    bool moved = !found;
    if (found)
        moved = found->g.version != g.version || std::fabs(found->lo.x - lo.x) > 0.01 ||
                std::fabs(found->lo.y - lo.y) > 0.01 || std::fabs(found->lo.z - lo.z) > 0.01 ||
                std::fabs(found->hi.x - hi.x) > 0.01 || std::fabs(found->hi.y - hi.y) > 0.01 ||
                std::fabs(found->hi.z - hi.z) > 0.01;
    if (!found) found = &grounds_.emplace_back();
    found->seen = frame_;
    found->g = g;  // the sampler is this frame's
    if (!moved) return;
    if (found->hi.x > found->lo.x) {
        dirty_box(found->lo, found->hi);
        changed(found->lo, found->hi);
    }
    found->lo = lo;
    found->hi = hi;
    dirty_box(lo, hi);
    changed(lo, hi);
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
    for (int k = 0; k < 4; ++k) header[10 + k] = std::uint32_t(ids[2 * k]) | (std::uint32_t(ids[2 * k + 1]) << 16);
}

// The lights of this frame: all of them up to kMaxLights, else those whose range looks largest from the camera (one that
// is already in keeps its place against a slightly better one, so two equal lights do not swap every frame).
void ClipWorld::choose_lights(std::span<const Light> lights) {
    chosen_.clear();
    if (lights.size() <= std::size_t(kMaxLights)) {
        chosen_.assign(lights.begin(), lights.end());
    } else {
        const Vec3 eye{float(eye_.x - origin_.x), float(eye_.y - origin_.y), float(eye_.z - origin_.z)};
        scores_.clear();
        for (std::size_t i = 0; i < lights.size(); ++i) {
            const Light& l = lights[i];
            const Vec3 to = l.position - eye;
            float score =
                (l.color.x + l.color.y + l.color.z) * std::min(1.0f, l.range * l.range / (dot(to, to) + 1e-4f));
            for (const Light& had : lights_)
                if (had.id == l.id) {
                    score *= 1.25f;
                    break;
                }
            if (!std::isfinite(score)) score = 0.0f;
            scores_.emplace_back(-score, int(i));
        }
        std::partial_sort(scores_.begin(), scores_.begin() + kMaxLights, scores_.end(),
                          [&](const std::pair<float, int>& a, const std::pair<float, int>& b) {
                              if (a.first != b.first) return a.first < b.first;
                              return lights[std::size_t(a.second)].id < lights[std::size_t(b.second)].id;
                          });
        for (int k = 0; k < kMaxLights; ++k) chosen_.push_back(lights[std::size_t(scores_[std::size_t(k)].second)]);
    }
    std::sort(chosen_.begin(), chosen_.end(), [](const Light& a, const Light& b) { return a.id < b.id; });
}

void ClipWorld::set_lights(std::span<const Light> lights, Vec3 sunDirection, Vec3 sunColor) {
    choose_lights(lights);
    const bool sunSame = same(sunDirection, sunDirection_, 1e-4f) && same(sunColor, sunColor_, 1e-4f);
    const bool same_list =
        chosen_.size() == lights_.size() && std::equal(chosen_.begin(), chosen_.end(), lights_.begin(), same_light);
    // Where the camera is: what all of it is worth, before and after, and whether something jumped.
    const float sunBefore = sunColor_.x + sunColor_.y + sunColor_.z, sunAfter = sunColor.x + sunColor.y + sunColor.z;
    float before = sunBefore, after = sunAfter;
    for (const Light& l : lights_) before += power_at(l);
    for (const Light& l : chosen_) after += power_at(l);
    lightPower_ = after;
    if (sunSame && same_list) return;
    const float total = std::max(before, after) + surfacePower_;
    judge(sunBefore, sunAfter, total);
    if (sunAfter > kBigShare * total && sunBefore > 0.0f && dot(sunDirection, sunDirection_) < 0.9f) bigChange_ = true;
    sunDirection_ = sunDirection;
    sunColor_ = sunColor;
    lightsChanged_ = true;
    if (!sunSame) relightAll_ = true;  // the sun reaches everything
    if (same_list) return;
    // What a light that changed, came or went reached and reaches. Both lists are in the order of the ids.
    std::size_t a = 0, b = 0;
    while (a < lights_.size() || b < chosen_.size()) {
        if (b >= chosen_.size() || (a < lights_.size() && lights_[a].id < chosen_[b].id)) {
            judge(power_at(lights_[a]), 0.0f, total);
            moved_ = true;
            changed_light(lights_[a++]);
            farNow_ = true;
        } else if (a >= lights_.size() || chosen_[b].id < lights_[a].id) {
            judge(0.0f, power_at(chosen_[b]), total);
            moved_ = true;
            changed_light(chosen_[b++]);
            farNow_ = true;
        } else {
            if (!same_light(lights_[a], chosen_[b])) {
                judge(power_at(lights_[a]), power_at(chosen_[b]), total);
                moved_ = moved_ || !same(lights_[a].position, chosen_[b].position, 1e-4f) ||
                         !same(lights_[a].direction, chosen_[b].direction, 1e-4f);
                changed_light(lights_[a]);
                changed_light(chosen_[b]);
            }
            ++a;
            ++b;
        }
    }
    lights_.assign(chosen_.begin(), chosen_.end());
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

void ClipWorld::set_sky(std::uint64_t key, bool big) {
    if (key == skyKey_) return;
    skyKey_ = key;
    relightAll_ = true;
    bigChange_ = bigChange_ || big;
}

void ClipWorld::start_over(Page& p, bool big) const {
    if (!follow_ || big) {
        p.age = std::min(p.age, 1);  // the next update takes half or more: what is there may be out of date
        p.follow = false;
    } else if (p.relit != frame_) {
        // Not a page that is still filling in: while a world loads it takes the newest.
        p.follow =
            p.updates >= std::uint32_t(kCacheUpdates) && p.relit != 0 && frame_ - p.relit <= std::uint64_t(kFollowGap);
        p.age = std::min(p.age, p.follow ? kFollowAge : 1);
    }
    p.relit = frame_;
}

// What a light of this colour and range is worth where the camera is (as choose_lights ranks them).
float ClipWorld::power_at(const Light& l) const {
    const DVec3 to = origin_ + DVec3{double(l.position.x), double(l.position.y), double(l.position.z)} - eye_;
    const float d2 = float(to.x * to.x + to.y * to.y + to.z * to.z);
    const float power = (l.color.x + l.color.y + l.color.z) * std::min(1.0f, l.range * l.range / (d2 + 1e-4f));
    return std::isfinite(power) ? std::max(power, 0.0f) : 0.0f;
}

// The same for a mesh that glows by itself: a ball of its box's area, as far as sample_emitter would take it.
float ClipWorld::power_of(const Record& r, Vec3 emissive) const {
    const float brightest = std::max({emissive.x, emissive.y, emissive.z});
    if (!(brightest > 0.0f)) return 0.0f;
    const float x = float(r.hi.x - r.lo.x), y = float(r.hi.y - r.lo.y), z = float(r.hi.z - r.lo.z);
    const float radius2 = 2.0f * (x * y + y * z + z * x) / (4.0f * 3.14159265f);
    const float d = box_distance(eye_, eye_, r.lo, r.hi);
    const float range2 = std::min(brightest * radius2 / 0.01f, 400.0f);
    const float power = (emissive.x + emissive.y + emissive.z) * radius2 * std::min(1.0f, range2 / (d * d + 1e-4f));
    return std::isfinite(power) ? std::max(power, 0.0f) : 0.0f;
}

void ClipWorld::judge(float before, float after, float total) {
    const float most = std::max(before, after), least = std::min(before, after);
    if (most > 3.0f * least && most - least > kBigShare * total) bigChange_ = true;
}

void ClipWorld::judge_surfaces() {
    float now = 0.0f;
    for (const Record& r : records_)
        if (r.used && !r.sampled) now += power_of(r, r.emissive);
    const float total = lightPower_ + std::max(now, surfacePower_);
    for (const auto& [before, after] : jumps_) judge(before, after, total);
    jumps_.clear();
    surfacePower_ = now;
}

// Each glowing mesh that is a light of the grid names its place in the list, so that a bounce ray takes from what it
// brings back only what that cell really had from that light (softrays.glsl).
void ClipWorld::link_emitters() {
    for (std::size_t i = 0; i < records_.size(); ++i) {
        Record& r = records_[i];
        if (!r.used) continue;
        int light = -1;
        if (r.sampled) {
            const std::uint64_t id = r.id | kEmitterId;
            const auto it = std::lower_bound(lights_.begin(), lights_.end(), id,
                                             [](const Light& l, std::uint64_t v) { return l.id < v; });
            if (it != lights_.end() && it->id == id) light = int(it - lights_.begin());
        }
        if (light == r.light) continue;
        r.light = light;
        instanceWords_[i * kInstanceWords + 30] = float_bits(float(light + 1));
        relinked_ = true;
    }
}

void ClipWorld::changed_light(const Light& l) {
    if (spheres_.size() >= std::size_t(2 * kMaxLights)) {
        relightAll_ = true;
        return;
    }
    spheres_.emplace_back(origin_ + DVec3{double(l.position.x), double(l.position.y), double(l.position.z)}, l.range);
}

void ClipWorld::changed(const DVec3& lo, const DVec3& hi) {
    if (boxes_.size() < std::size_t(kChangedBoxes)) {
        boxes_.emplace_back(lo, hi);
        return;
    }
    // Too many to keep apart: into the one whose centre is nearest.
    std::size_t best = 0;
    double least = 1e300;
    for (std::size_t i = 0; i < boxes_.size(); ++i) {
        const DVec3 &a = boxes_[i].first, &b = boxes_[i].second;
        const double dx = a.x + b.x - lo.x - hi.x, dy = a.y + b.y - lo.y - hi.y, dz = a.z + b.z - lo.z - hi.z;
        const double d = dx * dx + dy * dy + dz * dz;
        if (d < least) {
            least = d;
            best = i;
        }
    }
    DVec3 &a = boxes_[best].first, &b = boxes_[best].second;
    a = DVec3{std::min(a.x, lo.x), std::min(a.y, lo.y), std::min(a.z, lo.z)};
    b = DVec3{std::max(b.x, hi.x), std::max(b.y, hi.y), std::max(b.z, hi.z)};
}

// Lights again the pages a change can reach: those near a changed box (light bounces), those a light reaches that the box
// is in (it may shadow it), those in the sun's shadow of the box, and those a changed light reached or reaches. The rest see
// the change only by the light that bounces off those, from any distance: they are lit again at once when a light came or
// went, else when nothing has changed for a while, or now and then where something never stops moving.
void ClipWorld::relight() {
    if (!relightAll_ && boxes_.empty() && spheres_.empty()) {
        if (farStale_ && (++quiet_ >= kQuietFrames || ++farWait_ >= kFarFrames)) light_far();
        return;
    }
    if (relightAll_) {
        farWait_ = 0;
        farStale_ = false;
    }
    quiet_ = 0;
    if (!relightAll_) {
        bool in[kMaxLights] = {};
        for (const auto& [lo, hi] : boxes_)
            for (std::size_t i = 0; i < lights_.size(); ++i) {
                const Vec3& at = lights_[i].position;
                const DVec3 p = origin_ + DVec3{double(at.x), double(at.y), double(at.z)};
                if (!in[i] && box_distance(p, p, lo, hi) < lights_[i].range) {
                    in[i] = true;
                    spheres_.emplace_back(p, lights_[i].range);
                }
            }
    }
    const bool sun = sunColor_.x + sunColor_.y + sunColor_.z > 0.0f;
    for (Page& p : pages_) {
        if (!p.used) continue;
        bool reached = relightAll_;
        const double size = page_size(p.level), half = size * 0.5;
        const DVec3 lo{double(p.x) * size, double(p.y) * size, double(p.z) * size}, hi = lo + DVec3{size, size, size};
        for (std::size_t i = 0; i < boxes_.size() && !reached; ++i) {
            const DVec3 &blo = boxes_[i].first, &bhi = boxes_[i].second;
            const double largest = std::max({bhi.x - blo.x, bhi.y - blo.y, bhi.z - blo.z});
            reached = double(box_distance(lo, hi, blo, bhi)) <= std::clamp(3.0 * largest, 8.0, 48.0);
            if (!reached && sun) {
                const DVec3 grow{half, half, half};
                reached = ray_meets(lo + grow, sunDirection_, double(kSunReach),
                                    DVec3{blo.x - half, blo.y - half, blo.z - half}, bhi + grow);
            }
        }
        for (std::size_t i = 0; i < spheres_.size() && !reached; ++i)
            reached = box_distance(spheres_[i].first, spheres_[i].first, lo, hi) < spheres_[i].second;
        if (!reached) {
            farStale_ = farStale_ || p.todo < kCacheUpdates;  // a page not lit yet will see the change anyway
            continue;
        }
        p.todo = kCacheUpdates;
        start_over(p, bigChange_);
    }
    boxes_.clear();
    spheres_.clear();
    relightAll_ = false;
    if (farStale_ && (farNow_ || ++farWait_ >= kFarFrames)) light_far();
    farNow_ = false;
}

void ClipWorld::light_far() {
    farStale_ = false;
    quiet_ = farWait_ = 0;
    for (Page& p : pages_) {
        if (!p.used || p.todo > 0) continue;
        p.todo = kCacheUpdates;
        start_over(p, farBig_);
    }
    farBig_ = false;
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
    if (!feature_on(player_features(), Feature::Lighting3D)) return;
    // What was not added again is gone.
    for (std::size_t i = 0; i < records_.size(); ++i) {
        Record& r = records_[i];
        if (!r.used || r.seen == frame_) continue;
        dirty_box(r.lo, r.hi);
        changed(r.lo, r.hi);
        moved_ = true;
        if (!r.sampled) jumps_.emplace_back(power_of(r, r.emissive), 0.0f);
        byId_.erase(r.id);
        r = Record{};
        freeRecords_.push_back(std::uint32_t(i));
        // Pages composed with it still name its row until they are composed again: nothing is read through it.
        std::uint32_t* w = &instanceWords_[i * kInstanceWords];
        w[12] = kNoField;
        w[29] = kInstanceAway;
        instancesChanged_ = surfacesChanged_ = true;
    }
    for (std::size_t i = 0; i < grounds_.size();) {
        if (grounds_[i].seen == frame_) {
            ++i;
            continue;
        }
        dirty_box(grounds_[i].lo, grounds_[i].hi);
        changed(grounds_[i].lo, grounds_[i].hi);
        grounds_.erase(grounds_.begin() + std::ptrdiff_t(i));
    }
    judge_surfaces();
    link_emitters();
    farBig_ = farBig_ || bigChange_;
    relight();  // a wall that moved lights pages that did not
    retry_waiting();
    if (dirtyCount_ == 0) return;

    struct Job {
        int slot, entry, level;
        std::uint32_t first, count;  // its candidates
        bool isNew, ground;
        float nearest;  // the smallest |value|, in voxels
    };
    std::vector<Job> jobsList;
    jobsList.reserve(std::size_t(std::clamp(maxPages, 0, kTableEntries)));
    candidates_.clear();
    // What each level has to compose: the longest waiting first, then the nearest the middle of its window.
    for (int level = 0; level < kLevels; ++level) {
        auto& list = levelOrder_[level];
        list.clear();
        for (std::size_t k = 0; k < order_.size(); ++k) {
            const int offset = order_[k];
            const std::int64_t x = windowPage_[level][0] + offset % kGrid,
                               y = windowPage_[level][1] + offset / kGrid % kGrid,
                               z = windowPage_[level][2] + offset / (kGrid * kGrid);
            const std::size_t entry = std::size_t(entry_of(level, x, y, z));
            if (dirty_[entry] == 1)
                list.emplace_back((std::uint64_t(dirtyAt_[entry]) << 32) | std::uint64_t(k), offset);
        }
        std::sort(list.begin(), list.end());
    }
    // A share of the frame's pages for every level, so things that never stop moving near the camera do not starve the
    // coarse ones; what a level does not use goes to the others.
    std::size_t next[kLevels] = {};
    const int share = std::max(maxPages / kLevels, 1);
    for (int turn = 0; turn < 2; ++turn)
        for (int level = 0; level < kLevels; ++level) {
            const double size = page_size(level);
            const float h = voxel_of(level);
            const std::size_t before = jobsList.size();
            while (next[level] < levelOrder_[level].size() && int(jobsList.size()) < maxPages &&
                   (turn > 0 || int(jobsList.size() - before) < share)) {
                const int offset = levelOrder_[level][next[level]++].second;
                const std::int64_t x = windowPage_[level][0] + offset % kGrid,
                                   y = windowPage_[level][1] + offset / kGrid % kGrid,
                                   z = windowPage_[level][2] + offset / (kGrid * kGrid);
                const int entry = entry_of(level, x, y, z);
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
                    } else if (pages_.size() < std::size_t(maxPages_)) {
                        slot = int(pages_.size());
                        pages_.emplace_back();
                        pool_.resize(pages_.size() * kPageWords, 0);
                    } else {
                        candidates_.resize(first);
                        dirty_[std::size_t(entry)] = 2;  // kept for when there is room
                        ++waiting_;
                        continue;
                    }
                    Page& p = pages_[std::size_t(slot)];
                    p = Page{true, level, x, y, z, 0, 0, 0};
                    table_[std::size_t(entry)] = slot;
                    tableChanged_ = true;
                }
                jobsList.push_back({slot, entry, level, std::uint32_t(first), std::uint32_t(candidates_.size() - first),
                                    had < 0, ground, 0.0f});
            }
        }
    if (jobsList.empty()) {
        retry_waiting();  // the empty ones above may have given slots back
        return;
    }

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
        start_over(p, bigChange_);
        // The march samples the meshes' own fields next to this page's surfaces only when every mesh composed into it has
        // its field (the corners it reads can name any of them).
        bool complete = !job.ground;
        for (std::uint32_t c = 0; c < job.count && complete; ++c) {
            const Record& r = records_[std::size_t(candidates_[job.first + c])];
            complete = !r.field || r.fieldOffset != kNoField;
        }
        write_header(job.slot, complete);
        rewritten_.push_back(job.slot);
        if (job.isNew) fresh_.push_back(job.slot);
        ++updated_;
    }
    retry_waiting();  // what gave its slot back here makes room for those waiting: they count as pending again
}

void ClipWorld::write_header(int slot, bool complete) {
    std::uint32_t* header = &pool_[std::size_t(slot) * kPageWords];
    std::fill(header, header + kHeaderWords, 0u);
    header[0] = complete ? 0x80000000u : 0u;
    page_lights(pages_[std::size_t(slot)], header);
}

void ClipWorld::retry_waiting() {
    int room = int(freePages_.size()) + maxPages_ - int(pages_.size());
    for (int level = 0; level < kLevels && waiting_ > 0 && room > 0; ++level)
        for (const std::uint16_t offset : order_) {
            if (waiting_ == 0 || room <= 0) break;
            const std::size_t entry = std::size_t(entry_of(level, windowPage_[level][0] + offset % kGrid,
                                                           windowPage_[level][1] + offset / kGrid % kGrid,
                                                           windowPage_[level][2] + offset / (kGrid * kGrid)));
            if (dirty_[entry] != 2) continue;
            dirty_[entry] = 1;
            dirtyAt_[entry] = std::uint32_t(frame_);
            ++dirtyCount_;
            --waiting_;
            --room;
        }
}

std::span<const CacheEntry> ClipWorld::light_pages(int maxPages) {
    // Never lit first, then the longest without an update (so a world that keeps changing lights every page in turn); a
    // page far from the camera counts as lit more recently, two turns per doubling of its distance.
    litOrder_.clear();
    for (std::size_t slot = 0; slot < pages_.size(); ++slot) {
        const Page& p = pages_[slot];
        if (!p.used || p.todo <= 0) continue;
        const double size = page_size(p.level);
        const DVec3 lo{double(p.x) * size, double(p.y) * size, double(p.z) * size}, hi = lo + DVec3{size, size, size};
        const float d = box_distance(eye_, eye_, lo, hi);
        const std::uint64_t band = std::uint64_t(std::clamp(std::log2(1.0f + d / 4.0f), 0.0f, 7.0f));
        const std::uint64_t turn = p.lit == 0 ? band : 16 + p.lit + 2 * band;
        const std::uint64_t distance = std::uint64_t(std::min(d * 16.0f, 16777215.0f));
        litOrder_.emplace_back((turn << 24) | distance, int(slot));
    }
    lightList_.clear();
    unsettled_ = int(litOrder_.size()) + (farStale_ ? 1 : 0);  // the far ones are still to come
    if (litOrder_.empty() || maxPages <= 0) return {};
    const std::size_t taken = std::min(litOrder_.size(), std::size_t(maxPages));
    std::partial_sort(litOrder_.begin(), litOrder_.begin() + std::ptrdiff_t(taken), litOrder_.end());
    ++litClock_;
    for (std::size_t i = 0; i < taken; ++i) {
        const int slot = litOrder_[i].second;
        Page& p = pages_[std::size_t(slot)];
        const double size = page_size(p.level);
        lightList_.push_back(
            CacheEntry{{float(double(p.x) * size - origin_.x), float(double(p.y) * size - origin_.y),
                        float(double(p.z) * size - origin_.z)},
                       voxel_of(p.level),
                       std::uint32_t(slot),
                       std::uint32_t(p.age),
                       std::uint32_t(p.level),
                       // What picks the rays, and bit 31: lit again for a small change.
                       follow_ ? (p.updates & 0xffffu) |
                                     (p.follow && frame_ - p.relit <= std::uint64_t(kFollowGap) ? 0x80000000u : 0u)
                               : std::uint32_t(p.age)});
        p.lit = litClock_;
        ++p.updates;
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
            total +=
                decode_distance(values[i]) * (c & 1 ? u : 1.0f - u) * (c & 2 ? v : 1.0f - v) * (c & 4 ? w : 1.0f - w);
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
    c.dropped = waiting_;
    c.unsettled = unsettled_;
    c.instancesLost = lost_;
    return c;
}

std::size_t ClipWorld::bytes() const {
    return pool_.capacity() * 4 + instanceWords_.capacity() * 4 + records_.capacity() * sizeof(Record) +
           table_.capacity() * 4 + dirty_.capacity() + dirtyAt_.capacity() * 4 + pages_.capacity() * sizeof(Page) +
           candidates_.capacity() * sizeof(int);
}

}  // namespace fa::render::soft
