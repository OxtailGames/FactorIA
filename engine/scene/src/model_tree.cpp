// The `tree` operation of a model document: see fa/scene/model_tree.h.
#include "fa/scene/model_tree.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <optional>

#include "fa/core/strings.h"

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

constexpr NumberSpec kLevelFields[] = {
    {"count", true, 6, 1, 64},     {"angle", false, 50, 0, 180}, {"length", false, 0.6, 0.02, 2},
    {"radius", false, 0.5, 0.05, 1}, {"curl", false, 10, 0, 90},   {"gravity", false, 0, -1, 1},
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
            out.push_back({at + "/" + key,
                           std::format("{} {} is outside {} to {}", key, x, spec->min, spec->max),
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

constexpr NumberSpec kLeafFields[] = {{"size", false, 0.3, 0.01, 5}, {"density", false, 20, 0, 400}, {"count", true, 0, 0, 50000}};

std::vector<ModelIssue> model_tree_leaves_problems(const Json& leaves) {
    std::vector<ModelIssue> out;
    if (!leaves.is_object()) {
        out.push_back({"", "leaves must be an object, got " + describe_json_value(leaves),
                       "Example: {\"mode\": \"cards\", \"size\": 0.3, \"density\": 20}."});
        return out;
    }
    std::vector<std::string> keys = {"mode", "size", "density", "count", "material"};
    for (auto it = leaves.begin(); it != leaves.end(); ++it)
        if (std::find(keys.begin(), keys.end(), it.key()) == keys.end())
            out.push_back({"/" + it.key(), "unknown leaves field \"" + it.key() + "\"",
                           did_you_mean(it.key(), keys) + " Fields: " + join(keys, ", ") + "."});
    if (leaves.contains("mode")) {
        const Json& m = leaves["mode"];
        if (!m.is_string() || std::find(kLeafModes.begin(), kLeafModes.end(), m.get<std::string>()) == kLeafModes.end())
            out.push_back({"/mode", "leaves.mode must be one of \"cards\", \"mesh\", \"none\", got " + describe_json_value(m),
                           m.is_string() ? did_you_mean(m.get<std::string>(), kLeafModes) : "Use \"cards\"."});
    }
    if (leaves.contains("material") && !leaves["material"].is_string())
        out.push_back({"/material", "leaves.material must be a key of the document's `materials`, got " +
                                        describe_json_value(leaves["material"]),
                       "Example: \"leaf\"."});
    check_numbers(leaves, kLeafFields, std::size(kLeafFields), "", out);
    return out;
}

ModelOpInfo model_tree_op_info() {
    std::vector<ModelFieldInfo> f;
    ModelFieldInfo preset = mk("preset", "choice",
                               "The kind of plant; it decides every field left out. oak: a broad trunk, spreading branches and a round crown. "
                               "conifer: a straight trunk with whorls of drooping branches, narrow at the top. palm: a bare curved trunk with "
                               "fronds at the top. bush: no trunk, many stems from the ground. dead: bare branches, no leaves. grass: a tuft "
                               "of blades (cards).",
                               Json("oak"));
    preset.choices = kPresets;
    f.push_back(preset);
    f.push_back(mk("seed", "integer", "Picks the shapes: the same seed and fields give the same tree, vertex for vertex.", Json(1), 0,
                   2147483647));
    f.push_back(mk("height", "number", "Height of the trunk in metres (the crown comes on top). Left out: the preset's (oak 6, conifer 9, palm 7, bush 1.2, dead 5, grass 0.5).",
                   std::nullopt, 0.05, 200));
    f.push_back(mk("trunkRadius", "number", "Radius of the trunk at the ground in metres. Left out: the preset's (about height / 24).", std::nullopt,
                   0.002, 10));
    f.push_back(mk("trunkTaper", "number", "How much the trunk narrows going up: 0 keeps its radius, 1 ends in a point at the top. Left out: the preset's.",
                   std::nullopt, 0, 1));
    ModelFieldInfo levels = mk("levels", "treelevels",
                               "The branching, a list of up to 4 levels: level 0 grows on the trunk, level 1 on the branches of level 0, and so on. "
                               "Each level is an object with `count` (branches per parent, 1 to 64, default 6), `angle` (degrees from the parent, "
                               "0 to 180, default 50), `length` (fraction of the parent's length, 0.02 to 2, default 0.6), `radius` (fraction of "
                               "the parent's radius where it starts, 0.05 to 1, default 0.5), `curl` (degrees of random bend per segment, 0 to 90, "
                               "default 10), `gravity` (-1 rises to 1 droops, default 0), `lightPull` (0 to 1: turns up towards the sky, default "
                               "0.2) and `children` (twigs that fork near the tip of each branch and carry the leaves, 0 to 16, default 0). "
                               "Left out: the preset's levels; [] is a bare trunk.");
    levels.minItems = 0;
    levels.maxItems = 4;
    f.push_back(levels);
    f.push_back(mk("rootCount", "integer", "Roots that spread over the ground at the foot of the trunk (part `roots`). 0: none. Left out: the preset's.",
                   std::nullopt, 0, 12));
    f.push_back(mk("rootSpread", "number", "How far the roots reach from the trunk, in metres. Left out: the preset's (about the trunk radius times 4).",
                   std::nullopt, 0, 20));
    f.push_back(mk("leaves", "treeleaves",
                   "The foliage, an object: `mode` (\"cards\": crossed quads for a leaf texture, the default; \"mesh\": a small leaf "
                   "mesh; \"none\"), `size` (metres, 0.01 to 5, default 0.3: the side of a card or the length of a leaf), `density` (leaves per "
                   "metre of the thinnest branches, 0 to 400, default 20), `count` (at most this many leaves in all, 0 to 50000; "
                   "0 = as many as `density` gives) and `material` (a key of the document's `materials`; left out: \"leaf\" when the "
                   "document has it, else the node's own). Left out: the preset's foliage."));
    f.push_back(mk("windData", "boolean",
                   "Write the wind channel: per vertex, r = trunk bend (0 at the foot, 1 at the top), g = branch weight (0 where the "
                   "branch starts, 1 at its tip), b = leaf flutter, a = a phase from 0 to 1 per branch. It is saved as COLOR_1 of the baked "
                   ".glb and read by a wind material (docs/MODELING.md, \"Wind data\"). false: no wind data.",
                   Json(true)));
    f.push_back(mk("segments", "integer", "Pieces along the trunk and along each branch: more is smoother and heavier.", Json(8), 2, 32));
    f.push_back(mk("sides", "integer", "Sides round the trunk (branches and roots use fewer): more is rounder and heavier.", Json(8), 3, 32));
    f.push_back(mk("barkMaterial", "string",
                   "A key of the document's `materials` for the `trunk`, `branches` and `roots` parts. Left out: \"bark\" when the document has it, "
                   "else the node's own `material`."));
    ModelOpInfo op;
    op.op = "tree";
    op.kind = "primitive";
    op.doc =
        "A tree, bush, palm or tuft of grass grown from a few numbers: a trunk that tapers, branches in up to 4 levels, roots and "
        "leaves (crossed cards or small meshes). The same `seed` and fields give the same tree. The result has the parts `trunk`, "
        "`branches`, `leaves` and `roots`, uvs in metres along the bark, and (`windData` on) a per-vertex wind channel for a wind "
        "material. Put `seed`, `height` and the branching in knobs and model.variants makes a forest from one document. It is a "
        "primitive: `align` places it vertically. The grower itself lands in a later package: until then a document with a `tree` "
        "node reads and validates, but evaluating it fails with an error that says so.";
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
        if (l.contains("material") && l["material"].is_string()) t.leaves.material = l["material"].get<std::string>();
    }
    if (p.contains("windData") && p["windData"].is_boolean()) t.windData = p["windData"].get<bool>();
    t.segments = whole(p, "segments", t.segments);
    t.sides = whole(p, "sides", t.sides);
    if (p.contains("barkMaterial") && p["barkMaterial"].is_string()) t.barkMaterial = p["barkMaterial"].get<std::string>();
    return t;
}

Result<ModelMesh> model_tree(const ModelTreeParams& params) {
    return make_error(
        std::format("the tree grower lands in a later package of this milestone: a `tree` node (preset \"{}\") reads and validates, but "
                    "makes no mesh yet",
                    params.preset),
        "Until then model a tree with primitives (cylinder, cone, sphere) or the sdf op, and keep the `tree` node out of the document "
        "or set \"enabled\": false on it.");
}

}  // namespace fa
