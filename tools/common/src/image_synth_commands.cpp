// image.make_seamless and image.synthesize (fa/tooling/image_synth.h): a picture in, a PNG out, with the recipe that makes the
// same bytes again in assets.json and inside the PNG (docs/images/IMAGES_EFFECTS_COMMANDS.md, "Textures from an example").
#include <algorithm>
#include <cmath>
#include <format>
#include <unordered_set>

#include "fa/core/asset_manifest.h"
#include "fa/core/strings.h"
#include "fa/tooling/image_synth.h"
#include "fa/tooling/image_tile.h"
#include "fa/tooling/project_fs.h"
#include "fa/tooling/style_guide.h"
#include "image_edit.h"
#include "util.h"

namespace fa::imgedit {

using assets_detail::arg_error;
using assets_detail::check_arg_keys;
using tooling_detail::arg_bool;
using tooling_detail::arg_string;

namespace {

constexpr const char* kSeamless = "image.make_seamless";
constexpr const char* kSynthesize = "image.synthesize";
constexpr std::size_t kExactColours = 64;  // a picture of this many colours or fewer is taken for pixel art
constexpr int kPreviewSide = 1024;         // the longest side of a picture sent back whole
constexpr int kPreviewTile = 512;          // the longest side of one copy in the 3 x 3 preview

std::uint64_t seed_arg(const Json& a, const char* cmd) {
    auto it = a.find("seed");
    if (it == a.end() || it->is_null()) return 0;
    if (it->is_number_unsigned()) return it->get<std::uint64_t>();
    if (!it->is_number_integer() || it->get<long long>() < 0)
        arg_error(cmd, "/seed", "`seed` must be a whole number from 0 up, got " + describe_json_value(*it) + ".", "");
    return std::uint64_t(it->get<long long>());
}

int pixels_arg(const Json& a, const char* cmd, const char* key) {
    auto it = a.find(key);
    if (it == a.end() || it->is_null()) return 0;
    if (!it->is_number_integer() || it->get<long long>() < 1 || it->get<long long>() > kImageSynthMaxSize)
        arg_error(cmd, std::string("/") + key,
                  std::string("`") + key + "` must be a whole number of pixels from 1 to " +
                      std::to_string(kImageSynthMaxSize) + ", got " + describe_json_value(*it) + ".",
                  "Leave it out to have it chosen from the size.");
    return int(it->get<long long>());
}

void size_arg(const Json& a, int& width, int& height) {
    const Json size = a.contains("size") ? a["size"] : Json();
    auto side = [](const Json& v) {
        return v.is_number_integer() && v.get<long long>() >= 1 && v.get<long long>() <= kImageSynthMaxSize;
    };
    if (side(size)) {
        width = height = int(size.get<long long>());
        return;
    }
    if (size.is_array() && size.size() == 2 && side(size[0]) && side(size[1])) {
        width = int(size[0].get<long long>());
        height = int(size[1].get<long long>());
        return;
    }
    arg_error(kSynthesize, "/size",
              "`size` must be a side (1024) or [width, height], whole numbers up to " +
                  std::to_string(kImageSynthMaxSize) + ", got " +
                  (size.is_null() ? std::string("nothing") : describe_json_value(size)) + ".",
              "Example: \"size\": 1024 or \"size\": [1024, 512].");
}

// The picture `key` names: a PNG, JPG, TGA or BMP of the project, at most kImageSynthMaxSize a side (read from its header first).
struct Input {
    std::string rel;
    Image image;
};
Input read_input(const std::string& projectDir, const Json& a, const char* cmd, const char* key) {
    Input in;
    const std::string given = arg_string(a, key, true);
    const std::string pointer = std::string("/") + key;
    auto norm = fs::normalize_checked(given);
    if (!norm.ok() || norm->empty())
        arg_error(cmd, pointer, "'" + given + "' is not a path inside the project.",
                  "Use a project-relative path such as \"assets/art/stone.png\".");
    in.rel = *norm;
    if (ends_with(to_lower(in.rel), ".image.json"))
        arg_error(cmd, pointer, "'" + in.rel + "' is an image document, and this command reads a picture.",
                  "Pass the PNG the document bakes (image.bake writes it; by default \"" +
                      in.rel.substr(0, in.rel.size() - std::string(".image.json").size()) + ".png\").");
    auto path = resolve_project_path(projectDir, in.rel);
    if (!path.ok()) arg_error(cmd, pointer, path.error().message, path.error().hint);
    auto bytes = tooling_detail::read_file(*path);
    if (!bytes)
        arg_error(cmd, pointer, "Cannot read '" + in.rel + "'.",
                  "Check that the file exists; it is relative to the project folder.");
    if (auto size = image_size(reinterpret_cast<const std::uint8_t*>(bytes->data()), bytes->size());
        size.ok() && (size->width > kImageSynthMaxSize || size->height > kImageSynthMaxSize))
        arg_error(cmd, pointer,
                  std::format("'{}' is {} x {} pixels; a side may be at most {}.", in.rel, size->width, size->height,
                              kImageSynthMaxSize),
                  "Make a smaller copy of it, or cut the area you want.");
    auto img = decode_image(reinterpret_cast<const std::uint8_t*>(bytes->data()), bytes->size(),
                            assets_detail::project_import_limits_or_default(projectDir), in.rel);
    if (!img.ok()) arg_error(cmd, pointer, img.error().message, img.error().hint);
    in.image = std::move(*img);
    return in;
}

// Pixel art keeps its colours: `exact` says so, else the style guide, else a picture of few colours.
bool exact_of(const std::string& projectDir, const Json& a, const Image& img) {
    if (a.contains("exact") && !a["exact"].is_null()) return arg_bool(a, "exact", false);
    if (load_style_guide(projectDir).guide.pixelArt.value_or(false)) return true;
    std::unordered_set<std::uint32_t> colours;
    for (std::size_t i = 0; i + 3 < img.rgba.size() && colours.size() <= kExactColours; i += 4)
        colours.insert(std::uint32_t(img.rgba[i]) | std::uint32_t(img.rgba[i + 1]) << 8 |
                       std::uint32_t(img.rgba[i + 2]) << 16 | std::uint32_t(img.rgba[i + 3]) << 24);
    return colours.size() <= kExactColours;
}

// `out` must be a PNG under assets/ that is not the input, and either new, made by this command, or given up with `overwrite`.
void check_out(const std::string& projectDir, const Json& a, const char* cmd, const std::string& outRel,
               const std::string& inputRel) {
    if (to_lower(outRel) == to_lower(inputRel))
        arg_error(cmd, "/out", "`out` is the picture being read, which the result would replace.",
                  "Give another file, so that the result can be made again from the original.");
    check_write_target(projectDir, outRel, cmd, "out");
    assets_detail::require_usable_manifest(projectDir);
    auto path = resolve_project_path(projectDir, outRel);
    if (!path.ok()) fail("invalid_argument", path.error().message, path.error().hint);
    std::error_code ec;
    if (arg_bool(a, "overwrite", false) || !stdfs::exists(*path, ec)) return;
    assets_detail::ProjectRootGuard root(projectDir);
    const Json entry = assets::entry(outRel);
    if (entry.is_object() && entry.contains("provenance") &&
        entry["provenance"].value("provider", std::string()) == std::string("factoria ") + cmd)
        return;
    fail("exists", "'" + outRel + "' already exists and was not made by " + cmd + ".",
         "Pass overwrite: true to replace it, or give another path in `out`.");
}

// Writes the picture with its recipe and records it in assets.json; the licence, author and `ai` mark of the input go with it.
// The caller holds the ProjectRootGuard the recipe was made under.
void write_result(const std::string& projectDir, const char* cmd, const std::string& outRel,
                  const std::string& inputRel, const Image& img, const Json& recipe) {
    std::string err;
    if (!assets_detail::write_png_with_recipe(assets_detail::project_write_file(projectDir, outRel), encode_png(img),
                                              recipe, &err))
        fail("failed", "Cannot write '" + outRel + "': " + err, "Check that the folder is writable.");
    const Json source = assets::entry(inputRel);
    auto updated = assets::update_entry(outRel, [&](Json& e) {
        e.erase("analysis");
        e.erase("sheet");  // the frames of the picture this one replaces
        Json prov = Json::object({{"origin", "generated"},
                                  {"ai", false},
                                  {"provider", std::string("factoria ") + cmd},
                                  {"kind", "image"},
                                  {"source", inputRel},
                                  {"date", assets::today()},
                                  {"recipe", recipe}});
        if (source.is_object() && source.contains("provenance") && source["provenance"].is_object())
            for (const char* key : {"ai", "license", "author"})
                if (source["provenance"].contains(key)) prov[key] = source["provenance"][key];
        e["provenance"] = prov;
    });
    if (!updated.ok())
        fail("failed", "The picture was written, but assets.json was not updated: " + updated.error().message,
             updated.error().hint);
    assets_detail::embed_recorded_source(projectDir, outRel);
}

Json check_json(const TileSeamReport& r) {
    int mismatched = 0, worst = 0;
    for (const TileSeam& s : r.bad) mismatched += s.mismatched, worst = std::max(worst, s.worst);
    return Json::object({{"seamless", r.seamless()},
                         {"tolerance", r.tolerance},
                         {"interior", std::round(r.interior * 100.0) / 100.0},
                         {"pixelPairs", r.pixelPairs},
                         {"mismatched", mismatched},
                         {"worst", worst}});
}

// Writes a picture to look at; returns its path, empty when it cannot be written.
std::string write_preview(const std::string& projectDir, const std::string& rel, const Image& img) {
    auto path = resolve_project_path(projectDir, rel);
    if (!path.ok()) return {};
    const auto png = encode_png(img);
    if (!tooling_detail::write_file(*path, std::string_view(reinterpret_cast<const char*>(png.data()), png.size()),
                                    nullptr))
        return {};
    return rel;
}

// The result 3 x 3 times in .factoria/previews/, so the repeat can be looked at; small pictures are magnified.
std::string write_repeat_preview(const std::string& projectDir, const std::string& outRel, const Image& img,
                                 const TileSeamReport& report) {
    Image one = img;
    const int side = std::max(img.width, img.height);
    if (side > kPreviewTile)
        one = resize_image(img, std::max(1, img.width * kPreviewTile / side),
                           std::max(1, img.height * kPreviewTile / side));
    const int scale = std::clamp(768 / (3 * std::max(one.width, one.height)), 1, 8);
    const Image preview = tile_check_preview(one, one.width, one.height, 0, report, scale);
    return write_preview(projectDir, ".factoria/previews/" + outRel + ".repeat.png", preview);
}

// A reduced copy of a picture too large to send back whole; empty when it is small enough.
std::string write_small_preview(const std::string& projectDir, const std::string& outRel, const Image& img) {
    const int side = std::max(img.width, img.height);
    if (side <= kPreviewSide) return {};
    return write_preview(
        projectDir, ".factoria/previews/" + outRel + ".small.png",
        resize_image(img, std::max(1, img.width * kPreviewSide / side), std::max(1, img.height * kPreviewSide / side)));
}

void add_picture(Json& out, const std::string& projectDir, const std::string& rel) {
    if (auto path = resolve_project_path(projectDir, rel); path.ok())
        out["$image"] = Json::object({{"path", fs::path_to_utf8(*path)}, {"mimeType", "image/png"}});
}

// A failed synthesis: nothing was written.
[[noreturn]] void synth_failed(const Error& e) {
    fail(command_cancelled() ? "cancelled" : "invalid_argument", e.message, e.hint);
}

void add_check_and_picture(Json& out, const std::string& projectDir, const std::string& outRel, const Image& img,
                           bool exact) {
    const TileSeamReport r = check_tile_opposites(img, img.width, img.height, -1, exact);
    out["seamCheck"] = check_json(r);
    const std::string preview = write_repeat_preview(projectDir, outRel, img, r);
    if (preview.empty()) {
        add_picture(out, projectDir, outRel);
        return;
    }
    out["preview"] = preview;
    add_picture(out, projectDir, preview);
}

Json image_make_seamless(const std::string& projectDir, const Json& a) {
    const char* cmd = kSeamless;
    check_arg_keys(cmd, a, "", {"path", "out", "overlap", "seed", "exact", "overwrite"});
    ImageSeamlessOptions options;
    options.overlap = pixels_arg(a, cmd, "overlap");
    options.seed = seed_arg(a, cmd);
    const Input in = read_input(projectDir, a, cmd, "path");
    const std::string outRel = assets_detail::make_seamless_out(in.rel, arg_string(a, "out", false));
    check_out(projectDir, a, cmd, outRel, in.rel);
    options.exact = exact_of(projectDir, a, in.image);

    auto made = make_seamless(in.image, options);
    if (!made.ok()) synth_failed(made.error());
    {
        assets_detail::ProjectRootGuard root(projectDir);
        const Json recipeArgs =
            assets_detail::recipe_args(a, {{"path", in.rel}, {"out", outRel}, {"exact", options.exact}});
        write_result(projectDir, cmd, outRel, in.rel, made->image,
                     assets_detail::make_recipe(projectDir, kSeamless, recipeArgs, {in.rel}));
    }

    const TileSeamReport before = check_tile_opposites(in.image, in.image.width, in.image.height, -1, options.exact);
    Json out = Json::object({{"path", in.rel},
                             {"out", outRel},
                             {"width", made->image.width},
                             {"height", made->image.height},
                             {"seed", options.seed},
                             {"exact", options.exact},
                             {"edgeAdjusted", made->edgeAdjusted},
                             {"before", check_json(before)}});
    add_check_and_picture(out, projectDir, outRel, made->image, options.exact);
    if (!made->warnings.empty()) out["warnings"] = made->warnings;
    out["nextSteps"] = Json::array(
        {"Look at the 3 x 3 repeat in this result: the check compares the edge pixels only. A repeating feature or a "
         "visible cut is improved with another `seed` or a bigger `overlap`.",
         "Use '" + outRel + "' as a repeating texture; image.synthesize makes a larger one that repeats less often."});
    return out;
}

Json image_synthesize(const std::string& projectDir, const Json& a) {
    const char* cmd = kSynthesize;
    check_arg_keys(cmd, a, "", {"example", "size", "out", "seed", "patch", "overlap", "tile", "exact", "overwrite"});
    ImageSynthesizeOptions options;
    size_arg(a, options.width, options.height);
    options.patch = pixels_arg(a, cmd, "patch");
    options.overlap = pixels_arg(a, cmd, "overlap");
    options.seed = seed_arg(a, cmd);
    options.tile = arg_bool(a, "tile", false);
    const std::string outRel = assets_detail::checked_assets_png(arg_string(a, "out", true), cmd, "picture",
                                                                 "assets/textures/stone-large.png");
    const Input in = read_input(projectDir, a, cmd, "example");
    check_out(projectDir, a, cmd, outRel, in.rel);
    const ImportLimits limits = assets_detail::project_import_limits_or_default(projectDir);
    if (auto fits = check_image_size(limits, options.width, options.height, outRel); !fits.ok())
        arg_error(cmd, "/size", fits.error().message, fits.error().hint);
    options.exact = exact_of(projectDir, a, in.image);

    auto made = synthesize_image(in.image, options);
    if (!made.ok()) synth_failed(made.error());
    {
        assets_detail::ProjectRootGuard root(projectDir);
        const Json recipeArgs =
            assets_detail::recipe_args(a, {{"example", in.rel}, {"out", outRel}, {"exact", options.exact}});
        write_result(projectDir, cmd, outRel, in.rel, made->image,
                     assets_detail::make_recipe(projectDir, kSynthesize, recipeArgs, {in.rel}));
    }

    Json out = Json::object({{"example", in.rel},
                             {"out", outRel},
                             {"width", made->image.width},
                             {"height", made->image.height},
                             {"seed", options.seed},
                             {"exact", options.exact},
                             {"tile", options.tile}});
    if (options.tile) {
        out["edgeAdjusted"] = made->edgeAdjusted;
        add_check_and_picture(out, projectDir, outRel, made->image, options.exact);
    } else {
        const std::string preview = write_small_preview(projectDir, outRel, made->image);
        if (!preview.empty()) out["preview"] = preview;
        add_picture(out, projectDir, preview.empty() ? outRel : preview);
    }
    if (!made->warnings.empty()) out["warnings"] = made->warnings;
    out["nextSteps"] = Json::array(
        {"Look at the picture: a feature of the example that shows up again and again is reduced with another `seed` "
         "or a bigger `patch`; broken shapes are kept whole with a bigger `patch`.",
         options.tile ? "Use '" + outRel + "' as a repeating texture."
                      : "Use '" + outRel + "'; pass \"tile\": true if it has to repeat."});
    return out;
}

}  // namespace

}  // namespace fa::imgedit

