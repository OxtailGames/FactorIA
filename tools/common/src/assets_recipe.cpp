// provenance.recipe: what the offline makers record so assets.regenerate can make an asset again.
#include <algorithm>
#include <cmath>
#include <format>
#include <iterator>
#include <optional>
#include <span>
#include <utility>

#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/hash.h"
#include "fa/core/image.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/tooling/asset_source.h"
#include "fa/tooling/image_doc.h"
#include "fa/tooling/project_fs.h"
#include "sprite_gen_internal.h"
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
        auto hash = sha256_file_hex(fs::path_from_utf8(projectDir) / fs::path_from_utf8(*norm));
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

namespace {
// The innermost EmbedWarningScope of this thread (null: nobody collects).
EmbedWarningScope*& current_embed_scope() {
    thread_local EmbedWarningScope* scope = nullptr;
    return scope;
}
}  // namespace

EmbedWarningScope::EmbedWarningScope() : outer_(current_embed_scope()) { current_embed_scope() = this; }
EmbedWarningScope::~EmbedWarningScope() { current_embed_scope() = outer_; }

void wrap_embed_warnings(CommandRegistry& registry, const std::set<std::string>& already) {
    std::vector<std::string> names;
    for (const CommandInfo* c : registry.list())
        if (!c->readOnly && !already.contains(c->name)) names.push_back(c->name);
    for (const std::string& name : names) {
        CommandHandler inner = registry.handler(name);
        const CommandInfo* info = registry.info(name);
        if (!inner || !info) continue;
        CommandInfo copy = *info;
        registry.add(std::move(copy), [inner = std::move(inner)](const Json& args) {
            // A command that runs another (assets.regenerate) keeps its own list apart from the inner one's.
            EmbedWarningScope scope;
            Json result = inner(args);
            if (!scope.warnings.empty() && result.is_object()) {
                if (!result.contains("warnings") || !result["warnings"].is_array()) result["warnings"] = Json::array();
                for (std::string& w : scope.warnings) result["warnings"].push_back(std::move(w));
            }
            return result;
        });
    }
}

std::uintmax_t embed_recorded_source(const std::string& projectDir, const std::string& rel) {
    Json provenance;
    {
        ProjectRootGuard root(projectDir);
        const Json entry = assets::entry(rel);
        if (entry.is_object() && entry.contains("provenance")) provenance = entry["provenance"];
    }
    auto file = project_write_path(projectDir, rel);
    if (!file.ok()) return 0;
    if (provenance.is_object()) {
        if (auto done = embed_source_for(*file, provenance); !done.ok()) {
            std::string why = done.error().message;
            if (const std::string name = fs::path_to_utf8(*file) + ": "; why.rfind(name, 0) == 0)
                why.erase(0, name.size());
            std::string note = rel + " does not carry its source: " + why +
                               (done.error().hint.empty() ? "" : " " + done.error().hint) +
                               " assets.json has the record.";
            if (EmbedWarningScope* scope = current_embed_scope())
                scope->warnings.push_back(std::move(note));
            else
                FA_WARN("assets", "{}", note);  // nobody collects (a bake the editor runs): the log has it
        }
    }
    std::error_code ec;
    const std::uintmax_t size = stdfs::file_size(*file, ec);
    return ec ? 0 : size;
}

