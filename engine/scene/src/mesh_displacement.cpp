// Displacement maps made into geometry (mesh_displacement.h). Everything that decides a byte of the result is whole
// numbers, single float operations in a fixed order and det:: trigonometry, so the file is the same on every platform
// and with any number of threads.

#include "fa/core/features.h"
#include "fa/scene/mesh_displacement.h"

#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <cstring>
#include <filesystem>
#include <format>
#include <mutex>
#include <numeric>
#include <set>
#include <string>
#include <tuple>
#include <unordered_map>

#include "fa/core/log.h"
#include "fa/core/det_math.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/jobs.h"
#include "fa/core/json.h"
#include "fa/core/reflect.h"
#include "fa/core/strings.h"
#include "fa/scene/components.h"
#include "fa/scene/world.h"
#include "mesh_attributes.h"
#include "mesh_cluster_source.h"

namespace fa::displacement {
namespace {

constexpr std::array<std::string_view, 7> kPrimitives{"cube", "sphere", "plane", "quad", "cylinder", "capsule", "cone"};
constexpr std::uint32_t kNone = 0xffffffffu;
// A triangle that spans more texels than this is judged by the range of heights under it, a smaller one by samples.
constexpr float kSampledSpan = 32.0f;
// Below this span (in texels) a triangle cannot hold more of the picture.
constexpr float kFinestSpan = 0.75f;
constexpr int kMaxLattice = 64;
constexpr int kMaxLevels = 64;

bool is_primitive(const std::string& mesh) {
    const std::string lower = to_lower(mesh);
    return std::find(kPrimitives.begin(), kPrimitives.end(), lower) != kPrimitives.end();
}

bool is_model(const std::string& mesh) {
    const std::string extension = to_lower(fs::extension(mesh));
    return extension == ".glb" || extension == ".gltf";
}

float finite_or(float v, float fallback) { return std::isfinite(v) ? v : fallback; }

Error cancelled() { return Error{"the displacement bake was cancelled", "Run it again to make the file."}; }

bool stop_asked(const std::atomic<bool>* cancel) { return cancel && cancel->load(std::memory_order_relaxed); }

// ---------------------------------------------------------------------------------------------------------- primitives
// The built-in primitives as fa_render makes them (engine/render/src/assets.cpp), with det:: trigonometry. A vertex of
// a ring's seam takes the angle of vertex 0, so both sides of it are at one position to the bit.

struct Builder {
    clusters::Source s;

    void vertex(Vec3 p, Vec3 n, Vec2 uv) {
        s.positions.push_back(p);
        s.normals.push_back(n);
        s.uv0.push_back(uv);
    }
    void triangle(std::uint32_t a, std::uint32_t b, std::uint32_t c) { s.indices.insert(s.indices.end(), {a, b, c}); }
    std::uint32_t size() const { return std::uint32_t(s.positions.size()); }

    void face(Vec3 n, Vec3 r, Vec3 u, Vec3 center, float half) {
        const std::uint32_t base = size();
        constexpr float kSideX[4] = {-1, 1, 1, -1}, kSideY[4] = {-1, -1, 1, 1};
        const Vec2 uvs[4] = {{0, 1}, {1, 1}, {1, 0}, {0, 0}};
        for (int i = 0; i < 4; ++i) vertex(center + r * (kSideX[i] * half) + u * (kSideY[i] * half), n, uvs[i]);
        triangle(base, base + 1, base + 2);
        triangle(base, base + 2, base + 3);
    }
    // rings: x = radius, y = height, z = v; normals: x = radial, y = vertical
    void revolved(int segments, const std::vector<Vec3>& rings, const std::vector<Vec2>& normals) {
        const std::uint32_t base = size();
        for (std::size_t r = 0; r < rings.size(); ++r)
            for (int i = 0; i <= segments; ++i) {
                const float a = float(i % segments) / float(segments) * kTau;
                const float ca = det::cos(a), sa = det::sin(a);
                const Vec3 n = normalize(Vec3{normals[r].x * ca, normals[r].y, normals[r].x * sa});
                vertex({rings[r].x * ca, rings[r].y, rings[r].x * sa}, n, {float(i) / float(segments), rings[r].z});
            }
        const std::uint32_t row = std::uint32_t(segments) + 1;
        for (std::size_t r = 0; r + 1 < rings.size(); ++r)
            for (std::uint32_t i = 0; i < std::uint32_t(segments); ++i) {
                const std::uint32_t a = base + std::uint32_t(r) * row + i, b = a + row;
                triangle(a, b, a + 1);
                triangle(a + 1, b, b + 1);
            }
    }
    void disc(int segments, float radius, float y, float ny) {
        const std::uint32_t base = size();
        vertex({0, y, 0}, {0, ny, 0}, {0.5f, 0.5f});
        for (int i = 0; i <= segments; ++i) {
            const float a = float(i % segments) / float(segments) * kTau;
            const float ca = det::cos(a), sa = det::sin(a);
            vertex({radius * ca, y, radius * sa}, {0, ny, 0}, {0.5f + 0.5f * ca, 0.5f + 0.5f * sa});
        }
        for (std::uint32_t i = 0; i < std::uint32_t(segments); ++i) triangle(base, base + 1 + i, base + 2 + i);
    }
    // Counter-clockwise seen from the side the vertex normals point to.
    void fix_winding() {
        for (std::size_t i = 0; i + 2 < s.indices.size(); i += 3) {
            const std::uint32_t a = s.indices[i], b = s.indices[i + 1], c = s.indices[i + 2];
            const Vec3 face = cross(s.positions[b] - s.positions[a], s.positions[c] - s.positions[a]);
            if (dot(face, s.normals[a] + s.normals[b] + s.normals[c]) < 0.0f)
                std::swap(s.indices[i + 1], s.indices[i + 2]);
        }
    }
};

clusters::Source primitive_source(const std::string& name) {
    Builder b;
    const float h = 0.5f;
    const int seg = 32;
    if (name == "cube") {
        b.face({0, 0, 1}, {1, 0, 0}, {0, 1, 0}, {0, 0, h}, h);
        b.face({0, 0, -1}, {-1, 0, 0}, {0, 1, 0}, {0, 0, -h}, h);
        b.face({1, 0, 0}, {0, 0, -1}, {0, 1, 0}, {h, 0, 0}, h);
        b.face({-1, 0, 0}, {0, 0, 1}, {0, 1, 0}, {-h, 0, 0}, h);
        b.face({0, 1, 0}, {1, 0, 0}, {0, 0, -1}, {0, h, 0}, h);
        b.face({0, -1, 0}, {1, 0, 0}, {0, 0, 1}, {0, -h, 0}, h);
    } else if (name == "plane") {
        b.face({0, 1, 0}, {1, 0, 0}, {0, 0, -1}, {0, 0, 0}, h);
    } else if (name == "quad") {
        b.face({0, 0, 1}, {1, 0, 0}, {0, 1, 0}, {0, 0, 0}, h);
    } else if (name == "sphere") {
        constexpr int rings = 16;
        std::vector<Vec3> r;
        std::vector<Vec2> n;
        for (int i = 0; i <= rings; ++i) {
            const float t = float(i) / float(rings) * kPi;
            const float s = i == 0 || i == rings ? 0.0f : det::sin(t);  // one position at each pole
            r.push_back({s * h, det::cos(t) * h, float(i) / float(rings)});
            n.push_back({s, det::cos(t)});
        }
        b.revolved(seg, r, n);
    } else if (name == "cylinder") {
        b.revolved(seg, {{h, h, 0.0f}, {h, -h, 1.0f}}, {{1, 0}, {1, 0}});
        b.disc(seg, h, h, 1.0f);
        b.disc(seg, h, -h, -1.0f);
    } else if (name == "capsule") {
        constexpr int half = 8;
        std::vector<Vec3> r;
        std::vector<Vec2> n;
        for (int side = 0; side < 2; ++side)  // the top hemisphere, then the bottom one
            for (int i = 0; i <= half; ++i) {
                const float t = float(side) * (kPi * 0.5f) + float(i) / float(half) * (kPi * 0.5f);
                const float s = (side == 0 && i == 0) || (side == 1 && i == half) ? 0.0f : det::sin(t);
                r.push_back({s * h, det::cos(t) * h + (side == 0 ? 0.5f : -0.5f),
                             float(side * (half + 1) + i) / float(2 * half + 2)});
                n.push_back({s, det::cos(t)});
            }
        b.revolved(seg, r, n);
    } else {  // cone
        const Vec2 slope{1.0f, h};
        b.revolved(seg, {{0.0f, h, 0.0f}, {h, -h, 1.0f}}, {slope, slope});
        b.disc(seg, h, -h, -1.0f);
    }
    b.fix_winding();
    return std::move(b.s);
}

// --------------------------------------------------------------------------------------------------------- the picture

// Bilinear samples with a repeating picture, and the lowest and highest sample of any rectangle of it.
class Heights {
public:
    explicit Heights(const GrayImage16& image) : image_(image) {
        Level first{image.width, image.height, image.samples, image.samples};
        levels_.push_back(std::move(first));
        while (levels_.back().width > 1 || levels_.back().height > 1) {
            const Level& from = levels_.back();
            Level to{(from.width + 1) / 2, (from.height + 1) / 2, {}, {}};
            to.low.resize(std::size_t(to.width) * std::size_t(to.height));
            to.high.resize(to.low.size());
            for (int y = 0; y < to.height; ++y)
                for (int x = 0; x < to.width; ++x) {
                    std::uint16_t low = 65535, high = 0;
                    for (int j = 2 * y; j < std::min(2 * y + 2, from.height); ++j)
                        for (int i = 2 * x; i < std::min(2 * x + 2, from.width); ++i) {
                            const std::size_t at = std::size_t(j) * std::size_t(from.width) + std::size_t(i);
                            low = std::min(low, from.low[at]);
                            high = std::max(high, from.high[at]);
                        }
                    const std::size_t at = std::size_t(y) * std::size_t(to.width) + std::size_t(x);
                    to.low[at] = low;
                    to.high[at] = high;
                }
            levels_.push_back(std::move(to));
        }
    }

