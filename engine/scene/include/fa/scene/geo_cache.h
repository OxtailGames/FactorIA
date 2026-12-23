// Geometry caches (.fageo): meshes whose vertices are stored for every frame (simulations, cloth, fluids, anything a
// skeleton cannot describe). This is the reader the games ship; the files are written by assets.import
// (tools/authoring/src/geo_cache_write.cpp). The format is in docs/assets/ASSETS_GEOMETRY_CACHE.md, "The .fageo format".
//
// open() reads the header, the frame table and the chunk table only. Every frame is compressed on its own, so any frame
// is read without the others, and read_frame() may be called from any number of threads at once (each call reads its
// own byte ranges with fs::read_range: a project file or a file of the mounted game pack, never the whole cache).
//
// Conventions are glTF's, as in MeshData: right-handed, +Y up, metres, counter-clockwise triangles face front, uv (0,0)
// at the top left. A track's positions and normals are in the track's own space; its `transform` of that frame places
// them in the cache's space (it may mirror or shear). Bounds are in the cache's space.
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"

namespace fa {

// The numbers of the file format, shared with the writer.
namespace geo_cache_format {
inline constexpr std::uint8_t kMagic[8] = {'F', 'A', 'G', 'E', 'O', '\r', '\n', 0x1a};
inline constexpr std::uint32_t kVersion = 1;
inline constexpr std::size_t kHeaderBytes = 64;
inline constexpr std::size_t kChunkEntryBytes = 24;

// Track flags.
inline constexpr std::uint32_t kConstantTopology = 1;
inline constexpr std::uint32_t kNormals = 2;
inline constexpr std::uint32_t kUvs = 4;
inline constexpr std::uint32_t kColors = 8;
inline constexpr std::uint32_t kVelocities = 16;
inline constexpr std::uint32_t kStaticTransform = 32;
inline constexpr std::uint32_t kStaticVisibility = 64;
inline constexpr std::uint32_t kAllTrackFlags = 127;

// What a file may hold; a reader refuses more, a writer too.
inline constexpr std::uint32_t kMaxFrames = 100000;
inline constexpr std::uint32_t kMaxTracks = 4096;
inline constexpr std::uint64_t kMaxTrackFrames = 2000000;  // frames x tracks
inline constexpr std::uint32_t kMaxVertices = 1u << 23;    // of one track in one frame
inline constexpr std::uint32_t kMaxIndices = 3u << 23;
inline constexpr std::uint32_t kMaxMaterials = 4096;  // material slots (and submeshes) of one track
inline constexpr std::size_t kMaxNameBytes = 4096;
inline constexpr float kMinPrecision = 1e-7f;
inline constexpr float kMaxPrecision = 1e3f;
inline constexpr float kMaxCoordinate = 1e9f;  // of a quantisation origin
}  // namespace geo_cache_format

// A run of a frame's indices drawn with one material slot of the track.
struct GeoCacheSubmesh {
    std::uint32_t material = 0;  // index in GeoCacheTrackInfo::materials
    std::uint32_t start = 0;     // first index, a multiple of 3
    std::uint32_t count = 0;     // a multiple of 3

    bool operator==(const GeoCacheSubmesh&) const = default;
};

struct GeoCacheTrackInfo {
    std::string name;
    std::vector<std::string> materials;  // slot names, at least one
    bool constantTopology = false;       // every frame has the same indices, submeshes and vertex count
    bool hasNormals = false, hasUvs = false, hasColors = false;
    bool hasVelocities = false;                     // metres per second, only kept for tracks whose topology changes
    std::uint32_t maxVertices = 0, maxIndices = 0;  // over all frames (to size buffers once)
    Vec3 boundsMin, boundsMax;                      // over all frames
};

struct GeoCacheInfo {
    float precision = 0.0f;     // metres: no stored position is further than this from the source's
    std::vector<double> times;  // of each frame, in seconds, strictly increasing
    std::vector<GeoCacheTrackInfo> tracks;
    Vec3 boundsMin, boundsMax;  // over all tracks and frames

    std::size_t frame_count() const { return times.size(); }
    double duration() const { return times.empty() ? 0.0 : times.back() - times.front(); }
};

// What the frame table says about one track in one frame, without reading any vertex.
struct GeoCacheFrameRef {
    // Chunks of the file. Frames (and tracks) with the same number hold the same data: nothing to decode or upload again.
    std::uint32_t geometryChunk = 0;  // positions, normals, velocities
    std::uint32_t topologyChunk = 0;  // indices, submeshes, uvs, colors
    Mat4 transform;
    Vec3 boundsMin, boundsMax;
    bool visible = true;
};

// One track in one frame, decoded. The vectors are reused by the next read_frame into the same object.
struct GeoCacheFrame {
    std::vector<Vec3> positions;
    std::vector<Vec3> normals;           // empty: the track has none
    std::vector<Vec3> velocities;        // empty unless the track's topology changes and the source had them
    std::vector<Vec2> uvs;               // empty: none
    std::vector<float> colors;           // 4 per vertex (rgba), or empty
    std::vector<std::uint32_t> indices;  // triangles
    std::vector<GeoCacheSubmesh> submeshes;
    GeoCacheFrameRef ref;
};

// The frames around a time: blend frame0 to frame1 by alpha (0..1). Outside the cache both are the first or last frame.
struct GeoCacheSample {
    std::size_t frame0 = 0, frame1 = 0;
    float alpha = 0.0f;
};

class GeoCache {
public:
    // A .fageo of the project or of the mounted pack (or an absolute path). Reads no frame.
    static Result<std::shared_ptr<const GeoCache>> open(std::string_view path);
    // The same from bytes already in memory; `label` names them in errors.
    static Result<std::shared_ptr<const GeoCache>> open_bytes(std::vector<std::uint8_t> bytes,
                                                              std::string_view label = "cache.fageo");

    const GeoCacheInfo& info() const { return info_; }
    // The path (or label) it was opened from.
    const std::string& path() const { return path_; }
    // `track` < info().tracks.size() and `frame` < info().frame_count().
    const GeoCacheFrameRef& frame(std::size_t track, std::size_t frame) const {
        return frames_[track * info_.times.size() + frame];
    }
    // Decodes one track of one frame into `out`. Thread-safe. An index out of range, a file that changed or shrank since
    // open() or damaged data is an error; `out` is then left unusable.
    Result<void> read_frame(std::size_t track, std::size_t frame, GeoCacheFrame& out) const;
    // The two frames around `time` (seconds, on the scale of info().times). A NaN gives the first frame.
    GeoCacheSample sample(double time) const;

private:
    struct Chunk {
        std::uint64_t offset = 0;
        std::uint32_t storedSize = 0, rawSize = 0, codec = 0;
    };

    GeoCache() = default;
    static Result<std::shared_ptr<const GeoCache>> parse(std::shared_ptr<GeoCache> cache);
    Result<std::vector<std::uint8_t>> read(std::uint64_t offset, std::uint64_t size) const;
    Result<std::vector<std::uint8_t>> read_chunk(std::uint32_t chunk, std::uint64_t maxRaw) const;
    Error error(const std::string& what) const;

    std::string path_;
    std::shared_ptr<const std::vector<std::uint8_t>> memory_;  // open_bytes only
    GeoCacheInfo info_;
    std::vector<GeoCacheFrameRef> frames_;  // track by track
    std::vector<Chunk> chunks_;
};

}  // namespace fa
