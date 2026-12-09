// style.ignore and style.set_role: scope the style rules of assets.json to the assets they are meant for (docs/ASSETS.md,
// "Scoping the style rules"). They edit the `style.ignore` list and the `style.roles` object; the style checks
// (assets.check_art, project.validate) read them through fa/tooling/style_guide.h and report what they skipped.
#include <algorithm>
#include <format>

#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/tooling/style_guide.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

using tooling_detail::arg_bool;
using tooling_detail::arg_string;

// A project-relative file, folder ending in "/" or glob, normalized like the style parser does.
std::string pattern_arg(const char* command, const Json& a, const char* key) {
    const std::string raw = arg_string(a, key, true);
    const std::string norm = fs::normalize(raw);
    // Only a `..` path segment climbs out (a name such as "a..b.png" is fine).
    bool climbs = false;
    for (const std::string& seg : split(replace_all(raw, "\\", "/"), '/')) climbs = climbs || seg == "..";
    if (norm.empty() || climbs || norm.front() == '/' || (norm.size() > 1 && norm[1] == ':'))
        arg_error(command, std::string("/") + key, "'" + raw + "' is not a path inside the project.",
                  "Use a project-relative file (\"assets/art/flame.png\"), a folder ending in a slash (\"assets/ui/\") "
                  "or a glob (\"assets/ui/**\").");
    return norm + (raw.back() == '/' && norm.back() != '/' ? "/" : "");
}

std::vector<std::string> rule_list(const char* command, const Json& a) {
    std::vector<std::string> out;
    if (!a.contains("rules") || a["rules"].is_null()) return out;
    if (!a["rules"].is_array())
        arg_error(command, "/rules", "expected a list of rule names, got " + describe_json_value(a["rules"]) + ".",
                  "Example: [\"texelsPerUnit\", \"lightDirection\"]; leave it out for every rule.");
    for (std::size_t i = 0; i < a["rules"].size(); ++i) {
        const Json& r = a["rules"][i];
        const std::string at = "/rules/" + std::to_string(i);
        if (!r.is_string())
            arg_error(command, at, "a rule name must be a string, got " + describe_json_value(r) + ".",
                      "Example: \"texelsPerUnit\".");
        const std::string name = r.get<std::string>();
        const auto& known = style_rule_names();
        if (std::find(known.begin(), known.end(), name) == known.end())
            arg_error(command, at, "unknown style rule '" + name + "'. " + did_you_mean(name, known, 16),
                      "A name also covers the rules under it: \"outline\" is outline.color and outline.width.");
        if (std::find(out.begin(), out.end(), name) == out.end()) out.push_back(name);
    }
    return out;
}

std::string entry_path(const Json& e) {
    const std::string text = e.is_string() ? e.get<std::string>()
                             : e.is_object() && e.contains("path") && e["path"].is_string()
                                 ? e["path"].get<std::string>()
                                 : std::string();
    return text.empty() ? text
                        : fs::normalize(text) + (text.back() == '/' && fs::normalize(text).back() != '/' ? "/" : "");
}

