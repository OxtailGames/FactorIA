// The `tree` operation of a model document: see fa/scene/model_tree.h.
#include "fa/scene/model_tree.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <format>
#include <optional>

#include "fa/core/det_math.h"
#include "fa/core/strings.h"
#include "fa/scene/mesh_store.h"

namespace fa {

namespace {

const std::vector<std::string> kPresets = {"oak", "conifer", "palm", "bush", "dead", "grass"};
const std::vector<std::string> kLeafModes = {"cards", "mesh", "none"};

ModelFieldInfo mk(std::string key, std::string type, std::string doc, std::optional<Json> def = std::nullopt,
                  std::optional<double> mn = std::nullopt, std::optional<double> mx = std::nullopt) {
    ModelFieldInfo f;
    f.key = std::move(key);
    f.type = std::move(type);
    f.doc = std::move(doc);
    f.def = std::move(def);
    f.min = mn;
    f.max = mx;
    return f;
}

// One number of a nested object, with the range the catalog documents; reports a wrong type or a value outside it.
struct NumberSpec {
    const char* key;
    bool integer;
    double def, min, max;
};

constexpr NumberSpec kLevelFields[] = {{"count", true, 6, 1, 64},       {"angle", false, 50, 0, 180},
                                       {"length", false, 0.6, 0.02, 2}, {"radius", false, 0.5, 0.05, 1},
                                       {"curl", false, 10, 0, 90},      {"gravity", false, 0, -1, 1},
                                       {"lightPull", false, 0.2, 0, 1}, {"children", true, 0, 0, 16}};

void check_numbers(const Json& obj, const NumberSpec* specs, std::size_t n, const std::string& at,
                   std::vector<ModelIssue>& out) {
    std::vector<std::string> keys;
    for (std::size_t k = 0; k < n; ++k) keys.push_back(specs[k].key);
    for (auto it = obj.begin(); it != obj.end(); ++it) {
        const std::string key = it.key();
        const NumberSpec* spec = nullptr;
        for (std::size_t k = 0; k < n; ++k)
            if (key == specs[k].key) spec = &specs[k];
        if (!spec) continue;  // unknown keys are reported by the caller
        const Json& v = it.value();
        if (!v.is_number()) {
            out.push_back({at + "/" + key, std::format("{} must be a number, got {}", key, describe_json_value(v)),
                           std::format("Use a number from {} to {}.", spec->min, spec->max)});
            continue;
        }
        const double x = v.get<double>();
        if (!std::isfinite(x) || x < spec->min || x > spec->max)
            out.push_back({at + "/" + key, std::format("{} {} is outside {} to {}", key, x, spec->min, spec->max),
                           std::format("Use a value from {} to {}.", spec->min, spec->max)});
        else if (spec->integer && x != std::floor(x))
            out.push_back({at + "/" + key, std::format("{} must be a whole number, got {}", key, x),
                           "Round it to a whole number."});
    }
}

float flt(const Json& o, const char* key, float def) {
    return o.contains(key) && o[key].is_number() ? o[key].get<float>() : def;
}
int whole(const Json& o, const char* key, int def) {
    return o.contains(key) && o[key].is_number() ? int(std::lround(o[key].get<double>())) : def;
}

}  // namespace

std::vector<ModelIssue> model_tree_levels_problems(const Json& levels) {
    std::vector<ModelIssue> out;
    if (!levels.is_array()) {
        out.push_back({"", "levels must be a list of objects, got " + describe_json_value(levels),
                       "Example: [{\"count\": 6, \"angle\": 50}, {\"count\": 4, \"angle\": 40}]."});
        return out;
    }
    if (levels.size() > 4) {
        out.push_back({"", std::format("levels has {} entries, at most 4 are allowed", levels.size()),
                       "Keep 4 levels or fewer: trunk, branches, twigs, shoots."});
        return out;
    }
    std::vector<std::string> keys;
    for (const NumberSpec& s : kLevelFields) keys.push_back(s.key);
    for (std::size_t i = 0; i < levels.size(); ++i) {
        const std::string at = "/" + std::to_string(i);
        if (!levels[i].is_object()) {
            out.push_back({at, "a level must be an object, got " + describe_json_value(levels[i]),
                           "Example: {\"count\": 6, \"angle\": 50}."});
            continue;
        }
        for (auto it = levels[i].begin(); it != levels[i].end(); ++it)
            if (std::find(keys.begin(), keys.end(), it.key()) == keys.end())
                out.push_back({at + "/" + it.key(), "unknown level field \"" + it.key() + "\"",
                               did_you_mean(it.key(), keys) + " Fields: " + join(keys, ", ") + "."});
        check_numbers(levels[i], kLevelFields, std::size(kLevelFields), at, out);
    }
    return out;
}

constexpr NumberSpec kLeafFields[] = {
    {"size", false, 0.3, 0.01, 5}, {"density", false, 20, 0, 400}, {"count", true, 0, 0, 50000}};
constexpr NumberSpec kCutFields[] = {{"budget", true, 8, 4, 64}, {"alpha", false, 0.5, 0, 1}};

std::vector<ModelIssue> model_tree_leaves_problems(const Json& leaves) {
    std::vector<ModelIssue> out;
    if (!leaves.is_object()) {
        out.push_back({"", "leaves must be an object, got " + describe_json_value(leaves),
                       "Example: {\"mode\": \"cards\", \"size\": 0.3, \"density\": 20}."});
        return out;
    }
    std::vector<std::string> keys = {"mode", "size", "density", "count", "cross", "material", "cut"};
    for (auto it = leaves.begin(); it != leaves.end(); ++it)
        if (std::find(keys.begin(), keys.end(), it.key()) == keys.end())
            out.push_back({"/" + it.key(), "unknown leaves field \"" + it.key() + "\"",
                           did_you_mean(it.key(), keys) + " Fields: " + join(keys, ", ") + "."});
    if (leaves.contains("mode")) {
        const Json& m = leaves["mode"];
        if (!m.is_string() || std::find(kLeafModes.begin(), kLeafModes.end(), m.get<std::string>()) == kLeafModes.end())
            out.push_back({"/mode",
                           "leaves.mode must be one of \"cards\", \"mesh\", \"none\", got " + describe_json_value(m),
                           m.is_string() ? did_you_mean(m.get<std::string>(), kLeafModes) : "Use \"cards\"."});
    }
    if (leaves.contains("material") && !leaves["material"].is_string())
        out.push_back({"/material",
                       "leaves.material must be a key of the document's `materials`, got " +
                           describe_json_value(leaves["material"]),
                       "Example: \"leaf\"."});
    if (leaves.contains("cross") && !leaves["cross"].is_boolean())
        out.push_back({"/cross", "leaves.cross must be true or false, got " + describe_json_value(leaves["cross"]),
                       "true: two crossed quads per leaf; false: one quad (the material needs doubleSided)."});
    if (leaves.contains("cut")) {
        const Json& cut = leaves["cut"];
        if (!cut.is_object())
            out.push_back({"/cut", "leaves.cut must be an object, got " + describe_json_value(cut),
                           "Example: {\"budget\": 8, \"alpha\": 0.5}."});
        else {
            const std::vector<std::string> cutKeys = {"budget", "alpha"};
            for (auto it = cut.begin(); it != cut.end(); ++it)
                if (std::find(cutKeys.begin(), cutKeys.end(), it.key()) == cutKeys.end())
                    out.push_back({"/cut/" + it.key(), "unknown leaves.cut field \"" + it.key() + "\"",
                                   did_you_mean(it.key(), cutKeys) + " Fields: budget, alpha."});
            check_numbers(cut, kCutFields, std::size(kCutFields), "/cut", out);
        }
    }
    check_numbers(leaves, kLeafFields, std::size(kLeafFields), "", out);
    return out;
}

ModelOpInfo model_tree_op_info() {
    std::vector<ModelFieldInfo> f;
    ModelFieldInfo preset = mk(
        "preset", "choice",
        "The kind of plant; it decides every field left out. oak: a broad trunk, spreading branches and a round crown. "
        "conifer: a straight trunk with whorls of drooping branches, narrow at the top. palm: a bare curved trunk with "
        "fronds at the top. bush: no trunk, many stems from the ground. dead: bare branches, no leaves. grass: a tuft "
        "of blades (cards).",
        Json("oak"));
    preset.choices = kPresets;
    f.push_back(preset);
    f.push_back(mk("seed", "integer",
                   "Picks the shapes: the same seed and fields give the same tree, vertex for vertex.", Json(1), 0,
                   2147483647));
    f.push_back(mk("height", "number",
                   "Height of the trunk in metres (the crown comes on top). Left out: the preset's (oak 6, conifer 9, "
                   "palm 7, bush 1.2, dead 5, grass 0.5).",
                   std::nullopt, 0.05, 200));
    f.push_back(mk("trunkRadius", "number",
                   "Radius of the trunk at the ground in metres. Left out: the preset's (about height / 24).",
                   std::nullopt, 0.002, 10));
    f.push_back(mk("trunkTaper", "number",
                   "How much the trunk narrows going up: 0 keeps its radius, 1 ends in a point at the top. Left out: "
                   "the preset's.",
                   std::nullopt, 0, 1));
    ModelFieldInfo levels = mk(
        "levels", "treelevels",
        "The branching, a list of up to 4 levels: level 0 grows on the trunk, level 1 on the branches of level 0, and "
        "so on. "
        "Each level is an object with `count` (branches per parent, 1 to 64, default 6), `angle` (degrees from the "
        "parent, "
        "0 to 180, default 50), `length` (fraction of the parent's length, 0.02 to 2, default 0.6), `radius` (fraction "
        "of "
        "the parent's radius where it starts, 0.05 to 1, default 0.5), `curl` (degrees of random bend per segment, 0 "
        "to 90, "
        "default 10), `gravity` (-1 rises to 1 droops, default 0), `lightPull` (0 to 1: turns up towards the sky, "
        "default "
        "0.2) and `children` (twigs that fork near the tip of each branch and carry the leaves, 0 to 16, default 0). "
        "Left out: the preset's levels; [] is a bare trunk.");
    levels.minItems = 0;
    levels.maxItems = 4;
    f.push_back(levels);
    f.push_back(mk(
        "rootCount", "integer",
        "Roots that spread over the ground at the foot of the trunk (part `roots`). 0: none. Left out: the preset's.",
        std::nullopt, 0, 12));
    f.push_back(mk(
        "rootSpread", "number",
        "How far the roots reach from the trunk, in metres. Left out: the preset's (about the trunk radius times 4).",
        std::nullopt, 0, 20));
    f.push_back(
        mk("leaves", "treeleaves",
           "The foliage, an object; each field left out is the preset's. `mode`: \"cards\" (quads that show "
           "the `leaf` texture, "
           "the usual), \"mesh\" (a small folded leaf mesh) or \"none\". `size` (metres, 0.01 to 5): the side "
           "of a card or the length "
           "of a leaf mesh; of a palm's frond, its length; of a grass blade, its width. `density` (0 to 400): "
           "leaves per metre of the "
           "thinnest branches (a palm: fronds, a grass tuft: blades). `count` (0 to 50000): at most this many "
           "leaves in all, "
           "taken evenly over the tree; 0 = as many as `density` gives. `cross` (true or false): a card is two "
           "crossed quads (true) or "
           "one quad (false: give the leaf material \"doubleSided\": true). `material`: a key of the "
           "document's `materials` "
           "(left out or \"\": \"leaf\" when the document has it, else the node's own). `cut` {`budget` 4 to 64, "
           "`alpha` 0 to 1}: reserved "
           "for the command that cuts the cards to the outline of the leaf texture's alpha (at most `budget` "
           "vertices per card, "
           "pixels above `alpha` inside); it is checked and kept but the grower does not use it. Leaves grow "
           "on the twigs of the levels "
           "that have `children`, else on the branches of the last level. Left out: the preset's foliage."));
    f.push_back(mk("windData", "boolean",
                   "Write the wind channel: per vertex, r = trunk bend (0 at the foot, 1 at the top), g = branch "
                   "weight (0 where the "
                   "branch starts, 1 at its tip), b = leaf flutter, a = a phase from 0 to 1 per branch. It is saved as "
                   "COLOR_1 of the baked "
                   ".glb and read by a wind material (docs/MODELING.md, \"Wind data\"). false: no wind data.",
                   Json(true)));
    f.push_back(mk("segments", "integer", "Pieces along the trunk and along each branch: more is smoother and heavier.",
                   Json(8), 2, 32));
    f.push_back(mk("sides", "integer",
                   "Sides round the trunk (branches and roots use fewer): more is rounder and heavier.", Json(8), 3,
                   32));
    f.push_back(mk("barkMaterial", "string",
                   "A key of the document's `materials` for the `trunk`, `branches` and `roots` parts. Left out: "
                   "\"bark\" when the document has it, "
                   "else the node's own `material`; \"\" is the same as left out."));
    ModelOpInfo op;
    op.op = "tree";
    op.kind = "primitive";
    op.doc = "A tree, bush, palm or tuft of grass grown from a few numbers: a trunk that tapers, branches in up to 4 "
             "levels, roots and "
             "leaves (crossed cards or small meshes). The same `seed` and fields give the same tree. The result has "
             "the parts `trunk`, "
             "`branches`, `leaves` and `roots`, bark uvs that repeat the texture round the tube (about once per metre "
             "of circumference, at least once) and along it at the same scale, and (`windData` on) a per-vertex wind "
             "channel for a wind "
             "material. Put `seed`, `height` and the branching in knobs and model.variants makes a forest from one "
             "document. It is a "
             "primitive: `align` places it vertically. A node that would make more than 50000 leaves, 20000 branches "
             "or a mesh over the "
             "vertex limit is refused with the field to lower.";
    op.fields = std::move(f);
    return op;
}

ModelTreeParams model_tree_op_read(const Json& p) {
    ModelTreeParams t;
    if (p.contains("preset") && p["preset"].is_string()) t.preset = p["preset"].get<std::string>();
    t.seed = whole(p, "seed", t.seed);
    t.height = flt(p, "height", t.height);
    t.trunkRadius = flt(p, "trunkRadius", t.trunkRadius);
    t.trunkTaper = flt(p, "trunkTaper", t.trunkTaper);
    if (p.contains("levels") && p["levels"].is_array()) {
        t.hasLevels = true;
        for (const Json& l : p["levels"]) {
            ModelTreeLevel v;
            v.count = whole(l, "count", v.count);
            v.angle = flt(l, "angle", v.angle);
            v.length = flt(l, "length", v.length);
            v.radius = flt(l, "radius", v.radius);
            v.curl = flt(l, "curl", v.curl);
            v.gravity = flt(l, "gravity", v.gravity);
            v.lightPull = flt(l, "lightPull", v.lightPull);
            v.children = whole(l, "children", v.children);
            t.levels.push_back(v);
        }
    }
    t.rootCount = whole(p, "rootCount", t.rootCount);
    t.rootSpread = flt(p, "rootSpread", t.rootSpread);
    if (p.contains("leaves") && p["leaves"].is_object()) {
        const Json& l = p["leaves"];
        t.hasLeaves = true;
        if (l.contains("mode") && l["mode"].is_string()) t.leaves.mode = l["mode"].get<std::string>();
        t.leaves.size = flt(l, "size", t.leaves.size);
        t.leaves.density = flt(l, "density", t.leaves.density);
        t.leaves.count = whole(l, "count", t.leaves.count);
        if (l.contains("cross") && l["cross"].is_boolean()) t.leaves.cross = l["cross"].get<bool>() ? 1 : 0;
        if (l.contains("cut") && l["cut"].is_object()) {
            t.leaves.hasCut = true;
            t.leaves.cutBudget = whole(l["cut"], "budget", t.leaves.cutBudget);
            t.leaves.cutAlpha = flt(l["cut"], "alpha", t.leaves.cutAlpha);
        }
        if (l.contains("material") && l["material"].is_string()) t.leaves.material = l["material"].get<std::string>();
    }
    if (p.contains("windData") && p["windData"].is_boolean()) t.windData = p["windData"].get<bool>();
    t.segments = whole(p, "segments", t.segments);
    t.sides = whole(p, "sides", t.sides);
    if (p.contains("barkMaterial") && p["barkMaterial"].is_string())
        t.barkMaterial = p["barkMaterial"].get<std::string>();
    return t;
}

// ---- the grower ----------------------------------------------------------------------------------------------------------------

namespace {

enum class Kind { Oak, Conifer, Palm, Bush, Dead, Grass };
enum Part : std::uint32_t { kTrunk = 0, kBranches = 1, kLeaves = 2, kRoots = 3 };

constexpr float kGolden = 2.39996323f;  // the golden angle in radians: consecutive children never line up
constexpr int kFrondSegments = 6, kBladeSegments = 4;
constexpr int kRootSegments = 4;

// ---- hashing: every random number comes from the seed and the path of the branch, never from the order things are made in -------

std::uint64_t mix64(std::uint64_t z) {
    z += 0x9E3779B97F4A7C15ull;
    z = (z ^ (z >> 30)) * 0xBF58476D1CE4E5B9ull;
    z = (z ^ (z >> 27)) * 0x94D049BB133111EBull;
    return z ^ (z >> 31);
}
// The id of child `index` of kind `kind` of the branch `parent`.
std::uint64_t child_id(std::uint64_t parent, std::uint64_t kind, std::uint64_t index) {
    return mix64(parent * 0x100000001B3ull + kind * 0x9E3779B1ull + index + 1);
}

struct Rng {
    std::uint64_t s;
    explicit Rng(std::uint64_t id) : s(mix64(id)) {}
    float next() {  // [0, 1)
        s += 0x9E3779B97F4A7C15ull;
        std::uint64_t z = s;
        z = (z ^ (z >> 30)) * 0xBF58476D1CE4E5B9ull;
        z = (z ^ (z >> 27)) * 0x94D049BB133111EBull;
        z ^= z >> 31;
        return float(z >> 40) / 16777216.0f;
    }
    float range(float a, float b) { return a + (b - a) * next(); }
    float sym() { return next() * 2.0f - 1.0f; }
};

// ---- the presets --------------------------------------------------------------------------------------------------------------

struct Spec {
    Kind kind = Kind::Oak;
    float height = 6, radiusRatio = 1.0f / 24, taper = 0.7f, curl = 5, bend = 0, flare = 0.4f;
    bool trunk = true, broken = false, conical = false;
    float from = 0.35f, to = 0.93f;  // where along the trunk its branches start and end
    int rootCount = 0;
    float rootSpread = 4;  // times the trunk radius
    std::vector<ModelTreeLevel> levels;
    const char* mode = "cards";
    float size = 0.3f, density = 12;
    bool cross = true;
    Vec3 bark{0.5f, 0.4f, 0.3f}, leaf{0.4f, 0.6f, 0.25f};
};

ModelTreeLevel level(int count, float angle, float length, float radius, float curl, float gravity, float lightPull,
                     int children) {
    ModelTreeLevel l;
    l.count = count;
    l.angle = angle;
    l.length = length;
    l.radius = radius;
    l.curl = curl;
    l.gravity = gravity;
    l.lightPull = lightPull;
    l.children = children;
    return l;
}

Spec preset_spec(const std::string& name) {
    Spec s;
    if (name == "conifer") {
        s.kind = Kind::Conifer;
        s.height = 9;
        s.radiusRatio = 1.0f / 32;
        s.taper = 0.94f;
        s.curl = 1.2f;
        s.flare = 0.3f;
        s.conical = true;
        s.from = 0.12f;
        s.to = 0.97f;
        s.rootCount = 4;
        s.rootSpread = 3.5f;
        s.levels = {level(5, 80, 0.36f, 0.35f, 5, 0.45f, 0.1f, 0), level(3, 58, 0.38f, 0.5f, 8, 0.5f, 0.1f, 0)};
        s.size = 0.4f;
        s.density = 5;
        s.bark = {0.42f, 0.32f, 0.26f};
        s.leaf = {0.16f, 0.38f, 0.2f};
    } else if (name == "palm") {
        s.kind = Kind::Palm;
        s.height = 7;
        s.radiusRatio = 1.0f / 40;
        s.taper = 0.25f;
        s.curl = 1;
        s.bend = 30;
        s.flare = 0.3f;
        s.size = 2.4f;
        s.density = 24;
        s.bark = {0.55f, 0.45f, 0.35f};
        s.leaf = {0.3f, 0.55f, 0.2f};
    } else if (name == "bush") {
        s.kind = Kind::Bush;
        s.height = 1.2f;
        s.radiusRatio = 1.0f / 70;
        s.taper = 0.6f;
        s.trunk = false;
        s.levels = {level(10, 30, 1.0f, 0.7f, 10, 0.15f, 0.25f, 0), level(4, 50, 0.5f, 0.55f, 18, 0.1f, 0.2f, 3)};
        s.size = 0.2f;
        s.density = 22;
        s.bark = {0.4f, 0.3f, 0.22f};
        s.leaf = {0.3f, 0.55f, 0.22f};
    } else if (name == "dead") {
        s.kind = Kind::Dead;
        s.height = 5;
        s.radiusRatio = 1.0f / 20;
        s.taper = 0.8f;
        s.curl = 9;
        s.bend = 6;
        s.flare = 0.35f;
        s.broken = true;
        s.from = 0.3f;
        s.to = 0.9f;
        s.rootCount = 4;
        s.levels = {level(6, 60, 0.55f, 0.45f, 20, 0.15f, 0.1f, 0), level(4, 55, 0.5f, 0.5f, 24, 0.1f, 0.1f, 0),
                    level(3, 50, 0.45f, 0.5f, 28, 0.05f, 0.1f, 0)};
        s.mode = "none";
        s.bark = {0.38f, 0.34f, 0.3f};
    } else if (name == "grass") {
        s.kind = Kind::Grass;
        s.height = 0.5f;
        s.trunk = false;
        s.size = 0.04f;
        s.density = 36;
        s.leaf = {0.35f, 0.6f, 0.2f};
    } else {  // oak
        s.kind = Kind::Oak;
        s.rootCount = 5;
        s.levels = {level(7, 55, 0.5f, 0.5f, 12, 0.1f, 0.35f, 0), level(5, 50, 0.55f, 0.55f, 14, 0.1f, 0.3f, 0),
                    level(4, 45, 0.5f, 0.55f, 16, 0.05f, 0.2f, 3)};
        s.bark = {0.45f, 0.35f, 0.27f};
        s.leaf = {0.3f, 0.52f, 0.18f};
    }
    return s;
}

// What the preset and the node's fields make together.
struct Cfg {
    Spec spec;
    Kind kind = Kind::Oak;
    float height = 6, trunkRadius = 0.25f, taper = 0.7f, rootSpread = 1;
    std::vector<ModelTreeLevel> levels;
    int rootCount = 0;
    std::string mode;
    float size = 0.3f, density = 12;
    int count = 0;
    bool cross = true, windData = true;
    int segments = 8, sides = 8, trunkSegs = 8, whorls = 0, rings = 0;
    int seed = 1;
};

Cfg resolve(const ModelTreeParams& p) {
    Cfg c;
    c.spec = preset_spec(p.preset);
    const Spec& s = c.spec;
    c.kind = s.kind;
    c.height = p.height > 0 ? p.height : s.height;
    c.trunkRadius = std::max(p.trunkRadius > 0 ? p.trunkRadius : c.height * s.radiusRatio, 0.002f);
    c.taper = p.trunkTaper >= 0 ? std::min(p.trunkTaper, 1.0f) : s.taper;
    c.rootCount = p.rootCount >= 0 ? p.rootCount : s.rootCount;
    c.rootSpread = p.rootSpread >= 0 ? p.rootSpread : s.rootSpread * c.trunkRadius;
    if (c.kind == Kind::Palm || c.kind == Kind::Grass)
        c.levels.clear();
    else
        c.levels = p.hasLevels ? p.levels : s.levels;
    if (c.kind == Kind::Grass) c.rootCount = 0;
    c.mode = !p.leaves.mode.empty() ? p.leaves.mode : s.mode;
    c.size = p.leaves.size > 0 ? p.leaves.size : s.size;
    c.density = p.leaves.density >= 0 ? p.leaves.density : s.density;
    c.count = std::max(p.leaves.count, 0);
    c.cross = p.leaves.cross >= 0 ? p.leaves.cross != 0 : s.cross;
    c.windData = p.windData;
    c.segments = std::clamp(p.segments, 2, 32);
    c.sides = std::clamp(p.sides, 3, 32);
    c.seed = p.seed;
    if (c.kind == Kind::Conifer) c.whorls = std::clamp(int(std::lround(c.height * 1.6f)), 3, 40);
    if (c.kind == Kind::Palm) c.rings = std::clamp(int(std::lround(c.height / 0.35f)), 4, 40);
    c.trunkSegs = c.kind == Kind::Palm ? std::max(c.segments, c.rings * 2) : c.segments;
    return c;
}

// Pieces and sides of a branch of level l (twigs and roots have their own).
int level_segments(const Cfg& c, int l) {
    static constexpr int kFrac[4] = {6, 4, 3, 3};
    return std::max(2, c.segments * kFrac[std::min(l, 3)] / 8);
}
int level_sides(const Cfg& c, int l) { return std::max(3, c.sides - 2 * (l + 1)); }
int root_sides(const Cfg& c) { return std::max(3, c.sides - 3); }
constexpr int kTwigSegments = 2, kTwigSides = 3;

bool leafy(const Cfg& c) { return c.mode != "none"; }
int leaf_vertices(const Cfg& c) {
    if (c.kind == Kind::Palm) return 2 * kFrondSegments + 1;
    if (c.kind == Kind::Grass) return 2 * kBladeSegments + 1;
    return c.mode == "mesh" ? 5 : c.cross ? 8 : 4;
}
int leaf_triangles(const Cfg& c) {
    if (c.kind == Kind::Palm) return 2 * (kFrondSegments - 1) + 1;
    if (c.kind == Kind::Grass) return 2 * (kBladeSegments - 1) + 1;
    return c.mode == "mesh" ? 4 : c.cross ? 4 : 2;
}
// Leaves on a thin branch of this (nominal) length: the same number whatever the branch does, so it can be counted beforehand.
double leaves_on_length(double density, double length) { return std::max(1.0, std::ceil(density * length)); }
int frond_count(const Cfg& c) { return std::clamp(int(std::lround(c.density * 0.6f)), 1, 120); }
int blade_count(const Cfg& c) { return std::clamp(int(std::lround(c.density)), 1, 400); }

// ---- counting -------------------------------------------------------------------------------------------------------------------

struct Tally {
    double branches = 0, twigs = 0, roots = 0, rawLeaves = 0, leaves = 0, vertices = 0, triangles = 0;
    double firstLevelOver = -1;  // the first level whose branches alone pass kTreeMaxBranches (-1: none)
};

Tally tally(const Cfg& c) {
    Tally t;
    auto tube = [&](double n, int segs, int sides) {
        t.vertices += n * ((segs + 1.0) * (sides + 1.0) + 1.0);
        t.triangles += n * (2.0 * sides * segs + sides);
    };
    const bool on = leafy(c);
    if (c.spec.trunk) tube(1, c.trunkSegs, c.sides);
    if (c.kind == Kind::Grass) {
        if (on) t.rawLeaves = blade_count(c);
    } else {
        double n = 1, len = c.height;
        for (std::size_t l = 0; l < c.levels.size(); ++l) {
            const ModelTreeLevel& L = c.levels[l];
            n *= double(L.count) * (l == 0 && c.whorls > 0 ? c.whorls : 1);
            len *= double(L.length);
            tube(n, level_segments(c, int(l)), level_sides(c, int(l)));
            t.branches += n;
            if (t.firstLevelOver < 0 && n > kTreeMaxBranches) t.firstLevelOver = double(l);
            if (L.children > 0) {
                const double twigs = n * L.children;
                tube(twigs, kTwigSegments, kTwigSides);
                t.twigs += twigs;
                if (on) t.rawLeaves += twigs * leaves_on_length(c.density, len * 0.4);
            } else if (l + 1 == c.levels.size() && on) {
                t.rawLeaves += n * leaves_on_length(c.density, len);
            }
        }
        if (c.kind == Kind::Palm && on) t.rawLeaves += frond_count(c);
        t.roots = c.rootCount;
        tube(t.roots, kRootSegments, root_sides(c));
    }
    t.leaves = c.count > 0 ? std::min(t.rawLeaves, double(c.count)) : t.rawLeaves;
    t.vertices += t.leaves * leaf_vertices(c);
    t.triangles += t.leaves * leaf_triangles(c);
    return t;
}

std::size_t saturate(double v) { return v >= 1e15 ? std::size_t(1e15) : std::size_t(v); }

// ---- geometry helpers -----------------------------------------------------------------------------------------------------------

void basis(Vec3 d, Vec3& u, Vec3& w) {
    const Vec3 ref = std::fabs(d.y) < 0.9f ? Vec3{0, 1, 0} : Vec3{1, 0, 0};
    u = normalize(cross(ref, d));
    w = cross(d, u);
}

// `d` turned by `angle` radians towards the direction `az` radians round it.
Vec3 perturb(Vec3 d, float angle, float az) {
    Vec3 u, w;
    basis(d, u, w);
    const float sa = det::sin(angle);
    return normalize(d * det::cos(angle) + (u * det::cos(az) + w * det::sin(az)) * sa);
}

struct Path {
    std::vector<Vec3> p;
    std::vector<float> rad, g;  // radius and wind weight g at each point
    float phase = 0;
    int segs() const { return int(p.size()) - 1; }
};

struct Sample {
    Vec3 pos, tan{0, 1, 0};
    float rad = 0, g = 0;
};

Sample sample_path(const Path& path, float t) {
    const int segs = path.segs();
    const float f = std::clamp(t, 0.0f, 1.0f) * float(segs);
    const int i = std::min(int(f), segs - 1);
    const float u = f - float(i);
    Sample s;
    s.pos = lerp(path.p[std::size_t(i)], path.p[std::size_t(i) + 1], u);
    s.rad = path.rad[std::size_t(i)] + (path.rad[std::size_t(i) + 1] - path.rad[std::size_t(i)]) * u;
    s.g = path.g[std::size_t(i)] + (path.g[std::size_t(i) + 1] - path.g[std::size_t(i)]) * u;
    const Vec3 t3 = normalize(path.p[std::size_t(i) + 1] - path.p[std::size_t(i)]);
    if (length_sq(t3) > 0.5f) s.tan = t3;
    return s;
}

// How a branch bends as it grows.
struct Grow {
    float curl = 0, gravity = 0, lightPull = 0;  // degrees of random bend per piece, -1..1, 0..1
    float lean = 0;                              // radians of constant bend per piece towards leanDir
    Vec3 leanDir{1, 0, 0};
};

Path make_path(Vec3 start, Vec3 dir, float length, float r0, float taper, int segs, const Grow& gw, Rng& rng, float g0,
               float g1) {
    Path path;
    path.p.push_back(start);
    path.rad.push_back(r0);
    path.g.push_back(g0);
    Vec3 d = normalize(dir);
    if (length_sq(d) < 0.5f) d = {0, 1, 0};
    const float step = length / float(segs);
    for (int k = 0; k < segs; ++k) {
        const float s = (float(k) + 0.5f) / float(segs);
        if (gw.curl > 0) {
            // one draw per statement: the order of the arguments of a call is not fixed, and the tree must not depend on it
            const float bend = rng.range(0.25f, 1.0f);
            const float around = rng.next() * kTau;
            d = perturb(d, radians(gw.curl * bend), around);
        }
        if (gw.lean != 0) d = normalize(d + gw.leanDir * gw.lean);
        if (gw.gravity != 0) d = normalize(d + Vec3{0, -1, 0} * (gw.gravity * 0.9f / float(segs) * (0.5f + s)));
        if (gw.lightPull > 0) d = normalize(d + Vec3{0, 1, 0} * (gw.lightPull * 0.7f / float(segs) * (0.5f + s)));
        if (length_sq(d) < 0.5f) d = {0, 1, 0};
        path.p.push_back(path.p.back() + d * step);
        const float u = float(k + 1) / float(segs);
        path.rad.push_back(r0 * std::max(0.05f, 1.0f - taper * u));
        path.g.push_back(g0 + (g1 - g0) * u);
    }
    return path;
}

Vec3 clamp01(Vec3 c) { return {std::clamp(c.x, 0.0f, 1.0f), std::clamp(c.y, 0.0f, 1.0f), std::clamp(c.z, 0.0f, 1.0f)}; }

struct TubeStyle {
    std::uint32_t part = kBranches;
    int sides = 6;
    Vec3 color{1, 1, 1};
    bool wind = true;
    bool broken = false;
};

class Grower {
public:
    explicit Grower(const Cfg& cfg) : c_(cfg), id_(mix64(std::uint64_t(std::uint32_t(cfg.seed)) * 0x9E3779B1ull + 7)) {}

