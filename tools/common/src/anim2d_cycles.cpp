// anim2d.generate, the cycle kinds: idle, breath, blink, walk and run (docs/animation/ANIMATION_2D.md, "Commands for clips").
// Every key is an ABSOLUTE value: the bone's rest value (Rig2DBoneInfo) plus the offset of the cycle, so the clip plays on the rig
// it was made from. Offsets are scaled by the rig's proportions (bone lengths, the figure's height), the rotations are clamped to
// the bone's limits, and every cycle is sampled at whole steps of its duration so the last key is exactly the first (a loop closes).
#include <algorithm>
#include <cmath>
#include <format>

#include "anim2d_internal.h"
#include "fa/core/det_math.h"
#include "fa/core/strings.h"

namespace fa::assets_detail {

namespace {

constexpr double kPi = 3.14159265358979323846;
double sn(double x) { return det::sin(x); }
double cs(double x) { return det::cos(x); }
double deg_of(double radians) { return radians * 180.0 / kPi; }
double rad_of(double degrees) { return degrees * kPi / 180.0; }
double round4(double v) {
    const double r = std::round(v * 1e4) / 1e4;
    return r == 0.0 ? 0.0 : r;
}

struct Range {
    double lo = -180, hi = 180;
};

// Samples a cycle: the keys sit at whole steps `idx` / n of the duration; the last key repeats the first one's sample (idx 0).
class Sampler {
public:
    Sampler(const Anim2DRequest& q, int n) : q_(q), rig_(q.rig), n_(n) {}

    const Rig2DBoneInfo* bone(const std::string& name) const {
        const int i = rig_.find_bone(name);
        return i < 0 ? nullptr : &rig_.bones[std::size_t(i)];
    }
    int n() const { return n_; }

    // The offsets the bone's rotation may take from its rest (the Bone2D limits are absolute values of rotation.z; a rest
    // outside them, like a root bone that stands at 90 degrees under +-45 limits, reads them as offsets).
    Range delta_range(const Rig2DBoneInfo& b) const {
        double lo = -180, hi = 180;
        if (b.hasLimits) {
            lo = b.minAngle;
            hi = b.maxAngle;
        } else if (const Rig2DBoneDef* def = q_.tmpl.find(b.name)) {
            lo = def->minAngle;
            hi = def->maxAngle;
        }
        if (b.rotation >= lo - 1e-6 && b.rotation <= hi + 1e-6) return {lo - b.rotation, hi - b.rotation};
        return {lo, hi};
    }
    // +1 when the bone folds counter-clockwise (an elbow: limits 0..150), -1 when clockwise (a knee: -150..0).
    int bend_dir(const Rig2DBoneInfo& b, int fallback) const {
        const Range r = delta_range(b);
        if (r.hi <= 1e-6) return -1;
        if (r.lo >= -1e-6) return 1;
        return fallback;
    }

    // rotation.z track of `name` (nothing when the rig has no such bone): rest + f(idx), clamped to the limits.
    template <class F>
    bool rot(const std::string& name, F f) {
        const Rig2DBoneInfo* b = bone(name);
        if (!b) return false;
        Range r = delta_range(*b);
        if (r.lo > r.hi) std::swap(r.lo, r.hi);  // a rig with minAngle above maxAngle: std::clamp needs lo <= hi
        Anim2DTrack t = track(b->path, "Transform", "rotation.z");
        for (int i = 0; i <= n_; ++i)
            t.keys.push_back({time(i), Json(b->rotation + std::clamp(f(i % n_), r.lo, r.hi)), ""});
        tracks.push_back(std::move(t));
        return true;
    }
    // A position channel of the bone: rest + f(idx).
    template <class F>
    bool pos(const std::string& name, char axis, F f) {
        const Rig2DBoneInfo* b = bone(name);
        if (!b) return false;
        Anim2DTrack t = track(b->path, "Transform", axis == 'x' ? "position.x" : "position.y");
        const double rest = axis == 'x' ? b->x : b->y;
        for (int i = 0; i <= n_; ++i) t.keys.push_back({time(i), Json(rest + f(i % n_)), ""});
        tracks.push_back(std::move(t));
        return true;
    }
    // A position channel of an IK2D target: rest + f(idx).
    template <class F>
    void target(const Rig2DIkChain& ik, char axis, F f) {
        Anim2DTrack t = track(ik.targetPath, "Transform", axis == 'x' ? "position.x" : "position.y");
        const double rest = axis == 'x' ? ik.targetX : ik.targetY;
        for (int i = 0; i <= n_; ++i) t.keys.push_back({time(i), Json(rest + f(i % n_)), ""});
        tracks.push_back(std::move(t));
    }

