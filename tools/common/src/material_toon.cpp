// material.toon and the material document of the stock toon material (toon_material.h).
#include <algorithm>
#include <filesystem>
#include <format>
#include <vector>

#include "assets_internal.h"
#include "fa/core/capability.h"
#include "fa/core/strings.h"
#include "fa/tooling/bundle.h"
#include "fa/tooling/shaders.h"
#include "toon_material.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

namespace stdfs = std::filesystem;

constexpr const char* kToonSnippet = "tools/common/data/toon.surface.glsl";

struct ToonParam {
    const char* name;
    const char* type;  // "float" | "color"
    double value;      // a float's default; a colour's grey
    double min, max;   // floats
    const char* doc;
};

constexpr ToonParam kToonParams[] = {
    {"shadeColor", "color", 0.7, 0, 0, "Colour of the side the light does not reach."},
    {"shadeFromBase", "float", 1.0, 0.0, 1.0,
     "How much the shaded side takes the surface's own colour: 1 = shadeColor tints it, 0 = shadeColor (times "
     "shadeTex) is the shaded colour itself."},
    {"shadingShift", "float", 0.0, -1.0, 1.0, "Moves the edge between the tones: above 0 more of the surface is lit."},
    {"shadingToony", "float", 0.9, 0.0, 1.0, "Hardness of that edge: 1 is a hard line, 0 a soft gradient."},
    {"ambientFlat", "float", 0.9, 0.0, 1.0,
     "1 = the ambient light is the same all around the model, 0 = it follows the normal (sky above, ground below)."},
    {"rimColor", "color", 0.0, 0, 0, "Colour of the rim light on the silhouette; black = none."},
    {"rimPower", "float", 5.0, 0.1, 50.0, "How narrow the rim is (higher = thinner)."},
    {"rimLift", "float", 0.0, -1.0, 1.0, "Widens the rim toward the middle of the surface."},
    {"rimLighting", "float", 1.0, 0.0, 1.0, "1 = the rim and the matcap follow the light on the surface, 0 = not lit."},
    {"matcapColor", "color", 0.0, 0, 0, "Multiplies matcapTex, which is added on top; black = none."},
};

struct ToonTexture {
    const char* name;
    const char* sampler;
    bool data;
    bool always;  // the snippet reads it, so the material declares it even without an image (white)
    const char* doc;
};

constexpr ToonTexture kToonTextures[] = {
    {"shadeTex", "linearRepeat", false, true, "Colour of the shaded side, by the model's UVs (white without one)."},
    {"matcapTex", "linear", false, true, "A lit sphere added on top, by the view-space normal; matcapColor scales it."},
    {"rimTex", "linearRepeat", false, true, "Multiplies the rim and the matcap, by the model's UVs."},
    {"outlineMask", "linearRepeat", true, false, "Grey: width of the outline per texel (green channel)."},
};

std::vector<std::string> param_names() {
    std::vector<std::string> out;
    for (const ToonParam& p : kToonParams) out.emplace_back(p.name);
    out.insert(out.end(), {kMaterialOutlineWidth, kMaterialOutlineColor, kMaterialAlphaCutoff});
    return out;
}

std::vector<std::string> texture_names() {
    std::vector<std::string> out;
    for (const ToonTexture& t : kToonTextures) out.emplace_back(t.name);
    return out;
}

Result<void> check_names(const Json& object, const char* key, const std::vector<std::string>& known) {
    if (!object.is_object())
        return make_error(std::format("/{}: expected an object, got {}.", key, describe_json_value(object)),
                          std::format("Write {{\"{}\": ...}}.", known.front()));
    for (auto it = object.begin(); it != object.end(); ++it)
        if (std::find(known.begin(), known.end(), it.key()) == known.end()) {
            const std::string close = closest_match(it.key(), known);
            return make_error(std::format("/{}/{}: the toon material has no '{}'.", key, it.key(), it.key()),
                              (close.empty() ? std::string() : "Did you mean \"" + close + "\"? ") + "It has " +
                                  join(known, ", ") + ".");
        }
    return {};
}

}  // namespace

Result<std::string> toon_shader_source() {
    auto text = bundled_read(kToonSnippet);
    if (!text) return make_error("This build of factoria lacks the toon shader.", "Install a release of factoria.");
    return std::move(*text);
}

