// The morph targets (blend shapes) of the renderer (M108.1): the constants the packages share, the layout of the delta image and of the
// per-draw header, and the CPU helpers that build them (morph.cpp). docs/design/ARCHITECTURE_RUNTIME.md, "Animation", says the same in
// prose (its "Morph targets" item).
//
// The GPU side (mesh_common.glsl, block fa_morph_common, which needs fa_skin_common):
//   - One delta image per SubMesh with morph targets (SubMesh::morphView, RGBA32F, made by Assets when the mesh is uploaded): texel
//     t = (target * vertices + vertex) * stride + attribute, where stride = 1 + hasNormals + hasTangents and attribute 0 is the position
//     delta, then the normal delta (when the mesh has them), then the tangent delta (xyz; w unused). Texel t is at (t % width, t / width),
//     width = SubMesh::morphTexWidth (a power of two, kMorphMinWidth or more). Vertex view 31 (fa_morph_tex), read with texelFetch through
//     the palette's nearest sampler 11.
//   - One header per morphed draw, written into the frame's palette image (fa_pal_tex, view 30) after the joint palettes: texel h =
//     (active count, vertices, width, flags: 1 = normal deltas, 2 = tangent deltas), then ceil(count / 2) texels of (target, weight,
//     target, weight). fa_skin_info.y = h, or -1 when the draw blends nothing (the shader then adds nothing).
//   - The vertex is gl_VertexIndex: a morphed draw binds the part's own vertex buffer at offset 0 and draws with base vertex 0, so the index
//     is the same on GL (gl_VertexID), D3D11/D3D12 (SV_VertexID), Metal ([[vertex_id]]), Vulkan and WebGPU (vertex_index).
//   - fa_morph(position, normal, tangent) adds the blend to the three; fa_morph_position(position) only to the position (for the depth-only
//     passes). A vertex shader calls one of them on the model-space attributes before anything else (before the skin matrix).
#pragma once

#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <map>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/scene/mesh_store.h"

namespace fa {

struct MorphWeights;
namespace render {
struct MorphData;
}

// The most morph targets one mesh may have in the renderer, whatever the quality preset says (QualityLimits::maxActiveMorphTargets
// caps how many are blended per frame; a mesh with more targets than this keeps its first ones and says so).
inline constexpr int kMorphMaxTargetsHard = 64;
static_assert(kMorphMaxTargetsHard == fa::kMorphMaxTargets,
              "model.check (fa/scene/mesh_store.h) and the renderer agree");
// The vertex view of the delta image (fa_morph_tex) and the narrowest delta image.
inline constexpr int kMorphView = 31;
inline constexpr int kMorphMinWidth = 1024;
// Texels of the header of a draw that blends `count` targets.
constexpr int morph_header_texels(int count) { return 1 + (count + 1) / 2; }
// The header flags.
inline constexpr int kMorphFlagNormals = 1, kMorphFlagTangents = 2;

namespace render {

// The targets one draw blends: at most kMorphMaxTargetsHard, ordered by target index.
struct MorphActive {
    int count = 0;
    std::array<int, kMorphMaxTargetsHard> target{};
    std::array<float, kMorphMaxTargetsHard> weight{};
};

// The delta image of a mesh part on the CPU: `texels` (RGBA32F, `width` x `rows`); `targets` = the targets it holds (the mesh's first ones:
// fewer when they would not fit `maxSide` x `maxSide` texels, or past kMorphMaxTargetsHard; `dropped` says so); `maxDelta` = the longest
// position delta of any of them, what the culling box grows by per unit of weight. Empty (`targets` 0) when nothing fits.
struct MorphImage {
    std::vector<float> texels;
    int width = 0, rows = 0, targets = 0, stride = 1, flags = 0;
    bool dropped = false;
    float maxDelta = 0.0f;
};
// Packs `d` in the layout above. `maxSide` = the largest image side the GPU makes (Limits::maxImageSize2d; <= 0 counts as 4096).
MorphImage morph_pack_image(const MorphData& d, int maxSide);

// How one entity's MorphWeights maps to a part's targets: index[t] = the entry of the component for target t, -1 = none. `key` is a
// fingerprint of both name lists (morph_names_key): a mapping is kept while the key stays the same.
struct MorphNameMap {
    std::uint64_t key = 0;
    std::uint64_t stamp = 0;  // the frame that last used it (morph_evict_names)
    std::vector<int> index;
};
std::uint64_t morph_names_key(const Json& names, const std::vector<std::string>& targets);
// Fills `map` (index and key) for the part's `targets` against the component's `names` (a JSON array of strings). Names that are not an
// array, or an empty one, map target t to entry t: the weights are in model order until the engine fills the names.
void morph_map_names(const Json& names, const std::vector<std::string>& targets, MorphNameMap& map);

// The weights of the first `targets` targets of a part: from the component through `map` (null `w` = the mesh's `defaults`). A weight that
// is not finite counts as 0 (a script may write NaN or infinity into MorphWeights.weights).
void morph_resolve_weights(const MorphWeights* w, const MorphNameMap* map, const std::vector<float>& defaults,
                           int targets, std::vector<float>& out);
// The targets a draw blends: the ones with a weight other than 0, at most `maxActive` of them (clamped to 1..kMorphMaxTargetsHard), the
// largest |weight| kept (ties: the lower index), ordered by index.
void morph_pick(const std::vector<float>& weights, int maxActive, MorphActive& out);
// The whole choice for one part of an entity (what the renderer's palette upload does and the ray tracing scene repeats): `w` = the entity's
// MorphWeights (null = the part's defaults), `meshNames` = MeshAsset::morphNames (used while the component's names are empty), `map` = the
// entity's cached name mapping for this part (null when `w` is null; kept while both name lists stay the same), `targets` = the targets the
// part's delta image holds. Fills `out` as morph_pick does; `scratch` is working memory.
void morph_pick_part(const MorphWeights* w, const Json& meshNames, const MorphData& md, int targets, int maxActive,
                     MorphNameMap* map, std::vector<float>& scratch, MorphActive& out);
// Writes the header of a draw (morph_header_texels(a.count) texels, four floats each) to `out`.
void morph_pack_header(const MorphActive& a, int vertices, int width, int flags, float* out);
// True when the part may blend something: a weight other than 0 among the first `targets` targets' resolved weights (the same names rule
// as morph_pick_part; no component = the part's defaults; a weight that is not finite counts as 0). `sum` = the sum of those |weights|, a
// bound of what the part is blended by: its box grows by sum * MorphImage::maxDelta on every side. Two targets with one name each count
// their weight. The name mappings are cached in `md` (MorphSumCache, under its own lock): the culling runs this in parallel jobs.
bool morph_weight_sum(const MorphWeights* w, const Json& meshNames, const MorphData& md, int targets, float& sum);

// The name maps of the entities are cached per (entity, part) and stamped with the frame that used them (`stamp`). Above `cap` entries this
// drops the ones not used in the frame `now` or the one before (a scene that really holds more than `cap` morphed parts in view keeps all of
// them: the cap only bounds what leaves the view). A map that is dropped is made again, with the same result, on its next use.
template <class Map>
void morph_evict_names(Map& cache, std::uint64_t now, std::size_t cap) {
    if (cache.size() <= cap) return;
    std::erase_if(cache, [&](const auto& kv) { return kv.second.stamp + 1 < now; });
}

}  // namespace render
}  // namespace fa
