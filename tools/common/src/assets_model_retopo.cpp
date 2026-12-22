// model.retopo: new topology for a dense mesh (model_retopo.h), unwrapped, with the original's maps baked onto it
// (model_bake_high.h), written as a .glb with a model document that reads it. The geometry and the pixels are those two
// files'; this is the project side: reading the source, what is refused, the files written and their record.
#include <algorithm>
#include <cmath>
#include <cstring>
#include <format>
#include <map>
#include <set>

#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/hash.h"
#include "fa/core/image.h"
#include "fa/core/strings.h"
#include "fa/scene/gltf_mesh.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/model_uv.h"
#include "fa/tooling/model_bake.h"
#include "fa/tooling/model_bake_high.h"
#include "fa/tooling/model_retopo.h"
#include "fa/tooling/project_fs.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr const char* kCommand = "model.retopo";
constexpr const char* kProvider = "factoria model.retopo";

double rounded(double v, double unit) { return std::floor(v * unit + 0.5) / unit; }

void stop_if_cancelled() {
    if (command_cancelled()) fail("cancelled", "model.retopo was cancelled.", "Nothing was written.");
}

// ---- arguments ----

struct Arguments {
    std::string source;
    RetopoOptions retopo;
    std::string symmetry = "none";
    double keepHard = 40.0;
    std::string uv = "hidden";  // "hidden", "unwrap" or "none"
    bool bake = true;
    int size = 1024;
    double cage = 0;
    int aoSamples = 32;
    bool color = true;
    std::string docRel, docStem, meshRel, outputRel;
    bool overwrite = false;
};

[[noreturn]] void bad(const std::string& pointer, const std::string& message, const std::string& hint) {
    fail("invalid_argument", pointer + ": " + message, hint);
}

// A whole number in [lo, hi], checked as a double before it is narrowed.
int whole_number(const Json& value, const std::string& pointer, int lo, int hi, const std::string& hint) {
    const double v = value.is_number() ? value.get<double>() : 0.0;
    if (!value.is_number() || v != std::floor(v) || v < double(lo) || v > double(hi))
        bad(pointer, std::format("expected a whole number from {} to {}, got {}.", lo, hi, describe_json_value(value)),
            hint);
    return static_cast<int>(v);
}

double number_in(const Json& value, const std::string& pointer, double lo, double hi, const std::string& hint) {
    const double v = value.is_number() ? value.get<double>() : 0.0;
    if (!value.is_number() || !(v >= lo && v <= hi))
        bad(pointer, std::format("expected a number from {} to {}, got {}.", lo, hi, describe_json_value(value)), hint);
    return v;
}

std::string word_of(const Json& a, const char* key, const std::string& fallback,
                    const std::vector<std::string>& allowed) {
    auto it = a.find(key);
    if (it == a.end() || it->is_null()) return fallback;
    const std::string value = it->is_string() ? it->get<std::string>() : std::string();
    if (std::find(allowed.begin(), allowed.end(), value) == allowed.end())
        bad(std::string("/") + key,
            std::format("expected one of {}, got {}.", join(allowed, ", "), describe_json_value(*it)),
            it->is_string() ? did_you_mean(value, allowed) : "Pick one of the listed words.");
    return value;
}

