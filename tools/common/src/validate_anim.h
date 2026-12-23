// Clip checks of `factoria validate` (docs/ANIMATION.md, "2D clips" and "3D bone clips"): every *.anim.json of the project, and the clips each
// Animator of a scene or prefab names. Called by validate.cpp while the VFS root is the project.
#pragma once

#include <set>
#include <string>

#include "fa/core/import_limits.h"
#include "fa/core/json.h"
#include "fa/scene/world.h"
#include "fa/tooling/validate.h"

namespace fa::validate_detail {

// Each Animator of `world` (a loaded scene or prefab file `file`) that plays clip files: the file of every clip must exist
// and its tracks must resolve to parts of that entity. `source` is the file's JSON, used to point at the entity; the clip
// files found are added to `named`. The models the clips play are read under `limits` (the project's importLimits).
void check_animator_clips(const std::string& file, const World& world, const Json& source, std::set<std::string>& named,
                          ValidationReport& report, const ImportLimits& limits);

// The state machine of each Animator of `world` (inline, its `graph` file, and its layers), by check_anim_graph. The graph
// files the Animators name are added to `used`. The models are read under `limits`.
void check_animator_graphs(const std::string& file, const World& world, const Json& source, std::set<std::string>& used,
                           ValidationReport& report, const ImportLimits& limits);

// Every *.animgraph.json under the project (the same folders as the clips) and every file in `used`: valid JSON and a
// valid graph; one that no Animator names (not in `used`) is also checked on its own.
void check_anim_graph_files(const std::set<std::string>& used, ValidationReport& report);

// Each IK3D component of `world`: it needs an Animator that plays a skinned model, and its `solvers` must pass ik3d_check_solvers
// against that model's bones (pointers inside the component). The model is read under `limits`.
void check_ik3d(const std::string& file, const World& world, const Json& source, ValidationReport& report,
                const ImportLimits& limits);

// Each SpringBones component of `world`: like IK3D it needs an Animator that plays a skinned model; its `chains` and `colliders`
// must pass spring_bones_check against that model's bones and chains (pointers inside the component). The model is read under
// `limits`.
void check_spring_bones(const std::string& file, const World& world, const Json& source, ValidationReport& report,
                        const ImportLimits& limits);

// Each BoneConstraints component of `world`: like IK3D it needs an Animator that plays a skinned model; its `constraints` must
// pass bone_constraints_check against that model's bones (pointers inside the component). The model is read under `limits`.
void check_bone_constraints(const std::string& file, const World& world, const Json& source, ValidationReport& report,
                            const ImportLimits& limits);

// Each Puppet2D component of `world`: what puppet2d_problems finds in its `deformations` (an unknown parameter or bone, a bone that
// IK2D, SpringBones2D or another Puppet2D also moves, a bad key) is a warning, since the engine leaves that entry out; so are two Puppet2D that deform the same bone. A Puppet2D that comes from a
// prefab is left to the prefab's own file, unless the scene's JSON writes its `deformations`.
void check_puppet2d(const std::string& file, const World& world, const Json& source, ValidationReport& report);

// Every *.anim.json under the project (hidden folders, node_modules and a top-level build/ skipped) and every file in
// `named`: valid JSON and a valid clip (parse_anim_clip's own messages, with the JSON pointer inside the file).
void check_clip_files(const std::set<std::string>& named, ValidationReport& report);

// Every *.motiondb.json under the project (the same folders as the clips): a file that does not read is an error, a clip that is gone,
// unreadable or whose content differs from the hash recorded when the database was built (a stale database) is a warning that names
// the command that builds it again.
void check_motion_db_files(ValidationReport& report);

}  // namespace fa::validate_detail
