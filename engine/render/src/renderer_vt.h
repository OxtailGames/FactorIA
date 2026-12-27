// The feedback of virtual textures (docs/design/ARCHITECTURE_RENDERING_VIRTUAL.md). A view that draws one draws those
// meshes again into a small image of (u, v, level, set of maps) (mesh.glsl debug_fs), a compute pass copies it into a
// buffer (vt_feedback.glsl) and the buffer is read back without waiting, a frame or more later: its texels are the pages
// VirtualCache is asked for.
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <span>
#include <vector>

#include "assets_virtual.h"
#include "light_clusters.h"
#include "render_internal.h"

namespace fa::render {

inline constexpr int kVtMaps = 5;              // base colour, normal, metallic-roughness, occlusion, emissive
inline constexpr int kVtMaxSets = 2047;        // what the half float of the image counts exactly
inline constexpr int kVtFeedbackDiv = 8;       // the image is this much smaller than the view, each way
inline constexpr int kVtFeedbackExact = 1920;  // the longer side of a capture's image, which is not jittered
inline constexpr int kVtStillEvery = 4;        // a still view with nothing missing is looked at this often

// A virtual texture a view draws this frame: where its pages are, and where its table went in the light data texture.
struct VtUse {
    VtView view;
    long long base = -1;  // first texel; -1 = not there, the draw keeps the whole copy
};

// The maps of one draw as the feedback names them: the textures (0 = not virtual) and their longer sides.
struct VtSet {
    std::array<std::uint32_t, kVtMaps> ids{};
    std::array<float, kVtMaps> side{};
    bool operator==(const VtSet&) const = default;
};

// Appends the page tables of `uses` after what the light data texture holds and says where each went.
void append_vt_tables(std::span<VtUse> uses, const VirtualCache& cache, LightTexture& tex);

// Wants the pages the `count` texels of a feedback image name (4 floats each). `bias` is added to a level: the frame's
// mip bias, less log2 of how much smaller than the view the image was.
void want_from_feedback(const float* texels, std::size_t count, const std::vector<VtSet>& sets, float bias,
                        VirtualCache& cache);

// The copies the views of a frame wrote and their reads back.
class VtFeedback {
public:
    struct Copy {
        gpu::Buffer cells{};
        gpu::View cellsView{};
        std::size_t capacity = 0;  // texels
        int w = 0, h = 0;
        float bias = 0.0f;
        int phase = 0;  // of the jitter
        bool written = false;
        std::vector<VtSet> sets;
    };

    // Whether the view that looks like `signature` (camera, size, what it draws and where) is looked at in frame `serial`:
    // always when it was not seen or something is missing (`idle` false), else every kVtStillEvery frames. `phase` is that
    // of the jitter: it advances with each look, not with the frames, so a still view sees all of them.
    bool due(std::uint64_t signature, std::uint64_t serial, bool idle, int& phase);
    // The copy of one view, `w` x `h` texels: fill its sets and bias, then copy(). Null when the buffer cannot be made.
    Copy* begin(gpu::Device& device, int w, int h);
    // The compute pass from the feedback image into `c`.
    void copy(Gpu& gpu, gpu::CommandList& list, Copy& c, gpu::View image);
    // Asks for the copies written since the last call and wants the pages of those that came back. `wait` takes every
    // one now (a headless frame, a capture: the same pages whatever the speed of the GPU).
    void submit(Gpu& gpu, VirtualCache& cache, bool wait);
    void release(Gpu& gpu);
    std::uint64_t reads() const { return reads_; }  // taken since the start (tests)

private:
    struct Flight {
        gpu::ReadTicket ticket;
        float bias = 0.0f;
        std::uint64_t serial = 0;  // of the submit that asked
        bool active = false;
        std::vector<VtSet> sets;
    };
    std::vector<std::unique_ptr<Copy>> copies_;
    std::size_t used_ = 0;
    struct Seen {
        std::uint64_t signature = 0, frame = 0, looked = 0;  // the last frame it was drawn, and looked at
        int phase = 0;
    };
    std::array<Seen, 16> seen_{};
    int nextPhase_ = 0;
    std::array<Flight, 8> flights_;
    std::vector<std::uint8_t> bytes_;
    gpu::Shader shader_{};
    bool tried_ = false;
    std::uint64_t serial_ = 0, reads_ = 0;
};

}  // namespace fa::render
