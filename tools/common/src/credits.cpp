#include "fa/tooling/credits.h"

#include <algorithm>
#include <cctype>
#include <filesystem>
#include <map>
#include <set>

#include "fa/core/asset_manifest.h"
#include "fa/core/fs.h"
#include "fa/core/notices.h"
#include "fa/core/strings.h"
#include "fa/tooling/licenses.h"
#include "fa/tooling/notices.h"
#include "fa/tooling/project_fs.h"
#include "export_internal.h"
#include "util.h"

namespace fa {

namespace stdfs = std::filesystem;
using tooling_detail::arg_bool;
using tooling_detail::arg_string;

namespace {

std::string text_of(const Json& j, const char* key) {
    auto it = j.find(key);
    return it != j.end() && it->is_string() ? it->get<std::string>() : std::string();
}

std::string pointer_escape(const std::string& s) {
    std::string out;
    for (char c : s) {
        if (c == '~')
            out += "~0";
        else if (c == '/')
            out += "~1";
        else
            out += c;
    }
    return out;
}

std::string lower(std::string s) {
    for (char& c : s) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
    return s;
}

// An asset of the project the checks look at: its record and what the licence says.
struct AssetLicense {
    std::string path;
    const Json* provenance = nullptr;  // null: no record
    std::string licenseId;             // as recorded, may be ""
    std::string licenseText;           // provenance.license
    std::optional<LicenseInfo> info;   // from licenseId, else guessed from the text
    std::string guessed;               // the id guessed from the text when licenseId is empty
    bool idInvalid = false;
    // Words of the licence text or id the table does not know ("CC BY-NC 3.0", "CC-BY-NC-ND-4.0"): what the terms say.
    bool nc = false, nd = false, sa = false;
    bool noRedistribution = false;  // "redistribution prohibited": a game carries its assets
    std::string ncGuess;            // "CC-BY-NC-ND-3.0": the id the words describe
};

// The words of `text` that name a restriction. "NC", "NonCommercial" and "non-commercial" forbid a sold game in any text;
// "ND"/"NoDerivs"/"NoDerivatives" and "SA"/"ShareAlike" are the other Creative Commons conditions, and the short forms
// "NC", "ND" and "SA" count only in a text that says "cc" or "Creative Commons", or inside a hyphenated licence token
// ("by-sa", "BY-NC-ND"); a "Foo SA" or "Painted by Acme SA" is a company. Only words count, so
// "Financial" or "Sand" mean nothing. A '.' stays in a word only between digits ("3.0"), so "non-commercial." is a word.
void read_license_words(AssetLicense& a, const std::string& text) {
    std::vector<std::string> words;
    std::vector<bool> dashBefore;  // the word follows a '-' with no space
    std::string cur;
    bool dash = false, curDash = false;
    for (std::size_t k = 0; k < text.size(); ++k) {
        const unsigned char c = static_cast<unsigned char>(text[k]);
        const bool digitDot = c == '.' && !cur.empty() && std::isdigit(static_cast<unsigned char>(cur.back())) &&
                              k + 1 < text.size() && std::isdigit(static_cast<unsigned char>(text[k + 1]));
        if (std::isalnum(c) || digitDot) {
            if (cur.empty()) curDash = dash;
            cur += static_cast<char>(std::tolower(c));
            dash = false;
        } else {
            if (!cur.empty()) words.push_back(std::move(cur)), dashBefore.push_back(curDash), cur.clear();
            dash = c == '-' && !words.empty();
        }
    }
    if (!cur.empty()) words.push_back(std::move(cur)), dashBefore.push_back(curDash);
    bool cc = false;
    std::string version;
    for (std::size_t i = 0; i < words.size(); ++i) {
        const std::string& w = words[i];
        const std::string next = i + 1 < words.size() ? words[i + 1] : std::string();
        if (w == "cc" || (w == "creative" && next == "commons")) cc = true;
        const std::string after = i + 2 < words.size() ? words[i + 2] : std::string();
        if ((w == "redistribution" && (next == "prohibited" || (next == "not" && after == "allowed"))) ||
            (w == "no" && next == "redistribution" && after.rfind("restriction", 0) != 0))
            a.noRedistribution = true;
    }
    // "by-sa", "by-nc-nd": a short code joined by a hyphen to "by" or to another code.
    auto is_code = [](const std::string& w) { return w == "by" || w == "nc" || w == "nd" || w == "sa"; };
    auto short_form = [&](std::size_t i) { return cc || (dashBefore[i] && i > 0 && is_code(words[i - 1])); };
    for (std::size_t i = 0; i < words.size(); ++i) {
        const std::string& w = words[i];
        const std::string next = i + 1 < words.size() ? words[i + 1] : std::string();
        if ((w == "nc" && short_form(i)) || w == "noncommercial" || (w == "non" && next == "commercial"))
            a.nc = true;
        else if (w == "noderivs" || w == "noderivatives" ||
                 (w == "no" && (next == "derivs" || next == "derivatives")) || (w == "nd" && short_form(i)))
            a.nd = true;
        else if (w == "sharealike" || (w == "share" && next == "alike") || (w == "sa" && short_form(i)))
            a.sa = true;
        else if (version.empty() && w.size() >= 3 && std::isdigit(static_cast<unsigned char>(w[0])) &&
                 w.find('.') != std::string::npos && w.find('.') + 1 < w.size() &&
                 std::all_of(w.begin(), w.end(),
                             [](char ch) { return std::isdigit(static_cast<unsigned char>(ch)) || ch == '.'; }))
            version = w;
    }
    if ((!a.nc && !a.nd && !a.sa) || !cc) return;  // no Creative Commons wording: no id to guess
    a.ncGuess = std::string("CC-BY") + (a.nc ? "-NC" : "") + (a.nd ? "-ND" : "") + (a.sa ? "-SA" : "") +
                (version.empty() ? std::string() : "-" + version);
}

std::vector<AssetLicense> assets_of(const Json& manifest, const std::vector<std::string>& files) {
    std::vector<AssetLicense> out;
    const std::set<std::string> shipped(files.begin(), files.end());
    const Json* records = nullptr;
    if (manifest.is_object()) {
        auto it = manifest.find("assets");
        if (it != manifest.end() && it->is_object()) records = &*it;
    }
    std::set<std::string> seen;
    auto add = [&](const std::string& path, const Json* entry) {
        AssetLicense a;
        a.path = path;
        if (entry && entry->is_object()) {
            auto p = entry->find("provenance");
            if (p != entry->end() && p->is_object()) a.provenance = &*p;
        }
        if (a.provenance) {
            a.licenseId = text_of(*a.provenance, "licenseId");
            a.licenseText = text_of(*a.provenance, "license");
            if (!a.licenseId.empty()) {
                a.info = license_info(a.licenseId);
                a.idInvalid = !a.info.has_value();
                if (a.idInvalid)
                    read_license_words(a, a.licenseId);
                else
                    read_license_words(a, a.licenseText);  // "MIT" with a text that says non-commercial
            } else if (auto g = guess_license_id(a.licenseText)) {
                a.guessed = *g;
                a.info = license_info(*g);
                read_license_words(a, a.licenseText);  // "MIT (non-commercial use only)" starts with an id
            } else {
                read_license_words(a, a.licenseText);
            }
        }
        out.push_back(std::move(a));
    };
    if (records)
        for (const auto& [path, entry] : records->items()) {
            if (!shipped.count(path)) continue;
            seen.insert(path);
            add(path, &entry);
        }
    for (const std::string& file : files)
        if (!seen.count(file) && file.rfind("assets/", 0) == 0 && assets::kind_of(file) != assets::AssetKind::Other)
            add(file, nullptr);
    std::sort(out.begin(), out.end(), [](const AssetLicense& a, const AssetLicense& b) { return a.path < b.path; });
    return out;
}

Json fix_of(const AssetLicense& a, const std::string& licenseId) {
    Json args = Json::object({{"path", a.path}});
    std::string origin = a.provenance ? text_of(*a.provenance, "origin") : std::string();
    args["origin"] = origin.empty() ? "imported" : origin;
    if (a.provenance)
        for (const char* key : {"author", "source", "license", "attribution"})
            if (const std::string v = text_of(*a.provenance, key); !v.empty()) args[key] = v;
    args["licenseId"] = licenseId;
    return Json::object({{"command", "assets.set_provenance"}, {"args", args}});
}

}  // namespace

std::optional<std::string> guess_license_id(const std::string& text) {
    // Letters and digits only, lower case: "CC BY-SA 4.0" -> "ccbysa40".
    std::string key;
    for (char c : text)
        if (std::isalnum(static_cast<unsigned char>(c)))
            key += static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
    if (key.empty()) return std::nullopt;
    for (const LicenseInfo& l : known_licenses()) {
        std::string idKey;
        for (char c : l.id)
            if (std::isalnum(static_cast<unsigned char>(c)))
                idKey += static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
        if (key == idKey) return l.id;
    }
    static const std::pair<const char*, const char*> kAliases[] = {{"cc0", "CC0-1.0"},
                                                                   {"ccby", "CC-BY-4.0"},
                                                                   {"ccbysa", "CC-BY-SA-4.0"},
                                                                   {"ccbync", "CC-BY-NC-4.0"},
                                                                   {"ccbyncsa", "CC-BY-NC-SA-4.0"},
                                                                   {"ccbynd", "CC-BY-ND-4.0"},
                                                                   {"publicdomain", "CC0-1.0"},
                                                                   {"ofl", "OFL-1.1"},
                                                                   {"sil", "OFL-1.1"},
                                                                   {"silopenfontlicense", "OFL-1.1"},
                                                                   {"apache2", "Apache-2.0"},
                                                                   {"apache", "Apache-2.0"},
                                                                   {"bsd", "BSD-3-Clause"},
                                                                   {"bsd3", "BSD-3-Clause"},
                                                                   {"bsd2", "BSD-2-Clause"},
                                                                   {"gpl3", "GPL-3.0-only"},
                                                                   {"lgpl3", "LGPL-3.0-only"},
                                                                   {"zlibl", "Zlib"}};
    for (const auto& [alias, id] : kAliases)
        if (key == alias) return std::string(id);
    // "MIT (the FactorIA template)": the text starts with an id followed by something that is not part of an id.
    for (const LicenseInfo& l : known_licenses()) {
        const std::string id = lower(l.id);
        if (text.size() > id.size() && lower(text.substr(0, id.size())) == id &&
            !std::isalnum(static_cast<unsigned char>(text[id.size()])) && text[id.size()] != '-' &&
            text[id.size()] != '.')
            return l.id;
    }
    return std::nullopt;
}

std::vector<LicenseFinding> check_asset_licenses(const Json& manifest, const std::vector<std::string>& files,
                                                 bool commercial) {
    std::vector<LicenseFinding> out;
    for (const AssetLicense& a : assets_of(manifest, files)) {
        const std::string base = "/assets/" + pointer_escape(a.path) + "/provenance";
        auto add = [&](const char* severity, const char* kind, const std::string& pointer, std::string message,
                       Json fix) {
            out.push_back({severity, kind, a.path, pointer, std::move(message), std::move(fix)});
        };
        const bool hasText = !a.licenseText.empty();
        if (!a.provenance || (a.licenseId.empty() && !hasText)) {
            add("warning", "noLicense", a.provenance ? base : "/assets/" + pointer_escape(a.path),
                a.provenance ? "the provenance record has no licence (license or licenseId)"
                             : "no provenance record, so no licence is known",
                fix_of(a, "<SPDX id, e.g. CC0-1.0>"));
            continue;
        }
        // A licence the table does not know whose words forbid a sold game (or limit it): said as the known ones are.
        // `onlyNc`: the licence is a known one, whose own flags the table already reports; only words that forbid a sold
        // game and that the table does not know are added.
        auto by_words = [&](const std::string& shown, bool onlyNc) {
            if (!a.nc && (onlyNc || (!a.nd && !a.sa))) return;
            const std::string what =
                "'" + shown + "' reads as " +
                (a.ncGuess.empty() ? std::string(a.nc ? "non-commercial" : "restricted") : a.ncGuess) +
                " (guessed from its words)";
            const Json guessFix = a.ncGuess.empty() ? Json() : fix_of(a, a.ncGuess);
            if (a.nc && commercial && !(a.info && !a.info->allowsCommercial))
                add("error", "forbidsUse", base + (a.licenseId.empty() ? "/license" : "/licenseId"),
                    what + ", which does not allow a game that is sold: replace the asset, get a commercial licence "
                           "and record it (LicenseRef-Proprietary), or call the game non-commercial",
                    fix_of(a, "LicenseRef-Proprietary"));
            if (onlyNc) return;
            if (a.sa)
                add("warning", "shareAlike", base + "/license",
                    what + " is share-alike: ask a lawyer before you sell the game, or pick another asset", guessFix);
            if (a.nd)
                add("warning", "noDerivatives", base + "/license",
                    what + " allows the asset only as it is: check what the game does with it", guessFix);
        };
        if (a.noRedistribution)
            add("warning", "noRedistribution", base + "/license",
                "'" + (hasText ? a.licenseText : a.licenseId) +
                    "' does not allow redistributing the asset, and a game carries its assets: ask the author before "
                    "you publish, or replace it",
                fix_of(a, "LicenseRef-Proprietary"));
        if (a.idInvalid) {
            by_words(a.licenseId, false);
            auto r = validate_license_id(a.licenseId);
            add("warning", "unknownLicense", base + "/licenseId",
                r.ok() ? "unknown licence id '" + a.licenseId + "'" : r.error().message + " " + r.error().hint,
                fix_of(a, "<SPDX id>"));
            continue;
        }
        if (a.licenseId.empty() && a.guessed.empty()) {
            // Terms of an asset a provider made or one made by hand ("OpenAI terms: ...") are the game's own business.
            by_words(a.licenseText, false);
            const std::string origin = text_of(*a.provenance, "origin");
            if (origin != "generated" && origin != "original")
                add("warning", "unknownLicense", base + "/license",
                    "the licence text '" + a.licenseText +
                        "' is not an SPDX id, so tools cannot tell what it allows (write licenseId LicenseRef-<name> "
                        "when it is a licence of its own)",
                    fix_of(a, "LicenseRef-<name>"));
        } else if (a.licenseId.empty() && a.guessed != a.licenseText) {
            // (A text that is the id itself, as the engine's own generators write it, leaves nothing to guess.)
            add("warning", "unknownLicense", base + "/license",
                "the licence text '" + a.licenseText + "' is probably " + a.guessed +
                    "; write it as licenseId so tools can read it",
                fix_of(a, a.guessed));
        }
        if (!a.info) continue;
        // A LicenseRef- id says nothing by itself, so every condition its words name is reported.
        by_words(a.licenseText.empty() ? a.licenseId : a.licenseText, a.info->known);
        const LicenseInfo& l = *a.info;
        if (commercial && !l.allowsCommercial)
            add("error", "forbidsUse", base + (a.licenseId.empty() ? "/license" : "/licenseId"),
                l.id + " (" + l.name +
                    ") does not allow a game that is sold: replace the asset, get a commercial "
                    "licence and record it (LicenseRef-Proprietary), or call the game non-commercial",
                fix_of(a, "LicenseRef-Proprietary"));
        if (l.needsAttribution && text_of(*a.provenance, "attribution").empty() &&
            text_of(*a.provenance, "author").empty())
            add("warning", "attributionMissing", base + "/attribution",
                l.id + " asks for a credit, and the record has neither attribution nor author, so the credits cannot "
                       "name anyone",
                fix_of(a, l.id));
        if (l.shareAlike)
            add("warning", "shareAlike", base + "/licenseId",
                l.id + " is share-alike: what you make from this asset (and, for most readings, the game that embeds "
                       "it) must carry the same licence; ask a lawyer before you sell the game, or pick another asset",
                fix_of(a, l.id));
        if (l.noDerivatives)
            add("warning", "noDerivatives", base + "/licenseId",
                l.id + " allows the asset only as it is: no cropping, recolouring, atlas packing with changes or "
                       "re-encoding that alters it; check what the game does with it",
                fix_of(a, l.id));
    }
    std::stable_sort(out.begin(), out.end(), [](const LicenseFinding& a, const LicenseFinding& b) {
        if ((a.severity == "error") != (b.severity == "error")) return a.severity == "error";
        return a.path < b.path;
    });
    return out;
}

std::string format_license_findings(const std::vector<LicenseFinding>& findings, std::size_t maxLines) {
    std::string text;
    std::size_t n = 0;
    for (const LicenseFinding& f : findings) {
        if (n++ == maxLines) {
            text +=
                "\n  ... and " + std::to_string(findings.size() - maxLines) + " more (assets.check_licenses lists all)";
            break;
        }
        text += (text.empty() ? "  " : "\n  ") + f.path + " (assets.json#" + f.pointer + "): " + f.message;
    }
    return text;
}

Json build_credits(const Json& manifest, const std::vector<std::string>& files) {
    struct Group {
        std::string title;
        std::set<std::string> lines;
        std::set<std::string> assets;
    };
    std::map<std::string, Group> byAuthor;
    std::map<std::string, std::set<std::string>> aiLines;  // "provider (model)" -> kinds
    std::map<std::string, std::set<std::string>> aiAssets;
    std::size_t uncredited = 0;
    for (const AssetLicense& a : assets_of(manifest, files)) {
        if (!a.provenance) {
            ++uncredited;
            continue;
        }
        const Json& p = *a.provenance;
        auto ai = p.find("ai");
        if (ai != p.end() && ai->is_boolean() && ai->get<bool>()) {
            std::string provider = text_of(p, "provider"), model = text_of(p, "model");
            std::string who = provider.empty() ? "AI tools" : provider;
            if (!model.empty()) who += " (" + model + ")";
            aiLines[who].insert(a.path);
            aiAssets[who].insert(a.path);
            continue;
        }
        const std::string author = text_of(p, "author"), attribution = text_of(p, "attribution"),
                          source = text_of(p, "source");
        const bool named = !author.empty() && lower(author) != "factoria";
        const bool needs = a.info && a.info->needsAttribution;
        if (attribution.empty() && !named && !needs) {
            ++uncredited;
            continue;
        }
        const std::string who = named ? author : "Other sources";
        Group& g = byAuthor[who];
        g.title = who;
        std::string line = attribution;
        if (line.empty()) {
            const std::string id =
                !a.licenseId.empty() ? a.licenseId : (!a.guessed.empty() ? a.guessed : a.licenseText);
            line = fs::filename(a.path);
            if (named) line += " by " + author;
            if (!id.empty()) line += " (" + id + ")";
            if (!source.empty()) line += ", " + source;
        }
        g.lines.insert(line);
        g.assets.insert(a.path);
    }
    Json groups = Json::array();
    for (auto& [key, g] : byAuthor)
        groups.push_back(Json::object({{"title", g.title},
                                       {"kind", "author"},
                                       {"lines", Json(std::vector<std::string>(g.lines.begin(), g.lines.end()))},
                                       {"assets", Json(std::vector<std::string>(g.assets.begin(), g.assets.end()))}}));
    if (!aiLines.empty()) {
        std::vector<std::string> lines, assets;
        for (const auto& [who, paths] : aiLines) {
            lines.push_back(who + ": " + std::to_string(paths.size()) + (paths.size() == 1 ? " asset" : " assets"));
            assets.insert(assets.end(), paths.begin(), paths.end());
        }
        std::sort(assets.begin(), assets.end());
        groups.push_back(Json::object(
            {{"title", "Made with AI"}, {"kind", "ai"}, {"lines", Json(lines)}, {"assets", Json(assets)}}));
    }
    Json software = Json::array();
    for (const ThirdPartyComponent& c : third_party_components())
        if (c.inGames)
            software.push_back(
                Json::object({{"name", c.name}, {"license", c.license}, {"url", c.url}, {"usedFor", c.usedFor}}));
    return Json::object({{"format", kCreditsFormat},
                         {"groups", groups},
                         {"software", software},
                         {"noticesFile", kExportNoticesFile},
                         {"uncredited", uncredited}});
}

std::vector<std::string> credit_files_of(const std::string& projectDir) {
    // The export's own walk: export.exclude, dev-only folders, hidden names and the folders of earlier exports are left
    // out, so these commands speak of the files the game ships.
    // The walk lists names with generic_string() (the ANSI code page on Windows); assets.json keys are UTF-8, so each
    // name goes back through a path (the same code page) and out as UTF-8.
    std::vector<std::string> files = export_detail::list_game_files(fs::path_from_utf8(projectDir), std::string());
    for (std::string& f : files) f = fs::path_to_utf8(std::filesystem::path(f));
    return files;
}

namespace {

// assets.json as the commands read it. A file that exists and does not parse is an error that teaches: reading it as
// empty would report "no provenance record" for every asset and check no licence.
Json read_manifest(const std::string& projectDir) {
    auto text = tooling_detail::read_file(fs::path_from_utf8(projectDir) / assets::kManifestFile);
    if (!text) return Json::object();
    auto parsed = parse_json(*text, assets::kManifestFile);
    if (!parsed.ok())
        throw CommandError("failed", std::string(assets::kManifestFile) + " cannot be read: " + parsed.error().message,
                           "Fix the JSON of " + std::string(assets::kManifestFile) +
                               " (the message names the line), or restore it from version control. " +
                               parsed.error().hint);
    return *parsed;
}

std::string credits_text(const Json& credits) {
    std::string out;
    for (const Json& g : credits["groups"]) {
        out += g.value("title", std::string()) + "\n";
        for (const Json& l : g["lines"]) out += "  " + l.get<std::string>() + "\n";
        out += "\n";
    }
    out += "Software inside the game:\n";
    for (const Json& s : credits["software"])
        out += "  " + s.value("name", std::string()) + " (" + s.value("license", std::string()) + ") " +
               s.value("url", std::string()) + "\n";
    return out;
}

}  // namespace

void register_credits_commands(CommandRegistry& registry, const std::string& projectDir) {
    {
        CommandInfo c;
        c.name = "project.credits";
        c.category = "project";
        c.readOnly = false;
        c.summary = "List the game's credit lines (assets by author, AI-made assets, engine software); write "
                    "data/credits.json.";
        c.description =
            "Reads the provenance records of assets.json for the files of the project and returns the credit lines "
            "grouped by author (the attribution text when a record has one, else a line built from author, licence and "
            "source), the AI-made assets as a group of their own (provider and model, with counts), and the software "
            "inside the engine runtime. With `write` it also writes data/credits.json, which the menu kit's credits "
            "screen shows (docs/MENUS.md). Run it again after the assets change. Example: "
            "{\"write\":true}." FA_COMMAND_DETAILS
            "Result: {format \"factoria.credits/1\", groups[{title, kind \"author\"|\"ai\", lines[], assets[]}], "
            "software[{name, license, url, usedFor}], noticesFile, uncredited (assets with nothing to credit), "
            "written (the path, with `write`), text (with format \"text\"), noticeText (with `includeNoticeTexts`: the "
            "full licence texts of FACTORIA_NOTICES.txt)}. Assets that need a credit but have no author or attribution "
            "are listed by assets.check_licenses.";
        c.inputSchema = Json::parse(R"({"type":"object","properties":{
            "write":{"type":"boolean","default":false,"description":"Write data/credits.json (the file the menu kit's credits screen reads)."},
            "format":{"type":"string","enum":["json","text"],"default":"json","description":"text adds `text`, the lines as plain text to paste anywhere."},
            "includeNoticeTexts":{"type":"boolean","default":false,"description":"Add `noticeText`: the full licence texts of the engine's third-party software (large)."}},
            "additionalProperties":false})");
        registry.add(c, [projectDir](const Json& a) {
            const std::string format = arg_string(a, "format", false, "json");
            if (format != "json" && format != "text")
                throw CommandError("invalid_argument", "format must be \"json\" or \"text\", got '" + format + "'",
                                   "Use \"json\" (the default) or \"text\".");
            Json credits = build_credits(read_manifest(projectDir), credit_files_of(projectDir));
            if (arg_bool(a, "write", false)) {
                auto path = resolve_write_path(projectDir, kCreditsFile);
                if (!path.ok()) throw CommandError("failed", path.error().message, path.error().hint);
                std::string err;
                if (!tooling_detail::write_file(*path, credits.dump(2) + "\n", &err))
                    throw CommandError("failed", "cannot write " + std::string(kCreditsFile) + ": " + err,
                                       "Check that the folder is writable.");
                credits["written"] = kCreditsFile;
            }
            if (format == "text") credits["text"] = credits_text(credits);
            if (arg_bool(a, "includeNoticeTexts", false))
                credits["noticeText"] = third_party_notices(NoticeScope::Game);
            return credits;
        });
    }
    {
        CommandInfo c;
        c.name = "assets.check_licenses";
        c.category = "assets";
        c.readOnly = true;
        c.summary = "Check the licence of every asset: missing, unclear, forbidden for a sold game, credit missing.";
        c.description =
            "Reads the provenance records of assets.json and returns findings {severity \"error\"|\"warning\", kind, "
            "path, pointer (JSON pointer into assets.json), message, fix {command, args}}. Kinds: noLicense (no "
            "record, "
            "or a record without license/licenseId), unknownLicense (free text or a wrong id; says the id it probably "
            "is), forbidsUse (a non-commercial licence in a commercial game: the only error), attributionMissing "
            "(CC-BY... with no attribution or author), shareAlike and noDerivatives (what they mean for the game). "
            "`for` "
            "\"commercial\" (the default: a game that is sold) or \"noncommercial\". Changes nothing; `factoria "
            "export` "
            "runs it too (export.licenseCheck). Example: {\"for\":\"commercial\"}." FA_COMMAND_DETAILS
            "Result: {for, findings[], errors, warnings, ok (no errors)}. The fix of a finding is a call of "
            "assets.set_provenance, which replaces the whole record, so the args repeat the fields the record has "
            "(origin, author, source, license, attribution); replace the placeholder in licenseId. An asset the "
            "provider made (origin generated) or you made (original) with only terms text is not flagged as unknown.";
        c.inputSchema = Json::parse(R"({"type":"object","properties":{
            "for":{"type":"string","enum":["commercial","noncommercial"],"default":"commercial","description":"How the game is used: commercial (sold; a non-commercial licence is an error) or noncommercial (free; it is fine). A project has no setting for it, so say it here."}},
            "additionalProperties":false})");
        registry.add(c, [projectDir](const Json& a) {
            const std::string use = arg_string(a, "for", false, "commercial");
            if (use != "commercial" && use != "noncommercial")
                throw CommandError("invalid_argument",
                                   "for must be \"commercial\" or \"noncommercial\", got '" + use + "'",
                                   "Use \"commercial\" (the default) for a game that is sold.");
            auto findings =
                check_asset_licenses(read_manifest(projectDir), credit_files_of(projectDir), use == "commercial");
            Json list = Json::array();
            int errors = 0;
            for (const LicenseFinding& f : findings) {
                if (f.severity == "error") ++errors;
                list.push_back(Json::object({{"severity", f.severity},
                                             {"kind", f.kind},
                                             {"path", f.path},
                                             {"pointer", f.pointer},
                                             {"message", f.message},
                                             {"fix", f.fix}}));
            }
            return Json::object({{"for", use},
                                 {"findings", list},
                                 {"errors", errors},
                                 {"warnings", static_cast<int>(findings.size()) - errors},
                                 {"ok", errors == 0}});
        });
    }
    declare_command_capabilities(registry, {{"project.credits", capability_sets::writes_project()},
                                            {"assets.check_licenses", capability_sets::reads()}});
}

}  // namespace fa
