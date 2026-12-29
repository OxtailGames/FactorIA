// The renderer's side of the virtual shadow maps (SceneSettings.shadowMethod "virtual") of the sun and of the point, spot
// and area lights: what it keeps between frames and what a camera job hands from one phase to the next. The pages, their
// pool and their tables are shadow_pages.h and shadow_light_pages.h (no GPU); the passes are renderer_vsm.cpp. docs/design/ARCHITECTURE_SHADOWS_DECALS.md, "Virtual shadow maps".
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <span>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/math.h"
#include "render_internal.h"
#include "renderer_gpu_scene.h"
#include "shadow_light_pages.h"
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

// The words the marking pass writes: the sun's, then kShadowLightMarkWords per light.
inline constexpr int kVsmMarkWords = kShadowPageMarkWords + kShadowPagedLights * kShadowLightMarkWords;

// A point, spot or area light that asks for shadow pages this frame (the most important first).
struct VsmLightIn {
    std::uint64_t id = 0;  // its entity's: the same from frame to frame
    int index = 0;         // in the frame's light table
    Vec3 position{}, direction{0, -1, 0};
    float range = 1.0f, spotAngle = 0.0f;
    bool cube = true;
    float importance = 0;
    int resolution = 0;  // Light.shadowResolution: the face is no finer than that (0 = no limit)
    bool fog = false;    // it lights the volumetric fog
};

// What is kept per light of any camera: the number its pages carry and its share of the budget.
struct VsmLight {
    std::uint64_t id = 0;
    std::uint32_t number = 0;  // in the key of its pages: never given twice, never 0
    std::uint64_t lastUsed = 0;
    PageDemand demand;
    int rank = 0;  // this frame's: 1 = the most important
};
// What a camera's pages of a light were last drawn for.
struct VsmViewLight {
    std::uint32_t number = 0;
    ShadowLightShape shape;
    bool tinted = false;  // M127.2: its pages were last drawn without the casters of its coloured shadow
};

// One light of a camera's frame.
struct VsmJobLight {
    std::uint32_t number = 0;
    int state = 0;  // in VsmState::lights
    int index = 0;  // in the frame's light table
    bool cube = true;
    bool fog = false;
    std::array<LightFace, 6> faces{};
    int faceCount = 1;
    int finestCap = 0;    // the finest mip its shadowResolution allows
    float bias = 0;       // levels: the camera's and the budget's
    unsigned inView = 0;  // one bit per face the camera can see
    // Its faces' tables in VsmJob::tables (vsm_light_tables): the finest level (-1 = no page), where and how many floats.
    std::array<int, 6> finest{-1, -1, -1, -1, -1, -1};
    std::array<int, 6> tableAt{}, tableCount{};
};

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
    CasterTracker casters;    // what casts, in absolute boxes: what dirties the pages of the sun and of the lights
    bool sunCasters = false;  // pages of the sun are kept for them: lost when the sun goes
    bool sunTinted = false;   // M127.2: the sun's pages were last drawn without the casters of its coloured shadow
    std::vector<VsmViewLight> lights;
    std::vector<std::uint32_t> markLights, readLights;  // the number of the light of each slot of the marks
    GpuPageSync gpuSync;                                // what its pages know of the GPU scene's records
};

// One instanced draw of the casters of a rectangle of pages: `count` matrices of the job from `first`.
struct VsmRun {
    int rect = 0;
    int list = 0;  // 0 the opaque items, 1 the blended ones
    std::size_t batch = 0;
    std::uint32_t first = 0, count = 0, extra = 0;
    // The last `glass` casters are items with MeshItem::rtGlass; `glassParts` is what all of them have set (as in ShadowRun).
    std::uint32_t glass = 0;
    std::uint64_t glassParts = 0;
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
    int perRow = 1;
    bool sun = true;  // false: only the lights of the scene use pages
    DVec3 worldOrigin{};
    std::vector<VsmJobLight> lights;   // most important first; their place is their slot in the marks
    std::vector<float> tables;         // the tables of their faces
    std::vector<LightFace> rectFaces;  // per rectangle of `rects`: its light's face
    std::vector<Vec3> localBoxes;      // per extent: the caster's box, minimum and maximum
    std::vector<FacePage> facePages;   // scratch of vsm_light_tables
    std::vector<std::pair<std::uint32_t, int>> facePageOrder;
};

struct VsmPlanIn {
    const CameraInfo* camera = nullptr;
    float pixelsHigh = 1;
    Vec3 lightDir{0, -1, 0};  // the direction the light travels
    float distance = 0;       // how far from the camera the sun casts (metres; 0 = as far as the casters go)
    Vec3 boxMin{}, boxMax{};  // every caster, in local coordinates
    int budget = kShadowPageBudgetDefault;
    float bias = 0;
    bool sun = true;
    std::span<const VsmLightIn> lights;  // most important first; past kShadowPagedLights they are not shadowed
};

