// Generator kinds, group A: actions of the whole body: jump, attack (chop, lunge), crouch, death and fall
// (anim3d_gen.h, docs/animation/ANIMATION_3D.md "Generators"). Each kind poses the body from a few control values
// (pelvis offset, spine, neck, arms, wings, foot offsets), and `pose_body` puts the feet back on the ground with the
// two-bone solver wherever the clip says they are planted, so a planted foot does not slide.
#include <algorithm>
#include <cmath>
#include <format>
#include <functional>
#include <initializer_list>
#include <utility>

#include "anim3d_gen_internal.h"

namespace fa::anim3d_gen_detail {

namespace {

// ----------------------------------------------------------------------------------------------------------- body ----
struct Leg {
    int a = -1, b = -1, c = -1;
    bool front = false;
    float poleSign = 1.0f;
    Vec3 restFoot{};
    float len = 0.0f;
    std::string name;
};

struct Body {
    const Rig3D* rig = nullptr;
    bool quad = false, bird = false, humanoid = false;
    int root = -1, head = -1;
    std::vector<int> spine, neck, tail;
    std::vector<Leg> legs;
    float L = 0.0f;  // the average leg length, hip to ankle
    float height = 0.0f;
    Vec3 rootRest{};
    float footZ = 0.0f;
    int arm[2][3]{{-1, -1, -1}, {-1, -1, -1}};  // per side (l, r): upper, lower, hand
};

const char* kinds_text(const char* kind) {
    for (const GenKind& k : gen_kinds())
        if (k.name == kind) return k.templatesText.c_str();
    return "";
}

// A rig of a template the kind cannot be made for: say which templates can (GenKind::templates).
Result<void> check_template(const Rig3D& rig, const char* kind) {
    for (const GenKind& k : gen_kinds()) {
        if (k.name != kind || k.templates.empty() || rig.templateName.empty()) continue;
        if (std::find(k.templates.begin(), k.templates.end(), rig.templateName) != k.templates.end()) return {};
        std::string others;
        for (const GenKind& o : gen_kinds()) {
            if (!o.templates.empty() &&
                std::find(o.templates.begin(), o.templates.end(), rig.templateName) == o.templates.end())
                continue;
            others += (others.empty() ? "" : ", ") + o.name;
        }
        return make_error(
            std::format("'{}' is made for {} rigs, but this rig is a {}", kind, k.templatesText, rig.templateName),
            std::format("Use {} on a rig baked from one of those templates. A {} rig can make: {}.", kind,
                        rig.templateName, others));
    }
    return {};
}

Result<Body> make_body(const Rig3D& rig, const char* kind) {
    if (auto r = check_template(rig, kind); !r) return r.error();
    const SkeletonAsset& sk = *rig.skeleton;
    Body b;
    b.rig = &rig;
    b.quad = rig.templateName == "quadruped";
    b.bird = rig.templateName == "bird";
    b.humanoid = !b.quad && !b.bird;
    b.root = rig.find_role("root", 0, "");
    if (b.root < 0)
        return make_error(std::format("{} needs a 'root' bone to move the body, and the rig has none", kind),
                          "Bake the model with rig.create: every template has a root.");
    b.head = rig.find_role("head", 0, "");
    b.spine = rig.chain("spine");
    b.neck = rig.chain("neck", "");
    b.tail = rig.chain("tail");
    auto add_leg = [&](const char* upper, const char* mid, const char* end, const std::string& side, bool front) {
        Leg l;
        l.a = first_of(rig, upper, side);
        l.b = first_of(rig, mid, side);
        l.c = first_of(rig, end, side);
        if (l.a < 0 || l.b < 0 || l.c < 0) return;
        if (sk.nodes[std::size_t(l.b)].parent != l.a || sk.nodes[std::size_t(l.c)].parent != l.b) return;
        l.front = front;
        l.poleSign = front ? -1.0f : 1.0f;
        l.restFoot = rig.rest_head(l.c);
        l.len = length(rig.rest_head(l.b) - rig.rest_head(l.a)) + length(l.restFoot - rig.rest_head(l.b));
        l.name = sk.nodes[std::size_t(l.c)].name;
        b.legs.push_back(l);
    };
    add_leg("thigh", "shin", "foot", "l", false);
    add_leg("thigh", "shin", "foot", "r", false);
    if (b.quad) {
        add_leg("arm_upper", "arm_lower", "hand", "l", true);
        add_leg("arm_upper", "arm_lower", "hand", "r", true);
    }
    if (b.legs.size() < 2)
        return make_error(std::format("{} needs legs: the rig {}has {} complete leg chain{} (thigh, shin, foot{})",
                                      kind, rig.templateName.empty() ? "" : "(a " + rig.templateName + ") ",
                                      b.legs.size(), b.legs.size() == 1 ? "" : "s",
                                      b.quad ? ", and arm_upper, arm_lower, hand for the front legs" : ""),
                          std::format("{} works on the {} templates; a tail or chain rig has no legs to plant.", kind,
                                      kinds_text(kind)));
    for (const Leg& l : b.legs) {
        b.L += l.len;
        b.footZ += l.restFoot.z;
    }
    b.L /= float(b.legs.size());
    b.footZ /= float(b.legs.size());
    if (b.L < 1e-3f) return make_error("the legs of the rig have no length", "Check the rig fit with rig.info.");
    for (int n : rig.bones) b.height = std::max(b.height, rig.rest_head(n).y);
    b.rootRest = rig.rest_head(b.root);
    for (int s = 0; s < 2; ++s) {
        const char* side = s == 0 ? "l" : "r";
        b.arm[s][0] = first_of(rig, "arm_upper", side);
        b.arm[s][1] = first_of(rig, "arm_lower", side);
        b.arm[s][2] = first_of(rig, "hand", side);
    }
    return b;
}

// What a clip asks of the body at one instant.
struct Ctl {
    Vec3 root{};  // the pelvis offset from rest; y is a wish the planted legs may lower
    float rootPitch = 0, rootRoll = 0;
    float spine = 0, spineYaw = 0, spineRoll = 0;  // degrees over the whole spine chain
    float neck = 0, head = 0, tail = 0;            // degrees over the neck chain, on the head, over the tail
    bool arms = false;  // humanoid arms: elevation (0 hanging, 90 forward, 180 up), elbow, outward
    float elev[2]{}, bend[2]{}, out[2]{8.0f, 8.0f};
    float wingOpen = 0, wingFold = 0;  // 0..1 from the rest wings towards open or folded
    bool plant = true;                 // legs reach their feet targets with the solver
    bool clampRoot = true;             // the pelvis never rises above what the planted legs reach
    std::vector<Vec3> foot;            // per leg: offset of the foot target from its rest position
};

float curve(float x, std::initializer_list<std::pair<float, float>> keys) {
    const auto* it = keys.begin();
    if (x <= it->first) return it->second;
    for (const auto* n = it + 1; n != keys.end(); ++it, ++n)
        if (x <= n->first) {
            const float s = (x - it->first) / (n->first - it->first);
            return it->second + (n->second - it->second) * smooth(s);
        }
    return (keys.end() - 1)->second;
}

void pose_body(const Body& b, const Ctl& c, Pose& pose) {
    const Rig3D& rig = *b.rig;
    const SkeletonAsset& sk = *rig.skeleton;
    set_euler(pose, b.root, {c.rootPitch, 0.0f, c.rootRoll});
    const float ns = float(std::max<std::size_t>(b.spine.size(), 1));
    for (int n : b.spine) set_euler(pose, n, {c.spine / ns, c.spineYaw / ns, c.spineRoll / ns});
    for (int n : b.neck) set_euler(pose, n, {c.neck / float(b.neck.size()), 0.0f, 0.0f});
    if (b.head >= 0) set_euler(pose, b.head, {c.head, 0.0f, 0.0f});
    for (int n : b.tail) set_euler(pose, n, {c.tail / float(b.tail.size()), 0.0f, 0.0f});
    pose.translation[std::size_t(b.root)] += Vec3{c.root.x, 0.0f, c.root.z};
    PoseFrame frame = pose_frame(sk, pose);
    auto foot_target = [&](std::size_t i) { return b.legs[i].restFoot + (i < c.foot.size() ? c.foot[i] : Vec3{}); };
    float dy = c.root.y;
    if (c.clampRoot && c.plant)
        for (std::size_t i = 0; i < b.legs.size(); ++i) {
            const Vec3 hip = frame.pos[std::size_t(b.legs[i].a)], tg = foot_target(i);
            const float hx = hip.x - tg.x, hz = hip.z - tg.z;
            const float reach =
                std::sqrt(std::max(0.985f * 0.985f * b.legs[i].len * b.legs[i].len - hx * hx - hz * hz, 0.0f));
            dy = std::min(dy, tg.y + reach - hip.y);
        }
    pose.translation[std::size_t(b.root)].y += dy;
    refresh_frame(sk, pose, frame);
    if (c.arms && b.humanoid)
        for (int s = 0; s < 2; ++s) {
            const int up = b.arm[s][0], low = b.arm[s][1], hand = b.arm[s][2];
            if (up < 0 || low < 0) continue;
            const float sgn = s == 0 ? 1.0f : -1.0f;
            const int parent = sk.nodes[std::size_t(up)].parent;
            const Quat pr = parent >= 0 ? frame.rot[std::size_t(parent)] : Quat{};
            const float outRad = radians(c.out[s]);
            auto dir = [&](float deg) {
                return pr.rotate(
                    normalize(Vec3{sgn * det::sin(outRad), -det::cos(radians(deg)), det::sin(radians(deg))}));
            };
            aim(rig, pose, frame, up, dir(c.elev[s]));
            aim(rig, pose, frame, low, dir(c.elev[s] + c.bend[s]));
            if (hand >= 0) aim(rig, pose, frame, hand, dir(c.elev[s] + c.bend[s]));
        }
    if (c.wingOpen > 0.0f || c.wingFold > 0.0f)
        for (int s = 0; s < 2; ++s) {
            const float sgn = s == 0 ? 1.0f : -1.0f;
            const Vec3 open = normalize(Vec3{sgn * 1.0f, 0.35f, -0.05f});
            const Vec3 fold = normalize(Vec3{sgn * 0.15f, -0.05f, -1.0f});
            for (int bone : b.arm[s]) {
                if (bone < 0 || length_sq(rig.axis[std::size_t(bone)]) < 0.5f) continue;
                const Vec3 rest = rig.axis[std::size_t(bone)];
                aim(rig, pose, frame, bone,
                    normalize(rest * (1.0f - c.wingOpen - c.wingFold) + open * c.wingOpen + fold * c.wingFold));
            }
        }
    if (!c.plant) return;
    for (std::size_t i = 0; i < b.legs.size(); ++i) {
        const Leg& l = b.legs[i];
        const Vec3 pole = frame.pos[std::size_t(l.a)] + Vec3{0, 0, l.poleSign};
        (void)solve_two_bone(sk, pose, l.a, l.b, l.c, foot_target(i), pole, 1.0f, Quat{});
        refresh_frame(sk, pose, frame);
    }
}

void add_contacts(Anim3DClip& clip, const Body& b, float from, float to) {
    for (const Leg& l : b.legs) {
        Anim3DContact c;
        c.bone = l.name;
        c.from = from;
        c.to = to;
        clip.contacts.push_back(c);
    }
}

void add_event(Anim3DClip& clip, const std::string& name, float t) {
    if (name.empty()) return;
    ClipEvent ev;
    ev.t = t;
    ev.name = name;
    clip.events.push_back(ev);
}

void finish_clip(Anim3DClip& clip, const char* kind, const Params& p, const std::string& doc, std::string summary) {
    std::stable_sort(clip.events.begin(), clip.events.end(),
                     [](const ClipEvent& a, const ClipEvent& e) { return a.t < e.t; });
    clip.doc = doc.empty() ? std::move(summary) : doc;
    clip.generated = Json::object();
    clip.generated["kind"] = kind;
    clip.generated["params"] = p.resolved;
}

// ----------------------------------------------------------------------------------------------------------- jump ----
Result<Anim3DClip> make_jump(const Rig3D& rig, const Json& paramsIn) {
    auto bodyR = make_body(rig, "jump");
    if (!bodyR) return bodyR.error();
    const Body& b = *bodyR;
    Params p(paramsIn);
    const float height = p.num("height", 0.5f * b.L, 0.02f * b.L, 4.0f * b.L);
    const float duration = p.num("duration", 1.1f, 0.6f, 5.0f);
    const float anticipation = p.num("anticipation", 0.25f, 0.05f, 1.0f);
    const float crouch = p.num("crouch", 0.25f * b.L, 0.0f, 0.6f * b.L);
    const float fps = p.num("fps", 30.0f, 4.0f, 120.0f);
    const std::string doc = p.str("doc", "");
    if (auto r = p.finish(); !r) return r.error();
    constexpr float kPush = 0.1f, kLand = 0.3f;  // seconds of take-off push and of landing recovery
    const float air = duration - anticipation - kPush - kLand;
    if (air < 0.1f)
        return make_error(
            std::format("duration {:.2f} s leaves {:.2f} s in the air after the anticipation ({:.2f} s), the push "
                        "({:.1f} s) and the landing ({:.1f} s)",
                        duration, air, anticipation, kPush, kLand),
            std::format("Use a duration of at least {:.2f} s, or a shorter anticipation.",
                        anticipation + kPush + kLand + 0.1f));
    const float tOff = anticipation + kPush, tLand = tOff + air;
    const float tuck = 0.15f * b.L;
    PoseFn posing = [&](float, float t, Pose& pose) {
        Ctl c;
        c.foot.assign(b.legs.size(), Vec3{});
        c.arms = b.humanoid;
        float dy = 0.0f;
        if (t < tOff) {
            dy = curve(t, {{0.0f, 0.0f}, {anticipation, -crouch}, {tOff, 0.0f}});
        } else if (t < tLand) {
            const float s = (t - tOff) / air;
            dy = 4.0f * height * s * (1.0f - s);
            for (Vec3& f : c.foot) f.y = dy + tuck * sin_t(0.5f * s);
            c.clampRoot = false;
        } else {
            dy = -0.8f * crouch * sin_t(0.5f * (t - tLand) / kLand);
        }
        c.root.y = dy;
        c.spine = curve(t, {{0.0f, 0.0f}, {anticipation, 12.0f}, {tOff, -4.0f}, {tLand, 6.0f}, {duration, 0.0f}});
        c.neck = -0.5f * c.spine;
        const float armElev =
            curve(t, {{0.0f, 0.0f}, {anticipation, -35.0f}, {tOff, 110.0f}, {tLand, 60.0f}, {duration, 0.0f}});
        for (int s = 0; s < 2; ++s) {
            c.elev[s] = armElev;
            c.bend[s] = curve(t, {{0.0f, 0.0f}, {tOff, 10.0f}, {tLand, 25.0f}, {duration, 0.0f}});
        }
        if (b.bird)
            c.wingOpen =
                curve(t, {{0.0f, 0.0f}, {tOff, 0.0f}, {tOff + 0.4f * air, 0.9f}, {tLand, 0.5f}, {duration, 0.0f}});
        c.tail = curve(t, {{0.0f, 0.0f}, {tOff, -10.0f}, {tLand, 10.0f}, {duration, 0.0f}});
        pose_body(b, c, pose);
    };
    Anim3DClip clip = build_clip(rig, duration, fps, false, posing);
    add_contacts(clip, b, 0.0f, tOff);
    add_contacts(clip, b, tLand, duration);
    add_event(clip, "takeoff", tOff);
    add_event(clip, "land", tLand);
    finish_clip(clip, "jump", p, doc,
                std::format("jump: {:.2f} high, {:.2f} s in the air, takes off at {:.2f} s and lands at {:.2f} s",
                            height, air, tOff, tLand));
    return clip;
}

// ---------------------------------------------------------------------------------------------------------- attack ----
Result<Anim3DClip> make_attack(const Rig3D& rig, const Json& paramsIn) {
    auto bodyR = make_body(rig, "attack");
    if (!bodyR) return bodyR.error();
    const Body& b = *bodyR;
    Params p(paramsIn);
    const std::string variantIn = p.str("variant", "auto", {"auto", "chop", "lunge"});
    const float reach = p.num("reach", 1.0f, 0.3f, 2.0f);
    const float speed = p.num("speed", 1.0f, 0.4f, 3.0f);
    const std::string side = p.str("side", "r", {"l", "r"});
    const std::string event = p.str("event", "hit");
    const float fps = p.num("fps", 30.0f, 4.0f, 120.0f);
    const std::string doc = p.str("doc", "");
    if (auto r = p.finish(); !r) return r.error();
    const std::string variant = variantIn == "auto" ? (b.humanoid ? "chop" : "lunge") : variantIn;
    if (variant == "chop" && !b.humanoid)
        return make_error(
            std::format("the chop is an overhead strike of an arm, and this rig is a {} with no arms to raise",
                        rig.templateName),
            "Use variant \"lunge\" (a bite or peck: the body reaches forward and the head snaps down), or a "
            "humanoid rig for the chop.");
    const int s = side == "l" ? 0 : 1;
    if (b.humanoid && (b.arm[s][0] < 0 || b.arm[s][1] < 0))
        return make_error(std::format("the {} arm of the rig is incomplete (arm_upper and arm_lower)",
                                      side == "l" ? "left" : "right"),
                          "Bake the rig with the humanoid template, or use the other arm: {\"side\": \"" +
                              std::string(side == "l" ? "r" : "l") + "\"}.");
    const float sgn = s == 0 ? 1.0f : -1.0f;
    const float duration = (variant == "chop" ? 0.55f : 0.6f) / speed;
    const float tHit = 0.5f * duration;
    const float L = b.L;
    PoseFn posing = [&](float u, float, Pose& pose) {
        Ctl c;
        c.foot.assign(b.legs.size(), Vec3{});
        const int o = 1 - s;
        if (b.humanoid && variant == "chop") {
            c.arms = true;
            c.elev[s] = curve(u, {{0.0f, 0.0f}, {0.25f, 165.0f}, {0.5f, 25.0f}, {1.0f, 0.0f}});
            c.bend[s] = curve(u, {{0.0f, 0.0f}, {0.25f, 35.0f}, {0.5f, 5.0f}, {1.0f, 0.0f}});
            c.elev[o] = curve(u, {{0.0f, 0.0f}, {0.25f, -15.0f}, {0.5f, 30.0f}, {1.0f, 0.0f}});
            c.bend[o] = curve(u, {{0.0f, 0.0f}, {0.5f, 25.0f}, {1.0f, 0.0f}});
            c.spine = curve(u, {{0.0f, 0.0f}, {0.25f, -12.0f}, {0.5f, 20.0f * reach}, {1.0f, 0.0f}});
            c.spineYaw = sgn * curve(u, {{0.0f, 0.0f}, {0.25f, 14.0f}, {0.5f, -14.0f}, {1.0f, 0.0f}});
            c.root.z = curve(u, {{0.0f, 0.0f}, {0.25f, -0.03f * L}, {0.5f, 0.08f * L * reach}, {1.0f, 0.0f}});
            c.root.y = curve(u, {{0.0f, 0.0f}, {0.25f, 0.0f}, {0.5f, -0.08f * L * reach}, {1.0f, 0.0f}});
            c.head = -0.4f * c.spine;
        } else if (b.humanoid) {
            c.arms = true;
            c.elev[s] = curve(u, {{0.0f, 0.0f}, {0.25f, -20.0f}, {0.5f, 92.0f}, {1.0f, 0.0f}});
            c.bend[s] = curve(u, {{0.0f, 0.0f}, {0.25f, 100.0f}, {0.5f, 0.0f}, {1.0f, 0.0f}});
            c.elev[o] = curve(u, {{0.0f, 0.0f}, {0.25f, 20.0f}, {0.5f, -15.0f}, {1.0f, 0.0f}});
            c.bend[o] = curve(u, {{0.0f, 0.0f}, {0.25f, 40.0f}, {0.5f, 10.0f}, {1.0f, 0.0f}});
            c.spine = curve(u, {{0.0f, 0.0f}, {0.25f, -8.0f}, {0.5f, 15.0f * reach}, {1.0f, 0.0f}});
            c.spineYaw = sgn * curve(u, {{0.0f, 0.0f}, {0.25f, -10.0f}, {0.5f, 10.0f}, {1.0f, 0.0f}});
            c.root.z = curve(u, {{0.0f, 0.0f}, {0.25f, -0.05f * L}, {0.5f, 0.2f * L * reach}, {1.0f, 0.0f}});
            c.root.y = curve(u, {{0.0f, 0.0f}, {0.5f, -0.05f * L}, {1.0f, 0.0f}});
            c.head = -0.4f * c.spine;
        } else {  // lunge of a quadruped or a bird: rear back, reach forward, the head snaps down
            c.spine = curve(u, {{0.0f, 0.0f}, {0.25f, -20.0f}, {0.5f, 16.0f * reach}, {1.0f, 0.0f}});
            c.neck = curve(u, {{0.0f, 0.0f}, {0.25f, -25.0f}, {0.5f, 43.0f * reach}, {1.0f, 0.0f}});
            c.head = curve(u, {{0.0f, 0.0f}, {0.25f, -25.0f}, {0.5f, 40.0f * reach}, {1.0f, 0.0f}});
            c.tail = curve(u, {{0.0f, 0.0f}, {0.25f, -8.0f}, {0.5f, 10.0f}, {1.0f, 0.0f}});
            c.root.z = curve(u, {{0.0f, 0.0f}, {0.25f, -0.08f * L}, {0.5f, 0.25f * L * reach}, {1.0f, 0.0f}});
            c.root.y = curve(u, {{0.0f, 0.0f}, {0.25f, 0.0f}, {0.5f, -0.06f * L}, {1.0f, 0.0f}});
        }
        pose_body(b, c, pose);
    };
    Anim3DClip clip = build_clip(rig, duration, fps, false, posing);
    add_contacts(clip, b, 0.0f, duration);
    if (!event.empty()) {
        ClipEvent ev;
        ev.t = tHit;
        ev.name = event;
        ev.data = Json::object();
        ev.data["variant"] = variant;
        clip.events.push_back(ev);
    }
    finish_clip(clip, "attack", p, doc,
                std::format("attack ({}): strikes at {:.2f} s of {:.2f} s", variant, tHit, duration));
    return clip;
}

// ---------------------------------------------------------------------------------------------------------- crouch ----
Result<Anim3DClip> make_crouch(const Rig3D& rig, const Json& paramsIn) {
    auto bodyR = make_body(rig, "crouch");
    if (!bodyR) return bodyR.error();
    const Body& b = *bodyR;
    Params p(paramsIn);
    const float hold = p.num("duration", 1.5f, 0.3f, 30.0f);
    const float lowering = p.num("lowering", 0.0f, 0.0f, 2.0f);
    const float depth = p.num("depth", 0.3f * b.L, 0.0f, 0.7f * b.L);
    const float lean = p.num("lean", 12.0f, -30.0f, 45.0f);
    const float breath = p.num("breath", 1.5f, 0.0f, 10.0f);
    const float fps = p.num("fps", 30.0f, 4.0f, 120.0f);
    const std::string doc = p.str("doc", "");
    if (auto r = p.finish(); !r) return r.error();
    const float duration = lowering + hold;
    const bool loop = lowering <= 0.0f;
    PoseFn posing = [&](float u, float t, Pose& pose) {
        const float s = loop ? 1.0f : smooth(t / lowering);
        const float br = sin_t(u) * s;
        Ctl c;
        c.foot.assign(b.legs.size(), Vec3{});
        c.root.y = -depth * s * (1.0f + 0.03f * br);
        c.arms = b.humanoid;
        if (b.humanoid) {
            c.spine = lean * s + breath * br;
            c.head = -0.3f * lean * s;
            for (int k = 0; k < 2; ++k) {
                c.elev[k] = 25.0f * s;
                c.bend[k] = 30.0f * s;
            }
        } else {
            c.spine = 0.3f * lean * s + 0.5f * breath * br;
            c.neck = 0.6f * lean * s;
            c.tail = -10.0f * s;
        }
        pose_body(b, c, pose);
    };
    Anim3DClip clip = build_clip(rig, duration, fps, loop, posing);
    add_contacts(clip, b, 0.0f, duration);
    finish_clip(clip, "crouch", p, doc,
                std::format("crouch: {:.2f} down, {}", depth,
                            loop ? "a loop of the held pose" : std::format("lowers in {:.2f} s and holds", lowering)));
    return clip;
}

// ----------------------------------------------------------------------------------------------------------- death ----
Result<Anim3DClip> make_death(const Rig3D& rig, const Json& paramsIn) {
    auto bodyR = make_body(rig, "death");
    if (!bodyR) return bodyR.error();
    const Body& b = *bodyR;
    Params p(paramsIn);
    const std::string dirIn = p.str("direction", "auto", {"auto", "forward", "backward", "left", "right"});
    const float duration = p.num("duration", 1.4f, 0.4f, 6.0f);
    const float lie = p.num("lieHeight", 0.04f * b.height, 0.0f, std::max(b.height, 0.1f));
    const std::string event = p.str("event", "impact");
    const float fps = p.num("fps", 30.0f, 4.0f, 120.0f);
    const std::string doc = p.str("doc", "");
    if (auto r = p.finish(); !r) return r.error();
    const std::string dir = dirIn == "auto" ? (b.humanoid ? "forward" : "left") : dirIn;
    if (!b.humanoid && (dir == "forward" || dir == "backward"))
        return make_error(
            std::format("a {} falls over on its side, so direction \"{}\" does not fit it", rig.templateName, dir),
            "Use direction \"left\" or \"right\" (or \"auto\").");
    const float tb = 0.3f * duration, tf = 0.8f * duration;
    const float sgnLean = dir == "forward" ? 1.0f : dir == "backward" ? -1.0f : 0.0f;
    const Vec3 pivot = (dir == "forward" || dir == "backward") ? Vec3{b.rootRest.x, 0.0f, b.footZ}
                                                               : Vec3{b.rootRest.x, 0.0f, b.rootRest.z};
    // The body tips about this axis through the pivot: +X pitches +Y towards +Z (forward); about Z a negative angle tips it to +X (left).
    const Vec3 axis = (dir == "forward" || dir == "backward") ? Vec3{1, 0, 0} : Vec3{0, 0, 1};
    const float axisSign = (dir == "forward" || dir == "right") ? 1.0f : -1.0f;
    PoseFn posing = [&](float, float t, Pose& pose) {
        const float bk = smooth(t / tb);
        Ctl c;
        c.foot.assign(b.legs.size(), Vec3{});
        c.root.y = -0.3f * b.L * bk;
        c.spine = 15.0f * sgnLean * bk;
        c.spineRoll = dir == "left" ? -10.0f * bk : dir == "right" ? 10.0f * bk : 0.0f;
        c.neck = 0.0f;
        c.arms = b.humanoid;
        for (int k = 0; k < 2; ++k) {
            c.elev[k] = 20.0f * bk;
            c.bend[k] = 20.0f * bk;
            c.out[k] = 8.0f + (sgnLean != 0.0f ? 25.0f : 0.0f) * bk;
        }
        if (b.bird) c.wingFold = bk;
        pose_body(b, c, pose);
        const float w = clamp((t - tb) / (tf - tb), 0.0f, 1.0f);
        if (w <= 0.0f) return;
        const float theta = 90.0f * w * w;
        const Quat q = Quat::axis_angle_deg(axis, axisSign * theta);
        const Vec3 rootPos = pose_frame(*rig.skeleton, pose).pos[std::size_t(b.root)];
        const Vec3 moved = pivot + q.rotate(rootPos - pivot);
        pose.translation[std::size_t(b.root)] += moved - rootPos;
        pose.rotation[std::size_t(b.root)] = q * pose.rotation[std::size_t(b.root)];
        // Ground clamp, blended in as the body goes over.
        const PoseFrame fr = pose_frame(*rig.skeleton, pose);
        float low = 1e9f;
        for (int n : rig.bones) low = std::min(low, fr.pos[std::size_t(n)].y);
        pose.translation[std::size_t(b.root)].y += (lie - low) * w * w;
    };
    Anim3DClip clip = build_clip(rig, duration, fps, false, posing);
    add_event(clip, event, tf);
    finish_clip(clip, "death", p, doc, std::format("death: collapses {} and lies still from {:.2f} s", dir, tf));
    return clip;
}

// ------------------------------------------------------------------------------------------------------------ fall ----
Result<Anim3DClip> make_fall(const Rig3D& rig, const Json& paramsIn) {
    auto bodyR = make_body(rig, "fall");
    if (!bodyR) return bodyR.error();
    const Body& b = *bodyR;
    Params p(paramsIn);
    const float period = p.num("period", 1.0f, 0.2f, 10.0f);
    const float flail = p.num("flail", 15.0f, 0.0f, 60.0f);
    const float armRaise = p.num("armRaise", 150.0f, 0.0f, 180.0f);
    const float tilt = p.num("tilt", 8.0f, -45.0f, 45.0f);
    const float fps = p.num("fps", 30.0f, 4.0f, 120.0f);
    const std::string doc = p.str("doc", "");
    if (auto r = p.finish(); !r) return r.error();
    PoseFn posing = [&](float u, float, Pose& pose) {
        Ctl c;
        c.plant = false;
        c.rootPitch = tilt;
        c.spine = 0.3f * flail * sin_t(u);
        c.neck = -0.3f * tilt + 0.2f * flail * sin_t(u - 0.2f);
        c.head = -10.0f;
        c.tail = 0.5f * flail * sin_t(u - 0.15f);
        c.arms = b.humanoid;
        for (int k = 0; k < 2; ++k) {
            const float ph = 0.5f * float(k);
            c.elev[k] = armRaise + flail * sin_t(u + ph);
            c.bend[k] = 20.0f + 0.5f * flail * sin_t(u + ph + 0.25f);
            c.out[k] = 25.0f + 0.5f * flail;
        }
        if (b.bird) c.wingOpen = 0.8f + 0.2f * sin_t(2.0f * u);
        pose_body(b, c, pose);
        for (std::size_t i = 0; i < b.legs.size(); ++i) {
            const Leg& l = b.legs[i];
            const float ph = 0.5f * float(i % 2) + (l.front ? 0.25f : 0.0f);
            const float side = i % 2 == 0 ? 1.0f : -1.0f;
            set_euler(pose, l.a, {-20.0f + flail * sin_t(u + ph), 0.0f, side * 8.0f});
            set_euler(pose, l.b, {35.0f + 0.5f * flail * sin_t(u + ph + 0.25f), 0.0f, 0.0f});
            set_euler(pose, l.c, {10.0f, 0.0f, 0.0f});
        }
    };
    Anim3DClip clip = build_clip(rig, period, fps, true, posing);
    finish_clip(clip, "fall", p, doc,
                std::format("fall: an airborne loop of {:.2f} s, limbs flailing {:.0f} degrees", period, flail));
    return clip;
}

}  // namespace

void append_kinds_actions_a(std::vector<GenKind>& out) {
    auto param = [](const char* name, const char* doc, Json def, Json lo = Json(), Json hi = Json()) {
        return catalog_param(name, doc, std::move(def), std::move(lo), std::move(hi));
    };
    auto add = [&](const char* name, const char* doc, Json params,
                   std::function<Result<Anim3DClip>(const Rig3D&, const Json&)> make) {
        GenKind k;
        k.name = name;
        k.doc = doc;
        k.templatesText = "humanoid, quadruped, bird";
        k.templates = {"humanoid", "quadruped", "bird"};
        k.params = std::move(params);
        k.make = std::move(make);
        out.push_back(std::move(k));
    };
    Json jump = Json::array();
    jump.push_back(
        param("height", "How high the pelvis rises at the top of the arc, model units.", "0.5 x leg", 0.02, 100));
    jump.push_back(param(
        "duration", "Seconds of the whole jump: anticipation, 0.1 s push, the arc in the air and 0.3 s of landing.",
        1.1, 0.6, 5));
    jump.push_back(param("anticipation", "Seconds of the crouch before the take-off.", 0.25, 0.05, 1));
    jump.push_back(param("crouch", "How far the pelvis sinks in the anticipation and the landing, model units.",
                         "0.25 x leg", 0, 100));
    add("jump",
        "A jump in place: crouch, take-off, an arc in the air, a landing with the feet planted by IK. Events takeoff "
        "and "
        "land; contacts before the take-off and after the landing. Plays once.",
        jump, [](const Rig3D& rig, const Json& p) { return make_jump(rig, p); });
    Json attack = Json::array();
    attack.push_back(
        param("variant",
              "chop: an arm rises and comes down (an overhead strike, humanoid). lunge: the body reaches "
              "forward and the head snaps down (a bite or peck; a humanoid thrusts an arm). auto: chop for "
              "a humanoid, lunge for a quadruped or bird.",
              "auto"));
    attack.push_back(param(
        "reach", "How far the body commits to the strike (lean, step forward, head snap); 1 = normal.", 1, 0.3, 2));
    attack.push_back(
        param("speed", "Playback speed of the strike: 2 makes it twice as fast (half the duration).", 1, 0.4, 3));
    attack.push_back(param("side", "Humanoid: the striking arm, l or r.", "r"));
    attack.push_back(
        param("event", "Name of the clip event at the strike frame, with data {variant}; empty = none.", "hit"));
    add("attack",
        "An attack that plays once with the feet planted: a chop (humanoid arm, overhead) or a lunge (a quadruped's or "
        "bird's bite, a humanoid's thrust). The event fires at the strike frame, half way through.",
        attack, [](const Rig3D& rig, const Json& p) { return make_attack(rig, p); });
    Json crouch = Json::array();
    crouch.push_back(param("duration", "Seconds of the held pose.", 1.5, 0.3, 30));
    crouch.push_back(
        param("lowering",
              "Seconds the clip takes to go down first. 0 = a loop of the held pose; above 0 the clip plays "
              "once and holds its last pose.",
              0, 0, 2));
    crouch.push_back(param("depth", "How far the pelvis sinks, model units.", "0.3 x leg", 0, 100));
    crouch.push_back(param("lean", "Degrees the body leans forward (a quadruped lowers its neck).", 12, -30, 45));
    crouch.push_back(param("breath", "Degrees the spine moves with a slow breath while held.", 1.5, 0, 10));
    add("crouch", "Down and hold with the feet planted by IK, breathing slowly.", crouch,
        [](const Rig3D& rig, const Json& p) { return make_crouch(rig, p); });
    Json death = Json::array();
    death.push_back(param("direction",
                          "Where the body falls: forward, backward (humanoid), left or right (character's left is +X). "
                          "auto: forward for a humanoid, left for a quadruped or bird, which fall on their side.",
                          "auto"));
    death.push_back(param("duration", "Seconds from the first buckle to the end of the clip.", 1.4, 0.4, 6));
    death.push_back(param("lieHeight", "Height of the lowest bone above the ground (y = 0) when it lies, model units.",
                          "0.04 x the height of the rig", 0, 100));
    death.push_back(param(
        "event", "Name of the clip event when the body reaches the ground (0.8 of the clip); empty = none.", "impact"));
    add("death",
        "Collapse to the ground: the knees buckle, the body tips over and ends lying on the ground plane. A bird folds "
        "its "
        "wings. Plays once and keeps the last pose.",
        death, [](const Rig3D& rig, const Json& p) { return make_death(rig, p); });
    Json fall = Json::array();
    fall.push_back(param("period", "Seconds of the loop.", 1, 0.2, 10));
    fall.push_back(param("flail", "Degrees the limbs swing about their pose.", 15, 0, 60));
    fall.push_back(param("armRaise", "Humanoid: degrees the arms are raised (180 = straight up).", 150, 0, 180));
    fall.push_back(param("tilt", "Degrees the body leans forward.", 8, -45, 45));
    add("fall", "An airborne loop: the limbs flail softly, the arms go up (humanoid), the wings open (bird).", fall,
        [](const Rig3D& rig, const Json& p) { return make_fall(rig, p); });
}

}  // namespace fa::anim3d_gen_detail
