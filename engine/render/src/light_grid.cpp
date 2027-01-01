#include "light_grid.h"

#include <algorithm>
#include <atomic>
#include <bit>
#include <cmath>
#include <cstring>

namespace fa::render {
namespace {

constexpr float kBiggestCell = 4096.0f;        // the side of the cells of the last level
constexpr float kFarthest = 1.0e7f;            // a light farther than this from the renderer's origin is refused
constexpr float kReachMargin = 1.0f / 128.0f;  // a light is listed this far past its radius at least
constexpr float kWeightFloor =
    1.0f / 64.0f;  // no light of a cell, and no level, is chosen less than this fraction of the best

// The same functions as shaders/rt/rt_light_grid.hlsli and .msli: change all three together.
float level_inv_side(std::uint32_t level) {
    return std::bit_cast<float>((129u - level) << 23);
}  // 2^(2 - level), exact

std::uint32_t cell_hash(std::int32_t x, std::int32_t y, std::int32_t z, std::uint32_t level) {
    std::uint32_t h = std::uint32_t(x) * 73856093u ^ std::uint32_t(y) * 19349663u ^ std::uint32_t(z) * 83492791u ^
                      level * 2654435761u;
    h ^= h >> 16;
    h *= 0x7feb352du;
    h ^= h >> 15;
    return h;
}

std::int32_t cell_coord(float v) { return std::int32_t(std::clamp(std::floor(v), -1.0e9f, 1.0e9f)); }

bool finite3(const Vec3& v) { return std::isfinite(v.x) && std::isfinite(v.y) && std::isfinite(v.z); }

float luminance(const Vec3& c) {
    return 0.2126f * std::fabs(c.x) + 0.7152f * std::fabs(c.y) + 0.0722f * std::fabs(c.z);
}

float rank_power(float p) { return std::clamp(p, 1.0e-20f, 1.0e20f); }

// The radius around the light's position that holds every point it may light.
float overlap_radius(const GridLight& l) { return l.type == GridLightType::Area ? l.range + l.extent : l.range; }

void set4(float (&out)[4], const Vec3& v, float w) {
    out[0] = v.x;
    out[1] = v.y;
    out[2] = v.z;
    out[3] = w;
}

double triangle_area(const Vec3& a, const Vec3& b, const Vec3& c) { return 0.5 * double(length(cross(b - a, c - a))); }

}  // namespace

float emitter_reach(float luminance_, float area) {
    return std::sqrt(std::max(0.0f, luminance_) * std::max(0.0f, area) * 256.0f / kPi);
}

EmitterGeometry make_emitter_geometry(const void* vertices, std::size_t stride, std::size_t vertexCount,
                                      const std::uint32_t* indices, std::size_t indexCount,
                                      std::uint32_t maxTriangles) {
    EmitterGeometry out;
    if (!vertices || !indices || stride < 3 * sizeof(float) || maxTriangles == 0) return out;
    const auto corner = [&](std::uint32_t i) {
        float p[3];
        std::memcpy(p, static_cast<const unsigned char*>(vertices) + std::size_t(i) * stride, sizeof p);
        return Vec3{p[0], p[1], p[2]};
    };
    const auto triangle = [&](std::size_t t, GridTriangle& tri) -> double {
        const std::uint32_t i = indices[t * 3], j = indices[t * 3 + 1], k = indices[t * 3 + 2];
        if (i >= vertexCount || j >= vertexCount || k >= vertexCount) return 0.0;
        tri = {corner(i), corner(j), corner(k), 1.0f};
        if (!finite3(tri.a) || !finite3(tri.b) || !finite3(tri.c)) return 0.0;
        const double area = triangle_area(tri.a, tri.b, tri.c);
        return std::isfinite(area) && area > 0.0 ? area : 0.0;
    };
    const std::size_t count = indexCount / 3;
    double total = 0.0;
    std::size_t usable = 0;
    GridTriangle tri;
    for (std::size_t t = 0; t < count; ++t) {
        const double area = triangle(t, tri);
        if (area > 0.0) {
            total += area;
            ++usable;
        }
    }
    if (!usable) return out;
    static std::atomic<std::uint64_t> serials{0};
    out.serial = serials.fetch_add(1, std::memory_order_relaxed) + 1;
    if (usable <= maxTriangles) {
        out.whole = true;
        out.triangles.reserve(usable);
        for (std::size_t t = 0; t < count; ++t)
            if (triangle(t, tri) > 0.0) out.triangles.push_back(tri);
        return out;
    }
    // Even steps of cumulative area: a triangle is kept once for all the steps that fall in it, and stands for them.
    const double step = total / double(maxTriangles);
    out.triangles.reserve(maxTriangles);
    double before = 0.0;
    std::uint32_t next = 0;
    for (std::size_t t = 0; t < count && next < maxTriangles; ++t) {
        const double area = triangle(t, tri);
        if (area <= 0.0) continue;
        std::uint32_t hits = 0;
        while (next < maxTriangles && (double(next) + 0.5) * step < before + area) {
            ++hits;
            ++next;
        }
        before += area;
        if (!hits) continue;
        tri.factor = float(double(hits) * step / area);
        out.triangles.push_back(tri);
    }
    return out;
}

void LightGrid::begin() {
    input_.clear();
    inputTriangles_.clear();
    inputRefused_ = 0;
}

void LightGrid::add(const GridLight& light) {
    GridLight l = light;
    bool ok = finite3(l.color) && finite3(l.direction) && finite3(l.axisU) && finite3(l.axisV) &&
              std::isfinite(l.cosOuter) && std::isfinite(l.cosInner) && std::isfinite(l.halfWidth) &&
              std::isfinite(l.halfHeight) && std::isfinite(l.extent) && std::isfinite(l.shape) && l.extent >= 0.0f;
    if (l.type != GridLightType::Directional)
        ok = ok && finite3(l.position) && std::fabs(l.position.x) <= kFarthest &&
             std::fabs(l.position.y) <= kFarthest && std::fabs(l.position.z) <= kFarthest && std::isfinite(l.range) &&
             l.range > 0.0f;
    else {
        l.position = {0, 0, 0};
        l.range = 0;
    }
    if (!ok) {
        ++inputRefused_;
        return;
    }
    if (l.color.x == 0.0f && l.color.y == 0.0f && l.color.z == 0.0f) return;  // lights nothing
    input_.push_back({l, 0, 0});
}

std::int32_t LightGrid::add_emitter(std::uint64_t id, const Vec3& radiance, bool twoSided,
                                    std::span<const GridTriangle> triangles) {
    if (!finite3(radiance)) {
        ++inputRefused_;
        return -1;
    }
    if (radiance.x == 0.0f && radiance.y == 0.0f && radiance.z == 0.0f) return -1;
    const std::uint32_t first = std::uint32_t(inputTriangles_.size());
    double total = 0.0;
    Vec3 centre{0, 0, 0}, normal{0, 0, 0};
    for (const GridTriangle& t : triangles) {
        if (inputTriangles_.size() - first >= kLightGridTrianglesPerEmitter) break;
        if (!finite3(t.a) || !finite3(t.b) || !finite3(t.c) || !std::isfinite(t.factor)) continue;
        const double area = triangle_area(t.a, t.b, t.c) * double(t.factor);
        if (!std::isfinite(area) || area <= 0.0) continue;
        total += area;
        centre = centre + (t.a + t.b + t.c) * float(area / 3.0);
        normal = normal + cross(t.b - t.a, t.c - t.a) * (0.5f * t.factor);
        inputTriangles_.push_back(t);
    }
    const std::uint32_t count = std::uint32_t(inputTriangles_.size()) - first;
    if (!count) return -1;
    centre = centre * float(1.0 / total);
    float radius = 0.0f;
    for (std::uint32_t i = first; i < first + count; ++i) {
        const GridTriangle& t = inputTriangles_[i];
        radius = std::max({radius, length(t.a - centre), length(t.b - centre), length(t.c - centre)});
    }
    GridLight l;
    l.id = id;
    l.type = GridLightType::Emitter;
    l.position = centre;
    l.color = radiance;
    l.direction = length_sq(normal) > 0.0f ? normalize(normal) : Vec3{0, 0, 1};
    l.extent = radius;
    l.range = radius + emitter_reach(luminance(radiance), float(total));
    l.flags = twoSided ? kGridLightTwoSided : 0u;
    if (!finite3(centre) || !std::isfinite(l.range) || std::fabs(centre.x) > kFarthest ||
        std::fabs(centre.y) > kFarthest || std::fabs(centre.z) > kFarthest) {
        inputTriangles_.resize(first);
        ++inputRefused_;
        return -1;
    }
    input_.push_back({l, first, count});
    return std::int32_t(input_.size() - 1);
}

void light_grid_remap(std::span<const GridLightKey> before, std::span<const GridLightKey> now,
                      std::vector<std::int32_t>& out) {
    constexpr std::size_t kTypes = std::size_t(GridLightType::Emitter) + 1;
    const auto place = [](const GridLightKey& k) {
        return std::pair(k.type != std::uint32_t(GridLightType::Directional), k.id);
    };
    out.assign(before.size(), -1);
    std::size_t i = 0, j = 0;
    while (i < before.size() && j < now.size()) {
        const auto a = place(before[i]), b = place(now[j]);
        if (a < b) {
            ++i;
        } else if (b < a) {
            ++j;
        } else {
            std::size_t end = j;
            while (end < now.size() && place(now[end]) == a) ++end;
            // Where each type looks next among the lights of this id: each walks them once.
            std::size_t next[kTypes];
            std::fill(std::begin(next), std::end(next), j);
            for (; i < before.size() && place(before[i]) == a; ++i) {
                std::size_t& c = next[std::min(std::size_t(before[i].type), kTypes - 1)];
                while (c < end && now[c].type != before[i].type) ++c;
                if (c < end) out[i] = std::int32_t(c++);
            }
            j = end;
        }
    }
}

void LightGrid::clear() { *this = LightGrid{}; }

std::uint32_t LightGrid::build_cell(std::int32_t x, std::int32_t y, std::int32_t z, std::uint32_t level) {
    if ((cells_.size() + 1) * 2 > buildSlots_.size()) {
        buildSlots_.assign(std::max<std::size_t>(64, buildSlots_.size() * 2), 0u);
        const std::uint32_t mask = std::uint32_t(buildSlots_.size() - 1);
        for (std::size_t i = 0; i < cells_.size(); ++i) {
            std::uint32_t s = cell_hash(cells_[i].x, cells_[i].y, cells_[i].z, cells_[i].level) & mask;
            while (buildSlots_[s]) s = (s + 1) & mask;
            buildSlots_[s] = std::uint32_t(i + 1);
        }
    }
    const std::uint32_t mask = std::uint32_t(buildSlots_.size() - 1);
    std::uint32_t s = cell_hash(x, y, z, level) & mask;
    for (; buildSlots_[s]; s = (s + 1) & mask) {
        const BuildCell& c = cells_[buildSlots_[s] - 1];
        if (c.x == x && c.y == y && c.z == z && c.level == level) return buildSlots_[s] - 1;
    }
    cells_.push_back({x, y, z, level, 0, 0});
    buildSlots_[s] = std::uint32_t(cells_.size());
    return std::uint32_t(cells_.size() - 1);
}

float LightGrid::write_entries(std::uint32_t first) {
    // The lamps first, then the emitters: a hit that samples the lamps alone picks in the first part of the list.
    const auto emits = [this](const Ranked& r) {
        return lights_[r.light].colorType[3] == float(std::uint32_t(GridLightType::Emitter));
    };
    std::sort(ranked_.begin(), ranked_.end(), [&](const Ranked& a, const Ranked& b) {
        if (emits(a) != emits(b)) return emits(b);
        return a.weight > b.weight || (a.weight == b.weight && a.light < b.light);  // lights are in id order
    });
    // The least weight: a lamp's by the strongest lamp, so that among lamps the emitters change nothing; an emitter's by
    // the strongest of all.
    const auto emitters = std::find_if(ranked_.begin(), ranked_.end(), emits);
    const float lamp = emitters == ranked_.begin() ? 0.0f : ranked_.front().weight;
    const float best = emitters == ranked_.end() ? lamp : std::max(lamp, emitters->weight);
    const auto weight_of = [&](const Ranked& r) { return std::max(r.weight, (emits(r) ? best : lamp) * kWeightFloor); };
    double total = 0.0;
    for (const Ranked& r : ranked_) total += double(weight_of(r));
    double sum = 0.0;
    for (std::size_t i = 0; i < ranked_.size(); ++i) {
        sum += double(weight_of(ranked_[i]));
        entries_[first + i] = {ranked_[i].light, i + 1 == ranked_.size() ? 1.0f : float(sum / total)};
    }
    return float(total);
}

void LightGrid::insert(const RtGridCell& cell) {
    std::uint32_t s = cell_hash(cell.x, cell.y, cell.z, cell.level & 0xffu) & params_.tableMask;
    std::uint32_t probes = 1;
    for (; table_[s].total; s = (s + 1) & params_.tableMask) ++probes;
    table_[s] = cell;
    params_.maxProbe = std::max(params_.maxProbe, probes);
}

bool LightGrid::build(const DVec3& origin, const Vec3& camera) {
    static_assert(sizeof(Source) == 120 && sizeof(GridTriangle) == 40, "no padding: the inputs are compared as bytes");
    const auto wrap = [](double v) {
        const double a = v - std::floor(v / double(kBiggestCell)) * double(kBiggestCell);
        return std::isfinite(a) ? float(a) : 0.0f;
    };
    const Vec3 anchor{wrap(origin.x), wrap(origin.y), wrap(origin.z)};

    std::uint32_t directional = 0, emitters = 0, triangles = 0;
    for (const Source& s : input_) {
        if (s.light.type == GridLightType::Directional) ++directional;
        if (s.light.type == GridLightType::Emitter) ++emitters;
        triangles += s.triangleCount;
    }
    const std::uint32_t locals = std::uint32_t(input_.size()) - directional;
    const bool capped =
        locals > kLightGridMaxLights || emitters > kLightGridMaxEmitters || triangles > kLightGridMaxTriangles;
    std::uint64_t hash = 0xcbf29ce484222325ull;
    const auto mix = [&hash](const void* data, std::size_t bytes) {
        const unsigned char* p = static_cast<const unsigned char*>(data);
        std::size_t i = 0;
        for (; i + 8 <= bytes; i += 8) {
            std::uint64_t w;
            std::memcpy(&w, p + i, 8);
            hash = (hash ^ w) * 0x100000001b3ull;
            hash ^= hash >> 29;
        }
        for (; i < bytes; ++i) hash = (hash ^ p[i]) * 0x100000001b3ull;
    };
    mix(&anchor, sizeof anchor);
    mix(&capped, sizeof capped);
    mix(&inputRefused_, sizeof inputRefused_);
    // Under the caps everything stays, so the input itself says whether anything changed, before any work.
    if (!capped) {
        mix(input_.data(), input_.size() * sizeof(Source));
        mix(inputTriangles_.data(), inputTriangles_.size() * sizeof(GridTriangle));
        if (built_ && hash == builtHash_) return false;
    }

    // ---- which lights stay: the directional ones by id, the others by distance when a cap is reached; then all by id ----
    std::uint32_t overCap = 0;
    order_.clear();
    for (std::uint32_t i = 0; i < input_.size(); ++i) order_.push_back(i);
    const auto by_id = [this](std::uint32_t a, std::uint32_t b) {
        const std::uint64_t x = input_[a].light.id, y = input_[b].light.id;
        return x < y || (x == y && a < b);
    };
    const auto is_directional = [this](std::uint32_t i) { return input_[i].light.type == GridLightType::Directional; };
    const auto split = std::partition(order_.begin(), order_.end(), is_directional);
    std::sort(order_.begin(), split, by_id);
    if (capped) {
        const auto distance = [this, &camera](std::uint32_t i) {
            const float d = length(input_[i].light.position - camera) - overlap_radius(input_[i].light);
            return std::isfinite(d) ? d : kFarthest * 4.0f;
        };
        std::sort(split, order_.end(), [&](std::uint32_t a, std::uint32_t b) {
            const float x = distance(a), y = distance(b);
            return x < y || (x == y && by_id(a, b));
        });
        std::uint32_t kept = 0, keptEmitters = 0, keptTriangles = 0;
        auto out = split;
        for (auto it = split; it != order_.end(); ++it) {
            const Source& s = input_[*it];
            const bool emitter = s.light.type == GridLightType::Emitter;
            if (kept >= kLightGridMaxLights ||
                (emitter &&
                 (keptEmitters >= kLightGridMaxEmitters || keptTriangles + s.triangleCount > kLightGridMaxTriangles))) {
                ++overCap;
                continue;
            }
            ++kept;
            if (emitter) {
                ++keptEmitters;
                keptTriangles += s.triangleCount;
            }
            *out++ = *it;
        }
        order_.erase(out, order_.end());
    }
    const std::size_t directionalEnd = std::min<std::size_t>(directional, kLightGridMaxDirectional);
    std::sort(order_.begin() + std::ptrdiff_t(directional), order_.end(), by_id);
    if (directional > kLightGridMaxDirectional) {
        overCap += directional - kLightGridMaxDirectional;
        order_.erase(order_.begin() + std::ptrdiff_t(directionalEnd), order_.begin() + std::ptrdiff_t(directional));
    }
    // Over a cap the camera chooses: what counts is the chosen set, not where the camera is.
    if (capped) {
        for (const std::uint32_t i : order_) {
            const Source& s = input_[i];
            mix(&s.light, sizeof s.light);
            mix(&s.triangleCount, sizeof s.triangleCount);
            mix(inputTriangles_.data() + s.firstTriangle, s.triangleCount * sizeof(GridTriangle));
        }
        if (built_ && hash == builtHash_) {
            stats_.overCap = overCap;  // a light left out came or went
            return false;
        }
    }
    builtHash_ = hash;
    built_ = true;

    stats_ = {};
    stats_.refused = inputRefused_;
    stats_.overCap = overCap;
    params_ = {};
    params_.anchor[0] = anchor.x;
    params_.anchor[1] = anchor.y;
    params_.anchor[2] = anchor.z;

    // ---- the records ----
    lights_.resize(order_.size());
    keys_.resize(order_.size());
    triangles_.clear();
    for (std::size_t n = 0; n < order_.size(); ++n) {
        const Source& s = input_[order_[n]];
        const GridLight& l = s.light;
        RtGridLight& r = lights_[n];
        set4(r.posRange, l.position, l.range);
        set4(r.colorType, l.color, float(std::uint32_t(l.type)));
        set4(r.dirCos, l.direction, l.cosOuter);
        set4(r.axisU, l.axisU, l.halfWidth);
        set4(r.axisV, l.axisV, l.halfHeight);
        r.cosInner = l.cosInner;
        r.extent = l.extent;
        r.shape = l.shape;
        r.power = rank_power(luminance(l.color));
        r.id = std::uint32_t(l.id);
        keys_[n] = {l.id, std::uint32_t(l.type)};
        r.flags = l.flags;
        if (l.type != GridLightType::Emitter) {
            r.first = l.cookie;
            r.count = l.ies;
            continue;
        }
        r.first = std::uint32_t(triangles_.size());
        r.count = s.triangleCount;
        double total = 0.0;
        for (std::uint32_t i = 0; i < s.triangleCount; ++i) {
            const GridTriangle& t = inputTriangles_[s.firstTriangle + i];
            total += triangle_area(t.a, t.b, t.c) * double(t.factor);
        }
        double sum = 0.0;
        for (std::uint32_t i = 0; i < s.triangleCount; ++i) {
            const GridTriangle& t = inputTriangles_[s.firstTriangle + i];
            const double area = triangle_area(t.a, t.b, t.c) * double(t.factor);
            sum += area;
            RtGridTriangle g;
            set4(g.v0Area, t.a, float(area));
            set4(g.e1Cdf, t.b - t.a, i + 1 == s.triangleCount ? 1.0f : float(sum / total));
            set4(g.e2, t.c - t.a, 0.0f);
            triangles_.push_back(g);
        }
        r.power = rank_power(float(double(luminance(l.color)) * total / double(kPi)));
        r.axisU[3] = float(total);
        ++stats_.emitters;
    }
    stats_.lights = std::uint32_t(lights_.size());
    stats_.directional = std::uint32_t(directionalEnd);
    params_.directionalCount = stats_.directional;
    params_.lightCount = stats_.lights;
    params_.triangleCount = std::uint32_t(triangles_.size());

    // ---- which cells each light reaches ----
    cells_.clear();
    pairs_.clear();
    global_.clear();
    std::fill(buildSlots_.begin(), buildSlots_.end(), 0u);
    // With many lights the cells are twice as wide at least, which bounds the memory: 8 cells per light instead of 27.
    const float coarse = stats_.lights - stats_.directional > kLightGridFineLights ? 2.0f : 1.0f;
    for (std::uint32_t n = stats_.directional; n < stats_.lights; ++n) {
        const GridLight& l = input_[order_[n]].light;
        const float radius = overlap_radius(l);
        const Vec3 q = l.position + anchor;
        // A little more than the radius: the point's cell is found with rounded floats. The same margin wherever the
        // origin is (below 32768), so a move of the origin touches the same cells.
        const float reach =
            radius + std::max(kReachMargin, std::max({std::fabs(q.x), std::fabs(q.y), std::fabs(q.z)}) * 2.4e-7f);
        // The level follows the reach, so that far from the origin, where the margin is wide, a small light does not take
        // thousands of small cells. The smallest margin is not counted: a radius of 8 keeps the cells of side 8.
        const float needed = (reach - kReachMargin) * coarse;
        if (!(needed <= kBiggestCell)) {
            global_.push_back(n);
            continue;
        }
        std::uint32_t level = 0;
        float side = 0.25f;
        while (side < needed) {
            side *= 2.0f;
            ++level;
        }
        const float inv = level_inv_side(level);
        const std::int32_t x0 = cell_coord((q.x - reach) * inv), x1 = cell_coord((q.x + reach) * inv);
        const std::int32_t y0 = cell_coord((q.y - reach) * inv), y1 = cell_coord((q.y + reach) * inv);
        const std::int32_t z0 = cell_coord((q.z - reach) * inv), z1 = cell_coord((q.z + reach) * inv);
        const float power = lights_[n].power;
        const bool emitter = l.type == GridLightType::Emitter;
        const float half = side * 0.5f;
        for (std::int32_t z = z0; z <= z1; ++z) {
            const float bz = float(z) * side;
            const float dz = std::max({bz - q.z, 0.0f, q.z - (bz + side)});
            for (std::int32_t y = y0; y <= y1; ++y) {
                const float by = float(y) * side;
                const float dy = std::max({by - q.y, 0.0f, q.y - (by + side)});
                for (std::int32_t x = x0; x <= x1; ++x) {
                    const float bx = float(x) * side;
                    const float dx = std::max({bx - q.x, 0.0f, q.x - (bx + side)});
                    const float near2 = dx * dx + dy * dy + dz * dz;
                    if (near2 > reach * reach) continue;
                    const float cx = bx + half - q.x, cy = by + half - q.y, cz = bz + half - q.z;
                    const float centre2 = cx * cx + cy * cy + cz * cz;
                    float weight;
                    if (emitter) {
                        weight = power / std::max({centre2, half * half, l.extent * l.extent});
                    } else {
                        const float d = std::max(0.0f, 0.5f * (std::sqrt(near2) + std::sqrt(centre2)) - l.extent);
                        const float f = std::max(0.0f, 1.0f - (d / l.range) * (d / l.range));
                        weight = power * (f * f + 1.0f / 256.0f);
                    }
                    const std::uint32_t c = build_cell(x, y, z, level);
                    ++cells_[c].total;
                    pairs_.push_back({c, n, weight});
                }
            }
        }
    }

    // ---- each cell's entries, the biggest contribution first ----
    std::uint32_t offset = 0;
    for (BuildCell& c : cells_) {
        c.first = offset;
        offset += c.total;
        c.total = 0;
    }
    scattered_.resize(pairs_.size());
    for (const Pair& p : pairs_) {
        BuildCell& c = cells_[p.cell];
        scattered_[c.first + c.total++] = {p.light, p.weight};
    }
    entries_.resize(pairs_.size() + global_.size());
    const std::size_t slots = cells_.empty() ? 16 : std::bit_ceil(std::max<std::size_t>(16, cells_.size() * 2));
    table_.assign(slots, RtGridCell{});
    params_.tableMask = std::uint32_t(slots - 1);
    for (const BuildCell& c : cells_) {
        ranked_.assign(scattered_.begin() + std::ptrdiff_t(c.first),
                       scattered_.begin() + std::ptrdiff_t(c.first + c.total));
        const float weight = write_entries(c.first);
        const std::uint32_t listed = std::min(c.total, kLightGridListCapacity);
        stats_.dropped += c.total - listed;
        std::uint32_t glowing = 0;
        for (const Ranked& r : ranked_)
            glowing += lights_[r.light].colorType[3] == float(std::uint32_t(GridLightType::Emitter)) ? 1u : 0u;
        insert({c.x, c.y, c.z, c.level | glowing << 8, c.first, listed, c.total, weight});
        params_.levelMask |= 1u << c.level;
    }
    stats_.cells = std::uint32_t(cells_.size());
    if (!global_.empty()) {
        ranked_.clear();
        for (const std::uint32_t n : global_) {
            const RtGridLight& r = lights_[n];
            const bool emitter = r.colorType[3] == float(std::uint32_t(GridLightType::Emitter));
            ranked_.push_back({n, emitter ? r.power / std::max(1.0f, r.extent * r.extent) : r.power});
            params_.globalEmitters += emitter ? 1u : 0u;
        }
        params_.globalFirst = std::uint32_t(pairs_.size());
        params_.globalTotal = std::uint32_t(global_.size());
        params_.globalCount = std::min(params_.globalTotal, kLightGridListCapacity);
        params_.globalWeight = write_entries(params_.globalFirst);
        stats_.dropped += params_.globalTotal - params_.globalCount;
        stats_.global = params_.globalTotal;
    }
    return true;
}

// ---- lookup: the same steps as the shaders ----

const RtGridCell* LightGrid::find(const Vec3& point, std::uint32_t level) const {
    const float inv = level_inv_side(level);
    const std::int32_t x = cell_coord((point.x + params_.anchor[0]) * inv);
    const std::int32_t y = cell_coord((point.y + params_.anchor[1]) * inv);
    const std::int32_t z = cell_coord((point.z + params_.anchor[2]) * inv);
    std::uint32_t s = cell_hash(x, y, z, level) & params_.tableMask;
    for (std::uint32_t i = 0; i < params_.maxProbe; ++i, s = (s + 1) & params_.tableMask) {
        const RtGridCell& c = table_[s];
        if (!c.total) return nullptr;
        if (c.x == x && c.y == y && c.z == z && (c.level & 0xffu) == level) return &c;
    }
    return nullptr;
}

std::uint32_t LightGrid::found_cells(const Vec3& point, RtGridCell (&out)[kLightGridLevels + 1]) const {
    std::uint32_t n = 0;
    if (!finite3(point)) return 0;
    for (std::uint32_t level = 0; level < kLightGridLevels; ++level) {
        if (!(params_.levelMask & (1u << level))) continue;
        if (const RtGridCell* c = find(point, level)) out[n++] = *c;
    }
    if (params_.globalTotal)
        out[n++] = {0,
                    0,
                    0,
                    kLightGridLevels,
                    params_.globalFirst,
                    params_.globalCount,
                    params_.globalTotal,
                    params_.globalWeight};
    return n;
}

void LightGrid::lookup(const Vec3& point, std::vector<std::uint32_t>& out) const {
    out.clear();
    for (std::uint32_t i = 0; i < params_.directionalCount; ++i) out.push_back(i);
    RtGridCell cells[kLightGridLevels + 1];
    const std::uint32_t n = found_cells(point, cells);
    for (std::uint32_t c = 0; c < n; ++c)
        for (std::uint32_t i = 0; i < cells[c].count; ++i) out.push_back(entries_[cells[c].first + i].light);
}

GridPick LightGrid::pick(const Vec3& point, float u) const {
    RtGridCell cells[kLightGridLevels + 1];
    const std::uint32_t n = found_cells(point, cells);
    if (!n) return {};
    float best = 0.0f;
    for (std::uint32_t c = 0; c < n; ++c) best = std::max(best, cells[c].weight);
    const float least = best * kWeightFloor;
    float total = 0.0f;
    for (std::uint32_t c = 0; c < n; ++c) total += std::max(cells[c].weight, least);
    const float t = u * total;
    std::uint32_t chosen = 0;
    float before = 0.0f, share = 0.0f, sum = 0.0f;
    for (std::uint32_t c = 0; c < n; ++c) {
        chosen = c;
        before = sum;
        share = std::max(cells[c].weight, least);
        sum += share;
        if (t < sum) break;
    }
    const float v = std::clamp((t - before) / share, 0.0f, 0.99999994f);
    std::uint32_t lo = cells[chosen].first, hi = cells[chosen].first + cells[chosen].total - 1;
    while (lo < hi) {
        const std::uint32_t mid = lo + (hi - lo) / 2;
        if (entries_[mid].cdf > v)
            hi = mid;
        else
            lo = mid + 1;
    }
    const float prev = lo > cells[chosen].first ? entries_[lo - 1].cdf : 0.0f;
    return {std::int32_t(entries_[lo].light), share / total * (entries_[lo].cdf - prev)};
}

void LightGrid::candidates(const Vec3& point, std::vector<GridCandidate>& out) const {
    out.clear();
    RtGridCell cells[kLightGridLevels + 1];
    const std::uint32_t n = found_cells(point, cells);
    float best = 0.0f, total = 0.0f;
    for (std::uint32_t c = 0; c < n; ++c) best = std::max(best, cells[c].weight);
    for (std::uint32_t c = 0; c < n; ++c) total += std::max(cells[c].weight, best * kWeightFloor);
    for (std::uint32_t c = 0; c < n; ++c) {
        const float share = std::max(cells[c].weight, best * kWeightFloor) / total;
        float prev = 0.0f;
        for (std::uint32_t i = 0; i < cells[c].total; ++i) {
            const RtGridEntry& e = entries_[cells[c].first + i];
            out.push_back({e.light, share * (e.cdf - prev), i < cells[c].count});
            prev = e.cdf;
        }
    }
}

}  // namespace fa::render