    int width() const { return image_.width; }
    int height() const { return image_.height; }

    float sample(float u, float v) const {
        u = finite_or(u - std::floor(u), 0.0f);
        v = finite_or(v - std::floor(v), 0.0f);
        const float x = u * float(image_.width) - 0.5f, y = v * float(image_.height) - 0.5f;
        const float fx = std::floor(x), fy = std::floor(y);
        const float tx = x - fx, ty = y - fy;
        const int x0 = wrap(int(fx), image_.width), y0 = wrap(int(fy), image_.height);
        const int x1 = wrap(x0 + 1, image_.width), y1 = wrap(y0 + 1, image_.height);
        const float top = texel(x0, y0) + (texel(x1, y0) - texel(x0, y0)) * tx;
        const float bottom = texel(x0, y1) + (texel(x1, y1) - texel(x0, y1)) * tx;
        return (top + (bottom - top) * ty) * (1.0f / 65535.0f);
    }

    // The difference between the highest and the lowest value under a rectangle of uv.
    float range(float u0, float v0, float u1, float v1) const {
        const Span x = span_of(u0, u1, image_.width), y = span_of(v0, v1, image_.height);
        const int longest = std::max(x.length, y.length);
        std::size_t level = 0;
        while (level + 1 < levels_.size() && (longest >> level) > 4) ++level;
        const Level& l = levels_[level];
        std::uint16_t low = 65535, high = 0;
        for (const auto& [ya, yb] : y.pieces())
            for (const auto& [xa, xb] : x.pieces())
                for (int j = ya >> level; j <= (yb >> level); ++j)
                    for (int i = xa >> level; i <= (xb >> level); ++i) {
                        const std::size_t at = std::size_t(j) * std::size_t(l.width) + std::size_t(i);
                        low = std::min(low, l.low[at]);
                        high = std::max(high, l.high[at]);
                    }
        return high >= low ? float(high - low) * (1.0f / 65535.0f) : 0.0f;
    }

private:
    struct Level {
        int width = 0, height = 0;
        std::vector<std::uint16_t> low, high;
    };
    // `length` texels from `first`, wrapping at `size`.
    struct Span {
        int first = 0, length = 1, size = 1;
        std::vector<std::pair<int, int>> pieces() const {
            const int last = first + length - 1;
            if (last < size) return {{first, last}};
            return {{first, size - 1}, {0, last - size}};
        }
    };

    static int wrap(int i, int size) {
        const int m = i % size;
        return m < 0 ? m + size : m;
    }
    static Span span_of(float a, float b, int size) {
        const float from = std::floor(a * float(size) - 0.5f), to = std::floor(b * float(size) - 0.5f) + 1.0f;
        if (!(to - from + 1.0f < float(size)) || !(std::fabs(from) < 1e9f)) return {0, size, size};
        return {wrap(int(from), size), int(to - from) + 1, size};
    }
    float texel(int x, int y) const {
        return float(image_.samples[std::size_t(y) * std::size_t(image_.width) + std::size_t(x)]);
    }

    const GrayImage16& image_;
    std::vector<Level> levels_;
};

// --------------------------------------------------------------------------------------------------------- subdivision

struct Triangle {
    std::array<std::uint32_t, 3> v{};
    std::uint32_t part = 0;
    float error = 0.0f;
    std::uint8_t longest = 0;  // the edge v[longest] - v[(longest + 1) % 3]
    bool split = false;        // its error asks for a split
};

// Open addressing from a pair of ids to a number: the edges of one level, or the midpoints made in it.
class PairMap {
public:
    void reset(std::size_t expected) {
        std::size_t size = 64;
        while (size < expected * 2) size *= 2;
        keys_.assign(size, kEmpty);
        values_.assign(size, 0);
        count_ = 0;
    }
    static std::uint64_t key(std::uint32_t a, std::uint32_t b) {
        return std::uint64_t(std::min(a, b)) << 32 | std::max(a, b);
    }
    // The value of the pair; `fresh` is stored for a new one.
    std::pair<std::uint32_t, bool> insert(std::uint64_t k, std::uint32_t fresh) {
        if (count_ * 2 >= keys_.size()) grow();
        std::size_t at = slot(k);
        if (keys_[at] == k) return {values_[at], false};
        keys_[at] = k;
        values_[at] = fresh;
        ++count_;
        return {fresh, true};
    }
    std::uint32_t find(std::uint64_t k) const {
        const std::size_t at = slot(k);
        return keys_[at] == k ? values_[at] : kNone;
    }

private:
    static constexpr std::uint64_t kEmpty = ~std::uint64_t(0);
    std::size_t slot(std::uint64_t k) const {
        std::uint64_t h = k * 0x9e3779b97f4a7c15ull;
        std::size_t at = std::size_t(h ^ (h >> 32)) & (keys_.size() - 1);
        while (keys_[at] != kEmpty && keys_[at] != k) at = (at + 1) & (keys_.size() - 1);
        return at;
    }
    void grow() {
        std::vector<std::uint64_t> keys = std::move(keys_);
        std::vector<std::uint32_t> values = std::move(values_);
        reset(keys.size());
        for (std::size_t i = 0; i < keys.size(); ++i)
            if (keys[i] != kEmpty) insert(keys[i], values[i]);
    }

    std::vector<std::uint64_t> keys_;
    std::vector<std::uint32_t> values_;
    std::size_t count_ = 0;
};

std::uint32_t lerp_color(std::uint32_t a, std::uint32_t b) {
    std::uint32_t out = 0;
    for (int shift = 0; shift < 32; shift += 8)
        out |= ((((a >> shift) & 255u) + ((b >> shift) & 255u) + 1u) / 2u) << shift;
    return out;
}

class Displacer {
public:
    Displacer(const clusters::Source& source, const Heights& heights, const Settings& settings)
        : source_(source), heights_(heights), settings_(settings), target_(target_error(settings)) {}

