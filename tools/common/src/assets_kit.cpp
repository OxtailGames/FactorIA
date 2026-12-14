// kit.compose, kit.check and kit.random (docs/animation/ANIMATION_KITS.md): the commands of character kits (*.kit.json,
// engine/scene/include/fa/scene/character_kit.h), and kit.restore, the undo of kit.compose. kit.compose bakes a frames kit to one
// sprite sheet (`as: "sheet"`), or either mode to a prefab with its pictures next to it (`as: "prefab"`).
#include <algorithm>
#include <cctype>
#include <format>
#include <map>
#include <optional>
#include <set>

#include "assets_anim3d_internal.h"
#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/command.h"
#include "fa/core/strings.h"
#include "fa/scene/character_kit.h"
#include "fa/scene/serialize.h"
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

constexpr std::uintmax_t kMaxUndoBytes = 8u << 20;        // the picture an undo carries (base64 in the result)
constexpr std::uintmax_t kMaxUndoTotalBytes = 32u << 20;  // all the pictures one undo carries together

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

// The colour ramp of `item` called `ramp` laid on `img`, pixel by pixel (no ramp: nothing changes).
void apply_ramp(Image& img, const KitItem& item, const std::string& ramp) {
    if (ramp.empty()) return;
    for (const KitRamp& r : item.ramps)
        if (r.name == ramp)
            for (std::size_t i = 0; i + 3 < img.rgba.size(); i += 4) {
                const auto c = kit_ramp_color(r, {img.rgba[i], img.rgba[i + 1], img.rgba[i + 2], img.rgba[i + 3]});
                for (int k = 0; k < 4; ++k) img.rgba[i + std::size_t(k)] = c[std::size_t(k)];
            }
}

// A path as the comparison of `out` with the inputs sees it: normalized (./, //, \) and lower case.
std::string compare_key(const std::string& path) {
    auto n = fs::normalize_checked(path);
    return to_lower(n.ok() ? *n : path);
}

// A file kit.compose writes: a picture (`png`) or a text file (`text`), and the assets.json fields of its entry.
struct Planned {
    std::string rel;
    std::vector<std::uint8_t> png;
    std::string text;
    Json sheet;  // the `sheet` entry of a picture; null: none
    bool prefab = false;
};

// What a file and its assets.json entry were before kit.compose touched them (null: there was none), kept for the undo.
struct FileState {
    std::string rel;
    Json data;  // base64 of the bytes, or null
    Json entry;
};

constexpr std::size_t kMaxUndoFiles = 256;

// `total` adds up the bytes of the files kept so far: all of them together must stay under kMaxUndoTotalBytes.
// Needs a ProjectRootGuard.
FileState capture_state(const char* command, const std::string& projectDir, const std::string& rel,
                        std::uintmax_t& total) {
    FileState s{rel, nullptr, nullptr};
    const stdfs::path file = project_write_file(projectDir, rel);
    std::error_code ec;
    if (stdfs::is_regular_file(file, ec)) {
        const std::uintmax_t size = stdfs::file_size(file, ec);
        if (size > kMaxUndoBytes)
            fail("invalid_argument",
                 std::string(command) + ": '" + rel + "' exists and is too big to keep for an undo (over 8 MiB).",
                 "Move or delete the file first, or write to another path.");
        total += size;
        if (total > kMaxUndoTotalBytes)
            fail("invalid_argument",
                 std::string(command) + ": the files it replaces ('" + rel +
                     "' and those before it) are too big to keep for an undo (over 32 MiB together).",
                 "Move or delete some of the files first, or write to another path.");
        auto bytes = tooling_detail::read_file(file);
        if (!bytes)
            fail("failed", std::string(command) + ": cannot read the existing '" + rel + "'.",
                 "Check that it is not open elsewhere.");
        s.data = base64_encode(bytes->data(), bytes->size());
    }
    const Json e = assets::entry(rel);
    if (e.is_object() && !e.empty()) s.entry = e;
    return s;
}

