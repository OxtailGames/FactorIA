// assets.inspect: what a picture says about how it was made. A baked PNG carries its recipe in a text chunk (assets_recipe.cpp,
// png_with_recipe), so this reads the recipe from the picture alone and compares it with the assets.json entry of the file.
#include <cmath>
#include <format>

#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/strings.h"
#include "fa/scene/geo_cache.h"
#include "fa/scene/geo_cache_player.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr const char* kCommand = "assets.inspect";

// The float the header holds, without the digits its conversion to double adds.
double rounded_precision(float v) { return std::round(double(v) * 1e9) / 1e9; }
double rounded(double v) { return std::round(v * 10000.0) / 10000.0; }
Json point(Vec3 v) { return Json::array({rounded(v.x), rounded(v.y), rounded(v.z)}); }

// Where a track's frames are while an entity that plays every track of the file has `playback` "auto" (GeometryCache),
// drawn without a material or a normal map: with one the image holds tangents too, half as much again. `together` is
// the bytes of all the tracks that can play from the GPU, which is what "auto" goes by.
Json playback_of(const GeoCache& cache, std::size_t track, std::uint64_t together) {
    const GeoCacheAnimPlan plan = geometry_cache_anim_plan(cache, track, false);
    const bool fits = plan.refusal.empty() && together <= kGeoCacheAutoAnimBytes;
    Json out = Json::object({{"auto", fits ? "gpu" : "stream"}, {"gpuAllowed", plan.refusal.empty()}});
    if (plan.refusal.empty()) out["gpuFrameBytes"] = plan.bytes;
    if (!plan.refusal.empty())
        out["reason"] = plan.refusal;
    else if (plan.bytes > kGeoCacheAutoAnimBytes)
        out["reason"] =
            std::format("its frames take more than the {} MB \"auto\" keeps on the GPU for one entity; \"gpu\" does it "
                        "anyway",
                        kGeoCacheAutoAnimBytes >> 20);
    else if (!fits)
        out["reason"] = std::format(
            "the frames of all the tracks take more than the {} MB \"auto\" keeps on the GPU for one entity; an "
            "entity that plays only this one (`track`) gets \"gpu\"",
            kGeoCacheAutoAnimBytes >> 20);
    return out;
}

