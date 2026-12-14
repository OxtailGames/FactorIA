// sprite.generators, sprite.generate and sprite.restore (docs/assets/ASSETS_SPRITES.md): small pixel-art pictures drawn by our own
// generators (creature, fish, ship, plant, face) from a seed. The families are in sprite_gen_*.cpp behind the table of
// sprite_gen_internal.h; this file is the commands: the arguments, the files, the recipe, the variants and the undo.
#include <algorithm>
#include <array>
#include <cstdint>
#include <format>
#include <system_error>

#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/image.h"
#include "fa/core/strings.h"
#include "fa/tooling/review.h"
#include "sprite_gen_internal.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr const char* kGenerate = "sprite.generate";
constexpr const char* kRestore = "sprite.restore";
constexpr int kMinVariants = 2;
constexpr int kMaxVariants = 16;
constexpr int kMaxScale = 8;
constexpr int kMaxSide = 1024;                      // pixels of the written picture, after `scale`
constexpr std::uintmax_t kMaxUndoBytes = 4u << 20;  // a replaced picture bigger than this cannot travel in the undo
constexpr const char* kCandidatesDropDir = ".factoria/assets/candidates";

Json props_of(std::initializer_list<std::pair<const char*, Json>> props) {
    Json p = Json::object();
    for (const auto& [k, v] : props) p[k] = v;
    return p;
}
Json str(const char* what) { return Json::object({{"type", "string"}, {"description", what}}); }
Json boolean(const char* what, bool def) {
    return Json::object({{"type", "boolean"}, {"default", def}, {"description", what}});
}
Json object_arg(const char* what) { return Json::object({{"type", "object"}, {"description", what}}); }
Json integer(const char* what, std::int64_t min, std::int64_t max, std::int64_t def) {
    return Json::object(
        {{"type", "integer"}, {"minimum", min}, {"maximum", max}, {"default", def}, {"description", what}});
}

// The schema fills in a `default` before the command runs, and `seed` and `count` are checked against `seeds` by whether they were
// GIVEN, so these two carry none in their schema (the descriptions say the default).
Json no_default(Json schema) {
    schema.erase("default");
    return schema;
}

// The integer `key` of `a` (null/absent = `def`) in min..max, else an argument error naming its JSON pointer.
std::int64_t int_arg(const Json& a, const char* key, std::int64_t def, std::int64_t min, std::int64_t max) {
    const auto it = a.find(key);
    if (it == a.end() || it->is_null()) return def;
    if (!it->is_number_integer())
        arg_error(kGenerate, std::string("/") + key, std::format("`{}` must be a whole number.", key),
                  std::format("Pass a number from {} to {}.", min, max));
    const std::int64_t v = it->get<std::int64_t>();
    if (v < min || v > max)
        arg_error(kGenerate, std::string("/") + key, std::format("`{}` is {}, outside {}..{}.", key, v, min, max),
                  std::format("Pass a number from {} to {}.", min, max));
    return v;
}

std::string hex_of(const std::array<std::uint8_t, 3>& rgb) {
    static const char* const digits = "0123456789abcdef";
    std::string s = "#";
    for (std::uint8_t c : rgb) {
        s += digits[c >> 4];
        s += digits[c & 15];
    }
    return s;
}

struct Request {
    const SpriteFamily* family = nullptr;
    Json params;  // resolved
    std::string rel;
    std::vector<std::uint32_t> seeds;  // one for a picture, 2..16 for the variants
    bool variants = false;
    int scale = 1;
    int width = 0, height = 0;  // of the written picture
    bool overwrite = false;
    std::string author;
    int recipeVersion = 0;  // the generatorVersion of a recipe being run again (0: none given)
};