// Puts a captured state back: the file (deleted when `data` is null) and the entry. Returns what went wrong, "" when all is back.
// Needs a ProjectRootGuard.
std::string apply_state(const std::string& projectDir, const FileState& s) {
    const stdfs::path file = project_write_file(projectDir, s.rel);
    if (s.data.is_null()) {
        std::error_code ec;
        stdfs::remove(file, ec);
        if (ec) return "Cannot delete '" + s.rel + "': " + ec.message();
    } else {
        const auto bytes = base64_decode(s.data.get<std::string>());
        std::string err;
        if (!tooling_detail::write_file(file, std::string(bytes.begin(), bytes.end()), &err))
            return "Cannot write '" + s.rel + "': " + err;
    }
    auto up = assets::update_entry(s.rel, [&](Json& e) { e = s.entry.is_object() ? s.entry : Json::object(); });
    if (!up.ok()) return "assets.json was not updated for '" + s.rel + "': " + up.error().message;
    return "";
}

Json state_json(const FileState& s) { return Json::object({{"path", s.rel}, {"data", s.data}, {"entry", s.entry}}); }

// The entity called `name` anywhere under `node` (depth first), or null.
Json* find_entity(Json& node, const std::string& name) {
    if (!node.is_object()) return nullptr;
    if (node.contains("name") && node["name"].is_string() && node["name"].get<std::string>() == name) return &node;
    if (node.contains("children") && node["children"].is_array())
        for (Json& c : node["children"])
            if (Json* hit = find_entity(c, name)) return hit;
    return nullptr;
}

// A device name Windows cannot use as a file name, with or without an extension (con, con.png).
bool windows_reserved_name(const std::string& name) {
    const std::string stem = to_lower(name.substr(0, name.find('.')));
    if (stem == "con" || stem == "prn" || stem == "aux" || stem == "nul") return true;
    return stem.size() == 4 && (stem.compare(0, 3, "com") == 0 || stem.compare(0, 3, "lpt") == 0) && stem[3] >= '1' &&
           stem[3] <= '9';
}

bool plain_file_name(const std::string& name) {
    if (name.empty() || name.size() > 100) return false;
    for (char c : name)
        if (!(std::isalnum(static_cast<unsigned char>(c)) || c == '_' || c == '-' || c == '.')) return false;
    return name != "." && name != ".." && name.back() != '.' && !windows_reserved_name(name);
}

