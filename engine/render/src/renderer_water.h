// The GPU side of the Water component (M109, docs/rendering/RENDERING_3D_WATER.md): the grid of a plane, the ribbon along a Spline, the model a
// Water is drawn with, the nodes of the ocean (ocean_lod.h), the program (shaders/water3d.glsl) and, per camera, the MeshItems of the surfaces in the
// scene. A surface is an ordinary item of the mesh pipeline (an in-memory material with alphaMode "blend"), so it is sorted far to near with
// the other blended meshes, and the lights, the shadows, the fog and the probes light it as they light any MeshRenderer. The waves are
// evaluated in the vertex shader from the pack of pack_water_waves() (engine/scene/include/fa/scene/water.h) and again in the fragment shader
// for the normal and the foam.
//
// The ocean is the same program and the same kind of item: one patch of (P + 1) x (P + 1) vertices (P by waterDetail) drawn once per node of
// the quadtree around the camera (ocean_lod.h), all of them in one instanced draw. The waves that fade with the distance and the foam of the
// whitecaps are in the shader; the CPU picks the nodes, sorts the waves for the fragment stage, anchors them to the camera and plans the foam.
//
// What the water does with what is under it (W2a: depth colour and absorption, refraction, shore foam, caustics) is done by the fragment shader
// from the scene depth (the depth prepass, bound at the first material texture slot of the blended phase) and the transmission copy of the opaque
// picture (view 28): Renderer::Impl::plan_water3d and plan_transmission ask for both, fill_fs and bind_textures hand them to the draw. A frame
// that has no depth (QualityLimits.waterDepth off, a GPU that cannot make the prepass) draws the surface without them.
//
// The ocean gets all of it too (its items point at their draw like any other surface).
//
// The reflection of the scene (W2b): the fragment shader walks a reflected ray on the screen against the same depth and picks the colour from the same
// picture (shaders/water_reflect.glsl); plan_water3d gives it the steps of the quality's ssr, and asks for the picture when a surface reflects.
//
// The ray traced mirror (W2e): with render.rayTracing.reflections on a GPU that traces rays, Renderer::Impl draws the visible surfaces alone into
// an image of the prepass's format (the water's `prepass` program, prepass_ready() builds it the first time it is needed), runs the rt_reflect
// kernel over it with one mirror ray a pixel, and the water's blended draw reads the result at the fourth material texture (fa_w12.y = 1): a ray
// that hit is the reflection, a miss leaves the walk, the probes and the sky. Without ray tracing nothing of it is made.
//
// Not here: the camera under the surface (a screen effect, renderer_underwater.h).
#pragma once

#include <cstdint>
#include <deque>
#include <functional>
#include <memory>
#include <unordered_map>
#include <vector>

#include "fa/scene/spline.h"
#include "fa/scene/water.h"
#include "mesh_batch.h"
#include "render_internal.h"
#include "water_ripples.h"

namespace fa {
class World;
}