    ModelTreeResult run(const Tally& t) {
        // Whole numbers, so `leaves.count` leaves are kept exactly (a running double sum of the ratio can end one short).
        seen_ = 0;
        rawN_ = std::int64_t(std::llround(t.rawLeaves));
        keepN_ = std::min(rawN_, std::int64_t(std::llround(t.leaves)));
        if (c_.kind == Kind::Grass)
            grass();
        else {
            if (c_.kind == Kind::Bush)
                bush();
            else
                trunk();
            roots();
        }
        finish();
        ModelTreeResult r;
        r.stats = stats_;
        r.stats.vertices = m_.vertex_count();
        r.stats.triangles = m_.triangle_count();
        r.mesh = std::move(m_);
        return r;
    }

private:
    const Cfg& c_;
    std::uint64_t id_;
    ModelMesh m_;
    ModelTreeStats stats_;
    std::int64_t rawN_ = 0, keepN_ = 0, seen_ = 0;  // leaves the tree grows, leaves kept, leaves met so far

    std::uint32_t vert(Vec3 p, Vec3 n, Vec2 uv, Vec3 col, Vec4 wind) {
        m_.positions.push_back(p);
        m_.normals.push_back(n);
        m_.uvs.push_back(uv);
        m_.colors.push_back({col, 1});
        m_.windData.push_back(wind);
        return std::uint32_t(m_.positions.size() - 1);
    }
    void tri(std::uint32_t a, std::uint32_t b, std::uint32_t c, std::uint32_t part) {
        m_.indices.push_back(a);
        m_.indices.push_back(b);
        m_.indices.push_back(c);
        m_.triParts.push_back(part);
    }
    bool accept_leaf() {
        if (keepN_ >= rawN_) return true;
        // the leaf number i is kept when it moves floor(i * keep / raw) up: exactly `keep` of the `raw` leaves, spread evenly
        const std::int64_t i = seen_++;
        const std::int64_t after = (i + 1) * keepN_ / rawN_;
        return after > i * keepN_ / rawN_ && after <= keepN_;
    }
    float phase_of(std::uint64_t id) const { return float(mix64(id ^ 0x5bd1e995ull) >> 40) / 16777216.0f; }

