// assets.regenerate: makes a made asset again from the recipe its provenance records (assets_recipe.cpp), through the command
// registry, so any command that writes `provenance.recipe` works with no list of commands here.
#include <format>
#include <map>
#include <set>

#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/strings.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

constexpr const char* kCommand = "assets.regenerate";
// The anim commands that make a file from a recipe; the other writing anim3d.* commands (set_keys, restore, ik3d.key...) are hand edits.
constexpr const char* kAnimRecipeCommands[] = {"anim3d.generate", "anim3d.retarget",      "anim3d.clean",
                                               "anim3d.mirror",   "anim3d.motion_db",     "anim2d.generate",
                                               "audio.visemes",   "anim3d.make_additive", "anim3d.aim_offset"};

// True for a command regenerate may run again from a recipe: a writing assets.* maker (not regenerate itself) or one of kAnimRecipeCommands (also audio.visemes).
bool is_recipe_command(const CommandInfo& info) {
    if (info.name == kCommand || info.readOnly) return false;
    if (info.category == "assets") return true;
    for (const char* name : kAnimRecipeCommands)
        if (info.name == name) return true;
    return false;
}

constexpr std::size_t kComparedShown = 8;  // inputs listed per skipped or failed asset in the reply

// One command call that makes one or more assets (assets.draw_icon makes the icon and its Android foreground; a texture its
// normal map; assets.draw_capsules a file per store size): the assets with the same command and arguments are one group.
struct Group {
    std::string command;
    Json args;                         // the recipe's args
    Json recipe;                       // the first output's recipe (inputs are the same for all)
    std::vector<std::string> outputs;  // asset paths, in the order of assets.json
    std::vector<std::string> deps;     // outputs of other groups that this group reads
};

// What a file was before the run: enough to say what changed after it.
struct Snapshot {
    bool exists = false;
    std::uint64_t bytes = 0;
    std::string sha;
    std::optional<Image> image;  // png/jpg/... outputs, to compare pixels
    Json sheet;
    Json provenance;
};

Snapshot snapshot(const std::string& projectDir, const std::string& rel, const Json& entry,
                  const ImportLimits& limits) {
    Snapshot s;
    const stdfs::path file = fs::path_from_utf8(projectDir) / fs::path_from_utf8(rel);
    std::error_code ec;
    s.exists = stdfs::is_regular_file(file, ec);
    if (entry.is_object()) {
        s.sheet = entry.value("sheet", Json());
        s.provenance = entry.value("provenance", Json());
    }
    if (!s.exists) return s;
    s.bytes = stdfs::file_size(file, ec);
    if (auto h = sha256_file_hex(file); h.ok()) s.sha = *h;
    if (assets::kind_of(rel) == assets::AssetKind::Texture) {
        auto img = load_image(file, limits);
        if (img.ok()) s.image = std::move(*img);
    }
    return s;
}

Json manifest_entry(const std::string& projectDir, const std::string& rel) {
    auto text = tooling_detail::read_file(fs::path_from_utf8(projectDir) / assets::kManifestFile);
    if (!text) return Json::object();
    auto parsed = parse_json(*text, assets::kManifestFile);
    if (!parsed.ok() || !parsed->is_object() || !parsed->contains("assets") || !(*parsed)["assets"].is_object())
        return Json::object();
    auto it = (*parsed)["assets"].find(rel);
    return it == (*parsed)["assets"].end() ? Json::object() : *it;
}

