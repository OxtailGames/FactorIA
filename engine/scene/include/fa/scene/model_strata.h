// The `strata` field of an `sdf` node (docs/modeling/MODELING_SHAPES.md, "Strata"): layers of rock, each with a top height, a colour, a
// hardness and an erosion. The meshing side is ModelSdfStratum / model_strata_at in model_sdf.h; this reads and checks the JSON.
#pragma once

#include <vector>

#include "fa/core/json.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/model_sdf.h"

namespace fa {

inline constexpr std::size_t kModelStrataMax = 16;  // layers of one sdf node

// Every problem of a `strata` value, with its JSON pointer relative to the field ("/2/height"), the fix and "did you mean" for a
// misspelt key. Empty when it is a valid list.
std::vector<ModelIssue> model_strata_problems(const Json& strata);
// The layers of a value that model_strata_problems accepted (a problem makes the result empty).
std::vector<ModelSdfStratum> model_strata_parse(const Json& strata);

}  // namespace fa
