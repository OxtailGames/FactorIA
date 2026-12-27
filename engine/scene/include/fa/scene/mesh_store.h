// Procedural meshes: geometry a script (or a command) builds at run time and uses as MeshRenderer.mesh through an id.
//
// The data lives in the World's MeshStore, GPU-free: the renderer uploads it (fa_render, Assets::procedural_mesh), physics
// builds a collider from it (fa_physics), the editor picks against it, and `mesh.save` writes it as a .glb. A scene load
// (World::clear) releases every mesh, so a script that kept an id across a scene change finds a teaching error, not a
// mesh of another scene.
//
// Conventions are glTF's: right-handed, +Y up, counter-clockwise triangles face front, uv (0,0) is the top-left of the
// image (v grows downwards), tangents are xyz + a handedness w of +1 or -1.
#pragma once

#include <array>
#include <cstdint>
#include <map>
#include <memory>
#include <optional>
#include <set>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/material_layers.h"
#include "fa/scene/mesh_geometry.h"
#include "fa/scene/mesh_surface.h"
#include "fa/scene/snapshot_access.h"

namespace fa {

// The look of one submesh: the fields of a glTF material the renderer reads. `name` is what MeshRenderer.materialColors
// is keyed by.
struct MeshMaterial {
    std::string name;
    Color color{1, 1, 1, 1};        // base color factor
    std::string texture;            // base color texture: a project-relative image path ("" = none)
    std::optional<float> metallic;  // 0..1; with `roughness`, replaces MeshRenderer.metallic/roughness for this submesh
    std::optional<float> roughness;  // 0..1
    Color emissive{0, 0, 0, 1};      // emissive factor (rgb)
    bool doubleSided = false;        // draw back faces too
    bool blend = false;              // alpha-blended (drawn far to near with the other transparent meshes)
    bool clip =
        false;  // alphaMode "clip" (glTF MASK): pixels with alpha below `alphaCutoff` are not drawn; drawn with the opaque meshes
    float alphaCutoff = 0.5f;  // 0..1: the alpha a clip material keeps (glTF alphaCutoff); meaningful when `clip`
    MaterialLayers layers;     // clear coat, sheen, anisotropy, specular, ior factors (KHR_materials_*; M73.6)
    // The other maps of a glTF material, project-relative image paths ("" = none). New members go after these: initialisation is positional.
    std::string
        metalRoughTexture;  // G = roughness, B = metalness, times the factors (a factor that is not set counts as 1)
    std::string normalTexture;       // tangent-space normal map
    std::string occlusionTexture;    // R = occlusion; may be the same picture as metalRoughTexture
    std::string emissiveTexture;     // times `emissive` (a black factor shows nothing)
    float normalScale = 1.0f;        // glTF normalTexture.scale
    float occlusionStrength = 1.0f;  // glTF occlusionTexture.strength, 0..1
};

// The picture slots of a MeshMaterial, in the order they are read and written.
enum class MeshMap : std::uint8_t { BaseColor, MetalRough, Normal, Occlusion, Emissive };
inline constexpr std::array<MeshMap, 5> kMeshMaps = {MeshMap::BaseColor, MeshMap::MetalRough, MeshMap::Normal,
                                                     MeshMap::Occlusion, MeshMap::Emissive};
std::string& mesh_map_path(MeshMaterial& material, MeshMap map);
const std::string& mesh_map_path(const MeshMaterial& material, MeshMap map);
// The material field that names the map: "texture", "metalRoughTexture", "normalTexture"...
const char* mesh_map_key(MeshMap map);
// Whether two materials have the same maps besides the base color one, with the same scale and strength.
bool same_mesh_maps(const MeshMaterial& a, const MeshMaterial& b);
// Removes every picture of a material, for a mesh whose uvs are gone. An emissive map takes the emissive factor with it (the factor
// alone would make the whole surface glow).
void clear_mesh_textures(MeshMaterial& material);

// A run of the index list drawn with one material.
struct MeshSubmesh {
    MeshMaterial material;
    std::uint32_t start = 0;  // first index, a multiple of 3
    std::uint32_t count = 0;  // number of indices, a multiple of 3
    std::string
        part;  // the part of a model this run is (model documents, fa/scene/model_doc.h); "" = none. Saved in the .glb as the primitive's extras {"part"}
    bool quads =
        false;  // the triangles are quads split in two (model.retopo): saved as extras {"quads"} while they still are
};

// Whether a run of indices is quads split in two, compared by position: every six are (a, b, c) (a, c, d).
bool triangles_are_quad_pairs(std::span<const float> positions, std::span<const std::uint32_t> indices,
                              std::uint32_t start, std::uint32_t count);

constexpr std::uint32_t kSubmeshToEnd = 0xFFFFFFFFu;  // MeshSubmesh::count in an input: up to the end of the index list

// What a caller gives: flat float arrays (x,y,z,x,y,z...). Empty = not given.
struct MeshInput {
    std::vector<float> positions;  // 3 per vertex
    std::vector<float> normals;    // 3 per vertex; computed (smooth, area-weighted) when absent
    std::vector<float> uvs;        // 2 per vertex; zeros when absent
    std::vector<float>
        uvs1;  // 2 per vertex, the second set (a lightmap atlas, glTF TEXCOORD_1); empty = none; saved by mesh_to_glb
    std::vector<float> tangents;  // 4 (xyzw) or 3 (xyz, w = 1) per vertex; computed from the uvs when absent
    std::vector<float>
        colors;  // 4 (rgba) or 3 (rgb) per vertex; multiply the base color when drawn (glTF COLOR_0) and are saved as COLOR_0
    std::vector<float>
        windData;  // 4 per vertex (trunk bend, branch, leaf flutter, phase), saved as COLOR_1; empty = no wind data
    std::vector<std::uint32_t> indices;  // three per triangle; when absent on create: 0,1,2,3,4,5... (a triangle soup)
    std::vector<MeshSubmesh> submeshes;  // absent = one submesh with a default material over all the indices
    bool hasIndices = false;             // `indices` was given (an empty list is then an error, not "absent")
};

// What a glTF file's morph targets look like, for model.check: the editable mesh keeps only the base shape, so the targets are
// summarised here (read_gltf_mesh fills it; it is not part of MeshData and never saved).
// The most morph targets of one mesh the renderer keeps (it drops the rest): the renderer, model.check and model documents read this
// one. How many of them one draw blends is smaller: render/src/morph.h, kMorphMaxActive.
inline constexpr int kMorphMaxTargets = 256;
struct MorphMeshInfo {
    std::string name;  // the glTF mesh's name ("mesh N" when it has none, N its index in the file)
    int targets = 0;   // morph targets in the file (the first primitive's count: the mesh's)
    std::size_t vertices =
        0;  // vertices of the primitives the renderer blends (the ones with the mesh's target count), summed
    bool hasNormals = false;   // some target of those primitives moves normals
    bool hasTangents = false;  // some target of those primitives moves tangents
    std::string
        source;  // the glTF file the mesh is in (the path read_gltf_mesh was given; model documents: normalized)
};
struct MorphSummary {
    std::vector<MorphMeshInfo> meshes;  // each glTF mesh with targets once
    bool empty() const { return meshes.empty(); }
};

// A validated mesh: every array complete and consistent.
struct MeshData {
    std::vector<float> positions;
    std::vector<float> normals;   // unit length
    std::vector<float> uvs;       // 2 per vertex (zeros when never given)
    std::vector<float> uvs1;      // 2 per vertex, the second set (TEXCOORD_1), or empty
    std::vector<float> tangents;  // 4 per vertex
    std::vector<float> colors;    // 4 per vertex, or empty
    std::vector<float>
        windData;  // 4 per vertex (r trunk bend, g branch, b leaf flutter, a phase), or empty (no wind data)
    std::vector<std::uint32_t> indices;
    std::vector<MeshSubmesh>
        submeshes;  // at least one; each inside the index list (indices outside every submesh are not drawn)
    bool hasUvs =
        false;  // the uvs were given (an update keeps them; otherwise they are zeros again for any vertex count)
    Vec3 bmin{}, bmax{};
    std::size_t vertex_count() const { return positions.size() / 3; }
    std::size_t triangle_count() const { return indices.size() / 3; }
};

// The morph targets (blend shapes) of an engine-made mesh, kept apart from MeshData so no other consumer changes (M108.2). Each
// target holds one delta per vertex of the mesh it belongs to, added to the base shape at weight 1. mesh_to_glb and rig_to_glb
// write them as glTF targets and read_gltf_mesh reads them back (GltfMesh::targets).
struct MeshMorphTarget {
    std::string name;              // unique in its MeshMorphs, not empty (the glTF mesh's extras.targetNames)
    std::vector<float> positions;  // 3 per vertex: position deltas
    std::vector<float> normals;    // 3 per vertex, or empty (this target leaves the normals alone)
    std::vector<float> tangents;   // 3 per vertex (xyz; w is not morphed), or empty
    float defaultWeight = 0.0f;    // the weight the model shows with no MorphWeights component (the glTF mesh.weights)
};
struct MeshMorphs {
    std::vector<MeshMorphTarget> targets;
    bool empty() const { return targets.empty(); }
};

// Checks `m` against `mesh`: every array has one delta per vertex of `mesh`, names are not empty or repeated, numbers are
// finite, there are at most kMorphMaxTargets targets (the renderer drops the rest), and a target with tangent deltas needs a
// mesh with tangents. Errors name the target ("/targets/2/positions") and say how to fix it.
Result<void> validate_morphs(const MeshData& mesh, const MeshMorphs& m);

// The target that turns `base` into `edited`: edited - base per vertex for the positions, normals and tangents (a delta whose
// components are all below `epsilon` becomes zero; normals and tangents are kept only when some vertex moves). The two meshes
// must have the same vertex count and the same index buffer (a morph target moves vertices, it never adds or removes any): the
// error names the first difference. The name and default weight are left for the caller.
Result<MeshMorphTarget> compute_morph_delta(const MeshData& base, const MeshData& edited, float epsilon = 1e-5f);

// What a scene's procedural meshes may add up to. The count is a safety net against a script that makes meshes and never destroys
// them; the vertex and index totals are what really costs memory (CPU copy and GPU buffers), so a level of a few thousand small cells
// (LevelGeometry: one mesh per cell) fits where a count of 256 would not, and a few huge meshes do not. All three are deterministic
// counts, never a time or a free-memory reading.
constexpr std::size_t kMaxProceduralMeshes = 16384;                // live meshes per scene
constexpr std::size_t kMaxProceduralVertices = 1u << 20;           // vertices per mesh
constexpr std::size_t kMaxProceduralIndices = 6u << 20;            // indices per mesh
constexpr std::uint64_t kMaxProceduralTotalVertices = 4ull << 20;  // vertices of every live mesh of a scene together
constexpr std::uint64_t kMaxProceduralTotalIndices = 24ull << 20;  // indices of every live mesh of a scene together

// Checks `in` (array lengths, index and submesh ranges, finite numbers) and completes it. Errors name the field and the
// value and say how to fix it. `base`, when given, supplies the arrays `in` leaves out (positions, uvs, colors, indices
// and submeshes; normals and tangents are always computed again) - the rule of mesh.update.
Result<MeshData> build_mesh_data(const MeshInput& in, const MeshData* base = nullptr);

// The meshes of one World. Ids are "mesh:N", N counting up for the whole life of the store (clear() does not reset it).
class MeshStore {
public:
    struct Entry {
        std::string id;
        std::uint64_t version = 1;  // grows with every update: the renderer re-uploads when it differs from its copy
        MeshData data;
        std::shared_ptr<const MeshGeometry> geometry;  // positions + triangles for physics and picking; built on demand
        std::uint64_t geometryVersion = 0;
        std::shared_ptr<const MeshSurface>
            surface;  // positions + uvs + triangles for the pointer through a render target; on demand
        std::uint64_t surfaceVersion = 0;
    };

