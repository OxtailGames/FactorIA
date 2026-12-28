// Mesh clusters on the GPU (M129.3a; docs/design/ARCHITECTURE_MESH_CLUSTERS.md): the compute passes that choose the
// clusters of every instance and write the draws, over the pool of the models' clusters (cluster_store.h). Used by the
// GPU-driven path (renderer_gpu_scene.h), and only with render.meshClusters.
#pragma once

#include "cluster_store.h"
#include "gpu/types.h"
#include "fa/core/math.h"

#include <array>
#include <cstddef>
#include <cstdint>
#include <span>
#include <vector>

namespace fa::gpu {
class CommandList;
}

namespace fa::render {

struct GpuClusterDraw;

// Entries of one list of chosen clusters (one part of one mesh in one view), and of one list of work. A view that chooses
// more draws every instance of that mesh with its coarsest clusters, and asks for a coarser error from then on.
inline constexpr std::uint32_t kClusterListCap = 1u << 18;
// What one list of a frame would hold if nothing capped it (already within the cap of a list), and how many of them it
// makes (one a part).
struct ListWant {
    std::uint64_t each = 0;
    std::uint32_t parts = 1;
    bool camera = false;  // the camera's picture, not a shadow map
};
// The capacity of each list, sharing `entries` between them all: the camera's first (all it wants, unless the shadow maps
// want more than a quarter and there is not enough for both), the shadow maps' in what is left. One each at least.
std::vector<std::uint32_t> share_lists(std::span<const ListWant> wants, std::uint64_t entries);

// How full a list of an earlier frame was. `bounded`: it has less room than it could ever be asked for.
struct ListFill {
    std::uint64_t used = 0, capacity = 0;
    bool bounded = false;
};
// The factor on the pixel error of the next frames: coarser while a list does not fit, finer again only while every list
// that could overflow is less than a quarter full (a small full list would swing between its roots and its fine clusters).
float next_error_scale(float scale, std::span<const ListFill> lists);

// One view of one clustered mesh of a camera's frame.
struct ClusterCut {
    const ClusterModel* model = nullptr;
    std::uint32_t bucket = 0;     // of the GPU scene
    std::uint32_t view = 0;       // the culling view (gpu_cull.glsl)
    std::uint32_t instances = 0;  // the rows it may hold
    std::uint32_t rowBase = 0, prevBase = 0;
    std::uint32_t countWord = 0;  // the word of the arguments that says how many it holds
    std::uint32_t twoSided = 0;   // a bit a part
    Mat4 viewProj;
    std::array<float, 4> sphere{0, 0, 0, -1};  // the range of a local light
    std::array<float, 4> eye{0, 0, 0, 1};      // w = 1 perspective
    float pixelsPerUnit = 1;                   // of the view: pixels (or texels) per unit at distance 1
    bool shadow = false;                       // the camera's error bounds it too
    bool occlude = false;                      // test the depth pyramid
    // Set by ClusterPasses::lay_out.
    std::uint32_t ctrlBase = 0, runsBase = 0, runsCapacity = 0, listBase = 0, listCapacity = 0, drawsBase = 0,
                  dispatchAt = 0;
    std::uint64_t listMost = 0, runsMost = 0;  // what the list and the runs could ever be asked to hold
};

struct ClusterCutCamera {
    Vec3 eye;
    bool perspective = true;
    bool depthZeroToOne = true;
    float pixelsPerUnit = 1, nearDistance = 0.1f, pixelError = 1;
};

// What the draws of a camera's clusters read, and what the last read-back said.
struct ClusterShaders;
struct ClusterCounts {
    std::uint64_t tested = 0, drawn = 0, triangles = 0;
    std::uint32_t fallbacks = 0;  // views of a mesh whose list did not fit
};

// The buffers of one camera's cuts.
class ClusterPasses {
public:
    ~ClusterPasses() = default;
    // True when the kernels work on this GPU (made on first use).
    static bool prepare(Gpu& gpu, ClusterShaders& shaders);
    // Places the cuts of the frame in the buffers, sizes them and zeroes the counters. False: a buffer could not be made.
    bool lay_out(Gpu& gpu, std::vector<ClusterCut>& cuts, const ClusterCopy& copy);
    // Runs the kernels for `cuts[first, end)`. `rows` and `counts` are the instance rows and arguments of gpu_cull.glsl,
    // `pyramid` its depth pyramid with the texels of level 0, its levels and the depth image's size.
    struct Input {
        gpu::View rows{}, counts{}, pyramid{};
        int pyramidSize[3]{};
        float depthSize[2]{};
    };
    void run(Gpu& gpu, const ClusterShaders& shaders, const std::vector<ClusterCut>& cuts, std::size_t first,
             std::size_t end, const ClusterCutCamera& camera, const Input& in);
    // Asks for the counters of this frame (after the last run) and takes those of an earlier one.
    void read_back(Gpu& gpu, const std::vector<ClusterCut>& cuts, std::uint32_t mainView);
    void destroy(Gpu& gpu);

    gpu::Buffer draws() const { return draws_.buffer; }
    gpu::View list() const { return list_.view; }
    gpu::View ctrl() const { return ctrl_.view; }
    gpu::Buffer list_buffer() const { return list_.buffer; }
    gpu::Buffer ctrl_buffer() const { return ctrl_.buffer; }
    std::size_t bytes() const;
    const ClusterCounts& counts() const { return counts_; }
    float error_scale() const { return errorScale_; }
    // A smaller cap of the lists (tests of what happens when they do not fit).
    void set_list_cap(std::uint32_t cap) { listCap_ = cap; }

    struct Store {
        gpu::Buffer buffer{};
        gpu::View view{};
        std::size_t bytes = 0;
    };

private:
    Store ctrl_, runs_, list_, draws_, dispatch_;
    std::vector<std::uint32_t> zero_;
    gpu::ReadTicket ticket_{};
    bool reading_ = false;
    // What the read in flight was laid out as.
    struct Read {
        std::uint32_t ctrlBase, listCapacity, runsCapacity, parts, instances, view;
        std::uint64_t listMost, runsMost;
        std::array<std::uint32_t, kClusterMaxParts> roots;
    };
    std::vector<Read> read_;
    std::uint32_t readMainView_ = 0;
    ClusterCounts counts_;
    float errorScale_ = 1;
    std::uint32_t listCap_ = kClusterListCap;
};

// The bindings of a draw of mesh clusters: no vertex buffers, the shared indices and the buffers of the cut. `prevs`: its
// program reads the previous matrices (the prepass and the G-buffer).
void bind_cluster(Gpu& gpu, gpu::Bindings& b, const GpuClusterDraw& d, bool prevs);
// Its uniform block (fa_mc_draw). `colours`: 1 one per cluster, 2 one per level (the debug views), 0 the mesh's own.
void apply_cluster(gpu::CommandList& list, const GpuClusterDraw& d, int colours);

// The kernels' shaders, shared by every camera.
struct ClusterShaders {
    gpu::Shader expand{}, cull{}, finish{};
    bool tried = false;
    void destroy(Gpu& gpu);
};

}  // namespace fa::render