    // A tapered tube along the path, ending in a point (or a slanted break); rings of `sides` + 1 vertices (the seam is doubled).
    void tube(const Path& path, const TubeStyle& st) {
        const int segs = path.segs(), sides = st.sides;
        const float r0 = path.rad[0];
        const float wraps = std::max(1.0f, std::floor(kTau * r0 + 0.5f));
        const float vScale = wraps / (kTau * r0);
        std::vector<Vec3> T(std::size_t(segs) + 1);
        for (int k = 0; k <= segs; ++k) {
            const int a = std::max(k - 1, 0), b = std::min(k + 1, segs);
            T[std::size_t(k)] = normalize(path.p[std::size_t(b)] - path.p[std::size_t(a)]);
            if (length_sq(T[std::size_t(k)]) < 0.5f) T[std::size_t(k)] = {0, 1, 0};
        }
        Vec3 N, B;
        basis(T[0], N, B);
        const std::uint32_t first = std::uint32_t(m_.positions.size());
        float dist = 0;
        for (int k = 0; k <= segs; ++k) {
            const Vec3 t = T[std::size_t(k)];
            if (k > 0) {
                dist += length(path.p[std::size_t(k)] - path.p[std::size_t(k) - 1]);
                Vec3 n2 = N - t * dot(N, t);
                if (length_sq(n2) < 1e-6f) basis(t, n2, B);
                N = normalize(n2);
            }
            B = cross(t, N);
            const Vec4 wind = st.wind ? Vec4{0, path.g[std::size_t(k)], 0, path.phase} : Vec4{};
            for (int i = 0; i <= sides; ++i) {
                const float th = kTau * float(i % sides) / float(sides);
                const Vec3 radial = N * det::cos(th) + B * det::sin(th);
                vert(path.p[std::size_t(k)] + radial * path.rad[std::size_t(k)], radial,
                     {wraps * float(i) / float(sides), dist * vScale}, st.color, wind);
            }
        }
        const std::uint32_t row = std::uint32_t(sides + 1);
        for (int k = 0; k < segs; ++k)
            for (int i = 0; i < sides; ++i) {
                const std::uint32_t a = first + std::uint32_t(k) * row + std::uint32_t(i), b = a + 1, cc = a + row,
                                    d = cc + 1;
                tri(a, b, cc, st.part);
                tri(b, d, cc, st.part);
            }
        // the tip
        const Vec3 t = T[std::size_t(segs)];
        const float rEnd = path.rad[std::size_t(segs)];
        Vec3 apex = path.p[std::size_t(segs)] + t * (rEnd * 1.2f), apexN = t;
        if (st.broken) {
            apex = path.p[std::size_t(segs)] + t * (rEnd * 0.25f) + N * (rEnd * 0.5f);
            apexN = normalize(t + N * 0.5f);
        }
        const std::uint32_t top = vert(apex, apexN, {wraps * 0.5f, (dist + rEnd) * vScale}, st.color,
                                       st.wind ? Vec4{0, path.g[std::size_t(segs)], 0, path.phase} : Vec4{});
        const std::uint32_t lastRing = first + std::uint32_t(segs) * row;
        for (int i = 0; i < sides; ++i) tri(lastRing + std::uint32_t(i), lastRing + std::uint32_t(i) + 1, top, st.part);
    }