namespace fa::assets_detail {

std::string make_seamless_out(const std::string& path, const std::string& out) {
    std::string given = out;
    if (given.empty()) given = path.substr(0, path.size() - fs::extension(path).size()) + "-seamless.png";
    return checked_assets_png(given, "image.make_seamless", "picture", "assets/textures/stone-seamless.png");
}

}  // namespace fa::assets_detail

namespace fa::imgedit {

void register_synth_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo seamless;
    seamless.name = kSeamless;
    seamless.category = "assets";
    seamless.readOnly = false;
    seamless.summary = "Make a picture tile: a new PNG of the same size whose opposite edges join, cut from the "
                       "picture's own pixels and verified with the seam check.";
    seamless.description =
        "Reads a picture (PNG, JPG, TGA or BMP, sides 8 to 4096) and writes one of the same size that repeats without "
        "a seam: it is shifted by half, pieces of the original are laid over where the old edges meet and each is cut "
        "along the path where it differs least. The result says `seamCheck` (and `before`), and `$image` shows it "
        "repeated 3 x 3. A picture that already passes is copied unchanged. Example: "
        "{\"path\":\"assets/textures/stone.png\"}." FA_COMMAND_DETAILS
        "Pixels are copied, not blended. If some facing edge pixels still differ by more than the check's tolerance, "
        "the right column or bottom row is mixed towards the facing pixel, only as far as needed (`edgeAdjusted` "
        "counts them). With exact colours (pixel art: `exact`, else the style guide's pixelArt, else a picture of at "
        "most 64 colours) nothing is mixed: those pixels are copies, so the result only has colours of the original. "
        "Cuts hide edges, not a change of light across the picture: `warnings` says so when the sides differ. The same "
        "picture, arguments and seed give the same bytes on every platform. The recipe is recorded in assets.json and "
        "in the PNG, so assets.regenerate makes it again after the original changes. `out` must be under assets/ and "
        "is replaced only if this command made it or `overwrite` is true.";
    seamless.inputSchema = Json::parse(R"({"type":"object","required":["path"],"properties":{
      "path":{"type":"string","x-fa-path":"read","description":"The picture to make tile, project-relative: PNG, JPG, TGA or BMP, each side 8 to 4096 pixels."},
      "out":{"type":"string","description":"The PNG to write, under assets/. Default: the name of `path` with -seamless.png."},
      "overlap":{"type":"integer","minimum":1,"description":"How far, in pixels, a cut may wander from the edge of a piece. Default: chosen from the size; a bigger one hides more and makes bigger pieces."},
      "seed":{"type":"integer","minimum":0,"default":0,"description":"Chooses among pieces that fit about equally well: another seed gives another result."},
      "exact":{"type":"boolean","description":"Exact colours (pixel art): never mix pixels, and the seam check demands equal facing pixels. Default: true with style.pixelArt or a picture of at most 64 colours."},
      "overwrite":{"type":"boolean","default":false,"description":"Replace an `out` that this command did not make."}}})");
    add_image_command(
        registry, seamless, [projectDir](const Json& args) { return image_make_seamless(projectDir, args); }, false);

    CommandInfo synth;
    synth.name = kSynthesize;
    synth.category = "assets";
    synth.readOnly = false;
    synth.summary = "Make a larger texture that looks like a small example, without visible repetition, optionally "
                    "tileable.";
    synth.description =
        "Writes a picture of any size (8 to 4096 a side) that looks like `example`: square pieces of the example are "
        "laid side by side, each chosen to agree with its neighbours and cut along the path where they differ least. "
        "Pixels are copied from the example, so the palette and the transparency are kept. With `tile` the result also "
        "repeats without a seam and reports `seamCheck` (a few edge pixels may then be mixed). Example: {\"example\":"
        "\"assets/textures/stone.png\",\"size\":1024,\"out\":\"assets/textures/stone-large.png\"}." FA_COMMAND_DETAILS
        "`patch` is the side of the pieces: it should hold the largest shape of the example (a brick, a stone); the "
        "default is a quarter of its shorter side, 8 to 96. `overlap` is how much neighbouring pieces share, a quarter "
        "of the patch by default. With `tile`, facing edge pixels that still differ too much are mixed (or, with exact "
        "colours, copied) as in image.make_seamless and counted in `edgeAdjusted`. The same example, arguments and "
        "seed give the same bytes on every platform. The recipe is recorded in assets.json and in the PNG "
        "(assets.regenerate). `out` must be under assets/ and is replaced only if this command made it or `overwrite` "
        "is true.";
    synth.inputSchema = Json::parse(R"({"type":"object","required":["example","size","out"],"properties":{
      "example":{"type":"string","x-fa-path":"read","description":"The picture to learn from, project-relative: PNG, JPG, TGA or BMP, each side 8 to 4096 pixels."},
      "size":{"description":"Size of the result: a side (1024 is 1024 x 1024) or [width, height], each 8 to 4096."},
      "out":{"type":"string","description":"The PNG to write, under assets/."},
      "seed":{"type":"integer","minimum":0,"default":0,"description":"The same seed gives the same picture; another seed another arrangement."},
      "patch":{"type":"integer","minimum":4,"maximum":512,"description":"Side in pixels of the pieces copied from the example. Default: a quarter of its shorter side, 8 to 96; more when a large result would take over 100,000 pieces."},
      "overlap":{"type":"integer","minimum":1,"description":"Pixels neighbouring pieces share, where the cut runs; at most half the patch. Default: a quarter of the patch."},
      "tile":{"type":"boolean","default":false,"description":"The result also repeats without a seam."},
      "exact":{"type":"boolean","description":"Exact colours (pixel art): with `tile`, never mix pixels at the edges. Default: true with style.pixelArt or an example of at most 64 colours."},
      "overwrite":{"type":"boolean","default":false,"description":"Replace an `out` that this command did not make."}}})");
    add_image_command(
        registry, synth, [projectDir](const Json& args) { return image_synthesize(projectDir, args); }, false);
}

}  // namespace fa::imgedit
