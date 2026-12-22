// assets.inspect: what a picture says about how it was made. A baked PNG carries its recipe in a text chunk (assets_recipe.cpp,
// png_with_recipe), so this reads the recipe from the picture alone and compares it with the assets.json entry of the file.
#include <format>

#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/strings.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr const char* kCommand = "assets.inspect";

Json inspect(const std::string& projectDir, const Json& a) {
    check_arg_keys(kCommand, a, "", {"path"});
    const std::string given = tooling_detail::arg_string(a, "path", true);
    auto norm = fs::normalize_checked(given);
    if (!norm.ok() || norm->empty())
        fail("invalid_argument", "Invalid path '" + given + "'.",
             "Use a project-relative path such as \"assets/fx/boom.png\".");
    const std::string rel = *norm;
    const stdfs::path file = project_file(projectDir, rel);
    std::error_code ec;
    if (!stdfs::is_regular_file(file, ec))
        fail("not_found", "'" + rel + "' does not exist in the project.",
             "Give the project-relative path of a picture, such as \"assets/fx/boom.png\".");

    Json entry;
    {
        ProjectRootGuard root(projectDir);
        entry = assets::entry(rel);
    }
    const Json entryRecipe = recipe_of(entry);
    const bool isPng = to_lower(fs::extension(rel)) == ".png";

    Json result = Json::object({{"path", rel}});
    Json warnings = Json::array();
    Json chunkRecipe;        // null: none
    bool chunkText = false;  // a chunk is there but is not a recipe
    if (isPng) {
        if (const auto size = stdfs::file_size(file, ec); !ec && size > kPngRecipeMaxBytes)
            fail("too_large",
                 "'" + rel + "' is " + std::to_string(size / (1024 * 1024)) + " MB, more than the " +
                     std::to_string(kPngRecipeMaxBytes / (1024 * 1024)) + " MB assets.inspect reads to find a recipe.",
                 "A picture that size is not a baked sheet: look at its assets.json entry (assets.list) instead.");
        const auto bytes = tooling_detail::read_file(file);
        if (!bytes)
            fail("failed", "Cannot read '" + rel + "'.", "Check that the file is readable and not open elsewhere.");
        const std::span<const std::uint8_t> data(reinterpret_cast<const std::uint8_t*>(bytes->data()), bytes->size());
        result["bytes"] = bytes->size();
        if (auto size = image_size(data.data(), data.size()); size.ok())
            result["size"] = Json::object({{"width", size->width}, {"height", size->height}});
        chunkRecipe = recipe_from_png(data);
        chunkText = chunkRecipe.is_null() && png_text_get(data, kPngRecipeKey).has_value();
    }
    result["hasRecipeChunk"] = !chunkRecipe.is_null();

    // matchesAssetsJson: null when assets.json has no recipe for the file; else whether it is the same JSON as the picture's chunk
    // (false also when the picture has no chunk: hasRecipeChunk says which).
    const Json* shown = nullptr;
    if (!chunkRecipe.is_null()) {
        shown = &chunkRecipe;
        result["recipeSource"] = "png";
    } else if (!entryRecipe.is_null()) {
        shown = &entryRecipe;
        result["recipeSource"] = "assets.json";
    } else {
        result["recipeSource"] = nullptr;
    }
    if (entryRecipe.is_null())
        result["matchesAssetsJson"] = nullptr;
    else
        result["matchesAssetsJson"] = !chunkRecipe.is_null() && chunkRecipe == entryRecipe;
    if (shown) {
        result["recipe"] = *shown;
        result["command"] = (*shown)["command"];
        result["args"] = (*shown)["args"];
    } else {
        result["recipe"] = nullptr;
        result["command"] = nullptr;
        result["args"] = nullptr;
    }
    if (entry.is_object() && entry.contains("sheet") && entry["sheet"].is_object()) {
        const Json& sheet = entry["sheet"];
        result["sheet"] = sheet;
        if (sheet.contains("frames")) result["frames"] = sheet["frames"];
        if (sheet.contains("clips") && sheet["clips"].is_array()) {
            Json names = Json::array();
            for (const Json& c : sheet["clips"])
                if (c.is_object() && c.contains("name")) names.push_back(c["name"]);
            result["clips"] = names;
        }
    }
    if (chunkText)
        warnings.push_back(
            "The picture has a '" + std::string(kPngRecipeKey) +
            "' text chunk, but it is not a recipe (an object with `command` and `args`), so it was ignored.");
    if (!chunkRecipe.is_null() && !entryRecipe.is_null() && chunkRecipe != entryRecipe)
        warnings.push_back(
            "The recipe inside the picture differs from the one in assets.json: the file was changed or "
            "copied from another project, or assets.json was edited. assets.regenerate runs assets.json's.");

    Json next = Json::array();
    if (shown && !chunkRecipe.is_null() && entryRecipe.is_null())
        next.push_back(
            "assets.json has no recipe for '" + rel + "': `assets.regenerate {\"path\":\"" + rel +
            "\"}` makes it again from the recipe inside the picture (its inputs must exist in this project).");
    else if (shown)
        next.push_back("Make it again with `assets.regenerate {\"path\":\"" + rel + "\"}`.");
    else if (isPng)
        next.push_back("'" + rel +
                       "' carries no recipe: it was not made by a FactorIA maker, or was made before pictures "
                       "carried one. Make it with its command again to record one.");
    else
        next.push_back("Only PNG pictures carry a recipe inside; this file has none in assets.json either.");
    result["nextSteps"] = next;
    if (!warnings.empty()) result["warnings"] = warnings;
    return result;
}

}  // namespace

