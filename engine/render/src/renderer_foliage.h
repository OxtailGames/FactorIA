// The Foliage component drawn (M75.6, docs/BIG_WORLDS_TERRAIN.md "Foliage"): the instances file is read and sorted into chunks off the main
// thread (a job of the job system: the frame never waits for it), and per camera the chunks in view become MeshItems, one per instance, that
// the ordinary mesh pipeline batches into instanced draws per (mesh, LOD): the prepass, the shadow maps, the clustered lights and the fog
// treat them as they treat any MeshRenderer. What an instance needs on top of that is done on the CPU, so no program is added (nothing grows
// in the players, and every backend draws it): the wind of a mesh WITHOUT the wind channel is a shear of the instance's matrix, the distance
// fade is the dither of the LOD cross-fade in kFoliageFadeSteps steps, the thinning of `density` a stable rank per instance. A mesh WITH the
// wind channel (MeshAsset::hasWind, COLOR_1 of a `tree` model, M111.2b) is not sheared: its items carry the Foliage's wind fields in their
// MeshRenderer and the GPU moves the vertices (trunk, branches and leaves; mesh_common.glsl fa_wind_offset), in every pass alike.
// With Foliage::impostorDistance above 0 an instance beyond it is a camera-facing impostor card instead (M111): ImpostorRenderer::make_item
// turns its item into the card of the atlas next to the mesh (`<model>.impostor.json`), so the cards are the same batches and shader as
// a MeshRenderer's; a dither band of kFoliageImpostorBand of the distance crosses the mesh over to the card, and a card does not sway.
#pragma once

#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/jobs.h"
#include "fa/render/graphics_preset.h"
#include "foliage_chunks.h"
#include "mesh_batch.h"
#include "render_internal.h"
#include "renderer_impostor.h"
#include "terrain_lod.h"

namespace fa {
class World;
}

namespace fa::render {

class OcclusionBuffer;
class GpuScene;
struct GpuPlantView;

class FoliageRenderer {
public:
    FoliageRenderer() = default;
    FoliageRenderer(const FoliageRenderer&) = delete;
    FoliageRenderer& operator=(const FoliageRenderer&) = delete;
    ~FoliageRenderer() { destroy(); }

    // What gather() needs of one camera of one frame.
    struct View {
        World* world = nullptr;
        Entity scopeRoot;
        std::function<bool(Entity)> drawn;  // Camera.showTags / hideTags (null = every entity)
        Assets* assets = nullptr;
        Mat4 viewProj;
        bool z01 = false;
        Vec3 camera;
        float time = 0.0f;         // World::time(): the clock of the wind
        std::uint64_t serial = 0;  // Renderer::Impl::frameSerial
        const OcclusionBuffer* occlusion =
            nullptr;  // this camera's CPU depth buffer (null: no Occluder, nothing is tested)
        VegetationQuality vegetation = VegetationQuality::
            Full;  // the graphics preset: Off = nothing sways, Cheap = the trunk only (GPU), Full = all
        std::size_t maxItems = kFoliageMaxItems;  // the cap of items for this camera (tests lower it)
        float density = 1.0f;   // the graphics preset's factor on Foliage.density (QualityLimits.foliageDensity)
        float distance = 1.0f;  // ... and on lodDistance, fadeStart and fadeEnd (foliageDistance)
        // What Foliage.impostorDistance needs (M111): the atlases, the device the cards are made on, this camera's draws and the camera the
        // cards face. With `impostors` null no instance becomes a card.
        ImpostorRenderer* impostors = nullptr;
        gpu::Device* device = nullptr;
        ImpostorDraws* impostorDraws = nullptr;
        ImpostorCamera impostorCamera;
        // With render.gpuDriven: the GPU scene that keeps the instances as records (M129.4c1b), and what this camera draws of them (filled
        // here). A field the records cannot hold (cards, sheared wind, a mesh the scene does not take, over its limits) stays with the items.
        GpuScene* records = nullptr;
        GpuPlantView* plants = nullptr;
        // The terrains with relief of this camera: an instance standing on one moves with it (null = none).
        const std::vector<TerrainReliefGround>* reliefGrounds = nullptr;
    };
    struct Counts {
        int entities = 0;  // Foliage entities with instances ready to draw
        int culled = 0;    // instances left out by the frustum, the occlusion or the fade distance (after the density)
        int items = 0;     // MeshItems appended
        int records = 0;   // instances kept by the density of the fields the GPU scene draws
    };
    // Appends one MeshItem per instance that is drawn, or that casts a shadow into the view, to `out` (and a flag to `blended`, kept in step
    // with it: 1 = a mesh drawn with the blended ones). Starts and adopts the reads of the instances files. At most kFoliageMaxItems items, over
    // every Foliage entity together: the chunks nearest the camera come first, whichever entity they belong to.
    // The depth pyramid of occlusionMode Hi-Z does not cull foliage (the items are made after its pass): with it a chunk is tested against
    // the frustum only; the Occluders of the CPU mode do cull it.
    Counts gather(const View& view, std::vector<MeshItem>& out, std::vector<char>& blended);

