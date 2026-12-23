// Writer of .fageo geometry caches (the format and its reader: fa/scene/geo_cache.h). The same calls with the same
// values give the same bytes on every platform. Frames are written as they come, so a cache of any length is made with
// one frame in memory.
#pragma once

#include <cstddef>
#include <cstdint>
#include <map>
#include <ostream>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/geo_cache.h"

namespace fa {

// One track in one frame.
struct GeoCacheMesh {
    std::vector<float> positions;   // 3 per vertex
    std::vector<float> normals;     // 3 per vertex, or empty
    std::vector<float> uvs;         // 2 per vertex, or empty
    std::vector<float> colors;      // 4 per vertex, or empty
    std::vector<float> velocities;  // 3 per vertex, or empty
    std::vector<std::uint32_t> indices;
    std::vector<GeoCacheSubmesh> submeshes;
};

// What is known of a track before its first frame.
struct GeoCacheTrackDesc {
    std::string name;
    std::vector<std::string> materials;  // at least one
    std::vector<Mat4> transforms;        // one per frame, or one for all
    std::vector<bool> visible;           // one per frame, or one for all
};

struct GeoCacheWriteReport {
    std::uint64_t bytes = 0;
    std::uint32_t chunks = 0;
    double maxError = 0.0;  // metres: the largest distance between a source position and the stored one
    Vec3 boundsMin, boundsMax;
};

class GeoCacheWriter {
public:
    // `out` must be seekable and empty (a file opened in binary, a stringstream); it must outlive the writer.
    explicit GeoCacheWriter(std::ostream& out) : out_(out) {}

    Result<void> begin(std::vector<double> times, std::vector<GeoCacheTrackDesc> tracks, float precision);
    // Every (track, frame) once, in the order their data should lie in the file (frame by frame streams best).
    Result<void> add(std::size_t track, std::size_t frame, const GeoCacheMesh& mesh);
    // Writes the tables. An error when a frame is missing or the stream failed.
    Result<GeoCacheWriteReport> finish();

private:
    struct Track {
        GeoCacheTrackDesc desc;
        std::uint32_t flags = 0, maxVertices = 0, maxIndices = 0;
        std::string signature;  // of the first frame's topology
        bool anyVertex = false;
        Vec3 boundsMin, boundsMax;
    };
    struct Frame {
        std::uint32_t geometry = 0, topology = 0;
        Vec3 boundsMin, boundsMax;
        bool added = false;
    };
    struct Chunk {
        std::uint64_t offset = 0;
        std::uint32_t storedSize = 0, rawSize = 0, codec = 0;
    };

    Result<std::uint32_t> add_chunk(const std::vector<std::uint8_t>& raw);
    std::vector<std::uint8_t> head_and_tables(std::uint64_t fileSize, std::uint64_t tableOffset) const;

    std::ostream& out_;
    std::vector<double> times_;
    std::vector<Track> tracks_;
    std::vector<Frame> frames_;  // track by track
    std::vector<Chunk> chunks_;
    std::map<std::string, std::uint32_t> seen_;  // SHA-256 of a chunk's raw bytes -> its number
    std::uint64_t end_ = 0;                      // bytes written
    float precision_ = 0.0f;
    double maxError_ = 0.0;
};

}  // namespace fa