Json style_ignore(const std::string& projectDir, const Json& a) {
    const char* cmd = "style.ignore";
    check_arg_keys(cmd, a, "", {"path", "rules", "remove"});
    const std::string path = pattern_arg(cmd, a, "path");
    const std::vector<std::string> rules = rule_list(cmd, a);
    const bool remove = arg_bool(a, "remove", false);
    ProjectRootGuard root(projectDir);
    require_usable_manifest(projectDir);
    std::vector<std::string> notes;
    if (path.find_first_of("*?") == std::string::npos && path.back() != '/' && !fs::exists(path))
        notes.push_back("'" + path + "' does not exist yet; the entry applies when the file does.");
    Json result;
    bool changed = false;
    std::string failure;
    auto r = assets::update_manifest([&](Json& doc) {
        if (!doc.contains("style") || !doc["style"].is_object()) doc["style"] = Json::object();
        Json& style = doc["style"];
        if (!style.contains("ignore") || !style["ignore"].is_array()) style["ignore"] = Json::array();
        Json& list = style["ignore"];
        std::size_t at = list.size();
        for (std::size_t i = 0; i < list.size(); ++i)
            if (entry_path(list[i]) == path) at = i;
        // "whole": every rule is skipped (a plain string, or an object with no `rules`, which the style parser reads the same way)
        const bool whole = at < list.size() && (list[at].is_string() || !list[at].contains("rules") ||
                                                !list[at]["rules"].is_array() || list[at]["rules"].empty());
        const Json before = at < list.size() ? list[at] : Json();
        if (remove) {
            if (at == list.size()) {
                notes.push_back("Nothing to remove: no style.ignore entry names '" + path + "'.");
            } else if (rules.empty()) {
                list.erase(list.begin() + at);
                changed = true;
            } else if (whole) {
                failure = "'" + path +
                          "' is ignored for every rule, so single rules cannot be taken back. Remove the entry (no "
                          "`rules`), then ignore the rules you want.";
            } else {
                Json left = Json::array();
                for (const Json& n : list[at]["rules"]) {
                    const bool drop = std::find(rules.begin(), rules.end(), n.get<std::string>()) != rules.end();
                    if (!drop) left.push_back(n);
                    changed = changed || drop;
                }
                if (left.empty())
                    list.erase(list.begin() + at);
                else
                    list[at]["rules"] = left;
            }
        } else if (rules.empty()) {
            if (whole) {
                notes.push_back("'" + path + "' was already ignored for every rule.");
            } else {
                if (at < list.size()) {
                    notes.push_back("'" + path + "' was ignored only for " + before["rules"].dump() +
                                    "; it is now ignored for every rule.");
                    list[at] = path;
                } else
                    list.push_back(path);
                changed = true;
            }
        } else if (whole) {
            notes.push_back("'" + path + "' is already ignored for every rule, which includes " + join(rules, ", ") +
                            ".");
        } else if (at == list.size()) {
            list.push_back(Json::object({{"path", path}, {"rules", rules}}));
            changed = true;
        } else {
            Json merged = list[at]["rules"].is_array() ? list[at]["rules"] : Json::array();
            for (const std::string& n : rules)
                if (std::find(merged.begin(), merged.end(), Json(n)) == merged.end()) {
                    merged.push_back(n);
                    changed = true;
                }
            list[at]["rules"] = merged;
        }
        result = Json::object({{"ignore", list}});
        if (list.empty()) style.erase("ignore");
        if (style.empty()) doc.erase("style");
    });
    if (!failure.empty()) arg_error(cmd, "/rules", failure, "Nothing was changed.");
    if (!r) fail("manifest_failed", r.error().message, r.error().hint);
    if (!result.contains("ignore")) result["ignore"] = Json::array();
    result["path"] = path;
    result["changed"] = changed;
    if (!notes.empty()) result["notes"] = notes;
    result["next"] = remove ? "assets.check_art lists the rules again for this file."
                            : "assets.check_art and project.validate skip these rules for the file; assets.check_art "
                              "lists them under `styleSkipped` with the reason.";
    return result;
}

