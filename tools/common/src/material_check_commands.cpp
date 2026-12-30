// material.presets and material.check (fa/tooling/material_presets.h). The check compares the values a surface is drawn with
// against what real surfaces measure. It only ever warns: a stylised look is a choice.
#include <algorithm>
#include <cmath>
#include <filesystem>
#include <map>
#include <set>

#include "assets_internal.h"
#include "fa/core/capability.h"
#include "fa/core/strings.h"
#include "fa/scene/mesh_displacement.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"
#include "fa/tooling/material_presets.h"
#include "fa/tooling/shaders.h"
#include "util.h"

namespace fa {

namespace {

namespace stdfs = std::filesystem;

constexpr double kDarkAlbedo = 0.015;           // linear luminance under charcoal
constexpr double kBrightAlbedo = 0.92;          // linear luminance over fresh snow
constexpr double kDarkMetal = 0.15;             // linear luminance no metal reflects
constexpr double kMetalLow = 0.05;              // metalness at or under it: a non-metal
constexpr double kMetalHigh = 0.95;             // at or over it: a metal
constexpr double kIorMin = 1.3, kIorMax = 2.5;  // ice is 1.31, diamond 2.42
constexpr std::size_t kMaxWarnings = 200;
constexpr std::size_t kMaxEntityIds = 5;  // entities named in a scene warning
constexpr std::size_t kMaxGltfJson = 16u << 20;

const std::vector<std::string> kCodes = {"too_dark",          "too_bright",           "metal_too_dark",
                                         "partial_metalness", "value_out_of_range",   "ior_out_of_range",
                                         "ior_on_metal",      "coloured_reflectance", "displacement_ignored"};

double round3(double v) { return std::floor(v * 1000.0 + 0.5) / 1000.0; }
Json rgb_json(Vec3 c) { return Json::array({round3(c.x), round3(c.y), round3(c.z)}); }
double luminance(Vec3 linear) { return 0.2126 * linear.x + 0.7152 * linear.y + 0.0722 * linear.z; }
Vec3 to_linear(Vec3 c) { return {preset_srgb_to_linear(c.x), preset_srgb_to_linear(c.y), preset_srgb_to_linear(c.z)}; }

// What one surface is drawn with, and where each value was written.
struct Surface {
    Json where = Json::object();  // {"material": path} or {"entity": id}; "name" for one material of a model file
    std::optional<Vec3> color;    // only when the color alone is the base color (no texture)
    bool colorLinear = false;     // glTF factors are linear; scene and material colors are sRGB
    std::optional<double> metallic, roughness, ior;
    std::optional<Vec3> specularColor;  // linear or as written; only the difference between its channels matters
    bool metalMap = false;              // a texture drives the metalness
    bool seeThrough = false, emissive = false;
    bool textured = false;              // a texture multiplies the color, so the color alone says nothing
    std::set<std::string> startValues;  // fields that are only what a custom material's surface() starts from
    std::string colorField = "color", metallicField = "metallic", roughnessField = "roughness", iorField = "ior",
                specularField = "specularColor";
};

struct Report {
    std::set<std::string> ignore;
    bool group = false;  // a whole scene: entities with the same finding share one warning
    Json warnings = Json::array();
    std::map<std::string, std::size_t> listed;  // finding -> its place in `warnings`
    std::set<std::string> dropped, ignored;     // distinct findings left out