    // Forgets every entry (the context is going away or the world was replaced); a read still running is abandoned.
    void destroy();
    // A file is being read or decoded now (a capture waits for it, wait_loaded()).
    bool loading() const;
    // Waits for the reads in flight; the next gather() adopts them. For tests and captures: a frame never calls it.
    void wait_loaded();
    std::size_t size() const { return entries_.size(); }
    // Files read since the renderer was made (a test looks at it: an unchanged file is read once).
    std::uint64_t loads() const { return loads_; }
    // Bytes the chunked instances take on the CPU.
    std::size_t bytes() const;

private:
    struct Load;  // what a read job fills
    struct Entry {
        std::string file;           // Foliage.instances as the data below was read from it (normalized)
        std::size_t meshCount = 0;  // Foliage.meshes.size() of that read
        std::shared_ptr<const FoliageChunks> data;
        std::vector<std::uint32_t> kept;  // per chunk: the instances the density keeps
        float keptDensity = -1.0f;
        // A read in flight, and what it is for.
        std::shared_ptr<Load> load;
        jobs::Handle handle;
        std::string loadFile;
        std::size_t loadMeshes = 0;
        // The file's size and time when the data was read (-1: it was missing), to find a rewrite; checked every few frames.
        std::int64_t fileTime = -1, fileSize = -1;
        std::uint64_t checkedAt = 0, reloadSeen = 0, seen = 0;
        bool failed = false;      // the last read failed: not tried again until the file changes
        std::string warned;       // the last problem of the file said (said once)
        std::string problemSaid;  // the last problem of the component's own fields said (said once)
        // The meshes: what Foliage.meshes names, one MeshRenderer each (the items point at them), and the next LOD of each (a model's
        // "<name>.lod1.glb" when that file exists, else empty).
        std::vector<std::string> names, lodNames,
            impostorNames;  // impostorNames: foliage_impostor_name when that file exists
        std::vector<MeshRenderer> mrs;
        std::uint64_t lodCheck = ~std::uint64_t(0);  // Assets::reload_generation() the lodNames were checked at
        std::uint64_t impostorCheckedAt = 0;  // the frame (view.serial) the missing impostor files were last looked for
        // The wind mask (Foliage.windMask, M111.2c): the picture as read (once per load or rewrite, never per frame) and the wind of every
        // instance of `data` read from it (255 = full), one byte each, in the order of data->items; empty = no mask, full wind everywhere.
        std::string maskFile, maskWarned;
        std::int64_t maskTime = -1, maskSize = -1;
        std::uint64_t maskChecked = 0, maskGen = 0, dataGen = 0, factorMaskGen = ~std::uint64_t(0),
                      factorDataGen = ~std::uint64_t(0);
        int maskW = 0, maskH = 0;
        std::vector<std::uint8_t> maskPixels, windFactor;
    };
    void update_mask(Entry& en, const std::string& entityId, const std::string& path, std::uint64_t serial);
    void start_load(Entry& en, const std::string& file, std::size_t meshes);
    void adopt(Entry& en, const std::string& entityId);

    // By (the world, Entity::bits()): two worlds drawn in turn (the game and a capture of another one) keep their own entries.
    // An entry nobody asked for in the last few frames is forgotten.
    std::map<std::pair<const void*, std::uint64_t>, std::unique_ptr<Entry>> entries_;
    std::uint64_t pruned_ = ~std::uint64_t(0);
    std::uint64_t loads_ = 0;
    std::uint64_t dataSerial_ =
        0;  // of the data and the masks of the entries: never the same for two, so the records can tell
    std::vector<std::vector<MeshItem>>
        buckets_;  // gather(): the items of one Foliage by (mesh, level), appended in this order
    bool capWarned_ = false;
};

// How far past Foliage.impostorDistance the cross-fade between an instance's mesh and its card lasts: this share of the distance, at least 1 m.
inline constexpr float kFoliageImpostorBand = 0.1f;

// "<dir>/<name>.lod1.<ext>" for a model path "<dir>/<name>.<ext>" (.glb, .gltf; the extension in any case, the result in lower case: the
// file model.generate_lods writes); "" for a primitive or any other name.
std::string foliage_lod_name(const std::string& mesh);

}  // namespace fa::render
