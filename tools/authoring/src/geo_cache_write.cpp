#include "fa/authoring/geo_cache_write.h"

#include <algorithm>
#include <cmath>
#include <cstring>

#include "fa/core/compress.h"
#include "fa/core/hash.h"

namespace fa {

namespace {

namespace fmt = geo_cache_format;

using Bytes = std::vector<std::uint8_t>;

void put(Bytes& out, std::uint64_t v, int bytes) {
    for (int i = 0; i < bytes; ++i) out.push_back(static_cast<std::uint8_t>(v >> (8 * i)));
}
void put32(Bytes& out, std::uint32_t v) { put(out, v, 4); }
void putf(Bytes& out, float v) {
    std::uint32_t bits;
    std::memcpy(&bits, &v, 4);
    put32(out, bits);
}
void putd(Bytes& out, double v) {
    std::uint64_t bits;
    std::memcpy(&bits, &v, 8);
    put(out, bits, 8);
}
void put3(Bytes& out, Vec3 v) {
    putf(out, v.x);
    putf(out, v.y);
    putf(out, v.z);
}
void put_string(Bytes& out, const std::string& s) {
    put(out, s.size(), 2);
    out.insert(out.end(), s.begin(), s.end());
}
void put_transform(Bytes& out, const Mat4& m) {
    for (int c = 0; c < 4; ++c)
        for (int r = 0; r < 3; ++r) putf(out, m.at(c, r));
}

// Byte planes: the low byte of every value, then the next one... Small values leave long runs of zeros.
void put_planes(Bytes& out, const std::vector<std::uint32_t>& values, int bytes) {
    for (int b = 0; b < bytes; ++b)
        for (std::uint32_t v : values) out.push_back(static_cast<std::uint8_t>(v >> (8 * b)));
}

std::uint32_t zigzag(std::uint32_t v) { return (v << 1) ^ (0u - (v >> 31)); }
std::uint32_t zigzag16(std::uint32_t v) { return ((v << 1) ^ (0u - ((v >> 15) & 1u))) & 0xffffu; }

void put_floats(Bytes& out, const std::vector<float>& values) {
    std::vector<std::uint32_t> bits(values.size());
    for (std::size_t i = 0; i < values.size(); ++i) {
        const float v = std::isfinite(values[i]) ? values[i] : 0.0f;
        std::memcpy(&bits[i], &v, 4);
    }
    put_planes(out, bits, 4);
}

void octahedral(const float* n, std::int32_t& a, std::int32_t& b) {
    const float sum = std::fabs(n[0]) + std::fabs(n[1]) + std::fabs(n[2]);
    float x = 0.0f, y = 0.0f;
    if (std::isfinite(sum) && sum > 0.0f) {
        x = n[0] / sum;
        y = n[1] / sum;
        if (n[2] < 0.0f) {
            const float fx = (1.0f - std::fabs(y)) * (x >= 0.0f ? 1.0f : -1.0f);
            const float fy = (1.0f - std::fabs(x)) * (y >= 0.0f ? 1.0f : -1.0f);
            x = fx;
            y = fy;
        }
    }
    a = static_cast<std::int32_t>(std::lround(std::clamp(x, -1.0f, 1.0f) * 32767.0f));
    b = static_cast<std::int32_t>(std::lround(std::clamp(y, -1.0f, 1.0f) * 32767.0f));
}

}  // namespace

Result<void> GeoCacheWriter::begin(std::vector<double> times, std::vector<GeoCacheTrackDesc> tracks, float precision) {
    const std::uint64_t frameCount = times.size(), trackCount = tracks.size();
    if (frameCount == 0 || trackCount == 0 || frameCount > fmt::kMaxFrames || trackCount > fmt::kMaxTracks ||
        frameCount * trackCount > fmt::kMaxTrackFrames)
        return make_error("A geometry cache holds 1 to " + std::to_string(fmt::kMaxFrames) + " frames of 1 to " +
                              std::to_string(fmt::kMaxTracks) + " meshes, " + std::to_string(fmt::kMaxTrackFrames) +
                              " mesh frames at most; this one has " + std::to_string(frameCount) + " frames of " +
                              std::to_string(trackCount) + " meshes",
                          "Import a shorter frame range or a lower sampling rate.");
    for (std::size_t i = 0; i < times.size(); ++i)
        if (!std::isfinite(times[i]) || (i > 0 && !(times[i] > times[i - 1])))
            return make_error("Frame times of a geometry cache must be finite and increasing");
    if (!(precision >= fmt::kMinPrecision && precision <= fmt::kMaxPrecision))
        return make_error("The precision of a geometry cache is a distance in metres from 1e-7 to 1000");
    for (GeoCacheTrackDesc& desc : tracks) {
        if (desc.materials.empty()) desc.materials.push_back("default");
        if (desc.transforms.empty()) desc.transforms.push_back(Mat4());
        if (desc.visible.empty()) desc.visible.push_back(true);
        if (desc.name.size() > fmt::kMaxNameBytes) desc.name.resize(fmt::kMaxNameBytes);
        if (desc.materials.size() > fmt::kMaxMaterials)
            return make_error("Mesh '" + desc.name + "' has " + std::to_string(desc.materials.size()) +
                              " material slots; a geometry cache holds " + std::to_string(fmt::kMaxMaterials));
        for (std::string& m : desc.materials)
            if (m.size() > fmt::kMaxNameBytes) m.resize(fmt::kMaxNameBytes);
        if ((desc.transforms.size() != 1 && desc.transforms.size() != frameCount) ||
            (desc.visible.size() != 1 && desc.visible.size() != frameCount))
            return make_error("Mesh '" + desc.name + "': one transform and visibility per frame, or one for all");
        Track track;
        // What does not change is stored once.
        if (std::all_of(desc.transforms.begin(), desc.transforms.end(),
                        [&](const Mat4& m) { return std::memcmp(m.m, desc.transforms.front().m, sizeof(m.m)) == 0; })) {
            desc.transforms.resize(1);
            track.flags |= fmt::kStaticTransform;
        }
        if (std::all_of(desc.visible.begin(), desc.visible.end(), [&](bool v) { return v == desc.visible.front(); })) {
            desc.visible.resize(1);
            track.flags |= fmt::kStaticVisibility;
        }
        track.desc = std::move(desc);
        track.flags |= fmt::kConstantTopology;
        tracks_.push_back(std::move(track));
    }
    times_ = std::move(times);
    precision_ = precision;
    frames_.resize(static_cast<std::size_t>(frameCount * trackCount));
    // The header and frame table are written again at the end, with what the frames filled in; their size is known now.
    const Bytes placeholder(head_and_tables(0, 0).size(), 0);
    out_.write(reinterpret_cast<const char*>(placeholder.data()), static_cast<std::streamsize>(placeholder.size()));
    end_ = placeholder.size();
    if (!out_) return make_error("Cannot write the geometry cache", "Check the disk space and permissions.");
    return {};
}

std::vector<std::uint8_t> GeoCacheWriter::head_and_tables(std::uint64_t fileSize, std::uint64_t tableOffset) const {
    const std::size_t frameCount = times_.size();
    Bytes meta;
    for (double t : times_) putd(meta, t);
    for (std::size_t t = 0; t < tracks_.size(); ++t) {
        const Track& track = tracks_[t];
        put_string(meta, track.desc.name);
        put(meta, track.desc.materials.size(), 2);
        for (const std::string& m : track.desc.materials) put_string(meta, m);
        put32(meta, track.flags);
        put32(meta, track.maxVertices);
        put32(meta, track.maxIndices);
        put3(meta, track.boundsMin);
        put3(meta, track.boundsMax);
        const bool staticTransform = (track.flags & fmt::kStaticTransform) != 0;
        const bool staticVisibility = (track.flags & fmt::kStaticVisibility) != 0;
        if (staticTransform) put_transform(meta, track.desc.transforms.front());
        if (staticVisibility) meta.push_back(track.desc.visible.front() ? 1 : 0);
        for (std::size_t f = 0; f < frameCount; ++f) {
            const Frame& frame = frames_[t * frameCount + f];
            put32(meta, frame.geometry);
            put32(meta, frame.topology);
            put3(meta, frame.boundsMin);
            put3(meta, frame.boundsMax);
            if (!staticTransform) put_transform(meta, track.desc.transforms[f]);
            if (!staticVisibility) meta.push_back(track.desc.visible[f] ? 1 : 0);
        }
    }
    Bytes out(std::begin(fmt::kMagic), std::end(fmt::kMagic));
    put32(out, fmt::kVersion);
    put32(out, 0);
    put(out, fileSize, 8);
    put(out, meta.size(), 8);
    put(out, tableOffset, 8);
    put32(out, static_cast<std::uint32_t>(frameCount));
    put32(out, static_cast<std::uint32_t>(tracks_.size()));
    put32(out, static_cast<std::uint32_t>(chunks_.size()));
    put32(out, 0);
    putf(out, precision_);
    put32(out, 0);
    out.insert(out.end(), meta.begin(), meta.end());
    return out;
}

Result<std::uint32_t> GeoCacheWriter::add_chunk(const std::vector<std::uint8_t>& raw) {
    const std::string key = sha256_hex(raw.data(), raw.size());
    if (const auto it = seen_.find(key); it != seen_.end()) return it->second;
    CompressOptions options;
    options.codec = Codec::Zstd;
    options.level = 6;
    auto packed = compress(raw, options);
    if (!packed.ok()) return packed.error();
    const bool store = packed.value().size() >= raw.size();
    const Bytes& bytes = store ? raw : packed.value();
    Chunk chunk;
    chunk.offset = end_;
    chunk.storedSize = static_cast<std::uint32_t>(bytes.size());
    chunk.rawSize = static_cast<std::uint32_t>(raw.size());
    chunk.codec = static_cast<std::uint32_t>(store ? Codec::Store : Codec::Zstd);
    out_.write(reinterpret_cast<const char*>(bytes.data()), static_cast<std::streamsize>(bytes.size()));
    if (!out_) return make_error("Cannot write the geometry cache", "Check the disk space and permissions.");
    end_ += bytes.size();
    const auto number = static_cast<std::uint32_t>(chunks_.size());
    chunks_.push_back(chunk);
    seen_.emplace(key, number);
    return number;
}

Result<void> GeoCacheWriter::add(std::size_t trackIndex, std::size_t frameIndex, const GeoCacheMesh& mesh) {
    if (trackIndex >= tracks_.size() || frameIndex >= times_.size())
        return make_error("Geometry cache writer: no such mesh or frame");
    Track& track = tracks_[trackIndex];
    Frame& frame = frames_[trackIndex * times_.size() + frameIndex];
    const std::size_t vertices = mesh.positions.size() / 3, indices = mesh.indices.size();
    const auto where = [&] { return "Mesh '" + track.desc.name + "', frame " + std::to_string(frameIndex) + ": "; };
    if (frame.added) return make_error(where() + "written twice");
    if (vertices > fmt::kMaxVertices || indices > fmt::kMaxIndices)
        return make_error(where() + std::to_string(vertices) + " vertices and " + std::to_string(indices) +
                              " indices; a geometry cache holds " + std::to_string(fmt::kMaxVertices) +
                              " vertices and " + std::to_string(fmt::kMaxIndices) + " indices per mesh",
                          "Reduce the mesh in the program that made it, or split it into several objects.");
    const auto fits = [&](const std::vector<float>& a, std::size_t width) {
        return a.empty() || a.size() == vertices * width;
    };
    if (mesh.positions.size() % 3 != 0 || indices % 3 != 0 || !fits(mesh.normals, 3) || !fits(mesh.uvs, 2) ||
        !fits(mesh.colors, 4) || !fits(mesh.velocities, 3) || mesh.submeshes.size() > track.desc.materials.size())
        return make_error(where() + "the attribute arrays do not match its vertices");
    for (std::uint32_t i : mesh.indices)
        if (i >= vertices) return make_error(where() + "an index past the vertices");
    for (const GeoCacheSubmesh& s : mesh.submeshes)
        if (s.material >= track.desc.materials.size() || s.start % 3 != 0 || s.count % 3 != 0 || s.start > indices ||
            s.count > indices - s.start)
            return make_error(where() + "a submesh outside the indices or the material slots");

    // Topology and the attributes that rarely change.
    Bytes topology;
    put32(topology, static_cast<std::uint32_t>(vertices));
    put32(topology, static_cast<std::uint32_t>(indices));
    put32(topology, static_cast<std::uint32_t>(mesh.submeshes.size()));
    put32(topology, (mesh.uvs.empty() ? 0u : fmt::kUvs) | (mesh.colors.empty() ? 0u : fmt::kColors));
    for (const GeoCacheSubmesh& s : mesh.submeshes) {
        put32(topology, s.material);
        put32(topology, s.start);
        put32(topology, s.count);
    }
    {
        std::vector<std::uint32_t> deltas(indices);
        std::uint32_t previous = 0;
        for (std::size_t i = 0; i < indices; ++i) {
            deltas[i] = zigzag(mesh.indices[i] - previous);
            previous = mesh.indices[i];
        }
        put_planes(topology, deltas, 4);
    }
    // The flag holds while vertex count, submeshes and indices stay those of the first frame (uvs and colours may move).
    Bytes shape = topology;
    shape[12] = 0;  // the attribute flags are not part of it
    const std::string signature = sha256_hex(shape.data(), shape.size());
    if (track.signature.empty())
        track.signature = signature;
    else if (signature != track.signature)
        track.flags &= ~fmt::kConstantTopology;
    put_floats(topology, mesh.uvs);
    put_floats(topology, mesh.colors);

    // Positions, quantised to steps of `precision` from the frame's own corner; the rounding error is at most
    // precision * sqrt(3) / 2.
    Vec3 origin;
    for (std::size_t i = 0; i < vertices; ++i) {
        const Vec3 p{mesh.positions[i * 3], mesh.positions[i * 3 + 1], mesh.positions[i * 3 + 2]};
        const bool sane = std::fabs(p.x) <= fmt::kMaxCoordinate && std::fabs(p.y) <= fmt::kMaxCoordinate &&
                          std::fabs(p.z) <= fmt::kMaxCoordinate;  // false for a NaN
        if (!sane) return make_error(where() + "a position that is not a number or is further than 1e9 m");
        origin = i == 0 ? p : min(origin, p);
    }
    std::vector<std::uint32_t> quantised(vertices * 3);
    std::vector<Vec3> stored(vertices);
    std::uint32_t previous[3] = {0, 0, 0};
    for (std::size_t i = 0; i < vertices; ++i) {
        float decoded[3];
        double squared = 0.0;
        for (std::size_t a = 0; a < 3; ++a) {
            const float o = a == 0 ? origin.x : a == 1 ? origin.y : origin.z;
            const double steps = (double(mesh.positions[i * 3 + a]) - double(o)) / double(precision_);
            if (!(steps < 4294967295.0))
                return make_error(where() + "the mesh is too large for a precision of " + std::to_string(precision_) +
                                      " m",
                                  "Import with a larger \"precision\", or a smaller \"scale\".");
            const auto q = static_cast<std::uint32_t>(std::llround(std::max(0.0, steps)));
            quantised[i * 3 + a] = zigzag(q - previous[a]);
            previous[a] = q;
            decoded[a] = o + float(q) * precision_;
            const double d = double(decoded[a]) - double(mesh.positions[i * 3 + a]);
            squared += d * d;
        }
        stored[i] = {decoded[0], decoded[1], decoded[2]};
        maxError_ = std::max(maxError_, std::sqrt(squared));
    }
    Bytes geometry;
    put32(geometry, static_cast<std::uint32_t>(vertices));
    put32(geometry, (mesh.normals.empty() ? 0u : fmt::kNormals) | (mesh.velocities.empty() ? 0u : fmt::kVelocities));
    put3(geometry, origin);
    putf(geometry, precision_);
    put_planes(geometry, quantised, 4);
    if (!mesh.normals.empty()) {
        std::vector<std::uint32_t> packed(vertices * 2);
        std::uint32_t pa = 0, pb = 0;
        for (std::size_t i = 0; i < vertices; ++i) {
            std::int32_t a = 0, b = 0;
            octahedral(&mesh.normals[i * 3], a, b);
            packed[i * 2] = zigzag16((static_cast<std::uint32_t>(a) - pa) & 0xffffu);
            packed[i * 2 + 1] = zigzag16((static_cast<std::uint32_t>(b) - pb) & 0xffffu);
            pa = static_cast<std::uint32_t>(a);
            pb = static_cast<std::uint32_t>(b);
        }
        put_planes(geometry, packed, 2);
    }
    put_floats(geometry, mesh.velocities);

    auto topologyChunk = add_chunk(topology);
    if (!topologyChunk.ok()) return topologyChunk.error();
    auto geometryChunk = add_chunk(geometry);
    if (!geometryChunk.ok()) return geometryChunk.error();
    frame.topology = topologyChunk.value();
    frame.geometry = geometryChunk.value();
    frame.added = true;

    const Mat4& transform = track.desc.transforms[track.desc.transforms.size() == 1 ? 0 : frameIndex];
    for (std::size_t i = 0; i < vertices; ++i) {
        const Vec3 p = transform.transform_point(stored[i]);
        frame.boundsMin = i == 0 ? p : min(frame.boundsMin, p);
        frame.boundsMax = i == 0 ? p : max(frame.boundsMax, p);
    }
    if (vertices > 0) {
        track.boundsMin = track.anyVertex ? min(track.boundsMin, frame.boundsMin) : frame.boundsMin;
        track.boundsMax = track.anyVertex ? max(track.boundsMax, frame.boundsMax) : frame.boundsMax;
        track.anyVertex = true;
    }
    track.maxVertices = std::max(track.maxVertices, static_cast<std::uint32_t>(vertices));
    track.maxIndices = std::max(track.maxIndices, static_cast<std::uint32_t>(indices));
    track.flags |= (mesh.normals.empty() ? 0u : fmt::kNormals) | (mesh.uvs.empty() ? 0u : fmt::kUvs) |
                   (mesh.colors.empty() ? 0u : fmt::kColors) | (mesh.velocities.empty() ? 0u : fmt::kVelocities);
    return {};
}

Result<GeoCacheWriteReport> GeoCacheWriter::finish() {
    for (std::size_t t = 0; t < tracks_.size(); ++t)
        for (std::size_t f = 0; f < times_.size(); ++f)
            if (!frames_[t * times_.size() + f].added)
                return make_error("Geometry cache writer: mesh '" + tracks_[t].desc.name + "' lacks frame " +
                                  std::to_string(f));
    Bytes table;
    for (const Chunk& chunk : chunks_) {
        put(table, chunk.offset, 8);
        put32(table, chunk.storedSize);
        put32(table, chunk.rawSize);
        put32(table, chunk.codec);
        put32(table, 0);
    }
    out_.write(reinterpret_cast<const char*>(table.data()), static_cast<std::streamsize>(table.size()));
    const std::uint64_t tableOffset = end_;
    end_ += table.size();
    const Bytes head = head_and_tables(end_, tableOffset);
    out_.seekp(0);
    out_.write(reinterpret_cast<const char*>(head.data()), static_cast<std::streamsize>(head.size()));
    out_.seekp(0, std::ios::end);
    out_.flush();
    if (!out_) return make_error("Cannot write the geometry cache", "Check the disk space and permissions.");
    GeoCacheWriteReport report;
    report.bytes = end_;
    report.chunks = static_cast<std::uint32_t>(chunks_.size());
    report.maxError = maxError_;
    bool any = false;
    for (const Track& track : tracks_) {
        if (!track.anyVertex) continue;
        report.boundsMin = any ? min(report.boundsMin, track.boundsMin) : track.boundsMin;
        report.boundsMax = any ? max(report.boundsMax, track.boundsMax) : track.boundsMax;
        any = true;
    }
    return report;
}

}  // namespace fa