Arguments read_arguments(const std::string& projectDir, const Json& a) {
    check_arg_keys(kCommand, a, "", {"path", "faces", "symmetry", "keepHard", "out", "bake", "uv", "overwrite"});
    Arguments out;
    const std::string given = tooling_detail::arg_string(a, "path", true);
    auto src = fs::normalize_checked(given);
    const std::string lower = src.ok() ? to_lower(*src) : std::string();
    if (!src.ok() || src->empty() ||
        !(ends_with(lower, ".glb") || ends_with(lower, ".gltf") || ends_with(lower, kModelDocSuffix)))
        bad("/path", "'" + given + "' is not a project-relative .glb, .gltf or .model.json file.",
            "Put the mesh in the project (assets.import copies a file in; model.import_clean reads .obj).");
    out.source = *src;
    std::error_code ec;
    if (!stdfs::is_regular_file(project_file(projectDir, out.source), ec))
        fail("not_found", "/path: '" + out.source + "' does not exist.",
             "Name a mesh or a model document of the project; assets.list shows them.");

    if (!a.contains("faces") || a["faces"].is_null())
        bad("/faces", "say how many faces the new mesh should have.",
            "2000 suits a game prop, 8000 to 20000 a character: {\"faces\": 2000}.");
    out.retopo.faces = whole_number(a["faces"], "/faces", kRetopoMinFaces, kRetopoMaxFaces,
                                    "2000 suits a game prop, 8000 to 20000 a character.");
    out.symmetry = word_of(a, "symmetry", "none", {"none", "x", "y", "z"});
    out.retopo.symmetry = out.symmetry == "x"   ? RetopoSymmetry::X
                          : out.symmetry == "y" ? RetopoSymmetry::Y
                          : out.symmetry == "z" ? RetopoSymmetry::Z
                                                : RetopoSymmetry::None;
    if (a.contains("keepHard") && !a["keepHard"].is_null())
        out.keepHard = number_in(a["keepHard"], "/keepHard", 0, 180,
                                 "The angle in degrees from which an edge stays sharp; 180 keeps none.");
    out.retopo.keepHard = out.keepHard;
    out.uv = word_of(a, "uv", "hidden", {"hidden", "unwrap", "none"});

    if (auto it = a.find("bake"); it != a.end() && !it->is_null()) {
        if (it->is_boolean()) {
            out.bake = it->get<bool>();
        } else if (it->is_object()) {
            check_arg_keys(kCommand, *it, "/bake", {"size", "cage", "aoSamples", "color"});
            if (auto v = it->find("size"); v != it->end() && !v->is_null())
                out.size = whole_number(*v, "/bake/size", 16, 4096, "Pixels of each side of the maps: 1024 or 2048.");
            if (auto v = it->find("cage"); v != it->end() && !v->is_null())
                out.cage = number_in(*v, "/bake/cage", 0, 1e9,
                                     "How far from the new surface the rays look, in model units; 0 measures it.");
            if (auto v = it->find("aoSamples"); v != it->end() && !v->is_null())
                out.aoSamples =
                    whole_number(*v, "/bake/aoSamples", 0, 256, "Occlusion rays per texel; 0 makes no occlusion map.");
            if (auto v = it->find("color"); v != it->end() && !v->is_null()) {
                if (!v->is_boolean()) bad("/bake/color", "expected true or false.", "true is the default.");
                out.color = v->get<bool>();
            }
        } else {
            bad("/bake", "expected true, false or an object, got " + describe_json_value(*it) + ".",
                "Example: {\"size\": 2048}.");
        }
    }
    if (out.bake && out.uv == "none")
        bad("/uv", "maps cannot be baked onto a mesh without uvs, and `bake` is on.",
            "Leave `uv` out (hidden seams), or pass \"bake\": false with \"uv\": \"none\".");
    out.overwrite = tooling_detail::arg_bool(a, "overwrite", false);

    const std::size_t slash = out.source.find_last_of('/');
    const std::string name = out.source.substr(slash == std::string::npos ? 0 : slash + 1);
    const std::string prefix = slash == std::string::npos ? std::string() : out.source.substr(0, slash + 1);
    // only the extension goes from the name: hero.v2.glb and hero.v3.glb are two models
    const std::size_t cut =
        ends_with(to_lower(name), kModelDocSuffix) ? name.size() - std::strlen(kModelDocSuffix) : name.rfind('.');
    const std::string byDefault = prefix + name.substr(0, cut) + "_retopo" + kModelDocSuffix;
    out.docRel = tooling_detail::arg_string(a, "out", false, byDefault);
    if ((!a.contains("out") || a["out"].is_null()) && !starts_with(out.source, "assets/"))
        bad("/path",
            "'" + out.source +
                "' is outside assets/, where a model document has to be, so there is no default place "
                "for the result: pass `out`.",
            "Example: \"out\": \"assets/models/" + name.substr(0, cut) + "_retopo" + kModelDocSuffix + "\".");
    auto doc = fs::normalize_checked(out.docRel);
    if (!doc.ok() || doc->empty() || !starts_with(*doc, "assets/") || !ends_with(to_lower(*doc), kModelDocSuffix))
        bad("/out", "'" + out.docRel + "' is not a model document under assets/ ending in .model.json.",
            "Example: \"assets/models/robot_retopo.model.json\".");
    out.docRel = *doc;
    out.docStem = out.docRel.substr(0, out.docRel.size() - std::strlen(kModelDocSuffix));
    out.meshRel = out.docStem + ".mesh.glb";
    out.outputRel = out.docStem + ".glb";
    return out;
}

// The arguments the record keeps, every default spelled out: the same call has the same record.
Json recipe_arguments(const Arguments& args) {
    Json bake = false;
    if (args.bake)
        bake = Json::object(
            {{"size", args.size}, {"cage", args.cage}, {"aoSamples", args.aoSamples}, {"color", args.color}});
    return Json::object({{"path", args.source},
                         {"faces", args.retopo.faces},
                         {"symmetry", args.symmetry},
                         {"keepHard", args.keepHard},
                         {"out", args.docRel},
                         {"bake", bake},
                         {"uv", args.uv}});
}

// ---- the source ----

struct Source {
    MeshData mesh;
    std::map<std::string, std::vector<std::uint8_t>>
        embedded;                     // pictures inside the file, by the name the materials got
    std::vector<std::string> inputs;  // project files it was read from
    std::vector<std::string> warnings;
};

// A skeleton, animations or morph targets live on the vertices a retopology replaces, so they are refused, not dropped.
void refuse_rig(const std::string& projectDir, const std::string& rel) {
    const auto bytes = tooling_detail::read_file(project_file(projectDir, rel));
    if (!bytes) return;  // the reader that follows says why
    std::string_view text = *bytes;
    if (text.size() >= 20 && text.substr(0, 4) == "glTF") {
        std::uint32_t length = 0;
        for (int k = 3; k >= 0; --k) length = (length << 8) | static_cast<std::uint8_t>(text[12 + std::size_t(k)]);
        text = text.substr(20, length);
    }
    auto json = parse_json(std::string(text), rel);
    if (!json.ok() || !json->is_object()) return;
    auto count = [&](const char* key) {
        const auto it = json->find(key);
        return it != json->end() && it->is_array() ? it->size() : std::size_t(0);
    };
    bool targets = false;
    if (count("meshes") > 0)
        for (const Json& mesh : (*json)["meshes"]) {
            if (!mesh.is_object() || !mesh.contains("primitives") || !mesh["primitives"].is_array()) continue;
            for (const Json& prim : mesh["primitives"])
                if (prim.is_object() && prim.contains("targets") && prim["targets"].is_array() &&
                    !prim["targets"].empty())
                    targets = true;
        }
    std::vector<std::string> has;
    if (count("skins") > 0) has.emplace_back("a skeleton (skin)");
    if (count("animations") > 0) has.emplace_back("animations");
    if (targets) has.emplace_back("morph targets");
    if (has.empty()) return;
    fail("unsupported",
         "/path: '" + rel + "' has " + join(has, ", ") +
             ": model.retopo makes new vertices, so it would lose them. Nothing was written.",
         "Retopologise the model before it is rigged (rig.fit and rig.bake work on the result), or make a static copy "
         "with model.import_clean {\"source\":\"" +
             rel + "\"} (it keeps the bind pose and says what it leaves out) and retopologise that.");
}

