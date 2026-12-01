// The "importLimits" object of factoria.json (fa/core/import_limits.h): reading it with errors that carry a JSON pointer, and
// writing back the keys that differ from the defaults.
#pragma once

#include <string_view>

#include "fa/core/import_limits.h"
#include "fa/core/json.h"

namespace fa {

// "importLimits" of factoria.json: `out` keeps the default of every key the object leaves out. `where` is the text before
// the pointer in an error (factoria.json); the pointer is "/importLimits" and the key. A key that is not a limit gets a
// "did you mean"; a value must be a whole number from 1 to 2^53.
Result<void> import_limits_from_json(const Json& object, ImportLimits& out, std::string_view where);
// The keys that differ from the defaults (an empty object when none does).
Json import_limits_to_json(const ImportLimits& limits);

}  // namespace fa
