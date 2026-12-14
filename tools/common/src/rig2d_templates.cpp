// The 2D rig templates as data (rig2d_internal.h): humanoid seen from the side and from the front, quadruped, bird and chain.
// Bones are named by role (`arm_upper_l`), carry the words that tell a layer name which bone it is, and say which ones are
// spring chains and which IK2D chains a walk needs. The tip of a bone is where its children start, so the builder below computes
// each child's joint from its parent when the joint is "at the tip".
#include <algorithm>
#include <cmath>
#include <map>
#include <set>

#include "fa/core/det_math.h"
#include "fa/core/strings.h"
#include "rig2d_internal.h"

namespace fa::assets_detail {

const Rig2DBoneDef* Rig2DTemplate::find(std::string_view name) const {
    const int i = index(name);
    return i < 0 ? nullptr : &bones[std::size_t(i)];
}

int Rig2DTemplate::index(std::string_view name) const {
    for (std::size_t i = 0; i < bones.size(); ++i)
        if (bones[i].name == name) return int(i);
    return -1;
}

namespace {

using Words = std::vector<std::string>;

double r4(double v) { return std::round(v * 1e4) / 1e4; }
double to_rad(double deg) { return deg * 3.14159265358979 / 180.0; }

std::string without_side(const std::string& name, Rig2DSide& side) {
    side = Rig2DSide::None;
    if (name.size() > 2 && name.compare(name.size() - 2, 2, "_l") == 0) side = Rig2DSide::Left;
    if (name.size() > 2 && name.compare(name.size() - 2, 2, "_r") == 0) side = Rig2DSide::Right;
    return side == Rig2DSide::None ? name : name.substr(0, name.size() - 2);
}

std::string flip_side(const std::string& name) {
    if (name.size() > 2 && name.compare(name.size() - 2, 2, "_l") == 0) return name.substr(0, name.size() - 2) + "_r";
    return name;
}

// Builds a template bone by bone. `symmetric` = the template has a front view, where the right side mirrors the left;
// otherwise the right side is a copy of the left (the far limb of a side view).
struct Builder {
    Rig2DTemplate t;
    bool mirrored;
    Builder(std::string id, std::string summary, std::string facing, double aspect, bool mirror) : mirrored(mirror) {
        t.id = std::move(id);
        t.summary = std::move(summary);
        t.facing = std::move(facing);
        t.aspect = aspect;
    }
    const Rig2DBoneDef& get(const std::string& name) const { return *t.find(name); }