Request read_request(const Json& a) {
    check_arg_keys(
        kGenerate, a, "",
        {"kind", "seed", "seeds", "params", "count", "out", "scale", "overwrite", "author", "generatorVersion"});
    Request r;
    if (!a.contains("kind") || !a["kind"].is_string())
        arg_error(kGenerate, "/kind", "`kind` is required: the family to draw.",
                  "One of: " + join(sprite_family_ids(), ", ") + " (sprite.generators lists them).");
    const std::string kind = a["kind"].get<std::string>();
    r.family = find_sprite_family(kind);
    if (!r.family)
        arg_error(kGenerate, "/kind", std::format("unknown kind '{}'.", kind),
                  did_you_mean(kind, sprite_family_ids()) + " Kinds: " + join(sprite_family_ids(), ", ") + ".");
    if (!a.contains("out") || !a["out"].is_string())
        arg_error(kGenerate, "/out", "`out` is required: where to write the picture.",
                  "Use a project path under assets/ ending in .png, such as \"assets/sprites/slime.png\".");
    r.rel = checked_assets_png(a["out"].get<std::string>(), kGenerate, "picture", "assets/sprites/slime.png");

    // The seeds and the count contradict each other or not, before anything is drawn.
    const bool hasSeeds = a.contains("seeds") && !a["seeds"].is_null();
    const bool hasCount = a.contains("count") && !a["count"].is_null();
    const std::int64_t count = int_arg(a, "count", 1, 1, kMaxVariants);
    if (hasSeeds) {
        if (!a["seeds"].is_array())
            arg_error(kGenerate, "/seeds", "`seeds` must be a list of whole numbers.",
                      std::format("For example [3, 7, 12] ({} to {} of them).", kMinVariants, kMaxVariants));
        if (a.contains("seed") && !a["seed"].is_null())
            arg_error(kGenerate, "/seeds", "`seed` and `seeds` are both given.",
                      "Use `seeds` for a list of variants, or `seed` (with `count`) to count up from one seed.");
        const std::size_t n = a["seeds"].size();
        if (n < std::size_t(kMinVariants) || n > std::size_t(kMaxVariants))
            arg_error(kGenerate, "/seeds",
                      std::format("`seeds` has {} entries; a sheet of variants takes {} to {}.", n, kMinVariants,
                                  kMaxVariants),
                      "For one picture use `seed`.");
        if (hasCount && count != std::int64_t(n))
            arg_error(kGenerate, "/count", std::format("`count` is {} but `seeds` has {} entries.", count, n),
                      "Leave `count` out when you give `seeds`, or make them agree.");
        for (std::size_t i = 0; i < n; ++i) {
            const Json& s = a["seeds"][i];
            if (!s.is_number_integer() || s.get<std::int64_t>() < 0 || s.get<std::int64_t>() > 4294967295LL)
                arg_error(kGenerate, "/seeds/" + std::to_string(i), "a seed is a whole number from 0 to 4294967295.",
                          "Pass for example 1, 2, 3.");
            r.seeds.push_back(std::uint32_t(s.get<std::int64_t>()));
        }
        r.variants = true;
    } else {
        const std::int64_t seed = int_arg(a, "seed", 1, 0, 4294967295LL);
        if (count == 1) {
            r.seeds.push_back(std::uint32_t(seed));
        } else {
            if (count < kMinVariants)
                arg_error(kGenerate, "/count", "`count` must be 1 (one picture) or from 2 to 16 (variants).", "");
            for (std::int64_t i = 0; i < count; ++i)
                r.seeds.push_back(std::uint32_t(std::uint64_t(seed) + std::uint64_t(i)));
            r.variants = true;
        }
    }
    r.params = sprite_resolve_params(kGenerate, *r.family, a.contains("params") ? a["params"] : Json());
    r.scale = int(int_arg(a, "scale", 1, 1, kMaxScale));
    SpriteInput in;
    in.params = r.params;
    int w = 0, h = 0;
    r.family->dimensions(in, w, h);
    r.width = w * r.scale;
    r.height = h * r.scale;
    if (std::max(r.width, r.height) > kMaxSide)
        arg_error(
            kGenerate, "/scale",
            std::format("the picture would be {}x{} pixels; the most is {} on a side.", r.width, r.height, kMaxSide),
            "Lower `scale` (the picture is " + std::to_string(w) + "x" + std::to_string(h) + " before it).");
    if (a.contains("overwrite") && !a["overwrite"].is_null() && !a["overwrite"].is_boolean())
        arg_error(kGenerate, "/overwrite", "`overwrite` must be true or false.", "");
    r.overwrite = a.value("overwrite", false);
    if (a.contains("author") && !a["author"].is_null() && !a["author"].is_string())
        arg_error(kGenerate, "/author", "`author` must be text.", "");
    if (a.contains("generatorVersion") && !a["generatorVersion"].is_null()) {
        if (!a["generatorVersion"].is_number_integer())
            arg_error(kGenerate, "/generatorVersion", "must be a whole number.", "Leave it out: a recipe records it.");
        r.recipeVersion = int(std::clamp<std::int64_t>(a["generatorVersion"].get<std::int64_t>(), 0, 1000000));
    }
    r.author = a.contains("author") && a["author"].is_string() ? a["author"].get<std::string>() : std::string();
    return r;
}