namespace fa::render {

// The rows (vec4) of the material block of shaders/water3d.glsl: the wave pack, then the fifteen vec4 the file documents (fa_w0 .. fa_w14; fa_w9 ..
// fa_w11 are the ocean's, fa_w12 the screen-space reflection's, fa_w13 the ocean's FFT detail, fa_w14 the ripples').
inline constexpr int kWaterBlockRows = kWaterPackMaxVec4 + 15;
// The rows after the five of the look (fa_w0 .. fa_w4): fa_w5 = absorption rgb and clarity, fa_w6 = shoreFoamWidth, refraction, caustics,
// fa_w7 = the direction toward the sun (xyz), fa_w8 = the colour of the sun's light (rgb, times its intensity; black = no sun).
inline constexpr int kWaterRowAbsorption = kWaterPackMaxVec4 + 5;
inline constexpr int kWaterRowShore = kWaterPackMaxVec4 + 6;
inline constexpr int kWaterRowSunDir = kWaterPackMaxVec4 + 7;
inline constexpr int kWaterRowSunColor = kWaterPackMaxVec4 + 8;
// The ocean's own rows (fa_w9 .. fa_w11): the camera (xyz) and the cells of a side of the patch; the foam plan (threshold, width, coverage, variance); x = how
// far it is drawn, measured as the depth along the camera's axis (the far plane, at most kOceanMaxDistance), yzw = that axis.
inline constexpr int kWaterRowOceanCamera = kWaterPackMaxVec4 + 9;
inline constexpr int kWaterRowOceanFoam = kWaterPackMaxVec4 + 10;
inline constexpr int kWaterRowOceanFar =
    kWaterPackMaxVec4 + 11;  // x = the far plane's depth along the axis, yzw = the camera's forward axis
// fa_w12 (W2b): x = the steps of the screen-space reflection, set per frame by plan_water3d from the quality (0 = none: the probes and the sky only);
// y (W2e) = 1 when the ray traced mirror is bound at the fourth material texture (view 9), set by main_pass (0 = none); zw = the world's origin
// (x, z) modulo 16 tiles of the ocean's FFT detail (water_fft.glsl fa_fft_uv; draw_ocean sets it with the FFT row, zero otherwise).
inline constexpr int kWaterRowReflect = kWaterPackMaxVec4 + 12;
// The ocean's FFT detail (fa_w13, water_fft.glsl): x = the side of the tile in metres (0 = none), y = its texels, z = the steepness of its displacement,
// w = the slope variance of its band. Renderer::Impl::plan_ocean_fft fills it (all zero until then: the ocean is the Gerstner sum alone).
inline constexpr int kWaterRowOceanFft = kWaterPackMaxVec4 + 13;
// The ripples (water_ripples.h, shaders/water_ripples.glsl; fa_w14): the corner of the region of the ripple image in the world's local metres (xz), its size
// in metres and the strength of the ripples in the normal; w = 0 when nothing is bound.
inline constexpr int kWaterRowRipples = kWaterPackMaxVec4 + 14;
static_assert(kWaterBlockRows <= kMaterialBlockRows,
              "the material block of the water must fit the rows of a material block");
// The grid is made of chunks of this many cells a side, all drawn with one shared 33 x 33 mesh.
inline constexpr int kWaterChunkCells = 32;
// The vertices of one Water at waterDetail 1; the budget is this times waterDetail squared (a chunk is never split further: at least one).
inline constexpr int kWaterVertexBudget = 65536;
// The most vertices of one ribbon along a Spline at waterDetail 1 (also times waterDetail squared).
inline constexpr int kWaterRibbonBudget = 32768;
// Cells per wavelength at waterDetail 1 (fewer at a lower detail, never under 2).
inline constexpr float kWaterCellsPerWave = 8.0f;

// What every item of one Water, seen by one camera, shares: the block of the material and the MeshRenderer the items point at. Kept by the
// DrawContext of the job (a deque: the items hold its address).
struct WaterDraw {
    MeshRenderer mr;
    float params[kWaterBlockRows][4]{};
    // The ocean's FFT detail asks for these (draw_ocean fills them, plan_ocean_fft reads them): the spectrum the Water's waves come from (ocean =
    // false for anything but an ocean) and the choppiness its horizontal displacement is scaled by.
    WaterSpectrum spectrum;
    float fftSteepness = 0.0f;
    std::size_t hash = 0;  // of everything above and the entity: items of two draws never share a batch
};

// How a flat surface of `extentX` x `extentZ` metres is cut: chunks of kWaterChunkCells x kWaterChunkCells cells, as many as the cell size
// the wavelength asks for needs, never more vertices than the budget of the detail. Deterministic: only the numbers decide it.
struct WaterGridPlan {
    int chunksX = 1, chunksZ = 1;
    float cellX = 1.0f, cellZ = 1.0f;  // metres of one cell
    int vertices() const { return chunksX * chunksZ * (kWaterChunkCells + 1) * (kWaterChunkCells + 1); }
};
WaterGridPlan plan_water_grid(float extentX, float extentZ, float wavelength, float detail);

// A ribbon along a curve of `length` metres and at most `maxWidth` metres wide: the samples along it and the columns across it.
struct WaterRibbonPlan {
    int segments = 1, columns = 1;
    int vertices() const { return (segments + 1) * (columns + 1); }
};
WaterRibbonPlan plan_water_ribbon(float length, float maxWidth, float wavelength, float detail);

// How many waves the fragment stage sums for the quality knob `detail` (0..1): all kWaterMaxWaves at 1, 18 at 0.75, 8 at 0.5, never fewer
// than 4, and never more than the waves the set has (a plane, a spline or a mesh water has at most 8, so they are all summed from detail 0.5 up;
// the ocean's spectrum can have up to kWaterMaxWaves). The vertex stage and the CPU always sum every wave; the fragment stage only needs them for the
// shading of each pixel.
int water_fragment_waves(float detail);

// pack_water_waves() for a draw whose waves are evaluated at the rest position MINUS (anchorX, anchorZ): the phase of every wave takes the
// anchor's share (k d . anchor, reduced to one turn in double: water_waves_shifted), so a lake 100 km from the origin keeps the float
// precision of one close to it and the sum equals water_waves_at_rest() at the world position. The renderer passes the anchor PLUS the
// world's origin (World::origin), the absolute position the waves are defined in. `out` has room for kWaterPackMaxFloats floats; returns the floats
// written. The level in the header is 0.
std::size_t pack_water_waves_anchored(const WaterWaveSet& set, double anchorX, double anchorZ, float* out);

class WaterRenderer {
public:
    WaterRenderer() = default;
    WaterRenderer(const WaterRenderer&) = delete;
    WaterRenderer& operator=(const WaterRenderer&) = delete;
    ~WaterRenderer() { destroy(); }