    // ---- leaves ------------------------------------------------------------------------------------------------------------

    Vec3 leaf_color(Rng& rng) const {
        const float v = rng.range(0.85f, 1.15f);
        const float vr = rng.range(0.92f, 1.08f);
        const float vb = rng.range(0.9f, 1.1f);
        return clamp01({c_.spec.leaf.x * v * vr, c_.spec.leaf.y * v, c_.spec.leaf.z * v * vb});
    }

    // One card (a quad whose attached edge is at `base`, the long axis along `dir`, facing about `face`).
    void card(Vec3 base, Vec3 dir, Vec3 W, float size, Vec3 col, float g, float phase) {
        const float hw = size * 0.5f;
        const Vec3 tip = base + dir * size;
        const Vec3 dark = clamp01(col * 0.8f);
        const std::uint32_t a = vert(base - W * hw, normalize(cross(W, dir)), {0, 1}, dark, {0, g, 0.25f, phase});
        const std::uint32_t b = vert(base + W * hw, normalize(cross(W, dir)), {1, 1}, dark, {0, g, 0.25f, phase});
        const std::uint32_t cc = vert(tip + W * hw, normalize(cross(W, dir)), {1, 0}, col, {0, g, 1, phase});
        const std::uint32_t d = vert(tip - W * hw, normalize(cross(W, dir)), {0, 0}, col, {0, g, 1, phase});
        tri(a, b, cc, kLeaves);
        tri(a, cc, d, kLeaves);
    }

