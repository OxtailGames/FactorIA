// level.to_model (M113.4a, docs/modeling/MODELING_LEVELS.md, "From greybox to a model"): a greybox level (or one group of it) becomes an
// editable *.model.json. The nodes mirror the brushes in list order: each brush is a `mesh` node reading its own closed solid (a .glb
// next to the document, its UVs the level's world-space ones, one submesh and part per material slot), or a `box` node for a plain box
// when `primitives` is on; the runs of "add" and "subtract" brushes are `boolean` nodes in the order level_fold uses, so the model
// evaluates to the same solid. A `bevel` modifier wraps the result and a `uv` + `texturing.wear` section (worn edges, dirt in the
// corners, dust on what looks up) is added, both optional and on by default; then model.bake's bake_model_document makes the .glb.
// The brush kernel is fa_scene's (level_brush.h); this is the project side: paths, files written, the document, the bake.
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <format>
#include <map>
#include <set>

#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/strings.h"
#include "fa/scene/level_brush.h"
#include "fa/scene/level_doc.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/model_modifiers.h"
#include "fa/tooling/model_bake.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr const char* kCommand = "level.to_model";
constexpr const char* kLevelSuffix = ".level.json";
constexpr const char* kExampleLevel = "assets/levels/hall.level.json";
constexpr const char* kExampleOut = "assets/models/hall.model.json";

[[noreturn]] void bad(const std::string& pointer, const std::string& what, const std::string& hint) {
    arg_error(kCommand, pointer, what, hint);
}

double round_to(double v, int decimals) {
    const double k = std::pow(10.0, decimals);
    return std::round(v * k) / k;
}

Json vec3_json(Vec3 v) { return Json::array({round_to(v.x, 4), round_to(v.y, 4), round_to(v.z, 4)}); }

// A number argument inside an object, or `def`.
double number_in(const Json& obj, const char* key, const std::string& at, double def, double lo, double hi) {
    auto it = obj.find(key);
    if (it == obj.end() || it->is_null()) return def;
    if (!it->is_number() || !(it->get<double>() >= lo && it->get<double>() <= hi))
        bad(at + "/" + key,
            std::format("expected a number from {:g} to {:g}, got {}.", lo, hi, describe_json_value(*it)),
            std::format("Example: {{\"{}\": {:g}}}.", key, def));
    return it->get<double>();
}

bool bool_in(const Json& obj, const char* key, const std::string& at, bool def) {
    auto it = obj.find(key);
    if (it == obj.end() || it->is_null()) return def;
    if (!it->is_boolean())
        bad(at + "/" + key, "expected true or false, got " + describe_json_value(*it) + ".",
            std::format("Example: {{\"{}\": {}}}.", key, def ? "true" : "false"));
    return it->get<bool>();
}

struct BevelOptions {
    bool on = true;
    double width = 0.03;  // metres
    double angle = 35;    // degrees
    int segments = 2;
};
struct WearOptions {
    bool on = true;
    bool edges = true, cavity = true, dust = true;
    double amount = 0.6;
    int seed = 1;
};

BevelOptions bevel_arg(const Json& a) {
    BevelOptions o;
    auto it = a.find("bevel");
    if (it == a.end() || it->is_null() || (it->is_boolean() && it->get<bool>())) return o;
    if (it->is_boolean()) {
        o.on = false;
        return o;
    }
    if (!it->is_object())
        bad("/bevel",
            "expected an object like {\"width\": 0.03, \"angle\": 35}, or false, got " + describe_json_value(*it) + ".",
            "`bevel: false` leaves the edges sharp; leave `bevel` out for the defaults.");
    check_arg_keys(kCommand, *it, "/bevel", {"width", "angle", "segments"});
    o.width = number_in(*it, "width", "/bevel", o.width, 0.0001, 10);
    o.angle = number_in(*it, "angle", "/bevel", o.angle, 0, 180);
    const double segments = number_in(*it, "segments", "/bevel", o.segments, 1, 16);
    if (segments != std::floor(segments))
        bad("/bevel/segments", "expected a whole number.", "Example: {\"segments\": 2}.");
    o.segments = int(segments);
    return o;
}

WearOptions wear_arg(const Json& a) {
    WearOptions o;
    auto it = a.find("wear");
    if (it == a.end() || it->is_null() || (it->is_boolean() && it->get<bool>())) return o;
    if (it->is_boolean()) {
        o.on = false;
        return o;
    }
    if (!it->is_object())
        bad("/wear",
            "expected an object like {\"edges\": true, \"cavity\": true, \"dust\": false}, or false, got " +
                describe_json_value(*it) + ".",
            "`wear: false` adds no wear and keeps the level's uvs; leave `wear` out for edges, cavity and dust.");
    check_arg_keys(kCommand, *it, "/wear", {"edges", "cavity", "dust", "amount", "seed"});
    o.edges = bool_in(*it, "edges", "/wear", true);
    o.cavity = bool_in(*it, "cavity", "/wear", true);
    o.dust = bool_in(*it, "dust", "/wear", true);
    o.amount = number_in(*it, "amount", "/wear", o.amount, 0, 1);
    const double seed = number_in(*it, "seed", "/wear", o.seed, 0, 2000000000);
    if (seed != std::floor(seed)) bad("/wear/seed", "expected a whole number.", "Example: {\"seed\": 3}.");
    o.seed = int(seed);
    if (!o.edges && !o.cavity && !o.dust)
        bad("/wear", "edges, cavity and dust are all false: there is no wear to add.",
            "Turn one on, or pass `wear: false`.");
    return o;
}

