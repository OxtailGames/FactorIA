#include "fa/scene/motion_match.h"

#include <algorithm>
#include <array>
#include <atomic>
#include <cctype>
#include <cmath>
#include <cstdlib>
#include <filesystem>
#include <format>
#include <limits>
#include <map>
#include <mutex>
#include <string>
#include <tuple>
#include <vector>

#include "fa/core/det_math.h"
#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/animation.h"
#include "fa/scene/components.h"
#include "fa/scene/ik3d.h"
#include "fa/scene/rig3d.h"

#include "anim_layers_runtime.h"

namespace fa {

// ============================================================================================================ the search ===

namespace {

constexpr float kInf = std::numeric_limits<float>::infinity();
constexpr std::size_t kTrajectoryEnd = kMotionTrajectoryFloats;
constexpr std::size_t kFeetEnd = kMotionTrajectoryFloats + kMotionFeetFloats;

// The query and the scale laid out like MotionFeature::flat(), and the weights already divided by the size of their part.
struct Norm {
    std::array<float, kMotionFeatureFloats> q{};
    std::array<float, kMotionFeatureFloats> inv{};
    float wTrajectory = 0.0f, wFeet = 0.0f, wHips = 0.0f;
};

// A weight that is not a number counts 1 (the default); a negative one counts 0 (the part is ignored) and one above 1,000,000 counts that.
float clean_weight(float w) {
    if (!std::isfinite(w)) return 1.0f;  // a number that is not one counts as the default, never as a NaN cost
    return std::clamp(w, 0.0f, 1.0e6f);
}

float sum_sq(const float* f, const float* q, const float* inv, std::size_t n) {
    float s = 0.0f;
    for (std::size_t i = 0; i < n; ++i) {
        const float d = (f[i] - q[i]) * inv[i];
        s += d * d;
    }
    return s;
}

// The weighted cost of a row, part by part; stops as soon as the running total reaches `limit` (the value returned is then >= limit and
// the parts after it are not weighed).
float row_cost(const MotionFeature& f, const Norm& n, float limit, float* parts) {
    float t = n.wTrajectory > 0.0f
                  ? n.wTrajectory * sum_sq(f.trajectory.data(), n.q.data(), n.inv.data(), kTrajectoryEnd)
                  : 0.0f;
    float total = t;
    if (parts) parts[0] = t;
    if (total >= limit) return total;
    const float ft = n.wFeet > 0.0f ? n.wFeet * sum_sq(f.feet.data(), n.q.data() + kTrajectoryEnd,
                                                       n.inv.data() + kTrajectoryEnd, kMotionFeetFloats)
                                    : 0.0f;
    total += ft;
    if (parts) parts[1] = ft;
    if (total >= limit) return total;
    const float h = n.wHips > 0.0f ? n.wHips * sum_sq(f.hips.data(), n.q.data() + kFeetEnd, n.inv.data() + kFeetEnd,
                                                      kMotionHipsFloats)
                                   : 0.0f;
    total += h;
    if (parts) parts[2] = h;
    return total;
}

Norm make_norm(const MotionDb& db, const MotionFeature& query, const MotionWeights& weights) {
    Norm n;
    const std::array<float, kMotionFeatureFloats> flat = query.flat();
    for (std::size_t d = 0; d < kMotionFeatureFloats; ++d) {
        n.q[d] = std::isfinite(flat[d]) ? flat[d] : 0.0f;
        const float s = db.scale[d];
        n.inv[d] = std::isfinite(s) && s > 1.0e-9f ? 1.0f / s : 1.0f;
    }
    n.wTrajectory = clean_weight(weights.trajectory) / float(kMotionTrajectoryFloats);
    n.wFeet = clean_weight(weights.feet) / float(kMotionFeetFloats);
    n.wHips = clean_weight(weights.hips) / float(kMotionHipsFloats);
    return n;
}

}  // namespace

MotionMatch motion_match_search(const MotionDb& db, const MotionFeature& query, const MotionWeights& weights,
                                const MotionSearchOptions& options) {
    MotionMatch out;
    const std::size_t rows = std::min(db.entries.size(), db.features.size());
    if (rows == 0) return out;
    const Norm norm = make_norm(db, query, weights);
    const float rate = std::isfinite(db.rate) && db.rate > 0.0f ? db.rate : kMotionDbRate;
    const float stay = std::isfinite(options.stayFactor) ? std::clamp(options.stayFactor, 0.0f, 1.0f) : 1.0f;
    const std::size_t current = options.current && *options.current >= 0 && std::size_t(*options.current) < rows
                                    ? std::size_t(*options.current)
                                    : rows;  // `rows` = none

    // A row can be chosen when its clip exists, it is on an allowed side and a clip that does not loop has time left in it.
    auto eligible = [&](std::size_t i) {
        const MotionDbEntry& e = db.entries[i];
        if (e.clip >= db.clips.size()) return false;
        if (e.mirrored && !options.allowMirrored) return false;
        const MotionDbClip& clip = db.clips[e.clip];
        if (!clip.loop && options.playableSeconds > 0.0f &&
            clip.duration - float(e.frame) / rate < options.playableSeconds)
            return false;
        return true;
    };

    float best = kInf;
    std::size_t bestIndex = rows;
    if (current < rows) {
        const float cost = row_cost(db.features[current], norm, kInf, nullptr);
        if (std::isfinite(cost)) {
            out.currentTotal = cost;
            if (eligible(current)) {
                best = cost * stay;
                bestIndex = current;
                ++out.rows;
            }
        }
    }
    const MotionDbEntry* cur = current < rows ? &db.entries[current] : nullptr;
    for (std::size_t i = 0; i < rows; ++i) {
        if (i == current || !eligible(i)) continue;
        const MotionDbEntry& e = db.entries[i];
        if (cur && e.clip == cur->clip && e.mirrored == cur->mirrored) {
            const std::int64_t gap = std::int64_t(e.frame) - std::int64_t(cur->frame);
            if (std::llabs(gap) <= std::int64_t(std::max(options.neighbourFrames, 0))) continue;
        }
        ++out.rows;
        const float cost = row_cost(db.features[i], norm, best, nullptr);
        if (cost < best) {  // strictly: of equal rows the lowest index (or the one playing) stays
            best = cost;
            bestIndex = i;
        }
    }
    if (bestIndex >= rows) return out;
    float parts[3] = {0.0f, 0.0f, 0.0f};
    const float total = row_cost(db.features[bestIndex], norm, kInf, parts);
    out.index = int(bestIndex);
    out.trajectory = parts[0];
    out.feet = parts[1];
    out.hips = parts[2];
    out.total = total;
    return out;
}

MotionMatch motion_match_search(const MotionDb& db, const MotionFeature& query, const MotionWeights& weights,
                                std::optional<int> current) {
    MotionSearchOptions options;
    options.current = current;
    return motion_match_search(db, query, weights, options);
}

// ========================================================================================================= the database ===

namespace {

constexpr double kDbRecheckSeconds = 1.0;  // engine time between two looks at a database file's size and time
// A file time within this of the moment the file was read may still be the time of a later write of the same size: FAT keeps 2 s.
constexpr std::int64_t kDbRacyNs = 3'000'000'000;
constexpr double kNeverChecked = -1.0e30;

struct DbCacheEntry {
    std::int64_t mtime = -1, size = -1;
    std::shared_ptr<const MotionDb> db;
    std::uint64_t generation = 0;
    std::uint64_t hash = 0;  // FNV-1a of the text that was parsed: what a generation is a number for
    bool racy = false;       // read so soon after its time that a same-sized rewrite could still have the same time
    double checkedAt = kNeverChecked;  // engine time of the last look at the file
};
std::mutex g_dbMutex;
std::map<std::string, DbCacheEntry>& db_cache() {
    static std::map<std::string, DbCacheEntry> cache;
    return cache;
}
std::atomic<std::uint64_t> g_dbGeneration{0};
std::atomic<std::uint64_t> g_dbChecks{0};
std::atomic<std::uint64_t> g_dbReads{0};

std::uint64_t hash_text(std::string_view text) {
    std::uint64_t h = 14695981039346656037ull;
    for (char ch : text) h = (h ^ std::uint64_t(static_cast<unsigned char>(ch))) * 1099511628211ull;
    return h;
}
// The host clock is read here only to decide whether a file must be read again to compare its content; what the matcher plays never
// depends on it (the content hash decides).
bool racy_file_time(std::int64_t mtime) {
    // A file system that gives no time (-1: the assets of an Android package never change) has nothing to be racy about.
    if (mtime < 0) return false;
    const std::int64_t now = fs::file_time_ns(std::filesystem::file_time_type::clock::now());
    return now - mtime < kDbRacyNs &&
           mtime - now < kDbRacyNs;  // written lately, or stamped in the future (a clock set back)
}

}  // namespace

MotionDbCacheStats motion_db_cache_stats() { return {g_dbChecks.load(), g_dbReads.load()}; }

Result<std::shared_ptr<const MotionDb>> load_motion_db(std::string_view pathView, std::uint64_t* generation,
                                                       double engineTime) {
    const std::string path(pathView);
    const bool timed = std::isfinite(engineTime) && engineTime >= 0.0;
    DbCacheEntry cached;
    bool have = false;
    {
        std::lock_guard lock(g_dbMutex);
        auto it = db_cache().find(path);
        if (it != db_cache().end()) {
            have = true;
            cached = it->second;
            if (timed && engineTime >= cached.checkedAt && engineTime - cached.checkedAt < kDbRecheckSeconds) {
                if (generation) *generation = cached.generation;
                return cached.db;
            }
        }
    }
    g_dbChecks.fetch_add(1);
    const std::int64_t mtime = fs::modified_time(path), size = fs::file_size(path);
    if (have && cached.mtime == mtime && cached.size == size && !cached.racy) {
        if (timed) {
            std::lock_guard lock(g_dbMutex);
            auto it = db_cache().find(path);
            if (it != db_cache().end() && it->second.generation == cached.generation) it->second.checkedAt = engineTime;
        }
        if (generation) *generation = cached.generation;
        return cached.db;
    }
    g_dbReads.fetch_add(1);
    auto text = fs::read_text(path);
    if (!text)
        return make_error(path + ": cannot read the motion database: " + text.error().message,
                          "A motion database is the *.motiondb.json that anim3d.motion_db writes next to the clips.");
    const std::uint64_t hash = hash_text(*text);
    const bool racy = racy_file_time(mtime);
    if (have &&
        cached.hash == hash) {  // written again with the same content: the rows are still the ones of this generation
        std::lock_guard lock(g_dbMutex);
        auto it = db_cache().find(path);
        if (it != db_cache().end() && it->second.generation == cached.generation) {
            it->second.mtime = mtime;
            it->second.size = size;
            it->second.racy = racy;
            if (timed) it->second.checkedAt = engineTime;
        }
        if (generation) *generation = cached.generation;
        return cached.db;
    }
    auto json = parse_json(*text, path);
    if (!json) return json.error();
    auto db = motion_db_from_json(*json, path);
    if (!db) return db.error();
    auto shared = std::make_shared<const MotionDb>(std::move(*db));
    const std::uint64_t gen = ++g_dbGeneration;
    {
        std::lock_guard lock(g_dbMutex);
        db_cache()[path] = DbCacheEntry{mtime, size, shared, gen, hash, racy, timed ? engineTime : kNeverChecked};
    }
    if (generation) *generation = gen;
    return shared;
}

void clear_motion_db_cache() {
    std::lock_guard lock(g_dbMutex);
    db_cache().clear();
}

// ========================================================================================================= the matcher ===

namespace {

constexpr float kRootTravelMinSpeed = 0.05f;  // the rule of the builder: below this a clip's root stays in place
constexpr float kTurnHorizon =
    0.6f;  // seconds the wanted facing is assumed to take to be reached (the last trajectory sample)
constexpr float kStayFactor = 0.95f;  // the playing row wins unless another is 5% cheaper
// A trajectory cost of the playing row above this: it no longer goes where the character is asked to, so the stay factor and the feet
// term do not protect it (the generated idle against a wanted 1.4 m/s costs 0.41, a row that goes where it is asked about 0).
constexpr float kLostCost = 0.25f;
constexpr float kRetargetCost = 2.0f;    // a trajectory cost of the playing row above this searches at once
constexpr float kMinSearchGap = 0.016f;  // the soonest an early search may follow the last
constexpr float kMinSpeed = 0.1f;  // metres per second under which the wanted velocity does not turn the character

float wrap_pi(float a) {
    if (!std::isfinite(a)) return 0.0f;
    while (a > kPi) a -= kTau;
    while (a <= -kPi) a += kTau;
    return a;
}
float yaw_of(Vec3 forward) {
    return forward.x * forward.x + forward.z * forward.z > 1e-10f ? det::atan2(forward.x, forward.z) : 0.0f;
}
// v turned by `yaw` about +Y (forward +Z goes towards +X).
Vec3 rotate_yaw(Vec3 v, float yaw) {
    const float c = det::cos(yaw), s = det::sin(yaw);
    return {c * v.x + s * v.z, v.y, -s * v.x + c * v.z};
}
float finite_or(float v, float fallback) { return std::isfinite(v) ? v : fallback; }

struct RootFrame {
    Vec3 pos{0, 0, 0};  // model space
    float yaw = 0.0f;   // radians
};

// What one database clip is for the model that plays it: the clip bound to the bones and how its root travels (the same rule as the
// builder: a clip whose root moves keeps its own motion, one that stays in place but names a groundSpeed travels along its heading).
struct ClipRoot {
    RootFrame start, end;
    Vec3 disp{0, 0, 0};     // end - start, in the model's space (the clip's own axes, not turned by the start heading)
    float cycleYaw = 0.0f;  // the turn from start to end
};
struct ClipInfo {
    std::shared_ptr<const Anim3DClip> clip;
    Anim3DBinding binding;
    float duration = 0.0f;
    bool loop = true;
    bool synthetic = false;  // the root's travel is the groundSpeed along the heading
    float groundSpeed = 0.0f;
    Vec3 travel{0, 0, 1};  // the direction of groundSpeed (mirrored rows mirror it)
    ClipRoot root[2];      // as made, mirrored
    // Where each foot rests on the ground (the clip's contacts): [mirrored][foot]. `known` is false when the clip lists no contact for
    // that foot's bone, and the foot is then never pinned (nothing says when it is planted).
    struct Stance {
        bool known = false;
        std::vector<std::pair<float, float>> spans;  // seconds; from > to wraps through the end of a looping clip
    };
    Stance stance[2][2];
};

// The bones of one leg that the foot lock solves.
struct LegBones {
    int thigh = -1, shin = -1, foot = -1;
    bool ok() const { return thigh >= 0 && shin >= 0 && foot >= 0; }
};

}  // namespace

// The database, its clips and the bookkeeping that follows from the model it plays on. Never changed once built.
struct MotionMatcherCache {
    bool ok = false;
    std::string error;
    std::string path;
    std::uint64_t gen = 0;
    std::shared_ptr<const MotionDb> db;
    std::shared_ptr<const SkeletonAsset> skeleton;
    Pose rest;
    int rootNode = -1;
    std::vector<int> partner;  // per node: the bone on the other side of the body (itself for a bone on the mid plane)
    std::array<LegBones, 2> legs;  // left, right
    std::vector<ClipInfo> clips;
    std::vector<std::uint32_t> order;  // the rows sorted by (clip, mirrored, frame)
};

namespace {

// The row at (clip, side, frame), else the closest frame of that clip and side; -1 when the clip has no row on that side.
int row_at(const MotionMatcherCache& c, std::uint32_t clip, bool mirrored, long frame) {
    const MotionDb& db = *c.db;
    auto key_of = [&](std::uint32_t i) {
        const MotionDbEntry& e = db.entries[i];
        return std::tuple<std::uint32_t, bool, std::uint32_t>(e.clip, e.mirrored, e.frame);
    };
    const std::uint32_t f = std::uint32_t(std::clamp(frame, 0L, 2000000000L));
    const std::tuple<std::uint32_t, bool, std::uint32_t> want(clip, mirrored, f);
    auto it = std::lower_bound(
        c.order.begin(), c.order.end(), want,
        [&](std::uint32_t i, const std::tuple<std::uint32_t, bool, std::uint32_t>& k) { return key_of(i) < k; });
    auto same_group = [&](std::vector<std::uint32_t>::const_iterator p) {
        if (p == c.order.end()) return false;
        const MotionDbEntry& e = db.entries[*p];
        return e.clip == clip && e.mirrored == mirrored;
    };
    const bool hi = same_group(it);
    const bool lo = it != c.order.begin() && same_group(it - 1);
    if (!hi && !lo) return -1;
    if (hi && !lo) return int(*it);
    if (!hi) return int(*(it - 1));
    const std::uint32_t a = db.entries[*(it - 1)].frame, b = db.entries[*it].frame;
    return (f - a) <= (b - f) ? int(*(it - 1)) : int(*it);  // the lower frame keeps a tie
}

// The pose as the other side of the body would have it (the rule of anim3d.mirror_pose with `from` = swap): every bone takes the
// mirrored offset of its partner from the rest pose. `out` is written whole and must not be `p`.
void mirror_pose_into(const MotionMatcherCache& c, const Pose& p, Pose& out) {
    out = p;
    const Pose& rest = c.rest;
    const std::size_t n = std::min(p.rotation.size(), c.partner.size());
    for (std::size_t i = 0; i < n; ++i) {
        const std::size_t s = std::size_t(c.partner[i]);
        const Quat delta = normalize(rest.rotation[s].conjugate() * p.rotation[s]);
        out.rotation[i] = normalize(rest.rotation[i] * Quat{delta.x, -delta.y, -delta.z, delta.w});
        const Vec3 off = p.translation[s] - rest.translation[s];
        out.translation[i] = rest.translation[i] + Vec3{-off.x, off.y, off.z};
        const Vec3 r = rest.scale[s], sc = p.scale[s];
        out.scale[i] = {r.x != 0.0f ? sc.x / r.x * rest.scale[i].x : rest.scale[i].x,
                        r.y != 0.0f ? sc.y / r.y * rest.scale[i].y : rest.scale[i].y,
                        r.z != 0.0f ? sc.z / r.z * rest.scale[i].z : rest.scale[i].z};
    }
}

// The buffers one step reuses (a step makes no allocation of its own once they have grown): the matcher runs on one thread.
struct Scratch {
    Pose pose, other;
    PoseFrame frame;
};
Scratch& scratch() {
    static thread_local Scratch s;
    return s;
}

// The clip at `time` on the model, mirrored when asked, written into `pose` (its buffers are reused); `raw` is where its root is before the
// travel is taken out and `frame` the global frames of the pose.
void raw_pose_into(const MotionMatcherCache& c, const ClipInfo& ci, bool mirrored, float time, RootFrame& raw,
                   PoseFrame& frame, Pose& pose, Pose& other) {
    pose = c.rest;
    sample_anim3d(*ci.clip, ci.binding, *c.skeleton, time, pose);
    if (mirrored) {
        mirror_pose_into(c, pose, other);
        std::swap(pose, other);
    }
    refresh_frame(*c.skeleton, pose, frame);
    raw = RootFrame{};
    if (c.rootNode >= 0) {
        raw.pos = frame.pos[std::size_t(c.rootNode)];
        raw.yaw = yaw_of(frame.rot[std::size_t(c.rootNode)].rotate({0.0f, 0.0f, 1.0f}));
    }
}

// Where the clip's root is at `time` (the pose itself is not kept).
RootFrame raw_root(const MotionMatcherCache& c, const ClipInfo& ci, bool mirrored, float time) {
    Scratch& s = scratch();
    RootFrame raw;
    raw_pose_into(c, ci, mirrored, time, raw, s.frame, s.pose, s.other);
    return raw;
}

// The pose the character shows for a row, written into `pose`: the root keeps where its clip starts on the ground and its heading (and,
// with `full`, its height), so the entity carries the travel and the turn (Animator.rootMotion), as an Animator with root motion on shows
// its clips.
void source_pose_into(const MotionMatcherCache& c, const MotionDbEntry& e, float time, RootMotionMode mode,
                      Pose& pose) {
    const ClipInfo& ci = c.clips[e.clip];
    Scratch& s = scratch();
    RootFrame raw;
    raw_pose_into(c, ci, e.mirrored, time, raw, s.frame, pose, s.other);
    if (c.rootNode < 0) return;
    const PoseFrame& frame = s.frame;
    const RootFrame& start = ci.root[e.mirrored ? 1 : 0].start;
    const std::size_t root = std::size_t(c.rootNode);
    const int parent = c.skeleton->nodes[root].parent;
    Vec3 parentPos{0, 0, 0};
    Quat parentRot{};
    if (parent >= 0) {
        parentPos = frame.pos[std::size_t(parent)];
        parentRot = frame.rot[std::size_t(parent)];
    }
    const Vec3 wanted{start.pos.x, mode == RootMotionMode::Full ? start.pos.y : raw.pos.y, start.pos.z};
    const float turn = start.yaw - raw.yaw;
    const Quat yawBack{0.0f, det::sin(turn * 0.5f), 0.0f, det::cos(turn * 0.5f)};
    pose.translation[root] = parent >= 0 ? parentRot.conjugate().rotate(wanted - parentPos) : wanted;
    pose.rotation[root] = normalize(parentRot.conjugate() * (yawBack * frame.rot[root]));
}
Pose source_pose(const MotionMatcherCache& c, const MotionDbEntry& e, float time, RootMotionMode mode) {
    Pose pose;
    source_pose_into(c, e, time, mode, pose);
    return pose;
}

// The movement of the character from `t0` to `t0 + consumed` of the clip (model units, radians), in the frame of the entity at t0. The
// visible pose keeps the root's heading at the clip's start (`start.yaw`) and the entity carries the clip's turn since, so a movement
// seen in the clip's own axes is turned back by that turn: a clip that starts facing -Z and walks along -Z moves the entity along its
// own -Z, the way the pose faces. Every branch follows this one rule.
Vec3 synthetic_travel(const ClipInfo& ci, bool mirrored) {
    return {mirrored ? -ci.travel.x : ci.travel.x, 0.0f, ci.travel.z};
}
struct RootStep {
    Vec3 d{0, 0, 0};
    float yaw = 0.0f;
};
RootStep root_step(const MotionMatcherCache& c, const MotionDbEntry& e, float t0, float consumed, RootMotionMode mode) {
    RootStep out;
    const ClipInfo& ci = c.clips[e.clip];
    if (c.rootNode < 0 || !(consumed > 0.0f) || !(ci.duration > 0.0f)) return out;
    const ClipRoot& root = ci.root[e.mirrored ? 1 : 0];
    if (ci.loop) {
        // A looping clip travels and turns at the steady rate of its cycle (a walking hip's sway stays in the pose). The cycle's chord
        // (`disp`, in the clip's own axes, not turned by the start heading: the pose keeps that heading) is spread over the cycle and
        // turned back by what the clip has turned since its start, as the entity carries that turn: seen from the world it is a
        // straight line along the chord, whatever the turn, and a clip that turns not at all moves the entity along the chord.
        const float frac = consumed / ci.duration;
        if (ci.synthetic)
            out.d = rotate_yaw(synthetic_travel(ci, e.mirrored) * (ci.groundSpeed * consumed), root.start.yaw);
        else
            out.d = rotate_yaw(root.disp * frac, 0.0f - root.cycleYaw * (t0 / ci.duration));
        out.yaw = root.cycleYaw * frac;
    } else {
        const RootFrame a = raw_root(c, ci, e.mirrored, t0);
        const RootFrame b = raw_root(c, ci, e.mirrored, std::min(t0 + consumed, ci.duration));
        out.yaw = wrap_pi(b.yaw - a.yaw);
        if (ci.synthetic)  // the root stays in place and its speed is the clip's: along the heading the pose faces
            out.d = rotate_yaw(synthetic_travel(ci, e.mirrored) * (ci.groundSpeed * consumed), root.start.yaw);
        else
            out.d = rotate_yaw(b.pos - a.pos, 0.0f - wrap_pi(a.yaw - root.start.yaw));
    }
    if (mode != RootMotionMode::Full) out.d.y = 0.0f;
    return out;
}

std::string lower_name(const std::string& s) {
    std::string out = s;
    for (char& ch : out) ch = char(std::tolower(static_cast<unsigned char>(ch)));
    return out;
}

// The name of the bone on the other side of the body, "" when the name marks no side. The side is a word or a letter, in any case: at
// the end after `_`, `.` or `-` (arm_l, Arm.R, Hand_Left) or at the start (LeftArm, left_arm, mixamorig:RightLeg). The other name keeps
// the case style of the one it comes from (ARM_L gives ARM_R, LeftArm gives RightArm).
std::string other_side_name(const std::string& name) {
    auto styled = [](const std::string& original, const char* word) {
        std::string out = word;
        const bool allUpper = std::all_of(original.begin(), original.end(),
                                          [](char ch) { return std::isupper(static_cast<unsigned char>(ch)) != 0; });
        if (allUpper) {
            for (char& ch : out) ch = char(std::toupper(static_cast<unsigned char>(ch)));
        } else if (std::isupper(static_cast<unsigned char>(original[0]))) {
            out[0] = char(std::toupper(static_cast<unsigned char>(out[0])));
        }
        return out;
    };
    const std::string lower = lower_name(name);
    struct Side {
        const char* word;
        const char* other;
    };
    static constexpr Side kSides[] = {{"left", "right"}, {"right", "left"}, {"l", "r"}, {"r", "l"}};
    for (const Side& side : kSides) {  // at the end, after a separator
        const std::size_t n = std::char_traits<char>::length(side.word);
        if (name.size() <= n + 1 || !lower.ends_with(side.word)) continue;
        const char sep = name[name.size() - n - 1];
        if (sep != '_' && sep != '.' && sep != '-') continue;
        const std::string tail = name.substr(name.size() - n);
        return name.substr(0, name.size() - n) + styled(tail, side.other);
    }
    const std::size_t colon = name.find_last_of(":|");  // a namespace in front of the name (mixamorig:LeftArm)
    const std::size_t start = colon == std::string::npos ? 0 : colon + 1;
    for (const Side& side : kSides) {  // at the start, as a word: left_arm, LeftArm
        const std::size_t n = std::char_traits<char>::length(side.word);
        if (n == 1 || name.size() <= start + n || lower.compare(start, n, side.word) != 0) continue;
        const char next = name[start + n];
        if (std::islower(static_cast<unsigned char>(next))) continue;  // "leftover", "rightarm": not a marked side
        const std::string head = name.substr(start, n);
        return name.substr(0, start) + styled(head, side.other) + name.substr(start + n);
    }
    return {};
}

// The first bone of the rig's chain `role` on `side`, -1 when the rig has none.
int chain_first(const Rig3D& rig, const char* role, const char* side) {
    const std::vector<int> bones = rig.chain(role, side);
    return bones.empty() ? -1 : bones.front();
}

// The model's root bone: the rig's `root` role, else a bone called hips or pelvis, else the first joint of the skin (the rule of the
// Animator's root motion, which builds the database's rows the same way).
int find_root_node(const SkeletonAsset& sk) {
    const Rig3D rig = make_rig3d(sk, 0);
    int node = rig.hasRoles ? rig.find_role("root", 0, "") : -1;
    for (std::size_t i = 0; node < 0 && i < sk.nodes.size(); ++i) {
        const std::string lower = lower_name(sk.nodes[i].name);
        if (lower.ends_with("hips") || lower.ends_with("pelvis")) node = int(i);
    }
    if (node < 0 && !sk.skins.empty() && !sk.skins[0].joints.empty()) node = sk.skins[0].joints[0];
    return node;
}

std::shared_ptr<const MotionMatcherCache>
failed_cache(const std::string& path, const std::shared_ptr<const SkeletonAsset>& sk, std::string error) {
    auto c = std::make_shared<MotionMatcherCache>();
    c->path = path;
    c->skeleton = sk;
    c->error = std::move(error);
    return c;
}

std::shared_ptr<const MotionMatcherCache> make_cache(const std::string& path,
                                                     const std::shared_ptr<const SkeletonAsset>& sk, std::uint64_t gen,
                                                     const std::shared_ptr<const MotionDb>& loaded) {
    const MotionDb& db = *loaded;
    if (db.entries.empty() || db.features.size() != db.entries.size() || db.clips.empty())
        return failed_cache(path, sk, path + ": the motion database has no rows. Make it with anim3d.motion_db.");
    if (!(std::isfinite(db.rate) && db.rate >= 5.0f && db.rate <= 120.0f))
        return failed_cache(path, sk, path + " /rate: the rows' rate must be 5 to 120 per second");
    for (std::size_t i = 0; i < db.entries.size(); ++i)
        if (db.entries[i].clip >= db.clips.size())
            return failed_cache(path, sk,
                                std::format("{} /entries/clip/{}: the row names clip {}, but the database has {} clips",
                                            path, i, db.entries[i].clip, db.clips.size()));
    auto c = std::make_shared<MotionMatcherCache>();
    c->path = path;
    c->gen = gen;
    c->db = loaded;
    c->skeleton = sk;
    c->rest = rest_pose(*sk);
    c->rootNode = find_root_node(*sk);
    c->partner.resize(sk->nodes.size());
    for (std::size_t i = 0; i < sk->nodes.size(); ++i) {
        int partner = int(i);
        if (const std::string other = other_side_name(sk->nodes[i].name); !other.empty()) {
            const int found = sk->find_node(other);
            if (found >= 0) partner = found;
        }
        c->partner[i] = partner;
    }
    {
        const Rig3D rig = make_rig3d(*sk, 0);
        for (int side = 0; side < 2 && rig.hasRoles; ++side) {
            const char* name = side == 0 ? "l" : "r";
            LegBones leg{chain_first(rig, "thigh", name), chain_first(rig, "shin", name),
                         chain_first(rig, "foot", name)};
            if (leg.ok() && sk->nodes[std::size_t(leg.shin)].parent == leg.thigh &&
                sk->nodes[std::size_t(leg.foot)].parent == leg.shin)
                c->legs[std::size_t(side)] = leg;
        }
    }
    // Every clip of the database must load, so no row points at a pose that cannot be made.
    c->clips.resize(db.clips.size());
    for (std::size_t k = 0; k < db.clips.size(); ++k) {
        auto clip = load_anim3d(db.clips[k].path);
        if (!clip)
            return failed_cache(path, sk,
                                std::format("{} /clips/{}: the clip '{}' does not load ({}). Build the database again "
                                            "with anim3d.motion_db, or restore the clip.",
                                            path, k, db.clips[k].path, clip.error().message));
        ClipInfo& ci = c->clips[k];
        ci.clip = *clip;
        ci.binding = bind_anim3d(*ci.clip, *sk);
        ci.duration = ci.clip->duration;
        ci.loop = ci.clip->loop;
        ci.groundSpeed =
            ci.clip->groundSpeed > 0.0f && std::isfinite(ci.clip->groundSpeed) ? ci.clip->groundSpeed : 0.0f;
        ci.travel = anim3d_ground_direction(*ci.clip);
        if (!(ci.duration > 0.0f) || !std::isfinite(ci.duration))
            return failed_cache(path, sk,
                                std::format("{} /clips/{}: the clip '{}' has no length", path, k, db.clips[k].path));
        for (int side = 0; side < 2; ++side) {
            ClipRoot& r = ci.root[side];
            r.start = raw_root(*c, ci, side == 1, 0.0f);
            r.end = raw_root(*c, ci, side == 1, ci.duration);
            r.disp = r.end.pos - r.start.pos;
            r.cycleYaw = wrap_pi(r.end.yaw - r.start.yaw);
        }
        for (int side = 0; side < 2; ++side)
            for (int foot = 0; foot < 2; ++foot) {
                const LegBones& leg = c->legs[std::size_t(foot)];
                if (!leg.ok()) continue;
                // a mirrored row shows the pose of the other foot's bone on this one
                const int bone = side == 0 ? leg.foot : c->partner[std::size_t(leg.foot)];
                ClipInfo::Stance& st = ci.stance[side][foot];
                for (const Anim3DContact& contact : ci.clip->contacts)
                    if (contact.bone == sk->nodes[std::size_t(bone)].name) {
                        st.known = true;
                        st.spans.emplace_back(contact.from, contact.to);
                    }
            }
        // Whether the clip really travels is the same for both sides; the as-made side decides.
        const Vec3 d = ci.root[0].disp;
        const bool real = std::sqrt(d.x * d.x + d.z * d.z) >= kRootTravelMinSpeed * ci.duration;
        ci.synthetic = !real && ci.groundSpeed > 0.0f;
    }
    c->order.resize(db.entries.size());
    for (std::size_t i = 0; i < c->order.size(); ++i) c->order[i] = std::uint32_t(i);
    std::sort(c->order.begin(), c->order.end(), [&](std::uint32_t a, std::uint32_t b) {
        const MotionDbEntry &x = db.entries[a], &y = db.entries[b];
        return std::tuple(x.clip, x.mirrored, x.frame, a) < std::tuple(y.clip, y.mirrored, y.frame, b);
    });
    c->ok = true;
    return c;
}

// The caches that are alive, by (database path, model): matchers of the same database on the same model (a crowd of one character) use
// one. A cache that no matcher holds any more is gone; the entry stays until the next sweep.
std::mutex g_cacheMutex;
std::map<std::pair<std::string, const SkeletonAsset*>, std::weak_ptr<const MotionMatcherCache>>& shared_caches() {
    static std::map<std::pair<std::string, const SkeletonAsset*>, std::weak_ptr<const MotionMatcherCache>> caches;
    return caches;
}

std::shared_ptr<const MotionMatcherCache> build_cache(const std::string& path,
                                                      const std::shared_ptr<const SkeletonAsset>& sk) {
    std::uint64_t gen = 0;
    auto loaded = load_motion_db(path, &gen);
    if (!loaded) return failed_cache(path, sk, loaded.error().to_string());
    const std::pair<std::string, const SkeletonAsset*> key(path, sk.get());
    {
        std::lock_guard lock(g_cacheMutex);
        auto it = shared_caches().find(key);
        if (it != shared_caches().end())
            if (auto alive = it->second.lock(); alive && alive->gen == gen && alive->skeleton == sk) return alive;
    }
    std::shared_ptr<const MotionMatcherCache> made = make_cache(path, sk, gen, *loaded);
    if (made->ok) {
        std::lock_guard lock(g_cacheMutex);
        auto& caches = shared_caches();
        for (auto it = caches.begin(); it != caches.end();)
            it = it->second.expired() ? caches.erase(it) : std::next(it);
        caches[key] = made;
    }
    return made;
}

// The weight of the offsets left by a jump: 1 at the jump, 0 after `blendTime`, with no speed at either end (a quintic).
float blend_weight(float elapsed, float blendTime) {
    if (!(blendTime > 0.0f)) return 0.0f;
    const float x = std::clamp(elapsed / blendTime, 0.0f, 1.0f);
    return 1.0f - x * x * x * (10.0f - 15.0f * x + 6.0f * x * x);
}

void apply_offsets(Pose& pose, const MotionMatcherRuntime& rt, float w) {
    const std::size_t n = std::min({pose.translation.size(), rt.offsetPosition.size(), rt.offsetRotation.size()});
    if (n == 0 || w <= 0.0f) return;
    for (std::size_t i = 0; i < n; ++i) {
        pose.translation[i] = pose.translation[i] + rt.offsetPosition[i] * w;
        pose.rotation[i] = normalize(slerp(Quat{}, rt.offsetRotation[i], w) * pose.rotation[i]);
    }
}

// Reads MotionMatcher.weights: a number for each of trajectory, feet, hips; a missing key counts 1. Anything else is said once (each
// kind of problem once).
MotionWeights read_weights(const std::string& who, MotionMatcher& m) {
    MotionWeights w;
    if (!m.weights.is_object()) return w;
    static const std::vector<std::string> names{"trajectory", "feet", "hips"};
    for (auto it = m.weights.begin(); it != m.weights.end(); ++it) {
        const std::string key = it.key();
        float* target = key == "trajectory" ? &w.trajectory
                        : key == "feet"     ? &w.feet
                        : key == "hips"     ? &w.hips
                                            : nullptr;
        if (!target) {
            if (!(m.rt.warned & MotionMatcherRuntime::kWarnWeightPart)) {
                m.rt.warned |= MotionMatcherRuntime::kWarnWeightPart;
                FA_WARN("animation", "entity '{}' MotionMatcher.weights has no part '{}'. {}", who, key,
                        did_you_mean(key, names));
            }
            continue;
        }
        if (!it.value().is_number()) {
            if (!(m.rt.warned & MotionMatcherRuntime::kWarnWeightValue)) {
                m.rt.warned |= MotionMatcherRuntime::kWarnWeightValue;
                FA_WARN("animation", "entity '{}' MotionMatcher.weights/{} must be a number, not {}: it counts 1.", who,
                        key, it.value().dump());
            }
            continue;
        }
        *target = clean_weight(it.value().get<float>());
    }
    return w;
}

void warn_once(MotionMatcher& m, const std::string& who, std::uint8_t kind, const std::string& message) {
    if (m.rt.warned & kind) return;
    m.rt.warned |= kind;
    FA_WARN("animation", "entity '{}' MotionMatcher: {}", who, message);
}

void clear_blend(MotionMatcherRuntime& rt) {
    rt.offsetPosition.clear();
    rt.offsetRotation.clear();
    rt.blendElapsed = 0.0f;
}

// The query: the path the character wants at the three instants of the database (a straight line at the wanted velocity, the facing
// turning to the wanted one over kTurnHorizon), the hips moving at the wanted velocity (their height speed from the frame now playing)
// and the feet of the frame now playing, so the next frame continues them. Without a frame playing the feet are zero.
MotionFeature make_query(const MotionDb& db, int current, Vec3 localVelocity, float facingChange) {
    MotionFeature q;
    for (std::size_t k = 0; k < kMotionTrajectoryTimes.size(); ++k) {
        const float t = kMotionTrajectoryTimes[k];
        const float angle = facingChange * std::min(1.0f, t / kTurnHorizon);
        q.trajectory[4 * k + 0] = localVelocity.x * t;
        q.trajectory[4 * k + 1] = localVelocity.z * t;
        q.trajectory[4 * k + 2] = det::sin(angle);
        q.trajectory[4 * k + 3] = det::cos(angle);
    }
    if (current >= 0 && std::size_t(current) < db.features.size()) {
        q.feet = db.features[std::size_t(current)].feet;
        q.hips = {localVelocity.x, db.features[std::size_t(current)].hips[1], localVelocity.z};
    } else {
        q.hips = {localVelocity.x, 0.0f, localVelocity.z};
    }
    return q;
}

// The mean squared normalised difference of the 12 trajectory floats of a row against the query: the cost the search would weigh.
float trajectory_cost(const MotionDb& db, int row, const MotionFeature& query) {
    if (row < 0 || std::size_t(row) >= db.features.size()) return 0.0f;
    float s = 0.0f;
    for (std::size_t d = 0; d < kMotionTrajectoryFloats; ++d) {
        const float sc = db.scale[d];
        const float inv = std::isfinite(sc) && sc > 1.0e-9f ? 1.0f / sc : 1.0f;
        const float diff = (db.features[std::size_t(row)].trajectory[d] - query.trajectory[d]) * inv;
        s += diff * diff;
    }
    return s / float(kMotionTrajectoryFloats);
}

// The pose in `a.rt.pose` becomes what the Animator shows: its solved copy, the palettes and the morph weights follow it.
void write_pose(World& world, Entity e, Animator& a) {
    AnimatorRuntime& rt = a.rt;
    if (rt.needsSolvedPose) {
        rt.solvedPose = rt.pose;
    } else {
        rt.solvedPose.translation.clear();
        rt.solvedPose.rotation.clear();
        rt.solvedPose.scale.clear();
    }
    animator_apply_pose(a, rt.pose);
    rt.palettePending = false;  // newer than the clip's pose rateByDistance had skipped: nothing to catch up
    write_morph_weights(world, e, a);
}

constexpr float kFootReleaseTime = 0.15f;  // seconds a released foot takes to go back to the clip's own pose
constexpr float kFootMaxError =
    0.04f;  // metres (world units) the pinned foot may miss its place before the pin lets go

bool in_stance(const ClipInfo::Stance& st, float t) {
    for (const auto& span : st.spans) {
        if (span.first <= span.second ? (t >= span.first && t <= span.second) : (t >= span.first || t <= span.second))
            return true;
    }
    return false;
}

// Where the entity's matrix will be when this step is over (apply_root_motion runs after the matcher): moved by the root's travel of
// the step (the same formula) and turned about its own position by the root's turn.
Mat4 predicted_matrix(const Mat4& wm, const RootStep& step, RootMotionMode mode) {
    if (mode == RootMotionMode::Off || !std::isfinite(step.d.x + step.d.y + step.d.z + step.yaw)) return wm;
    const Vec3 forward = wm.transform_dir({0.0f, 0.0f, 1.0f});
    const float heading = yaw_of(forward);
    const Vec3 scaled{step.d.x * length(wm.transform_dir({1.0f, 0.0f, 0.0f})),
                      step.d.y * length(wm.transform_dir({0.0f, 1.0f, 0.0f})), step.d.z * length(forward)};
    const float c = det::cos(heading), s = det::sin(heading);
    const Vec3 move{c * scaled.x + s * scaled.z, scaled.y, -s * scaled.x + c * scaled.z};
    const Vec3 at = wm.translation();
    return Mat4::translate(move) * Mat4::translate(at) * Mat4::rotate_y_deg(degrees(step.yaw)) *
           Mat4::translate(Vec3{0.0f - at.x, 0.0f - at.y, 0.0f - at.z}) * wm;
}

bool all_finite(Vec3 v) { return std::isfinite(v.x) && std::isfinite(v.y) && std::isfinite(v.z); }

}  // namespace

bool motion_foot_lock_holds(float modelError, const Mat4& entityMatrix) {
    // The largest axis scale: with a stretched entity the error is measured the way that is hardest on the pin (a pin lets go sooner,
    // never later than the metres the doc says).
    const float scale = std::max({length(entityMatrix.transform_dir({1.0f, 0.0f, 0.0f})),
                                  length(entityMatrix.transform_dir({0.0f, 1.0f, 0.0f})),
                                  length(entityMatrix.transform_dir({0.0f, 0.0f, 1.0f}))});
    const float worldError = modelError * scale;
    return std::isfinite(worldError) && worldError <= kFootMaxError;
}

namespace {

// MotionMatcher.footLock: a foot the playing clip rests on the ground (its contacts) is pinned where it touched down, in world space,
// with the two-bone solver of the IK3D foot code, until the contact ends; then the pin fades out over kFootReleaseTime. A leg that
// cannot reach the pin (the body moved on, or the entity's matrix is degenerate) lets go at once: the leg keeps the clip's pose of this
// step, and a foot still planted is pinned again where it is. `pose` is the pose about to be written; `next` the entity's matrix once the
// step's root motion has been applied (the pose is drawn with it).
void apply_foot_lock(MotionMatcher& m, const MotionMatcherCache& c, const MotionDbEntry& cur, float clipTime,
                     Pose& pose, const Mat4& next, float dt) {
    MotionMatcherRuntime& rt = m.rt;
    const Mat4 inverse = next.inverse();
    PoseFrame& frame = scratch().frame;
    refresh_frame(*c.skeleton, pose, frame);
    const ClipInfo& ci = c.clips[cur.clip];
    for (std::size_t f = 0; f < 2; ++f) {
        MotionMatcherRuntime::FootLock& lock = rt.foot[f];
        const LegBones& leg = c.legs[f];
        lock.contact = false;
        if (!leg.ok() || std::size_t(leg.foot) >= frame.pos.size()) {
            lock = {};
            continue;
        }
        const ClipInfo::Stance& st = ci.stance[cur.mirrored ? 1 : 0][f];
        const bool contact = st.known && in_stance(st, clipTime);
        const Vec3 animated = next.transform_point(frame.pos[std::size_t(leg.foot)]);
        if (!all_finite(animated) ||
            !all_finite(lock.target)) {  // a degenerate matrix: there is nowhere to pin the foot
            lock = {};
            lock.contact = contact;
            continue;
        }
        lock.contact = contact;
        if (contact &&
            !lock.locked) {  // touch down: pin the foot where it lands (a foot still fading keeps its old place for the blend)
            const float w = std::clamp(lock.weight, 0.0f, 1.0f);
            lock.target = animated + (lock.target - animated) * w;
            lock.locked = true;
            lock.weight = 1.0f;
        } else if (!contact && lock.locked) {
            lock.locked = false;  // the stance ends: the pin fades out from now on
        }
        if (!lock.locked && lock.weight > 0.0f) lock.weight = std::max(0.0f, lock.weight - dt / kFootReleaseTime);
        if (!lock.locked && !(lock.weight > 0.0f)) continue;
        const Vec3 wanted = inverse.transform_point(lock.target);
        if (!all_finite(wanted)) {
            lock = {};
            lock.contact = contact;
            continue;
        }
        const float weight = lock.locked ? 1.0f : lock.weight * lock.weight * (3.0f - 2.0f * lock.weight);
        const Quat before[3] = {pose.rotation[std::size_t(leg.thigh)], pose.rotation[std::size_t(leg.shin)],
                                pose.rotation[std::size_t(leg.foot)]};
        auto solved = solve_two_bone(*c.skeleton, pose, leg.thigh, leg.shin, leg.foot, wanted,
                                     frame.pos[std::size_t(leg.shin)], weight, frame.rot[std::size_t(leg.foot)]);
        if (!solved || (lock.locked && !motion_foot_lock_holds(solved->error, next))) {
            // The leg cannot hold the foot there any longer: it keeps the clip's own pose from this step on.
            pose.rotation[std::size_t(leg.thigh)] = before[0];
            pose.rotation[std::size_t(leg.shin)] = before[1];
            pose.rotation[std::size_t(leg.foot)] = before[2];
            lock = {};
            lock.contact = contact;
        }
        refresh_frame(*c.skeleton, pose, frame);
    }
}

void step_one(World& world, Entity e, MotionMatcher& m, Animator& a, float dt) {
    MotionMatcherRuntime& rt = m.rt;
    const std::string& who = world.id_of(e);
    const Vec3 position = world.world_position(e);
    const Vec3 movedBy = rt.hasLastPosition ? position - rt.lastPosition : Vec3{0, 0, 0};
    rt.lastPosition = position;
    rt.hasLastPosition = true;
    if (m.database.empty()) {
        warn_once(m, who, MotionMatcherRuntime::kWarnNoDatabase,
                  "`database` is empty: set it to the *.motiondb.json that anim3d.motion_db writes.");
        return;
    }
    if (!a.rt.skeleton) return;  // the Animator has no model (yet)
    const float interval = std::clamp(finite_or(m.searchInterval, 0.1f), 0.016f, 1.0f);
    const float blendTime = std::clamp(finite_or(m.blendTime, 0.2f), 0.0f, 1.0f);

    // The database and the bones it is played on; rebuilt when the path or the model changes, or the file was written again. A
    // failed build is tried again at each search time.
    bool newCache = false;
    if (!rt.cache || rt.cache->path != m.database || rt.cache->skeleton != a.rt.skeleton) {
        rt.cache = build_cache(m.database, a.rt.skeleton);
        newCache = true;
    } else if (!rt.cache->ok && rt.sinceSearch + dt >= interval) {
        rt.cache = build_cache(m.database, a.rt.skeleton);
        newCache = true;
    }
    if (!rt.cache->ok) {
        rt.sinceSearch = rt.sinceSearch + dt >= interval ? 0.0f : rt.sinceSearch + dt;
        warn_once(m, who, MotionMatcherRuntime::kWarnDatabase, rt.cache->error);
        return;
    }
    if (newCache) {
        rt.started = false;
        rt.entry = -1;
        rt.databaseGen = rt.cache->gen;
        clear_blend(rt);
        rt.foot = {};
        rt.searchBackoff = 0.0f;
    }
    const MotionMatcherCache* cache = rt.cache.get();
    const MotionDb& db = *cache->db;
    const RootMotionMode mode = a.rootMotion;

    // What the character is and what it wants (world space; the yaw of the entity is the facing of the model).
    const Mat4 wm = world.world_matrix(e);
    const float yaw = yaw_of(wm.transform_dir({0, 0, 1}));
    Vec3 wantedVelocity = m.desiredVelocity;
    float wantedFacing = m.desiredFacing;
    if (m.followController) {
        if (const CharacterController3D* cc = world.get<CharacterController3D>(e)) {
            wantedVelocity = cc->velocity;
        } else if (const RigidBody3D* body = world.get<RigidBody3D>(e); body && body->type == BodyType::Dynamic) {
            wantedVelocity = body->velocity;
        } else if (dt > 0.0f) {
            wantedVelocity = movedBy / dt;
        } else {
            wantedVelocity = {0, 0, 0};
        }
        wantedVelocity.y = 0.0f;
        const float speed2 = wantedVelocity.x * wantedVelocity.x + wantedVelocity.z * wantedVelocity.z;
        wantedFacing = speed2 > kMinSpeed * kMinSpeed ? det::atan2(wantedVelocity.x, wantedVelocity.z) : yaw;
        m.desiredVelocity = wantedVelocity;
        m.desiredFacing = wantedFacing;
    }
    if (!std::isfinite(wantedVelocity.x + wantedVelocity.y + wantedVelocity.z)) wantedVelocity = {0, 0, 0};
    wantedVelocity.y = 0.0f;
    if (!std::isfinite(wantedFacing)) wantedFacing = yaw;
    const Vec3 localVelocity = rotate_yaw(wantedVelocity, 0.0f - yaw);
    const float facingChange = wrap_pi(wantedFacing - yaw);

    // Play on: the clip of the frame in play advances by the step; the root's movement of that span goes to the entity.
    RootStep step;
    bool advanced = false;
    float consumed = 0.0f;
    if (rt.started && rt.entry >= 0 && std::size_t(rt.entry) < db.entries.size()) {
        const MotionDbEntry& cur = db.entries[std::size_t(rt.entry)];
        const ClipInfo& ci = cache->clips[cur.clip];
        const float t0 = rt.clipTime;
        float t1 = t0 + std::max(dt, 0.0f);
        if (ci.loop) {
            t1 = std::fmod(t1, ci.duration);
            consumed = std::max(dt, 0.0f);
        } else {
            t1 = std::min(t1, ci.duration);
            consumed = t1 - t0;
        }
        step = root_step(*cache, cur, t0, consumed, mode);
        rt.clipTime = t1;
        rt.sinceSearch += std::max(dt, 0.0f);
        advanced = true;
        const long frame = std::lround(double(t1) * double(db.rate));
        const int row = row_at(*cache, cur.clip, cur.mirrored, frame);
        if (row >= 0) rt.entry = row;
        if (!rt.offsetPosition.empty()) {
            rt.blendElapsed += std::max(dt, 0.0f);
            if (rt.blendElapsed >= blendTime) clear_blend(rt);
        }
    }

    // Search when it is time, when the frame in play no longer goes where the character wants, or when its clip has ended.
    const MotionFeature query = make_query(db, rt.started ? rt.entry : -1, localVelocity, facingChange);
    // An early search that keeps finding the row already playing backs off (searchBackoff), so a wanted path nothing in the database
    // reaches, or a clip that has ended with no row to go on to, does not search at every step.
    bool search = !rt.started || rt.sinceSearch >= interval;
    bool early = false;
    if (!search && advanced) {
        const MotionDbEntry& cur = db.entries[std::size_t(rt.entry)];
        const ClipInfo& ci = cache->clips[cur.clip];
        const bool ended = !ci.loop && rt.clipTime >= ci.duration - 1.0e-4f;
        const float gap = std::max(kMinSearchGap, interval * 0.25f);
        early = (ended && rt.sinceSearch >= rt.searchBackoff) || (rt.sinceSearch >= std::max(gap, rt.searchBackoff) &&
                                                                  trajectory_cost(db, rt.entry, query) > kRetargetCost);
        search = early;
    }
    std::optional<Pose> base;  // the pose of the frame in play, when a jump made it
    if (search) {
        if (rt.started) {  // the file may have been written again since the database was read
            std::uint64_t gen = 0;
            auto fresh = load_motion_db(m.database, &gen, world.time());
            if (fresh && gen != cache->gen) {
                rt.cache = build_cache(m.database, a.rt.skeleton);
                if (!rt.cache->ok) {
                    warn_once(m, who, MotionMatcherRuntime::kWarnDatabase, rt.cache->error);
                    return;
                }
                rt.started = false;
                rt.entry = -1;
                rt.databaseGen = rt.cache->gen;
                clear_blend(rt);
                rt.foot = {};
                rt.searchBackoff = 0.0f;
                rt.lastPosition =
                    position - movedBy;  // the repeated step sees the same movement, so the wanted velocity stays
                return step_one(world, e, m, a, dt);  // the new database from its first row, in the same step
            }
        }
        MotionSearchOptions options;
        if (rt.started && rt.entry >= 0) options.current = rt.entry;
        options.stayFactor = kStayFactor;
        options.playableSeconds = interval;
        options.allowMirrored = m.mirror;
        if (!rt.weightsRead || !(m.weights == rt.weightsSource)) {  // the Json is read again only when it changed
            const MotionWeights read = read_weights(who, m);
            rt.weightValues[0] = read.trajectory;
            rt.weightValues[1] = read.feet;
            rt.weightValues[2] = read.hips;
            rt.weightsSource = m.weights;
            rt.weightsRead = true;
        }
        MotionWeights weights;
        weights.trajectory = rt.weightValues[0];
        weights.feet = rt.weightValues[1];
        weights.hips = rt.weightValues[2];
        if (!options.current) weights.feet = 0.0f;  // nothing is playing yet: there are no feet to continue
        if (options.current && trajectory_cost(db, rt.entry, query) > kLostCost) {
            // The row in play no longer goes where the character is asked to go (an idle one when it is asked to walk): it is not
            // protected by the stay factor, and its feet are not asked of the rows that could replace it. Else every walk row
            // would pay the jump from standing feet to walking ones and the idle row would keep the character standing, stably.
            options.stayFactor = 1.0f;
            weights.feet = 0.0f;
        }
        const MotionMatch found = motion_match_search(db, query, weights, options);
        rt.sinceSearch = 0.0f;
        ++rt.searches;
        const int playing = rt.started ? rt.entry : -1;
        if (found.index < 0 ||
            found.index == playing) {  // the answer did not change: the next early search waits longer
            if (early)
                rt.searchBackoff = rt.searchBackoff > 0.0f ? std::min(rt.searchBackoff * 2.0f, interval)
                                                           : std::max(kMinSearchGap, interval * 0.25f);
        } else {
            rt.searchBackoff = 0.0f;
        }
        rt.rowsVisited = std::uint32_t(std::min<std::size_t>(found.rows, 0xFFFFFFFFu));
        if (found.index >= 0) {
            rt.costTrajectory = found.trajectory;
            rt.costFeet = found.feet;
            rt.costHips = found.hips;
            rt.costTotal = found.total;
            if (found.index != rt.entry || !rt.started) {
                const MotionDbEntry& next = db.entries[std::size_t(found.index)];
                const bool had = rt.started && rt.entry >= 0;
                Pose before;
                if (had) {
                    before = source_pose(*cache, db.entries[std::size_t(rt.entry)], rt.clipTime, mode);
                    apply_offsets(before, rt, blend_weight(rt.blendElapsed, blendTime));
                }
                if (rt.recentJumps.size() >= MotionMatcherRuntime::kMaxJumpLog)
                    rt.recentJumps.erase(rt.recentJumps.begin());
                rt.recentJumps.push_back({rt.steps, had ? rt.entry : -1, found.index, found.total, found.currentTotal});
                rt.entry = found.index;
                rt.clipTime = std::min(float(double(next.frame) / double(db.rate)), cache->clips[next.clip].duration);
                Pose after = source_pose(*cache, next, rt.clipTime, mode);
                clear_blend(rt);
                if (had && blendTime > 0.0f) {
                    const std::size_t n = std::min(before.translation.size(), after.translation.size());
                    rt.offsetPosition.resize(n);
                    rt.offsetRotation.resize(n);
                    for (std::size_t i = 0; i < n; ++i) {
                        rt.offsetPosition[i] = before.translation[i] - after.translation[i];
                        rt.offsetRotation[i] = normalize(before.rotation[i] * after.rotation[i].conjugate());
                    }
                }
                rt.started = true;
                ++rt.jumps;
                step = {};  // a jump moves nothing: the new frame is where the old one was
                base = std::move(after);
            }
        }
    }
    if (!rt.started || rt.entry < 0) return;  // nothing to play: the database offers no row

    // The pose is made in the Animator's own buffers (a step allocates nothing once they have grown).
    if (base)
        a.rt.pose = std::move(*base);
    else
        source_pose_into(*cache, db.entries[std::size_t(rt.entry)], rt.clipTime, mode, a.rt.pose);
    if (!rt.offsetPosition.empty()) apply_offsets(a.rt.pose, rt, blend_weight(rt.blendElapsed, blendTime));
    ++rt.steps;
    if (m.footLock) {
        apply_foot_lock(m, *cache, db.entries[std::size_t(rt.entry)], rt.clipTime, a.rt.pose,
                        predicted_matrix(wm, step, mode), dt);
    } else {
        rt.foot = {};
    }
    const ClipInfo& playing = cache->clips[db.entries[std::size_t(rt.entry)].clip];
    a.rt.matched = true;
    a.rt.matchedLoop = playing.loop;
    a.rt.matchedTime = rt.clipTime;
    a.rt.matchedDuration = playing.duration;
    anim_apply_layers(a, a.rt.pose);  // the Animator's layers go over the matched pose as they do over its clips
    write_pose(world, e, a);

    // The movement goes to the entity as the movement of an Animator with root motion: apply_root_motion hands it over.
    if (mode != RootMotionMode::Off) {
        const bool moved = std::isfinite(step.d.x + step.d.y + step.d.z + step.yaw) &&
                           (step.d.x != 0.0f || step.d.y != 0.0f || step.d.z != 0.0f || step.yaw != 0.0f);
        a.rootDelta = moved ? step.d : Vec3{0, 0, 0};
        a.rootYawDelta = moved ? degrees(step.yaw) : 0.0f;
        a.rt.rootPending = moved;
        if (dt > 0.0f) anim_layers_root(a);  // a layer with `root` replaces the matched movement too
    }
}

}  // namespace

namespace {

// One sample of a trajectory for the debug view: where the character is (or wants to be) `t` seconds from now.
Json trajectory_point(float t, float localX, float localZ, float facingLocal, Vec3 origin, float yaw) {
    const Vec3 world = origin + rotate_yaw({localX, 0.0f, localZ}, yaw);
    return Json::object({{"t", to_json(t)},
                         {"local", Json::array({to_json(localX), to_json(localZ)})},
                         {"world", to_json(world)},
                         {"facing", to_json(degrees(wrap_pi(yaw + facingLocal)))}});
}

}  // namespace

Result<Json> motion_match_debug(World& world, Entity e) {
    if (!e || !world.alive(e))
        return make_error("motion_match_debug: the entity does not exist.", "Pass an entity that has a MotionMatcher.");
    const MotionMatcher* m = world.get<MotionMatcher>(e);
    if (!m)
        return make_error(
            std::format("motion_match_debug: entity '{}' has no MotionMatcher component.", world.id_of(e)),
            "Add one with scene.set_component (docs/animation/ANIMATION_3D_MOTION.md, \"Motion matching\").");
    const MotionMatcherRuntime& rt = m->rt;
    Json out = Json::object({{"entity", world.id_of(e)},
                             {"position", to_json(world.world_position(e))},
                             {"database", m->database},
                             {"footLock", m->footLock}});
    const MotionMatcherCache* cache = rt.cache.get();
    const bool ready =
        cache && cache->ok && rt.started && rt.entry >= 0 && std::size_t(rt.entry) < cache->db->entries.size();
    out["ready"] = ready;
    out["steps"] = rt.steps;
    if (!cache) {
        out["hint"] = "The matcher has not run yet: play the scene (or step the engine) first.";
    } else if (!cache->ok) {
        out["error"] = cache->error;
    } else if (!ready) {
        out["hint"] = "The matcher has no row playing yet: the database offers none, or the Animator has no model.";
    }
    // What it wants: the wanted velocity and facing as the matcher turned them into a query (the same samples as make_query).
    const Mat4 wm = world.world_matrix(e);
    const Vec3 origin = wm.translation();
    const float yaw = yaw_of(wm.transform_dir({0.0f, 0.0f, 1.0f}));
    Vec3 velocity = m->desiredVelocity;
    velocity.y = 0.0f;
    if (!std::isfinite(velocity.x + velocity.z)) velocity = {0.0f, 0.0f, 0.0f};
    const float facing = std::isfinite(m->desiredFacing) ? m->desiredFacing : yaw;
    const Vec3 local = rotate_yaw(velocity, 0.0f - yaw);
    const float change = wrap_pi(facing - yaw);
    Json desiredPoints = Json::array();
    for (std::size_t k = 0; k < kMotionTrajectoryTimes.size(); ++k) {
        const float t = kMotionTrajectoryTimes[k];
        desiredPoints.push_back(
            trajectory_point(t, local.x * t, local.z * t, change * std::min(1.0f, t / kTurnHorizon), origin, yaw));
    }
    out["desired"] = Json::object({{"velocity", to_json(velocity)},
                                   {"facing", to_json(degrees(wrap_pi(facing)))},
                                   {"trajectory", desiredPoints}});
    if (cache && cache->ok) {
        const MotionDb& db = *cache->db;
        auto clip_path = [&](int row) -> Json {
            if (row < 0 || std::size_t(row) >= db.entries.size()) return Json(nullptr);
            return db.clips[db.entries[std::size_t(row)].clip].path;
        };
        out["rows"] = db.entries.size();
        if (ready) {
            const MotionDbEntry& cur = db.entries[std::size_t(rt.entry)];
            Json tags = Json::array();
            for (const std::string& tag : cur.tags) tags.push_back(tag);
            out["playing"] = Json::object({{"row", rt.entry},
                                           {"clip", db.clips[cur.clip].path},
                                           {"clipIndex", cur.clip},
                                           {"frame", cur.frame},
                                           {"time", to_json(rt.clipTime)},
                                           {"duration", to_json(cache->clips[cur.clip].duration)},
                                           {"mirrored", cur.mirrored},
                                           {"tags", tags}});
            // What the playing frame does: its own trajectory (the matched one), where the clip is going from here.
            Json matched = Json::array();
            if (std::size_t(rt.entry) < db.features.size()) {
                const MotionFeature& f = db.features[std::size_t(rt.entry)];
                for (std::size_t k = 0; k < kMotionTrajectoryTimes.size(); ++k)
                    matched.push_back(
                        trajectory_point(kMotionTrajectoryTimes[k], f.trajectory[4 * k + 0], f.trajectory[4 * k + 1],
                                         det::atan2(f.trajectory[4 * k + 2], f.trajectory[4 * k + 3]), origin, yaw));
            }
            out["matched"] = Json::object({{"trajectory", matched}});
        }
        Json jumps = Json::array();
        for (const MotionMatcherRuntime::Jump& j : rt.recentJumps)
            jumps.push_back(Json::object({{"step", j.step},
                                          {"from", j.from},
                                          {"fromClip", clip_path(j.from)},
                                          {"to", j.to},
                                          {"toClip", clip_path(j.to)},
                                          {"cost", to_json(j.cost)},
                                          {"stayCost", j.stayCost < 0.0f ? Json(nullptr) : to_json(j.stayCost)}}));
        out["recentJumps"] = jumps;
    }
    out["cost"] = Json::object({{"trajectory", to_json(rt.costTrajectory)},
                                {"feet", to_json(rt.costFeet)},
                                {"hips", to_json(rt.costHips)},
                                {"total", to_json(rt.costTotal)}});
    out["searches"] = rt.searches;
    out["jumps"] = rt.jumps;
    out["rowsVisited"] = rt.rowsVisited;
    Json feet = Json::array();
    for (std::size_t f = 0; f < 2; ++f) {
        const MotionMatcherRuntime::FootLock& lock = rt.foot[f];
        feet.push_back(Json::object({{"foot", f == 0 ? "l" : "r"},
                                     {"contact", lock.contact},
                                     {"pinned", lock.locked},
                                     {"weight", to_json(lock.weight)},
                                     {"target", to_json(lock.target)}}));
    }
    out["feet"] = feet;
    return out;
}

std::string motion_other_side_name(const std::string& name) { return other_side_name(name); }

std::size_t motion_matcher_shared_caches() {
    std::lock_guard lock(g_cacheMutex);
    std::size_t alive = 0;
    for (const auto& entry : shared_caches())
        if (!entry.second.expired()) ++alive;
    return alive;
}

void update_motion_matchers(World& world, float dt) {
    for (Entity e : world.entities_with<MotionMatcher>()) {
        MotionMatcher* m = world.get<MotionMatcher>(e);
        Animator* a = world.get<Animator>(e);
        if (!m || !a || !world.alive(e) || !world.active_in_hierarchy(e)) continue;
        step_one(world, e, *m, *a, dt);
    }
}

}  // namespace fa
