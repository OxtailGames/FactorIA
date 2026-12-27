#pragma once
// M126.2b: the GPU side of the probe volumes. What probe_volume_gpu.h decides (which probes are resident, their blocks and the
// tables that find them) is uploaded into a SOURCE image, resolved by a draw into the blocks of the probe atlas' band (the hour
// blend plus the sky each probe sees), and the tables go into each view's light data texture.
#include <array>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/background_io.h"
#include "fa/scene/probe_volume_world.h"
#include "fa/scene/world_index.h"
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
    // A streamed set (chunks of the file by world cell).
    int chunks = 0;    // in the file's directory
    int chunksIn = 0;  // read and in the residency
    int pending = 0;   // wanted and not read yet
    int failed = 0;    // wanted and unreadable (warned once; tried again when their cell comes back)
    int queued = 0;    // reads in flight
};

// One copy out of a staging buffer into the source image.
struct PvCopy {
    std::size_t offset = 0;
    int bytesPerRow = 0;
    int x = 0, y = 0, width = 0, height = 0;
};

struct PvBatch;

class PvSystem {
public:
    // The frame's start: takes a new bake, drops one that is gone and plans what is resident for `eyes` (in the baked world's
    // coordinates). Returns the height the probe atlas needs, 0 when no volume lights this frame (and then nothing is held).
    // `asItIs`: a capture's camera. A pool planned for a picture's cameras is left for them; one that never was is planned
    // for `eyes`. While capture_eye() holds one, the pool is planned for it as well.
    int plan(Gpu& gpu, ProbeGpu& probes, World& world, const LightmapSetAsset* set, const std::vector<Vec3>& eyes,
             int presetBlocks, bool asItIs = false);
    // After plan() > 0, with the atlas at least that tall: the uploads of this frame, the parameters of the hour and the sky,
    // the resolve into the atlas and the tables. `atlasGeneration` changes when the atlas was made again. Outside any pass.
    void update(Gpu& gpu, ProbeGpu& probes, World& world, gpu::View atlasTarget, std::uint64_t atlasGeneration,
                int* drawCalls);
    // Appends what a view's light data texture carries (kPvVolumeTexels per volume, then the tables, four floats a texel) and
    // returns the number of volumes, 0 when there is none. `eye` is the camera in the world being drawn, `origin` what that world
    // was moved by (World::origin).
    int view_region(const Vec3& eye, double originX, double originY, double originZ, std::vector<float>& out) const;
    // The cells the chunks of a streamed set follow (copied when they change); null: every chunk is wanted. `exact` (a
    // replay, a headless run): stream() takes chunks by count and waits for their reads, so the same calls leave the same
    // chunks in on every machine.
    void set_cells(const WorldCellSet* cells, bool exact);
    // Once a frame, drawn or not, with no GPU work: the chunks whose cell left give their blocks back (their read is
    // cancelled), the ones whose cell came in are read on a job, and what the jobs have read is taken (in an exact run, what
    // they were given by an earlier call, waiting for it). Another scene than the one planned for cancels everything.
    void stream(const World& world);
    // A reflection probe's capture is under way: its eye (in the baked world's coordinates) is planned for together with the
    // picture's cameras, until this is called with null.
    void capture_eye(const Vec3* eye) { captureEye_.assign(eye, eye ? eye + 1 : eye); }
    // For a picture that is asked for: reads every wanted chunk now, waiting for the jobs, and has the next update() upload all
    // the plan asks. Returns how much was missing (0: the next picture would be the same).
    int complete();
    // True when no chunk of a wanted cell is still to be read and (`drawn`) every block the plan asks is up.
    bool ready(const World& world, bool drawn) const;
    // True when not even the smallest pool could be made: no volume lights pixels until the bake or the preset's blocks change.
    bool failed() const { return cap_ < 0; }
    // The GPU refused an image for this pool: the next plan() makes a smaller one (the coarse level, then as much of the fine
    // one as fits), and none below the smallest step. Remembered until the bake or the preset's blocks change.
    void refused();
    // Whether the pool is the smallest one that is tried.
    bool smallest() const;
    bool active() const { return active_; }
    PvCounters counters() const;
    void release(gpu::Device& device);
    void release_gpu(gpu::Device& device);

private:
    // A chunk of a volume whose bricks follow world cells.
    struct Chunk {
        enum class State : std::uint8_t { Out, Reading, In, Failed };
        int volume = 0;
        ProbeChunkInfo info;
        std::shared_ptr<const ProbeVolumeData> header;
        Vec3 centre{};  // of its world cell, at the height the eyes are not asked about
        State state = State::Out;
        bool wanted = false;
        IoQueue::Ticket ticket = 0;
        int part = -1;
    };

    bool ensure_images(gpu::Device& device);
    void write_blocks(PvBatch& batch);
    void build_tables(const std::vector<ProbeVolumeData>& volumes);
    void plan_residency();  // for lastEyes_ and captureEye_
    void reset_chunks(const LightmapSetAsset& set, int pool);
    void drop_chunks();
    void want_chunks();           // `wanted` of each chunk from cells_, and the ones no longer wanted go
    void submit_chunk(Chunk& c);  // the job that reads it
    void take_chunk(Chunk& c);    // its result, waiting for it

    const LightmapSetAsset* set_ = nullptr;  // of this frame: the residency points into it
    std::uint64_t serial_ = 0;
    const World* world_ = nullptr;
    std::uint64_t sceneGeneration_ = 0;
    int limit_ = 0;
    bool active_ = false;
    bool filling_ = false;  // nothing uploaded yet since the last reset
    // The largest pool the GPU has not refused: 0 = the preset's, below 0 = none. For this bake and these blocks.
    int cap_ = 0;
    std::uint64_t capBake_ = 0;
    int capLimit_ = 0;
    std::uint64_t bake_ = 0;  // LightmapSetAsset::bakeSerial of the set planned for
    int presetLimit_ = 0;     // the preset's blocks of the last plan()
    bool hours_ = false;      // a volume has more than one set of light
    PvResidency residency_;
    std::vector<Chunk> chunks_;
    std::unique_ptr<IoQueue> io_;  // made with the first streamed set
    std::string file_;             // the .probes file of the chunks
    int coarseLevel_ = 0;
    WorldCellSet cells_;
    bool hasCells_ = false;
    bool exact_ = false;              // set_cells
    std::uint64_t cellsVersion_ = 0;  // of the cells the chunks' `wanted` answer
    bool everyUpload_ = false;        // the next update() has no budget (complete())
    bool mainPlanned_ = false;        // the set was planned for a picture's cameras: a capture reads the pool as it is
    std::vector<Vec3> lastEyes_;      // the order the chunks are read in
    std::vector<Vec3> captureEye_;    // capture_eye(): none or one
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
    std::vector<std::uint64_t> built_;  // per table: the version of the residency it was built from
    std::vector<PvResidency::Upload> uploads_;
    std::vector<std::uint8_t> bytes_;  // of one update's uploads, and the rectangles it copies
    std::vector<PvCopy> copies_;
    std::vector<PvRect> rects_;
    int lastUploads_ = 0, lastResolved_ = 0;
};

}  // namespace fa::render
