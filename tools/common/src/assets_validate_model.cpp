// assets.validate_model: a .glb or .gltf of the project checked for faults (fa_scene's validate_gltf), each finding with where, what and
// the fix. The same report is appended to the warnings of assets.import (assets_import.cpp). docs/assets/ASSETS_IMPORT.md, "Checking a
// model file: assets.validate_model".
#include <algorithm>
#include <deque>
#include <cmath>
#include <format>
#include <map>
#include <string>

#include "assets_internal.h"
#include "fa/core/strings.h"
#include "fa/scene/gltf_validate.h"
#include "fa/script/script_budget.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

double round_to(double v, int decimals) {
    const double k = std::pow(10.0, decimals);
    return std::round(v * k) / k;
}

Json vec3_json(const double v[3]) { return Json::array({round_to(v[0], 4), round_to(v[1], 4), round_to(v[2], 4)}); }

std::vector<std::string> candidate_models(const std::string& projectDir) {
    std::vector<std::string> out;
    std::error_code ec;
    const stdfs::path project = fs::path_from_utf8(projectDir), root = project / "assets";
    if (!stdfs::exists(root, ec)) return out;
    for (stdfs::recursive_directory_iterator it(root, stdfs::directory_options::skip_permission_denied, ec), end;
         !ec && it != end && out.size() < 400; it.increment(ec)) {
        if (!it->is_regular_file(ec)) continue;
        const std::string ext = to_lower(fs::path_to_utf8(it->path().extension()));
        if (ext == ".glb" || ext == ".gltf") out.push_back(fs::path_to_utf8(stdfs::relative(it->path(), project, ec)));
    }
    std::sort(out.begin(), out.end());
    return out;
}

