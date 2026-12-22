// image.to_material (docs/images/IMAGES_TO_MATERIAL.md): the maps of fa/tooling/image_material.h written as image documents
// with their PNGs, the .material.json that uses them and a sheet of it under three lights. All of the set is written or
// none of it: what a failed call had written is put back.
#include <algorithm>
#include <cmath>
#include <filesystem>
#include <format>
#include <map>
#include <optional>

#include "fa/core/asset_manifest.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/tooling/project_fs.h"
#include "fa/core/strings.h"
#include "fa/tooling/image_doc.h"
#include "fa/tooling/image_material.h"
#include "fa/tooling/image_synth.h"
#include "fa/tooling/image_tile.h"
#include "fa/tooling/material_presets.h"
#include "image_edit.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr const char* kCommand = "image.to_material";
constexpr const char* kProvider = "factoria image.to_material";
constexpr const char* kMaterialSuffix = ".material.json";
constexpr int kMinSize = 8;

// The files of one material, project-relative. `out` is the .material.json.
struct Names {
    std::string material, shader, sheet;
    std::array<std::string, kMaterialMapCount> document, png, layer;

    explicit Names(const std::string& out) : material(out) {
        const std::string base = out.substr(0, out.size() - std::string(kMaterialSuffix).size());
        shader = base + ".surface.glsl";
        sheet = base + "_sheet.png";
        for (std::size_t k = 0; k < kMaterialMapCount; ++k) {
            const std::string map = material_map_name(static_cast<MaterialMapKind>(k));
            document[k] = base + "_" + map + ".image.json";
            png[k] = base + "_" + map + ".png";
            layer[k] = base + "_" + map + ".layers/" + map + ".png";
        }
    }
    const std::string& albedo_layer() const { return layer[0]; }  // its assets.json entry records the set
    std::vector<std::string> all() const {
        std::vector<std::string> out{material, shader, sheet};
        for (std::size_t k = 0; k < kMaterialMapCount; ++k) out.insert(out.end(), {document[k], png[k], layer[k]});
        return out;
    }
    std::vector<std::string> pictures() const {
        std::vector<std::string> out{sheet};
        for (std::size_t k = 0; k < kMaterialMapCount; ++k) out.insert(out.end(), {png[k], layer[k]});
        return out;
    }
};

stdfs::path resolved(const std::string& projectDir, const std::string& rel) {
    auto path = resolve_project_path(projectDir, rel);
    if (!path.ok()) fail("invalid_argument", path.error().message, path.error().hint);
    return *path;
}

struct Input {
    std::string rel;
    Image image;
};
Input read_picture(const std::string& projectDir, const Json& a) {
    Input in;
    const std::string given = tooling_detail::arg_string(a, "path", true);
    auto norm = fs::normalize_checked(given);
    if (!norm.ok() || norm->empty())
        arg_error(kCommand, "/path", "'" + given + "' is not a path inside the project.",
                  "Use a project-relative path such as \"assets/photos/bricks.png\".");
    in.rel = *norm;
    if (ends_with(to_lower(in.rel), ".image.json"))
        arg_error(kCommand, "/path", "'" + in.rel + "' is an image document, and this command reads a picture.",
                  "Pass the PNG the document bakes (image.bake writes it).");
    const stdfs::path path = resolved(projectDir, in.rel);
    auto bytes = tooling_detail::read_file(path);
    if (!bytes)
        arg_error(kCommand, "/path", "Cannot read '" + in.rel + "'.",
                  "Check that the file exists; it is relative to the project folder.");
    const auto* data = reinterpret_cast<const std::uint8_t*>(bytes->data());
    if (auto size = image_size(data, bytes->size());
        size.ok() && (size->width > kImageSynthMaxSize || size->height > kImageSynthMaxSize))
        arg_error(kCommand, "/path",
                  std::format("'{}' is {} x {} pixels; a side may be at most {}.", in.rel, size->width, size->height,
                              kImageSynthMaxSize),
                  "Make a smaller copy of it (image.resize), or cut the area you want.");
    auto img = decode_image(data, bytes->size(), project_import_limits_or_default(projectDir), in.rel);
    if (!img.ok()) arg_error(kCommand, "/path", img.error().message, img.error().hint);
    in.image = std::move(*img);
    return in;
}