// How `now` differs from `before`: one of "created", "unchanged", "pixels changed", "bytes changed (same pixels)".
Json describe_change(const Snapshot& before, const Snapshot& after, const Json& afterEntry) {
    Json out = Json::object();
    std::string summary;
    if (!after.exists)
        summary = "missing";
    else if (!before.exists)
        summary = "created";
    else if (before.sha == after.sha)
        summary = "unchanged";
    else if (before.image && after.image)
        summary = before.image->width == after.image->width && before.image->height == after.image->height &&
                          before.image->rgba == after.image->rgba
                      ? "bytes changed (same pixels)"
                      : "pixels changed";
    else
        summary = "bytes changed";
    out["result"] = summary;
    out["changed"] = summary != "unchanged";
    out["bytes"] = Json::object({{"before", before.bytes}, {"after", after.bytes}});
    if (before.image && after.image &&
        (before.image->width != after.image->width || before.image->height != after.image->height))
        out["size"] = Json::object({{"before", Json::array({before.image->width, before.image->height})},
                                    {"after", Json::array({after.image->width, after.image->height})}});
    else if (after.image)
        out["size"] = Json::array({after.image->width, after.image->height});
    const Json sheetAfter = afterEntry.is_object() ? afterEntry.value("sheet", Json()) : Json();
    if (before.sheet != sheetAfter) out["layout"] = Json::object({{"before", before.sheet}, {"after", sheetAfter}});
    return out;
}

[[noreturn]] void no_recipe(const std::string& rel, const Json& entry) {
    const Json prov = entry.is_object() ? entry.value("provenance", Json()) : Json();
    if (!prov.is_object())
        fail("no_recipe", "'" + rel + "' has no provenance record, so there is no recipe to run.",
             "Only assets made by the offline makers (assets.rasterize_svg, assets.animate_svg, assets.synth_sound...) "
             "record one. Make the asset with the command again, or edit the file by hand.");
    const std::string origin = prov.value("origin", std::string());
    if (origin == "generated" && prov.contains("model"))
        fail("not_regenerable",
             "'" + rel + "' was made by the image provider " + prov.value("provider", std::string("a provider")) +
                 "; a provider asset is not regenerated (it would cost money and give a different picture).",
             "Call assets.generate_image (or the provider command that made it) again for a new take, with `overwrite: "
             "true`.");
    if (origin == "imported")
        fail("not_regenerable",
             "'" + rel + "' was imported" +
                 (prov.contains("source") ? " from '" + prov.value("source", std::string()) + "'" : std::string()) +
                 ", not made by a command.",
             "Run assets.import again on the source file with `overwrite: true` if it changed.");
    fail("no_recipe",
         "'" + rel + "' has a provenance record but no recipe, so it was made before recipes existed or by hand.",
         "Make it with its command again (the command records its recipe now), or edit the file by hand.");
}

// What assets.json says about `outputs` in the `provenance.files` of its records (the hash of each file a maker wrote).
struct Account {
    // A record of `command` itself lists one: that maker replaces its unchanged files without `overwrite` and refuses the
    // ones changed since.
    bool own = false;
    // An output that belongs to a set another command made and that was changed by hand since.
    std::string changed;
    std::string changedBy;  // the command that made the set
};

// True when the picture `rel` is what the last run of its own recipe wrote: a bake keeps its recipe inside the file, and a
// picture saved by another program does not carry the recipe assets.json records.
bool written_by_its_recipe(const std::string& projectDir, const std::string& rel) {
    const Json entry = manifest_entry(projectDir, rel);
    const Json recorded = entry.is_object() ? recipe_of(entry) : Json();
    return !recorded.is_null() && recipe_from_png_file(projectDir, rel) == recorded;
}

