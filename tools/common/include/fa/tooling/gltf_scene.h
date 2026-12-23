// A general glTF 2.0 scene writer: a plain description of a scene (node tree, meshes with morph targets, skins, materials,
// images, cameras, lights, animation clips) and the bytes of a self-contained .glb of it. Importers of other formats fill a
// GltfScene, convert its axes and units with convert_gltf_scene and write it with write_gltf_scene.
//
// The scene is glTF's: right-handed, +Y up, the front of a model towards +Z, metres, counter-clockwise triangles face front,
// uv (0,0) at the top left, colours linear. Indices between the parts are positions in the GltfScene vectors, -1 = none.
// The output depends only on the input: the same GltfScene gives the same bytes on every platform.
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/import_limits.h"
#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/skeleton.h"

namespace fa {

struct GltfSceneNode {
    std::string name;
    int parent = -1;  // a node index, in any order; -1 = a root of the scene. Children keep the order of `nodes`.
    Vec3 translation{0, 0, 0};
    Quat rotation{};  // any length but zero (written normalised)
    Vec3 scale{1, 1, 1};
    int mesh = -1;
    int skin = -1;  // needs a mesh with joints and weights
    int camera = -1;
    int light = -1;
    Json extras;  // null = none
};

struct GltfSceneMesh {
    std::string name;
    // The vertices and triangles. positions is required; normals, uvs, uvs1, tangents, colors and windData (COLOR_1) are
    // left out of the file when empty. No indices = every three vertices are a triangle. Each submesh becomes one
    // primitive that keeps only the vertices its triangles use; no submeshes = one primitive over everything. The
    // MeshMaterial of a submesh is NOT read (nor hasUvs, bmin, bmax): the materials are `materials` below. glTF has no
    // second set without the first, so uvs1 without uvs also writes zeros for TEXCOORD_0, windData without colors writes a
    // white COLOR_0, and a textured material gets zeros for a uv set the mesh lacks (with a warning). A submesh marked
    // `quads` keeps the mark (extras {"quads"}) while its triangles are quads split in two, as in mesh_to_glb.
    MeshData data;
    std::vector<int> materials;  // one per submesh (one for a mesh without submeshes), -1 = none; empty = all none
    MeshMorphs morphs;           // one delta per vertex of `data`; names unique and not empty
    // Skinning: `influences` joints and weights per vertex, joints as positions in GltfSceneSkin::joints. More than four
    // per vertex go into a second set (JOINTS_1 / WEIGHTS_1); beyond eight the strongest are kept and renormalised
    // (GltfSceneFile says how many vertices that changed).
    std::vector<std::uint32_t> joints;
    std::vector<float> weights;
    int influences = 4;  // 1..256
    Json extras;
};

struct GltfSceneSkin {
    std::string name;
    std::vector<int> joints;        // node indices, each once, in the order GltfSceneMesh::joints counts them
    std::vector<Mat4> inverseBind;  // one per joint (mesh space -> joint space); empty = all identity
    int skeleton = -1;              // a node that is an ancestor of every joint (or the joint that is); -1 = none
    Json extras;
};

// A picture: `bytes` of a PNG or JPEG file, embedded in the .glb, or `uri`, a file next to it: a relative path in UTF-8
// with '/' ("textures/a b.png", "../shared/wood.jpg"), percent-encoded when written. Exactly one of the two.
struct GltfSceneImage {
    std::string name;
    std::vector<std::uint8_t> bytes;
    std::string uri;
};

struct GltfSceneTexture {
    int image = -1;    // -1 = no map
    int texCoord = 0;  // 0 or 1: which uv set of the mesh
};

enum class GltfAlphaMode : std::uint8_t { Opaque, Mask, Blend };

struct GltfSceneMaterial {
    std::string name;
    Color baseColor{1, 1, 1, 1};  // 0..1
    float metallic = 0.0f;        // 0..1
    float roughness = 1.0f;       // 0..1
    Color emissive{0, 0, 0, 1};   // rgb, 0 or more: above 1 it is written as KHR_materials_emissive_strength
    float emissiveStrength = 1.0f;
    GltfAlphaMode alphaMode = GltfAlphaMode::Opaque;
    float alphaCutoff = 0.5f;  // Mask only
    bool doubleSided = false;
    float normalScale = 1.0f;
    float occlusionStrength = 1.0f;  // 0..1
    MaterialLayers layers;           // clear coat, sheen, anisotropy, specular, ior, transmission, volume, hair, leaf
    GltfSceneTexture baseColorTexture;
    GltfSceneTexture metallicRoughnessTexture;  // G = roughness, B = metalness
    GltfSceneTexture normalTexture;
    GltfSceneTexture occlusionTexture;  // R
    GltfSceneTexture emissiveTexture;
    GltfSceneTexture clearcoatTexture;
    GltfSceneTexture clearcoatRoughnessTexture;
    GltfSceneTexture clearcoatNormalTexture;
    GltfSceneTexture sheenColorTexture;
    GltfSceneTexture sheenRoughnessTexture;
    GltfSceneTexture anisotropyTexture;
    GltfSceneTexture specularTexture;
    GltfSceneTexture specularColorTexture;
    Json extras;  // an object when the material also has hair or leaf factors (they go in the extras too)
};

// Looks along its node's -Z with +Y up.
struct GltfSceneCamera {
    std::string name;
    bool orthographic = false;
    float yfov = 0.8f;         // perspective: vertical field of view, radians
    float aspectRatio = 0.0f;  // perspective: width / height, 0 = the view's
    float xmag = 1.0f;         // orthographic: half width
    float ymag = 1.0f;         // orthographic: half height
    float znear = 0.1f;
    float zfar = 0.0f;  // 0 = infinite (perspective only)
    Json extras;
};

enum class GltfLightType : std::uint8_t { Directional, Point, Spot };

// KHR_lights_punctual; shines along its node's -Z.
struct GltfSceneLight {
    std::string name;
    GltfLightType type = GltfLightType::Point;
    // rgb 0..1, LINEAR light (as KHR_lights_punctual, FBX and USD give it); a prefab's Light.color is the sRGB of it.
    Color color{1, 1, 1, 1};
    float intensity = 1.0f;  // candela (point, spot) or lux (directional)
    float range = 0.0f;      // point and spot; 0 = no limit
    float innerCone = 0.0f;  // spot, radians from the axis
    float outerCone = 0.78539816f;
    Json extras;
};

struct GltfScene {
    std::vector<GltfSceneNode> nodes;  // at least one
    std::vector<GltfSceneMesh> meshes;
    std::vector<GltfSceneSkin> skins;
    std::vector<GltfSceneMaterial> materials;
    std::vector<GltfSceneImage> images;
    std::vector<GltfSceneCamera> cameras;
    std::vector<GltfSceneLight> lights;
    // The animations (fa/scene/skeleton.h): a channel's node is an index in `nodes`; a Weights channel holds one value per
    // morph target of that node's mesh. duration, loop, targetNames and width are not read; events are not written (a
    // warning says so).
    std::vector<AnimClip> clips;
};

struct GltfSceneOptions {
    ImportLimits limits;  // the project's: a file over them could not be imported, so it is not written
};

struct GltfSceneFile {
    std::vector<std::uint8_t> bytes;
    std::vector<std::string> warnings;  // what the file holds that the engine will not fully use, and what was repaired
    std::size_t reducedVertices = 0;    // skinned vertices that had more than eight joints
    float maxLostWeight = 0.0f;         // the largest share of a vertex's weight that was dropped, 4 decimals
    float meanLostWeight = 0.0f;        // the mean share over those vertices, 4 decimals
    std::size_t unweightedVertices = 0;  // skinned vertices with no weight at all, bound to the first joint
};

// Checks the whole scene, then writes it. An error names the node, mesh, skin, material or clip by index and name.
// Nothing is dropped for being over what the renderer draws (joints of a skin, morph targets): it is written and warned about.
Result<GltfSceneFile> write_gltf_scene(const GltfScene& scene, const GltfSceneOptions& options = {});

// ------------------------------------------------------------------------------------------------- axes and units

enum class GltfAxis : std::uint8_t { PosX, NegX, PosY, NegY, PosZ, NegZ };

// The conventions a source format's numbers are in. The default is glTF's own (nothing changes).
struct GltfSceneAxes {
    GltfAxis up = GltfAxis::PosY;
    GltfAxis forward = GltfAxis::PosZ;  // where the front of a model faces
    bool leftHanded = false;
    float metresPerUnit = 1.0f;
    // A front face is the one seen along -cross(b - a, c - a), computed on the source's numbers. False for glTF and for
    // the left-handed, clockwise-front convention: both put cross(b - a, c - a) on the front side.
    bool reversedWinding = false;
    // Where a source camera and light point inside their own node.
    GltfAxis cameraForward = GltfAxis::NegZ;
    GltfAxis cameraUp = GltfAxis::PosY;
    GltfAxis lightForward = GltfAxis::NegZ;
};

// Rewrites the whole scene from `source` to glTF's conventions without mirroring the model (its left hand stays its left
// hand): positions, normals, tangents and morph deltas, node transforms, inverse bind matrices, animation keys, camera and
// light sizes, the volume distances of materials, and the triangle order where the handedness changes. extras are left as
// they are. A camera or light that points elsewhere than glTF's is moved to a new child node (appended, so the indices of
// the nodes there were do not change). Fails, changing nothing, when `source` is not a set of conventions.
Result<void> convert_gltf_scene(GltfScene& scene, const GltfSceneAxes& source);

}  // namespace fa
