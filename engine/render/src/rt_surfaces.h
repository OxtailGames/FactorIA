// What a ray hit reads of a surface (M125; docs/design/ARCHITECTURE_RT_SURFACE.md): the geometry of the parts in the
// TLAS, copied into one storage buffer of 32-bit words, and a buffer of RtSurfaceRecord (rt_records.h), one per instance,
// with the places of that geometry and the textures of the part. RtScene owns it and fills it in its pass. Off until
// something traces that reads it (RtScene::set_surfaces): then there is no buffer, no copy and no work.
#pragma once

#include <array>
#include <compare>
#include <cstdint>
#include <map>
#include <span>
#include <unordered_map>
#include <vector>

#include "fa/scene/retro3d.h"
#include "gpu/device.h"
#include "rt_records.h"

namespace fa::render {

struct MeshItem;
struct SubMesh;

// RtSurfaceRecord::alphaCutoff of a part no ray can test (a custom "clip" material without a base colour texture): no
// alpha reaches it, so rays pass the part as a flat kernel does and the cascades keep its shadow.
inline constexpr float kRtAlphaNever = 2.0f;

// The free list of the geometry buffer: word offsets, first fit, neighbours merged. Offsets below kFirstWord are never
// handed out, so 0 means "nowhere".
class RtWordAllocator {
public:
    static constexpr std::uint64_t kFirstWord = 4;
    void reset(std::uint64_t limit);
    std::uint64_t alloc(std::uint64_t words);  // 0: it does not fit
    void free(std::uint64_t at, std::uint64_t words);
    std::uint64_t end() const { return end_; }  // past the last word in use

private:
    std::map<std::uint64_t, std::uint64_t> free_;  // offset -> words
    std::uint64_t end_ = kFirstWord;
    std::uint64_t limit_ = 0;
};

class RtSurfaces {
public:
    // The most memory the geometry buffer takes (the device's storage buffer range lowers it). A part that does not fit
    // is shaded flat, with one warning.
    static constexpr std::uint64_t kMaxGeometryBytes = 512ull << 20;
    static constexpr std::uint64_t kMinGeometryBytes = 256ull << 10;
    static constexpr std::uint32_t kMinRecords = 256;

    // `device` null or `on` false: everything is freed.
    void configure(gpu::Device* device, bool on);
    bool enabled() const { return device_ != nullptr; }
    void set_look(const Retro3dLook& scene) { look_ = scene; }  // the scene's retro defaults (the nearest filter)

    // A new collect(): the texture views of the frame start empty.
    void begin_frame() { views_.clear(); }
    // The textures, factors and sampler of one part as its draw resolves them (the geometry is left 0: record() fills it).
    RtSurfaceRecord describe(const MeshItem& mi, const SubMesh& part, bool linear);

    // One instance of the frame's TLAS, in customIndex order.
    struct Source {
        std::uint32_t blasId = 0;
        const SubMesh* part = nullptr;
        gpu::Buffer positions{};           // a skinned instance's deformed positions; invalid for a static one
        std::uint32_t positionStride = 3;  // words per vertex of `positions`: 3, or 10 with the normals and tangents
        RtSurfaceRecord* record = nullptr;
    };
    // Outside any pass: gives each source its geometry (copying what is new, and the deformed positions every time), fills
    // the offsets of the records and writes them to records_buffer().
    void record(gpu::CommandList& list, std::span<const Source> sources);
    void forget_blas(std::uint32_t id);
    void release();

    gpu::Buffer geometry_buffer() const { return geometry_; }
    gpu::Buffer records_buffer() const { return records_; }
    // Every texture a record of the frame names, each once: what CommandList::use_texture_table takes.
    const std::vector<gpu::View>& texture_views() const { return views_; }
    std::uint64_t geometry_bytes() const { return capacity_ * 4; }  // the buffer's size
    std::uint64_t used_bytes() const;                               // up to the last word in use
    bool alive() const { return geometry_.id || records_.id; }
    void set_budget_for_test(std::uint64_t bytes) { budget_ = bytes; }