    void leaf_mesh(Vec3 base, Vec3 dir, Vec3 W, float size, Vec3 col, float g, float phase) {
        const Vec3 n = normalize(cross(W, dir));
        const float hw = size * 0.28f;
        const Vec3 mid = base + dir * (size * 0.45f);
        const Vec3 pos[5] = {base, mid + W * hw - n * (size * 0.04f), base + dir * (size * 0.5f) + n * (size * 0.1f),
                             mid - W * hw - n * (size * 0.04f), base + dir * size - n * (size * 0.08f)};
        // B, R, M, L, T
        static constexpr int kTris[4][3] = {{0, 1, 2}, {0, 2, 3}, {2, 1, 4}, {2, 4, 3}};
        Vec3 nrm[5] = {};
        for (const auto& t : kTris) {
            const Vec3 fn = cross(pos[t[1]] - pos[t[0]], pos[t[2]] - pos[t[0]]);
            for (int k = 0; k < 3; ++k) nrm[t[k]] += fn;
        }
        const Vec2 uv[5] = {{0.5f, 1}, {1, 0.5f}, {0.5f, 0.5f}, {0, 0.5f}, {0.5f, 0}};
        const float b[5] = {0.25f, 0.7f, 0.6f, 0.7f, 1};
        std::uint32_t id[5];
        for (int k = 0; k < 5; ++k) {
            Vec3 nn = normalize(nrm[k]);
            if (length_sq(nn) < 0.5f) nn = n;
            id[k] = vert(pos[k], nn, uv[k], k == 0 ? clamp01(col * 0.8f) : col, {0, g, b[k], phase});
        }
        for (const auto& t : kTris) tri(id[t[0]], id[t[1]], id[t[2]], kLeaves);
    }

