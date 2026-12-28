// Mesh clusters on the GPU (M129.3a; docs/design/ARCHITECTURE_MESH_CLUSTERS.md): the cluster files of the models that are
// drawn, uploaded as one buffer of words each, and the compute passes that choose the clusters of every instance and write
// the draws. Used by the GPU-driven path (renderer_gpu_scene.h), and only with render.meshClusters.
#pragma once

#include "gpu/types.h"
#include "fa/core/import_limits.h"
#include "fa/core/math.h"

#include <array>
#include <cstddef>
#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <span>
#include <string>
#include <vector>

namespace fa::gpu {
class CommandList;
}

namespace fa::render {

class Gpu;
struct MeshAsset;
struct GpuClusterDraw;

// All the cluster buffers of a scene together. A model that does not fit is drawn as a plain mesh, and a message says so.
inline constexpr std::size_t kClusterBudgetBytes = std::size_t(512) << 20;
// The builds a model nobody draws stays on the GPU: an instance drawn apart for a moment (a flash, a hover) does not read
// it again. When the budget is short it leaves after the builds whose frames may still be in flight.
inline constexpr std::uint64_t kClusterKeepBuilds = 120, kClusterInFlightBuilds = 3;
// What is copied to the GPU in one frame: the main thread's cost of it stays under 2 ms.
inline constexpr std::size_t kClusterUploadBytes = std::size_t(4) << 20;
// The parts (materials) of a model, and the levels of its hierarchy, that the culling kernels walk.
inline constexpr std::uint32_t kClusterMaxParts = 32;
inline constexpr std::uint32_t kClusterMaxLevels = 32;
// Entries of one list of chosen clusters (one part of one mesh in one view), and of one list of work. A view that chooses
// more draws every instance of that mesh with its coarsest clusters, and asks for a coarser error from then on.
inline constexpr std::uint32_t kClusterListCap = 1u << 18;
// Copies `bytes` of `data` into `dst` at `offset` through a staging buffer, outside passes. False when that failed.
using ClusterCopy = std::function<bool(const void* data, std::size_t bytes, gpu::Buffer dst, std::size_t offset)>;

struct ClusterPart {
    std::int32_t material = -1;  // of the model file, -1 none (SubMesh::gltfMaterial)
    std::uint32_t rootsOffset = 0, rootsCount = 0, leafClusters = 0, clusters = 0;
};

// The clusters of one model, on the GPU.
struct ClusterModel {
    gpu::Buffer buffer{};
    gpu::View view{};
    std::size_t bytes = 0;
    std::uint32_t clusters = 0, levels = 0;
    std::uint64_t sourceTriangles = 0;
    std::vector<ClusterPart> parts;
};

// The words of a model's buffer before they are uploaded. The layout is mesh_cluster.glsl's and cluster_cull.glsl's:
// header (16), 4 words a part {first root, roots, clusters of source triangles, clusters}, 4 a level {first cluster, end,
// largest error of a group that replaces one of them, smallest error of a group that made one}, the root clusters, 12 words
// a cluster (sorted by level), 5 a group, the vertices and one word a triangle.
struct ClusterWords {
    std::vector<std::uint32_t> words;
    std::vector<ClusterPart> parts;
    std::uint32_t clusters = 0, levels = 0;
    std::uint64_t sourceTriangles = 0;
    Vec3 boundsMin, boundsMax;
    std::string why, fix;  // why the model has none; both empty when it has
};

// Reads and decodes the cluster file of `model` (a project path): the package's `<model>.fclu` in an exported game, else
// the project's cache when it holds the model as it is now. Not for the main thread.
ClusterWords load_cluster_words(const std::string& model, const ImportLimits& limits);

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

// The models of a scene. Main thread.
class ClusterStore {
public:
    ClusterStore();
    ClusterStore(const ClusterStore&) = delete;
    ClusterStore& operator=(const ClusterStore&) = delete;
    ~ClusterStore();

    // The clusters of `mesh` when they are on the GPU. nullptr while they load (the first call starts that) and when the
    // mesh has none; a message says why, once.
    std::shared_ptr<const ClusterModel> find(Gpu& gpu, const MeshAsset& mesh, const ImportLimits& limits);
    // Takes what the loads made and uploads the next piece. Once a frame, outside passes.
    void update(Gpu& gpu, std::uint64_t frameSerial, const ClusterCopy& copy);
    // Once a build: `used` are the mesh keys an instance of the GPU scene draws. A model nobody has drawn for
    // kClusterKeepBuilds leaves; one left out for the budget comes back when there is room, and one whose file could not
    // be used when the file changes.
    void sweep(Gpu& gpu, const std::vector<std::string_view>& used);
    // Frees every buffer (the setting turned off, the asset cache cleared).
    void reset(Gpu* gpu);
    // Waits for the jobs that read the files; update() still has to upload what they read.
    void wait_loaded() const;
    void set_budget(std::size_t bytes) { budget_ = bytes; }  // tests

    std::uint64_t epoch() const { return epoch_; }  // changes when a model becomes ready or leaves
    std::size_t bytes() const { return bytes_; }
    std::uint32_t models() const;  // on the GPU
    bool loading() const;

private:
    struct Entry;
    void drop(Gpu* gpu, Entry& e);
    // Drops models nobody draws until `need` more bytes fit; false when the frames in flight may still read the rest.
    bool make_room(Gpu& gpu, std::size_t need);
    std::map<std::string, std::unique_ptr<Entry>> entries_;
    std::uint64_t epoch_ = 0, frame_ = 0, build_ = 0;
    std::uint64_t updated_ = 0;  // the last build a camera drew: without one nothing goes up
    std::size_t bytes_ = 0, budget_ = kClusterBudgetBytes;
};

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