    // What gather() needs of one camera of one frame.
    struct View {
        World* world = nullptr;
        Entity scopeRoot;
        std::function<bool(Entity)> drawn;  // Camera.showTags / hideTags (null = every entity)
        Assets* assets = nullptr;
        Vec3 camera;
        bool linear = false;            // the scene is linear (the colour space of the colours)
        std::uint64_t serial = 0;       // Renderer::Impl::frameSerial
        gpu::Device* device = nullptr;  // required
        float detail = 1.0f;            // QualityLimits.waterDetail
        int fftSize = 0;  // the texels of the ocean's FFT tile of this frame (ocean_fft.h), 0 = the frame makes none
        bool ripples =
            true;  // the quality draws the ripples (QualityLimits.waterDepth; Water.ripples is the surface's own switch)
        // The ocean reaches this far from the camera (metres, 3D: the camera's far plane seen along its corner rays) and only the nodes that
        // `viewProj` (z01 = the depth range of D3D and Metal) shows are made. hasFrustum false: every node in range.
        float farDistance = 1000.0f;
        // Where the far plane clips, as the depth along the camera's axis (`forward`, a unit vector): the haze of the ocean ends there. The
        // distance above is larger than this away from the axis, so a haze measured in it left the water half visible where the plane cut it.
        float farDepth = 1000.0f;
        Vec3 forward{0.0f, 0.0f, -1.0f};
        bool hasFrustum = false;
        Mat4 viewProj;
        bool z01 = false;
    };
    // Appends the items of every enabled Water the camera may draw to `out` (blended: the caller marks them), and keeps their WaterDraw in
    // `draws`. Returns the number of Water drawn.
    int gather(const View& view, std::deque<WaterDraw>& draws, std::vector<MeshItem>& out);

