// validator.json: the server's own configuration, on the server (never in the game project, never shipped: it holds the
// secrets of the stores). Its top-level keys are the checkers' names; each value is that checker's section:
//
//   { "fake": { "enabled": true } }
//
// An unknown section is an error with "did you mean". A missing file is not an error for `fake`-less tests, but the server says
// that no store is configured, and every purchase request is then a signed refusal that names the sections that exist.
#pragma once

#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/tooling/validator_checker.h"

namespace fa {

// Reads `text` (the content of a validator.json; `source` names it in errors) and installs a configured checker in `checkers`
// for each section. The error says the file, the JSON pointer, what is wrong and how to fix it.
Result<void> parse_validator_config(const std::string& text, const std::string& source, ValidatorCheckers& checkers);
// The same from a file (UTF-8 path). A file that does not exist is an error naming the path.
Result<void> load_validator_config(const std::string& path, ValidatorCheckers& checkers);

}  // namespace fa