void read_gltf_source(const std::string& projectDir, const std::string& rel, const ImportLimits& limits, Source& out) {
    refuse_rig(projectDir, rel);
    auto read = read_gltf_mesh(rel, limits);
    if (!read.ok())
        fail("failed", "/path: " + read.error().message,
             read.error().hint.empty() ? "Re-export the model as .glb." : read.error().hint);
    GltfMesh& gm = *read;
    if (gm.data.triangle_count() == 0)
        fail("failed", "/path: '" + rel + "' has no triangles.",
             "Re-export the model with its mesh (not only lines, points or an empty scene).");
    for (std::size_t i = 0; i < gm.embedded.size(); ++i) {
        if (gm.embedded[i].material >= gm.materials.size()) continue;
        const std::string name = std::format("embedded:{}", i + 1);
        set_gltf_image_path(gm, gm.embedded[i], name);
        out.embedded[name] = std::move(gm.embedded[i].bytes);
    }
    out.inputs.push_back(rel);
    for (const MeshSubmesh& sm : gm.data.submeshes)
        for (MeshMap map : kMeshMaps)
            if (const std::string& path = mesh_map_path(sm.material, map); !path.empty() && !out.embedded.count(path))
                out.inputs.push_back(path);
    for (const std::string& w : gm.warnings) out.warnings.push_back(w);
    out.mesh = std::move(gm.data);
}

Source read_source(const std::string& projectDir, const std::string& rel, const ImportLimits& limits) {
    Source out;
    if (!ends_with(to_lower(rel), kModelDocSuffix)) {
        read_gltf_source(projectDir, rel, limits, out);
    } else {
        std::vector<ModelIssue> issues;
        auto doc = load_model_doc(rel, &issues);
        if (!doc.ok()) fail("invalid_document", "/path: " + rel + ": " + doc.error().message, doc.error().hint);
        if (!doc->morphs.empty())
            fail("unsupported",
                 "/path: '" + rel +
                     "' has morph targets (`morphs`): model.retopo makes new vertices, so it would lose them. Nothing "
                     "was written.",
                 "Retopologise a copy of the document without `morphs` and add them to the result.");
        // a painted or textured look exists only in what the bake wrote
        bool textured = doc->texturing.has_value();
        for (const auto& [name, t] : doc->materialTexturing) textured = textured || t.rect.has_value();
        if (textured) {
            const ModelBakeStatus status = model_bake_status(projectDir, rel);
            if (status.state != ModelBakeState::Fresh)
                fail("not_baked",
                     "/path: '" + rel + "' draws its texture when it is baked, and its bake is " +
                         model_bake_state_name(status.state) + ".",
                     "Bake it first: model.bake {\"path\":\"" + rel + "\"}.");
            read_gltf_source(projectDir, status.output, limits, out);
            out.inputs.push_back(rel);
        } else {
            auto build = evaluate_model(*doc, model_project_eval_options(projectDir));
            if (!build.ok()) fail("failed", "/path: " + rel + ": " + build.error().message, build.error().hint);
            out.inputs.push_back(rel);
            for (const std::string& input : build->inputs) {
                const std::string lower = to_lower(input);
                if (ends_with(lower, ".glb") || ends_with(lower, ".gltf")) refuse_rig(projectDir, input);
                out.inputs.push_back(input);
            }
            out.mesh = std::move(build->data);
        }
        if (!doc->gameReady.is_null())
            out.warnings.push_back("the source's `gameReady` settings (LODs, colliders) are not copied to the new "
                                   "document: set them there with model.game_ready.");
        if (doc->face) out.warnings.push_back("the source's `face` section is not copied to the new document.");
    }
    if (!out.mesh.uvs1.empty())
        out.warnings.push_back("the source has a second uv set (a lightmap layout), which the new mesh does not keep.");
    std::vector<std::string> unique;
    for (const std::string& input : out.inputs)
        if (std::find(unique.begin(), unique.end(), input) == unique.end()) unique.push_back(input);
    out.inputs = std::move(unique);
    return out;
}

// ---- the files it writes ----

struct MapFile {
    const char* suffix;
    const char* key;
};
constexpr MapFile kMapColor{"_color.png", "color"};
constexpr MapFile kMapNormal{"_normal.png", "normal"};
constexpr MapFile kMapOcclusion{"_occlusion.png", "occlusion"};
constexpr MapFile kMapMetalRough{"_metalrough.png", "metalRough"};
constexpr MapFile kMapEmissive{"_emissive.png", "emissive"};

// The files this call may write, for the source's materials.
std::vector<std::string> possible_outputs(const Arguments& args, const MeshData& source) {
    std::vector<std::string> out = {args.docRel, args.meshRel, args.outputRel};
    if (!args.bake) return out;
    bool occlusion = args.aoSamples > 0, metalRough = false, emissive = false;
    for (const MeshSubmesh& sm : source.submeshes) {
        occlusion = occlusion || !sm.material.occlusionTexture.empty();
        metalRough = metalRough || (args.color && !sm.material.metalRoughTexture.empty());
        emissive = emissive || (args.color && !sm.material.emissiveTexture.empty());
    }
    out.push_back(args.docStem + kMapNormal.suffix);
    if (occlusion) out.push_back(args.docStem + kMapOcclusion.suffix);
    if (args.color) out.push_back(args.docStem + kMapColor.suffix);
    if (metalRough) out.push_back(args.docStem + kMapMetalRough.suffix);
    if (emissive) out.push_back(args.docStem + kMapEmissive.suffix);
    return out;
}