    Rig2DBoneDef& push(std::string name, const std::string& parent, double x, double y, double len, double angle,
                       double lo, double hi, Words words) {
        Rig2DBoneDef d;
        d.name = std::move(name);
        d.parent = parent;
        d.role = without_side(d.name, d.side);
        d.x = r4(x);
        d.y = r4(y);
        d.length = len;
        d.angle = angle;
        d.minAngle = lo;
        d.maxAngle = hi;
        d.words = std::move(words);
        t.bones.push_back(std::move(d));
        return t.bones.back();
    }
    // A bone whose joint is at the given place of the figure box.
    Rig2DBoneDef& at(const std::string& name, const std::string& parent, double x, double y, double len, double angle,
                     double lo, double hi, Words words) {
        return push(name, parent, x, y, len, angle, lo, hi, std::move(words));
    }
    // A bone that starts where its parent's joint is (a leg from the hips).
    Rig2DBoneDef& at_joint(const std::string& name, const std::string& parent, double dx, double dy, double len,
                           double angle, double lo, double hi, Words words) {
        const Rig2DBoneDef& p = get(parent);
        return push(name, parent, p.x + dx, p.y + dy, len, angle, lo, hi, std::move(words));
    }
    // A bone that starts at the tip of its parent.
    Rig2DBoneDef& tip(const std::string& name, const std::string& parent, double len, double angle, double lo,
                      double hi, Words words) {
        const Rig2DBoneDef& p = get(parent);
        const double a = to_rad(p.angle);
        return push(name, parent, p.x + p.length * double(det::cos(float(a))) / t.aspect,
                    p.y - p.length * double(det::sin(float(a))), len, angle, lo, hi, std::move(words));
    }
    // The right bone that goes with the left one just added: mirrored in a front view (limits too unless `keepLimits`),
    // a copy in a side view.
    void sym(const std::string& leftName, bool keepLimits = false) {
        Rig2DBoneDef d = get(leftName);
        d.name = leftName.substr(0, leftName.size() - 2) + "_r";
        d.parent = flip_side(d.parent);
        d.side = Rig2DSide::Right;
        if (mirrored) {
            d.x = r4(1.0 - d.x);
            double a = 180.0 - d.angle;
            while (a > 180.0) a -= 360.0;
            while (a <= -180.0) a += 360.0;
            d.angle = a;
            if (!keepLimits) {
                d.minAngle = -get(leftName).maxAngle;
                d.maxAngle = -get(leftName).minAngle;
            }
        }
        t.bones.push_back(std::move(d));
    }
    void ik(const std::string& target, const std::string& bone, bool negative, const char* kind,
            bool byDefault = true) {
        Rig2DIkDef d;
        d.target = target;
        d.bone = bone;
        d.bendNegative = negative;
        d.kind = kind;
        d.byDefault = byDefault;
        t.ik.push_back(std::move(d));
    }
    void spring(const std::string& name, bool optional) {
        for (Rig2DBoneDef& b : t.bones)
            if (b.name == name) {
                b.spring = true;
                b.optional = optional;
            }
    }
    void optional(const std::string& name) {
        for (Rig2DBoneDef& b : t.bones)
            if (b.name == name) b.optional = true;
    }
};

Rig2DTemplate humanoid(bool front) {
    Builder b(
        front ? "humanoid_front" : "humanoid_side",
        front ? "A person seen from the front (arms and legs apart, left on the right of the picture): hips, spine, "
                "chest, neck, head, two arms (upper, lower, hand), two legs (upper, lower, foot), optional hair "
                "and cape chains."
              : "A person seen from the side, looking towards +x: hips, spine, chest, neck, head, two arms (upper, "
                "lower, hand), two legs (upper, lower, foot), optional hair and cape chains. `_l` is the near "
                "limb, `_r` the far one.",
        front ? "front" : "side", front ? 0.5 : 0.4, front);
    b.at("hips", "", 0.5, 0.52, 0.09, 90, -45, 45, {"hips", "hip", "pelvis", "waist"});
    b.tip("spine", "hips", 0.12, 90, -45, 45, {"spine", "abdomen", "belly", "stomach", "midriff"});
    b.tip("chest", "spine", 0.11, 90, -45, 45, {"chest", "torso", "body", "upperbody", "ribcage", "trunk"});
    b.tip("neck", "chest", 0.04, 90, -45, 45, {"neck", "throat"});
    b.tip("head", "neck", 0.15, 90, -60, 60, {"head", "skull", "face"});
    const double armA = front ? -80 : -90;
    b.at("arm_upper_l", "chest", front ? 0.63 : 0.5, 0.23, 0.17, armA, -170, 170,
         {"armupper", "upperarm", "armup", "uparm", "bicep", "biceps", "shoulder", "humerus", "arm"});
    b.sym("arm_upper_l");
    b.tip("arm_lower_l", "arm_upper_l", 0.15, armA, 0, 150,
          {"armlower", "lowerarm", "forearm", "armlow", "lowarm", "elbow", "radius"});
    b.sym("arm_lower_l");
    b.tip("hand_l", "arm_lower_l", 0.06, armA, -70, 70, {"hand", "palm", "fist", "wrist"});
    b.sym("hand_l");
    const double legA = front ? -87 : -90;
    b.at_joint("leg_upper_l", "hips", front ? 0.06 : 0.0, 0.0, 0.22, legA, -100, 100,
               {"legupper", "upperleg", "legup", "upleg", "thigh", "femur", "leg"});
    b.sym("leg_upper_l");
    b.tip("leg_lower_l", "leg_upper_l", 0.22, legA, -150, 0,
          {"leglower", "lowerleg", "legdown", "calf", "shin", "tibia", "knee"});
    b.sym("leg_lower_l", true);
    b.tip("foot_l", "leg_lower_l", 0.07, 0, -45, 45, {"foot", "feet", "shoe", "boot", "sneaker", "toe"});
    b.sym("foot_l");
    b.at("hair_1", "head", front ? 0.5 : 0.46, 0.07, 0.07, front ? -90 : 200, -60, 60,
         {"hair", "hair1", "hairback", "ponytail", "bun"});
    b.tip("hair_2", "hair_1", 0.07, front ? -90 : 230, -60, 60, {"hair2", "hairend"});
    b.spring("hair_1", true);
    b.spring("hair_2", true);
    b.at("cape_1", "chest", front ? 0.5 : 0.47, 0.22, 0.2, front ? -90 : 250, -60, 60,
         {"cape", "cape1", "cloak", "mantle"});
    b.tip("cape_2", "cape_1", 0.2, front ? -90 : 250, -60, 60, {"cape2", "cloak2"});
    b.spring("cape_1", true);
    b.spring("cape_2", true);
    b.ik("ik_foot_l", "leg_lower_l", true, "foot");
    b.ik("ik_foot_r", "leg_lower_r", true, "foot");
    b.ik("ik_hand_l", "arm_lower_l", false, "hand", false);
    b.ik("ik_hand_r", "arm_lower_r", front, "hand", false);
    return std::move(b.t);
}

Rig2DTemplate quadruped() {
    Builder b(
        "quadruped",
        "A four-legged animal seen from the side, looking towards +x: hips, spine, chest, neck, head, two front legs "
        "(arm_upper, arm_lower, hand), two hind legs (leg_upper, leg_lower, foot), optional ears and a tail chain. "
        "`_l` is the near leg, `_r` the far one.",
        "side", 1.6, false);
    b.at("hips", "", 0.22, 0.45, 0.16, 0, -30, 30, {"hips", "hip", "pelvis", "rump", "haunch"});
    b.tip("spine", "hips", 0.16, 0, -30, 30, {"spine", "back", "belly", "abdomen", "torso", "body"});
    b.tip("chest", "spine", 0.14, 0, -30, 30, {"chest", "ribcage", "forebody", "withers"});
    b.tip("neck", "chest", 0.18, 40, -60, 60, {"neck"});
    b.tip("head", "neck", 0.16, 0, -60, 60, {"head", "skull", "face", "muzzle", "snout"});
    b.at_joint("ear_l", "head", 0.02, 0.0, 0.08, 90, -60, 60, {"ear", "ears"});
    b.sym("ear_l");
    b.optional("ear_l");
    b.optional("ear_r");
    b.spring("ear_l", true);
    b.spring("ear_r", true);
    b.at_joint("arm_upper_l", "chest", 0, 0, 0.2, -90, -80, 80,
               {"foreleg", "frontleg", "forelegupper", "frontlegupper", "upperforeleg", "upperfrontleg", "armupper",
                "upperarm", "shoulder", "humerus", "arm"});
    b.sym("arm_upper_l");
    b.tip(
        "arm_lower_l", "arm_upper_l", 0.2, -90, -150, 0,
        {"foreleglower", "frontleglower", "lowerforeleg", "lowerfrontleg", "armlower", "lowerarm", "forearm", "elbow"});
    b.sym("arm_lower_l");
    b.tip("hand_l", "arm_lower_l", 0.08, 0, -45, 45,
          {"forepaw", "frontpaw", "forefoot", "frontfoot", "fronthoof", "forehoof", "hand"});
    b.sym("hand_l");
    b.at_joint("leg_upper_l", "hips", 0, 0, 0.2, -90, -80, 80,
               {"hindleg", "backleg", "rearleg", "hindlegupper", "backlegupper", "rearlegupper", "upperhindleg",
                "upperbackleg", "legupper", "upperleg", "thigh", "femur", "leg"});
    b.sym("leg_upper_l");
    b.tip("leg_lower_l", "leg_upper_l", 0.2, -90, -150, 0,
          {"hindleglower", "backleglower", "rearleglower", "lowerhindleg", "lowerbackleg", "leglower", "lowerleg",
           "calf", "shin", "hock"});
    b.sym("leg_lower_l");
    b.tip("foot_l", "leg_lower_l", 0.08, 0, -45, 45,
          {"hindpaw", "backpaw", "rearpaw", "hindfoot", "backfoot", "rearfoot", "hindhoof", "backhoof", "foot", "feet",
           "hoof", "paw"});
    b.sym("foot_l");
    b.at_joint("tail_1", "hips", 0, 0, 0.12, 170, -60, 60, {"tail", "tail1"});
    b.tip("tail_2", "tail_1", 0.12, 190, -60, 60, {"tail2"});
    b.tip("tail_3", "tail_2", 0.12, 200, -60, 60, {"tail3"});
    for (const char* n : {"tail_1", "tail_2", "tail_3"}) b.spring(n, true);
    b.ik("ik_foot_l", "leg_lower_l", true, "foot");
    b.ik("ik_foot_r", "leg_lower_r", true, "foot");
    b.ik("ik_hand_l", "arm_lower_l", true, "hand");
    b.ik("ik_hand_r", "arm_lower_r", true, "hand");
    return std::move(b.t);
}

Rig2DTemplate bird() {
    Builder b(
        "bird",
        "A bird seen from the side, looking towards +x: hips, spine, chest, neck, head, two wings (wing, wing_tip), "
        "two legs (upper, lower, foot) and an optional tail chain. `_l` is the near side, `_r` the far one.",
        "side", 1.2, false);
    b.at("hips", "", 0.32, 0.55, 0.14, 0, -30, 30, {"hips", "hip", "pelvis", "rump"});
    b.tip("spine", "hips", 0.12, 0, -30, 30, {"spine", "belly", "abdomen", "body", "back"});
    b.tip("chest", "spine", 0.10, 0, -30, 30, {"chest", "breast", "torso"});
    b.tip("neck", "chest", 0.12, 60, -60, 60, {"neck"});
    b.tip("head", "neck", 0.10, 0, -60, 60, {"head", "skull", "face", "beak", "bill"});
    b.at_joint("wing_l", "chest", 0, 0, 0.3, 190, -120, 120, {"wing", "wingupper", "wingarm", "wingbase"});
    b.sym("wing_l");
    b.tip("wing_tip_l", "wing_l", 0.22, 190, -90, 90, {"wingtip", "wingouter", "wingfeathers", "primaries"});
    b.sym("wing_tip_l");
    b.at("leg_upper_l", "hips", 0.36, 0.56, 0.12, -90, -60, 60, {"legupper", "upperleg", "thigh", "leg"});
    b.sym("leg_upper_l");
    b.tip("leg_lower_l", "leg_upper_l", 0.12, -90, -150, 0, {"leglower", "lowerleg", "shin", "drumstick", "tarsus"});
    b.sym("leg_lower_l");
    b.tip("foot_l", "leg_lower_l", 0.09, 0, -60, 60, {"foot", "feet", "claw", "talon"});
    b.sym("foot_l");
    b.at_joint("tail_1", "hips", 0, 0, 0.2, 190, -60, 60, {"tail", "tail1", "tailfeathers"});
    b.spring("tail_1", true);
    b.ik("ik_foot_l", "leg_lower_l", true, "foot");
    b.ik("ik_foot_r", "leg_lower_r", true, "foot");
    return std::move(b.t);
}

Rig2DTemplate chain() {
    Builder b(
        "chain",
        "A hanging or trailing chain of segments (rope, tentacle, vine, tail on its own): chain_1 at the top, up to "
        "eight links, each one a spring bone.",
        "chain", 0.25, false);
    b.at("chain_1", "", 0.5, 0.0, 0.12, -90, -90, 90,
         {"chain1", "link1", "segment1", "seg1", "rope1", "vine1", "tentacle1", "chain"});
    for (int i = 2; i <= 8; ++i) {
        const std::string n = "chain_" + std::to_string(i), id = std::to_string(i);
        b.tip(n, "chain_" + std::to_string(i - 1), 0.12, -90, -60, 60,
              {"chain" + id, "link" + id, "segment" + id, "seg" + id, "rope" + id, "vine" + id, "tentacle" + id});
    }
    for (int i = 1; i <= 8; ++i) b.spring("chain_" + std::to_string(i), i > 2);
    return std::move(b.t);
}

// ---- part names ----

bool is_lower(char c) { return c >= 'a' && c <= 'z'; }
bool is_upper(char c) { return c >= 'A' && c <= 'Z'; }
bool is_digit(char c) { return c >= '0' && c <= '9'; }

struct NormalizedName {
    std::string compact;
    std::vector<std::string> tokens;  // without the side words
    Rig2DSide side = Rig2DSide::None;
};

// "Upper Arm L" -> {"upperarm", Left}; "armR" -> {"arm", Right}; "hair_back" -> {"hairback", None}.
NormalizedName normalize_part_name(std::string_view name) {
    std::vector<std::string> tokens;
    std::string cur;
    char prev = 0;
    auto flush = [&] {
        if (!cur.empty()) tokens.push_back(std::move(cur));
        cur.clear();
    };
    for (char c : name) {
        const bool alnum = is_lower(c) || is_upper(c) || is_digit(c) || (static_cast<unsigned char>(c) >= 128);
        if (!alnum) {
            flush();
        } else {
            if (is_upper(c) && is_lower(prev)) flush();
            cur.push_back(is_upper(c) ? char(c - 'A' + 'a') : c);
        }
        prev = c;
    }
    flush();
    NormalizedName n;
    for (const std::string& t : tokens) {
        if (t == "l" || t == "left" || t == "lt") {
            n.side = Rig2DSide::Left;
        } else if (t == "r" || t == "right" || t == "rt") {
            n.side = Rig2DSide::Right;
        } else {
            n.compact += t;
            n.tokens.push_back(t);
        }
    }
    return n;
}

}  // namespace

const std::vector<Rig2DTemplate>& rig2d_templates() {
    static const std::vector<Rig2DTemplate> all = [] {
        std::vector<Rig2DTemplate> v;
        v.push_back(humanoid(false));
        v.push_back(humanoid(true));
        v.push_back(quadruped());
        v.push_back(bird());
        v.push_back(chain());
        return v;
    }();
    return all;
}

const Rig2DTemplate* find_rig2d_template(std::string_view id) {
    for (const Rig2DTemplate& t : rig2d_templates())
        if (t.id == id) return &t;
    return nullptr;
}

std::vector<std::string> rig2d_template_ids() {
    std::vector<std::string> ids;
    for (const Rig2DTemplate& t : rig2d_templates()) ids.push_back(t.id);
    return ids;
}

std::optional<std::string> detect_rig2d_template(const std::vector<std::string>& boneNames) {
    if (boneNames.empty()) return std::nullopt;
    const std::set<std::string> given(boneNames.begin(), boneNames.end());
    const Rig2DTemplate* best = nullptr;
    std::size_t bestMatches = 0, bestLeft = 0;
    for (const Rig2DTemplate& t : rig2d_templates()) {
        std::size_t matches = 0;
        for (const Rig2DBoneDef& d : t.bones)
            if (given.count(d.name)) ++matches;
        const std::size_t left = t.bones.size() - matches;
        if (matches < 2 || matches * 2 < given.size()) continue;
        if (!best || matches > bestMatches || (matches == bestMatches && left < bestLeft)) {
            best = &t;
            bestMatches = matches;
            bestLeft = left;
        }
    }
    if (!best) return std::nullopt;
    return best->id;
}

namespace {

// The bone for a normalized name: an exact word first, else a word of four letters or more inside the name, a shorter word
// only as a whole token ("arm" is not in "armor", "ear" not in "beard").
const Rig2DBoneDef* match_normalized(const Rig2DTemplate& tmpl, const NormalizedName& n) {
    if (n.compact.empty()) return nullptr;
    auto eligible = [&](const Rig2DBoneDef& d) {
        if (d.side == Rig2DSide::None || d.side == n.side) return true;
        return tmpl.facing == "side" && d.side == Rig2DSide::Left && n.side == Rig2DSide::None;
    };
    for (const Rig2DBoneDef& d : tmpl.bones)
        if (eligible(d) && std::find(d.words.begin(), d.words.end(), n.compact) != d.words.end()) return &d;
    const Rig2DBoneDef* best = nullptr;
    std::size_t bestLen = 0;
    for (const Rig2DBoneDef& d : tmpl.bones) {
        if (!eligible(d)) continue;
        for (const std::string& w : d.words) {
            const bool hit = w.size() >= 4 ? n.compact.find(w) != std::string::npos
                                           : std::find(n.tokens.begin(), n.tokens.end(), w) != n.tokens.end();
            if (hit && w.size() > bestLen) {
                best = &d;
                bestLen = w.size();
            }
        }
    }
    return best;
}

}  // namespace

const Rig2DBoneDef* match_part_to_bone(const Rig2DTemplate& tmpl, std::string_view partName) {
    NormalizedName n = normalize_part_name(partName);
    if (const Rig2DBoneDef* d = match_normalized(tmpl, n)) return d;
    // a side glued to the name: "leftarm", "armright"
    if (n.side == Rig2DSide::None)
        for (const auto& [word, side] :
             {std::pair<const char*, Rig2DSide>{"left", Rig2DSide::Left}, {"right", Rig2DSide::Right}}) {
            const std::string w = word;
            if (n.compact.size() > w.size() + 2) {
                NormalizedName m;
                m.side = side;
                if (n.compact.compare(0, w.size(), w) == 0)
                    m.compact = n.compact.substr(w.size());
                else if (n.compact.compare(n.compact.size() - w.size(), w.size(), w) == 0)
                    m.compact = n.compact.substr(0, n.compact.size() - w.size());
                else
                    continue;
                m.tokens = {m.compact};
                if (const Rig2DBoneDef* d = match_normalized(tmpl, m)) return d;
            }
        }
    return nullptr;
}

}  // namespace fa::assets_detail
