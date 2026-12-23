#include "fa/scene/anim3d_motion_db.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <format>
#include <limits>
#include <map>
#include <optional>
#include <set>
#include <string>
#include <utility>

#include "fa/core/det_math.h"
#include "fa/core/hash.h"
#include "fa/core/json.h"
#include "fa/core/strings.h"
#include "fa/scene/rig3d.h"

namespace fa {

namespace {

constexpr float kPi = 3.14159265358979f;
constexpr float kTau = 2.0f * kPi;
constexpr float kToDegrees = 180.0f / kPi;
// A clip shorter than this has no motion to make rows from (and a looping one would wrap a hundred times in the trajectory).
constexpr float kMinClipSeconds = 0.05f;
constexpr float kMaxClipSeconds = 3600.0f;
constexpr int kMaxWraps = 64;
// A clip whose root travels less than this on the ground over its length is played in place (at its groundSpeed, when it has one).
constexpr float kRootTravelMinSpeed = 0.05f;
constexpr float kScaleFloor = 1e-4f;

float wrap_pi(float a) {
    if (!std::isfinite(a)) return 0.0f;
    while (a > kPi) a -= kTau;
    while (a <= -kPi) a += kTau;
    return a;
}
// v turned by `yaw` about +Y (forward +Z goes towards +X).
Vec3 rotate_yaw(Vec3 v, float yaw) {
    const float c = det::cos(yaw), s = det::sin(yaw);
    return {c * v.x + s * v.z, v.y, -s * v.x + c * v.z};
}
float yaw_of(Vec3 forward) {
    return forward.x * forward.x + forward.z * forward.z > 1e-10f ? det::atan2(forward.x, forward.z) : 0.0f;
}
// Rounds to `scale` steps (1e4: a tenth of a millimetre) and never gives -0.
float round_to(double v, double scale) {
    const double r = std::round(v * scale) / scale;
    return r == 0.0 ? 0.0f : float(r);
}
float neg(float v) { return 0.0f - v; }

// Where the character stands in the unrolled path of the clip: the ground position and the facing (radians, positive turns towards +X).
struct Path {
    float x = 0.0f, z = 0.0f, yaw = 0.0f;
};
// `b` happens after `a`, in the frame `a` ended in.
Path compose(const Path& a, const Path& b) {
    const Vec3 d = rotate_yaw({b.x, 0.0f, b.z}, a.yaw);
    return {a.x + d.x, a.z + d.z, a.yaw + b.yaw};
}
Path invert(const Path& a) {
    const Vec3 d = rotate_yaw({a.x, 0.0f, a.z}, neg(a.yaw));
    return {neg(d.x), neg(d.z), neg(a.yaw)};
}

enum Point : int { kHips = 0, kFootL = 1, kFootR = 2, kPoints = 3 };

// The raw (model space) root and tracked points of the clip pose at one time.
struct Sample {
    Vec3 root{0, 0, 0};
    float yaw = 0.0f;
    Vec3 point[kPoints];
};
struct At {
    Sample sample;  // the pose at the clip time (wrapped for a loop)
    Path path;      // the unrolled path of the root at the asked time
};

// A point as seen from the root: the root's ground position is the origin, the root's facing is +Z, the model's up stays up.
Vec3 root_space(Vec3 p, const Sample& s) {
    const Vec3 r = rotate_yaw({p.x - s.root.x, 0.0f, p.z - s.root.z}, neg(s.yaw));
    return {r.x, p.y, r.z};
}

// Poses one clip at any time and follows its root along an unrolled path.
class ClipEval {
public:
    ClipEval(const SkeletonAsset& skeleton, const Rig3D& rig, const Anim3DClip& clip, int rootNode,
             const std::array<int, kPoints>& nodes, float rate)
        : skeleton_(skeleton), clip_(clip), binding_(bind_anim3d(clip, skeleton)), rest_(rig.rest),
          frame_(rig.restFrame), pose_(rig.rest), rootNode_(rootNode), nodes_(nodes), rate_(rate),
          duration_(clip.duration), loop_(clip.loop), travel_(anim3d_ground_direction(clip)) {
        grid_.resize(std::size_t(std::ceil(double(duration_) * double(rate_))) + 2);
        start_ = compute(0.0f);
        const Sample end = sample(duration_);
        cycle_ = relative(end);
        const Vec3 away = rotate_yaw({end.root.x - start_.root.x, 0.0f, end.root.z - start_.root.z}, neg(start_.yaw));
        const float travel = std::sqrt(away.x * away.x + away.z * away.z);
        real_ = travel >= kRootTravelMinSpeed * duration_;
        groundSpeed_ = clip.groundSpeed > 0.0f && std::isfinite(clip.groundSpeed) ? clip.groundSpeed : 0.0f;
    }

