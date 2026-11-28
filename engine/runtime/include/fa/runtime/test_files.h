// Which test files `factoria test <files>` and the `project.test` command run.
#pragma once

#include <string>
#include <string_view>
#include <vector>

#include "fa/core/types.h"

namespace fa {

// A test file: a project-relative name under tests/ that ends in ".test.js" (exactly that case; the folder listing has already
// kept only *.js names, in any case). The project trust (fa/tooling/project_trust.h) lists tests/ with fs::list_folder and this
// rule, so what it hashes is exactly what can run.
bool is_test_file_name(std::string_view projectRelativePath);

// Turns what a user passed into sorted, unique, project-relative test files (names ending in ".test.js"). Each argument
// is a file, a folder (every test file below it) or a glob (`*` and `?` stay inside a folder name, `**` crosses folders),
// all relative to the project root. An empty list gives every tests/**/*.test.js. Only those files ever run: a test file
// anywhere else (another folder, an absolute path, a folder linked into tests/) is an Error that says to move it into tests/,
// so the files the project trust accepted are the only tests there are. An argument that is not a test file, a missing file
// or a glob without matches is an Error that says what to pass, with a "did you mean" for a near miss.
Result<std::vector<std::string>> resolve_test_files(const std::vector<std::string>& args);

}  // namespace fa