// What the PNG of `request` is for seed `seed`: the picture, its palette and its bytes.
struct Drawn {
    Image image;
    std::vector<std::string> palette;
    std::vector<std::uint8_t> png;
};

Drawn draw(const Request& r, std::uint32_t seed) {
    const SpriteMade made = sprite_make(*r.family, r.params, seed);
    Drawn d;
    d.image = sprite_render(made, r.scale);
    // only the colours the picture uses, in palette order
    std::vector<bool> used(made.palette.entries.size(), false);
    for (int v : made.grid.v)
        if (v >= 0 && std::size_t(v) < used.size()) used[std::size_t(v)] = true;
    for (std::size_t i = 0; i < used.size(); ++i)
        if (used[i]) d.palette.push_back(hex_of(made.palette.entries[i].rgb));
    d.png = encode_png(d.image);
    return d;
}

// The recipe of the picture made from `seed` at `rel`: always one picture (no count, no seeds) with its seed written out, so
// assets.regenerate (and a pick of a variant) makes the same bytes again.
Json recipe_of_seed(const std::string& projectDir, const Request& r, std::uint32_t seed) {
    Json args = Json::object({{"kind", r.family->id},
                              {"seed", seed},
                              {"params", r.params},
                              {"out", r.rel},
                              {"generatorVersion", r.family->version}});
    if (r.scale != 1) args["scale"] = r.scale;
    if (!r.author.empty()) args["author"] = r.author;
    return make_recipe(projectDir, kGenerate, args, {});
}

Json provenance_of(const std::string& projectDir, const Request& r, std::uint32_t seed) {
    return Json::object(
        {{"origin", "original"},
         {"ai", false},
         {"kind", "sprite"},
         {"provider", std::string("factoria ") + kGenerate},
         {"seed", seed},
         {"license", "CC0-1.0"},
         {"author", r.author},
         {"notes", std::format("Procedural {} sprite from sprite.generate; the same kind, params and seed give "
                               "the same picture.",
                               r.family->id)},
         {"date", assets::today()},
         {"recipe", recipe_of_seed(projectDir, r, seed)}});
}

// Writes `png` to `rel` and records `provenance` in assets.json (and in the file).
void write_sprite(const std::string& projectDir, const std::string& rel, std::vector<std::uint8_t> png,
                  const Json& provenance) {
    std::string err;
    if (!write_png_with_recipe(project_write_file(projectDir, rel), std::move(png), provenance.value("recipe", Json()),
                               &err))
        fail("failed", err, "Check that the folder is writable and the file is not open elsewhere.");
    ProjectRootGuard root(projectDir);
    auto r = assets::update_entry(rel, [&](Json& e) {
        e.erase("analysis");
        e.erase("sheet");
        e["provenance"] = provenance;
    });
    if (!r.ok())
        fail("failed", "'" + rel + "' was written, but assets.json was not updated: " + r.error().message,
             r.error().hint);
    embed_recorded_source(projectDir, rel);
}

// The provenance assets.json holds for `rel` now (null when none).
Json provenance_now(const std::string& projectDir, const std::string& rel) {
    ProjectRootGuard root(projectDir);
    const Json m = assets::manifest();
    const auto listed = m.find("assets");
    if (listed == m.end() || !listed->is_object()) return nullptr;
    const auto entry = listed->find(rel);
    if (entry == listed->end() || !entry->is_object()) return nullptr;
    const auto prov = entry->find("provenance");
    return prov != entry->end() && prov->is_object() ? *prov : Json(nullptr);
}

