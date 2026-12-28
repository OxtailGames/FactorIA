#include "cluster_store.h"

#include "fa/core/asset_manifest.h"
#include "fa/core/fs.h"
#include "fa/core/jobs.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/scene/mesh_cluster_file.h"
#include "fa/scene/mesh_cluster_model.h"

#include "gpu/device.h"
#include "renderer_gpu_scene.h"

#include <algorithm>
#include <cmath>
#include <optional>

#if defined(__APPLE__)
#include <TargetConditionals.h>
#endif

namespace fa::render {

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
    bool placed = false;                     // it has its slots
    std::vector<std::uint32_t> words;        // the tables as they are in the pool: the records point at its pages' slots
    std::uint32_t tableSlot = 0;             // the first of the run of slots of its tables
    std::vector<std::vector<std::uint32_t>> pageSlots;  // of the sub pages of each file page
    std::vector<std::pair<std::uint32_t, std::uint32_t>> uploads;  // (page, sub) still to go up after the tables
    std::size_t upload = 0, uploadAt = 0;    // the piece being copied (0: the tables) and how far it is
    std::uint64_t used = 0;                  // the last build that drew it
    std::uint32_t need = 0;                  // the slots it takes
    // The cluster file in the project's cache, and its time when it was asked for (-1: it was not there).
    std::string file;
    std::int64_t fileTime = -1;
    bool watched = false;  // no model came of the file: asked again when it changes
};

// The slots of the pool.
struct ClusterStore::Pool {
    enum : std::uint8_t { kFree, kUsed, kRetiring };
    gpu::Buffer buffer{};
    gpu::View view{};
    std::vector<std::uint8_t> state;                                 // one a slot
    std::vector<std::pair<std::uint64_t, std::uint32_t>> retiring;   // (the update from which it is free, slot)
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

ClusterStore::ClusterStore() : pool_(std::make_unique<Pool>()) {}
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
    e.uploads.clear();
    e.loaded.reset();
    if (e.model) {
        e.model->view = {};
        e.model.reset();
        ++epoch_;
    }
}

void ClusterStore::reset(Gpu* gpu) {
    entries_.clear();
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
    for (auto it = entries_.begin(); it != entries_.end();) {
        Entry& e = *it->second;
        bool leaves = build_ - e.used > kClusterKeepBuilds;
        // Nothing is read for these two: they are asked again as soon as the answer can be another one.
        leaves = leaves || (e.state == Entry::State::NoRoom && std::uint64_t(held) + e.need <= slots);
        leaves = leaves || (e.watched && build_ % 30 == 0 && fs::modified_time(e.file) != e.fileTime);
        if (!leaves) {
            ++it;
            continue;
        }
        drop(e);
        it = entries_.erase(it);
    }
}

