// The reflection probes' GPU side and the renderer's bookkeeping of them (M73-P3b; docs/design/ARCHITECTURE_PROBES.md says what is where and
// why; include/fa/render/probe.h is the CPU half: the octahedral map, the layout of a tile, the allocator, the scheduler, the files).
//
// ProbeGpu owns the programs (shaders/probe.glsl), the atlas image and the scratch cubes a capture is filtered through:
//
//   capture   the six faces of the scene as seen from the probe, each drawn by an ordinary view job of the frame graph (a 90 degree
//             camera into a square image), are copied by DIRECTION into the faces of the scratch cube S0 (face_to_cube)
//   pyramid   S1 .. S(P-1): each the bilinear down-sampling of the one before (the passes of the sky's pyramid, renderer_env.h)
//   filter    level 0 of the tile is S0 by direction, level k the GGX lobe of roughness k / (levels - 1) read from S_k, the SH row the
//             projection of the 16 x 16 image; every pass draws one rectangle of the atlas (the level with its border, or the nine SH texels)
//
// The scratch cubes belong to a SLOT (the scheduler's set of six face images: the faces of a time-sliced capture accumulate in S0 over
// several frames), and kProbeSlots + 1 exist: the last is the synchronous capture's (probe.bake, tests), which never disturbs a probe that
// is under way. The atlas is RGBA16F, or RGBA8 on a GPU that cannot render to half floats (documented in probe.h).
#pragma once

#include <cstdint>
#include <deque>
#include <map>
#include <string>
#include <vector>

#include "fa/render/gi.h"
#include "fa/render/probe.h"
#include "frame.h"
#include "render_internal.h"
#include "renderer_probe_volumes.h"
#include "renderer_pv_live.h"

namespace fa {
struct ImageF;
}

namespace fa::render {

inline constexpr int kGiScratchSlot = kProbeSlots + 1;  // the realtime GI's: one probe at a time is filtered through it
inline constexpr int kPvScratchSlot = kProbeSlots + 2;  // the realtime ProbeVolumes'
// kProbeSlots is the synchronous capture's, the two after it the GI's and the volumes'.
inline constexpr int kProbeScratchSlots = kProbeSlots + 3;
// The view_image keys of the faces the GI and the volumes capture (bit 61 is the probes').
inline constexpr std::uint64_t kGiViewKeyBit = (1ull << 61) | (1ull << 41);
inline constexpr int kProbeSyncAtlasSize = 512;  // holds one 256 tile (388 x 259)

// What the plan of a realtime GI capture face tells the graph and gets back (JobPlan::gi, renderer_gi.cpp).
struct GiFacePlan {
    int distIndex = 0;          // the distance picture of the ProbeGpu this face's "gi-distance" pass draws
    float maxDistance = 30.0f;  // GiLayout::maxDistance
    bool drawn = false;  // out: the job declared the pass (the face had opaque meshes and the GPU made the prepass)
};

class ProbeGpu {
public:
    struct Atlas {
        gpu::Image image{};
        gpu::View tex{};  // what a shader samples
        gpu::View att{};  // what a pass draws into
        int size = 0;     // the width
        int height =
            0;  // the atlas is size x height: taller than wide while a RealtimeGI's band of blocks is in it (gi.h)
        bool valid() const { return image.id != 0; }
    };

    ProbeGpu() = default;
    ProbeGpu(const ProbeGpu&) = delete;
    ProbeGpu& operator=(const ProbeGpu&) = delete;

    // Makes the programs, pipelines and sampler on first use, on `gpu`'s device (kept: every other method of the class that
    // makes or destroys a resource uses it, so call ready() before them, and release() before the Gpu shuts down). False
    // (logged once) when this GPU cannot.
    bool ready(Gpu& gpu);
    gpu::PixelFormat format() const { return format_; }
    bool rgba8() const { return format_ == gpu::PixelFormat::Rgba8; }
    // True once ready() or pv_ready() found that this GPU cannot light by probe volumes.
    bool pv_unusable() const { return state_ < 0 || pvState_ < 0 || (state_ > 0 && rgba8()); }
    gpu::Sampler sampler() const { return sampler_; }
    // Tests only: the next ready() makes RGBA8 images (call before ready()).
    static void force_rgba8_for_tests(bool force);