Account account_of(const std::string& projectDir, const std::string& command, const std::vector<std::string>& outputs) {
    Account account;
    auto text = tooling_detail::read_file(fs::path_from_utf8(projectDir) / assets::kManifestFile);
    if (!text) return account;
    auto parsed = parse_json(*text, assets::kManifestFile);
    if (!parsed.ok() || !parsed->is_object() || !parsed->contains("assets") || !(*parsed)["assets"].is_object())
        return account;
    for (const auto& [rel, entry] : (*parsed)["assets"].items()) {
        if (!entry.is_object() || !entry.contains("provenance") || !entry["provenance"].is_object()) continue;
        const Json& prov = entry["provenance"];
        if (!prov.contains("files") || !prov["files"].is_object()) continue;
        const Json recipe = recipe_of(entry);
        const std::string maker = recipe.is_object() ? recipe.value("command", std::string()) : std::string();
        for (const std::string& out : outputs) {
            const auto listed = prov["files"].find(out);
            if (listed == prov["files"].end()) continue;
            if (maker == command) {
                account.own = true;
                continue;
            }
            if (!account.changed.empty() || !listed->is_string()) continue;
            const auto now = sha256_file_hex(fs::path_from_utf8(projectDir) / fs::path_from_utf8(out));
            if (now.ok() && *now != listed->get<std::string>() && !written_by_its_recipe(projectDir, out)) {
                account.changed = out;
                account.changedBy = maker.empty() ? "another command" : maker;
            }
        }
    }
    return account;
}

Json run_group(const CommandRegistry& registry, const std::string& projectDir, const Group& g, bool single) {
    const ImportLimits limits = project_import_limits(projectDir);
    Json item = Json::object({{"command", g.command}, {"outputs", Json(g.outputs)}});
    const Account account = account_of(projectDir, g.command, g.outputs);
    if (!account.own && !account.changed.empty()) {
        const std::string message = "'" + account.changed + "' is part of what " + account.changedBy +
                                    " made and was changed by hand since, so it was not written.";
        const std::string hint = "To replace it with a new one, run " + g.command + " " + g.args.dump() + ".";
        if (single) fail("exists", message, hint);
        item["error"] = Json::object({{"code", "exists"}, {"message", message}, {"hint", hint}});
        return item;
    }
    std::map<std::string, Snapshot> before;
    for (const std::string& rel : g.outputs)
        before[rel] = snapshot(projectDir, rel, manifest_entry(projectDir, rel), limits);

    Json args = g.args;
    // a model bake repeats the knob values it recorded; when the document no longer allows them it bakes the defaults and warns
    // (the same as bake_model_documents_if_needed), instead of failing with invalid_document
    if (g.command == "model.bake" && args.is_object()) args.erase("knobs");
    // Overwriting is forced only for a maker that cannot tell its own files from the ones a person changed.
    if (const CommandInfo* info = registry.info(g.command); info && !account.own &&
                                                            info->inputSchema.contains("properties") &&
                                                            info->inputSchema["properties"].contains("overwrite"))
        args["overwrite"] = true;
    CommandResult r = registry.call(g.command, args);
    if (!r.ok) {
        const std::string message = r.error.value("message", std::string("the command failed"));
        std::string hint = r.error.value("hint", std::string());
        if (account.own && r.error.value("code", std::string()) == "exists") {
            Json forced = args;
            forced["overwrite"] = true;
            hint = "assets.regenerate keeps what was changed by hand, so nothing was written. To replace it with a new "
                   "one, run " +
                   g.command + " " + forced.dump() + ".";
        }
        if (single)
            fail(r.error.value("code", std::string("failed")).c_str(),
                 "Making '" + g.outputs.front() + "' again with " + g.command + " failed: " + message, hint);
        item["error"] = Json::object(
            {{"code", r.error.value("code", std::string("failed"))}, {"message", message}, {"hint", hint}});
        return item;
    }
    if (r.result.is_object() && r.result.contains("warnings")) item["warnings"] = r.result["warnings"];
    if (g.command == "model.bake" && r.result.is_object() && r.result.contains("baked") &&
        r.result["baked"].is_array()) {
        Json bakeWarnings = Json::array();
        for (const Json& b : r.result["baked"])
            if (b.is_object() && b.contains("warnings") && b["warnings"].is_array())
                for (const Json& w : b["warnings"]) bakeWarnings.push_back(w);
        if (!bakeWarnings.empty()) item["warnings"] = std::move(bakeWarnings);
    }

    Json changes = Json::object();
    bool any = false;
    for (const std::string& rel : g.outputs) {
        // The new provenance carries the new recipe and date; what a person recorded since (license, author, notes) stays.
        const Json fresh = manifest_entry(projectDir, rel);
        const Json& old = before[rel].provenance;
        Json merged = fresh.is_object() ? fresh.value("provenance", Json()) : Json();
        if (old.is_object() && merged.is_object()) {
            merged = old;
            for (const char* key : {"recipe", "date", "files"}) {
                if (fresh["provenance"].contains(key))
                    merged[key] = fresh["provenance"][key];
                else
                    merged.erase(key);
            }
        }
        // A maker that draws a picture clears its `sheet` (new pixels, old grid unknown); the same picture made again keeps the grid
        // that was recorded for it (a rasterized picture sliced in place).
        bool keepSheet =
            !before[rel].sheet.is_null() && !(fresh.is_object() && fresh.contains("sheet")) && before[rel].image;
        if (keepSheet) {
            const Snapshot now = snapshot(projectDir, rel, fresh, limits);
            keepSheet = now.image && now.image->width == before[rel].image->width &&
                        now.image->height == before[rel].image->height;
        }
        if (merged != (fresh.is_object() ? fresh.value("provenance", Json()) : Json()) || keepSheet) {
            ProjectRootGuard root(projectDir);
            (void)assets::update_entry(rel, [&](Json& e) {
                if (merged.is_object()) e["provenance"] = merged;
                if (keepSheet) e["sheet"] = before[rel].sheet;
            });
        }
        const Snapshot after = snapshot(projectDir, rel, manifest_entry(projectDir, rel), limits);
        changes[rel] = describe_change(before[rel], after, manifest_entry(projectDir, rel));
        any = any || changes[rel].value("changed", false);
    }
    item["changes"] = changes;
    item["changed"] = any;
    return item;
}

