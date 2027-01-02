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
#include <span>
#include <string>
#include <string_view>
#include <vector>

namespace fa::render {

class Gpu;
struct MeshAsset;

// The pool of a scene: what all its models take together. A model that does not fit is drawn as a plain mesh, and a
// message says so.
inline constexpr int kMeshClusterMinBudgetMB = 16, kMeshClusterMaxBudgetMB = 2047;  // 32-bit words
inline constexpr std::size_t kClusterBudgetBytes = std::size_t(512) << 20;
// What render.meshClusterBudget `mb` means on the platform this binary was built for: 0 (unwritten) is 512 MB, 256 MB
// on Android and iOS; a written one is clamped to what the pool can be.
std::size_t cluster_budget_bytes(int mb);
// The builds a model nobody draws stays on the GPU: an instance drawn apart for a moment (a flash, a hover) does not read
// it again. When the budget is short it leaves after the builds whose frames may still be in flight.
inline constexpr std::uint64_t kClusterKeepBuilds = 120, kClusterInFlightBuilds = 3;
// What streaming copies to the GPU in one frame (tables, roots and pages, together) and in one round of a capture, the
// pages of the cluster files being read at a time and how many of them one frame asks for: what bounds the main thread's
// share of a frame, and the staging memory.
inline constexpr std::size_t kClusterUploadBytes = std::size_t(1) << 20, kClusterCaptureBytes = std::size_t(32) << 20;
inline constexpr std::size_t kClusterPagesInFlight = 16, kClusterReadsPerUpdate = 4;
// The updates a page stays wanted after the last view that asked for it (read back a few frames late).
inline constexpr std::uint64_t kClusterWantKeep = 30;
// The updates after a change in which a page left out for the budget may still find room, as older wants are lowered
// (after 8 updates) or run out (after kClusterWantKeep).
inline constexpr std::uint64_t kClusterSettleUpdates = kClusterWantKeep + 10;
// A resident page leaves for another one only when the other is wanted this much more (priorities are 1024 times the
// base 2 logarithm of the error on screen over the error allowed): 600 is half as much again.
inline constexpr std::uint32_t kClusterWantMargin = 600;
// The updates the loads and evictions of the statistics are counted over.
inline constexpr std::size_t kClusterStatsUpdates = 60;
// What the pool is made with at first; it doubles from there up to the budget, so that a small scene does not pay for it.
inline constexpr std::size_t kClusterPoolStart = std::size_t(16) << 20;
// A piece of a copy: `size` bytes from `src` of the data to `dst` of the buffer.
struct ClusterSegment {
    std::size_t src = 0, dst = 0, size = 0;
};
// Copies the pieces of `data` (`bytes` long) into `dst` through one staging buffer, outside passes. False when that
// failed.
using ClusterCopy =
    std::function<bool(const void* data, std::size_t bytes, gpu::Buffer dst, std::span<const ClusterSegment> pieces)>;

// Whether `mesh` is a model that a cluster file may stand for: a whole glTF asset whose import setting does not say no,
// large enough to have one or with one already, on a platform that has or can make it. Its file may still hold none.
bool may_have_clusters(const MeshAsset& mesh);

// The clusters of one model, on the GPU.
struct ClusterModel {
    gpu::View view{};        // of the pool, one for every model; it changes when the pool grows
    std::uint32_t base = 0;  // the word of the pool the model's tables start at
    std::uint32_t clusters = 0, levels = 0;
    std::uint32_t joints = 0;  // of a skinned model: its draws blend these many, all its skins one after the other
    std::uint64_t sourceTriangles = 0;
    std::vector<ClusterPart> parts;
    std::uint64_t serial = 0;  // of this placement in the pool: what the wants read back are matched with
    std::uint32_t pages = 0;   // of its cluster file: the words the kernels write its wants to
    std::uint64_t loads = 0;   // the pages that arrived since: each makes the cuts of the model finer
};

// The streaming of the pages, for game.render_stats and the tests.
struct ClusterStreamStats {
    std::uint32_t pages = 0, residentPages = 0;  // of the models on the GPU
    std::uint64_t bytes = 0;                     // the slots in use: tables and resident pages
    std::uint64_t poolBytes = 0;                 // the buffer they lie in, never past the budget
    std::uint32_t wantedPages = 0;               // that a view asks for, resident or not
    std::uint32_t missingPages = 0;              // of those, not resident
    std::uint32_t refusedPages = 0;              // wanted and left out at the last update: they do not fit the budget
    std::uint32_t loads = 0, evictions = 0;      // of the last kClusterStatsUpdates updates
    std::uint64_t totalLoads = 0, totalEvictions = 0;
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
    std::size_t budget() const { return budget_; }
    // Off (a device that cannot read a buffer back without waiting): every page is wanted, as far as the budget goes.
    void set_streaming(bool on);
    // Whether another frame would move streaming on without anything else changing; false once it is at rest, also when
    // the budget is too small for the view. Only what the last frame drew counts.
    bool busy() const;
    bool drawn() const { return updated_ == build_; }  // by a camera, at the last build
    void stir() { stirred_ = tick_; }                  // a view's cut changed: see kClusterSettleUpdates
    std::uint64_t changes() const { return totalLoads_ + totalEvictions_ + epoch_; }  // of what is resident
    // What the kernels wrote for the model of placement `serial`: a priority a file page, 0 none. They add to those of the
    // other views. During a capture only those it read itself (`now`) count, after clear_wants().
    void take_wants(std::uint64_t serial, std::span<const std::uint32_t> wants, bool now);
    void clear_wants();

