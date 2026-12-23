// Helpers shared by the anim3d.* commands (assets_anim3d.cpp, assets_anim3d_extra.cpp; definitions in assets_anim3d_internal.cpp):
// reading and writing clip files with their provenance, the undo record, the baked rig a command loads, JSON schema property
// builders and the filmstrip that anim3d.preview draws.
#pragma once

#include <array>
#include <memory>
#include <string>
#include <vector>

#include "assets_internal.h"
#include "fa/core/command.h"
#include "fa/core/json.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/rig3d.h"
#include "fa/scene/spring_bones.h"
#include "fa/tooling/anim3d_tools.h"

namespace fa::assets_detail {

inline constexpr double kTimeEps = 1e-4;
inline constexpr const char* kClipSuffix = ".anim.json";
inline constexpr const char* kMotionDbSuffix = ".motiondb.json";
inline constexpr const char* kClipHint =
    "Clip files end in .anim.json and live in the project, e.g. \"anim/hero_walk.anim.json\".";

// ---- JSON schema properties and arguments --------------------------------------------------------------------------------------------------
Json obj(std::initializer_list<std::pair<const char*, Json>> props);
Json str_prop(const char* what);
Json bool_prop(const char* what);
Json num_prop(const char* what, double lo, double hi);
Json obj_prop(const char* what);
double round_to(double v, int decimals);
// `a[key]` as a number from `lo` to `hi`, `def` when absent; a CommandError (with `hint`) otherwise.
double number_arg(const char* command, const Json& a, const char* key, double def, double lo, double hi,
                  const char* hint);
Json round_floats(const std::array<float, 4>& v, int comps);
Json string_list(const std::vector<std::string>& v);
std::string join_numbers(const std::vector<double>& v);
std::string stem_of(const std::string& path);

// ---- clip files ----------------------------------------------------------------------------------------------------------------------------
Json issues_json(const std::vector<ClipIssue>& issues);
std::string clip_path_arg(const char* command, const Json& a, const char* key);
// `a[key]` as the project-relative path of a motion database (ending in .motiondb.json); a CommandError otherwise.
std::string motion_db_path_arg(const char* command, const Json& a, const char* key);
// How a motion database is written: the rows of features 27 numbers to a line, so the file stays readable and diffs by row.
const JsonFormat& motion_db_format();
std::vector<std::string> clip3d_files(const std::string& projectDir);
// The clip file as JSON; a CommandError names the 3D clips that exist when it is missing.
Json read_clip_json(const std::string& projectDir, const std::string& rel);
std::shared_ptr<const Anim3DClip> parse_clip_or_fail(const Json& json, const std::string& rel);
std::shared_ptr<const Anim3DClip> read_clip(const std::string& projectDir, const std::string& rel);
void check_can_write(const char* command, const std::string& projectDir, const std::string& rel, bool overwrite);
// Writes the clip and its record in assets.json; returns the provenance the clip had before (null = none). `made` is the provenance
// of a clip a command made again from a recipe; `exact` (anim3d.restore) sets it as it is. `format` (null = one element per line) lays out the file.
Json write_clip_json(const std::string& projectDir, const std::string& rel, const Json& json,
                     const Json& made = nullptr, bool exact = false, const JsonFormat* format = nullptr);
Json made_clip_provenance(const std::string& projectDir, const char* command, Json recipeArgs,
                          const std::vector<std::string>& inputs, const std::string& notes);
Json clip_before(const std::string& projectDir, const std::string& rel);
// {command, args} that puts the clip back to `before` (null = delete it); every writing command returns it as `undo`.
Json undo_restore(const std::string& rel, const Json& before, const Json& provenance);
// Checks the edited document with the loader's rules, writes it canonical and builds the result (summary, path, extra, undo).
Json commit_clip(const std::string& projectDir, const std::string& rel, const Json& before, const Json& edited,
                 Json extra = Json::object(), const Json* exactProvenance = nullptr);
// Writes a *.animgraph.json (no record in assets.json) and drops the cached graphs.
void write_graph_file(const std::string& projectDir, const std::string& rel, const Json& graph);
// The markers as [{name, time}], times rounded.
Json marker_list(const std::vector<AnimMarker>& markers);
Json clip_summary(const Anim3DClip& c);
// The index in doc["tracks"] of the track for (bone, channel), or -1. A weights track is one per morph `target` of the node `bone`.
int find_track_json(const Json& doc, const std::string& bone, Anim3DChannel channel, const std::string& target = {});
// Sets (or adds) the key at time `t` of the (bone, channel[, target]) track in `doc`; interp "" keeps what an existing key has.
void put_key(Json& doc, const std::string& bone, Anim3DChannel channel, double t, const Json& value,
             const std::string& interp, const std::string& target = {});

// ---- graph files and several files at once ---------------------------------------------------------------------------------------------------
inline constexpr const char* kGraphSuffix = ".animgraph.json";
// `a[key]` as the project-relative path of an animation graph (ending in .animgraph.json); a CommandError otherwise.
std::string graph_path_arg(const char* command, const Json& a, const char* key);
// The graph file as it is (null: there is none). One that exists and cannot be read is never replaced: its undo would
// delete it.
Json graph_before(const char* command, const std::string& projectDir, const std::string& rel);
// The first error of the graph as "pointer: message hint", "" when it has none.
std::string first_graph_error(const Json& graph);
// Puts back the files a call had written when a later one fails, newest first, and throws that failure again with what
// could not be put back. `done`: [{path, before, provenance}]; an entry without `provenance` is the file that was being
// written (its record did not change).
[[noreturn]] void take_back(const std::string& projectDir, const Json& done, const CommandError& why);

// ---- rigs ----------------------------------------------------------------------------------------------------------------------------------
// A baked rig loaded for a command: the skeleton is shared (cached by path), the Rig3D points into it.
struct RigHold {
    std::string path;  // the project-relative .glb
    std::shared_ptr<const SkeletonAsset> skeleton;
    Rig3D rig;
};
RigHold load_rig_arg(const char* command, const std::string& projectDir, const std::string& arg, const char* key);
RigHold rig_from_args(const char* command, const std::string& projectDir, const Json& a, const char* key = "rig");
// The baked rig a command works with: `rig`, else the one the clip records.
RigHold rig_for_clip(const char* command, const std::string& projectDir, const Json& a, const Anim3DClip& clip);
double time_arg(const char* command, const Json& a, const Anim3DClip& clip);
Json bone_list(const Rig3D& rig);
// A baked rig with its bind mesh, or a CommandError that says what is wrong with it.
std::shared_ptr<Anim3DRigModel> rig_model_arg(const char* command, const std::string& projectDir,
                                              const std::string& arg, const char* key);

// ---- the filmstrip -------------------------------------------------------------------------------------------------------------------------
// The spring simulation of a filmstrip: the poses are the ones the chains of the model have swung to, not the animated ones.
struct Anim3DSpringPreview {
    SpringBones settings;  // stiffness, damping, gravity, chains and colliders, as the component holds them
    float settle = 0.0f;   // seconds the pose at time 0 is held before the clip runs, so the chains hang first
};
// The most fixed steps (1/60 s) a filmstrip simulates: the settling plus the clip up to its last pose.
constexpr int kMaxSpringPreviewSteps = 7200;
// How many steps the simulation of `clip` with `springs` takes (the caller refuses a count over kMaxSpringPreviewSteps).
int anim3d_spring_steps(const Anim3DClip& clip, const Anim3DSpringPreview& springs);

struct Anim3DFilmstrip {
    Image image;
    Json springs;  // when simulated: the status of the chains ({name, bones, active} each) after the last step
    std::vector<float> times;          // the clip time of each of the `frames` poses
    std::vector<std::string> missing;  // bones the clip has tracks for and the rig lacks
    int columns = 0, rows = 0;
};
// Draws `frames` poses of `clip` on the rig model, evenly spaced over the clip (a loop does not repeat its first pose), on a sheet:
// one angle fills a grid (4 across at most), several `yaws` (degrees, 0 = front) give one row of `frames` poses per angle. Each cell is
// labelled with its time and the contact bones on the ground; `title` heads the sheet (the clip's path, say). `frames` is 2 or more,
// `cell` the pixels per side of a pose, `pitch` degrees above the horizon.
// With `springs` the chains of the model are simulated with the engine's own step from time 0 (after the settling) through the last
// pose, and each pose is drawn swung; the same inputs give the same bytes. With `under`, `clip` is additive and every
// pose is what it adds onto that one.
Anim3DFilmstrip draw_anim3d_filmstrip(const Anim3DRigModel& model, const Anim3DClip& clip, const std::string& title,
                                      int frames, const std::vector<double>& yaws, int cell, double pitch,
                                      const Anim3DSpringPreview* springs = nullptr, const Pose* under = nullptr);

}  // namespace fa::assets_detail