Json kit_compose_command(const std::string& projectDir, const Json& a) {
    check_arg_keys("kit.compose", a, "", {"kit", "out", "as", "items", "ramps", "random", "seed", "overwrite"});
    const std::string as = a.contains("as") && a["as"].is_string() ? a["as"].get<std::string>() : "sheet";
    if (a.contains("as") && (!a["as"].is_string() || (as != "sheet" && as != "prefab")))
        arg_error("kit.compose", "/as", "must be \"sheet\" or \"prefab\", got " + describe_json_value(a["as"]) + ".",
                  "\"sheet\" bakes one picture, \"prefab\" a prefab with its pictures.");
    if (!a.contains("out") || !a["out"].is_string() || a["out"].get<std::string>().empty())
        arg_error("kit.compose", "/out", "give `out`, where to write.", "Example: \"assets/hero_red.png\".");
    auto outNorm = fs::normalize_checked(a["out"].get<std::string>());
    const bool prefab = as == "prefab";
    const char* want = prefab ? ".prefab.json" : ".png";
    if (!outNorm.ok() || outNorm->empty() || !ends_with(to_lower(*outNorm), want))
        arg_error("kit.compose", "/out",
                  "'" + a["out"].get<std::string>() + "' is not a project path ending in " + want + ".",
                  std::string("Example: \"") + (prefab ? "prefabs/hero.prefab.json" : "assets/hero_red.png") + "\".");
    const std::string out = *outNorm;
    const bool overwrite = tooling_detail::arg_bool(a, "overwrite", false);
    check_can_write("kit.compose", projectDir, out, overwrite);  // before any work
    const std::string kitRel = kit_path_arg("kit.compose", a, "kit");
    const std::uint64_t seed = seed_arg("kit.compose", a);
    const auto kit = read_kit("kit.compose", projectDir, kitRel);
    const bool rig = kit->mode == KitMode::Rig;
    if (rig && !prefab)
        arg_error("kit.compose", "/as", "`as` \"sheet\" does not apply to the kit '" + kitRel + "' (mode \"rig\").",
                  "a rig kit has no sheet: use as: \"prefab\"");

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

    // What it writes besides `out`, judged before any picture is read: next to the prefab, a sheet (frames) or a folder with one
    // picture per dressed bone (rig).
    const std::string stem = out.substr(0, out.size() - std::string(".prefab.json").size());
    std::vector<Planned> plan;
    std::map<std::string, std::string> byLower;  // lower case name -> the bone, to find names that differ only in case
    if (!prefab || !rig) {
        Planned p;
        p.rel = prefab ? stem + ".png" : out;
        plan.push_back(std::move(p));
    } else {
        for (const auto& [bone, layers] : resolved.bones) {
            if (!plain_file_name(bone))
                fail("invalid_argument", "kit.compose: the bone '" + bone + "' has no name that can be a file name.",
                     "Use letters, digits, _, - and . in the names of bones that a kit dresses, not a name Windows "
                     "reserves (con, prn, aux, nul, com1-9, lpt1-9) and not one that ends in a dot.");
            // two names that differ only in case would be the same file on Windows and macOS
            const std::string lower = to_lower(bone);
            if (auto hit = byLower.find(lower); hit != byLower.end())
                fail("invalid_argument",
                     "kit.compose: the bones '" + hit->second + "' and '" + bone +
                         "' differ only in upper and lower case, so both would be written to the picture '" + stem +
                         "_parts/" + lower + ".png' on Windows and macOS.",
                     "Rename one of the two bones in the rig prefab (and in the `parts` of the kit) so that the names "
                     "differ by more than case.");
            byLower.emplace(lower, bone);
            Planned p;
            p.rel = stem + "_parts/" + bone + ".png";
            plan.push_back(std::move(p));
        }
    }
    for (const Planned& p : plan)
        if (p.rel != out) {
            try {
                check_can_write("kit.compose", projectDir, p.rel, overwrite);
            } catch (const CommandError& e) {
                if (e.code != "exists") throw;
                fail("exists",
                     "kit.compose: '" + p.rel + "' already exists, and it is " +
                         (rig ? "one of the pictures" : "the baked sheet") + " next to the prefab '" + out + "' (" +
                         (rig ? "the pictures of the dressed bones go in <out>_parts/" : "named after it") + ").",
                     "Pass overwrite: true to replace it, or choose another `out` so the pictures get other names.");
            }
        }

    auto norm_in = [](const std::string& p) {
        auto n = fs::normalize_checked(p);
        return n.ok() ? *n : p;
    };
    std::set<std::string> inputs = {kitRel};
    Json prefabDoc;  // rig: the copy of the kit's prefab that gets the pictures
    std::string rigRel;
    Image canvas;  // frames: the stacked sheet
    if (!rig) {
        // every visible item has the size of the base sheet
        canvas = read_kit_picture("kit.compose", projectDir, kit->sheet);
        std::fill(canvas.rgba.begin(), canvas.rgba.end(), std::uint8_t(0));
        inputs.insert(norm_in(kit->sheet));
        for (const KitLayer& layer : resolved.layers) {
            const KitItem* item = kit->find_item(layer.item);
            Image img = read_kit_picture("kit.compose", projectDir, item->sheet);
            if (img.width != canvas.width || img.height != canvas.height)
                fail("invalid_argument",
                     std::format("kit.compose: item '{}' ('{}') is {}x{} px, the base sheet '{}' is {}x{} px.",
                                 item->id, item->sheet, img.width, img.height, kit->sheet, canvas.width, canvas.height),
                     "Every item must have the size and grid of the base sheet; kit.check names the items that "
                     "differ.");
            apply_ramp(img, *item, layer.ramp);
            for (std::size_t i = 0; i + 3 < img.rgba.size(); i += 4) alpha_over(&canvas.rgba[i], &img.rgba[i]);
            inputs.insert(norm_in(item->sheet));
        }
        plan[0].png = encode_png(canvas);
    } else {
        rigRel = norm_in(kit->rig);
        auto where = resolve_project_path(projectDir, rigRel);
        auto text = where.ok() ? tooling_detail::read_file(*where) : std::nullopt;
        std::optional<Json> parsed;
        if (text)
            if (auto pj = parse_json(*text, rigRel); pj.ok()) parsed = *pj;
        if (!parsed || !parsed->is_object() || !parsed->contains("entity"))
            fail("invalid_argument",
                 "kit.compose: the rig prefab '" + kit->rig + "' of the kit does not exist or is not a prefab.",
                 "Make it with rig2d.create, or change `rig` in the kit (kit.check says where).");
        prefabDoc = *parsed;
        inputs.insert(rigRel);
        std::size_t index = 0;
        for (const auto& [bone, layers] : resolved.bones) {
            Planned& p = plan[index++];
            Image acc;
            bool first = true;
            for (const KitBoneLayer& layer : layers) {
                const KitItem* item = kit->find_item(layer.item);
                const std::string ptr = "/items/" + std::to_string(item - kit->items.data()) + "/parts/" + bone;
                Image img = read_kit_picture("kit.compose", projectDir, layer.image);
                if (first) {
                    acc = img;
                    std::fill(acc.rgba.begin(), acc.rgba.end(), std::uint8_t(0));
                    first = false;
                } else if (img.width != acc.width || img.height != acc.height)
                    fail("invalid_argument",
                         std::format("kit.compose: {}: the picture '{}' of item '{}' for bone '{}' is {}x{} px, the "
                                     "pictures under it are {}x{} px, so they cannot be stacked in one.",
                                     ptr, layer.image, item->id, bone, img.width, img.height, acc.width, acc.height),
                         "Draw every picture of a bone on a canvas of the same size (kit.check says it before).");
                std::string ramp;
                for (const KitLayer& l : resolved.layers)
                    if (l.slot == layer.slot) ramp = l.ramp;
                apply_ramp(img, *item, ramp);
                for (std::size_t i = 0; i + 3 < img.rgba.size(); i += 4) alpha_over(&acc.rgba[i], &img.rgba[i]);
                inputs.insert(norm_in(layer.image));
            }
            p.png = encode_png(acc);
            Json* art = find_entity(prefabDoc["entity"], bone + "_art");
            if (!art)
                fail("invalid_argument",
                     "kit.compose: the rig prefab '" + kit->rig + "' has no entity '" + bone +
                         "_art' to take the picture.",
                     "rig2d.create makes one `<bone>_art` per bone; kit.check lists the parts that are not bones.");
            (*art)["components"]["Sprite"]["texture"] = p.rel;
        }
    }

    std::vector<std::string> written;
    for (const Planned& p : plan) written.push_back(p.rel);
    written.push_back(out);
    // every picture of the kit counts, not only the ones this appearance reads
    std::set<std::string> kitFiles = inputs;
    kitFiles.insert(norm_in(kit->sheet));
    kitFiles.insert(norm_in(kit->rig));
    for (const KitItem& item : kit->items) {
        kitFiles.insert(norm_in(item.sheet));
        for (const auto& [bone, image] : item.parts) kitFiles.insert(norm_in(image));
    }
    kitFiles.erase("");
    for (const std::string& w : written)
        for (const std::string& in : kitFiles)
            if (compare_key(in) == compare_key(w))
                fail("invalid_argument", "kit.compose: `out` '" + w + "' is one of the pictures the kit is made of.",
                     "Write to another path, e.g. assets/hero_red.png: this call would overwrite the art of the kit.");
    ProjectRootGuard root(projectDir);
    require_usable_manifest(projectDir);
    bool ai = false;
    for (const std::string& in : inputs)
        if (assets::entry(in).value("provenance", Json::object()).value("ai", false)) ai = true;
    Json sheet;
    if (!rig) {
        const Json baseEntry = assets::entry(kit->sheet);
        sheet = baseEntry.is_object() ? baseEntry.value("sheet", Json()) : Json();
        if (!sheet.is_object())
            fail("invalid_argument",
                 "kit.compose: the base sheet '" + kit->sheet + "' has no `sheet` entry in assets.json.",
                 "Run assets.slice_sheet on it first, so the kit has its grid and clips.");
        plan[0].sheet = sheet;
    }
    if (prefab && !rig) {
        // the prefab: the baked sheet, played by the clips of the base sheet
        Json clips = sheet.value("clips", Json::array());
        Json animator = Json::object({{"columns", sheet.value("columns", 1)}, {"rows", sheet.value("rows", 1)}});
        if (clips.is_array() && !clips.empty() && clips[0].is_object()) animator["clip"] = clips[0].value("name", "");
        const std::size_t slash = out.rfind('/');
        Json rootEntity = Json::object(
            {{"name", stem.substr(slash == std::string::npos ? 0 : slash + 1)},
             {"components", Json::object({{"Transform", Json::object({{"position", Json::array({0, 0, 0})}})},
                                          {"Sprite", Json::object({{"texture", plan[0].rel}, {"pixelArt", true}})},
                                          {"SpriteAnimator", animator}})}});
        prefabDoc = Json::object({{"format", "factoria.prefab/1"}, {"entity", rootEntity}});
    }
    if (prefab) {
        Planned p;
        p.rel = out;
        p.text = dump_scene_json(prefabDoc);
        p.prefab = true;
        plan.push_back(std::move(p));
    }

    // pictures of the folder that an earlier call made for bones this appearance no longer dresses
    std::vector<std::string> stale;
    bool staleMore = false;
    if (prefab && rig) {
        std::set<std::string> mine;
        for (const Planned& p : plan) mine.insert(to_lower(p.rel));
        std::error_code ec;
        std::vector<std::string> names;
        for (stdfs::directory_iterator it(project_file(projectDir, stem + "_parts"), ec), end; !ec && it != end;
             it.increment(ec)) {
            if (!it->is_regular_file(ec)) continue;
            const std::u8string u8 = it->path().filename().u8string();
            const std::string name(reinterpret_cast<const char*>(u8.data()), u8.size());
            if (ends_with(to_lower(name), ".png") && !mine.count(to_lower(stem + "_parts/" + name)))
                names.push_back(stem + "_parts/" + name);
        }
        std::sort(names.begin(), names.end());
        staleMore = names.size() > 8;
        stale.assign(names.begin(), names.begin() + std::min<std::size_t>(names.size(), 8));
    }

    // what the undo puts back
    if (plan.size() > kMaxUndoFiles)
        fail("invalid_argument", "kit.compose: the appearance dresses " + std::to_string(plan.size()) + " files.",
             "A kit can dress up to 255 bones at once.");
    std::vector<FileState> before;
    std::uintmax_t undoBytes = 0;
    for (const Planned& p : plan) before.push_back(capture_state("kit.compose", projectDir, p.rel, undoBytes));

    Json args = recipe_args(a, {{"kit", kitRel}, {"out", out}, {"as", as}, {"random", nullptr}});
    args["items"] = appearance_json(app)["items"];
    args["ramps"] = appearance_json(app)["ramps"];
    args["seed"] = seed;
    Json recipe =
        make_recipe(projectDir, "kit.compose", std::move(args), std::vector<std::string>(inputs.begin(), inputs.end()));
    Json notes = Json::array();
    for (const KitLayer& l : resolved.layers) notes.push_back(l.item + (l.ramp.empty() ? "" : ":" + l.ramp));
    const std::string noteText =
        "Baked from " + kitRel + ": " + join(std::vector<std::string>(notes.begin(), notes.end()), ", ") + ".";
    Json provenance = Json::object({{"origin", "original"},
                                    {"ai", ai},
                                    {"kind", "kit"},
                                    {"provider", "factoria kit.compose"},
                                    {"author", "factoria"},
                                    {"notes", noteText},
                                    {"date", assets::today()},
                                    {"recipe", recipe}});

    // Writes everything; on a failure puts back the files it got to (the first `reached`), so nothing is left half
    // done and a file it never touched (on Windows, often the one open in another program) is not written again.
    std::size_t reached = 0;
    auto rollback = [&](const std::string& why, const std::string& hint) {
        bool back = true;
        for (std::size_t i = 0; i < reached && i < before.size(); ++i)
            back = apply_state(projectDir, before[i]).empty() && back;
        fail("failed",
             why + (back ? " The previous files were put back." : " The previous files could not all be put back."),
             hint);
    };
    for (const Planned& p : plan) {
        ++reached;
        const stdfs::path file = project_write_file(projectDir, p.rel);
        std::string err;
        const bool wrote = p.prefab ? tooling_detail::write_file(file, p.text, &err)
                                    : write_png_with_recipe(file, p.png, recipe, &err);
        if (!wrote)
            rollback(err.empty() ? "Cannot write '" + p.rel + "'." : err,
                     "Check that the folder is writable and that the file is not open in another program.");
        auto up = assets::update_entry(p.rel, [&](Json& e) {
            if (!p.sheet.is_null()) e["sheet"] = p.sheet;
            Json merged = provenance;
            if (p.prefab) merged["kind"] = "prefab";
            if (e.contains("provenance") && e["provenance"].is_object())
                for (const char* key : {"license", "notes", "author"})
                    if (e["provenance"].contains(key)) merged[key] = e["provenance"][key];
            e["provenance"] = merged;
        });
        if (!up.ok())
            rollback("'" + p.rel + "' was written, but assets.json was not updated: " + up.error().message,
                     up.error().hint);
    }
    for (const Planned& p : plan)
        if (!p.prefab) embed_recorded_source(projectDir, p.rel);

    Json r = Json::object({{"out", out}, {"as", as}, {"kit", kitRel}});
    r["layers"] = layers_json(resolved);
    r["appearance"] = appearance_json(app);
    r["hidden"] = string_list(resolved.hidden);
    if (!rig) {
        r["imageSize"] = Json::array({canvas.width, canvas.height});
        r["sheet"] = sheet;
    }
    if (prefab) r["written"] = string_list(written);
    if (!stale.empty())
        r["warnings"] = Json::array(
            {"The folder '" + stem + "_parts' also holds " + join(stale, ", ") + (staleMore ? ", ..." : "") +
             ", which this dressing does not make (a bone it no longer dresses). They keep the recipe of an earlier "
             "call, so assets.regenerate on one of them dresses the old appearance again: delete them, or bake to "
             "another `out`."});
    if (!prefab) {
        r["undo"] = Json::object(
            {{"command", "kit.restore"},
             {"args", Json::object({{"path", out}, {"png", before[0].data}, {"entry", before[0].entry}})}});
    } else {
        Json files = Json::array();
        for (const FileState& s : before) files.push_back(state_json(s));
        r["undo"] = Json::object({{"command", "kit.restore"}, {"args", Json::object({{"files", files}})}});
    }
    Json steps = Json::array();
    if (!prefab)
        steps.push_back("Play it: a Sprite with \"texture\": \"" + out +
                        "\" and a SpriteAnimator with a clip of the sheet (the clips of '" + kit->sheet +
                        "' were copied).");
    else if (!rig)
        steps.push_back("Put the prefab '" + out +
                        "' in a scene (entities.instantiate or the editor): it plays the clips of '" + kit->sheet +
                        "' on the baked sheet '" + plan[0].rel + "'.");
    else
        steps.push_back(
            "Put the prefab '" + out + "' in a scene: it is the rig of '" + kit->rig +
            "' with the pictures of the dressing baked into the art of each bone. For a character that can change its "
            "clothes while it plays, put a CharacterAppearance on an entity instead.");
    steps.push_back("assets.regenerate remakes it after the kit or its pictures change.");
    r["nextSteps"] = steps;
    return r;
}

