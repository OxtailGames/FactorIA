// CPU side of the 3D pass, free of any GPU call so tests can look at it: frustum culling, instancing batches and the
// choice of the lights that fit the shader.
#pragma once

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <string_view>
#include <unordered_map>
#include <utility>
#include <vector>

#include "probe_select.h"
#include "render_internal.h"

namespace fa::render {

struct GpuSkinDraw;
struct TerrainDraw;
struct ImpostorDraw;
struct WaterDraw;

// The sort key of every node of a Terrain (renderer_terrain.cpp): after any key a scene's items get, so they follow the scene's own
// batches and, the sort being stable, stay in the order they were gathered (one terrain after the other). Without it one terrain made
// the whole frame's items "unkeyed" and sorted with the slow comparator.
inline constexpr std::uint64_t kTerrainSortKey = ~std::uint64_t(0);
// The sort key of every instance of a Foliage (renderer_foliage.cpp), just before the terrain's for the same reason: the renderer hands
// them over grouped by mesh, so the stable sort by (key, lod fade) leaves each mesh and fade step together as one draw.
inline constexpr std::uint64_t kFoliageSortKey = ~std::uint64_t(0) - 1;

// ---- Skin palettes (M115.1) ----
// The palette of glTF skin `skin` of an animator (a part is drawn with its own skin's); skin 0 when it has none for it.
inline const std::vector<Mat4>& palette_of(const Animator& a, int skin) {
    return skin > 0 && std::size_t(skin) < a.skinPalettes.size() ? a.skinPalettes[std::size_t(skin)] : a.palette;
}
// The index of the palette `palette_of` answers for skin `skin` of `a` (skin 0 when the animator has no such skin).
inline int skin_slot(const Animator& a, int skin) {
    return skin > 0 && std::size_t(skin) < a.skinPalettes.size() ? skin : 0;
}
// The palettes of an animator are placed one after the other in the palette image, each 3 texels per joint (a joint is the three rows of its 3x4
// matrix; at least one joint, at most kMaxSkinJoints): a 2-joint skin takes 6 texels, not the 3 * kMaxSkinJoints of the largest one.
inline int skin_palette_texels(std::size_t paletteSize) {
    return 3 * int(std::clamp<std::size_t>(paletteSize, 1, std::size_t(kMaxSkinJoints)));
}
// One palette as a palette image holds it (skin_palette_texels(palette.size()) RGBA32F texels from `out`: 3 per joint,
// at most kMaxSkinJoints joints, an empty palette is one identity joint): joint j is texels 3j .. 3j+2, texel r of its
// 3x4 matrix holds m.at(c, r) in component c.
inline void pack_palette_texels(const std::vector<Mat4>& palette, float* out) {
    for (int j = 0, joints = skin_palette_texels(palette.size()) / 3; j < joints; ++j) {
        const Mat4 m = std::size_t(j) < palette.size() ? palette[std::size_t(j)] : Mat4::identity();
        for (int r = 0; r < 3; ++r)
            for (int c = 0; c < 4; ++c) *out++ = m.at(c, r);
    }
}
// The texels from the first palette of the animator (skin 0's) to the one of `skin`: what fa_skin_info.x of a draw holds.
inline int skin_texel_offset(const Animator& a, int skin) {
    int offset = 0;
    for (int s = 0, end = skin_slot(a, skin); s < end; ++s) offset += skin_palette_texels(palette_of(a, s).size());
    return offset;
}
// All the palettes of the animator together (its skins: at least one).
inline int animator_palette_texels(const Animator& a) {
    int total = 0;
    for (int s = 0, n = int(std::max<std::size_t>(1, a.skinPalettes.size())); s < n; ++s)
        total += skin_palette_texels(palette_of(a, s).size());
    return total;
}
// What the skinned items of one batch must agree on besides their mesh and material: the skins' offsets in the palette (the draw's uniform has
// ONE fa_skin_info.x for all of them). 0 = not skinned; 1 = one palette (every offset 0, whatever its joint count); else a hash of the palette
// sizes (the offsets). Two entities of one mesh share a batch when their keys are equal; with different layouts they get separate batches.
inline std::uint64_t skin_layout_key(const Animator* a) {
    if (!a) return 0;
    if (a->skinPalettes.size() <= 1) return 1;
    std::uint64_t h = 0xcbf29ce484222325ull;
    for (std::size_t s = 0; s + 1 < a->skinPalettes.size(); ++s)  // the last palette's size changes no offset
        h = (h ^ std::uint64_t(skin_palette_texels(palette_of(*a, int(s)).size()))) * 0x100000001b3ull;
    return h | 2;  // never 0 or 1
}

// The skin layout key of an item: the cached one, or computed from its Animator.
inline std::uint64_t layout_of(const std::uint64_t cached, const Animator* a) {
    return cached ? cached : skin_layout_key(a);
}

// Whether `m` mirrors: its 3x3 has a negative determinant (an odd number of negative scales, its own or a parent's). What it
// places has its triangles wound the other way round on screen.
inline bool mirrors(const Mat4& m) {
    const Vec3 x{m.at(0, 0), m.at(0, 1), m.at(0, 2)}, y{m.at(1, 0), m.at(1, 1), m.at(1, 2)},
        z{m.at(2, 0), m.at(2, 1), m.at(2, 2)};
    return dot(cross(x, y), z) < 0.0f;
}

// One MeshRenderer entity, gathered for this frame.
struct MeshItem {
    MeshAsset* mesh = nullptr;
    Mat4 model;
    const MeshRenderer* mr = nullptr;
    Entity entity;                      // the MeshRenderer's entity
    TextureAsset* tex = nullptr;        // MeshRenderer.texture (null = the glTF material's, or white)
    TextureAsset* normalTex = nullptr;  // MeshRenderer.normalMap (null = the glTF material's, or none)
    float dist = 0;                     // distance to the camera (blended meshes are drawn far to near)
    MaterialAsset* material =
        nullptr;  // MeshRenderer.material (null = none); a failed one is drawn with the error material
    std::size_t paramsHash =
        0;  // hash of MeshRenderer.materialParams (0 = no overrides): different overrides never share a draw
    std::size_t colorsHash = 0;  // hash of MeshRenderer.materialColors (0 = none): different colours never share a draw
    Color flash{0, 0, 0, 0};     // feel.h flash: rgb = the colour, a = how much of it replaces the shading (0 = none)
    // The colour the instance's base colour is multiplied by (rgb; the alpha is not read): a value per INSTANCE, written into the 4th row of
    // the instance matrix (render_internal.h, set_instance_extra), so it is NOT part of the batch key: items that differ only in it share a
    // draw. White (the default) changes nothing. Eight bits per channel.
    Color tint{1, 1, 1, 1};
    // The share 0..1 of the wind that blows at the instance (M111.2c, Foliage.windMask): per INSTANCE like the tint, packed with the wind values
    // into the 4th row (pack_instance_wind), so it is not part of the batch key either. 1 = the full wind.
    float windScale = 1.0f;
    // Set when the mesh is drawn skinned by this Animator's palette. Entities that differ only in their Animator share a batch (M115.1:
    // the instance matrix carries each one's palette; see skin_layout_key for what must agree), except a skinned item that blends morph
    // targets or has a lightmap, or draws from a material's buffers: those stay alone.
    const Animator* anim = nullptr;
    // A crowd agent that plays a frame of a baked clip (baked_animation.h, M115.2): `anim` is the shared proxy that holds the palette of that
    // frame and `prevAnim` the one of the frame before (the motion vectors read it; both are null Entity items, so no history is kept for them).
    // Never in the ray tracing scene.
    bool baked = false;
    const Animator* prevAnim = nullptr;
    // A crowd agent (renderer_crowd.h): counted in RenderStats::crowdDrawCalls. An item with `hasPrevModel` was at `prevModel` one simulation step
    // before (CrowdInstance::prevPosition), which the motion vectors read instead of the renderer's history (agents have no entity).
    bool crowd = false;
    bool hasPrevModel = false;
    Mat4 prevModel;
    std::uint64_t skinLayout =
        0;  // skin_layout_key(anim) when set by the gatherer (0 = not computed: layout_of computes it)
    const MorphWeights* morphW = nullptr;  // the entity's MorphWeights (null = none: the mesh's default weights)
    bool morph = false;          // a part blends a morph target (M108.1, mesh_cull_bounds): never batched with another
    bool geoCache = false;       // a slot of a GeometryCache (geo_cache_draw.h): not in the ray tracing scene
    GeoAnim* geoAnim = nullptr;  // ... one that plays from the GPU: its frames are picked per instance
    // The records of a skinned or morphed variant of the GPU scene (M129.4c2): each instance row carries where its
    // palettes and morph headers are in the records' own images, which every pass binds for this item.
    const GpuSkinDraw* gpuSkin = nullptr;
    Vec3 bmin{0, 0, 0}, bmax{0, 0, 0};  // model-space bounds used for culling (the mesh's, or the skinned ones)
    bool visible = true;                // inside the camera frustum: drawn in the main pass
    bool casts = false;                 // inside a shadow map's frustum and castShadows: drawn in the shadow pass
    std::uint64_t castMask =
        1;  // with `casts`: bit v = drawn into shadow view v (a cascade of the sun, a face of a local light)
    std::uint64_t sortKey = 0;  // SortKeyTable: the order of the material fields as one integer (valid when `keyed`)
    bool keyed = false;         // sortKey is set; an unkeyed item is ordered by the comparator (build_batches)
    bool noCull = false;        // never frustum-culled: a mesh material with buffers and no MeshRenderer.instanceBounds
    // The LOD cross-fade of the item (M75.1, lod_fade_amount): 0 = none, +a = a level fading in, -a = a level fading out; the shader
    // dithers with it (mesh_common.glsl fa_lod_dither). Items with different values never share a draw; the shadow pass ignores it.
    float lodFade = 0.0f;
    bool lodChild =
        false;          // one of the children a LodGroup picks among: which one is drawn differs from camera to camera
    bool hlod = false;  // the HLOD proxy mesh of a LodGroup (M75 P1d; RenderStats::hlodProxies counts the ones drawn)
    bool canvas = false;  // the rectangle of a WorldCanvas: front faces only, its image sampled clamped
    // Lit by a baked lightmap (M73.4a): drawn with `lm.mesh->parts` and the page rectangle of its entity, so never batched with another.
    LightmapUse lm;
    // Baked light probes (M73.4d): the SH the item receives instead of the sky ambient (null = none; points into the RenderScene)
    // and its quantised key (probe_light_key, 0 = none). Items with different keys never share a draw.
    const ProbeLight* probe = nullptr;
    std::uint64_t probeKey = 0;  // also folds in `refl`: items that reflect other probes never share a draw either
    // The reflection probes the item reflects (M73-P3c, probe_select.h): up to two, with their shares of the light; none = the sky.
    ProbePick refl;
    bool noVolumeLight = false;  // SceneMesh::noVolumeLight; items that differ in it differ in probeKey
    // A node of a Terrain (renderer_terrain.h): the draw it belongs to (its material block and textures) and the eight floats of
    // instance data the terrain program reads (first column, first row, step, level, morph start and end).
    const TerrainDraw* terrain = nullptr;
    // MeshRenderer.groundBlend (M128.3): the ground-textured terrain under the mesh and its entity bits (0 = none), which
    // tell it apart in the batch keys.
    const TerrainDraw* groundUnder = nullptr;
    std::uint64_t groundKey = 0;
    // A card of an impostor (renderer_impostor.h, M75-P1c): the draw it belongs to (its material block and textures). `terrainNode` holds ITS twelve
    // floats of instance data then: the centre of the atlas in the world, the radius of its square, the rotation world -> model (x, y, z, w) and
    // (M115.2) the moments of an animated atlas: the sheet, the next sheet, how much of the next, the tint of a crowd's agent (kInstTintWhite minus pack_instance_tint; 0 = white). A terrain node and a shells layer fill the
    // first eight / the first of them; the rest stays 0.
    const ImpostorDraw* impostor = nullptr;
    std::array<float, 12> terrainNode{};
    // A chunk, a ribbon or a model of a Water (renderer_water.h): the draw it belongs to (its material block). Always a blended item.
    const WaterDraw* water = nullptr;
    // An instance of a Foliage (renderer_foliage.h): its `lodFade` is the distance fade (a share of the screen pattern that stays, not a
    // cross-fade), so the pass counts it as foliage, not as a LOD cross-fade, and it never shares a batch with a mesh that is not one.
    bool foliage = false;
    // A layer of a Shells (renderer_shells.h): a copy of the entity's item drawn with the shells program; `terrainNode[0]` is its instance
    // data (the layer's share of the height). Not a mesh of the scene (renderStats.meshes does not count it); never in the G-buffer or the ray
    // tracing scene.
    bool shell = false;
    // mirrors(model), set by build_batches. A batch holds one sign, so its draw can take the pipeline of the other winding.
    bool mirrored = false;
    // M76: where the previous model matrix of this item is, in the rows fill_prev_models made (DrawContext::prevRows), for a camera that
    // asks for the velocity image; build_batches copies that row next to the item's instance.
    std::uint32_t prevIdx = 0;
    // Virtual shadow maps (renderer_vsm.cpp): its box on the light's plane in the job's list, -1 = it casts nothing there.
    int vsmBox = -1;
    // M125: the mesh's parts (bit p: part p) whose shadow the rays make this frame with the colour of what they let through
    // (RtScene::mark_glass): the shadow pass leaves them out of the maps of the lights whose colour is traced.
    std::uint64_t rtGlass = 0;
};

// A record of the GPU scene for the structures rays walk, which hold the whole scene whoever draws it.
struct GpuRayRecord {
    const Mat4* model = nullptr;
    const MeshRenderer* mr = nullptr;  // the entity's own (its tint)
    Entity entity;
    std::uint32_t group = 0;  // of GpuRayScene::groups
};

// The records of the GPU scene and what each of their groups shares (GpuScene::ray_records, which keeps them from frame
// to frame: read them in the frame that asked). A group is a variant at a level, kRayLevels for each variant: its level 0
// is filled for every variant that has a record. The place and the entity of a group's item are not set.
struct GpuRayScene {
    static constexpr std::uint32_t kRayLevels = 4;
    std::vector<MeshItem> groups;
    std::vector<GpuRayRecord> records;
    std::vector<std::uint32_t> used;  // the groups the records name, ascending
    // Another value whenever anything the records say changed (a place, a tint, a level, which there are): a consumer that
    // saw this one has no record to read again.
    std::uint64_t version = 0;
};

// Whether the triangles of `item` wind the other way round on a camera with this view: one of the two mirrors, not both. The card of
// an impostor is built on the axes of the camera, so it always winds as a plain mesh.
inline bool winds_backwards(const MeshItem& item, const Mat4& view) {
    return !item.impostor && item.mirrored != mirrors(view);
}

// The glTF base color factor of a part, or the MeshRenderer.materialColors entry for its material name.
// `authored` is set when the colour comes from materialColors (picked by eye, sRGB) rather than from the model (glTF: linear).
// The draw (fill_fs) and the ray tracing scene (rt_scene.cpp) both ask it.
inline Color part_base_color(const MeshRenderer& mr, const SubMesh& part, bool* authored = nullptr) {
    if (authored) *authored = false;
    if (!part.materialName.empty() && mr.materialColors.is_object()) {
        auto it = mr.materialColors.find(part.materialName);
        if (it != mr.materialColors.end() && it->is_array() && it->size() >= 3 && it->size() <= 4) {
            float v[4] = {1, 1, 1, 1};
            for (std::size_t i = 0; i < it->size(); ++i) {
                if (!(*it)[i].is_number()) return part.baseColor;  // validate reports it; the part keeps its own colour
                v[i] = (*it)[i].get<float>();
            }
            if (authored) *authored = true;
            return Color{v[0], v[1], v[2], v[3]};
        }
    }
    return part.baseColor;
}

// The path of the material a part is drawn with: MeshRenderer.materials by the part's material name, else MeshRenderer.material.
inline const std::string& part_material_path(const MeshRenderer& mr, const SubMesh& part) {
    if (!part.materialName.empty() && mr.materials.is_object()) {
        const auto it = mr.materials.find(part.materialName);
        if (it != mr.materials.end() && it->is_string()) return it->get_ref<const std::string&>();
    }
    return mr.material;
}

// What the decal pass of the shader needs to know of a mesh (MeshRenderer.receiveDecals / decalLayer): 0 = it receives none, else
// 1 + the layer (0..15). Part of every batch key: two meshes with different values never share a draw.
inline int decal_recv(const MeshRenderer& mr) {
    return mr.receiveDecals ? std::clamp<int>(mr.decalLayer, 0, 15) + 1 : 0;
}

// MeshRenderer.weatherResponse as the shader gets it: finite and within 0..1 (a NaN or negative value counts as 0, no weather look). Part of
// every batch key: two meshes with different values never share a draw (the draw's fa_weather holds the wetness and the snow times it).
inline float weather_response_of(const MeshRenderer& mr) {
    return std::isfinite(mr.weatherResponse) ? std::clamp(mr.weatherResponse, 0.0f, 1.0f) : 0.0f;
}

// The light channels of a mesh (MeshRenderer.lightChannels) and of a light (Light.lightChannels): 8 bits, -1 = every channel.
// Part of every batch key of the views: a draw has one mask (fill_fs).
inline int light_channels_of(const MeshRenderer& mr) { return int(mr.lightChannels & 255); }

// Whether the lit pass's light loop does this light where the many lights' reservoirs do the others (M125.3b): they know
// neither the lightmaps, nor the picture of a light function, nor a light that channel 0 does not have.
inline bool light_in_loop(const Light& l) {
    return l.mode == LightMode::Baked || !l.function.empty() || !(l.lightChannels & 1);
}

// What the subsurface pass of the shader reads of a mesh (MeshRenderer.subsurface*, M73.5): strength, radius in metres and the three channel
// spreads, each finite and clamped; all zero when the strength is 0 (the radius and the colour of a mesh that does not scatter are not part
// of a batch's key: two such meshes still share a draw). Part of every batch key: two meshes with different values never share a draw.
inline std::array<float, 5> subsurface_of(const MeshRenderer& mr) {
    auto fin = [](float v, float lo, float hi) { return std::isfinite(v) ? std::clamp(v, lo, hi) : lo; };
    const float k = fin(mr.subsurface, 0.0f, 1.0f);
    if (!(k > 0.0f)) return {0.0f, 0.0f, 0.0f, 0.0f, 0.0f};
    return {k, fin(mr.subsurfaceRadius, 0.0f, 0.5f), fin(mr.subsurfaceColor.r, 0.0f, 1.0f),
            fin(mr.subsurfaceColor.g, 0.0f, 1.0f), fin(mr.subsurfaceColor.b, 0.0f, 1.0f)};
}

// Does a mesh scatter light (MeshRenderer.subsurface above 0)? Only an OPAQUE mesh drawn by the engine's own program does: a material brings its
// own lighting, an unlit mesh has no diffuse light, and the sss variant of the shader (mesh_common.glsl, fs_sss) is of the engine's template.
// The renderer (sss_scatters) and the material cost report (material_cost.cpp) both ask this; the caller says whether the mesh is blended.
inline bool mesh_scatters(const MeshRenderer& mr, const MaterialAsset* material, bool blended) {
    return !blended && !material && !mr.unlit && subsurface_of(mr)[0] > 0.0f;
}

// What the sort of the opaque meshes reads of an item (a MeshItem, or a SceneMesh before a camera makes its item).
struct SortFields {
    const MeshAsset* mesh = nullptr;
    const TextureAsset* tex = nullptr;
    const TextureAsset* normalTex = nullptr;
    const MeshRenderer* mr = nullptr;
    Entity entity;
    const Animator* anim = nullptr;
    const MaterialAsset* material = nullptr;
    std::size_t paramsHash = 0, colorsHash = 0;
    Color flash{0, 0, 0, 0};
    bool lightmapped = false;  // a batch of its own (alone_in_batch): its entity is part of what the batches differ by
    std::uint64_t probeKey = 0;    // probe_light_key: items with other light probe SH are other batches
    bool morph = false;            // blends morph targets (M108.1): the morph header is per draw, so a batch of its own
    std::uint64_t skinLayout = 0;  // skin_layout_key(anim) when the gatherer cached it (0 = compute it: layout_of)
};
// An item that is alone in its batch, whatever it shares with others: a lightmapped one (its page rectangle is per draw), one that blends morph
// targets (its header is per draw), and a skinned one drawn from a material's buffers (its instances carry no palette base: the draw reads
// fa_skin_info.w, one value per draw). Every other skinned item shares: the palette bases are per instance (M115.1).
inline bool alone_in_batch(const SortFields& f) {
    return f.lightmapped || f.morph || (f.anim && f.material && !f.material->buffers.empty());
}
inline SortFields fields_of(const MeshItem& m) {
    return {m.mesh,       m.tex,   m.normalTex,          m.mr,       m.entity, m.anim,      m.material, m.paramsHash,
            m.colorsHash, m.flash, m.lm.mesh != nullptr, m.probeKey, m.morph,  m.skinLayout};
}

// The 64-bit sort key: four fields, most significant first, each the RANK of the value among those of the frame (never
// an address or an id that changes from one run to the next): the mesh by name, the colour texture, the normal map by
// name (one name table for both), and "rest" = every other value the batches differ by (MeshRenderer colours and
// factors and layers, skinning entity, material by name, override hashes, flash), by the tuple the old comparator used. The ranks
// keep the order of the values, so sorting the keys (stable) gives the order the comparator gave, and two items have
// equal keys exactly when they compare equal.
constexpr unsigned kSortMeshBits = 12, kSortTexBits = 11, kSortNormalBits = 11, kSortRestBits = 30;
static_assert(kSortMeshBits + kSortTexBits + kSortNormalBits + kSortRestBits == 64, "the sort key is 64 bits");
// Packs the four ranks; false (key untouched) when a rank does not fit its bits.
bool pack_sort_key(std::uint64_t mesh, std::uint64_t tex, std::uint64_t normal, std::uint64_t rest, std::uint64_t& key);

// Lets go of the memory of a work buffer that a huge frame left behind: when its capacity is far above what this frame
// needed (`used` elements), the buffer is freed; a buffer that stays near its use keeps its capacity between frames.
template <class V>
void release_peak(V& v, std::size_t used) {
    if (v.capacity() > 4 * used + 4096) V().swap(v);
}

// The ranks of one frame's items. Rebuilt from nothing by every build() (so its content never grows across frames; the
// work buffers keep their capacity from one frame to the next instead of allocating every frame, and let it go when
// it is more than four times what a frame used plus 4096 entries: release_peak); names are views into the assets and
// components the items point to, valid while those items are.
//
// Limits (distinct NAMES among the items of ONE frame): meshes 4096 (kSortMeshBits); textures 2048 (kSortTexBits): the
// normal map ranks come from the same table of texture names, so colour and normal maps share the 2048, and the empty name
// of "no texture" counts as one; the lod levels a camera may swap in (`extraMeshNames`) count as meshes; "rest" values 2^30.
// Past a limit build() returns false (overflow() says which) and the caller sorts with the comparator.
class SortKeyTable {
public:
    // Ranks `items` and writes their keys (keys[i] for items[i]). `extraMeshNames` are meshes a camera may swap in later
    // (lods). Returns false, leaving valid() false, when a field needs more ranks than its bits hold: the caller then
    // leaves its items unkeyed and the comparator orders them.
    bool build(const std::vector<SortFields>& items, const std::vector<std::string_view>& extraMeshNames,
               std::vector<std::uint64_t>& keys);
    bool valid() const { return valid_; }
    // Which limit made the last build() return false: "meshes", "textures", "values" or "items"; nullptr when it fitted.
    const char* overflow() const { return overflow_; }
    // Empties the table (valid() false), keeping the capacity of the work buffers.
    void clear();
    // The key of an item whose mesh or textures a camera changed; false when a value is not in the table.
    bool key_of(const SortFields& f, std::uint64_t& key) const;

private:
    // Every value of an item that is not a name above, in the order of the old comparator (floats through order_float).
    struct Rest {
        // colour rgba, metallic, roughness, emissive rgb, emissiveStrength, then the material layers (M73.6a): clearcoat,
        // clearcoatRoughness, sheenColor rgb, sheenRoughness, anisotropy, anisotropyRotation, specular, ior, then the
        // transmission and the volume (M73.6b): transmission, thickness, attenuationColor rgb, attenuationDistance, then the
        // subsurface (M73.5, subsurface_of: strength, radius, colour rgb), then the hair (M82): hair, hairShift, hairSecondaryShift,
        // hairSecondaryColor rgb, hairWrap, hairFlowMap (0 or 1), then weather_response_of, then the leaf light (M111.2): leafTransmission,
        // leafTransmissionColor rgb, leafBacklightFalloff
        std::array<float, 46> shading;
        bool unlit = false, receiveShadows = true;
        int decalRecv = 1;              // decal_recv()
        int lightChannels = 1;          // light_channels_of()
        std::array<float, 3> uvNormal;  // uvScale x, y, normalScale
        std::uint64_t skinEntity = 0;   // Entity::bits() of an item that is alone in its batch (alone_in_batch), else 0
        std::uint64_t skinLayout = 0;   // skin_layout_key of the item's Animator (0 = not skinned)
        std::uint64_t probeKey = 0;     // SortFields::probeKey
        std::string_view material;      // by name
        std::size_t paramsHash = 0, colorsHash = 0;
        std::array<float, 4> flash;
        std::uint64_t hash = 0;  // equal for equal Rests
    };
    static Rest rest_of(const SortFields& f);
    static bool rest_less(const Rest& a, const Rest& b);
    std::vector<std::string_view> meshNames_, texNames_;  // sorted, distinct
    std::vector<Rest> rests_;                             // sorted, distinct
    // Asset pointer -> rank of its name, for the items of the last build (key_of looks a camera's asset up by pointer first).
    std::unordered_map<const void*, std::uint32_t> meshRank_, texRank_;
    // Work buffers of build(), kept between frames.
    std::vector<Rest> all_;
    std::vector<std::pair<std::uint64_t, std::uint32_t>> byHash_;
    std::vector<std::uint32_t> distinctRep_, distinctOf_, perm_, rankOf_;
    std::vector<std::uint32_t> itemMesh_, itemTex_,
        itemNormal_;  // per item: index of its asset among the distinct ones
    std::vector<std::pair<const void*, std::string_view>> meshAssets_,
        texAssets_;  // the distinct assets, in first-seen order
    std::vector<std::uint32_t> meshAssetRank_, texAssetRank_;
    const char* overflow_ = nullptr;
    bool valid_ = false;
};

// True unless every corner of the box (bmin..bmax in model space, moved by `model`) lies outside the same plane of the
// clip volume of `viewProj`. Conservative: a box near a frustum corner may pass. `zeroToOne` = D3D/Metal depth range.
bool box_in_frustum(const Mat4& viewProj, bool zeroToOne, Vec3 bmin, Vec3 bmax, const Mat4& model);

// Culling bounds of a skinned mesh: the box of its bind pose carried by every joint of the palette, all joined. A
// vertex is a convex blend of joint transforms of a bind-pose point, so it stays inside this box whatever the pose
// (a little generous when joints move far from the vertices they own, never too small).
void skinned_bounds(const std::vector<Mat4>& palette, Vec3 bmin, Vec3 bmax, Vec3& outMin, Vec3& outMax);

// A run of items drawn with one instanced draw per mesh part. The model matrices of the visible items sit at
// mainMats[mainFirst .. +mainCount).
// The most shadow views of a frame: the cascades of the sun, then the tile of each shadowed spot light and the six faces of each
// shadowed point light (shadow_cascades.h, local_shadows.h). A view is one tile of the shadow atlas drawn with one matrix.
constexpr int kMaxShadowViews = 64;

// The casters of one shadow view inside a batch: shadowMats[first .. +count), and the per-instance params of the same run at
// shadowData[extra ..) (a material with "instanced" params).
struct ShadowRun {
    std::uint32_t view = 0, first = 0, count = 0, extra = 0;
    // The last `glass` casters of the run are items with MeshItem::rtGlass; `glassParts` is what all of them have set.
    std::uint32_t glass = 0;
    std::uint64_t glassParts = 0;
};

// Whether the wind moves `mi` (fa_wind_offset, mesh_common.glsl): by its own sway, or with the scene's wind where there is one (`calm` =
// there is none, WindField::calm).
bool wind_moves(const MeshItem& mi, bool calm);

struct MeshBatch {
    std::size_t rep = 0;  // index in `items` of the first item (stands for the material of the whole batch)
    std::uint32_t mainFirst = 0, mainCount = 0;
    // The shadow runs of the batch, one per view that holds a caster of it, in ascending view order: runs[runFirst .. +runCount) of the
    // vector build_batches filled (the one the caller passed).
    // Neighbouring batches that differ only in their probe SH (MeshItem::probeKey) share one set of runs, held by the first of
    // them (the others have runCount 0): the shadow pass never reads the SH. shadowEnd = the end (in `items`) of the casters
    // of those runs.
    std::uint32_t runFirst = 0, runCount = 0, shadowEnd = 0;
    // The per-instance params of a material with "instanced" params (pack_instance_params): instanceVec4 vec4 for each
    // instance, at mainData[mainExtra ..) (floats) for the visible items; the casters' are ShadowRun::extra. instanceVec4 is 0
    // for a batch without them.
    std::uint32_t instanceVec4 = 0, mainExtra = 0;
    // 1 + the bucket of renderer_gpu_scene.h whose instances the GPU culls and draws (indirect); 0: the CPU's instances.
    std::uint32_t gpu = 0;
    // The wind can move something of the batch, casters included: a plant with the channel that sways by itself (windStrength), or follows
    // the scene's wind while there is one. Set with the instance rows (write_instance_rows) and, for a batch of the GPU scene's records, where
    // it is made (GpuScene::append); false = the alphaMode "clip" parts keep the programs without wind (Renderer::Impl::part_wind).
    bool sways = false;
};

// The first three rows of a model matrix: what the prepass reads as the previous model of an instance (kPrevModelBuffer).
PrevModelRows prev_model_rows(const Mat4& m);

// The camera opaque batches are ordered near to far for (build_batches).
struct NearFirst {
    Vec3 eye;
    Vec3 ahead;  // the way it looks
};

// Groups `items` (sorted in place by material when `sortByMaterial`, otherwise kept in order and only neighbours merge:
// blended meshes stay far-to-near).
// The casters (`casts`, one run per bit of castMask) go to shadowMats and, as ShadowRun entries in `runs` (null = not kept), per batch.
// `prevMats` (null = not kept): the previous model of every visible item, `(*prevRows)[item.prevIdx]`, at the same index as its entry of mainMats
// minus what the earlier calls put there: the caller passes it for the first call only, with `prevRows` (not null then).
// `nearFirst` (null = not reordered) orders what is drawn roughly near to far, by 16 bins of view depth: the instances of
// a batch, then the batches by their nearest one. It never splits a batch or parts batches that share their caster runs.
void build_batches(std::vector<MeshItem>& items, bool sortByMaterial, std::vector<MeshBatch>& batches,
                   std::vector<Mat4>& mainMats, std::vector<Mat4>& shadowMats, std::vector<ShadowRun>* runs = nullptr,
                   std::vector<PrevModelRows>* prevMats = nullptr, const std::vector<PrevModelRows>* prevRows = nullptr,
                   const NearFirst* nearFirst = nullptr);

// The packed per-instance params (pack_instance_params) of each entity, kept between frames: 10 000 instances of one
// material must not run the param lookup 10 000 times per frame and camera. An entry is valid while the material is the
// same build (pointer and generation) and MeshRenderer.materialParams equals the copy it was packed from (a JSON
// comparison, like MaterialHashCache: nothing counts the writes of a component). Entities without overrides share one
// block per material. One thread at a time (pack_instance_extras runs on the thread that plans the draw).
class InstanceParamCache {
public:
    // Starts the frame `serial` (Renderer::Impl::frameSerial); calling it again for the same serial is a no-op. Entries
    // nobody asked for in the previous frame are dropped.
    void begin_frame(std::uint64_t serial);
    // The `m.instanceVec4 * 4` floats of `mr` for the material `m` (equal to what pack_instance_params writes); the
    // pointer is valid until the next begin_frame or clear.
    const float* get(Entity entity, const MeshRenderer& mr, MaterialAsset& m);
    void clear();
    std::size_t size() const { return entries_.size(); }
    // Packs done (not served from the cache) since the cache was made; a test looks at it.
    std::uint64_t packed() const { return packed_; }

private:
    struct Entry {
        Json overrides;  // the materialParams the floats were packed from
        const MaterialAsset* material = nullptr;
        int generation = -1;
        std::vector<float> floats;
        std::uint64_t seen = 0;
    };
    struct Default {
        int generation = -1;
        std::vector<float> floats;
    };
    std::unordered_map<std::uint64_t, Entry> entries_;  // by Entity::bits()
    std::unordered_map<const MaterialAsset*, Default> defaults_;
    std::uint64_t serial_ = ~std::uint64_t(0);
    std::size_t touched_ = 0;  // distinct entries asked for in this frame
    std::uint64_t packed_ = 0;
};

// Packs the per-instance params of every batch whose material has instanced ones (MaterialAsset::instanceVec4, built):
// appends to `mainData` and `shadowData` the floats of each visible / casting item, in the order build_batches put the
// matrices, and sets the batch's instanceVec4 and mainExtra (and the extra of its shadow runs). Entities with different values share the
// batch: the values are not part of the batch key (MaterialHashCache::refresh). Batches of other materials are left
// alone. `cache` (null = none) keeps the packed values of each entity between frames. `runs` is the vector build_batches filled: each
// run of a batch gets its `extra`.
// The values of one item's instance for its material's "instance" params (mat.instanceVec4 vec4s), appended to `data`:
// what pack_instance_extras writes per instance.
void append_instance_extra(std::vector<float>& data, const MeshItem& item, MaterialAsset& mat,
                           InstanceParamCache* cache);
void pack_instance_extras(const std::vector<MeshItem>& items, std::vector<MeshBatch>& batches,
                          std::vector<float>& mainData, std::vector<float>& shadowData,
                          InstanceParamCache* cache = nullptr, std::vector<ShadowRun>* runs = nullptr);

// The directional lights of a view: every cluster loops over all of them, so there are at most this many (the shader's light table
// keeps them first).
inline constexpr int kMaxDirectionalLights = 32;

// Contact shadows (M73.2c) fade out between half of this distance from the camera and this distance (metres): a pixel of the prepass covers
// too much of the world there for a ray of a few centimetres.
inline constexpr float kContactShadowFadeEnd = 40.0f;

struct LightData {
    Vec4 pos, color, dir;
    int channels = 255;  // Light.lightChannels as 8 bits (M127.3); the studio rig lights every mesh
    int rank = 2;        // 0 = shadow-casting directional, 1 = directional, 2 = point/spot
    float score = 0;     // how relevant the light is to the camera (larger = keep first)
    // A spot's cos(innerAngle) (the cone inside which it is at full strength); 2 = Light.innerAngle 0, the default fade of the
    // outer quarter of the cone (shaders/light_data.glsl).
    float cosInner = 2.0f;
    // The extension texels (shaders/light_data.glsl, +4 .. +7): an area light's axes and size, a cookie's or an IES profile's atlas
    // tile. Only written when `hasExt`; a view where any light has them stores every light with 8 texels (LightTexture::stride).
    Vec4 ext[4];
    bool hasExt = false;
    float extent =
        0;  // an area light: the radius of the sphere around its emitter (the range is measured from its surface)
    // The shadow of a point or spot light (Light.castShadows and the fields after it, collect_lights); the sun's are SunShadow.
    struct LocalShadow {
        bool casts = false;
        int resolution = 0;  // Light.shadowResolution: texels per side of a tile (0 = from the distance to the camera)
        float bias = 0, normalBias = 0;  // Light.shadowBias / shadowNormalBias in metres (0 = automatic)
        float softness = 1;              // Light.shadowSoftness
        float distance = 0;              // metres from the camera past which the shadow fades out (0 = no limit)
        int filter = 0;                  // 0 pcf, 1 hard, 2 pcss (Light.shadowFilter)
        float spotAngle = 0;             // a spot's cone half angle in degrees (0 for a point light and an area light)
        float emitter = 0;  // an area light: its mean full size in metres, the PCSS light size (0 = not an area light)
    } shadow;
    bool baked =
        false;  // Light.mode Baked: its direct light is in the lightmaps, so a lightmapped surface skips it (M73.4a)
    // The light loop does it even where the reservoirs of the many lights replace the loop's local lights (light_in_loop).
    bool looped = false;
    // Light.volumetric (M73.5): the strength of this light's shafts in the volumetric fog; 0 = none.
    float volumetric = 0.0f;
    // Light.contactShadowLength (M73.2c) in metres when SceneSettings.contactShadows is on and the frame draws contact shadows; 0 = none.
    // Packed in the y of the light's texel of the shadow region of the light data texture (shaders/light_data.glsl).
    float contactLength = 0.0f;
    // M79-P2a-3: the light's entity (Entity::bits()), what the ray traced local shadows keep a slot of the denoiser's history by; and the slot
    // the frame traces its shadow in (0 = not traced, 1 .. 3 = the lights of RtLocalParams). Packed in the z of the light's texel of the
    // shadow region (shaders/light_data.glsl).
    std::uint64_t id = 0;
    int rtSlot = 0;
};

// Orders the lights by relevance (the shadow caster first, then directional lights, then point and spot lights by
// brightness over distance to the camera: `score`) and drops what exceeds `maxCount` lights or `maxDirectional` directional ones.
// Returns how many were dropped.
int select_lights(std::vector<LightData>& lights, std::size_t maxCount,
                  std::size_t maxDirectional = std::size_t(kMaxDirectionalLights));

// The sun the ray traced effects aim at: the shadow-casting directional light the lit pass draws its cascades for (rank 0) when it gives light,
// else the brightest directional light (the largest colour component; the first one on a tie). It does not depend on the order of `lights`.
// nullptr when there is no directional light. A caster that gives no light (an intensity of 0, a sun below the horizon) is not the sun.
const LightData* pick_rt_sun(const std::vector<LightData>& lights);

}  // namespace fa::render
