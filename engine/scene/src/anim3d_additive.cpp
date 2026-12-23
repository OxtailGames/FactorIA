#include "fa/scene/anim3d_additive.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <tuple>
#include <utility>

#include "fa/core/det_math.h"
#include "fa/core/math.h"
#include "fa/core/strings.h"
#include "fa/scene/anim3d_clean.h"
#include "fa/scene/anim_blend.h"

namespace fa {

void add_pose_difference(const Pose& rest, const Pose& sampled, Pose& pose) {
    const std::size_t n = std::min({rest.rotation.size(), sampled.rotation.size(), pose.rotation.size()});
    for (std::size_t i = 0; i < n; ++i) {
        pose.translation[i] = pose.translation[i] + (sampled.translation[i] - rest.translation[i]);
        pose.scale[i] = pose.scale[i] + (sampled.scale[i] - rest.scale[i]);
        const Quat change = normalize(rest.rotation[i].conjugate() * sampled.rotation[i]);
        pose.rotation[i] = normalize(pose.rotation[i] * change);
    }
    for (const auto& [name, value] : sampled.weights) {
        const float* had = pose.find_weight(name);
        pose.set_weight(name, (had ? *had : 0.0f) + value);
    }
}

Pose pose_difference(const Pose& rest, const Pose& reference, const Pose& shown) {
    Pose out = rest;
    const std::size_t n = std::min({rest.rotation.size(), reference.rotation.size(), shown.rotation.size()});
    for (std::size_t i = 0; i < n; ++i) {
        out.translation[i] = rest.translation[i] + (shown.translation[i] - reference.translation[i]);
        out.scale[i] = rest.scale[i] + (shown.scale[i] - reference.scale[i]);
        const Quat change = normalize(reference.rotation[i].conjugate() * shown.rotation[i]);
        out.rotation[i] = normalize(rest.rotation[i] * change);
    }
    for (const auto& [name, value] : shown.weights) {
        const float* under = reference.find_weight(name);
        out.set_weight(name, value - (under ? *under : 0.0f));
    }
    return out;
}

void aim_angles(Vec3 d, float& yaw, float& pitch) {
    const float flat = std::sqrt(d.x * d.x + d.z * d.z);
    // A point straight above, below or on the origin has no heading: keep looking forward.
    yaw = flat > 1e-6f ? degrees(det::atan2(d.x, d.z)) : 0.0f;
    pitch = flat > 1e-6f || std::fabs(d.y) > 1e-6f ? degrees(det::atan2(d.y, flat)) : 0.0f;
}

namespace {

constexpr double kMaxAdditiveFrames = 9000.0;          // what the key reduction takes (anim3d_clean.cpp)
constexpr double kMaxAdditiveSamples = 1'500'000.0;  // bones x frames held at once
constexpr float kMinScale = 1e-4f;                     // a rest scale under this cannot carry a difference

// The Euler triple of `q` closest to `prev`, so linear keys take the short way (also near a pitch of 90 degrees, where
// (x, y, z) and (180 - x, y + 180, z + 180) are the same rotation).
Vec3 euler_near(Quat q, Vec3 prev, bool first) {
    const Vec3 e = q.to_euler_deg();
    if (first) return e;
    auto wrap = [](float v, float p) {
        while (v - p > 180.0f) v -= 360.0f;
        while (v - p < -180.0f) v += 360.0f;
        return v;
    };
    const Vec3 same{wrap(e.x, prev.x), wrap(e.y, prev.y), wrap(e.z, prev.z)};
    const Vec3 other{wrap(180.0f - e.x, prev.x), wrap(e.y + 180.0f, prev.y), wrap(e.z + 180.0f, prev.z)};
    return length_sq(other - prev) < length_sq(same - prev) ? other : same;
}

ClipKey linear_key(float t, std::array<float, 4> value) {
    ClipKey key;
    key.t = t;
    key.interp = ClipInterp::Linear;
    key.value = value;
    return key;
}

// The keys of a morph weight that the straight lines between the others do not give within `tolerance`.
std::vector<ClipKey> reduce_weight_keys(const std::vector<ClipKey>& keys, float tolerance) {
    bool flat = true;
    for (const ClipKey& k : keys) flat = flat && std::fabs(k.value[0] - keys.front().value[0]) <= tolerance;
    if (keys.size() < 2 || flat) return {keys.begin(), keys.begin() + std::min<std::size_t>(keys.size(), 1)};
    std::vector<char> keep(keys.size(), 0);
    keep.front() = keep.back() = 1;
    std::vector<std::pair<std::size_t, std::size_t>> spans{{0, keys.size() - 1}};
    while (!spans.empty()) {
        const auto [a, b] = spans.back();
        spans.pop_back();
        std::size_t worst = a;
        float error = tolerance;
        for (std::size_t i = a + 1; i < b; ++i) {
            const float u = (keys[i].t - keys[a].t) / (keys[b].t - keys[a].t);
            const float d = std::fabs(keys[i].value[0] - lerp(keys[a].value[0], keys[b].value[0], u));
            if (d > error) {
                error = d;
                worst = i;
            }
        }
        if (worst == a) continue;
        keep[worst] = 1;
        spans.emplace_back(a, worst);
        spans.emplace_back(worst, b);
    }
    std::vector<ClipKey> out;
    for (std::size_t i = 0; i < keys.size(); ++i)
        if (keep[i]) out.push_back(keys[i]);
    return out;
}

// Frames of the work grid: at least `fps` a second. When the source's keys are evenly spaced (every generated, baked or
// imported clip), the grid is a multiple of them, so that no key falls between two frames and loses its peak.
int grid_frames(const Anim3DClip& clip, float fps) {
    const int n = std::max(2, int(std::ceil(clip.duration * fps - 1e-4f)));
    std::vector<double> at;
    for (const Anim3DTrack& t : clip.tracks)
        for (const ClipKey& k : t.keys) at.push_back(double(k.t) / double(clip.duration));
    std::sort(at.begin(), at.end());
    at.erase(std::unique(at.begin(), at.end()), at.end());
    const int most = int(std::min(clip.duration * 240.0f, float(kMaxAdditiveFrames)));  // what the reduction takes
    double work = 0;
    for (int keys = 1; keys <= most; ++keys) {
        const bool even = std::all_of(at.begin(), at.end(), [&](double x) {
            ++work;
            return std::fabs(x * keys - std::round(x * keys)) < 1e-3;
        });
        if (even) {
            const int multiple = keys * ((n + keys - 1) / keys);
            return multiple <= most ? multiple : n;
        }
        if (work > 4e6) break;
    }
    return n;
}

}  // namespace

Result<AdditiveResult> make_additive_anim3d(const Anim3DClip& clip, const Rig3D& rig, const Pose& reference,
                                            const AdditiveOptions& options) {
    if (!rig.skeleton || rig.bones.empty())
        return make_error("cannot make an additive clip: the rig has no skin",
                          "Pass the model the clip was made for (a skinned .glb).");
    const SkeletonAsset& sk = *rig.skeleton;
    if (!(options.fps >= 1.0f && options.fps <= 240.0f))
        return make_error(std::format("fps {} is not from 1 to 240", options.fps), "60 suits most clips.");
    if (!(options.tolerance >= 0.0f) || !(options.translationTolerance >= 0.0f))
        return make_error("the tolerances must be 0 or more", "Degrees for rotations (0.25), model units (0.001).");
    if (reference.rotation.size() != sk.nodes.size() || rig.rest.rotation.size() != sk.nodes.size())
        return make_error("the reference pose is not of this skeleton", "Sample it from a clip of the same rig.");
    if (const std::vector<ClipIssue> issues = check_anim3d_rig(clip, rig); !issues.empty())
        return make_error(issues[0].pointer + " " + issues[0].message, issues[0].hint);
    const double frames = std::ceil(double(clip.duration) * double(options.fps));
    if (!(frames <= kMaxAdditiveFrames) || (frames + 1.0) * double(rig.bones.size()) > kMaxAdditiveSamples)
        return make_error(std::format("{} s at {} fps on {} bones is too much to resample", clip.duration, options.fps,
                                      rig.bones.size()),
                          "Lower fps, or cut the clip into shorter ones.");

    AdditiveResult res;
    const Anim3DBinding binding = bind_anim3d(clip, sk);
    const int n = clip.duration > 0.0f ? grid_frames(clip, options.fps) : 0;
    const float dt = n > 0 ? clip.duration / float(n) : 0.0f;
    auto time_of = [&](int i) { return i >= n ? clip.duration : dt * float(i); };

    // The differences on the grid.
    struct Bone {
        int node = -1;
        std::vector<Quat> rotation;
        std::vector<Vec3> translation, scale;
    };
    std::vector<Bone> bones;
    for (const int node : rig.bones) {
        bones.emplace_back();
        bones.back().node = node;
    }
    std::vector<std::pair<std::string, std::string>> morphs;  // node, target
    for (const Anim3DTrack& t : clip.tracks)
        if (t.channel == Anim3DChannel::Weights &&
            std::find(morphs.begin(), morphs.end(), std::pair{t.bone, t.target}) == morphs.end())
            morphs.emplace_back(t.bone, t.target);
    for (const auto& [name, value] : reference.weights)
        if (value != 0.0f && std::none_of(morphs.begin(), morphs.end(), [&](const auto& m) { return m.second == name; }))
            res.notes.push_back(std::format(
                "the reference holds the morph weight '{}' and the clip does not animate it: it is left out", name));
    std::vector<std::vector<ClipKey>> morphKeys(morphs.size());
    bool lostScale = false;
    Pose pose;
    for (int i = 0; i <= n; ++i) {
        pose = rig.rest;
        sample_anim3d(clip, binding, sk, time_of(i), pose);
        for (Bone& b : bones) {
            const std::size_t k = std::size_t(b.node);
            b.rotation.push_back(normalize(reference.rotation[k].conjugate() * pose.rotation[k]));
            b.translation.push_back(pose.translation[k] - reference.translation[k]);
            const Vec3 d = pose.scale[k] - reference.scale[k];
            const Vec3 rest = rig.rest.scale[k];
            auto factor = [&](float diff, float base) {
                if (std::fabs(base) > kMinScale) return 1.0f + diff / base;
                lostScale = lostScale || std::fabs(diff) > 1e-5f;
                return 1.0f;
            };
            b.scale.push_back({factor(d.x, rest.x), factor(d.y, rest.y), factor(d.z, rest.z)});
        }
        for (std::size_t m = 0; m < morphs.size(); ++m) {
            const float* now = pose.find_weight(morphs[m].second);
            const float* was = reference.find_weight(morphs[m].second);
            morphKeys[m].push_back(linear_key(time_of(i), {(now ? *now : 0.0f) - (was ? *was : 0.0f), 0, 0, 0}));
        }
    }
    if (lostScale)
        res.notes.push_back("a bone rests at a scale of 0 on an axis: its scale differences there are left out");

    Anim3DClip dense;
    dense.duration = clip.duration;
    dense.loop = clip.loop;
    dense.quat = clip.quat;
    dense.events = clip.events;
    dense.markers = clip.markers;
    for (const Bone& b : bones) {
        const std::string& name = sk.nodes[std::size_t(b.node)].name;
        bool turns = false, moves = false, grows = false;
        for (const Quat& q : b.rotation) turns = turns || rotation_angle_deg(q) > 1e-3f;
        for (const Vec3& v : b.translation) moves = moves || length_sq(v) > 1e-12f;
        for (const Vec3& v : b.scale) grows = grows || length_sq(v - Vec3{1, 1, 1}) > 1e-10f;
        auto track = [&](Anim3DChannel channel) {
            Anim3DTrack t;
            t.bone = name;
            t.channel = channel;
            return t;
        };
        if (turns) {
            Anim3DTrack t = track(Anim3DChannel::Rotation);
            Vec3 prev{};
            Quat last{};
            for (std::size_t i = 0; i < b.rotation.size(); ++i) {
                Quat q = b.rotation[i];
                if (clip.quat) {
                    if (i > 0 && q.x * last.x + q.y * last.y + q.z * last.z + q.w * last.w < 0.0f)
                        q = {-q.x, -q.y, -q.z, -q.w};
                    last = q;
                    t.keys.push_back(linear_key(time_of(int(i)), {q.x, q.y, q.z, q.w}));
                } else {
                    prev = euler_near(q, prev, i == 0);
                    t.keys.push_back(linear_key(time_of(int(i)), {prev.x, prev.y, prev.z, 0.0f}));
                }
            }
            dense.tracks.push_back(std::move(t));
        }
        for (const auto& [wanted, channel, values] :
             {std::tuple{moves, Anim3DChannel::Translation, &b.translation},
              std::tuple{grows, Anim3DChannel::Scale, &b.scale}}) {
            if (!wanted) continue;
            Anim3DTrack t = track(channel);
            for (std::size_t i = 0; i < values->size(); ++i) {
                const Vec3 v = (*values)[i];
                t.keys.push_back(linear_key(time_of(int(i)), {v.x, v.y, v.z, 0.0f}));
            }
            dense.tracks.push_back(std::move(t));
        }
        if (turns || moves || grows) ++res.bones;
    }
    for (std::size_t m = 0; m < morphs.size(); ++m) {
        Anim3DTrack t;
        t.bone = morphs[m].first;
        t.channel = Anim3DChannel::Weights;
        t.target = morphs[m].second;
        t.keys = reduce_weight_keys(morphKeys[m], std::min(0.002f, options.translationTolerance));
        dense.tracks.push_back(std::move(t));
    }

    // Key reduction, with the reduction anim3d.clean uses (no smoothing, no contacts).
    if (n > 0 && !dense.tracks.empty()) {
        CleanOptions clean;
        clean.fps = std::clamp(float(n) / clip.duration, 1.0f, 240.0f);  // the same frames
        clean.errorBudget = options.tolerance;
        clean.translationBudget = options.translationTolerance;
        Result<CleanResult> reduced = clean_anim3d(dense, rig, clean);
        if (!reduced.ok()) return reduced.error();
        res.clip = std::move(reduced->clip);
    } else {
        for (Anim3DTrack& t : dense.tracks)
            if (t.keys.size() > 1) t.keys.resize(1);
        res.clip = std::move(dense);
    }
    res.clip.templateName = rig.templateName;
    for (const Anim3DTrack& t : res.clip.tracks) res.keys += int(t.keys.size());

    // What the reference with the result added misses of the source.
    std::vector<float> times;
    for (const Anim3DTrack& t : clip.tracks)
        for (const ClipKey& k : t.keys) times.push_back(k.t);
    const int fine = std::min(n * 4, int(kMaxAdditiveFrames));
    for (int i = 0; i <= fine; ++i)
        times.push_back(fine > 0 ? clip.duration * float(i) / float(fine) : 0.0f);
    std::sort(times.begin(), times.end());
    times.erase(std::unique(times.begin(), times.end()), times.end());
    const double checks = double(times.size()) * double(rig.bones.size());
    const std::size_t stride = std::size_t(std::max(1.0, std::ceil(checks / kMaxAdditiveSamples)));
    const Anim3DBinding made = bind_anim3d(res.clip, sk);
    Pose source, difference, result;
    for (std::size_t s = 0; s < times.size(); s += stride) {
        source = rig.rest;
        sample_anim3d(clip, binding, sk, times[s], source);
        difference = rig.rest;
        sample_anim3d(res.clip, made, sk, times[s], difference);
        result = reference;
        add_pose_difference(rig.rest, difference, result);
        for (const int node : rig.bones) {
            const std::size_t k = std::size_t(node);
            res.maxRotationError =
                std::max(res.maxRotationError,
                         rotation_angle_deg(normalize(result.rotation[k].conjugate() * source.rotation[k])));
            res.maxTranslationError =
                std::max(res.maxTranslationError, length(result.translation[k] - source.translation[k]));
            const Vec3 g = result.scale[k] - source.scale[k];
            res.maxScaleError = std::max({res.maxScaleError, std::fabs(g.x), std::fabs(g.y), std::fabs(g.z)});
        }
        for (const auto& [node, target] : morphs) {
            const float* got = result.find_weight(target);
            const float* want = source.find_weight(target);
            res.maxWeightError =
                std::max(res.maxWeightError, std::fabs((got ? *got : 0.0f) - (want ? *want : 0.0f)));
        }
    }
    const bool stepped = std::any_of(clip.tracks.begin(), clip.tracks.end(), [](const Anim3DTrack& t) {
        return std::any_of(t.keys.begin(), t.keys.end(),
                           [](const ClipKey& k) { return k.interp == ClipInterp::Step; });
    });
    if (stepped) res.notes.push_back("the clip has step keys: a step is taken over one frame of the grid (`fps`)");
    return res;
}

Result<AimOffsetResult> make_aim_offset(const Rig3D& rig, const AimOffsetOptions& options) {
    if (std::string why = rig_generator_problem(rig); !why.empty())
        return make_error("cannot make an aim offset: " + why,
                          "Bake the model with rig.create (docs/RIGGING.md): aim offsets turn bones by role.");
    auto range = [](float lo, float hi, float limit) {
        return std::isfinite(lo) && std::isfinite(hi) && lo < hi && lo >= -limit && hi <= limit && lo <= 0.0f &&
               hi >= 0.0f;
    };
    if (!range(options.yawMin, options.yawMax, 150.0f))
        return make_error(std::format("yaw [{}, {}] is not a range around 0 inside -150 to 150", options.yawMin,
                                      options.yawMax),
                          "[-90, 90] covers the front half; turn the whole character for more.");
    if (!range(options.pitchMin, options.pitchMax, 89.0f))
        return make_error(std::format("pitch [{}, {}] is not a range around 0 inside -89 to 89", options.pitchMin,
                                      options.pitchMax),
                          "[-60, 60] suits most characters.");
    if (options.columns < 2 || options.columns > 9 || options.rows < 2 || options.rows > 9)
        return make_error(std::format("{} x {} poses: each side takes 2 to 9", options.columns, options.rows),
                          "5 x 3 is the usual grid.");
    if (std::size_t(options.columns) * std::size_t(options.rows) > kMaxBlendPoints)
        return make_error(std::format("{} x {} poses: a blend takes {} at most", options.columns, options.rows,
                                      kMaxBlendPoints),
                          "5 x 3 is the usual grid.");
    if ((options.yawMax - options.yawMin) / float(options.columns - 1) < 1.0f ||
        (options.pitchMax - options.pitchMin) / float(options.rows - 1) < 1.0f)
        return make_error("the poses would be less than a degree apart", "Widen the range or ask for fewer poses.");
    const SkeletonAsset& sk = *rig.skeleton;
    AimOffsetResult res;

    // The chosen bones.
    std::vector<char> chosen(sk.nodes.size(), 0);
    if (options.bones.empty() || options.bones.size() > 256)
        return make_error("`bones` needs 1 to 256 names", "Roles or bone names: [\"spine\", \"neck\", \"head\"].");
    for (const std::string& entry : options.bones) {
        std::vector<int> found;
        if (const int node = rig.find(entry); node >= 0)
            found.push_back(node);
        else
            for (const char* side : {"", "l", "r"})
                for (const int node2 : rig.chain(entry, side)) found.push_back(node2);
        if (found.empty()) {
            // The default list fits any rig: a role it has not got is left out. A name the caller gave must be there.
            if (options.bones == AimOffsetOptions{}.bones) continue;
            const std::string meant = did_you_mean(entry, rig.bone_names());
            return make_error(std::format("'bones' names '{}', which is neither a bone nor a role of this rig", entry),
                              meant + (meant.empty() ? "" : " ") + "Roles: spine, neck, head, arm_upper...");
        }
        for (const int node : found) chosen[std::size_t(node)] = 1;
    }

    // Shares: along every chain of chosen bones they add up to 1. `below` is how many chosen bones the longest chain
    // under a node holds.
    std::vector<int> below(sk.nodes.size(), 0), longest(sk.nodes.size(), 0);
    for (auto it = sk.order.rbegin(); it != sk.order.rend(); ++it) {  // children first
        const std::size_t i = std::size_t(*it);
        longest[i] = below[i] + (chosen[i] ? 1 : 0);
        const int p = sk.nodes[i].parent;
        if (p >= 0) below[std::size_t(p)] = std::max(below[std::size_t(p)], longest[i]);
    }
    std::vector<float> share(sk.nodes.size(), 0.0f), taken(sk.nodes.size(), 0.0f);
    for (const int node : sk.order) {  // parents first
        const std::size_t i = std::size_t(node);
        const int p = sk.nodes[i].parent;
        const float before = p >= 0 ? taken[std::size_t(p)] : 0.0f;
        if (chosen[i]) share[i] = (1.0f - before) / float(longest[i]);
        taken[i] = before + share[i];
    }
    std::vector<int> turning;
    for (const int node : rig.bones)
        if (share[std::size_t(node)] > 1e-6f) {
            turning.push_back(node);
            res.shares.emplace_back(sk.nodes[std::size_t(node)].name, share[std::size_t(node)]);
        }
    if (turning.empty())
        return make_error("cannot make an aim offset: the rig has none of the bones asked for",
                          "Name its bones in `bones`.");

    const PoseFrame rest = pose_frame(sk, rig.rest);
    for (int row = 0; row < options.rows; ++row) {
        const float pitch =
            options.pitchMin + (options.pitchMax - options.pitchMin) * float(row) / float(options.rows - 1);
        for (int column = 0; column < options.columns; ++column) {
            const float yaw =
                options.yawMin + (options.yawMax - options.yawMin) * float(column) / float(options.columns - 1);
            // Pitch about the character's right axis first, then yaw about up: what aim_angles reads back.
            const Quat turn = normalize(Quat::axis_angle_deg(Vec3{0, 1, 0}, yaw) *
                                        Quat::axis_angle_deg(Vec3{1, 0, 0}, -pitch));
            AimPose made;
            made.yaw = yaw;
            made.pitch = pitch;
            made.clip.duration = 1.0f;
            made.clip.loop = true;
            made.clip.quat = true;
            made.clip.templateName = rig.templateName;
            made.clip.additive = Json::object({{"reference", "rest"}});
            for (const int node : turning) {
                const std::size_t i = std::size_t(node);
                // Every share turns about one axis (in the model's frame), so a chain of them adds up to `turn`.
                const Quat part = slerp(Quat{}, turn, share[i]);
                const Quat d = normalize(rest.rot[i].conjugate() * part * rest.rot[i]);
                Anim3DTrack t;
                t.bone = sk.nodes[i].name;
                t.channel = Anim3DChannel::Rotation;
                t.keys.push_back(linear_key(0.0f, {d.x, d.y, d.z, d.w}));
                made.clip.tracks.push_back(std::move(t));
            }
            res.poses.push_back(std::move(made));
        }
    }
    return res;
}

}  // namespace fa
