// The ground texture of a terrain (M128.3, docs/design/ARCHITECTURE_RENDERING_GROUND.md): its layers, the roads and the
// ground decals composed into pages of a virtual texture (virtual_texture.h) that the terrain's shader reads with one lookup.
// Which pages a view needs is found on the CPU from its frustum and distances; the pages are drawn (shaders/ground.glsl) into
// two atlases, a few a frame, and again in place where something under them changed.
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <deque>
#include <functional>
#include <map>
#include <string>
#include <tuple>
#include <unordered_map>
#include <utility>
#include <vector>

#include "mesh_batch.h"
#include "render_internal.h"
#include "virtual_texture.h"

namespace fa {
class World;
struct TerrainHeights;
}  // namespace fa

namespace fa::render {

struct TerrainDraw;
class TerrainTileBounds;

inline constexpr int kGroundAtlasMaxSide = 16;   // pages a side of the two atlases
inline constexpr int kGroundPagesPerFrame = 16;  // composed in one frame at most (a capture composes all it needs)
// The pages the views of a frame ask for together at most: less than the atlases hold, so that a camera that moves finds slots
// while the pages it leaves are still kept (kVtKeepFrames).
inline constexpr int kGroundWantedShare = 7;    // eighths of the capacity
inline constexpr int kGroundMaxTexels = 16384;  // a side of a terrain's virtual texture at most
inline constexpr int kGroundRows = 4;           // vec4 the terrain's block takes for it (terrain.glsl fa_t_g0..g3)
inline constexpr std::uint64_t kGroundKeepFrames = 120;  // a terrain nobody draws for this long gives its pages back

// One terrain with a ground texture, as a view gathered it.
struct GroundSource {
    std::uint64_t entity = 0;  // Entity::bits()
    TerrainDraw* draw = nullptr;
    Mat4 model;
    float sizeX = 0.0f, sizeZ = 0.0f, texelsPerMetre = 32.0f;
    float lowest = 0.0f, highest = 0.0f;  // the terrain's local heights
    float heightOffset = 0.0f, heightScale = 0.0f;
    const TerrainHeights* heights = nullptr;
    const TerrainTileBounds* bounds = nullptr;  // the height range of its parts (null: lowest..highest everywhere)
    Color grey;                                 // scene space: what a layer without a picture shows
    bool linear = false;
};

// One thing composed over the layers: a part of a road, or a ground decal.
struct GroundOverlay {
    std::uint64_t key = 0;     // tells it from the others from one frame to the next
    std::uint64_t entity = 0;  // whose it is: what is on top where two cross
    std::uint32_t index = 0;   // which part of its mesh
    bool decal = false;
    Mat4 world;   // the mesh's model matrix, or the decal's box
    Vec3 lo, hi;  // its local box
    const SubMesh* part = nullptr;
    const TextureAsset* albedo = nullptr;
    const TextureAsset* normal = nullptr;
    const TextureAsset* mr = nullptr;
    const TextureAsset* occlusion = nullptr;
    Color color{1, 1, 1, 1};  // scene space
    float roughness = 0.6f, metallic = 0.0f, normalScale = 1.0f, occlusionStrength = 1.0f, alphaCutoff = 0.0f;
    float opacity = 1.0f, angleScale = 1.0f;
    Vec2 uvScale{1, 1};
    std::uint64_t contents = 0;  // the mesh's geometry version; a decal's place in the order
};

// The camera whose pages are wanted.
struct GroundView {
    Mat4 viewProj;
    bool z01 = false;
    Vec3 camera;
    float pixel = 0.001f;  // the metres a pixel covers at 1 m (perspective), or at any distance (ortho)
    bool ortho = false;
};

struct GroundStats {
    int terrains = 0;
    int residentPages = 0;
    int composedFrame = 0;       // pages drawn in the last frame that had a terrain with a ground texture
    std::uint64_t composed = 0;  // since the start
    std::uint64_t bytes = 0;     // the atlases
    int capacity = 0;            // pages the atlases hold
};

class GroundTextures {
public:
    GroundTextures() = default;
    GroundTextures(const GroundTextures&) = delete;
    GroundTextures& operator=(const GroundTextures&) = delete;
    ~GroundTextures() { destroy(); }