std::string material_out(const std::string& input, const std::string& given) {
    const std::string suffix = kMaterialSuffix;
    const char* example = "Example: \"assets/materials/bricks.material.json\".";
    if (given.empty()) {
        std::string stem = input.substr(0, input.size() - fs::extension(input).size());
        if (stem.starts_with("assets/")) return stem + suffix;
        if (const auto slash = stem.find_last_of('/'); slash != std::string::npos) stem = stem.substr(slash + 1);
        return "assets/materials/" + stem + suffix;
    }
    auto norm = fs::normalize_checked(given);
    if (!norm.ok() || norm->empty() || fs::is_absolute(given))
        arg_error(kCommand, "/out", "'" + given + "' is not a path inside the project.", example);
    const std::string name = norm->substr(norm->find_last_of('/') + 1);
    if (!norm->starts_with("assets/") || !ends_with(*norm, suffix) || name.size() == suffix.size())
        arg_error(kCommand, "/out",
                  "`out` is the material to write, a .material.json under assets/; got '" + given + "'.", example);
    return *norm;
}

// Every file of the set can be written, and none of them replaces something that is not this command's own, unchanged.
void check_outputs(const std::string& projectDir, const Names& names, const std::string& input, bool overwrite) {
    for (const std::string& rel : names.all()) {
        if (to_lower(rel) == to_lower(input))
            arg_error(kCommand, "/out", "'" + rel + "' of the material is the picture being read.",
                      "Give another name in `out`, so that the maps can be made again from the original.");
        imgedit::check_write_target(projectDir, rel, kCommand, "out");
    }
    require_usable_manifest(projectDir);
    ProjectRootGuard root(projectDir);
    const Json entry = assets::entry(names.albedo_layer());
    Json made = Json::object();
    if (entry.contains("provenance") && entry["provenance"].is_object() &&
        entry["provenance"].value("provider", std::string()) == kProvider && entry["provenance"].contains("files") &&
        entry["provenance"]["files"].is_object())
        made = entry["provenance"]["files"];
    for (const std::string& rel : names.all()) {
        const stdfs::path path = resolved(projectDir, rel);
        std::error_code ec;
        for (stdfs::path up = path.parent_path(); !up.empty() && up != up.parent_path(); up = up.parent_path()) {
            const auto status = stdfs::status(up, ec);
            if (stdfs::exists(status) && !stdfs::is_directory(status))
                fail("failed", "Cannot write '" + rel + "': '" + fs::path_to_utf8(up) + "' is a file, not a folder.",
                     "Move that file away, or give another path in `out`.");
            if (stdfs::is_directory(status)) break;
        }
        const auto status = stdfs::status(path, ec);
        if (!stdfs::exists(status)) continue;
        if (!stdfs::is_regular_file(status))
            fail("failed", "Cannot write '" + rel + "': it is a folder.", "Give another path in `out`.");
        if (overwrite) continue;
        auto hash = sha256_file_hex(path);
        if (hash.ok() && made.contains(rel) && made[rel].is_string() && made[rel].get<std::string>() == hash.value())
            continue;
        fail("exists",
             "'" + rel + "' already exists and is not what " + kCommand +
                 " wrote (another command or a person made or "
                 "changed it).",
             "Pass overwrite: true to replace the material and its maps, or give another path in `out`.");
    }
}

