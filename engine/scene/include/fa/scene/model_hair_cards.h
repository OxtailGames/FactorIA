// Hair cards (the `hair_cards` operation of model documents, docs/modeling/MODELING_EDITING.md "Hair cards"): flat strips that carry a strand
// texture (hair_strand_texture.h) and are scattered over a scalp or a fur region, each bent like the nearest guide curves.
//
// The card roots are spread over the chosen triangles with a density per square metre (area-weighted, stratified along the cumulative area,
// seeded: the same inputs give the same bytes). Each guide is a curve from root to tip in the space of the scalp mesh; its shape is measured
// from its first point and turned, as a rigid whole, from the surface normal under the guide's root to the normal at the card's root, so a
// guide drawn on one side of a head gives the same lock of hair on the other. A card follows the inverse-distance blend of its three nearest
// guides; `clump` pulls it towards the nearest one (more and more towards the tip), `jitter` makes every card a little longer or shorter,
// leans it aside and turns it round its strand. The strip has `segments` quads from root to tip, it faces away from the surface along the
// normal at its root, its width goes from `width` at the root to `widthTip` at the tip, uv u runs across it and v from the root (0) to the tip
// (1). The tangent the mesh computes from the uvs therefore runs ACROSS the card, not along the strand: to
// highlight along the strand use a material with `hairFlowMap` and the generated strand texture, or `anisotropyRotation` 90 without a flow
// map. The strip has one side: the cards' material needs `doubleSided: true`.
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/model_kernel.h"

namespace fa {

inline constexpr int kModelHairMaxGuides = 64;
inline constexpr int kModelHairMaxGuidePoints = 64;
inline constexpr int kModelHairMaxSegments = 16;

struct ModelHairCardsParams {
    std::vector<std::vector<Vec3>>
        guides;               // each from root to tip, in the scalp mesh's space; at least one, two points each
    float density = 200;      // cards per square metre of the region
    float width = 0.02f;      // metres at the root
    float widthTip = 0.005f;  // metres at the tip
    int segments = 4;         // quads from root to tip
    float clump = 0.3f;       // 0..1: towards the nearest guide
    float jitter = 0.3f;      // 0..1: per-card variation
    std::uint32_t seed = 0;
    // The scalp mesh's space to the model's. `density` is cards per square metre of the MODEL: the area of the region is
    // measured through this matrix, so a scalp scaled by its node's `scale` grows cards at the density the user sees. The
    // cards themselves (guides, `width`) stay in the scalp mesh's space and are scaled with it afterwards.
    Mat4 toModel = Mat4::identity();
};

struct ModelHairCardsResult {
    ModelMesh cards;  // only the cards; every triangle has part 0 (the caller gives it the cards' part)
    std::size_t cardCount = 0;
    double regionArea = 0;  // square metres of the triangles the cards were scattered on
    std::vector<std::string> warnings;
};

// `region` has one flag per triangle of `scalp` (model_select_triangles). Fails, with what to change, when a guide is a point, a number is
// out of range, or the cards would not fit the triangle and vertex limits of a model (checked before anything is allocated). An empty region
// is not an error: no cards, and a warning.
Result<ModelHairCardsResult> model_hair_cards(const ModelMesh& scalp, const std::vector<char>& region,
                                              const ModelHairCardsParams& params);

}  // namespace fa