void register_inspect_command(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = kCommand;
    info.category = "assets";
    info.readOnly = true;
    info.summary = "Say how a picture was made: the recipe inside a baked PNG, compared with assets.json.";
    info.description =
        "A PNG made by assets.bake_sheet, assets.slice_sheet, assets.pack_atlas, assets.animate_svg, "
        "assets.rasterize_svg, "
        "assets.generate_texture, assets.draw_icon, assets.draw_capsules, assets.bake_directions, assets.bake_stack, "
        "image.bake, "
        "image.tileset.extract, image.make_seamless, image.synthesize, sprite.generate, kit.compose or vector.to_rig "
        "carries its "
        "recipe "
        "(the same JSON as `provenance.recipe` in assets.json: {command, args, inputs}) in a PNG text chunk "
        "(\"factoria.recipe\"), so the picture says how it was made even when it was copied to another project. This "
        "reads "
        "that chunk and returns `recipe`, `command` and `args`, plus `matchesAssetsJson`: true when assets.json "
        "records the "
        "same recipe, false when it differs (or the picture has no chunk), null when assets.json has no recipe for the "
        "file. "
        "`recipeSource` says where `recipe` came from: \"png\" (the chunk), \"assets.json\" (the picture has no chunk, "
        "so the "
        "entry's recipe is shown) or null (neither). It also returns the picture's size in pixels and, from the "
        "assets.json "
        "`sheet` entry, the grid (`sheet`), `frames` and the clip names. A PNG with no chunk is not an error: the "
        "result says "
        "so and what to do. Nothing is written. assets.regenerate uses the chunk when assets.json has no recipe for a "
        "file. "
        "Example: {\"path\":\"assets/fx/boom.png\"}";
    info.inputSchema = Json::object(
        {{"type", "object"},
         {"required", Json::array({"path"})},
         {"additionalProperties", false},
         {"properties",
          Json::object(
              {{"path", Json::object({{"type", "string"},
                                      {"description", "Project-relative path of the picture (PNG for the recipe "
                                                      "chunk; any asset path for its assets.json entry)."}})}})}});
    mark_paths(info.inputSchema, "read", {"path"});
    registry.add(info, [projectDir](const Json& args) { return inspect(projectDir, args); });
    declare_command_capabilities(registry, {{kCommand, capability_sets::reads()}});
}

}  // namespace fa::assets_detail