bool ClusterStore::make_room(std::uint32_t need, std::uint32_t slots) {
    if (need > slots) return false;  // it never fits: nobody leaves for it
    std::uint32_t idle = 0;          // held by models that are not drawn now, whatever their age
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

bool ClusterStore::compact(Gpu& gpu, std::uint32_t slots, const ClusterCopy& copy) {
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
        if (!table || next.free() < tableSlots + pageCount) {
            e.placed = false;  // its old slots go with the old pool
            drop(e);
            e.state = Entry::State::NoRoom;
            FA_WARN("render",
                    "render.meshClusters: {} is drawn as a plain mesh: the clusters of the models in use fill their GPU "
                    "budget of {} MB. Use fewer or smaller clustered models at once.",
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
        for (std::uint32_t p = 0; p < e.pageSlots.size(); ++p)
            point_records(e.loaded->tables, e.pageSlots, p, e.words);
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
        (void)copy(e.words.data(), e.words.size() * 4, pool_->buffer, std::size_t(e.tableSlot) * kClusterSlotBytes);
    }
    ++epoch_;
    return true;
}

bool ClusterStore::place(Gpu& gpu, const std::string& key, Entry& e, const ClusterCopy& copy) {
    const ClusterTables& tables = e.loaded->tables;
    const std::uint32_t slots = budget_slots(gpu);
    const std::uint32_t tableSlots = std::uint32_t(tables.table_slots());
    const auto refuse = [&] {
        FA_WARN("render",
                "render.meshClusters: {} is drawn as a plain mesh: the clusters of the models in use fill their "
                "GPU budget of {} MB. Use fewer or smaller clustered models at once.",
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
            return false;
        }
    }
    if (!fits()) {
        // Enough is free but no run is long enough for the tables: everything moves together.
        if (pool_->free() >= e.need && pool_->retiring.empty()) (void)compact(gpu, pool_->slots(), copy);
        if (!fits()) {
            if (pool_->free() + pool_->retiring.size() >= e.need) return false;  // the frames in flight have to end
            if (!make_room(e.need, slots)) return refuse();
            return false;
        }
    }
    e.words = tables.words;
    e.tableSlot = *pool_->run(tableSlots);
    for (std::uint32_t s = 0; s < tableSlots; ++s) pool_->take(e.tableSlot + s);
    e.pageSlots.assign(tables.pages.size(), {});
    e.uploads.clear();
    for (std::uint32_t p = 0; p < tables.pages.size(); ++p) {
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
    model->sourceTriangles = tables.sourceTriangles;
    model->parts = tables.parts;
    e.model = std::move(model);
    e.state = Entry::State::Uploading;
    return true;
}

void ClusterStore::upload(Entry& e, const ClusterCopy& copy, std::size_t& room) {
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
        if (!copy(from + e.uploadAt, piece, pool_->buffer, to + e.uploadAt)) return;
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
    return std::any_of(entries_.begin(), entries_.end(), [this](const auto& e) {
        const Entry::State s = e.second->state;
        return e.second->used >= build_ &&
               (s == Entry::State::Loading || s == Entry::State::Waiting || s == Entry::State::Uploading);
    });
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

    const std::string& key = mesh.key;
    const std::string extension = to_lower(fs::extension(key));
    if ((extension != ".glb" && extension != ".gltf") || key.find('#') != std::string::npos) return nullptr;
    const Json entry = assets::entry(key);
    std::string warning;
    const clusters::Mode mode = entry.is_object() && entry.contains("import")
                                    ? clusters::mode_of(entry.at("import"), &warning)
                                    : clusters::Mode::Auto;
    if (mode == clusters::Mode::Off) return nullptr;
    std::uint64_t triangles = 0;
    for (const SubMesh& p : mesh.parts) triangles += std::uint64_t(std::max(p.indexCount, 0)) / 3;
    // A small model has no file unless its import setting asks for one: nothing to read, nothing to say.
    if (mode == clusters::Mode::Auto && triangles < clusters::kAutoTriangles &&
        !fs::exists(key + clusters::kClusterExtension) && !fs::exists(clusters::cache_path(key)))
        return nullptr;
    // A package holds the file beside its model or none at all, and a phone or a browser cannot rebuild one: the model is
    // drawn whole, without reading and analysing it for a message nobody can act on there.
    if ((fs::pack_mounted() || !can_import()) && !fs::exists(key + clusters::kClusterExtension)) return nullptr;
    e.file = clusters::cache_path(key);
    e.fileTime = fs::modified_time(e.file);
    e.state = Entry::State::Loading;
    e.loaded = std::make_shared<Loaded>();
    e.handle = jobs::submit("mesh-clusters", [out = e.loaded, key, limits] {
        out->tables = load_cluster_tables(key, limits);
        ClusterTables& t = out->tables;
        if (!t.why.empty()) return;
        std::uint64_t words = t.words.size();
        for (const ClusterFilePage& page : t.pages)
            for (const std::uint32_t n : page.subWords) words += n;
        if (words * 4 > kClusterBudgetBytes) {
            t.why = std::format("its clusters take {} MB of GPU memory, more than the budget of {} MB",
                                (words * 4) >> 20, kClusterBudgetBytes >> 20);
            t.fix = "Split the model, or reduce its triangles.";
            return;
        }
        out->pages.resize(t.pages.size());
        for (std::uint32_t p = 0; p < t.pages.size(); ++p) {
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

void ClusterStore::update(Gpu& gpu, std::uint64_t frameSerial, const ClusterCopy& copy) {
    if (frameSerial == frame_) return;  // once a frame, however many cameras draw
    frame_ = frameSerial;
    updated_ = build_;
    ++tick_;
    pool_->release(tick_);
    const std::uint32_t slots = budget_slots(gpu);
    if (pool_->slots() > slots) (void)compact(gpu, slots, copy);  // the budget was lowered
    std::size_t room = kClusterUploadBytes;
    for (auto& [key, slot] : entries_) {
        Entry& e = *slot;
        if (e.state == Entry::State::Loading && e.handle.done()) {
            e.state = Entry::State::None;
            const ClusterTables& t = e.loaded->tables;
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
            for (std::uint32_t p = 0; p < t.pages.size(); ++p) need += t.page_slots(p);
            e.need = std::uint32_t(std::min<std::uint64_t>(need, 0xffffffffu));
            e.state = Entry::State::Waiting;
        }
        if (e.state == Entry::State::Waiting && !place(gpu, key, e, copy)) continue;
        if (e.state != Entry::State::Uploading || room < 4) continue;
        upload(e, copy, room);
        if (e.upload <= e.uploads.size()) continue;
        e.loaded->pages.clear();
        e.uploads.clear();
        e.state = Entry::State::Ready;
        ++epoch_;
        FA_INFO("render", "render.meshClusters: {} is on the GPU: {} clusters, {} MB", key, e.model->clusters,
                (std::size_t(e.need) * kClusterSlotBytes) >> 20);
    }
    // Nothing left to keep it for.
    if (entries_.empty() && pool_->buffer.id && pool_->retiring.empty()) {
        destroy_pool_buffer(gpu, pool_->buffer, pool_->view);
        *pool_ = {};
    }
}

}  // namespace fa::render