    MeshStore();
    static bool is_id(std::string_view s);  // "mesh:" followed by digits
    // Different for every MeshStore ever made in the process (a clear() keeps it): lets the renderer tell the store it has meshes of
    // from another one, also when a new World lands at the address of a freed one.
    std::uint64_t serial() const { return serial_; }

    Result<std::string> create(const MeshInput& in);
    // A mesh of the engine's own (skid marks): its id counts apart, so the ids a game's meshes get do not depend on it,
    // and ids() leaves it out.
    Result<std::string> create_hidden(const MeshInput& in);
    // A hidden mesh whose id comes from `key` alone and not from how many were made before it: for a mesh a component
    // names (the hand of a XRHand), so that a replay writes the same text. Made the first time, updated after.
    static std::string keyed_id(std::uint32_t key);
    Result<std::string> put_hidden(std::uint32_t key, const MeshInput& in);
    Result<void> update(const std::string& id, const MeshInput& in);
    Result<void> destroy(const std::string& id);
    // nullptr when the id is not alive. `why` (optional) gets the teaching error.
    const Entry* find(const std::string& id) const;
    Result<const Entry*> get(const std::string& id) const;  // the same with the teaching error
    std::vector<std::string> ids() const;
    std::size_t size() const { return entries_.size(); }
    void clear() {  // keeps the id counter
        for (const auto& [id, e] : entries_) highest_ = e->version > highest_ ? e->version : highest_;
        entries_.clear();
        totalVertices_ = totalIndices_ = 0;
    }
    // The vertices and indices of every live mesh, and the totals create() and update() refuse to pass (kMaxProceduralTotalVertices and
    // kMaxProceduralTotalIndices by default; a test or a tool may lower them).
    std::uint64_t total_vertices() const { return totalVertices_; }
    std::uint64_t total_indices() const { return totalIndices_; }
    void set_budget(std::uint64_t vertices, std::uint64_t indices) {
        maxVertices_ = vertices;
        maxIndices_ = indices;
    }

