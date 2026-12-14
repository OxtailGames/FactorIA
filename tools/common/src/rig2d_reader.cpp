// read_rig2d (rig2d_internal.h): a 2D rig prefab as bones, IK2D chains and a template, for the clip generators.
#include <algorithm>
#include <cmath>
#include <filesystem>
#include <format>
#include <map>

#include "fa/core/det_math.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/tooling/project_fs.h"
#include "rig2d_internal.h"
#include "util.h"

namespace fa::assets_detail {

int Rig2D::find_bone(std::string_view name) const {
    for (std::size_t i = 0; i < bones.size(); ++i)
        if (bones[i].name == name) return int(i);
    return -1;
}

const Rig2DIkChain* Rig2D::find_ik(std::string_view boneName) const {
    for (const Rig2DIkChain& c : ik)
        if (c.bone == boneName) return &c;
    return nullptr;
}

namespace {

constexpr double kPi = 3.14159265358979;
constexpr int kMaxDepth = 64;
constexpr std::size_t kMaxEntities = 4096;

struct Ent {
    std::string name, path;
    const Json* node = nullptr;
    int parentBone = -1;  // index in Rig2D::bones of the nearest bone ancestor
    double x = 0, y = 0, rot = 0;
    double wx = 0, wy = 0, wa = 0;
};

double number_at(const Json& v, std::size_t i, double def) {
    if (v.is_array() && v.size() > i && v[i].is_number()) return v[i].get<double>();
    return def;
}

std::string describe_json_value(const Json& v) {
    if (v.is_null()) return "null";
    if (v.is_string()) return "the string \"" + v.get<std::string>() + "\"";
    if (v.is_boolean()) return "a boolean";
    if (v.is_array()) return "an array";
    if (v.is_object()) return "an object";
    return "a number";
}

// A number at `o[key]`: absent keeps `out`, a non-number is a teaching error (empty string = fine).
std::string read_number(const Json& o, const char* key, double& out, const std::string& where) {
    auto it = o.find(key);
    if (it == o.end()) return {};
    if (!it->is_number() || !std::isfinite(it->get<double>()))
        return std::format("{}/{}: must be a number, got {}. Write a number, e.g. 10.", where, key,
                           describe_json_value(*it));
    out = it->get<double>();
    return {};
}

struct Walker {
    std::string prefab;
    Rig2D& rig;
    std::vector<Ent> ents;
    std::string error;

    explicit Walker(std::string p, Rig2D& r) : prefab(std::move(p)), rig(r) {}

