// The grid of lights (light_grid.h) of a renderer: what it gathers each frame, the check that tells whether any of it changed,
// and four storage buffers holding the grid's arrays, uploaded only when the grid was built again. All of it only while a ray
// traced effect traces; without one there is no input, no build and no buffer.
#pragma once

#include <cstddef>
#include <cstdint>
#include <vector>

#include "gpu/device.h"
#include "light_grid.h"

namespace fa::render {

// A part of a mesh that glows, as the renderer gathers it: nothing is transformed until the grid has to be filled.
struct GridGlow {
    std::uint64_t entity = 0;
    std::uint32_t part = 0;  // of the mesh
    bool twoSided = false;
    Vec3 radiance{0, 0, 0};      // linear
    float distance = 0;          // of its centre to the camera: which stay when there are more than the grid takes
    const void* mesh = nullptr;  // the mesh it is of: with entity, part and model, the instance a ray hits
    std::int32_t light = -1;     // set by submit(): which of the grid's lights it became (-1: none)
    std::uint32_t made = 1;      // glows its instance part made: a hit on it is told from a light only with all of them
    const EmitterGeometry* geometry = nullptr;
    Mat4 model;  // to renderer space
};

struct LightGridInput {
    std::vector<GridLight> lights;
    std::vector<GridGlow> glows;
};

class LightGridScene {
public:
    LightGridScene() = default;
    LightGridScene(const LightGridScene&) = delete;
    LightGridScene& operator=(const LightGridScene&) = delete;
    ~LightGridScene() { release(); }

    LightGrid grid;
    // What submit() takes; the caller clears and fills it each frame (kept, so a frame without changes allocates nothing).
    LightGridInput input;

    // Fills and builds the grid from `input`. Glows past the grid's caps are left out here, before any work on them (the
    // farthest go; left_out()). When `input` and the origin are those of the last call nothing is added, transformed or built:
    // the cost follows the number of lights and glows, not of their triangles.
    void submit(const DVec3& origin, const Vec3& camera);
    std::uint32_t left_out() const { return leftOut_; }
    std::uint64_t fills() const { return fills_; }  // times submit() filled the grid again (tests)

    // Builds the grid from what was added since grid.begin(); when it changed, the next record() uploads it.
    void update(const DVec3& origin, const Vec3& camera) {
        if (grid.build(origin, camera)) dirty_ = true;
        live_ = true;
    }
    // Uploads what the last build made, outside a pass, at most once per frame `frame`. False: a buffer could not be made or
    // the upload waits for the next frame.
    bool record(gpu::Device& device, gpu::CommandList& list, std::uint64_t frame);
    void release();  // the buffers and the grid

    // The constants that go with the buffers: those of the last upload that was complete, not grid.params(), which a build may
    // have moved past them. All zero (no light: a kernel takes its fallback) before the first one and after a failed one.
    const RtGridParams& params() const { return published_; }
    // For what keeps a light's index from one frame to the next (the reservoirs of rt_many): the number of the lights the
    // buffers hold. It steps by one when an upload brings other lights, or the same in other places, and then the table
    // below goes from the indices of serial() - 1 to those of serial(). After a failed upload or a release() it steps by
    // more, so that nothing made before matches. A move or a new colour leaves it as it is.
    std::uint64_t serial() const { return serial_; }
    // The table old index -> new index (-1: gone), in entries_buffer() as the `light` of the entries from
    // remap_offset() on, past those of the lists.
    std::uint32_t remap_offset() const { return remapOffset_; }
    std::uint32_t remap_count() const { return std::uint32_t(remap_.size()); }
    // Invalid until the first record(). Elements: RtGridLight, RtGridTriangle, RtGridCell, RtGridEntry.
    gpu::Buffer lights_buffer() const { return streams_[0].buffer; }
    gpu::Buffer triangles_buffer() const { return streams_[1].buffer; }
    gpu::Buffer cells_buffer() const { return streams_[2].buffer; }
    gpu::Buffer entries_buffer() const { return streams_[3].buffer; }

private:
    struct Stream {
        gpu::Buffer buffer{}, staging{};
        std::size_t capacity = 0;
    };
    bool upload(gpu::CommandList& list, Stream& stream, const void* data, std::size_t bytes, const char* label);
    void destroy(Stream& stream);

    gpu::Device* device_ = nullptr;
    Stream streams_[4];
    std::uint64_t stagedFrame_ = ~std::uint64_t(0);
    bool dirty_ = true;
    bool live_ = false;  // something to release
    bool warned_ = false;
    RtGridParams published_{};
    void forget();                    // nothing made with the buffers as they were matches them any more
    std::vector<GridLightKey> keys_;  // of the lights the buffers hold
    std::vector<std::int32_t> remap_;
    std::vector<RtGridEntry> entriesAndRemap_;  // upload's work
    std::uint64_t serial_ = 1;
    std::uint32_t remapOffset_ = 0;
    std::vector<GridTriangle> placed_;
    std::vector<std::int32_t> glowLights_;  // of the last fill, in the order of the glows
    std::vector<std::int32_t> gridOf_;      // fill's work: input light -> grid light
    std::uint64_t inputHash_ = 0;
    bool filled_ = false;  // inputHash_ is that of what the grid holds
    std::uint32_t leftOut_ = 0;
    std::uint64_t fills_ = 0;
};

}  // namespace fa::render
