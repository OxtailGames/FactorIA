#pragma once
// Displacement maps (M129.5a; docs/assets/ASSETS_DISPLACEMENT.md): a height picture turned into real geometry on a
// static mesh. A pair of a mesh and the displacement fields of a MeshRenderer is one cluster file (mesh_cluster_file.h)
// named "displaced:<hash>"; the renderer, the colliders, the ray tracing proxies and the export read that one file, so
// they all see the same surface. The bytes are the same on every platform and with any number of threads.

#include <atomic>
#include <cstdint>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/image.h"
#include "fa/core/import_limits.h"
#include "fa/core/json.h"
#include "fa/scene/mesh_cluster_file.h"
#include "fa/scene/mesh_geometry.h"

namespace fa {
struct MeshRenderer;
}

namespace fa::displacement {

inline constexpr std::uint32_t kVersion = 1;  // part of every key: change it when the bytes change
inline constexpr std::string_view kNamePrefix = "displaced:";
// Where an export packs a pair's file: kPackedFolder + the hash + ".fclu".
inline constexpr std::string_view kPackedFolder = "displacement/";
inline constexpr std::string_view kBakeCommand = "assets.bake_displacement";

// What decides the geometry of a pair.
struct Settings {
    std::string mesh;  // a built-in primitive or a project-relative .gltf/.glb
    std::string map;   // a project-relative picture
    int channel = 0;   // 0 = r
    float scale = 0.0f, middle = 0.5f;
    float error = 0.0f;  // 0 = chosen from the scale
    float uvScaleX = 1.0f, uvScaleY = 1.0f;