    float duration() const { return duration_; }
    bool loop() const { return loop_; }
    // True when the root's path is made from the clip's groundSpeed (the clip stays in place).
    bool synthetic() const { return !real_ && groundSpeed_ > 0.0f; }

    At at(float tau) {
        At out;
        int wraps = 0;
        float r = tau;
        if (loop_) {
            const double n = std::floor(double(tau) / double(duration_));
            wraps = int(std::clamp(n, double(-kMaxWraps), double(kMaxWraps)));
            r = float(double(tau) - double(wraps) * double(duration_));
        }
        r = std::clamp(r, 0.0f, duration_);
        out.sample = sample(r);
        Path p = relative(out.sample);
        if (loop_) {
            // A looping clip's root twists to and fro (a walk's hips sway): its heading is the steady turn of its cycle, so a
            // straight walk heads straight and the twist stays in the pose.
            p.yaw = cycle_.yaw * (r / duration_);
            out.sample.yaw = start_.yaw + p.yaw;
        }
        if (wraps != 0) {
            const Path cycle = wraps > 0 ? cycle_ : invert(cycle_);
            Path acc;
            for (int i = 0; i < std::abs(wraps); ++i) acc = compose(acc, cycle);
            p = compose(acc, p);
        }
        if (synthetic()) {
            const float gone = groundSpeed_ * (loop_ ? tau : r);
            p.x = travel_.x * gone;
            p.z = travel_.z * gone;
        }
        out.path = p;
        return out;
    }

    // A tracked point in the unrolled world of the clip (its ground position follows the path, its height is the model's).
    Vec3 world(const At& a, Point pt) const {
        const Vec3 off = root_space(a.sample.point[pt], a.sample);
        const Vec3 w = rotate_yaw({off.x, 0.0f, off.z}, a.path.yaw);
        return {a.path.x + w.x, off.y, a.path.z + w.z};
    }

private:
    Sample compute(float t) {
        pose_ = rest_;
        sample_anim3d(clip_, binding_, skeleton_, t, pose_);
        refresh_frame(skeleton_, pose_, frame_);
        Sample s;
        const std::size_t root = std::size_t(rootNode_);
        s.root = frame_.pos[root];
        s.yaw = yaw_of(frame_.rot[root].rotate({0.0f, 0.0f, 1.0f}));
        for (int i = 0; i < kPoints; ++i) s.point[i] = frame_.pos[std::size_t(nodes_[std::size_t(i)])];
        return s;
    }
    // The pose at `t` (0..duration); the times of the 30 Hz grid are kept, since the trajectory and the velocities ask for them again.
    Sample sample(float t) {
        t = std::clamp(t, 0.0f, duration_);
        const double g = double(t) * double(rate_);
        const long idx = std::lround(g);
        const bool onGrid = std::fabs(g - double(idx)) < 1e-4 && idx >= 0 && std::size_t(idx) < grid_.size();
        if (!onGrid) return compute(t);
        std::optional<Sample>& slot = grid_[std::size_t(idx)];
        if (!slot) slot = compute(std::min(float(double(idx) / double(rate_)), duration_));
        return *slot;
    }
    Path relative(const Sample& s) const {
        Path p;
        p.yaw = wrap_pi(s.yaw - start_.yaw);
        const Vec3 d = rotate_yaw({s.root.x - start_.root.x, 0.0f, s.root.z - start_.root.z}, neg(start_.yaw));
        p.x = d.x;
        p.z = d.z;
        return p;
    }