    // A cleared atlas image of size x height (height 0: square). False when the GPU refuses it.
    bool make_atlas(Atlas& atlas, int size, const char* label, int height = 0);
    void destroy_atlas(Atlas& atlas);

    // The scratch cubes of `slot` for maps of `resolution` (made again when the resolution changes). False when the GPU refuses them.
    bool prepare_scratch(int slot, int resolution);
    // Frees the slot's scratch cubes (the synchronous capture's, once it is done).
    void release_slot(int slot) {
        if (slot >= 0 && slot < kProbeScratchSlots) destroy_scratch(scratch_[slot]);
    }

    // Copies the picture of capture face `face` (`picture`: an upright 2D view, row 0 = the top, as the face job drew it) into face `face` of
    // the slot's S0.
    void face_to_cube(Gpu& gpu, int slot, int face, gpu::View picture, int* drawCalls);
    // The pyramid, the levels and the SH row of the tile, from the slot's S0. `gain` multiplies the light (ReflectionProbe.intensity).
    void filter(Gpu& gpu, Atlas& atlas, int slot, const ProbeTile& tile, float gain, int* drawCalls);
    // The sky's entry: levels from the lods of the environment cube, the SH row from its mip 5. `envRgba8`: the cube is RGBA8 (its SH is coded).
    void write_sky(Gpu& gpu, Atlas& atlas, const ProbeTile& tile, gpu::View envCube, gpu::Sampler envSampler,
                   bool envRgba8, int* drawCalls);
    // A baked probe: the page (the tile without its SH row) times `gain`, and the nine coefficients times `gain`.
    bool upload(Gpu& gpu, Atlas& atlas, const ProbeTile& tile, const ImageF& page, const float sh[9][3], float gain,
                int* drawCalls);
    // The texels of a rectangle of the atlas as RGBA floats, top row of the rectangle first (RGBA16F only: the atlas as RGBA8 is read as
    // bytes / 255). The work recorded so far must be committed by the caller when the backend needs it (Metal): see Renderer::Impl.
    bool read_region_begin(Gpu& gpu, Atlas& atlas, int x, int y, int w, int h, gpu::Image& scratch, int* drawCalls);
    // Reads `scratch` (waits for the GPU) and destroys it, on `device` (the Gpu's).
    static bool read_region_end(gpu::Device& device, gpu::Image scratch, int w, int h, bool rgba8,
                                std::vector<float>& out, std::string* error);

    // ---- the realtime GI (renderer_gi_gpu.cpp) ----
    // Makes the programs of the GI on first use. False (logged once) when this GPU cannot: it needs RGBA16F images it can blend into.
    bool gi_ready();
    // The distance picture `index` (res x res, RGBA16F: r = the distance of the first hit, g = 1 when it is a back face), made when missing.
    bool dist_image(int index, int res);
    gpu::View dist_view(int index) const;
    // "gi-distance": the prepass images of one face (front faces, back faces) into the distance picture `index`.
    void gi_dist(Gpu& gpu, int index, gpu::View front, gpu::View back, float maxDistance, int* drawCalls);
    // The face of a GI capture into face `face` of the slot's S0: the colour by direction, the signed distance (negative: a back face) in alpha.
    // `dist` invalid: the face has no picture and every ray is maxDistance long.
    void face_gi(Gpu& gpu, int slot, int face, gpu::View picture, gpu::View dist, float maxDistance, int* drawCalls);
    // Block `block` of the band (gi.h) from the slot's S0: the SH row, the depth map and the meta texel, each blended into what the block holds
    // with weight `blend` (1 replaces it: a probe's first capture; 1 - hysteresis afterwards).
    void filter_gi(Gpu& gpu, Atlas& atlas, int slot, int block, int resolution, float blend, float maxDistance,
                   int* drawCalls);
    // The same into the block whose first texel is `at` of any image with attachment usage (a ProbeVolume's captured one).
    // With `meta` the meta texel gets those four values instead, replacing what was there.
    void filter_block(Gpu& gpu, Atlas& atlas, int slot, GiTexel at, int resolution, float blend, float maxDistance,
                      const float* meta, int* drawCalls);
    // The blocks `blocks` of the band from the RGBA16F image `band` (the ray traced probes' kernel wrote it, rt_gi.h): each block's texels at
    // (block origin x, block origin y - kProbeAtlasSize) blended into the atlas, each with the weight its own alpha holds. One pass of the
    // atlas for all of them, one draw (counted in `drawCalls`) a block.
    void blit_gi(Gpu& gpu, Atlas& atlas, gpu::View band, const std::vector<int>& blocks, int* drawCalls);