    bool operator==(const Settings&) const = default;
};

// False when one of displacementScale, displacementMiddle, displacementError or uvScale is NaN or infinite.
bool finite_fields(const MeshRenderer& renderer);
// Nothing when the component displaces nothing: no map, a scale of 0, a value that is not finite, or a mesh that is not
// a primitive or a model.
std::optional<Settings> settings_of(const MeshRenderer& renderer);
// The error the subdivision aims for, in metres.
float target_error(const Settings& settings);

// The settings the MeshRenderer objects of a scene or prefab document write out; with `collidersOnly`, those of the
// objects that also have a Collider3D with displaced: true. A field a prefab instance overrides is not followed.
std::vector<Settings> settings_in(const Json& document, bool collidersOnly);
// What a collider with meshError 0 takes: a quarter of the relief's scale, from 5 mm to 5 cm, and no more than
// kCollisionTriangles triangles.
float collision_error(const Settings& settings);
inline constexpr std::uint64_t kCollisionTriangles = 200'000;

// "displaced:<32 hex digits>": the same settings give the same name in the project and in an exported game.
std::string name_of(const Settings& settings);
bool is_name(std::string_view name);
std::string cache_path(std::string_view name);  // .factoria/cache/displacement/<hash>.fclu
// Marks a cache file as used now: its modification time is the time of its last use.
void touch_cache_file(const std::string& file);
// Deletes the least recently used cache files until the folder holds at most `limit` bytes; those of the names in
// `keep`, and of the pairs the project's scene and prefab files
// name, stay. Returns how many it deleted.
std::size_t prune_cache(std::uint64_t limit, const std::vector<std::string>& keep);
std::string packed_path(std::string_view name);  // displacement/<hash>.fclu

// True when the *.material.json at `materialPath` names a shader with vertex(): its vertices are its own, so nothing
// is displaced. False for "" and for a material that cannot be read.
bool material_moves_vertices(const std::string& materialPath);

struct Stats {
    std::uint64_t sourceTriangles = 0, triangles = 0;
    float target = 0.0f;   // the error aimed for, metres
    float reached = 0.0f;  // the largest error left, metres
    bool limited = false;  // the limit of triangles stopped the subdivision
};

// The source subdivided where the height picture has detail and moved along its smooth normals. Vertices at one position
// move by one vector, so there is no crack at a seam, a hard edge or a border between parts. Normals and tangents are
// made again. `maxTriangles` limits the result.
Result<clusters::Source> displace(const clusters::Source& source, const GrayImage16& height, const Settings& settings,
                                  std::uint64_t maxTriangles, Stats* stats = nullptr,
                                  const std::atomic<bool>* cancel = nullptr);

struct Options {
    ImportLimits limits;
    std::uint64_t maxTriangles = 0;  // 0 = kDefaultTriangles
    const std::atomic<bool>* cancel = nullptr;
    // bake_to_cache: after writing a file, delete the least recently used ones until the folder holds at most this many
    // bytes (0 = no limit). Those of the names in `keep` stay, whatever their age.
    std::uint64_t cacheBytes = 0;
    std::vector<std::string> keep;
};
inline constexpr std::uint64_t kCacheBytes = 2ull << 30;  // the renderer's limit of .factoria/cache/displacement
inline constexpr std::uint64_t kDefaultTriangles = 4'000'000;
inline constexpr std::uint64_t kDefaultFallbackTriangles = 200'000;

// Whether the mesh can take a displacement map, from the model's document alone (its buffers are not decoded): the
// error says why not (skinned, morph targets, animated, blended) and what to do.
Result<void> can_displace(const std::string& mesh, const ImportLimits& limits);

// The geometry of a built-in primitive or a model, as the cluster builder takes it. A mesh that cannot be displaced
// (skinned, morph targets, animated, blended) is an error that says why.
Result<clusters::Source> read_source(const std::string& mesh, const ImportLimits& limits);
Result<GrayImage16> read_height(const Settings& settings, const ImportLimits& limits);
// Why a map would build no relief on this surface, with how to fix it; "" when it would: no UVs, or two sides on the
// same points with opposite normals (those points do not move).
std::string source_warning(const clusters::Source& source);
// The key of the file a bake would write now: the settings, the limit, the mesh's bytes, the picture's and the cluster
// builder's version (`builder` is for the test that a file of another builder is made again).
Result<clusters::Key> content_key(const Settings& settings, const Options& options,
                                  std::uint32_t builder = clusters::kBuilderVersion);

struct Baked {
    std::vector<std::uint8_t> bytes;  // a cluster file
    clusters::Key key{};
    Stats stats;
};
Result<Baked> bake(const Settings& settings, const Options& options);

struct CacheResult {
    std::string file;    // cache_path of the pair
    bool built = false;  // false: the cache held this exact geometry
    std::uint64_t fileBytes = 0;
    std::uint64_t triangles = 0;  // of the finest cut
    Stats stats;                  // only when built
    // Set when the file could not be written (one warning per folder says so): the bytes just made, to use from
    // memory instead of the file, and why the write failed.
    std::shared_ptr<const std::vector<std::uint8_t>> bytes;
    std::string unwritten;
};
// A cluster file held in memory; `bytes` outlives the reader.
clusters::Reader memory_reader(const std::vector<std::uint8_t>& bytes);
// The file in the project's cache, made again only when the mesh, the picture, a setting or the builder changed.
Result<CacheResult> bake_to_cache(const Settings& settings, const Options& options);

// The clusters of the cut within `maxError` metres of the file, as one triangle mesh with every attribute. `name` is
// what messages call the file.
Result<clusters::Source> decode_cut(const clusters::Reader& read, const clusters::FileInfo& info, float maxError,
                                    std::string_view name);
Result<clusters::Source> decode_cut_file(const std::string& file, float maxError);
// The finest cut of the file with at most `budget` triangles (the coarsest one when even that has more): the error to
// give to decode_cut.
float error_for_budget(const clusters::FileInfo& info, std::uint64_t budget);

// The collision geometry: the cut within `maxError` metres (0 = collision_error, at most kCollisionTriangles), its
// shared positions welded. In a project the file is made
// first when the cache does not hold it; an exported game reads the packed file and makes nothing.
Result<std::shared_ptr<const MeshGeometry>> geometry(const Settings& settings, float maxError, const Options& options,
                                                     bool exportedGame);

}  // namespace fa::displacement
