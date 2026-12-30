#pragma once
// Skinned and morphed meshes as records of the GPU scene (M129.4c2): the joint palettes and the morph headers of every
// record in two images that stay on the GPU, this frame's and the one before, and the box of each record's pose. A
// record owns a range of texels in both: its palettes, one skin after the other as upload_skin_palettes places them,
// then with joints kSkinBoundTexels about its pose (the cuts of skinned clusters read them), then for each morphed part the header of its weights now and the header of those of the frame before. The range's
// first texel goes in the instance row, where the shaders already look for the palette of a skinned instance.
// docs/design/ARCHITECTURE_RENDERING_GPU_DRIVEN.md, "Skinned and morphed meshes".

#include <cstddef>
#include <cstdint>
#include <map>
#include <vector>

#include "fa/core/math.h"
#include "gpu/device.h"
#include "fa/scene/components.h"
#include "morph.h"

namespace fa {
class World;
}

namespace fa::render {

struct MeshAsset;
struct SubMesh;
class Gpu;

// The texels after a record's palettes: the sphere of its pose (centre, radius) and the most a joint stretches.
inline constexpr std::uint32_t kSkinBoundTexels = 2;

// What the records of one variant share, and what a draw of them needs (MeshItem::gpuSkin).
struct GpuSkinDraw {
    struct Morph {
        const SubMesh* part = nullptr;
        std::uint32_t cur = 0, prev = 0;  // where its headers are, from the record's first texel
        int targets = 0;                  // the most the headers hold
    };
    // Palettes of the records' sizes, all joints at rest: what the batch keys and the offsets of the skins are read
    // from, as for a drawn Animator.
    Animator shape;
    bool jointed = false;  // a part has joints
    int maxActive = 0;     // the cap on morph targets the headers were laid out with
    std::vector<Morph> morphs;
    std::uint32_t texels = 0;  // of one record

    const Morph* morph(const SubMesh* part) const {
        for (const Morph& m : morphs)
            if (m.part == part) return &m;
        return nullptr;
    }
    // Whether `a` (null: none) still has the palettes these records were laid out for.
    bool fits(const Animator* a) const;
};

// The layout for the levels of a mesh drawn with `a`'s palettes (null: no joints). False when a record would have
// nothing to hold.
bool gpu_skin_layout(GpuSkinDraw& out, MeshAsset* const* levels, std::uint32_t count, const Animator* a, int maxActive);

// One record.
struct GpuSkinRecord {
    static constexpr std::uint32_t kNone = ~0u;
    std::uint32_t slot = kNone;  // of GpuScene; kNone: free
    std::uint32_t first = 0, texels = 0;
    Vec3 lo, hi;                      // the box of its pose, in model space
    bool boxed = false;               // lo and hi hold one
    bool fresh = true;                // nothing of it is in the images yet
    bool changed = false;             // pack() found another pose or box
    bool still = false;               // of this build: pack() would find nothing to do, so it is not called
    std::uint64_t serial = 0;         // Animator::rt.poseSerial of the palettes packed (0: unknown)
    std::uint64_t grown = 0;          // of the weights the box was found with
    std::vector<MorphNameMap> names;  // one for each of GpuSkinDraw::morphs
    std::vector<std::uint32_t> morphCur,
        morphPrev;  // the same: where its two headers are, from the images' first texel
};

// Working memory of one job that packs records.
struct GpuSkinScratch {
    std::vector<float> texels, weights;
    MorphActive active;
};

// The records and the images.
class GpuSkins {
public:
    void set(bool on, int maxActive, int rowCap) {
        on_ = on;
        maxActive_ = maxActive;
        rowCap_ = rowCap;
    }
    bool on() const { return on_; }
    int max_active() const { return maxActive_; }

    // A record with its range for the draws of `layout`; GpuSkinRecord::kNone when the images have no room left.
    std::uint32_t add(std::uint32_t slot, const GpuSkinDraw& layout);
    void remove(std::uint32_t id);
    std::vector<GpuSkinRecord>& records() { return records_; }
    const std::vector<GpuSkinRecord>& records() const { return records_; }
    std::uint32_t live() const { return live_; }
    // Writes the palettes and headers of record `r`, drawn with `layout` from the meshes `levels`, as the entity's
    // components say, and finds its box; `r.changed` when either is not what it was. Distinct records from any thread.
    void pack(GpuSkinRecord& r, const GpuSkinDraw& layout, MeshAsset* const* levels, std::uint32_t count,
              const Animator* animator, const MorphWeights* weights, GpuSkinScratch& scratch);
    // Before pack(): the CPU copy holds every range.
    void reserve();

    // A game frame is about to be drawn: when it is the next one the images trade places; after a gap neither holds the
    // frame before.
    void step(std::uint64_t postSerial);
    // pack() changed `r` (or it is new): both images have to take it.
    void mark(const GpuSkinRecord& r);
    // Brings this frame's image up to date, and the other one where a record is new. False when they cannot be made.
    // Outside passes.
    bool upload(Gpu& gpu, std::uint64_t frameSerial);
    gpu::View view() const { return images_[cur_].view; }
    gpu::View previous_view() const { return images_[cur_ ^ 1].view; }
    std::uint64_t rows_written() const { return rowsWritten_; }  // by every upload so far (tests)

    // Frees the records and the images.
    void destroy(gpu::Device* device);

private:
    struct Staging {
        gpu::Buffer buffer{};
        std::uint64_t used = 0;
        std::size_t bytes = 0;
    };
    struct Image {
        gpu::Image image{};
        gpu::View view{};
        std::vector<float> holds;         // what it holds
        std::vector<std::uint8_t> dirty;  // by row
    };
    bool flush(Gpu& gpu, std::uint64_t frameSerial, Image& image);
    void touch(std::size_t first, std::size_t texels);  // these texels of content_ were written
    bool on_ = false;
    int maxActive_ = 8, rowCap_ = 1;
    std::vector<GpuSkinRecord> records_;
    std::vector<std::uint32_t> free_;
    std::map<std::uint32_t, std::vector<std::uint32_t>> ranges_;  // free ranges by size
    std::uint32_t live_ = 0, high_ = 0;
    std::vector<float> content_;      // this frame's palettes and headers
    std::vector<std::uint8_t> todo_;  // by row of content_; bit i: images_[i] has not taken what was written
    Image images_[2];
    std::vector<Staging> staging_;
    std::vector<float> packed_;  // the rows of one flush
    int rows_ = 0, cur_ = 0;
    std::uint64_t serial_ = 0, rowsWritten_ = 0;
    bool stale_ = true;  // both images have to be written
    bool pending_ = false;
};

}  // namespace fa::render
