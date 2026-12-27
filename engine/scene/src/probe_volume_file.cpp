#include "probe_volume_file.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <map>
#include <utility>

#include "fa/scene/lightmap_manifest.h"

namespace fa {

namespace {

// ---- half floats ----------------------------------------------------------------------------------------------------------------------

constexpr float kHalfMax = 65504.0f;
constexpr std::uint32_t kMaxLatticeCoordinate = 1u << 28;
constexpr std::size_t kMaxVolumeId = 4096;

std::uint16_t to_half(float f) {
    if (!(std::fabs(f) <= kHalfMax)) f = f > 0 ? kHalfMax : (f < 0 ? -kHalfMax : 0.0f);
    std::uint32_t x = 0;
    std::memcpy(&x, &f, 4);
    const std::uint32_t sign = (x >> 16) & 0x8000u;
    const std::int32_t exp = std::int32_t((x >> 23) & 0xffu) - 127 + 15;
    std::uint32_t mant = x & 0x7fffffu;
    if (exp <= 0) {
        if (exp < -10) return std::uint16_t(sign);
        mant |= 0x800000u;
        const int shift = 14 - exp;
        std::uint32_t half = mant >> shift;
        const std::uint32_t rest = mant & ((1u << shift) - 1u), mid = 1u << (shift - 1);
        if (rest > mid || (rest == mid && (half & 1u) != 0)) ++half;
        return std::uint16_t(sign | half);
    }
    std::uint32_t half = (std::uint32_t(exp) << 10) | (mant >> 13);
    const std::uint32_t rest = mant & 0x1fffu;
    if (rest > 0x1000u || (rest == 0x1000u && (half & 1u) != 0)) ++half;
    return std::uint16_t(sign | std::min(half, std::uint32_t(0x7bff)));
}

float from_half(std::uint16_t h) {
    const int exp = (h >> 10) & 31, mant = h & 1023;
    const float v = exp == 0 ? std::ldexp(float(mant), -24) : std::ldexp(float(mant + 1024), exp - 25);
    return (h & 0x8000u) != 0 ? -v : v;
}

// ---- little endian ------------------------------------------------------------------------------------------------------------------

struct Writer {
    std::vector<std::uint8_t>& out;
    void u8(std::uint32_t v) { out.push_back(std::uint8_t(v & 0xffu)); }
    void u16(std::uint32_t v) {
        u8(v);
        u8(v >> 8);
    }
    void u32(std::uint32_t v) {
        u16(v);
        u16(v >> 16);
    }
    void u64(std::uint64_t v) {
        u32(std::uint32_t(v & 0xffffffffu));
        u32(std::uint32_t(v >> 32));
    }
    void i32(std::int32_t v) { u32(std::uint32_t(v)); }
    void f32(float f) {
        std::uint32_t v = 0;
        std::memcpy(&v, &f, 4);
        u32(v);
    }
    void f64(double d) {
        std::uint64_t v = 0;
        std::memcpy(&v, &d, 8);
        u64(v);
    }
    void half(float f) { u16(to_half(f)); }
    void patch(std::size_t at, std::uint64_t v, int bytes) {
        for (int i = 0; i < bytes; ++i) out[at + std::size_t(i)] = std::uint8_t((v >> (8 * i)) & 0xffu);
    }
};

struct In {
    const std::uint8_t* p;
    std::size_t size, at = 0;
    bool ok = true;      // false once a read ran past the end
    bool finite = true;  // false once a number was not finite
    std::size_t left() const { return at <= size ? size - at : 0; }
    std::uint32_t bytes(int n) {
        if (left() < std::size_t(n)) {
            ok = false;
            return 0;
        }
        std::uint32_t v = 0;
        for (int i = 0; i < n; ++i) v |= std::uint32_t(p[at + std::size_t(i)]) << (8 * i);
        at += std::size_t(n);
        return v;
    }
    std::uint32_t u8() { return bytes(1); }
    std::uint32_t u16() { return bytes(2); }
    std::uint32_t u32() { return bytes(4); }
    std::uint64_t u64() {
        const std::uint64_t lo = u32();
        return lo | (std::uint64_t(u32()) << 32);
    }
    std::int32_t i32() { return std::int32_t(u32()); }
    float f32() {
        const std::uint32_t v = u32();
        float f = 0;
        std::memcpy(&f, &v, 4);
        if (!std::isfinite(f)) finite = false;
        return f;
    }
    double f64() {
        const std::uint64_t v = u64();
        double d = 0;
        std::memcpy(&d, &v, 8);
        if (!std::isfinite(d)) finite = false;
        return d;
    }
    float half() {
        const std::uint32_t h = u16();
        if (((h >> 10) & 31u) == 31u) finite = false;
        return from_half(std::uint16_t(h));
    }
    ProbeCell cell() {
        ProbeCell c{};
        for (std::int32_t& v : c) v = i32();
        return c;
    }
};

Error bad_file(const std::string& file, const std::string& what) {
    return make_error("light probe file " + file + ": " + what, "Bake the lightmaps again (lightmap.bake).");
}

std::uint64_t probe_record_bytes(std::size_t sets, bool skySeparate) {
    return 12 + 1 + 1 + 6 + std::uint64_t(sets) * 27 * 2 + (skySeparate ? 18 : 0) + kProbeDepthFloats * 2;
}
constexpr std::uint64_t kBrickRecordBytes = 12 + 1 + kProbeBrickProbes * 2;

bool brick_less(const ProbeBrick& a, const ProbeBrick& b) {
    if (a.at != b.at) return probe_cell_less(a.at, b.at);
    return a.level < b.level;
}

// The world cell (x, z) that holds the centre of a brick.
std::pair<std::int32_t, std::int32_t> brick_cell(const ProbeVolumeData& v, const ProbeBrick& b) {
    if (!(v.cellSize > 0)) return {0, 0};
    const double step = double(v.minSpacing), half = 1.5 * double(1 << b.level);
    const double x = (double(b.at[0]) + double(kProbeLatticeShift) + half) * step;
    const double z = (double(b.at[2]) + double(kProbeLatticeShift) + half) * step;
    auto index = [&](double at, double origin) {
        return std::int32_t(std::clamp(std::floor((at - origin) / v.cellSize), -1000000.0, 1000000.0));
    };
    return {index(x, v.cellOriginX), index(z, v.cellOriginZ)};
}

// One chunk: the probes its bricks use (in probe order), then the bricks, which point into that list.
ProbeChunkInfo write_chunk(std::vector<std::uint8_t>& out, const ProbeVolumeData& v,
                           const std::vector<std::size_t>& bricks) {
    std::vector<std::uint32_t> used;
    used.reserve(bricks.size() * kProbeBrickProbes);
    for (std::size_t b : bricks) used.insert(used.end(), v.bricks[b].probes.begin(), v.bricks[b].probes.end());
    std::sort(used.begin(), used.end());
    used.erase(std::unique(used.begin(), used.end()), used.end());

    Writer w{out};
    const std::size_t start = out.size(), sets = v.sets();
    for (std::uint32_t i : used) {
        for (std::int32_t c : v.cells[i]) w.i32(c);
        w.u8(v.levels[i]);
        w.u8(v.valid[i] != 0 ? 1 : 0);
        w.half(v.offsets[i].x);
        w.half(v.offsets[i].y);
        w.half(v.offsets[i].z);
        for (std::size_t s = 0; s < sets; ++s)
            for (const Vec3& c : v.sh[std::size_t(i) * sets + s].c) {
                w.half(c.x);
                w.half(c.y);
                w.half(c.z);
            }
        if (v.skySeparate)
            for (float s : v.sky[i]) w.half(s);
        for (int k = 0; k < kProbeDepthFloats; ++k)
            w.half(v.depth[std::size_t(i) * kProbeDepthFloats + std::size_t(k)]);
    }
    for (std::size_t b : bricks) {
        const ProbeBrick& brick = v.bricks[b];
        for (std::int32_t c : brick.at) w.i32(c);
        w.u8(brick.level);
        for (std::uint32_t p : brick.probes)
            w.u16(std::uint32_t(std::lower_bound(used.begin(), used.end(), p) - used.begin()));
    }
    ProbeChunkInfo info;
    info.bricks = std::uint32_t(bricks.size());
    info.probes = std::uint32_t(used.size());
    info.offset = start;
    info.size = out.size() - start;
    info.checksum = lightmap_hash_bytes(kLightmapHashSeed, out.data() + start, out.size() - start);
    return info;
}

}  // namespace

std::uint64_t probe_volume_file_bytes(std::size_t bricks, std::size_t probes, std::size_t sets, bool skySeparate) {
    // Clamped to far above any volume the limits allow, so the products cannot wrap.
    const std::uint64_t most = std::uint64_t(1) << 32;
    const std::uint64_t b = std::min<std::uint64_t>(bricks, most), p = std::min<std::uint64_t>(probes, most);
    const std::size_t s = std::min<std::size_t>(std::max<std::size_t>(1, sets), kMaxProbeHours);
    return p * probe_record_bytes(s, skySeparate) + b * kBrickRecordBytes;
}

Result<ProbeVolumeData> decode_probe_chunk(const ProbeVolumeData& header, const ProbeChunkInfo& chunk,
                                           const std::uint8_t* data, std::size_t size, const std::string& file) {
    const std::string where = "a chunk of volume '" + header.id + "'";
    const std::size_t sets = header.sets();
    if (chunk.probes > kMaxVolumeProbes || chunk.bricks > kMaxVolumeBricks || sets > kMaxProbeHours ||
        header.maxLevel < 0 || header.maxLevel > kMaxProbeLevel)
        return bad_file(file, where + " is over the limits");
    const std::uint64_t need = std::uint64_t(chunk.probes) * probe_record_bytes(sets, header.skySeparate) +
                               std::uint64_t(chunk.bricks) * kBrickRecordBytes;
    if (need != chunk.size || need != size) return bad_file(file, where + " has the wrong size");
    if (lightmap_hash_bytes(kLightmapHashSeed, data, size) != chunk.checksum)
        return bad_file(file, where + " does not match its checksum");

    ProbeVolumeData v = header;
    v.chunks.assign(1, chunk);
    const std::size_t probes = chunk.probes;
    v.cells.resize(probes);
    v.levels.resize(probes);
    v.valid.resize(probes);
    v.offsets.resize(probes);
    v.sh.assign(probes * sets, ShL2{});
    v.sky.clear();
    if (v.skySeparate) v.sky.resize(probes);
    v.depth.resize(probes * kProbeDepthFloats);
    In in{data, size};
    for (std::size_t i = 0; i < probes; ++i) {
        v.cells[i] = in.cell();
        for (std::int32_t c : v.cells[i])
            if (std::uint32_t(c < 0 ? -std::int64_t(c) : std::int64_t(c)) > kMaxLatticeCoordinate)
                return bad_file(file, where + " has a probe too far from the origin");
        if (i > 0 && !probe_cell_less(v.cells[i - 1], v.cells[i]))
            return bad_file(file, where + " lists its probes out of order");
        v.levels[i] = std::uint8_t(in.u8());
        if (v.levels[i] > header.maxLevel) return bad_file(file, where + " has a probe of a level that is not there");
        v.valid[i] = in.u8() != 0 ? 1 : 0;
        const float x = in.half(), y = in.half(), z = in.half();
        v.offsets[i] = {x, y, z};
        for (std::size_t s = 0; s < sets; ++s)
            for (Vec3& c : v.sh[i * sets + s].c) {
                const float r = in.half(), g = in.half(), b = in.half();
                c = {r, g, b};
            }
        if (v.skySeparate)
            for (float& s : v.sky[i]) s = in.half();
        for (int k = 0; k < kProbeDepthFloats; ++k) v.depth[i * kProbeDepthFloats + std::size_t(k)] = in.half();
    }
    v.bricks.resize(chunk.bricks);
    std::vector<std::uint8_t> used(probes, 0);
    for (ProbeBrick& brick : v.bricks) {
        brick.at = in.cell();
        brick.level = std::uint8_t(in.u8());
        if (brick.level > header.maxLevel) return bad_file(file, where + " has a brick of a level that is not there");
        for (int k = 0; k < kProbeBrickProbes; ++k) {
            const std::uint32_t p = in.u16();
            if (p >= probes) return bad_file(file, where + " has a brick that points at a probe it lacks");
            brick.probes[std::size_t(k)] = p;
            used[p] = 1;
            const int step = 1 << brick.level;
            const int at[3] = {k % kProbeBrickSide, (k / kProbeBrickSide) % kProbeBrickSide,
                               k / (kProbeBrickSide * kProbeBrickSide)};
            for (std::size_t a = 0; a < 3; ++a)
                if (std::int64_t(v.cells[p][a]) != std::int64_t(brick.at[a]) + std::int64_t(at[a]) * step)
                    return bad_file(file, where + " has a brick whose probes are not where its lattice says");
        }
    }
    if (!in.ok || !in.finite) return bad_file(file, where + " holds a number that is not finite");
    if (std::find(used.begin(), used.end(), 0) != used.end())
        return bad_file(file, where + " has a probe that no brick uses");
    v.find_bounds();
    return v;
}

namespace probe_file {

void write_volumes(std::vector<std::uint8_t>& out, const std::vector<ProbeVolumeData>& volumes, std::size_t countAt,
                   std::size_t headerSizeAt) {
    Writer w{out};
    struct Pending {
        const ProbeVolumeData* volume = nullptr;
        std::vector<std::vector<std::size_t>> bricks;  // per chunk
        std::vector<std::size_t> entries;              // where each chunk's offset, size and checksum go
    };
    std::vector<Pending> pending;
    for (const ProbeVolumeData& v : volumes) {
        if (!v.consistent() || pending.size() >= kMaxProbeVolumes) continue;
        std::map<std::pair<std::int32_t, std::int32_t>, std::vector<std::size_t>> cells;  // (z, x)
        for (std::size_t b = 0; b < v.bricks.size(); ++b) {
            const auto [x, z] = brick_cell(v, v.bricks[b]);
            cells[{z, x}].push_back(b);
        }
        const std::size_t idBytes = std::min(v.id.size(), kMaxVolumeId);
        w.u32(std::uint32_t(idBytes));
        out.insert(out.end(), v.id.begin(), v.id.begin() + std::ptrdiff_t(idBytes));
        w.f32(v.minSpacing);
        w.u32(std::uint32_t(v.maxLevel));
        w.u32(std::uint32_t(v.finestLevel));
        w.f32(v.intensity);
        w.f32(v.maxDistance);
        w.f64(v.cellSize);
        w.f64(v.cellOriginX);
        w.f64(v.cellOriginZ);
        w.u32((v.skySeparate ? 1u : 0u) | (v.linear ? 2u : 0u));
        w.u32(std::uint32_t(v.skySource));
        for (const Vec3& c : v.bakedSky.c) {
            w.f32(c.x);
            w.f32(c.y);
            w.f32(c.z);
        }
        w.u32(std::uint32_t(v.hours.size()));
        for (float h : v.hours) w.f32(h);
        w.u64(v.hash);
        w.u32(std::uint32_t(v.bricks.size()));
        w.u32(std::uint32_t(v.probe_count()));
        w.u32(std::uint32_t(cells.size()));
        Pending p;
        p.volume = &v;
        for (auto& [cell, bricks] : cells) {
            w.i32(cell.second);
            w.i32(cell.first);
            p.entries.push_back(out.size());
            w.u32(0);  // bricks
            w.u32(0);  // probes
            w.u64(0);  // offset
            w.u64(0);  // size
            w.u64(0);  // checksum
            p.bricks.push_back(std::move(bricks));
        }
        pending.push_back(std::move(p));
    }
    w.patch(countAt, pending.size(), 4);
    w.patch(headerSizeAt, out.size(), 8);
    for (const Pending& p : pending)
        for (std::size_t c = 0; c < p.bricks.size(); ++c) {
            const ProbeChunkInfo info = write_chunk(out, *p.volume, p.bricks[c]);
            const std::size_t at = p.entries[c];
            w.patch(at, info.bricks, 4);
            w.patch(at + 4, info.probes, 4);
            w.patch(at + 8, info.offset, 8);
            w.patch(at + 16, info.size, 8);
            w.patch(at + 24, info.checksum, 8);
        }
}

namespace {

// The chunks of one volume put together: every probe once, in probe order, and every brick, sorted as a layout sorts them.
Result<ProbeVolumeData> merge_chunks(const ProbeVolumeData& header, const std::vector<ProbeVolumeData>& parts,
                                     std::uint32_t bricks, std::uint32_t probes, const std::string& file) {
    const std::string where = "volume '" + header.id + "'";
    std::vector<std::pair<std::uint32_t, std::uint32_t>> all;  // (part, probe)
    for (std::size_t p = 0; p < parts.size(); ++p)
        for (std::size_t i = 0; i < parts[p].cells.size(); ++i) all.emplace_back(std::uint32_t(p), std::uint32_t(i));
    auto cell_of = [&](const std::pair<std::uint32_t, std::uint32_t>& a) -> const ProbeCell& {
        return parts[a.first].cells[a.second];
    };
    std::stable_sort(all.begin(), all.end(),
                     [&](const auto& a, const auto& b) { return probe_cell_less(cell_of(a), cell_of(b)); });
    ProbeVolumeData v = header;
    const std::size_t sets = v.sets();
    for (const auto& from : all) {
        if (!v.cells.empty() && v.cells.back() == cell_of(from)) continue;  // shared by two chunks
        const ProbeVolumeData& part = parts[from.first];
        const std::size_t i = from.second;
        v.cells.push_back(part.cells[i]);
        v.levels.push_back(part.levels[i]);
        v.valid.push_back(part.valid[i]);
        v.offsets.push_back(part.offsets[i]);
        for (std::size_t s = 0; s < sets; ++s) v.sh.push_back(part.sh[i * sets + s]);
        if (v.skySeparate) v.sky.push_back(part.sky[i]);
        const auto depth = part.depth.begin() + std::ptrdiff_t(i * kProbeDepthFloats);
        v.depth.insert(v.depth.end(), depth, depth + kProbeDepthFloats);
    }
    if (v.cells.size() != probes) return bad_file(file, where + " does not hold the probes it says");
    for (const ProbeVolumeData& part : parts) {
        for (ProbeBrick brick : part.bricks) {
            for (std::uint32_t& p : brick.probes)
                p = std::uint32_t(std::lower_bound(v.cells.begin(), v.cells.end(), part.cells[p], probe_cell_less) -
                                  v.cells.begin());
            v.bricks.push_back(brick);
        }
        v.chunks.insert(v.chunks.end(), part.chunks.begin(), part.chunks.end());
    }
    std::sort(v.bricks.begin(), v.bricks.end(), brick_less);
    for (std::size_t b = 1; b < v.bricks.size(); ++b)
        if (!brick_less(v.bricks[b - 1], v.bricks[b])) return bad_file(file, where + " lists a brick twice");
    if (v.bricks.size() != bricks || !v.consistent())
        return bad_file(file, where + " does not hold the bricks it says");
    v.find_bounds();
    return v;
}

}  // namespace

Result<std::vector<ProbeVolumeData>> read_volumes(const std::uint8_t* data, std::size_t size, std::size_t at,
                                                  std::uint32_t count, std::uint64_t headerBytes,
                                                  std::uint64_t fileBytes, bool directoryOnly,
                                                  const std::string& file) {
    if (count > kMaxProbeVolumes)
        return bad_file(file, "it lists " + std::to_string(count) + " volumes, over the limit of " +
                                  std::to_string(kMaxProbeVolumes));
    if (headerBytes > size || headerBytes > fileBytes || at > headerBytes)
        return bad_file(file, "its volume directory is cut short");
    In in{data, std::size_t(headerBytes), at};
    std::vector<ProbeVolumeData> out;
    std::uint64_t next = headerBytes;  // the chunks follow each other, so what is decoded is bounded by the file
    for (std::uint32_t n = 0; n < count; ++n) {
        ProbeVolumeData h;
        const std::uint32_t idLen = in.u32();
        if (!in.ok || idLen > kMaxVolumeId || idLen > in.left())
            return bad_file(file, "volume " + std::to_string(n) + " is cut short");
        h.id.assign(reinterpret_cast<const char*>(data + in.at), idLen);
        in.at += idLen;
        h.minSpacing = in.f32();
        const std::uint32_t maxLevel = in.u32(), finestLevel = in.u32();
        h.intensity = in.f32();
        h.maxDistance = in.f32();
        h.cellSize = in.f64();
        h.cellOriginX = in.f64();
        h.cellOriginZ = in.f64();
        const std::uint32_t flags = in.u32(), source = in.u32();
        for (Vec3& c : h.bakedSky.c) {
            const float r = in.f32(), g = in.f32(), b = in.f32();
            c = {r, g, b};
        }
        const std::uint32_t hourCount = in.u32();
        if (!in.ok || hourCount > kMaxProbeHours) return bad_file(file, "volume '" + h.id + "' lists too many hours");
        for (std::uint32_t i = 0; i < hourCount; ++i) {
            const float hour = in.f32();
            if (!(hour >= 0.0f && hour < 24.0f) || (!h.hours.empty() && !(hour > h.hours.back())))
                return bad_file(file, "volume '" + h.id + "' has hours that do not rise from 0 to under 24");
            h.hours.push_back(hour);
        }
        h.hash = in.u64();
        const std::uint32_t bricks = in.u32(), probes = in.u32(), chunks = in.u32();
        if (!in.ok || !in.finite || maxLevel > std::uint32_t(kMaxProbeLevel) || finestLevel > maxLevel ||
            !(h.minSpacing >= 0.01f && h.minSpacing <= 1000.0f) || !(h.maxDistance > 0.0f) || !(h.cellSize >= 0.0) ||
            source > std::uint32_t(ProbeSkySource::Environment) || bricks > kMaxVolumeBricks ||
            probes > kMaxVolumeProbes || chunks > bricks)
            return bad_file(file, "volume '" + h.id + "' has a header that cannot be used");
        h.maxLevel = int(maxLevel);
        h.finestLevel = int(finestLevel);
        h.skySeparate = (flags & 1u) != 0;
        h.linear = (flags & 2u) != 0;
        h.skySource = ProbeSkySource(source);
        std::vector<ProbeVolumeData> parts;
        std::uint64_t listed = 0;  // bricks of the chunks
        for (std::uint32_t c = 0; c < chunks; ++c) {
            ProbeChunkInfo info;
            info.cell[0] = in.i32();
            info.cell[1] = in.i32();
            info.bricks = in.u32();
            info.probes = in.u32();
            info.offset = in.u64();
            info.size = in.u64();
            info.checksum = in.u64();
            if (!in.ok || info.offset != next || info.size > fileBytes - next)
                return bad_file(file, "a chunk of volume '" + h.id + "' is not where the file says");
            next += info.size;
            if (directoryOnly) {
                if (info.probes > kMaxVolumeProbes || info.bricks > kMaxVolumeBricks ||
                    info.size != std::uint64_t(info.probes) * probe_record_bytes(h.sets(), h.skySeparate) +
                                     std::uint64_t(info.bricks) * kBrickRecordBytes)
                    return bad_file(file, "a chunk of volume '" + h.id + "' has the wrong size");
                listed += info.bricks;
                h.chunks.push_back(info);
                continue;
            }
            auto part = decode_probe_chunk(h, info, data + std::size_t(info.offset), std::size_t(info.size), file);
            if (!part) return part.error();
            parts.push_back(std::move(part.value()));
        }
        if (directoryOnly) {
            if (listed != bricks) return bad_file(file, "volume '" + h.id + "' does not hold the bricks it says");
            out.push_back(std::move(h));
            continue;
        }
        auto merged = merge_chunks(h, parts, bricks, probes, file);
        if (!merged) return merged.error();
        out.push_back(std::move(merged.value()));
    }
    if (in.at != headerBytes || next != fileBytes) return bad_file(file, "it has bytes that belong to nothing");
    return out;
}

}  // namespace probe_file

}  // namespace fa