Result<Json> toon_material_document(const ToonSpec& spec) {
    if (auto ok = check_names(spec.params, "params", param_names()); !ok.ok()) return ok.error();
    if (auto ok = check_names(spec.textures, "textures", texture_names()); !ok.ok()) return ok.error();
    const bool outlined = spec.outline == "world" || spec.outline == "screen";
    if (!outlined && spec.outline != "none")
        return make_error(std::format("/outline: '{}' is not an outline.", spec.outline),
                          "Use \"world\", \"screen\" or \"none\".");
    if (!outlined)
        for (const char* key : {kMaterialOutlineWidth, kMaterialOutlineColor, kMaterialOutlineMask}) {
            const bool texture = std::string_view(key) == kMaterialOutlineMask;
            if ((texture ? spec.textures : spec.params).contains(key))
                return make_error(
                    std::format("/{}/{}: there is no outline for it.", texture ? "textures" : "params", key),
                    "Set `outline` to \"world\" or \"screen\", or remove it.");
        }

    Json params = Json::object();
    for (const ToonParam& p : kToonParams) {
        Json entry = Json::object({{"type", p.type}});
        const bool colour = std::string_view(p.type) == "color";
        Json value = colour ? Json::array({p.value, p.value, p.value, 1.0}) : Json(p.value);
        // The stock shade leans a little to blue, as a shadow under a sky does.
        if (std::string_view(p.name) == "shadeColor") value = Json::array({0.72, 0.66, 0.76, 1.0});
        if (auto given = spec.params.find(p.name); given != spec.params.end()) value = *given;
        entry["default"] = std::move(value);
        if (!colour) {
            entry["min"] = p.min;
            entry["max"] = p.max;
        }
        entry["doc"] = p.doc;
        params[p.name] = std::move(entry);
    }
    if (auto width = spec.params.find(kMaterialOutlineWidth); width != spec.params.end()) {
        const bool screen = spec.outline == "screen";
        params[kMaterialOutlineWidth] =
            Json::object({{"type", "float"},
                          {"default", *width},
                          {"min", 0.0},
                          {"max", screen ? 0.05 : 0.2},
                          {"doc", screen ? "Width of the outline as a fraction of the picture's height."
                                         : "Width of the outline in metres."}});
    }
    if (auto color = spec.params.find(kMaterialOutlineColor); color != spec.params.end())
        params[kMaterialOutlineColor] =
            Json::object({{"type", "color"}, {"default", *color}, {"doc", "Colour of the outline (unlit)."}});
    if (auto cutoff = spec.params.find(kMaterialAlphaCutoff); cutoff != spec.params.end()) {
        if (spec.alphaMode != "clip")
            return make_error("/params/alphaCutoff: it is only read with alphaMode \"clip\".",
                              "Set `alphaMode` to \"clip\", or remove it.");
        params[kMaterialAlphaCutoff] = Json::object({{"type", "float"},
                                                     {"default", *cutoff},
                                                     {"min", 0.0},
                                                     {"max", 1.0},
                                                     {"doc", "Alpha below this is not drawn."}});
    }

    Json textures = Json::object();
    for (const ToonTexture& t : kToonTextures) {
        const auto given = spec.textures.find(t.name);
        if (!t.always && given == spec.textures.end()) continue;
        Json entry = Json::object({{"sampler", t.sampler}, {"doc", t.doc}});
        if (t.data) entry["data"] = true;
        if (given != spec.textures.end()) entry["default"] = *given;
        textures[t.name] = std::move(entry);
    }

    Json doc = Json::object({{"format", kMaterialFormat},
                             {"doc", spec.doc.empty() ? std::string("Toon: two tones, rim and matcap.") : spec.doc},
                             {"shader", spec.shader},
                             {"lighting", "custom"}});
    if (spec.alphaMode != "opaque") doc["alphaMode"] = spec.alphaMode;
    if (spec.doubleSided) doc["doubleSided"] = true;
    if (outlined) doc["outline"] = spec.outline;
    doc["params"] = std::move(params);
    doc["textures"] = std::move(textures);
    return doc;
}

