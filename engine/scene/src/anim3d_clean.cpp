#include "fa/scene/anim3d_clean.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdlib>
#include <format>

#include "fa/core/det_math.h"
#include "fa/core/strings.h"
#include "fa/scene/ik3d.h"

namespace fa {

namespace {

using V4 = std::array<float, 4>;

// The most frames a clean works on: a deterministic cap (5 minutes at 30 fps), far above any game clip.
constexpr double kMaxFrames = 9000.0;
constexpr double kMaxBytes = 192.0 * 1048576.0;
constexpr float kDegPerRad = 57.29577951f;

Quat v_to_quat(const V4& v, bool quat) {
    return quat ? normalize(Quat{v[0], v[1], v[2], v[3]}) : Quat::from_euler_deg({v[0], v[1], v[2]});
}

float wrap_to(float v, float ref) {
    while (v - ref > 180.0f) v -= 360.0f;
    while (v - ref < -180.0f) v += 360.0f;
    return v;
}

// The rotation `q` as a key value of the clip's rotation kind, on the same branch as `ref` (the source at that frame).
V4 quat_to_v(Quat q, bool quat, const V4& ref) {
    if (quat) {
        q = normalize(q);
        if (dot(q, Quat{ref[0], ref[1], ref[2], ref[3]}) < 0.0f) q = {-q.x, -q.y, -q.z, -q.w};
        return {q.x, q.y, q.z, q.w};
    }
    const Vec3 e = normalize(q).to_euler_deg();
    return {wrap_to(e.x, ref[0]), wrap_to(e.y, ref[1]), wrap_to(e.z, ref[2]), 0.0f};
}

float angle_deg(Quat a, Quat b) {
    const Quat d = a.conjugate() * b;
    return 2.0f * det::atan2(length(Vec3{d.x, d.y, d.z}), std::fabs(d.w)) * kDegPerRad;
}

V4 rest_value(Anim3DChannel ch, bool quat) {
    if (ch == Anim3DChannel::Rotation) return quat ? V4{0, 0, 0, 1} : V4{0, 0, 0, 0};
    if (ch == Anim3DChannel::Scale) return V4{1, 1, 1, 0};
    return V4{0, 0, 0, 0};
}

// Degrees for a rotation, units for the others.
float value_error(const V4& a, const V4& b, Anim3DChannel ch, bool quat) {
    if (ch == Anim3DChannel::Rotation) return angle_deg(v_to_quat(a, quat), v_to_quat(b, quat));
    return std::max({std::fabs(a[0] - b[0]), std::fabs(a[1] - b[1]), std::fabs(a[2] - b[2])});
}

V4 interp_value(const V4& a, const V4& b, float u, Anim3DChannel ch, bool quat) {
    if (ch == Anim3DChannel::Rotation && quat) {
        const Quat q = slerp(v_to_quat(a, true), v_to_quat(b, true), u);
        return {q.x, q.y, q.z, q.w};
    }
    return {a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u, a[2] + (b[2] - a[2]) * u, 0.0f};
}

// A track at every frame of the grid.
struct Dense {
    std::string bone;
    Anim3DChannel ch = Anim3DChannel::Rotation;
    int node = -1;
    int keysBefore = 0;
    std::vector<V4> v;    // the working values, frames 0..n
    std::vector<V4> src;  // what the source clip has at those frames
};

struct Foot {
    std::string name;
    int foot = -1, shin = -1, thigh = -1;
};

// The feet of the rig that end a two-bone leg: `foot` of a biped or bird, `foot` (hind) and `hand` (fore) of a quadruped.
std::vector<Foot> find_feet(const Rig3D& rig) {
    std::vector<Foot> out;
    std::vector<const char*> roles{"foot"};
    if (rig.templateName == "quadruped") roles.push_back("hand");
    for (const char* role : roles)
        for (const char* side : {"l", "r"}) {
            const int f = rig.find_role(role, 0, side);
            if (f < 0) continue;
            const int b = rig.node(f).parent;
            const int a = b >= 0 ? rig.node(b).parent : -1;
            if (a < 0 || !rig.is_bone(b) || !rig.is_bone(a)) continue;
            out.push_back({rig.node(f).name, f, b, a});
        }
    return out;
}

float median(std::vector<float> v) {
    if (v.empty()) return 0.0f;
    std::sort(v.begin(), v.end());
    return v[v.size() / 2];
}

// The frames a contact covers (cyclic ones wrap through the end) with their times continuing past `duration` after the wrap.
struct Run {
    std::vector<int> idx;
    std::vector<float> u;
};

Run contact_run(const Anim3DContact& c, int n, float dt, float duration, bool periodic) {
    Run r;
    const int from = int(std::clamp(std::ceil(c.from / dt - 1e-3f), 0.0f, float(n)));
    const int to = int(std::clamp(std::floor(c.to / dt + 1e-3f), -1.0f, float(n)));
    if (c.from <= c.to) {
        for (int i = from; i <= to; ++i) {
            r.idx.push_back(i);
            r.u.push_back(float(i) * dt);
        }
    } else {
        const int last = periodic ? n - 1 : n;
        for (int i = from; i <= last; ++i) {
            r.idx.push_back(i);
            r.u.push_back(float(i) * dt);
        }
        for (int i = 0; i <= to; ++i) {
            r.idx.push_back(i);
            r.u.push_back(duration + float(i) * dt);
        }
    }
    return r;
}

// Stretches of true values of `mask` as [first, last] frames; cyclic ones may have last < first.
std::vector<std::pair<int, int>> mask_runs(const std::vector<char>& mask, bool cyclic) {
    const int m = int(mask.size());
    std::vector<std::pair<int, int>> out;
    if (m == 0) return out;
    if (std::all_of(mask.begin(), mask.end(), [](char c) { return c != 0; })) {
        out.push_back({0, m - 1});
        return out;
    }
    for (int s = 0; s < m; ++s) {
        const bool prev = s > 0 ? mask[std::size_t(s - 1)] != 0 : (cyclic && mask[std::size_t(m - 1)] != 0);
        if (!mask[std::size_t(s)] || prev) continue;
        int e = s;
        while (true) {
            const int nx = e + 1 < m ? e + 1 : (cyclic ? 0 : -1);
            if (nx < 0 || !mask[std::size_t(nx)]) break;
            e = nx;
        }
        out.push_back({s, e});
    }
    return out;
}

FootSkateReport skate_impl(const Anim3DClip& clip, const Rig3D& rig, float groundSpeed) {
    FootSkateReport rep;
    if (!rig.skeleton || clip.duration <= 0.0f) return rep;
    const SkeletonAsset& sk = *rig.skeleton;
    const Anim3DBinding bind = bind_anim3d(clip, sk);
    const Vec3 travel = anim3d_ground_direction(clip);
    for (const Anim3DContact& c : clip.contacts) {
        const int node = rig.find(c.bone);
        FootSkateReport::Foot foot;
        foot.bone = c.bone;
        foot.from = c.from;
        foot.to = c.to;
        if (node < 0) {
            foot.known = false;  // measured as 0: the rig has no such bone
            rep.feet.push_back(foot);
            continue;
        }
        const float len = c.from <= c.to ? c.to - c.from : clip.duration - c.from + c.to;
        const int steps = int(std::clamp(std::ceil(len * 60.0f), 1.0f, 6000.0f));
        // 60 samples a second, plus every key time of the clip inside the contact: a slide that lives between two samples (a
        // quick step of a clip with sparse keys, a key that jumps and comes back) is measured at its key.
        std::vector<float> times;
        for (int k = 0; k <= steps; ++k) times.push_back(c.from + len * float(k) / float(steps));
        for (const Anim3DTrack& tr : clip.tracks)
            for (const ClipKey& key : tr.keys) {
                if (c.from <= c.to) {
                    if (key.t >= c.from && key.t <= c.to) times.push_back(key.t);
                } else if (key.t >= c.from) {
                    times.push_back(key.t);
                } else if (key.t <= c.to) {
                    times.push_back(key.t + clip.duration);
                }
            }
        std::sort(times.begin(), times.end());
        times.erase(std::unique(times.begin(), times.end(), [](float a, float b) { return b - a < 1e-5f; }),
                    times.end());
        // Bounded: an imported clip whose tracks all have keys of their own times could give a sample per key of every
        // track; past 20000 a contact keeps every n-th time (the 60-a-second ones stay dense enough).
        constexpr std::size_t kMaxSkateSamples = 20000;
        if (times.size() > kMaxSkateSamples) {
            const std::size_t stride = (times.size() + kMaxSkateSamples - 1) / kMaxSkateSamples;
            std::vector<float> kept;
            for (std::size_t k = 0; k < times.size(); k += stride) kept.push_back(times[k]);
            if (kept.back() != times.back()) kept.push_back(times.back());
            times = std::move(kept);
        }
        float path = 0.0f;
        Vec3 first{}, prev{};
        for (std::size_t k = 0; k < times.size(); ++k) {
            const float u = times[k];
            Pose pose = rig.rest;
            sample_anim3d(clip, bind, sk, u > clip.duration ? u - clip.duration : u, pose);
            const Vec3 p = pose_frame(sk, pose).pos[std::size_t(node)] + travel * (groundSpeed * u);
            const Vec3 h{p.x, 0.0f, p.z};
            if (k == 0) first = prev = h;
            path += length(h - prev);
            foot.worstSlide = std::max(foot.worstSlide, length(h - first));
            prev = h;
        }
        foot.slidePerSecond = len > 1e-4f ? path / len : 0.0f;
        if (foot.worstSlide > rep.worstSlide || rep.worstBone.empty()) {
            rep.worstSlide = foot.worstSlide;
            rep.worstBone = c.bone;
        }
        rep.feet.push_back(foot);
    }
    return rep;
}

float mean_slide(const FootSkateReport& r) {
    if (r.feet.empty()) return 0.0f;
    float s = 0.0f;
    int known = 0;
    for (const auto& f : r.feet) {
        if (!f.known) continue;
        s += f.slidePerSecond;
        ++known;
    }
    return known > 0 ? s / float(known) : 0.0f;
}

struct Work {
    const Anim3DClip& clip;
    const Rig3D& rig;
    const SkeletonAsset& sk;
    int n = 0;
    float dt = 0.0f;
    bool periodic = false;
    float ground = 0.0f;   // model units per second the ground moves under the character
    Vec3 travel{0, 0, 1};  // where the character goes; a planted foot moves the opposite way
    std::vector<Dense> D;