    // A strip along `pts` (a frond or a blade): two vertices per point, one at the tip.
    void ribbon(const std::vector<Vec3>& pts, const std::vector<float>& half, Vec3 face, Vec3 col, float g0,
                float phase) {
        const int S = int(pts.size()) - 1;
        std::vector<Vec3> W(std::size_t(S) + 1), Nn(std::size_t(S) + 1);
        for (int k = 0; k <= S; ++k) {
            const int a = std::min(k, S - 1);
            const Vec3 t = normalize(pts[std::size_t(a) + 1] - pts[std::size_t(a)]);
            Vec3 w = normalize(cross(t, face));
            if (length_sq(w) < 0.5f) w = {1, 0, 0};
            W[std::size_t(k)] = w;
            Nn[std::size_t(k)] = normalize(cross(w, t));
        }
        std::uint32_t L[kFrondSegments + 1], R[kFrondSegments + 1];
        for (int k = 0; k < S; ++k) {
            const float s = float(k) / float(S);
            const Vec3 cc = clamp01(col * (0.7f + 0.35f * s));
            const float g = g0 + (1 - g0) * s;
            const Vec4 wd{0, g, 0.2f + 0.8f * s, phase};
            const Vec3 w = W[std::size_t(k)] * half[std::size_t(k)];
            L[k] = vert(pts[std::size_t(k)] - w, Nn[std::size_t(k)], {0, 1 - s}, cc, wd);
            R[k] = vert(pts[std::size_t(k)] + w, Nn[std::size_t(k)], {1, 1 - s}, cc, wd);
        }
        const std::uint32_t tip =
            vert(pts[std::size_t(S)], Nn[std::size_t(S)], {0.5f, 0}, clamp01(col * 1.05f), {0, 1, 1, phase});
        for (int k = 0; k + 1 < S; ++k) {
            tri(L[k], R[k], R[k + 1], kLeaves);
            tri(L[k], R[k + 1], L[k + 1], kLeaves);
        }
        tri(L[S - 1], R[S - 1], tip, kLeaves);
    }

    // `n` leaves along a thin branch: the last one at its tip.
    void leaves_on(const Path& br, double nominalLen, std::uint64_t id) {
        if (!leafy(c_)) return;
        const int n = int(std::min(leaves_on_length(c_.density, nominalLen), 1e6));
        for (int i = 0; i < n; ++i) {
            if (!accept_leaf()) continue;
            Rng lr(child_id(id, 10, std::uint64_t(i)));
            const float t = n == 1 ? 1.0f : 0.25f + 0.75f * float(i + 1) / float(n);
            const Sample sm = sample_path(br, t);
            const float spread = lr.range(25, 70);
            const float turn = lr.next();
            Vec3 dir = perturb(sm.tan, radians(spread), float(i) * kGolden + turn);
            dir = normalize(dir + Vec3{0, 0.25f, 0});
            const float faceX = lr.sym() * 0.5f;
            const float faceZ = lr.sym() * 0.5f;
            const Vec3 face = normalize(Vec3{faceX, 1, faceZ});
            const float size = c_.size * lr.range(0.8f, 1.15f);
            const Vec3 col = leaf_color(lr);
            Vec3 W = normalize(cross(dir, face));
            if (length_sq(W) < 0.5f) W = {1, 0, 0};
            if (c_.mode == "mesh") {
                leaf_mesh(sm.pos, dir, W, size, col, sm.g, br.phase);
            } else {
                card(sm.pos, dir, W, size, col, sm.g, br.phase);
                if (c_.cross) card(sm.pos, dir, normalize(cross(dir, W)), size, col, sm.g, br.phase);
            }
            ++stats_.leaves;
        }
    }

    // ---- branches ----------------------------------------------------------------------------------------------------------

