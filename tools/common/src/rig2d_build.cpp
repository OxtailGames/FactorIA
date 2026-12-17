// build_rig2d (rig2d_internal.h): the part builder behind rig2d.create and rig2d.split. From named parts (a picture and a rectangle
// in the figure each) it writes one prefab: a root entity, one entity per bone of the template in a Bone2D tree named by role,
// an `<bone>_art` child that carries the part's Sprite (so the picture stays upright while the bone points along its rest
// angle), IK2D on the template's chains with their target entities and SpringBones2D on the spring chains.
//
// Units: figure pixels (y down) become world units by `pixelsPerUnit`; the prefab's root sits at the bottom centre of the
// figure. A bone's rest angle is the template's, unless its tip continues into another bone of the figure: then the bone
// points at that child's joint and the child sits exactly at (length, 0), the rule spring chains need. Everything written is
// rounded to 4 decimals and ordered by the template, so the same call writes the same bytes.
#include <algorithm>
#include <cmath>
#include <format>
#include <map>
#include <set>

#include "assets_internal.h"
#include "fa/core/det_math.h"
#include "fa/core/strings.h"
#include "fa/scene/serialize.h"
#include "image_edit.h"
#include "rig2d_build.h"
#include "rig2d_internal.h"
#include "sheet_checks.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr double kPi = 3.14159265358979323846;

double round4(double v) {
    const double r = std::round(v * 1e4) / 1e4;
    return r == 0 ? 0.0 : r;  // no "-0"
}
double round2(double v) {
    const double r = std::round(v * 1e2) / 1e2;
    return r == 0 ? 0.0 : r;
}
double norm180(double a) {
    while (a > 180.0) a -= 360.0;
    while (a <= -180.0) a += 360.0;
    return a;
}

struct Pt {
    double x = 0, y = 0;
};
struct IRect {
    double x0 = 0, y0 = 0, x1 = 0, y1 = 0;  // x1, y1 exclusive
    bool empty() const { return x1 <= x0 || y1 <= y0; }
    double area() const { return empty() ? 0.0 : (x1 - x0) * (y1 - y0); }
};
IRect intersect(const IRect& a, const IRect& b) {
    return {std::max(a.x0, b.x0), std::max(a.y0, b.y0), std::min(a.x1, b.x1), std::min(a.y1, b.y1)};
}

// One bone of the figure while it is built; indices are the template's.
struct Node {
    const Rig2DBoneDef* def = nullptr;
    int part = -1;  // index in the parts, -1 = no part (an optional bone that is skipped)
    Pt joint;       // figure pixels
    std::string jointFrom;
    Pt world;                  // world units from the root, y up
    double angle = 0;          // world direction at rest, degrees
    double length = 0;         // world units
    double localRotation = 0;  // Transform.rotation.z
    Pt local;                  // Transform.position in the parent entity
    int entParent = -1;        // the nearest present ancestor
    int mainChild = -1;        // the present child whose joint is at this bone's tip
    std::vector<int> kids;     // present children, main child first
    IRect ink;                 // the part's visible pixels in the figure
    IRect rect;                // the part's whole picture in the figure
};

std::string names_of(const std::vector<std::string>& v, std::size_t max = 12) {
    std::string out;
    for (std::size_t i = 0; i < v.size() && i < max; ++i) out += (i ? ", " : "") + v[i];
    if (v.size() > max) out += std::format(", ... ({} more)", v.size() - max);
    return out;
}

std::vector<std::string> nearest_names(const std::string& name, const std::vector<std::string>& candidates,
                                       std::size_t count) {
    std::vector<std::pair<std::size_t, std::string>> scored;
    for (const std::string& c : candidates) scored.emplace_back(edit_distance(name, c), c);
    std::stable_sort(scored.begin(), scored.end(), [](const auto& a, const auto& b) { return a.first < b.first; });
    std::vector<std::string> out;
    for (std::size_t i = 0; i < scored.size() && i < count; ++i) out.push_back(scored[i].second);
    return out;
}

