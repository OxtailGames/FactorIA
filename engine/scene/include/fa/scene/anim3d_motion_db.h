// The motion database of motion matching (M115.4, docs/animation/ANIMATION_3D.md, "Motion matching"): from a set of 3D clips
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
// This file has only the declarations of M115 package P0: the bodies of the builder, the writer and the hole finder are
// stubs that say so, and the packages that own them (M115.4) fill them in.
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

struct MotionDbOptions {
    float rate =
        kMotionDbRate;   // rows per second of clip (the format fixes 30; kept so the file says what it was built with)
    bool mirror = true;  // also add every frame mirrored left to right (the entry is flagged `mirrored`)
    std::string hips;    // bone name of the hips ("" = the rig's hips role)
    std::string footL, footR;  // bone names of the feet ("" = the rig's foot roles)
    std::vector<std::string>
        tags;  // tags added to every entry (a clip's own tags come from its name and its `generated` kind)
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
    float speed = 0.0f;                  // metres per second (the bins 0, 1.4, 3 and 5)
    float turn = 0.0f;                   // degrees of turn over the trajectory (0, +-45, +-90, +-180)
    std::string kind;                    // "walk", "run", "turn", "start" or "stop"
    Json generateCall = Json::object();  // the `anim3d.generate` arguments that make a clip for it
};

// One clip given to the builder.
struct MotionDbSource {
    std::string path;                        // project-relative path (what the database records)
    std::shared_ptr<const Anim3DClip> clip;  // the loaded clip
};

// Builds the database of `sources` for `skeleton`. Errors name the clip and the bone that is missing, with did-you-mean, and refuse an
// input that would make more than kMaxMotionDbEntries rows before allocating them. STUB (M115.4 fills it in): always an error.
Result<MotionDb> build_motion_db(const SkeletonAsset& skeleton, const std::vector<MotionDbSource>& sources,
                                 const MotionDbOptions& options = {});

// The database as the JSON of the file (numbers rounded so the bytes are the same on every machine). STUB: a null Json.
Json motion_db_to_json(const MotionDb& db);
// Reads a database; every error names `file` and the JSON pointer of the problem. STUB: always an error.
Result<MotionDb> motion_db_from_json(const Json& json, std::string_view file);

// The speeds and turns of the standard bins that `db` has no row for, in a fixed order (speed, then turn). STUB: empty.
std::vector<MotionDbHole> find_motion_db_holes(const MotionDb& db);

}  // namespace fa
