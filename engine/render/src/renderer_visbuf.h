// The visibility buffer of the mesh clusters (M129.3b; docs/design/ARCHITECTURE_MESH_CLUSTERS.md, "The visibility
// buffer"): the camera's clusters are drawn into one R32UI image (material slot, draw, triangle), a kernel lists the
// tiles of the image that hold each slot, and each slot's tiles rebuild the surface of their pixels and run the material
// there, once a pixel. The shaders are mesh_visbuf.glsl; the draws are the main pass's (renderer_draw.cpp).
#pragma once

#include "gpu/types.h"

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <vector>

namespace fa::gpu {
class Device;
}

namespace fa::render {

class Gpu;

inline constexpr std::uint32_t kVisSlots = 32;  // the material slots of a picture: the kernel's mask has a bit each
inline constexpr std::uint32_t kVisDraws = 1u << 19;  // the clusters of one slot: the 19 bits of an id
// The tiles listed for all the slots of a picture together (1 MB). A slot with more than its share draws every tile.
inline constexpr std::uint32_t kVisListEntries = 1u << 18;
inline constexpr int kVisTile = 8;                  // pixels a side
inline constexpr std::size_t kVisArgsBytes = 24;    // of a slot: the indexed indirect draw and the "did not fit" word
inline constexpr int kVisImages = 4;                // sizes kept: cameras of different sizes in one frame
inline constexpr std::uint64_t kVisIdleFrames = 8;  // an image no picture used for this many frames is freed

struct VisCounts {
    std::uint64_t tiles = 0;      // drawn by the resolve
    std::uint32_t fallbacks = 0;  // slots whose tiles did not fit: every tile of the picture
};

class VisibilityBuffer {
public:
    // Makes the kernel, the buffers and the image of this size. False: one could not be made (clusters draw forward).
    bool prepare(Gpu& gpu, int width, int height);
    // The pass that draws the ids, into the depth the main pass goes on from.
    gpu::PassDesc pass(gpu::View depth, gpu::PixelFormat depthFormat) const;
    // Lists the tiles of each of `slots` slots and writes their draws. Outside passes, after pass().
    void classify(Gpu& gpu, std::uint32_t slots);
    gpu::View ids() const;
    gpu::View tiles() const { return list_view_; }
    gpu::Buffer args() const { return args_; }
    std::uint32_t capacity() const { return capacity_; }  // of one slot's list, as of the last classify()
    int across() const;                                   // tiles in a row of the image
    // Asks for the draws of the last classify() and takes those of an earlier one: the statistics, never a decision.
    void read_back(Gpu& gpu);
    const VisCounts& counts() const { return counts_; }
    std::size_t bytes() const;
    void set_list_entries(std::uint32_t entries) { entries_ = entries; }  // tests
    // The most clusters one material may draw through the image (kVisDraws, what an id holds); tests lower it.
    void set_draw_cap(std::uint32_t draws) { draws_ = std::min(draws, kVisDraws); }
    std::uint32_t draw_cap() const { return draws_; }
    // Once a frame: frees the images no picture used for kVisIdleFrames frames (old sizes after a resize).
    void end_frame(Gpu& gpu);
    void destroy(Gpu& gpu);

private:
    struct Image {
        gpu::Image image{};
        gpu::View target{}, texture{};
        int w = 0, h = 0;
        std::uint64_t used = 0;  // the frame of its last picture
    };
    void release(gpu::Device& device, Image& im);
    std::vector<Image> images_;
    std::size_t current_ = 0;
    std::uint64_t frame_ = 0;
    gpu::Shader kernel_{};
    bool tried_ = false;
    gpu::Buffer args_{}, list_{};
    gpu::View args_view_{}, list_view_{};
    std::uint32_t entries_ = kVisListEntries, draws_ = kVisDraws, capacity_ = 0, slots_ = 0;
    gpu::ReadTicket ticket_{};
    bool reading_ = false;
    std::uint32_t read_slots_ = 0;
    VisCounts counts_;
};

}  // namespace fa::render