Json validate_model_command(const std::string& projectDir, const Json& a) {
    check_arg_keys("assets.validate_model", a, "", {"path", "ignore", "samples"});
    const std::string pathArg = tooling_detail::arg_string(a, "path", true);
    auto norm = fs::normalize_checked(pathArg);
    const std::string lower = norm.ok() ? to_lower(*norm) : std::string();
    if (!norm.ok() || norm->empty() || !(ends_with(lower, ".glb") || ends_with(lower, ".gltf")))
        fail("invalid_argument",
             "assets.validate_model: `path` '" + pathArg + "' is not a project-relative .glb or .gltf file.",
             "Name a model of the project, e.g. \"assets/models/robot.glb\" (assets.import copies one in).");
    const std::string rel = *norm;
    const stdfs::path file = project_file(projectDir, rel);
    std::error_code ec;
    if (!stdfs::is_regular_file(file, ec)) {
        const std::vector<std::string> all = candidate_models(projectDir);
        fail("not_found", "assets.validate_model: '" + rel + "' does not exist.",
             all.empty() ? "Import a model first: assets.import {\"source\":\"/path/robot.glb\"}."
                         : did_you_mean(rel, all) + " Models: " + join(all, ", ") + ".");
    }
    const ImportLimits limits = project_import_limits(projectDir);
    if (auto fit = check_file_size(file, limits); !fit.ok()) fail("too_large", fit.error().message, fit.error().hint);
    GltfValidateOptions o;
    o.limits = limits;
    if (a.contains("ignore") && !a["ignore"].is_null()) {
        std::vector<std::string> codes;
        for (const GltfValidateKind& k : gltf_validate_kinds()) codes.push_back(k.code);
        if (!a["ignore"].is_array())
            fail("invalid_argument",
                 "assets.validate_model: `ignore` must be a list of finding codes, got " +
                     describe_json_value(a["ignore"]) + ".",
                 "Codes: " + join(codes, ", ") + ".");
        for (std::size_t i = 0; i < a["ignore"].size(); ++i) {
            const Json& v = a["ignore"][i];
            if (!v.is_string() || std::find(codes.begin(), codes.end(), v.get<std::string>()) == codes.end())
                fail("invalid_argument",
                     std::format("assets.validate_model: /ignore/{} is {}, not a finding code.", i,
                                 describe_json_value(v)),
                     v.is_string() ? did_you_mean(v.get<std::string>(), codes) : "Codes: " + join(codes, ", ") + ".");
            o.ignore.push_back(v.get<std::string>());
        }
    }
    if (a.contains("samples") && !a["samples"].is_null()) {
        if (!a["samples"].is_number() || a["samples"].get<double>() < 0 || a["samples"].get<double>() > 50)
            fail("invalid_argument",
                 "assets.validate_model: /samples must be a number from 0 to 50, got " +
                     describe_json_value(a["samples"]) + ".",
                 "It is how many places are listed per finding (default 6).");
        o.maxSamples = std::size_t(a["samples"].get<double>());
    }
    auto bytes = read_bytes(file);
    if (!bytes.ok()) fail("failed", bytes.error().message, bytes.error().hint);
    o.budgets = project_skin_budgets(projectDir);
    const GltfValidateReport r = validate_model_bytes(projectDir, rel, *bytes, o);

    Json result = gltf_validate_json(r);
    result["path"] = rel;
    result["ok"] = r.ok();
    const GltfValidateStats& s = r.stats;
    Json model = Json::object({{"nodes", s.nodes},
                               {"meshes", s.meshes},
                               {"primitives", s.primitives},
                               {"vertices", s.vertices},
                               {"triangles", s.triangles},
                               {"materials", s.materials},
                               {"textures", s.textures},
                               {"images", s.images},
                               {"skins", s.skins},
                               {"animations", s.animations},
                               {"compressed", s.compressed},
                               {"quantized", s.quantized},
                               {"extensionsUsed", s.extensionsUsed}});
    if (s.hasBounds) {
        const double size[3] = {s.bmax[0] - s.bmin[0], s.bmax[1] - s.bmin[1], s.bmax[2] - s.bmin[2]};
        model["bounds"] =
            Json::object({{"min", vec3_json(s.bmin)}, {"max", vec3_json(s.bmax)}, {"size", vec3_json(size)}});
    }
    result["model"] = model;
    Json steps = Json::array();
    if (r.findings.empty())
        steps.push_back("Nothing found. model.check measures the mesh itself (open edges, winding, budgets) once it is "
                        "a model document: "
                        "model.import_clean {\"source\":\"" +
                        rel + "\"} makes one.");
    else {
        steps.push_back("Fix the errors first (the game refuses or mis-draws the file), then the warnings; each "
                        "finding's `hint` says how "
                        "and its `samples` are JSON pointers into the file. `ignore` lists codes not to report.");
        steps.push_back("model.import_clean {\"source\":\"" + rel +
                        "\"} cleans the mesh of a model that loads (welds, drops degenerate "
                        "triangles, recentres, scales, turns Z-up upright).");
    }
    result["nextSteps"] = steps;
    return result;
}

}  // namespace

GltfValidateReport validate_model_bytes(const std::string& projectDir, const std::string& rel,
                                        const std::vector<std::uint8_t>& bytes, GltfValidateOptions options) {
    const std::string dir = fs::parent(rel);
    std::deque<std::vector<std::uint8_t>>
        sidecars;  // the buffers read; the validator points into them and copies nothing
    // One answer per uri: several buffers may name the same .bin (a file can have a buffer per mesh), and the validator asks
    // for each. Reading it again would hold a second copy (up to maxFileBytes) for the whole run. A refusal is remembered too.
    struct SidecarAnswer {
        const std::vector<std::uint8_t>* bytes = nullptr;
        std::string why;
    };
    std::map<std::string, SidecarAnswer> answers;
    auto read_sidecar = [&](const std::string& uri, std::string& why) -> const std::vector<std::uint8_t>* {
        try {
            const stdfs::path side = project_file(projectDir, dir.empty() ? uri : dir + "/" + uri);
            std::error_code sec;
            if (!stdfs::is_regular_file(side, sec)) return nullptr;  // "Missing"
            if (auto fit = check_file_size(side, options.limits); !fit.ok()) {
                why = "'" + uri + "' cannot be read: " + fit.error().message;
                return nullptr;
            }
            auto read = read_bytes(side);
            if (!read.ok()) {
                why = "'" + uri + "' cannot be read: " + read.error().message;
                return nullptr;
            }
            sidecars.push_back(std::move(*read));
            return &sidecars.back();
        } catch (const CommandError& e) {
            why = "'" + uri + "' cannot be read: " + e.what();
            return nullptr;
        }
    };
    options.readSidecar = [&](const std::string& uri, std::string& why) -> const std::vector<std::uint8_t>* {
        auto it = answers.find(uri);
        if (it == answers.end()) {
            SidecarAnswer answer;
            answer.bytes = read_sidecar(uri, answer.why);
            it = answers.emplace(uri, std::move(answer)).first;
        }
        why = it->second.why;
        return it->second.bytes;
    };
    return validate_gltf(bytes, rel, options);
}

