// The helpers of terrain3d_commands.cpp that terrain.from_map (terrain_from_map_commands.cpp) shares. They are the functions of the
// terrain commands themselves, with no change of behaviour; the rest of that file stays private to it.
#pragma once

#include <cstdint>
#include <string>

#include "authoring_internal.h"

namespace fa {

// The file stem a terrain's files get from its entity id: letters, digits, '_' and '-', anything else becomes '_'.
std::string terrain_file_stem(const std::string& id);
// assets/terrain/<stem>.<what>.<ext> checked by the project write rules, with _2, _3... until no terrain names it (`where` names the
// argument or field in an error). Throws CommandError.
std::string terrain_default_path(Engine::Impl& I, const std::string& stem, const std::string& what, const char* ext,
                                 const std::string& where);
// A path a command is about to write, judged by the project write rules (inside the project unless the caller may write anywhere,
// not in a managed folder); returns its project spelling. `where` names the argument or Terrain field in the error. Throws CommandError.
std::string terrain_write_target(const std::string& where, const std::string& path);
// Whole bytes (sum 255) from `n` (up to 8) non-negative weights that add up to 1, exactly as terrain.paint writes a splat texel.
void terrain_quantize_weights(const float* w, int n, std::uint8_t* out);
// `v` as samples per side of a heightmap: 2^k + 1 between 33 and 4097. Throws CommandError at `pointer` with the nearest valid value.
int terrain_checked_samples(const Json& v, const std::string& pointer);

}  // namespace fa