    // ---- what a kernel that reads surfaces binds (rt_surface.hlsli / .msli) ------------------------------------------
    // Can a kernel read them: on, the device has the texture table, and the buffers could be made.
    bool readable() const { return device_ && !noMemory_ && device_->texture_table_supported(); }
    // The last record() could not give every part its geometry (the budget, or no buffer): some hits are flat and some
    // cutouts cannot be alpha tested.
    bool over_budget() const { return overBudget_; }
    // record() for `sources` alone, which follow `front` records of the last record(): those stay as they are, and the
    // BLASes they name (`kept`, sorted) keep their geometry. False when that cannot be done without moving what stays (a
    // buffer that has to be made again, no room left, over the budget): the whole list is for record() then.
    bool record_behind(gpu::CommandList& list, std::uint32_t front, std::span<const std::uint32_t> kept,
                       std::span<const Source> sources);
    // Adds the geometry (t6 / binding 10 / buffer(12)) and record (t7 / binding 11 / buffer(13)) views in the given view
    // slots, the texture table and, on D3D12 and Vulkan, the four samplers (s0 to s3 / bindings 12 to 15) in sampler
    // slots 0 to 3.
    static void declare(gpu::ShaderDesc& d, gpu::Backend backend, int geometrySlot, int surfacesSlot);
    // Binds what declare() declared; the texture views still go to CommandList::use_texture_table after set_pipeline.
    // False: there is no buffer yet, or the device refused a view or a sampler.
    bool bind(gpu::Bindings& b, int geometrySlot, int surfacesSlot);

private:
    // A block copied from a mesh buffer, shared by the BLASes that read the same bytes.
    struct Key {
        std::uint32_t buffer = 0;
        std::uint64_t offset = 0;
        std::uint64_t bytes = 0;
        auto operator<=>(const Key&) const = default;
    };
    struct Shared {
        std::uint64_t at = 0;
        std::uint32_t users = 0;
    };
    // What one BLAS holds.
    struct Use {
        Key vertex, index, uv1;
        std::uint64_t vertexAt = 0, indexAt = 0, uv1At = 0;
        std::uint64_t positionsAt = 0, positionWords = 0;  // skinned
        std::uint32_t positionStride = 0;
    };
    struct Copy {
        gpu::Buffer source{};
        std::uint64_t sourceOffset = 0, at = 0, bytes = 0;
    };
    static bool keys_of(const Source& s, Use& out);
    std::uint64_t words_needed(std::span<const Source> sources) const;
    bool acquire(const Source& s, std::vector<Copy>& copies);
    void copy_geometry(gpu::CommandList& list, const std::vector<Copy>& copies);
    // The offsets of each source's record, its deformed positions, and the records written from `front` on.
    void write_records(gpu::CommandList& list, std::span<const Source> sources, std::uint32_t front);
    std::uint64_t take(const Key& key, gpu::Buffer source, std::vector<Copy>& copies);
    void give_back(const Key& key);
    void drop_regions();
    bool make_geometry(std::uint64_t words);
    bool ensure_records(std::uint32_t count);
    void no_memory(std::uint64_t bytes);
    gpu::View buffer_view(gpu::Buffer buffer, int stride, const char* label);

    gpu::Device* device_ = nullptr;
    Retro3dLook look_{};
    gpu::Buffer geometry_{};
    std::uint64_t capacity_ = 0;  // words
    std::uint64_t budget_ = kMaxGeometryBytes;
    RtWordAllocator words_;
    std::map<Key, Shared> shared_;
    std::unordered_map<std::uint32_t, Use> uses_;  // by BLAS id; only looked up
    gpu::Buffer records_{}, staging_{};
    std::uint32_t recordsCapacity_ = 0;
    std::vector<gpu::View> views_;
    gpu::View geometryView_{}, recordsView_{};  // destroyed with their buffer
    std::array<gpu::Sampler, 4> samplers_{};
    bool overBudget_ = false;
    bool noMemory_ = false;  // a buffer was refused: flat until the surfaces are switched off and on again
    bool warnedBudget_ = false, warnedBuffer_ = false, warnedTable_ = false;
};

}  // namespace fa::render