std::vector<GltfSkinBudget> project_skin_budgets(const std::string& projectDir, std::vector<std::string> platforms) {
    Json settings = Json::object();
    if (auto text = tooling_detail::read_file(fs::path_from_utf8(projectDir) / "factoria.json"))
        if (auto parsed = parse_json(*text, "factoria.json"); parsed.ok() && parsed->is_object())
            settings = std::move(*parsed);
    const std::vector<std::string>& known = platform_names();
    if (platforms.empty() && settings.contains("platforms") && settings["platforms"].is_array())
        for (const Json& p : settings["platforms"])
            if (p.is_string() && std::find(known.begin(), known.end(), to_lower(p.get<std::string>())) != known.end())
                platforms.push_back(to_lower(p.get<std::string>()));
    if (platforms.empty()) platforms = known;
    const Json budgets =
        settings.contains("budgets") && settings["budgets"].is_object() ? settings["budgets"] : Json::object();
    std::vector<GltfSkinBudget> out;
    for (const std::string& platform : platforms) {
        GltfSkinBudget b = gltf_default_skin_budget(platform);
        const auto resolve = [&](const char* key, std::size_t& value) {
            if (!budgets.contains(key)) return;
            const double set = resolve_per_platform_number(budgets[key], platform, double(value));
            value = std::size_t(std::clamp(set, 1.0, 1e9));  // clamped before narrowing
        };
        resolve("skinJoints", b.joints);
        resolve("vertexInfluences", b.influences);
        resolve("skinnedVertices", b.vertices);
        resolve("morphTargets", b.morphTargets);
        resolve("skinPalettes", b.palettes);
        out.push_back(std::move(b));
    }
    return out;
}

void check_skin_budgets(const std::string& projectDir, const std::vector<GltfSkinBudget>& budgets,
                        const std::vector<std::string>& files, std::vector<ValidationIssue>& warnings) {
    const ImportLimits limits = project_import_limits_or_default(projectDir);
    for (const std::string& rel : files) {
        const std::string lower = to_lower(rel);
        if (!ends_with(lower, ".glb") && !ends_with(lower, ".gltf")) continue;
        const stdfs::path file = fs::path_from_utf8(projectDir) / fs::path_from_utf8(rel);
        if (!check_file_size(file, limits).ok()) continue;
        const auto bytes = read_bytes(file);
        if (!bytes.ok()) continue;
        GltfValidateOptions o;
        o.limits = limits;
        o.budgets = budgets;
        o.budgetsOnly = true;
        const GltfValidateReport report = validate_model_bytes(projectDir, rel, *bytes, std::move(o));
        for (const GltfFinding& f : report.findings)
            if (is_skin_budget_code(f.code) || f.code == "skin_joints")
                warnings.push_back(
                    {rel, f.samples.empty() ? "" : f.samples.front(), f.code + ": " + f.message, f.hint});
    }
}

Json gltf_validate_json(const GltfValidateReport& report) {
    Json findings = Json::array();
    for (const GltfFinding& f : report.findings) {
        Json j = Json::object({{"code", f.code}, {"severity", f.severity}, {"message", f.message}, {"hint", f.hint}});
        if (f.count > 0) j["count"] = f.count;
        if (!f.samples.empty()) j["samples"] = f.samples;
        findings.push_back(j);
    }
    return Json::object(
        {{"errors", report.errors}, {"warnings", report.warnings}, {"infos", report.infos}, {"findings", findings}});
}