Json result_of(const Request& r, std::uint32_t seed, const Drawn& d) {
    return Json::object({{"kind", r.family->id},
                         {"seed", seed},
                         {"params", r.params},
                         {"width", d.image.width},
                         {"height", d.image.height},
                         {"palette", d.palette}});
}

Json generate_one(const std::string& projectDir, const Request& r) {
    const stdfs::path abs = project_write_file(projectDir, r.rel);
    require_usable_manifest(projectDir);
    std::error_code ec;
    const bool existed = stdfs::exists(abs, ec);
    Json before = nullptr;  // the previous picture as base64, for the undo
    if (existed) {
        if (!r.overwrite)
            fail("exists", std::format("sprite.generate /out: '{}' already exists.", r.rel),
                 "Pass overwrite:true to replace it (the answer's `undo` puts the old picture back), or choose another "
                 "path.");
        const std::uintmax_t size = stdfs::file_size(abs, ec);
        if (ec || size > kMaxUndoBytes)
            fail("invalid_argument",
                 std::format(
                     "'{}' is larger than {} bytes (or unreadable), so sprite.restore could not give it back on undo.",
                     r.rel, kMaxUndoBytes),
                 "Move or delete the file first, or write to another path.");
        const auto old = tooling_detail::read_file(abs);
        if (!old)
            fail("failed", std::format("Cannot read '{}' to keep it for the undo.", r.rel),
                 "Close it where it is open.");
        before = base64_encode(old->data(), old->size());
    }
    const Json previous = provenance_now(projectDir, r.rel);
    const std::uint32_t seed = r.seeds.front();
    Drawn d = draw(r, seed);
    const Json provenance = provenance_of(projectDir, r, seed);
    write_sprite(projectDir, r.rel, d.png, provenance);
    Json out = result_of(r, seed, d);
    out["path"] = r.rel;
    out["bytes"] = static_cast<std::int64_t>(stdfs::file_size(abs, ec));
    out["provenance"] = provenance;
    out["undo"] = Json::object(
        {{"command", kRestore}, {"args", Json::object({{"path", r.rel}, {"png", before}, {"provenance", previous}})}});
    if (r.recipeVersion != 0 && r.recipeVersion != r.family->version)
        out["warnings"] = Json::array(
            {std::format("The recipe was made with version {} of the {} generator and this engine draws version {}: "
                         "the picture is not the one the recipe first made.",
                         r.recipeVersion, r.family->id, r.family->version)});
    out["nextSteps"] =
        Json::array({"Look at the picture (assets.inspect or image.view of the path). Another `seed` draws another "
                     "one; `count` 2..16 makes "
                     "variants on a review sheet for a person to choose from.",
                     "assets.regenerate {\"path\":\"" + r.rel + "\"} draws it again from the recipe in assets.json."});
    return out;
}

std::vector<std::string> candidate_files(const std::string& slot, int count) {
    std::vector<std::string> out;
    const std::string dir = fs::parent(slot);
    for (int n = 1; n <= count; ++n)
        out.push_back((dir.empty() ? std::string() : dir + "/") + fs::stem(slot) + ".candidate-" + std::to_string(n) +
                      fs::extension(slot));
    return out;
}