    // This GPU can compose pages (the atlases and programs are made at the first call; a refusal is said once).
    bool available(Gpu& gpu);
    // Starts a camera job of frame `serial` with what lies on the grounds of `world`. `complete`: compose everything the job
    // wants now (a picture asked for by command), not kGroundPagesPerFrame.
    // `cameraTags` tells apart cameras that draw different things (Camera.showTags / hideTags): each keeps its own pages.
    void begin_job(std::uint64_t serial, const World* world, std::uint64_t cameraTags,
                   std::vector<GroundOverlay> overlays, bool complete);
    // Registers a terrain of the job, seen by `view`: marks what changed since its pages were composed.
    void add(const GroundSource& source, const GroundView& view);
    // Wants the pages the job's view needs and draws the new and changed ones (outside any pass).
    void compose(Gpu& gpu, const TextureAsset* white);
    // The job's page tables, appended to the light data texture (`texels`, `rows` of kLightTextureWidth), and each draw's
    // block rows set. Draws of a terrain without its coarsest page keep the layers.
    void append(std::vector<float>& texels, int& rows);
    bool job_empty() const { return job_.empty(); }
    gpu::View colour_atlas() const { return abView_; }
    gpu::View surface_atlas() const { return cView_; }
    GroundStats stats() const;
    void destroy();

private:
    struct Placed {
        std::uint64_t hash = 0;
        std::array<float, 4> rect{};  // uv on the terrain
        std::uint64_t seen = 0;       // the job that last had it
    };
    struct Record {
        std::uint32_t id = 0;
        VtGeometry geometry;
        float sizeX = 0.0f, sizeZ = 0.0f;
        bool linear = false;
        std::uint64_t heights = 0;  // TerrainHeights::id
        std::uint64_t heightsVersion = 0, splatVersion[2] = {0, 0}, splatSerial[2] = {0, 0}, pictures = 0;
        std::uint64_t used = 0;  // the serial of the last job that had it
        std::unordered_map<std::uint64_t, Placed> placed;
        std::vector<std::uint8_t> dirty;  // by page index
        int dirtyCount = 0;
        // This job's.
        GroundSource source;
        std::vector<std::size_t> overlays;  // indices into overlays_, in order
        std::uint64_t job = 0;
        long long base = -1;  // of its table in the job's light data texture
    };
    void place(Record& r);
    void mark(Record& r, const std::array<float, 4>& uv);
    void mark_all(Record& r);
    void want_pages();
    void draw_page(Gpu& gpu, const TextureAsset* white, Record& r, int level, int x, int y, int slot, bool surfacePass);
    void release(Record& r);

    VirtualCache cache_;
    int pool_ = -1;
    int side_ = 0;  // pages a side
    gpu::Image ab_{}, c_{};
    gpu::View abView_{}, cView_{}, abTarget_{}, cTarget_{};
    gpu::Shader shaders_[3]{};
    gpu::Pipeline layers_{}, mesh_[3]{}, decal_[3]{};  // mesh and decal: by section
    gpu::Device* device_ = nullptr;
    int state_ = 0;  // 0 untried, 1 ready, -1 refused

    std::map<std::tuple<const World*, std::uint64_t, std::uint64_t>, Record> records_;  // world, camera tags, entity
    std::vector<Record*> job_;
    std::vector<GroundOverlay> overlays_;
    const World* world_ = nullptr;
    std::uint64_t tags_ = 0;
    std::uint64_t serial_ = 0, jobs_ = 0;
    GroundView view_;                     // of the job
    int frameViews_ = 0, lastViews_ = 0;  // jobs with a ground in this frame and in the one before
    int composedFrame_ = 0;
    std::uint64_t composed_ = 0;
    bool complete_ = false;
};

// What a camera job hands to gather_ground.
struct GroundGather {
    GroundTextures* textures = nullptr;
    Gpu* gpu = nullptr;
    World* world = nullptr;
    Entity scopeRoot;
    std::function<bool(Entity)> drawn;  // Camera.showTags / hideTags (null = everything)
    std::uint64_t cameraTags = 0;       // 0 = the camera filters nothing; else a hash of its two lists
    Assets* assets = nullptr;
    GroundView view;
    bool linear = false;
    std::uint64_t serial = 0;
    bool complete = false;
};

// The ground textures of a job: takes the meshes and decals marked inGroundTexture that lie on a terrain with a ground
// texture out of what is drawn and composes them, with the terrain's layers, into the pages the view needs. The meshes are
// those of `meshes` before `meshCount` (the terrain's own nodes follow). `composed` gets the Entity::bits of the decals
// composed, sorted: the job does not project them. Returns false, having changed nothing, for a job with no such terrain
// or a GPU that cannot.
bool gather_ground(const GroundGather& in, std::deque<TerrainDraw>& terrains, std::vector<MeshItem>& meshes,
                   std::vector<char>& blended, std::size_t meshCount, std::vector<std::uint64_t>& composed);

}  // namespace fa::render