    std::vector<Anim2DTrack> tracks;

private:
    double time(int i) const { return q_.duration * double(i) / double(n_); }
    static Anim2DTrack track(const std::string& path, const char* component, const char* field) {
        Anim2DTrack t;
        t.path = path;
        t.component = component;
        t.field = field;
        return t;
    }
    const Anim2DRequest& q_;
    const Rig2D& rig_;
    int n_;
};

std::string bone_list(const Rig2D& rig) {
    std::string out;
    for (const Rig2DBoneInfo& b : rig.bones) out += (out.empty() ? "" : ", ") + b.name;
    return out;
}

Result<Json> finish(const Anim2DRequest& q, const char* kindId, Sampler& s, Json extraGenerated = Json::object()) {
    Json generated =
        Json::object({{"kind", kindId}, {"params", q.params}, {"rig", q.rig.prefab}, {"template", q.tmpl.id}});
    for (auto it = extraGenerated.begin(); it != extraGenerated.end(); ++it) generated[it.key()] = *it;
    return make_clip2d(q.duration, q.loop, s.tracks, generated);
}

double num(const Anim2DRequest& q, const char* name) { return q.params.value(name, 0.0); }

// ---------------------------------------------------------------------------------------------------------------- idle ==

Result<Json> make_idle(const Anim2DRequest& q) {
    Sampler s(q, 16);
    const double amp = num(q, "amplitude"), headSway = num(q, "headSway");
    const double H = q.rig.height();
    auto breathe = [&](int i) { return (1.0 - cs(2.0 * kPi * i / s.n())) * 0.5; };  // 0 .. 1 .. 0
    auto wave = [&](int i, double lag) { return sn(2.0 * kPi * i / s.n() - lag); };
    int made = 0;
    made += s.pos("hips", 'y', [&](int i) { return amp * 0.006 * H * breathe(i); });
    made += s.pos("hips", 'x', [&](int i) { return amp * 0.004 * H * wave(i, 0.0); });
    made += s.rot("spine", [&](int i) { return amp * 0.5 * breathe(i); });
    made += s.rot("chest", [&](int i) { return amp * 1.2 * breathe(i); });
    made += s.rot("head", [&](int i) { return headSway * 1.5 * wave(i, 0.9) - amp * 0.6 * breathe(i); });
    for (const char* side : {"_l", "_r"}) {
        s.rot(std::string("arm_upper") + side, [&](int i) { return -amp * 0.8 * breathe(i); });
        s.rot(std::string("ear") + side, [&](int i) { return amp * 3.0 * wave(i, 1.4); });
    }
    for (const char* tail : {"tail_1", "tail_2", "tail_3"})
        s.rot(tail, [&](int i) { return amp * 4.0 * wave(i, 1.2 + 0.4 * (tail[5] - '1')); });
    if (made == 0)
        return make_error(
            std::format("anim2d.generate: kind 'idle' found none of hips, spine, chest or head in {}", q.rig.prefab),
            "The rig's bones are named after its template (rig2d.templates {\"template\":\"" + q.tmpl.id +
                "\"}); this rig has: " + bone_list(q.rig) + ".");
    return finish(q, "idle", s);
}

// -------------------------------------------------------------------------------------------------------------- breath ==

Result<Json> make_breath(const Anim2DRequest& q) {
    Sampler s(q, 12);
    const double amount = num(q, "amount");
    auto breathe = [&](int i) { return (1.0 - cs(2.0 * kPi * i / s.n())) * 0.5; };
    int made = 0;
    made += s.rot("chest", [&](int i) { return amount * 1.5 * breathe(i); });
    made += s.rot("spine", [&](int i) { return amount * 0.6 * breathe(i); });
    if (made == 0)
        return make_error(
            std::format("anim2d.generate: kind 'breath' found neither a chest nor a spine bone in {}", q.rig.prefab),
            "Breath moves the chest and the shoulders, so the rig needs bones named `chest` or `spine` "
            "(rig2d.templates lists the names); this rig has: " +
                bone_list(q.rig) + ".");
    // the shoulders rise a little against the chest's tilt so the arms keep hanging
    for (const char* side : {"_l", "_r"})
        s.rot(std::string("arm_upper") + side, [&](int i) { return -amount * 1.0 * breathe(i); });
    s.rot("neck", [&](int i) { return -amount * 0.5 * breathe(i); });
    return finish(q, "breath", s);
}

// --------------------------------------------------------------------------------------------------------------- blink ==

Result<Json> make_blink(const Anim2DRequest& q) {
    const double hold = num(q, "hold"), closed = num(q, "closed");
    const double T = q.duration;
    // open at 0, closed from 40% of the clip for `hold` of it, open again at the end
    const double closeAt = 0.4, openAt = closeAt + hold;
    auto keys = [&](double shut) {
        std::vector<Anim2DKey> k = {{0, Json(1.0), ""}, {T * closeAt, Json(shut), ""}};
        if (hold > 1e-9) k.push_back({T * openAt, Json(shut), ""});
        k.push_back({T, Json(1.0), ""});
        return k;
    };
    std::vector<Anim2DTrack> tracks;
    if (q.rig.puppetEyeOpen) {
        Anim2DTrack t;
        t.component = "Puppet2D";
        t.field = "eyeOpen";
        t.keys = keys(closed);
        tracks.push_back(std::move(t));
    } else {
        for (const Rig2DBoneInfo& b : q.rig.bones) {
            const std::string low = to_lower(b.name);
            if ((low.find("eye") == std::string::npos && low.find("lid") == std::string::npos) ||
                low.find("brow") != std::string::npos)
                continue;
            Anim2DTrack t;
            t.path = b.path;
            t.component = "Transform";
            t.field = "scale.y";
            t.keys = keys(std::max(closed, 0.05));  // a scale of 0 cannot be undone by the next key's interpolation
            tracks.push_back(std::move(t));
        }
        if (tracks.empty())
            return make_error(
                std::format("anim2d.generate: kind 'blink' has nothing to close in {}: the rig has no Puppet2D "
                            "component on its root and no eye or eyelid bone",
                            q.rig.prefab),
                "Add a Puppet2D component to the prefab root (its `eyeOpen` field, 1 = open, is what blink keys, "
                "and a deformation of it closes the eye), or a bone named eye / eyelid (eye_l, eyelid_r...) that "
                "the blink flattens. This rig has: " +
                    bone_list(q.rig) + ".");
    }
    return make_clip2d(T, q.loop, tracks,
                       Json::object({{"kind", "blink"},
                                     {"params", q.params},
                                     {"rig", q.rig.prefab},
                                     {"template", q.tmpl.id},
                                     {"target", q.rig.puppetEyeOpen ? "Puppet2D.eyeOpen" : "eye bones scale.y"}}));
}

// ----------------------------------------------------------------------------------------------------------- walk, run ==

struct Limb {
    const Rig2DBoneInfo* up = nullptr;
    const Rig2DBoneInfo* low = nullptr;
    std::string end;  // the foot or hand bone's name
    const Rig2DIkChain* ik = nullptr;
    char side = 'l';
    bool isArm = false;  // a quadruped's front leg
    int offset = 0;      // the step of the cycle (of n) at which its foot touches down in front
    double length() const { return up->length + low->length; }
};

Result<Json> make_gait(const Anim2DRequest& q, bool run) {
    const char* kindId = run ? "run" : "walk";
    constexpr int n = 20;  // a step is 5% of the cycle: the planted phase of every foot ends exactly on a key
    Sampler s(q, n);
    const bool quad = q.tmpl.id == "quadruped";
    const bool front = q.tmpl.facing == "front";

    std::vector<Limb> limbs;
    for (char side : {'l', 'r'}) {
        const std::string sfx = std::string("_") + side;
        Limb leg;
        leg.up = s.bone("leg_upper" + sfx);
        leg.low = s.bone("leg_lower" + sfx);
        leg.end = "foot" + sfx;
        leg.side = side;
        if (leg.up && leg.low) {
            leg.ik = q.rig.find_ik(leg.low->name);
            limbs.push_back(leg);
        }
        if (quad) {
            Limb arm;
            arm.up = s.bone("arm_upper" + sfx);
            arm.low = s.bone("arm_lower" + sfx);
            arm.end = "hand" + sfx;
            arm.side = side;
            arm.isArm = true;
            if (arm.up && arm.low) {
                arm.ik = q.rig.find_ik(arm.low->name);
                limbs.push_back(arm);
            }
        }
    }
    const Rig2DBoneInfo* hips = s.bone("hips");
    if (limbs.empty() || !hips)
        return make_error(
            std::format("anim2d.generate: kind '{}' needs a hips bone and leg bones (leg_upper_l, leg_lower_l...) "
                        "and {} has {}",
                        kindId, q.rig.prefab, !hips ? "no `hips` bone" : "no leg bones"),
            "A gait is made for the templates humanoid_side, humanoid_front, quadruped and bird, with bones named "
            "as the template does (rig2d.templates {\"template\":\"humanoid_side\"}); this rig has: " +
                bone_list(q.rig) + ".");

    // the cycle: which step each foot touches down at, and for how many steps it stays planted
    const int duty = quad && !run ? 15 : (run ? 8 : 12);
    for (Limb& l : limbs) {
        const bool right = l.side == 'r';
        if (quad && !run)
            l.offset = l.isArm ? (right ? 15 : 5) : (right ? 10 : 0);  // lateral sequence: hind, front, hind, front
        else if (quad)
            l.offset = (right != l.isArm) ? 10 : 0;  // trot: the diagonal pairs move together
        else
            l.offset = right ? 10 : 0;
    }
    double L = 0;
    for (const Limb& l : limbs) L += l.length();
    L /= double(limbs.size());
    const double T = q.duration, dutyFrac = double(duty) / n;

    const double stride = num(q, "stride"), speed = num(q, "speed"), bounce = num(q, "bounce"), lift = num(q, "lift"),
                 lean = num(q, "lean"), armSwing = num(q, "armSwing");
    double S = stride * L;  // the step: how far a planted foot travels back, from touching down to leaving
    if (speed > 0) {
        S = speed * dutyFrac * T;
        if (S < 0.05 * L || S > 1.6 * L)
            return make_error(
                std::format("anim2d.generate /params/speed: {} units per second over {} s makes a step of {} leg "
                            "lengths, but the legs can only take 0.05 to 1.6",
                            speed, T, round4(S / L)),
                std::format("For this rig a {} of {} s moves at about {} to {} units per second: pick a speed in "
                            "that range or change `duration`.",
                            kindId, T, round4(0.05 * L / (dutyFrac * T)), round4(1.6 * L / (dutyFrac * T))));
    }
    const double groundSpeed = S / (dutyFrac * T);

    // one foot at its own step `p` of the cycle: x forward, y up, relative to where it is planted under the hip
    auto foot_x = [&](int p) {
        if (p < duty) return S * 0.5 - S * double(p) / duty;   // planted: the ground slides back
        const double u = double(p - duty) / double(n - duty);  // swing: back to front, eased
        return -S * 0.5 + S * (1.0 - cs(kPi * u)) * 0.5;
    };
    auto foot_y = [&](int p) {
        if (p < duty) return 0.0;
        return lift * L * sn(kPi * double(p - duty) / double(n - duty));
    };
    auto local = [&](int idx, const Limb& l) { return (idx - l.offset + n) % n; };
    auto thigh_deg = [&](int idx, const Limb& l) {
        return deg_of(det::asin(std::clamp(foot_x(local(idx, l)) / L, -1.0, 1.0)));
    };

    // the body: it sinks while the legs are apart (walk) or on the ground (run), by what keeps the legs' reach, and sways in a front view
    const double reachDrop = L - std::sqrt(std::max(L * L - S * S * 0.25, 0.0));
    const double drop = bounce * (front ? (run ? 0.08 : 0.03) * L : reachDrop + (run ? 0.08 : 0.02) * L);
    const double lowest =
        run ? 0.2 : 0.0;  // the cycle position of the lowest point: mid stance (run), both feet apart (walk)
    // never higher than a planted foot allows: at the ends of the stance the foot is S/2 from the hip and needs the leg's reach
    auto planted_need = [&](int i) {
        double need = 0;
        if (front) return need;
        for (const Limb& l : limbs) {
            const int p = local(i, l);
            if (p > duty) continue;
            const double x = foot_x(p), len = l.length();
            need = std::max(need, len - std::sqrt(std::max(len * len - x * x, 0.0)) + 0.002 * len);
        }
        return need;
    };
    s.pos(hips->name, 'y', [&](int i) {
        const double bounced = drop * (1.0 + cs(4.0 * kPi * (double(i) / n - lowest))) * 0.5;
        return -std::max(bounced, planted_need(i));
    });
    const double mid = double(duty) / n * 0.5;
    if (front) {
        s.pos(hips->name, 'x', [&](int i) { return bounce * 0.05 * L * cs(2.0 * kPi * (double(i) / n - mid)); });
        s.rot("chest", [&](int i) { return bounce * 2.5 * cs(2.0 * kPi * (double(i) / n - mid)); });
    } else {
        const double chestTwist = run ? 3.0 : 1.5;
        s.rot("spine", [&](int i) { return -lean * 0.5 + chestTwist * 0.5 * sn(2.0 * kPi * i / n); });
        s.rot("chest", [&](int i) { return -lean * 0.5 + chestTwist * sn(2.0 * kPi * i / n); });
        s.rot("head", [&](int i) { return lean * 0.7 - chestTwist * 0.6 * sn(2.0 * kPi * i / n); });
        if (quad || q.tmpl.id == "bird")
            s.rot("neck", [&](int i) { return 3.0 * sn(4.0 * kPi * i / n + 1.0) * (run ? 1.5 : 1.0); });
        for (const char* tail : {"tail_1", "tail_2", "tail_3"})
            s.rot(tail, [&](int i) { return 6.0 * sn(2.0 * kPi * i / n - 0.6 * double(tail[5] - '0')); });
    }

    for (const Limb& l : limbs) {
        const double lowLen = l.low->length;
        if (l.ik) {
            if (!front) s.target(*l.ik, 'x', [&](int i) { return foot_x(local(i, l)); });
            s.target(*l.ik, 'y', [&](int i) { return foot_y(local(i, l)); });
            continue;
        }
        const int knee = s.bend_dir(*l.low, l.isArm ? 1 : -1);
        auto flex = [&](int i) {  // the knee: bent to lift the swinging foot, and a little under load
            const int p = local(i, l);
            double k = deg_of(det::asin(std::clamp(1.5 * foot_y(p) / std::max(lowLen, 1e-9), 0.0, 1.0)));
            if (p < duty) k += (run ? 14.0 : 6.0) * sn(kPi * double(p) / duty);
            return k;
        };
        if (!front) s.rot(l.up->name, [&](int i) { return thigh_deg(i, l); });
        s.rot(l.low->name, [&](int i) { return knee * flex(i); });
        if (!front) s.rot(l.end, [&](int i) { return -(thigh_deg(i, l) + knee * flex(i)); });  // the foot stays flat
    }

    if (!quad) {
        for (char side : {'l', 'r'}) {
            const Limb* partner = nullptr;
            for (const Limb& l : limbs)
                if (l.side == side) partner = &l;
            const std::string sfx = std::string("_") + side;
            const Rig2DBoneInfo* up = s.bone("arm_upper" + sfx);
            const Rig2DBoneInfo* low = s.bone("arm_lower" + sfx);
            if (!up || !partner) continue;
            const double ratio = (run ? 1.4 : 0.9) * armSwing;
            auto arm_deg = [&](int i) {  // the arm swings against the leg of its side
                return front ? -4.0 * armSwing * cs(2.0 * kPi * double(local(i, *partner)) / n)
                             : -ratio * thigh_deg(i, *partner);
            };
            if (const Rig2DIkChain* hand = low ? q.rig.find_ik(low->name) : nullptr) {
                const double R = up->length + low->length;
                s.target(*hand, 'x', [&](int i) { return R * sn(rad_of(arm_deg(i))); });
                s.target(*hand, 'y', [&](int i) { return R * (cs(rad_of(arm_deg(i))) - 1.0); });
                continue;
            }
            s.rot(up->name, arm_deg);
            if (low) {
                const int elbow = s.bend_dir(*low, 1);
                s.rot(low->name, [&](int i) { return elbow * ((run ? 70.0 : 8.0) + 0.6 * std::max(0.0, arm_deg(i))); });
            }
        }
    }

    Json extra = Json::object({{"groundSpeed", round4(groundSpeed)}, {"stepLength", round4(S)}});
    return finish(q, kindId, s, extra);
}

Result<Json> make_walk(const Anim2DRequest& q) { return make_gait(q, false); }
Result<Json> make_run(const Anim2DRequest& q) { return make_gait(q, true); }

std::vector<Anim2DParamDoc> gait_params(double duration, bool run) {
    return {
        anim2d_duration(duration),
        anim2d_number("stride", run ? 1.1 : 0.7, 0.1, 1.5,
                      "How far a planted foot travels back during one step, in leg lengths (the legs' upper plus lower "
                      "bone). Ignored when `speed` is above 0."),
        anim2d_number("speed", 0, 0, 100,
                      "The ground speed to match, in world units per second (0 = take it from `stride`). It sets the "
                      "stride so the planted feet stand still on the ground while the entity moves at this speed; "
                      "the speed a clip made is in the answer and in `generated.groundSpeed`."),
        anim2d_number("bounce", 1, 0, 2,
                      "How far the hips sink twice per cycle. 1 is the drop that keeps the legs' reach (plus a little "
                      "for weight); 0 is a stiff body (it still sinks as far as a planted foot needs to reach the "
                      "ground), 2 a bouncy one."),
        anim2d_number("lift", run ? 0.3 : 0.12, 0, 0.8, "How high a swinging foot rises, in leg lengths."),
        anim2d_number("lean", run ? 12 : 3, -30, 30,
                      "Degrees the torso leans forward (towards +x in a side view); the head stays level."),
        anim2d_number("armSwing", 1, 0, 2,
                      "How far the arms swing against the legs: 1 = in proportion to the stride, 0 = arms still."),
    };
}

}  // namespace

void add_anim2d_cycle_kinds(std::vector<Anim2DKind>& kinds) {
    auto kind = [](std::string id, std::string summary, bool loop, double duration, std::vector<Anim2DParamDoc> params,
                   Anim2DMakeFn make) {
        Anim2DKind k;
        k.id = std::move(id);
        k.summary = std::move(summary);
        k.loop = loop;
        k.defaultDuration = duration;
        k.params = std::move(params);
        k.make = std::move(make);
        return k;
    };
    kinds.push_back(kind(
        "idle", "A standing pose that breathes and shifts its weight a little, looping.", true, 2.0,
        {anim2d_duration(2.0),
         anim2d_number("amplitude", 1, 0, 3,
                       "Size of the movement: 1 raises the hips by 0.6% of the figure's height and tilts the chest "
                       "1.2 degrees at each breath."),
         anim2d_number("headSway", 1, 0, 3, "How far the head sways, 1 = 1.5 degrees.")},
        make_idle));
    kinds.push_back(kind(
        "breath", "Only the chest and shoulders rise and fall, looping.", true, 3.0,
        {anim2d_duration(3.0), anim2d_number("amount", 1, 0, 3,
                                             "Size of the rise: 1 tilts the chest 1.5 degrees and the spine 0.6; for "
                                             "layering over another clip.")},
        make_breath));
    kinds.push_back(kind(
        "blink",
        "The eyes close and open once: Puppet2D.eyeOpen when the prefab root has a Puppet2D, else the scale of the "
        "eye or eyelid bones.",
        false, 0.25,
        {anim2d_duration(0.25),
         anim2d_number("hold", 0.1, 0, 0.5, "Fraction of the clip the eyes stay shut (the close starts at 40%)."),
         anim2d_number("closed", 0, 0, 1, "How open the eyes are when shut: 0 fully shut, 0.3 half shut.")},
        make_blink));
    kinds.push_back(kind("walk",
                         "A walk cycle from the rig's proportions, the feet planted by IK2D, looping. Side and "
                         "quadruped rigs stride; a front rig bobs and sways.",
                         true, 0.8, gait_params(0.8, false), make_walk));
    kinds.push_back(kind("run", "A run cycle, like walk but with a flight phase and a lean, looping.", true, 0.55,
                         gait_params(0.55, true), make_run));
}

}  // namespace fa::assets_detail
