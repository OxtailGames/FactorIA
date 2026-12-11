// project.upgrade_check (fa/tooling/upgrade_check.h).
#include "fa/tooling/upgrade_check.h"

#include <algorithm>
#include <filesystem>
#include <map>
#include <set>

#include "fa/core/deprecation.h"
#include "fa/core/engine_version.h"
#include "fa/core/fs.h"
#include "fa/core/reflect.h"
#include "fa/core/strings.h"
#include "fa/scene/components.h"
#include "fa/tooling/api_export.h"
#include "fa/tooling/menu_kit.h"
#include "js_scan.h"
#include "project_refs.h"
#include "util.h"

namespace fa {

namespace {

namespace stdfs = std::filesystem;

constexpr std::size_t kMaxFiles = 200000;  // project files looked at
constexpr std::size_t kMaxEdits = 2000;    // edits listed (the rest is counted in `truncated`)
constexpr std::uintmax_t kMaxJsonBytes = 32u << 20;
constexpr int kMaxJsonDepth = 64;

// What a version text means for the check: "unreleased" is on main after the installed version.
bool is_after(const std::string& since, const std::string& from, const std::string& to, const std::string& installed) {
    if (since == "unreleased") return compare_engine_versions(to, installed) >= 0;
    std::array<int, 3> v{};
    if (!parse_engine_version(since, v)) return false;
    return compare_engine_versions(since, from) > 0 && compare_engine_versions(since, to) <= 0;
}

// An entry of the deprecated table as the report shows it.
struct DeprecatedUse {
    Deprecation dep;
    bool removed = false;  // `to` is at or past the version that removes it
    std::string removedIn;
};

struct Collector {
    std::string from, to, installed;
    // (section, name) -> item; the maps keep the report sorted.
    std::map<std::pair<std::string, std::string>, Json> items;  // key: section + "\x01" + kind order is in the name key
    std::vector<Json> edits;
    std::size_t editsDropped = 0;
    int breaking = 0, deprecatedCount = 0;           // every edit found, also the ones the cap leaves out of the list
    Json skipped = Json::array();                    // files that could not be read: {file, why}
    std::map<std::string, DeprecatedUse> tables[3];  // commands, components, script

    static int section_index(const std::string& s) { return s == "commands" ? 0 : (s == "components" ? 1 : 2); }

    const DeprecatedUse* deprecated(const std::string& section, const std::string& key) const {
        const auto& t = tables[section_index(section)];
        auto it = t.find(key);
        return it == t.end() ? nullptr : &it->second;
    }

    void load_deprecations() {
        install_deprecations();
        const char* kinds[3] = {kDeprecatedCommands, kDeprecatedComponents, kDeprecatedScript};
        for (int i = 0; i < 3; ++i)
            for (const std::string& key : Deprecations::global().keys(kinds[i])) {
                auto d = Deprecations::global().find(kinds[i], key);
                if (!d) continue;
                // A deprecation the checked version does not have yet is not the game's business.
                if (d->since == "unreleased" ? compare_engine_versions(to, installed) < 0
                                             : compare_engine_versions(d->since, to) > 0)
                    continue;
                DeprecatedUse u;
                u.dep = *d;
                u.removedIn = deprecation_removal_version(d->since);
                u.removed = !u.removedIn.empty() && compare_engine_versions(u.removedIn, to) <= 0;
                tables[i][key] = std::move(u);
            }
    }

    Json& item(const std::string& section, const std::string& name, const std::string& kind) {
        Json& it = items[{section, name + "\x01" + kind}];
        if (it.is_null()) {
            it = Json::object({{"name", name}, {"kind", kind}, {"since", ""}, {"edits", Json::array()}});
        }
        return it;
    }