Json regenerate(const CommandRegistry& registry, const std::string& projectDir, const Json& a) {
    check_arg_keys(kCommand, a, "", {"path", "all", "stale", "dryRun"});
    const std::string pathArg = tooling_detail::arg_string(a, "path", false);
    const bool all = tooling_detail::arg_bool(a, "all", false), staleOnly = tooling_detail::arg_bool(a, "stale", false);
    const bool dryRun = tooling_detail::arg_bool(a, "dryRun", false);
    if ((!pathArg.empty()) + all + staleOnly != 1)
        fail("invalid_argument",
             "Give exactly one of `path` (one asset), `all` (every asset with a recipe) and `stale` (only those whose "
             "source changed).",
             "Example: {\"stale\":true,\"dryRun\":true} lists what is out of date.");

    auto text = tooling_detail::read_file(fs::path_from_utf8(projectDir) / assets::kManifestFile);
    Json doc = Json::object();
    if (text) {
        auto parsed = parse_json(*text, assets::kManifestFile);
        if (!parsed.ok())
            fail("invalid_manifest", parsed.error().message, "Fix assets.json first (factoria validate).");
        if (parsed->is_object()) doc = std::move(*parsed);
    }
    const Json assetsJson = doc.contains("assets") && doc["assets"].is_object() ? doc["assets"] : Json::object();

    std::string wanted;
    Json pngRecipe;  // the recipe inside the picture of `path`, used when assets.json has none for it
    std::vector<std::string> ignoredClaims;  // `ai`, `author` or `license` of that recipe, which are not run
    if (!pathArg.empty()) {
        auto norm = fs::normalize_checked(pathArg);
        if (!norm.ok() || norm->empty())
            fail("invalid_argument", "Invalid path '" + pathArg + "'.",
                 "Use a project-relative path such as \"assets/hero.png\".");
        wanted = *norm;
        auto it = assetsJson.find(wanted);
        // The recipe inside a picture is a note from whoever made the file, not a record of this project: it is used only for a
        // picture assets.json knows nothing about (no entry, or an entry without a provenance record). An entry that says the
        // file was imported, generated by a provider or made by hand keeps its own answer (not_regenerable, no_recipe).
        const bool chunkAllowed =
            it == assetsJson.end() || !it->is_object() || !it->value("provenance", Json()).is_object();
        if (chunkAllowed && (it == assetsJson.end() || recipe_of(*it).is_null()))
            pngRecipe = recipe_from_png_file(projectDir, wanted);
        if (!pngRecipe.is_null()) {
            // a baked PNG says how it was made: a copy from another project can be made again without assets.json's help,
            // but only with a maker's recipe that writes this very picture
            const PngRecipeRefusal refusal = png_recipe_refusal(projectDir, pngRecipe, wanted);
            if (!refusal.reason.empty())
                fail("unsafe_recipe",
                     "The recipe inside '" + wanted + "' (at " + refusal.pointer + ") is not run: " + refusal.reason +
                         ".",
                     !refusal.hint.empty()
                         ? refusal.hint
                         : "A recipe taken from a picture file is trusted less than one in assets.json. "
                           "Read it with assets.inspect {\"path\":\"" +
                               wanted +
                               "\"}; if it is yours, run its command by hand, or make the picture "
                               "again with the maker.");
            // Who made the file, whether an AI did and under which license are claims the project records itself: a recipe taken from a
            // picture cannot write them into assets.json.
            for (const char* key : {"ai", "author", "license"})
                if (pngRecipe["args"].contains(key)) {
                    pngRecipe["args"].erase(key);
                    ignoredClaims.push_back(key);
                }
        } else if (it == assetsJson.end()) {
            std::vector<std::string> keys;
            for (const auto& [k, v] : assetsJson.items())
                if (!recipe_of(v).is_null()) keys.push_back(k);
            fail("not_found", "'" + wanted + "' has no entry in assets.json, so there is no recipe to run.",
                 keys.empty()
                     ? "Make the asset with a maker command (assets.rasterize_svg, assets.animate_svg...) so "
                       "it records its recipe. A PNG baked by one also carries its recipe inside the file, and "
                       "this one carries none."
                     : did_you_mean(wanted, keys));
        } else if (recipe_of(*it).is_null()) {
            no_recipe(wanted, *it);
        }
    }

    Json warnings = Json::array();
    // The groups: assets with a recipe, those with the same command and arguments together, in the order of assets.json.
    std::vector<Group> groups;
    std::map<std::string, std::size_t> byKey;
    std::vector<std::string>
        pendingCandidates;  // candidates of a review sheet nobody answered: their recipe draws the SLOT
    for (const auto& [rel, entry] : assetsJson.items()) {
        const Json recipe = recipe_of(entry);
        if (recipe.is_null()) continue;
        if (const Json prov = entry.value("provenance", Json());
            prov.is_object() && prov.value("candidate", Json()).is_object()) {
            const std::string slot = prov["candidate"].value("slot", std::string());
            if (rel == wanted)
                fail("pending_candidate",
                     "'" + rel + "' is a candidate waiting for a pick, and its recipe would write over '" + slot + "'.",
                     "Pick first: assets.pick {\"slot\":\"" + slot +
                         "\",\"n\":<number>} makes the chosen candidate the slot, and "
                         "then assets.regenerate {\"path\":\"" +
                         slot + "\"} remakes it.");
            pendingCandidates.push_back(rel);
            continue;
        }
        const std::string key = recipe["command"].get<std::string>() + "\n" + recipe["args"].dump();
        auto [it, inserted] = byKey.emplace(key, groups.size());
        if (inserted) groups.push_back({recipe["command"].get<std::string>(), recipe["args"], recipe, {}, {}});
        groups[it->second].outputs.push_back(rel);
    }
    if (!pngRecipe.is_null()) {
        groups.push_back({pngRecipe["command"].get<std::string>(), pngRecipe["args"], pngRecipe, {wanted}, {}});
        warnings.push_back(
            "assets.json has no recipe for '" + wanted +
            "': the recipe comes from the text chunk inside the picture itself. Read it first (assets.inspect) "
            "when the file does not come from this project.");
        if (!ignoredClaims.empty())
            warnings.push_back("The recipe inside '" + wanted + "' carried " +
                               [&] {
                                   std::string list;
                                   for (const std::string& k : ignoredClaims)
                                       list += (list.empty() ? "`" : ", `") + k + "`";
                                   return list;
                               }() +
                               ", which were ignored: the provenance of this file (who made it, whether an AI did, "
                               "its license) is not taken from a picture. Set them with assets.set_provenance.");
    }
    std::map<std::string, std::size_t> producer;  // asset path -> group
    for (std::size_t i = 0; i < groups.size(); ++i)
        for (const std::string& rel : groups[i].outputs) producer[rel] = i;
    for (std::size_t i = 0; i < groups.size(); ++i)
        if (groups[i].recipe.contains("inputs") && groups[i].recipe["inputs"].is_array())
            for (const Json& in : groups[i].recipe["inputs"])
                if (in.is_object() && in.value("path", std::string()).size())
                    if (auto p = producer.find(in["path"].get<std::string>()); p != producer.end() && p->second != i)
                        groups[i].deps.push_back(in["path"].get<std::string>());

    // Which groups to consider, upstream ones first (a sheet sliced from a picture made from an SVG: the picture, then the sheet).
    std::vector<std::size_t> order;
    std::set<std::size_t> seen, wantedGroups;
    for (std::size_t i = 0; i < groups.size(); ++i) {
        if (!wanted.empty() &&
            std::find(groups[i].outputs.begin(), groups[i].outputs.end(), wanted) == groups[i].outputs.end())
            continue;
        wantedGroups.insert(i);
    }
    std::function<void(std::size_t)> visit = [&](std::size_t i) {
        if (!seen.insert(i).second) return;
        if (wanted.empty())
            for (const std::string& dep : groups[i].deps) visit(producer[dep]);
        if (wantedGroups.contains(i)) order.push_back(i);
    };
    for (std::size_t i = 0; i < groups.size(); ++i) visit(i);

    const bool single = !wanted.empty();
    Json regenerated = Json::array(), skipped = Json::array(), failed = Json::array(), would = Json::array();
    for (const std::string& rel : pendingCandidates)
        if (wanted.empty())
            skipped.push_back(
                Json::object({{"outputs", Json::array({rel})},
                              {"reason", "a candidate waiting for assets.pick: its recipe would write over the slot, "
                                         "so pick first (assets.pick {slot, n}), then regenerate the slot"}}));
    for (std::size_t gi : order) {
        const Group& g = groups[gi];
        const RecipeCheck check =
            check_recipe(projectDir, g.recipe);  // now: an upstream asset made again moved its hash
        Json brief = Json::object({{"command", g.command}, {"outputs", Json(g.outputs)}});
        if (!check.missing.empty()) {
            const std::string where = check.missing.front();
            if (single)
                fail("missing_input",
                     "'" + wanted + "' cannot be made again: its input '" + where + "' no longer exists.",
                     "Restore '" + where + "' (version control, or make it again), or run " + g.command +
                         " with another source.");
            Json f = brief;
            f["error"] = Json::object({{"code", "missing_input"},
                                       {"message", "input '" + where + "' no longer exists"},
                                       {"hint", "Restore it, or run " + g.command + " again with another source."}});
            // Every input that is gone (the first kComparedShown), not only the first.
            Json gone = Json::array();
            for (std::size_t i = 0; i < check.missing.size() && i < kComparedShown; ++i)
                gone.push_back(check.missing[i]);
            f["missingInputs"] = std::move(gone);
            f["missingCount"] = check.missing.size();
            failed.push_back(f);
            continue;
        }
        if (staleOnly && !check.stale()) {
            Json s = brief;
            s["reason"] = check.compared.empty()
                              ? "up to date: the recipe records no inputs, so nothing can make it stale"
                              : "up to date: every input below still has the hash the recipe recorded";
            // [{path, sha256}]: the inputs the check hashed now, and the style values it compared. The reply stays small however many
            // inputs a recipe has: `comparedCount` is all of them, `compared` the first kComparedShown.
            Json shown = Json::array();
            for (std::size_t i = 0; i < check.compared.size() && i < kComparedShown; ++i)
                shown.push_back(check.compared[i]);
            s["comparedCount"] = check.compared.size();
            s["compared"] = std::move(shown);
            skipped.push_back(s);
            continue;
        }
        if (const CommandInfo* info = registry.info(g.command); !info || !is_recipe_command(*info)) {
            std::vector<std::string> names;
            for (const CommandInfo* c : registry.list())
                if (is_recipe_command(*c)) names.push_back(c->name);
            const std::string message = info
                                            ? "'" + g.command +
                                                  "' is not an asset maker, and regenerate only runs those (the "
                                                  "assets.* makers, anim3d.generate, anim3d.retarget, anim3d.clean, "
                                                  "anim3d.mirror, anim3d.motion_db, "
                                                  "anim2d.generate and audio.visemes)."
                                            : "the recipe names the command '" + g.command + "', which does not exist.";
            const std::string hint =
                info ? "Edit provenance.recipe in assets.json, or make the asset again with its own command."
                     : (names.empty() ? std::string() : did_you_mean(g.command, names));
            if (single) fail("unknown_command", "Cannot make '" + wanted + "' again: " + message, hint);
            Json f = brief;
            f["error"] = Json::object({{"code", "unknown_command"}, {"message", message}, {"hint", hint}});
            failed.push_back(f);
            continue;
        }
        if (dryRun) {
            Json w = brief;
            w["args"] = g.args;
            w["stale"] = check.stale();
            if (check.stale()) w["changedInputs"] = Json(check.changed);
            would.push_back(w);
            continue;
        }
        if (single)
            for (const std::string& dep : g.deps) {
                const Group& up = groups[producer[dep]];
                if (check_recipe(projectDir, up.recipe).stale())
                    warnings.push_back("'" + dep + "', which '" + wanted +
                                       "' is made from, is itself stale: run assets.regenerate {\"stale\":true} to "
                                       "make both again in order.");
            }
        Json item = run_group(registry, projectDir, g, single);
        (item.contains("error") ? failed : regenerated).push_back(item);
    }

    Json result = Json::object();
    if (dryRun) {
        result["dryRun"] = true;
        result["wouldRun"] = would;
        result["count"] = would.size();
    } else {
        result["regenerated"] = regenerated;
        result["count"] = regenerated.size();
    }
    if (!skipped.empty()) result["skipped"] = skipped;
    if (!failed.empty()) result["failed"] = failed;
    if (!warnings.empty()) result["warnings"] = warnings;
    Json next = Json::array();
    if (groups.empty())
        next.push_back("No asset records a recipe yet. The offline makers (assets.rasterize_svg, assets.draw_icon, "
                       "assets.synth_sound...) write one when they make an asset.");
    else if (dryRun)
        next.push_back("Run it without dryRun to make these assets again.");
    else if (!failed.empty())
        next.push_back("Fix the failed ones (see their hint) and call assets.regenerate again.");
    else
        next.push_back("Look at the pictures (game.screenshot, or open the file) and run factoria validate.");
    result["nextSteps"] = next;
    return result;
}

}  // namespace