Json generate_variants(const std::string& projectDir, const Request& r) {
    const int count = int(r.seeds.size());
    const std::vector<std::string> paths = candidate_files(r.rel, count);
    require_usable_manifest(projectDir);
    // Everything that can be refused is refused before a picture is drawn.
    Json meta = Json::object({{"kind", kReviewAssetCandidatesKind},
                              {"slot", r.rel},
                              {"command", kGenerate},
                              {"count", count},
                              {"candidates", paths},
                              {"overwrite", r.overwrite},
                              {"estimatedCostUsd", nullptr},
                              {"sha256", Json::array()}});
    Json measured = meta;
    measured["sha256"] = std::vector<std::string>(std::size_t(count), std::string(64, '0'));
    if (measured.dump().size() > std::size_t(kReviewMetaMaxBytes))
        arg_error(kGenerate, "/out", std::format("'{}' is too long for a sheet of {} variants.", r.rel, count),
                  "Use a shorter path (folders and file name).");
    std::vector<std::string> taken;
    std::error_code ec;
    for (const std::string& p : paths)
        if (stdfs::exists(project_write_file(projectDir, p), ec)) taken.push_back(p);
    if (!taken.empty() && !r.overwrite)
        fail(
            "exists", std::format("sprite.generate /count: the candidate file(s) {} already exist.", join(taken, ", ")),
            "They are likely the variants of an earlier call: answer that sheet with assets.pick {\"slot\":\"" + r.rel +
                "\",\"n\":<the person's number>} first, or pass overwrite:true to make new ones in their place.");
    if (!r.overwrite && stdfs::exists(project_write_file(projectDir, r.rel), ec))
        fail("exists", std::format("sprite.generate /out: the slot '{}' already exists.", r.rel),
             "assets.pick would replace it: pass overwrite:true to make variants for it anyway, or choose another "
             "slot.");
    for (const std::string& p : paths)
        if (const std::string why = review_candidate_problem(projectDir, "image", p); !why.empty())
            fail("invalid_path",
                 std::format("sprite.generate /out: the variants of '{}' cannot be made: {}", r.rel, why),
                 "Use a slot under assets/, for example 'assets/sprites/slime.png'.");

    Json made = Json::array();
    std::vector<std::string> written;
    // A write that fails part way takes back the candidates already written (the file and its record), and the error says so.
    const auto take_back = [&] {
        std::string left;
        for (const std::string& p : written) {
            std::error_code rm;
            stdfs::remove(project_write_file(projectDir, p), rm);
            {
                ProjectRootGuard root(projectDir);
                (void)assets::update_entry(p, [](Json& e) { e.erase("provenance"); });
            }
            std::error_code ex;
            if (stdfs::exists(project_write_file(projectDir, p), ex)) left += (left.empty() ? "" : ", ") + p;
        }
        return left;
    };
    try {
        for (int i = 0; i < count; ++i) {
            const std::uint32_t seed = r.seeds[std::size_t(i)];
            Drawn d = draw(r, seed);
            Json provenance = provenance_of(
                projectDir, r, seed);  // the recipe writes the SLOT with this seed, as assets.pick keeps it
            provenance["candidate"] = Json::object({{"slot", r.rel}, {"n", i + 1}, {"count", count}});
            write_sprite(projectDir, paths[std::size_t(i)], d.png, provenance);
            written.push_back(paths[std::size_t(i)]);
            std::string digest;
            if (auto now = sha256_file_hex(project_write_file(projectDir, paths[std::size_t(i)]))) digest = *now;
            meta["sha256"].push_back(digest);
            made.push_back(
                Json::object({{"n", i + 1}, {"path", paths[std::size_t(i)]}, {"seed", seed}, {"palette", d.palette}}));
        }
    } catch (const CommandError& e) {
        const std::string left = take_back();
        throw CommandError(e.code,
                           std::format("sprite.generate: variant {} of {} failed: {} No sheet was made; {}",
                                       made.size() + 1, count, e.what(),
                                       left.empty() ? "the variants already written were deleted."
                                                    : "these files could not be deleted and are left: " + left + "."),
                           e.hint);
    }
    Json items = Json::array();
    for (const Json& c : made)
        items.push_back(Json::object({{"image", c["path"]},
                                      {"label", "seed " + std::to_string(c["seed"].get<std::uint32_t>())},
                                      {"candidate", true}}));
    const Json sheetArgs = Json::object({{"label", r.family->id + " " + fs::stem(r.rel)},
                                         {"items", items},
                                         {"dropDir", kCandidatesDropDir},
                                         {"meta", meta}});
    ReviewOutcome sheet = review_sheet(projectDir, sheetArgs);
    if (!sheet.ok)
        fail(sheet.code.empty() ? "failed" : sheet.code.c_str(),
             std::format("sprite.generate: the {} variants were made ({}), but their review sheet could not be: {}",
                         count, join(written, ", "), sheet.message),
             (sheet.hint.empty() ? "" : sheet.hint + " ") +
                 "The variants are kept with their provenance: call review.sheet with the "
                 "same items and meta, then assets.pick.");
    Json out = Json::object({{"kind", r.family->id},
                             {"slot", r.rel},
                             {"count", count},
                             {"params", r.params},
                             {"candidates", made},
                             {"sheet", sheet.value.value("sheet", std::string())},
                             {"sheetPicture", sheet.value.value("picture", Json::object())}});
    if (sheet.value.contains("warnings")) out["warnings"] = sheet.value["warnings"];
    out["nextSteps"] = Json::array(
        {"Show the sheet (the picture of this result) to the person and ask for ONE number from 1 to " +
             std::to_string(count) + ". Do not choose for them.",
         "Then call assets.pick {\"slot\":\"" + r.rel + "\",\"n\":<their number>}: that variant becomes " + r.rel +
             " with its provenance (assets.regenerate then draws the same picture), and the others move to " +
             kCandidatesDropDir + "/<sheet>/.",
         "Until then the variants are files under assets/ next to the slot (an export would ship them): pick before "
         "exporting. "
         "There is no undo for variants: they are candidates, not final files."});
    if (sheet.value.contains("$image")) out["$image"] = sheet.value["$image"];
    return out;
}

