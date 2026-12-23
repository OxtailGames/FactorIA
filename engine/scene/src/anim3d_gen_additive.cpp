// The additive kinds: small motions made to be layered over another clip (docs/animation/ANIMATION_3D_LAYERS.md). Their
// keys are differences from the rest pose, which is what a rest-relative key already is, so the clip is marked additive.
#include "anim3d_gen_internal.h"

namespace fa::anim3d_gen_detail {
namespace {

// The bones above the waist these kinds turn.
struct Torso {
    std::vector<int> spine, neck;  // neck: the neck chain and then the head
};

Torso torso_of(const Rig3D& rig) {
    Torso t;
    t.spine = rig.chain("spine");
    t.neck = rig.chain("neck", "");
    if (const int head = rig.find_role("head", 0, ""); head >= 0) t.neck.push_back(head);
    return t;
}

Error no_torso(const char* kind) {
    return make_error(std::format("{} turns the spine, the neck or the head, and the rig has none of them", kind),
                      "Use the humanoid, quadruped or bird template.");
}

// `total` degrees spread evenly over `chain`.
void spread(Pose& pose, const std::vector<int>& chain, Vec3 total) {
    for (const int node : chain) set_euler(pose, node, total * (1.0f / float(chain.size())));
}

// Up fast (at `attack`, 0..1 of the clip), then back to nothing.
float burst(float u, float attack) {
    if (u <= attack) {
        const float a = u / attack;
        return 1.0f - (1.0f - a) * (1.0f - a);
    }
    return 1.0f - smooth((u - attack) / (1.0f - attack));
}

Anim3DClip finish_additive(Anim3DClip clip, const char* kind, const Params& p, const std::string& doc,
                           std::string summary, const std::string& event = {}) {
    if (!event.empty()) {
        ClipEvent ev;
        ev.name = event;
        clip.events.push_back(ev);
    }
    clip.doc = doc.empty() ? std::move(summary) : doc;
    clip.additive = Json::object({{"reference", "rest"}});
    clip.generated = Json::object();
    clip.generated["kind"] = kind;
    clip.generated["params"] = p.resolved;
    return clip;
}

Result<Anim3DClip> make_breathe(const Rig3D& rig, const Json& paramsIn) {
    const Torso torso = torso_of(rig);
    if (torso.spine.empty() && torso.neck.empty()) return no_torso("breathe");
    Params p(paramsIn);
    const float duration = p.num("duration", 3.5f, 0.5f, 60.0f);
    const float breaths = p.num("breaths", 1.0f, 1.0f, 30.0f);
    const float amount = p.num("amount", 3.0f, 0.0f, 30.0f);
    const float shoulders = p.num("shoulders", 1.5f, 0.0f, 20.0f);
    const float fps = p.num("fps", 30.0f, 4.0f, 120.0f);
    const std::string doc = p.str("doc", "");
    if (auto r = p.finish(); !r) return r.error();
    const int nb = int(std::round(breaths));
    PoseFn posing = [&](float u, float, Pose& pose) {
        const float in = 0.5f - 0.5f * cos_t(u * float(nb));  // 0 = the base pose, 1 = a full breath
        spread(pose, torso.spine, {-amount * in, 0.0f, 0.0f});
        spread(pose, torso.neck, {amount * 0.8f * in, 0.0f, 0.0f});  // the head stays where it looked
        for (const char* side : {"l", "r"})
            if (const int clavicle = first_of(rig, "clavicle", side); clavicle >= 0)
                set_euler(pose, clavicle, {0.0f, 0.0f, (side[0] == 'l' ? 1.0f : -1.0f) * shoulders * in});
    };
    return finish_additive(
        build_clip(rig, duration, fps, true, posing), "breathe", p, doc,
        std::format("breathing to layer: {} breath{} in {:.1f} s", nb, nb == 1 ? "" : "s", duration));
}

Result<Anim3DClip> make_flinch(const Rig3D& rig, const Json& paramsIn) {
    const Torso torso = torso_of(rig);
    if (torso.spine.empty() && torso.neck.empty()) return no_torso("flinch");
    Params p(paramsIn);
    const float duration = p.num("duration", 0.35f, 0.1f, 3.0f);
    const float strength = p.num("strength", 12.0f, 0.0f, 60.0f);
    const float from = p.num("fromAngle", 0.0f, -180.0f, 180.0f);
    const float attack = p.num("attack", 0.25f, 0.05f, 0.8f);
    const float fps = p.num("fps", 30.0f, 4.0f, 120.0f);
    const std::string event = p.str("event", "");
    const std::string doc = p.str("doc", "");
    if (auto r = p.finish(); !r) return r.error();
    const float sa = det::sin(radians(from)), ca = det::cos(radians(from));
    PoseFn posing = [&](float u, float, Pose& pose) {
        const float f = u >= 1.0f ? 0.0f : burst(u, attack);
        // Away from the side it comes from: 0 = the front (+Z), 90 = the character's left (+X).
        spread(pose, torso.spine, {-strength * ca * f, 0.0f, strength * sa * f});
        spread(pose, torso.neck, {-strength * ca * f * 0.6f, -strength * sa * f * 0.8f, strength * sa * f * 0.4f});
        for (const char* side : {"l", "r"})
            if (const int clavicle = first_of(rig, "clavicle", side); clavicle >= 0)
                set_euler(pose, clavicle, {0.0f, 0.0f, (side[0] == 'l' ? 1.0f : -1.0f) * strength * 0.5f * f});
    };
    return finish_additive(build_clip(rig, duration, fps, false, posing), "flinch", p, doc,
                           std::format("flinch to layer, from {:.0f} degrees", from), event);
}

Result<Anim3DClip> make_recoil(const Rig3D& rig, const Json& paramsIn) {
    Params p(paramsIn);
    const float duration = p.num("duration", 0.25f, 0.05f, 3.0f);
    const float strength = p.num("strength", 12.0f, 0.0f, 60.0f);
    const std::string side = p.str("side", "r", {"l", "r", "both"});
    const float attack = p.num("attack", 0.15f, 0.02f, 0.8f);
    const float fps = p.num("fps", 60.0f, 4.0f, 120.0f);
    const std::string event = p.str("event", "");
    const std::string doc = p.str("doc", "");
    if (auto r = p.finish(); !r) return r.error();
    std::vector<std::string> sides;
    if (side != "r") sides.push_back("l");
    if (side != "l") sides.push_back("r");
    for (const std::string& s : sides)
        if (first_of(rig, "arm_upper", s) < 0)
            return make_error(std::format("recoil kicks an arm, and the rig has no '{}' upper arm", s),
                              "Use a humanoid rig, or the side the rig has.");
    const Torso torso = torso_of(rig);
    PoseFn posing = [&](float u, float, Pose& pose) {
        const float f = u >= 1.0f ? 0.0f : burst(u, attack);
        // Turns about the model's right axis: an arm that aims forward kicks up (layer it with "space": "model").
        spread(pose, torso.spine, {-strength * 0.25f * f, 0.0f, 0.0f});
        spread(pose, torso.neck, {strength * 0.2f * f, 0.0f, 0.0f});
        for (const std::string& s : sides) {
            if (const int upper = first_of(rig, "arm_upper", s); upper >= 0)
                set_euler(pose, upper, {-strength * f, 0.0f, 0.0f});
            if (const int lower = first_of(rig, "arm_lower", s); lower >= 0)
                set_euler(pose, lower, {-strength * 0.6f * f, 0.0f, 0.0f});
        }
    };
    return finish_additive(build_clip(rig, duration, fps, false, posing), "recoil", p, doc,
                           std::format("recoil to layer: {} arm{}, {:.0f} degrees",
                                       side == "both" ? "both"
                                       : side == "l"  ? "left"
                                                      : "right",
                                       side == "both" ? "s" : "", strength),
                           event);
}

Result<Anim3DClip> make_lean(const Rig3D& rig, const Json& paramsIn) {
    const Torso torso = torso_of(rig);
    if (torso.spine.empty())
        return make_error("lean bends the spine, and the rig has none",
                          "Use the humanoid, quadruped or bird template.");
    Params p(paramsIn);
    const float angle = p.num("angle", 15.0f, 0.0f, 60.0f);
    const float direction = p.num("direction", 90.0f, -180.0f, 180.0f);
    const bool level = p.flag("levelHead", true);
    const float fps = p.num("fps", 30.0f, 4.0f, 120.0f);
    const std::string doc = p.str("doc", "");
    if (auto r = p.finish(); !r) return r.error();
    // 0 = forward (+Z), 90 = the character's left (+X).
    const float pitch = angle * det::cos(radians(direction)), roll = -angle * det::sin(radians(direction));
    PoseFn posing = [&](float, float, Pose& pose) {
        spread(pose, torso.spine, {pitch, 0.0f, roll});
        if (level) spread(pose, torso.neck, {-pitch * 0.7f, 0.0f, -roll * 0.7f});
    };
    return finish_additive(build_clip(rig, 1.0f, fps, true, posing), "lean", p, doc,
                           std::format("lean to layer: {:.0f} degrees towards {:.0f}", angle, direction));
}

}  // namespace

void append_kinds_additive(std::vector<GenKind>& out) {
    auto add = [&](const char* name, const char* doc, Json params,
                   std::function<Result<Anim3DClip>(const Rig3D&, const Json&)> make) {
        GenKind k;
        k.name = name;
        k.doc = doc;
        k.templatesText = "any rig with those bones";
        k.params = std::move(params);
        k.make = std::move(make);
        out.push_back(std::move(k));
    };
    auto param = [](const char* name, const char* doc, Json def, Json lo = Json(), Json hi = Json()) {
        return catalog_param(name, doc, std::move(def), std::move(lo), std::move(hi));
    };
    const Json event = param("event", "Name of a clip event at the start; empty = none.", "");

    add("breathe", "Additive: a breathing chest and shoulders, to layer over any stance.",
        Json::array({param("duration", "Seconds of the loop.", 3.5, 0.5, 60),
                     param("breaths", "Breaths in the loop.", 1, 1, 30),
                     param("amount", "Degrees the chest opens.", 3, 0, 30),
                     param("shoulders", "Degrees the shoulders rise.", 1.5, 0, 20)}),
        make_breathe);
    add("flinch",
        "Additive: a quick start away from a side, without moving the feet or the root (hit is the full body).",
        Json::array({param("duration", "Seconds.", 0.35, 0.1, 3), param("strength", "Degrees of the torso.", 12, 0, 60),
                     param("fromAngle", "Where it comes from: 0 the front, 90 the character's left.", 0, -180, 180),
                     param("attack", "Fraction of the clip up to the peak.", 0.25, 0.05, 0.8), event}),
        make_flinch);
    add("recoil", "Additive: the kick of a shot in the arms and chest. Layer it with \"space\": \"model\".",
        Json::array({param("duration", "Seconds.", 0.25, 0.05, 3), param("strength", "Degrees of the arm.", 12, 0, 60),
                     param("side", "The arm that kicks: \"l\", \"r\" or \"both\".", "r"),
                     param("attack", "Fraction of the clip up to the peak.", 0.15, 0.02, 0.8), event}),
        make_recoil);
    add("lean", "Additive: the torso held leaning one way, to fade in by the layer's weight.",
        Json::array({param("angle", "Degrees over the whole spine.", 15, 0, 60),
                     param("direction", "0 forward, 90 to the character's left, -90 to its right.", 90, -180, 180),
                     param("levelHead", "Keep the head nearly level.", true)}),
        make_lean);
}

}  // namespace fa::anim3d_gen_detail
