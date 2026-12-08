// Variants of a model kit (docs/MODELING.md, "Variants"): sets of knob values drawn from a seed, and the small document of each.
// model.variants is a thin wrapper over these functions; the review sheet and the editor call them too.
#pragma once

#include <cstdint>
#include <map>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/scene/model_doc.h"

namespace fa {

inline constexpr int kModelVariantsMax = 24;  // variants of one call (a review sheet shows them all)

struct ModelVariantRequest {
    int count = 4;                                         // how many variants to draw (1 to kModelVariantsMax)
    std::vector<std::string> vary;                         // knobs to vary; empty: every number, choice and colour knob
    std::map<std::string, std::pair<double, double>> ranges;  // knob -> [min, max] inside the declared range
    std::uint64_t seed = 1;                                // the same seed gives the same variants on every machine
};

// Draws `request.count` distinct sets of values for the varied knobs of `doc` (only the varied knobs are in each map), in a
// deterministic order from the seed: a number is drawn between min and max and snapped to the knob's step (a knob whose default,
// min and max are whole numbers and has no step steps by 1), a choice uniformly among its choices, a colour from its choices or as a
// hue, saturation and value jitter of its default, a boolean fairly. A set that was already drawn is skipped; when the knobs allow
// fewer distinct sets than asked for, fewer come back and `warnings` says why. Errors name the JSON pointer of the argument
// (/vary/N, /ranges/<knob>) and how to fix it; `doc` with no knobs says how to add one.
Result<std::vector<ModelKnobValues>> draw_model_variants(const ModelDoc& doc, const ModelVariantRequest& request,
                                                         std::vector<std::string>& warnings);

// The document `source` (its JSON) with the default of every knob in `values` set to the value, and no `output` (so each variant bakes
// next to its own document): a small self-contained document a game can bake.
Json model_variant_document(const Json& source, const ModelKnobValues& values);

}  // namespace fa
