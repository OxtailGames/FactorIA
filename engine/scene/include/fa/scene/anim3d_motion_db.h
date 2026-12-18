// The motion database of motion matching (M115.4, docs/animation/ANIMATION_3D_MOTION.md, "Motion matching"): from a set of 3D clips
// (anim3d.h) the builder makes one row of features for every frame at kMotionDbRate Hz, so the matcher (motion_match.h) can find the
// frame whose pose and future path best fit what a character wants to do. It is a pure function of its input: the same clips
// and options give the same bytes. The `anim3d.motion_db` command writes the result next to the clips as `*.motiondb.json`
// (format "factoria.motiondb/1", schemas/motiondb.schema.json) and lists the holes: the speeds and turns the clips do not cover,
// each with the `anim3d.generate` call that would make a clip for it.
//
// THE FEATURE LAYOUT (fixed here so the builder and the matcher agree), all in the character's ROOT SPACE (origin at the root
// bone's ground position, +Z along the root's facing, +Y up), 27 floats:
//   trajectory, 12: the root's future at 0.2 s, 0.4 s and 0.6 s (kMotionTrajectoryTimes), 4 floats each: x, z (metres), then the
//                   sine and the cosine of the facing change (radians) against the facing now.
//   feet, 12:       left foot then right foot, 6 floats each: position x y z (metres), velocity x y z (metres per second).
//   hips, 3:        the velocity x y z of the hip bone (metres per second).
//
// WHERE THE ROOT TRAVELS. The root is the rig's `root` bone (else the bone named by `hips`). Its path through the clip is what the
// clip's root bone does (a translation track that travels, as an imported or retargeted clip has). A clip that stays in place but
// names a `groundSpeed` (every generated gait) travels straight along its start heading at that speed, as a game plays it. A looping
// clip repeats its path, a clip that does not loop stops at its end. The trajectory samples are the root's place and facing at the
// three future instants, seen from the root now. Feet and hips: the position is where the bone is in root space, the velocity is
// the bone's velocity over the GROUND (a planted foot is 0, the hips have the character's speed), written in root space.
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/skeleton.h"

namespace fa {

inline constexpr const char* kMotionDbFormat = "factoria.motiondb/1";
// Frames per second of the rows (D5: 30 Hz, whatever the clips' own rate).
inline constexpr float kMotionDbRate = 30.0f;
// The future instants of the trajectory samples, seconds.
inline constexpr std::array<float, 3> kMotionTrajectoryTimes{0.2f, 0.4f, 0.6f};
inline constexpr std::size_t kMotionTrajectoryFloats = 12;
inline constexpr std::size_t kMotionFeetFloats = 12;
inline constexpr std::size_t kMotionHipsFloats = 3;
inline constexpr std::size_t kMotionFeatureFloats =
    kMotionTrajectoryFloats + kMotionFeetFloats + kMotionHipsFloats;  // 27
// One database holds at most this many rows (a hostile or huge input is refused before anything is allocated).
inline constexpr std::size_t kMaxMotionDbEntries = 1000000;
// The standard bins of find_motion_db_holes.
inline constexpr std::array<float, 4> kMotionDbSpeedBins{0.0f, 1.4f, 3.0f, 5.0f};
inline constexpr std::array<float, 7> kMotionDbTurnBins{-180.0f, -90.0f, -45.0f, 0.0f, 45.0f, 90.0f, 180.0f};
// Rows a bin needs to count as covered.
inline constexpr std::size_t kMotionDbHoleMinRows = 3;

struct MotionDbOptions {
    float rate =
        kMotionDbRate;   // rows per second of clip (the format fixes 30; kept so the file says what it was built with)
    bool mirror = true;  // also add every frame mirrored left to right (the entry is flagged `mirrored`)
    std::string hips;    // bone name of the hips ("" = the rig's root bone, the hips of every rig.bake template)
    std::string footL, footR;  // bone names of the feet ("" = the rig's foot roles)
    std::vector<std::string>
        tags;  // tags added to every entry (a clip's own tags: its file name, its `generated` kind, "loop" or "once")
};

// The 27 floats of one row, split by part. flat() / from_flat() give the layout above as one array (trajectory, then feet, then hips).
struct MotionFeature {
    std::array<float, kMotionTrajectoryFloats> trajectory{};
    std::array<float, kMotionFeetFloats> feet{};
    std::array<float, kMotionHipsFloats> hips{};

