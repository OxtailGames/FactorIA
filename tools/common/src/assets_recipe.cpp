// provenance.recipe: what the offline makers record so assets.regenerate can make an asset again.
#include <algorithm>
#include <cmath>
#include <format>
#include <iterator>
#include <optional>
#include <span>

#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/hash.h"
#include "fa/core/image.h"
#include "fa/core/strings.h"
#include "fa/tooling/image_doc.h"
#include "fa/tooling/project_fs.h"
#include "util.h"
#include "fa/tooling/style_guide.h"

namespace fa::assets_detail {

Json make_recipe(const std::string& projectDir, const std::string& command, Json args,
                 const std::vector<std::string>& inputs) {
    Json list = Json::array();
    for (const std::string& rel : inputs) {
        auto hash = sha256_file_hex(project_file(projectDir, rel));
        if (!hash.ok())
            fail("failed", "Cannot hash '" + rel + "' for the asset's recipe: " + hash.error().message,
                 hash.error().hint);
        list.push_back(Json::object({{"path", rel}, {"sha256", hash.value()}}));
    }
    Json recipe = Json::object({{"command", command}, {"args", std::move(args)}});
    if (!list.empty()) recipe["inputs"] = std::move(list);
    return recipe;
}

Json recipe_args(const Json& a, std::initializer_list<std::pair<const char*, Json>> set) {
    Json out = a.is_object() ? a : Json::object();
    out.erase("overwrite");
    for (const auto& [key, value] : set) {
        if (value.is_null())
            out.erase(key);
        else
            out[key] = value;
    }
    return out;
}

std::string recipe_path(const std::string& rel) {
    auto norm = fs::normalize_checked(rel);
    return norm.ok() && !norm->empty() ? *norm : rel;
}

std::optional<double> style_music_loudness(const std::string& projectDir) {
    StyleParse style = load_style_guide(projectDir);
    if (!style.guide.audio) return std::nullopt;
    auto it = style.guide.audio->loudnessLufs.find("music");
    if (it == style.guide.audio->loudnessLufs.end()) return std::nullopt;
    return it->second;
}

void add_style_loudness_context(Json& recipe, const std::optional<double>& target) {
    if (!recipe.contains("context") || !recipe["context"].is_object()) recipe["context"] = Json::object();
    recipe["context"]["styleMusicLufs"] = target ? Json(*target) : Json();
}

std::optional<double> style_texels_per_unit(const std::string& projectDir) {
    StyleParse style = load_style_guide(projectDir);
    return style.guide.texelsPerUnit;
}

void add_style_texels_context(Json& recipe, const std::optional<double>& value) {
    if (!recipe.contains("context") || !recipe["context"].is_object()) recipe["context"] = Json::object();
    recipe["context"]["styleTexelsPerUnit"] = value ? Json(*value) : Json();
}

std::vector<Vec4> style_palette_colors(const std::string& projectDir) {
    std::vector<Vec4> out;
    StyleParse style = load_style_guide(projectDir);
    if (!style.guide.palette) return out;
    for (const auto& c : *style.guide.palette) out.push_back(Vec4{c[0] / 255.0f, c[1] / 255.0f, c[2] / 255.0f, 1.0f});
    return out;
}

namespace {
Json palette_context_json(const std::vector<Vec4>& palette) {
    if (palette.empty()) return Json();
    Json list = Json::array();
    for (const Vec4& c : palette) {
        auto byte = [](float v) { return int(std::lround(std::clamp(v, 0.0f, 1.0f) * 255.0f)); };
        list.push_back(std::format("#{:02x}{:02x}{:02x}", byte(c.x), byte(c.y), byte(c.z)));
    }
    return list;
}
}  // namespace

void add_style_palette_context(Json& recipe, const std::vector<Vec4>& palette) {
    if (!recipe.contains("context") || !recipe["context"].is_object()) recipe["context"] = Json::object();
    recipe["context"]["stylePalette"] = palette_context_json(palette);
}

RecipeCheck check_recipe(const std::string& projectDir, const Json& recipe) {
    RecipeCheck check;
    check.compared = Json::array();
    if (!recipe.is_object()) return check;
    // A value read from assets.json and not from a file: the loudness the style guide asks of music. The recipe records it as a number, or
    // null when the style guide set none; a different value now makes the asset stale.
    if (recipe.contains("context") && recipe["context"].is_object() && recipe["context"].contains("styleMusicLufs")) {
        const Json& recorded = recipe["context"]["styleMusicLufs"];
        const std::optional<double> before =
            recorded.is_number() ? std::optional<double>(recorded.get<double>()) : std::nullopt;
        const std::optional<double> now = style_music_loudness(projectDir);
        if (before.has_value() != now.has_value() || (before && std::abs(*before - *now) > 1e-9))
            check.changed.push_back(std::string(assets::kManifestFile) + " (style.audio.loudnessLufs.music)");
        check.compared.push_back(Json::object(
            {{"path", std::string(assets::kManifestFile) + " (style.audio.loudnessLufs.music)"}, {"value", recorded}}));
    }
    // The same for the texel density a model document's `uv` section took from the style guide.
    if (recipe.contains("context") && recipe["context"].is_object() &&
        recipe["context"].contains("styleTexelsPerUnit")) {
        const Json& recorded = recipe["context"]["styleTexelsPerUnit"];
        const std::optional<double> before =
            recorded.is_number() ? std::optional<double>(recorded.get<double>()) : std::nullopt;
        const std::optional<double> now = style_texels_per_unit(projectDir);
        if (before.has_value() != now.has_value() || (before && std::abs(*before - *now) > 1e-9))
            check.changed.push_back(std::string(assets::kManifestFile) + " (style.texelsPerUnit)");
        check.compared.push_back(Json::object(
            {{"path", std::string(assets::kManifestFile) + " (style.texelsPerUnit)"}, {"value", recorded}}));
    }
    // And the palette a model document's `vertexColors` took from the style guide.
    if (recipe.contains("context") && recipe["context"].is_object() && recipe["context"].contains("stylePalette")) {
        if (palette_context_json(style_palette_colors(projectDir)) != recipe["context"]["stylePalette"])
            check.changed.push_back(std::string(assets::kManifestFile) + " (style.palette)");
    }
    if (!recipe.contains("inputs") || !recipe["inputs"].is_array()) return check;
    for (const Json& input : recipe["inputs"]) {
        if (!input.is_object() || !input.contains("path") || !input["path"].is_string()) continue;
        const std::string rel = input["path"].get<std::string>();
        auto norm = fs::normalize_checked(rel);  // a recipe edited by hand must not read outside the project
        if (!norm.ok() || norm->empty()) {
            check.missing.push_back(rel);
            continue;
        }
        auto hash = sha256_file_hex(stdfs::path(projectDir) / *norm);
        if (!hash.ok())
            check.missing.push_back(rel);
        else if (*hash != input.value("sha256", std::string()))
            check.changed.push_back(rel);
        if (hash.ok()) check.compared.push_back(Json::object({{"path", rel}, {"sha256", *hash}}));
    }
    return check;
}

Json recipe_of(const Json& entry) {
    if (!entry.is_object() || !entry.contains("provenance") || !entry["provenance"].is_object()) return Json();
    const Json& prov = entry["provenance"];
    if (!prov.contains("recipe") || !prov["recipe"].is_object()) return Json();
    const Json& recipe = prov["recipe"];
    if (!recipe.contains("command") || !recipe["command"].is_string() || !recipe.contains("args") ||
        !recipe["args"].is_object())
        return Json();
    return recipe;
}

std::vector<std::uint8_t> png_with_recipe(std::vector<std::uint8_t> png, const Json& recipe) {
    if (recipe_of(Json::object({{"provenance", Json::object({{"recipe", recipe}})}})).is_null()) return png;
    std::vector<std::uint8_t> copy = png;
    if (!png_text_set(copy, kPngRecipeKey, recipe.dump()).ok()) return png;
    return copy;
}

bool write_png_with_recipe(const stdfs::path& file, std::vector<std::uint8_t> png, const Json& recipe,
                           std::string* err) {
    const std::vector<std::uint8_t> bytes = png_with_recipe(std::move(png), recipe);
    return tooling_detail::write_file(file, std::string_view(reinterpret_cast<const char*>(bytes.data()), bytes.size()),
                                      err);
}

Json recipe_from_png(std::span<const std::uint8_t> png) {
    const std::optional<std::string> text = png_text_get(png, kPngRecipeKey);
    if (!text) return Json();
    auto parsed = parse_json(*text, kPngRecipeKey);
    if (!parsed.ok()) return Json();
    return recipe_of(Json::object({{"provenance", Json::object({{"recipe", *parsed}})}}));
}

Json recipe_from_png_file(const std::string& projectDir, const std::string& rel) {
    std::error_code ec;
    const auto file = resolve_project_path(projectDir, rel);
    if (!file.ok() || !stdfs::is_regular_file(*file, ec) || stdfs::file_size(*file, ec) > kPngRecipeMaxBytes)
        return Json();
    const auto bytes = tooling_detail::read_file(*file);
    if (!bytes) return Json();
    return recipe_from_png(
        std::span<const std::uint8_t>(reinterpret_cast<const std::uint8_t*>(bytes->data()), bytes->size()));
}

bool is_png_recipe_maker(std::string_view command) {
    return std::find(kPngRecipeMakers.begin(), kPngRecipeMakers.end(), command) != kPngRecipeMakers.end();
}

namespace {

// The keys of a maker's arguments that name a project file, at any depth (a text layer's font, a logo's image).
bool is_path_key(const std::string& key) {
    static const char* const keys[] = {"path", "source", "prefab", "scene", "keyArt", "foreground", "folder",
                                       "out",  "table",  "atlas",  "image", "font",   "palette",    "ramp"};
    return std::find_if(std::begin(keys), std::end(keys), [&](const char* k) { return key == k; }) != std::end(keys);
}

// The first path of `v` (arguments, at `pointer`) that does not resolve inside the project; "" when all do.
std::string path_outside(const std::string& projectDir, const Json& v, const std::string& key,
                         const std::string& pointer, std::string* found) {
    if (v.is_string()) {
        const std::string s = v.get<std::string>();
        if (is_path_key(key) && !s.empty() && !starts_with(s, "builtin:") &&
            !resolve_project_path(projectDir, s).ok()) {
            *found = s;
            return pointer;
        }
    } else if (v.is_object()) {
        for (const auto& [k, child] : v.items())
            if (auto bad = path_outside(projectDir, child, k, pointer + "/" + k, found); !bad.empty()) return bad;
    } else if (v.is_array()) {
        for (std::size_t i = 0; i < v.size(); ++i)
            if (auto bad = path_outside(projectDir, v[i], key, pointer + "/" + std::to_string(i), found); !bad.empty())
                return bad;
    }
    return "";
}

}  // namespace

PngRecipeRefusal png_recipe_refusal(const std::string& projectDir, const Json& recipe, const std::string& wanted) {
    const std::string command = recipe.value("command", std::string());
    const Json args = recipe.contains("args") && recipe["args"].is_object() ? recipe["args"] : Json::object();
    if (!is_png_recipe_maker(command))
        return {"the recipe names '" + command +
                    "', which is not one of the makers that write a recipe into their pictures (" +
                    [] {
                        std::string list;
                        for (std::string_view m : kPngRecipeMakers) list += (list.empty() ? "" : ", ") + std::string(m);
                        return list;
                    }() +
                    ")",
                "/command"};

    // every file the recipe names must be inside the project
    std::string found;
    if (auto bad = path_outside(projectDir, args, "", "/args", &found); !bad.empty())
        return {"the path '" + found + "' is not inside the project", bad};
    if (recipe.contains("inputs") && recipe["inputs"].is_array())
        for (std::size_t i = 0; i < recipe["inputs"].size(); ++i) {
            const Json& in = recipe["inputs"][i];
            const std::string p = in.is_object() ? in.value("path", std::string()) : std::string();
            if (!p.empty() && !resolve_project_path(projectDir, p).ok())
                return {"the input '" + p + "' is not inside the project", "/inputs/" + std::to_string(i) + "/path"};
        }

    // the pictures the maker writes: the file asked for must be one of them
    std::vector<std::pair<std::string, std::string>> outputs;   // pointer, path
    std::vector<std::pair<std::string, std::string>> sidecars;  // other files it writes: pointer, path
    auto norm = [&](const char* key) -> std::string {
        if (!args.contains(key) || !args[key].is_string()) return "";
        auto n = fs::normalize_checked(args[key].get<std::string>());
        return n.ok() ? *n : std::string();
    };
    auto output = [&](const char* key) {
        if (const std::string n = norm(key); !n.empty()) outputs.push_back({std::string("/args/") + key, n});
    };
    auto sidecar = [&](const char* key) {
        if (const std::string n = norm(key); !n.empty()) sidecars.push_back({std::string("/args/") + key, n});
    };
    bool anyOutput = false;  // draw_capsules and the like judge the file by its folder instead
    if (command == "assets.slice_sheet" || command == "assets.pack_atlas") {
        output("out");
        if (command == "assets.pack_atlas") sidecar("table");
    } else if (command == "assets.draw_icon") {
        output("path");
        output("foreground");
    } else if (command == "assets.generate_texture") {
        output("path");
        if (!outputs.empty() && args.value("normalMap", false) && outputs[0].second.size() > 4)
            outputs.push_back({"/args/path", outputs[0].second.substr(0, outputs[0].second.size() - 4) + "_n.png"});
    } else if (command == "assets.draw_capsules") {
        anyOutput = starts_with(wanted, "store/capsules/") && to_lower(fs::extension(wanted)) == ".png";
    } else if (command == "image.bake") {
        if (const std::string doc = norm("path"); !doc.empty())
            if (auto loaded = load_image_document(projectDir, doc); loaded.ok())
                outputs.push_back({"/args/path", image_document_output(*loaded, doc)});
    } else if (command == "vector.to_rig") {
        sidecar("out");
        const std::string atlas = norm("atlas");
        if (args.value("layout", std::string("atlas")) == "files") {
            anyOutput = !atlas.empty() && starts_with(wanted, atlas + "/") && to_lower(fs::extension(wanted)) == ".png";
        } else if (!atlas.empty()) {
            outputs.push_back({"/args/atlas", atlas});
        }
    } else {  // bake_sheet, animate_svg, rasterize_svg
        output("path");
    }
    bool isOutput = anyOutput;
    for (const auto& o : outputs) isOutput = isOutput || o.second == wanted;
    if (!isOutput) {
        std::string says;
        for (const auto& o : outputs) says += (says.empty() ? "" : ", ") + std::string("'") + o.second + "'";
        return {"the recipe in this picture writes " + (says.empty() ? std::string("another file") : says) + ", not '" +
                    wanted + "'; running it would overwrite a file you did not ask for",
                outputs.empty() ? "/args" : outputs.front().first};
    }
    // the other files the maker writes (a table, a prefab) must not exist yet: a copied picture does not replace them
    for (const auto& [pointer, rel] : sidecars) {
        std::error_code ec;
        if (auto p = resolve_project_path(projectDir, rel); !p.ok())
            return {"the path '" + rel + "' is not inside the project", pointer};
        else if (stdfs::exists(*p, ec))
            return {"it also writes '" + rel + "', which already exists and is not the file you asked for", pointer};
    }
    return {};
}

}  // namespace fa::assets_detail