    void add(const Surface& s, const char* code, const std::string& field, Json value, Json range, std::string why,
             const std::string& preset, std::optional<double> luminanceLinear = std::nullopt) {
        if (s.startValues.count(field)) why += " The material's surface() starts from this value and may override it.";
        Json w = s.where;
        std::string entityId;
        if (group && w.contains("entity")) {
            entityId = w["entity"].get<std::string>();
            w.erase("entity");
        }
        w["code"] = code;
        w["field"] = field;
        w["value"] = std::move(value);
        if (luminanceLinear) w["luminanceLinear"] = std::floor(*luminanceLinear * 10000.0 + 0.5) / 10000.0;
        if (!range.is_null()) w["range"] = std::move(range);
        w["why"] = std::move(why);
        if (!preset.empty()) w["preset"] = preset;
        const std::string key = w.dump(-1, ' ', false, Json::error_handler_t::replace);
        if (ignore.count(code)) {
            ignored.insert(key);
            return;
        }
        if (auto it = listed.find(key); it != listed.end()) {
            if (entityId.empty()) return;
            Json& g = warnings[it->second];
            g["entities"] = g["entities"].get<std::size_t>() + 1;
            if (g["entityIds"].size() < kMaxEntityIds) g["entityIds"].push_back(entityId);
            return;
        }
        if (warnings.size() >= kMaxWarnings) {
            dropped.insert(key);
            return;
        }
        if (!entityId.empty()) {
            w["entities"] = 1;
            w["entityIds"] = Json::array({entityId});
        }
        listed.emplace(key, warnings.size());
        warnings.push_back(std::move(w));
    }
};

// The preset whose middle colour is closest (linear), among those of one metalness (or all). Ties go to the first of the table.
std::string nearest_by_color(const std::optional<Vec3>& linear, std::optional<float> metallic) {
    std::string best = metallic && *metallic > 0.5f ? "iron" : "concrete";
    if (!linear) return best;
    double bestDistance = 1e30;
    for (const MaterialPreset& p : material_presets()) {
        if (metallic && p.metallic != *metallic) continue;
        if (p.transmission > 0.0f) continue;
        const Vec3 c = to_linear(preset_base_color(p));
        const double dx = double(c.x) - linear->x, dy = double(c.y) - linear->y, dz = double(c.z) - linear->z;
        const double d = dx * dx + dy * dy + dz * dz;
        if (d < bestDistance) {
            bestDistance = d;
            best = p.name;
        }
    }
    return best;
}

std::string nearest_by_ior(double ior) {
    std::string best;
    double bestDistance = 1e30;
    for (const MaterialPreset& p : material_presets()) {
        if (!p.ior) continue;
        const double d = std::fabs(double(*p.ior) - ior);
        if (d < bestDistance) {
            bestDistance = d;
            best = p.name;
        }
    }
    return best;
}

// `colorOnly`: the color is judged alone, its other values being another warning's business.
void check_surface(const Surface& s, Report& out, bool colorOnly = false) {
    std::optional<Vec3> linear;
    if (s.color) linear = s.colorLinear ? *s.color : to_linear(*s.color);
    const bool metal = s.metallic && *s.metallic >= kMetalHigh;
    const bool nonMetal = !s.metalMap && (!s.metallic || *s.metallic <= kMetalLow);
    auto unit = [&](const std::optional<double>& v, const std::string& field) {
        if (v && (*v < 0.0 || *v > 1.0))
            out.add(s, "value_out_of_range", field, round3(*v), Json::object({{"min", 0}, {"max", 1}}),
                    "It is a share: below 0 or above 1 no surface exists and the shading gains or loses light.",
                    nearest_by_color(linear, std::nullopt));
    };
    if (!colorOnly) {
        unit(s.metallic, s.metallicField);
        unit(s.roughness, s.roughnessField);
    }

    if (!colorOnly && !s.metalMap && s.metallic && *s.metallic > kMetalLow && *s.metallic < kMetalHigh)
        out.add(
            s, "partial_metalness", s.metallicField, round3(*s.metallic),
            Json::object({{"allowed", Json::array({0, 1})}}),
            "A surface is a metal or it is not: a value between over a whole surface looks like neither (rust, paint "
            "and dirt on metal are non-metal texels of a metallic map).",
            nearest_by_color(linear, *s.metallic >= 0.5 ? 1.0f : 0.0f));

    if (linear && !s.seeThrough && !s.metalMap) {
        const double lum = luminance(*linear);
        const bool white = s.color->x >= 1.0f && s.color->y >= 1.0f && s.color->z >= 1.0f;  // the untouched default
        auto range = [](double min, double max) {
            return Json::object({{"minLuminanceLinear", min}, {"maxLuminanceLinear", max}});
        };
        if (metal && lum < kDarkMetal) {
            out.add(
                s, "metal_too_dark", s.colorField, rgb_json(*s.color), range(kDarkMetal, 1.0),
                "A metal's base color is its reflectance and no metal reflects this little: for black paint, rubber "
                "or a dark oxide set metallic 0.",
                nearest_by_color(linear, 1.0f), lum);
        } else if (nonMetal && lum < kDarkAlbedo && !s.emissive) {
            out.add(s, "too_dark", s.colorField, rgb_json(*s.color), range(kDarkAlbedo, kBrightAlbedo),
                    "Darker than charcoal: real surfaces reflect at least 1.5% of the light, so it reads as a hole.",
                    nearest_by_color(linear, 0.0f), lum);
        } else if (nonMetal && lum > kBrightAlbedo && !white) {
            out.add(s, "too_bright", s.colorField, rgb_json(*s.color), range(kDarkAlbedo, kBrightAlbedo),
                    "Brighter than fresh snow: it clips under a strong light and lifts the bounce light.",
                    nearest_by_color(linear, 0.0f), lum);
        }
    }

    if (colorOnly) return;
    if (s.ior && std::fabs(*s.ior - 1.5) > 1e-4) {
        if (metal)
            out.add(s, "ior_on_metal", s.iorField, round3(*s.ior), Json::object({{"value", 1.5}}),
                    "ior describes non-metals only: on a metal it changes nothing you should rely on.",
                    nearest_by_color(linear, 1.0f));
        else if (*s.ior < kIorMin || *s.ior > kIorMax)
            out.add(s, "ior_out_of_range", s.iorField, round3(*s.ior),
                    Json::object({{"min", kIorMin}, {"max", kIorMax}}),
                    "Solids and liquids lie between ice (1.31) and diamond (2.42).", nearest_by_ior(*s.ior));
    }

    if (s.specularColor && nonMetal) {
        const Vec3 c = *s.specularColor;
        if (std::max({c.x, c.y, c.z}) - std::min({c.x, c.y, c.z}) > 0.1f)
            out.add(
                s, "coloured_reflectance", s.specularField, rgb_json(c), Json::object({{"channels", "equal"}}),
                "A non-metal reflects every color alike at normal incidence; a tinted highlight is the look of a metal "
                "(metallic 1).",
                nearest_by_color(linear, 0.0f));
    }
}

// ---- reading the values ------------------------------------------------------------------------------------------------

std::optional<double> number_of(const Json& j) {
    if (!j.is_number()) return std::nullopt;
    const double v = j.get<double>();
    if (!std::isfinite(v)) return std::nullopt;
    return std::clamp(v, -1.0e6, 1.0e6);
}

std::optional<Vec3> rgb_of(const Json& j) {
    if (!j.is_array() || j.size() < 3) return std::nullopt;
    const auto r = number_of(j[0]), g = number_of(j[1]), b = number_of(j[2]);
    if (!r || !g || !b) return std::nullopt;
    return Vec3{float(*r), float(*g), float(*b)};
}

std::optional<double> member_number(const Json& obj, const char* key) {
    auto it = obj.find(key);
    return it == obj.end() ? std::nullopt : number_of(*it);
}
std::optional<Vec3> member_rgb(const Json& obj, const char* key) {
    auto it = obj.find(key);
    return it == obj.end() ? std::nullopt : rgb_of(*it);
}
std::string member_string(const Json& obj, const char* key) {
    auto it = obj.find(key);
    return it != obj.end() && it->is_string() ? it->get<std::string>() : std::string();
}

std::string lower_ascii(std::string s) {
    for (char& c : s)
        if (c >= 'A' && c <= 'Z') c = char(c - 'A' + 'a');
    return s;
}

bool is_model_file(const std::string& path) {
    const std::string p = lower_ascii(path);
    return p.ends_with(".glb") || p.ends_with(".gltf") || p.ends_with(".model.json");
}

struct Skipped {
    Json list = Json::array();
    void add(const Json& where, const std::string& why) {
        if (list.size() >= kMaxWarnings) return;
        Json s = where;
        s["why"] = why;
        list.push_back(std::move(s));
    }
};

// One material of a model file: `name` is what MeshRenderer.materialColors is keyed by ("" = none).
struct ModelSurface {
    std::string name;
    Surface s;
};
struct ModelFile {
    std::vector<ModelSurface> materials;
    std::string error;  // why the file could not be read
};

Surface model_surface(const std::string& file, const std::string& label) {
    Surface s;
    s.where = Json::object({{"material", file}, {"name", label}});
    s.colorLinear = true;
    return s;
}

ModelFile read_model_doc(const std::string& projectDir, const std::string& rel) {
    ModelFile out;
    tooling_detail::ProjectRootScope root{fs::path_from_utf8(projectDir)};
    auto doc = load_model_doc(rel);
    if (!doc.ok()) {
        out.error = doc.error().to_string();
        return out;
    }
    for (const auto& [name, m] : doc->materials) {
        Surface s = model_surface(rel, name);
        const std::string base = "/materials/" + tooling_detail::escape_token(name) + "/";
        s.colorField = base + "color";
        s.metallicField = base + "metallic";
        s.roughnessField = base + "roughness";
        s.iorField = base + "ior";
        s.specularField = base + "specularColor";
        s.textured = !m.texture.empty();
        if (!s.textured) s.color = Vec3{m.color.r, m.color.g, m.color.b};
        if (m.metallic) s.metallic = double(*m.metallic);
        if (m.roughness) s.roughness = double(*m.roughness);
        s.metalMap = !m.metalRoughTexture.empty();
        s.ior = double(m.layers.ior);
        s.specularColor = Vec3{m.layers.specularColor[0], m.layers.specularColor[1], m.layers.specularColor[2]};
        s.seeThrough = m.blend || m.layers.transmission > 0.0f;
        s.emissive = m.emissive.r > 0.0f || m.emissive.g > 0.0f || m.emissive.b > 0.0f;
        out.materials.push_back({name, std::move(s)});
    }
    return out;
}

// The JSON of a .gltf or of a .glb's first chunk, without reading the geometry.
std::optional<Json> gltf_json(const std::string& projectDir, const std::string& rel, std::string& why) {
    const stdfs::path path = fs::path_from_utf8(projectDir) / fs::path_from_utf8(rel);
    std::string text;
    if (lower_ascii(rel).ends_with(".glb")) {
        const auto head = tooling_detail::read_prefix(path, 20);
        if (!head || head->size() < 20 || head->compare(0, 4, "glTF") != 0 || head->compare(16, 4, "JSON") != 0) {
            why = "not a binary glTF file";
            return std::nullopt;
        }
        std::size_t length = 0;
        for (int i = 3; i >= 0; --i) length = length * 256 + std::size_t(static_cast<unsigned char>((*head)[12 + i]));
        if (length > kMaxGltfJson) {
            why = "its JSON chunk is over 16 MB";
            return std::nullopt;
        }
        const auto all = tooling_detail::read_prefix(path, 20 + length);
        if (!all || all->size() < 20 + length) {
            why = "the file is cut short";
            return std::nullopt;
        }
        text = all->substr(20, length);
    } else {
        const auto all = tooling_detail::read_prefix(path, kMaxGltfJson + 1);
        if (!all || all->size() > kMaxGltfJson) {
            why = "cannot read it, or it is over 16 MB";
            return std::nullopt;
        }
        text = *all;
    }
    Json j = Json::parse(text, nullptr, false);
    if (!j.is_object()) {
        why = "its JSON does not parse";
        return std::nullopt;
    }
    return j;
}

ModelFile read_gltf(const std::string& projectDir, const std::string& rel) {
    ModelFile out;
    const auto doc = gltf_json(projectDir, rel, out.error);
    if (!doc) return out;
    auto list = doc->find("materials");
    if (list == doc->end() || !list->is_array()) return out;
    for (std::size_t i = 0; i < list->size(); ++i) {
        const Json& m = (*list)[i];
        if (!m.is_object()) continue;
        const std::string name = member_string(m, "name");
        const Json empty = Json::object();
        auto object = [&](const Json& in, const char* key) -> const Json& {
            auto it = in.find(key);
            return it != in.end() && it->is_object() ? *it : empty;
        };
        const Json& ext = object(m, "extensions");
        if (ext.contains("KHR_materials_unlit") || !m.contains("pbrMetallicRoughness")) continue;
        const Json& pbr = object(m, "pbrMetallicRoughness");
        Surface s = model_surface(rel, name.empty() ? "material " + std::to_string(i) : name);
        const std::string base = "/materials/" + std::to_string(i) + "/";
        s.colorField = base + "pbrMetallicRoughness/baseColorFactor";
        s.metallicField = base + "pbrMetallicRoughness/metallicFactor";
        s.roughnessField = base + "pbrMetallicRoughness/roughnessFactor";
        s.iorField = base + "extensions/KHR_materials_ior/ior";
        s.specularField = base + "extensions/KHR_materials_specular/specularColorFactor";
        s.textured = pbr.contains("baseColorTexture");
        if (!s.textured) s.color = member_rgb(pbr, "baseColorFactor").value_or(Vec3{1, 1, 1});
        s.metallic = member_number(pbr, "metallicFactor").value_or(1.0);
        s.roughness = member_number(pbr, "roughnessFactor").value_or(1.0);
        s.metalMap = pbr.contains("metallicRoughnessTexture");
        s.ior = member_number(object(ext, "KHR_materials_ior"), "ior");
        s.specularColor = member_rgb(object(ext, "KHR_materials_specular"), "specularColorFactor");
        s.seeThrough = ext.contains("KHR_materials_transmission") || member_string(m, "alphaMode") == "BLEND";
        const auto glow = member_rgb(m, "emissiveFactor");
        s.emissive = glow && (glow->x > 0 || glow->y > 0 || glow->z > 0);
        out.materials.push_back({name, std::move(s)});
    }
    return out;
}

// What the users of a model file leave of its own colors. A color is judged while some user draws it as the file has it.
struct FileUse {
    bool used = false;
    bool allHidden = false;
    std::set<std::string> hidden;  // names every user replaces (MeshRenderer.materialColors)
    bool notEmissive = false;      // some user draws it with no MeshRenderer.emissive of its own
    bool plain = false;            // some user draws it with no custom material over it