// The files and assets.json entries as they were, to put back when a later write fails.
class Before {
public:
    Before(const std::string& projectDir, const Names& names) : projectDir_(projectDir) {
        for (const std::string& rel : names.all()) {
            const stdfs::path path = resolved(projectDir, rel);
            std::error_code ec;
            std::optional<std::string> bytes;
            if (stdfs::exists(path, ec)) {
                bytes = tooling_detail::read_file(path);
                if (!bytes)
                    fail("failed", "Cannot read '" + rel + "' to keep a copy of it.", "Close what has it open.");
            }
            files_.emplace_back(rel, std::move(bytes));
        }
        for (const std::string& rel : names.pictures()) {
            const Json e = assets::entry(rel);
            entries_[rel] = e.is_object() ? e : Json::object();
        }
        for (const std::string& rel : names.layer) {
            const stdfs::path folder = resolved(projectDir, rel).parent_path();
            std::error_code ec;
            if (!stdfs::exists(folder, ec)) newFolders_.push_back(folder);
        }
    }

    // What could not be put back (empty: everything is as it was).
    std::vector<std::string> restore() const {
        std::vector<std::string> failed;
        for (const auto& [rel, bytes] : files_) {
            const stdfs::path path = resolved(projectDir_, rel);
            std::error_code ec;
            if (!bytes) {
                if (stdfs::is_regular_file(path, ec) && !stdfs::remove(path, ec)) failed.push_back(rel);
                continue;
            }
            auto now = tooling_detail::read_file(path);
            if (now && *now == *bytes) continue;
            if (!tooling_detail::write_file(path, *bytes)) failed.push_back(rel);
        }
        for (const stdfs::path& folder : newFolders_) {
            std::error_code ec;
            if (stdfs::is_directory(folder, ec) && stdfs::is_empty(folder, ec)) stdfs::remove(folder, ec);
        }
        auto updated = assets::update_manifest([&](Json& doc) {
            if (!doc.contains("assets") || !doc["assets"].is_object()) return;
            for (const auto& [rel, entry] : entries_) {
                if (entry.empty())
                    doc["assets"].erase(rel);
                else
                    doc["assets"][rel] = entry;
            }
        });
        if (!updated.ok()) failed.push_back("assets.json");
        return failed;
    }

private:
    std::string projectDir_;
    std::vector<std::pair<std::string, std::optional<std::string>>> files_;
    std::map<std::string, Json> entries_;
    std::vector<stdfs::path> newFolders_;
};

void write_bytes(const std::string& projectDir, const std::string& rel, std::string_view bytes) {
    std::string err;
    if (!tooling_detail::write_file(project_write_file(projectDir, rel), bytes, &err))
        fail("failed", "Cannot write '" + rel + "': " + err, "Check that the file and its folder are writable.");
}

void write_picture(const std::string& projectDir, const std::string& rel, const Image& img, const Json& provenance) {
    const std::vector<std::uint8_t> png = encode_png(img);
    write_bytes(projectDir, rel, std::string_view(reinterpret_cast<const char*>(png.data()), png.size()));
    auto updated = assets::update_entry(rel, [&](Json& e) {
        e.erase("analysis");
        e.erase("sheet");
        e["provenance"] = provenance;
    });
    if (!updated.ok()) fail("failed", "assets.json was not updated: " + updated.error().message, updated.error().hint);
}