    // ---- the ProbeVolumes (renderer_probe_volumes.cpp) ----
    // Makes the program of pv_resolve on first use. False (logged once) when this GPU cannot.
    bool pv_ready();
    // The rectangles of the atlas's band from the ProbeVolumes' source image, in one pass (probe.glsl, fs_pv_resolve).
    void pv_resolve(Gpu& gpu, gpu::View atlasTarget, gpu::View source, const std::vector<PvRect>& rects, int hourRows,
                    int paramRow, int* drawCalls);

    void release();

private:
    enum class Prog {
        Face,
        Down,
        OctCube,
        OctGgx,
        Sh,
        ShCube,
        Blit,
        Count,  // Count: the programs ready() makes
        FaceGi = Count,
        GiDist,
        GiDepth,
        GiMeta,
        ShBlend,
        BlitBlend,
        PvMeta,  // gi_meta's shader without blending
        PvResolve,
        All  // the ones gi_ready() makes (ShBlend, BlitBlend: the Sh and Blit programs that blend)
    };
    struct DistImage {
        gpu::Image image{};
        gpu::View att{}, tex{};
        int size = 0;
    };
    void release_gi();
    int giState_ = 0;  // 0 = not made, 1 = ready, -1 = failed (logged)
    int pvState_ = 0;  // the same, of pv_ready()
    gpu::Sampler nearest_{};
    std::vector<DistImage> dist_;
    struct Scratch {
        int resolution = 0, images = 0;
        gpu::Image image[kProbeMaxLevels]{};
        gpu::View tex[kProbeMaxLevels]{};
        gpu::View att[kProbeMaxLevels][6]{};
    };
    void destroy_scratch(Scratch& s);
    void pass_rect(Gpu& gpu, Atlas& atlas, Prog prog, int x, int y, int w, int h, gpu::View source,
                   gpu::Sampler sampler, const float region[4], const float p[4], const float q[4], const float* blit,
                   int* drawCalls);
    void pass_cube(Gpu& gpu, Prog prog, gpu::View att, gpu::View source, int face, const float camera[12],
                   int* drawCalls);