// Whether `rel` is still what this very call (the same arguments) wrote before: then it is remade without `overwrite`.
bool made_by_this_call(const std::string& projectDir, const Arguments& args, const std::string& rel) {
    const Json record = assets::entry(args.meshRel);
    const Json recipe = recipe_of(record);
    if (!recipe.is_object() || recipe.value("command", std::string()) != kCommand ||
        recipe.value("args", Json()) != recipe_arguments(args))
        return false;
    if (rel == args.outputRel) {  // baked from the document by model.bake, which keeps its own record
        const Json baked = recipe_of(assets::entry(rel));
        return baked.is_object() && baked.value("command", std::string()) == "model.bake" &&
               baked.value("args", Json::object()).value("path", std::string()) == args.docRel;
    }
    const Json prov = record.value("provenance", Json::object());
    const Json files = prov.value("files", Json::object());
    const auto listed = files.find(rel);
    if (listed == files.end() || !listed->is_string()) return false;
    const auto now = sha256_file_hex(project_file(projectDir, rel));
    return now.ok() && *now == listed->get<std::string>();
}

// Everything that could stop a write, before the first one.
void check_outputs(const std::string& projectDir, const Arguments& args, const Source& source) {
    std::set<std::string> read;
    for (const std::string& input : source.inputs) read.insert(to_lower(input));
    read.insert(to_lower(args.source));
    for (const std::string& rel : possible_outputs(args, source.mesh)) {
        if (read.count(to_lower(rel)))
            fail("invalid_argument",
                 "/out: the result would be written over '" + rel + "', which the source is read from.",
                 "Give another `out`, e.g. \"" + args.docStem + "_2" + kModelDocSuffix + "\".");
        std::error_code ec;
        const bool exists = stdfs::exists(project_write_file(projectDir, rel), ec);
        if (exists && !args.overwrite && !made_by_this_call(projectDir, args, rel))
            fail("exists", "/out: '" + rel + "' already exists.",
                 "Pass overwrite: true to replace it, or give another `out`.");
    }
}

// ---- uvs ----

// `made` unwrapped: the same triangles in the same order, so its quads stay pairs.
MeshData unwrap(const std::string& projectDir, const Arguments& args, const RetopoResult& made, ModelUvReport& report) {
    const MeshData& in = made.mesh;
    ModelMesh mesh;
    const std::size_t verts = in.vertex_count();
    for (std::size_t v = 0; v < verts; ++v) {
        mesh.positions.push_back({in.positions[v * 3], in.positions[v * 3 + 1], in.positions[v * 3 + 2]});
        mesh.normals.push_back({in.normals[v * 3], in.normals[v * 3 + 1], in.normals[v * 3 + 2]});
        mesh.uvs.push_back({0, 0});
        if (in.colors.size() == verts * 4)
            mesh.colors.push_back({in.colors[v * 4], in.colors[v * 4 + 1], in.colors[v * 4 + 2], in.colors[v * 4 + 3]});
        if (in.windData.size() == verts * 4)
            mesh.windData.push_back(
                {in.windData[v * 4], in.windData[v * 4 + 1], in.windData[v * 4 + 2], in.windData[v * 4 + 3]});
    }
    std::vector<std::string> parts;
    double area = 0;
    for (const MeshSubmesh& sm : in.submeshes) {
        auto found = std::find(parts.begin(), parts.end(), sm.part);
        if (found == parts.end()) found = parts.insert(parts.end(), sm.part);
        const auto part = static_cast<std::uint32_t>(found - parts.begin());
        for (std::uint32_t k = sm.start; k + 2 < sm.start + sm.count; k += 3) {
            const Vec3 a = mesh.positions[in.indices[k]], b = mesh.positions[in.indices[k + 1]],
                       c = mesh.positions[in.indices[k + 2]];
            area += 0.5 * double(length(cross(b - a, c - a)));
            mesh.indices.insert(mesh.indices.end(), {in.indices[k], in.indices[k + 1], in.indices[k + 2]});
            mesh.triParts.push_back(part);
        }
    }
    ModelUvSettings settings;
    settings.method = args.uv == "unwrap" ? ModelUvMethod::Unwrap : ModelUvMethod::Hidden;
    ModelUvOptions options;
    options.defaultTexelsPerMeter = model_project_eval_options(projectDir).defaultTexelsPerMeter;
    if (args.bake) {
        // the maps are this mesh's own: ask for more texels than fit, so the charts fill them
        settings.textureSize = args.size;
        settings.padding = std::clamp(args.size / 256, 2, 8);
        settings.texelsPerUnit = float(double(args.size) / std::sqrt(std::max(area, 1e-12)));
    }
    auto applied = model_uv_apply(mesh, parts, settings, options);
    if (!applied)
        fail("failed", "/uv: " + applied.error().message,
             applied.error().hint.empty() ? "Try \"uv\": \"unwrap\", or fewer faces." : applied.error().hint);
    report = std::move(applied->report);
    const ModelMesh& cut = applied->mesh;
    MeshInput out;
    for (const Vec3& p : cut.positions) out.positions.insert(out.positions.end(), {p.x, p.y, p.z});
    for (const Vec3& n : cut.normals) out.normals.insert(out.normals.end(), {n.x, n.y, n.z});
    for (const Vec2& t : cut.uvs) out.uvs.insert(out.uvs.end(), {t.x, t.y});
    for (const Vec4& c : cut.colors) out.colors.insert(out.colors.end(), {c.x, c.y, c.z, c.w});
    for (const Vec4& c : cut.windData) out.windData.insert(out.windData.end(), {c.x, c.y, c.z, c.w});
    out.indices = cut.indices;
    out.hasIndices = true;
    out.submeshes = in.submeshes;  // the triangles are in submesh order, so the ranges still hold
    auto data = build_mesh_data(out);
    if (!data)
        fail("failed", "/faces: the unwrapped mesh cannot be stored: " + data.error().message, "Ask for fewer faces.");
    return std::move(*data);
}

// ---- materials ----