Json material_json(const Names& names, const std::string& input, const std::string& surface, float metallic, bool tile,
                   bool linear) {
    const char* sampler = tile ? "linearRepeat" : "linear";
    auto texture = [&](MaterialMapKind k, const char* doc) {
        return Json::object({{"default", names.png[static_cast<std::size_t>(k)]}, {"sampler", sampler}, {"doc", doc}});
    };
    Json textures =
        Json::object({{"albedoTex", texture(MaterialMapKind::Albedo, "Base colour (sRGB).")},
                      {"normalTex", texture(MaterialMapKind::Normal, "Tangent-space normal, green up (data).")},
                      {"roughnessTex", texture(MaterialMapKind::Roughness, "Roughness in r (data).")},
                      {"occlusionTex", texture(MaterialMapKind::Occlusion, "Ambient occlusion in r (data).")}});
    Json params = Json::object(
        {{"metallic", Json::object({{"type", "float"},
                                    {"default", metallic},
                                    {"min", 0.0},
                                    {"max", 1.0},
                                    {"doc", "1 for a metal, 0 for everything else (from `surface`)."}})},
         {"linearScene",
          Json::object({{"type", "float"},
                        {"default", linear ? 1.0 : 0.0},
                        {"min", 0.0},
                        {"max", 1.0},
                        {"doc", "1 in a scene whose SceneSettings.colorSpace is linear, where a texture arrives "
                                "decoded as a colour: the normal, roughness and occlusion maps are encoded back before "
                                "they are read. 0 in a gamma scene."}})}});

    Json nodes = Json::array(), links = Json::array();
    auto node = [&](const char* id, const char* type, int x, int y, Json extra = Json::object()) {
        Json n = Json::object({{"id", id}, {"type", type}, {"pos", Json::array({x, y})}});
        for (auto& [key, value] : extra.items()) n[key] = value;
        nodes.push_back(std::move(n));
    };
    auto link = [&](const char* from, const char* to) { links.push_back(Json::object({{"from", from}, {"to", to}})); };

    node("albedo", "texture", 0, 0, Json::object({{"texture", "albedoTex"}}));
    link("albedo.rgb", "out.albedo");
    // The data maps go through pow(sample, 1) in a gamma scene and pow(sample, 1/2.2) in a linear one.
    node("linear", "param", 0, 800, Json::object({{"param", "linearScene"}}));
    node("gamma", "math.lerp", 200, 800, Json::object({{"inputs", Json::object({{"a", 1.0}, {"b", 0.4545}})}}));
    link("linear.value", "gamma.t");
    auto data = [&](const char* id, const char* tex, const char* value, int y) {
        const std::string sample = std::string(id) + "Sample";
        node(sample.c_str(), "texture", 0, y, Json::object({{"texture", tex}}));
        node(value, "math.pow", 400, y);
        link((sample + ".rgb").c_str(), (std::string(value) + ".a").c_str());
        link("gamma.result", (std::string(value) + ".b").c_str());
    };
    data("normal", "normalTex", "normalData", 200);
    data("roughness", "roughnessTex", "roughnessData", 400);
    data("occlusion", "occlusionTex", "occlusionData", 600);
    node("twice", "math.mul", 600, 200, Json::object({{"inputs", Json::object({{"b", 2.0}})}}));
    node("signed", "math.sub", 800, 200, Json::object({{"inputs", Json::object({{"b", 1.0}})}}));
    node("unit", "math.normalize", 1000, 200);
    link("normalData.result", "twice.a");
    link("twice.result", "signed.a");
    link("signed.result", "unit.x");
    link("unit.result", "out.tangentNormal");
    node("roughnessSplit", "math.split", 600, 400);
    node("occlusionSplit", "math.split", 600, 600);
    link("roughnessData.result", "roughnessSplit.value");
    link("occlusionData.result", "occlusionSplit.value");
    link("roughnessSplit.x", "out.roughness");
    link("occlusionSplit.x", "out.occlusion");
    node("metal", "param", 1000, 100, Json::object({{"param", "metallic"}}));
    link("metal.value", "out.metallic");
    node("out", "output", 1200, 0);

    std::string doc = "Made by image.to_material from " + input;
    if (!surface.empty()) doc += " (surface " + surface + ")";
    doc += ".";
    return Json::object({{"format", "factoria.material/1"},
                         {"doc", doc},
                         {"shader", names.shader},
                         {"params", params},
                         {"textures", textures},
                         {"graph", Json::object({{"nodes", nodes}, {"links", links}})}});
}