void register_regenerate_command(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = kCommand;
    info.category = "assets";
    info.readOnly = false;
    info.summary = "Make a made asset again from the recipe its provenance records, and say what changed.";
    info.description =
        "The offline makers (assets.rasterize_svg, assets.draw_icon, assets.draw_capsules, "
        "assets.generate_texture, assets.synth_sound, assets.generate_loop, assets.pack_atlas, "
        "assets.slice_sheet) record in assets.json `provenance.recipe`: {command, args, inputs: [{path, "
        "sha256}]}, the command that made the asset, the arguments that make the same bytes again and the "
        "project files it read with their hashes. This command runs that recipe through the command registry "
        "(any assets.* command that writes a recipe works, there is no list) with `overwrite: true`, and "
        "reports per file what changed: \"pixels changed\", \"bytes changed (same pixels)\", \"unchanged\" "
        "or \"created\", the size and the `sheet` layout before and after. Give `path` for one asset, `all` "
        "for every asset with a recipe, or `stale` for those whose `inputs` no longer match the files (an "
        "SVG or other source file you edited). Assets that read the output of another (a sheet sliced from a "
        "picture made from an SVG) are made after it, and `stale` looks again at their inputs when their "
        "turn comes. `dryRun` lists what would run and which inputs changed, and changes nothing. Example: "
        "{\"stale\":true} or {\"path\":\"assets/art/coin.png\"}." FA_COMMAND_DETAILS
        "What a person recorded in the provenance (license, author, notes) is kept; the recipe and the date "
        "are new. Several files made by one call (an icon and its foreground, a texture and its normal map, "
        "the capsules of a store) are made once. Provider-made assets (assets.generate_image...) have no "
        "recipe: they would cost money and give a different picture, so asking for one is an error that says "
        "so. `factoria validate` warns about a stale asset with this command in its hint. A PNG made by one of the "
        "makers also carries its recipe inside the file (assets.inspect reads it): with `path`, when assets.json has "
        "no entry for the file, or an entry with no provenance record (a picture copied from another project), the "
        "recipe in the picture is run instead, with a warning; its inputs must exist in this project. That recipe is "
        "trusted less than one in assets.json, so it is refused with `unsafe_recipe` (naming the JSON pointer) unless "
        "its "
        "command is assets.bake_sheet, slice_sheet, rasterize_svg, generate_texture, pack_atlas, animate_svg (no "
        "`prefab` or `layers`), draw_icon, bake_directions, bake_stack, image.bake, image.tileset.extract, "
        "image.make_seamless, image.synthesize, sprite.generate or "
        "kit.compose (`as: \"sheet\"`), it has only that "
        "command's arguments (`ai`, `author` and `license` among them are dropped with a warning: set the provenance "
        "with assets.set_provenance), the files the maker "
        "would write (worked out from the arguments, defaults included) are the file you asked for and others that do "
        "not exist yet, and every path in it is inside the project. assets.draw_capsules and vector.to_rig are never "
        "run from a picture: the error prints their arguments to run by hand. An entry that says the file was "
        "imported, made by a provider or by hand keeps its own answer (`not_regenerable`, `no_recipe`). `all` and "
        "`stale` look at assets.json only.";
    info.inputSchema = Json::parse(R"({
      "type":"object",
      "properties":{
        "path":{"type":"string","description":"Project-relative path of the asset to make again (it must record a recipe)."},
        "all":{"type":"boolean","description":"Make every asset with a recipe again."},
        "stale":{"type":"boolean","description":"Make again only the assets whose recipe inputs (the files they were made from) changed since."},
        "dryRun":{"type":"boolean","description":"List what would run (command, arguments, which inputs changed) and change nothing."}
      }})");
    mark_paths(info.inputSchema, "write", {"path"});
    registry.add(info, [&registry, projectDir](const Json& args) { return regenerate(registry, projectDir, args); });
    // Capabilities (capability.h): it rewrites project files; every command it runs again is called through the registry, so it
    // checks its own capabilities (a recipe of assets.bake_sheet still needs process) against the same caller.
    declare_command_capabilities(registry, {{kCommand, capability_sets::writes_project()}});
}

}  // namespace fa::assets_detail
