// The components of the big worlds of M75 (docs/BIG_WORLDS.md): LOD groups, occlusion, streaming anchors, terrain and foliage.
// Every field is reflected (components_world.cpp), saved, loaded and validated; its doc string says what it does. Every default
// leaves an existing scene as it was (none of these components exists in one). Included by components.h.
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/features.h"
#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/typed_array.h"
#include "fa/core/types.h"

namespace fa {

class TypeRegistry;

// What the LOD thresholds of a MeshRenderer or a LodGroup measure (MeshRenderer.lodMode, LodGroup.mode).
//   distance: metres between the camera and the entity's origin (the behaviour of every scene made before M75).
//   screenSize: the diameter of the world-space bounding sphere of the mesh (of the whole subtree for a LodGroup) divided by the
//   height of the view at that distance: 2 * d * tan(fovY / 2) in perspective, 2 * orthoSize in orthographic. 1 = the sphere is as tall
//   as the screen, 0.1 = a tenth of it. A threshold means the same at every resolution (it is a fraction, not pixels); it does change
//   with the field of view, the zoom and the object's size.
enum class LodMode : std::int32_t { Distance, ScreenSize };

inline constexpr std::int32_t kMaxLodThresholds = 8;     // LodGroup.thresholds: at most this many (so 9 levels)
inline constexpr std::int32_t kMaxTerrainLayers = 8;     // Terrain.layers: at most this many (two RGBA splat maps)
inline constexpr std::int32_t kMaxTerrainSplatMaps = 2;  // Terrain.splatMaps: 4 layers each
inline constexpr std::int32_t kMaxScatterMeshes = 16;    // ScatterRule.meshes: at most this many entries
inline constexpr float kMaxTerrainSize = 100000.0f;      // metres of Terrain.size along one axis (100 km)

// One thing wrong (or useless) in the data of one of these components: `pointer` is relative to the component ("/thresholds/1"), the
// convention of ParticleProblem. The scene loader reports errors and warnings with file and pointer.
struct WorldProblem {
    bool error = true;  // false = a warning: the component still loads, a setting just does nothing
    std::string pointer;
    std::string message;
    std::string hint;
};

// The levels of detail of an entity whose CHILDREN are the levels (child 0 the most detailed, child i drawn from threshold i - 1
// on), or an HLOD proxy that stands for the whole subtree (a cell of a streamed world) from far away. M75.1.
struct LodGroup {
    LodMode mode = LodMode::Distance;
    ArrayF32 thresholds;  // one number per child but the first: where child i + 1 replaces child i (unit: see `mode`)
    float crossFade = 0.0f;      // seconds a switch fades over; 0 = hard switch
    std::string hlodProxy;       // mesh path: the one mesh that replaces every child beyond hlodThreshold ("" = none)
    float hlodThreshold = 0.0f;  // where the proxy takes over (unit: see `mode`); needed when hlodProxy is set
};

// A solid that hides what is behind it from the camera, for occlusion culling: a box, or the triangles of a mesh. M75.2.
enum class OccluderShape : std::int32_t { Box, Mesh };
struct Occluder {
    OccluderShape shape = OccluderShape::Box;
    Vec3 size{1.0f, 1.0f, 1.0f};    // box: metres along the entity's local axes, before Transform.scale
    Vec3 center{0.0f, 0.0f, 0.0f};  // box: where the box's centre is, from the entity's origin
    std::string mesh;               // mesh: the mesh that is rasterised ("" = the entity's MeshRenderer.mesh)
    bool enabled = true;
};

// A region of an interior (a room) that portals connect: meshes inside it are drawn only when a chain of open portals leads from
// the camera's area to it. M75.2.
struct OcclusionArea {
    Vec3 size{10.0f, 4.0f, 10.0f};  // metres along the entity's local axes, before Transform.scale
    std::int32_t areaId = 1;        // 1..65535: the id OcclusionPortal.areaA and areaB name; 0 is "outside every area"
};

// An opening between two areas: a door, a window. M75.2.
struct OcclusionPortal {
    Vec3 size{2.0f, 2.0f, 0.2f};  // metres: width, height and depth of the opening's box, before Transform.scale
    std::int32_t areaA = 0;       // the OcclusionArea.areaId on the entity's -Z side (0 = outside)
    std::int32_t areaB = 0;       // the OcclusionArea.areaId on its +Z side (0 = outside)
    bool open = true;             // false: the portal is closed (a shut door) and line-of-sight through it is blocked
};

// Loads and unloads the cells of a streamed world around this entity. M75.3.
struct StreamingAnchor {
    float loadRadius =
        256.0f;  // metres on the ground plane of the streamed world (XZ for "3d", XY for "2d"), measured on
                 // absolute positions (origin + local): cells whose bounds are nearer than this are loaded
    float unloadRadius =
        320.0f;  // metres: loaded cells whose bounds are farther than this are unloaded; above loadRadius
    std::int32_t priority = 0;  // anchors with a higher priority get their cells loaded first
    bool enabled = true;
};

// A world cut into cells that load and unload around the StreamingAnchor entities (the index file lists the cells). Put it on ONE
// entity of the scene (the streamer uses the first enabled one). M75.3.
struct StreamedWorld {
    std::string world;                    // the index: a project-relative *.world.json
    bool enabled = true;                  // false: no cell is loaded and the loaded ones are unloaded
    std::int32_t maxLoadsInFlight = 2;    // cells being read at once (each is a BackgroundLoader job)
    std::int32_t maxAppliesPerFrame = 1;  // cells added to (or removed from) the world per frame, on the main thread
    bool keepLoaded = false;              // debug: every cell stays loaded, whatever the anchors say
    float cameraLoadRadius =
        0.0f;  // metres; above 0 the active camera is an anchor with this load radius (0 = it is not)
    float cameraUnloadRadius = 0.0f;  // metres; 0 = 1.25 times cameraLoadRadius
    float hlodDistance =
        0.0f;  // metres from an anchor within which a cell that is not loaded draws its HLOD proxy; 0 = none drawn
};

// Terrain.groundTexture (M128.3): compose the layers, the roads and the ground decals into pages and read them once.
enum class GroundTextureMode : std::int32_t { Off, On };

// The visual and collision terrain: a heightmap drawn with GPU LOD and splat-mapped material layers. M75.5. The component is
// called "Terrain" in scenes and scripts; the C++ type is Terrain3D because fa::Terrain is the autotile terrain of fa/scene/autotile.h.
struct Terrain3D {
    std::string
        heightmap;  // 16-bit greyscale PNG or .r16 file (square, side = sqrt(bytes / 2)); "" = flat at heightOffset
    Vec2 size{512.0f, 512.0f};       // metres [x, z] the heightmap covers, centred on the entity (as Heightfield3D)
    float heightScale = 100.0f;      // metres of height of a white (65535) sample
    float heightOffset = 0.0f;       // metres added after the scale
    Json splatMaps = Json::array();  // RGBA PNG paths, 4 layers each: channel c of map m weights layers[4 * m + c]
    Json layers =
        Json::array();  // [{"albedo", "normal", "tileSize", "roughness", "metallic", "normalScale"}], at most 8; the
                        // textures of all layers share one size (they become texture arrays)
    std::string
        holes;  // greyscale PNG that cuts holes (surface, shadow, collider) where its pixel is 128 or more ("" = none)
    float lodQuality = 1.0f;  // multiplier of the mesh density and of the distances at which the terrain coarsens
    bool castShadows = true;
    bool collision = true;            // an automatic Heightfield3D collider on this entity (static, holes included)
    bool displacedCollision = false;  // the collider's samples include the layers' relief
    float weatherResponse = 1.0f;     // M109: 0..1, how much the Weather's wet and snowy look shows on the terrain
    std::int32_t lightChannels = 1;   // M127.3: MeshRenderer.lightChannels for the ground
    GroundTextureMode groundTexture = GroundTextureMode::Off;  // M128.3
    float groundTexelsPerMetre = 32.0f;                        // M128.3: the finest level of the ground texture
    bool displacement = false;           // M129.5b: the layers' displacementMap moves the ground near the camera
    float displacementDistance = 24.0f;  // M129.5b: metres (local) within which it does
    float heightBlend = 0.0f;            // M129.5b: 0..1, the layer whose height stands out wins the blend
};

// MeshRenderer.cutoutShadow and Foliage.cutoutShadow (M127.2): the shadow-map shadow of a cut-out (alpha-tested) mesh.
enum class CutoutShadow : std::int32_t { Hard, Soft, Auto };

// GPU-instanced vegetation or rocks: many copies of a few meshes read from a data file. M75.6.
struct Foliage {
    Json meshes = Json::array(
        {"cube"});  // the meshes (primitive names or asset paths, at most 16): each instance stores the index of one
    std::string instances;  // data file with the instances (written by foliage.paint and foliage.scatter); "" = none
    float density = 1.0f;   // 0..1: the share of the instances that are drawn (the rest are thinned out evenly)
    float windStrength = 0.0f;   // metres the top of an instance sways; 0 = no wind
    float windFrequency = 0.5f;  // swings per second
    float sceneWind = 1.0f;      // how much the scene's wind (SceneSettings.wind) bends the instances; 0 = ignores it
    float branchWind = 1.0f;     // M111.2b: the branches' swing of a mesh with the wind channel, 0..4 times its default
    float leafWind = 1.0f;       // M111.2b: the leaves' flutter of a mesh with the wind channel, 0..4 times its default
    float windStiffness = 0.0f;  // M111.2b: 0..1, how much of the sway the instances resist; 1 = none
    std::string
        windMask;  // M111.2c: PNG of the wind per 2 m cell (foliage.paint_wind) in the entity's local space; "" = none
    float pushRadius = 0.0f;    // M111.2c: metres around an actor within which the plants bend away; 0 = off
    float pushStrength = 0.5f;  // M111.2c: how far the top bends at the actor, in plant heights (0..2); 0 = off
    std::string pushTag;        // M111.2c: the entities with this tag push; "" = those with a CharacterController3D
    float lodDistance = 40.0f;  // metres beyond which an instance uses the next LOD of its mesh
    float impostorDistance =
        0.0f;                 // M111: metres beyond which an instance is drawn as its mesh's baked impostor; 0 = never
    float fadeStart = 80.0f;  // metres where instances start to fade out
    float fadeEnd = 100.0f;   // metres beyond which instances are not drawn; above fadeStart
    bool castShadows = false;
    CutoutShadow cutoutShadow = CutoutShadow::Hard;  // as MeshRenderer.cutoutShadow, for every instance
};

// The rule that foliage.scatter fills a Foliage's instances file from: where, how dense and which meshes. M75.6.
struct ScatterRule {
    Json meshes = Json::array();   // [{"mesh": path, "weight": number}], at most 16: the chances of each mesh
    float density = 0.1f;          // instances per square metre of ground
    float minSpacing = 0.0f;       // metres kept between two instances; 0 = none
    Vec2 slopeRange{0.0f, 45.0f};  // degrees [min, max] of the ground's slope where instances grow
    Vec2 heightRange{-100000.0f, 100000.0f};  // metres [min, max] of the ground's height where instances grow
    Vec2 scaleRange{0.8f, 1.2f};              // the random scale [min, max] of an instance
    float alignToNormal = 0.0f;    // 0..1: how far an instance leans to the ground's normal (0 = upright, 1 = along it)
    std::int32_t layerMask = -1;   // bit mask of the Terrain.layers the ground must be painted with (-1 = any)
    std::int32_t seed = 1;         // the same rule and seed always scatter the same instances
    Entity terrain = kNullEntity;  // the entity with the Terrain to scatter on; empty = this entity's or its parent's
};

// The problems of each component's data (contradictions between fields, wrong shapes inside the Json arrays); a number out of its
// range is already refused by reflection. Used by the scene loader.
std::vector<WorldProblem> lod_group_problems(const LodGroup& g);
// The `lods` and impostor fields of a MeshRenderer that depend on lodMode (the lodMode default keeps the old behaviour: nothing is
// checked for distance).
std::vector<WorldProblem> mesh_lod_problems(const std::string& mesh, const Json& lods, LodMode mode, float impostorAt,
                                            const std::string& impostor);
std::vector<WorldProblem> occluder_problems(const Occluder& o, bool hasMeshRenderer);
std::vector<WorldProblem> occlusion_area_problems(const OcclusionArea& a);
std::vector<WorldProblem> occlusion_portal_problems(const OcclusionPortal& p);
std::vector<WorldProblem> streaming_anchor_problems(const StreamingAnchor& a);
std::vector<WorldProblem> streamed_world_problems(const StreamedWorld& w);
std::vector<WorldProblem> terrain_problems(const Terrain3D& t);
std::vector<WorldProblem> foliage_problems(const Foliage& f);
// The impostor atlas a Foliage draws for `mesh` beyond impostorDistance: "<dir>/<name>.impostor.json" for a model path
// "<dir>/<name>.glb" or ".gltf" (the extension in any case; the file model.bake_impostor writes next to the model); "" for a
// primitive or any other name.
std::string foliage_impostor_name(const std::string& mesh);
std::vector<WorldProblem> scatter_rule_problems(const ScatterRule& r);

// Registers the components above (components.cpp calls it).
void register_world_components(TypeRegistry& registry, FeatureSet fs = player_features());

}  // namespace fa