    Result<clusters::Source> run(std::uint64_t maxTriangles, Stats* stats, const std::atomic<bool>* cancel) {
        if (auto loaded = load(); !loaded) return loaded.error();
        Stats result;
        result.sourceTriangles = triangles_.size();
        result.target = target_;
        move_positions(0);
        std::vector<std::uint32_t> dirty;
        for (std::size_t i = 0; i < triangles_.size(); ++i) dirty.push_back(std::uint32_t(i));
        for (int level = 0; level < kMaxLevels; ++level) {
            if (stop_asked(cancel)) return cancelled();
            if (auto measured = measure(dirty, cancel); !measured) return measured.error();
            const std::size_t firstPosition = positions_.size();
            if (!subdivide(maxTriangles, dirty, result.limited)) break;
            move_positions(firstPosition);
        }
        if (stop_asked(cancel)) return cancelled();
        for (const Triangle& t : triangles_) result.reached = std::max(result.reached, t.error);
        result.triangles = triangles_.size();
        if (stats) *stats = result;
        return finish();
    }

private:
    // ------------------------------------------------------------------------------------------------------- the input
    Result<void> load() {
        const std::size_t count = source_.positions.size();
        if (count == 0 || source_.indices.empty())
            return make_error(settings_.mesh + ": it has no triangles to displace", "Use a mesh made of triangles.");
        if (source_.uv0.size() != count)
            return make_error(settings_.mesh +
                                  ": it has no texture coordinates, so a displacement map has no place on it",
                              "Export the model with UVs (the ones its texture uses).");
        Vec3 low = source_.positions[0], high = low;
        for (const Vec3& p : source_.positions) {
            if (!std::isfinite(p.x) || !std::isfinite(p.y) || !std::isfinite(p.z))
                return make_error(settings_.mesh + ": a vertex position is not a number", "Export the model again.");
            low = min(low, p);
            high = max(high, p);
        }
        extent_ = std::max({high.x - low.x, high.y - low.y, high.z - low.z, 1e-6f});

        normals_ = source_.normals;
        if (normals_.size() != count) {
            std::vector<float> flat(count * 3), made;
            for (std::size_t i = 0; i < count; ++i) {
                flat[i * 3] = source_.positions[i].x;
                flat[i * 3 + 1] = source_.positions[i].y;
                flat[i * 3 + 2] = source_.positions[i].z;
            }
            mesh_attributes::compute_normals(flat, source_.indices, made);
            normals_.resize(count);
            for (std::size_t i = 0; i < count; ++i) normals_[i] = {made[i * 3], made[i * 3 + 1], made[i * 3 + 2]};
        }
        uv0_ = source_.uv0;
        for (Vec2& t : uv0_) t = {finite_or(t.x, 0.0f), finite_or(t.y, 0.0f)};
        uv1_ = source_.uv1;
        colors_ = source_.colors;
        colors1_ = source_.colors1;
        weld(low);

        std::vector<clusters::SourcePart> parts = source_.parts;
        if (parts.empty()) {
            clusters::SourcePart all;
            all.name = "mesh";
            all.indexCount = std::uint32_t(source_.indices.size());
            parts.push_back(all);
        }
        for (std::size_t p = 0; p < parts.size(); ++p) {
            const std::uint64_t end = std::uint64_t(parts[p].firstIndex) + parts[p].indexCount;
            if (end > source_.indices.size())
                return make_error(settings_.mesh + ": a material range is outside its triangles", "Export it again.");
            for (std::size_t i = parts[p].firstIndex; i + 2 < end; i += 3) {
                Triangle t;
                t.part = std::uint32_t(p);
                for (std::size_t k = 0; k < 3; ++k) {
                    t.v[k] = source_.indices[i + k];
                    if (t.v[k] >= count)
                        return make_error(settings_.mesh + ": an index is outside its vertices", "Export it again.");
                }
                // Two corners at one position: no area, and nothing to subdivide.
                if (posOf_[t.v[0]] == posOf_[t.v[1]] || posOf_[t.v[1]] == posOf_[t.v[2]] ||
                    posOf_[t.v[2]] == posOf_[t.v[0]])
                    continue;
                t.longest = longest_of(t);
                triangles_.push_back(t);
            }
        }
        parts_ = std::move(parts);
        if (triangles_.empty())
            return make_error(settings_.mesh + ": every triangle of it is degenerate", "Export the model again.");
        used_.assign(count, 0);
        for (const Triangle& t : triangles_)
            for (const std::uint32_t v : t.v) used_[v] = 1;
        return {};
    }

    // Vertices closer than a hundred-thousandth of the mesh are one position: the lowest of them.
    void weld(Vec3 low) {
        const std::size_t count = source_.positions.size();
        const float near_enough = extent_ * 1e-5f;
        const float cell = near_enough * 2.0f;
        std::unordered_map<std::uint64_t, std::vector<std::uint32_t>> grid;
        grid.reserve(count);
        auto cell_key = [](std::int64_t x, std::int64_t y, std::int64_t z) {
            return std::uint64_t(x & 0x1fffff) | std::uint64_t(y & 0x1fffff) << 21 | std::uint64_t(z & 0x1fffff) << 42;
        };
        posOf_.resize(count);
        for (std::size_t i = 0; i < count; ++i) {
            const Vec3 p = source_.positions[i];
            const auto x = std::int64_t(std::floor((p.x - low.x) / cell)),
                       y = std::int64_t(std::floor((p.y - low.y) / cell)),
                       z = std::int64_t(std::floor((p.z - low.z) / cell));
            std::uint32_t found = kNone;
            for (int dz = -1; dz <= 1; ++dz)
                for (int dy = -1; dy <= 1; ++dy)
                    for (int dx = -1; dx <= 1; ++dx) {
                        const auto at = grid.find(cell_key(x + dx, y + dy, z + dz));
                        if (at == grid.end()) continue;
                        for (const std::uint32_t q : at->second) {
                            const Vec3 d = positions_[q] - p;
                            if (std::fabs(d.x) <= near_enough && std::fabs(d.y) <= near_enough &&
                                std::fabs(d.z) <= near_enough)
                                found = std::min(found, q);
                        }
                    }
            if (found == kNone) {
                found = std::uint32_t(positions_.size());
                positions_.push_back(p);
                grid[cell_key(x, y, z)].push_back(found);
            }
            posOf_[i] = found;
        }
    }

    // ------------------------------------------------------------------------------------------------------ the surface
    float uv_u(std::uint32_t v) const { return uv0_[v].x * settings_.uvScaleX; }
    float uv_v(std::uint32_t v) const { return uv0_[v].y * settings_.uvScaleY; }
    // How far a vertex alone would move along its normal.
    float own(std::uint32_t v) const {
        return (heights_.sample(uv_u(v), uv_v(v)) - settings_.middle) * settings_.scale;
    }

    // The move of every position from `first` on: the mean height of the corners there along the mean of their normals,
    // lengthened so that a hard edge stays as far from each face as the face itself moves.
    void move_positions(std::size_t first) {
        moves_.resize(positions_.size());
        const std::size_t added = positions_.size() - first;
        std::vector<std::uint32_t> start(added + 1, 0), list;
        auto counted = [&](std::uint32_t v) { return posOf_[v] >= first && (v >= used_.size() || used_[v]); };
        for (std::uint32_t v = 0; v < posOf_.size(); ++v)
            if (counted(v)) ++start[posOf_[v] - first + 1];
        std::partial_sum(start.begin(), start.end(), start.begin());
        list.resize(start.back());
        std::vector<std::uint32_t> at(start.begin(), start.end() - 1);
        for (std::uint32_t v = 0; v < posOf_.size(); ++v)
            if (counted(v)) list[at[posOf_[v] - first]++] = v;

        std::vector<Vec3> seenNormals;
        std::vector<Vec2> seenUvs;
        for (std::size_t p = 0; p < added; ++p) {
            seenNormals.clear();
            seenUvs.clear();
            Vec3 sum{};
            float heights = 0.0f;
            for (std::uint32_t i = start[p]; i < start[p + 1]; ++i) {
                const std::uint32_t v = list[i];
                const Vec2 uv = uv0_[v];
                if (std::none_of(seenUvs.begin(), seenUvs.end(), [&](Vec2 o) { return o.x == uv.x && o.y == uv.y; })) {
                    seenUvs.push_back(uv);
                    heights += own(v);
                }
                const Vec3 n = normalize(normals_[v]);
                if (std::none_of(seenNormals.begin(), seenNormals.end(), [&](Vec3 o) { return dot(o, n) > 0.9999f; })) {
                    seenNormals.push_back(n);
                    sum += n;
                }
            }
            Vec3 move{};
            const float length2 = dot(sum, sum);
            if (!seenUvs.empty() && length2 > 1e-8f) {
                const Vec3 along = sum / std::sqrt(length2);
                float facing = 0.0f;
                for (const Vec3& n : seenNormals) facing += dot(along, n);
                facing /= float(seenNormals.size());
                move = along * (heights / float(seenUvs.size()) / std::max(facing, 0.5f));
            }
            moves_[first + p] = move;
        }
    }

