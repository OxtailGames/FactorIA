// read_rig2d (rig2d_internal.h): a 2D rig prefab as bones, IK2D chains and a template, for the clip generators.
#include <algorithm>
#include <cmath>
#include <filesystem>
#include <format>
#include <map>

#include "fa/core/det_math.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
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

struct Walker {
    std::string prefab;
    Rig2D& rig;
    std::vector<Ent> ents;
    std::string error;

    explicit Walker(std::string p, Rig2D& r) : prefab(std::move(p)), rig(r) {}

    void walk(const Json& node, const std::string& parentPath, int parentEnt, int parentBone, int depth) {
        if (!error.empty()) return;
        if (depth > kMaxDepth || ents.size() >= kMaxEntities) {
            error = std::format("{}: the entity tree is deeper than {} levels or has more than {} entities", prefab,
                                kMaxDepth, kMaxEntities);
            return;
        }
        if (!node.is_object()) {
            error = std::format("{}: an entity is not an object", prefab);
            return;
        }
        Ent e;
        e.name = node.value("name", std::string());
        e.node = &node;
        e.path = depth == 0 ? "" : (parentPath.empty() ? e.name : parentPath + "/" + e.name);
        const Json* comps =
            node.contains("components") && node["components"].is_object() ? &node["components"] : nullptr;
        if (comps && comps->contains("Transform") && (*comps)["Transform"].is_object()) {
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
        const double rad = pa * 3.14159265358979 / 180.0;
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
            info.length = b.value("length", 0.0);
            info.hasLimits = b.contains("minAngle") || b.contains("maxAngle");
            info.minAngle = b.value("minAngle", -180.0);
            info.maxAngle = b.value("maxAngle", 180.0);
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
            for (const Json& kid : node["children"])
                walk(kid, myPath, me, boneHere >= 0 ? boneHere : parentBone, depth + 1);
    }
};

}  // namespace

Result<Rig2D> read_rig2d(const std::string& projectDir, const std::string& prefabPath,
                         std::optional<std::string> templateId) {
    namespace stdfs = std::filesystem;
    auto norm = fs::normalize_checked(prefabPath);
    if (!norm.ok() || norm->empty())
        return make_error(std::format("rig2d: '{}' is not a path inside the project", prefabPath),
                          "Give the prefab's project-relative path, e.g. \"prefabs/hero.prefab.json\".");
    const std::u8string rel8(norm->begin(), norm->end());
    const stdfs::path abs = stdfs::path(projectDir) / stdfs::path(rel8);
    auto text = tooling_detail::read_file(abs);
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
    rig.rootName = root.value("name", std::string());
    Walker w(*norm, rig);
    w.walk(root, "", -1, -1, 0);
    if (!w.error.empty()) return make_error(w.error, "Fix the prefab (or run rig2d.create again).");
    if (rig.bones.empty())
        return make_error(std::format("{}: no entity has a Bone2D component, so it is not a rig", *norm),
                          "rig2d.create builds a rig from named parts; bones.create adds a chain by hand.");

    // the bounds of the rest pose
    rig.minX = rig.minY = 1e30;
    rig.maxX = rig.maxY = -1e30;
    for (const Rig2DBoneInfo& b : rig.bones) {
        const double rad = b.worldAngle * 3.14159265358979 / 180.0;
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
        if (id.rfind("humanoid", 0) == 0) {
            const int l = rig.find_bone("arm_upper_l"), r = rig.find_bone("arm_upper_r");
            if (l >= 0 && r >= 0 && rig.height() > 0 &&
                std::abs(rig.bones[std::size_t(l)].worldX - rig.bones[std::size_t(r)].worldX) > 0.12 * rig.height())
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
        c.chainLength = int(std::clamp(ik.value("chainLength", 2), 1, 64));
        c.bendNegative = ik.value("bend", std::string("positive")) == "negative";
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