    // One place that uses something deprecated or removed.
    void add_edit(const std::string& section, const std::string& key, const DeprecatedUse& u, Json where) {
        const std::string kind = u.removed ? "removed" : "deprecated";
        Json& it = item(section, key, kind);
        it["since"] = u.dep.since;
        if (!u.dep.use.empty()) it["use"] = u.dep.use;
        if (!u.removedIn.empty()) it["removedIn"] = u.removedIn;
        std::string how = u.dep.use.empty() ? "Nothing replaces it." : "Use `" + u.dep.use + "` instead.";
        if (!u.dep.note.empty()) how += " " + u.dep.note;
        Json e = std::move(where);
        e["kind"] = kind;
        e["what"] = key + (u.removed ? " is removed since " + u.removedIn : " is deprecated since " + u.dep.since);
        e["how"] = how;
        if (!u.dep.use.empty()) e["use"] = u.dep.use;
        if (!u.removedIn.empty()) e["removedIn"] = u.removedIn;
        push(it, std::move(e));
    }

    void skip(const std::string& file, const std::string& why) {
        skipped.push_back(Json::object({{"file", file}, {"why", why}}));
    }

    void push(Json& it, Json e) {
        if (e.value("kind", "") == "deprecated")
            ++deprecatedCount;
        else
            ++breaking;
        if (edits.size() >= kMaxEdits) {
            ++editsDropped;
            return;
        }
        it["edits"].push_back(e);
        edits.push_back(std::move(e));
    }