std::string level_path_arg(const Json& a) {
    if (!a.contains("path") || !a["path"].is_string() || a["path"].get<std::string>().empty())
        bad("/path", "is missing or not a string.",
            std::string("Pass the level document, e.g. \"") + kExampleLevel + "\".");
    const std::string raw = a["path"].get<std::string>();
    if (fs::is_absolute(raw))
        bad("/path", "'" + raw + "' is an absolute path.",
            std::string("Use a path inside the project, e.g. \"") + kExampleLevel + "\".");
    auto norm = fs::normalize_checked(raw);
    if (!norm.ok()) bad("/path", norm.error().message, norm.error().hint);
    if (!ends_with(to_lower(*norm), kLevelSuffix))
        bad("/path", "'" + *norm + "' is not a " + kLevelSuffix + " file name.",
            std::string("The level document ends in ") + kLevelSuffix + ", e.g. " + kExampleLevel + ".");
    return *norm;
}

std::string out_path_arg(const Json& a) {
    if (!a.contains("out") || !a["out"].is_string() || a["out"].get<std::string>().empty())
        bad("/out", "is missing or not a string.",
            std::string("Pass the model document to write, e.g. \"") + kExampleOut + "\".");
    const std::string raw = a["out"].get<std::string>();
    if (fs::is_absolute(raw))
        bad("/out", "'" + raw + "' is an absolute path.",
            std::string("Use a path under assets/, e.g. \"") + kExampleOut + "\".");
    auto norm = fs::normalize_checked(raw);
    if (!norm.ok()) bad("/out", norm.error().message, norm.error().hint);
    if (norm->empty() || !starts_with(*norm, "assets/"))
        bad("/out", "'" + raw + "' is not under assets/.",
            std::string("Model documents live in assets/, e.g. \"") + kExampleOut + "\".");
    if (!ends_with(to_lower(*norm), kModelDocSuffix))
        bad("/out", "'" + *norm + "' does not end in .model.json.",
            std::string("Name it <name>.model.json, e.g. ") + kExampleOut + ".");
    return *norm;
}

// The brushes of the group `id` and of every group below it.
std::vector<std::size_t> brushes_of_group(const LevelDoc& doc, const std::string& id) {
    std::set<std::string> groups = {id};
    for (const LevelGroup& g :
         doc.groups)  // a parent is always earlier in the list, so one pass finds every descendant
        if (!g.parent.empty() && groups.count(g.parent)) groups.insert(g.id);
    std::vector<std::size_t> out;
    for (std::size_t i = 0; i < doc.brushes.size(); ++i)
        if (groups.count(doc.brushes[i].group)) out.push_back(i);
    return out;
}

void flip_faces(ModelMesh& m) {  // the same surface seen from inside: reversed winding and normals
    for (std::size_t t = 0; t + 2 < m.indices.size(); t += 3) std::swap(m.indices[t + 1], m.indices[t + 2]);
    for (Vec3& n : m.normals) n = {-n.x, -n.y, -n.z};
}

// The mesh as the .glb a `mesh` node reads: one submesh per slot, in slot order, its material and part named like the slot.
Result<MeshData> brush_mesh_data(const ModelMesh& m, const std::vector<LevelMaterial>& slots) {
    MeshInput in;
    in.positions.reserve(m.positions.size() * 3);
    for (const Vec3& p : m.positions) in.positions.insert(in.positions.end(), {p.x, p.y, p.z});
    for (const Vec3& n : m.normals) in.normals.insert(in.normals.end(), {n.x, n.y, n.z});
    for (const Vec2& uv : m.uvs) in.uvs.insert(in.uvs.end(), {uv.x, uv.y});
    in.hasIndices = true;
    for (std::size_t s = 0; s < slots.size(); ++s) {
        const std::size_t start = in.indices.size();
        for (std::size_t t = 0; t < m.triParts.size(); ++t)
            if (m.triParts[t] == s)
                in.indices.insert(in.indices.end(), m.indices.begin() + t * 3, m.indices.begin() + t * 3 + 3);
        if (in.indices.size() == start) continue;
        MeshSubmesh sm;
        sm.material.name = slots[s].name;
        sm.part = slots[s].name;
        sm.start = std::uint32_t(start);
        sm.count = std::uint32_t(in.indices.size() - start);
        in.submeshes.push_back(std::move(sm));
    }
    return build_mesh_data(in);
}

Json material_json(const LevelMaterial& m) {
    Json j = Json::object({{"color", Json::array({round_to(m.color.r / 255.0, 4), round_to(m.color.g / 255.0, 4),
                                                  round_to(m.color.b / 255.0, 4), round_to(m.color.a / 255.0, 4)})}});
    if (!m.texture.empty()) j["texture"] = m.texture;
    j["roughness"] = round_to(m.roughness, 4);
    j["metallic"] = round_to(m.metalness, 4);
    if (m.color.a < 255) j["blend"] = true;
    return j;
}

std::size_t count_nodes(const Json& nodes) {
    std::size_t n = 0;
    for (const Json& node : nodes) {
        ++n;
        if (node.contains("children")) n += count_nodes(node["children"]);
    }
    return n;
}

Json issues_json(const std::vector<ModelIssue>& issues) {
    Json list = Json::array();
    for (const ModelIssue& i : issues)
        list.push_back(Json::object({{"pointer", i.pointer}, {"message", i.message}, {"hint", i.hint}}));
    return list;
}

// Every "source" string of a model document's nodes.
// The form two project paths are compared in: normalised ("./a\\b" is "a/b") and, on Windows, lower case. macOS and Linux file
// systems may or may not ignore case (a case-sensitive APFS volume holds Foo.glb and foo.glb), so there two names that only
// differ in case are compared by the files themselves (same_project_path).
std::string path_key(const std::string& path) {
    auto norm = fs::normalize_checked(path);
    std::string key = norm.ok() ? *norm : path;
#if defined(_WIN32)
    key = to_lower(key);
#endif
    return key;
}

