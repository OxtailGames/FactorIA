// kit.compose, kit.check and kit.random (docs/animation/ANIMATION_KITS.md): the commands of character kits (*.kit.json,
// engine/scene/include/fa/scene/character_kit.h), and kit.restore, the undo of kit.compose. kit.compose bakes a frames kit to one
// sprite sheet; `as: "prefab"` and the rig mode answer with an error that says they come later.
#include <algorithm>
#include <format>
#include <set>

#include "assets_anim3d_internal.h"
#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/command.h"
#include "fa/core/strings.h"
#include "fa/tooling/project_fs.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

Json props_of(std::initializer_list<std::pair<const char*, Json>> props) {
    Json p = Json::object();
    for (const auto& [k, v] : props) p[k] = v;
    return p;
}
Json str(const char* what) { return Json::object({{"type", "string"}, {"description", what}}); }
Json integer(const char* what) { return Json::object({{"type", "integer"}, {"description", what}}); }
Json boolean(const char* what, bool def) {
    return Json::object({{"type", "boolean"}, {"default", def}, {"description", what}});
}
Json map_of_strings(const char* what) {
    return Json::object(
        {{"type", "object"}, {"additionalProperties", Json::object({{"type", "string"}})}, {"description", what}});
}

[[noreturn]] void later(const char* command, const std::string& what) {
    throw CommandError("unavailable", std::string(command) + ": " + what + " is not available yet.",
                       "It arrives in a later package of the character kits. Today kit.compose bakes a kit of mode "
                       "\"frames\" with `as` \"sheet\" (docs/animation/ANIMATION_KITS.md, \"Commands\").");
}

constexpr std::uintmax_t kMaxUndoBytes = 8u << 20;  // the picture an undo carries (base64 in the result)

std::string kit_path_arg(const char* command, const Json& a, const char* key) {
    if (!a.contains(key) || !a[key].is_string() || a[key].get<std::string>().empty())
        arg_error(command, std::string("/") + key, "give the kit file, a project path ending in .kit.json.",
                  "Example: \"assets/kits/hero.kit.json\".");
    auto norm = fs::normalize_checked(a[key].get<std::string>());
    if (!norm.ok() || norm->empty() || !ends_with(to_lower(*norm), ".kit.json"))
        arg_error(command, std::string("/") + key,
                  "'" + a[key].get<std::string>() + "' is not a project path ending in .kit.json.",
                  "Example: \"assets/kits/hero.kit.json\".");
    return *norm;
}

std::shared_ptr<const KitDoc> read_kit(const char* command, const std::string& projectDir, const std::string& rel) {
    std::error_code ec;
    const stdfs::path file = project_file(projectDir, rel);
    if (!stdfs::is_regular_file(file, ec))
        fail("not_found", std::string(command) + ": '" + rel + "' does not exist.",
             "Write the kit (docs/animation/ANIMATION_KITS.md) or check the path with assets.list.");
    auto text = tooling_detail::read_file(file);
    if (!text) fail("failed", std::string(command) + ": '" + rel + "' cannot be read.", "Check its permissions.");
    auto json = parse_json(*text, rel);
    if (!json.ok()) fail("invalid_argument", json.error().message, json.error().hint);
    auto kit = parse_kit(*json, rel);
    if (!kit.ok())
        fail("invalid_argument", kit.error().message,
             kit.error().hint.empty() ? "kit.check lists every problem of the file." : kit.error().hint);
    return *kit;
}

Json appearance_json(const KitAppearance& app) {
    Json items = Json::object(), ramps = Json::object();
    for (const auto& [slot, item] : app.items) items[slot] = item;
    for (const auto& [slot, ramp] : app.ramps) ramps[slot] = ramp;
    return Json::object({{"items", items}, {"ramps", ramps}, {"seed", app.seed}});
}

Json layers_json(const KitResolved& resolved) {
    Json layers = Json::array();
    for (const KitLayer& l : resolved.layers)
        layers.push_back(Json::object({{"slot", l.slot}, {"item", l.item}, {"ramp", l.ramp}}));
    return layers;
}

