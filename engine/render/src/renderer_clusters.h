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
#include <functional>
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
// And of all the lists of one set of cuts together: what they take beyond it is shared out (share_lists).
inline constexpr std::uint64_t kClusterListEntries = 4u << 20;
// The triangles the compacted indices of one set of cuts hold at most (cluster_cull.glsl): with the 384 sequential
// indices in front, three words a triangle: 24 MB of indices, in a 32 MB buffer (fit rounds up). A part of a view that
// chooses more is drawn that frame without them, one instance of 384 indices a cluster, so nothing is missing.
inline constexpr std::uint64_t kClusterIndexTriangles = (1u << 21) - 96;
// Of a cluster: the triangles it has at most, and the indices of a draw without compaction (the shaders' 384).
inline constexpr std::uint32_t kClusterTriangles = 128, kClusterSequential = kClusterTriangles * 3;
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
    float sway = 0;               // how far the wind can move a vertex of weight 1, in world units (cluster_cull.glsl)
    Mat4 viewProj;
    std::array<float, 4> sphere{0, 0, 0, -1};  // the range of a local light
    std::array<float, 4> eye{0, 0, 0, 1};      // w = 1 perspective
    float pixelsPerUnit = 1;                   // of the view: pixels (or texels) per unit at distance 1
    bool shadow = false;                       // the camera's error bounds it too
    bool occlude = false;                      // test the depth pyramid
    // Set by ClusterPasses::lay_out.
    std::uint32_t ctrlBase = 0, runsBase = 0, runsCapacity = 0, listBase = 0, listCapacity = 0, drawsBase = 0,
                  dispatchAt = 0, wantBase = 0;
    bool indices = false;  // the depth prepass draws this list: ask for compacted indices
    // The room of the cut's compacted indices: its first triangle and how many each part holds (0: drawn without).
    std::uint32_t triBase = 0, triCapacity = 0;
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
        gpu::View palette{};  // of the skinned records (renderer_gpu_skin.h), read by the cuts of skinned models
        int pyramidSize[3]{};
        float depthSize[2]{};
    };
    void run(Gpu& gpu, const ClusterShaders& shaders, const std::vector<ClusterCut>& cuts, std::size_t first,
             std::size_t end, const ClusterCutCamera& camera, const Input& in);
    // What the kernels wrote for one model: a priority a page of its cluster file (ClusterStore::take_wants).
    using WantSink = std::function<void(std::uint64_t serial, std::span<const std::uint32_t> wants)>;
    // Asks for the counters and the wants of this frame (after the last run) and takes those of an earlier one. `stamp`
    // is of everything the cuts are made from; `canRead` false: nothing is read back.
    void read_back(Gpu& gpu, const std::vector<ClusterCut>& cuts, std::uint32_t mainView, const WantSink& wants,
                   std::uint64_t stamp, bool canRead);
    std::uint64_t stamp() const { return stamp_; }
    // Whether another frame like the last one would read something new: the wants of the cuts as they are now are not in,
    // or the last ones changed the error the lists need. Bounded: a cut that changes in every frame, a read that never
    // ends and a list that keeps overflowing and fitting all stop counting.
    bool unread() const;
    // The stamp has changed in every frame for long.
    bool restless() const { return !rested_ && changes_ > kReadPatience; }
    // A loop that draws on demand was told that no frame would move anything on: the next one is drawn for a reason of
    // its own, and what it changes starts a new streak.
    void rest() { rested_ = true; }
    // For cuts laid out anew at every run (rectangles of shadow pages): the wants of every lay_out add up in ctrl_ until
    // later_wants(), called in a frame before its runs, asks for them; it takes what an earlier read brought. Nothing
    // else is read back then, and the error the lists need stays. read_back() is not called.
    void set_wants_later() { later_ = true; }
    void later_wants(Gpu& gpu, const WantSink& wants, bool canRead);
    bool wants_due() const { return gathered_ || (later_ && reading_); }
    // The wants of the last run, waiting for the GPU (a capture).
    void read_wants_now(Gpu& gpu, const WantSink& wants) const;
    void destroy(Gpu& gpu);

    gpu::Buffer draws() const { return draws_.buffer; }
    // The index buffer of the cuts that have compacted indices.
    gpu::Buffer index_buffer() const { return index_.buffer; }
    gpu::View list() const { return list_.view; }
    gpu::View ctrl() const { return ctrl_.view; }
    gpu::Buffer list_buffer() const { return list_.buffer; }
    gpu::Buffer ctrl_buffer() const { return ctrl_.buffer; }
    std::size_t bytes() const;
    const ClusterCounts& counts() const { return counts_; }
    float error_scale() const { return errorScale_; }
    // A smaller cap of the lists (tests of what happens when they do not fit).
    void set_list_cap(std::uint32_t cap) { listCap_ = cap; }
    void set_index_cap(std::uint32_t triangles) { indexCap_ = triangles; }  // of compacted indices

    struct Store {
        gpu::Buffer buffer{};
        gpu::View view{};
        std::size_t bytes = 0;
    };

private:
    // Where each model's wants are in ctrl_, after the counters.
    struct Wants {
        std::uint64_t serial = 0;
        std::uint32_t base = 0, pages = 0;
    };
    static void give(const std::vector<Wants>& layout, const std::vector<std::uint8_t>& bytes, const WantSink& sink);

    Store ctrl_, runs_, list_, draws_, dispatch_, index_;
    std::vector<Wants> wants_, readWants_;  // of the last lay_out, and of the read in flight
    std::size_t ctrlWords_ = 0;
    // What the counters are laid out for, at the last lay_out and at the last read_back. A read queued in a frame may
    // see that frame's counters or the frame before's (or a new buffer's garbage), so it is asked for only when the two
    // are the same.
    std::vector<std::uint64_t> laidOut_, readAt_;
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
    std::uint64_t indexCap_ = kClusterIndexTriangles;
    // unread(): the stamp of the last read_back, of the read in flight and of the last one taken that was asked for in a
    // second frame alike; the frames in a row the stamp changed, or stayed with nothing taken, and the changes of
    // errorScale_ under one stamp.
    static constexpr std::uint32_t kReadPatience = 240;
    std::uint64_t stamp_ = 0, askedStamp_ = 0, takenStamp_ = 0;
    std::uint32_t changes_ = 0, waits_ = 0, rescales_ = 0;
    bool settles_ = false, rescaled_ = false, canRead_ = false, rested_ = false;
    bool later_ = false, gathered_ = false;  // set_wants_later(); wants in ctrl_ that no read has been asked for
};

// The bindings of a draw of mesh clusters: no vertex buffers, the shared indices and the buffers of the cut. `prevs`: its
// program reads the previous matrices (the prepass and the G-buffer).
void bind_cluster(Gpu& gpu, gpu::Bindings& b, const GpuClusterDraw& d, bool prevs, bool compacted = false);
// Its uniform block (fa_mc_draw). `colours`: 1 one per cluster, 2 one per level (the debug views), 0 the mesh's own.
void apply_cluster(gpu::CommandList& list, const GpuClusterDraw& d, int colours);

// The kernels' shaders, shared by every camera.
struct ClusterShaders {
    gpu::Shader expand{}, cull{}, finish{};
    gpu::Shader expandSkin{}, cullSkin{};  // of skinned models
    bool tried = false;
    void destroy(Gpu& gpu);
};

}  // namespace fa::render