Json arr3(double x, double y, double z) { return Json::array({round4(x), round4(y), round4(z)}); }

// ---- Puppet2D: the deformations every template gets, for the bones the built rig really has ----------------------------------
// One deformation of the table: `param` moves `bone` by `at`'s keys (neutral key included). `bones` are tried in order: the
// first one the rig has carries it (an eyelid, else the eye).
struct PuppetKey {
    double value = 0;
    double dx = 0, dy = 0;  // in the WORLD at rest (y up), turned into the parent's frame below
    double rotation = 0;
    double scaleX = 1, scaleY = 1;
};
struct PuppetRule {
    const char* param;
    std::vector<const char*> bones;
    std::vector<PuppetKey> keys;
    bool both = false;  // also the `_r` bone when the first name ends in `_l`
};

// What a world offset (dx, dy) is in the frame of a parent whose x axis points at `parentAngle` degrees.
Pt in_parent_frame(double parentAngle, double dx, double dy) {
    const double rad = parentAngle * kPi / 180.0, c = det::f64::cos(rad), s = det::f64::sin(rad);
    return {dx * c + dy * s, -dx * s + dy * c};
}

Json puppet_key_json(const PuppetKey& k, const Pt& offset, double rot) {
    Json j = Json::object({{"value", round4(k.value)}});
    if (offset.x != 0 || offset.y != 0) j["position"] = Json::array({round4(offset.x), round4(offset.y)});
    if (rot != 0) j["rotation"] = round4(rot);
    if (k.scaleX != 1 || k.scaleY != 1) j["scale"] = Json::array({round4(k.scaleX), round4(k.scaleY)});
    return j;
}