std::uint64_t seed_arg(const char* command, const Json& a) {
    if (!a.contains("seed") || a["seed"].is_null()) return 0;
    if (!a["seed"].is_number_integer() || a["seed"].get<long long>() < 0)
        arg_error(command, "/seed", "must be an integer of 0 or more, got " + describe_json_value(a["seed"]) + ".",
                  "Example: {\"seed\":7}.");
    return a["seed"].get<std::uint64_t>();
}

std::vector<std::string> names_of_slots(const KitDoc& kit) {
    std::vector<std::string> v;
    for (const KitSlot& s : kit.slots) v.push_back(s.id);
    return v;
}

// The `items` and `ramps` arguments applied on `app`, each wrong entry an error with its pointer.
void apply_choices(const char* command, const KitDoc& kit, const Json& a, KitAppearance& app) {
    const std::vector<std::string> slots = names_of_slots(kit);
    for (const char* key : {"items", "ramps"}) {
        if (!a.contains(key) || a[key].is_null()) continue;
        if (!a[key].is_object())
            arg_error(command, std::string("/") + key,
                      "must be an object slot -> name, got " + describe_json_value(a[key]) + ".",
                      std::string("Example: {\"hair\":\"hair_short\"}."));
    }
    if (a.contains("items") && a["items"].is_object())
        for (const auto& [slot, v] : a["items"].items()) {
            const std::string ptr = "/items/" + slot;
            if (!kit.find_slot(slot))
                arg_error(command, ptr, "the kit has no slot '" + slot + "'.", did_you_mean(slot, slots));
            if (!v.is_string())
                arg_error(command, ptr, "must be an item id (or \"\" for nothing), got " + describe_json_value(v) + ".",
                          "");
            const std::string id = v.get<std::string>();
            if (!id.empty()) {
                const KitItem* item = kit.find_item(id);
                std::vector<std::string> ids;
                for (const KitItem* i : kit.items_of(slot)) ids.push_back(i->id);
                if (!item || item->slot != slot)
                    arg_error(command, ptr, "'" + id + "' is not an item of slot '" + slot + "'.",
                              did_you_mean(id, ids) + " Items of '" + slot + "': " + join(ids, ", ") + ".");
            }
            if (app.items[slot] != id) app.ramps.erase(slot);  // the ramp belonged to the item it replaces
            app.items[slot] = id;
        }
    if (a.contains("ramps") && a["ramps"].is_object())
        for (const auto& [slot, v] : a["ramps"].items()) {
            const std::string ptr = "/ramps/" + slot;
            if (!kit.find_slot(slot))
                arg_error(command, ptr, "the kit has no slot '" + slot + "'.", did_you_mean(slot, slots));
            if (!v.is_string())
                arg_error(command, ptr,
                          "must be a ramp name (or \"\" for the art as drawn), got " + describe_json_value(v) + ".",
                          "");
            app.ramps[slot] = v.get<std::string>();
        }
}

Json kit_random_command(const std::string& projectDir, const Json& a) {
    check_arg_keys("kit.random", a, "", {"kit", "seed", "count"});
    const std::string rel = kit_path_arg("kit.random", a, "kit");
    const std::uint64_t seed = seed_arg("kit.random", a);
    long long count = 1;
    if (a.contains("count") && !a["count"].is_null()) {
        if (!a["count"].is_number_integer() || a["count"].get<long long>() < 1 || a["count"].get<long long>() > 64)
            arg_error("kit.random", "/count",
                      "must be an integer from 1 to 64, got " + describe_json_value(a["count"]) + ".",
                      "Ask for fewer appearances, or call again with another seed.");
        count = a["count"].get<long long>();
    }
    const auto kit = read_kit("kit.random", projectDir, rel);
    auto one = [&](std::uint64_t s) {
        const KitAppearance app = kit_random(*kit, s);
        return Json::object(
            {{"seed", s}, {"appearance", appearance_json(app)}, {"layers", layers_json(kit_resolve(*kit, app))}});
    };
    Json r = Json::object({{"kit", rel}, {"seed", seed}});
    if (count == 1) {
        const Json first = one(seed);
        r["appearance"] = first["appearance"];
        r["layers"] = first["layers"];
    } else {
        Json list = Json::array();
        for (long long i = 0; i < count; ++i) list.push_back(one(seed + std::uint64_t(i)));
        r["appearances"] = list;
    }
    r["nextSteps"] =
        Json::array({"kit.compose {\"kit\":\"" + rel + "\",\"random\":true,\"seed\":" + std::to_string(seed) +
                     ",\"out\":\"assets/character.png\"} bakes it into one sprite sheet."});
    return r;
}

