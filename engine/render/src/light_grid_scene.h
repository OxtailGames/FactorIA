// The grid of lights (light_grid.h) on the GPU: four storage buffers holding its arrays, uploaded only when the grid was built
// again. The renderer fills the grid and records the upload only while a ray traced effect traces; without one there is no
// input, no build and no buffer.
#pragma once

#include <cstddef>
#include <cstdint>

#include "gpu/device.h"
#include "light_grid.h"

namespace fa::render {

class LightGridScene {
public:
    LightGridScene() = default;
    LightGridScene(const LightGridScene&) = delete;
    LightGridScene& operator=(const LightGridScene&) = delete;
    ~LightGridScene() { release(); }

    LightGrid grid;

    // Builds the grid from what was added since grid.begin(); when it changed, the next record() uploads it.
    void update(const DVec3& origin, const Vec3& camera) {
        if (grid.build(origin, camera)) dirty_ = true;
        live_ = true;
    }
    // Uploads what the last build made, outside a pass, at most once per frame `frame`. False: a buffer could not be made or
    // the upload waits for the next frame.
    bool record(gpu::Device& device, gpu::CommandList& list, std::uint64_t frame);
    void release();  // the buffers and the grid

    // Invalid until the first record(). Elements: RtGridLight, RtGridTriangle, RtGridCell, RtGridEntry; the constants are
    // grid.params().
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
};

}  // namespace fa::render