Json generate_command(const std::string& projectDir, const Json& a) {
    const Request r = read_request(a);
    return r.variants ? generate_variants(projectDir, r) : generate_one(projectDir, r);
}

Json generators_command() {
    Json kinds = Json::array();
    for (const SpriteFamily* f : sprite_families()) kinds.push_back(sprite_family_json(*f));
    return Json::object(
        {{"kinds", kinds},
         {"limits", Json::object({{"variants", Json::object({{"min", kMinVariants}, {"max", kMaxVariants}})},
                                  {"scale", Json::object({{"min", 1}, {"max", kMaxScale}})},
                                  {"maxSide", kMaxSide}})},
         {"nextSteps",
          Json::array(
              {"sprite.generate {\"kind\":\"creature\",\"seed\":7,\"out\":\"assets/sprites/slime.png\"} writes one "
               "picture; add \"count\":6 for six variants on a review sheet."})}});
}

Json restore_command(const std::string& projectDir, const Json& a) {
    check_arg_keys(kRestore, a, "", {"path", "png", "provenance"});
    if (!a.contains("path") || !a["path"].is_string())
        arg_error(kRestore, "/path", "`path` is required: the picture to put back.",
                  "Use the `undo` sprite.generate returned.");
    const std::string rel =
        checked_assets_png(a["path"].get<std::string>(), kRestore, "picture", "assets/sprites/slime.png");
    if (!a.contains("png"))
        fail("invalid_argument", "sprite.restore: give `png`, the previous file as base64, or null to delete the file.",
             "sprite.generate returns the call that undoes it as `undo`.");
    const Json& png = a["png"];
    if (!png.is_null() && !png.is_string())
        arg_error(kRestore, "/png", "must be base64 text or null.", "Pass the `png` the undo returned.");
    const Json pv = a.contains("provenance") ? a["provenance"] : Json(nullptr);
    if (!pv.is_null() && !pv.is_object())
        arg_error(kRestore, "/provenance", "must be an object or null.", "Pass the `provenance` the undo returned.");
    std::vector<unsigned char> bytes;
    if (png.is_string()) {
        bytes = base64_decode(png.get<std::string>());
        if (bytes.size() < 8 || bytes[1] != 'P' || bytes[2] != 'N' || bytes[3] != 'G')
            arg_error(kRestore, "/png", "is not the base64 of a PNG file.", "Pass the `png` the undo returned.");
    }
    const stdfs::path abs = project_write_file(projectDir, rel);
    require_usable_manifest(projectDir);
    std::error_code ec;
    Json current = nullptr;
    if (stdfs::exists(abs, ec)) {
        const std::uintmax_t size = stdfs::file_size(abs, ec);
        if (ec || size > kMaxUndoBytes)
            fail("invalid_argument",
                 std::format("'{}' is larger than {} bytes, so sprite.restore could not give it back on undo.", rel,
                             kMaxUndoBytes),
                 "Move or delete the file first.");
        const auto now = tooling_detail::read_file(abs);
        if (!now) fail("failed", std::format("Cannot read '{}'.", rel), "Close it where it is open.");
        current = base64_encode(now->data(), now->size());
    }
    bool deleted = false;
    if (png.is_null()) {
        stdfs::remove(abs, ec);
        if (ec)
            fail("failed", std::format("Cannot delete '{}': {}", rel, ec.message()),
                 "Check that the file is not open elsewhere.");
        deleted = true;
    } else {
        std::string err;
        if (!write_png_with_recipe(abs, std::vector<std::uint8_t>(bytes.begin(), bytes.end()), Json(), &err))
            fail("failed", std::format("Cannot write '{}': {}", rel, err), "Check that the folder is writable.");
    }
    Json previous = nullptr;
    {
        ProjectRootGuard root(projectDir);
        auto r = assets::update_entry(rel, [&](Json& e) {
            if (e.contains("provenance") && e["provenance"].is_object()) previous = e["provenance"];
            if (pv.is_object())
                e["provenance"] = pv;
            else
                e.erase("provenance");
        });
        if (!r.ok())
            fail("failed", "The picture was restored, but assets.json was not updated: " + r.error().message,
                 r.error().hint);
    }
    return Json::object(
        {{"path", rel},
         {"restored", !deleted},
         {"deleted", deleted},
         {"undo",
          Json::object({{"command", kRestore},
                        {"args", Json::object({{"path", rel}, {"png", current}, {"provenance", previous}})}})}});
}

}  // namespace