    // Frees every GPU resource (the context is going away or the world was replaced).
    void destroy();
    // The renderer could build the water program on this GPU (false before the first Water is drawn).
    bool program_ok() const { return matState_ > 0; }
    // The water's prepass program (the ray traced mirror's image of the surfaces, W2e): built on the first call after the material was, and set as
    // the material's kProgPrepass. False when the material is not built yet or the GPU rejects the program (said once, never tried again).
    bool prepass_ready(gpu::Device& device);
    // The prepass program exists (a test looks at it: a frame without ray tracing never makes it).
    bool prepass_built() const { return prepassState_ > 0; }
    // GPU memory of the grid and the ribbons.
    std::size_t bytes() const;
    // Ribbons made since the renderer was made (a test looks at it: a still spline makes none after the first frame).
    std::uint64_t ribbon_builds() const { return ribbonBuilds_; }
    // Ribbons kept now.
    std::size_t ribbons() const { return ribbons_.size(); }
    // Patches of the ocean made since the renderer was made (one per size of patch the quality asks for: a camera that moves makes none).
    std::uint64_t ocean_patch_builds() const { return oceanPatchBuilds_; }
    // Nodes of the ocean the last gather() put in `out` (all oceans, all cameras of that call).
    std::size_t ocean_nodes() const { return oceanNodes_; }
    // The ripples (water_ripples.h): the field of the frame (the gather of the first camera that wants ripples steps it once per frame), whether it holds waves the
    // water draws now (the image is uploaded and bound only then) and the image's texels.
    const WaterRippleField& ripple_field() const { return ripples_; }
    bool ripples_active() const { return ripplesOn_; }
    // Splashes the bodies made in the last frame (tests).
    int ripple_splashes() const { return rippleSplashes_; }

private:
    struct Ribbon {
        std::uint64_t key = 0;  // what the mesh was made from (all but the turn and scale below)
        float
            turn[9]{};  // the 3x3 of the entity's matrix the mesh was made at (rebuilt when it moves by more than 1e-4)
        std::uint64_t curveRevision = ~std::uint64_t(0);  // World::entity_revision the content hash was made at
        std::uint64_t curveEntity = 0;
        std::uint64_t content = 0;           // hash of the Spline component (its points, closed, space, width, up)
        std::unique_ptr<SplineCurve> curve;  // of the Spline entity, rebuilt when its content changes
        std::unique_ptr<MeshAsset> mesh;     // vertices relative to the Spline entity's position
        Vec3 firstRel{};      // the first sample of the curve, relative to that position (the wave anchor is near it)
        Vec3 bmin{}, bmax{};  // of the mesh (relative), before the wave margin
        std::uint64_t seen = 0;
    };
    // A mesh nothing draws any more is freed a few frames later: a command list of a frame in flight may still read it.
    struct Retired {
        std::unique_ptr<MeshAsset> mesh;
        std::uint64_t serial = 0;
    };
    MeshAsset* grid(gpu::Device& device);
    MeshAsset* ocean_patch(gpu::Device& device, int cells);
    bool draw_ocean(const View& v, Entity e, const Water& w, const WaterWaveSet& set, const WaterSpectrum& spectrum,
                    float coverage, float level, float t, MaterialAsset* mat, std::deque<WaterDraw>& draws,
                    std::vector<MeshItem>& out);
    MaterialAsset* material(gpu::Device& device);
    bool build_ribbon(gpu::Device& device, Ribbon& r, const World& world, const Water& w, Entity splineEntity,
                      const Mat4& matrix, float wavelength, float detail);
    void retire(std::unique_ptr<MeshAsset> mesh, std::uint64_t serial);
    void free_mesh(MeshAsset& mesh);
    void step_ripples(const View& v, bool wanted);
    void set_ripple_row(WaterDraw& d, const Water& w, const World& world) const;

    std::unordered_map<std::uint64_t, Ribbon> ribbons_;  // by the Water's Entity::bits()
    std::vector<Retired> retired_;
    std::unique_ptr<MeshAsset> grid_;  // the unit 33 x 33 grid every plane chunk is drawn with
    std::unordered_map<int, std::unique_ptr<MeshAsset>>
        patches_;  // the unit patch of the ocean's nodes, by its cells a side
    std::unique_ptr<MaterialAsset> material_;
    gpu::Shader shaders_[3]{};  // water, shadow, prepass (the last one only once prepass_ready() built it)
    gpu::Device* device_ = nullptr;
    int matState_ = 0;      // 0 = not tried, 1 = built, -1 = failed (said once)
    int prepassState_ = 0;  // the same for the prepass program
    std::uint64_t pruned_ = ~std::uint64_t(0);
    std::weak_ptr<const void> worldLife_;  // the World the ribbons were made for (World::lifetime) ...
    std::uint64_t sceneGeneration_ =
        0;  // ... and its scene load count: another one empties the cache (entity ids are reused)
    std::uint64_t ribbonBuilds_ = 0;
    std::uint64_t oceanPatchBuilds_ = 0;
    std::size_t oceanNodes_ = 0;
    WaterRippleField ripples_;
    WaterRippleSources rippleSources_;
    WaterCache rippleCache_;
    std::uint64_t rippleSerial_ = ~std::uint64_t(0);  // the frame step_ripples last looked at
    bool rippleStepped_ = false;      // some camera of that frame wanted the ripples: the field was stepped in it
    bool rippleCamera_ = false;       // the camera being gathered draws ripples (View::ripples)
    Assets* rippleAssets_ = nullptr;  // the camera's, for the bounds of a Water mesh (rippleCache_.meshBounds)
    bool ripplesOn_ = false;
    int rippleSplashes_ = 0;
};

}  // namespace fa::render