// `files` of kit.restore: [{path, data, entry}] (see FileState), applied together.
Json kit_restore_files(const std::string& projectDir, const Json& list) {
    if (!list.is_array() || list.empty() || list.size() > kMaxUndoFiles)
        arg_error("kit.restore", "/files", "must be a list of 1 to 256 files {path, data, entry}.",
                  "Use the `undo` kit.compose returned.");
    std::vector<FileState> wanted;
    std::set<std::string> seen;
    for (std::size_t i = 0; i < list.size(); ++i) {
        const Json& f = list[i];
        const std::string ptr = "/files/" + std::to_string(i);
        if (!f.is_object() || !f.contains("path") || !f["path"].is_string())
            arg_error("kit.restore", ptr, "must be an object {path, data, entry}.",
                      "Use the `undo` kit.compose returned.");
        auto norm = fs::normalize_checked(f["path"].get<std::string>());
        const bool png = norm.ok() && ends_with(to_lower(*norm), ".png");
        if (!norm.ok() || norm->empty() || (!png && !ends_with(to_lower(*norm), ".prefab.json")))
            arg_error("kit.restore", ptr + "/path",
                      "'" + f["path"].get<std::string>() + "' is not a project path ending in .png or .prefab.json.",
                      "Use the `undo` kit.compose returned.");
        (void)project_write_file(projectDir, *norm);
        if (!seen.insert(to_lower(*norm)).second)
            arg_error("kit.restore", ptr + "/path", "'" + *norm + "' is listed twice.", "");
        const Json data = f.contains("data") ? f["data"] : Json(nullptr);
        const Json entry = f.contains("entry") ? f["entry"] : Json(nullptr);
        if (!data.is_null() && !data.is_string())
            arg_error("kit.restore", ptr + "/data", "must be a base64 string or null.",
                      "Pass the `data` the undo returned.");
        if (!entry.is_null() && !entry.is_object())
            arg_error("kit.restore", ptr + "/entry", "must be an object or null.",
                      "Pass the `entry` the undo returned.");
        if (png && data.is_string()) {
            const auto bytes = base64_decode(data.get<std::string>());
            static const unsigned char kSig[8] = {0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A};
            if (bytes.size() < 8 || !std::equal(kSig, kSig + 8, bytes.begin()))
                arg_error("kit.restore", ptr + "/data", "is not a base64 PNG picture.",
                          "Copy the `data` of the `undo` as it is, without changing it.");
        }
        wanted.push_back({*norm, data, entry});
    }
    require_usable_manifest(projectDir);
    ProjectRootGuard root(projectDir);
    std::vector<FileState> current;
    std::uintmax_t redoBytes = 0;
    for (const FileState& s : wanted) current.push_back(capture_state("kit.restore", projectDir, s.rel, redoBytes));
    Json written = Json::array();
    int deleted = 0;
    for (const FileState& s : wanted) {
        const std::string err = apply_state(projectDir, s);
        if (!err.empty()) {
            for (const FileState& back : current) (void)apply_state(projectDir, back);
            fail("failed", "kit.restore: " + err + " The files already put back were changed again.",
                 "Check that no file is open elsewhere.");
        }
        written.push_back(s.rel);
        if (s.data.is_null()) ++deleted;
    }
    Json files = Json::array();
    for (const FileState& s : current) files.push_back(state_json(s));
    return Json::object(
        {{"files", written},
         {"restored", int(wanted.size()) - deleted},
         {"deleted", deleted},
         {"undo", Json::object({{"command", "kit.restore"}, {"args", Json::object({{"files", files}})}})}});
}