    void twigs(const Path& br, const ModelTreeLevel& L, double nominalBranch, float realLen, std::uint64_t id) {
        for (int j = 0; j < L.children; ++j) {
            const std::uint64_t cid = child_id(id, 1, std::uint64_t(j));
            Rng rng(cid);
            const float t = 0.55f + 0.45f * (float(j) + rng.range(0.2f, 0.8f)) / float(L.children);
            const Sample sm = sample_path(br, t);
            const float spread = rng.range(30, 60);
            const float turn = rng.next() * kTau;
            const Vec3 dir = perturb(sm.tan, radians(spread), float(j) * kGolden + turn);
            const float len = realLen * 0.4f * rng.range(0.85f, 1.0f);
            Grow gw;
            gw.curl = L.curl;
            gw.gravity = L.gravity;
            gw.lightPull = L.lightPull;
            Path path =
                make_path(sm.pos, dir, len, std::max(sm.rad * 0.6f, 0.003f), 0.85f, kTwigSegments, gw, rng, sm.g, 1);
            path.phase = rng.next();
            TubeStyle st;
            st.sides = kTwigSides;
            st.color = bark_color(rng, 1.0f);
            tube(path, st);
            ++stats_.twigs;
            leaves_on(path, nominalBranch * 0.4, cid);
        }
    }

    Vec3 bark_color(Rng& rng, float shade) const { return clamp01(c_.spec.bark * (rng.range(0.9f, 1.1f) * shade)); }

    // The branches of level `level` on `parent`. `trunkLevel`: the parent is the trunk (or the bush's bare ground, `virt`).
    void grow_level(const Path& parent, int level, double nominal, float realLen, bool trunkLevel, bool virt,
                    std::uint64_t id) {
        const ModelTreeLevel& L = c_.levels[std::size_t(level)];
        const int whorls = trunkLevel && !virt && c_.whorls > 0 ? c_.whorls : 0;
        const int n = whorls > 0 ? whorls * L.count : L.count;
        const double childNominal = nominal * double(L.length);
        const Spec& sp = c_.spec;
        for (int i = 0; i < n; ++i) {
            const std::uint64_t cid = child_id(id, 2 + std::uint64_t(level), std::uint64_t(i));
            Rng rng(cid);
            float t = 0, az = 0, u = 0;
            Sample sm;
            float shape = 1;
            if (virt) {
                az = (float(i) + rng.next() * 0.5f) * kGolden;
                const float rr = rng.range(0, 0.06f * c_.height);
                sm.pos = {det::cos(az) * rr, 0, det::sin(az) * rr};
                sm.rad = parent.rad[0];
            } else {
                if (trunkLevel) {
                    if (whorls > 0) {
                        const int w = i / L.count, j = i % L.count;
                        t = sp.from + (sp.to - sp.from) * (float(w) + 0.5f) / float(whorls);
                        az = (float(j) + 0.5f * float(w & 1) + rng.range(-0.1f, 0.1f)) / float(L.count) * kTau;
                    } else {
                        t = sp.from + (sp.to - sp.from) * (float(i) + rng.range(0.15f, 0.85f)) / float(n);
                        az = float(i) * kGolden + rng.range(-0.3f, 0.3f);
                    }
                    u = (t - sp.from) / std::max(sp.to - sp.from, 0.01f);
                    shape = sp.conical ? std::max(0.12f, 1.0f - 0.85f * u) : 0.55f + 0.45f * det::sin(kPi * u);
                } else {
                    t = 0.22f + 0.73f * (float(i) + rng.range(0.15f, 0.85f)) / float(n);
                    az = float(i) * kGolden + rng.range(-0.4f, 0.4f);
                    shape = 1.0f - 0.35f * t;
                }
                sm = sample_path(parent, t);
            }
            if (virt) sm.tan = {0, 1, 0};
            float length = realLen * L.length * shape * rng.range(0.8f, 1.0f);
            bool broken = false;
            if (sp.broken && rng.next() < 0.45f) {
                broken = true;
                length *= rng.range(0.35f, 0.8f);
            }
            const float angle = std::clamp(L.angle * rng.range(0.85f, 1.15f), 0.0f, 180.0f);
            const Vec3 dir = perturb(sm.tan, radians(angle), az);
            Grow gw;
            gw.curl = L.curl;
            gw.gravity = L.gravity;
            gw.lightPull = L.lightPull;
            Path bp = make_path(sm.pos, dir, length, std::max(sm.rad * L.radius, 0.004f), 0.85f,
                                level_segments(c_, level), gw, rng, virt ? 0.0f : sm.g, 1);
            bp.phase = rng.next();
            TubeStyle st;
            st.sides = level_sides(c_, level);
            st.color = bark_color(rng, 1.0f);
            st.broken = broken;
            tube(bp, st);
            ++stats_.branches;
            if (std::size_t(level) + 1 < c_.levels.size())
                grow_level(bp, level + 1, childNominal, length, false, false, cid);
            if (L.children > 0)
                twigs(bp, L, childNominal, length, cid);
            else if (std::size_t(level) + 1 == c_.levels.size())
                leaves_on(bp, childNominal, cid);
        }
    }

    void trunk() {
        Rng rt(child_id(id_, 0, 1));
        const Spec& sp = c_.spec;
        Grow gw;
        gw.curl = sp.curl;
        gw.lean = radians(sp.bend) / float(c_.trunkSegs);
        const float az = rt.next() * kTau;
        gw.leanDir = {det::cos(az), 0, det::sin(az)};
        const float len = c_.height * (sp.broken ? 0.88f : 1.0f);
        Path tp = make_path({0, 0, 0}, {0, 1, 0}, len, c_.trunkRadius, c_.taper, c_.trunkSegs, gw, rt, 0, 0);
        for (int k = 0; k <= tp.segs(); ++k) {
            const float s = float(k) / float(tp.segs());
            const float f = std::max(0.0f, 1.0f - s * 10.0f);
            tp.rad[std::size_t(k)] *= 1.0f + sp.flare * f * f;
            if (c_.kind == Kind::Palm && (k & 1)) tp.rad[std::size_t(k)] *= 1.08f;
        }
        tp.phase = phase_of(id_);
        TubeStyle st;
        st.part = kTrunk;
        st.sides = c_.sides;
        st.color = bark_color(rt, 1.0f);
        st.broken = sp.broken;
        tube(tp, st);
        if (!c_.levels.empty()) grow_level(tp, 0, c_.height, len, true, false, id_);
        if (c_.kind == Kind::Palm) fronds(tp);
    }

    void bush() {
        Path virt;
        virt.p = {{0, 0, 0}, {0, c_.height, 0}};
        virt.rad = {c_.trunkRadius, c_.trunkRadius};
        virt.g = {0, 0};
        if (!c_.levels.empty()) grow_level(virt, 0, c_.height, c_.height, true, true, id_);
    }

    void fronds(const Path& tp) {
        if (!leafy(c_)) return;
        const int n = frond_count(c_);
        const Vec3 top = tp.p.back();
        for (int i = 0; i < n; ++i) {
            if (!accept_leaf()) continue;
            Rng fr(child_id(id_, 20, std::uint64_t(i)));
            const float az = float(i) * kGolden + fr.range(-0.2f, 0.2f);
            const float pitch = radians(fr.range(30, 70));
            Vec3 d{det::cos(az) * det::cos(pitch), det::sin(pitch), det::sin(az) * det::cos(pitch)};
            const float len = c_.size * fr.range(0.85f, 1.05f);
            const float droop = fr.range(0.18f, 0.32f);
            std::vector<Vec3> pts{top + Vec3{0, c_.trunkRadius * 0.3f, 0}};
            std::vector<float> half;
            for (int k = 0; k < kFrondSegments; ++k) {
                d = normalize(d + Vec3{0, -droop, 0});
                pts.push_back(pts.back() + d * (len / float(kFrondSegments)));
            }
            const float wmax = c_.size * 0.09f;
            for (int k = 0; k < kFrondSegments; ++k) {
                const float s = float(k) / float(kFrondSegments);
                half.push_back(wmax * (0.15f + 0.85f * det::sin(kPi * (0.1f + 0.85f * s))));
            }
            half.push_back(0);
            const Vec3 col = leaf_color(fr);
            const float phase = fr.next();
            ribbon(pts, half, {0, 1, 0}, col, 0.2f, phase);
            ++stats_.leaves;
        }
    }