// A material of the model document: every field of `m` the format holds.
Json material_json(const MeshMaterial& m) {
    auto color = [](Color c) {
        return Json::array({rounded(c.r, 1e4), rounded(c.g, 1e4), rounded(c.b, 1e4), rounded(c.a, 1e4)});
    };
    auto rgb = [](const std::array<float, 3>& c) {
        return Json::array({rounded(c[0], 1e4), rounded(c[1], 1e4), rounded(c[2], 1e4)});
    };
    Json j = Json::object({{"color", color(m.color)}});
    for (MeshMap map : kMeshMaps)
        if (const std::string& path = mesh_map_path(m, map); !path.empty()) j[mesh_map_key(map)] = path;
    if (m.metallic) j["metallic"] = rounded(*m.metallic, 1e4);
    if (m.roughness) j["roughness"] = rounded(*m.roughness, 1e4);
    if (m.emissive.r > 0 || m.emissive.g > 0 || m.emissive.b > 0 || !m.emissiveTexture.empty())
        j["emissive"] = color(m.emissive);
    if (m.doubleSided) j["doubleSided"] = true;
    if (m.blend) j["blend"] = true;
    if (m.clip) {
        j["alphaMode"] = "clip";
        if (m.alphaCutoff != 0.5f) j["alphaCutoff"] = rounded(m.alphaCutoff, 1e4);
    }
    const MaterialLayers& l = m.layers;
    if (l.hair > 0)
        j["hair"] = Json::object({{"strength", rounded(l.hair, 1e4)},
                                  {"shift", rounded(l.hairShift, 1e4)},
                                  {"secondaryShift", rounded(l.hairSecondaryShift, 1e4)},
                                  {"secondaryColor", rgb(l.hairSecondaryColor)},
                                  {"wrap", rounded(l.hairWrap, 1e4)}});
    if (l.leafTransmission > 0)
        j["leaf"] = Json::object({{"transmission", rounded(l.leafTransmission, 1e4)},
                                  {"color", rgb(l.leafTransmissionColor)},
                                  {"falloff", rounded(l.leafBacklightFalloff, 1e4)}});
    return j;
}

// What the new mesh's submesh is drawn with: the source's factors, and the baked maps instead of its pictures.
MeshMaterial new_material(const MeshMaterial& from, const std::map<std::string, std::string>& maps, bool colorBaked,
                          float emissiveScale) {
    MeshMaterial m = from;
    const bool hadMetalRough = !m.metalRoughTexture.empty();
    clear_mesh_textures(m);
    if (!colorBaked && !from.texture.empty()) {
        // the alpha that cut or faded it was in the picture that goes: opaque, not a card or a pane of one plain colour.
        // Tinted glass is see-through by its own colour too, and stays so.
        m.clip = false;
        m.blend = from.blend && from.color.a < 1;
    }
    if (hadMetalRough) {
        m.metallic.reset();
        m.roughness.reset();
    }
    auto map = [&](const MapFile& file) {
        const auto it = maps.find(file.key);
        return it == maps.end() ? std::string() : it->second;
    };
    if (colorBaked) {
        m.color = Color{1, 1, 1, 1};
        m.texture = map(kMapColor);
    }
    m.normalTexture = map(kMapNormal);
    m.normalScale = 1;
    m.occlusionTexture = map(kMapOcclusion);
    m.occlusionStrength = 1;
    if (m.metalRoughTexture = map(kMapMetalRough); !m.metalRoughTexture.empty()) {
        m.metallic = 1.0f;
        m.roughness = 1.0f;
    }
    if (m.emissiveTexture = map(kMapEmissive); !m.emissiveTexture.empty())
        m.emissive = Color{emissiveScale, emissiveScale, emissiveScale, 1};
    m.layers.hairFlowMap = false;  // the normal map is baked anew
    return m;
}

// Whether the source's material has a layer a model document cannot hold.
bool has_other_layers(const MaterialLayers& layers) {
    MaterialLayers rest = layers;
    const MaterialLayers none;
    rest.hair = none.hair;
    rest.leafTransmission = none.leafTransmission;
    return rest.any() || layers.hairFlowMap;
}

// The colour space the maps are composed in: the main scene's.
bool main_scene_is_linear(const std::string& projectDir) {
    auto parsed = [&](const stdfs::path& file) -> Json {
        const auto text = tooling_detail::read_file(file);
        if (!text) return Json::object();
        auto json = parse_json(*text, "project");
        return json.ok() && json->is_object() ? *json : Json::object();
    };
    const Json project = parsed(project_file(projectDir, "factoria.json"));
    const auto main = project.find("mainScene");
    const std::string rel =
        main != project.end() && main->is_string() ? main->get<std::string>() : std::string("scenes/main.scene.json");
    auto norm = fs::normalize_checked(rel);
    if (!norm.ok() || norm->empty()) return false;
    const Json scene = parsed(project_file(projectDir, *norm));
    const auto settings = scene.find("settings");
    if (settings == scene.end() || !settings->is_object()) return false;
    const auto space = settings->find("colorSpace");
    return space != settings->end() && space->is_string() && space->get<std::string>() == "linear";
}

// ---- writing ----

void write_project(const std::string& projectDir, const std::string& rel, std::string_view bytes) {
    std::string err;
    if (!tooling_detail::write_file(project_write_file(projectDir, rel), bytes, &err))
        fail("failed", "Cannot write '" + rel + "': " + err, "Check that the folder is writable.");
}

void write_bytes(const std::string& projectDir, const std::string& rel, const std::vector<std::uint8_t>& bytes) {
    write_project(projectDir, rel, std::string_view(reinterpret_cast<const char*>(bytes.data()), bytes.size()));
}

void record(const std::string& rel, const Json& provenance) {
    auto done = assets::update_entry(rel, [&](Json& e) {
        e.erase("analysis");
        e["provenance"] = provenance;
    });
    if (!done.ok())
        fail("failed", "'" + rel + "' was written, but assets.json was not updated: " + done.error().message,
             done.error().hint);
}