    int state_ = 0;  // 0 = not made, 1 = ready, -1 = failed (logged)
    gpu::PixelFormat format_ = gpu::PixelFormat::None;
    gpu::Shader shaders_[int(Prog::All)]{};
    gpu::Pipeline pipelines_[int(Prog::All)]{};
    gpu::Sampler sampler_{};
    Gpu* gpu_ = nullptr;  // the Gpu of the last ready(): its device makes and destroys everything above
    Scratch scratch_[kProbeScratchSlots];
    bool isGl_ = false;
};

// What the renderer keeps of one ReflectionProbe between frames.
struct ProbeEntry {
    Entity entity = kNullEntity;
    std::uint64_t id = 0;  // the allocator's and scheduler's id: the entity's bits
    bool realtime = false;
    ProbeUpdateKind update = ProbeUpdateKind::TimeSliced;
    int resolution = 0, importance = 0;
    ProbeTile tile,
        uploadedTile;   // uploadedTile: where a baked probe's page was last written (a moved tile is written again)
    float gain = 1.0f;  // ReflectionProbe.intensity
    std::string name;   // the entity's id in the scene, for the report
    bool placed = false;
    std::string state;    // "ready", "pending", "capturing", "noRoom", "noBake", "failed"
    std::string message;  // why a probe is "failed" or "noBake"
    std::uint64_t captures = 0;
    // The tile holds this probe's picture: false from the moment the tile is given (moved, evicted, the atlas made again) until a capture
    // finishes or a baked page is uploaded into it. The meshes only sample a probe whose tile is valid.
    bool tileValid = false;
    std::uint64_t lastFrame = 0;   // the renderer's probe frame of the last capture or upload (0 = never)
    std::uint64_t retryFrame = 0;  // a realtime probe that failed is tried again from this probe frame
    // Baked: the manifest the tile was last filled from.
    std::string bakedPath, bakedHash;
    std::uint64_t bakedSerial = 0;
    float uploadedGain = 0.0f;
    bool seen = false;  // listed this frame
};

// What the renderer keeps of one RealtimeGI component (renderer_gi.cpp).
struct GiGrid {
    Entity entity = kNullEntity;
    std::uint64_t id = 0;  // the entity's bits
    std::string name;      // the entity's id in the scene, for the report
    bool valid = false;    // the component passed gi_layout
    std::string error;     // why it did not
    GiLayout layout;
    int probesPerFrame = 1;            // RealtimeGI.probesPerFrame
    int base = -1;                     // the first block of the grid's run (-1: none)
    std::vector<std::uint64_t> last;   // per probe: the ordinal of its last capture (0 = never)
    std::vector<std::uint64_t> retry;  // per probe: the gi frame before which it is not tried again
    std::uint64_t serial = 0;          // captures of the grid since its layout changed
    int captured = 0;                  // probes captured at least once
    std::uint64_t cycles = 0;          // times every probe has been captured once more (serial / count)
    std::string state;                 // "updating", "ready", "invalid", "noRoom", "unsupported"
    std::string message;
    bool seen = false;
    int lastFrameCaptures = 0;  // probes captured in the last gi frame
    Vec3
        anchor{};  // the origin the grid was last laid out at: a move of half a spacing from it lays the grid out again
    bool failed =
        false;  // a capture failed and no capture has succeeded since: state "failed" and `message` stay visible
    std::uint64_t failFrame = 0,
                  lastCaptureFrame = 0;  // the gi frames of the last failure and of the last finished capture
    int lastFrameRtUpdates = 0;          // probes the rays updated in the last gi frame (M79-P4a)
    bool rtMode = false;                 // the last update was by rays
};

// The realtime GI of a renderer: every grid's state, the blocks of the band, this frame's capture jobs.
struct GiSystem {
    std::vector<Entity> wants;  // the active RealtimeGI components of this frame, in entity order
    std::map<std::uint64_t, GiGrid> grids;
    GiBlockAllocator blocks;
    const World* world = nullptr;
    std::uint64_t sceneGeneration = 0;
    std::uint64_t frame = 0;  // gi frames begun (a frame that has a grid)
    struct Job {
        std::uint64_t grid = 0;
        int probe = 0, face = 0, distIndex = 0;
        bool last = false;           // the sixth face of the capture: the block is filtered after it
        bool first = false;          // the probe's first capture: it replaces the block instead of blending into it
        std::uint64_t prevLast = 0;  // the probe's place in the grid's order, for a capture that waits
        // A capture planned next to the ray traced update of the same probe (`rtInsured`): gi_finish drops it when the rays ran, and makes it
        // the probe's update when they did not.
        bool insurance = false;
        gpu::View picture{};
    };
    std::vector<Job> jobs;
    // M79-P4a: the probes this frame's ray traced update covers (gi_plan fills it when it declared the `gi-probes` pass, gi_finish blends the
    // pass's image into their blocks). `prevLast` and `prevSerial` put the grid's order back when the pass did not run.
    struct RtJob {
        std::uint64_t grid = 0;
        int probe = 0, block = 0;
        bool first = false;
        std::uint64_t prevLast = 0;
    };
    std::vector<RtJob> rtJobs;
    std::map<std::uint64_t, std::uint64_t> rtPrevSerial;  // by grid: its `serial` before this frame's picks
    std::string
        rtReason;  // why the ray traced mode did not update the grids this frame (empty: it did, or it is not wanted)
    int rtMisses = 0;  // consecutive frames whose planned pass did not run
    // The rays are being tried again after a failure (set when the raster fallback starts, cleared by a frame whose pass ran).
    bool rtRetry = false;
    // This frame: the pass is declared on a frame that may fail (a retry, or the frame after one that did not run), so the raster captures of
    // the same probes are planned too (Job::insurance): no frame goes without an update of the grids.
    bool rtInsured = false;
    std::vector<float>
        rtBounceLog;  // this frame: the "the kernel reads the atlas" flag of each dispatch (filled only while `rtLogBounce`)
    bool rtLogBounce = false;  // set by RendererTestAccess::gi_log_rt_bounce: the log costs nothing in a game
    std::uint64_t rtFallbackUntil =
        0;  // the raster captures run while `frame` is below this (the rays failed); then the rays are tried once
    std::string rtFallbackReason;  // why (what `render.ray_tracing` says while the fallback lasts)
    std::size_t rtStart =
        0;  // the grid the next frame's budget starts with (rotates, so no grid starves behind the others)
    bool rtWanted = false;         // this frame: render.rayTracing.gi is "probes" and a grid exists
    int rtBudget = 0;              // this frame: the probes the grids may have updated, all together
    std::uint64_t rtTotal = 0;     // probes updated by rays since the grids began
    std::deque<GiFacePlan> plans;  // one per job: a JobPlan keeps a pointer
    std::deque<Frame> frames;      // a job keeps a reference to its Frame
    std::vector<int> perFrame;     // probes captured in each of the last frames (newest last, up to kHistory)
    static constexpr std::size_t kHistory = 64;
    std::uint64_t totalCaptures = 0;
    int drawCalls = 0;
    bool unsupported = false;  // gi_ready() said no (logged once)
    // What the meshes read this frame (renderer_gi.cpp, gi_build_records): the records of the ready grids, kGiRecordFloats floats each in
    // the order of `grids`, packed into the light data texture of every view; `shaded` holds the grids' ids. Empty = no mesh reads a grid.
    std::vector<float> records;
    std::vector<std::uint64_t> shaded;
};

// The probes of a renderer.
struct ProbeSystem {
    ProbeGpu gpu;
    ProbeGpu::Atlas atlas, syncAtlas;
    ProbeAtlasAllocator allocator;
    ProbeScheduler scheduler;
    std::map<std::uint64_t, ProbeEntry> entries;  // by id (the entity's bits): deterministic order
    const World* world = nullptr;                 // the world and scene generation the entries belong to
    std::uint64_t sceneGeneration = 0;
    std::uint64_t frame = 0;  // probe frames begun (a frame that has probes)
    int overLimit = 0;
    bool overLimitWarned = false;
    // The sky's entry (atlas entry 0).
    bool skyPlaced = false;
    ProbeTile skyTile;
    std::uint64_t skyKey = 0;
    std::uint64_t skyWrittenFrame = 0;
    // This frame's captures: one Frame per face job, kept until the frame graph ran (a job keeps a reference).
    std::deque<Frame> frames;  // a deque: a job keeps a reference to its Frame
    struct Job {
        std::uint64_t id = 0;
        int slot = 0, face = 0;
        bool last = false;
        std::uint64_t key = 0;  // view_image key of the face picture
        gpu::View picture{};    // the face's image (upright), valid until the frame is done
    };
    std::vector<Job> jobs;
    int drawCalls = 0;  // passes of the probes since the renderer was made (reported)
    // What probes_plan decided for probes_finish: the baked probes to upload.
    std::vector<std::uint64_t> uploads;
    std::string skyState;  // "ready", "noSky" (the scene draws no sky material: the meshes keep the gradient), "failed"
    GiSystem gi;           // the RealtimeGI grids (they share the atlas)
    PvSystem pv;           // the ProbeVolumes (their blocks are in the band too)
    std::vector<Vec3> eyes;                      // what pv is planned with: kept, so a frame allocates nothing for it
    std::vector<PvEye> pvCameras;                // the cameras of the frame's picture
    std::uint64_t atlasMade = 0, atlasSeen = 0;  // atlases made, and the count the RealtimeGI grids were planned with
    bool atlasForVolumes = false;                // the atlas is as tall as the ProbeVolumes need
    // The ProbeVolumes in mode realtime (renderer_pv_capture.cpp).
    PvLive pvLive;
    ProbeGpu::Atlas pvCaptured;  // the filtered captures, laid out as pv's source image
    std::vector<PvEye> pvViews;  // pvCameras in the baked world's coordinates: what is captured first
    PvChanges pvChanges;
    struct PvJob {
        int pick = 0, face = 0, distIndex = 0;
        gpu::View picture{};
    };
    std::vector<PvCaptureJob> pvPicks;  // this frame's
    std::vector<PvJob> pvJobs;
    std::deque<Frame> pvFrames;  // as `frames`: a job keeps a reference
    std::deque<GiFacePlan> pvPlans;
    int pvFrameCaptures = 0;        // probes of the volumes captured by the last frame
    bool pvCapturesDenied = false;  // tests: behave as a GPU that cannot capture
};

}  // namespace fa::render