Json kit_check_command(const std::string& projectDir, const Json& a) {
    check_arg_keys("kit.check", a, "", {"path"});
    const std::string rel = kit_path_arg("kit.check", a, "path");
    std::error_code ec;
    if (!stdfs::is_regular_file(project_file(projectDir, rel), ec))
        fail("not_found", "kit.check: '" + rel + "' does not exist.", "Check the path with assets.list.");
    const KitReport rep = check_kit(projectDir, rel);
    Json r = Json::object({{"path", rel}, {"ok", rep.problems.empty()}});
    r["mode"] = rep.doc ? Json(kit_mode_name(rep.doc->mode)) : Json(nullptr);
    r["problems"] = kit_issues_json(rep.problems);
    r["warnings"] = kit_issues_json(rep.warnings);
    r["slots"] = rep.doc ? rep.doc->slots.size() : 0;
    r["items"] = rep.doc ? rep.doc->items.size() : 0;
    if (!rep.problems.empty())
        r["nextSteps"] =
            Json::array({"Fix the problems (each one has its JSON pointer and what to do) and call kit.check again."});
    return r;
}

// Alpha-over in sRGB with straight alpha, in integers so every machine gives the same bytes.
void alpha_over(std::uint8_t* dst, const std::uint8_t* src) {
    const std::uint32_t sa = src[3], da = dst[3];
    if (sa == 0) return;
    const std::uint32_t outA = sa * 255 + da * (255 - sa);  // alpha scaled by 255 * 255
    for (int c = 0; c < 3; ++c) {
        const std::uint32_t num = src[c] * sa * 255 + dst[c] * da * (255 - sa);
        dst[c] = std::uint8_t((num + outA / 2) / outA);
    }
    dst[3] = std::uint8_t((outA + 127) / 255);
}

Image read_kit_picture(const char* command, const std::string& projectDir, const std::string& rel) {
    std::error_code ec;
    auto resolved = fs::normalize_checked(rel);
    auto where = resolved.ok() ? resolve_project_path(projectDir, *resolved) : Result<stdfs::path>(resolved.error());
    if (!where.ok())
        fail("invalid_argument",
             std::string(command) + ": the picture path '" + rel + "' of the kit is not inside the project.",
             "Use a path relative to the project, e.g. assets/hero.png; kit.check gives the JSON pointer of it.");
    const stdfs::path file = *where;
    if (!stdfs::is_regular_file(file, ec))
        fail("not_found", std::string(command) + ": the picture '" + rel + "' of the kit does not exist.",
             "kit.check lists every missing picture.");
    auto img = load_image(file, project_import_limits(projectDir));
    if (!img.ok())
        fail("invalid_argument", std::string(command) + ": '" + rel + "': " + img.error().message, img.error().hint);
    return std::move(*img);
}