Json kit_restore_command(const std::string& projectDir, const Json& a) {
    check_arg_keys("kit.restore", a, "", {"path", "png", "entry", "files"});
    if (a.contains("files")) {
        if (a.contains("path") || a.contains("png") || a.contains("entry"))
            arg_error("kit.restore", "/files", "`files` cannot be given with `path`, `png` or `entry`.",
                      "Use the `undo` kit.compose returned as it is.");
        return kit_restore_files(projectDir, a["files"]);
    }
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
            fail("failed", "Cannot write '" + *norm + "': " + err, "Check that the folder is writable.");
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
            "prefab, and its picture must exist; the pictures of one bone from items of different slots must have one "
            "size (kit.compose stacks them). A WARNING (not a problem) says an item with colour ramps has art that "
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
            "Dress a character kit: bake the chosen items into one sprite sheet, or into a prefab (with its pictures "
            "next to it).";
        info.description =
            "Takes one item per slot from `items` (required slots left out take their default, `hides` applies) or, "
            "with `random`, from kit.random's `seed`; `ramps` (slot -> ramp) recolours an item by lightness. `as` "
            "\"sheet\" (default, mode \"frames\"): stacks the items into the PNG `out` with the clips of the base "
            "sheet. "
            "`as` \"prefab\" BAKES the dressing into `out` (*.prefab.json; it does not need the kit at runtime: for a "
            "character that changes clothes while it plays use CharacterAppearance). Frames: a Sprite and a "
            "SpriteAnimator on the baked sheet <out>.png. Rig: a copy of the kit's rig where each dressed bone's "
            "`<bone>_art` is one stacked picture, <out>_parts/<bone>.png (same size per bone); other bones keep their "
            "art. A rig kit has no sheet. One recipe on every file: assets.regenerate of any remakes all. Needs "
            "`overwrite` to replace. Result: {out, as, kit, layers, appearance, hidden, imageSize, sheet, written, "
            "undo (kit.restore)}. See docs/animation/ANIMATION_KITS.md, \"Commands\". "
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
                   {"as", Json::object({{"enum", Json::array({"sheet", "prefab"})},
                                        {"default", "sheet"},
                                        {"description", "\"sheet\": bake one sprite sheet (mode frames). \"prefab\": "
                                                        "bake a prefab with its pictures next to it (both modes)."}})},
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
        info.summary =
            "Put back the pictures, the prefab and the assets.json entries that kit.compose replaced (its undo), "
            "or delete the new ones.";
        info.description =
            "The undo that kit.compose returns. One picture: writes `png` (base64 of the old file) to `path`, or "
            "deletes the file when `png` is null, and sets the assets.json entry of `path` to `entry` (null "
            "removes it); result {path, restored, deleted, undo}. Several files (a prefab and its pictures): "
            "`files`, each {path, data (base64 or null), entry}, all put back together; result {files, restored, "
            "deleted, undo}. `undo` is the call that redoes it. Use the `undo` of kit.compose as it is.";
        info.inputSchema = Json::object(
            {{"type", "object"},
             {"additionalProperties", false},
             {"properties",
              props_of(
                  {{"path", str("The picture, project-relative, ending in .png (with `png` and `entry`).")},
                   {"files",
                    Json::object(
                        {{"type", "array"},
                         {"description", "Several files to put back together: [{path, data, entry}]."},
                         {"items",
                          Json::object(
                              {{"type", "object"},
                               {"properties",
                                props_of(
                                    {{"path",
                                      Json::object({{"type", "string"},
                                                    {"x-fa-path", "write"},
                                                    {"description", "A .png or .prefab.json of the project."}})},
                                     {"data", Json::object({{"type", Json::array({"string", "null"})},
                                                            {"description",
                                                             "Base64 of the file to put back; null deletes it."}})},
                                     {"entry",
                                      Json::object({{"type", Json::array({"object", "null"})},
                                                    {"description",
                                                     "The assets.json entry to put back; null removes it."}})}})}})}})},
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