    float edge_length2(std::uint32_t a, std::uint32_t b) const {
        const std::uint32_t pa = posOf_[a], pb = posOf_[b];
        const Vec3 d = positions_[std::max(pa, pb)] - positions_[std::min(pa, pb)];
        return dot(d, d);
    }
    // One order of all edges, the same from both triangles of an edge: that is what makes the splitting conform.
    std::uint8_t longest_of(const Triangle& t) const {
        std::uint8_t best = 0;
        float bestLength = -1.0f;
        std::uint64_t bestKey = 0;
        for (std::uint8_t e = 0; e < 3; ++e) {
            const std::uint32_t a = t.v[e], b = t.v[(e + 1) % 3];
            const float length = edge_length2(a, b);
            const std::uint64_t key = PairMap::key(posOf_[a], posOf_[b]);
            if (length > bestLength || (length == bestLength && key > bestKey)) {
                best = e;
                bestLength = length;
                bestKey = key;
            }
        }
        return best;
    }

    // How far the flat triangle, with its corners moved, is from the picture under it.
    void judge(Triangle& t) const {
        float u[3], v[3];
        for (std::size_t k = 0; k < 3; ++k) {
            u[k] = uv_u(t.v[k]);
            v[k] = uv_v(t.v[k]);
        }
        const float u0 = std::min({u[0], u[1], u[2]}), u1 = std::max({u[0], u[1], u[2]});
        const float v0 = std::min({v[0], v[1], v[2]}), v1 = std::max({v[0], v[1], v[2]});
        float span = 0.0f;
        for (std::size_t k = 0; k < 3; ++k) {
            const std::size_t j = (k + 1) % 3;
            span = std::max({span, std::fabs(u[j] - u[k]) * float(heights_.width()),
                             std::fabs(v[j] - v[k]) * float(heights_.height())});
        }
        const float scale = std::fabs(settings_.scale);
        const float longest = std::sqrt(edge_length2(t.v[t.longest], t.v[(t.longest + 1) % 3]));
        float error = 0.0f;
        if (span > kSampledSpan) {
            error = heights_.range(u0, v0, u1, v1) * scale;
        } else if (span > 0.0f) {
            const int n = std::clamp(int(std::ceil(span * 2.0f)), 2, kMaxLattice);
            const float h0 = heights_.sample(u[0], v[0]), h1 = heights_.sample(u[1], v[1]),
                        h2 = heights_.sample(u[2], v[2]);
            const float step = 1.0f / float(n);
            float worst = 0.0f;
            for (int i = 0; i <= n; ++i)
                for (int j = 0; i + j <= n; ++j) {
                    const float b = float(i) * step, c = float(j) * step, a = 1.0f - b - c;
                    const float h = heights_.sample(u[0] * a + u[1] * b + u[2] * c, v[0] * a + v[1] * b + v[2] * c);
                    worst = std::max(worst, std::fabs(h - (h0 * a + h1 * b + h2 * c)));
                }
            error = worst * scale;
        }
        const bool detail = error > target_ && span >= kFinestSpan;
        // A corner that had to move with other corners at its position (a seam): finer triangles keep that local.
        float apart = 0.0f;
        for (std::size_t k = 0; k < 3; ++k)
            apart = std::max(apart, std::fabs(dot(moves_[posOf_[t.v[k]]], normalize(normals_[t.v[k]])) - own(t.v[k])));
        const bool seam = apart > target_ && longest > std::max(4.0f * apart, 8.0f * target_);
        t.error = seam ? std::max(error, apart) : error;
        t.split = (detail || seam) && longest > extent_ * 4e-5f;
    }

    Result<void> measure(const std::vector<std::uint32_t>& dirty, const std::atomic<bool>* cancel) {
        return jobs::parallel_for("displacement errors", dirty.size(), 512, [&](const jobs::Chunk& chunk) {
            if (stop_asked(cancel)) return;
            for (std::size_t i = chunk.begin; i < chunk.end; ++i) judge(triangles_[dirty[i]]);
        });
    }

    std::uint32_t midpoint(std::uint32_t a, std::uint32_t b) {
        const auto [at, fresh] = vertexMids_.insert(PairMap::key(a, b), std::uint32_t(posOf_.size()));
        if (!fresh) return at;
        const std::uint32_t pa = posOf_[a], pb = posOf_[b];
        const auto [position, added] = positionMids_.insert(PairMap::key(pa, pb), std::uint32_t(positions_.size()));
        if (added) positions_.push_back((positions_[std::min(pa, pb)] + positions_[std::max(pa, pb)]) * 0.5f);
        posOf_.push_back(position);
        const Vec3 n = normals_[a] + normals_[b];
        normals_.push_back(dot(n, n) > 1e-12f ? normalize(n) : normals_[a]);
        uv0_.push_back({(uv0_[a].x + uv0_[b].x) * 0.5f, (uv0_[a].y + uv0_[b].y) * 0.5f});
        if (!uv1_.empty()) uv1_.push_back({(uv1_[a].x + uv1_[b].x) * 0.5f, (uv1_[a].y + uv1_[b].y) * 0.5f});
        if (!colors_.empty()) colors_.push_back(lerp_color(colors_[a], colors_[b]));
        if (!colors1_.empty()) colors1_.push_back(lerp_color(colors1_[a], colors1_[b]));
        return at;
    }

    // Splits the triangles that ask for it, worst first, with every neighbour their longest edge drags along.
    bool subdivide(std::uint64_t maxTriangles, std::vector<std::uint32_t>& dirty, bool& limited) {
        std::vector<std::uint32_t> wanted;
        for (std::size_t i = 0; i < triangles_.size(); ++i)
            if (triangles_[i].split) wanted.push_back(std::uint32_t(i));
        if (wanted.empty()) return false;
        std::sort(wanted.begin(), wanted.end(), [&](std::uint32_t a, std::uint32_t b) {
            const float ea = triangles_[a].error, eb = triangles_[b].error;
            return ea != eb ? ea > eb : a < b;
        });

        // The edges by position, and the triangles on each.
        PairMap edges;
        edges.reset(triangles_.size() * 2);
        std::vector<std::uint32_t> edgeOf(triangles_.size() * 3), head, next(triangles_.size() * 3), onEdge;
        for (std::size_t c = 0; c < triangles_.size() * 3; ++c) {
            const Triangle& t = triangles_[c / 3];
            const auto [e, added] =
                edges.insert(PairMap::key(posOf_[t.v[c % 3]], posOf_[t.v[(c + 1) % 3]]), std::uint32_t(head.size()));
            if (added) {
                head.push_back(kNone);
                onEdge.push_back(0);
            }
            edgeOf[c] = e;
            next[c] = head[e];
            head[e] = std::uint32_t(c);
            ++onEdge[e];
        }

        std::vector<std::uint8_t> marked(head.size(), 0);
        std::vector<std::uint32_t> stack, added;
        std::uint64_t count = triangles_.size();
        const std::uint64_t limit = std::min<std::uint64_t>(maxTriangles, clusters::kMaxSourceTriangles);
        bool any = false;
        for (const std::uint32_t first : wanted) {
            added.clear();
            std::uint64_t more = 0;
            stack.assign(1, edgeOf[std::size_t(first) * 3 + triangles_[first].longest]);
            while (!stack.empty()) {
                const std::uint32_t e = stack.back();
                stack.pop_back();
                if (marked[e]) continue;
                marked[e] = 1;
                added.push_back(e);
                more += onEdge[e];
                for (std::uint32_t c = head[e]; c != kNone; c = next[c]) {
                    const std::uint32_t l = edgeOf[std::size_t(c / 3) * 3 + triangles_[c / 3].longest];
                    if (!marked[l]) stack.push_back(l);
                }
            }
            if (count + more > limit) {
                for (const std::uint32_t e : added) marked[e] = 0;
                limited = true;
                break;
            }
            count += more;
            any = any || !added.empty();
        }
        if (!any) return false;

        vertexMids_.reset(wanted.size() * 2);
        positionMids_.reset(wanted.size() * 2);
        dirty.clear();
        const std::size_t before = triangles_.size();
        triangles_.reserve(std::size_t(count));
        for (std::size_t i = 0; i < before; ++i) {
            const Triangle t = triangles_[i];
            const bool cut[3] = {marked[edgeOf[i * 3]] != 0, marked[edgeOf[i * 3 + 1]] != 0,
                                 marked[edgeOf[i * 3 + 2]] != 0};
            if (!cut[0] && !cut[1] && !cut[2]) continue;
            // a-b is the longest edge (marked whenever another one is).
            const std::size_t l = t.longest;
            const std::uint32_t a = t.v[l], b = t.v[(l + 1) % 3], c = t.v[(l + 2) % 3];
            const bool cutBc = cut[(l + 1) % 3], cutCa = cut[(l + 2) % 3];
            const std::uint32_t m = midpoint(a, b);
            std::array<std::array<std::uint32_t, 3>, 4> made{};
            std::size_t n = 0;
            if (cutCa) {
                const std::uint32_t p = midpoint(c, a);
                made[n++] = {a, m, p};
                made[n++] = {p, m, c};
            } else {
                made[n++] = {a, m, c};
            }
            if (cutBc) {
                const std::uint32_t q = midpoint(b, c);
                made[n++] = {m, b, q};
                made[n++] = {m, q, c};
            } else {
                made[n++] = {m, b, c};
            }
            for (std::size_t k = 0; k < n; ++k) {
                Triangle child;
                child.v = made[k];
                child.part = t.part;
                child.longest = longest_of(child);
                const std::size_t at = k == 0 ? i : triangles_.size();
                if (k == 0) {
                    triangles_[i] = child;
                } else {
                    triangles_.push_back(child);
                }
                dirty.push_back(std::uint32_t(at));
            }
        }
        return true;
    }