struct VsmState {
    ShadowPagePool pool;
    std::uint32_t viewIds = 0;
    bool cut = false;  // this frame drew a camera with nothing to go by: a load, a new scene, a new camera
    PageDemand demand{0, 1e30f, 0.0f};  // the sun's: the last to lose detail
    std::vector<VsmLight> lights;
    std::uint32_t lightNumbers = 0;
    std::vector<PageDemand> demands;                     // scratch of the budget step
    std::vector<std::pair<int, ShadowPageKey>> ordered;  // ... and of the order of the requests: (rank, page)
    std::vector<VsmLightIn> lightIn;                     // the caller's scratch of VsmPlanIn::lights

    std::vector<Vec3> changedLocal;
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
    std::vector<LightBox> changed, changedSun;  // the boxes of the casters that changed: absolute, and along the sun
    // For vsm_receivers, kept: world minimum and maximum of each blended mesh that receives, their light boxes, the pages.
    std::vector<Vec3> receiverBoxes;
    std::vector<LightBox> receiverLit;
    std::vector<ShadowPageKey> receiverKeys, fogKeys;
    std::vector<std::uint32_t> words;
    std::vector<std::uint8_t> bytes;
    Target atlas, scratch;
    std::vector<Target> retired;
    int perRow = 0;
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

// Whether a caster's box (job.extents and job.localBoxes, place `box`) reaches the rectangle `rect` of job.rects.
bool vsm_reaches(const VsmJob& job, std::size_t rect, int box);
// The tables of the faces of the job's lights, from the pages that are drawn: VsmJobLight::finest, tableAt, tableCount.
void vsm_light_tables(const VsmState& s, VsmJob& job, bool debug);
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
// The casters of the job: dirties the pages under what changed and picks the rectangles this frame draws. The GPU
// scene's records are not among the items: `gpuBoxes` are the boxes (pairs, as the items') of those whose pages are old,
// and `gpuAll` that every page of this camera is.
void vsm_casters(VsmState& s, VsmJob& job, std::vector<MeshItem>& opaque, std::vector<MeshItem>& blended, bool wind,
                 bool alphaToCoverage, const std::vector<Vec3>& gpuBoxes, bool gpuAll, std::uint64_t frame);
// Whether a caster is drawn into one of the job's rectangles.
bool vsm_caster_drawn(const VsmJob& job, const MeshItem& item);
// The instanced draws of the rectangles and the copies that follow them.
void vsm_gather(VsmJob& job, const std::vector<MeshItem>& opaque, const std::vector<MeshItem>& blended,
                const std::vector<MeshBatch>& opaqueBatches, const std::vector<MeshBatch>& blendedBatches,
                InstanceParamCache* cache, bool isGl);
// The light's view-projection of one rectangle of pages of job.rects (its viewport is the rectangle of the scratch target).
Mat4 vsm_page_matrix(const VsmJob& job, std::size_t rect, bool z01, bool isGl);
// The pass that copies the pages drawn in `round` (and, in round 0, the tiles of the local lights) into the atlas.
void vsm_copy(VsmState& s, Gpu& gpu, VsmJob& job, int round);
// The compute passes that mark the pages the pixels of the prepass need.
// What the mark pass reads to ask for the lights' pages: the light data texture and the camera's clusters.
struct VsmMarkLights {
    gpu::View table;
    const float *vpx = nullptr, *vpy = nullptr, *vpw = nullptr, *fwd = nullptr, *grid = nullptr,
                *info = nullptr;  // 4 each
    int shadowBase = -1;          // the first texel of the shadow region, -1 = no light has pages
    int stride = 4;               // texels per light
};
void vsm_mark(VsmState& s, Gpu& gpu, VsmJob& job, gpu::View prepass, int width, int height, const CameraInfo& camera,
              bool pcss, float blend, const VsmMarkLights& lights);
// Frame start: asks for the marks of the frame before and takes the ones that have arrived.
void vsm_submit(VsmState& s, Gpu& gpu, bool wait);
// Waits for the marks of the last frame and returns how many asked pages are not drawn yet (an exact picture draws again).
int vsm_complete(VsmState& s, Gpu& gpu);
// Destroys the images and what is kept per camera; the programs stay. vsm_release destroys those too.
void vsm_trim(VsmState& s, Gpu& gpu);
void vsm_release(VsmState& s, Gpu& gpu);

}  // namespace fa::render
