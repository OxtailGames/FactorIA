// Baking a detailed mesh (the original) onto a lighter one with uvs: a tangent-space normal map, ambient occlusion and the
// original's base colour, so that the light mesh looks like the detailed one.
//
// Both meshes are in the same object space. For every texel of the light mesh's uv atlas (model_texel_map) a ray runs from
// outside the surface to inside it, `cage` to each side, and takes the first surface of the original that faces outward:
// the far side of a thin wall faces the other way and is passed through. A gap between two surfaces of the original that is
// narrower than the cage is not seen: the outer one is taken. The rays follow the shading normals averaged over the
// vertices that share a position, so hard edges and uv seams leave no cracks.
//
// The normal map is written in the tangent basis the renderer draws with (mesh_common.glsl, fa_tangent_normal): the `low`
// mesh's vertex tangents made perpendicular to its interpolated normal, bitangent = cross(normal, tangent) * w, green =
// up in the picture (+Y, the glTF convention). Draw it with the SAME normals, uvs and tangents, i.e. write `low` as it
// was given here (mesh_to_glb). It is data, not colour. The original's own normal maps are not applied, and its metallic,
// roughness and emissive values are not baked.
//
// The colour is what the original shows: base colour factor x texture x vertex colour, composed as the renderer composes
// it in the scene's colour space. Draw it on a white material without vertex colours.
//
// A texel whose ray finds nothing gets a flat normal, takes occlusion and colour from the hits next to it in the atlas (white
// when there are none), and is counted in the report. When no ray finds anything the call fails.
//
// Only + - * / sqrt and fa::det trigonometry: the same input gives the same bytes on every platform and with any number
// of threads. Progress is reported and the work stops when the running command is cancelled (fa/core/command.h). CPU
// only; files are read only through `loadTexture`. Memory: at most about 50 bytes per texel, plus the trees over the two
// meshes and the original's textures.
//
// Errors start with the JSON pointer of the option or input at fault ("/size: ...", "/low/uvs: ...").
#pragma once

#include <cstddef>
#include <cstdint>
#include <functional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/image.h"
#include "fa/core/types.h"
#include "fa/scene/mesh_store.h"

namespace fa {

inline constexpr std::size_t kBakeHighMaxSourceTriangles = 2'000'000;  // the original; refused above this
inline constexpr std::size_t kBakeHighMaxLowTriangles = 500'000;       // the mesh baked onto
inline constexpr std::uint64_t kBakeHighMaxTexturePixels = std::uint64_t(1)
                                                           << 27;  // all the original's textures together

struct BakeHighOptions {
    int size = 1024;           // "/size": pixels of each side of the maps, 16 to 4096
    int bleed = 8;             // "/bleed": pixels the maps grow past the uv charts, 0 to 32
    float cage = 0;            // "/cage": how far outside and inside `low` the rays look, in model units; 0 = measured
    int aoSamples = 32;        // "/aoSamples": occlusion rays per texel, 0 to 256; 0 = no occlusion map
    float aoDistance = 0;      // "/aoDistance": how far an occluder counts; 0 = 15% of the original's diagonal
    bool color = true;         // bake the colour, when the original has any
    bool linearColor = false;  // the scene draws in linear colour space ("linear" RenderSettings.colorSpace)
    // Reads a base colour texture of the original by the path its material names; empty = load_image.
    std::function<Result<Image>(std::string_view path)> loadTexture;
};

struct BakeHighReport {
    std::size_t texels = 0;        // texels inside a uv triangle of `low`
    std::size_t missed = 0;        // of those, the ray met no outward surface of the original
    std::size_t backFaceOnly = 0;  // of the missed, the ray did meet the original, but only from behind
    std::size_t badFrames = 0;     // texels without a usable tangent frame (flat normal)
    std::size_t overlapped = 0;    // texels strictly inside two or more uv triangles (they hold one of them)
    float cage = 0;                // the cage distance used
    float measuredDistance = 0;    // the largest distance found between the two surfaces; 0 when `cage` was given
    std::vector<std::string> warnings;
};

struct BakeHighResult {
    Image normal;     // size x size; flat is (128, 128, 255)
    Image occlusion;  // red = green = blue, 255 = open; empty when aoSamples is 0
    Image color;      // empty when `color` is false or the original is plain white (no texture, no vertex colours)
    BakeHighReport report;
};

// `low` needs uvs, normals and tangents (build_mesh_data gives the last two); `high` needs positions and normals, and uvs
// when a material of it has a texture. The automatic cage is 1.25 times the largest distance between the two surfaces
// (measured at the vertices of `high` and at the vertices, edge midpoints and centres of `low`) plus 0.1% of the
// original's diagonal, at most 10% of it.
//
// Cost on an Apple M5 (10 threads), the bake's code built with -O3, an original of 500,000 triangles with a colour texture
// onto 2,000 triangles, default options: 5.2 s at 1024 and 17 s at 2048 (1.2 s and 1.8 s with aoSamples = 0), with the machine
// also building other things (load average 10).
Result<BakeHighResult> bake_high_to_low(const MeshData& low, const MeshData& high, const BakeHighOptions& options = {});

}  // namespace fa