    // A field a scene writes that no component has.
    void add_unknown_field(const std::string& component, const std::string& field,
                           const std::vector<std::string>& names, Json where) {
        const std::string hint = removed_field_hint(component, field);
        const std::string key = component + "." + field;
        Json e = std::move(where);
        e["what"] = "Unknown field '" + field + "' on " + component;
        if (!hint.empty()) {
            e["kind"] = "removed";
            e["how"] = hint;
            e["use"] = hint;
            Json& it = item("components", key, "removed");
            it["use"] = hint;
            push(it, std::move(e));
        } else {
            e["kind"] = "unknown_field";
            const std::string dym = did_you_mean(field, names);
            e["how"] = dym.empty() ? "Remove it or check the component's fields in docs/reference." : dym;
            Json& it = item("components", key, "unknown_field");
            push(it, std::move(e));
        }
    }
};

// Which of the project's files are read: scenes and prefabs (JSON), scripts (.js) and the JSON of `.factoria/`.
struct ProjectFiles {
    std::vector<std::string> scenes, prefabs, scripts, factoria;
    bool truncated = false;
};

ProjectFiles list_project_files(const stdfs::path& root) {
    ProjectFiles out;
    std::size_t count = 0;
    std::error_code ec;
    for (stdfs::recursive_directory_iterator it(root, stdfs::directory_options::skip_permission_denied, ec), end;
         !ec && it != end; it.increment(ec)) {
        const std::string name = fs::path_to_utf8(it->path().filename());
        std::error_code dec;
        if (it->is_directory(dec)) {
            // Folders starting with '.' are left out, except `.factoria` itself (hooks live there).
            if ((it.depth() == 0 && (name == "build")) || name == "node_modules" ||
                (name[0] == '.' && name != ".factoria"))
                it.disable_recursion_pending();
            continue;
        }
        if (!it->is_regular_file(dec)) continue;
        if (++count > kMaxFiles) {
            out.truncated = true;
            break;
        }
        const std::string rel = fs::path_to_utf8(it->path().lexically_relative(root));
        const std::string lower = to_lower(rel);
        auto ends = [&](std::string_view suffix) {
            return lower.size() >= suffix.size() &&
                   lower.compare(lower.size() - suffix.size(), suffix.size(), suffix) == 0;
        };
        if (lower.rfind(".factoria/", 0) == 0) {
            if (ends(".json") && lower.find('/', 10) == std::string::npos) out.factoria.push_back(rel);
        } else if (ends(".scene.json")) {
            out.scenes.push_back(rel);
        } else if (ends(".prefab.json")) {
            out.prefabs.push_back(rel);
        } else if (ends(".js")) {
            out.scripts.push_back(rel);
        }
    }
    for (auto* v : {&out.scenes, &out.prefabs, &out.scripts, &out.factoria}) std::sort(v->begin(), v->end());
    return out;
}

std::string pointer_token(const std::string& s) {
    std::string out;
    for (char c : s) out += c == '~' ? "~0" : (c == '/' ? "~1" : std::string(1, c));
    return out;
}

void scan_components(Collector& c, const std::string& file, const std::string& pointer, const Json& entity) {
    const auto comps = entity.find("components");
    if (comps == entity.end() || !comps->is_object()) return;
    for (auto it = comps->begin(); it != comps->end(); ++it) {
        const std::string name = it.key();
        const std::string ptr = pointer + "/components/" + pointer_token(name);
        if (const DeprecatedUse* u = c.deprecated("components", name))
            c.add_edit("components", name, *u, Json::object({{"file", file}, {"pointer", ptr}}));
        if (!it.value().is_object()) continue;
        const TypeInfo* type = TypeRegistry::global().find(name);
        std::vector<std::string> names;
        if (type)
            for (const FieldInfo& f : type->fields) names.push_back(f.name);
        for (auto f = it.value().begin(); f != it.value().end(); ++f) {
            const std::string fptr = ptr + "/" + pointer_token(f.key());
            if (const DeprecatedUse* u = c.deprecated("components", name + "." + f.key()))
                c.add_edit("components", name + "." + f.key(), *u, Json::object({{"file", file}, {"pointer", fptr}}));
            // A Tilemap also takes rows; a field spelled in another case still loads (the loader accepts it).
            if (!type || name == "Tilemap" || type->field(f.key())) continue;
            bool sameInOtherCase = false;
            for (const std::string& n : names) sameInOtherCase = sameInOtherCase || iequals(n, f.key());
            if (!sameInOtherCase)
                c.add_unknown_field(name, f.key(), names, Json::object({{"file", file}, {"pointer", fptr}}));
        }
    }
}

// An entity's own components, and the components a prefab instance overrides (`overrides`: child key -> {components}).
void scan_entity(Collector& c, const std::string& file, const std::string& pointer, const Json& entity) {
    scan_components(c, file, pointer, entity);
    const auto ov = entity.find("overrides");
    if (ov == entity.end() || !ov->is_object()) return;
    for (auto it = ov->begin(); it != ov->end(); ++it)
        if (it.value().is_object())
            scan_components(c, file, pointer + "/overrides/" + pointer_token(it.key()), it.value());
}

void scan_scene_file(Collector& c, const stdfs::path& root, const std::string& rel, bool prefab) {
    const stdfs::path path = root / fs::path_from_utf8(rel);
    std::error_code ec;
    const auto size = stdfs::file_size(fs::os_path(path), ec);
    if (ec) return c.skip(rel, "cannot read it: " + ec.message());
    if (size > kMaxJsonBytes) return c.skip(rel, "larger than 32 MiB");
    auto text = tooling_detail::read_file(path);
    if (!text) return c.skip(rel, "cannot read it");
    const Json j = Json::parse(*text, nullptr, false);
    if (!j.is_object()) return c.skip(rel, "not a JSON object (run `factoria validate` to see where it breaks)");
    bool tooDeep = false;
    auto visit = [&](const std::string& pointer, const Json& e) { scan_entity(c, rel, pointer, e); };
    if (prefab) {
        if (j.contains("entity")) tooling_detail::for_each_entity(j["entity"], "/entity", visit, 64, &tooDeep);
    } else if (j.contains("entities") && j["entities"].is_array()) {
        int i = 0;
        for (const Json& e : j["entities"])
            tooling_detail::for_each_entity(e, "/entities/" + std::to_string(i++), visit, 64, &tooDeep);
    }
    if (tooDeep) c.skip(rel, "entities nested deeper than 64 levels: the deeper ones were not read");
}

// Every use of the deprecated script export `key` ("oldFn" or "NavAPI.oldMember") in code with comments and strings blanked.
void scan_script_key(Collector& c, const std::string& file, const std::string& text, const tooling_detail::Masked& m,
                     const std::string& key, const DeprecatedUse& u) {
    const std::string& code = m.bare;
    const std::size_t dot = key.find('.');
    const std::string head = key.substr(0, dot);
    const std::string tail = dot == std::string::npos ? std::string() : key.substr(dot + 1);
    for (std::size_t at = code.find(head); at != std::string::npos; at = code.find(head, at + head.size())) {
        if (at > 0 && (tooling_detail::js_ident_char(code[at - 1]) || code[at - 1] == '.')) continue;
        std::size_t end = at + head.size();
        if (end < code.size() && tooling_detail::js_ident_char(code[end])) continue;
        if (!tail.empty()) {
            tooling_detail::JsScan sc{code, end};
            sc.blanks();
            if (!sc.word(".")) continue;
            sc.blanks();
            if (!sc.word(tail)) continue;
            if (sc.i < code.size() && tooling_detail::js_ident_char(code[sc.i])) continue;
        }
        const tooling_detail::SourcePos pos = tooling_detail::source_pos(text, at);
        c.add_edit("script", key, u, Json::object({{"file", file}, {"line", pos.line}, {"column", pos.column}}));
    }
}

void scan_script_file(Collector& c, const stdfs::path& root, const std::string& rel) {
    const stdfs::path path = root / fs::path_from_utf8(rel);
    std::error_code ec;
    const auto size = stdfs::file_size(fs::os_path(path), ec);
    if (ec) return c.skip(rel, "cannot read it: " + ec.message());
    if (size > tooling_detail::kMaxScanScriptBytes)
        return c.skip(rel, "script larger than 1 MiB (generated code is not scanned)");
    auto text = tooling_detail::read_file(path);
    if (!text) return c.skip(rel, "cannot read it");
    for (const tooling_detail::LiteralCall& call : tooling_detail::literal_calls(*text, true))
        if (const DeprecatedUse* u = c.deprecated("commands", call.name))
            c.add_edit("commands", call.name, *u,
                       Json::object({{"file", rel}, {"line", call.line}, {"column", call.column}}));
    if (c.tables[2].empty()) return;
    const tooling_detail::Masked m = tooling_detail::mask_source(*text);
    for (const auto& [key, u] : c.tables[2]) scan_script_key(c, rel, *text, m, key, u);
}

// A hook that names a deprecated command: the matcher of a group ("a.old|b.*") or a word of a handler's command line.
void scan_hook_json(Collector& c, const std::string& file, const Json& j, const std::string& pointer, int depth) {
    if (depth > kMaxJsonDepth) return;
    if (j.is_object()) {
        for (auto it = j.begin(); it != j.end(); ++it) {
            const std::string p = pointer + "/" + pointer_token(it.key());
            if (it.value().is_string() && (it.key() == "matcher" || it.key() == "match" || it.key() == "command")) {
                std::string word;
                const std::string& s = it.value().get_ref<const std::string&>();
                for (std::size_t i = 0; i <= s.size(); ++i) {
                    const char ch = i < s.size() ? s[i] : '|';
                    if (ch == '|' || ch == ' ' || ch == '\t' || ch == '"' || ch == '\'' || ch == ',') {
                        if (const DeprecatedUse* u = word.empty() ? nullptr : c.deprecated("commands", word))
                            c.add_edit("commands", word, *u, Json::object({{"file", file}, {"pointer", p}}));
                        word.clear();
                    } else {
                        word += ch;
                    }
                }
            } else {
                scan_hook_json(c, file, it.value(), p, depth + 1);
            }
        }
    } else if (j.is_array()) {
        int i = 0;
        for (const Json& v : j) scan_hook_json(c, file, v, pointer + "/" + std::to_string(i++), depth + 1);
    }
}

// What the installed engine added between `from` and `to`, section by section.
void collect_added(Collector& c, int& added) {
    std::set<std::string> newComponents;
    for (const char* section : {"components", "commands", "script"}) {
        const Json entries = api_since_entries(section);
        std::map<std::string, std::string> sorted;
        for (auto it = entries.begin(); it != entries.end(); ++it) sorted[it.key()] = it.value().get<std::string>();
        for (const auto& [key, since] : sorted)
            if (std::string(section) == "components" && key.find('.') == std::string::npos &&
                is_after(since, c.from, c.to, c.installed))
                newComponents.insert(key);
        for (const auto& [key, since] : sorted) {
            if (!is_after(since, c.from, c.to, c.installed)) continue;
            std::string kind = "added";
            if (std::string(section) == "components") {
                const std::size_t dot = key.find('.');
                if (dot != std::string::npos) {
                    // The fields of a component that is new itself are part of it.
                    if (newComponents.count(key.substr(0, dot))) continue;
                    kind = "field_added";
                }
            }
            Json& it = c.item(section, key, kind);
            it["since"] = since;
            ++added;
        }
    }
}

}  // namespace

bool parse_engine_version(std::string_view text, std::array<int, 3>& out) {
    out = {0, 0, 0};
    if (text.empty()) return false;
    std::size_t part = 0;
    std::size_t digits = 0;
    int value = 0;
    for (std::size_t i = 0; i <= text.size(); ++i) {
        if (i == text.size() || text[i] == '.') {
            if (digits == 0 || part > 2) return false;
            out[part++] = value;
            value = 0;
            digits = 0;
        } else if (text[i] >= '0' && text[i] <= '9') {
            if (++digits > 4) return false;
            value = value * 10 + (text[i] - '0');
        } else {
            return false;
        }
    }
    return true;
}

int compare_engine_versions(std::string_view a, std::string_view b) {
    std::array<int, 3> x{}, y{};
    parse_engine_version(a, x);
    parse_engine_version(b, y);
    return x < y ? -1 : (x > y ? 1 : 0);
}

Result<Json> upgrade_check(const UpgradeCheckOptions& options) {
    const std::string installed = FA_ENGINE_VERSION;
    if (options.projectDir.empty())
        return Error{"project.upgrade_check: no project directory given",
                     "pass the folder that contains factoria.json"};
    const stdfs::path file = fs::path_from_utf8(options.projectDir) / "factoria.json";
    auto text = tooling_detail::read_file(file);
    if (!text)
        return Error{"project.upgrade_check: " + fs::path_to_utf8(file) + " not found",
                     "run it on a game folder (the one with factoria.json); create a game with `factoria new <dir>`"};
    Json project = Json::parse(*text, nullptr, false);
    if (!project.is_object())
        return Error{"project.upgrade_check: " + fs::path_to_utf8(file) + "#/: expected a JSON object",
                     "fix factoria.json first (`factoria validate` shows where)"};

    // The project's "engine" key is the version it was made with; a project that has none is checked from the first one.
    std::string from = "0.1";
    bool fromKnown = false;
    if (auto it = project.find("engine"); it != project.end()) {
        std::array<int, 3> parsed{};
        if (!it->is_string() || !parse_engine_version(it->get<std::string>(), parsed))
            return Error{"project.upgrade_check: " + fs::path_to_utf8(file) +
                             "#/engine: expected a version such as \"0.52\" or \"0.52.1\"",
                         "set \"engine\" to the engine version the game was made with (`factoria --version`)"};
        from = it->get<std::string>();
        fromKnown = true;
    }
    std::string to = options.to.empty() ? installed : options.to;
    std::array<int, 3> parsed{};
    if (!parse_engine_version(to, parsed))
        return Error{"project.upgrade_check: /to \"" + to + "\" is not a version",
                     "pass a version such as \"0.53\" or \"0.53.0\", or leave `to` out for this engine (" + installed +
                         ")"};
    if (compare_engine_versions(to, installed) > 0)
        return Error{"project.upgrade_check: /to " + to + " is newer than this engine (" + installed + ")",
                     "install the newer factoria first, or check against " + installed};
    if (compare_engine_versions(from, to) > 0)
        return Error{"project.upgrade_check: " + fs::path_to_utf8(file) + "#/engine " + from +
                         " is newer than the version to check against (" + to + ")",
                     "the game was made with a newer engine: install factoria " + from +
                         " or newer, or lower \"engine\" in factoria.json if that is a mistake"};

    ensure_builtin_components();
    Collector c;
    c.from = from;
    c.to = to;
    c.installed = installed;
    c.load_deprecations();
    int added = 0;
    collect_added(c, added);

    const stdfs::path root = fs::os_path(fs::path_from_utf8(options.projectDir));
    const ProjectFiles files = list_project_files(root);
    for (const std::string& f : files.scenes) scan_scene_file(c, root, f, false);
    for (const std::string& f : files.prefabs) scan_scene_file(c, root, f, true);
    for (const std::string& f : files.scripts) scan_script_file(c, root, f);
    for (const std::string& f : files.factoria) {
        const stdfs::path path = root / fs::path_from_utf8(f);
        std::error_code ec;
        const auto size = stdfs::file_size(fs::os_path(path), ec);
        if (ec || size > kMaxJsonBytes) {
            c.skip(f, ec ? "cannot read it: " + ec.message() : "larger than 32 MiB");
            continue;
        }
        auto hookText = tooling_detail::read_file(path);
        if (!hookText) {
            c.skip(f, "cannot read it");
            continue;
        }
        const Json j = Json::parse(*hookText, nullptr, false);
        if (j.is_discarded())
            c.skip(f, "not valid JSON");
        else
            scan_hook_json(c, f, j, "", 0);
    }

    // The deprecations of the span, even when the game does not use them.
    const char* sections[3] = {"commands", "components", "script"};
    for (int i = 0; i < 3; ++i)
        for (const auto& [key, u] : c.tables[i]) {
            if (u.dep.since != "unreleased" && !is_after(u.dep.since, from, to, installed)) continue;
            if (u.dep.since == "unreleased" && compare_engine_versions(to, installed) < 0) continue;
            Json& it = c.item(sections[i], key, u.removed ? "removed" : "deprecated");
            it["since"] = u.dep.since;
            if (!u.dep.use.empty()) it["use"] = u.dep.use;
            if (!u.removedIn.empty()) it["removedIn"] = u.removedIn;
        }
    const int breaking = c.breaking, deprecatedCount = c.deprecatedCount;
    Json menuKit = menu_kit_status(options.projectDir);
    const int kitAttention = menuKit.value("attention", 0);
    menuKit.erase("attention");

    Json report = Json::object();
    report["from"] = from;
    report["to"] = to;
    report["installed"] = installed;
    report["summary"] =
        Json::object({{"breaking", breaking}, {"new", added}, {"deprecated", deprecatedCount}, {"kit", kitAttention}});
    report["components"] = Json::array();
    report["commands"] = Json::array();
    report["script"] = Json::array();
    for (auto& [key, it] : c.items) {
        Json& target = report[key.first];
        target.push_back(std::move(it));
    }
    report["menuKit"] = std::move(menuKit);
    // The edits in file order (scenes, prefabs, scripts, hooks as the walk met them are sorted per kind of file).
    std::stable_sort(c.edits.begin(), c.edits.end(), [](const Json& a, const Json& b) {
        const std::string fa = a.value("file", ""), fb = b.value("file", "");
        if (fa != fb) return fa < fb;
        const int la = a.value("line", 0), lb = b.value("line", 0);
        if (la != lb) return la < lb;
        return a.value("pointer", "") < b.value("pointer", "");
    });
    report["edits"] = Json::array();
    for (Json& e : c.edits) report["edits"].push_back(std::move(e));
    if (c.editsDropped > 0 || files.truncated) report["truncated"] = true;
    report["skipped"] = c.skipped;

    Json next = Json::array();
    if (!fromKnown) next.push_back("factoria.json has no \"engine\" key: set it to the version the game was made with");
    if (!report["edits"].empty()) {
        next.push_back(
            "Apply each entry of `edits` (file, pointer or line, `how`), removed and unknown fields first: the game "
            "does not load them as written");
    }
    if (c.editsDropped > 0)
        next.push_back("The list stops at " + std::to_string(kMaxEdits) + " edits (" + std::to_string(c.editsDropped) +
                       " more, still counted in `summary`): fix these and run project.upgrade_check again");
    for (const Json& f : report["menuKit"]["files"]) {
        const std::string status = f.value("status", "");
        if (status == "kit_changed")
            next.push_back("Menu kit: " + f.value("file", "") +
                           " changed in the kit and not in the game: " + f.value("edit", ""));
        else if (status == "both_changed")
            next.push_back("Menu kit: " + f.value("file", "") +
                           " changed in the kit and in the game: merge by hand with "
                           "docs.read {\"name\":\"menu-kit/" +
                           f.value("file", "") + "\"}");
    }
    if (report["menuKit"].contains("note") && kitAttention > 0)
        next.push_back("Menu kit: " + report["menuKit"].value("note", ""));
    if (!c.skipped.empty())
        next.push_back("Some files could not be read (`skipped`: " + std::to_string(c.skipped.size()) +
                       "): fix them (`factoria validate` shows where) and run project.upgrade_check again");
    if (files.truncated) next.push_back("The project has more than 200000 files: only the first ones were read");
    next.push_back("Run `factoria validate` (it checks scenes, prefabs and scripts against the installed engine)");
    if (added > 0)
        next.push_back(
            "Read `components`, `commands` and `script` for what is new since " + from +
            " (nothing there needs an edit) and CHANGELOG.md for behaviour changes the engine does not record");
    next.push_back("Set \"engine\" in factoria.json to " + to + " once the game runs and validates");
    report["nextSteps"] = next;
    return report;
}

void register_upgrade_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "project.upgrade_check";
    info.category = "project";
    info.readOnly = true;
    info.summary = "List what changes for this game when it moves to a newer engine version (read-only).";
    info.description =
        "Compares the engine version the game was made with (factoria.json \"engine\", e.g. \"0.52\") with `to` "
        "(default: "
        "the installed engine) and reports what the game meets. Never edits the project. Returns {from, to, installed, "
        "summary{breaking, new, deprecated, kit}, components[], commands[], script[], menuKit{files[{file, status, "
        "edit}]}, edits[], nextSteps[], truncated?}. The menuKit section is explained in docs/MENUS.md, \"Update a "
        "copy when the kit changes\"." FA_COMMAND_DETAILS
        "menuKit is the copy status of the menu kit (project.add_menu_kit records what it wrote in "
        "menu-kit.lock.json): "
        "{manifest, parts, note?, files[{file, part, status, edit?}]}, per file unchanged, kit_changed, game_changed, "
        "both_changed or not_added, or identical / differs for a copy made before the lock (`note` says why it cannot "
        "tell more); summary.kit counts the files to look at. "
        "components[], commands[] and script[] list items {name, kind, "
        "since, "
        "use?, removedIn?, edits[]}: kind `added` or `field_added` (new after `from` up to `to`: nothing to do), "
        "`deprecated` (still works), `removed` (gone or about to be: the game must change) or `unknown_field` (a scene "
        "writes a field no component has, with a did-you-mean). An edit is {kind, file, pointer (scenes, prefabs, "
        "hooks) or "
        "line and column (scripts), what, how, use?, removedIn?}: the places in scenes, prefabs, scripts and "
        "`.factoria/*.json` "
        "hooks that use something deprecated, removed or unknown. summary counts breaking (removed and unknown), new "
        "(added items) and deprecated (edits that still work). "
        "WHAT IT CAN KNOW: only what the engine records: additions (tools/common/api_since.json), the deprecations "
        "(\"deprecated\" there, with the version that removes them) and the fields removed after a deprecation. A "
        "rename "
        "or a behaviour change that was never recorded (everything before 0.55 in particular) cannot be found: read "
        "CHANGELOG.md too and run `factoria validate`. A game with no \"engine\" key is checked from 0.1, so `new` "
        "lists "
        "the whole API. Lists stop at 2000 edits (`truncated`). Errors: a game made with a NEWER engine than `to`, "
        "a version that is not \"0.52\" or \"0.52.1\". Examples: {} or {\"to\":\"0.53\"}.";
    info.inputSchema = Json::object(
        {{"type", "object"},
         {"properties",
          Json::object(
              {{"to", Json::object({{"type", "string"},
                                    {"description", "The version to check the game against, \"0.52\" or \"0.52.1\" "
                                                    "(not newer than the installed engine). Default: the installed "
                                                    "engine."}})}})}});
    registry.add(info, [projectDir](const Json& args) {
        UpgradeCheckOptions o;
        o.projectDir = projectDir;
        for (auto it = args.begin(); it != args.end(); ++it)
            if (it.key() != "to")
                throw CommandError("invalid_argument", "Unknown argument '" + it.key() + "'.",
                                   "project.upgrade_check takes only `to` (a version such as \"0.53\").");
        o.to = tooling_detail::arg_string(args, "to", false);
        auto r = upgrade_check(o);
        if (!r.ok()) throw CommandError("failed", r.error().message, r.error().hint);
        return *r;
    });
    declare_command_capabilities(registry, {{"project.upgrade_check", capability_sets::reads()}});
}

}  // namespace fa