// A geometry cache: what its header and tables say (no frame is read).
Json inspect_geometry_cache(const stdfs::path& file, const std::string& rel) {
    auto cache = GeoCache::open(fs::path_to_utf8(file));
    if (!cache.ok()) fail("failed", cache.error().message, cache.error().hint);
    const GeoCacheInfo& info = (*cache)->info();
    Json tracks = Json::array();
    // What playing it takes: each entity has vertex and index buffers for the largest frame of every mesh (52 bytes a
    // vertex and 4 an index, twice: the GPU copy and its staging copy), and the decoded frames are shared by the entities.
    std::uint64_t gpuBytes = 0, frameBytes = 0, together = 0;
    for (std::size_t index = 0; index < info.tracks.size(); ++index) {
        const GeoCacheAnimPlan plan = geometry_cache_anim_plan(**cache, index, false);
        if (plan.refusal.empty()) together += plan.bytes;  // at most 4096 tracks of kGeoCacheMaxAnimBytes
    }
    for (std::size_t index = 0; index < info.tracks.size(); ++index) {
        const GeoCacheTrackInfo& t = info.tracks[index];
        gpuBytes += 2u * (std::uint64_t(t.maxVertices) * 52u + std::uint64_t(t.maxIndices) * 4u);
        frameBytes += geo_cache_frame_bytes(t);
        Json attributes = Json::array();
        if (t.hasNormals) attributes.push_back("normals");
        if (t.hasUvs) attributes.push_back("uvs");
        if (t.hasColors) attributes.push_back("colors");
        if (t.hasVelocities) attributes.push_back("velocities");
        tracks.push_back(Json::object({{"name", t.name},
                                       {"materials", t.materials},
                                       {"constantTopology", t.constantTopology},
                                       {"maxVertices", t.maxVertices},
                                       {"maxTriangles", t.maxIndices / 3},
                                       {"attributes", attributes},
                                       {"boundsMin", point(t.boundsMin)},
                                       {"boundsMax", point(t.boundsMax)},
                                       {"playback", playback_of(**cache, index, together)}}));
    }
    return Json::object(
        {{"path", rel},
         {"geometryCache",
          Json::object(
              {{"frames", info.frame_count()},
               {"durationSeconds", rounded(info.duration())},
               {"precision", rounded_precision(info.precision)},
               {"boundsMin", point(info.boundsMin)},
               {"boundsMax", point(info.boundsMax)},
               {"tracks", tracks},
               {"memory", Json::object({{"gpuBytesPerEntity", gpuBytes},
                                        {"decodedBytesPerFrame", frameBytes},
                                        // All the tracks held on the GPU at once, of every cache.
                                        {"gpuFramesLimitBytes", kGeoCacheTotalAnimBytesDesktop},
                                        {"gpuFramesLimitBytesMobileAndWeb", kGeoCacheTotalAnimBytesMobile}})}})},
         {"nextSteps",
          Json::array({"Play it: scene.spawn {\"name\":\"Cache\",\"components\":{\"GeometryCache\":{\"cache\":\"" +
                       rel + "\"}}}"})}});
}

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

    if (to_lower(fs::extension(rel)) == ".fageo") return inspect_geometry_cache(file, rel);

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
    info.summary =
        "Say how a picture was made (the recipe inside a baked PNG, compared with assets.json), or what a .fageo "
        "geometry cache holds.";
    info.description =
        "A PNG made by a FactorIA bake, synthesis or sprite command carries its recipe (the `provenance.recipe` of "
        "assets.json: {command, args, inputs}) in a PNG text chunk, so it says how it was made even when copied to "
        "another project. Returns `recipe`, `command`, `args` and `matchesAssetsJson`, and writes nothing. A PNG with "
        "no chunk is not an error. For a .fageo geometry cache it returns `geometryCache` (frames, bounds, tracks). "
        "Example: {\"path\":\"assets/fx/boom.png\"}" FA_COMMAND_DETAILS
        "The commands that write the chunk (\"factoria.recipe\"): assets.bake_sheet, assets.slice_sheet, "
        "assets.pack_atlas, assets.animate_svg, assets.rasterize_svg, assets.generate_texture, assets.draw_icon, "
        "assets.draw_capsules, assets.bake_directions, assets.bake_stack, image.bake, image.tileset.extract, "
        "image.make_seamless, image.synthesize, sprite.generate, kit.compose and vector.to_rig. "
        "`matchesAssetsJson` is true when assets.json records the same recipe, false when it differs (or the picture "
        "has no chunk), null when assets.json has no recipe for the file. `recipeSource` says where `recipe` came "
        "from: \"png\" (the chunk), \"assets.json\" (the picture has no chunk, so the entry's recipe is shown) or "
        "null (neither). It also returns the picture's size in pixels and, from the assets.json `sheet` entry, the "
        "grid (`sheet`), `frames` and the clip names. assets.regenerate uses the chunk when assets.json has no recipe "
        "for a file. For a .fageo geometry cache `geometryCache` holds frames, durationSeconds, precision, bounds and "
        "one entry per mesh in `tracks` (name, material slots, constantTopology, vertex and triangle counts, "
        "attributes, playback), and `memory` what a GeometryCache that streams it takes: gpuBytesPerEntity (its "
        "vertex and index buffers with their staging copies) and decodedBytesPerFrame (a frame waiting in memory, "
        "shared by the entities that show it). A track's `playback` says where its frames are while it plays with "
        "GeometryCache.playback \"auto\" (`auto`: \"gpu\" or \"stream\"), whether \"gpu\" can hold it "
        "(`gpuAllowed`), what its frames take there, once for every entity that plays it (`gpuFrameBytes`, half as "
        "much again with a material or a normal map), and `reason` for a \"stream\". An entity still streams it when "
        "its material is in mode \"full\" or has buffers, or it has Shells.";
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