// The deformations of the built rig: the rules below for every bone the rig has, never on a bone IK2D or SpringBones2D moves in
// this prefab (the engine reports and skips it). Offsets scale with the head's length (or the figure's height when there is no
// head), so a small and a big figure bend alike. `params` gets the distinct parameters used, in the engine's order.
Json build_puppet_table(const Rig2DTemplate& tmpl, const std::vector<Node>& nodes, const Rig2DBuildOptions& options,
                        double heightWorld, std::vector<std::string>& params) {
    auto present = [&](const char* name) {
        const int i = tmpl.index(name);
        return i >= 0 && nodes[std::size_t(i)].part >= 0 ? i : -1;
    };
    // bones another system writes in this prefab
    std::set<int> blocked;
    for (std::size_t i = 0; i < nodes.size(); ++i)
        if (nodes[i].part >= 0 && options.springs && nodes[i].def->spring) blocked.insert(int(i));
    if (options.ik)
        for (const Rig2DIkDef& d : tmpl.ik) {
            if (!d.byDefault) continue;
            int b = present(d.bone.c_str());
            for (int n = 0; n < d.chainLength && b >= 0; ++n) {
                blocked.insert(b);
                b = nodes[std::size_t(b)].entParent;
            }
        }
    const int head = present("head");
    const double unit = head >= 0 ? nodes[std::size_t(head)].length : 0.15 * heightWorld;
    const bool front = tmpl.facing == "front";

    std::vector<PuppetRule> rules;
    // the head turns: a small rotation, and in a front view the head and the face parts slide sideways (x is the world's).
    // headTurn -1 moves the head and face toward +x (the viewer's right), +1 toward -x. In a front view the
    // head leans the way it slides (clockwise = negative rotation when it slides to +x), so the tilt and the slide agree.
    rules.push_back({"headTurn",
                     {"head"},
                     {{-1, front ? 0.2 * unit : 0.0, 0, front ? -4.0 : 6.0},
                      {0},
                      {1, front ? -0.2 * unit : 0.0, 0, front ? 4.0 : -6.0}}});
    for (const char* face : {"eye_l", "nose", "mouth"})
        rules.push_back(
            {"headTurn", {face}, {{-1, 0.35 * unit, 0}, {0}, {1, -0.35 * unit, 0}}, std::string(face) == "eye_l"});
    rules.push_back({"headTilt", {"head"}, {{-1, 0, 0, 10}, {0}, {1, 0, 0, -10}}});
    rules.push_back({"eyeOpen", {"eyelid_l", "eye_l"}, {{0, 0, 0, 0, 1, 0.05}, {1}}, true});
    rules.push_back({"browRaise", {"brow_l"}, {{-1, 0, -0.25 * unit}, {0}, {1, 0, 0.25 * unit}}, true});
    rules.push_back({"mouthOpen", {"jaw"}, {{0}, {1, 0, 0, -20}}});
    rules.push_back({"mouthOpen", {"mouth"}, {{0}, {1, 0, 0, 0, 1, 1.8}}});
    rules.push_back({"mouthSmile", {"mouth"}, {{-1, 0, 0, 0, 0.9}, {0}, {1, 0, 0, 0, 1.15}}});
    rules.push_back({"mouthSmile", {"mouth_corner_l"}, {{-1, 0, -0.1 * unit}, {0}, {1, 0, 0.1 * unit}}, true});
    // the eyes look: a pupil (else the eye) slides inside the eye to the side headTurn moves the face parts (lookX is on the
    // character's side: +1 = its right, -x of a front view, like headTurn +1). Rounded lips narrow.
    rules.push_back({"lookX", {"pupil_l", "eye_l"}, {{-1, 0.05 * unit, 0}, {0}, {1, -0.05 * unit, 0}}, true});
    rules.push_back({"lookY", {"pupil_l", "eye_l"}, {{-1, 0, -0.03 * unit}, {0}, {1, 0, 0.03 * unit}}, true});
    rules.push_back({"mouthRound", {"mouth"}, {{0}, {1, 0, 0, 0, 0.8, 1.15}}});
    rules.push_back({"breath", {"chest", "spine"}, {{0}, {1, 0, 0, 0, 1.03, 1.03}}});
    rules.push_back({"lean", {"spine", "chest"}, {{-1, 0, 0, 8}, {0}, {1, 0, 0, -8}}});

    Json table = Json::array();
    std::set<std::string> used;
    std::set<std::pair<std::string, int>> done;  // one rule per (param, bone): the first rule that names a bone wins
    for (const PuppetRule& r : rules) {
        if (std::string(r.param) == "mouthOpen" && std::string(r.bones[0]) == "mouth" && present("jaw") >= 0) continue;
        int bone = -1;
        for (const char* name : r.bones)
            if ((bone = present(name)) >= 0) break;
        std::vector<int> targets;
        if (bone >= 0) targets.push_back(bone);
        if (bone >= 0 && r.both) {
            std::string other = tmpl.bones[std::size_t(bone)].name;
            if (other.size() > 2 && other.compare(other.size() - 2, 2, "_l") == 0) {
                other[other.size() - 1] = 'r';
                if (const int o = present(other.c_str()); o >= 0) targets.push_back(o);
            }
        }
        for (int b : targets) {
            if (blocked.count(b) || !done.insert({r.param, b}).second) continue;
            const Node& n = nodes[std::size_t(b)];
            const double parentAngle = n.entParent >= 0 ? nodes[std::size_t(n.entParent)].angle : 0.0;
            Json keys = Json::array();
            for (const PuppetKey& k : r.keys) {
                const Pt off = in_parent_frame(parentAngle, k.dx, k.dy);
                Json key = puppet_key_json(k, off, k.rotation);
                keys.push_back(std::move(key));
            }
            table.push_back(
                Json::object({{"param", r.param}, {"bone", tmpl.bones[std::size_t(b)].name}, {"at", std::move(keys)}}));
            used.insert(r.param);
        }
    }
    for (const char* p : {"headTurn", "headTilt", "eyeOpen", "browRaise", "mouthOpen", "mouthSmile", "breath", "lean",
                          "mouthRound", "lookX", "lookY"})
        if (used.count(p)) params.push_back(p);
    return table;
}