Json style_set_role(const std::string& projectDir, const Json& a) {
    const char* cmd = "style.set_role";
    check_arg_keys(cmd, a, "", {"path", "role", "remove"});
    const std::string path = pattern_arg(cmd, a, "path");
    const bool remove = arg_bool(a, "remove", false);
    std::string role;
    if (!remove) {
        role = arg_string(a, "role", true);
        const auto& known = style_roles();
        if (std::find(known.begin(), known.end(), role) == known.end())
            arg_error(cmd, "/role",
                      "unknown role '" + role + "'. " + did_you_mean(role, known) + " Valid: ui, icon, effect.",
                      "A role is ui, icon or effect.");
    }
    ProjectRootGuard root(projectDir);
    require_usable_manifest(projectDir);
    bool changed = false;
    Json roles;
    auto r = assets::update_manifest([&](Json& doc) {
        if (!doc.contains("style") || !doc["style"].is_object()) doc["style"] = Json::object();
        Json& style = doc["style"];
        if (!style.contains("roles") || !style["roles"].is_object()) style["roles"] = Json::object();
        Json& map = style["roles"];
        // the key as written may differ from the normalized one: find it by its normalized form
        std::string key;
        for (auto it = map.begin(); it != map.end(); ++it)
            if (entry_path(Json(it.key())) == path) key = it.key();
        if (remove) {
            if (!key.empty()) {
                map.erase(key);
                changed = true;
            }
        } else if (key.empty() || map[key] != role) {
            if (!key.empty()) map.erase(key);
            map[path] = role;
            changed = true;
        }
        roles = map;
        if (map.empty()) style.erase("roles");
        if (style.empty()) doc.erase("style");
    });
    if (!r) fail("manifest_failed", r.error().message, r.error().hint);
    Json out = Json::object({{"path", path}, {"changed", changed}, {"roles", roles}});
    out["next"] = "The rules this role turns off are listed in docs.read ASSETS (\"Scoping the style rules\"); "
                  "assets.check_art reports each skipped rule with its reason.";
    return out;
}

bool is_reference_file(const std::string& path) {
    static const std::vector<std::string> ext = {".png", ".jpg", ".jpeg", ".webp", ".gif", ".mpg"};
    return std::find(ext.begin(), ext.end(), fs::extension(path)) != ext.end();
}

Json style_add_reference(const std::string& projectDir, const Json& a) {
    const char* cmd = "style.add_reference";
    check_arg_keys(cmd, a, "", {"path", "authority", "note"});
    const std::string raw = arg_string(a, "path", true);
    const std::string path = fs::normalize(raw);
    bool climbs = false;
    for (const std::string& seg : split(replace_all(raw, "\\", "/"), '/')) climbs = climbs || seg == "..";
    if (path.empty() || climbs || path.front() == '/' || (path.size() > 1 && path[1] == ':'))
        arg_error(cmd, "/path", "'" + raw + "' is not a path inside the project.",
                  "Use a project-relative picture or .mpg video (\"assets/style/hero.png\").");
    std::vector<std::string> authority;
    const std::vector<std::string> known(kReferenceAuthorities.begin(), kReferenceAuthorities.end());
    if (a.contains("authority") && !a["authority"].is_null()) {
        if (!a["authority"].is_array())
            arg_error(cmd, "/authority",
                      "expected a list of dimensions, got " + describe_json_value(a["authority"]) + ".",
                      "Example: [\"look\", \"palette\"]; leave it out to rule every dimension.");
        for (std::size_t i = 0; i < a["authority"].size(); ++i) {
            const Json& v = a["authority"][i];
            const std::string at = "/authority/" + std::to_string(i);
            if (!v.is_string())
                arg_error(cmd, at, "an authority must be a string, got " + describe_json_value(v) + ".",
                          "Valid: look, palette, ui, motion, camera.");
            const std::string name = v.get<std::string>();
            if (std::find(known.begin(), known.end(), name) == known.end())
                arg_error(cmd, at, "unknown authority '" + name + "'. " + did_you_mean(name, known),
                          "Valid: look, palette, ui, motion, camera.");
            if (std::find(authority.begin(), authority.end(), name) == authority.end()) authority.push_back(name);
        }
    }
    std::string note;
    if (a.contains("note") && !a["note"].is_null()) {
        if (!a["note"].is_string())
            arg_error(cmd, "/note", "expected a string, got " + describe_json_value(a["note"]) + ".",
                      "Say what to take from the reference: \"the colours, not the shapes\".");
        note = a["note"].get<std::string>();
    }
    ProjectRootGuard root(projectDir);
    require_usable_manifest(projectDir);
    if (!is_reference_file(path))
        arg_error(cmd, "/path", "'" + path + "' is not a picture or video type a reference can be.",
                  "Use a png, jpg, webp or gif picture, or an .mpg video (assets.import turns other video formats into "
                  ".mpg).");
    if (!fs::exists(path)) {
        std::vector<std::string> files;
        for (const std::string& f : fs::list(".", true))
            if (is_reference_file(f)) files.push_back(f);
        arg_error(cmd, "/path", "'" + path + "' does not exist in the project. " + did_you_mean(path, files, 8),
                  "References are read, never copied into the game: put the file in the project folder first "
                  "(for example under assets/style/).");
    }
    Json entry = path;
    if (!authority.empty() || !note.empty()) {
        entry = Json::object({{"path", path}});
        if (!authority.empty()) entry["authority"] = authority;
        if (!note.empty()) entry["note"] = note;
    }
    bool changed = false;
    bool added = false;
    Json references;
    auto r = assets::update_manifest([&](Json& doc) {
        if (!doc.contains("style") || !doc["style"].is_object()) doc["style"] = Json::object();
        Json& style = doc["style"];
        if (!style.contains("references") || !style["references"].is_array()) style["references"] = Json::array();
        Json& list = style["references"];
        std::size_t at = list.size();
        const std::string wanted = style_reference_key(path);
        for (std::size_t i = 0; i < list.size(); ++i) {
            const Json& e = list[i];
            const std::string p = e.is_string() ? e.get<std::string>()
                                  : e.is_object() && e.contains("path") && e["path"].is_string()
                                      ? e["path"].get<std::string>()
                                      : std::string();
            // paths are case-insensitive on Windows and macOS (not on Linux): there `Assets/A.png` updates `assets/a.png`
            if (!p.empty() && style_reference_key(fs::normalize(p)) == wanted) {
                at = i;
                break;  // the first match: a later duplicate (a hand-edited file) is the parser's to report
            }
        }
        if (at == list.size()) {
            list.push_back(entry);
            added = changed = true;
        } else if (list[at] != entry) {
            list[at] = entry;
            changed = true;
        }
        references = list;
    });
    if (!r) fail("manifest_failed", r.error().message, r.error().hint);
    Json out = Json::object({{"path", path}, {"changed", changed}, {"added", added}, {"references", references}});
    out["next"] = "assets.review and the image generators send the references that rule look or palette; "
                  "review.compare measures a picture against one (docs.read ASSETS, \"House style\").";
    return out;
}

}  // namespace