Json model_retopo_command(const std::string& projectDir, const Json& a) {
    const Arguments args = read_arguments(projectDir, a);
    const ImportLimits limits = project_import_limits(projectDir);
    require_usable_manifest(projectDir);
    ProjectRootGuard root(projectDir);

    report_command_progress("retopo: reading the source");
    Source source = read_source(projectDir, args.source, limits);
    check_outputs(projectDir, args, source);
    stop_if_cancelled();

    auto made = model_retopo(source.mesh, args.retopo);
    if (!made) {
        stop_if_cancelled();
        fail("failed", made.error().message, made.error().hint);
    }
    std::vector<std::string> warnings = source.warnings;
    warnings.insert(warnings.end(), made->report.warnings.begin(), made->report.warnings.end());
    if (args.retopo.symmetry != RetopoSymmetry::None) {
        const int axis = args.symmetry == "x" ? 0 : args.symmetry == "y" ? 1 : 2;
        const Vec3 lo = source.mesh.bmin, hi = source.mesh.bmax;
        const float low[3] = {lo.x, lo.y, lo.z}, high[3] = {hi.x, hi.y, hi.z};
        const float centre = 0.5f * (low[axis] + high[axis]);
        if (std::abs(centre) > 0.02f * length(hi - lo))
            warnings.push_back(std::format(
                "symmetry: the mirror plane is {0} = 0 and the source is centred at {0} = {1:.3g}, so what was on the "
                "negative side was replaced by a mirror image of the positive one. Centre it first "
                "(model.import_clean, `origin`) if that is not what you want.",
                args.symmetry, centre));
    }
    for (const MeshSubmesh& sm : made->mesh.submeshes)
        if (has_other_layers(sm.material.layers)) {
            warnings.push_back("the material '" + sm.material.name +
                               "' has layers a model document does not hold (clear coat, sheen, transmission, ior, "
                               "a hair flow map...): they were left out.");
            break;
        }
    stop_if_cancelled();

    // ---- uvs ----
    std::optional<ModelUvReport> uvReport;
    MeshData low;
    if (args.uv == "none") {
        low = made->mesh;
    } else {
        report_command_progress("retopo: unwrapping");
        ModelUvReport report;
        low = unwrap(projectDir, args, *made, report);
        for (const std::string& w : report.warnings) {
            if (args.bake && w.find("`texelsPerUnit`") != std::string::npos) continue;
            std::string text = w;
            // the advice of a stretched chart names an option of model.uv: say what this command offers instead
            if (const auto at = text.find("; use more seams"); at != std::string::npos)
                text.replace(at, std::string::npos,
                             args.uv == "hidden" ? "; try `uv` \"unwrap\" or more `faces`" : "; try more `faces`");
            warnings.push_back("uv: " + text);
        }
        uvReport = std::move(report);
    }
    stop_if_cancelled();

    // ---- the maps ----
    std::optional<BakeHighResult> baked;
    if (args.bake) {
        BakeHighOptions options;
        options.size = args.size;
        options.cage = float(args.cage);
        options.aoSamples = args.aoSamples;
        options.color = args.color;
        options.linearColor = main_scene_is_linear(projectDir);
        options.loadTexture = [&](std::string_view path) -> Result<Image> {
            const auto it = source.embedded.find(std::string(path));
            if (it == source.embedded.end()) return load_image(path, limits);
            return decode_image(it->second.data(), it->second.size(), limits, path);
        };
        auto result = bake_high_to_low(low, source.mesh, options);
        if (!result) {
            stop_if_cancelled();
            fail("failed", "/bake" + result.error().message, result.error().hint);
        }
        baked = std::move(*result);
        for (const std::string& w : baked->report.warnings) warnings.push_back("bake: " + w);
        // a few shared texels are a warning; this many make maps that are wrong all over
        if (baked->report.overlapped * 10 > baked->report.texels)
            fail("failed",
                 std::format("/bake: {} of {} texels are shared by two or more triangles of the new mesh, so the maps "
                             "would be wrong; nothing was written.",
                             baked->report.overlapped, baked->report.texels),
                 "Ask for fewer `faces`, try `uv` \"unwrap\", or pass `bake`: false for the mesh alone.");
    } else {
        for (const MeshSubmesh& sm : source.mesh.submeshes)
            if (!same_mesh_maps(sm.material, MeshMaterial{}) || !sm.material.texture.empty()) {
                warnings.push_back(
                    "without `bake` the source's pictures were left out of the materials: they were made "
                    "for its uvs, and the new mesh has others.");
                break;
            }
    }

    // ---- the mesh and its materials ----
    std::map<std::string, std::string> maps;
    std::vector<std::pair<std::string, const Image*>> pictures;
    if (baked) {
        const std::pair<MapFile, const Image*> all[] = {{kMapColor, &baked->color},
                                                        {kMapNormal, &baked->normal},
                                                        {kMapOcclusion, &baked->occlusion},
                                                        {kMapMetalRough, &baked->metalRough},
                                                        {kMapEmissive, &baked->emissive}};
        for (const auto& [file, image] : all) {
            if (image->empty()) continue;
            maps[file.key] = args.docStem + file.suffix;
            pictures.emplace_back(maps[file.key], image);
        }
    }
    MeshData mesh = low;
    if (args.bake && args.color) mesh.colors.clear();  // the colour map holds them
    // The mesh node matches a material by name: two that differ (a glTF may repeat a name, or leave it out) get two.
    Json materials = Json::object();
    for (std::size_t s = 0; s < mesh.submeshes.size(); ++s) {
        MeshSubmesh& sm = mesh.submeshes[s];
        const float emissiveScale = baked ? baked->report.emissiveScale : 1.0f;
        const bool colorBaked = args.bake && args.color;
        if (!colorBaked && !sm.material.texture.empty() &&
            (sm.material.clip || (sm.material.blend && sm.material.color.a >= 1)))
            warnings.push_back("the material '" + sm.material.name +
                               "' was cut out or see-through by the alpha of its colour picture, which is left out "
                               "without a colour map: the new material is opaque. Bake with `color` on to keep it.");
        sm.material = new_material(sm.material, maps, colorBaked, emissiveScale);
        const Json body = material_json(sm.material);
        const std::string base = sm.material.name.empty() ? std::string("surface") : sm.material.name;
        std::string name = base;
        for (int n = 2; materials.contains(name) && materials[name] != body; ++n) name = std::format("{}_{}", base, n);
        materials[name] = body;
        sm.material.name = name;
        sm.quads = std::size_t(made->quads[s]) * 6 == sm.count;
    }

    const RetopoReport& r = made->report;
    Json doc = Json::object({{"format", kModelDocFormat}});
    doc["doc"] = std::format("Retopology of {} (model.retopo): {} faces{}.", args.source, r.faces,
                             args.bake ? ", with the original's maps baked onto them" : "");
    doc["materials"] = materials;
    doc["nodes"] = Json::array({Json::object({{"op", "mesh"}, {"id", "mesh_1"}, {"source", args.meshRel}})});
    std::vector<ModelIssue> issues;
    auto parsed = parse_model_doc(doc, args.docRel, &issues);
    if (!parsed.ok())
        fail("invalid_document", "the document model.retopo made is not valid: " + parsed.error().message,
             parsed.error().hint);
    auto glb = mesh_to_glb(mesh, args.meshRel);
    if (!glb.ok()) fail("failed", "model.retopo: " + glb.error().message, glb.error().hint);
    std::vector<std::pair<std::string, std::vector<std::uint8_t>>> files;
    for (const auto& [rel, image] : pictures) files.emplace_back(rel, encode_png(*image));
    check_outputs(projectDir, args, source);  // nothing appeared while it worked
    stop_if_cancelled();

    // ---- write ----
    report_command_progress("retopo: writing");
    Json provenance =
        Json::object({{"origin", "generated"},
                      {"ai", false},
                      {"provider", kProvider},
                      {"source", args.source},
                      {"date", assets::today()},
                      {"recipe", make_recipe(projectDir, kCommand, recipe_arguments(args), source.inputs)}});
    // AI-made or licensed pieces (the source and everything it was read from, the textures above all) pass it on
    const assets_detail::SourceRights rights = assets_detail::joined_rights(projectDir, source.inputs);
    provenance["ai"] = rights.ai;
    if (!rights.license.empty()) provenance["license"] = rights.license;
    if (!rights.author.empty()) provenance["author"] = rights.author;
    for (const auto& [rel, bytes] : files) {
        write_bytes(projectDir, rel, bytes);
        Json p = provenance;
        p["kind"] = "image";
        p["notes"] = "A map baked from '" + args.source + "' onto its retopology '" + args.docRel + "'.";
        record(rel, p);
        embed_recorded_source(projectDir, rel);
    }
    write_bytes(projectDir, args.meshRel, *glb);
    provenance["kind"] = "model3d";
    provenance["notes"] = "The retopology of '" + args.source + "', read by '" + args.docRel + "'.";
    record(args.meshRel, provenance);
    embed_recorded_source(projectDir, args.meshRel);
    write_project(projectDir, args.docRel, dump_json(doc));

    // the hashes of what was written: the same call again may replace these files while they are still these. Kept
    // before the document bake, so a call cancelled there can be made again.
    Json written = Json::object();
    std::vector<std::string> own = {args.docRel, args.meshRel};
    for (const auto& file : files) own.push_back(file.first);
    for (const std::string& rel : own)
        if (auto hash = sha256_file_hex(project_file(projectDir, rel)); hash.ok()) written[rel] = *hash;
    {
        auto done = assets::update_entry(args.meshRel, [&](Json& e) { e["provenance"]["files"] = written; });
        if (!done.ok()) warnings.push_back("assets.json was not updated: " + done.error().message);
    }

    Json result = Json::object(
        {{"path", args.docRel}, {"mesh", args.meshRel}, {"output", args.outputRel}, {"source", args.source}});
    auto bake = bake_model_document(projectDir, args.docRel, {false, args.overwrite});
    if (!bake.ok()) {
        warnings.push_back("the document was written but not baked: " + bake.error().message + " " + bake.error().hint);
        result.erase("output");
    } else {
        result["output"] = bake->output;
    }
    // ---- the report ----
    Json report = retopo_report_json(r);
    report["sourceTriangles"] = source.mesh.triangle_count();
    report["sourceVertices"] = source.mesh.vertex_count();
    report["warnings"] = warnings;
    if (uvReport) {
        Json uv = Json::object({{"method", args.uv},
                                {"charts", uvReport->charts},
                                {"textureSize", uvReport->textureSize},
                                {"seamLength", rounded(uvReport->seamLength, 1e4)},
                                {"stretchMean", rounded(uvReport->stretchMean, 1e3)}});
        if (uvReport->seamInSight)
            uv["seamInSight"] = Json::object({{"length", rounded(uvReport->seamInSight->length, 1e4)},
                                              {"share", rounded(uvReport->seamInSight->share, 1e3)}});
        report["uv"] = uv;
    }
    if (baked) {
        report["bake"] = Json::object({{"size", args.size},
                                       {"texels", baked->report.texels},
                                       {"missed", baked->report.missed},
                                       {"cage", rounded(baked->report.cage, 1e6)}});
        Json list = Json::object();
        for (const auto& [key, rel] : maps) list[key] = rel;
        result["maps"] = list;
    }
    result["report"] = report;
    result["summary"] = std::format("{} triangles -> {} faces ({:.0f}% quads), at most {:.3g} from the original{}.",
                                    source.mesh.triangle_count(), r.faces, 100.0 * r.quadShare, r.maxDistance,
                                    baked ? std::format(", {} maps of {} px", maps.size(), args.size) : std::string());
    result["nextSteps"] = Json::array(
        {"model.info {\"path\":\"" + args.docRel + "\"} measures the new model; model.edit adds modifiers or nodes.",
         "A character is rigged on the result: rig.fit {\"model\":\"" + args.outputRel + "\"}."});
    return result;
}

