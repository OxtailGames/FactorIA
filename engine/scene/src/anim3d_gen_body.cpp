// The body model of the action kinds (anim3d_gen_body.h).
#include "anim3d_gen_body.h"

#include <algorithm>
#include <format>

namespace fa::anim3d_gen_detail {

namespace {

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
}  // namespace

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
        l.left = side == "l";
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

void pose_body(const Body& b, const Ctl& c, Pose& pose) {
    const Rig3D& rig = *b.rig;
    const SkeletonAsset& sk = *rig.skeleton;
    set_euler(pose, b.root, {c.rootPitch, c.rootYaw, c.rootRoll});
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
        const Quat endRot = i < c.footYaw.size() ? Quat::axis_angle_deg(Vec3{0.0f, 1.0f, 0.0f}, c.footYaw[i]) : Quat{};
        (void)solve_two_bone(sk, pose, l.a, l.b, l.c, foot_target(i), pole, 1.0f, endRot);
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

}  // namespace fa::anim3d_gen_detail