void register_style_commands(CommandRegistry& registry, const std::string& projectDir) {
    {
        CommandInfo info;
        info.name = "style.ignore";
        info.category = "assets";
        info.readOnly = false;
        info.summary = "Skip style rules for a file, folder or glob (all rules, or only the rules you name); recorded "
                       "in assets.json style.ignore.";
        info.description =
            "Adds {path, rules} to `style.ignore` of assets.json, so the style checks (assets.check_art, "
            "project.validate) do not judge those rules for the asset. `path` is a "
            "project-relative file, a folder ending in a slash (\"assets/ui/\") or a glob (\"assets/fx/**\"). `rules` "
            "names the rules to skip: outline (outline.color, outline.width), value "
            "(value.min, value.max), saturation, lightDirection, texelsPerUnit, pixelArt (pixelArt.edges, "
            "pixelArt.colours), palette (palette.offShare), maxColorsPerSprite; without `rules` every rule is skipped "
            "for the path (the old plain-path entry). Naming only the rules that do not fit keeps the others checking, "
            "so a real problem is not hidden. assets.check_art still checks a file "
            "you name, and lists what it left out under `styleSkipped` with the reason. To skip by kind of asset "
            "instead, give it a role: style.set_role or assets.set_provenance `role`. "
            "`remove: true` takes an entry (or, with `rules`, those rules of it) back. Example: "
            "{\"path\":\"assets/art/flame.png\",\"rules\":[\"texelsPerUnit\",\"lightDirection\"]}";
        info.inputSchema =
            Json::parse(R"({"type":"object","required":["path"],"additionalProperties":false,"properties":{
          "path":{"type":"string","description":"Project-relative file, folder ending in a slash, or glob (* and ? stay inside a folder, ** crosses folders)."},
          "rules":{"type":"array","items":{"type":"string"},"description":"Rules to skip: outline, outline.color, outline.width, value, value.min, value.max, saturation, saturation.min, saturation.max, lightDirection, texelsPerUnit, pixelArt, pixelArt.edges, pixelArt.colours, palette, palette.offShare, maxColorsPerSprite. Omit for every rule."},
          "remove":{"type":"boolean","default":false,"description":"Take the entry back (with `rules`: only those rules)."}}})");
        registry.add(info, [projectDir](const Json& args) { return style_ignore(projectDir, args); });
    }
    {
        CommandInfo info;
        info.name = "style.set_role";
        info.category = "assets";
        info.readOnly = false;
        info.summary = "Give every asset that matches a path or glob a role (ui, icon, effect); the style rules that "
                       "do not apply to the role are turned off for them.";
        info.description = "Writes `style.roles[path] = role` in assets.json. A role names what the picture is for, so "
                           "the style checks leave out the rules that do not apply to it: ui and icon turn "
                           "off texelsPerUnit and lightDirection (an interface picture is not on a mesh and is shaded "
                           "as drawn); effect (a flame, a spark: lit by itself) also turns off outline, value "
                           "and saturation. The rules that are not turned off keep checking. A role set in an asset's "
                           "provenance (assets.set_provenance `role`) wins over a glob. assets.check_art "
                           "lists every skipped rule under `styleSkipped` with the role and where it came from. "
                           "`remove: true` deletes the glob; a role in an asset's provenance is taken back "
                           "with assets.set_provenance `role` \"\". "
                           "Example: {\"path\":\"assets/ui/**\",\"role\":\"ui\"}";
        info.inputSchema =
            Json::parse(R"({"type":"object","required":["path"],"additionalProperties":false,"properties":{
          "path":{"type":"string","description":"Project-relative file, folder ending in a slash, or glob (\"assets/ui/**\")."},
          "role":{"type":"string","enum":["ui","icon","effect"],"description":"What the pictures are for. Required unless `remove`."},
          "remove":{"type":"boolean","default":false,"description":"Delete the role of this path."}}})");
        registry.add(info, [projectDir](const Json& args) { return style_set_role(projectDir, args); });
    }
    {
        CommandInfo info;
        info.name = "style.add_reference";
        info.category = "assets";
        info.readOnly = false;
        info.summary = "Add a reference picture or video to the house style (assets.json style.references), with the "
                       "dimensions it rules and a note; an entry with the same path is updated.";
        info.description =
            "Writes an entry of `style.references` in assets.json. A reference is a picture (png, jpg, webp, gif) or "
            "an .mpg video (other video formats are imported to .mpg by assets.import) that stays in the project "
            "folder: it is read, measured and shown, never copied into the game. `authority` names the "
            "dimensions it rules: look (how it is drawn), palette (its colours), ui (the interface), motion (how "
            "things move and how fast it cuts), camera (the framing); without it the reference rules all five. "
            "Each tool sends only the references that rule what it judges or makes: assets.review and the image "
            "generators use look and palette. `note` says what to take from it. An entry with the same path is "
            "updated, so call it again to change the authority; with neither authority nor note the entry is "
            "written as a plain path string. Example: {\"path\":\"assets/style/mood.png\",\"authority\":[\"palette\"],"
            "\"note\":\"the colours of the dusk, not the shapes\"}";
        info.inputSchema =
            Json::parse(R"({"type":"object","required":["path"],"additionalProperties":false,"properties":{
          "path":{"type":"string","description":"Project-relative picture (png, jpg, webp, gif) or .mpg video that exists in the project."},
          "authority":{"type":"array","items":{"type":"string","enum":["look","palette","ui","motion","camera"],"description":"A dimension the reference rules."},"description":"The dimensions this reference rules: look, palette, ui, motion, camera. Omit for all of them."},
          "note":{"type":"string","description":"What to take from the reference, in your words (shown to the AI critic)."}}})");
        registry.add(info, [projectDir](const Json& args) { return style_add_reference(projectDir, args); });
    }
    declare_command_capabilities(registry, {{"style.add_reference", capability_sets::writes_project()},
                                            {"style.ignore", capability_sets::writes_project()},
                                            {"style.set_role", capability_sets::writes_project()}});
}

}  // namespace fa::assets_detail