namespace {

Json toon_command(const std::string& projectDir, const Json& args) {
    using tooling_detail::arg_bool;
    using tooling_detail::arg_string;
    const std::string path = arg_string(args, "path", true);
    if (!ends_with(path, ".material.json"))
        fail("invalid_argument", "/path: '" + path + "' does not end in .material.json.",
             "For example \"materials/hero.material.json\".");
    ToonSpec spec;
    spec.shader = arg_string(args, "shader", false, kToonShaderPath);
    if (!ends_with(spec.shader, ".glsl"))
        fail("invalid_argument", "/shader: '" + spec.shader + "' does not end in .glsl.",
             "For example \"shaders/hero_toon.surface.glsl\".");
    spec.doc = arg_string(args, "doc", false);
    spec.outline = arg_string(args, "outline", false, "none");
    spec.alphaMode = arg_string(args, "alphaMode", false, "opaque");
    spec.doubleSided = arg_bool(args, "doubleSided", false);
    if (auto p = args.find("params"); p != args.end() && !p->is_null()) spec.params = *p;
    if (auto t = args.find("textures"); t != args.end() && !t->is_null()) spec.textures = *t;
    const bool overwrite = arg_bool(args, "overwrite", false);

    auto source = toon_shader_source();
    if (!source.ok()) fail("failed", source.error().message, source.error().hint);
    auto document = toon_material_document(spec);
    if (!document.ok()) fail("invalid_argument", document.error().message, document.error().hint);

    // Both destinations are checked before either file is written.
    const stdfs::path materialFile = project_write_file(projectDir, path);
    const stdfs::path shaderFile = project_write_file(projectDir, spec.shader);
    std::error_code ec;
    if (!overwrite && stdfs::exists(materialFile, ec))
        fail("exists", "'" + path + "' already exists.",
             "Pass overwrite: true to replace it, or choose another `path`.");

    // A shader already there is the project's (it may be edited): it is kept.
    Json written = Json::array();
    Json warnings = Json::array();
    const bool haveShader = stdfs::exists(shaderFile, ec);
    std::string err;
    if (!haveShader) {
        if (!tooling_detail::write_file(shaderFile, *source, &err)) fail("failed", err);
        written.push_back(spec.shader);
    } else if (auto old = tooling_detail::read_file(shaderFile); old && replace_all(*old, "\r\n", "\n") != *source) {
        warnings.push_back("'" + spec.shader +
                           "' differs from the engine's toon shader (edited, or from another version) and was kept. "
                           "Delete it and run this again for the stock one.");
    }
    // The values and the texture paths are what the material reader accepts, or nothing is left behind.
    const MaterialParse parsed = parse_material(*document, projectDir, path);
    if (!parsed.ok()) {
        if (!haveShader) stdfs::remove(shaderFile, ec);
        fail("invalid_argument", parsed.errors.front().pointer + ": " + parsed.errors.front().message,
             parsed.errors.front().hint);
    }
    if (!tooling_detail::write_file(materialFile, dump_json(*document, JsonFormat{}) + "\n", &err)) fail("failed", err);
    written.push_back(path);

    Json result = Json::object({{"path", path}, {"shader", spec.shader}, {"written", written}});
    if (!warnings.empty()) result["warnings"] = warnings;
    result["nextSteps"] = Json::array({"Give it to an entity: MeshRenderer.material = \"" + path +
                                       "\", or one per part of the model in MeshRenderer.materials."});
    return result;
}

}  // namespace

void register_toon_material_command(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "material.toon";
    info.category = "material";
    info.summary = "Write a toon material (two tones, rim, matcap, outline) with FactorIA's stock toon shader.";
    info.description =
        "Writes `path` (.material.json) and, unless it is there, the snippet `shader`. The surface colour, normal map "
        "and "
        "emission come from the model and the MeshRenderer as with any material. Returns {path, shader, written, "
        "warnings?, nextSteps}. Example: {\"path\": \"materials/hero.material.json\", \"outline\": \"screen\", "
        "\"params\": {\"shadingToony\": 0.95}}" FA_COMMAND_DETAILS
        "`params`: shadeColor, shadeFromBase, shadingShift, shadingToony, ambientFlat, rimColor, rimPower, rimLift, "
        "rimLighting, matcapColor, alphaCutoff (alphaMode clip), outlineWidth and outlineColor (with an outline). "
        "`textures`: shadeTex, matcapTex, rimTex, outlineMask. docs/SHADERS.md, \"Toon\".";
    info.inputSchema = Json::parse(R"({"type":"object","required":["path"],"properties":{
      "path":{"type":"string","description":"Project-relative .material.json to write."},
      "outline":{"type":"string","enum":["none","world","screen"],"default":"none","description":"Outline: width in metres (world) or as a fraction of the picture's height (screen)."},
      "params":{"type":"object","description":"Values of the toon params, stored as the material's defaults."},
      "textures":{"type":"object","description":"Project-relative images for shadeTex, matcapTex, rimTex or outlineMask."},
      "alphaMode":{"type":"string","enum":["opaque","clip","blend"],"default":"opaque","description":"How the base color's alpha is used."},
      "doubleSided":{"type":"boolean","default":false,"description":"Draw back faces too."},
      "doc":{"type":"string","description":"What the material is for."},
      "shader":{"type":"string","default":"shaders/stock_toon.surface.glsl","description":"Where the snippet is (or is written)."},
      "overwrite":{"type":"boolean","default":false,"description":"Replace the material file if it exists."}}})");
    mark_paths(info.inputSchema, "write", {"path", "shader"});
    registry.add(info, [projectDir](const Json& args) {
        return toon_command(projectDir, args.is_null() ? Json::object() : args);
    });
    using namespace capability_sets;
    declare_command_capabilities(registry, {{"material.toon", writes_project()}});
}

}  // namespace fa::assets_detail