Json build_impl(const std::string& projectDir, const Rig2DTemplate& tmpl, const std::vector<Rig2DPart>& partsIn,
                const Rig2DBuildOptions& options) {
    const char* cmd = "rig2d.create";
    // ---- the file it writes, judged before any work
    auto norm = fs::normalize_checked(options.out);
    if (!norm.ok() || norm->empty() || !ends_with(to_lower(*norm), ".prefab.json"))
        arg_error(cmd, "/out", std::format("'{}' is not a project path ending in .prefab.json.", options.out),
                  "Use a project-relative path such as \"prefabs/hero.prefab.json\".");
    const std::string prefabRel = *norm;
    const stdfs::path prefabAbs = project_write_file(projectDir, prefabRel);
    if (!options.overwrite) {
        std::error_code ec;
        if (stdfs::exists(prefabAbs, ec))
            fail("exists", std::format("'{}' already exists.", prefabRel),
                 "Pass overwrite: true to replace it (entities you added to it by hand are not kept), or choose "
                 "another `out`.");
    }
    if (partsIn.empty())
        fail("invalid_argument", "rig2d.create has no parts to build a rig from.",
             "Give `parts` ([{name, image, x, y}]) or `image` (a layered image document, e.g. an imported PSD).");
    if (!(options.pixelsPerUnit >= 1 && options.pixelsPerUnit <= 10000))
        arg_error(cmd, "/pixelsPerUnit", "must be from 1 to 10000.", "World units are pixels divided by this: 100.");

    // ---- the parts: pictures and rectangles
    const ImportLimits limits = project_import_limits_or_default(projectDir);
    std::vector<Rig2DPart> parts = partsIn;
    std::vector<IRect> rects(parts.size()), inks(parts.size());
    for (std::size_t i = 0; i < parts.size(); ++i) {
        Rig2DPart& p = parts[i];
        const std::string ptr = std::format("/parts/{}", i);
        auto n = fs::normalize_checked(p.image);
        if (!n.ok() || n->empty())
            arg_error(cmd, ptr + "/image", std::format("'{}' is not a path inside the project.", p.image),
                      "Use a project-relative PNG such as \"assets/hero/arm.png\".");
        p.image = *n;
        auto img = imgedit::read_project_picture(projectDir, p.image, limits);
        if (!img.ok()) arg_error(cmd, ptr + "/image", img.error().message, img.error().hint);
        p.width = img->width;
        p.height = img->height;
        rects[i] = {double(p.x), double(p.y), double(p.x + p.width), double(p.y + p.height)};
        const InkBox box = ink_box(*img);
        inks[i] = box.empty ? rects[i]
                            : IRect{double(p.x + box.x0), double(p.y + box.y0), double(p.x + box.x1 + 1),
                                    double(p.y + box.y1 + 1)};
    }

    // ---- which bone each part is
    std::vector<std::string> boneNames;
    for (const Rig2DBoneDef& b : tmpl.bones) boneNames.push_back(b.name);
    std::vector<Node> nodes(tmpl.bones.size());
    for (std::size_t i = 0; i < nodes.size(); ++i) nodes[i].def = &tmpl.bones[i];
    Json unmatched = Json::array();
    for (std::size_t i = 0; i < parts.size(); ++i) {
        const Rig2DPart& p = parts[i];
        int bone = -1;
        std::string why;
        if (!p.bone.empty()) {
            bone = tmpl.index(p.bone);
            if (bone < 0)
                arg_error(cmd, std::format("/parts/{}/bone", i),
                          std::format("'{}' is not a bone of the '{}' template.", p.bone, tmpl.id),
                          did_you_mean(p.bone, boneNames));
        } else if (const Rig2DBoneDef* d = match_part_to_bone(tmpl, p.name)) {
            bone = tmpl.index(d->name);
        } else {
            why = std::format("no bone of '{}' has a word of its name", tmpl.id);
        }
        if (bone >= 0 && nodes[std::size_t(bone)].part >= 0) {
            why = std::format("'{}' is already the part '{}'", tmpl.bones[std::size_t(bone)].name,
                              parts[std::size_t(nodes[std::size_t(bone)].part)].name);
            bone = -1;
        }
        if (bone >= 0) {
            nodes[std::size_t(bone)].part = int(i);
            nodes[std::size_t(bone)].rect = rects[i];
            nodes[std::size_t(bone)].ink = inks[i];
        } else {
            Json u = Json::object({{"name", p.name}, {"image", p.image}, {"reason", why}});
            u["nearestBones"] = Json(nearest_names(p.name, boneNames, 3));
            unmatched.push_back(std::move(u));
        }
    }

    // ---- a bone the template needs and no part is
    std::vector<std::string> missing;
    for (const Node& n : nodes)
        if (n.part < 0 && !n.def->optional) missing.push_back(n.def->name);
    if (!missing.empty()) {
        std::vector<std::string> partNames;
        for (const Rig2DPart& p : parts) partNames.push_back(p.name);
        std::string hint;
        for (std::size_t i = 0; i < missing.size() && i < 4; ++i) {
            const Rig2DBoneDef& d = tmpl.bones[std::size_t(tmpl.index(missing[i]))];
            hint += std::format("'{}' is a part named with one of: {}. ", d.name, names_of(d.words, 6));
            const std::string near = closest_match(d.name, partNames);
            if (!near.empty())
                hint += std::format("Did you mean the part '{}'? Give it `bone: \"{}\"`. ", near, d.name);
        }
        if (unmatched.size() > 0) {
            std::vector<std::string> un;
            for (const Json& u : unmatched) un.push_back(u.value("name", std::string()));
            hint += std::format("Parts that matched no bone: {}. ", names_of(un));
        }
        hint += "Add the missing parts, or choose another template (rig2d.templates lists them).";
        fail("invalid_argument",
             std::format(
                 "rig2d.create: the '{}' template needs a part for {} bone(s) that none of the {} part(s) is: {}.",
                 tmpl.id, missing.size(), parts.size(), names_of(missing)),
             hint);
    }

    // ---- the figure box (pixels) and the world frame
    IRect box;
    if (options.figureWidth > 0 && options.figureHeight > 0) {
        box = {0, 0, double(options.figureWidth), double(options.figureHeight)};
    } else {
        bool first = true;
        for (const Node& n : nodes) {
            if (n.part < 0) continue;
            box = first ? n.ink
                        : IRect{std::min(box.x0, n.ink.x0), std::min(box.y0, n.ink.y0), std::max(box.x1, n.ink.x1),
                                std::max(box.y1, n.ink.y1)};
            first = false;
        }
    }
    const double bw = std::max(1.0, box.x1 - box.x0), bh = std::max(1.0, box.y1 - box.y0);
    const double ppu = options.pixelsPerUnit;
    const double cx = (box.x0 + box.x1) / 2, bottom = box.y1;
    const double heightWorld = bh / ppu;
    auto to_world = [&](Pt px) { return Pt{(px.x - cx) / ppu, (bottom - px.y) / ppu}; };

    // ---- hierarchy: nearest present ancestor, and the child at the tip
    for (std::size_t i = 0; i < nodes.size(); ++i) {
        Node& n = nodes[i];
        if (n.part < 0) continue;
        for (std::string a = n.def->parent; !a.empty();) {
            const int ai = tmpl.index(a);
            if (ai < 0) break;
            if (nodes[std::size_t(ai)].part >= 0) {
                n.entParent = ai;
                break;
            }
            a = tmpl.bones[std::size_t(ai)].parent;
        }
        if (n.entParent >= 0) nodes[std::size_t(n.entParent)].kids.push_back(int(i));
    }
    for (std::size_t i = 0; i < nodes.size(); ++i) {
        Node& n = nodes[i];
        if (n.part < 0) continue;
        const Rig2DBoneDef& d = *n.def;
        const double rad = d.angle * kPi / 180.0;
        const double tipX = d.x + d.length * det::f64::cos(rad) / tmpl.aspect,
                     tipY = d.y - d.length * det::f64::sin(rad);
        for (int k : n.kids) {
            const Rig2DBoneDef& c = *nodes[std::size_t(k)].def;
            if (c.parent != d.name) continue;  // only a direct child continues a bone
            if (det::f64::hypot((c.x - tipX) * tmpl.aspect, c.y - tipY) < 0.015) {
                n.mainChild = k;
                break;
            }
        }
        if (n.mainChild >= 0) {
            auto& kids = n.kids;
            kids.erase(std::find(kids.begin(), kids.end(), n.mainChild));
            kids.insert(kids.begin(), n.mainChild);
        }
    }

    // ---- joints (pixels): the pivot given, else where the part overlaps its parent's, else the template's place
    int fromTemplate = 0;
    for (Node& n : nodes) {
        if (n.part < 0) continue;
        const Rig2DPart& p = parts[std::size_t(n.part)];
        if (p.pivot) {
            n.joint = {p.pivot->first, p.pivot->second};
            n.jointFrom = "pivot";
            continue;
        }
        if (n.entParent >= 0) {
            const IRect o = intersect(n.ink, nodes[std::size_t(n.entParent)].ink);
            // an overlap that is most of the part says nothing about where it hinges (a hand drawn over its arm)
            if (!o.empty() && o.area() < 0.6 * n.ink.area()) {
                n.joint = {(o.x0 + o.x1) / 2, (o.y0 + o.y1) / 2};
                n.jointFrom = "overlap";
                continue;
            }
        }
        const Pt t{box.x0 + n.def->x * bw, box.y0 + n.def->y * bh};
        n.joint = {std::clamp(t.x, n.ink.x0, n.ink.x1), std::clamp(t.y, n.ink.y0, n.ink.y1)};
        n.jointFrom = "template";
        ++fromTemplate;
    }
    for (Node& n : nodes)
        if (n.part >= 0) n.world = to_world(n.joint);

    // ---- angles, lengths and local transforms, parents first (the template lists parents before children)
    for (std::size_t i = 0; i < nodes.size(); ++i) {
        Node& n = nodes[i];
        if (n.part < 0) continue;
        n.angle = n.def->angle;
        n.length = n.def->length * heightWorld;
        if (n.mainChild >= 0) {
            const Node& c = nodes[std::size_t(n.mainChild)];
            const double dx = c.world.x - n.world.x, dy = c.world.y - n.world.y;
            const double len = det::f64::hypot(dx, dy);
            if (len > 1e-6) {
                n.angle = det::f64::atan2(dy, dx) * 180.0 / kPi;
                n.length = len;
            }
        }
        n.angle = round4(norm180(n.angle));
        n.length = round4(n.length);
    }
    for (std::size_t i = 0; i < nodes.size(); ++i) {
        Node& n = nodes[i];
        if (n.part < 0) continue;
        if (n.entParent < 0) {
            n.localRotation = n.angle;
            n.local = n.world;
        } else {
            const Node& p = nodes[std::size_t(n.entParent)];
            n.localRotation = norm180(n.angle - p.angle);
            if (p.mainChild == int(i)) {
                n.local = {p.length, 0};
            } else {
                const double rad = -p.angle * kPi / 180.0, cs = det::f64::cos(rad), sn = det::f64::sin(rad);
                const double dx = n.world.x - p.world.x, dy = n.world.y - p.world.y;
                n.local = {cs * dx - sn * dy, sn * dx + cs * dy};
            }
        }
        n.localRotation = round4(n.localRotation);
    }

    // ---- entities
    std::set<std::string> skinned;
    std::vector<std::string> springRoots, ikTargets;
    const double gravity = -round2(6.0 * heightWorld);  // a figure's height in about half a second
    std::function<Json(int)> build_bone = [&](int idx) -> Json {
        const Node& n = nodes[std::size_t(idx)];
        const Rig2DPart& p = parts[std::size_t(n.part)];
        Json comps = Json::object();
        comps["Transform"] =
            Json::object({{"position", arr3(n.local.x, n.local.y, 0)}, {"rotation", arr3(0, 0, n.localRotation)}});
        Json bone = Json::object({{"length", n.length}});
        const double lo = n.localRotation + n.def->minAngle, hi = n.localRotation + n.def->maxAngle;
        if (hi - lo < 360.0) {
            const double shift = norm180((lo + hi) / 2) - (lo + hi) / 2;
            bone["minAngle"] = round4(lo + shift);
            bone["maxAngle"] = round4(hi + shift);
        }
        comps["Bone2D"] = bone;
        if (options.ik)
            for (const Rig2DIkDef& d : tmpl.ik)
                if (d.byDefault && d.bone == n.def->name) {
                    Json ik = Json::object({{"target", d.target}, {"chainLength", d.chainLength}});
                    ik["bend"] = d.bendNegative ? "negative" : "positive";
                    comps["IK2D"] = std::move(ik);
                    ikTargets.push_back(d.target);
                }
        if (options.springs && n.def->spring) {
            const bool chainStart = n.entParent < 0 || !nodes[std::size_t(n.entParent)].def->spring;
            if (chainStart) {
                comps["SpringBones2D"] = Json::object({{"gravity", Json::array({0, gravity})}});
                springRoots.push_back(n.def->name);
            }
        }
        Json kids = Json::array();
        for (int k : n.kids) kids.push_back(build_bone(k));
        // the picture, upright in the world at rest
        Json art = Json::object({{"name", n.def->name + "_art"}});
        Json ac = Json::object();
        ac["Transform"] = Json::object({{"position", arr3(0, 0, 0)}, {"rotation", arr3(0, 0, round4(-n.angle))}});
        const double rx = n.rect.x0, ry = n.rect.y0;
        Json sprite = Json::object(
            {{"texture", p.image},
             {"size", Json::array({round4(p.width / ppu), round4(p.height / ppu)})},
             {"pivot", Json::array({round4((n.joint.x - rx) / p.width), round4(1.0 - (n.joint.y - ry) / p.height)})},
             {"layer", p.layer},
             {"pixelArt", options.pixelArt}});
        ac["Sprite"] = std::move(sprite);
        if (options.skin && n.mainChild >= 0) {
            Json names = Json::array({n.def->name, nodes[std::size_t(n.mainChild)].def->name});
            if (const int g = nodes[std::size_t(n.mainChild)].mainChild; g >= 0)
                names.push_back(nodes[std::size_t(g)].def->name);
            ac["SpriteSkin"] = Json::object({{"bones", names}, {"outline", true}});
            skinned.insert(p.name);
        }
        art["components"] = std::move(ac);
        kids.push_back(std::move(art));
        Json e = Json::object({{"name", n.def->name}, {"components", comps}});
        e["children"] = std::move(kids);
        return e;
    };

    std::string rootName = options.name;
    if (rootName.empty()) {
        // cut the UTF-8 text itself: a path round trip through std::string is code-page dependent on Windows
        const std::size_t slash = prefabRel.rfind('/');
        rootName = prefabRel.substr(slash == std::string::npos ? 0 : slash + 1);
        rootName = rootName.substr(0, rootName.size() - std::string(".prefab.json").size());
    }
    Json rootKids = Json::array();
    for (std::size_t i = 0; i < nodes.size(); ++i)
        if (nodes[i].part >= 0 && nodes[i].entParent < 0) rootKids.push_back(build_bone(int(i)));
    for (const std::string& t : ikTargets) {
        for (const Rig2DIkDef& d : tmpl.ik) {
            if (d.target != t) continue;
            const Node& n = nodes[std::size_t(tmpl.index(d.bone))];
            const double rad = n.angle * kPi / 180.0;
            const Pt tip{n.world.x + n.length * det::f64::cos(rad), n.world.y + n.length * det::f64::sin(rad)};
            rootKids.push_back(Json::object(
                {{"name", t},
                 {"id", t},  // IK2D.target names an entity by id, so the target needs one (a name is not looked up)
                 {"components", Json::object({{"Transform", Json::object({{"position", arr3(tip.x, tip.y, 0)}})}})}}));
        }
    }
    std::vector<std::string> puppetParams;
    Json puppetTable =
        options.puppet ? build_puppet_table(tmpl, nodes, options, heightWorld, puppetParams) : Json::array();
    Json rootComps = Json::object({{"Transform", Json::object({{"position", arr3(0, 0, 0)}})}});
    if (puppetTable.size() > 0) rootComps["Puppet2D"] = Json::object({{"deformations", puppetTable}});
    Json root = Json::object({{"name", rootName}, {"components", rootComps}, {"children", rootKids}});
    Json prefab = Json::object({{"format", "factoria.prefab/1"}, {"entity", root}});
    std::string err;
    if (!tooling_detail::write_file(prefabAbs, dump_scene_json(prefab), &err))
        fail("failed", std::format("Cannot write '{}': {}", prefabRel, err), "Check that the folder is writable.");

    // ---- the answer
    Json bones = Json::array(), skipped = Json::array(), partList = Json::array();
    for (const Node& n : nodes) {
        if (n.part < 0) {
            skipped.push_back(n.def->name);
            continue;
        }
        const Rig2DPart& p = parts[std::size_t(n.part)];
        Json b = Json::object({{"name", n.def->name},
                               {"part", p.name},
                               {"joint", Json::array({round2(n.joint.x), round2(n.joint.y)})},
                               {"jointFrom", n.jointFrom},
                               {"length", n.length},
                               {"rotation", n.localRotation}});
        b["parent"] = n.entParent >= 0 ? Json(nodes[std::size_t(n.entParent)].def->name) : Json(nullptr);
        b["skinned"] = skinned.count(p.name) > 0;
        bones.push_back(std::move(b));
        partList.push_back(Json::object({{"name", p.name}, {"bone", n.def->name}, {"image", p.image}}));
    }
    Json result = Json::object({{"prefab", prefabRel}, {"template", tmpl.id}, {"root", rootName}});
    result["bones"] = std::move(bones);
    result["parts"] = std::move(partList);
    result["unmatched"] = std::move(unmatched);
    result["skippedBones"] = std::move(skipped);
    result["ik"] = Json(ikTargets);
    result["springs"] = Json(springRoots);
    result["puppet"] = Json::object({{"params", Json(puppetParams)}, {"deformations", int(puppetTable.size())}});
    result["figure"] = Json::object(
        {{"box", Json::array({round2(box.x0), round2(box.y0), round2(bw), round2(bh)})}, {"pixelsPerUnit", ppu}});
    Json warnings = Json::array();
    if (result["unmatched"].size() > 0)
        warnings.push_back(
            std::format("{} part(s) matched no bone and are not in the rig: see `unmatched` (name the part "
                        "with the words rig2d.templates lists, or give it `bone`).",
                        result["unmatched"].size()));
    if (fromTemplate > 0)
        warnings.push_back(std::format("{} joint(s) were placed where the template puts them, not where parts overlap "
                                       "(`jointFrom: \"template\"` in `bones`): give a `pivot` to place them exactly.",
                                       fromTemplate));
    if (!warnings.empty()) result["warnings"] = std::move(warnings);
    result["nextSteps"] = Json::array(
        {"Rotate a bone with Transform.rotation.z (anim.pose and anim.filmstrip show a pose), or make a clip with "
         "anim2d.generate {\"rig\":\"" +
             prefabRel + "\",\"kind\":\"walk\"}.",
         "Each part's picture is on the child entity named <bone>_art; the bones are the entities with a Bone2D."});
    return result;
}

}  // namespace

Result<Json> build_rig2d(const std::string& projectDir, const Rig2DTemplate& tmpl, const std::vector<Rig2DPart>& parts,
                         const Rig2DBuildOptions& options) {
    try {
        return build_impl(projectDir, tmpl, parts, options);
    } catch (const CommandError& e) {
        return make_error(e.what(), e.hint);
    }
}

}  // namespace fa::assets_detail