// Two project paths are the same file: the same key, or (names that differ only in case, or by a link) both exist and the file
// system says they are one file.
bool same_project_path(const std::string& projectDir, const std::string& a, const std::string& b) {
    if (path_key(a) == path_key(b)) return true;
#if !defined(_WIN32)
    try {
        std::error_code ec;
        const stdfs::path pa = project_write_file(projectDir, a), pb = project_write_file(projectDir, b);
        if (stdfs::exists(pa, ec) && stdfs::exists(pb, ec)) {
            const bool same = stdfs::equivalent(pa, pb, ec);
            return !ec && same;
        }
    } catch (const CommandError&) {  // a name outside the project is not a file of it
    }
#endif
    return false;
}

void collect_sources(const Json& j, std::set<std::string>& out) {
    if (j.is_object()) {
        for (auto it = j.begin(); it != j.end(); ++it) {
            if (it.key() == "source" && it->is_string()) {
                out.insert(path_key(it->get<std::string>()));
            } else {
                collect_sources(*it, out);
            }
        }
    } else if (j.is_array()) {
        for (const Json& e : j) collect_sources(e, out);
    }
}

struct Box {
    Vec3 lo, hi;
};

bool boxes_touch(const Box& a, const Box& b) {
    constexpr float m = 1.0e-3f;  // the margin level_fold uses
    return a.lo.x <= b.hi.x + m && b.lo.x <= a.hi.x + m && a.lo.y <= b.hi.y + m && b.lo.y <= a.hi.y + m &&
           a.lo.z <= b.hi.z + m && b.lo.z <= a.hi.z + m;
}