    std::array<float, kMotionFeatureFloats> flat() const {
        std::array<float, kMotionFeatureFloats> out{};
        std::size_t k = 0;
        for (float v : trajectory) out[k++] = v;
        for (float v : feet) out[k++] = v;
        for (float v : hips) out[k++] = v;
        return out;
    }
    static MotionFeature from_flat(const std::array<float, kMotionFeatureFloats>& in) {
        MotionFeature f;
        std::size_t k = 0;
        for (float& v : f.trajectory) v = in[k++];
        for (float& v : f.feet) v = in[k++];
        for (float& v : f.hips) v = in[k++];
        return f;
    }
};

// The clip a row came from.
struct MotionDbClip {
    std::string path;  // project-relative path of the *.anim3d.json
    std::string
        hash;  // content hash of the clip when the database was built: a different one means the database is stale
    float duration = 0.0f;
    bool loop = true;
};

// One row: frame `frame` (at `rate`) of clip `clip` (an index into MotionDb::clips), possibly mirrored, with its tags.
struct MotionDbEntry {
    std::uint32_t clip = 0;
    std::uint32_t frame = 0;
    bool mirrored = false;
    std::vector<std::string> tags;
};

struct MotionDb {
    std::string format = kMotionDbFormat;
    std::string rig;  // the rig or model the clips were made for
    float rate = kMotionDbRate;
    std::vector<MotionDbClip> clips;
    std::vector<MotionDbEntry> entries;   // in the order clips, then frames, then mirrored after unmirrored
    std::vector<MotionFeature> features;  // features[i] belongs to entries[i]
    // Per-dimension spread of `features` (the standard deviation, at least a small floor so no dimension divides by 0): the
    // matcher divides each dimension by it before the weighted distance, so metres, m/s and sin/cos count alike. 1 = raw.
    std::array<float, kMotionFeatureFloats> scale = [] {
        std::array<float, kMotionFeatureFloats> ones{};
        ones.fill(1.0f);
        return ones;
    }();
};

// A speed and turn the database has no row for.
struct MotionDbHole {
    float speed = 0.0f;  // metres per second (the bins 0, 1.4, 3 and 5)
    float turn =
        0.0f;          // degrees the facing turns per second (0, +-45, +-90, +-180); positive = to the character's left
    std::string kind;  // "idle", "walk", "run", "turn", "start" or "stop"
    // The `anim3d.generate` arguments {rig, kind, params, out} that make a clip for it. Null for "start" and "stop": no generator
    // makes them, `note` says what to do instead.
    Json generateCall = Json();
    std::string note;  // what to do when there is no generate call; empty otherwise
};

// One clip given to the builder.
struct MotionDbSource {
    std::string path;                        // project-relative path (what the database records)
    std::shared_ptr<const Anim3DClip> clip;  // the loaded clip
};

// A hash of the clip's content (SHA-256 of its canonical JSON, hex): a database records one per clip, and a different one now means the
// clip changed and the database is stale.
std::string anim3d_content_hash(const Anim3DClip& clip);

// Builds the database of `sources` for `skeleton`. Errors name the clip and the bone that is missing, with did-you-mean, and refuse an
// input that would make more than kMaxMotionDbEntries rows before allocating them. `MotionDb::rig` is left for the caller to fill.
Result<MotionDb> build_motion_db(const SkeletonAsset& skeleton, const std::vector<MotionDbSource>& sources,
                                 const MotionDbOptions& options = {});

// The database as the JSON of the file (numbers rounded, so the same input gives the same bytes on one build and the last-digit differences between CPUs are hidden, except for a value on a rounding edge): clips, `scale`, the entries as
// parallel arrays and the features as one flat array of 27 numbers per entry.
Json motion_db_to_json(const MotionDb& db);
// Reads a database; every error names `file` and the JSON pointer of the problem, and nothing is read out of bounds.
Result<MotionDb> motion_db_from_json(const Json& json, std::string_view file);

// The speeds and turns of the standard bins that `db` has no row for, in a fixed order (speed, then turn), then the missing start
// and stop transitions. A bin is covered when at least kMotionDbHoleMinRows rows fall in it: a row belongs to the speed bin nearest
// to its hip speed and the turn bin nearest to its facing change per second; the cells that move and turn at once are not asked for
// (no generator makes them). Each hole of a gait, an idle or a turn carries the ready `anim3d.generate` call.
std::vector<MotionDbHole> find_motion_db_holes(const MotionDb& db);

}  // namespace fa