    float time(int i) const { return i >= n ? clip.duration : float(i) * dt; }
    int wrap(int i) const { return periodic ? ((i % n) + n) % n : std::clamp(i, 0, n); }

    Dense* find(const std::string& bone, Anim3DChannel ch) {
        for (Dense& d : D)
            if (d.ch == ch && d.bone == bone) return &d;
        return nullptr;
    }
    Dense& ensure(const std::string& bone, Anim3DChannel ch) {
        if (Dense* d = find(bone, ch)) return *d;
        Dense d;
        d.bone = bone;
        d.ch = ch;
        d.node = sk.find_node(bone);
        d.v.assign(std::size_t(n) + 1, rest_value(ch, clip.quat));
        d.src = d.v;
        D.push_back(std::move(d));
        return D.back();
    }

    Pose pose_at(int i) const {
        Pose p = rig.rest;
        for (const Dense& d : D) {
            if (d.node < 0) continue;
            const SkelNode& rest = sk.nodes[std::size_t(d.node)];
            const V4& v = d.v[std::size_t(i)];
            const std::size_t nd = std::size_t(d.node);
            switch (d.ch) {
                case Anim3DChannel::Rotation:
                    p.rotation[nd] = normalize(rest.rotation * v_to_quat(v, clip.quat));
                    break;
                case Anim3DChannel::Translation: p.translation[nd] = rest.translation + Vec3{v[0], v[1], v[2]}; break;
                case Anim3DChannel::Scale:
                    p.scale[nd] = Vec3{rest.scale.x * v[0], rest.scale.y * v[1], rest.scale.z * v[2]};
                    break;
                case Anim3DChannel::Weights: break;
            }
        }
        return p;
    }
    std::vector<PoseFrame> frames() const {
        std::vector<PoseFrame> out;
        out.reserve(std::size_t(n) + 1);
        for (int i = 0; i <= n; ++i) out.push_back(pose_frame(sk, pose_at(i)));
        return out;
    }
    // Where the ground has carried a point of the model at frame time `u` (so a planted foot has a constant world position).
    Vec3 world(const Vec3& p, float u) const { return p + travel * (ground * u); }