Json level_to_model_command(const std::string& projectDir, const Json& a) {
    check_arg_keys(kCommand, a, "",
                   {"path", "out", "group", "bevel", "wear", "bake", "primitives", "overwrite", "dryRun"});
    const std::string levelRel = level_path_arg(a), out = out_path_arg(a);
    const BevelOptions bevel = bevel_arg(a);
    const WearOptions wear = wear_arg(a);
    if (a.contains("group") && !a["group"].is_null() && !a["group"].is_string())
        bad("/group", "expected a group id, got " + describe_json_value(a["group"]) + ".",
            "level.info lists the groups.");
    const std::string groupArg =
        a.contains("group") && a["group"].is_string() ? a["group"].get<std::string>() : std::string();
    for (const char* k : {"bake", "primitives", "overwrite", "dryRun"})
        if (a.contains(k) && !a[k].is_null() && !a[k].is_boolean())
            bad(std::string("/") + k, "expected true or false, got " + describe_json_value(a[k]) + ".",
                "Example: {\"bake\": false}.");
    const bool bake = tooling_detail::arg_bool(a, "bake", true),
               primitives = tooling_detail::arg_bool(a, "primitives", false),
               overwrite = tooling_detail::arg_bool(a, "overwrite", false),
               dryRun = tooling_detail::arg_bool(a, "dryRun", false);

    // ---- the files this writes: refused before any work when outside the project; an existing document is never a surprise
    const std::string stem = out.substr(0, out.size() - std::string(kModelDocSuffix).size());
    const stdfs::path outFile = project_write_file(projectDir, out);
    std::set<std::string>
        ownedFiles;  // the brush files the document that is there now reads: they are ours to write again
    {
        std::error_code ec;
        if (stdfs::exists(outFile, ec)) {
            auto existing = tooling_detail::read_file(outFile);
            bool isModel = false;
            if (existing) {
                auto parsed = parse_json(starts_with(*existing, "\xEF\xBB\xBF") ? std::string_view(*existing).substr(3)
                                                                                : std::string_view(*existing),
                                         out);
                isModel = parsed.ok() && parsed->is_object() && parsed->contains("format") &&
                          (*parsed)["format"].is_string() && (*parsed)["format"].get<std::string>() == kModelDocFormat;
                if (isModel) collect_sources(*parsed, ownedFiles);
            }
            if (!isModel)
                bad("/out", "'" + out + "' exists and is not a model document, so it is not replaced.",
                    "Choose another file name; nothing was written.");
            if (!overwrite)
                bad("/out", "'" + out + "' already exists.",
                    "Pass overwrite: true to write it again from the level (edits made to the model are lost), or "
                    "choose another `out`.");
        }
    }

    // ---- the level
    auto text = tooling_detail::read_file(project_file(projectDir, levelRel));
    if (!text)
        bad("/path", "'" + levelRel + "' does not exist.",
            "level.create {path} makes a level; fs.list finds the project's *.level.json files.");
    if (text->size() > std::size_t(kLevelMaxFileBytes))
        bad("/path", "'" + levelRel + "' is larger than " + std::to_string(kLevelMaxFileBytes >> 20) + " MiB.",
            "Split the level into several documents.");
    auto json = parse_json(
        starts_with(*text, "\xEF\xBB\xBF") ? std::string_view(*text).substr(3) : std::string_view(*text), levelRel);
    if (!json.ok()) fail("invalid_document", json.error().message, json.error().hint);
    auto parsedLevel = parse_level_doc(*json, levelRel);
    if (!parsedLevel.ok()) fail("invalid_document", parsedLevel.error().message, parsedLevel.error().hint);
    const LevelDoc& level = *parsedLevel;

    std::vector<std::size_t> picked;
    if (groupArg.empty()) {
        for (std::size_t i = 0; i < level.brushes.size(); ++i) picked.push_back(i);
    } else {
        if (level_group_index(level, groupArg) < 0) {
            std::vector<std::string> ids;
            for (const LevelGroup& g : level.groups) ids.push_back(g.id);
            bad("/group", "the level has no group '" + groupArg + "'.",
                (ids.empty() ? std::string("The level has no groups; group brushes with level.group {ids}.")
                             : did_you_mean(groupArg, ids) + " Groups: " + join(ids, ", ") + ".") +
                    " level.info lists them.");
        }
        picked = brushes_of_group(level, groupArg);
        if (picked.empty())
            bad("/group", "the group '" + groupArg + "' has no brush.", "Put brushes in it with level.group {ids}.");
    }
    Json notes = Json::array();
    // A subtract before anything was added cuts nothing (level_fold skips it too).
    {
        std::size_t firstAdd = 0;
        while (firstAdd < picked.size() && level.brushes[picked[firstAdd]].mode == LevelBrushMode::Subtract) ++firstAdd;
        if (firstAdd > 0) {
            notes.push_back(std::format(
                "{} subtract brush(es) come before the first add brush and cut nothing; they are left out.", firstAdd));
            picked.erase(picked.begin(), picked.begin() + std::ptrdiff_t(firstAdd));
        }
    }
    if (picked.empty())
        bad("/path",
            "the level has no add brush" + (groupArg.empty() ? std::string() : " in the group '" + groupArg + "'") +
                ".",
            "Add a solid with level.add_brush first.");
    if (!groupArg.empty())
        notes.push_back("Only the brushes of the group '" + groupArg +
                        "' are used: brushes of other groups that cut it are not applied.");

    // ---- the caps, before any mesh is built
    std::size_t runs = 0;
    for (std::size_t k = 0; k < picked.size(); ++k)
        if (k == 0 || level.brushes[picked[k]].mode != level.brushes[picked[k - 1]].mode) ++runs;
    const std::size_t nodeEstimate = picked.size() + runs + 1;
    const std::string way = groupArg.empty()
                                ? " Pass `group` to turn one group of the level into a model, or split the level."
                                : " Pass a smaller `group`.";
    if (nodeEstimate > kModelDocMaxNodes)
        bad("/path",
            std::format("{} brushes need about {} model nodes, more than the {} a model document may have.",
                        picked.size(), nodeEstimate, kModelDocMaxNodes),
            "Pass `group` to turn one group of the level into a model, or split the level.");

    // ---- the brushes as closed solids with the level's uvs
    std::vector<LevelFoldItem> items;
    items.reserve(picked.size());
    std::size_t triangles = 0;
    std::vector<bool> slotUsed(level.materials.size(), false);
    for (std::size_t index : picked) {
        auto mesh = brush_mesh(level, index);
        if (!mesh.ok()) fail("invalid_document", mesh.error().message, mesh.error().hint);
        triangles += mesh->triangle_count();
        if (triangles > kModelMaxBooleanTriangles)
            bad("/path",
                std::format("the brushes make more than {} triangles together, the most one boolean takes.",
                            kModelMaxBooleanTriangles),
                way.substr(1));
        const bool subtract = level.brushes[index].mode == LevelBrushMode::Subtract;
        // The level puts its uvs on the folded solid, where a face a subtraction leaves faces the other way: the same here.
        if (subtract) flip_faces(*mesh);
        auto uv = level_world_uv(*mesh, level.materials);
        if (!uv.ok()) fail("failed", uv.error().message, uv.error().hint);
        if (subtract) flip_faces(*mesh);
        for (std::uint32_t part : mesh->triParts)
            if (part < slotUsed.size()) slotUsed[part] = true;
        LevelFoldItem item;
        item.brushIndex = index;
        item.mode = level.brushes[index].mode;
        item.mesh = std::move(*mesh);
        items.push_back(std::move(item));
    }
    std::vector<std::string> usedSlots;
    for (std::size_t s = 0; s < slotUsed.size(); ++s)
        if (slotUsed[s]) usedSlots.push_back(level.materials[s].name);

    // ---- the clusters: brushes whose bounds chain together act on each other, the rest cannot (level_fold works the same way), so
    // each cluster is its own chain of booleans under one top union and a level of many rooms stays shallow.
    std::vector<std::size_t> cluster(items.size());
    for (std::size_t k = 0; k < items.size(); ++k) cluster[k] = k;
    std::vector<Box> boxes(items.size());
    for (std::size_t k = 0; k < items.size(); ++k) items[k].mesh.bounds(boxes[k].lo, boxes[k].hi);
    {
        auto find = [&](std::size_t x) {
            while (cluster[x] != x) x = cluster[x] = cluster[cluster[x]];
            return x;
        };
        for (std::size_t k = 0; k < items.size(); ++k)
            for (std::size_t q = 0; q < k; ++q)
                if (boxes_touch(boxes[k], boxes[q])) {
                    const std::size_t rk = find(k), rq = find(q);
                    if (rk != rq) cluster[std::max(rk, rq)] = std::min(rk, rq);
                }
        for (std::size_t k = 0; k < items.size(); ++k) cluster[k] = find(k);
    }
    // The members of each cluster in list order, minus the subtracts before the cluster's first add (they cut nothing).
    std::vector<std::vector<std::size_t>> chains;
    {
        std::map<std::size_t, std::size_t> chainOf;
        std::vector<bool> sawAdd(items.size(), false);
        std::size_t cutNothing = 0;
        for (std::size_t k = 0; k < items.size(); ++k) {
            auto it = chainOf.find(cluster[k]);
            if (it == chainOf.end()) it = chainOf.emplace(cluster[k], chains.size()).first, chains.emplace_back();
            std::vector<std::size_t>& chain = chains[it->second];
            if (items[k].mode == LevelBrushMode::Add)
                chain.push_back(k);
            else if (!chain.empty())
                chain.push_back(k);
            else
                ++cutNothing;
        }
        chains.erase(std::remove_if(chains.begin(), chains.end(), [](const auto& c) { return c.empty(); }),
                     chains.end());
        if (cutNothing > 0)
            notes.push_back(
                std::format("{} subtract brush(es) touch nothing built before them and cut nothing; they are left out.",
                            cutNothing));
    }
    // Connected buildings chain every room into one cluster, and each room's hollow (an add, then its subtract) would be a level
    // of nesting. An add that touches no earlier subtract (bounds, the margin level_fold uses) cannot refill a hole: (U - B) + a
    // is (U + a) - B when a and B share no point, so it joins the first union, and the subtracts that were apart become one run.
    // Same solid; only the adds that really meet an earlier subtract (a refilled hole) keep their place and a level of nesting.
    std::size_t reordered = 0;
    for (auto& chain : chains) {
        std::vector<std::size_t> head, tail, cutters;
        for (std::size_t k : chain) {
            if (items[k].mode == LevelBrushMode::Subtract) {
                cutters.push_back(k);
                tail.push_back(k);
                continue;
            }
            const bool joinsFirst = std::none_of(cutters.begin(), cutters.end(),
                                                 [&](std::size_t q) { return boxes_touch(boxes[k], boxes[q]); });
            (joinsFirst ? head : tail).push_back(k);
            if (joinsFirst && !cutters.empty()) ++reordered;
        }
        head.insert(head.end(), tail.begin(), tail.end());
        chain = std::move(head);
    }
    if (reordered > 0)
        notes.push_back(std::format("{} add brush(es) touch no subtract brush before them, so the model joins them in "
                                    "the first union (the same solid, "
                                    "fewer levels of nesting): the nodes are not in list order.",
                                    reordered));
    // The depth, before any boolean runs: a bevel is one level, the top union one, and every change between add and subtract in a chain one.
    std::size_t usedCount = 0;
    for (const auto& chain : chains) {
        std::size_t chainRuns = 0;
        for (std::size_t m = 0; m < chain.size(); ++m)
            if (m == 0 || items[chain[m]].mode != items[chain[m - 1]].mode) ++chainRuns;
        const bool leaf = chain.size() == 1;
        const int depth = (bevel.on ? 1 : 0) + (chains.size() > 1 ? 1 : 0) + (leaf ? 0 : int(chainRuns));
        usedCount += chain.size();
        if (depth > kModelDocMaxDepth)
            bad("/path",
                std::format("the brushes around '{}' alternate between add and subtract {} times, which needs {} "
                            "levels of model nesting (a model document has {}).",
                            level.brushes[items[chain[0]].brushIndex].id, chainRuns, depth, kModelDocMaxDepth),
                "A bevel is one of those levels (`bevel: false` saves it)." + way);
    }
    if (chains.empty()) bad("/path", "no brush adds anything.", "Add a solid with level.add_brush first.");

    // The level's own solid, to compare the model with.
    auto folded = level_fold(items);
    if (!folded.ok()) fail("failed", folded.error().message, folded.error().hint + way);
    const ModelMeshStats levelStats = model_mesh_stats(*folded);

    // ---- the document
    Json materials = Json::object();
    for (const LevelMaterial& m : level.materials) {
        if (!std::count(usedSlots.begin(), usedSlots.end(), m.name)) continue;
        materials[m.name] = material_json(m);
        if (!m.material.empty())
            notes.push_back("The slot '" + m.name + "' uses the material file '" + m.material +
                            "', which a model document cannot reference: its model material has the colour, texture, "
                            "roughness and metalness of the slot.");
    }
    const std::string meshFolder = stem + ".brushes";
    std::vector<std::pair<std::string, std::size_t>> meshFiles;  // project path, index into items
    std::vector<Json> brushNodes(items.size());
    for (const auto& chain : chains)
        for (std::size_t k : chain) {
            const LevelFoldItem& item = items[k];
            const LevelBrush& b = level.brushes[item.brushIndex];
            Json node = Json::object({{"id", b.id}});
            node["note"] = std::format("brush {} ({} {}){}", b.id, level_mode_name(b.mode), level_kind_name(b.kind),
                                       b.name.empty() ? std::string() : ": " + b.name);
            bool plainBox = b.kind == LevelBrushKind::Box && b.clips.empty() && b.faceMaterials.empty() &&
                            std::all_of(b.corners.begin(), b.corners.end(),
                                        [](const Vec3& c) { return c.x == 0 && c.y == 0 && c.z == 0; });
            if (primitives && plainBox) {
                node["op"] = "box";
                node["size"] = vec3_json(b.size);
                node["position"] = vec3_json(b.position);
                if (b.rotation.x != 0 || b.rotation.y != 0 || b.rotation.z != 0)
                    node["rotation"] = vec3_json(b.rotation);
                node["part"] = b.material;
                node["material"] = b.material;
            } else {
                const std::string file = std::format("{}/{:04d}.glb", meshFolder, int(meshFiles.size()));
                node["op"] = "mesh";
                node["source"] = file;
                meshFiles.emplace_back(file, k);
            }
            brushNodes[k] = std::move(node);
        }
    // The runs of level_fold inside each cluster: a run of adds joins what is built, a run of subtracts is cut from it.
    std::vector<Json> chainNodes;
    for (const auto& chain : chains) {
        Json current;
        for (std::size_t i = 0; i < chain.size();) {
            std::size_t j = i;
            while (j < chain.size() && items[chain[j]].mode == items[chain[i]].mode) ++j;
            const LevelBrushMode mode = items[chain[i]].mode;
            Json children = Json::array();
            if (!current.is_null()) children.push_back(current);
            for (std::size_t k = i; k < j; ++k) children.push_back(brushNodes[chain[k]]);
            if (mode == LevelBrushMode::Add && current.is_null() && j - i == 1)
                current = brushNodes[chain[i]];
            else
                current = Json::object(
                    {{"op", "boolean"},
                     {"mode", mode == LevelBrushMode::Add ? "union" : "difference"},
                     {"note", mode == LevelBrushMode::Add ? "a run of add brushes"
                                                          : "a run of subtract brushes cut from everything before"},
                     {"children", children}});
            i = j;
        }
        chainNodes.push_back(std::move(current));
    }
    Json top = chainNodes.size() == 1
                   ? chainNodes[0]
                   : Json::object({{"op", "boolean"},
                                   {"mode", "union"},
                                   {"note", "the separate pieces of the level (brushes whose bounds never touch)"},
                                   {"children", Json(chainNodes)}});
    if (bevel.on)
        top = Json::object({{"op", "bevel"},
                            {"note", "rounds the sharp edges so they catch light; width in metres"},
                            {"width", bevel.width},
                            {"segments", bevel.segments},
                            {"angle", bevel.angle},
                            {"children", Json::array({top})}});
    Json doc = Json::object({{"format", kModelDocFormat}});
    doc["doc"] = std::format(
        "The greybox level {}{} as a model (level.to_model): {} brush(es) in list order, parts = material slots{}{}.",
        levelRel, groupArg.empty() ? std::string() : " (group " + groupArg + ")", usedCount,
        bevel.on ? ", bevelled" : "", wear.on ? ", with wear" : "");
    doc["materials"] = materials;
    if (wear.on) {
        // Wear is painted into a texture, which needs an atlas: the unwrap replaces the level's tiled uvs.
        const double wanted = level.texelsPerMetre, fit = 1800.0 / std::sqrt(std::max(levelStats.area, 1e-6));
        doc["uv"] = Json::object({{"layout", "atlas"},
                                  {"method", "unwrap"},
                                  {"texelsPerUnit", std::max(round_to(std::min(wanted, fit), 2), 0.01)}});
        Json list = Json::array();
        if (wear.edges)
            list.push_back(
                Json::object({{"name", "edges"}, {"mask", "edges"}, {"amount", wear.amount}, {"seed", wear.seed}}));
        if (wear.cavity)
            list.push_back(Json::object(
                {{"name", "cavity"}, {"mask", "cavity"}, {"amount", wear.amount}, {"seed", wear.seed + 1}}));
        if (wear.dust)
            list.push_back(Json::object({{"name", "dust"},
                                         {"mask", "ao"},
                                         {"color", "#c9bfae"},
                                         {"amount", round_to(wear.amount * 0.6, 4)},
                                         {"upBias", 0.8},
                                         {"seed", wear.seed + 2}}));
        doc["texturing"] = Json::object({{"wear", list}});
        notes.push_back("Wear is baked into a texture, so the model has an `uv` atlas section: the model's uvs are a "
                        "new unwrap, not the level's tiled ones. `wear: false` keeps the level's uvs.");
    }
    doc["nodes"] = Json::array({top});
    if (!meshFiles.empty())
        notes.push_back(
            std::format("{} brush(es) are `mesh` nodes reading {}/<n>.glb (the closed solid of the brush with the "
                        "level's uvs); the booleans, the bevel and the wear are the editable part. To change a brush, "
                        "edit the level and run level.to_model again with overwrite: true.",
                        meshFiles.size(), meshFolder));
    if (!primitives)
        notes.push_back(
            "`primitives: true` writes plain boxes as `box` nodes (editable size and position; the model's own uvs).");
    else if (std::any_of(brushNodes.begin(), brushNodes.end(),
                         [](const Json& n) { return n.is_object() && n.contains("op") && n["op"] == "box"; }))
        notes.push_back("Plain boxes are `box` nodes with the model's own uvs, not the level's world-space ones.");
    for (const LevelFoldItem& item : items) {
        const LevelBrush& b = level.brushes[item.brushIndex];
        if (std::any_of(b.corners.begin(), b.corners.end(),
                        [](const Vec3& c) { return c.x != 0 || c.y != 0 || c.z != 0; }) ||
            !b.clips.empty()) {
            notes.push_back("The brushes with `corners` or `clips` are exact `mesh` nodes: no model primitive has a "
                            "bent corner or a cut plane.");
            break;
        }
    }

    // ---- the document must be a valid model before a file is written
    std::vector<ModelIssue> issues;
    auto model = parse_model_doc(doc, out, &issues);
    if (!model.ok()) {
        const bool tooDeep = !issues.empty() && issues.front().message.find("nest") != std::string::npos;
        throw CommandError("invalid_document",
                           "The level makes an invalid model document: " + model.error().message +
                               " Nothing was written.",
                           (issues.empty() ? model.error().hint
                                           : "First issue " + issues.front().pointer + ": " + issues.front().message +
                                                 " " + issues.front().hint) +
                               (tooDeep ? " A run of add and subtract brushes is one level of nesting: " + way.substr(1)
                                        : std::string()),
                           Json::object({{"path", out}, {"issues", issues_json(issues)}}));
    }

    // ---- no file this writes may be one the user (or another tool) made: checked before anything is written, in a dry run too
    {
        std::vector<std::string> targets;
        for (const auto& [file, k] : meshFiles) targets.push_back(file);
        if (bake) targets.push_back(stem + ".glb");
        for (const std::string& file : targets) {
            std::error_code ec;
            if (!stdfs::exists(project_write_file(projectDir, file), ec)) continue;
            const bool isBrushFile =
                file.size() > meshFolder.size() && file.compare(0, meshFolder.size(), meshFolder) == 0;
            if (isBrushFile) {
                if (ownedFiles.count(path_key(file))) continue;
                if (std::any_of(ownedFiles.begin(), ownedFiles.end(),
                                [&](const std::string& owned) { return same_project_path(projectDir, owned, file); }))
                    continue;
                bad("/out",
                    "'" + file + "' exists and is not one of the brush files the model document '" + out +
                        "' reads, so it is not replaced.",
                    "Move or delete the folder '" + meshFolder +
                        "' (or that file), or choose another `out`; nothing was written. A run that stopped while it "
                        "wrote "
                        "leaves its brush files there without the document: delete the folder then.");
            }
            ProjectRootGuard root(projectDir);
            const Json recipe = assets_detail::recipe_of(assets::entry(file));
            // baked by model.bake FROM THIS document: another document's .glb at this name is not ours to replace
            if (!recipe.is_null() && recipe.value("command", std::string()) == "model.bake" &&
                recipe.contains("args") && recipe["args"].is_object() &&
                recipe["args"].value("path", Json()).is_string() &&
                same_project_path(projectDir, recipe["args"]["path"].get<std::string>(), out))
                continue;
            bad("/out",
                "'" + file + "' exists and was not baked from '" + out + "' by model.bake, so it is not replaced.",
                "Move or delete it, choose another `out`, or pass bake: false to write only the document; nothing was "
                "written.");
        }
    }

    Json result = Json::object(
        {{"level", levelRel},
         {"document", out},
         {"brushes", usedCount},
         {"nodes", count_nodes(doc["nodes"])},
         {"meshFiles", meshFiles.size()},
         {"parts", usedSlots},
         {"bevel", bevel.on
                       ? Json::object({{"width", bevel.width}, {"angle", bevel.angle}, {"segments", bevel.segments}})
                       : Json(false)},
         {"wear",
          wear.on ? Json::object(
                        {{"edges", wear.edges}, {"cavity", wear.cavity}, {"dust", wear.dust}, {"amount", wear.amount}})
                  : Json(false)},
         {"levelSolid", Json::object({{"volume", round_to(levelStats.volume, 3)},
                                      {"triangles", levelStats.triangles},
                                      {"closed", levelStats.closed()}})},
         {"dryRun", dryRun}});
    Json warnings = Json::array();
    for (const ModelIssue& w : model->warnings) warnings.push_back(w.pointer + ": " + w.message);
    const auto compare = [&](const ModelMeshStats& m) {
        Json c = Json::object({{"volume", round_to(m.volume, 3)}, {"triangles", m.triangles}, {"closed", m.closed()}});
        c["volumeDifference"] = round_to(
            levelStats.volume != 0 ? std::abs(m.volume - levelStats.volume) / std::abs(levelStats.volume) : 0, 6);
        return c;
    };

    if (dryRun) {
        notes.push_back(
            "dryRun: nothing was written, so the model was not evaluated; `levelSolid` is the level's own solid.");
    } else {
        // Every brush file is built in memory first (a failure there writes nothing), then the files, and the document last: a
        // failure while writing leaves the old document in place.
        std::vector<std::pair<std::string, std::string>> glbs;
        for (const auto& [file, k] : meshFiles) {
            auto data = brush_mesh_data(items[k].mesh, level.materials);
            if (!data.ok())
                fail("failed", "brush '" + level.brushes[items[k].brushIndex].id + "': " + data.error().message,
                     data.error().hint);
            auto glb = mesh_to_glb(*data, file);
            if (!glb.ok()) fail("failed", "Cannot make '" + file + "': " + glb.error().message, glb.error().hint);
            glbs.emplace_back(file, std::string(reinterpret_cast<const char*>(glb->data()), glb->size()));
        }
        for (const auto& [file, bytes] : glbs) {
            std::string err;
            if (!tooling_detail::write_file(project_write_file(projectDir, file), bytes, &err))
                fail("failed", "Cannot write '" + file + "': " + err,
                     "Check that the folder is writable. The document was not written; the brush files written before "
                     "this one stay in '" +
                         meshFolder +
                         "', and a run that finds them without the document refuses until that folder is deleted.");
        }
        std::string err;
        if (!tooling_detail::write_file(outFile, dump_json(doc), &err))
            fail("failed", "Cannot write '" + out + "': " + err, "Check that the folder is writable.");
        if (bake) {
            auto b = bake_model_document(projectDir, out, {false, false});
            if (!b.ok())
                fail("failed", "The document " + out + " was written but did not bake: " + b.error().message,
                     (b.error().hint.empty() ? "model.info {\"path\":\"" + out + "\"} lists what is wrong."
                                             : b.error().hint) +
                         (bevel.on ? " If the bevel is what fails, run again with bevel: false or a smaller width."
                                   : std::string()));
            result["output"] = b->output;
            result["baked"] = true;
            result["model"] = compare(b->build.stats);
            result["modelParts"] = Json::array();
            for (const ModelPartInfo& p : b->build.parts)
                result["modelParts"].push_back(
                    Json::object({{"part", p.part}, {"material", p.material}, {"triangles", p.triangles}}));
            if (!b->texture.is_null()) result["texture"] = b->texture;
            for (const std::string& w : b->warnings) warnings.push_back(w);
            for (const std::string& w : b->build.warnings) warnings.push_back(w);
        } else {
            result["baked"] = false;
            ProjectRootGuard root(projectDir);
            auto built = evaluate_model(*model, model_project_eval_options(projectDir));
            if (!built.ok())
                fail("failed", "The document " + out + " was written but does not build: " + built.error().message,
                     built.error().hint);
            result["model"] = compare(built->stats);
            warnings.push_back("bake is false: the .glb is not made until model.bake runs (or factoria export).");
        }
    }
    if (bevel.on)
        notes.push_back("The bevel rounds the edges, so the model's volume and triangle count differ from the level's "
                        "a little; `bevel: false` gives the level's solid exactly.");
    result["notes"] = notes;
    if (!warnings.empty()) result["warnings"] = warnings;
    Json steps = Json::array();
    if (dryRun)
        steps.push_back("Run again without dryRun to write '" + out + "'.");
    else {
        steps.push_back("'" + out +
                        "' is an ordinary model document: model.info, model.edit and model.bake work on it.");
        steps.push_back(
            "For the live level (playable, with colliders) keep the level document; level.bake writes its .glb cells.");
    }
    result["nextSteps"] = steps;
    return result;
}

}  // namespace