    // ------------------------------------------------------------------------------------------------------- the result
    clusters::Source finish() {
        std::vector<std::uint8_t> used(posOf_.size(), 0);
        for (const Triangle& t : triangles_)
            for (const std::uint32_t v : t.v) used[v] = 1;

        // Smooth groups: the vertices of one position whose normals agreed before.
        std::vector<std::uint32_t> first(positions_.size(), kNone), link(posOf_.size(), kNone),
            group(posOf_.size(), kNone);
        for (std::uint32_t v = 0; v < posOf_.size(); ++v) {
            if (!used[v]) continue;
            const std::uint32_t p = posOf_[v];
            for (std::uint32_t o = first[p]; o != kNone; o = link[o])
                if (group[o] == o && dot(normalize(normals_[o]), normalize(normals_[v])) > 0.999f) {
                    group[v] = o;
                    break;
                }
            if (group[v] == kNone) group[v] = v;
            link[v] = first[p];
            first[p] = v;
        }
        std::vector<Vec3> moved(positions_.size());
        for (std::size_t p = 0; p < positions_.size(); ++p) moved[p] = positions_[p] + moves_[p];
        std::vector<Vec3> sums(posOf_.size());
        for (const Triangle& t : triangles_) {
            const Vec3 a = moved[posOf_[t.v[0]]];
            const Vec3 face = cross(moved[posOf_[t.v[1]]] - a, moved[posOf_[t.v[2]]] - a);
            for (const std::uint32_t v : t.v) sums[group[v]] += face;
        }

        clusters::Source out;
        std::vector<std::uint32_t> placed(posOf_.size(), kNone);
        std::vector<float> pos, nrm, uv;
        for (std::uint32_t v = 0; v < posOf_.size(); ++v) {
            if (!used[v]) continue;
            placed[v] = std::uint32_t(out.positions.size());
            const Vec3 p = moved[posOf_[v]];
            const Vec3 sum = sums[group[v]];
            const Vec3 n = dot(sum, sum) > 0.0f ? normalize(sum) : normalize(normals_[v]);
            out.positions.push_back(p);
            out.normals.push_back(n);
            out.uv0.push_back(uv0_[v]);
            if (!uv1_.empty()) out.uv1.push_back(uv1_[v]);
            if (!colors_.empty()) out.colors.push_back(colors_[v]);
            if (!colors1_.empty()) out.colors1.push_back(colors1_[v]);
            pos.insert(pos.end(), {p.x, p.y, p.z});
            nrm.insert(nrm.end(), {n.x, n.y, n.z});
            uv.insert(uv.end(), {uv0_[v].x, uv0_[v].y});
        }
        for (std::uint32_t part = 0; part < parts_.size(); ++part) {
            clusters::SourcePart p = parts_[part];
            p.firstIndex = std::uint32_t(out.indices.size());
            for (const Triangle& t : triangles_)
                if (t.part == part)
                    for (const std::uint32_t v : t.v) out.indices.push_back(placed[v]);
            p.indexCount = std::uint32_t(out.indices.size()) - p.firstIndex;
            out.parts.push_back(std::move(p));
        }
        std::vector<float> tangents;
        mesh_attributes::compute_tangents(pos, nrm, uv, out.indices, tangents);
        out.tangents.resize(out.positions.size());
        for (std::size_t i = 0; i < out.tangents.size(); ++i)
            out.tangents[i] = {tangents[i * 4], tangents[i * 4 + 1], tangents[i * 4 + 2], tangents[i * 4 + 3]};
        return out;
    }

    const clusters::Source& source_;
    const Heights& heights_;
    const Settings& settings_;
    const float target_;
    float extent_ = 1.0f;