    // Frame n of a periodic clip is frame 0.
    void close_seam() {
        if (!periodic) return;
        for (Dense& d : D) d.v[std::size_t(n)] = d.v[0];
    }
};

void smooth_track(Work& w, Dense& d, float sigma) {
    const int radius = std::max(1, int(std::ceil(3.0f * sigma)));
    std::vector<float> kernel(std::size_t(radius) + 1);
    for (int k = 0; k <= radius; ++k) kernel[std::size_t(k)] = det::exp(-float(k * k) / (2.0f * sigma * sigma));
    const bool rot = d.ch == Anim3DChannel::Rotation;
    const int frames = w.periodic ? w.n : w.n + 1;
    std::vector<V4> out(d.v.size());
    for (int i = 0; i < frames; ++i) {
        const Quat center = rot ? v_to_quat(d.v[std::size_t(i)], w.clip.quat) : Quat{};
        float total = 0.0f;
        V4 acc{};
        Quat qacc{0, 0, 0, 0};
        for (int k = -radius; k <= radius; ++k) {
            int j = i + k;
            if (w.periodic) {
                j = ((j % w.n) + w.n) % w.n;
            } else if (j < 0 || j > w.n) {
                continue;
            }
            const float wt = kernel[std::size_t(std::abs(k))];
            total += wt;
            if (rot) {
                Quat q = v_to_quat(d.v[std::size_t(j)], w.clip.quat);
                if (dot(q, center) < 0.0f) q = {-q.x, -q.y, -q.z, -q.w};
                qacc = {qacc.x + q.x * wt, qacc.y + q.y * wt, qacc.z + q.z * wt, qacc.w + q.w * wt};
            } else {
                for (std::size_t c = 0; c < 3; ++c) acc[c] += d.v[std::size_t(j)][c] * wt;
            }
        }
        if (rot) {
            out[std::size_t(i)] = quat_to_v(qacc, w.clip.quat, d.src[std::size_t(i)]);
        } else {
            for (std::size_t c = 0; c < 3; ++c) acc[c] /= total;
            out[std::size_t(i)] = acc;
        }
    }
    if (w.periodic) out[std::size_t(w.n)] = out[0];
    d.v = std::move(out);
}

// Frames to keep: the first, the last, `force`d ones, and the ones that the curve needs to stay within `budget`.
std::vector<int> reduce_keys(const Dense& d, bool quat, float budget, const std::vector<char>& force, int n) {
    std::vector<char> keep(force);
    keep[0] = keep[std::size_t(n)] = 1;
    std::vector<std::pair<int, int>> stack;
    int prev = 0;
    for (int i = 1; i <= n; ++i)
        if (keep[std::size_t(i)]) {
            stack.push_back({prev, i});
            prev = i;
        }
    while (!stack.empty()) {
        const auto [a, b] = stack.back();
        stack.pop_back();
        if (b - a < 2) continue;
        float worst = -1.0f;
        int at = -1;
        for (int j = a + 1; j < b; ++j) {
            const V4 p =
                interp_value(d.v[std::size_t(a)], d.v[std::size_t(b)], float(j - a) / float(b - a), d.ch, quat);
            const float e = value_error(p, d.v[std::size_t(j)], d.ch, quat);
            if (e > worst) {
                worst = e;
                at = j;
            }
        }
        if (at >= 0 && worst > budget) {
            keep[std::size_t(at)] = 1;
            stack.push_back({a, at});
            stack.push_back({at, b});
        }
    }
    std::vector<int> out;
    for (int i = 0; i <= n; ++i)
        if (keep[std::size_t(i)]) out.push_back(i);
    return out;
}

std::string channel_text(Anim3DChannel c) { return anim3d_channel_name(c); }

Error option_error(const char* pointer, const std::string& what, const std::string& fix) {
    return make_error(std::string("clean options ") + pointer + ": " + what, fix);
}

}  // namespace

FootSkateReport foot_skate(const Anim3DClip& clip, const Rig3D& rig) { return skate_impl(clip, rig, clip.groundSpeed); }

Result<CleanResult> clean_anim3d(const Anim3DClip& clip, const Rig3D& rig, const CleanOptions& opt) {
    // Inputs first, before any work.
    if (!rig.skeleton || rig.bones.empty())
        return make_error("cannot clean: the rig has no skin",
                          "Pass the model the clip was made for (a skinned .glb).");
    if (!(opt.jitter >= 0.0f && opt.jitter <= 1.0f))
        return option_error(
            "/options/jitter", std::format("{} is not between 0 and 1", opt.jitter),
            "Use 0 for no smoothing and up to 1 for the strongest; 0.2 to 0.4 removes hand-keyed noise.");
    if (!(opt.errorBudget >= 0.0f))
        return option_error("/options/errorBudget",
                            std::format("{} is not a number of degrees of 0 or more", opt.errorBudget),
                            "Use 0 to keep every frame, or degrees (0.5 is invisible).");
    if (!(opt.translationBudget >= 0.0f))
        return option_error("/options/translationBudget",
                            std::format("{} is not a length of 0 or more", opt.translationBudget),
                            "Use 0 to keep every frame, or model units (0.002 is invisible).");
    if (!(opt.fps >= 1.0f && opt.fps <= 240.0f))
        return option_error("/options/fps", std::format("{} is not between 1 and 240", opt.fps),
                            "Use the rate of the clip's keys, 30 for most clips.");
    if (clip.is_additive() && (opt.lockFeet || opt.rootOverFeet || opt.detectContacts))
        return make_error("cannot find or plant the feet of an additive clip: its keys are differences, not a pose",
                          "Clean the ordinary clip first, then make the additive one with anim3d.make_additive; or "
                          "leave lockFeet, rootOverFeet and detectContacts off.");
    if (!(clip.duration > 0.0f))
        return make_error("cannot clean: the clip has no duration",
                          "Set `duration` to the length of the motion in seconds.");
    if (double(clip.duration) * double(opt.fps) > kMaxFrames)
        return option_error(
            "/options/fps",
            std::format("{} s at {} fps is more than {} frames", clip.duration, opt.fps, int(kMaxFrames)),
            "Lower fps or cut the clip into shorter ones.");
    if (!(opt.contactHeight >= 0.0f) || !(opt.contactSpeed >= 0.0f) || !(opt.minContactTime >= 0.0f) ||
        opt.blendFrames < 0 || opt.blendFrames > 60 || !(opt.supportMargin >= 0.0f))
        return option_error("/options/contactHeight",
                            "contactHeight, contactSpeed, minContactTime, blendFrames (at most 60) and supportMargin "
                            "must be numbers of 0 or more",
                            "Use 0 or more; the defaults are 0.03, 0.3, 0.1, 3 and 0.4.");
    if (opt.rootOverFeet && !opt.lockFeet)
        return option_error(
            "/options/rootOverFeet",
            "rootOverFeet moves the root, which drags the feet with it, and only lockFeet puts them back",
            "Set lockFeet too, or leave rootOverFeet off.");
    if (const std::vector<ClipIssue> issues = check_anim3d_rig(clip, rig); !issues.empty())
        return make_error(
            std::format("cannot clean: {} {} (and {} more)", issues[0].pointer, issues[0].message, issues.size() - 1),
            issues[0].hint);
    if ((opt.lockFeet || opt.rootOverFeet) && clip.contacts.empty() && !opt.detectContacts)
        return make_error("cannot " + std::string(opt.lockFeet ? "lock the feet" : "keep the root over the feet") +
                              ": the clip has no contacts (stretches where a foot stands)",
                          "Pass detectContacts to find them from the motion, or add them to the clip's `contacts`.");

    const SkeletonAsset& sk = *rig.skeleton;
    {
        // Memory before allocating, in 64 bits: every distinct track and the bones the cleaning may add, twice (source and
        // work), plus the world pose of every bone at every frame.
        std::vector<std::pair<std::string, int>> distinct;
        for (const Anim3DTrack& tr : clip.tracks) {
            const std::pair<std::string, int> key{tr.bone, int(tr.channel)};
            if (std::find(distinct.begin(), distinct.end(), key) == distinct.end()) distinct.push_back(key);
        }
        const double frames = std::ceil(double(clip.duration) * double(opt.fps)) + 1.0;
        const double bytes = frames * ((double(distinct.size()) + 12.0) * 2.0 * double(sizeof(V4)) +
                                       double(sk.nodes.size()) * 2.0 * double(sizeof(Vec3) + sizeof(Quat)));
        if (bytes > kMaxBytes)
            return option_error("/options/fps",
                                std::format("{} tracks over {} frames would need about {} MB (the limit is {} MB)",
                                            distinct.size(), int(frames), int(bytes / 1048576.0),
                                            int(kMaxBytes / 1048576.0)),
                                "Lower fps, or trim the clip into shorter ones.");
    }
    Work w{clip, rig, sk};
    w.travel = anim3d_ground_direction(clip);
    w.n = std::max(2, int(std::ceil(clip.duration * opt.fps - 1e-4f)));
    w.dt = clip.duration / float(w.n);
    CleanResult res;
    CleanReport& rep = res.report;

    // The dense tracks; the last track of a bone and channel wins, as it does when the clip plays.
    for (const Anim3DTrack& tr : clip.tracks) {
        if (tr.channel == Anim3DChannel::Weights) continue;  // morph weights are kept as they are (below)
        Dense* d = w.find(tr.bone, tr.channel);
        if (!d) {
            w.D.emplace_back();
            d = &w.D.back();
            d->bone = tr.bone;
            d->ch = tr.channel;
            d->node = sk.find_node(tr.bone);
        }
        d->keysBefore = int(tr.keys.size());  // a repeated track replaces the one before, as when the clip plays
        d->src.resize(std::size_t(w.n) + 1);
        for (int i = 0; i <= w.n; ++i) d->src[std::size_t(i)] = sample_anim3d_track(tr, clip.quat, w.time(i));
        d->v = d->src;
    }
    for (const Dense& d : w.D) rep.keysBefore += d.keysBefore;
    // A quaternion and its negative are one rotation: keep each track in one hemisphere, so the filter and the keys of the
    // result never flip sign between frames.
    if (clip.quat)
        for (Dense& d : w.D) {
            if (d.ch != Anim3DChannel::Rotation) continue;
            for (std::size_t i = 1; i < d.src.size(); ++i) {
                const V4& a = d.src[i - 1];
                V4& b = d.src[i];
                if (a[0] * b[0] + a[1] * b[1] + a[2] * b[2] + a[3] * b[3] < 0.0f) b = {-b[0], -b[1], -b[2], -b[3]};
            }
            d.v = d.src;
        }
    if (clip.loop) {
        bool closed = true;
        for (const Dense& d : w.D)
            closed = closed && value_error(d.v.front(), d.v.back(), d.ch, clip.quat) <=
                                   (d.ch == Anim3DChannel::Rotation ? 0.05f : 1e-3f);
        w.periodic = closed;
    }

    // 1. Smoothing.
    if (opt.jitter > 0.0f) {
        const float sigma = std::max(0.2f, opt.jitter * 3.0f);
        for (Dense& d : w.D) smooth_track(w, d, sigma);
        rep.notes.push_back(std::format("smoothed every track with a Gaussian of {:.2f} frames{}", sigma,
                                        w.periodic ? " across the loop seam" : ""));
    }

    // 2. Contacts and the ground speed.
    const std::vector<Foot> feet = find_feet(rig);
    std::vector<Anim3DContact> contacts = clip.contacts;
    float ground = clip.groundSpeed;
    const bool needFeet = opt.detectContacts || opt.lockFeet || opt.rootOverFeet;
    std::vector<PoseFrame> pf;
    if (needFeet) pf = w.frames();
    if (opt.detectContacts) {
        if (feet.empty())
            return make_error("cannot detect contacts: the rig has no two-bone legs ending in a foot",
                              "Detection reads the `foot` bones of a humanoid or bird rig and the `foot` and `hand` "
                              "bones of a quadruped "
                              "(rig.create).");
        // The model-space horizontal velocity (x, z) of a foot at frame i, from the frames around it.
        const int half = std::max(1, int(std::lround(0.06f / w.dt)));
        auto foot_vel = [&](int node, int i) {
            int a = i + half, b = i - half;
            if (!w.periodic) {
                a = std::min(a, w.n);
                b = std::max(b, 0);
            }
            const float span = float(std::max(1, a - b)) * w.dt;
            const Vec3 va = pf[std::size_t(w.wrap(a))].pos[std::size_t(node)],
                       vb = pf[std::size_t(w.wrap(b))].pos[std::size_t(node)];
            return std::array<float, 2>{(va.x - vb.x) / span, (va.z - vb.z) / span};
        };
        // The height a foot stands at: a low percentile of its heights, so one noisy dip does not set it.
        auto lowest = [&](int node) {
            std::vector<float> h;
            for (const PoseFrame& fr : pf) h.push_back(fr.pos[std::size_t(node)].y);
            std::sort(h.begin(), h.end());
            return h[h.size() / 10];
        };
        // The ground is where the clip's own feet come lowest, so a walk up a stair, on a platform or with a root offset by
        // half a metre still finds its steps. A foot is on the ground when it comes down to within a tenth of the leg
        // (plus contactHeight) of that lowest foot, so a foot held up while the other stands gets no made-up contact. The
        // whole clip held more than a leg above the rig's own standing height is flying or swimming: no contact at all.
        const PoseFrame restFrame = pose_frame(sk, rig.rest);
        std::vector<char> onGround(feet.size(), 1);
        std::vector<float> above(feet.size(), 0.0f), legs(feet.size(), 0.0f);
        float lift = 1e30f, longest = 0.0f;
        for (std::size_t fi = 0; fi < feet.size(); ++fi) {
            const Foot& f = feet[fi];
            legs[fi] = length(restFrame.pos[std::size_t(f.thigh)] - restFrame.pos[std::size_t(f.shin)]) +
                       length(restFrame.pos[std::size_t(f.shin)] - restFrame.pos[std::size_t(f.foot)]);
            above[fi] =
                lowest(f.foot) - restFrame.pos[std::size_t(f.foot)].y;  // how far above its rest height it comes
            lift = std::min(lift, above[fi]);
            longest = std::max(longest, legs[fi]);
        }
        for (std::size_t fi = 0; fi < feet.size(); ++fi) {
            const Foot& f = feet[fi];
            const bool flying = lift > longest + opt.contactHeight;
            if (flying || above[fi] > lift + 0.1f * legs[fi] + opt.contactHeight) {
                onGround[fi] = 0;
                rep.notes.push_back(
                    std::format("no contact for '{}': it never comes down to the ground (lowest {:.3f} above its rest "
                                "height, {:.3f} "
                                "for the lowest foot of the clip{}); a flying or held-up foot is not planted",
                                f.name, above[fi], lift, flying ? ", more than a leg above the ground" : ""));
            }
        }
        // The ground speed the feet show when they are low, if the clip does not say.
        if (ground <= 0.0f) {
            std::vector<float> along;
            for (std::size_t fi = 0; fi < feet.size(); ++fi) {
                if (!onGround[fi]) continue;
                const Foot& f = feet[fi];
                const float minY = lowest(f.foot);
                for (int i = 0; i <= w.n; ++i)
                    if (pf[std::size_t(i)].pos[std::size_t(f.foot)].y <= minY + opt.contactHeight) {
                        const auto v = foot_vel(f.foot, i);
                        along.push_back(v[0] * w.travel.x + v[1] * w.travel.z);
                    }
            }
            const float est = -median(along);
            ground = est >= 0.05f ? est : 0.0f;
        }
        std::vector<Anim3DContact> found;
        const int m = w.periodic ? w.n : w.n + 1;
        const int minFrames = std::max(1, int(std::ceil(opt.minContactTime / w.dt - 1e-3f)));
        for (std::size_t fi = 0; fi < feet.size(); ++fi) {
            const Foot& f = feet[fi];
            const float minY = lowest(f.foot);
            std::vector<char> mask(std::size_t(m), 0);
            for (int i = 0; i < m; ++i) {
                if (!onGround[fi] || pf[std::size_t(i)].pos[std::size_t(f.foot)].y > minY + opt.contactHeight) continue;
                const auto v = foot_vel(f.foot, i);
                const float vx = v[0] + w.travel.x * ground, vz = v[1] + w.travel.z * ground;
                if (std::sqrt(vx * vx + vz * vz) < opt.contactSpeed) mask[std::size_t(i)] = 1;
            }
            // The centred speed above mixes the swing into the first and last frames of a stance: a planted run takes in
            // the low frames beside it that hold still on their planted side alone, as far as that window is blind.
            for (int pass = 0; opt.sharpContacts && onGround[fi] && pass < half; ++pass) {
                const std::vector<char> planted = mask;
                for (int i = 0; i < m; ++i) {
                    const Vec3 at = pf[std::size_t(i)].pos[std::size_t(f.foot)];
                    if (planted[std::size_t(i)] || at.y > minY + opt.contactHeight) continue;
                    for (int side : {-1, 1}) {
                        int j = i + side;
                        if (w.periodic)
                            j = (j + m) % m;
                        else if (j < 0 || j >= m)
                            continue;
                        if (!planted[std::size_t(j)]) continue;
                        const Vec3 next = pf[std::size_t(w.wrap(i + side))].pos[std::size_t(f.foot)];
                        const float span = float(side) * w.dt;
                        const float vx = (next.x - at.x) / span + w.travel.x * ground;
                        const float vz = (next.z - at.z) / span + w.travel.z * ground;
                        if (std::sqrt(vx * vx + vz * vz) < opt.contactSpeed) mask[std::size_t(i)] = 1;
                    }
                }
            }
            // A one-frame gap is noise, not a step.
            const std::vector<char> raw = mask;
            for (int i = 0; i < m; ++i) {
                const int p = i > 0 ? i - 1 : (w.periodic ? m - 1 : -1), q = i + 1 < m ? i + 1 : (w.periodic ? 0 : -1);
                if (p >= 0 && q >= 0 && !raw[std::size_t(i)] && raw[std::size_t(p)] && raw[std::size_t(q)])
                    mask[std::size_t(i)] = 1;
            }
            std::vector<char> keepMask(std::size_t(m), 0);
            for (const auto& [s, e] : mask_runs(mask, w.periodic)) {
                const int count = e >= s ? e - s + 1 : m - s + e + 1;
                if (count < minFrames) continue;
                for (int k = 0, i = s; k < count; ++k, i = (i + 1) % m) keepMask[std::size_t(i)] = 1;
            }
            // Union with the contacts the clip has for this foot.
            if (opt.mergeContacts)
                for (const Anim3DContact& c : clip.contacts)
                    if (c.bone == f.name)
                        for (int i : contact_run(c, w.n, w.dt, clip.duration, w.periodic).idx)
                            keepMask[std::size_t(i % m)] = 1;
            for (const auto& [s, e] : mask_runs(keepMask, w.periodic)) {
                Anim3DContact c;
                c.bone = f.name;
                const bool whole = s == 0 && e == m - 1;
                c.from = whole ? 0.0f : w.time(s);
                c.to = whole ? clip.duration : (!w.periodic && e == w.n ? clip.duration : w.time(e));
                found.push_back(c);
            }
        }
        std::vector<Anim3DContact> kept;
        if (opt.mergeContacts) {
            for (const Anim3DContact& c : clip.contacts)
                if (std::none_of(feet.begin(), feet.end(), [&](const Foot& f) { return f.name == c.bone; }))
                    kept.push_back(c);
        }
        for (const Anim3DContact& c : found) kept.push_back(c);
        contacts = std::move(kept);
        rep.notes.push_back(std::format("found {} contacts from the motion", found.size()));
    }
    w.ground = ground;

    // Ground speed measured from the planted feet: how fast they move back in the model's frame while they stand.
    auto run_of = [&](const Anim3DContact& c) { return contact_run(c, w.n, w.dt, clip.duration, w.periodic); };
    float measured = 0.0f;
    if (!contacts.empty() && needFeet) {
        std::vector<float> speeds;
        for (const Anim3DContact& c : contacts) {
            const auto it = std::find_if(feet.begin(), feet.end(), [&](const Foot& f) { return f.name == c.bone; });
            if (it == feet.end()) continue;
            const Run r = run_of(c);
            if (r.idx.size() < 3) continue;
            // How far along the travel direction the foot is at frame i.
            auto ahead = [&](int i) { return dot(pf[std::size_t(i)].pos[std::size_t(it->foot)], w.travel); };
            float mu = 0.0f, mz = 0.0f;
            for (std::size_t k = 0; k < r.idx.size(); ++k) {
                mu += r.u[k];
                mz += ahead(r.idx[k]);
            }
            mu /= float(r.idx.size());
            mz /= float(r.idx.size());
            float num = 0.0f, den = 0.0f;
            for (std::size_t k = 0; k < r.idx.size(); ++k) {
                num += (r.u[k] - mu) * (ahead(r.idx[k]) - mz);
                den += (r.u[k] - mu) * (r.u[k] - mu);
            }
            if (den > 1e-9f) speeds.push_back(-num / den);
        }
        measured = median(speeds);
    }
    float outGround = clip.groundSpeed;
    if (clip.groundSpeed <= 0.0f && measured >= 0.05f) {
        outGround = measured;
        ground = measured;
        rep.notes.push_back(
            std::format("measured a ground speed of {:.3f} units per second from the planted feet", measured));
    } else if (clip.groundSpeed > 0.0f && measured > 0.0f &&
               std::fabs(measured - clip.groundSpeed) > 0.1f * clip.groundSpeed) {
        rep.notes.push_back(
            std::format("the planted feet move at {:.3f} units per second but the clip says groundSpeed {:.3f}: "
                        "check groundSpeed, or the feet will slide in the game",
                        measured, clip.groundSpeed));
    }
    w.ground = ground;

    // Skate before: the source with the contacts in use, against the ground speed in use.
    if (!contacts.empty()) {
        Anim3DClip before = clip;
        before.contacts = contacts;
        const FootSkateReport sb = skate_impl(before, rig, ground);
        rep.footSkateBefore = mean_slide(sb);
        rep.worstSlideBefore = sb.worstSlide;
    }

    // Which frames each foot stands.
    auto planted_masks = [&]() {
        std::vector<std::vector<char>> m(feet.size(), std::vector<char>(std::size_t(w.n) + 1, 0));
        for (const Anim3DContact& c : contacts)
            for (std::size_t fi = 0; fi < feet.size(); ++fi)
                if (feet[fi].name == c.bone)
                    for (int i : run_of(c).idx) m[fi][std::size_t(i)] = 1;
        return m;
    };

    // Where the feet stand before the root moves: the lock holds them there, so a root pulled back over them brings the legs
    // with it instead of the feet following the root.
    const std::vector<PoseFrame> pfFeet = pf;

    // 3. The root over the feet.
    if (opt.rootOverFeet) {
        const int root = rig.find_role("root", 0, "");
        if (root < 0) {
            rep.notes.push_back("the root was not moved: the rig has no `root` bone");
        } else {
            const auto planted = planted_masks();
            std::vector<Vec3> shift(std::size_t(w.n) + 1);
            int moved = 0;
            for (int i = 0; i <= w.n; ++i) {
                float x0 = 1e30f, x1 = -1e30f, z0 = 1e30f, z1 = -1e30f;
                bool any = false;
                for (std::size_t fi = 0; fi < feet.size(); ++fi) {
                    if (!planted[fi][std::size_t(i)]) continue;
                    const Vec3 p = pf[std::size_t(i)].pos[std::size_t(feet[fi].foot)];
                    x0 = std::min(x0, p.x);
                    x1 = std::max(x1, p.x);
                    z0 = std::min(z0, p.z);
                    z1 = std::max(z1, p.z);
                    any = true;
                }
                if (!any) continue;
                const Vec3 r = pf[std::size_t(i)].pos[std::size_t(root)];
                const float tx = std::clamp(r.x, x0 - opt.supportMargin, x1 + opt.supportMargin);
                const float tz = std::clamp(r.z, z0 - opt.supportMargin, z1 + opt.supportMargin);
                shift[std::size_t(i)] = {tx - r.x, 0.0f, tz - r.z};
                if (std::fabs(tx - r.x) + std::fabs(tz - r.z) > 1e-5f) ++moved;
            }
            if (moved > 0) {
                // The correction fades in and out instead of popping.
                std::vector<Vec3> soft(shift.size());
                const int frames = w.periodic ? w.n : w.n + 1;
                for (int i = 0; i < frames; ++i) {
                    Vec3 acc{};
                    float tw = 0.0f;
                    for (int k = -2; k <= 2; ++k) {
                        int j = i + k;
                        if (w.periodic) {
                            j = ((j % w.n) + w.n) % w.n;
                        } else if (j < 0 || j > w.n) {
                            continue;
                        }
                        const float wt = k == 0 ? 3.0f : (std::abs(k) == 1 ? 2.0f : 1.0f);
                        acc = acc + shift[std::size_t(j)] * wt;
                        tw += wt;
                    }
                    soft[std::size_t(i)] = acc * (1.0f / tw);
                }
                if (w.periodic) soft[std::size_t(w.n)] = soft[0];
                Dense& d = w.ensure(sk.nodes[std::size_t(root)].name, Anim3DChannel::Translation);
                const int parent = sk.nodes[std::size_t(root)].parent;
                for (int i = 0; i <= w.n; ++i) {
                    Vec3 s = soft[std::size_t(i)];
                    if (parent >= 0) s = pf[std::size_t(i)].rot[std::size_t(parent)].conjugate().rotate(s);
                    d.v[std::size_t(i)][0] += s.x;
                    d.v[std::size_t(i)][1] += s.y;
                    d.v[std::size_t(i)][2] += s.z;
                }
                pf = w.frames();
                rep.notes.push_back(std::format("pulled the root back over the planted feet on {} frames", moved));
            }
        }
    }

    // 4. Lock the feet.
    if (opt.lockFeet) {
        int locked = 0;
        float worstMiss = 0.0f;
        for (const Anim3DContact& c : contacts) {
            const auto it = std::find_if(feet.begin(), feet.end(), [&](const Foot& f) { return f.name == c.bone; });
            if (it == feet.end()) {
                rep.notes.push_back(
                    std::format("the contact of '{}' was not locked: it is not the end of a two-bone leg", c.bone));
                continue;
            }
            const Run r = run_of(c);
            if (r.idx.empty()) continue;
            Vec3 avg{};
            for (std::size_t k = 0; k < r.idx.size(); ++k)
                avg = avg + w.world(pfFeet[std::size_t(r.idx[k])].pos[std::size_t(it->foot)], r.u[k]);
            avg = avg * (1.0f / float(r.idx.size()));
            // Inside the contact the foot is held fully; the blend ramps in before it and out after it.
            struct Held {
                int frame;
                float u, weight;
            };
            std::vector<Held> held;
            std::vector<char> standing(std::size_t(w.n) + 1, 0);
            for (const Anim3DContact& other : contacts)
                if (other.bone == c.bone)
                    for (int i : run_of(other).idx) standing[std::size_t(i)] = 1;
            for (std::size_t k = 0; k < r.idx.size(); ++k) held.push_back({r.idx[k], r.u[k], 1.0f});
            for (int e = 1; e <= opt.blendFrames; ++e) {
                const float wt = float(opt.blendFrames - e + 1) / float(opt.blendFrames + 1);
                for (int side : {-1, 1}) {
                    const int raw = side < 0 ? r.idx.front() - e : r.idx.back() + e;
                    const float u = side < 0 ? r.u.front() - float(e) * w.dt : r.u.back() + float(e) * w.dt;
                    if (!w.periodic && (raw < 0 || raw > w.n)) continue;
                    const int i = w.periodic ? ((raw % w.n) + w.n) % w.n : raw;
                    if (!standing[std::size_t(i)]) held.push_back({i, u, wt});
                }
            }
            for (const Held& h : held) {
                const int i = h.frame;
                Pose pose = w.pose_at(i);
                const PoseFrame fr = pose_frame(sk, pose);
                const Vec3 planted = avg - w.travel * (w.ground * h.u);
                const Vec3 here = fr.pos[std::size_t(it->foot)];
                Vec3 target = here + (planted - here) * h.weight;
                // Beside the contact the foot is only drawn sideways, never pushed into the floor.
                if (h.weight < 1.0f) target.y = std::max(target.y, here.y);
                // A target a hair beyond the leg's reach would snap the knee straight: stay a little inside it.
                const Vec3 hip = fr.pos[std::size_t(it->thigh)];
                const float reach =
                    h.weight < 1.0f
                        ? length(here - hip)  // beside the contact the knee never straightens more than animated
                        : std::max(0.995f * (length(fr.pos[std::size_t(it->shin)] - hip) +
                                             length(here - fr.pos[std::size_t(it->shin)])),
                                   length(here - hip));
                const float dist = length(target - hip);
                if (dist > reach) {
                    if (h.weight >= 1.0f) worstMiss = std::max(worstMiss, dist - reach);
                    target = hip + (target - hip) * (reach / dist);
                }
                auto sol = solve_two_bone(sk, pose, it->thigh, it->shin, it->foot, target,
                                          fr.pos[std::size_t(it->shin)], 1.0f, fr.rot[std::size_t(it->foot)]);
                if (!sol) {
                    rep.notes.push_back("a leg could not be solved: " + sol.error().to_string());
                    continue;
                }
                for (int nd : {it->thigh, it->shin, it->foot}) {
                    Dense& d = w.ensure(sk.nodes[std::size_t(nd)].name, Anim3DChannel::Rotation);
                    const Quat q =
                        normalize(sk.nodes[std::size_t(nd)].rotation.conjugate() * pose.rotation[std::size_t(nd)]);
                    d.v[std::size_t(i)] = quat_to_v(q, clip.quat, d.v[std::size_t(i)]);
                }
            }
            ++locked;
        }
        w.close_seam();
        rep.notes.push_back(std::format("locked {} planted feet", locked));
        if (worstMiss > 0.005f)
            rep.notes.push_back(std::format(
                "a leg could not fully reach where its foot landed (short by {:.3f} units, the knee "
                "was kept slightly bent): the pelvis is too high there; try rootOverFeet or a shorter contact",
                worstMiss));
    }
    w.close_seam();

    // 5. Key reduction and the result.
    Anim3DClip& out = res.clip;
    out.path = clip.path;
    out.mtime = clip.mtime;
    out.doc = clip.doc;
    out.rig = clip.rig;
    out.templateName = clip.templateName;
    out.duration = clip.duration;
    out.loop = clip.loop;
    out.quat = clip.quat;
    out.groundSpeed = outGround;
    out.events = clip.events;
    out.markers = clip.markers;
    out.generated = clip.generated;
    out.additive = clip.additive;
    std::sort(contacts.begin(), contacts.end(), [](const Anim3DContact& a, const Anim3DContact& b) {
        return a.bone != b.bone ? a.bone < b.bone : a.from < b.from;
    });
    out.contacts = contacts;

    std::vector<char> force(std::size_t(w.n) + 1, 0);
    auto force_time = [&](float t) { force[std::size_t(std::clamp(int(std::lround(t / w.dt)), 0, w.n))] = 1; };
    for (const ClipEvent& e : clip.events) force_time(e.t);
    for (const Anim3DContact& c : contacts) {
        force_time(c.from);
        force_time(c.to);
    }
    for (const Dense& d : w.D) {
        const float budget = d.ch == Anim3DChannel::Rotation ? opt.errorBudget : opt.translationBudget;
        std::vector<int> kept = reduce_keys(d, clip.quat, budget, force, w.n);
        Anim3DTrack tr;
        tr.bone = d.bone;
        tr.channel = d.ch;
        // A track that never leaves its first value within the budget is one key.
        bool flat = true;
        for (int i = 1; i <= w.n && flat; ++i)
            flat = value_error(d.v[0], d.v[std::size_t(i)], d.ch, clip.quat) <= budget;
        if (flat) kept = {0};
        for (int i : kept) {
            ClipKey k;
            k.t = w.time(i);
            k.interp = ClipInterp::Linear;
            k.value = d.v[std::size_t(i)];
            tr.keys.push_back(k);
        }
        CleanTrackReport tre;
        tre.bone = d.bone;
        tre.channel = channel_text(d.ch);
        tre.keysBefore = d.keysBefore;
        tre.keysAfter = int(tr.keys.size());
        for (int i = 0; i <= w.n; ++i)
            tre.maxError =
                std::max(tre.maxError, value_error(d.src[std::size_t(i)], sample_anim3d_track(tr, clip.quat, w.time(i)),
                                                   d.ch, clip.quat));
        if (d.ch == Anim3DChannel::Rotation) rep.maxRotationError = std::max(rep.maxRotationError, tre.maxError);
        rep.keysAfter += tre.keysAfter;
        rep.tracks.push_back(tre);
        out.tracks.push_back(std::move(tr));
    }
    for (const Anim3DTrack& tr : clip.tracks)
        if (tr.channel == Anim3DChannel::Weights) out.tracks.push_back(tr);
    for (CleanTrackReport& t : rep.tracks) {
        t.maxError = std::round(t.maxError * 1000.0f) / 1000.0f;
    }
    rep.maxRotationError = std::round(rep.maxRotationError * 1000.0f) / 1000.0f;
    {
        const CleanTrackReport* worst = nullptr;
        for (const CleanTrackReport& t : rep.tracks)
            if (t.channel == "rotation" && (!worst || t.maxError > worst->maxError)) worst = &t;
        if (worst && worst->maxError > opt.errorBudget + 1e-3f)
            rep.notes.push_back(std::format("the rotation that changed most from the source is {} ({:.1f} degrees)",
                                            worst->bone, worst->maxError));
    }

    if (!out.contacts.empty()) {
        const FootSkateReport sa = skate_impl(out, rig, out.groundSpeed > 0.0f ? out.groundSpeed : ground);
        rep.footSkateAfter = std::round(mean_slide(sa) * 10000.0f) / 10000.0f;
        rep.worstSlideAfter = std::round(sa.worstSlide * 10000.0f) / 10000.0f;
    }
    rep.footSkateBefore = std::round(rep.footSkateBefore * 10000.0f) / 10000.0f;
    rep.worstSlideBefore = std::round(rep.worstSlideBefore * 10000.0f) / 10000.0f;
    rep.groundSpeed = std::round(out.groundSpeed * 10000.0f) / 10000.0f;
    for (const Foot& f : feet) {
        int count = 0;
        for (const Anim3DContact& c : out.contacts) count += c.bone == f.name ? 1 : 0;
        if (count > 0) rep.feet.push_back({f.name, count});
    }
    rep.notes.push_back(std::format("kept {} of {} keys within {} degrees and {} units", rep.keysAfter, rep.keysBefore,
                                    opt.errorBudget, opt.translationBudget));
    return res;
}

}  // namespace fa
