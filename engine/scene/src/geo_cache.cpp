// Reader of .fageo geometry caches (fa/scene/geo_cache.h). Every number of a file is checked before it sizes an
// allocation or indexes anything: a damaged or hostile cache is an error, never a crash.
#include "fa/scene/geo_cache.h"

#include <algorithm>
#include <cmath>
#include <cstring>

#include "fa/core/compress.h"
#include "fa/core/fs.h"

namespace fa {

namespace {

namespace fmt = geo_cache_format;

// Little-endian numbers from a byte range. Reading past the end sets `ok` to false and gives zeros.
struct Cursor {
    std::span<const std::uint8_t> data;
    std::size_t at = 0;
    bool ok = true;

    std::size_t left() const { return data.size() - at; }
    const std::uint8_t* take(std::size_t n) {
        if (!ok || n > left()) {
            ok = false;
            return nullptr;
        }
        const std::uint8_t* p = data.data() + at;
        at += n;
        return p;
    }
    std::uint64_t le(int bytes) {
        const std::uint8_t* p = take(static_cast<std::size_t>(bytes));
        std::uint64_t v = 0;
        if (p)
            for (int i = 0; i < bytes; ++i) v |= std::uint64_t(p[i]) << (8 * i);
        return v;
    }
    std::uint8_t u8() { return static_cast<std::uint8_t>(le(1)); }
    std::uint16_t u16() { return static_cast<std::uint16_t>(le(2)); }
    std::uint32_t u32() { return static_cast<std::uint32_t>(le(4)); }
    std::uint64_t u64() { return le(8); }
    float f32() {
        const std::uint32_t bits = u32();
        float v;
        std::memcpy(&v, &bits, 4);
        return v;
    }
    double f64() {
        const std::uint64_t bits = u64();
        double v;
        std::memcpy(&v, &bits, 8);
        return v;
    }
    Vec3 vec3() {
        const float x = f32(), y = f32(), z = f32();
        return {x, y, z};
    }
    std::string str() {
        const std::size_t n = u16();
        if (n > fmt::kMaxNameBytes) ok = false;
        const std::uint8_t* p = take(n);
        return p ? std::string(reinterpret_cast<const char*>(p), n) : std::string();
    }
    // A column-major 3x4 matrix.
    Mat4 transform() {
        Mat4 m;
        for (int c = 0; c < 4; ++c)
            for (int r = 0; r < 3; ++r) m.at(c, r) = f32();
        return m;
    }
};

bool finite(Vec3 v) { return std::isfinite(v.x) && std::isfinite(v.y) && std::isfinite(v.z); }

bool finite(const Mat4& m) {
    for (float v : m.m)
        if (!std::isfinite(v)) return false;
    return true;
}

// Number `i` of `count` numbers stored byte plane by byte plane (all the low bytes first).
std::uint32_t plane_value(const std::uint8_t* planes, std::size_t count, std::size_t i, int bytes) {
    std::uint32_t v = 0;
    for (int b = 0; b < bytes; ++b) v |= std::uint32_t(planes[std::size_t(b) * count + i]) << (8 * b);
    return v;
}

std::uint32_t unzigzag(std::uint32_t v) { return (v >> 1) ^ (0u - (v & 1u)); }

// `count` f32 values in byte planes into `out`; false when one is not finite.
bool read_floats(const std::uint8_t* planes, std::size_t count, float* out) {
    bool ok = true;
    for (std::size_t i = 0; i < count; ++i) {
        const std::uint32_t bits = plane_value(planes, count, i, 4);
        float v;
        std::memcpy(&v, &bits, 4);
        if (!std::isfinite(v)) {
            ok = false;
            v = 0.0f;
        }
        out[i] = v;
    }
    return ok;
}

Vec3 octahedral(std::int32_t a, std::int32_t b) {
    float x = std::max(-1.0f, float(a) / 32767.0f);
    float y = std::max(-1.0f, float(b) / 32767.0f);
    const float z = 1.0f - std::fabs(x) - std::fabs(y);
    if (z < 0.0f) {
        const float fx = (1.0f - std::fabs(y)) * (x >= 0.0f ? 1.0f : -1.0f);
        const float fy = (1.0f - std::fabs(x)) * (y >= 0.0f ? 1.0f : -1.0f);
        x = fx;
        y = fy;
    }
    const float length = std::sqrt(x * x + y * y + z * z);
    return {x / length, y / length, z / length};
}

std::int32_t signed16(std::uint32_t v) { return static_cast<std::int32_t>(v & 0xffffu) - ((v & 0x8000u) ? 65536 : 0); }

constexpr std::uint64_t kGeometryHeader = 24, kTopologyHeader = 16, kSubmeshBytes = 12;

std::uint64_t max_geometry_bytes(std::uint64_t vertices) { return kGeometryHeader + vertices * (12 + 4 + 12); }

std::uint64_t max_topology_bytes(std::uint64_t vertices, std::uint64_t indices) {
    return kTopologyHeader + std::uint64_t(fmt::kMaxMaterials) * kSubmeshBytes + indices * 4 + vertices * (8 + 16);
}

}  // namespace

Error GeoCache::error(const std::string& what) const {
    return make_error(path_ + ": " + what,
                      "The cache is damaged or was made by another version: import the source file again "
                      "(assets.import with \"overwrite\": true).");
}

Result<std::vector<std::uint8_t>> GeoCache::read(std::uint64_t offset, std::uint64_t size) const {
    if (memory_) {
        if (offset > memory_->size() || size > memory_->size() - offset) return error("the data ends early");
        const auto begin = memory_->begin() + static_cast<std::ptrdiff_t>(offset);
        return std::vector<std::uint8_t>(begin, begin + static_cast<std::ptrdiff_t>(size));
    }
    auto bytes = fs::read_range(path_, offset, size);
    if (bytes.ok() && bytes.value().size() != size) return error("the file ends early (truncated, or being rewritten)");
    return bytes;
}

Result<std::shared_ptr<const GeoCache>> GeoCache::open(std::string_view path) {
    std::shared_ptr<GeoCache> cache(new GeoCache());
    cache->path_ = std::string(path);
    return parse(std::move(cache));
}

Result<std::shared_ptr<const GeoCache>> GeoCache::open_bytes(std::vector<std::uint8_t> bytes, std::string_view label) {
    std::shared_ptr<GeoCache> cache(new GeoCache());
    cache->path_ = std::string(label);
    cache->memory_ = std::make_shared<const std::vector<std::uint8_t>>(std::move(bytes));
    return parse(std::move(cache));
}

Result<std::shared_ptr<const GeoCache>> GeoCache::parse(std::shared_ptr<GeoCache> cache) {
    GeoCache& c = *cache;
    std::vector<std::uint8_t> head;
    if (c.memory_) {
        if (c.memory_->size() >= fmt::kHeaderBytes)
            head.assign(c.memory_->begin(), c.memory_->begin() + fmt::kHeaderBytes);
    } else {
        // read_range answers only what the file has, and its error says what is wrong with the path.
        auto first = fs::read_range(c.path_, 0, fmt::kHeaderBytes);
        if (!first.ok()) return first.error();
        head = std::move(first.value());
    }
    if (head.size() < fmt::kHeaderBytes || std::memcmp(head.data(), fmt::kMagic, sizeof(fmt::kMagic)) != 0)
        return c.error("not a .fageo geometry cache");
    Cursor h{head};
    h.take(sizeof(fmt::kMagic));
    const std::uint32_t version = h.u32();
    const std::uint32_t flags = h.u32();
    const std::uint64_t fileSize = h.u64(), metaSize = h.u64(), tableOffset = h.u64();
    const std::uint32_t frameCount = h.u32(), trackCount = h.u32(), chunkCount = h.u32();
    h.u32();
    const float precision = h.f32();
    if (version != fmt::kVersion || flags != 0)
        return c.error("format version " + std::to_string(version) + " is not the one this engine reads (" +
                       std::to_string(fmt::kVersion) + ")");
    // A file on disk is not measured (in an APK that would read it whole): a shorter one fails to read its chunk table.
    if (fileSize < fmt::kHeaderBytes || (c.memory_ && fileSize != c.memory_->size()))
        return c.error("the file is not as long as its header says (truncated)");
    const std::uint64_t trackFrames = std::uint64_t(frameCount) * trackCount;
    if (frameCount == 0 || frameCount > fmt::kMaxFrames || trackCount == 0 || trackCount > fmt::kMaxTracks ||
        trackFrames > fmt::kMaxTrackFrames || chunkCount > trackFrames * 2)
        return c.error("impossible frame, track or chunk count");
    if (!(precision >= fmt::kMinPrecision && precision <= fmt::kMaxPrecision)) return c.error("impossible precision");
    const std::uint64_t tableBytes = std::uint64_t(chunkCount) * fmt::kChunkEntryBytes;
    // Every frame of a track takes at least 32 bytes of the frame table, so the counts are bounded by the file's size.
    if (metaSize > fileSize - fmt::kHeaderBytes || tableBytes > fileSize || tableOffset != fileSize - tableBytes ||
        tableOffset < fmt::kHeaderBytes + metaSize || metaSize < std::uint64_t(frameCount) * 8 + trackFrames * 32)
        return c.error("the tables do not fit in the file");

    auto meta = c.read(fmt::kHeaderBytes, metaSize);
    if (!meta.ok()) return meta.error();
    Cursor m{meta.value()};
    GeoCacheInfo& info = c.info_;
    info.precision = precision;
    info.times.resize(frameCount);
    for (std::uint32_t i = 0; i < frameCount; ++i) {
        info.times[i] = m.f64();
        if (!std::isfinite(info.times[i]) || (i > 0 && !(info.times[i] > info.times[i - 1])))
            return c.error("frame times must be finite and increasing");
    }
    c.frames_.resize(static_cast<std::size_t>(trackFrames));
    info.tracks.resize(trackCount);
    for (std::uint32_t t = 0; t < trackCount; ++t) {
        GeoCacheTrackInfo& track = info.tracks[t];
        track.name = m.str();
        const std::uint32_t materials = m.u16();
        if (materials == 0 || materials > fmt::kMaxMaterials) return c.error("impossible material count");
        for (std::uint32_t i = 0; i < materials && m.ok; ++i) track.materials.push_back(m.str());
        const std::uint32_t trackFlags = m.u32();
        track.maxVertices = m.u32();
        track.maxIndices = m.u32();
        track.boundsMin = m.vec3();
        track.boundsMax = m.vec3();
        if (!m.ok || (trackFlags & ~fmt::kAllTrackFlags) != 0 || track.maxVertices > fmt::kMaxVertices ||
            track.maxIndices > fmt::kMaxIndices || !finite(track.boundsMin) || !finite(track.boundsMax))
            return c.error("damaged track " + std::to_string(t));
        track.constantTopology = (trackFlags & fmt::kConstantTopology) != 0;
        track.hasNormals = (trackFlags & fmt::kNormals) != 0;
        track.hasUvs = (trackFlags & fmt::kUvs) != 0;
        track.hasColors = (trackFlags & fmt::kColors) != 0;
        track.hasVelocities = (trackFlags & fmt::kVelocities) != 0;
        const bool staticTransform = (trackFlags & fmt::kStaticTransform) != 0;
        const bool staticVisibility = (trackFlags & fmt::kStaticVisibility) != 0;
        const Mat4 transform = staticTransform ? m.transform() : Mat4();
        const bool visible = staticVisibility ? m.u8() != 0 : true;
        for (std::uint32_t f = 0; f < frameCount; ++f) {
            GeoCacheFrameRef& ref = c.frames_[std::size_t(t) * frameCount + f];
            ref.geometryChunk = m.u32();
            ref.topologyChunk = m.u32();
            ref.boundsMin = m.vec3();
            ref.boundsMax = m.vec3();
            ref.transform = staticTransform ? transform : m.transform();
            ref.visible = staticVisibility ? visible : m.u8() != 0;
            if (!m.ok || ref.geometryChunk >= chunkCount || ref.topologyChunk >= chunkCount || !finite(ref.boundsMin) ||
                !finite(ref.boundsMax) || !finite(ref.transform))
                return c.error("damaged frame table (track " + std::to_string(t) + ", frame " + std::to_string(f) +
                               ")");
        }
        info.boundsMin = t == 0 ? track.boundsMin : min(info.boundsMin, track.boundsMin);
        info.boundsMax = t == 0 ? track.boundsMax : max(info.boundsMax, track.boundsMax);
    }
    if (!m.ok || m.left() != 0) return c.error("the frame table has the wrong size");

    auto table = c.read(tableOffset, tableBytes);
    if (!table.ok()) return table.error();
    Cursor e{table.value()};
    c.chunks_.resize(chunkCount);
    for (std::uint32_t i = 0; i < chunkCount; ++i) {
        Chunk& chunk = c.chunks_[i];
        chunk.offset = e.u64();
        chunk.storedSize = e.u32();
        chunk.rawSize = e.u32();
        chunk.codec = e.u32();
        e.u32();
        const bool knownCodec = chunk.codec == std::uint32_t(Codec::Store) || chunk.codec == std::uint32_t(Codec::Zstd);
        if (!knownCodec || chunk.offset < fmt::kHeaderBytes + metaSize || chunk.offset > tableOffset ||
            chunk.storedSize > tableOffset - chunk.offset ||
            (chunk.codec == std::uint32_t(Codec::Store) && chunk.storedSize != chunk.rawSize))
            return c.error("damaged chunk " + std::to_string(i));
    }
    return std::shared_ptr<const GeoCache>(std::move(cache));
}

Result<std::vector<std::uint8_t>> GeoCache::read_chunk(std::uint32_t chunk, std::uint64_t maxRaw) const {
    const Chunk& entry = chunks_[chunk];
    // rawSize sizes the buffer: it is held to what the track can need.
    if (entry.rawSize > maxRaw || entry.storedSize > compress_bound(static_cast<Codec>(entry.codec), entry.rawSize))
        return error("chunk " + std::to_string(chunk) + " is larger than its track allows");
    auto stored = read(entry.offset, entry.storedSize);
    if (!stored.ok() || entry.codec == std::uint32_t(Codec::Store)) return stored;
    auto raw = decompress(static_cast<Codec>(entry.codec), stored.value(), entry.rawSize);
    if (!raw.ok()) return error("chunk " + std::to_string(chunk) + " does not decompress: " + raw.error().message);
    return raw;
}

Result<void> GeoCache::read_frame(std::size_t track, std::size_t frame, GeoCacheFrame& out) const {
    if (track >= info_.tracks.size() || frame >= info_.times.size())
        return make_error(path_ + ": no track " + std::to_string(track) + " frame " + std::to_string(frame),
                          "The cache has " + std::to_string(info_.tracks.size()) + " tracks and " +
                              std::to_string(info_.times.size()) + " frames, counted from 0.");
    const GeoCacheTrackInfo& info = info_.tracks[track];
    out.ref = this->frame(track, frame);

    auto topology = read_chunk(out.ref.topologyChunk, max_topology_bytes(info.maxVertices, info.maxIndices));
    if (!topology.ok()) return topology.error();
    Cursor t{topology.value()};
    const std::uint32_t vertices = t.u32(), indices = t.u32(), submeshes = t.u32(), attributes = t.u32();
    const std::uint64_t topologyBytes =
        kTopologyHeader + std::uint64_t(submeshes) * kSubmeshBytes + std::uint64_t(indices) * 4 +
        std::uint64_t(vertices) * (((attributes & fmt::kUvs) ? 8 : 0) + ((attributes & fmt::kColors) ? 16 : 0));
    if (!t.ok || vertices > info.maxVertices || indices > info.maxIndices || indices % 3 != 0 ||
        submeshes > info.materials.size() || (attributes & ~(fmt::kUvs | fmt::kColors)) != 0 ||
        topologyBytes != topology.value().size())
        return error("damaged topology of frame " + std::to_string(frame));
    out.submeshes.resize(submeshes);
    for (GeoCacheSubmesh& s : out.submeshes) {
        s.material = t.u32();
        s.start = t.u32();
        s.count = t.u32();
        if (s.material >= info.materials.size() || s.start % 3 != 0 || s.count % 3 != 0 || s.start > indices ||
            s.count > indices - s.start)
            return error("damaged submesh in frame " + std::to_string(frame));
    }
    out.indices.resize(indices);
    if (const std::uint8_t* planes = t.take(std::size_t(indices) * 4)) {
        std::uint32_t previous = 0;
        for (std::size_t i = 0; i < indices; ++i) {
            previous += unzigzag(plane_value(planes, indices, i, 4));
            if (previous >= vertices) return error("an index past the vertices in frame " + std::to_string(frame));
            out.indices[i] = previous;
        }
    }
    bool finiteValues = true;
    out.uvs.resize((attributes & fmt::kUvs) ? vertices : 0);
    if (!out.uvs.empty()) {
        std::vector<float> values(std::size_t(vertices) * 2);
        finiteValues = read_floats(t.take(values.size() * 4), values.size(), values.data()) && finiteValues;
        for (std::size_t i = 0; i < vertices; ++i) out.uvs[i] = {values[i * 2], values[i * 2 + 1]};
    }
    out.colors.resize((attributes & fmt::kColors) ? std::size_t(vertices) * 4 : 0);
    if (!out.colors.empty())
        finiteValues = read_floats(t.take(out.colors.size() * 4), out.colors.size(), out.colors.data()) && finiteValues;

    auto geometry = read_chunk(out.ref.geometryChunk, max_geometry_bytes(info.maxVertices));
    if (!geometry.ok()) return geometry.error();
    Cursor g{geometry.value()};
    const std::uint32_t count = g.u32(), streams = g.u32();
    const Vec3 origin = g.vec3();
    const float step = g.f32();
    const std::uint64_t geometryBytes =
        kGeometryHeader +
        std::uint64_t(count) * (12 + ((streams & fmt::kNormals) ? 4 : 0) + ((streams & fmt::kVelocities) ? 12 : 0));
    const bool originOk = std::fabs(origin.x) <= fmt::kMaxCoordinate && std::fabs(origin.y) <= fmt::kMaxCoordinate &&
                          std::fabs(origin.z) <= fmt::kMaxCoordinate;  // false for a NaN
    if (!g.ok || count != vertices || (streams & ~(fmt::kNormals | fmt::kVelocities)) != 0 || !originOk ||
        !(step >= fmt::kMinPrecision && step <= fmt::kMaxPrecision) || geometryBytes != geometry.value().size())
        return error("damaged geometry of frame " + std::to_string(frame));
    out.positions.resize(vertices);
    if (const std::uint8_t* planes = g.take(std::size_t(vertices) * 12)) {
        std::uint32_t q[3] = {0, 0, 0};
        for (std::size_t i = 0; i < vertices; ++i) {
            for (std::size_t a = 0; a < 3; ++a)
                q[a] += unzigzag(plane_value(planes, std::size_t(vertices) * 3, i * 3 + a, 4));
            out.positions[i] = {origin.x + float(q[0]) * step, origin.y + float(q[1]) * step,
                                origin.z + float(q[2]) * step};
        }
    }
    out.normals.resize((streams & fmt::kNormals) ? vertices : 0);
    if (!out.normals.empty()) {
        const std::uint8_t* planes = g.take(std::size_t(vertices) * 4);
        std::uint32_t a = 0, b = 0;
        for (std::size_t i = 0; i < vertices; ++i) {
            a += unzigzag(plane_value(planes, std::size_t(vertices) * 2, i * 2, 2));
            b += unzigzag(plane_value(planes, std::size_t(vertices) * 2, i * 2 + 1, 2));
            out.normals[i] = octahedral(signed16(a), signed16(b));
        }
    }
    out.velocities.resize((streams & fmt::kVelocities) ? vertices : 0);
    if (!out.velocities.empty()) {
        std::vector<float> values(std::size_t(vertices) * 3);
        finiteValues = read_floats(g.take(values.size() * 4), values.size(), values.data()) && finiteValues;
        for (std::size_t i = 0; i < vertices; ++i)
            out.velocities[i] = {values[i * 3], values[i * 3 + 1], values[i * 3 + 2]};
    }
    if (!finiteValues) return error("a value that is not a number in frame " + std::to_string(frame));
    return {};
}

GeoCacheSample GeoCache::sample(double time) const {
    const std::vector<double>& times = info_.times;
    const std::size_t last = times.size() - 1;
    if (!(time > times.front())) return {0, 0, 0.0f};
    if (time >= times.back()) return {last, last, 0.0f};
    const std::size_t next =
        static_cast<std::size_t>(std::upper_bound(times.begin(), times.end(), time) - times.begin());
    const double a = times[next - 1], b = times[next];
    return {next - 1, next, static_cast<float>((time - a) / (b - a))};
}

}  // namespace fa