void register_sprite_commands(CommandRegistry& registry, const std::string& projectDir) {
    {
        CommandInfo info;
        info.name = "sprite.generators";
        info.category = "assets";
        info.readOnly = true;
        info.summary =
            "List the procedural sprite generators (creature, fish, ship, plant, face) with the parameters of each: "
            "type, range, default and what it does.";
        info.description =
            "sprite.generate draws a small pixel-art picture from a seed with our own generators. This returns, for "
            "each kind, what "
            "it draws and its `params` (name, type, min and max or the allowed values, default, what it does), and the "
            "limits of "
            "`count` (2..16 variants), `scale` (1..8) and the picture (1024 pixels a side). Pass any of the params in "
            "sprite.generate's `params`; the ones you leave out take the default. Takes no arguments. Example: {}";
        info.inputSchema =
            Json::object({{"type", "object"}, {"additionalProperties", false}, {"properties", Json::object()}});
        registry.add(info, [](const Json&) { return generators_command(); });
    }
    {
        CommandInfo info;
        info.name = kGenerate;
        info.category = "assets";
        info.readOnly = false;
        info.summary = "Draw a procedural pixel-art sprite (creature, fish, ship, plant or face) from a seed, or 2..16 "
                       "variants on a "
                       "review sheet to choose from.";
        info.description = "Draws a picture with one of our own generators (sprite.generators lists the kinds and "
                           "their params) and writes it "
                           "to `out` (a PNG under assets/) with its colours from generated ramps, shaded from one side "
                           "and outlined. Everything "
                           "is whole-number work seeded by `seed`, so the same kind, params and seed give the same PNG "
                           "bytes on every platform "
                           "(the colour ramps are the one float step, rounded to bytes). The call records a recipe "
                           "with the seed in assets.json, "
                           "so assets.regenerate draws it again; the provenance kind is \"sprite\" (original work, not "
                           "AI). The answer lists the "
                           "palette as hex colours and the `undo` (sprite.restore) that puts back the file it "
                           "replaced. With `count` 2..16 (or a "
                           "`seeds` list) it writes `<out>.candidate-<n>.png` next to the slot and a review sheet of "
                           "them (candidate:true): "
                           "show the sheet to the person, then assets.pick {slot, n} keeps one as `out` and "
                           "assets.regenerate then makes the "
                           "same picture; variants have no undo. Example: "
                           "{\"kind\":\"creature\",\"seed\":7,\"out\":\"assets/sprites/slime.png\","
                           "\"params\":{\"size\":16,\"colors\":2}}.";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"required", Json::array({"kind", "out"})},
             {"additionalProperties", false},
             {"properties",
              props_of(
                  {{"kind", str("What to draw: creature, fish, ship, plant or face (sprite.generators lists them).")},
                   {"out", str("Where to write the picture: a project path under assets/ ending in .png. With variants "
                               "this is the "
                               "slot: the variants go next to it as <name>.candidate-<n>.png.")},
                   {"seed", no_default(integer(
                                "Seeds the drawing (default 1): the same seed gives the same picture. With `count` "
                                "the variants use seed, seed+1, seed+2...",
                                0, std::int64_t(4294967295LL), 1))},
                   {"params",
                    object_arg("The kind's parameters (sprite.generators lists them); the others take their default.")},
                   {"count", no_default(integer(
                                 "How many variants: 1 (the default) writes `out`; 2..16 writes that many candidates "
                                 "and a review sheet for assets.pick.",
                                 1, kMaxVariants, 1))},
                   {"seeds",
                    Json::object(
                        {{"type", "array"},
                         {"items",
                          Json::object({{"type", "integer"}, {"minimum", 0}, {"maximum", std::int64_t(4294967295LL)}})},
                         {"minItems", kMinVariants},
                         {"maxItems", kMaxVariants},
                         {"description", "The seed of each variant, 2..16 of them, instead of `seed` and `count`."}})},
                   {"scale",
                    integer(
                        "Whole-number enlargement of the finished picture (nearest neighbour), so a 16 pixel sprite "
                        "can be written at 64. The picture may not pass 1024 pixels a side.",
                        1, kMaxScale, 1)},
                   {"generatorVersion",
                    no_default(integer("The version of the kind's generator that drew the picture, which the recipe "
                                       "records: when it differs from this engine's, the result warns that the "
                                       "picture will not be the same. Leave it out when you call.",
                                       1, 1000000, 1))},
                   {"overwrite", boolean("Replace a file that is already there.", false)},
                   {"author", str("Who is credited in the provenance (default: empty).")}})}});
        mark_paths(info.inputSchema, "write", {"out"});
        registry.add(info, [projectDir](const Json& args) {
            return generate_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    {
        CommandInfo info;
        info.name = kRestore;
        info.category = "assets";
        info.readOnly = false;
        info.summary = "Put a picture back as sprite.generate found it: the previous file, or no file. This is "
                       "sprite.generate's undo.";
        info.description = "Writes `png` (the previous file as base64) to `path`, or deletes the file when `png` is "
                           "null, and puts `provenance` "
                           "back in assets.json (null removes it). Returns the call that undoes this one as `undo`. "
                           "sprite.generate returns the "
                           "arguments to pass; you rarely write them by hand. Example: "
                           "{\"path\":\"assets/sprites/slime.png\",\"png\":null,"
                           "\"provenance\":null}.";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"required", Json::array({"path", "png"})},
             {"additionalProperties", false},
             {"properties",
              props_of({{"path", str("The picture, project-relative, under assets/ and ending in .png.")},
                        {"png", Json::object({{"type", Json::array({"string", "null"})},
                                              {"description",
                                               "The whole previous file as base64, or null to delete the file."}})},
                        {"provenance",
                         Json::object({{"type", Json::array({"object", "null"})},
                                       {"description",
                                        "The previous assets.json provenance of the file, or null for none."}})}})}});
        mark_paths(info.inputSchema, "write", {"path"});
        registry.add(info, [projectDir](const Json& args) {
            return restore_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    using namespace capability_sets;
    declare_command_capabilities(
        registry, {{"sprite.generators", reads()}, {kGenerate, writes_project()}, {kRestore, writes_project()}});
}

}  // namespace fa::assets_detail
