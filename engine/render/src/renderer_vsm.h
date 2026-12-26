// The renderer's side of the virtual shadow maps of the sun (SceneSettings.shadowMethod "virtual"): what it keeps between
// frames and what a camera job hands from one phase to the next. The pages, their pool and their table are shadow_pages.h
// (no GPU); the passes are renderer_vsm.cpp. docs/design/ARCHITECTURE_SHADOWS_DECALS.md, "Virtual shadow maps".
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <span>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "render_internal.h"
#include "shadow_pages.h"

namespace fa::render {

struct MeshItem;
struct MeshBatch;
class InstanceParamCache;

// The side of the scratch target the pages are drawn in before they are copied to their slots: thirteen pages with their
// borders. A rectangle of pages is at most kShadowPageMaxRect wide, so it always fits.
inline constexpr int kVsmScratchSide = 1824;
// The cameras that can ask for pages at once; the ones past this draw cascades.
inline constexpr int kVsmMaxViews = 8;
// The most pages a normal frame draws (the rest wait for the next one), shared between the cameras that are drawing and
// never under kVsmPagesPerViewMin for one; an exact picture draws them all.
inline constexpr int kVsmPagesPerFrame = 196;
inline constexpr int kVsmPagesPerViewMin = 32;
// A camera that has not drawn for this many frames is forgotten, its pages with it; when none has, the images go too.
inline constexpr std::uint64_t kVsmViewLife = 120;

// What is kept per camera: its clipmap window, the read back of what its pixels asked for and the casters it saw.
struct VsmView {
    std::string name;
    std::uint32_t id = 0;  // in the key of its pages: never given twice
    std::uint64_t lastUsed = 0;
    PageDepthRange depth;  // of its own casters
    std::uint32_t depthBasis = 0;
    int coarsePages = 0;  // how many pages of the coarsest level it asked for, kept for it next frame
    PageWindows windows{};
    PageWindows markWindows{};  // the windows the marks in the buffer were made with
    std::uint32_t markBasis = 0;
    PageWindows readWindows{};  // ... and the ones of the read in flight
    std::uint32_t readBasis = 0;
    gpu::Buffer markBuffer;
    gpu::View markView;
    gpu::ReadTicket ticket{};
    bool marked = false;   // a mark pass wrote the buffer and no read has been asked for
    bool reading = false;  // the ticket is in flight
    std::vector<ShadowPageKey> asked;
    CasterTracker casters;
    std::uint32_t castersBasis = 0;
};

// One instanced draw of the casters of a rectangle of pages: `count` matrices of the job from `first`.
struct VsmRun {
    int rect = 0;
    int list = 0;  // 0 the opaque items, 1 the blended ones
    std::size_t batch = 0;
    std::uint32_t first = 0, count = 0, extra = 0;
};
struct VsmRef {
    int list = 0;
    std::size_t item = 0;
};
// A caster's box on the light's plane, in metres from the anchor.
struct VsmExtent {
    double u0 = 0, v0 = 0, u1 = 0, v1 = 0;
};

// One camera's frame: filled by vsm_plan, vsm_casters and vsm_gather, read by the passes of the frame graph.
struct VsmJob {
    int view = 0;
    std::uint32_t viewId = 0;
    ClipmapBasis basis;
    PageWindows windows{};
    DVec3 origin{};  // World::origin() minus the anchor
    double depthNear = 0, depthFar = 1;
    float bias = 0, footprint = 0, footprintBase = 0, distance = 0;
    int coarsest = 0;
    int fogLevel = -1;  // the one level the volumetric fog of this camera reads (vsm_receivers; -1 = none)
    PageRects rects;
    std::vector<VsmExtent> extents;
    std::vector<VsmRun> runs;
    std::vector<VsmRef> refs;
    std::vector<Mat4> mats;
    std::vector<float> extra;
    std::vector<std::uint8_t> drawnNow;  // per slot: drawn by this job (the debug view)
    std::vector<float> quads;            // 8 floats a copy: where in the atlas, where in the source
    std::vector<int> quadRounds;         // the first copy of each round, and the total at the end
    std::vector<LightBox> boxes;
    std::vector<std::uint64_t> ids, signatures;
    std::vector<std::uint8_t> kinds;  // per item: 0 casts nothing, 1 casts, 2 casts and always changes
    gpu::Buffer inst, extraBuf, quadBuf;
    Target atlas, scratch;
    bool clearAtlas = false;
    int perRow = 1, localY = 0, pageRow0 = 0;
    int localW = 0, localH = 0;  // the tiles of the point and spot lights, copied into the atlas below the pages
    int localSourceH = 0;        // ... from this image, of that height
    gpu::View localSource;
};

struct VsmPlanIn {
    const CameraInfo* camera = nullptr;
    float pixelsHigh = 1;
    Vec3 lightDir{0, -1, 0};  // the direction the light travels
    float distance = 0;       // how far from the camera the sun casts (metres; 0 = as far as the casters go)
    Vec3 boxMin{}, boxMax{};  // every caster, in local coordinates
    int localW = 0, localH = 0, localSourceH = 0;
    gpu::View localSource;
    int budget = kShadowPageBudgetDefault;
    float bias = 0;
};

struct VsmState {
    ShadowPagePool pool;
    std::uint32_t viewIds = 0;
    bool cut = false;  // this frame drew a camera with nothing to go by: a load, a new scene, a new camera
    PageDemand demand{0, 1.0f, 0.0f};
    int cooldown = 0;
    bool haveLight = false;
    Vec3 lightDir{};
    ClipmapBasis basis;
    DVec3 anchor{};  // the absolute point the pages are measured from; it moves only when the light turns
    std::uint32_t basisSerial = 1;
    std::uint64_t frame = ~std::uint64_t(0);
    std::vector<VsmView> views;
    std::vector<std::unique_ptr<VsmJob>> jobs;  // kept, so a still frame allocates nothing
    std::size_t jobsUsed = 0;
    std::vector<ShadowPageKey> wanted;
    std::vector<LightBox> changed;
    // For vsm_receivers, kept: world minimum and maximum of each blended mesh that receives, their light boxes, the pages.
    std::vector<Vec3> receiverBoxes;
    std::vector<LightBox> receiverLit;
    std::vector<ShadowPageKey> receiverKeys, fogKeys;
    std::vector<std::uint32_t> words;
    std::vector<std::uint8_t> bytes;
    Target atlas, scratch;
    std::vector<Target> retired;
    int perRow = 0;
    int localW = 0, localH = 0;
    bool atlasFresh = false;
    int shaderState = 0;  // 0 not tried, 1 made, -1 refused
    gpu::Shader clearShader, markShader, copyShader;
    gpu::Pipeline copyPipeline;
    int asked = 0, drawn = 0;  // this frame, for the stats
    int missing = 0;           // pages asked for that are not in the atlas after this frame's jobs
    int overflow = 0;          // ... of them, the ones the pool had no slot for
    bool exact = false;        // vsm_complete found pages not drawn: the next frame draws all that are asked for
    bool frameExact = false;   // `exact` as the frame that is being drawn took it
    const void* world = nullptr;
    std::uint64_t generation = 0;  // World::scene_generation()
};

// Whether a box on the light's plane reaches a rectangle of pages or its border.
inline bool vsm_touches(const PageRect& rect, const VsmExtent& e) {
    const double page = page_metres(rect.level);
    const double guard = double(kShadowPageGuard) * page_texel_metres(rect.level);
    return e.u1 >= double(rect.x) * page - guard && e.u0 <= double(rect.x + rect.w) * page + guard &&
           e.v1 >= double(rect.y) * page - guard && e.v0 <= double(rect.y + rect.h) * page + guard;
}

// renderer_vsm.cpp. Once per frame: forgets what a new scene makes stale, steps the bias when the pool is short.
void vsm_new_frame(VsmState& s, Gpu& gpu, const void* world, std::uint64_t generation, std::uint64_t frame);
// The programs, made once; false says why.
bool vsm_shaders(VsmState& s, Gpu& gpu, std::string& why);
// One camera's pages for this frame: its window, the atlas, the pages asked for. Null says why (the job takes cascades).
VsmJob* vsm_plan(VsmState& s, Gpu& gpu, const std::string& view, std::uint64_t frame, const DVec3& worldOrigin,
                 const VsmPlanIn& in, std::string& why);
// Asks for the pages of what looks them up without being in the prepass: the blended meshes and water (`boxes`, pairs of
// world minimum and maximum) and the volumetric fog, up to `fogReach` metres (0 = none) with march pixels `fogPixel` metres
// wide per metre of depth; sets job.fogLevel. They come after the pages of the opaque pixels, coarsest first, and only
// while the pool has slots left, so they never raise the bias.
void vsm_receivers(VsmState& s, VsmJob& job, const CameraInfo& camera, std::span<const Vec3> boxes, float fogReach,
                   float fogPixel, bool pcss, float blend, std::uint64_t frame);
// The casters of the job: dirties the pages under what changed and picks the rectangles this frame draws.
void vsm_casters(VsmState& s, VsmJob& job, std::vector<MeshItem>& opaque, std::vector<MeshItem>& blended, bool wind,
                 std::uint64_t frame);
// Whether a caster is drawn into one of the job's rectangles.
bool vsm_caster_drawn(const VsmJob& job, const MeshItem& item);
// The instanced draws of the rectangles and the copies that follow them.
void vsm_gather(VsmJob& job, const std::vector<MeshItem>& opaque, const std::vector<MeshItem>& blended,
                const std::vector<MeshBatch>& opaqueBatches, const std::vector<MeshBatch>& blendedBatches,
                InstanceParamCache* cache, bool isGl);
// The light's view-projection of one rectangle of pages (its viewport is the rectangle of the scratch target).
Mat4 vsm_page_matrix(const VsmJob& job, const PageRect& rect, bool z01, bool isGl);
// The pass that copies the pages drawn in `round` (and, in round 0, the tiles of the local lights) into the atlas.
void vsm_copy(VsmState& s, Gpu& gpu, VsmJob& job, int round);
// The compute passes that mark the pages the pixels of the prepass need.
void vsm_mark(VsmState& s, Gpu& gpu, VsmJob& job, gpu::View prepass, int width, int height, const CameraInfo& camera,
              bool pcss, float blend);
// Frame start: asks for the marks of the frame before and takes the ones that have arrived.
void vsm_submit(VsmState& s, Gpu& gpu, bool wait);
// Waits for the marks of the last frame and returns how many asked pages are not drawn yet (an exact picture draws again).
int vsm_complete(VsmState& s, Gpu& gpu);
// Destroys the images and what is kept per camera; the programs stay. vsm_release destroys those too.
void vsm_trim(VsmState& s, Gpu& gpu);
void vsm_release(VsmState& s, Gpu& gpu);

}  // namespace fa::render