void register_level_to_model_command(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = kCommand;
    info.category = "assets";
    info.readOnly = false;
    info.summary = "Turn a greybox level (or one group of it) into an editable *.model.json with a bevel and a wear "
                   "pass, and bake it.";
    info.description =
        "Writes `out` (a *.model.json under assets/) from the level `path`: a node per brush in list order (a `mesh` "
        "node with the level's "
        "uvs and one part per slot), `boolean` nodes in the order the level builds, a `bevel` and a wear pass; then "
        "bakes it like model.bake. "
        "Use it when the blockout is the final shape of a prop or building; level.bake serves a playable level. "
        "`group` restricts it to one "
        "group. An existing model document is replaced only with overwrite: true; any other file never. "
        "Example: "
        "{\"path\":\"assets/levels/hall.level.json\",\"out\":\"assets/models/hall.model.json\"}" FA_COMMAND_DETAILS
        "Each brush's solid is written to <out without .model.json>.brushes/NNNN.glb; `primitives` makes a plain box a "
        "`box` node. A level "
        "past the model limits (2048 nodes, 400000 triangles in one boolean, 16 levels of nesting) fails with a "
        "message that names `group`. "
        "The result lists node and part counts, the baked output, the volume and triangle count against the level's "
        "own solid, and `notes` "
        "for what the model cannot say exactly. "
        "`bevel`: false leaves the edges sharp; an object {width (metres, default 0.03), angle (degrees, default 35), "
        "segments (default 2)} sets it. "
        "`wear`: false adds no wear and keeps the level's uvs (wear is baked into a texture, so it makes a new uv "
        "atlas); an object "
        "{edges, cavity, dust (each default true), amount (0..1, default 0.6), seed} chooses the layers. `bake`: false "
        "only writes the "
        "document (the model is still evaluated for the comparison). `dryRun`: writes nothing.";
    auto prop = [](const char* type, const std::string& what) {
        return Json::object({{"type", type}, {"description", what}});
    };
    Json props = Json::object({
        {"path", prop("string", "The level document, project-relative, ending in .level.json.")},
        {"out", prop("string", "The model document to write, under assets/, ending in .model.json.")},
        {"group",
         prop("string", "A group id of the level: only its brushes (and the groups below it) become the model.")},
        {"bevel",
         Json::object(
             {{"description", "false: sharp edges. An object {width, angle, segments} sets the bevel (defaults 0.03 m, "
                              "35 degrees, 2 rows). Left out: the defaults."},
              {"anyOf",
               Json::array(
                   {Json::object({{"type", "boolean"}}),
                    Json::object(
                        {{"type", "object"},
                         {"properties",
                          Json::object(
                              {{"width", prop("number", "Metres the bevel reaches from the edge (0.0001 to 10).")},
                               {"angle",
                                prop("number",
                                     "Degrees: edges whose faces turn more than this are bevelled (0 to 180).")},
                               {"segments", prop("integer", "Rows of the strip (1 to 16).")}})}})})}})},
        {"wear",
         Json::object(
             {{"description", "false: no wear, the level's uvs are kept. An object {edges, cavity, dust, amount, seed} "
                              "chooses the layers. Left out: all three."},
              {"anyOf",
               Json::array(
                   {Json::object({{"type", "boolean"}}),
                    Json::object(
                        {{"type", "object"},
                         {"properties",
                          Json::object({{"edges", prop("boolean", "Worn edges (default true).")},
                                        {"cavity", prop("boolean", "Dirt in concave corners (default true).")},
                                        {"dust", prop("boolean", "Dust on the surfaces that look up (default true).")},
                                        {"amount",
                                         prop("number", "Opacity of the wear at the strongest, 0 to 1 (default 0.6).")},
                                        {"seed", prop("integer", "Changes the noise pattern (default 1).")}})}})})}})},
        {"bake", prop("boolean", "Bake the .glb (default true).")},
        {"primitives", prop("boolean", "Write plain boxes as `box` nodes (editable size, the model's own uvs) instead "
                                       "of mesh nodes (default false).")},
        {"overwrite", prop("boolean", "Replace an existing model document (and its .glb baked from it).")},
        {"dryRun", prop("boolean", "Check and report; write nothing.")},
    });
    info.inputSchema = Json::object({{"type", "object"},
                                     {"required", Json::array({"path", "out"})},
                                     {"additionalProperties", false},
                                     {"properties", props}});
    mark_paths(info.inputSchema, "read", {"path"});
    mark_paths(info.inputSchema, "write", {"out"});
    registry.add(info, [projectDir](const Json& args) {
        return level_to_model_command(projectDir, args.is_null() ? Json::object() : args);
    });
    using namespace capability_sets;
    declare_command_capabilities(registry, {{kCommand, writes_project()}});
}

}  // namespace fa::assets_detail
