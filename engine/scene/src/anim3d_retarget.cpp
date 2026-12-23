#include "fa/scene/anim3d_retarget.h"

#include <algorithm>
#include <cmath>
#include <compare>
#include <cstdint>
#include <format>
#include <map>
#include <optional>
#include <set>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/det_math.h"
#include "fa/core/strings.h"
#include "fa/scene/ik3d.h"

namespace fa {

namespace {

Quat key_rotation(const Anim3DClip& clip, const std::array<float, 4>& v) {
    return clip.quat ? normalize(Quat{v[0], v[1], v[2], v[3]}) : Quat::from_euler_deg({v[0], v[1], v[2]});
}

float leg_length(const Rig3D& rig, bool& found) {
    found = false;
    for (const char* side : {"l", "r"}) {
        const int a = rig.find_role("thigh", 0, side), b = rig.find_role("shin", 0, side),
                  c = rig.find_role("foot", 0, side);
        if (a >= 0 && b >= 0 && c >= 0) {
            found = true;
            return length(rig.rest_head(b) - rig.rest_head(a)) + length(rig.rest_head(c) - rig.rest_head(b));
        }
    }
    // A quadruped's fore leg, or a rig with no legs at all: the height of the root.
    for (const char* side : {"l", "r"}) {
        const int a = rig.find_role("arm_upper", 0, side), b = rig.find_role("arm_lower", 0, side),
                  c = rig.find_role("hand", 0, side);
        if (a >= 0 && b >= 0 && c >= 0 && rig.templateName == "quadruped") {
            found = true;
            return length(rig.rest_head(b) - rig.rest_head(a)) + length(rig.rest_head(c) - rig.rest_head(b));
        }
    }
    const int root = rig.find_role("root", 0, "");
    return root >= 0 ? std::max(rig.rest_head(root).y, 0.0f) : 0.0f;
}

// The bones a track may be shared between, in order: the bones of a role and side (a spine, a tail), and for a chain of
// swinging bones only the strand the bone is on (every strand of every chain has the role "chain").
struct ChainKey {
    std::string role, side, chain;
    int strand = 0;
    auto operator<=>(const ChainKey&) const = default;
};
ChainKey chain_key(const SkelNode& n) {
    if (n.role != "chain") return {n.role, n.side, {}, 0};
    return {n.role, n.side, n.chain, n.chainIndex};
}
std::vector<int> bones_of(const Rig3D& rig, const ChainKey& key) {
    std::vector<int> out = rig.chain(key.role, key.side);
    std::erase_if(out, [&](int n) { return chain_key(rig.node(n)) != key; });
    return out;
}

// The bone of `to` that plays the part of `n`: the one with its role, index and side. Bones without a role (fingers, twist
// bones) and bones of a chain go to the one of the same name first, and without a role to no other.
int counterpart(const Rig3D& to, const SkelNode& n) {
    if (!n.role.empty() && n.role != "chain") return to.find_role(n.role, n.roleIndex, n.side);
    const ChainKey key = chain_key(n);
    if (const int same = to.find(n.name); same >= 0 && chain_key(to.node(same)) == key) return same;
    for (const int b : bones_of(to, key))
        if (to.node(b).roleIndex == n.roleIndex) return b;
    return -1;
}

std::string role_label(const SkelNode& n) { return n.role + (n.side.empty() ? "" : "_" + n.side); }

// ------------------------------------------------------------------------------------------------------ rest matching --
constexpr float kSameRestDeg = 1.0f;  // a rest direction difference under this counts as none
// Keys the resampling of Euler tracks may write in one retarget: far above any real clip (an hour of 40 bones at 30 fps
// is about four million), so only a broken `duration` or key time reaches it.
constexpr double kMaxResampledKeys = 5'000'000.0;
constexpr double kMaxResampledStep = 1e15;  // a key time in steps of 1/fps that still fits a 64-bit count

bool is_identity(Quat q) { return q.x == 0.0f && q.y == 0.0f && q.z == 0.0f && q.w == 1.0f; }
bool same_rotation(Quat a, Quat b) { return a.x == b.x && a.y == b.y && a.z == b.z && a.w == b.w; }

// The rest direction of the limb part `role` on `side`: from its (first) head to the head of the next bone of the limb,
// else along its own stored axis. (0,0,0) when the rig has no such bone.
Vec3 limb_direction(const Rig3D& rig, std::string_view role, std::string_view next, std::string_view side) {
    const std::vector<int> bones = rig.chain(role, side);
    if (bones.empty()) return {};
    const std::vector<int> after = rig.chain(next, side);
    if (!after.empty()) return rig.rest_head(after.front()) - rig.rest_head(bones.front());
    const std::size_t last = std::size_t(bones.back());
    return rig.rest_head(bones.back()) + rig.axis[last] * rig.length[last] - rig.rest_head(bones.front());
}

// C of every node of the target skeleton (see the header).
struct RestMatch {
    std::vector<Quat> turn;  // per target node; empty = no compensation at all
    std::vector<RetargetCompensation> compensated;