void register_validate_model_command(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "assets.validate_model";
    info.category = "assets";
    info.readOnly = true;
    info.summary = "Check a .glb or .gltf of the project for faults in the file itself (broken accessors, indices out "
                   "of range, NaN, "
                   "bad normals, skin weights and joints, missing UVs, degenerate triangles, units, axes, unused "
                   "data), each finding "
                   "with where, what and how to fix it.";
    info.description =
        "Reads a .glb or .gltf and reports what is wrong with it instead of refusing it: a file the game would refuse "
        "to load "
        "(an accessor past the end of its buffer) is reported, never read out of bounds. Every finding has `code`, "
        "`severity` "
        "(error, warning, info), `message`, `hint` (the fix, naming the command that does it when there is one), "
        "`count` and "
        "`samples` (JSON pointers into the file). assets.import runs the same check and appends the errors and "
        "warnings to its "
        "`warnings`, with all the findings in `details.validate`. Example: "
        "{\"path\":\"assets/models/robot.glb\"}" FA_COMMAND_DETAILS
        "Errors: `unreadable`, `buffer_missing`, `accessor_bounds`, `accessor_alignment`, `attribute_count`, "
        "`index_out_of_range`, "
        "`non_finite` (NaN or infinity in positions, normals or UVs), `joint_out_of_range`, `node_cycle`. Warnings: "
        "`bounds_mismatch` "
        "(accessor min/max against the data), `normals_not_unit`, `weights_not_normalised` (the loader renormalises "
        "them), "
        "`too_many_influences` (a vertex follows more than 8 joints: the loader keeps the 8 heaviest), "
        "`texcoord_missing` (a textured material on a primitive with no UVs), `degenerate` triangles, `mirrored_node` "
        "(negative "
        "scale), `units` (under 2 cm or over 100 m) and `skin_joints` (over 512: drawn in bind pose). Information: "
        "`tangents_missing`, the skin budgets (`skin_joints_heavy`, `skin_influences_heavy`, `skinned_vertices_heavy`, "
        "`morph_targets_heavy`, `skin_palettes_heavy`: over what a platform of factoria.json takes, set with "
        "`budgets.skinJoints`, `vertexInfluences`, `skinnedVertices`, `morphTargets`, `skinPalettes`), `root_scale`, "
        "`up_axis` (probably Z-up), unused meshes, "
        "materials, "
        "textures, images, accessors and buffer views, and `compressed_data` / `sparse_skipped` / `truncated`: "
        "data compressed with EXT_meshopt_compression or KHR_draco_mesh_compression and sparse accessors are opaque to "
        "this check "
        "(their element checks are skipped; the file is not reported as broken for using them, nor for "
        "KHR_mesh_quantization); the "
        "element scans share a budget of 8 x importLimits.maxVertices elements and stop there with `truncated`. "
        "`ignore` lists codes not to report (e.g. "
        "[\"unused_images\"]); `samples` is how many places are listed per finding (default 6). `ok` is false when "
        "there is an "
        "error. `model` has the counts and the world bounds of the shown meshes. Nothing is written. Details: "
        "docs/assets/ASSETS_IMPORT.md, \"Checking a model file: assets.validate_model\".";
    info.inputSchema = Json::object(
        {{"type", "object"},
         {"required", Json::array({"path"})},
         {"additionalProperties", false},
         {"properties",
          Json::object(
              {{"path", path_property(
                            "read", "The model: a project-relative .glb or .gltf, e.g. \"assets/models/robot.glb\".")},
               {"ignore", Json::object({{"type", "array"},
                                        {"items", Json::object({{"type", "string"}})},
                                        {"description", "Finding codes not to report, e.g. [\"unused_images\"]."}})},
               {"samples", Json::object({{"type", "number"},
                                         {"minimum", 0},
                                         {"maximum", 50},
                                         {"default", 6},
                                         {"description", "Places (JSON pointers) listed per finding."}})}})}});
    registry.add(info, [projectDir](const Json& args) {
        return validate_model_command(projectDir, args.is_null() ? Json::object() : args);
    });
    using namespace capability_sets;
    declare_command_capabilities(registry, {{"assets.validate_model", reads()}});
}

}  // namespace fa::assets_detail