    void grass() {
        if (!leafy(c_)) return;
        const int n = blade_count(c_);
        for (int i = 0; i < n; ++i) {
            if (!accept_leaf()) continue;
            Rng br(child_id(id_, 30, std::uint64_t(i)));
            const float az = float(i) * kGolden + br.range(-0.4f, 0.4f);
            const Vec3 radial{det::cos(az), 0, det::sin(az)};
            const float rr = br.range(0.0f, 0.05f * c_.height + 0.01f);
            const float lean = radians(br.range(5, 35));
            Vec3 d = normalize(radial * det::sin(lean) + Vec3{0, det::cos(lean), 0});
            const float len = c_.height * br.range(0.55f, 1.0f);
            const float bendAmt = br.range(0.1f, 0.3f);
            std::vector<Vec3> pts{radial * rr};
            std::vector<float> half;
            for (int k = 0; k < kBladeSegments; ++k) {
                d = normalize(d + radial * bendAmt + Vec3{0, -0.05f, 0});
                pts.push_back(pts.back() + d * (len / float(kBladeSegments)));
                const float s = float(k) / float(kBladeSegments);
                half.push_back(std::max(c_.size * 0.5f * (1.0f - 0.85f * s * s), 0.0005f));
            }
            half.push_back(0);
            const Vec3 col = leaf_color(br);
            const float phase = br.next();
            ribbon(pts, half, radial, col, 0.0f, phase);
            ++stats_.leaves;
        }
    }

    void roots() {
        for (int j = 0; j < c_.rootCount; ++j) {
            Rng rr(child_id(id_, 40, std::uint64_t(j)));
            const float az = (float(j) + rr.range(0.0f, 0.4f)) / float(c_.rootCount) * kTau;
            const Vec3 out{det::cos(az), 0, det::sin(az)};
            const float pitch = radians(rr.range(10, 28));
            const Vec3 dir = out * det::cos(pitch) + Vec3{0, -det::sin(pitch), 0};
            Grow gw;
            gw.curl = 14;
            gw.gravity = 0.9f;
            const float r0 = c_.trunkRadius * 0.5f;
            Path rp = make_path(out * (c_.trunkRadius * 0.5f) + Vec3{0, r0 * 1.2f, 0}, dir,
                                c_.rootSpread * rr.range(0.7f, 1.0f), r0, 0.9f, kRootSegments, gw, rr, 0, 0);
            TubeStyle st;
            st.part = kRoots;
            st.sides = root_sides(c_);
            st.wind = false;
            st.color = bark_color(rr, 0.8f);
            tube(rp, st);
            ++stats_.roots;
        }
    }

    // r of the wind channel from the height, or the whole channel dropped; roots never move.
    void finish() {
        if (!c_.windData) {
            m_.windData.clear();
            return;
        }
        float top = 0;
        for (const Vec3& p : m_.positions) top = std::max(top, p.y);
        std::vector<char> isRoot(m_.windData.size(), 0);
        for (std::size_t t = 0; t < m_.triParts.size(); ++t)
            if (m_.triParts[t] == kRoots)
                for (std::size_t c = 0; c < 3; ++c) isRoot[m_.indices[t * 3 + c]] = 1;
        for (std::size_t k = 0; k < m_.windData.size(); ++k) {
            if (isRoot[k]) continue;
            const float t = top > 0 ? std::clamp(m_.positions[k].y / top, 0.0f, 1.0f) : 0.0f;
            m_.windData[k].x = t * t;
        }
    }
};

}  // namespace

ModelTreeStats model_tree_estimate(const ModelTreeParams& params) {
    const Cfg c = resolve(params);
    const Tally t = tally(c);
    ModelTreeStats s;
    s.branches = int(std::min(t.branches, 2e9));
    s.twigs = int(std::min(t.twigs, 2e9));
    s.roots = int(t.roots);
    s.leaves = int(std::min(t.leaves, 2e9));
    s.vertices = saturate(t.vertices);
    s.triangles = saturate(t.triangles);
    return s;
}

std::vector<ModelIssue> model_tree_problems(const ModelTreeParams& params) {
    std::vector<ModelIssue> out;
    const Cfg c = resolve(params);
    const Tally t = tally(c);
    if (c.kind == Kind::Grass && c.mode == "none") {
        out.push_back({"/leaves/mode", "a grass tuft is made of blades, so leaves.mode \"none\" leaves nothing to draw",
                       "Use \"cards\" (or leave `leaves` out)."});
        return out;
    }
    if (t.rawLeaves > 1e7) {  // `leaves.count` keeps few of them, but growing the others still takes the time
        out.push_back({"/leaves/density",
                       std::format("this tree would grow {} leaves before `leaves.count` keeps some of them, more than "
                                   "the 10000000 that can be counted",
                                   saturate(t.rawLeaves)),
                       "Lower `leaves.density`, or the branch counts of `levels`."});
        return out;
    }
    if (t.leaves > kTreeMaxLeaves) {
        const double suggest = std::floor(double(c.density) * kTreeMaxLeaves / t.rawLeaves * 10.0) / 10.0;
        out.push_back(
            {"/leaves/density",
             std::format("this tree would have {} leaves, more than the {} a tree may have", saturate(t.leaves),
                         kTreeMaxLeaves),
             std::format("Lower `leaves.density` to about {}, or lower the branch counts of `levels`.", suggest)});
        return out;
    }
    if (t.branches + t.twigs + t.roots > kTreeMaxBranches) {
        const std::size_t l = t.firstLevelOver >= 0 ? std::size_t(t.firstLevelOver)
                              : c.levels.empty()    ? 0
                                                    : c.levels.size() - 1;
        out.push_back(
            {c.levels.empty() ? "/rootCount" : std::format("/levels/{}/count", l),
             std::format("this tree would have {} branches and twigs, more than the {} a tree may have",
                         saturate(t.branches + t.twigs + t.roots), kTreeMaxBranches),
             "Lower the `count` of the levels (the branches multiply from level to level) or their `children`."});
        return out;
    }
    if (t.vertices > double(kMaxProceduralVertices)) {
        const bool leavesDominate = t.leaves * leaf_vertices(c) * 2 > t.vertices;
        out.push_back({leavesDominate ? "/leaves/count" : "/segments",
                       std::format("this tree would have {} vertices, more than the {} a mesh may have",
                                   saturate(t.vertices), kMaxProceduralVertices),
                       leavesDominate ? "Set `leaves.count` lower, or `leaves.mode` \"cards\" with \"cross\": false."
                                      : "Lower `segments` or `sides`, or the branch counts of `levels`."});
    }
    return out;
}

Result<ModelTreeResult> model_tree(const ModelTreeParams& params) {
    const std::vector<ModelIssue> problems = model_tree_problems(params);
    if (!problems.empty()) return make_error(problems[0].pointer + ": " + problems[0].message, problems[0].hint);
    const Cfg c = resolve(params);
    Grower g(c);
    return g.run(tally(c));
}

}  // namespace fa