Json kit_compose_command(const std::string& projectDir, const Json& a) {
    check_arg_keys("kit.compose", a, "", {"kit", "out", "as", "items", "ramps", "random", "seed", "overwrite"});
    const std::string as = a.contains("as") && a["as"].is_string() ? a["as"].get<std::string>() : "sheet";
    if (a.contains("as") && (!a["as"].is_string() || (as != "sheet" && as != "prefab")))
        arg_error("kit.compose", "/as", "must be \"sheet\" or \"prefab\", got " + describe_json_value(a["as"]) + ".",
                  "\"sheet\" bakes one picture.");
    if (!a.contains("out") || !a["out"].is_string() || a["out"].get<std::string>().empty())
        arg_error("kit.compose", "/out", "give `out`, where to write.", "Example: \"assets/hero_red.png\".");
    auto outNorm = fs::normalize_checked(a["out"].get<std::string>());
    const char* want = as == "sheet" ? ".png" : ".prefab.json";
    if (!outNorm.ok() || outNorm->empty() || !ends_with(to_lower(*outNorm), want))
        arg_error("kit.compose", "/out",
                  "'" + a["out"].get<std::string>() + "' is not a project path ending in " + want + ".",
                  std::string("Example: \"") + (as == "sheet" ? "assets/hero_red.png" : "prefabs/hero.prefab.json") +
                      "\".");
    const std::string out = *outNorm;
    const bool overwrite = tooling_detail::arg_bool(a, "overwrite", false);
    check_can_write("kit.compose", projectDir, out, overwrite);  // before any work
    const std::string kitRel = kit_path_arg("kit.compose", a, "kit");
    const std::uint64_t seed = seed_arg("kit.compose", a);
    if (as == "prefab") later("kit.compose", "`as` \"prefab\" (a prefab with a CharacterAppearance)");
    const auto kit = read_kit("kit.compose", projectDir, kitRel);
    if (kit->mode == KitMode::Rig) later("kit.compose", "baking a kit of mode \"rig\"");

    KitAppearance app;
    if (tooling_detail::arg_bool(a, "random", false)) app = kit_random(*kit, seed);
    app.seed = seed;
    apply_choices("kit.compose", *kit, a, app);
    KitResolved resolved = kit_resolve(*kit, app);
    if (tooling_detail::arg_bool(a, "random", false)) {
        // a ramp that came from the random choice is dropped when what the caller asked for covers or empties its slot
        std::set<std::string> dead(resolved.hidden.begin(), resolved.hidden.end());
        for (const KitSlot& slot : kit->slots) {
            auto it = app.items.find(slot.id);
            if (it == app.items.end() || it->second.empty()) dead.insert(slot.id);
        }
        bool dropped = false;
        for (const std::string& slot : dead) {
            const bool asked = a.contains("ramps") && a["ramps"].is_object() && a["ramps"].contains(slot);
            if (!asked && app.ramps.erase(slot)) dropped = true;
        }
        if (dropped) resolved = kit_resolve(*kit, app);
    }
    if (!resolved.problems.empty())
        fail("invalid_argument", "kit.compose: " + join(resolved.problems, " "),
             "kit.random shows a valid appearance.");

    // The pictures: every visible item has the size of the base sheet.
    Image canvas = read_kit_picture("kit.compose", projectDir, kit->sheet);
    std::fill(canvas.rgba.begin(), canvas.rgba.end(), std::uint8_t(0));
    std::set<std::string> inputs = {kitRel, kit->sheet};
    bool ai = false;
    for (const KitLayer& layer : resolved.layers) {
        const KitItem* item = kit->find_item(layer.item);
        Image img = read_kit_picture("kit.compose", projectDir, item->sheet);
        if (img.width != canvas.width || img.height != canvas.height)
            fail("invalid_argument",
                 std::format("kit.compose: item '{}' ('{}') is {}x{} px, the base sheet '{}' is {}x{} px.", item->id,
                             item->sheet, img.width, img.height, kit->sheet, canvas.width, canvas.height),
                 "Every item must have the size and grid of the base sheet; kit.check names the items that differ.");
        if (!layer.ramp.empty())
            for (const KitRamp& ramp : item->ramps)
                if (ramp.name == layer.ramp)
                    for (std::size_t i = 0; i + 3 < img.rgba.size(); i += 4) {
                        const auto c =
                            kit_ramp_color(ramp, {img.rgba[i], img.rgba[i + 1], img.rgba[i + 2], img.rgba[i + 3]});
                        for (int k = 0; k < 4; ++k) img.rgba[i + std::size_t(k)] = c[std::size_t(k)];
                    }
        for (std::size_t i = 0; i + 3 < img.rgba.size(); i += 4) alpha_over(&canvas.rgba[i], &img.rgba[i]);
        inputs.insert(item->sheet);
    }

    for (const std::string& in : inputs)
        if (to_lower(in) == to_lower(out))
            fail("invalid_argument", "kit.compose: `out` '" + out + "' is one of the pictures the kit is made of.",
                 "Write to another path, e.g. assets/hero_red.png: this call would overwrite the art of the kit.");
    ProjectRootGuard root(projectDir);
    require_usable_manifest(projectDir);
    for (const std::string& in : inputs)
        if (assets::entry(in).value("provenance", Json::object()).value("ai", false)) ai = true;
    const Json baseEntry = assets::entry(kit->sheet);
    Json sheet = baseEntry.is_object() ? baseEntry.value("sheet", Json()) : Json();
    if (!sheet.is_object())
        fail("invalid_argument",
             "kit.compose: the base sheet '" + kit->sheet + "' has no `sheet` entry in assets.json.",
             "Run assets.slice_sheet on it first, so the kit has its grid and clips.");

    // what the undo puts back
    const stdfs::path outFile = project_write_file(projectDir, out);
    Json previousPng = nullptr;
    std::error_code ec;
    if (stdfs::is_regular_file(outFile, ec)) {
        if (stdfs::file_size(outFile, ec) > kMaxUndoBytes)
            fail("invalid_argument",
                 "kit.compose: '" + out + "' exists and is too big to keep for an undo (over 8 MiB).",
                 "Move or delete the file first, or write to another path.");
        auto bytes = tooling_detail::read_file(outFile);
        if (!bytes)
            fail("failed", "kit.compose: cannot read the existing '" + out + "'.",
                 "Check that it is not open elsewhere.");
        previousPng = base64_encode(bytes->data(), bytes->size());
    }
    const Json previousEntry = assets::entry(out);

    Json args = recipe_args(a, {{"kit", kitRel}, {"out", out}, {"as", "sheet"}, {"random", nullptr}});
    args["items"] = appearance_json(app)["items"];
    args["ramps"] = appearance_json(app)["ramps"];
    args["seed"] = seed;
    Json recipe =
        make_recipe(projectDir, "kit.compose", std::move(args), std::vector<std::string>(inputs.begin(), inputs.end()));
    std::string err;
    if (!write_png_with_recipe(outFile, encode_png(canvas), recipe, &err)) fail("failed", err);
    Json notes = Json::array();
    for (const KitLayer& l : resolved.layers) notes.push_back(l.item + (l.ramp.empty() ? "" : ":" + l.ramp));
    const Json provenance =
        Json::object({{"origin", "original"},
                      {"ai", ai},
                      {"kind", "kit"},
                      {"provider", "factoria kit.compose"},
                      {"author", "factoria"},
                      {"notes", "Baked from " + kitRel + ": " +
                                    join(std::vector<std::string>(notes.begin(), notes.end()), ", ") + "."},
                      {"date", assets::today()},
                      {"recipe", recipe}});
    auto up = assets::update_entry(out, [&](Json& e) {
        e["sheet"] = sheet;
        Json merged = provenance;
        if (e.contains("provenance") && e["provenance"].is_object())
            for (const char* key : {"license", "notes", "author"})
                if (e["provenance"].contains(key)) merged[key] = e["provenance"][key];
        e["provenance"] = merged;
    });
    if (!up.ok()) {
        // put the old picture back, so the failure leaves nothing half done
        std::error_code rec;
        bool back = false;
        if (previousPng.is_null())
            back = stdfs::remove(outFile, rec) || !rec;
        else {
            const auto old = base64_decode(previousPng.get<std::string>());
            back = tooling_detail::write_file(outFile, std::string(old.begin(), old.end()), nullptr);
        }
        fail("failed",
             "The sheet was written, but assets.json was not updated: " + up.error().message +
                 (back ? " The previous picture was put back." : " The previous picture could not be put back."),
             up.error().hint);
    }
    embed_recorded_source(projectDir, out);

    Json r = Json::object({{"out", out}, {"as", "sheet"}, {"kit", kitRel}});
    r["layers"] = layers_json(resolved);
    r["appearance"] = appearance_json(app);
    r["hidden"] = string_list(resolved.hidden);
    r["imageSize"] = Json::array({canvas.width, canvas.height});
    r["sheet"] = sheet;
    r["undo"] = Json::object(
        {{"command", "kit.restore"},
         {"args", Json::object({{"path", out},
                                {"png", previousPng},
                                {"entry", previousEntry.is_object() && !previousEntry.empty() ? previousEntry
                                                                                              : Json(nullptr)}})}});
    Json steps = Json::array();
    steps.push_back("Play it: a Sprite with \"texture\": \"" + out +
                    "\" and a SpriteAnimator with a clip of the sheet (the clips of '" + kit->sheet +
                    "' were copied).");
    steps.push_back("assets.regenerate remakes it after the kit or its pictures change.");
    r["nextSteps"] = steps;
    return r;
}