    std::vector<Vec3> positions_, moves_;  // by position
    std::vector<std::uint32_t> posOf_;     // by vertex
    std::vector<Vec3> normals_;
    std::vector<Vec2> uv0_, uv1_;
    std::vector<std::uint32_t> colors_, colors1_;
    std::vector<std::uint8_t> used_;  // by source vertex: a triangle has it
    std::vector<Triangle> triangles_;
    std::vector<clusters::SourcePart> parts_;
    PairMap vertexMids_, positionMids_;
};

void add_bytes(Sha256& hash, const void* data, std::size_t size) {
    const std::uint64_t length = size;
    hash.update(&length, sizeof length);
    hash.update(data, size);
}

std::string settings_text(const Settings& s) {
    return std::format("v{};{};{};{};{:08x};{:08x};{:08x};{:08x};{:08x};", kVersion, mesh_key(s.mesh),
                       fs::normalize(s.map), s.channel, std::bit_cast<std::uint32_t>(s.scale),
                       std::bit_cast<std::uint32_t>(s.middle), std::bit_cast<std::uint32_t>(s.error),
                       std::bit_cast<std::uint32_t>(s.uvScaleX), std::bit_cast<std::uint32_t>(s.uvScaleY));
}

std::uint64_t limit_of(const Options& options) {
    return options.maxTriangles ? options.maxTriangles : kDefaultTriangles;
}

struct FreeGltf {
    void operator()(cgltf_data* data) const { cgltf_free(data); }
};

// The model parsed and its buffers loaded: what the key and the geometry are made from.
struct Model {
    std::unique_ptr<cgltf_data, FreeGltf> data;
    std::vector<std::uint8_t> bytes;
};

// What of a model moves its vertices: a skin or morph targets. Empty for one that stands still.
std::string moves(const cgltf_data& data) {
    for (cgltf_size n = 0; n < data.nodes_count; ++n) {
        const cgltf_node& node = data.nodes[n];
        if (!node.mesh) continue;
        const char* const name = node.mesh->name ? node.mesh->name : "?";
        if (node.skin) return std::format("it is skinned (mesh '{}')", name);
        for (cgltf_size p = 0; p < node.mesh->primitives_count; ++p)
            if (node.mesh->primitives[p].targets_count > 0)
                return std::format("it has morph targets (mesh '{}')", name);
    }
    return {};
}

Result<Model> open_model(const std::string& mesh, const ImportLimits& limits, bool buffers = true) {
    Model model;
    auto bytes = fs::read_bytes(mesh);
    if (!bytes) return bytes.error();
    model.bytes = std::move(*bytes);
    if (auto fit = gltf_check_limits(model.bytes.data(), model.bytes.size(), mesh, limits); !fit) return fit.error();
    cgltf_options options{};
    gltf_use_fs(options);
    cgltf_data* parsed = nullptr;
    if (cgltf_parse(&options, model.bytes.data(), model.bytes.size(), &parsed) != cgltf_result_success)
        return make_error("cannot parse '" + mesh + "'", "The file must be a valid glTF 2.0 (.gltf or .glb) file.");
    model.data.reset(parsed);
    // Clusters take a skinned model, and a relief does not: its vertices are moved once, in one pose.
    std::string why = moves(*parsed);
    if (why.empty()) why = clusters::detail::reason_of(*parsed).why;
    if (!why.empty())
        return make_error(
            mesh + " cannot be displaced: " + why,
            "Displacement maps are for static meshes. Remove the map from its MeshRenderer, or use a mesh "
            "that stands still.");
    if (!buffers) return model;
    if (auto sizes = gltf_check_buffer_sizes(parsed, mesh); !sizes) return sizes.error();
    if (cgltf_load_buffers(&options, parsed, mesh.c_str()) != cgltf_result_success)
        return make_error("cannot load the buffers of '" + mesh + "'",
                          "External .bin files must sit next to the .gltf and inside the project.");
    return model;
}

Result<std::vector<std::uint8_t>> read_map(const Settings& settings, const ImportLimits& limits) {
    if (!fs::exists(settings.map))
        return make_error("there is no displacement map '" + settings.map + "' (displacementMap of " + settings.mesh +
                              ")",
                          "Give the project path of a picture, or clear displacementMap.");
    const std::int64_t size = fs::file_size(settings.map);
    if (size > 0)
        if (auto fit = check_import_limit(limits, ImportLimit::FileBytes, std::uint64_t(size), settings.map); !fit)
            return fit.error();
    return fs::read_bytes(settings.map);
}

}  // namespace

bool finite_fields(const MeshRenderer& renderer) {
    return std::isfinite(renderer.displacementScale) && std::isfinite(renderer.displacementMiddle) &&
           std::isfinite(renderer.displacementError) && std::isfinite(renderer.uvScale.x) &&
           std::isfinite(renderer.uvScale.y);
}

std::optional<Settings> settings_of(const MeshRenderer& renderer) {
    if (renderer.displacementMap.empty() || !finite_fields(renderer) || renderer.displacementScale == 0.0f)
        return std::nullopt;
    const std::string mesh = renderer.mesh.empty() ? std::string("cube") : renderer.mesh;
    if (!is_primitive(mesh) && !is_model(mesh)) return std::nullopt;
    Settings s;
    s.mesh = mesh_key(mesh);
    s.map = fs::normalize(renderer.displacementMap);
    s.channel = std::clamp(int(renderer.displacementChannel), 0, 3);
    s.scale = std::clamp(renderer.displacementScale, -100.0f, 100.0f);
    s.middle = std::clamp(renderer.displacementMiddle, 0.0f, 1.0f);
    s.error = std::clamp(renderer.displacementError, 0.0f, 100.0f);
    s.uvScaleX = std::clamp(renderer.uvScale.x, -1024.0f, 1024.0f);
    s.uvScaleY = std::clamp(renderer.uvScale.y, -1024.0f, 1024.0f);
    return s;
}

float target_error(const Settings& settings) {
    const float chosen = settings.error > 0.0f ? settings.error : std::fabs(settings.scale) * 0.01f;
    return std::max(chosen, 1e-5f);
}

std::string name_of(const Settings& settings) {
    return std::string(kNamePrefix) + sha256_hex(settings_text(settings)).substr(0, 32);
}

bool is_name(std::string_view name) { return name.starts_with(kNamePrefix); }

std::string cache_path(std::string_view name) {
    if (is_name(name)) name.remove_prefix(kNamePrefix.size());
    return ".factoria/cache/displacement/" + std::string(name) + ".fclu";
}

void touch_cache_file(const std::string& file) {
    std::error_code ec;
    std::filesystem::last_write_time(fs::os_path(fs::resolve(file)), std::filesystem::file_time_type::clock::now(), ec);
}

namespace {

void settings_under(const Json& j, const TypeInfo& type, bool collidersOnly, std::vector<Settings>& out) {
    if (j.is_object()) {
        const auto found = j.find("MeshRenderer");
        bool wanted = found != j.end() && found->is_object() && found->contains("displacementMap");
        if (wanted && collidersOnly) {
            const auto collider = j.find("Collider3D");
            wanted = collider != j.end() && collider->is_object() && collider->contains("displaced") &&
                     (*collider)["displaced"] == true;
        }
        if (wanted) {
            MeshRenderer renderer;
            if (object_patch_from_json(type, &renderer, *found))
                if (const auto settings = settings_of(renderer)) out.push_back(*settings);
        }
    }
    if (j.is_object() || j.is_array())
        for (const Json& value : j) settings_under(value, type, collidersOnly, out);
}

}  // namespace

std::vector<Settings> settings_in(const Json& document, bool collidersOnly) {
    if (!feature_on(player_features(), Feature::Mesh3D)) return {};
    std::vector<Settings> out;
    ensure_builtin_components();
    if (const TypeInfo* type = TypeRegistry::global().of<MeshRenderer>())
        settings_under(document, *type, collidersOnly, out);
    return out;
}

float collision_error(const Settings& settings) { return std::clamp(std::fabs(settings.scale) * 0.25f, 0.005f, 0.05f); }

namespace {

// The pairs the project's scene and prefab files name. One that this misses is baked again when it is needed.
std::vector<std::string> project_pair_names() {
    std::vector<std::string> out;
    for (const std::string& file : fs::list("", true)) {
        if (!file.ends_with(".scene.json") && !file.ends_with(".prefab.json")) continue;
        const auto text = fs::read_text(file);
        if (!text || text->find("displacementMap") == std::string::npos) continue;
        const Json doc = Json::parse(*text, nullptr, false);
        if (doc.is_discarded()) continue;
        for (const Settings& settings : settings_in(doc, false)) out.push_back(name_of(settings));
    }
    return out;
}

}  // namespace

std::size_t prune_cache(std::uint64_t limit, const std::vector<std::string>& keep) {
    if (!feature_on(player_features(), Feature::Mesh3D)) return 0;
    const std::string folder = std::filesystem::path(cache_path("x")).parent_path().generic_string();
    struct File {
        std::int64_t used;
        std::string path;
        std::uint64_t bytes;
    };
    std::vector<File> files;
    std::uint64_t total = 0;
    std::error_code ec;
    for (std::filesystem::directory_iterator it(fs::os_path(fs::resolve(folder)), ec), end; !ec && it != end;
         it.increment(ec)) {
        if (it->path().extension() != ".fclu") continue;
        const std::string path = folder + "/" + fs::path_to_utf8(it->path().filename());
        const std::int64_t size = fs::file_size(path);
        if (size < 0) continue;
        total += std::uint64_t(size);
        files.push_back({fs::modified_time(path), path, std::uint64_t(size)});
    }
    if (total <= limit) return 0;  // the project's files are read only when something has to go
    std::vector<std::string> held = project_pair_names();
    held.insert(held.end(), keep.begin(), keep.end());
    std::erase_if(files, [&](const File& f) {
        return std::any_of(held.begin(), held.end(),
                           [&](const std::string& name) { return cache_path(name) == f.path; });
    });
    std::sort(files.begin(), files.end(),
              [](const File& a, const File& b) { return a.used != b.used ? a.used < b.used : a.path < b.path; });
    std::size_t removed = 0;
    for (const File& f : files) {
        if (total <= limit) break;
        std::error_code e;
        if (fs::remove_file(fs::os_path(fs::resolve(f.path)), e) && !e) {
            total -= f.bytes;
            ++removed;
        }
    }
    return removed;
}

std::string packed_path(std::string_view name) {
    if (is_name(name)) name.remove_prefix(kNamePrefix.size());
    return std::string(kPackedFolder) + std::string(name) + ".fclu";
}

bool material_moves_vertices(const std::string& materialPath) {
    if (materialPath.empty()) return false;
    const auto text = fs::read_text(materialPath);
    if (!text) return false;
    const Json doc = Json::parse(*text, nullptr, false);
    if (!doc.is_object()) return false;
    if (const auto mode = doc.find("mode"); mode != doc.end() && mode->is_string() && *mode == "full") return true;
    const auto shader = doc.find("shader");
    if (shader == doc.end() || !shader->is_string()) return false;
    const auto code = fs::read_text(fs::normalize(shader->get<std::string>()));
    if (!code) return false;
    // The words of the code, without comments: "void" "vertex" "(" in a row is the hook.
    std::string previous, before;
    const std::string& s = *code;
    for (std::size_t i = 0; i < s.size();) {
        const char c = s[i];
        if (c == '/' && i + 1 < s.size() && s[i + 1] == '/') {
            while (i < s.size() && s[i] != '\n') ++i;
            continue;
        }
        if (c == '/' && i + 1 < s.size() && s[i + 1] == '*') {
            const std::size_t end = s.find("*/", i + 2);
            i = end == std::string::npos ? s.size() : end + 2;
            continue;
        }
        if (c == ' ' || c == '\t' || c == '\r' || c == '\n') {
            ++i;
            continue;
        }
        auto word = [](char w) {
            return (w >= 'a' && w <= 'z') || (w >= 'A' && w <= 'Z') || (w >= '0' && w <= '9') || w == '_';
        };
        std::size_t end = i + 1;
        if (word(c))
            while (end < s.size() && word(s[end])) ++end;
        std::string token = s.substr(i, end - i);
        if (token == "(" && previous == "vertex" && before == "void") return true;
        before = std::move(previous);
        previous = std::move(token);
        i = end;
    }
    return false;
}

Result<clusters::Source> displace(const clusters::Source& source, const GrayImage16& height, const Settings& settings,
                                  std::uint64_t maxTriangles, Stats* stats, const std::atomic<bool>* cancel) {
    if (!feature_on(player_features(), Feature::Mesh3D))
        return feature_unavailable_error("a displaced mesh", Feature::Mesh3D, "the displacement map of the mesh");
    if (height.empty() || height.samples.size() != std::size_t(height.width) * std::size_t(height.height))
        return make_error("'" + settings.map + "' has no pixels", "Use a picture of at least 1 x 1.");
    const Heights heights(height);
    Displacer displacer(source, heights, settings);
    return displacer.run(maxTriangles, stats, cancel);
}

Result<void> can_displace(const std::string& mesh, const ImportLimits& limits) {
    if (is_primitive(mesh)) return {};
    if (!is_model(mesh))
        return make_error("'" + mesh + "' cannot be displaced: it is not a primitive or a glTF model",
                          "Meshes made at run time take no displacement map.");
    const auto model = open_model(mesh, limits, false);
    if (!model) return model.error();
    return {};
}

std::string source_warning(const clusters::Source& source) {
    if (source.uv0.empty())
        return "The mesh has no UVs, so the map is read at one point and the surface only moves evenly. Give the mesh "
               "UVs.";
    if (source.normals.size() != source.positions.size()) return {};
    std::vector<std::uint32_t> order(source.positions.size());
    std::iota(order.begin(), order.end(), 0u);
    const auto at = [&](std::uint32_t v) {
        const Vec3& p = source.positions[v];
        return std::tuple(p.x, p.y, p.z);
    };
    std::sort(order.begin(), order.end(), [&](std::uint32_t a, std::uint32_t b) { return at(a) < at(b); });
    for (std::size_t i = 0, first = 0; i < order.size(); ++i) {
        if (at(order[i]) != at(order[first])) first = i;
        const Vec3 a = source.normals[order[first]], b = source.normals[order[i]];
        if (dot(a, b) < -0.999f * std::sqrt(dot(a, a) * dot(b, b)) && dot(a, a) > 0.0f && dot(b, b) > 0.0f)
            return "Two sides of the mesh share their points with opposite normals, so those points do not move and "
                   "the relief is flat there. Give the surface one side (a double-sided material draws both) or a "
                   "thickness.";
    }
    return {};
}

Result<clusters::Source> read_source(const std::string& mesh, const ImportLimits& limits) {
    if (!feature_on(player_features(), Feature::Mesh3D))
        return feature_unavailable_error("a displaced mesh", Feature::Mesh3D, "the displacement map of the mesh");
    if (is_primitive(mesh)) return primitive_source(to_lower(mesh));
    if (!is_model(mesh))
        return make_error("'" + mesh + "' cannot be displaced: it is not a primitive or a glTF model",
                          "Meshes made at run time take no displacement map.");
    auto model = open_model(mesh, limits);
    if (!model) return model.error();
    cgltf_data* data = model->data.get();
    if (auto packed = gltf_decode_compressed(data, mesh, limits); !packed) return packed.error();
    if (auto sound = gltf_check(data, mesh); !sound) return sound.error();
    return clusters::detail::source_of(*data, nullptr);
}

Result<GrayImage16> read_height(const Settings& settings, const ImportLimits& limits) {
    const auto bytes = read_map(settings, limits);
    if (!bytes) return bytes.error();
    return decode_channel16(bytes->data(), bytes->size(), settings.channel, limits, settings.map);
}

Result<clusters::Key> content_key(const Settings& settings, const Options& options, std::uint32_t builder) {
    Sha256 hash;
    hash.update(std::format("displaced {} {} {} {};", clusters::kFileVersion, builder, clusters::kPageBytes,
                            limit_of(options)));
    hash.update(settings_text(settings));
    if (!is_primitive(settings.mesh)) {
        const auto model = open_model(settings.mesh, options.limits);
        if (!model) return model.error();
        const clusters::Key mesh = clusters::detail::content_key(model->bytes, *model->data);
        add_bytes(hash, mesh.data(), mesh.size());
    }
    const auto map = read_map(settings, options.limits);
    if (!map) return map.error();
    add_bytes(hash, map->data(), map->size());
    return hash.finish();
}

Result<Baked> bake(const Settings& settings, const Options& options) {
    if (!feature_on(player_features(), Feature::Mesh3D))
        return feature_unavailable_error("a displaced mesh", Feature::Mesh3D, "the displacement map of the mesh");
    const auto key = content_key(settings, options);
    if (!key) return key.error();
    const auto height = read_height(settings, options.limits);
    if (!height) return height.error();
    auto source = read_source(settings.mesh, options.limits);
    if (!source) return source.error();
    if (const std::string why = source_warning(*source); !why.empty())
        FA_WARN("assets", "{}: displacementMap '{}': {}", settings.mesh, settings.map, why);
    Baked out;
    out.key = *key;
    auto moved = displace(*source, *height, settings, limit_of(options), &out.stats, options.cancel);
    if (!moved) return moved.error();
    *source = {};
    clusters::BuildOptions build;
    build.cancel = options.cancel;
    auto built = clusters::build(*moved, build);
    if (!built) return make_error(settings.mesh + ": " + built.error().message, built.error().hint);
    *moved = {};
    auto written = clusters::write_cluster_file(*built, *key);
    if (!written) return make_error(settings.mesh + ": " + written.error().message, written.error().hint);
    out.bytes = std::move(*written);
    return out;
}

clusters::Reader memory_reader(const std::vector<std::uint8_t>& bytes) {
    return [&bytes](std::uint64_t offset, std::uint64_t n) -> Result<std::vector<std::uint8_t>> {
        if (offset > bytes.size() || n > bytes.size() - offset)
            return make_error("the cluster file ends too soon", "Make it again.");
        return std::vector<std::uint8_t>(bytes.begin() + std::ptrdiff_t(offset),
                                         bytes.begin() + std::ptrdiff_t(offset + n));
    };
}

namespace {

// Once per folder: a cache that cannot be written would say so for every mesh and every frame that asks again.
void warn_unwritten(const std::string& file, const std::string& why) {
    static std::mutex lock;
    static std::set<std::string> folders;
    const std::string folder = file.substr(0, file.find_last_of('/'));
    const std::lock_guard held(lock);
    if (folders.insert(folder).second)
        FA_WARN("assets",
                "{}: a displaced mesh could not be written there ({}). It is used from memory and made again each time "
                "it is needed. Hint: check that the folder can be written and the disk has room.",
                folder, why);
}

}  // namespace

Result<CacheResult> bake_to_cache(const Settings& settings, const Options& options) {
    if (!feature_on(player_features(), Feature::Mesh3D))
        return feature_unavailable_error("a displaced mesh", Feature::Mesh3D, "the displacement map of the mesh");
    CacheResult out;
    out.file = cache_path(name_of(settings));
    const auto key = content_key(settings, options);
    if (!key) return key.error();
    if (fs::exists(out.file)) {
        const std::int64_t size = fs::file_size(out.file);
        const clusters::Reader read = [&](std::uint64_t offset, std::uint64_t n) {
            return fs::read_range(out.file, offset, n);
        };
        const auto info = clusters::read_cluster_info(read, size < 0 ? 0 : std::uint64_t(size), out.file);
        if (info && info->key == *key) {
            bool whole = true;
            for (std::uint32_t p = 0; whole && p < info->pages.size(); ++p)
                whole = bool(clusters::read_cluster_page(read, *info, p, out.file));
            if (whole) {
                touch_cache_file(out.file);
                out.fileBytes = info->fileBytes;
                out.triangles = info->sourceTriangles;
                return out;
            }
        }
    }
    auto baked = bake(settings, options);
    if (!baked) return baked.error();
    out.built = true;
    out.fileBytes = baked->bytes.size();
    out.triangles = baked->stats.triangles;
    out.stats = baked->stats;
    if (auto saved = fs::write_bytes(out.file, baked->bytes.data(), baked->bytes.size()); !saved) {
        out.unwritten = saved.error().message;
        warn_unwritten(out.file, out.unwritten);
        out.bytes = std::make_shared<const std::vector<std::uint8_t>>(std::move(baked->bytes));
        return out;
    }
    if (options.cacheBytes > 0) {
        std::vector<std::string> keep = options.keep;
        keep.push_back(name_of(settings));
        prune_cache(options.cacheBytes, keep);
    }
    return out;
}

Result<clusters::Source> decode_cut(const clusters::Reader& read, const clusters::FileInfo& info, float maxError,
                                    std::string_view name) {
    if (!feature_on(player_features(), Feature::Mesh3D))
        return feature_unavailable_error("a displaced mesh", Feature::Mesh3D, "the displacement map of the mesh");
    std::vector<std::vector<std::uint32_t>> byPage(info.pages.size());
    for (const std::uint32_t c : clusters::cut_at(info, maxError))
        if (info.slots[c].page < byPage.size()) byPage[info.slots[c].page].push_back(c);
    std::vector<std::vector<std::uint32_t>> byPart(info.parts.size());
    clusters::Source out;
    std::unordered_map<std::string, std::uint32_t> seen;
    std::string key;
    std::vector<std::uint32_t> local;
    for (std::uint32_t page = 0; page < byPage.size(); ++page) {
        if (byPage[page].empty()) continue;
        const auto bytes = clusters::read_cluster_page(read, info, page, name);
        if (!bytes) return bytes.error();
        for (const std::uint32_t c : byPage[page]) {
            const auto d = clusters::decode_cluster(info, *bytes, c);
            if (!d) return d.error();
            if (d->part >= byPart.size())
                return make_error(std::string(name) + ": a cluster names a part the file does not have",
                                  "Delete the file and bake it again.");
            local.clear();
            for (std::size_t i = 0; i < d->positions.size(); ++i) {
                key.clear();
                auto add = [&](const auto& value) { key.append(reinterpret_cast<const char*>(&value), sizeof value); };
                add(d->part);
                add(d->positions[i]);
                add(d->normals[i]);
                // The two sides of a mirrored UV seam differ only in this. A source vertex that two clusters share
                // decodes to the same bits.
                if (!d->tangents.empty()) add(d->tangents[i]);
                if (!d->uv0.empty()) add(d->uv0[i]);
                if (!d->uv1.empty()) add(d->uv1[i]);
                if (!d->colors.empty()) add(d->colors[i]);
                if (!d->colors1.empty()) add(d->colors1[i]);
                if (!d->joints.empty()) add(d->joints[i]);
                if (!d->weights.empty()) add(d->weights[i]);
                const auto [at, fresh] = seen.try_emplace(key, std::uint32_t(out.positions.size()));
                if (fresh) {
                    out.positions.push_back(d->positions[i]);
                    out.normals.push_back(d->normals[i]);
                    if (!d->tangents.empty()) out.tangents.push_back(d->tangents[i]);
                    if (!d->uv0.empty()) out.uv0.push_back(d->uv0[i]);
                    if (!d->uv1.empty()) out.uv1.push_back(d->uv1[i]);
                    if (!d->colors.empty()) out.colors.push_back(d->colors[i]);
                    if (!d->colors1.empty()) out.colors1.push_back(d->colors1[i]);
                    if (!d->joints.empty()) out.joints.push_back(d->joints[i]);
                    if (!d->weights.empty()) out.weights.push_back(d->weights[i]);
                }
                local.push_back(at->second);
            }
            for (const std::uint8_t i : d->triangles) byPart[d->part].push_back(local[i]);
        }
    }
    for (std::size_t p = 0; p < byPart.size(); ++p) {
        clusters::SourcePart part = info.parts[p];
        part.firstIndex = std::uint32_t(out.indices.size());
        part.indexCount = std::uint32_t(byPart[p].size());
        out.indices.insert(out.indices.end(), byPart[p].begin(), byPart[p].end());
        out.parts.push_back(std::move(part));
    }
    out.jointCount = info.joints;
    if (out.indices.empty()) return make_error(std::string(name) + ": the file is empty", "Bake it again.");
    return out;
}

Result<clusters::Source> decode_cut_file(const std::string& file, float maxError) {
    if (!feature_on(player_features(), Feature::Mesh3D))
        return feature_unavailable_error("a displaced mesh", Feature::Mesh3D, "the displacement map of the mesh");
    const std::int64_t size = fs::file_size(file);
    const clusters::Reader read = [&](std::uint64_t offset, std::uint64_t n) {
        return fs::read_range(file, offset, n);
    };
    const auto info = clusters::read_cluster_info(read, size < 0 ? 0 : std::uint64_t(size), file);
    if (!info) return info.error();
    return decode_cut(read, *info, maxError, file);
}

float error_for_budget(const clusters::FileInfo& info, std::uint64_t budget) {
    std::vector<float> steps{0.0f};
    for (const clusters::Group& g : info.groups) steps.push_back(g.error);
    std::sort(steps.begin(), steps.end());
    steps.erase(std::unique(steps.begin(), steps.end()), steps.end());
    auto triangles = [&](float error) {
        std::uint64_t n = 0;
        for (const std::uint32_t c : clusters::cut_at(info, error)) n += info.clusters[c].triangleCount;
        return n;
    };
    std::size_t low = 0, high = steps.size() - 1;  // the coarser the error, the fewer triangles
    while (low < high) {
        const std::size_t mid = (low + high) / 2;
        if (triangles(steps[mid]) <= budget) {
            high = mid;
        } else {
            low = mid + 1;
        }
    }
    return steps[low];
}

Result<std::shared_ptr<const MeshGeometry>> geometry(const Settings& settings, float maxError, const Options& options,
                                                     bool exportedGame) {
    const std::string name = name_of(settings);
    std::string file = packed_path(name);
    std::shared_ptr<const std::vector<std::uint8_t>> held;  // the file's bytes, when the cache could not take them
    if (exportedGame) {
        if (!fs::exists(file))
            return make_error("the game's package has no '" + file + "'",
                              "Export the game again: an export packs the file of every displaced mesh that a scene or "
                              "a prefab collides with.");
    } else {
        const auto made = bake_to_cache(settings, options);
        if (!made) return made.error();
        file = made->file;
        held = made->bytes;
    }
    const std::int64_t size = held ? std::int64_t(held->size()) : fs::file_size(file);
    const clusters::Reader read =
        held ? memory_reader(*held)
             : clusters::Reader([&](std::uint64_t offset, std::uint64_t n) { return fs::read_range(file, offset, n); });
    const auto info = clusters::read_cluster_info(read, size < 0 ? 0 : std::uint64_t(size), file);
    if (!info) return info.error();
    if (!(maxError > 0.0f))
        maxError = std::max(collision_error(settings), error_for_budget(*info, kCollisionTriangles));
    const auto cut = decode_cut(read, *info, maxError, file);
    if (!cut) return cut.error();
    auto out = std::make_shared<MeshGeometry>();
    std::unordered_map<std::string, std::uint32_t> welded;  // by the bits of the position
    std::vector<std::uint32_t> local(cut->positions.size());
    for (std::size_t i = 0; i < cut->positions.size(); ++i) {
        const std::string key(reinterpret_cast<const char*>(&cut->positions[i]), sizeof(Vec3));
        const auto [at, fresh] = welded.try_emplace(key, std::uint32_t(out->positions.size()));
        if (fresh) out->positions.push_back(cut->positions[i]);
        local[i] = at->second;
    }
    for (const std::uint32_t i : cut->indices) out->indices.push_back(local[i]);
    out->bmin = out->bmax = out->positions.front();
    for (const Vec3& p : out->positions) {
        out->bmin = min(out->bmin, p);
        out->bmax = max(out->bmax, p);
    }
    return std::shared_ptr<const MeshGeometry>(std::move(out));
}

}  // namespace fa::displacement