    // `ptr` is the JSON pointer of `node` in the prefab file ("/entity", "/entity/children/2"), for the errors.
    void walk(const Json& node, const std::string& ptr, const std::string& parentPath, int parentEnt, int parentBone,
              int depth) {
        if (!error.empty()) return;
        if (depth > kMaxDepth || ents.size() >= kMaxEntities) {
            error = std::format("{}: the entity tree is deeper than {} levels or has more than {} entities", prefab,
                                kMaxDepth, kMaxEntities);
            return;
        }
        if (!node.is_object()) {
            error = std::format("{} {}: an entity is not an object", prefab, ptr);
            return;
        }
        Ent e;
        if (node.contains("name") && !node["name"].is_string()) {
            error = std::format("{} {}/name: must be a string, got {}. Name every entity.", prefab, ptr,
                                describe_json_value(node["name"]));
            return;
        }
        e.name = node.contains("name") ? node["name"].get<std::string>() : std::string();
        e.node = &node;
        e.path = depth == 0 ? "" : (parentPath.empty() ? e.name : parentPath + "/" + e.name);
        const Json* comps =
            node.contains("components") && node["components"].is_object() ? &node["components"] : nullptr;
        // The prefab root is the origin of the rig: its own Transform is where the prefab is put, not part of the pose.
        if (depth > 0 && comps && comps->contains("Transform") && (*comps)["Transform"].is_object()) {
            const Json& t = (*comps)["Transform"];
            if (t.contains("position")) {
                e.x = number_at(t["position"], 0, 0);
                e.y = number_at(t["position"], 1, 0);
            }
            if (t.contains("rotation"))
                e.rot = t["rotation"].is_number() ? t["rotation"].get<double>() : number_at(t["rotation"], 2, 0);
        }
        double px = 0, py = 0, pa = 0;
        if (parentEnt >= 0) {
            const Ent& p = ents[std::size_t(parentEnt)];
            px = p.wx;
            py = p.wy;
            pa = p.wa;
        }
        const double rad = pa * kPi / 180.0;
        const double c = double(det::cos(float(rad))), s = double(det::sin(float(rad)));
        e.wx = px + c * e.x - s * e.y;
        e.wy = py + s * e.x + c * e.y;
        e.wa = pa + e.rot;
        int boneHere = -1;
        if (comps && comps->contains("Bone2D") && (*comps)["Bone2D"].is_object()) {
            const Json& b = (*comps)["Bone2D"];
            Rig2DBoneInfo info;
            info.name = e.name;
            info.path = e.path;
            info.parentIndex = parentBone;
            if (parentBone >= 0) info.parent = rig.bones[std::size_t(parentBone)].name;
            info.x = e.x;
            info.y = e.y;
            info.rotation = e.rot;
            const std::string where = std::format("{} entity '{}' /components/Bone2D", prefab, e.path);
            info.minAngle = -180.0;
            info.maxAngle = 180.0;
            for (auto [key, out] : {std::pair<const char*, double*>{"length", &info.length},
                                    {"minAngle", &info.minAngle},
                                    {"maxAngle", &info.maxAngle}}) {
                error = read_number(b, key, *out, where);
                if (!error.empty()) return;
            }
            info.hasLimits = b.contains("minAngle") || b.contains("maxAngle");
            info.worldX = e.wx;
            info.worldY = e.wy;
            info.worldAngle = e.wa;
            if (rig.find_bone(info.name) >= 0) {
                error = std::format("{}: two bones are named '{}' (the second at '{}')", prefab, info.name, e.path);
                return;
            }
            rig.bones.push_back(std::move(info));
            boneHere = int(rig.bones.size()) - 1;
        }
        e.parentBone = boneHere >= 0 ? boneHere : parentBone;
        const int me = int(ents.size());
        ents.push_back(e);
        const std::string myPath = ents[std::size_t(me)].path;  // a copy: `ents` grows below
        if (node.contains("children") && node["children"].is_array())
            for (std::size_t k = 0; k < node["children"].size(); ++k)
                walk(node["children"][k], std::format("{}/children/{}", ptr, k), myPath, me,
                     boneHere >= 0 ? boneHere : parentBone, depth + 1);
    }
};

}  // namespace

Result<Rig2D> read_rig2d(const std::string& projectDir, const std::string& prefabPath,
                         std::optional<std::string> templateId) {
    auto norm = fs::normalize_checked(prefabPath);
    if (!norm.ok() || norm->empty())
        return make_error(std::format("rig2d: '{}' is not a path inside the project", prefabPath),
                          "Give the prefab's project-relative path, e.g. \"prefabs/hero.prefab.json\".");
    // resolve_project_path refuses ".." and a symbolic link that leads out of the project, as every other reader does
    auto abs = resolve_project_path(projectDir, *norm);
    if (!abs.ok())
        return make_error(std::format("rig2d: '{}' cannot be read: {}", *norm, abs.error().message), abs.error().hint);
    auto text = tooling_detail::read_file(*abs);
    if (!text)
        return make_error(std::format("rig2d: the rig prefab '{}' does not exist", *norm),
                          "rig2d.create writes one; the path is project-relative, e.g. \"prefabs/hero.prefab.json\".");
    auto parsed = parse_json(*text, *norm);
    if (!parsed.ok()) return make_error(std::format("{}: {}", *norm, parsed.error().message), parsed.error().hint);
    if (!parsed->is_object() || !parsed->contains("entity") || !(*parsed)["entity"].is_object())
        return make_error(std::format("{} /entity: the file is not a prefab (no `entity` object)", *norm),
                          "A prefab is {\"format\":\"factoria.prefab/1\",\"entity\":{...}}.");
    const Json& root = (*parsed)["entity"];

    Rig2D rig;
    rig.prefab = *norm;
    rig.rootName = root.contains("name") && root["name"].is_string() ? root["name"].get<std::string>() : std::string();
    rig.puppetEyeOpen = root.contains("components") && root["components"].is_object() &&
                        root["components"].contains("Puppet2D") && root["components"]["Puppet2D"].is_object();
    Walker w(*norm, rig);
    w.walk(root, "/entity", "", -1, -1, 0);
    if (!w.error.empty()) return make_error(w.error, "Fix the prefab (or run rig2d.create again).");
    if (rig.bones.empty())
        return make_error(std::format("{}: no entity has a Bone2D component, so it is not a rig", *norm),
                          "rig2d.create builds a rig from named parts; bones.create adds a chain by hand.");

    // the bounds of the rest pose
    rig.minX = rig.minY = 1e30;
    rig.maxX = rig.maxY = -1e30;
    for (const Rig2DBoneInfo& b : rig.bones) {
        const double rad = b.worldAngle * kPi / 180.0;
        const double tx = b.worldX + b.length * double(det::cos(float(rad)));
        const double ty = b.worldY + b.length * double(det::sin(float(rad)));
        for (auto [px, py] : {std::pair{b.worldX, b.worldY}, std::pair{tx, ty}}) {
            rig.minX = std::min(rig.minX, px);
            rig.maxX = std::max(rig.maxX, px);
            rig.minY = std::min(rig.minY, py);
            rig.maxY = std::max(rig.maxY, py);
        }
    }

    // the template
    std::vector<std::string> names;
    for (const Rig2DBoneInfo& b : rig.bones) names.push_back(b.name);
    std::string id;
    if (templateId && !templateId->empty()) {
        if (!find_rig2d_template(*templateId))
            return make_error(std::format("rig2d: there is no template '{}'", *templateId),
                              did_you_mean(*templateId, rig2d_template_ids()));
        id = *templateId;
    } else {
        auto d = detect_rig2d_template(names);
        if (!d) {
            std::string list;
            for (const std::string& n : names) list += (list.empty() ? "" : ", ") + n;
            return make_error(std::format("{}: the bones ({}) match no 2D rig template", *norm, list),
                              "Name the bones as the template does (rig2d.templates lists them), or pass `template`: " +
                                  did_you_mean("humanoid_side", rig2d_template_ids()));
        }
        id = *d;
        rig.templateDetected = true;
        // humanoid and quadruped share their names: a spine that runs sideways is a quadruped
        if (id.rfind("humanoid", 0) == 0 || id == "quadruped") {
            const int sp = rig.find_bone("spine");
            if (sp >= 0) {
                const double a = rig.bones[std::size_t(sp)].worldAngle * kPi / 180.0;
                const bool horizontal = std::abs(double(det::cos(float(a)))) > std::abs(double(det::sin(float(a))));
                if (horizontal)
                    id = "quadruped";
                else if (id == "quadruped")
                    id = "humanoid_side";
            }
        }
        if (id.rfind("humanoid", 0) == 0) {
            const int l = rig.find_bone("arm_upper_l"), r = rig.find_bone("arm_upper_r");
            if (l >= 0 && r >= 0 && rig.height() > 0 &&
                std::abs(rig.bones[std::size_t(l)].worldX - rig.bones[std::size_t(r)].worldX) > 0.08 * rig.height())
                id = "humanoid_front";
            else
                id = "humanoid_side";
        }
    }
    const Rig2DTemplate& tmpl = *find_rig2d_template(id);
    rig.templateId = id;
    std::vector<std::string> missing;
    for (const Rig2DBoneDef& d : tmpl.bones)
        if (!d.optional && rig.find_bone(d.name) < 0) missing.push_back(d.name);
    if (!missing.empty()) {
        std::string list;
        for (const std::string& m : missing) list += (list.empty() ? "" : ", ") + m;
        return make_error(std::format("{}: the rig has no bone {} that template '{}' needs", *norm, list, id),
                          did_you_mean(missing.front(), names) +
                              " Rename the bones as the template does (rig2d.templates {\"template\":\"" + id +
                              "\"}), or pass another `template`.");
    }

    // roles and spring flags
    for (Rig2DBoneInfo& b : rig.bones)
        if (const Rig2DBoneDef* d = tmpl.find(b.name)) {
            b.role = d->role;
            b.side = d->side;
            b.spring = d->spring;
        }

    // IK2D chains
    for (const Ent& e : w.ents) {
        if (!e.node->contains("components") || !(*e.node)["components"].is_object() ||
            !(*e.node)["components"].contains("IK2D") || !(*e.node)["components"]["IK2D"].is_object())
            continue;
        const Json& ik = (*e.node)["components"]["IK2D"];
        Rig2DIkChain c;
        c.bone = e.name;
        c.boneIndex = rig.find_bone(e.name);
        if (c.boneIndex < 0) continue;  // IK2D on an entity that is not a bone: not part of the rig
        const std::string where = std::format("{} entity '{}' /components/IK2D", *norm, e.path);
        double chain = 2;
        if (std::string err = read_number(ik, "chainLength", chain, where); !err.empty())
            return make_error(err, "chainLength is how many bones the chain has, e.g. 2.");
        c.chainLength = int(std::clamp(chain, 1.0, 64.0));
        if (ik.contains("bend")) {
            if (!ik["bend"].is_string() ||
                (ik["bend"].get<std::string>() != "negative" && ik["bend"].get<std::string>() != "positive"))
                return make_error(std::format("{}/bend: must be \"positive\" or \"negative\", got {}", where,
                                              describe_json_value(ik["bend"])),
                                  "Write \"negative\" for a knee that folds clockwise, \"positive\" otherwise.");
            c.bendNegative = ik["bend"].get<std::string>() == "negative";
        }
        if (!ik.contains("target") || !ik["target"].is_string() || ik["target"].get<std::string>().empty())
            return make_error(std::format("{} {}: IK2D on '{}' has no `target` entity name", *norm, e.path, e.name),
                              "IK2D.target is the name of the entity the foot or hand is brought to.");
        c.target = ik["target"].get<std::string>();
        const Ent* t = nullptr;
        for (const Ent& o : w.ents)
            if (o.name == c.target) {
                t = &o;
                break;
            }
        if (!t) {
            std::vector<std::string> all;
            for (const Ent& o : w.ents) all.push_back(o.name);
            return make_error(std::format("{} {}: IK2D on '{}' targets '{}', which is not an entity of the prefab",
                                          *norm, e.path, e.name, c.target),
                              did_you_mean(c.target, all));
        }
        c.targetPath = t->path;
        c.targetX = t->x;
        c.targetY = t->y;
        c.targetWorldX = t->wx;
        c.targetWorldY = t->wy;
        for (const Rig2DIkDef& d : tmpl.ik)
            if (d.bone == c.bone) c.kind = d.kind;
        rig.ik.push_back(std::move(c));
    }
    return rig;
}

}  // namespace fa::assets_detail