Json kit_restore_command(const std::string& projectDir, const Json& a) {
    check_arg_keys("kit.restore", a, "", {"path", "png", "entry"});
    if (!a.contains("path") || !a["path"].is_string())
        arg_error("kit.restore", "/path", "`path` is required: the picture to put back.",
                  "Use the `undo` kit.compose returned.");
    auto norm = fs::normalize_checked(a["path"].get<std::string>());
    if (!norm.ok() || norm->empty() || !ends_with(to_lower(*norm), ".png"))
        arg_error("kit.restore", "/path",
                  "'" + a["path"].get<std::string>() + "' is not a project path ending in .png.",
                  "Use the `undo` kit.compose returned.");
    const stdfs::path file = project_write_file(projectDir, *norm);
    if (!a.contains("png") || !a.contains("entry"))
        fail("invalid_argument",
             "kit.restore: give `png` (base64 of the old picture, or null to delete) and `entry` (its assets.json "
             "entry or null).",
             "kit.compose returns the call that undoes it as `undo`.");
    const Json& png = a["png"];
    const Json& entry = a["entry"];
    if (!png.is_null() && !png.is_string())
        arg_error("kit.restore", "/png", "must be a base64 string or null.", "Pass the `png` the undo returned.");
    if (!entry.is_null() && !entry.is_object())
        arg_error("kit.restore", "/entry", "must be an object or null.", "Pass the `entry` the undo returned.");
    require_usable_manifest(projectDir);
    ProjectRootGuard root(projectDir);
    const Json current = assets::entry(*norm);
    Json currentPng = nullptr;
    std::error_code ec;
    if (stdfs::is_regular_file(file, ec)) {
        if (stdfs::file_size(file, ec) > kMaxUndoBytes)
            fail("invalid_argument", "kit.restore: '" + *norm + "' is too big to keep for a redo (over 8 MiB).",
                 "Move it first.");
        auto bytes = tooling_detail::read_file(file);
        if (!bytes) fail("failed", "kit.restore: cannot read '" + *norm + "'.", "Check that it is not open elsewhere.");
        currentPng = base64_encode(bytes->data(), bytes->size());
    }
    if (png.is_null()) {
        stdfs::remove(file, ec);
        if (ec)
            fail("failed", "Cannot delete '" + *norm + "': " + ec.message(),
                 "Check that the file is not open elsewhere.");
    } else {
        const auto bytes = base64_decode(png.get<std::string>());
        static const unsigned char kSig[8] = {0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A};
        if (bytes.size() < 8 || !std::equal(kSig, kSig + 8, bytes.begin()))
            arg_error("kit.restore", "/png", "is not a base64 PNG picture.",
                      "Copy the `png` of the `undo` as it is, without changing it.");
        std::string err;
        if (!tooling_detail::write_file(file, std::string(bytes.begin(), bytes.end()), &err))
            fail("failed", "Cannot write '" + *norm + "': " + (err.empty() ? "empty picture" : err),
                 "Check that the folder is writable.");
    }
    auto up = assets::update_entry(*norm, [&](Json& e) { e = entry.is_object() ? entry : Json::object(); });
    if (!up.ok())
        fail("failed", "The picture was restored, but assets.json was not updated: " + up.error().message,
             up.error().hint);
    return Json::object({{"path", *norm},
                         {"restored", !png.is_null()},
                         {"deleted", png.is_null()},
                         {"undo", Json::object({{"command", "kit.restore"},
                                                {"args", Json::object({{"path", *norm},
                                                                       {"png", currentPng},
                                                                       {"entry", current.is_object() && !current.empty()
                                                                                     ? current
                                                                                     : Json(nullptr)}})}})}});
}

}  // namespace

