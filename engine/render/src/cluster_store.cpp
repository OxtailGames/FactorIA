#include "cluster_store.h"

#include "fa/core/asset_manifest.h"
#include "fa/core/fs.h"
#include "fa/core/jobs.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/scene/mesh_cluster_file.h"
#include "fa/scene/mesh_cluster_model.h"
#include "fa/scene/mesh_displacement.h"

#include "gpu/device.h"
#include "renderer_gpu_scene.h"

#include <algorithm>
#include <cmath>
#include <optional>

#if defined(__APPLE__)
#include <TargetConditionals.h>
#endif

namespace fa::render {

std::size_t cluster_budget_bytes(int mb) {
#if defined(__ANDROID__) || (defined(__APPLE__) && TARGET_OS_IPHONE)
    constexpr int kDefaultMB = 256;
#else
    constexpr int kDefaultMB = int(kClusterBudgetBytes >> 20);
#endif
    const int chosen = mb <= 0 ? kDefaultMB : std::clamp(mb, kMeshClusterMinBudgetMB, kMeshClusterMaxBudgetMB);
    return std::size_t(chosen) << 20;
}

namespace {

// Whether this build of the engine can import a model (and so write its cluster file).
bool can_import() {
#if defined(__EMSCRIPTEN__) || defined(__ANDROID__) || (defined(__APPLE__) && TARGET_OS_IPHONE)
    return false;
#else
    return true;
#endif
}

float span(const Vec3& a, const Vec3& b) {
    return std::sqrt((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y) + (a.z - b.z) * (a.z - b.z));
}

// What a load job makes.
struct Loaded {
    ClusterTables tables;
    std::uint64_t tooBig = 0;  // the bytes of the tables and the root pages, when they alone pass the budget
    std::vector<std::vector<std::vector<std::uint32_t>>> pages;  // the words of each sub page of each file page
};

}  // namespace

struct ClusterStore::Entry {
    enum class State { Loading, Waiting, Uploading, Ready, None, NoRoom };
    State state = State::None;
    // What the mesh was when it was asked for: only compared, never followed, since the mesh may be gone.
    const MeshAsset* identity = nullptr;
    std::uint64_t version = 0;
    Vec3 boundsMin, boundsMax;
    std::vector<int> materials;  // SubMesh::gltfMaterial of its parts
    std::shared_ptr<Loaded> loaded;
    jobs::Handle handle;
    std::shared_ptr<ClusterModel> model;
    bool placed = false;               // it has its slots
    std::vector<std::uint32_t> words;  // the tables as they are in the pool: the records point at its pages' slots
    std::uint32_t tableSlot = 0;       // the first of the run of slots of its tables
    std::vector<std::vector<std::uint32_t>> pageSlots;             // of the sub pages of each file page
    std::vector<std::pair<std::uint32_t, std::uint32_t>> uploads;  // (page, sub) still to go up after the tables
    std::size_t upload = 0, uploadAt = 0;  // the piece being copied (0: the tables) and how far it is
    std::uint64_t used = 0;                // the last build that drew it
    std::uint32_t need = 0;                // the slots its tables and root pages take
    std::uint64_t serial = 0;
    std::vector<std::uint8_t> resident;  // one a file page: in the pool and in the tables
    std::vector<std::uint8_t> usable;    // one a group (usable_groups)
    std::vector<std::uint8_t> reading;   // one a file page: a job is reading it
    std::vector<std::uint16_t> want;     // one a file page: the priority a view gave it last
    std::vector<std::uint64_t> wantTick;
    bool damaged = false;              // a page could not be read: the model stays with what it has
    std::vector<std::uint32_t> dirty;  // words of the tables that changed and are not on the GPU yet
    // The cluster file the load went to and its time as it was read (-1: it was not there): the one beside the model
    // when there is one, else the project's cache.
    std::string file;
    std::int64_t fileTime = -1;
    bool watched = false;                   // no model came of the file: asked again when it changes
    std::uint32_t wanted = 0, missing = 0;  // pages the views ask for past the roots, as of the last stream()
    // priorities(): the last answer, good until `priorityUntil` unless a want changed (`stale`).
    std::vector<std::uint16_t> priority;
    std::uint64_t priorityUntil = 0;
    bool stale = true;
};

// A page of a model being read by a job.
struct ClusterStore::PageLoad {
    std::uint64_t serial = 0;
    std::uint32_t page = 0, slots = 0;
    struct Data {
        std::vector<std::vector<std::uint32_t>> words;
        std::string why;
    };
    std::shared_ptr<Data> data = std::make_shared<Data>();
    jobs::Handle handle;
};

// The slots of the pool.
struct ClusterStore::Pool {
    enum : std::uint8_t { kFree, kUsed, kRetiring };
    gpu::Buffer buffer{};
    gpu::View view{};
    std::vector<std::uint8_t> state;                                // one a slot
    std::vector<std::pair<std::uint64_t, std::uint32_t>> retiring;  // (the update from which it is free, slot)
    std::uint32_t used = 0;