    bool any() const { return !turn.empty(); }
    Quat of(int node) const { return turn.empty() || node < 0 ? Quat{} : turn[std::size_t(node)]; }
};

RestMatch match_rest(const Rig3D& from, const Rig3D& to) {
    RestMatch m;
    if (from.templateName != "humanoid" || to.templateName != "humanoid") return m;
    const SkeletonAsset& sk = *to.skeleton;
    std::vector<std::optional<Quat>> own(sk.nodes.size());
    for (const int n : to.bones) {
        const std::string& role = sk.nodes[std::size_t(n)].role;
        for (const char* fixed : {"root", "spine", "neck", "head", "clavicle", "foot"})
            if (role == fixed) own[std::size_t(n)] = Quat{};
    }
    struct Part {
        const char *role, *next;
    };
    for (const Part part :
         {Part{"arm_upper", "arm_lower"}, Part{"arm_lower", "hand"}, Part{"thigh", "shin"}, Part{"shin", "foot"}}) {
        for (const char* side : {"l", "r"}) {
            const Vec3 target = limb_direction(to, part.role, part.next, side);
            const Vec3 source = limb_direction(from, part.role, part.next, side);
            if (length(target) < 1e-5f || length(source) < 1e-5f) continue;  // not there: inherits
            Quat q = rotation_between(target, source);
            const float degrees_apart = rotation_angle_deg(q);
            const bool differs = degrees_apart >= kSameRestDeg;
            if (!differs) q = Quat{};
            for (const int n : to.chain(part.role, side)) {
                own[std::size_t(n)] = q;
                if (differs) m.compensated.push_back({sk.nodes[std::size_t(n)].name, degrees_apart});
            }
        }
    }
    if (m.compensated.empty()) return m;
    m.turn.assign(sk.nodes.size(), Quat{});
    for (std::size_t i = 0; i < sk.nodes.size(); ++i) {
        // The nearest of the node and its ancestors that has a rotation of its own (the steps are bounded: a broken
        // skeleton with a parent loop must not hang).
        int n = int(i);
        for (std::size_t step = 0; n >= 0 && step < sk.nodes.size(); ++step) {
            if (own[std::size_t(n)]) {
                m.turn[i] = *own[std::size_t(n)];
                break;
            }
            n = sk.nodes[std::size_t(n)].parent;
        }
    }
    return m;
}

// `e` written the way that is closest to `prev`: whole turns per component, the other Euler triple of the same rotation
// (yaw + 180, 180 - pitch, roll + 180), and at gimbal lock the roll of the key before.
Vec3 euler_near(Vec3 e, Vec3 prev) {
    if (std::fabs(e.x) > 89.0f && e.z == 0.0f) e = {e.x, e.x > 0.0f ? e.y + prev.z : e.y - prev.z, prev.z};
    auto wrap = [](float v, float p) {
        while (v - p > 180.0f) v -= 360.0f;
        while (v - p < -180.0f) v += 360.0f;
        return v;
    };
    const Vec3 a{wrap(e.x, prev.x), wrap(e.y, prev.y), wrap(e.z, prev.z)};
    const Vec3 b{wrap(180.0f - e.x, prev.x), wrap(e.y + 180.0f, prev.y), wrap(e.z + 180.0f, prev.z)};
    return length_sq(b - prev) < length_sq(a - prev) ? b : a;
}

// left^-1 * q * right on every key of an Euler rotation track. A product of an Euler curve is no Euler curve: the track
// is resampled at `fps` plus its key times; a step segment stays one. False when the keys would pass the budget.
bool resample_euler(Anim3DTrack& track, Quat left, Quat right, float fps, double& budget) {
    const std::vector<ClipKey> source = track.keys;
    if (source.empty()) return true;
    if (!(double(source.back().t) * double(fps) < kMaxResampledStep)) return false;
    double need = double(source.size());
    for (std::size_t i = 0; i + 1 < source.size(); ++i)
        if (source[i].interp != ClipInterp::Step)
            need += std::max(0.0, double(source[i + 1].t) - double(source[i].t)) * double(fps);
    if (!(need <= budget)) return false;
    budget -= need;
    const Anim3DTrack original = track;
    track.keys.clear();
    Vec3 prev;
    auto emit = [&](float t, ClipInterp interp) {
        const std::array<float, 4> v = sample_anim3d_track(original, false, t);
        Vec3 e = (left.conjugate() * Quat::from_euler_deg({v[0], v[1], v[2]}) * right).to_euler_deg();
        if (!track.keys.empty()) e = euler_near(e, prev);
        prev = e;
        ClipKey k;
        k.t = t;
        k.interp = interp;
        k.value = {e.x, e.y, e.z, 0.0f};
        track.keys.push_back(k);
    };
    for (std::size_t i = 0; i < source.size(); ++i) {
        const ClipKey& a = source[i];
        const bool step = a.interp == ClipInterp::Step;
        emit(a.t, step ? ClipInterp::Step : ClipInterp::Linear);
        if (step || i + 1 == source.size()) continue;
        const float end = source[i + 1].t;
        for (std::int64_t k = std::int64_t(std::floor(double(a.t) * double(fps))) + 1;; ++k) {
            const float t = float(double(k) / double(fps));
            if (t >= end - 1e-4f) break;
            if (t > track.keys.back().t + 1e-4f) emit(t, ClipInterp::Linear);
        }
    }
    return true;
}

// Turns the keys of a copied track of target node `node`. False when the resampling would pass the budget.
bool compensate_track(Anim3DTrack& t, const Anim3DClip& clip, const SkeletonAsset& sk, const RestMatch& match, int node,
                      float fps, double& budget) {
    const Quat parent = match.of(sk.nodes[std::size_t(node)].parent);
    if (t.channel == Anim3DChannel::Translation) {
        if (is_identity(parent)) return true;
        auto turn = [&](std::array<float, 4>& v) {
            const Vec3 r = parent.conjugate().rotate({v[0], v[1], v[2]});
            v = {r.x, r.y, r.z, v[3]};
        };
        for (ClipKey& key : t.keys) {
            turn(key.value);
            turn(key.inTan);
            turn(key.outTan);
        }
        return true;
    }
    if (t.channel != Anim3DChannel::Rotation) return true;
    const Quat right = match.of(node);
    const Quat left = clip.is_additive() ? right : parent;
    if (is_identity(left) && is_identity(right)) return true;
    if (!clip.quat) return resample_euler(t, left, right, fps, budget);
    // Constant factors: linear in the key, so the tangents take them too.
    auto turn = [&](std::array<float, 4>& v) {
        const Quat q = left.conjugate() * Quat{v[0], v[1], v[2], v[3]} * right;
        v = {q.x, q.y, q.z, q.w};
    };
    for (ClipKey& key : t.keys) {
        turn(key.value);
        turn(key.inTan);
        turn(key.outTan);
    }
    return true;
}

Error too_long_to_resample() {
    return Error{"cannot retarget: matching the rest poses would resample the clip into more than 5000000 keys",
                 "Check the clip's `duration` and key times, pass a smaller `fps`, or `matchRest`: false to copy the "
                 "rotations as they are."};
}

}  // namespace

Result<RetargetResult> retarget_anim3d(const Anim3DClip& clip, const Rig3D& from, const Rig3D& to,
                                       const RetargetOptions& opt) {
    if (std::string why = rig_generator_problem(from); !why.empty())
        return make_error("cannot retarget: the source rig is not a rig.bake skeleton: " + why,
                          "Bake both models with rig.create (docs/RIGGING.md): retargeting matches bones by role.");
    if (std::string why = rig_generator_problem(to); !why.empty())
        return make_error("cannot retarget: the target rig is not a rig.bake skeleton: " + why,
                          "Bake both models with rig.create (docs/RIGGING.md): retargeting matches bones by role.");
    const SkeletonAsset& fsk = *from.skeleton;
    const SkeletonAsset& tsk = *to.skeleton;
    RetargetResult res;
    Anim3DClip& out = res.clip;
    out.duration = clip.duration;
    out.loop = clip.loop;
    out.quat = clip.quat;
    out.doc = clip.doc;
    out.templateName = to.templateName;
    out.rig = tsk.path;
    out.events = clip.events;
    out.generated = clip.generated;
    out.additive = clip.additive;
    if (clip.is_additive() && clip.additive["reference"] != "rest") {
        // The reference named is a pose of the source rig.
        out.additive = Json::object({{"reference", "rest"}});
        res.notes.push_back(
            "the additive clip now names the rest pose as its reference: the one it was made from is a pose of the "
            "source rig");
    }
    // A limb's marker (footL, handR) goes when the target has no such limb; any other marker stays.
    std::set<std::string> lostLimbs;
    for (const AnimMarker& m : clip.markers) {
        const std::size_t n = m.name.size();
        const char last = n > 1 ? m.name.back() : '\0';
        if (last == 'L' || last == 'R') {
            const std::string role = m.name.substr(0, n - 1);
            const std::string_view side = last == 'L' ? "l" : "r";
            if (from.find_role(role, 0, side) >= 0 && to.find_role(role, 0, side) < 0) {
                lostLimbs.insert(m.name);
                continue;
            }
        }
        out.markers.push_back(m);
    }
    for (const std::string& name : lostLimbs)
        res.notes.push_back(std::format("dropped the '{}' markers: the target rig has no such limb", name));

    // The scale.
    bool fromLegs = false, toLegs = false;
    const float fl = leg_length(from, fromLegs), tl = leg_length(to, toLegs);
    float scale = opt.scale;
    if (scale <= 0.0f) {
        if (fl > 1e-4f && tl > 1e-4f)
            scale = tl / fl;
        else
            scale = 1.0f;
        if (!fromLegs || !toLegs)
            res.notes.push_back(fl > 1e-4f && tl > 1e-4f
                                    ? "a rig has no legs: the height of the root scaled the motion"
                                    : "the rigs have no legs or root height to scale by: scale 1 (pass `scale`)");
    }
    res.scale = scale;
    const RestMatch match = opt.matchRest ? match_rest(from, to) : RestMatch{};
    res.compensated = match.compensated;
    const float fps = std::max(opt.fps, 1.0f);
    double budget = kMaxResampledKeys;
    out.groundSpeed = clip.groundSpeed * scale;
    out.groundHeading = clip.groundHeading;

    auto dst_of = [&](int srcNode) -> int { return counterpart(to, fsk.nodes[std::size_t(srcNode)]); };

    // Group the tracks by source bone.
    std::set<std::string> droppedSet, resampledSet;
    std::map<ChainKey, std::vector<std::size_t>> chainsToResample;  // -> track indices
    for (std::size_t i = 0; i < clip.tracks.size(); ++i) {
        const Anim3DTrack& tr = clip.tracks[i];
        if (tr.channel ==
            Anim3DChannel::Weights) {  // morph weights belong to the model's mesh node, not a bone: kept as they are
            out.tracks.push_back(tr);
            continue;
        }
        const int sn = from.find(tr.bone);
        if (sn < 0) {
            droppedSet.insert(tr.bone);
            continue;
        }
        const SkelNode& sNode = fsk.nodes[std::size_t(sn)];
        const int dn = dst_of(sn);
        const ChainKey key = chain_key(sNode);
        const auto srcChain = bones_of(from, key), dstChain = bones_of(to, key);
        if (dn >= 0 && srcChain.size() == dstChain.size()) {
            Anim3DTrack t = tr;
            t.bone = tsk.nodes[std::size_t(dn)].name;
            if (tr.channel == Anim3DChannel::Translation) {
                float k = scale;
                if (sNode.role != "root" && from.length[std::size_t(sn)] > 1e-5f && to.length[std::size_t(dn)] > 1e-5f)
                    k = to.length[std::size_t(dn)] / from.length[std::size_t(sn)];
                for (ClipKey& ck : t.keys)
                    for (int c = 0; c < 3; ++c) ck.value[std::size_t(c)] *= k;
                for (ClipKey& ck : t.keys)
                    for (int c = 0; c < 3; ++c) {
                        ck.inTan[std::size_t(c)] *= k;
                        ck.outTan[std::size_t(c)] *= k;
                    }
            }
            if (match.any() && !compensate_track(t, clip, tsk, match, dn, fps, budget)) return too_long_to_resample();
            out.tracks.push_back(std::move(t));
            ++res.mapped;
        } else if (!dstChain.empty() && tr.channel == Anim3DChannel::Rotation) {
            chainsToResample[key].push_back(i);
            resampledSet.insert(role_label(sNode));
        } else {
            droppedSet.insert(tr.bone);
        }
    }
    // Chains with another bone count: the total bend, shared evenly.
    for (const auto& [key, indices] : chainsToResample) {
        const auto srcChain = bones_of(from, key), dstChain = bones_of(to, key);
        std::vector<const Anim3DTrack*> byBone(srcChain.size(), nullptr);
        std::set<float> times;
        for (std::size_t i : indices) {
            const Anim3DTrack& tr = clip.tracks[i];
            const int sn = from.find(tr.bone);
            for (std::size_t b = 0; b < srcChain.size(); ++b)
                if (srcChain[b] == sn) byBone[b] = &tr;
            for (const ClipKey& k : tr.keys) times.insert(k.t);
        }
        // Each bone's C^-1: the parent's, or its own for an additive difference. The bend of the whole chain stays the
        // source's, and the first bone takes the whole turn of the rest pose.
        std::vector<std::pair<Quat, Quat>> turns;  // (left, right) per target bone: left^-1 * part * right
        bool turned = false;
        for (const int n : dstChain) {
            const Quat right = match.of(n);
            const Quat left = clip.is_additive() ? right : match.of(tsk.nodes[std::size_t(n)].parent);
            turned = turned || !is_identity(left) || !is_identity(right);
            turns.emplace_back(left, right);
        }
        // Linear Euler keys between two turned ones drift: sample as the copied tracks are sampled.
        if (turned && !clip.quat && !times.empty()) {
            const float begin = *times.begin(), end = *times.rbegin();
            const double need = (double(end) - double(begin)) * double(fps) * double(dstChain.size());
            if (!(need <= budget) || !(double(end) * double(fps) < kMaxResampledStep)) return too_long_to_resample();
            budget -= need;
            for (std::int64_t k = std::int64_t(std::floor(double(begin) * double(fps))) + 1;; ++k) {
                const float t = float(double(k) / double(fps));
                if (t >= end - 1e-4f) break;
                const auto next = times.lower_bound(t - 1e-4f);
                if (next == times.end() || *next > t + 1e-4f) times.insert(t);
            }
        }
        std::vector<Anim3DTrack> made(dstChain.size());
        for (std::size_t j = 0; j < dstChain.size(); ++j) {
            made[j].bone = tsk.nodes[std::size_t(dstChain[j])].name;
            made[j].channel = Anim3DChannel::Rotation;
        }
        std::vector<Vec3> prev(dstChain.size());
        bool first = true;
        for (float t : times) {
            Quat total;
            for (const Anim3DTrack* tr : byBone)
                if (tr) total = total * key_rotation(clip, sample_anim3d_track(*tr, clip.quat, t));
            if (total.w < 0) total = {-total.x, -total.y, -total.z, -total.w};
            const Quat part = slerp(Quat{}, total, 1.0f / float(dstChain.size()));
            for (std::size_t j = 0; j < dstChain.size(); ++j) {
                ClipKey k;
                k.t = t;
                const auto& [left, right] = turns[j];
                const Quat own = is_identity(left) && is_identity(right) ? part : left.conjugate() * part * right;
                if (clip.quat) {
                    k.value = {own.x, own.y, own.z, own.w};
                } else {
                    Vec3 e = own.to_euler_deg();
                    if (!first && turned) {
                        e = euler_near(e, prev[j]);
                    } else if (!first) {
                        auto wrap = [](float v, float p) {
                            while (v - p > 180.0f) v -= 360.0f;
                            while (v - p < -180.0f) v += 360.0f;
                            return v;
                        };
                        e = {wrap(e.x, prev[j].x), wrap(e.y, prev[j].y), wrap(e.z, prev[j].z)};
                    }
                    prev[j] = e;
                    k.value = {e.x, e.y, e.z, 0.0f};
                }
                made[j].keys.push_back(k);
            }
            first = false;
        }
        for (Anim3DTrack& t : made) out.tracks.push_back(std::move(t));
        ++res.mapped;
        res.resampled.push_back((key.chain.empty() ? key.role : key.chain) + (key.side.empty() ? "" : "_" + key.side) +
                                std::format(" ({} bones -> {})", srcChain.size(), dstChain.size()));
    }
    res.dropped.assign(droppedSet.begin(), droppedSet.end());
    // A bone the clip does not turn rests at the source's rest, which is a turn in a target that rests otherwise. (An
    // additive clip's missing bone is a difference of nothing: it needs none.)
    if (match.any() && !clip.is_additive()) {
        std::set<std::string> turnedBones;
        for (const Anim3DTrack& t : out.tracks)
            if (t.channel == Anim3DChannel::Rotation) turnedBones.insert(t.bone);
        for (const int n : to.bones) {
            const SkelNode& node = tsk.nodes[std::size_t(n)];
            const Quat parent = match.of(node.parent), own = match.of(n);
            if (turnedBones.count(node.name) || same_rotation(parent, own)) continue;
            Quat q = normalize(parent.conjugate() * own);
            if (q.w < 0.0f) q = {-q.x, -q.y, -q.z, -q.w};
            ClipKey k;
            if (clip.quat) {
                k.value = {q.x, q.y, q.z, q.w};
            } else {
                const Vec3 e = q.to_euler_deg();
                k.value = {e.x, e.y, e.z, 0.0f};
            }
            Anim3DTrack t;
            t.bone = node.name;
            t.channel = Anim3DChannel::Rotation;
            t.keys.push_back(k);
            out.tracks.push_back(std::move(t));
        }
    }
    if (match.any()) {
        std::string list;
        for (const RetargetCompensation& c : match.compensated)
            list += std::format("{}{} {:.0f} deg", list.empty() ? "" : ", ", c.bone, c.degrees);
        res.notes.push_back("the rigs rest in different poses, so these bones were turned to point as the source's: " +
                            list + " (`matchRest`: false copies the rotations as they are)");
    }
    // Contacts follow their bones.
    for (const Anim3DContact& c : clip.contacts) {
        const int sn = from.find(c.bone);
        const int dn = sn >= 0 ? dst_of(sn) : -1;
        if (dn < 0) {
            res.notes.push_back(std::format("contact of '{}' dropped: the target has no such bone", c.bone));
            continue;
        }
        Anim3DContact m = c;
        m.bone = tsk.nodes[std::size_t(dn)].name;
        out.contacts.push_back(m);
    }

    // Planted feet: solve the legs with a contact again.
    if (opt.plantFeet && !out.contacts.empty() && !clip.is_additive()) {  // differences stand nowhere
        struct Leg {
            int sc, sb, sa, dc, db, da;
            std::string name;
        };
        std::vector<Leg> legs;
        for (const Anim3DContact& c : clip.contacts) {
            const int sc = from.find(c.bone);
            const int dc = sc >= 0 ? dst_of(sc) : -1;
            if (sc < 0 || dc < 0) continue;
            const int sb = fsk.nodes[std::size_t(sc)].parent, db = tsk.nodes[std::size_t(dc)].parent;
            const int sa = sb >= 0 ? fsk.nodes[std::size_t(sb)].parent : -1,
                      da = db >= 0 ? tsk.nodes[std::size_t(db)].parent : -1;
            if (sb < 0 || db < 0 || sa < 0 || da < 0) {
                res.notes.push_back(
                    std::format("the feet of '{}' were not re-planted: it is not the end of a two-bone limb", c.bone));
                continue;
            }
            // The limb joins on the same roles on both sides.
            if (fsk.nodes[std::size_t(sb)].role != tsk.nodes[std::size_t(db)].role ||
                fsk.nodes[std::size_t(sa)].role != tsk.nodes[std::size_t(da)].role) {
                res.notes.push_back(std::format(
                    "the feet of '{}' were not re-planted: the limb has other bones in the target", c.bone));
                continue;
            }
            legs.push_back({sc, sb, sa, dc, db, da, tsk.nodes[std::size_t(dc)].name});
        }
        if (!legs.empty()) {
            const Anim3DBinding fb = bind_anim3d(clip, fsk);
            const Anim3DBinding tb = bind_anim3d(out, tsk);
            const int n = std::max(2, int(std::ceil(out.duration * opt.fps - 1e-4f)));
            std::vector<std::vector<Anim3DTrack>> made(legs.size() * 3);
            std::vector<Vec3> prevEuler(legs.size() * 3);
            std::vector<Quat> prevQuat(legs.size() * 3);
            float worst = 0.0f;
            for (int i = 0; i <= n; ++i) {
                const float t = i == n ? out.duration : out.duration * float(i) / float(n);
                Pose sp = from.rest;
                sample_anim3d(clip, fb, fsk, t, sp);
                const PoseFrame sf = pose_frame(fsk, sp);
                Pose tp = to.rest;
                sample_anim3d(out, tb, tsk, t, tp);
                PoseFrame tf = pose_frame(tsk, tp);
                for (std::size_t li = 0; li < legs.size(); ++li) {
                    const Leg& l = legs[li];
                    const Vec3 target = to.rest_head(l.dc) + (sf.pos[std::size_t(l.sc)] - from.rest_head(l.sc)) * scale;
                    const Vec3 pole = tf.pos[std::size_t(l.db)];
                    Quat end = sf.rot[std::size_t(l.sc)];
                    if (!is_identity(match.of(l.dc))) end = end * match.of(l.dc);
                    auto r = solve_two_bone(tsk, tp, l.da, l.db, l.dc, target, pole, 1.0f, end);
                    if (r) worst = std::max(worst, r->error);
                    refresh_frame(tsk, tp, tf);
                }
                for (std::size_t li = 0; li < legs.size(); ++li) {
                    const int nodes[3] = {legs[li].da, legs[li].db, legs[li].dc};
                    for (int k = 0; k < 3; ++k) {
                        const std::size_t slot = li * 3 + std::size_t(k);
                        if (made[slot].empty()) {
                            made[slot].resize(1);
                            made[slot][0].bone = tsk.nodes[std::size_t(nodes[k])].name;
                            made[slot][0].channel = Anim3DChannel::Rotation;
                        }
                        Quat q = normalize(to.rest.rotation[std::size_t(nodes[k])].conjugate() *
                                           tp.rotation[std::size_t(nodes[k])]);
                        ClipKey key;
                        key.t = t;
                        if (clip.quat) {
                            if (i > 0 && dot(Vec4{q.x, q.y, q.z, q.w}, Vec4{prevQuat[slot].x, prevQuat[slot].y,
                                                                            prevQuat[slot].z, prevQuat[slot].w}) < 0)
                                q = {-q.x, -q.y, -q.z, -q.w};
                            prevQuat[slot] = q;
                            key.value = {q.x, q.y, q.z, q.w};
                        } else {
                            Vec3 e = q.to_euler_deg();
                            if (i > 0) {
                                auto wrap = [](float v, float p) {
                                    while (v - p > 180.0f) v -= 360.0f;
                                    while (v - p < -180.0f) v += 360.0f;
                                    return v;
                                };
                                e = {wrap(e.x, prevEuler[slot].x), wrap(e.y, prevEuler[slot].y),
                                     wrap(e.z, prevEuler[slot].z)};
                            }
                            prevEuler[slot] = e;
                            key.value = {e.x, e.y, e.z, 0.0f};
                        }
                        made[slot][0].keys.push_back(key);
                    }
                }
            }
            // The new tracks replace the rotation tracks of those bones.
            std::set<std::string> replaced;
            for (auto& m : made) replaced.insert(m[0].bone);
            out.tracks.erase(std::remove_if(out.tracks.begin(), out.tracks.end(),
                                            [&](const Anim3DTrack& t) {
                                                return t.channel == Anim3DChannel::Rotation && replaced.count(t.bone);
                                            }),
                             out.tracks.end());
            for (auto& m : made) out.tracks.push_back(std::move(m[0]));
            for (const Leg& l : legs) res.planted.push_back(l.name);
            if (worst > 0.01f * std::max(tl, 1e-3f))
                res.notes.push_back(std::format("a leg could not reach the foot's path (off by {:.3f}): the target's "
                                                "legs are shorter than the scaled path needs; "
                                                "pass a smaller `scale`",
                                                worst));
        }
    }
    out.doc = out.doc.empty() ? std::string("retargeted") : out.doc;
    return res;
}

}  // namespace fa