Json seam_json(const TileSeamReport& r) {
    int mismatched = 0, worst = 0;
    for (const TileSeam& s : r.bad) mismatched += s.mismatched, worst = std::max(worst, s.worst);
    return Json::object({{"seamless", r.seamless()},
                         {"tolerance", r.tolerance},
                         {"pixelPairs", r.pixelPairs},
                         {"mismatched", mismatched},
                         {"worst", worst}});
}

double round3(float v) { return std::floor(double(v) * 1000.0 + 0.5) / 1000.0; }

Json to_material(CommandRegistry& registry, const std::string& projectDir, const Json& a) {
    check_arg_keys(kCommand, a, "",
                   {"path", "out", "surface", "tile", "size", "invertHeight", "colorSpace", "overwrite"});
    ImageMaterialOptions options;
    options.tile = tooling_detail::arg_bool(a, "tile", true);
    options.invertHeight = tooling_detail::arg_bool(a, "invertHeight", false);
    const bool overwrite = tooling_detail::arg_bool(a, "overwrite", false);
    if (auto it = a.find("size"); it != a.end() && !it->is_null()) {
        if (!it->is_number_integer() || it->get<double>() < kMinSize || it->get<double>() > kImageMaterialMaxSize)
            arg_error(kCommand, "/size",
                      std::format("`size` is the longest side of the maps, a whole number from {} to {}; got {}.",
                                  kMinSize, kImageMaterialMaxSize, describe_json_value(*it)),
                      "Leave it out to keep the picture's size.");
        options.size = it->get<int>();
    }
    const std::string colorSpace = tooling_detail::arg_string(a, "colorSpace", false);
    if (!colorSpace.empty() && colorSpace != "gamma" && colorSpace != "linear")
        arg_error(kCommand, "/colorSpace", "`colorSpace` is \"gamma\" or \"linear\", got \"" + colorSpace + "\".",
                  "Pass the SceneSettings.colorSpace of the scene that uses the material.");
    const std::string surface = tooling_detail::arg_string(a, "surface", false);
    float metallic = 0.0f;
    if (!surface.empty()) {
        auto preset = find_material_preset(surface);
        if (!preset.ok()) arg_error(kCommand, "/surface", preset.error().message, preset.error().hint);
        options.roughnessMin = (*preset)->roughnessMin;
        options.roughnessMax = (*preset)->roughnessMax;
        metallic = (*preset)->metallic;
    }
    const Input in = read_picture(projectDir, a);
    const Names names(material_out(in.rel, tooling_detail::arg_string(a, "out", false)));
    check_outputs(projectDir, names, in.rel, overwrite);

    auto made = make_material_maps(in.image, options);
    if (!made.ok())
        fail(command_cancelled() ? "cancelled" : "invalid_argument", "/path: " + made.error().message,
             made.error().hint);
    const Image sheet = material_light_sheet(*made, made->cut);
    if (command_cancelled()) fail("cancelled", std::string(kCommand) + " was cancelled.", "Nothing was written.");
    const int width = made->image(MaterialMapKind::Albedo).width, height = made->image(MaterialMapKind::Albedo).height;

    ProjectRootGuard root(projectDir);
    const Json recipeArgs = recipe_args(a, {{"path", in.rel}, {"out", names.material}});
    Json provenance = Json::object({{"origin", "generated"},
                                    {"ai", false},
                                    {"provider", kProvider},
                                    {"kind", "image"},
                                    {"source", in.rel},
                                    {"date", assets::today()},
                                    {"recipe", make_recipe(projectDir, kCommand, recipeArgs, {in.rel})}});
    const Json source = assets::entry(in.rel);
    Json inherited = Json::object();
    if (source.contains("provenance") && source["provenance"].is_object())
        for (const char* key : {"ai", "license", "author"})
            if (source["provenance"].contains(key)) inherited[key] = source["provenance"][key];
    provenance.update(inherited);

    const Before before(projectDir, names);
    try {
        for (std::size_t k = 0; k < kMaterialMapCount; ++k) {
            const std::string map = material_map_name(static_cast<MaterialMapKind>(k));
            write_picture(projectDir, names.layer[k], made->maps[k].image, provenance);
            const Json document = Json::object(
                {{"format", kImageDocFormat},
                 {"width", width},
                 {"height", height},
                 {"description", "The " + map + " map of " + names.material + "."},
                 {"layers",
                  Json::array({Json::object({{"kind", "pixels"}, {"name", map}, {"source", names.layer[k]}})})}});
            auto saved = save_image_document(projectDir, names.document[k], document, true);
            if (!saved.ok()) fail("failed", saved.error().message, saved.error().hint);
            if (!inherited.empty()) {
                auto updated = assets::update_entry(names.png[k], [&](Json& e) { e["provenance"].update(inherited); });
                if (!updated.ok())
                    fail("failed", "assets.json was not updated: " + updated.error().message, updated.error().hint);
            }
        }
        const Json material = material_json(names, in.rel, surface, metallic, made->cut, colorSpace == "linear");
        write_bytes(projectDir, names.material, material.dump(2) + "\n");
        const CommandResult generated =
            registry.call("material.graph.generate", Json::object({{"material", names.material}, {"force", true}}));
        if (!generated.ok)
            fail("failed",
                 "material.graph.generate failed: " + generated.error.value("message", std::string("no message")),
                 generated.error.value("hint", std::string()));
        write_picture(projectDir, names.sheet, sheet, provenance);

        // The albedo layer's entry records what was written, so that the next call knows its own unchanged files.
        Json files = Json::object();
        for (const std::string& rel : names.all()) {
            auto hash = sha256_file_hex(resolved(projectDir, rel));
            if (!hash.ok())
                fail("failed", "Cannot read back '" + rel + "': " + hash.error().message, hash.error().hint);
            files[rel] = hash.value();
        }
        auto updated = assets::update_entry(names.albedo_layer(), [&](Json& e) { e["provenance"]["files"] = files; });
        if (!updated.ok())
            fail("failed", "assets.json was not updated: " + updated.error().message, updated.error().hint);
    } catch (const CommandError& e) {
        const std::vector<std::string> left = before.restore();
        std::string hint = e.hint;
        if (left.empty())
            hint += " Nothing was changed.";
        else {
            hint += " These could not be put back, look at them:";
            for (const std::string& rel : left) hint += " " + rel;
        }
        throw CommandError(e.code, std::string(kCommand) + ": " + e.what(), hint, e.data);
    }

    Json maps = Json::object();
    Json seams = Json::object();
    for (std::size_t k = 0; k < kMaterialMapCount; ++k) {
        const MaterialMap& m = made->maps[k];
        const char* name = material_map_name(static_cast<MaterialMapKind>(k));
        maps[name] = Json::object({{"png", names.png[k]},
                                   {"document", names.document[k]},
                                   {"confidence", std::floor(double(m.confidence) * 100.0 + 0.5) / 100.0},
                                   {"reasons", m.reasons}});
        if (made->cut) seams[name] = seam_json(check_tile_opposites(m.image, width, height, -1, false));
    }
    Json out =
        Json::object({{"path", in.rel},
                      {"out", names.material},
                      {"width", width},
                      {"height", height},
                      {"tile", made->cut},
                      {"metallic", round3(metallic)},
                      {"roughnessRange", Json::array({round3(options.roughnessMin), round3(options.roughnessMax)})},
                      {"colorSpace", colorSpace.empty() ? std::string("gamma") : colorSpace},
                      {"maps", maps},
                      {"sheet", names.sheet}});
    if (!surface.empty()) out["surface"] = surface;
    if (made->cut) {
        out["edgeAdjusted"] = made->edgeAdjusted;
        out["seamCheck"] = seams;
    }
    if (!made->warnings.empty()) out["warnings"] = made->warnings;
    out["$image"] =
        Json::object({{"path", fs::path_to_utf8(resolved(projectDir, names.sheet))}, {"mimeType", "image/png"}});
    out["nextSteps"] = Json::array(
        {"Look at the sheet: the material under three lights. Bumps that are hollows are turned over with "
         "\"invertHeight\": true; read `confidence` and `reasons` of each map before trusting it.",
         "Give a MeshRenderer \"material\": \"" + names.material +
             "\". In a scene with colorSpace linear, make it with "
             "\"colorSpace\": \"linear\" (or set the material param linearScene to 1).",
         "Touch up a map with image.paint on its document; a later image.to_material then asks for overwrite."});
    return out;
}

}  // namespace