    std::uint32_t slots() const { return std::uint32_t(state.size()); }
    std::uint32_t free() const { return slots() - used - std::uint32_t(retiring.size()); }
    // A slot a frame in flight may still read: free again after the builds in flight.
    void retire(std::uint32_t slot, std::uint64_t tick) {
        if (slot >= slots() || state[slot] != kUsed) return;
        state[slot] = kRetiring;
        retiring.emplace_back(tick + kClusterInFlightBuilds, slot);
        --used;
    }
    void release(std::uint64_t tick) {
        std::erase_if(retiring, [&](const auto& r) {
            if (r.first > tick) return false;
            state[r.second] = kFree;
            return true;
        });
    }
    void take(std::uint32_t slot) {
        state[slot] = kUsed;
        ++used;
    }
    // The first free run of `n` slots (the tables of a model lie in one run, at the pool's start).
    std::optional<std::uint32_t> run(std::uint32_t n) const {
        std::uint32_t length = 0;
        for (std::uint32_t s = 0; s < slots(); ++s) {
            length = state[s] == kFree ? length + 1 : 0;
            if (length == n) return s + 1 - n;
        }
        return std::nullopt;
    }
    // The last free slot (pages go from the pool's end, away from the tables).
    std::optional<std::uint32_t> last() const {
        for (std::uint32_t s = slots(); s > 0; --s)
            if (state[s - 1] == kFree) return s - 1;
        return std::nullopt;
    }
};

namespace {

bool make_pool_buffer(Gpu& gpu, std::uint32_t slots, gpu::Buffer& buffer, gpu::View& view) {
    gpu::Device& device = gpu.device();
    gpu::BufferDesc d{};
    d.size = std::size_t(slots) * kClusterSlotBytes;
    d.usage.storageBuffer = true;
    d.usage.copySrc = true;  // the pool grows by copying itself
    d.usage.copyDst = true;
    d.label = "mesh-clusters";
    buffer = device.make_buffer(d);
    view = {};
    if (buffer.id && device.state(buffer) == gpu::ResourceState::Valid) {
        gpu::ViewDesc vd{};
        vd.storageBuffer.buffer = buffer;
        vd.label = "mesh-clusters";
        view = device.make_view(vd);
    }
    if (view.id && device.state(view) == gpu::ResourceState::Valid) return true;
    if (view.id) device.destroy_view(view);
    if (buffer.id) device.destroy_buffer(buffer);
    buffer = {};
    view = {};
    return false;
}

void destroy_pool_buffer(Gpu& gpu, gpu::Buffer& buffer, gpu::View& view) {
    if (view.id) gpu.device().destroy_view(view);
    if (buffer.id) gpu.device().destroy_buffer(buffer);
    buffer = {};
    view = {};
}

std::uint32_t slots_of(const std::vector<std::uint32_t>& words) {
    return std::uint32_t((words.size() + kClusterSlotWords - 1) / kClusterSlotWords);
}

// The records of a model's tables point at the slots its pages have.
void point_records(const ClusterTables& tables, const std::vector<std::vector<std::uint32_t>>& pageSlots,
                   std::uint32_t page, std::vector<std::uint32_t>& words) {
    const std::uint32_t clustersAt = words[6];
    for (const std::uint32_t n : tables.pages[page].records) {
        const ClusterPlace& place = tables.places[n];
        const std::uint32_t slot = pageSlots[page][place.sub] * kClusterSlotWords;
        const std::uint32_t at = clustersAt + n * kClusterRecordWords;
        words[at + 7] = slot + place.vertexAt;
        words[at + 8] = slot + place.triangleAt;
    }
}

}  // namespace

ClusterStore::ClusterStore()
    : pool_(std::make_unique<Pool>()), loaded_(kClusterStatsUpdates), evicted_(kClusterStatsUpdates) {}
ClusterStore::~ClusterStore() = default;

std::size_t ClusterStore::bytes() const { return std::size_t(pool_->used) * kClusterSlotBytes; }
std::size_t ClusterStore::capacity() const { return std::size_t(pool_->slots()) * kClusterSlotBytes; }

std::uint32_t ClusterStore::budget_slots(const Gpu& gpu) const {
    std::uint64_t bytes = budget_;
    // A shader reads no further than the largest storage buffer of the device (Vulkan says 128 MB on some).
    const std::uint64_t range = gpu.device().limits().maxStorageBufferRange;
    if (range) bytes = std::min<std::uint64_t>(bytes, range);
    // The kernels address the pool in words: 32 bits, and no more than 2 GB.
    bytes = std::min<std::uint64_t>(bytes, std::uint64_t(1) << 31);
    return std::uint32_t(bytes / kClusterSlotBytes);
}

void ClusterStore::queue(const void* data, std::size_t bytes, std::size_t offset) {
    const std::size_t at = staged_.size();
    const std::uint8_t* from = static_cast<const std::uint8_t*>(data);
    staged_.insert(staged_.end(), from, from + bytes);
    segments_.push_back({at, offset, bytes});
}

void ClusterStore::flush() {
    for (auto& [key, slot] : entries_) {
        Entry& e = *slot;
        if (e.dirty.empty() || !e.placed) continue;
        std::sort(e.dirty.begin(), e.dirty.end());
        // Words that lie close go up as one piece.
        for (std::size_t i = 0; i < e.dirty.size();) {
            std::size_t j = i + 1;
            while (j < e.dirty.size() && e.dirty[j] - e.dirty[j - 1] <= 64) ++j;
            const std::uint32_t first = e.dirty[i], end = e.dirty[j - 1] + 1;
            queue(e.words.data() + first, std::size_t(end - first) * 4,
                  std::size_t(e.tableSlot) * kClusterSlotBytes + std::size_t(first) * 4);
            i = j;
        }
        e.dirty.clear();
    }
    // In copies of kClusterCaptureBytes at most, which is what bounds the staging buffer of one.
    std::vector<ClusterSegment> piece;
    std::size_t start = 0, bytes = 0;  // of `staged_`, where the segments lie one after another
    const auto send = [&] {
        if (piece.empty()) return;
        if (!copy_ || !(*copy_)(staged_.data() + start, bytes, pool_->buffer, piece)) lost_ = true;
        start += bytes;
        bytes = 0;
        piece.clear();
    };
    for (const ClusterSegment& segment : segments_)
        for (std::size_t done = 0; done < segment.size;) {
            const std::size_t n = std::min(segment.size - done, kClusterCaptureBytes - bytes);
            piece.push_back({bytes, segment.dst + done, n});
            bytes += n;
            done += n;
            if (bytes == kClusterCaptureBytes) send();
        }
    send();
    staged_.clear();
    segments_.clear();
}

void ClusterStore::drop(Entry& e) {
    if (e.placed) {
        const std::uint32_t tableSlots = slots_of(e.words);
        for (std::uint32_t s = 0; s < tableSlots; ++s) pool_->retire(e.tableSlot + s, tick_);
        for (const auto& page : e.pageSlots)
            for (const std::uint32_t s : page) pool_->retire(s, tick_);
        e.pageSlots.clear();
        e.placed = false;
    }
    e.words.clear();
    e.dirty.clear();
    e.uploads.clear();
    e.loaded.reset();
    e.resident.clear();
    e.usable.clear();
    e.reading.clear();
    e.want.clear();
    e.wantTick.clear();
    e.priority.clear();
    e.stale = true;
    std::erase_if(loads_, [&](const auto& l) { return l->serial == e.serial; });
    e.serial = 0;
    if (e.model) {
        e.model->view = {};
        e.model.reset();
        ++epoch_;
    }
}

void ClusterStore::reset(Gpu* gpu) {
    entries_.clear();
    loads_.clear();
    std::fill(loaded_.begin(), loaded_.end(), 0u);
    std::fill(evicted_.begin(), evicted_.end(), 0u);
    refused_ = 0;
    staged_.clear();
    segments_.clear();
    lost_ = false;
    blocked_ = aging_ = unserved_ = false;
    if (gpu) destroy_pool_buffer(*gpu, pool_->buffer, pool_->view);
    *pool_ = {};
    ++epoch_;
}

void ClusterStore::sweep(Gpu& gpu, const std::vector<std::string_view>& used) {
    ++build_;
    for (const std::string_view key : used)
        if (const auto it = entries_.find(std::string(key)); it != entries_.end()) it->second->used = build_;
    std::uint32_t idle = 0;  // held by models not drawn for long enough to be dropped when another needs the room
    for (const auto& [key, slot] : entries_)
        if (slot->placed && build_ - slot->used >= kClusterInFlightBuilds) idle += slot->need;
    const std::uint32_t held = pool_->used - std::min(pool_->used, idle);
    const std::uint32_t slots = budget_slots(gpu);
    // All that the models nobody draws hold, and what left them already and is still in flight.
    std::uint64_t gone = pool_->retiring.size();
    for (const auto& [key, slot] : entries_) {
        if (!slot->placed || slot->used >= build_) continue;
        gone += slots_of(slot->words);
        for (const auto& page : slot->pageSlots) gone += page.size();
    }
    aging_ = false;
    for (auto it = entries_.begin(); it != entries_.end();) {
        Entry& e = *it->second;
        bool leaves = build_ - e.used > kClusterKeepBuilds;
        // Nothing is read for these two: they are asked again as soon as the answer can be another one.
        leaves = leaves || (e.state == Entry::State::NoRoom && std::uint64_t(held) + e.need <= slots);
        leaves = leaves || ((e.watched || e.damaged) && build_ % 30 == 0 && fs::modified_time(e.file) != e.fileTime);
        if (!leaves) {
            aging_ =
                aging_ || (e.state == Entry::State::NoRoom && e.used == build_ &&
                           std::uint64_t(pool_->used) - std::min<std::uint64_t>(pool_->used, gone) + e.need <= slots);
            ++it;
            continue;
        }
        drop(e);
        it = entries_.erase(it);
    }
}

bool ClusterStore::make_room(std::uint32_t need, std::uint32_t slots) {
    if (need > slots) return false;  // it never fits: nobody leaves for it
    // The finer pages of every model go before a model does.
    evict(0x10000, [&] { return std::uint64_t(pool_->used) + need <= slots; });
    if (std::uint64_t(pool_->used) + need <= slots) return true;
    std::uint32_t idle = 0;  // held by models that are not drawn now, whatever their age
    for (auto& [key, slot] : entries_) {
        Entry& e = *slot;
        if (!e.placed || e.used >= build_) continue;
        if (std::uint64_t(pool_->used) + need > slots && build_ - e.used >= kClusterInFlightBuilds) {
            drop(e);
            e.identity = nullptr;  // find() reads it again
            e.state = Entry::State::None;
        } else {
            idle += e.need;
        }
    }
    return std::uint64_t(pool_->used - std::min(pool_->used, idle)) + need <= slots;
}

bool ClusterStore::grow(Gpu& gpu, std::uint32_t slots) {
    if (slots <= pool_->slots()) return true;
    flush();  // what is queued belongs to the buffer that is copied
    gpu::Buffer buffer{};
    gpu::View view{};
    if (!make_pool_buffer(gpu, slots, buffer, view)) return false;
    if (pool_->buffer.id) {
        gpu::BufferCopy c{};
        c.src = pool_->buffer;
        c.dst = buffer;
        c.size = std::size_t(pool_->slots()) * kClusterSlotBytes;
        gpu.commands().copy_buffer_to_buffer(c);
        gpu.note_work();
        destroy_pool_buffer(gpu, pool_->buffer, pool_->view);
    }
    pool_->buffer = buffer;
    pool_->view = view;
    pool_->state.resize(slots, Pool::kFree);
    for (auto& [key, slot] : entries_)
        if (slot->model) slot->model->view = view;
    return true;
}

bool ClusterStore::compact(Gpu& gpu, std::uint32_t slots) {
    flush();  // what is queued belongs to the buffer that is copied
    Pool next;
    if (slots && !make_pool_buffer(gpu, slots, next.buffer, next.view)) return false;
    next.state.assign(slots, Pool::kFree);
    // The models that were drawn last keep their place.
    std::vector<std::pair<const std::string*, Entry*>> placed;
    for (auto& [key, slot] : entries_)
        if (slot->placed) placed.emplace_back(&key, slot.get());
    std::stable_sort(placed.begin(), placed.end(),
                     [](const auto& a, const auto& b) { return a.second->used > b.second->used; });
    for (auto& [key, entry] : placed) {
        Entry& e = *entry;
        const std::uint32_t tableSlots = slots_of(e.words);
        const auto table = next.run(tableSlots);
        std::uint32_t pageCount = 0;
        for (const auto& page : e.pageSlots) pageCount += std::uint32_t(page.size());
        // A page is whole in the pool or not there at all.
        if (!table || next.free() < tableSlots + pageCount) {
            e.placed = false;  // its old slots go with the old pool
            drop(e);
            e.state = Entry::State::NoRoom;
            FA_WARN(
                "render",
                "render.meshClusters: {} is drawn as a plain mesh: the clusters of the models in use fill their GPU "
                "budget of {} MB. Raise render.meshClusterBudget or use fewer clustered models at once.",
                *key, budget_ >> 20);
            continue;
        }
        for (std::uint32_t s = 0; s < tableSlots; ++s) next.take(*table + s);
        for (std::uint32_t p = 0; p < e.pageSlots.size(); ++p) {
            for (std::uint32_t& slot : e.pageSlots[p]) {
                const std::uint32_t to = *next.last();
                next.take(to);
                // A model still going up starts again: only what is whole moves.
                if (e.state == Entry::State::Ready) {
                    gpu::BufferCopy c{};
                    c.src = pool_->buffer;
                    c.srcOffset = std::size_t(slot) * kClusterSlotBytes;
                    c.dst = next.buffer;
                    c.dstOffset = std::size_t(to) * kClusterSlotBytes;
                    c.size = kClusterSlotBytes;
                    gpu.commands().copy_buffer_to_buffer(c);
                    gpu.note_work();
                }
                slot = to;
            }
        }
        // Only a resident page has slots to point at: the others are not drawn until they come again.
        for (std::uint32_t p = 0; p < e.pageSlots.size(); ++p)
            if (!e.pageSlots[p].empty()) point_records(e.loaded->tables, e.pageSlots, p, e.words);
        e.tableSlot = *table;
        if (e.model) {
            e.model->base = *table * kClusterSlotWords;
            e.model->view = next.view;
        }
    }
    destroy_pool_buffer(gpu, pool_->buffer, pool_->view);
    *pool_ = std::move(next);
    for (auto& [key, entry] : placed) {
        Entry& e = *entry;
        if (!e.placed) continue;
        e.upload = 0;
        e.uploadAt = 0;
        if (e.state != Entry::State::Ready) continue;  // upload() takes it from the start
        e.dirty.clear();
        queue(e.words.data(), e.words.size() * 4, std::size_t(e.tableSlot) * kClusterSlotBytes);
    }
    ++epoch_;
    return true;
}

bool ClusterStore::place(Gpu& gpu, const std::string& key, Entry& e) {
    const ClusterTables& tables = e.loaded->tables;
    const std::uint32_t slots = budget_slots(gpu);
    const std::uint32_t tableSlots = std::uint32_t(tables.table_slots());
    const auto refuse = [&] {
        FA_WARN("render",
                "render.meshClusters: {} is drawn as a plain mesh: the clusters of the models in use fill their "
                "GPU budget of {} MB. Raise render.meshClusterBudget or use fewer clustered models at once.",
                key, budget_ >> 20);
        e.loaded.reset();
        e.state = Entry::State::NoRoom;
        return false;
    };
    if (e.need > slots) return refuse();
    const auto fits = [&] { return pool_->free() >= e.need && pool_->run(tableSlots).has_value(); };
    if (!fits() && pool_->slots() < slots) {
        const std::uint64_t want =
            std::max<std::uint64_t>({std::uint64_t(pool_->slots()) * 2, kClusterPoolStart / kClusterSlotBytes,
                                     std::uint64_t(pool_->slots() - pool_->free()) + e.need});
        const std::uint32_t to = std::uint32_t(std::min<std::uint64_t>(want, slots));
        if (!grow(gpu, to) || (!fits() && !grow(gpu, slots))) {
            FA_WARN("render",
                    "render.meshClusters: {} is drawn as a plain mesh: a buffer of {} MB could not be made (out of GPU "
                    "memory, or larger than the device allows)",
                    key, (std::size_t(to) * kClusterSlotBytes) >> 20);
            e.loaded.reset();
            e.state = Entry::State::None;
            return false;
        }
    }
    if (!fits()) {
        // Enough is free but no run is long enough for the tables: everything moves together.
        if (pool_->free() >= e.need && pool_->retiring.empty()) (void)compact(gpu, pool_->slots());
        if (!fits()) {
            if (pool_->free() + pool_->retiring.size() >= e.need) return false;  // the frames in flight have to end
            if (!make_room(e.need, slots)) return refuse();
            return false;
        }
    }
    // It starts with its root pages: the rest come as the views ask for them.
    const std::size_t pages = tables.pages.size();
    e.resident.assign(pages, 0);
    for (std::uint32_t p = 0; p < tables.residentPages && p < pages; ++p) e.resident[p] = 1;
    e.reading.assign(pages, 0);
    e.want.assign(pages, 0);
    e.wantTick.assign(pages, 0);
    e.stale = true;
    e.serial = ++serial_;
    e.words = tables.words;
    usable_groups(tables, e.resident, e.usable);
    std::vector<std::uint32_t> changed;
    apply_usable(tables, e.usable, e.words, changed);
    e.tableSlot = *pool_->run(tableSlots);
    for (std::uint32_t s = 0; s < tableSlots; ++s) pool_->take(e.tableSlot + s);
    e.pageSlots.assign(tables.pages.size(), {});
    e.uploads.clear();
    for (std::uint32_t p = 0; p < tables.pages.size(); ++p) {
        if (!e.resident[p]) continue;
        for (std::uint32_t s = 0; s < tables.page_slots(p); ++s) {
            const std::uint32_t slot = *pool_->last();
            pool_->take(slot);
            e.pageSlots[p].push_back(slot);
            e.uploads.emplace_back(p, s);
        }
        point_records(tables, e.pageSlots, p, e.words);
    }
    e.placed = true;
    e.upload = 0;
    e.uploadAt = 0;
    auto model = std::make_shared<ClusterModel>();
    model->view = pool_->view;
    model->base = e.tableSlot * kClusterSlotWords;
    model->clusters = tables.clusters;
    model->levels = tables.levels;
    model->joints = tables.joints;
    model->sourceTriangles = tables.sourceTriangles;
    model->parts = tables.parts;
    model->serial = e.serial;
    model->pages = std::uint32_t(pages);
    e.model = std::move(model);
    e.state = Entry::State::Uploading;
    return true;
}

void ClusterStore::upload(Entry& e, std::size_t& room) {
    while (e.upload <= e.uploads.size()) {
        const std::uint8_t* from = nullptr;
        std::size_t size = 0, to = 0;
        if (e.upload == 0) {
            from = reinterpret_cast<const std::uint8_t*>(e.words.data());
            size = e.words.size() * 4;
            to = std::size_t(e.tableSlot) * kClusterSlotBytes;
        } else {
            const auto [page, sub] = e.uploads[e.upload - 1];
            const std::vector<std::uint32_t>& words = e.loaded->pages[page][sub];
            from = reinterpret_cast<const std::uint8_t*>(words.data());
            size = words.size() * 4;
            to = std::size_t(e.pageSlots[page][sub]) * kClusterSlotBytes;
        }
        const std::size_t piece = std::min(room, size - e.uploadAt) & ~std::size_t(3);
        if (!piece) return;
        queue(from + e.uploadAt, piece, to + e.uploadAt);
        e.uploadAt += piece;
        room -= piece;
        if (e.uploadAt < size) return;
        ++e.upload;
        e.uploadAt = 0;
    }
}

void ClusterStore::wait_loaded() const {
    for (const auto& [name, e] : entries_)
        if (e->state == Entry::State::Loading) (void)jobs::wait(e->handle);
}

std::uint32_t ClusterStore::models() const {
    std::uint32_t n = 0;
    for (const auto& [name, e] : entries_) n += e->state == Entry::State::Ready ? 1u : 0u;
    return n;
}

bool ClusterStore::loading() const {
    // Of the models the last build drew: one nobody draws is not part of a picture. Without a camera that draws them
    // nothing moves on, and a capture that waited would draw for nothing.
    if (updated_ != build_) return false;
    if (!streaming_ && !loads_.empty()) return true;
    return std::any_of(entries_.begin(), entries_.end(), [this](const auto& e) {
        const Entry::State s = e.second->state;
        return e.second->used >= build_ &&
               (s == Entry::State::Loading || s == Entry::State::Waiting || s == Entry::State::Uploading);
    });
}

bool ClusterStore::busy() const {
    if (!drawn()) return false;  // no camera drew the last build: a frame like it moves nothing on
    // Wants arrive after the frame's stream(): the next one serves them.
    if (unserved_ || !loads_.empty() || blocked_ || aging_) return true;
    if (refused_ && tick_ - stirred_ <= kClusterSettleUpdates) return true;
    return loading();
}

bool may_have_clusters(const MeshAsset& mesh) {
    if (mesh.placeholder) return false;
    const std::string& key = mesh.key;
    if (displacement::is_name(key)) return mesh.displacedFile;  // the pair's own file, once it is current
    const std::string extension = to_lower(fs::extension(key));
    if ((extension != ".glb" && extension != ".gltf") || key.find('#') != std::string::npos) return false;
    const Json entry = assets::entry(key);
    std::string warning;
    const clusters::Mode mode = entry.is_object() && entry.contains("import")
                                    ? clusters::mode_of(entry.at("import"), &warning)
                                    : clusters::Mode::Auto;
    if (mode == clusters::Mode::Off) return false;
    std::uint64_t triangles = 0;
    for (const SubMesh& p : mesh.parts) triangles += std::uint64_t(std::max(p.indexCount, 0)) / 3;
    // A small model has no file unless its import setting asks for one: nothing to read, nothing to say.
    if (mode == clusters::Mode::Auto && triangles < clusters::kAutoTriangles &&
        !fs::exists(key + clusters::kClusterExtension) && !fs::exists(clusters::cache_path(key)))
        return false;
    // A package holds the file beside its model or none at all, and a phone or a browser cannot rebuild one: the model is
    // drawn whole, without reading and analysing it for a message nobody can act on there.
    if ((fs::pack_mounted() || !can_import()) && !fs::exists(key + clusters::kClusterExtension)) return false;
    return true;
}

std::shared_ptr<const ClusterModel> ClusterStore::find(Gpu& gpu, const MeshAsset& mesh, const ImportLimits& limits) {
    (void)gpu;
    if (mesh.placeholder) return nullptr;
    std::unique_ptr<Entry>& slot = entries_[mesh.key];
    if (slot && slot->identity == &mesh && slot->version == mesh.geometryVersion) {
        slot->used = build_;
        return slot->state == Entry::State::Ready ? slot->model : nullptr;
    }
    // New, loaded again or edited: what was there leaves at once, with its slots.
    if (slot) drop(*slot);
    slot = std::make_unique<Entry>();
    Entry& e = *slot;
    e.identity = &mesh;
    e.version = mesh.geometryVersion;
    e.used = build_;
    e.boundsMin = mesh.bmin;
    e.boundsMax = mesh.bmax;
    for (const SubMesh& p : mesh.parts) e.materials.push_back(p.gltfMaterial);

    if (!may_have_clusters(mesh)) return nullptr;
    const std::string& key = mesh.key;
    e.state = Entry::State::Loading;
    e.loaded = std::make_shared<Loaded>();
    e.handle = jobs::submit("mesh-clusters",
                            [out = e.loaded, key, limits, budget = budget_, cached = clusters::cache_path(key)] {
                                out->tables = load_cluster_tables(key, limits);
                                ClusterTables& t = out->tables;
                                if (t.file.empty()) {  // none could be made: the cache is where one would come
                                    t.file = cached;
                                    t.fileTime = fs::modified_time(cached);
                                }
                                if (!t.why.empty()) return;
                                // Only the tables and the root pages have to fit at once.
                                std::uint64_t least = t.words.size();
                                for (std::uint32_t p = 0; p < t.residentPages && p < t.pages.size(); ++p)
                                    for (const std::uint32_t n : t.pages[p].subWords) least += n;
                                if (least * 4 > budget) {
                                    out->tooBig = least * 4;
                                    return;
                                }
                                out->pages.resize(t.pages.size());
                                for (std::uint32_t p = 0; p < t.residentPages && p < t.pages.size(); ++p) {
                                    std::string why;
                                    out->pages[p] = load_cluster_page(t, p, why);
                                    if (!why.empty()) {
                                        t.why = std::move(why);
                                        t.fix = clusters::kImportAgain;
                                        return;
                                    }
                                }
                            });
    return nullptr;
}

const std::vector<std::uint16_t>& ClusterStore::priorities(Entry& e) const {
    if (!e.stale && tick_ <= e.priorityUntil) return e.priority;
    const ClusterTables& t = e.loaded->tables;
    std::vector<std::uint16_t>& out = e.priority;
    out.assign(t.pages.size(), 0);
    e.stale = false;
    e.priorityUntil = ~std::uint64_t(0);
    for (std::size_t p = 0; p < out.size(); ++p) {
        if (!streaming_) {
            out[p] = 1;
        } else if (e.want[p] && tick_ - e.wantTick[p] <= kClusterWantKeep) {
            out[p] = e.want[p];
            e.priorityUntil = std::min(e.priorityUntil, e.wantTick[p] + kClusterWantKeep);
        }
    }
    // A page is no use without the pages above it: they are wanted at least as much. A page holds groups of more than one
    // level, so the pass is repeated until nothing rises.
    for (bool rose = true; rose;) {
        rose = false;
        for (std::size_t i = t.groupOrder.size(); i > 0; --i) {
            const std::uint32_t g = t.groupOrder[i - 1];
            const std::uint16_t here = out[t.groupPage[g]];
            for (std::uint32_t k = t.parentsAt[g]; k < t.parentsAt[g + 1]; ++k) {
                std::uint16_t& above = out[t.groupPage[t.parents[k]]];
                if (above >= here) continue;
                above = here;
                rose = true;
            }
        }
    }
    return out;
}

void ClusterStore::clear_wants() {
    for (auto& [key, slot] : entries_) {
        std::fill(slot->want.begin(), slot->want.end(), std::uint16_t(0));
        slot->stale = true;
    }
}

void ClusterStore::set_streaming(bool on) {
    if (on == streaming_) return;
    streaming_ = on;
    for (auto& [key, slot] : entries_) slot->stale = true;
}

void ClusterStore::take_wants(std::uint64_t serial, std::span<const std::uint32_t> wants, bool now) {
    if (capturing_ && !now) return;
    for (auto& [key, slot] : entries_) {
        Entry& e = *slot;
        if (e.serial != serial || !serial) continue;
        for (std::size_t p = 0; p < std::min(wants.size(), e.want.size()); ++p) {
            const std::uint16_t v = std::uint16_t(std::min<std::uint32_t>(wants[p], 0xffffu));
            // Another view's lower want does not lower one that is fresh.
            if (v && (v >= e.want[p] || tick_ - e.wantTick[p] > 8)) {
                const bool fresh = tick_ - e.wantTick[p] <= kClusterWantKeep;
                if (!fresh || v != e.want[p]) e.stale = true;
                // More of a page that is not there: the next stream() has something to do.
                if ((!fresh || v > e.want[p]) && !e.resident[p]) unserved_ = true;
                e.want[p] = v;
                e.wantTick[p] = tick_;
            }
        }
        return;
    }
}

void ClusterStore::refresh_usable(Entry& e) {
    const ClusterTables& t = e.loaded->tables;
    usable_groups(t, e.resident, e.usable);
    apply_usable(t, e.usable, e.words, e.dirty);
}

bool ClusterStore::add_page(Entry& e, std::uint32_t page, const std::vector<std::vector<std::uint32_t>>& words) {
    const ClusterTables& t = e.loaded->tables;
    if (words.size() != t.page_slots(page) || pool_->free() < words.size()) return false;
    for (const std::vector<std::uint32_t>& sub : words) {
        const std::uint32_t slot = *pool_->last();
        pool_->take(slot);
        e.pageSlots[page].push_back(slot);
        queue(sub.data(), sub.size() * 4, std::size_t(slot) * kClusterSlotBytes);
    }
    e.resident[page] = 1;
    point_records(t, e.pageSlots, page, e.words);
    for (const std::uint32_t n : t.pages[page].records) {
        e.dirty.push_back(e.words[6] + n * kClusterRecordWords + 7);
        e.dirty.push_back(e.words[6] + n * kClusterRecordWords + 8);
    }
    refresh_usable(e);
    ++loaded_[tick_ % kClusterStatsUpdates];
    ++totalLoads_;
    if (e.model) ++e.model->loads;
    return true;
}

void ClusterStore::evict_page(Entry& e, std::uint32_t page) {
    // The tables stop naming it with the same flush: what is drawn from this frame on does not read its slots.
    e.resident[page] = 0;
    refresh_usable(e);
    for (const std::uint32_t s : e.pageSlots[page]) pool_->retire(s, tick_);
    e.pageSlots[page].clear();
    ++evicted_[tick_ % kClusterStatsUpdates];
    ++totalEvictions_;
}

void ClusterStore::evict(std::uint32_t below, const std::function<bool()>& enough) {
    if (enough()) return;
    struct Victim {
        std::uint16_t priority;
        std::uint32_t page;
        std::size_t model;  // in `models`
    };
    struct Model {
        Entry* entry;
        std::vector<std::uint32_t> hanging;  // per page, the resident pages that need it
    };
    // Adds `step` to the pages above page `q` of a model.
    const auto count = [](Model& m, std::uint32_t q, std::uint32_t step) {
        const ClusterTables& t = m.entry->loaded->tables;
        for (const std::uint32_t g : t.pages[q].groups)
            for (std::uint32_t k = t.parentsAt[g]; k < t.parentsAt[g + 1]; ++k)
                if (const std::uint32_t p = t.groupPage[t.parents[k]]; p != q) m.hanging[p] += step;
    };
    std::vector<Model> models;
    std::vector<Victim> victims;
    for (auto& [key, slot] : entries_) {
        Entry& e = *slot;
        if (e.state != Entry::State::Ready) continue;
        const std::vector<std::uint16_t>& wanted = priorities(e);
        Model m{&e, std::vector<std::uint32_t>(e.resident.size(), 0)};
        for (std::uint32_t p = 0; p < e.resident.size(); ++p)
            if (e.resident[p]) count(m, p, 1u);
        for (std::uint32_t p = e.loaded->tables.residentPages; p < e.resident.size(); ++p) {
            const std::uint16_t priority = e.used >= build_ ? wanted[p] : 0;
            if (e.resident[p] && priority < below) victims.push_back({priority, p, models.size()});
        }
        models.push_back(std::move(m));
    }
    // Of two wanted alike, the later page of the file, which is the finer one.
    std::stable_sort(victims.begin(), victims.end(), [](const Victim& a, const Victim& b) {
        return a.priority != b.priority ? a.priority < b.priority : a.page > b.page;
    });
    // The least wanted page that no resident page needs, again and again. Pages that need each other (they hold groups of
    // several levels) leave in the second round: the cut is closed over any set of pages.
    for (const bool any : {false, true}) {
        for (std::size_t i = 0; i < victims.size();) {
            if (enough()) return;
            const Victim& v = victims[i];
            Model& m = models[v.model];
            if (!m.entry->resident[v.page] || (!any && m.hanging[v.page])) {
                ++i;
                continue;
            }
            count(m, v.page, ~0u);  // one less
            evict_page(*m.entry, v.page);
            i = 0;
        }
    }
}

std::uint32_t ClusterStore::reserved() const {
    std::uint32_t n = 0;
    for (const auto& l : loads_) n += l->slots;
    return n;
}

void ClusterStore::stream(Gpu& gpu, std::size_t room) {
    refused_ = 0;
    unserved_ = false;
    const auto owner = [this](std::uint64_t serial) -> std::pair<const std::string*, Entry*> {
        for (auto& [key, slot] : entries_)
            if (slot->serial == serial) return {&key, slot.get()};
        return {nullptr, nullptr};
    };
    // What the jobs read, in the order it was asked for.
    for (auto it = loads_.begin(); it != loads_.end() && room;) {
        PageLoad& load = **it;
        if (!load.handle.done()) {
            ++it;
            continue;
        }
        const auto [key, e] = owner(load.serial);
        if (e && e->state == Entry::State::Ready) {
            e->reading[load.page] = 0;
            if (!load.data->why.empty()) {
                if (!e->damaged)
                    FA_WARN("render", "render.meshClusters: {} stays as detailed as it is now: {}. {}", *key,
                            load.data->why, clusters::kImportAgain);
                e->damaged = true;
            } else if (add_page(*e, load.page, load.data->words)) {
                const std::size_t bytes = std::size_t(load.slots) * kClusterSlotBytes;
                room -= std::min(room, bytes);
            }
        }
        it = loads_.erase(it);
    }

    struct Wanted {
        std::uint16_t priority;
        std::uint32_t page;
        const std::string* key;
        Entry* entry;
    };
    std::vector<Wanted> wanted;
    for (auto& [key, slot] : entries_) {
        Entry& e = *slot;
        if (e.state != Entry::State::Ready || e.damaged || e.used < build_) continue;
        const std::vector<std::uint16_t>& priority = priorities(e);
        e.wanted = e.missing = 0;
        for (std::uint32_t p = 0; p < e.resident.size(); ++p) {
            if (p >= e.loaded->tables.residentPages && priority[p]) {
                ++e.wanted;
                e.missing += e.resident[p] ? 0u : 1u;
            }
            if (priority[p] && !e.resident[p] && !e.reading[p]) wanted.push_back({priority[p], p, &key, &e});
        }
    }
    // The most wanted first; of two alike, the earlier page of the file, which is the coarser one.
    std::stable_sort(wanted.begin(), wanted.end(), [](const Wanted& a, const Wanted& b) {
        return a.priority != b.priority ? a.priority > b.priority : a.page < b.page;
    });
    const std::uint32_t slots = budget_slots(gpu);
    std::size_t asked = 0;
    for (std::size_t i = 0;
         i < wanted.size() && loads_.size() < kClusterPagesInFlight && asked < kClusterReadsPerUpdate; ++i, ++asked) {
        const Wanted& w = wanted[i];
        const std::uint32_t need = std::uint32_t(w.entry->loaded->tables.page_slots(w.page));
        const std::uint32_t held = reserved();
        if (pool_->free() < std::uint64_t(held) + need && pool_->slots() < slots) {
            const std::uint64_t to =
                std::max<std::uint64_t>(std::uint64_t(pool_->slots()) * 2, std::uint64_t(pool_->slots()) + held + need);
            (void)grow(gpu, std::uint32_t(std::min<std::uint64_t>(to, slots)));
        }
        if (pool_->free() < std::uint64_t(held) + need) {
            const auto coming = [&] {
                return std::uint64_t(pool_->free()) + pool_->retiring.size() >= std::uint64_t(held) + need;
            };
            // Only for a page wanted clearly more than the one that leaves.
            if (streaming_) evict(w.priority > kClusterWantMargin ? w.priority - kClusterWantMargin : 1, coming);
            if (coming())
                blocked_ = true;
            else
                refused_ = std::uint32_t(wanted.size() - i);
            break;  // the frames in flight have to end, or nothing else may leave
        }
        auto load = std::make_unique<PageLoad>();
        load->serial = w.entry->serial;
        load->page = w.page;
        load->slots = need;
        w.entry->reading[w.page] = 1;
        load->handle = jobs::submit("mesh-clusters-page", [out = load->data, source = w.entry->loaded, page = w.page] {
            out->words = load_cluster_page(source->tables, page, out->why);
        });
        loads_.push_back(std::move(load));
    }
}

void ClusterStore::begin_capture() {
    capturing_ = true;
    pressed_ = false;
    loads_.clear();
    for (auto& [key, slot] : entries_) std::fill(slot->reading.begin(), slot->reading.end(), std::uint8_t(0));
}

std::uint32_t ClusterStore::complete(Gpu& gpu, const ClusterCopy& copy) {
    copy_ = &copy;
    const std::uint32_t slots = budget_slots(gpu);
    // The GPU is idle: what left a slot is not read any more.
    const auto release = [this] { pool_->release(~std::uint64_t(0)); };
    release();
    struct Wanted {
        std::uint16_t priority;
        std::uint32_t page;
        Entry* entry;
    };
    const auto missing = [this] {
        std::vector<Wanted> out;
        for (auto& [key, slot] : entries_) {
            Entry& e = *slot;
            if (e.state != Entry::State::Ready || e.damaged || e.used < build_) continue;
            const std::vector<std::uint16_t> priority = priorities(e);
            for (std::uint32_t p = 0; p < e.resident.size(); ++p)
                if (priority[p] && !e.resident[p]) out.push_back({priority[p], p, &e});
        }
        std::stable_sort(out.begin(), out.end(), [](const Wanted& a, const Wanted& b) {
            return a.priority != b.priority ? a.priority > b.priority : a.page < b.page;
        });
        return out;
    };
    const auto fit = [&](const std::vector<Wanted>& list) {
        std::uint64_t n = pool_->used;
        for (const Wanted& w : list) n += w.entry->loaded->tables.page_slots(w.page);
        return n <= slots;
    };
    std::vector<Wanted> list = missing();
    if (list.empty()) {
        copy_ = nullptr;
        return 0;
    }
    if (!fit(list) && !pressed_) {
        // First what nothing asks for, then everything but the roots: the same start whatever was resident.
        evict(1, [&] { return fit(list); });
        release();
        if (!fit(list)) {
            pressed_ = true;
            const std::uint64_t before = changes();
            // What models nobody draws hold depends on what was drawn before: they go too.
            for (auto& [key, slot] : entries_) {
                Entry& e = *slot;
                if (!e.placed || e.used >= build_) continue;
                drop(e);
                e.identity = nullptr;  // find() reads it again
                e.state = Entry::State::None;
            }
            evict(0x10000, [] { return false; });
            release();
            // The list was read with those pages there, which shows finer levels than the roots do: the caller draws
            // again and the wants are read anew, the same ones whatever was resident.
            if (changes() != before) {
                flush();
                copy_ = nullptr;
                return std::uint32_t(changes() - before);
            }
        }
    }
    // What fits, the most wanted first, read at once: kClusterCaptureBytes a round.
    std::vector<std::pair<Wanted, std::unique_ptr<PageLoad>>> reads;
    std::uint64_t taken = pool_->used;
    for (const Wanted& w : list) {
        const std::uint32_t need = std::uint32_t(w.entry->loaded->tables.page_slots(w.page));
        if (taken + need > slots) continue;
        if ((taken - pool_->used) * kClusterSlotBytes >= kClusterCaptureBytes) break;  // the rest in the next round
        taken += need;
        auto load = std::make_unique<PageLoad>();
        load->handle = jobs::submit("mesh-clusters-page", [out = load->data, source = w.entry->loaded, page = w.page] {
            out->words = load_cluster_page(source->tables, page, out->why);
        });
        reads.emplace_back(w, std::move(load));
    }
    if (taken > pool_->slots() && !grow(gpu, std::uint32_t(taken))) reads.clear();
    std::uint32_t done = 0;
    for (auto& [w, load] : reads) {
        (void)jobs::wait(load->handle);
        if (!load->data->why.empty()) {
            w.entry->damaged = true;
            FA_WARN("render", "render.meshClusters: a model stays as detailed as it is now: {}. {}", load->data->why,
                    clusters::kImportAgain);
        } else if (add_page(*w.entry, w.page, load->data->words)) {
            ++done;
        }
    }
    flush();
    copy_ = nullptr;
    return done;
}

std::vector<std::uint8_t> ClusterStore::resident(const std::string& key) const {
    const auto found = entries_.find(key);
    return found == entries_.end() ? std::vector<std::uint8_t>{} : found->second->resident;
}

ClusterStreamStats ClusterStore::stats() const {
    ClusterStreamStats s;
    for (const auto& [key, slot] : entries_) {
        const Entry& e = *slot;
        if (e.state != Entry::State::Ready) continue;
        s.pages += std::uint32_t(e.resident.size());
        for (const std::uint8_t r : e.resident) s.residentPages += r ? 1u : 0u;
        s.wantedPages += e.wanted;
        s.missingPages += e.missing;
    }
    for (const std::uint32_t n : loaded_) s.loads += n;
    for (const std::uint32_t n : evicted_) s.evictions += n;
    s.bytes = bytes();
    s.poolBytes = std::uint64_t(pool_->slots()) * kClusterSlotBytes;
    s.totalLoads = totalLoads_;
    s.totalEvictions = totalEvictions_;
    s.refusedPages = refused_;
    return s;
}

void ClusterStore::update(Gpu& gpu, std::uint64_t frameSerial, const ClusterCopy& copy) {
    if (frameSerial == frame_) return;  // once a frame, however many cameras draw
    frame_ = frameSerial;
    updated_ = build_;
    ++tick_;
    blocked_ = false;
    const std::uint64_t before = changes();
    pool_->release(tick_);
    loaded_[tick_ % kClusterStatsUpdates] = 0;
    evicted_[tick_ % kClusterStatsUpdates] = 0;
    copy_ = &copy;
    const std::uint32_t slots = budget_slots(gpu);
    if (pool_->slots() > slots) {  // the budget was lowered
        evict(0x10000, [&] { return pool_->used <= slots; });
        (void)compact(gpu, slots);
    }
    std::size_t room = kClusterUploadBytes;  // of this frame: tables and roots first, then pages
    for (auto& [key, slot] : entries_) {
        Entry& e = *slot;
        if (e.state == Entry::State::Loading && e.handle.done()) {
            e.state = Entry::State::None;
            const ClusterTables& t = e.loaded->tables;
            e.file = t.file;
            e.fileTime = t.fileTime;
            std::string why = t.why, fix = t.fix;
            if (why.empty() && !t.words.empty()) {
                // The file is of the mesh that is drawn: the same box, the same materials.
                const float slack = 0.001f + 0.01f * span(e.boundsMin, e.boundsMax);
                bool same = span(t.boundsMin, e.boundsMin) <= slack && span(t.boundsMax, e.boundsMax) <= slack;
                for (const int material : e.materials)
                    same = same && std::any_of(t.parts.begin(), t.parts.end(),
                                               [&](const ClusterPart& c) { return c.material == material; });
                for (const ClusterPart& c : t.parts)
                    same = same && std::find(e.materials.begin(), e.materials.end(), c.material) != e.materials.end();
                if (!same) {
                    why = "its cluster file does not match the loaded mesh (bounds or materials differ)";
                    fix = clusters::kImportAgain;
                }
            }
            if (!why.empty() || t.words.empty()) {
                FA_WARN("render", "render.meshClusters: {} is drawn as a plain mesh: {}. {}", key, why, fix);
                e.loaded.reset();
                e.watched = true;
                continue;
            }
            std::uint64_t need = t.table_slots();
            for (std::uint32_t p = 0; p < t.residentPages && p < t.pages.size(); ++p) need += t.page_slots(p);
            e.need = std::uint32_t(std::min<std::uint64_t>(need, 0xffffffffu));
            if (e.loaded->tooBig) {
                // Asked again when a larger budget would take it (sweep).
                FA_WARN("render",
                        "render.meshClusters: {} is drawn as a plain mesh: its coarsest clusters and tables take {} MB "
                        "of GPU memory, more than the whole GPU budget of {} MB. Raise render.meshClusterBudget, "
                        "split the model or reduce its triangles.",
                        key, (e.loaded->tooBig + (1u << 20) - 1) >> 20, budget_ >> 20);
                e.loaded.reset();
                e.state = Entry::State::NoRoom;
                continue;
            }
            e.state = Entry::State::Waiting;
        }
        if (e.state == Entry::State::Waiting && !place(gpu, key, e)) continue;
        if (e.state != Entry::State::Uploading || room < 4) continue;
        upload(e, room);
        if (e.upload <= e.uploads.size()) continue;
        e.loaded->pages.clear();
        e.uploads.clear();
        e.state = Entry::State::Ready;
        ++epoch_;
        FA_INFO("render", "render.meshClusters: {} is on the GPU: {} clusters, {} MB resident ({} pages in its file)",
                key, e.model->clusters, (std::size_t(e.need) * kClusterSlotBytes) >> 20, e.model->pages);
    }
    if (!capturing_) stream(gpu, room);
    if (changes() != before) stir();
    flush();
    copy_ = nullptr;
    if (lost_) {
        FA_WARN("render",
                "render.meshClusters: a copy to the GPU failed (out of memory), so the clusters are loaded again");
        reset(&gpu);
    }
    // Nothing left to keep it for.
    if (entries_.empty() && pool_->buffer.id && pool_->retiring.empty()) {
        destroy_pool_buffer(gpu, pool_->buffer, pool_->view);
        *pool_ = {};
    }
}

}  // namespace fa::render