    const SkeletonAsset& skeleton_;
    const Anim3DClip& clip_;
    Anim3DBinding binding_;
    Pose rest_;
    PoseFrame frame_;
    Pose pose_;
    int rootNode_;
    std::array<int, kPoints> nodes_;
    float rate_;
    float duration_;
    bool loop_;
    Vec3 travel_;  // the direction of the clip's groundSpeed
    std::vector<std::optional<Sample>> grid_;
    Sample start_;
    Path cycle_;
    bool real_ = false;
    float groundSpeed_ = 0.0f;
};

// The mirror of a row: the character seen in a mirror standing on its sagittal plane (x -> -x), the feet swapped.
MotionFeature mirrored(const MotionFeature& f) {
    MotionFeature m;
    for (std::size_t k = 0; k < 3; ++k) {
        m.trajectory[4 * k + 0] = neg(f.trajectory[4 * k + 0]);
        m.trajectory[4 * k + 1] = f.trajectory[4 * k + 1];
        m.trajectory[4 * k + 2] = neg(f.trajectory[4 * k + 2]);
        m.trajectory[4 * k + 3] = f.trajectory[4 * k + 3];
    }
    for (std::size_t foot = 0; foot < 2; ++foot) {
        const std::size_t from = (1 - foot) * 6, to = foot * 6;
        m.feet[to + 0] = neg(f.feet[from + 0]);
        m.feet[to + 1] = f.feet[from + 1];
        m.feet[to + 2] = f.feet[from + 2];
        m.feet[to + 3] = neg(f.feet[from + 3]);
        m.feet[to + 4] = f.feet[from + 4];
        m.feet[to + 5] = f.feet[from + 5];
    }
    m.hips[0] = neg(f.hips[0]);
    m.hips[1] = f.hips[1];
    m.hips[2] = f.hips[2];
    return m;
}

std::string file_stem(const std::string& path) {
    const std::size_t slash = path.find_last_of('/');
    std::string name = slash == std::string::npos ? path : path.substr(slash + 1);
    const std::size_t dot = name.find('.');
    if (dot != std::string::npos && dot > 0) name.resize(dot);
    return name;
}

// How many rows a clip makes, as a double so a hostile duration cannot overflow before the cap is checked.
double frames_of(const Anim3DClip& clip, float rate) {
    const double d = double(clip.duration) * double(rate);
    return clip.loop ? std::max(1.0, std::floor(d + 0.5)) : std::floor(d + 1e-4) + 1.0;
}

Error problem(const std::string& message, const std::string& hint) { return make_error(message, hint); }

// The bone named `name` of the rig, or an Error that names the clip-independent option and lists the bones close to it.
Result<int> find_named_bone(const Rig3D& rig, const std::string& name, const char* option) {
    const int n = rig.find(name);
    if (n >= 0) return n;
    const std::vector<std::string> names = rig.bone_names();
    return problem(std::format("build_motion_db: the rig has no bone '{}' (option `{}`)", name, option),
                   did_you_mean(name, names));
}

}  // namespace

std::string anim3d_content_hash(const Anim3DClip& clip) { return sha256_hex(dump_json(anim3d_to_json(clip))); }

Result<MotionDb> build_motion_db(const SkeletonAsset& skeleton, const std::vector<MotionDbSource>& sources,
                                 const MotionDbOptions& options) {
    if (sources.empty())
        return problem("build_motion_db: no clips given", "Name at least one 3D clip, e.g. anim/hero_walk.anim.json.");
    if (!(options.rate >= 5.0f && options.rate <= 120.0f))
        return problem(std::format("build_motion_db: the rate {} is outside 5 to 120 rows per second", options.rate),
                       "Use 30, the rate the format is made for.");
    const Rig3D rig = make_rig3d(skeleton, 0);
    if (rig.bones.empty())
        return problem("build_motion_db: the model has no skin, so there are no bones to make features from",
                       "Give the baked rig of the clips (rig.bake writes <name>.rig.glb).");

    // The bones: the root (its path is the trajectory), the hips, the feet.
    int root = rig.find_role("root", 0, "");
    if (root < 0 && options.hips.empty())
        return problem("build_motion_db: the rig has no 'root' bone to follow",
                       "Bake the rig with rig.bake (every template has a root) or name the hip bone with `hips`.");
    int hips = root;
    if (!options.hips.empty()) {
        auto h = find_named_bone(rig, options.hips, "hips");
        if (!h) return h.error();
        hips = *h;
        if (root < 0) root = hips;
    }
    auto find_foot = [&](const std::string& name, const char* side, const char* option) -> Result<int> {
        if (!name.empty()) return find_named_bone(rig, name, option);
        const int n = rig.find_role("foot", 0, side);
        if (n >= 0) return n;
        const std::vector<std::string> names = rig.bone_names();
        return problem(std::format("build_motion_db: the rig has no foot bone on the {} side", side),
                       "Name the foot bones with `footL` and `footR`. " +
                           did_you_mean("foot_" + std::string(side), names));
    };
    auto footL = find_foot(options.footL, "l", "footL");
    if (!footL) return footL.error();
    auto footR = find_foot(options.footR, "r", "footR");
    if (!footR) return footR.error();
    const std::array<int, kPoints> nodes{hips, *footL, *footR};

    // Every clip: a valid input, bones the rig has, and the size of the result, all before any row is allocated.
    std::map<std::string, std::string>
        seen;  // lower-case path -> the spelling given first: on Windows these are one file
    double total = 0.0;
    for (std::size_t i = 0; i < sources.size(); ++i) {
        const MotionDbSource& src = sources[i];
        if (!src.clip)
            return problem(std::format("build_motion_db: clips[{}] ('{}') was not loaded", i, src.path),
                           "Check that the clip file exists and reads (anim3d.info on it), then build the database "
                           "again with anim3d.motion_db.");
        if (src.clip->is_additive())
            return problem(std::format("build_motion_db: the clip '{}' (clips[{}]) is additive: its keys are "
                                       "differences, not poses to match",
                                       src.path, i),
                           "Give the clip it was made from, and keep the additive one for a layer.");
        std::string lower = src.path;
        for (char& ch : lower)
            if (ch >= 'A' && ch <= 'Z') ch = char(ch - 'A' + 'a');
        const auto dup = seen.emplace(lower, src.path);
        if (!dup.second)
            return problem(
                dup.first->second == src.path
                    ? std::format("build_motion_db: the clip '{}' is given twice (clips[{}])", src.path, i)
                    : std::format("build_motion_db: the clips '{}' and '{}' differ only by case, which is one "
                                  "file on Windows and macOS (clips[{}])",
                                  dup.first->second, src.path, i),
                "Name every clip once, with one spelling.");
        const Anim3DClip& clip = *src.clip;
        if (!(clip.duration >= kMinClipSeconds && clip.duration <= kMaxClipSeconds))
            return problem(std::format("build_motion_db: '{}' lasts {} s; a database clip lasts 0.05 s to 3600 s",
                                       src.path, clip.duration),
                           "Trim the clip (anim3d.clean) or remove it from the list.");
        const std::vector<ClipIssue> issues = check_anim3d_rig(clip, rig);
        if (!issues.empty())
            return problem(std::format("build_motion_db: '{}' {}: {}{}", src.path, issues[0].pointer, issues[0].message,
                                       issues.size() > 1 ? std::format(" (and {} more)", issues.size() - 1) : ""),
                           issues[0].hint);
        total += frames_of(clip, options.rate) * (options.mirror ? 2.0 : 1.0);
        if (total > double(kMaxMotionDbEntries))
            return problem(std::format("build_motion_db: the clips would make about {:.0f} rows, more than the {} a "
                                       "database holds",
                                       total, kMaxMotionDbEntries),
                           options.mirror ? "Use fewer or shorter clips, or turn `mirror` off, which halves the rows."
                                          : "Use fewer or shorter clips, or a lower rate.");
    }

    MotionDb db;
    db.rate = options.rate;
    db.clips.reserve(sources.size());
    db.entries.reserve(std::size_t(total));
    db.features.reserve(std::size_t(total));
    const float h = 1.0f / options.rate;

    for (std::size_t ci = 0; ci < sources.size(); ++ci) {
        const Anim3DClip& clip = *sources[ci].clip;
        MotionDbClip info;
        info.path = sources[ci].path;
        info.hash = anim3d_content_hash(clip);
        info.duration = round_to(clip.duration, 1e6);
        info.loop = clip.loop;
        db.clips.push_back(info);

        std::vector<std::string> tags;
        auto add_tag = [&](const std::string& t) {
            if (!t.empty() && std::find(tags.begin(), tags.end(), t) == tags.end()) tags.push_back(t);
        };
        if (clip.generated.is_object() && clip.generated.contains("kind") && clip.generated["kind"].is_string())
            add_tag(clip.generated["kind"].get<std::string>());
        add_tag(to_lower(file_stem(info.path)));
        add_tag(clip.loop ? "loop" : "once");
        for (const std::string& t : options.tags) add_tag(t);

        ClipEval eval(skeleton, rig, clip, root, nodes, options.rate);
        const std::size_t frames = std::size_t(frames_of(clip, options.rate));
        std::vector<MotionFeature> made;
        made.reserve(frames);
        for (std::size_t f = 0; f < frames; ++f) {
            const float t = std::min(float(double(f) / double(options.rate)), clip.duration);
            const At now = eval.at(t);
            MotionFeature feature;
            for (std::size_t k = 0; k < kMotionTrajectoryTimes.size(); ++k) {
                const At later = eval.at(t + kMotionTrajectoryTimes[k]);
                const Vec3 d =
                    rotate_yaw({later.path.x - now.path.x, 0.0f, later.path.z - now.path.z}, neg(now.path.yaw));
                const float turn = wrap_pi(later.path.yaw - now.path.yaw);
                feature.trajectory[4 * k + 0] = round_to(d.x, 1e4);
                feature.trajectory[4 * k + 1] = round_to(d.z, 1e4);
                feature.trajectory[4 * k + 2] = round_to(det::sin(turn), 1e4);
                feature.trajectory[4 * k + 3] = round_to(det::cos(turn), 1e4);
            }
            // The velocities are over the ground, a central difference one row each way (clamped inside a clip that does not loop).
            const float before = clip.loop ? t - h : std::max(t - h, 0.0f);
            const float after = clip.loop ? t + h : std::min(t + h, clip.duration);
            const float span = after - before;
            const At a = eval.at(before), b = eval.at(after);
            auto velocity = [&](Point pt) {
                const Vec3 p = eval.world(a, pt), q = eval.world(b, pt);
                const Vec3 v = rotate_yaw({(q.x - p.x) / span, 0.0f, (q.z - p.z) / span}, neg(now.path.yaw));
                return Vec3{v.x, (q.y - p.y) / span, v.z};
            };
            for (int foot = 0; foot < 2; ++foot) {
                const Point pt = foot == 0 ? kFootL : kFootR;
                const Vec3 pos = root_space(now.sample.point[pt], now.sample);
                const Vec3 vel = velocity(pt);
                const std::size_t o = std::size_t(foot) * 6;
                feature.feet[o + 0] = round_to(pos.x, 1e4);
                feature.feet[o + 1] = round_to(pos.y, 1e4);
                feature.feet[o + 2] = round_to(pos.z, 1e4);
                feature.feet[o + 3] = round_to(vel.x, 1e4);
                feature.feet[o + 4] = round_to(vel.y, 1e4);
                feature.feet[o + 5] = round_to(vel.z, 1e4);
            }
            const Vec3 hv = velocity(kHips);
            feature.hips = {round_to(hv.x, 1e4), round_to(hv.y, 1e4), round_to(hv.z, 1e4)};
            made.push_back(feature);
        }
        for (int pass = 0; pass < (options.mirror ? 2 : 1); ++pass) {
            for (std::size_t f = 0; f < frames; ++f) {
                MotionDbEntry e;
                e.clip = std::uint32_t(ci);
                e.frame = std::uint32_t(f);
                e.mirrored = pass == 1;
                e.tags = tags;
                db.entries.push_back(std::move(e));
                db.features.push_back(pass == 1 ? mirrored(made[f]) : made[f]);
            }
        }
    }

    // The spread of every dimension over all rows, so the matcher can weigh metres, speeds and angles alike.
    const std::size_t rows = db.features.size();
    for (std::size_t d = 0; d < kMotionFeatureFloats; ++d) {
        double mean = 0.0;
        for (const MotionFeature& f : db.features) mean += double(f.flat()[d]);
        mean /= double(rows);
        double var = 0.0;
        for (const MotionFeature& f : db.features) {
            const double dev = double(f.flat()[d]) - mean;
            var += dev * dev;
        }
        const double sd = std::sqrt(var / double(rows));
        db.scale[d] = std::max(kScaleFloor, round_to(sd, 1e6));
    }
    return db;
}

// -------------------------------------------------------------------------------------------------------------- the file --

namespace {

double rounded_number(float v) {
    if (!std::isfinite(v)) return 0.0;
    return std::stod(std::format("{:.7g}", v));
}

// A problem in the file: where, what, how to fix it.
Error bad(std::string_view file, const std::string& pointer, const std::string& what, const std::string& hint) {
    return make_error(std::format("{}{}{}: {}", file, pointer.empty() ? "" : " ", pointer, what), hint);
}

bool read_number(const Json& j, double lo, double hi, double& out) {
    if (!j.is_number()) return false;
    const double v = j.get<double>();
    if (!std::isfinite(v) || v < lo || v > hi) return false;
    out = v;
    return true;
}

}  // namespace

Json motion_db_to_json(const MotionDb& db) {
    Json j = Json::object();
    j["format"] = db.format;
    j["rig"] = db.rig;
    j["rate"] = rounded_number(db.rate);
    Json clips = Json::array();
    for (const MotionDbClip& c : db.clips)
        clips.push_back(
            Json{{"path", c.path}, {"hash", c.hash}, {"duration", rounded_number(c.duration)}, {"loop", c.loop}});
    j["clips"] = clips;
    Json scale = Json::array();
    for (float s : db.scale) scale.push_back(rounded_number(s));
    j["scale"] = scale;
    // Tag sets in the order they first appear; every entry points at one.
    std::vector<std::vector<std::string>> sets;
    std::map<std::vector<std::string>, std::size_t>
        setIndex;  // a set by its tags: no scan, no copy of a set that is known
    Json clip = Json::array(), frame = Json::array(), mirror = Json::array(), tagSet = Json::array();
    std::size_t at = 0;
    bool haveAt = false;
    for (const MotionDbEntry& e : db.entries) {
        if (!haveAt || sets[at] != e.tags) {  // rows of one clip mostly share their set: the previous row's index first
            const auto found = setIndex.find(e.tags);
            if (found != setIndex.end()) {
                at = found->second;
            } else {
                at = sets.size();
                setIndex.emplace(e.tags, at);
                sets.push_back(e.tags);
            }
            haveAt = true;
        }
        clip.push_back(e.clip);
        frame.push_back(e.frame);
        mirror.push_back(e.mirrored ? 1 : 0);
        tagSet.push_back(at);
    }
    Json tagSets = Json::array();
    for (const std::vector<std::string>& s : sets) {
        Json one = Json::array();
        for (const std::string& t : s) one.push_back(t);
        tagSets.push_back(one);
    }
    j["tagSets"] = tagSets;
    j["entries"] = Json{{"clip", clip}, {"frame", frame}, {"mirrored", mirror}, {"tagSet", tagSet}};
    Json features = Json::array();
    for (const MotionFeature& f : db.features)
        for (float v : f.flat()) features.push_back(rounded_number(v));
    j["features"] = features;
    return j;
}

Result<MotionDb> motion_db_from_json(const Json& json, std::string_view file) {
    if (!json.is_object()) return bad(file, "", "a motion database is a JSON object", "Make it with anim3d.motion_db.");
    if (!json.contains("format") || !json["format"].is_string() || json["format"].get<std::string>() != kMotionDbFormat)
        return bad(file, "/format",
                   "the format is " + (json.contains("format") ? json["format"].dump() : std::string("missing")) +
                       ", not \"" + kMotionDbFormat + "\"",
                   "Make the file with anim3d.motion_db (schemas/motiondb.schema.json).");
    MotionDb db;
    db.format = kMotionDbFormat;
    if (json.contains("rig")) {
        if (!json["rig"].is_string())
            return bad(file, "/rig", "`rig` must be a path string", "Example: \"assets/models/hero.rig.glb\".");
        db.rig = json["rig"].get<std::string>();
    }
    double rate = 0.0;
    if (!json.contains("rate") || !read_number(json["rate"], 5.0, 120.0, rate))
        return bad(file, "/rate", "`rate` must be a number from 5 to 120 (rows per second)",
                   "anim3d.motion_db writes 30.");
    db.rate = float(rate);

    if (!json.contains("clips") || !json["clips"].is_array() || json["clips"].empty())
        return bad(file, "/clips", "`clips` must be a list of at least one clip",
                   "Each is {path, hash, duration, loop}.");
    for (std::size_t i = 0; i < json["clips"].size(); ++i) {
        const Json& c = json["clips"][i];
        const std::string at = "/clips/" + std::to_string(i);
        if (!c.is_object() || !c.contains("path") || !c["path"].is_string() || !c.contains("hash") ||
            !c["hash"].is_string())
            return bad(file, at, "a clip is {path, hash, duration, loop}", "anim3d.motion_db writes them.");
        MotionDbClip clip;
        clip.path = c["path"].get<std::string>();
        clip.hash = c["hash"].get<std::string>();
        double dur = 0.0;
        if (!c.contains("duration") || !read_number(c["duration"], 0.0, 1e6, dur))
            return bad(file, at + "/duration", "`duration` must be a number of seconds", "Example: 1.2.");
        clip.duration = float(dur);
        if (c.contains("loop")) {
            if (!c["loop"].is_boolean())
                return bad(file, at + "/loop", "`loop` must be true or false",
                           "Build the database again with anim3d.motion_db.");
            clip.loop = c["loop"].get<bool>();
        }
        db.clips.push_back(std::move(clip));
    }

    if (!json.contains("scale") || !json["scale"].is_array() || json["scale"].size() != kMotionFeatureFloats)
        return bad(file, "/scale", std::format("`scale` must be a list of {} numbers", kMotionFeatureFloats),
                   "anim3d.motion_db writes the spread of every feature dimension.");
    for (std::size_t d = 0; d < kMotionFeatureFloats; ++d) {
        double v = 0.0;
        if (!read_number(json["scale"][d], 1e-9, 1e9, v))
            return bad(file, "/scale/" + std::to_string(d), "a scale is a positive number",
                       "Build the database again with anim3d.motion_db.");
        db.scale[d] = float(v);
    }

    std::vector<std::vector<std::string>> sets;
    if (json.contains("tagSets")) {
        if (!json["tagSets"].is_array())
            return bad(file, "/tagSets", "`tagSets` must be a list of lists of strings",
                       "Example: [[], [\"walk\"]]. The file is damaged or was edited by hand: build it again with "
                       "anim3d.motion_db.");
        for (std::size_t i = 0; i < json["tagSets"].size(); ++i) {
            const Json& s = json["tagSets"][i];
            if (!s.is_array())
                return bad(file, "/tagSets/" + std::to_string(i), "a tag set is a list of strings",
                           "Build the database again with anim3d.motion_db.");
            std::vector<std::string> one;
            for (std::size_t k = 0; k < s.size(); ++k) {
                if (!s[k].is_string())
                    return bad(file, "/tagSets/" + std::to_string(i) + "/" + std::to_string(k), "a tag is a string",
                               "Build the database again with anim3d.motion_db.");
                one.push_back(s[k].get<std::string>());
            }
            sets.push_back(std::move(one));
        }
    }

    if (!json.contains("entries") || !json["entries"].is_object())
        return bad(file, "/entries", "`entries` must be an object of parallel lists {clip, frame, mirrored, tagSet}",
                   "Build the database again with anim3d.motion_db.");
    const Json& ent = json["entries"];
    for (const char* key : {"clip", "frame", "mirrored", "tagSet"})
        if (!ent.contains(key) || !ent[key].is_array())
            return bad(file, std::string("/entries/") + key, std::string("`") + key + "` must be a list",
                       "Build the database again with anim3d.motion_db.");
    const std::size_t rows = ent["clip"].size();
    if (rows > kMaxMotionDbEntries)
        return bad(file, "/entries/clip",
                   std::format("{} entries, more than the {} a database holds", rows, kMaxMotionDbEntries),
                   "Build the database from fewer or shorter clips.");
    for (const char* key : {"frame", "mirrored", "tagSet"})
        if (ent[key].size() != rows)
            return bad(file, std::string("/entries/") + key,
                       std::format("{} items, but `clip` has {}", ent[key].size(), rows),
                       "The four lists have one item per entry.");
    if (!json.contains("features") || !json["features"].is_array())
        return bad(file, "/features", "`features` must be a flat list of numbers",
                   "Build the database again with anim3d.motion_db.");
    const std::uint64_t wanted = std::uint64_t(rows) * kMotionFeatureFloats;
    if (std::uint64_t(json["features"].size()) != wanted)
        return bad(file, "/features",
                   std::format("{} numbers, but {} entries need {} ({} each)", json["features"].size(), rows, wanted,
                               kMotionFeatureFloats),
                   "The file is damaged or was edited by hand: build it again with anim3d.motion_db.");
    db.entries.reserve(rows);
    db.features.reserve(rows);
    for (std::size_t i = 0; i < rows; ++i) {
        const std::string at = "/entries/";
        double clip = 0.0, frame = 0.0, tagSet = 0.0;
        if (!read_number(ent["clip"][i], 0.0, double(db.clips.size() - 1), clip) || clip != std::floor(clip))
            return bad(file, at + "clip/" + std::to_string(i),
                       std::format("not the index of one of the {} clips", db.clips.size()),
                       "The file is damaged or was edited by hand: build it again with anim3d.motion_db.");
        if (!read_number(ent["frame"][i], 0.0, 1e9, frame) || frame != std::floor(frame))
            return bad(file, at + "frame/" + std::to_string(i), "a frame is a whole number",
                       "Build the database again with anim3d.motion_db.");
        if (!ent["mirrored"][i].is_number() && !ent["mirrored"][i].is_boolean())
            return bad(file, at + "mirrored/" + std::to_string(i), "`mirrored` is 0 or 1",
                       "Build the database again with anim3d.motion_db.");
        if (!sets.empty()) {
            if (!read_number(ent["tagSet"][i], 0.0, double(sets.size() - 1), tagSet) || tagSet != std::floor(tagSet))
                return bad(file, at + "tagSet/" + std::to_string(i),
                           std::format("not the index of one of the {} tag sets", sets.size()),
                           "The file is damaged or was edited by hand: build it again with anim3d.motion_db.");
        }
        MotionDbEntry e;
        e.clip = std::uint32_t(clip);
        e.frame = std::uint32_t(frame);
        e.mirrored =
            ent["mirrored"][i].is_boolean() ? ent["mirrored"][i].get<bool>() : ent["mirrored"][i].get<double>() != 0.0;
        if (!sets.empty()) e.tags = sets[std::size_t(tagSet)];
        db.entries.push_back(std::move(e));
        std::array<float, kMotionFeatureFloats> flat{};
        for (std::size_t d = 0; d < kMotionFeatureFloats; ++d) {
            double v = 0.0;
            if (!read_number(json["features"][i * kMotionFeatureFloats + d], -1e9, 1e9, v))
                return bad(file, "/features/" + std::to_string(i * kMotionFeatureFloats + d),
                           "a feature is a finite number", "Build the database again with anim3d.motion_db.");
            flat[d] = float(v);
        }
        db.features.push_back(MotionFeature::from_flat(flat));
    }
    return db;
}

// ------------------------------------------------------------------------------------------------------------------ holes --

namespace {

std::size_t nearest(const float* bins, std::size_t n, float v) {
    std::size_t best = 0;
    for (std::size_t i = 1; i < n; ++i)
        if (std::fabs(v - bins[i]) < std::fabs(v - bins[best])) best = i;
    return best;
}

std::string bin_token(float v) {
    std::string s = std::format("{:g}", v);
    std::replace(s.begin(), s.end(), '.', 'p');
    return s;
}

}  // namespace

std::vector<MotionDbHole> find_motion_db_holes(const MotionDb& db) {
    constexpr std::size_t kS = kMotionDbSpeedBins.size(), kT = kMotionDbTurnBins.size();
    constexpr std::size_t kTurnZero = 3;
    std::array<std::array<std::size_t, kT>, kS> counts{};
    std::size_t starts = 0, stops = 0;
    const std::size_t rows = std::min(db.entries.size(), db.features.size());
    for (std::size_t i = 0; i < rows; ++i) {
        const MotionFeature& f = db.features[i];
        const float speed = std::sqrt(f.hips[0] * f.hips[0] + f.hips[2] * f.hips[2]);
        const float yaw = det::atan2(f.trajectory[10], f.trajectory[11]) * kToDegrees;
        const float rate = yaw / kMotionTrajectoryTimes[2];  // degrees per second
        const std::size_t sb = nearest(kMotionDbSpeedBins.data(), kS, speed);
        const std::size_t tb = nearest(kMotionDbTurnBins.data(), kT, rate);
        if (sb == 0 || tb == kTurnZero) ++counts[sb][tb];
        const float ahead = std::sqrt(f.trajectory[8] * f.trajectory[8] + f.trajectory[9] * f.trajectory[9]);
        if (sb == 0 && ahead >= 0.4f) ++starts;
        if (speed >= 1.0f && ahead <= 0.35f * speed * kMotionTrajectoryTimes[2]) ++stops;
    }

    const std::string stem = file_stem(db.rig.empty() ? std::string("rig") : db.rig);
    auto call = [&](const char* kind, Json params, const std::string& tag) {
        Json c = Json::object();
        c["rig"] = db.rig;
        c["kind"] = kind;
        c["params"] = std::move(params);
        c["out"] = "anim/" + stem + "_" + kind + (tag.empty() ? "" : "_" + tag) + ".anim.json";
        return c;
    };
    std::vector<MotionDbHole> holes;
    for (std::size_t s = 0; s < kS; ++s) {
        for (std::size_t t = 0; t < kT; ++t) {
            if (s > 0 && t != kTurnZero) continue;  // moving and turning at once: no generator makes it
            if (counts[s][t] >= kMotionDbHoleMinRows) continue;
            MotionDbHole hole;
            hole.speed = kMotionDbSpeedBins[s];
            hole.turn = kMotionDbTurnBins[t];
            if (s == 0 && t == kTurnZero) {
                hole.kind = "idle";
                hole.generateCall = call("idle", Json::object(), "");
            } else if (s == 0) {
                hole.kind = "turn";
                const float angle = kMotionDbTurnBins[t];
                hole.generateCall = call("turn", Json{{"angle", angle}, {"duration", 1.0}},
                                         std::string(angle > 0.0f ? "left" : "right") + bin_token(std::fabs(angle)));
            } else {
                // speed = strideLength x cadence: a walking cadence for the slow bin, running ones for the others
                const bool walk = s == 1;
                const double cadence = walk ? 0.9 : (s == 2 ? 1.45 : 1.8);
                hole.kind = walk ? "walk" : "run";
                hole.generateCall =
                    call(hole.kind.c_str(),
                         Json{{"strideLength", round_to(double(hole.speed) / cadence, 1e4)}, {"cadence", cadence}},
                         bin_token(hole.speed));
            }
            holes.push_back(std::move(hole));
        }
    }
    if (starts < kMotionDbHoleMinRows) {
        MotionDbHole hole;
        hole.kind = "start";
        hole.speed = 0.0f;
        hole.note =
            "Rows that stand still and are about to walk are missing. No generator makes a start: import a clip that "
            "goes from standing to walking (anim3d.clean turns a glTF animation into one) or key one with a root "
            "translation (anim3d.create, anim3d.set_keys).";
        holes.push_back(std::move(hole));
    }
    if (stops < kMotionDbHoleMinRows) {
        MotionDbHole hole;
        hole.kind = "stop";
        hole.speed = kMotionDbSpeedBins[1];
        hole.note =
            "Rows that slow down to a halt are missing. No generator makes a stop: import a clip that goes from "
            "walking to standing (anim3d.clean turns a glTF animation into one) or key one with a root translation "
            "(anim3d.create, anim3d.set_keys).";
        holes.push_back(std::move(hole));
    }
    return holes;
}

}  // namespace fa