    // The collider/picking geometry of the mesh (cached per version); nullptr when the id is not alive.
    std::shared_ptr<const MeshGeometry> geometry(const std::string& id);
    // The drawn triangles of the mesh with their uvs (indices outside every submesh are left out, as they are not drawn), for
    // raycast_surface: built on first use and again only after an update (cached per version, so a mesh that is deformed every frame
    // is rebuilt once per update and one that did not change costs nothing); nullptr when the id is not alive.
    std::shared_ptr<const MeshSurface> surface(const std::string& id);

private:
    template <class>
    friend struct snap::Access;
    // The error when `vertices` and `indices` (a mesh being made, or what an update leaves) would take the scene past the budget; nothing
    // when they fit. `replacedVertices` and `replacedIndices` are what the mesh being updated holds now.
    std::optional<Error> over_budget(std::size_t vertices, std::size_t indices, std::size_t replacedVertices,
                                     std::size_t replacedIndices) const;
    std::map<std::string, std::unique_ptr<Entry>> entries_;
    std::uint64_t totalVertices_ = 0, totalIndices_ = 0;
    std::uint64_t maxVertices_ = kMaxProceduralTotalVertices, maxIndices_ = kMaxProceduralTotalIndices;
    std::uint64_t next_ = 1;
    std::uint64_t nextHidden_ = 1ull << 40;
    std::uint64_t serial_ = 0;
    // A World snapshot restore rewrites entries and rewinds next_: no version is handed out twice for one id.
    std::uint64_t versionFloor_ = 0;  // a new entry starts above it
    std::uint64_t highest_ = 0;       // the highest version of an entry that is gone
};

// The geometry of any MeshRenderer.mesh value for picking and colliders: a procedural id through `store`, else
// load_mesh_geometry (primitive or glTF). nullptr when it cannot be had; `error` (optional) gets why.
std::shared_ptr<const MeshGeometry> mesh_geometry_for(MeshStore& store, const std::string& mesh,
                                                      std::string* error = nullptr, const ImportLimits& limits = {});

// The nearest hit of the ray origin + t * dir (t >= 0, `dir` need not be unit length) with the triangles of `g`, both faces
// (Moeller-Trumbore): the editor's picking of a procedural mesh. False when it misses; `t` is then left alone.
bool ray_hits_mesh(const MeshGeometry& g, Vec3 origin, Vec3 dir, float& t);

// Reads the JSON form of a mesh (the arguments of the mesh.create / mesh.update commands): `positions`, `normals`, `uvs`,
// `tangents`, `colors` each a flat list of numbers or a list of [x, y, z] (or {x, y, z}) entries; `indices` a flat list or
// a list of [a, b, c] triangles; `submeshes` a list of { material, start?, count? } (material: a name or an object
// { name, color, texture, metallic, roughness, emissive, doubleSided, blend, alphaMode, alphaCutoff }; start defaults to where the previous submesh
// ends, count to the rest of the index list). Errors name the field and the entry. The other maps of MeshMaterial are not an argument of
// these commands: a material that names one is an error.
Result<MeshInput> mesh_input_from_json(const Json& args);
// A material from its JSON form (a name, or the object above); `where` names it in errors. It also reads `metalRoughTexture`,
// `normalTexture`, `occlusionTexture`, `emissiveTexture`, `normalScale` and `occlusionStrength` (model documents); an emissiveTexture
// with no `emissive` gets a white factor.
Result<MeshMaterial> mesh_material_from_json(const Json& j, const std::string& where);
// { id, version, vertices, triangles, hasColors, bounds: {min, max}, submeshes: [{ material: {...}, start, count }] }
Json mesh_info_json(const MeshStore::Entry& e);

// The two parts of a .glb's JSON that every writer shares (mesh_to_glb, fa/tooling/gltf_scene.h).
// A relative path ('/' separators, UTF-8) as a glTF uri: everything but A-Z a-z 0-9 - . _ ~ / is percent-encoded.
std::string gltf_uri(std::string_view path);
// Adds to the glTF material `material` what `layers` needs: the KHR_materials_* extensions for the factors that are not
// the default (their names go into `extensionsUsed`), and the hair and leaf factors in its extras (which, when present,
// is an object).
void write_gltf_material_layers(const MaterialLayers& layers, Json& material, std::set<std::string>& extensionsUsed);

// The .glb bytes of a mesh: one node and one mesh, one primitive per submesh (POSITION, NORMAL, TEXCOORD_0, TANGENT, and
// COLOR_0 when the mesh has colors) with its material. `glbPath` (project-relative) is where the file will be written:
// textures are referenced by a uri relative to its folder, each picture once (so one picture used for occlusion and metal-rough
// is one image). A material texture that is not a project file (a "runtime:N" id) is an error.
// `morphs`, when given and not empty, is written as glTF morph targets (validate_morphs first): per primitive the same targets
// with POSITION (and NORMAL, TANGENT where a target has them; accessor min/max for POSITION), sparse accessors for a target that
// moves fewer than a third of the vertices, `mesh.weights` (the default weights) and `mesh.extras.targetNames`. Null: the bytes
// are what they were before targets existed.
Result<std::vector<std::uint8_t>> mesh_to_glb(const MeshData& data, const std::string& glbPath,
                                              const MeshMorphs* morphs = nullptr);

// Writes the mesh as a .glb at `path` (project-relative, must end in .glb and be inside the project, not in .git or
// .factoria/ except .factoria/tmp/; fs::resolve_for_write) and returns the path in the project's spelling. An absolute
// path is refused unless `allowAnywhere` (the caller may write anywhere: the command-line user). The file loads back as a
// normal model with the mesh's submeshes and materials.
Result<std::string> save_mesh_glb(const MeshData& data, const std::string& path, bool allowAnywhere = false);
// The two halves of save_mesh_glb for a caller that must judge the path before it has the mesh (mesh.save): the first resolves `path`
// once (the rules above, plus the .glb extension) and returns its spelling; the second writes the mesh at a spelling the first returned.
Result<std::string> mesh_glb_path(const std::string& path, bool allowAnywhere = false);
Result<std::string> save_mesh_glb_at(const MeshData& data, const std::string& norm);

}  // namespace fa