    // A capture, from the first call to end_capture: update() streams nothing by itself, and complete() loads at once what
    // the wants last taken ask for. complete() returns the pages it loaded: the picture is drawn again until it is 0. The
    // GPU has to be idle (the wants were just read back). The pages of a view that does not fit the budget are the same
    // whatever was resident before the capture.
    void begin_capture();
    std::uint32_t complete(Gpu& gpu, const ClusterCopy& copy);
    void end_capture() { capturing_ = false; }

    std::uint64_t epoch() const { return epoch_; }  // changes when a model becomes ready or leaves
    std::size_t bytes() const;                      // the slots in use
    std::size_t capacity() const;                   // the pool's buffer
    std::uint32_t models() const;                   // on the GPU
    bool loading() const;
    ClusterStreamStats stats() const;
    // Tests: which pages of the file of model `key` are resident, one byte a page; empty for a model not in the store.
    std::vector<std::uint8_t> resident(const std::string& key) const;

private:
    struct Entry;
    struct Pool;
    struct PageLoad;
    void drop(Entry& e);
    // Queues `bytes` of `data` for the pool at `offset`; flush() sends what is queued and the table words that changed.
    void queue(const void* data, std::size_t bytes, std::size_t offset);
    void flush();
    // The priority of each page of `e` as of now: the wants that are fresh, passed up to the pages they depend on. Made
    // again only when a want changes or runs out.
    const std::vector<std::uint16_t>& priorities(Entry& e) const;
    // Writes which groups can be drawn now into the tables of `e`; what changed goes up with flush().
    void refresh_usable(Entry& e);
    // A page of a model on the GPU into the pool; false when its slots are not free or the copy failed.
    bool add_page(Entry& e, std::uint32_t page, const std::vector<std::vector<std::uint32_t>>& words);
    void evict_page(Entry& e, std::uint32_t page);
    // Evicts pages that are not roots, the least wanted first, while their priority is under `below` and `enough` says
    // no.
    void evict(std::uint32_t below, const std::function<bool()>& enough);
    // Takes the pages the jobs read, `room` bytes of them at most, and asks for those wanted next.
    void stream(Gpu& gpu, std::size_t room);
    std::uint32_t reserved() const;  // the slots of the pages being read
    std::uint32_t budget_slots(const Gpu& gpu) const;
    // Makes the pool `slots` long, with the slots in use where they are. False when the buffer cannot be made.
    bool grow(Gpu& gpu, std::uint32_t slots);
    // Makes the pool `slots` long and places what is in use again, tables from its start and pages from its end: how it
    // shrinks, and how free slots that lie apart are joined. A model that does not fit any more leaves.
    bool compact(Gpu& gpu, std::uint32_t slots);
    // Gives the model its slots. False when it has to wait or does not fit (its state says which).
    bool place(Gpu& gpu, const std::string& key, Entry& e);
    // Drops models nobody draws until `need` more slots fit; false when what is left in use leaves no room.
    bool make_room(std::uint32_t need, std::uint32_t slots);
    void upload(Entry& e, std::size_t& room);
    std::map<std::string, std::unique_ptr<Entry>> entries_;
    std::unique_ptr<Pool> pool_;
    std::uint64_t epoch_ = 0, frame_ = 0, build_ = 0, tick_ = 0;  // tick_: the updates so far
    std::uint64_t updated_ = 0;  // the last build a camera drew: without one nothing goes up
    std::size_t budget_ = cluster_budget_bytes(0);
    std::vector<std::unique_ptr<PageLoad>> loads_;
    const ClusterCopy* copy_ = nullptr;  // of the update or capture going on
    std::vector<std::uint8_t> staged_;
    std::vector<ClusterSegment> segments_;
    bool lost_ = false;  // a copy failed: what the pool holds is not known
    std::uint64_t serial_ = 0;
    bool streaming_ = true, capturing_ = false, pressed_ = false;  // pressed_: the capture's view does not fit
    std::vector<std::uint32_t> loaded_, evicted_;                  // per update, of the last kClusterStatsUpdates
    std::uint64_t totalLoads_ = 0, totalEvictions_ = 0;
    std::uint32_t refused_ = 0;
    std::uint64_t stirred_ = 0;  // the tick of the last change of a cut or of what is resident
    bool blocked_ = false;       // a wanted page waits for slots the frames in flight still hold
    bool unserved_ = false;      // a want changed since the last stream()
    bool aging_ = false;         // a model left out fits once those nobody draws are gone
};

}  // namespace fa::render
