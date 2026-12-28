// The clusters of the models of a scene on the GPU (M129.3a, M129.4a; docs/design/ARCHITECTURE_MESH_CLUSTERS.md): one buffer
// of slots, the pool, that holds every model's tables and the pages of its cluster file, under one budget that is never
// passed. Main thread.
#pragma once

#include "cluster_pages.h"

#include "gpu/types.h"

#include <cstddef>
#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <string>
#include <string_view>
#include <vector>

namespace fa::render {

class Gpu;
struct MeshAsset;

// The pool of a scene: what all its models take together. A model that does not fit is drawn as a plain mesh, and a
// message says so.
inline constexpr std::size_t kClusterBudgetBytes = std::size_t(512) << 20;
// The builds a model nobody draws stays on the GPU: an instance drawn apart for a moment (a flash, a hover) does not read
// it again. When the budget is short it leaves after the builds whose frames may still be in flight.
inline constexpr std::uint64_t kClusterKeepBuilds = 120, kClusterInFlightBuilds = 3;
// What is copied to the GPU in one frame: the main thread's cost of it stays under 2 ms.
inline constexpr std::size_t kClusterUploadBytes = std::size_t(4) << 20;
// What the pool is made with at first; it doubles from there up to the budget, so that a small scene does not pay for it.
inline constexpr std::size_t kClusterPoolStart = std::size_t(16) << 20;
// Copies `bytes` of `data` into `dst` at `offset` through a staging buffer, outside passes. False when that failed.
using ClusterCopy = std::function<bool(const void* data, std::size_t bytes, gpu::Buffer dst, std::size_t offset)>;

// The clusters of one model, on the GPU.
struct ClusterModel {
    gpu::View view{};        // of the pool, one for every model; it changes when the pool grows
    std::uint32_t base = 0;  // the word of the pool the model's tables start at
    std::uint32_t clusters = 0, levels = 0;
    std::uint64_t sourceTriangles = 0;
    std::vector<ClusterPart> parts;
};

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
    // Frees the pool and every model (the setting turned off, the asset cache cleared).
    void reset(Gpu* gpu);
    // Waits for the jobs that read the files; update() still has to upload what they read.
    void wait_loaded() const;
    void set_budget(std::size_t bytes) { budget_ = bytes; }

    std::uint64_t epoch() const { return epoch_; }  // changes when a model becomes ready or leaves
    std::size_t bytes() const;                      // the slots in use
    std::size_t capacity() const;                   // the pool's buffer
    std::uint32_t models() const;                   // on the GPU
    bool loading() const;

private:
    struct Entry;
    struct Pool;
    void drop(Entry& e);
    std::uint32_t budget_slots(const Gpu& gpu) const;
    // Makes the pool `slots` long, with the slots in use where they are. False when the buffer cannot be made.
    bool grow(Gpu& gpu, std::uint32_t slots);
    // Makes the pool `slots` long and places what is in use again, tables from its start and pages from its end: how it
    // shrinks, and how free slots that lie apart are joined. A model that does not fit any more leaves.
    bool compact(Gpu& gpu, std::uint32_t slots, const ClusterCopy& copy);
    // Gives the model its slots. False when it has to wait or does not fit (its state says which).
    bool place(Gpu& gpu, const std::string& key, Entry& e, const ClusterCopy& copy);
    // Drops models nobody draws until `need` more slots fit; false when what is left in use leaves no room.
    bool make_room(std::uint32_t need, std::uint32_t slots);
    void upload(Entry& e, const ClusterCopy& copy, std::size_t& room);
    std::map<std::string, std::unique_ptr<Entry>> entries_;
    std::unique_ptr<Pool> pool_;
    std::uint64_t epoch_ = 0, frame_ = 0, build_ = 0, tick_ = 0;  // tick_: the updates so far
    std::uint64_t updated_ = 0;  // the last build a camera drew: without one nothing goes up
    std::size_t budget_ = kClusterBudgetBytes;
};

}  // namespace fa::render
