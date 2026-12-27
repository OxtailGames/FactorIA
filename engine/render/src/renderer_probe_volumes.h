#pragma once
// M126.2b: the GPU side of the probe volumes. What probe_volume_gpu.h decides (which probes are resident, their blocks and the
// tables that find them) is uploaded into a SOURCE image, resolved by a draw into the blocks of the probe atlas' band (the hour
// blend plus the sky each probe sees), and the tables go into each view's light data texture.
#include <array>
#include <cstdint>
#include <vector>

#include "fa/scene/probe_volume_world.h"
#include "probe_volume_gpu.h"
#include "render_internal.h"

namespace fa::render {

class ProbeGpu;

// A rectangle the resolve draws: where in the atlas (memory texels) and which texels of the source's block region.
struct PvRect {
    GiTexel atlas;
    GiTexel source;
    int width = 0, height = 0;
};

// What the system did and holds, for the stats and the tests.
struct PvCounters {
    int pool = 0, used = 0;  // blocks
    int uploads = 0;         // blocks uploaded by the last update
    int resolved = 0;        // rectangles of blocks resolved by the last update
    int bricks = 0;          // in the tables
    bool settled = false;    // every cell shows what the cameras ask
};

class PvSystem {
public:
    // The frame's start: takes a new bake, drops one that is gone and plans what is resident for `eyes` (in the baked world's
    // coordinates). Returns the height the probe atlas needs, 0 when no volume lights this frame (and then nothing is held).
    int plan(Gpu& gpu, ProbeGpu& probes, World& world, const LightmapSetAsset* set, const std::vector<Vec3>& eyes,
             int presetBlocks);
    // After plan() > 0, with the atlas at least that tall: the uploads of this frame, the parameters of the hour and the sky,
    // the resolve into the atlas and the tables. `atlasGeneration` changes when the atlas was made again. Outside any pass.
    void update(Gpu& gpu, ProbeGpu& probes, World& world, gpu::View atlasTarget, std::uint64_t atlasGeneration,
                int* drawCalls);
    // Appends what a view's light data texture carries (kPvVolumeTexels per volume, then the tables, four floats a texel) and
    // returns the number of volumes, 0 when there is none. `eye` is the camera in the world being drawn, `origin` what that world
    // was moved by (World::origin).
    int view_region(const Vec3& eye, double originX, double originY, double originZ, std::vector<float>& out) const;
    bool active() const { return active_; }
    PvCounters counters() const;
    void release(gpu::Device& device);
    void release_gpu(gpu::Device& device);

private:
    bool ensure_images(gpu::Device& device);

    const LightmapSetAsset* set_ = nullptr;  // of this frame: the residency points into it
    std::uint64_t serial_ = 0;
    const World* world_ = nullptr;
    std::uint64_t sceneGeneration_ = 0;
    int limit_ = 0;
    bool active_ = false;
    bool filling_ = false;  // nothing uploaded yet since the last reset
    bool failed_ = false;   // the source image or a buffer was refused (logged once)
    bool hours_ = false;    // a volume has more than one set of light
    PvResidency residency_;
    ProbeSkyCache skies_;
    std::vector<ProbeVolumeRead> reads_;

    gpu::Image source_{};
    gpu::View sourceView_{};
    int sourceHeight_ = 0;  // block regions and the parameter rows
    struct Staging {
        gpu::Buffer buffer{};
        std::size_t capacity = 0;
    };
    std::vector<Staging>
        staging_;  // one per update of a sokol frame: a transient buffer is written once before its copies
    std::uint64_t stagingFrame_ = 0;
    std::size_t stagingUsed_ = 0;

    std::vector<std::uint8_t> filled_;                // per slot: the source holds a block
    std::vector<std::uint8_t> dirty_;                 // per slot: 0 clean, 1 its SH row, 2 the whole block
    std::vector<std::vector<std::uint16_t>> params_;  // per volume: the row last uploaded
    std::uint64_t atlasGeneration_ = 0;
    std::vector<PvTable> tables_;
    struct Shape {  // of the volume each table is for: what view_region needs without the set
        Vec3 lo, hi;
        float minSpacing = 1.0f, maxDistance = 30.0f;
    };
    std::vector<Shape> shapes_;
    std::uint64_t tableVersion_ = 0;
    std::vector<PvResidency::Upload> uploads_;
    int lastUploads_ = 0, lastResolved_ = 0;
};

}  // namespace fa::render