Json obj(std::initializer_list<std::pair<const char*, Json>> props) {
    Json p = Json::object();
    for (const auto& [k, v] : props) p[k] = v;
    return p;
}

}  // namespace

void register_model_retopo_command(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = kCommand;
    info.category = "assets";
    info.readOnly = false;
    info.summary = "Remake a dense mesh (.glb or model document) as a light quad mesh with uvs, and bake the "
                   "original's detail and colour onto it.";
    info.description =
        "New topology for a dense mesh: `faces` quads that follow the surface and its hard edges, uvs with seams "
        "out of sight, and the original's maps baked onto them (normal, occlusion, colour, and metal-rough and "
        "emissive when it has them). The source is never changed: the result is `<name>_retopo.model.json` (or "
        "`out`) reading `<name>_retopo.mesh.glb`, baked to `<name>_retopo.glb`. A skinned, animated or morphed "
        "source is refused. Example: {\"path\":\"assets/models/statue.glb\",\"faces\":4000}" FA_COMMAND_DETAILS
        "`path` is a .glb, .gltf or .model.json of the project (a textured document must be baked first). "
        "`symmetry` x, y or z rebuilds the half on the positive side of that plane through the origin and mirrors "
        "it. `keepHard`: edges sharper than this many degrees stay edges. `uv`: hidden (default), unwrap (xatlas) "
        "or none (no uvs, only with bake false). `bake`: true, false (the pictures are then left out: they were "
        "made for the old uvs) or {size, cage, aoSamples, color}; maps are composed for the colour space of the "
        "main scene. An existing output is refused without `overwrite`, except that the same call replaces the "
        "files it wrote while nobody changed them (so assets.regenerate works when the source changes). The report "
        "gives the counts before and after, the quad share, the largest and mean distance to the original, the "
        "uv charts and how much seam is in sight, the bake's coverage and warnings in words. Quads are kept in "
        "the .glb (two triangles each, marked in the primitive's extras). Then rig.fit fits a skeleton to the "
        "result.";
    Json bakeProps = obj(
        {{"size", Json::object({{"type", "integer"},
                                {"minimum", 16},
                                {"maximum", 4096},
                                {"default", 1024},
                                {"description", "Pixels of each side of the maps."}})},
         {"cage", Json::object({{"type", "number"},
                                {"minimum", 0},
                                {"default", 0},
                                {"description", "How far from the new surface the rays look for the original, in "
                                                "model units; 0 = measured."}})},
         {"aoSamples", Json::object({{"type", "integer"},
                                     {"minimum", 0},
                                     {"maximum", 256},
                                     {"default", 32},
                                     {"description", "Occlusion rays per texel; 0 = no occlusion map."}})},
         {"color", Json::object({{"type", "boolean"},
                                 {"default", true},
                                 {"description",
                                  "Bake the colour (with alpha), metal-rough and emissive maps the "
                                  "original has; false = the normal and occlusion maps only, and a material that was "
                                  "cut out or see-through by its colour picture turns opaque."}})}});
    info.inputSchema = Json::object(
        {{"type", "object"},
         {"required", Json::array({"path", "faces"})},
         {"additionalProperties", false},
         {"properties",
          obj({{"path",
                Json::object({{"type", "string"},
                              {"description", "The dense mesh: a project-relative .glb, .gltf or .model.json."}})},
               {"faces", Json::object({{"type", "integer"},
                                       {"minimum", kRetopoMinFaces},
                                       {"maximum", kRetopoMaxFaces},
                                       {"description", "Faces wanted: about 2000 for a prop, 8000 to 20000 for a "
                                                       "character."}})},
               {"symmetry", Json::object({{"type", "string"},
                                          {"enum", Json::array({"none", "x", "y", "z"})},
                                          {"default", "none"},
                                          {"description", "Mirror the result across this axis' plane through the "
                                                          "origin."}})},
               {"keepHard", Json::object({{"type", "number"},
                                          {"minimum", 0},
                                          {"maximum", 180},
                                          {"default", 40},
                                          {"description", "Edges sharper than this many degrees stay edges; 180 = "
                                                          "none. Noise of small triangles is not read as an edge."}})},
               {"out", Json::object({{"type", "string"},
                                     {"description", "The model document to write, under assets/, ending in "
                                                     ".model.json. Default <source folder>/<name>_retopo"
                                                     ".model.json; needed for a source outside assets/."}})},
               {"bake", Json::object({{"type", Json::array({"boolean", "object"})},
                                      {"default", true},
                                      {"additionalProperties", false},
                                      {"properties", bakeProps},
                                      {"description", "Bake the original's maps onto the new mesh: true, false, or "
                                                      "an object with its settings."}})},
               {"uv", Json::object({{"type", "string"},
                                    {"enum", Json::array({"hidden", "unwrap", "none"})},
                                    {"default", "hidden"},
                                    {"description", "How the uvs are cut: hidden seams, xatlas unwrap, or none."}})},
               {"overwrite", Json::object({{"type", "boolean"},
                                           {"default", false},
                                           {"description", "Replace outputs that already exist."}})}})}});
    mark_paths(info.inputSchema, "read", {"path"});
    mark_paths(info.inputSchema, "write", {"out"});
    registry.add(info, [projectDir](const Json& args) {
        return model_retopo_command(projectDir, args.is_null() ? Json::object() : args);
    });
    using namespace capability_sets;  // capability.h: writes the new mesh, its maps and the model document
    declare_command_capabilities(registry, {{kCommand, writes_project()}});
}

}  // namespace fa::assets_detail
