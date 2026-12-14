// anim2d.generate, the action kinds: jump, attack, hit and death (docs/animation/ANIMATION_2D.md, "Generating clips"). Each plays
// once (`loop` false) and every key is an ABSOLUTE value, the bone's rest value plus an offset (as the cycles in anim2d_cycles.cpp
// do), so a clip plays on the rig it was made from. A clip is sampled at whole steps of its duration (20 steps: the phases of
// every action end exactly on a key), the offsets are smooth curves through a few poses and the rotations are clamped to the
// bone's limits. A foot planted on the ground reaches its IK2D target because the hips never rise while it is planted, and
// whatever moves the hips sideways sinks them as far as the leg's reach needs (the same idea as the gait's planted_need).
#include <algorithm>
#include <cmath>
#include <format>

#include "anim2d_sampler.h"

namespace fa::assets_detail {

namespace {
using namespace a2d;

constexpr int kSteps = 20;

// A curve through (u, value) points, u in 0..1 ascending: eased (smoothstep) between neighbours, flat outside them.
using Pts = std::vector<std::pair<double, double>>;
double curve(double u, const Pts& pts) {
    if (u <= pts.front().first) return pts.front().second;
    for (std::size_t i = 1; i < pts.size(); ++i) {
        if (u > pts[i].first) continue;
        const double span = pts[i].first - pts[i - 1].first;
        const double f = span <= 1e-12 ? 1.0 : (u - pts[i - 1].first) / span;
        const double e = f * f * (3.0 - 2.0 * f);
        return pts[i - 1].second + (pts[i].second - pts[i - 1].second) * e;
    }
    return pts.back().second;
}
Pts scaled(Pts pts, double k) {
    for (auto& p : pts) p.second *= k;
    return pts;
}

// +1 for a bone that points to the right of the figure's axis at rest (or hangs straight down), -1 for the mirrored limb of
// a front view: the sign that turns "outwards" into a rotation.
double side_sign(const Rig2DBoneInfo& b) { return cs(rad_of(b.worldAngle)) < -0.05 ? -1.0 : 1.0; }

// The template check every action shares: a chain has no body to act with.
Result<Json> unsupported(const Anim2DRequest& q, const char* kindId) {
    return make_error(
        std::format("anim2d.generate: kind '{}' is made for the templates humanoid_side, humanoid_front, quadruped and "
                    "bird, and {} is a {}",
                    kindId, q.rig.prefab, q.tmpl.id),
        "A chain has no body to move: use idle or breath for it, or rig a figure (rig2d.create with one of those "
        "templates). rig2d.templates lists them.");
}
Result<Json> missing_bones(const Anim2DRequest& q, const char* kindId, const std::string& what) {
    return make_error(std::format("anim2d.generate: kind '{}' needs {} and {} has none", kindId, what, q.rig.prefab),
                      "The rig's bones are named after its template (rig2d.templates {\"template\":\"" + q.tmpl.id +
                          "\"}); this rig has: " + bone_list(q.rig) + ".");
}

// A leg (or a quadruped's front leg): its two bones, its IK2D chain, and the pose that folds it to a given hip height.
struct Leg {
    const Rig2DBoneInfo* up = nullptr;
    const Rig2DBoneInfo* low = nullptr;
    std::string end;
    const Rig2DIkChain* ik = nullptr;
    bool isArm = false;
    double length() const { return up->length + low->length; }
};

std::vector<Leg> legs_of(const Sampler& s, const Anim2DRequest& q) {
    const bool quad = q.tmpl.id == "quadruped";
    std::vector<Leg> legs;
    for (const char* side : {"_l", "_r"})
        for (const bool arm : {false, true}) {
            if (arm && !quad) continue;
            Leg l;
            l.up = s.bone(std::string(arm ? "arm_upper" : "leg_upper") + side);
            l.low = s.bone(std::string(arm ? "arm_lower" : "leg_lower") + side);
            l.end = std::string(arm ? "hand" : "foot") + side;
            l.isArm = arm;
            if (!l.up || !l.low) continue;
            l.ik = q.rig.find_ik(l.low->name);
            legs.push_back(l);
        }
    return legs;
}
double mean_length(const std::vector<Leg>& legs) {
    double L = 0;
    for (const Leg& l : legs) L += l.length();
    return L / double(legs.size());
}
// The hips' drop that lets a planted foot be `dx` away sideways: a leg of length len reaches that far at height len - drop.
double reach_drop(const std::vector<Leg>& legs, double dx) {
    double need = 0;
    if (dx < 1e-9) return need;
    for (const Leg& l : legs) {
        const double len = l.length();
        need = std::max(need, len - std::sqrt(std::max(len * len - dx * dx, 0.0)) + 0.002 * len);
    }
    return need;
}

// How far the hips must go down at step `i` so the front legs of a quadruped (arm bones, with the paw on the ground) still reach it
// once the torso above the hips has turned: the shoulder rises (or moves aside) with the spine. Call it after the bones above
// the shoulders are keyed and BEFORE any hips track is, and only once per step (keep the result).
double shoulder_need(const Sampler& s, const std::vector<Leg>& legs, int i) {
    double need = 0;
    for (const Leg& l : legs) {
        if (!l.isArm) continue;
        const Sampler::Pose c = s.carried(*l.up, i);
        need = std::max(need, std::max(0.0, c.y) + reach_drop({l}, std::abs(c.x)));
    }
    return need;
}

// Keys the legs for hips lowered by `depth(i)` (world units, >= 0) and the feet lifted by `lift(i)`: the targets of an IK2D
// chain follow (their height by `lift`, their x by `slide`); without IK the legs of a side view fold, thigh and knee as a symmetric squat
// (knee bend 2a with the hips down by len * (1 - cos a)), the foot kept flat (a front view without IK keeps its legs straight). `tuck` (degrees) folds the legs in the air.
template <class Depth, class Lift, class Tuck, class Slide>
void key_legs(Sampler& s, const std::vector<Leg>& legs, bool front, Depth depth, Lift lift, Tuck tuck, Slide slide) {
    for (const Leg& l : legs) {
        if (l.ik) {
            s.target(*l.ik, 'y', lift);
            if (!front) s.target(*l.ik, 'x', slide);
            continue;
        }
        if (front)
            continue;  // seen from the front a leg is a vertical bar: folding the knee would swing the foot sideways
        const int knee = s.bend_dir(*l.low, l.isArm ? 1 : -1);
        const double len = l.length();
        // a front leg hangs from the shoulder, which the torso moves: it folds by how far the shoulder is below its rest height,
        // from the tracks keyed so far (the hips' included; keyed once, before the leg's own tracks)
        std::vector<double> below(std::size_t(s.n()) + 1, 0.0);
        if (l.isArm)
            for (int i = 0; i <= s.n(); ++i) below[std::size_t(i)] = std::max(0.0, -s.carried(*l.up, i).y);
        auto fold = [=](int i) {  // degrees of thigh swing
            const double d = std::min(l.isArm ? below[std::size_t(i)] : depth(i), 0.9 * len);
            return (d <= 1e-9 ? 0.0 : deg_of(det::f64::acos(std::clamp(1.0 - d / len, -1.0, 1.0)))) + tuck(i);
        };
        // a front leg hangs from the chest: it turns the opposite way to what the torso carries (keyed once, before the leg's own tracks)
        std::vector<double> counter(std::size_t(s.n()) + 1, 0.0);
        if (l.isArm)
            for (int i = 0; i <= s.n(); ++i) counter[std::size_t(i)] = -s.carried(*l.up, i).angle;
        s.rot(l.up->name, [=](int i) { return -knee * fold(i) + counter[std::size_t(i)]; });
        s.rot(l.low->name, [=](int i) { return knee * 2.0 * fold(i); });
        s.rot(l.end, [=](int i) { return -knee * fold(i); });  // the foot stays flat
    }
}

// An arm of a humanoid: its upper bone swings to `deg(i)` degrees from hanging down (positive = forwards in a side view, outwards
// and up in a front view), the elbow bends by `bend(i)`; an IK2D hand follows the same swing and the movement of the shoulder
// (the hips and the bones above the arm must be keyed before this is called).
template <class Deg, class Bend>
void key_arm(Sampler& s, const Anim2DRequest& q, bool front, char side, Deg deg, Bend bend) {
    const std::string sfx = std::string("_") + side;
    const Rig2DBoneInfo* up = s.bone("arm_upper" + sfx);
    const Rig2DBoneInfo* low = s.bone("arm_lower" + sfx);
    if (!up) return;
    const double sg = front ? side_sign(*up) : 1.0;
    if (const Rig2DIkChain* hand = low ? q.rig.find_ik(low->name) : nullptr) {
        const double R = up->length + low->length;
        // the target is a child of the prefab root: it carries the shoulder along with the hips and turns with the torso
        s.target(*hand, 'x', [&s, up, R, sg, deg](int i) { return s.hand_shift(*up, R, i, sg * deg(i)).x; });
        s.target(*hand, 'y', [&s, up, R, sg, deg](int i) { return s.hand_shift(*up, R, i, sg * deg(i)).y; });
        return;
    }
    s.rot(up->name, [=](int i) { return sg * deg(i); });
    if (low) {
        const int elbow = s.bend_dir(*low, 1);
        s.rot(low->name, [=](int i) { return elbow * bend(i); });
    }
}

// ---------------------------------------------------------------------------------------------------------------- jump ==

Result<Json> make_jump(const Anim2DRequest& q) {
    if (q.tmpl.facing == "chain") return unsupported(q, "jump");
    Sampler s(q, kSteps, false);
    const bool front = q.tmpl.facing == "front";
    const bool humanoid = q.tmpl.id == "humanoid_side" || q.tmpl.id == "humanoid_front";
    const Rig2DBoneInfo* hips = s.bone("hips");
    const std::vector<Leg> legs = legs_of(s, q);
    if (!hips || legs.empty())
        return missing_bones(q, "jump", "a hips bone and leg bones (leg_upper_l, leg_lower_l...)");
    const double L = mean_length(legs);
    const double h = num(q, "height") * L, c = num(q, "crouch") * L;

    // the hips: down to crouch, back to the rest height at take-off (u 0.3, the feet leave), a parabola of height h in the air,
    // down again on landing (0.7) and back up. Never above the rest while a foot is on the ground, so it always reaches it.
    const Pts crouch = {{0, 0}, {0.2, -c}, {0.3, 0}};
    const Pts land = {{0.7, 0}, {0.8, -c * 0.9}, {1.0, 0}};
    const bool straightLegs = front && std::any_of(legs.begin(), legs.end(), [](const Leg& l) { return !l.ik; });
    auto hips_y = [=](int i) {
        const double u = double(i) / kSteps;
        if (u < 0.3 - 1e-9) return straightLegs ? 0.0 : curve(u, crouch);  // straight legs cannot crouch (see key_legs)
        if (u <= 0.7 + 1e-9) {
            const double w = (u - 0.5) / 0.2;
            return h * (1.0 - w * w);
        }
        return straightLegs ? 0.0 : curve(u, land);
    };
    auto in_air = [](int i) { return i > 0.3 * kSteps + 1e-9 && i < 0.7 * kSteps - 1e-9; };
    auto bell = [&](int i) { return in_air(i) ? sn(kPi * (double(i) / kSteps - 0.3) / 0.4) : 0.0; };
    s.pos(hips->name, 'y', hips_y);
    key_legs(
        s, legs, front, [&](int i) { return std::max(0.0, -hips_y(i)); },
        [&](int i) { return std::max(0.0, hips_y(i)) + (in_air(i) ? 0.12 * L * bell(i) : 0.0); },
        [&](int i) { return in_air(i) ? 25.0 * bell(i) : 0.0; }, [](int) { return 0.0; });

    // the torso folds forward in the crouch and arches in the air; the head stays up
    if (!front) {
        auto lean = [&](int i) {
            return -std::max(0.0, -hips_y(i)) / std::max(c, 1e-9) * 22.0 + (in_air(i) ? 6.0 * bell(i) : 0.0);
        };
        s.rot("spine", [&](int i) { return lean(i) * 0.6; });
        s.rot("chest", [&](int i) { return lean(i) * 0.6; });
        s.rot("head", [&](int i) { return -lean(i) * 0.7; });
    }
    // the arms swing back in the crouch and up at take-off
    const Pts armPts = {{0, 0}, {0.2, -35}, {0.3, 110}, {0.5, 150}, {0.7, 100}, {0.8, -20}, {1.0, 0}};
    const Pts elbowPts = {{0, 0}, {0.2, 10}, {0.3, 25}, {0.5, 15}, {0.7, 25}, {0.8, 20}, {1.0, 0}};
    if (humanoid)
        for (char side : {'l', 'r'})
            key_arm(
                s, q, front, side,
                [&](int i) { return curve(double(i) / kSteps, front ? scaled(armPts, 0.8) : armPts); },
                [&](int i) { return curve(double(i) / kSteps, elbowPts); });
    for (const char* wing : {"wing_l", "wing_r"}) {  // a bird opens its wings
        s.rot(wing, [&](int i) {
            return curve(double(i) / kSteps,
                         scaled({{0, 0}, {0.2, 15}, {0.3, -40}, {0.5, -70}, {0.7, -40}, {0.85, 10}, {1, 0}}, 1.0));
        });
        s.rot(std::string("wing_tip_") + wing[5], [&](int i) {
            return curve(double(i) / kSteps, scaled({{0, 0}, {0.3, -15}, {0.5, -35}, {0.7, -15}, {1, 0}}, 1.0));
        });
    }
    s.rot("neck", [&](int i) { return in_air(i) ? 4.0 * bell(i) : 0.0; });
    return finish(q, "jump", s, Json::object({{"jumpHeight", round4(h)}}));
}

// -------------------------------------------------------------------------------------------------------------- attack ==

Result<Json> make_attack(const Anim2DRequest& q) {
    if (q.tmpl.facing == "chain") return unsupported(q, "attack");
    Sampler s(q, kSteps, false);
    const bool front = q.tmpl.facing == "front";
    const bool humanoid = q.tmpl.id == "humanoid_side" || q.tmpl.id == "humanoid_front";
    const Rig2DBoneInfo* hips = s.bone("hips");
    const std::vector<Leg> legs = legs_of(s, q);
    if (!hips || legs.empty()) return missing_bones(q, "attack", "a hips bone and leg bones (leg_upper_l, ...)");
    const bool right = q.params.value("side", std::string("left")) == "right";
    const double swing = num(q, "swing");
    const double L = mean_length(legs);
    auto u_of = [](int i) { return double(i) / kSteps; };

    // 0 .. 0.3 wind-up, 0.3 .. 0.5 the strike, 0.5 .. 1 recovery
    const Pts body = {{0, 0}, {0.3, -1}, {0.5, 1}, {0.65, 0.35}, {1, 0}};  // -1 wound back, +1 through the strike
    auto b = [&](int i) { return curve(u_of(i), body); };
    // the hips step into the blow (a side view); a planted foot needs them lower the further they go
    const double step = 0.1 * L;
    auto hips_x = [&](int i) { return front || !humanoid ? 0.0 : step * b(i); };
    auto drop = [&](int i) {
        return (front || !humanoid ? 0.0 : reach_drop(legs, std::abs(hips_x(i)))) + shoulder_need(s, legs, i);
    };
    auto place_hips = [&]() {  // after the torso is keyed: the shoulders' rise with the spine sinks the hips
        // once per step, before any hips track exists: shoulder_need reads the tracks keyed so far
        std::vector<double> down;
        for (int i = 0; i <= kSteps; ++i) down.push_back(drop(i));
        auto depth = [&down](int i) { return down[std::size_t(i)]; };
        s.pos(hips->name, 'y', [&](int i) { return -depth(i); });
        if (humanoid && !front) s.pos(hips->name, 'x', hips_x);
        key_legs(s, legs, front, depth, [](int) { return 0.0; }, [](int) { return 0.0; }, [](int) { return 0.0; });
    };

    if (humanoid) {
        // the sign of a back-swing: a side view swings forward (+) and back (-); a front view raises the arm outwards and chops
        const Pts armPts = front ? Pts{{0, 0}, {0.3, 120}, {0.5, -15}, {0.65, 0}, {1, 0}}
                                 : Pts{{0, 0}, {0.3, -0.6 * swing}, {0.5, swing}, {0.65, 0.4 * swing}, {1, 0}};
        const Pts elbowPts =
            front ? Pts{{0, 0}, {0.3, 70}, {0.5, 10}, {1, 0}} : Pts{{0, 0}, {0.3, 60}, {0.5, 5}, {0.65, 20}, {1, 0}};
        const Pts otherPts =
            front ? Pts{{0, 0}, {0.3, 10}, {0.5, 20}, {1, 0}} : Pts{{0, 0}, {0.3, 15}, {0.5, -20}, {1, 0}};
        if (!front) {
            s.rot("spine", [&](int i) { return -12.0 * b(i); });
            s.rot("chest", [&](int i) { return -10.0 * b(i); });
            s.rot("head", [&](int i) { return 6.0 * b(i); });
        } else {
            const double sg = right ? -1.0 : 1.0;
            s.rot("chest", [&](int i) { return sg * 8.0 * b(i); });
            s.rot("head", [&](int i) { return -sg * 4.0 * b(i); });
        }
        place_hips();
        const char mainSide = right ? 'r' : 'l', otherSide = right ? 'l' : 'r';
        key_arm(
            s, q, front, mainSide, [&](int i) { return curve(u_of(i), armPts); },
            [&](int i) { return curve(u_of(i), elbowPts); });
        key_arm(
            s, q, front, otherSide, [&](int i) { return curve(u_of(i), otherPts); },
            [&](int i) { return curve(u_of(i), Pts{{0, 0}, {0.3, 10}, {0.65, 10}, {1, 0}}); });
    } else {
        // a quadruped or a bird strikes with the head: the neck rears back, then snaps forward and down
        s.rot("neck", [&](int i) { return -0.5 * swing * b(i) * (b(i) < 0 ? 0.5 : 1.0); });
        s.rot("head", [&](int i) { return -0.3 * swing * b(i); });
        s.rot("chest", [&](int i) { return -5.0 * b(i); });
        s.rot("spine", [&](int i) { return -4.0 * b(i); });
        for (const char* tail : {"tail_1", "tail_2", "tail_3"}) s.rot(tail, [&](int i) { return 8.0 * b(i); });
        place_hips();
    }
    return finish(q, "attack", s, Json::object({{"side", right ? "right" : "left"}}));
}

// ----------------------------------------------------------------------------------------------------------------- hit ==

Result<Json> make_hit(const Anim2DRequest& q) {
    if (q.tmpl.facing == "chain") return unsupported(q, "hit");
    Sampler s(q, kSteps, false);
    const bool front = q.tmpl.facing == "front";
    const bool humanoid = q.tmpl.id == "humanoid_side" || q.tmpl.id == "humanoid_front";
    const Rig2DBoneInfo* hips = s.bone("hips");
    const std::vector<Leg> legs = legs_of(s, q);
    if (!hips || legs.empty()) return missing_bones(q, "hit", "a hips bone and leg bones (leg_upper_l, ...)");
    const bool fromFront = q.params.value("from", std::string("front")) == "front";
    const double force = num(q, "force");
    const double dir = fromFront ? 1.0 : -1.0;  // +1: pushed backwards (counter-clockwise in a side view)
    const double L = mean_length(legs);
    // 0 .. 0.2 the snap, then the pose comes back; the head lags behind the torso
    const Pts snap = {{0, 0}, {0.2, 1}, {0.45, 0.35}, {0.75, 0.05}, {1, 0}};
    const Pts lag = {{0, 0}, {0.1, 0}, {0.3, 1}, {0.55, 0.3}, {0.85, 0.02}, {1, 0}};
    auto a = [&](int i) { return curve(double(i) / kSteps, snap); };
    auto g = [&](int i) { return curve(double(i) / kSteps, lag); };
    const double dx = 0.12 * L * force;
    auto hips_x = [&](int i) { return front ? 0.0 : -dir * dx * a(i); };
    // a front view without IK keeps its legs straight (key_legs), so the hips cannot sink without the feet sinking with them
    const bool straightLegs = front && std::any_of(legs.begin(), legs.end(), [](const Leg& l) { return !l.ik; });
    auto dip = [&](int i) {
        return (front && !straightLegs ? 0.06 * L * force * a(i) : 0.0) +
               (front ? 0.0 : reach_drop(legs, std::abs(hips_x(i)))) + shoulder_need(s, legs, i);
    };
    if (!front) {
        s.rot("spine", [&](int i) { return dir * 8.0 * force * a(i); });
        s.rot("chest", [&](int i) { return dir * 7.0 * force * a(i); });
        s.rot("neck", [&](int i) { return dir * 8.0 * force * g(i); });
        s.rot("head", [&](int i) { return dir * 12.0 * force * g(i); });
    } else {  // seen from the front the blow shakes the head from side to side and rolls the chest
        s.rot("chest", [&](int i) { return dir * 7.0 * force * a(i); });
        s.rot("head", [&](int i) { return -dir * 14.0 * force * g(i); });
    }
    if (q.tmpl.id == "quadruped" || q.tmpl.id == "bird")
        for (const char* tail : {"tail_1", "tail_2", "tail_3"})
            s.rot(tail, [&](int i) { return dir * 10.0 * force * g(i); });
    // the torso is keyed: the hips go down as far as the legs need, then the arms follow the shoulders
    std::vector<double>
        down;  // once per step, before any hips track exists: shoulder_need reads the tracks keyed so far
    for (int i = 0; i <= kSteps; ++i) down.push_back(dip(i));
    auto depth = [&down](int i) { return down[std::size_t(i)]; };
    s.pos(hips->name, 'y', [&](int i) { return -depth(i); });
    if (!front) s.pos(hips->name, 'x', hips_x);
    key_legs(s, legs, front, depth, [](int) { return 0.0; }, [](int) { return 0.0; }, [](int) { return 0.0; });
    if (humanoid)
        for (char side : {'l', 'r'})
            key_arm(
                s, q, front, side, [&](int i) { return -dir * 18.0 * force * a(i); },
                [&](int i) { return 20.0 * force * a(i); });
    for (const char* wing : {"wing_l", "wing_r"}) s.rot(wing, [&](int i) { return -25.0 * force * a(i); });
    return finish(q, "hit", s, Json::object({{"from", fromFront ? "front" : "back"}}));
}

// --------------------------------------------------------------------------------------------------------------- death ==

Result<Json> make_death(const Anim2DRequest& q) {
    if (q.tmpl.facing == "chain") return unsupported(q, "death");
    Sampler s(q, kSteps, false);
    const bool front = q.tmpl.facing == "front";
    const bool humanoid = q.tmpl.id == "humanoid_side" || q.tmpl.id == "humanoid_front";
    const Rig2DBoneInfo* hips = s.bone("hips");
    const std::vector<Leg> legs = legs_of(s, q);
    if (!hips || legs.empty()) return missing_bones(q, "death", "a hips bone and leg bones (leg_upper_l, ...)");
    const bool forward = q.params.value("direction", std::string("forward")) == "forward";
    const double s_ = forward ? -1.0 : 1.0;  // the pitch of the fall: clockwise (forward in a side view) is negative
    const double H = q.rig.height();
    const double hipH = std::max(hips->worldY - q.rig.minY, 0.1 * H);
    // the fall: a short stagger back, an accelerating drop (u 0.1 .. 0.65), a small bounce and then stillness from u 0.85
    auto fall = [&](double fin, double stagger = 0.0) {
        return Pts{{0, 0}, {0.1, -stagger * fin}, {0.65, fin}, {0.75, fin * 0.93}, {0.85, fin}, {1, fin}};
    };
    auto u_of = [](int i) { return double(i) / kSteps; };
    const double sink = 0.85 * hipH;
    const Pts sinkPts = {{0, 0}, {0.1, 0}, {0.65, -sink}, {0.75, -sink * 0.93}, {0.85, -sink}, {1, -sink}};
    auto hips_y = [&](int i) { return curve(u_of(i), sinkPts); };
    const double slide = (front || !humanoid) ? 0.0 : -s_ * 0.22 * H;
    auto hips_x = [&](int i) { return curve(u_of(i), fall(slide, 0.1)); };
    s.pos(hips->name, 'y', hips_y);
    if (slide != 0.0) s.pos(hips->name, 'x', hips_x);
    key_legs(
        s, legs, front, [&](int i) { return std::max(0.0, -hips_y(i)); }, [](int) { return 0.0; },
        [](int) { return 0.0; }, [&](int i) { return 0.6 * hips_x(i); });

    auto pitch = [&](double deg, double stagger = 0.15) { return fall(s_ * deg, stagger); };
    if (front) {  // a front view buckles and rolls to one side
        s.rot("chest", [&](int i) { return curve(u_of(i), fall(-s_ * 28, 0.1)); });
        s.rot("spine", [&](int i) { return curve(u_of(i), fall(-s_ * 14, 0.1)); });
        s.rot("head", [&](int i) { return curve(u_of(i), fall(s_ * 18, 0.1)); });
    } else if (humanoid) {
        s.rot(hips->name, [&](int i) { return curve(u_of(i), pitch(40)); });
        s.rot("spine", [&](int i) { return curve(u_of(i), pitch(12)); });
        s.rot("chest", [&](int i) { return curve(u_of(i), pitch(10)); });
        s.rot("head", [&](int i) { return curve(u_of(i), pitch(-8, 0.5)); });
    } else {  // a quadruped or a bird: the front sinks first and the head drops (forward), or it rears and rolls back
        s.rot("spine", [&](int i) { return curve(u_of(i), pitch(10)); });
        s.rot("chest", [&](int i) { return curve(u_of(i), pitch(14)); });
        s.rot("neck", [&](int i) { return curve(u_of(i), pitch(25)); });
        s.rot("head", [&](int i) { return curve(u_of(i), pitch(20)); });
        for (const char* tail : {"tail_1", "tail_2", "tail_3"})
            s.rot(tail, [&](int i) { return curve(u_of(i), pitch(-15)); });
    }
    if (humanoid)
        for (char side : {'l', 'r'})
            key_arm(
                s, q, front, side, [&](int i) { return curve(u_of(i), fall(front ? 55 : -s_ * 45, 0.1)); },
                [&](int i) { return curve(u_of(i), fall(25)); });
    for (const char* wing : {"wing_l", "wing_r"}) s.rot(wing, [&](int i) { return curve(u_of(i), fall(35)); });
    return finish(q, "death", s, Json::object({{"direction", forward ? "forward" : "backward"}}));
}

}  // namespace

void add_anim2d_action_kinds(std::vector<Anim2DKind>& kinds) {
    auto kind = [](std::string id, std::string summary, double duration, std::vector<Anim2DParamDoc> params,
                   Anim2DMakeFn make) {
        Anim2DKind k;
        k.id = std::move(id);
        k.summary = std::move(summary);
        k.loop = false;
        k.defaultDuration = duration;
        k.params = std::move(params);
        k.make = std::move(make);
        return k;
    };
    kinds.push_back(kind(
        "jump", "Crouch, take off, hang in the air and land, once.", 0.8,
        {anim2d_duration(0.8),
         anim2d_number(
             "height", 0.6, 0, 3,
             "How high the hips rise at the top of the jump, in leg lengths (the legs' upper plus lower bone; "
             "0 = a hop in place). The height reached is in `generated.jumpHeight`, in world units."),
         anim2d_number("crouch", 0.25, 0, 0.6,
                       "How far the hips sink before the take-off and after the landing, in leg lengths. A foot on "
                       "the ground keeps its IK2D target: the hips never rise above the rest height while it is "
                       "planted.")},
        make_jump));
    kinds.push_back(
        kind("attack", "Wind up, strike and recover with the arm (or the head of a quadruped), once.", 0.5,
             {anim2d_duration(0.5),
              anim2d_number(
                  "swing", 100, 20, 160,
                  "Degrees the striking arm sweeps from hanging down to the end of the blow (a side view: forwards "
                  "from the wind-up behind the body). Ignored by humanoid_front, whose arm chops outwards and down "
                  "by a fixed pose. A quadruped or a bird strikes with the neck and head, which "
                  "sweep half of it."),
              anim2d_choice("side", "left", {"left", "right"},
                            "The striking arm of a humanoid; the other arm counter-balances. `_l` is the near limb in "
                            "humanoid_side (so the default `left` strikes with the near arm; `right` strikes with the "
                            "far one) and the character's own left in humanoid_front. Ignored by a quadruped and a "
                            "bird.")},
             make_attack));
    kinds.push_back(kind(
        "hit", "A short recoil from a blow and back to the pose, once.", 0.35,
        {anim2d_duration(0.35),
         anim2d_number("force", 1, 0, 2,
                       "How hard the blow is: 1 pushes the hips back by 12% of a leg length and tilts the spine 8 "
                       "degrees; the head lags behind the torso."),
         anim2d_choice("from", "front", {"front", "back"},
                       "Where the blow comes from: `front` pushes the body backwards, `back` forwards (a side view; a "
                       "front view shakes the head the other way).")},
        make_hit));
    kinds.push_back(kind(
        "death", "Fall and lie still, once.", 1.2,
        {anim2d_duration(1.2),
         anim2d_choice("direction", "forward", {"forward", "backward"},
                       "Which way the body falls: `forward` towards +x in a side view, `backward` the other way (a "
                       "front view buckles and rolls to one side). The last key stays: the clip does not return to "
                       "the rest pose.")},
        make_death));
}

}  // namespace fa::assets_detail
