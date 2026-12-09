// Generator kinds, group B: wave, climb, sit, turn and push (anim3d_gen.h, docs/animation/ANIMATION_3D.md
// "Generators"). They share the body model of group A (anim3d_gen_body.h): each kind poses the body from a few control
// values and the legs reach their foot targets with the two-bone solver, so a planted foot does not slide.
#include <algorithm>
#include <cmath>
#include <format>
#include <functional>
#include <utility>

#include "anim3d_gen_body.h"

namespace fa::anim3d_gen_detail {

namespace {

double round7(float v) { return double(std::stod(std::format("{:.7g}", v))); }

// Where a limb is on a stepping cycle: it presses on the ground for the first `duty` of the cycle (its stance), then
// swings.
struct Step {
    float q = 0.0f;  // the limb's own phase, 0..1
    bool stance = true;
    float s = 0.0f;  // 0..1 along the stance or along the swing
};
Step step_at(float u, float phase, float duty) {
    Step st;
    st.q = frac(u + phase);
    st.stance = st.q < duty;
    st.s = st.stance ? st.q / duty : (st.q - duty) / (1.0f - duty);
    return st;
}

// The phase of leg `i` in a diagonal gait: legs 0 and 3 (a quadruped's rear left and front right) go together, the
// others half a cycle later; a biped alternates its two feet.
float diagonal_phase(std::size_t i) { return (i == 0 || i == 3) ? 0.0f : 0.5f; }

void add_stance_contact(Anim3DClip& clip, const std::string& bone, float phase, float duty, float duration) {
    Anim3DContact c;
    c.bone = bone;
    c.from = frac(phase) * duration;
    c.to = frac(phase + duty) * duration;
    clip.contacts.push_back(c);
}

// Reaches the hand of side `s` (0 left, 1 right) to `target` with the arm's two bones (`weight` 0..1 blends with the
// arm's pose as it is); the elbow bends along `poleDir`.
void reach_hand(const Body& b, Pose& pose, int s, Vec3 target, Vec3 poleDir, float weight = 1.0f) {
    const int up = b.arm[s][0], low = b.arm[s][1], hand = b.arm[s][2];
    if (up < 0 || low < 0 || hand < 0) return;
    const SkeletonAsset& sk = *b.rig->skeleton;
    const PoseFrame fr = pose_frame(sk, pose);
    (void)solve_two_bone(sk, pose, up, low, hand, target, fr.pos[std::size_t(up)] + poleDir, weight);
}

float arm_length(const Body& b, int s) {
    const Rig3D& rig = *b.rig;
    return length(rig.rest_head(b.arm[s][1]) - rig.rest_head(b.arm[s][0])) +
           length(rig.rest_head(b.arm[s][2]) - rig.rest_head(b.arm[s][1]));
}

Result<void> need_arms(const Body& b, const char* kind) {
    for (int s = 0; s < 2; ++s)
        if (b.arm[s][0] < 0 || b.arm[s][1] < 0 || b.arm[s][2] < 0)
            return make_error(std::format("{} needs both arms of the rig (arm_upper, arm_lower and hand), and the {} "
                                          "one is incomplete",
                                          kind, s == 0 ? "left" : "right"),
                              "Bake the rig with the humanoid template (rig.create).");
    return {};
}

// ------------------------------------------------------------------------------------------------------------ wave ----
Result<Anim3DClip> make_wave(const Rig3D& rig, const Json& paramsIn) {
    auto bodyR = make_body(rig, "wave");
    if (!bodyR) return bodyR.error();
    const Body& b = *bodyR;
    Params p(paramsIn);
    const std::string side = p.str("side", "r", {"l", "r"});
    float waves = p.num("waves", 3.0f, 1.0f, 20.0f);
    const float duration = p.num("duration", 2.0f, 0.5f, 20.0f);
    const float raise = p.num("raise", 150.0f, 90.0f, 180.0f);
    const float amplitude = p.num("amplitude", 25.0f, 5.0f, 60.0f);
    const bool loop = p.flag("loop", false);
    const float fps = p.num("fps", 30.0f, 4.0f, 120.0f);
    const std::string doc = p.str("doc", "");
    if (auto r = p.finish(); !r) return r.error();
    // A loop closes only with a whole number of waves: round it and record the rounded value.
    if (loop) {
        waves = std::max(1.0f, std::round(waves));
        p.resolved["waves"] = double(waves);
    }
    const int s = side == "l" ? 0 : 1;
    const std::string other = side == "l" ? "r" : "l";
    if (b.humanoid) {
        if (b.arm[s][0] < 0 || b.arm[s][1] < 0)
            return make_error(std::format("the {} arm of the rig is incomplete (arm_upper and arm_lower)",
                                          side == "l" ? "left" : "right"),
                              "Use the other arm: {\"side\": \"" + other + "\"}.");
    } else if (b.arm[s][0] < 0) {
        return make_error(std::format("the {} wing of the rig has no bones", side == "l" ? "left" : "right"),
                          "Use the other side: {\"side\": \"" + other + "\"}.");
    }
    const float sgn = s == 0 ? 1.0f : -1.0f;
    // A loop is the waving itself; a clip that plays once raises the arm first (a fifth), waves, and lowers it.
    constexpr float kRaise = 0.2f;
    PoseFn posing = [&](float u, float, Pose& pose) {
        const float env = loop ? 1.0f : smooth(std::min(u / kRaise, (1.0f - u) / kRaise));
        const float turns = loop ? u : clamp((u - kRaise) / (1.0f - 2.0f * kRaise), 0.0f, 1.0f);
        const float wv = sin_t(waves * turns);
        Ctl c;
        c.foot.assign(b.legs.size(), Vec3{});
        c.spine = -3.0f * env;
        c.head = 4.0f * env * wv;
        if (b.humanoid) {
            c.arms = true;
            c.elev[s] = raise * env;
            c.bend[s] = 25.0f * env;
            c.out[s] = 8.0f + (12.0f + amplitude * wv) * env;
            c.spineRoll = sgn * 4.0f * env;
        }
        pose_body(b, c, pose);
        if (b.bird) {  // one wing lifts and flaps, the other stays at rest
            PoseFrame fr = pose_frame(*rig.skeleton, pose);
            const float ang = radians(env * (30.0f + 0.6f * amplitude * (1.0f + wv)));
            const Vec3 dir = normalize(Vec3{sgn * det::cos(ang), det::sin(ang), -0.05f});
            for (int bone : b.arm[s]) aim(rig, pose, fr, bone, dir);
        }
    };
    Anim3DClip clip = build_clip(rig, duration, fps, loop, posing);
    add_contacts(clip, b, 0.0f, duration);
    finish_clip(clip, "wave", p, doc,
                std::format("wave: the {} {} waves {:.0f} times in {:.2f} s{}", side == "l" ? "left" : "right",
                            b.humanoid ? "hand" : "wing", waves, duration, loop ? " (a loop)" : ""));
    return clip;
}

// ------------------------------------------------------------------------------------------------------------ climb ----
Result<Anim3DClip> make_climb(const Rig3D& rig, const Json& paramsIn) {
    auto bodyR = make_body(rig, "climb");
    if (!bodyR) return bodyR.error();
    const Body& b = *bodyR;
    if (auto r = need_arms(b, "climb"); !r) return r.error();
    Params p(paramsIn);
    const float rung = p.num("rung", 0.35f * b.L, 0.1f * b.L, 0.5f * b.L);
    const float period = p.num("period", 1.6f, 0.6f, 6.0f);
    const float fps = p.num("fps", 30.0f, 4.0f, 120.0f);
    const std::string doc = p.str("doc", "");
    if (auto r = p.finish(); !r) return r.error();
    constexpr float kDuty = 0.6f;    // the part of the cycle a hand or foot rests on a rung
    const float rise = 2.0f * rung;  // a cycle moves each limb up to the next rung but one, and the body rises as much
    const float climbSpeed = rise / period;
    const float armLen[2] = {arm_length(b, 0), arm_length(b, 1)};
    const float footBase = 0.35f * b.L;
    // A limb's height along the wall from the middle of its stance: it slides down at the climbing speed while it
    // holds a rung, then swings up to the next one.
    auto along = [&](const Step& st) {
        if (st.stance) return rise * (0.5f * kDuty - st.q);
        return rise * kDuty * (-0.5f + smooth(st.s));
    };
    // The height of the middle of a hand's stance above its shoulder. A hand holding a rung slides down by 0.6 of `rise` while
    // the body stays, and every place of that stretch must be within the arm's reach (90% of it, a margin for the sway of the
    // shoulder): with a wide rung and short arms the middle goes down, so the stretch stays inside the reach and the hand stays
    // planted (the clamp below would otherwise drag it along the rung).
    float handMid[2];
    for (int s = 0; s < 2; ++s) {
        const float reach = 0.9f * armLen[s], z = 0.3f * armLen[s];
        const float top = std::sqrt(std::max(reach * reach - z * z, 0.0f));
        handMid[s] = std::min(0.5f * armLen[s], top - 0.3f * rise);
    }
    PoseFn posing = [&](float u, float, Pose& pose) {
        Ctl c;
        c.foot.assign(b.legs.size(), Vec3{});
        c.root.x = 0.02f * b.L * sin_t(u);
        c.spineRoll = 3.0f * sin_t(u);
        for (std::size_t i = 0; i < b.legs.size(); ++i) {
            const Step st = step_at(u, i == 0 ? 0.5f : 0.0f, kDuty);
            const float away = st.stance ? 0.0f : 0.06f * b.L * sin_t(0.5f * st.s);
            c.foot[i] = {0.0f, footBase + along(st), 0.1f * b.L - away};
        }
        pose_body(b, c, pose);
        for (int s = 0; s < 2; ++s) {
            const Step st = step_at(u, s == 0 ? 0.0f : 0.5f, kDuty);
            const Vec3 sh = rig.rest_head(b.arm[s][0]);
            float y = handMid[s] + along(st);
            float z = 0.3f * armLen[s] - (st.stance ? 0.0f : 0.05f * armLen[s] * sin_t(0.5f * st.s));
            const float reachLen =
                std::sqrt(y * y + z * z);  // a safety net: the hand never needs more than 95% of the arm
            if (reachLen > 0.95f * armLen[s]) {
                y *= 0.95f * armLen[s] / reachLen;
                z *= 0.95f * armLen[s] / reachLen;
            }
            reach_hand(b, pose, s, sh + Vec3{0.0f, y, z}, Vec3{s == 0 ? 1.0f : -1.0f, -1.0f, -0.3f});
        }
    };
    Anim3DClip clip = build_clip(rig, period, fps, true, posing);
    for (std::size_t i = 0; i < b.legs.size(); ++i)
        add_stance_contact(clip, b.legs[i].name, i == 0 ? 0.5f : 0.0f, kDuty, period);
    for (int s = 0; s < 2; ++s)
        add_stance_contact(clip, rig.skeleton->nodes[std::size_t(b.arm[s][2])].name, s == 0 ? 0.0f : 0.5f, kDuty,
                           period);
    finish_clip(clip, "climb", p, doc,
                std::format("climb: a loop of {:.2f} s, a rung every {:.2f}, rising {:.2f} per second", period, rung,
                            climbSpeed));
    clip.generated["climbSpeed"] = round7(climbSpeed);
    return clip;
}

// ------------------------------------------------------------------------------------------------------------- sit ----
Result<Anim3DClip> make_sit(const Rig3D& rig, const Json& paramsIn) {
    auto bodyR = make_body(rig, "sit");
    if (!bodyR) return bodyR.error();
    const Body& b = *bodyR;
    Params p(paramsIn);
    const float height = p.num("height", 0.5f * b.L, 0.0f, 0.8f * b.L);
    const float lowering = p.num("lowering", 1.2f, 0.3f, 5.0f);
    const float hold = p.num("hold", 1.5f, 0.2f, 30.0f);
    const float breath = p.num("breath", 1.5f, 0.0f, 10.0f);
    const std::string event = p.str("event", "seated");
    const float fps = p.num("fps", 30.0f, 4.0f, 120.0f);
    const std::string doc = p.str("doc", "");
    if (auto r = p.finish(); !r) return r.error();
    if (b.humanoid)
        if (auto r = need_arms(b, "sit"); !r) return r.error();
    const float duration = lowering + hold;
    const float hipTarget = height + 0.1f * b.L;  // the hip joints ride a little above the seat
    PoseFn posing = [&](float, float t, Pose& pose) {
        const float s = smooth(t / lowering);
        const float br = t > lowering ? sin_t(0.5f * (t - lowering)) * s : 0.0f;
        Ctl c;
        c.foot.assign(b.legs.size(), Vec3{});
        // The feet stay where they are: the hips slide back over them, so the knees come forward.
        float thigh = 0.0f;
        for (const Leg& l : b.legs)
            if (!l.front) thigh = std::max(thigh, length(rig.rest_head(l.b) - rig.rest_head(l.a)));
        if (b.humanoid) c.root.z = -0.8f * thigh * s;
        if (b.quad) c.root.z = -0.3f * thigh * s;
        if (b.humanoid) {
            c.arms = true;  // the arms hang until the hands are brought to the knees
            c.spine = 10.0f * s + breath * br;
            c.head = -0.4f * c.spine;
        } else if (b.quad) {
            c.rootPitch = -22.0f * s;
            c.neck = 12.0f * s;
            c.head = -6.0f * s;
            c.tail = -15.0f * s;
            c.spine = 0.5f * breath * br;
        } else {
            c.wingFold = 0.8f * s;
            c.neck = -10.0f * s;
            c.spine = 0.5f * breath * br;
        }
        // Where the hips (the hind hips of a quadruped) are before the body sinks, to lower them onto the seat.
        Ctl probe = c;
        probe.plant = false;
        probe.arms = false;
        Pose scratch = pose;
        pose_body(b, probe, scratch);
        const PoseFrame fr = pose_frame(*rig.skeleton, scratch);
        float hipY = 0.0f;
        int n = 0;
        for (const Leg& l : b.legs)
            if (!l.front) {
                hipY += fr.pos[std::size_t(l.a)].y;
                ++n;
            }
        c.root.y = (hipTarget - hipY / float(std::max(n, 1))) * s;
        pose_body(b, c, pose);
        if (b.humanoid) {  // the hands rest on the knees
            const PoseFrame f2 = pose_frame(*rig.skeleton, pose);
            for (int k = 0; k < 2; ++k) {
                const Vec3 knee = f2.pos[std::size_t(b.legs[std::size_t(k)].b)] + Vec3{0.0f, 0.06f * b.L, 0.0f};
                reach_hand(b, pose, k, knee, Vec3{k == 0 ? 1.0f : -1.0f, -0.5f, -0.6f}, s);
            }
        }
    };
    Anim3DClip clip = build_clip(rig, duration, fps, false, posing);
    add_contacts(clip, b, 0.0f, duration);
    add_event(clip, event, lowering);
    finish_clip(clip, "sit", p, doc,
                std::format("sit: lowers the hips onto a seat {:.2f} high in {:.2f} s and holds {:.2f} s", height,
                            lowering, hold));
    return clip;
}

// ------------------------------------------------------------------------------------------------------------- turn ----
Result<Anim3DClip> make_turn(const Rig3D& rig, const Json& paramsIn) {
    auto bodyR = make_body(rig, "turn");
    if (!bodyR) return bodyR.error();
    const Body& b = *bodyR;
    Params p(paramsIn);
    const float angle = p.num("angle", 90.0f, -180.0f, 180.0f);
    const float duration = p.num("duration", 1.0f, 0.4f, 6.0f);
    const float fps = p.num("fps", 30.0f, 4.0f, 120.0f);
    const std::string doc = p.str("doc", "");
    if (auto r = p.finish(); !r) return r.error();
    if (std::fabs(angle) < 5.0f)
        return make_error(std::format("angle {:.1f} is too small to turn: the feet would not need to step", angle),
                          "Use 5 degrees or more (positive turns to the character's left, negative to the right).");
    // Each foot steps twice, half of the angle each time; the two groups of feet take turns (windows, 0..1 of the clip).
    constexpr float kWin[2][2][2] = {{{0.08f, 0.30f}, {0.55f, 0.77f}}, {{0.30f, 0.52f}, {0.77f, 0.94f}}};
    const Vec3 pivot{b.rootRest.x, 0.0f, b.rootRest.z};
    auto group = [](std::size_t i) { return diagonal_phase(i) == 0.0f ? 0 : 1; };
    // The yaw the foot of leg `i` stands at, and how far it is lifted (0..1) while it steps.
    auto foot_yaw = [&](std::size_t i, float u, float& lift) {
        const int g = group(i);
        lift = 0.0f;
        for (int k = 0; k < 2; ++k) {
            const float from = kWin[g][k][0], to = kWin[g][k][1];
            if (u < from) return 0.5f * angle * float(k);
            if (u <= to) {
                const float w = (u - from) / (to - from);
                lift = sin_t(0.5f * w);
                return 0.5f * angle * (float(k) + smooth(w));
            }
        }
        return angle;
    };
    PoseFn posing = [&](float u, float, Pose& pose) {
        Ctl c;
        c.rootYaw = angle * smooth((u - 0.05f) / 0.9f);
        c.foot.assign(b.legs.size(), Vec3{});
        c.footYaw.assign(b.legs.size(), 0.0f);
        for (std::size_t i = 0; i < b.legs.size(); ++i) {
            float lift = 0.0f;
            const float yaw = foot_yaw(i, u, lift);
            const Vec3 at =
                pivot + Quat::axis_angle_deg(Vec3{0.0f, 1.0f, 0.0f}, yaw).rotate(b.legs[i].restFoot - pivot);
            c.foot[i] = (at - b.legs[i].restFoot) + Vec3{0.0f, 0.1f * b.L * lift, 0.0f};
            c.footYaw[i] = yaw;
        }
        c.root.y = -0.02f * b.L * sin_t(0.5f * u);
        c.arms = b.humanoid;
        c.spine = 3.0f;
        pose_body(b, c, pose);
    };
    Anim3DClip clip = build_clip(rig, duration, fps, false, posing);
    for (std::size_t i = 0; i < b.legs.size(); ++i) {
        const int g = group(i);
        // The foot stands before its first step, between the two and after the second.
        const float stand[3][2] = {{0.0f, kWin[g][0][0]}, {kWin[g][0][1], kWin[g][1][0]}, {kWin[g][1][1], 1.0f}};
        for (const auto& w : stand) {
            Anim3DContact ct;
            ct.bone = b.legs[i].name;
            ct.from = w[0] * duration;
            ct.to = w[1] * duration;
            clip.contacts.push_back(ct);
        }
    }
    finish_clip(clip, "turn", p, doc,
                std::format("turn: {:.0f} degrees to the {} in {:.2f} s, two steps of each foot", std::fabs(angle),
                            angle > 0.0f ? "left" : "right", duration));
    clip.generated["yaw"] = round7(angle);
    return clip;
}

// ------------------------------------------------------------------------------------------------------------- push ----
Result<Anim3DClip> make_push(const Rig3D& rig, const Json& paramsIn) {
    auto bodyR = make_body(rig, "push");
    if (!bodyR) return bodyR.error();
    const Body& b = *bodyR;
    if (b.humanoid)
        if (auto r = need_arms(b, "push"); !r) return r.error();
    Params p(paramsIn);
    const float lean = p.num("lean", 22.0f, 0.0f, 45.0f);
    const float stride = p.num("stride", 0.3f * b.L, 0.02f * b.L, 1.0f * b.L);
    const float period = p.num("period", 1.6f, 0.5f, 8.0f);
    const float fps = p.num("fps", 30.0f, 4.0f, 120.0f);
    const std::string doc = p.str("doc", "");
    if (auto r = p.finish(); !r) return r.error();
    constexpr float kDuty = 0.65f;
    const float groundSpeed = stride / (kDuty * period);
    PoseFn posing = [&](float u, float, Pose& pose) {
        Ctl c;
        c.foot.assign(b.legs.size(), Vec3{});
        for (std::size_t i = 0; i < b.legs.size(); ++i) {
            const Step st = step_at(u, diagonal_phase(i), kDuty);
            const float z = st.stance ? stride * (0.5f - st.s) : stride * (-0.5f + smooth(st.s));
            c.foot[i] = {0.0f, st.stance ? 0.0f : 0.12f * b.L * sin_t(0.5f * st.s), z};
        }
        const float strain = sin_t(2.0f * u);
        if (b.humanoid) {
            c.spine = lean + 1.5f * strain;
            c.head = -0.5f * lean;
            c.root.z = 0.1f * b.L * lean / 22.0f;
            c.spineRoll = 3.0f * sin_t(u);
            c.arms = true;
            for (int k = 0; k < 2; ++k) {
                c.elev[k] = 78.0f;
                c.bend[k] = 12.0f;
                c.out[k] = 6.0f;
            }
        } else {
            c.rootPitch = 0.4f * lean;
            c.neck = 1.2f * lean + strain;
            c.head = 0.3f * lean;
            c.spine = 0.2f * lean;
            c.tail = -8.0f + 3.0f * sin_t(u);
            c.root.z = 0.06f * b.L * lean / 22.0f;
        }
        pose_body(b, c, pose);
    };
    Anim3DClip clip = build_clip(rig, period, fps, true, posing);
    clip.groundSpeed = groundSpeed;
    for (std::size_t i = 0; i < b.legs.size(); ++i)
        add_stance_contact(clip, b.legs[i].name, diagonal_phase(i), kDuty, period);
    finish_clip(clip, "push", p, doc,
                std::format("push: a loop of {:.2f} s leaning {:.0f} degrees, one slow step of {:.2f} at {:.2f} per "
                            "second",
                            period, lean, stride, groundSpeed));
    return clip;
}

}  // namespace

void append_kinds_actions_b(std::vector<GenKind>& out) {
    auto param = [](const char* name, const char* doc, Json def, Json lo = Json(), Json hi = Json()) {
        return catalog_param(name, doc, std::move(def), std::move(lo), std::move(hi));
    };
    auto add = [&](const char* name, const char* doc, const char* templatesText, std::vector<std::string> templates,
                   Json params, std::function<Result<Anim3DClip>(const Rig3D&, const Json&)> make) {
        GenKind k;
        k.name = name;
        k.doc = doc;
        k.templatesText = templatesText;
        k.templates = std::move(templates);
        k.params = std::move(params);
        k.make = std::move(make);
        out.push_back(std::move(k));
    };
    Json wave = Json::array();
    wave.push_back(param("side", "The arm or wing that waves, l or r (the character's left is +X).", "r"));
    wave.push_back(param("waves",
                         "How many times the hand goes out and back. With loop true it is rounded to a whole number, "
                         "so the loop closes.",
                         3, 1, 20));
    wave.push_back(param("duration", "Seconds of the clip (of one loop when loop is true).", 2, 0.5, 20));
    wave.push_back(
        param("raise", "Humanoid: degrees the arm is raised (90 = forward, 180 = straight up).", 150, 90, 180));
    wave.push_back(
        param("amplitude", "Degrees the hand sways out and in (a bird's wing flaps by about the same).", 25, 5, 60));
    wave.push_back(param("loop",
                         "true: the clip is the waving alone and loops. false: the arm rises first, waves, and "
                         "lowers again, and the clip plays once.",
                         false));
    add("wave",
        "One arm raises and the hand waves; a bird flaps one wing. Feet planted by IK. A loop of the waving or a "
        "greeting that plays once.",
        "humanoid, bird", {"humanoid", "bird"}, wave,
        [](const Rig3D& rig, const Json& pr) { return make_wave(rig, pr); });
    Json climb = Json::array();
    climb.push_back(param("rung",
                          "Distance between two rungs, model units; 0.1 to 0.5 x leg (the leg is hip to ankle).",
                          "0.35 x leg", 0.02, 100));
    climb.push_back(param("period", "Seconds of one cycle: both hands and both feet move up to the next rung but one.",
                          1.6, 0.6, 6));
    add("climb",
        "A ladder or wall climb loop: hands and feet alternate on rungs with IK, in place. Contacts for the hands and "
        "feet while they hold a rung. generated.climbSpeed is the speed (model units per second) the game moves the "
        "entity up.",
        "humanoid", {"humanoid"}, climb, [](const Rig3D& rig, const Json& pr) { return make_climb(rig, pr); });
    Json sit = Json::array();
    sit.push_back(param("height",
                        "Height of the seat above the ground, model units; 0 to 0.8 x leg (a higher seat cannot be "
                        "reached with the feet planted). The hip joints end 0.1 x leg above it.",
                        "0.5 x leg", 0, 100));
    sit.push_back(param("lowering", "Seconds the body takes to lower onto the seat.", 1.2, 0.3, 5));
    sit.push_back(param("hold", "Seconds the clip keeps the seated pose, breathing slowly.", 1.5, 0.2, 30));
    sit.push_back(param("breath", "Degrees the spine moves with a slow breath while seated.", 1.5, 0, 10));
    sit.push_back(param("event", "Name of the clip event when the body reaches the seat; empty = none.", "seated"));
    add("sit",
        "Lowers onto a seat and holds: a humanoid sits with the feet planted and the hands on the knees, a quadruped "
        "on its haunches, a bird settles with its wings folded. Plays once and keeps the last pose.",
        "humanoid, quadruped, bird", {"humanoid", "quadruped", "bird"}, sit,
        [](const Rig3D& rig, const Json& pr) { return make_sit(rig, pr); });
    Json turn = Json::array();
    turn.push_back(param("angle",
                         "Degrees to turn: positive to the character's left, negative to the right (5 or more).", 90,
                         -180, 180));
    turn.push_back(param("duration", "Seconds of the turn.", 1, 0.4, 6));
    add("turn",
        "An in-place turn: the body yaws while the feet step around with IK, two steps of each foot, with contacts "
        "while they stand. generated.yaw is the angle the body has turned at the end, so the game can turn the entity "
        "to match when the clip ends.",
        "humanoid, quadruped, bird", {"humanoid", "quadruped", "bird"}, turn,
        [](const Rig3D& rig, const Json& pr) { return make_turn(rig, pr); });
    Json push = Json::array();
    push.push_back(param("lean", "Degrees the body leans into the push (a quadruped lowers its head).", 22, 0, 45));
    push.push_back(param("stride", "Length of the slow step, model units; 0.02 to 1 x leg.", "0.3 x leg", 0.01, 100));
    push.push_back(param("period", "Seconds of one cycle.", 1.6, 0.5, 8));
    add("push",
        "Leans into a push and drives with the legs: a humanoid with the hands forward at chest height, a quadruped "
        "with the head. A loop with a slow step; groundSpeed is the speed the feet go back, so the game moves the "
        "entity at it.",
        "humanoid, quadruped", {"humanoid", "quadruped"}, push,
        [](const Rig3D& rig, const Json& pr) { return make_push(rig, pr); });
}

}  // namespace fa::anim3d_gen_detail