bool file_holds_bytes_but_source(const stdfs::path& file, std::string_view fresh) {
    auto old = tooling_detail::read_file(file);
    if (!old) return false;
    if (*old == fresh) return true;
    std::vector<std::uint8_t> bytes(old->begin(), old->end());
    old.reset();
    auto stripped = strip_source_for(fs::path_to_utf8(file), bytes);
    return stripped.ok() && *stripped && bytes.size() == fresh.size() &&
           std::equal(bytes.begin(), bytes.end(), reinterpret_cast<const std::uint8_t*>(fresh.data()));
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

std::string checked_assets_png(const std::string& path, const char* command, const char* what, const char* example) {
    auto norm = fs::normalize_checked(path);
    if (!norm.ok() || norm->empty() || !starts_with(*norm, "assets/"))
        fail("invalid_argument", std::string("The ") + what + " goes under assets/, and '" + path + "' is not there.",
             std::string("Use a path such as \"") + example + "\".");
    if (to_lower(fs::extension(*norm)) != ".png")
        fail("invalid_argument", std::string(command) + " writes PNG files, and '" + *norm + "' does not end in .png.",
             std::string("Use a path such as \"") + example + "\".");
    return *norm;
}

std::string checked_assets_folder(const std::string& path, const char* command, const char* what, const char* example) {
    auto norm = fs::normalize_checked(path);
    if (!norm.ok() || norm->empty() || !starts_with(*norm, "assets/") || norm->size() <= 7)
        fail("invalid_argument",
             std::string("The ") + what + " goes in a folder under assets/, and '" + path + "' is not one.",
             std::string("Use a path such as \"") + example + "\".");
    if (to_lower(fs::extension(*norm)) == ".png")
        fail("invalid_argument",
             std::string(command) + " writes a set of pictures into a folder, and '" + *norm +
                 "' ends in .png like a file.",
             std::string("Use a folder such as \"") + example + "\"; each picture is <folder>/<name>.png.");
    return *norm;
}

PngRecipeKeys png_recipe_keys(std::string_view command) {
    // the arguments of each command (its input schema), minus the ones that write other files
    if (command == "assets.bake_sheet")
        return {{"path",       "prefab",      "scene",  "entity",    "frames", "fps",    "columns",
                 "frameWidth", "frameHeight", "scale",  "pivot",     "clips",  "warmup", "seed",
                 "background", "padding",     "margin", "overwrite", "ai",     "author", "license"},
                {}};
    if (command == "assets.slice_sheet")
        return {{"path", "columns", "rows", "frameWidth", "frameHeight", "frames", "fps", "auto", "align", "background",
                 "out"},
                {}};
    if (command == "assets.rasterize_svg")
        return {{"path", "svg", "source", "width", "height", "background", "style", "styleStrength", "seed",
                 "overwrite", "ai", "author", "license"},
                {}};
    if (command == "assets.generate_texture")
        return {{"path",           "preset",     "width",       "height",   "seed",          "color",     "accent",
                 "scale",          "roughness",  "tileable",    "vignette", "vignetteWidth", "angle",     "normalMap",
                 "normalStrength", "plankCount", "plankLength", "gapWidth", "gapDarkness",   "overwrite", "author",
                 "courses",        "jointWidth", "bond",        "pattern",  "finish",        "panels"},
                {}};
    if (command == "assets.pack_atlas") return {{"folder", "out", "table", "maxSize", "padding", "dedupe"}, {}};
    if (command ==
        "assets.animate_svg")  // `prefab` writes a prefab (with overwrite), `layers` write one more picture each
        return {{"path",       "source",      "svg",     "frames", "fps",           "loop",    "columns",
                 "frameWidth", "frameHeight", "params",  "seed",   "clips",         "pivot",   "palette",
                 "ramp",       "rampIndex",   "rampMap", "style",  "styleStrength", "padding", "timeLimitMs",
                 "overwrite",  "ai",          "author",  "license"},
                {"layers", "prefab"}};
    if (command == "sprite.generate")
        return {{"kind", "seed", "params", "out", "scale", "author", "generatorVersion"},
                {"seeds", "count", "overwrite"}};
    // `as` "prefab" is judged by files_written (it writes the prefab and pictures a picture cannot name)
    if (command == "kit.compose") return {{"kit", "out", "as", "items", "ramps", "random", "seed", "overwrite"}, {}};
    if (command == "assets.draw_icon") return {{"background", "layers", "path", "foreground"}, {}};
    if (command == "image.bake") return {{"path", "onlyIfNeeded"}, {}};
    // `prefab` writes one more file, which files_written lists (so a picture cannot make it replace a file that exists)
    if (command == "assets.bake_directions")
        return {{"model", "out", "directions", "angle", "projection", "clips", "fps", "size", "pixelSize", "palette",
                 "knobs", "variants", "prefab", "overwrite", "ai", "author", "license"},
                {}};
    if (command == "assets.bake_stack")
        return {{"voxel", "model", "slices", "columns", "cellSize", "frame", "normals", "out", "prefab",
                 "pixelsPerUnit", "dryRun", "overwrite", "ai", "author", "license"},
                {}};
    if (command == "image.tileset.extract")
        return {{"image", "tileSize", "offset", "flips", "rotations", "tolerance", "crop", "columns", "out", "tilemap",
                 "overwrite"},
                {}};
    if (command == "image.make_seamless") return {{"path", "out", "overlap", "seed", "exact", "overwrite"}, {}};
    if (command == "image.synthesize")
        return {{"example", "size", "out", "seed", "patch", "overlap", "tile", "exact", "overwrite"}, {}};
    return {};
}

namespace {

// The keys of a maker's arguments that name a project file, at any depth (a text layer's font, a logo's image).
bool is_path_key(const std::string& key) {
    static const char* const keys[] = {"path",    "source", "prefab", "scene",   "keyArt", "foreground",
                                       "folder",  "out",    "table",  "atlas",   "image",  "font",
                                       "palette", "ramp",   "model",  "tilemap", "kit",    "example"};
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

struct Written {
    std::string pointer, path;
};

// A file of the same set (the folder of sprite.generate kind creature_parts): the recipe in its own picture is this very call, so
// running it makes the set again, not a file nobody asked for.
bool is_own_sibling(const std::string& projectDir, const std::string& command, const Json& args,
                    const std::string& path) {
    if (command != "sprite.generate") return false;
    const Json mine = recipe_from_png_file(projectDir, path);
    return mine.is_object() && mine.value("command", std::string()) == "sprite.generate" && mine.contains("args") &&
           mine["args"].is_object() && mine["args"].value("out", std::string()) == args.value("out", std::string());
}

// Every file the maker `command` writes for `args`, with the maker's own defaults (the helpers it calls itself).
std::vector<Written> files_written(const std::string& projectDir, const std::string& command, const Json& args) {
    auto str = [&](const char* key) {
        return args.contains(key) && args[key].is_string() ? args[key].get<std::string>() : std::string();
    };
    auto need = [&](const char* key) {
        if (str(key).empty()) throw CommandError("invalid_argument", std::string("`") + key + "` is missing", "");
        return str(key);
    };
    if (command == "assets.bake_sheet")
        return {
            {"/args/path", checked_assets_png(need("path"), "assets.bake_sheet", "sheet", "assets/fx/explosion.png")}};
    if (command == "assets.animate_svg")
        return {{"/args/path",
                 checked_assets_png(need("path"), "assets.animate_svg", "sheet", "assets/art/coin_spin.png")}};
    if (command == "sprite.generate") {
        const SpriteFamily* family = find_sprite_family(str("kind"));
        if (family && family->makeParts) {  // a set: one file per part, in the folder `out`
            const std::string folder =
                checked_assets_folder(need("out"), "sprite.generate", "pictures", "assets/creatures/beetle");
            const Json given = args.contains("params") && args["params"].is_object() ? args["params"] : Json::object();
            std::vector<Written> out;
            for (const std::string& name :
                 sprite_part_names(*family, sprite_resolve_params("sprite.generate", *family, given)))
                out.push_back({"/args/out", folder + "/" + name + ".png"});
            return out;
        }
        return {
            {"/args/out", checked_assets_png(need("out"), "sprite.generate", "picture", "assets/sprites/slime.png")}};
    }
    if (command == "kit.compose") {
        if (str("as") == "prefab")
            throw CommandError(
                "invalid_argument",
                "kit.compose with as \"prefab\" writes a prefab and pictures next to it that a picture "
                "cannot name",
                "Run assets.regenerate on the prefab file (assets.json holds its recipe), or kit.compose "
                "by hand");
        return {{"/args/out", checked_assets_png(need("out"), "kit.compose", "picture", "assets/hero_red.png")}};
    }
    if (command == "assets.rasterize_svg")
        return {{"/args/path",
                 checked_assets_png(need("path"), "assets.rasterize_svg", "picture", "assets/art/crest.png")}};
    if (command == "assets.generate_texture") {
        const std::string rel =
            checked_assets_png(need("path"), "assets.generate_texture", "texture", "assets/textures/paper.png");
        std::vector<Written> out{{"/args/path", rel}};
        if (args.contains("normalMap") && args["normalMap"].is_boolean() && args["normalMap"].get<bool>())
            out.push_back({"/args/normalMap",
                           checked_assets_png(rel.substr(0, rel.size() - 4) + "_n.png", "assets.generate_texture",
                                              "texture", "assets/textures/paper.png")});
        return out;
    }
    if (command ==
        "assets.slice_sheet") {  // the recipe of a slice always names its `out`; without it the source is replaced
        const std::string out = need("out");
        auto norm = fs::normalize_checked(out);
        if (!norm.ok() || norm->empty() || to_lower(fs::extension(*norm)) != ".png")
            throw CommandError("invalid_argument", "`out` must be a project-relative .png path", "");
        return {{"/args/out", *norm}};
    }
    if (command == "assets.pack_atlas") {
        const AtlasPaths p = atlas_paths(need("out"), str("table"));
        return {{"/args/out", p.out}, {"/args/table", p.table}};
    }
    if (command == "assets.draw_icon") {
        const std::vector<std::string> files = draw_icon_outputs(projectDir, args);
        std::vector<Written> out{{"/args/path", files[0]}};
        if (files.size() > 1) out.push_back({"/args/foreground", files[1]});
        return out;
    }
    if (command == "assets.bake_directions") {
        std::vector<Written> out;
        for (auto& [pointer, path] : directions_files_written(args)) out.push_back({"/args" + pointer, path});
        return out;
    }
    if (command == "assets.bake_stack") {
        std::vector<Written> out;
        for (auto& [pointer, path] : stack_files_written(args)) out.push_back({"/args" + pointer, path});
        return out;
    }
    if (command == "image.tileset.extract") {
        const ExtractPaths p = tileset_extract_paths(args);
        std::vector<Written> out{{"/args/out", p.out}};
        // the tilemap file is the command's own to rewrite when it carries its mark; any other file stays
        if (!p.tilemap.empty()) {
            bool ours = false;
            std::error_code ec;
            if (auto file = resolve_project_path(projectDir, p.tilemap); file.ok() && stdfs::exists(*file, ec))
                if (auto text = tooling_detail::read_file(*file))
                    if (auto old = parse_json(*text, p.tilemap); old.ok() && old->is_object())
                        ours = old->contains(kTilesetExtractMarker) && (*old)[kTilesetExtractMarker].is_string() &&
                               (*old)[kTilesetExtractMarker].get<std::string>() == "image.tileset.extract";
            if (!ours) out.push_back({"/args/tilemap", p.tilemap});
        }
        return out;
    }
    if (command == "image.make_seamless") return {{"/args/out", make_seamless_out(need("path"), str("out"))}};
    if (command == "image.synthesize")
        return {{"/args/out",
                 checked_assets_png(need("out"), "image.synthesize", "picture", "assets/textures/stone-large.png")}};
    if (command == "image.bake") {
        const std::string doc = need("path");
        auto loaded = load_image_document(projectDir, doc);
        if (!loaded.ok()) throw CommandError("invalid_argument", loaded.error().message, loaded.error().hint);
        return {{"/args/path", image_document_output(*loaded, doc)}};
    }
    return {};
}

}  // namespace

PngRecipeRefusal png_recipe_refusal(const std::string& projectDir, const Json& recipe, const std::string& wanted) {
    const std::string command = recipe.value("command", std::string());
    const Json args = recipe.contains("args") && recipe["args"].is_object() ? recipe["args"] : Json::object();
    if (std::find(kPngRecipeShownOnly.begin(), kPngRecipeShownOnly.end(), command) != kPngRecipeShownOnly.end())
        return {command +
                    " writes files whose names the arguments of one picture do not settle, so a recipe taken from a "
                    "picture cannot be checked",
                "/command",
                "Run " + command + " yourself with the arguments assets.inspect shows (" + args.dump().substr(0, 400) +
                    "); the files it writes are then your call."};
    if (!is_png_recipe_maker(command))
        return {"the recipe names '" + command + "', which is not one of the makers a picture's recipe may run (" +
                    [] {
                        std::string list;
                        for (std::string_view m : kPngRecipeMakers) list += (list.empty() ? "" : ", ") + std::string(m);
                        return list;
                    }() +
                    ")",
                "/command", ""};

    // only the arguments the maker documents, and none that write other files
    const PngRecipeKeys keys = png_recipe_keys(command);
    for (const auto& [k, v] : args.items()) {
        if (std::find(keys.refused.begin(), keys.refused.end(), k) != keys.refused.end())
            return {"`" + k + "` makes " + command +
                        " write other files (a prefab, more layers) that a picture cannot vouch for",
                    "/args/" + k, ""};
        if (std::find(keys.allowed.begin(), keys.allowed.end(), k) == keys.allowed.end())
            return {"`" + k + "` is not an argument of " + command, "/args/" + k, ""};
    }

    // every file the recipe names must be inside the project
    std::string found;
    if (auto bad = path_outside(projectDir, args, "", "/args", &found); !bad.empty())
        return {"the path '" + found + "' is not inside the project", bad, ""};
    if (recipe.contains("inputs") && recipe["inputs"].is_array())
        for (std::size_t i = 0; i < recipe["inputs"].size(); ++i) {
            const Json& in = recipe["inputs"][i];
            const std::string p = in.is_object() ? in.value("path", std::string()) : std::string();
            if (!p.empty() && !resolve_project_path(projectDir, p).ok())
                return {"the input '" + p + "' is not inside the project", "/inputs/" + std::to_string(i) + "/path",
                        ""};
        }

    // the files the maker writes: `wanted` is one of them and no other exists yet
    std::vector<Written> files;
    try {
        files = files_written(projectDir, command, args);
    } catch (const CommandError& e) {
        return {std::string("the files it would write cannot be worked out: ") + e.what(), "/args", e.hint};
    }
    // a picture's recipe only writes game assets: nothing outside assets/ (settings, sources, hidden folders).
    // image.bake is the exception: its output is the one the project's own .image.json names, not the recipe
    for (const Written& w : files) {
        if (command == "image.bake") break;
        auto norm = fs::normalize_checked(w.path);
        if (!norm.ok() || !starts_with(*norm, "assets/"))
            return {"it would write '" + w.path + "', which is not under assets/", w.pointer, ""};
    }
    bool listed = false;
    for (const Written& w : files) listed = listed || w.path == wanted;
    if (!listed) {
        std::string says;
        for (const Written& w : files) says += (says.empty() ? "" : ", ") + std::string("'") + w.path + "'";
        return {"the recipe in this picture writes " + says + ", not '" + wanted +
                    "'; running it would overwrite a file you did not ask for",
                files.empty() ? "/args" : files.front().pointer, ""};
    }
    for (const Written& w : files) {
        if (w.path == wanted) continue;
        std::error_code ec;
        auto p = resolve_project_path(projectDir, w.path);
        if (!p.ok()) return {"the path '" + w.path + "' is not inside the project", w.pointer, ""};
        if (stdfs::exists(*p, ec) && !is_own_sibling(projectDir, command, args, w.path))
            return {"it also writes '" + w.path + "', which already exists and is not the file you asked for",
                    w.pointer, ""};
    }
    return {};
}

}  // namespace fa::assets_detail