void register_image_material_command(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = kCommand;
    info.category = "assets";
    info.readOnly = false;
    info.summary = "Turn a picture of a surface into a tileable material: albedo, height, normal, roughness and "
                   "occlusion maps and the .material.json that uses them.";
    info.description =
        "Reads a picture of a flat surface (PNG, JPG, TGA or BMP) and writes, next to `out`, one image document and "
        "PNG "
        "per map (_albedo, _height, _normal, _roughness, _occlusion), the material with its shader and a _sheet.png of "
        "it under three lights (`$image`). Every map says its `confidence` (0..1) and why. Example: "
        "{\"path\":\"assets/photos/bricks.png\",\"surface\":\"red_brick\"}." FA_COMMAND_DETAILS
        "These are estimates from brightness, not measurements. albedo: the tilt of the light and its large soft "
        "patches "
        "are divided out; a hard shadow stays. height: darker is deeper (`invertHeight` for light joints). normal and "
        "occlusion come from that height. roughness: local contrast, kept inside the range of `surface` "
        "(material.presets; 0.5..0.9 without one), which also gives metallic. With `tile` (the default) the albedo is "
        "cut to repeat (image.make_seamless), the other maps are computed from it, and `seamCheck` says how each "
        "map joins. The material reads albedo, normal, roughness and occlusion; height is for you (parallax, "
        "terrain). In a scene with colorSpace linear pass `colorSpace`: \"linear\". The same picture and arguments "
        "give "
        "the same maps. All of it is written or nothing; a file this command did not write, or one changed since, is "
        "replaced only with `overwrite`.";
    info.inputSchema = Json::parse(R"({"type":"object","required":["path"],"properties":{
      "path":{"type":"string","description":"The picture of the surface, project-relative: PNG, JPG, TGA or BMP, at most 4096 pixels a side."},
      "out":{"type":"string","description":"The material to write, a .material.json under assets/. The maps, their documents and the sheet go next to it. Default: the name of `path` with .material.json (under assets/materials/ for a picture outside assets/)."},
      "surface":{"type":"string","description":"What the surface is, a material preset (material.presets: red_brick, granite, oak, iron...). Gives the range of the roughness map and metallic. Default: none, roughness 0.5..0.9, not a metal."},
      "tile":{"type":"boolean","default":true,"description":"The maps repeat without a seam. A picture under 8 pixels a side is left as it is."},
      "size":{"type":"integer","minimum":8,"maximum":2048,"description":"The longest side of the maps. Default: the picture's, at most 2048."},
      "invertHeight":{"type":"boolean","default":false,"description":"Take light as deep and dark as high: for light joints between darker bricks or stones."},
      "colorSpace":{"type":"string","enum":["gamma","linear"],"default":"gamma","description":"The SceneSettings.colorSpace of the scenes that use the material (its param linearScene)."},
      "overwrite":{"type":"boolean","default":false,"description":"Replace files of the set that this command did not write or that were changed since."}}})");
    imgedit::add_image_command(
        registry, info, [&registry, projectDir](const Json& args) { return to_material(registry, projectDir, args); },
        false);
}

}  // namespace fa::assets_detail