    // `mine` nullopt: this user shows none of them opaque.
    void add(const std::optional<std::set<std::string>>& mine, bool emissive, bool customMaterial) {
        notEmissive = notEmissive || !emissive;
        plain = plain || !customMaterial;
        if (!used) {
            used = true;
            allHidden = !mine;
            if (mine) hidden = *mine;
        } else if (mine) {
            if (allHidden) {
                allHidden = false;
                hidden = *mine;
            } else {
                std::erase_if(hidden, [&](const std::string& n) { return !mine->count(n); });
            }
        }
    }
};

// The files one call has read: each once, however many entities use it.
struct Reader {
    std::string projectDir;
    std::map<std::string, ModelFile> models;
    std::map<std::string, MaterialParse> materials;
    std::map<std::string, FileUse> uses;

    const ModelFile& model(const std::string& rel) {
        auto it = models.find(rel);
        if (it == models.end())
            it = models
                     .emplace(rel, lower_ascii(rel).ends_with(".model.json") ? read_model_doc(projectDir, rel)
                                                                             : read_gltf(projectDir, rel))
                     .first;
        return it->second;
    }
    const MaterialParse& material(const std::string& rel) {
        auto it = materials.find(rel);
        if (it == materials.end()) it = materials.emplace(rel, read_material(projectDir, rel)).first;
        return it->second;
    }
};

// The files' own materials, after every user has said what it replaces.
void check_model_files(Reader& reader, Report& out, Skipped& skipped) {
    for (const auto& [rel, use] : reader.uses) {
        const ModelFile& file = reader.model(rel);
        if (!file.error.empty()) skipped.add(Json::object({{"material", rel}}), file.error);
        for (const ModelSurface& m : file.materials) {
            Surface s = m.s;
            if (use.allHidden || use.hidden.count(m.name)) s.color.reset();
            if (!use.notEmissive) s.emissive = true;
            if (!use.plain) s.startValues = {s.colorField, s.metallicField, s.roughnessField, s.iorField};
            check_surface(s, out);
        }
    }
}

// The params of a custom material named like the standard values, with the entity's overrides over the defaults.
// False when the material is not one to judge (and says why in `skipped`).
bool read_params(const MaterialParse& parsed, const std::string& path, const Json& overrides, Surface& s,
                 Skipped& skipped) {
    if (!parsed.ok()) {
        skipped.add(s.where, path + " does not load: " + parsed.errors.front().to_string());
        return false;
    }
    const MaterialDef& m = parsed.material;
    if (m.lighting != "pbr" || m.full || m.kind != "mesh") {
        skipped.add(s.where,
                    path + " is not lit as a physical surface (kind " + m.kind + ", lighting " + m.lighting + ")");
        return false;
    }
    s.seeThrough = s.seeThrough || m.alphaMode == "blend";
    s.textured = s.textured || !m.textures.empty();  // a texture may be what the color multiplies
    const std::string prefix = s.where.contains("entity") ? "MeshRenderer.materialParams." : "/params/";
    const std::string suffix = s.where.contains("entity") ? "" : "/default";
    for (const MaterialParam& p : m.params) {
        const std::string name = lower_ascii(p.name);
        const bool over = overrides.is_object() && overrides.contains(p.name);
        const Json& value = over ? overrides[p.name] : p.defaultValue;
        const std::string field = prefix + p.name + suffix;
        if (p.components() == 1) {
            if (name == "metallic" || name == "metalness") {
                s.metallic = number_of(value);
                s.metallicField = field;
            } else if (name == "roughness") {
                s.roughness = number_of(value);
                s.roughnessField = field;
            } else if (name == "ior") {
                s.ior = number_of(value);
                s.iorField = field;
            }
        } else if (p.components() >= 3 &&
                   (name == "color" || name == "basecolor" || name == "base_color" || name == "albedo")) {
            s.color = rgb_of(value);
            s.colorField = field;
        }
    }
    return true;
}

// MeshRenderer.color (times tint), as the engine multiplies it into the base color.
std::optional<Vec3> renderer_color(const Json& mr) {
    const auto color = member_rgb(mr, "color");
    const auto tint = member_rgb(mr, "tint");
    if (color && tint) return Vec3{color->x * tint->x, color->y * tint->y, color->z * tint->z};
    return color;
}

// The colors MeshRenderer.materialColors puts in place of the file's: what is drawn, so what is judged.
void check_replaced_colors(const std::string& id, const Json& mr, const ModelFile& file, const Surface& entity,
                           Report& out) {
    auto colors = mr.find("materialColors");
    if (colors == mr.end() || !colors->is_object()) return;
    if (!member_string(mr, "texture").empty()) return;
    const Vec3 factor = renderer_color(mr).value_or(Vec3{1, 1, 1});
    for (const ModelSurface& m : file.materials) {
        if (m.name.empty() || m.s.textured || !colors->contains(m.name)) continue;
        const auto color = rgb_of((*colors)[m.name]);
        if (!color) continue;
        Surface s = m.s;
        s.where = Json::object({{"entity", id}, {"name", m.name}});
        s.color = Vec3{color->x * factor.x, color->y * factor.y, color->z * factor.z};
        s.colorLinear = false;  // picked by eye, like every color of a scene
        s.colorField = "MeshRenderer.materialColors." + m.name;
        if (!s.metallic) s.metallic = member_number(mr, "metallic");
        s.seeThrough = s.seeThrough || entity.seeThrough;
        s.emissive = s.emissive || entity.emissive;
        if (!member_string(mr, "material").empty()) s.startValues.insert(s.colorField);
        check_surface(s, out, true);
    }
}

// A MeshRenderer as its JSON. Model files are noted in `reader.uses` and checked at the end.
// A displacement map that will not build any geometry: a material with vertex(), or a mesh that stands for no surface.
void check_displacement(const Reader& reader, const Json& mr, const Surface& s, Report& out) {
    const std::string map = member_string(mr, "displacementMap");
    if (map.empty()) return;
    tooling_detail::ProjectRootScope root{fs::path_from_utf8(reader.projectDir)};
    const std::string material = member_string(mr, "material");
    std::string why;
    if (!material.empty() && displacement::material_moves_vertices(fs::normalize(material))) {
        why = "The material has vertex(), which moves the vertices itself, so the map is not applied. Put the relief "
              "in vertex(), or use a material without one.";
    } else {
        std::string mesh = member_string(mr, "mesh");
        if (mesh.empty()) mesh = "cube";
        const ImportLimits limits = assets_detail::project_import_limits_or_default(reader.projectDir);
        const auto fit = displacement::can_displace(mesh, limits);
        if (!fit)
            why = fit.error().message + ". " + fit.error().hint;
        else if (const auto source = displacement::read_source(mesh, limits))
            why = displacement::source_warning(*source);
    }
    if (!why.empty())
        out.add(s, "displacement_ignored", "MeshRenderer.displacementMap", map, Json(), std::move(why), "");
}

void check_mesh_renderer(Reader& reader, const std::string& id, const Json& mr, Report& out, Skipped& skipped) {
    Surface s;
    s.where = Json::object({{"entity", id}});
    check_displacement(reader, mr, s, out);
    if (auto it = mr.find("unlit"); it != mr.end() && it->is_boolean() && it->get<bool>()) {
        skipped.add(s.where, "MeshRenderer.unlit: it is not lit, so physical values do not apply");
        return;
    }
    const auto glow = member_rgb(mr, "emissive");
    s.emissive = glow && (glow->x > 0 || glow->y > 0 || glow->z > 0);
    s.seeThrough = member_number(mr, "transmission").value_or(0.0) > 0.0;
    s.textured = !member_string(mr, "texture").empty();
    s.iorField = "MeshRenderer.ior";

    std::string modelFile;
    if (const std::string mesh = member_string(mr, "mesh"); is_model_file(mesh)) {
        if (auto rel = fs::normalize_checked(mesh); rel.ok())
            modelFile = *rel;
        else
            skipped.add(s.where, rel.error().message);
    }

    const std::string material = member_string(mr, "material");
    if (!material.empty()) {
        auto rel = fs::normalize_checked(material);
        if (!rel.ok()) {
            skipped.add(s.where, rel.error().message);
            return;
        }
        const Json overrides = mr.value("materialParams", Json::object());
        if (!read_params(reader.material(*rel), *rel, overrides, s, skipped)) return;
        if (modelFile.empty()) {
            // What no param is named after still reaches surface() from the MeshRenderer.
            auto start = [&](std::optional<double>& value, std::string& field, const char* key) {
                if (field.starts_with("MeshRenderer.materialParams.")) return;
                value = member_number(mr, key);
                field = std::string("MeshRenderer.") + key;
                s.startValues.insert(field);
            };
            start(s.metallic, s.metallicField, "metallic");
            start(s.roughness, s.roughnessField, "roughness");
            start(s.ior, s.iorField, "ior");
            if (!s.colorField.starts_with("MeshRenderer.materialParams.")) {
                s.color = renderer_color(mr);
                s.colorField = "MeshRenderer.color";
                s.startValues.insert(s.colorField);
            }
        }
    } else {
        // The alpha only blends where no material says how it is drawn.
        if (auto it = mr.find("color"); it != mr.end() && it->is_array() && it->size() > 3)
            s.seeThrough = s.seeThrough || number_of((*it)[3]).value_or(1.0) < 0.999;
        s.ior = member_number(mr, "ior");
        if (modelFile.empty()) {
            s.colorField = "MeshRenderer.color";
            s.metallicField = "MeshRenderer.metallic";
            s.roughnessField = "MeshRenderer.roughness";
            s.specularField = "MeshRenderer.specularColor";
            s.color = renderer_color(mr);
            s.metallic = member_number(mr, "metallic");
            s.roughness = member_number(mr, "roughness");
            s.specularColor = member_rgb(mr, "specularColor");
        }
    }
    if (s.textured) s.color.reset();
    check_surface(s, out);

    if (modelFile.empty()) return;
    // The file's own materials are what is drawn; MeshRenderer.color only tints them.
    std::optional<std::set<std::string>> hidden;
    if (!s.seeThrough) {
        hidden.emplace();
        if (auto it = mr.find("materialColors"); it != mr.end() && it->is_object())
            for (const auto& [name, value] : it->items())
                if (rgb_of(value)) hidden->insert(name);
    }
    reader.uses[modelFile].add(hidden, s.emissive, !material.empty());
    check_replaced_colors(id, mr, reader.model(modelFile), s, out);
}

// ---- material.presets --------------------------------------------------------------------------------------------------

bool matches(const std::string& haystack, const std::vector<std::string>& words) {
    for (const std::string& w : words)
        if (haystack.find(w) == std::string::npos) return false;
    return true;
}

Json presets_command(const Json& args) {
    const std::string kind = lower_ascii(tooling_detail::arg_string(args, "kind", false));
    std::vector<std::string> kinds = {"material", "light"};
    for (const MaterialPreset& p : material_presets())
        if (std::find(kinds.begin(), kinds.end(), p.kind) == kinds.end()) kinds.push_back(p.kind);
    for (const LightPreset& p : light_presets())
        if (std::find(kinds.begin(), kinds.end(), p.kind) == kinds.end()) kinds.push_back(p.kind);
    if (!kind.empty() && std::find(kinds.begin(), kinds.end(), kind) == kinds.end())
        throw CommandError("invalid_args", "/kind: there is no preset kind '" + kind + "'",
                           did_you_mean(kind, kinds, kinds.size()));
    std::vector<std::string> words;
    std::string word;
    for (char c : lower_ascii(tooling_detail::arg_string(args, "query", false)) + " ") {
        if (c == ' ') {
            if (!word.empty()) words.push_back(word);
            word.clear();
        } else
            word += c;
    }
    auto pair = [](float a, float b) { return Json::array({round3(a), round3(b)}); };
    Json materials = Json::array(), lights = Json::array();
    for (const MaterialPreset& p : material_presets()) {
        if (!kind.empty() && kind != "material" && kind != p.kind) continue;
        if (!matches(lower_ascii(p.name + " " + p.kind + " " + p.doc), words)) continue;
        const Vec3 c = preset_base_color(p);
        Json j = Json::object({{"name", p.name},
                               {"kind", p.kind},
                               {"doc", p.doc},
                               {"color", Json::object({{"srgb", rgb_json(c)}, {"linear", rgb_json(to_linear(c))}})},
                               {"colorRange", Json::object({{"srgbMin", rgb_json(p.baseColorMin)},
                                                            {"srgbMax", rgb_json(p.baseColorMax)}})},
                               {"roughness", pair(p.roughnessMin, p.roughnessMax)},
                               {"metallic", int(p.metallic)}});
        if (p.ior) j["ior"] = round3(*p.ior);
        if (p.transmission > 0.0f) j["transmission"] = round3(p.transmission);
        materials.push_back(std::move(j));
    }
    for (const LightPreset& p : light_presets()) {
        if (!kind.empty() && kind != "light" && kind != p.kind) continue;
        if (!matches(lower_ascii(p.name + " " + p.kind + " " + p.doc), words)) continue;
        lights.push_back(Json::object({{"name", p.name},
                                       {"kind", p.kind},
                                       {"doc", p.doc},
                                       {"temperature", int(p.temperature)},
                                       {"color", rgb_json(light_preset_color(p))},
                                       {"intensity", round3(p.intensity)}}));
    }
    return Json::object(
        {{"materials", std::move(materials)},
         {"lights", std::move(lights)},
         {"note",
          "Light intensity is relative (noon_sun = 1, the default Light.intensity), not lux or lumen. Colors are "
          "sRGB as Light.color and MeshRenderer.color take them; a glTF or model-document color is linear."}});
}

// ---- material.check ----------------------------------------------------------------------------------------------------

[[noreturn]] void not_found(const std::string& pointer, const std::string& path, const std::string& hint) {
    throw CommandError("not_found", pointer + ": there is no file '" + path + "' in the project", hint);
}

Json check_command(const CommandRegistry& registry, const std::string& projectDir, const Json& args) {
    Report out;
    if (auto it = args.find("ignore"); it != args.end() && !it->is_null()) {
        if (!it->is_array())
            throw CommandError("invalid_args", "/ignore: expected a list of warning codes",
                               "Write it as [\"too_bright\"].");
        for (std::size_t i = 0; i < it->size(); ++i) {
            const Json& c = (*it)[i];
            const std::string code = c.is_string() ? c.get<std::string>() : std::string();
            if (std::find(kCodes.begin(), kCodes.end(), code) == kCodes.end())
                throw CommandError("invalid_args", "/ignore/" + std::to_string(i) + ": not a warning code",
                                   did_you_mean(code, kCodes));
            out.ignore.insert(code);
        }
    }
    const std::string material = tooling_detail::arg_string(args, "material", false);
    const std::string entity = tooling_detail::arg_string(args, "entity", false);
    const std::string scene = tooling_detail::arg_string(args, "scene", false);
    const int given = int(!material.empty()) + int(!entity.empty()) + int(!scene.empty());
    if (given != 1)
        throw CommandError("invalid_args",
                           given == 0 ? "material.check needs one of 'material', 'entity' or 'scene'"
                                      : "/material, /entity and /scene exclude each other: give only one",
                           "{\"material\": \"materials/x.material.json\"}, {\"entity\": \"<id>\"} (the open scene) or "
                           "{\"scene\": \"scenes/main.scene.json\"}.");

    Skipped skipped;
    Reader reader;
    reader.projectDir = projectDir;
    const stdfs::path projectRoot = fs::path_from_utf8(projectDir);
    Json result = Json::object();
    if (!material.empty()) {
        auto rel = fs::normalize_checked(material);
        if (!rel.ok()) throw CommandError("invalid_args", "/material: " + rel.error().message, rel.error().hint);
        std::error_code ec;
        if (!stdfs::is_regular_file(projectRoot / fs::path_from_utf8(*rel), ec))
            not_found("/material", *rel, "Give a project-relative .material.json, .model.json, .glb or .gltf.");
        if (is_model_file(*rel)) {
            reader.uses[*rel].add(std::set<std::string>{}, false, false);
        } else if (lower_ascii(*rel).ends_with(".material.json")) {
            Surface s;
            s.where = Json::object({{"material", *rel}});
            if (read_params(reader.material(*rel), *rel, Json::object(), s, skipped)) {
                if (!s.color && !s.metallic && !s.roughness && !s.ior)
                    skipped.add(s.where,
                                *rel + " has no param named color, baseColor, albedo, metallic, roughness or ior");
                if (s.textured) s.color.reset();
                check_surface(s, out);
            }
        } else {
            throw CommandError("invalid_args", "/material: '" + *rel + "' is not a material or model file",
                               "Give a .material.json, .model.json, .glb or .gltf.");
        }
        result["material"] = *rel;
    } else if (!entity.empty()) {
        if (!registry.info("scene.get_entity"))
            throw CommandError("unavailable", "/entity: there is no open scene in this session",
                               "Check the scene file instead: {\"scene\": \"scenes/main.scene.json\"}.");
        const CommandResult got = registry.call("scene.get_entity", Json::object({{"id", entity}}));
        if (!got.ok)
            throw CommandError("not_found", "/entity: " + got.error.value("message", std::string("no such entity")),
                               got.error.value("hint", std::string()));
        const Json components = got.result.value("components", Json::object());
        if (auto it = components.find("MeshRenderer"); it != components.end())
            check_mesh_renderer(reader, entity, *it, out, skipped);
        else
            skipped.add(Json::object({{"entity", entity}}), "it has no MeshRenderer; lights are not checked");
        result["entity"] = entity;
    } else {
        auto rel = fs::normalize_checked(scene);
        if (!rel.ok()) throw CommandError("invalid_args", "/scene: " + rel.error().message, rel.error().hint);
        tooling_detail::ProjectRootScope root{projectRoot};
        const std::vector<std::string> all = project_scene_files();
        if (std::find(all.begin(), all.end(), *rel) == all.end()) not_found("/scene", *rel, did_you_mean(*rel, all));
        out.group = true;
        World world;
        const LoadReport report = load_scene_file(world, *rel);
        if (!report.ok() && report.created.empty())
            throw CommandError("invalid_scene", "/scene: " + *rel + " does not load: " + report.summary(),
                               "Run project.validate.");
        const TypeInfo* type = TypeRegistry::global().find("MeshRenderer");
        std::size_t checked = 0;
        for (Entity e : world.entities()) {
            if (!type || !world.get<MeshRenderer>(e)) continue;
            ++checked;
            check_mesh_renderer(reader, world.id_of(e), component_to_json(world, e, *type, true, false), out, skipped);
        }
        result["scene"] = *rel;
        result["meshRenderers"] = checked;
    }
    check_model_files(reader, out, skipped);

    result["count"] = out.warnings.size() + out.dropped.size();
    result["warnings"] = std::move(out.warnings);
    if (!out.dropped.empty()) result["notListed"] = out.dropped.size();
    if (!out.ignored.empty()) result["ignored"] = out.ignored.size();
    if (!skipped.list.empty()) result["skipped"] = std::move(skipped.list);
    result["note"] = "Warnings only, nothing acts on them: for a deliberate stylised look keep your values and pass "
                     "their codes in `ignore`, e.g. {\"ignore\": [\"too_bright\"]}.";
    return result;
}

}  // namespace

namespace assets_detail {

void register_material_check_commands(CommandRegistry& registry, const std::string& projectDir) {
    {
        CommandInfo info;
        info.name = "material.presets";
        info.category = "material";
        info.readOnly = true;
        info.summary = "Physical values of real surfaces and lights by name: base color, roughness, metalness, ior; "
                       "color temperature and relative intensity.";
        info.description =
            "Returns {materials: [{name, kind, doc, color: {srgb, linear}, colorRange, roughness: [min, max], "
            "metallic, ior?, transmission?}], lights: [{name, kind, doc, temperature, color, intensity}], note}. "
            "Example: "
            "{\"kind\": \"metal\"}" FA_COMMAND_DETAILS
            "Metals have measured reflectances and no ior. `color` is the middle of colorRange. Light `intensity` is "
            "relative (noon_sun = 1, the default Light.intensity), not a photometric unit, and `color` comes from the "
            "temperature (black body). docs/SHADERS.md, \"Physical values\".";
        info.inputSchema = Json::parse(R"({"type":"object","properties":{
          "kind":{"type":"string","description":"A family such as metal, wood, stone, plastic, sun or screen, or 'material' or 'light' for one whole table."},
          "query":{"type":"string","description":"Words that must all appear in the name, kind or description."}}})");
        registry.add(info, [](const Json& args) { return presets_command(args.is_null() ? Json::object() : args); });
    }
    {
        CommandInfo info;
        info.name = "material.check";
        info.category = "material";
        info.readOnly = true;
        info.summary = "Warn about values no real surface has, in a material, an entity or a scene, naming the nearest "
                       "preset.";
        info.description =
            "Give one of material (.material.json, .model.json, .glb, .gltf), entity (an id of the open scene) or "
            "scene "
            "(a scene file). Returns {count, warnings: [{code, material|entity, field, value, range, why, preset}], "
            "skipped?, note}; a scene groups equal ones: entities, entityIds. Warnings, never errors; `ignore` hides "
            "codes a stylised game keeps. Example: "
            "{\"scene\": \"scenes/main.scene.json\"}" FA_COMMAND_DETAILS
            "Codes: too_dark (darker than charcoal), too_bright (brighter than fresh snow), metal_too_dark, "
            "A brightness warning adds luminanceLinear and its range is {minLuminanceLinear, maxLuminanceLinear}. "
            "partial_metalness (between 0 and 1 over a whole surface), value_out_of_range, ior_out_of_range (under 1.3 "
            "or over 2.5), ior_on_metal, coloured_reflectance (a tinted specularColor on a non-metal), "
            "displacement_ignored (a displacementMap that builds no relief: material with vertex(), a skinned, morph, "
            "animated or blended mesh, no UVs, or two sides on the same points). A color that a "
            "texture multiplies, an exactly white color, unlit and custom-lit materials and see-through surfaces "
            "(blend, "
            "color alpha, transmission) are not judged for brightness. A model file's materials are checked, not the "
            "MeshRenderer color that tints them; a materialColors entry is judged in place of the file's color. In a "
            ".material.json the params named color, baseColor, albedo, metallic, roughness and ior are read; what an "
            "entity's material has no param for is checked on its MeshRenderer, though surface() may override it. "
            "Lights are not checked. At most 200 warnings are listed (notListed counts the rest).";
        info.inputSchema = Json::parse(R"({"type":"object","properties":{
          "material":{"type":"string","description":"Project-relative .material.json, .model.json, .glb or .gltf to check."},
          "entity":{"type":"string","description":"Id of an entity of the open scene; its MeshRenderer is checked."},
          "scene":{"type":"string","description":"Project-relative scene file; every MeshRenderer in it is checked."},
          "ignore":{"type":"array","items":{"type":"string"},"description":"Warning codes to leave out, for values you keep on purpose."}}})");
        mark_paths(info.inputSchema, "read", {"material", "scene"});
        registry.add(info, [&registry, projectDir](const Json& args) {
            return check_command(registry, projectDir, args.is_null() ? Json::object() : args);
        });
    }
    using namespace capability_sets;
    declare_command_capabilities(registry, {{"material.presets", reads()}, {"material.check", reads()}});
}

}  // namespace assets_detail
}  // namespace fa