void register_kit_commands(CommandRegistry& registry, const std::string& projectDir) {
    {
        CommandInfo info;
        info.name = "kit.check";
        info.category = "assets";
        info.readOnly = true;
        info.summary =
            "Check a character kit (*.kit.json): the file, the pictures of every item and that every item has the "
            "grid and the clips of the kit.";
        info.description =
            "Reads `path` with the kit parser and lists every problem with its JSON pointer and the fix (a slot or "
            "item id "
            "that is not declared comes with a \"did you mean\"). Mode \"frames\": every item's `sheet` must exist and "
            "have "
            "the same grid and the same clips (names and frame counts) as the kit's base `sheet`; the answer names the "
            "items "
            "and the clips that differ. Mode \"rig\": every key of an item's `parts` must be a bone of the kit's `rig` "
            "prefab, and its picture must exist. A WARNING (not a problem) says an item with colour ramps has art that "
            "is neither "
            "grey nor in the colours of one ramp: the recolour by lightness would give odd colours. "
            "project.validate lists the same problems of every *.kit.json. Result: {path, mode, ok, problems: "
            "[{pointer, message, hint}], warnings: [...], slots, items}. Writes "
            "nothing. "
            "Example: {\"path\":\"assets/kits/hero.kit.json\"}";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"required", Json::array({"path"})},
             {"additionalProperties", false},
             {"properties", props_of({{"path", str("The kit file, project-relative, ending in .kit.json.")}})}});
        mark_paths(info.inputSchema, "read", {"path"});
        registry.add(info, [projectDir](const Json& args) {
            return kit_check_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    {
        CommandInfo info;
        info.name = "kit.random";
        info.category = "assets";
        info.readOnly = true;
        info.summary =
            "Make a random but valid appearance of a character kit from a seed: the same seed gives the same "
            "character.";
        info.description =
            "Reads the kit and picks, with the engine's deterministic generator (no clock), an item for every required "
            "slot, "
            "an item for about half of the optional ones, empties the slots that a visible item hides (so even a "
            "required slot can stay empty) and a "
            "ramp of each chosen item that offers any. Result: {kit, seed, appearance: {items: {slot: item}, ramps: "
            "{slot: ramp}, seed}, layers: [{slot, item, ramp}] (back to front, what is drawn)}. Paste `appearance` "
            "into a "
            "CharacterAppearance or pass `items` and `ramps` to kit.compose. With `count` > 1 the answer is "
            "`appearances`, one "
            "per seed (seed, seed+1, ...). Writes nothing. Example: {\"kit\":\"assets/kits/hero.kit.json\",\"seed\":7}";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"required", Json::array({"kit"})},
             {"additionalProperties", false},
             {"properties",
              props_of({{"kit", str("The kit file, project-relative, ending in .kit.json.")},
                        {"seed", integer("The seed (default 0). The same kit and seed give the same appearance.")},
                        {"count", integer("How many appearances, 1 to 64 (default 1), from seed, seed+1...")}})}});
        mark_paths(info.inputSchema, "read", {"kit"});
        registry.add(info, [projectDir](const Json& args) {
            return kit_random_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    {
        CommandInfo info;
        info.name = "kit.compose";
        info.category = "assets";
        info.readOnly = false;
        info.summary =
            "Dress a character kit: bake the chosen items into one sprite sheet, or build a prefab that wears "
            "them (CharacterAppearance).";
        info.description =
            "Takes one item per slot from `items` (slot -> item; required slots left out take their default, `hides` "
            "applies) or, with `random`, from kit.random's `seed`. `ramps` (slot -> ramp name) recolours an item by "
            "lightness. `as` \"sheet\" (default, mode \"frames\"): stacks the items in slot order into the PNG `out` "
            "with "
            "the kit's grid and clips, and adds its `sheet` entry to assets.json with a recipe, so assets.regenerate "
            "remakes "
            "it; the sheet carries the clips of the base sheet and its provenance kind is \"kit\". `as` \"prefab\" (a "
            "prefab "
            "with a CharacterAppearance) and kits of mode \"rig\" answer \"unavailable\": they come later. Refuses to "
            "replace a file "
            "unless `overwrite`. Result: {out, as, kit, layers, appearance, hidden, imageSize, sheet, undo "
            "(kit.restore)}. "
            "Example: {\"kit\":\"assets/kits/hero.kit.json\",\"items\":{\"hair\":\"hair_short\"},"
            "\"ramps\":{\"hair\":\"brown\"},\"out\":\"assets/hero_red.png\"}";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"required", Json::array({"kit", "out"})},
             {"additionalProperties", false},
             {"properties",
              props_of(
                  {{"kit", str("The kit file, project-relative, ending in .kit.json.")},
                   {"out", str("Where to write: a .png for `as` \"sheet\", a .prefab.json for `as` \"prefab\".")},
                   {"as",
                    Json::object(
                        {{"enum", Json::array({"sheet", "prefab"})},
                         {"default", "sheet"},
                         {"description",
                          "\"sheet\": bake one sprite sheet. \"prefab\": a prefab with a CharacterAppearance."}})},
                   {"items", map_of_strings(
                                 "Slot id -> item id. Slots left out are empty, or take their default when required.")},
                   {"ramps", map_of_strings("Slot id -> ramp name of that slot's item.")},
                   {"random", boolean("Pick the character with kit.random from `seed`; `items` and `ramps` then "
                                      "override its choices.",
                                      false)},
                   {"seed", integer("Seed for `random` (default 0); recorded in the recipe and the prefab.")},
                   {"overwrite", boolean("Replace a file that is already there.", false)}})}});
        mark_paths(info.inputSchema, "read", {"kit"});
        mark_paths(info.inputSchema, "write", {"out"});
        registry.add(info, [projectDir](const Json& args) {
            return kit_compose_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    {
        CommandInfo info;
        info.name = "kit.restore";
        info.category = "assets";
        info.readOnly = false;
        info.summary = "Put back the picture and the assets.json entry that kit.compose replaced (its undo), or delete "
                       "the new one.";
        info.description = "The undo that kit.compose returns: writes `png` (base64 of the old file) to `path`, or "
                           "deletes the file when `png` is "
                           "null, and sets the assets.json entry of `path` to `entry` (null removes it). Result: "
                           "{path, restored, deleted, undo} "
                           "where `undo` is the call that redoes it. Use the `undo` of kit.compose as it is.";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"required", Json::array({"path", "png", "entry"})},
             {"additionalProperties", false},
             {"properties",
              props_of({{"path", str("The picture, project-relative, ending in .png.")},
                        {"png",
                         Json::object({{"type", Json::array({"string", "null"})},
                                       {"description", "Base64 of the picture to put back; null deletes the file."}})},
                        {"entry",
                         Json::object({{"type", Json::array({"object", "null"})},
                                       {"description", "The assets.json entry to put back; null removes it."}})}})}});
        mark_paths(info.inputSchema, "write", {"path"});
        registry.add(info, [projectDir](const Json& args) {
            return kit_restore_command(projectDir, args.is_null() ? Json::object() : args);
        });
    }
    using namespace capability_sets;
    declare_command_capabilities(registry, {{"kit.check", reads()},
                                            {"kit.random", reads()},
                                            {"kit.compose", writes_project()},
                                            {"kit.restore", writes_project()}});
}

}  // namespace fa::assets_detail
