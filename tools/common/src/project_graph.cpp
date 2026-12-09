// project.graph: who uses what (fa/tooling/project_graph.h). Reads the project, never writes.
#include "fa/tooling/project_graph.h"

#include <algorithm>
#include <filesystem>
#include <map>
#include <set>

#include "fa/core/asset_manifest.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/runtime/project.h"
#include "fa/script/module_path.h"
#include "fa/tooling/project_trust.h"
#include "js_scan.h"
#include "project_refs.h"
#include "util.h"

namespace fa {

namespace stdfs = std::filesystem;

namespace {

constexpr std::uintmax_t kMaxJsonBytes = 32u << 20;
constexpr std::size_t kMaxEdgesPerFile = 20000;
constexpr int kMaxJsonDepth = 128;
constexpr std::size_t kMaxListed = 200;

std::string pointer_escape(const std::string& key) {
    std::string out;
    for (char c : key) {
        if (c == '~')
            out += "~0";
        else if (c == '/')
            out += "~1";
        else
            out += c;
    }
    return out;
}

bool is_under(const std::string& path, const std::string& folder) {
    return path == folder || (path.size() > folder.size() && path.compare(0, folder.size(), folder) == 0 &&
                              path[folder.size()] == '/');
}

struct Builder {
    std::string dir;
    ProjectGraph g;
    std::set<std::string> fileSet;
    std::map<std::string, std::vector<std::string>> byLower;  // lower-case path -> the files that have it

    // `written` -> the project file it names: exact match, else the only file that matches ignoring case.
    bool resolve(const std::string& written, std::string& to, bool& caseOnly) const {
        if (written.empty()) return false;
        if (fileSet.count(written)) {
            to = written;
            caseOnly = false;
            return true;
        }
        const auto it = byLower.find(to_lower(written));
        if (it == byLower.end() || it->second.size() != 1) return false;
        to = it->second.front();
        caseOnly = true;
        return true;
    }

    void add(GraphEdge e, std::size_t& perFile) {
        if (perFile >= kMaxEdgesPerFile) return;
        ++perFile;
        g.edges.push_back(std::move(e));
    }

    // Records `written` as an edge when it names a project file. `report_missing`: a typed reference to a file that is not there
    // is an edge too (exists false).
    bool reference(const std::string& from, const std::string& written, const std::string& kind,
                   const std::string& pointer, int line, bool weak, bool reportMissing, std::size_t& perFile) {
        std::string to;
        bool caseOnly = false;
        GraphEdge e;
        e.from = from;
        e.written = written;
        e.kind = kind;
        e.pointer = pointer;
        e.line = line;
        e.weak = weak;
        if (resolve(written, to, caseOnly)) {
            if (to == from) return false;
            e.to = to;
            e.caseOnly = caseOnly;
            add(std::move(e), perFile);
            return true;
        }
        if (!reportMissing || written.empty() || written.find(':') != std::string::npos ||
            (written.find('/') == std::string::npos && written.find('.') == std::string::npos))
            return false;
        e.to = written;
        e.exists = false;
        add(std::move(e), perFile);
        return true;
    }

    void list_files() {
        const stdfs::path root = fs::os_path(fs::path_from_utf8(dir));
        std::error_code ec;
        for (stdfs::recursive_directory_iterator it(root, stdfs::directory_options::skip_permission_denied, ec), end;
             !ec && it != end; it.increment(ec)) {
            const std::string name = fs::path_to_utf8(it->path().filename());
            std::error_code dec;
            if (it->is_directory(dec)) {
                if ((it.depth() == 0 && name == "build") || name == "node_modules" || starts_with(name, "."))
                    it.disable_recursion_pending();
                continue;
            }
            if (!it->is_regular_file(dec)) continue;
            if (g.files.size() >= kMaxGraphFiles) {
                g.truncated = true;
                break;
            }
            g.files.push_back(fs::path_to_utf8(it->path().lexically_relative(root)));
        }
        std::sort(g.files.begin(), g.files.end());
        for (const std::string& f : g.files) {
            fileSet.insert(f);
            byLower[to_lower(f)].push_back(f);
        }
    }

    // Every string of a document that names a project file (and, with `keys`, every key too).
    void walk_strings(const std::string& from, const Json& j, const std::string& pointer, const std::string& kind,
                      bool weak, bool keys, const std::set<std::string>& done, int depth, std::size_t& perFile) {
        if (depth > kMaxJsonDepth || perFile >= kMaxEdgesPerFile) return;
        if (j.is_string()) {
            const std::string& s = j.get_ref<const std::string&>();
            if (s.size() >= 3 && s.size() <= 512 && s.find('.') != std::string::npos && !done.count(pointer))
                reference(from, s, kind, pointer, 0, weak, false, perFile);
        } else if (j.is_array()) {
            int i = 0;
            for (const Json& v : j) walk_strings(from, v, pointer + "/" + std::to_string(i++), kind, weak, keys, done, depth + 1, perFile);
        } else if (j.is_object()) {
            for (auto it = j.begin(); it != j.end(); ++it) {
                const std::string p = pointer + "/" + pointer_escape(it.key());
                if (keys && it.key().find('.') != std::string::npos) reference(from, it.key(), kind, p, 0, weak, false, perFile);
                walk_strings(from, it.value(), p, kind, weak, keys, done, depth + 1, perFile);
            }
        }
    }

    void scene_document(const std::string& from, const Json& j, bool prefab, std::size_t& perFile) {
        std::set<std::string> done;
        auto entity = [&](const std::string& pointer, const Json& e) {
            if (const std::string pf = tooling_detail::entity_prefab_path(e); !pf.empty()) {
                reference(from, pf, "prefab", pointer + "/prefab", 0, false, true, perFile);
                done.insert(pointer + "/prefab");
            }
            const auto comps = e.find("components");
            if (comps == e.end() || !comps->is_object()) return;
            for (auto it = comps->begin(); it != comps->end(); ++it)
                tooling_detail::for_each_component_asset(
                    it.key(), it.value(), pointer + "/components/" + pointer_escape(it.key()),
                    [&](const std::string& ptr, const FieldInfo& f, const Json& value) {
                        done.insert(ptr);
                        if (value.is_string()) reference(from, value.get<std::string>(), f.assetType, ptr, 0, false, true, perFile);
                    });
        };
        if (prefab) {
            if (j.contains("entity")) tooling_detail::for_each_entity(j["entity"], "/entity", entity);
        } else if (j.contains("entities") && j["entities"].is_array()) {
            int i = 0;
            for (const Json& e : j["entities"]) tooling_detail::for_each_entity(e, "/entities/" + std::to_string(i++), entity);
        }
        walk_strings(from, j, "", "string", false, false, done, 0, perFile);
    }

    void project_document(const std::string& from, const Json& j, std::size_t& perFile) {
        walk_strings(from, j, "", "project", false, false, {}, 0, perFile);
        const auto loc = j.find("localization");
        if (loc != j.end() && loc->is_object() && loc->contains("languages") && (*loc)["languages"].is_array()) {
            int i = 0;
            for (const Json& l : (*loc)["languages"]) {
                if (l.is_string())
                    reference(from, "locales/" + l.get<std::string>() + ".json", "localization",
                              "/localization/languages/" + std::to_string(i), 0, false, true, perFile);
                ++i;
            }
        }
    }

    void json_file(const std::string& rel) {
        std::error_code ec;
        const stdfs::path p = fs::os_path(fs::path_from_utf8(dir) / fs::path_from_utf8(rel));
        const auto size = stdfs::file_size(p, ec);
        if (ec) return;
        if (size > kMaxJsonBytes) {
            g.skipped.push_back(rel + " (over 32 MiB: not read)");
            return;
        }
        const auto text = tooling_detail::read_file(p);
        if (!text) return;
        auto parsed = parse_json(*text, rel);
        if (!parsed.ok() || (!parsed->is_object() && !parsed->is_array())) return;
        const Json& j = *parsed;
        std::size_t perFile = 0;
        const std::string lower = to_lower(rel);
        if (rel == kProjectFileName) {
            if (j.is_object()) project_document(rel, j, perFile);
        } else if (rel == assets::kManifestFile) {
            walk_strings(rel, j, "", "manifest", true, true, {}, 0, perFile);
        } else if (rel == kFeedbackFileName) {
            return;  // prose about the project, not a use of its files
        } else if (j.is_object() && ends_with(lower, ".scene.json")) {
            scene_document(rel, j, false, perFile);
        } else if (j.is_object() && ends_with(lower, ".prefab.json")) {
            scene_document(rel, j, true, perFile);
        } else {
            std::string kind = "json";
            if (ends_with(lower, ".timeline.json"))
                kind = "timeline";
            else if (ends_with(lower, ".song.json"))
                kind = "song";
            else if (ends_with(lower, ".material.json"))
                kind = "material";
            else if (starts_with(lower, "locales/"))
                kind = "localization";
            walk_strings(rel, j, "", kind, false, false, {}, 0, perFile);
        }
    }

    std::vector<std::string> glob_files(const std::string& pattern) const {
        std::vector<std::string> out;
        const std::string folder = fs::parent(pattern);
        const std::string name = pattern.substr(folder.empty() ? 0 : folder.size() + 1);
        const std::size_t star = name.find('*');
        if (star == std::string::npos) return out;
        const std::string prefix = name.substr(0, star), suffix = name.substr(star + 1);
        for (const std::string& f : g.files) {
            if (fs::parent(f) != folder) continue;
            const std::string n = f.substr(folder.empty() ? 0 : folder.size() + 1);
            if (n.size() >= prefix.size() + suffix.size() && starts_with(n, prefix) && ends_with(n, suffix)) out.push_back(f);
        }
        return out;
    }

    void script_file(const std::string& rel) {
        std::error_code ec;
        const stdfs::path p = fs::os_path(fs::path_from_utf8(dir) / fs::path_from_utf8(rel));
        const auto size = stdfs::file_size(p, ec);
        if (ec) return;
        if (size > tooling_detail::kMaxScanScriptBytes) {
            g.skipped.push_back(rel + " (over 1 MiB: not scanned)");
            return;
        }
        const auto text = tooling_detail::read_file(p);
        if (!text) return;
        std::size_t perFile = 0;
        std::set<std::pair<std::string, int>> importLines;  // what an import edge already says, so a literal does not repeat it
        const auto exists = [&](const std::string& path) { return fileSet.count(path) > 0; };
        for (const std::string& spec : scan_imports(*text).specifiers) {
            std::size_t at = text->find("\"" + spec + "\"");
            if (at == std::string::npos) at = text->find("'" + spec + "'");
            const int line = at == std::string::npos ? 0 : tooling_detail::source_pos(*text, at).line;
            auto r = resolve_module_path(rel, spec, exists);
            if (!r || r->empty() || *r == "factoria" || *r == "factoria:test") continue;
            const std::string file = module_file_of(*r);
            std::vector<std::string> targets;
            if (file.find('*') != std::string::npos)
                targets = glob_files(file);
            else
                targets.push_back(file);
            for (const std::string& t : targets) {
                if (reference(rel, t, "import", "", line, false, true, perFile)) importLines.insert({t, line});
            }
        }
        // String literals that are project paths ("assets/hero.png", "./data.json"): a script loads a file by its name.
        const tooling_detail::Masked m = tooling_detail::mask_source(*text);
        const std::string& code = m.code;
        const std::string parentDir = fs::parent(rel);
        for (std::size_t i = 0; i < code.size() && perFile < kMaxEdgesPerFile; ++i) {
            const char q = code[i];
            if (q != '"' && q != '\'' && q != '`') continue;
            std::size_t j = i + 1;
            bool plain = true;
            while (j < code.size() && code[j] != q) {
                if (code[j] == '\\') {
                    plain = false;
                    ++j;
                } else if (code[j] == '\n' && q != '`') {
                    break;
                } else if (q == '`' && code[j] == '$' && j + 1 < code.size() && code[j + 1] == '{') {
                    plain = false;
                }
                ++j;
            }
            if (j >= code.size() || code[j] != q) break;  // unterminated: stop
            const std::size_t start = i + 1;
            const std::size_t len = j - start;
            i = j;
            if (!plain || len < 3 || len > 512) continue;
            std::string s = code.substr(start, len);
            if (s.find('.') == std::string::npos || s.find('\n') != std::string::npos) continue;
            if (starts_with(s, "./") || starts_with(s, "../")) {
                auto n = fs::normalize_checked(parentDir.empty() ? s : parentDir + "/" + s);
                if (!n) continue;
                s = *n;
            }
            const int line = tooling_detail::source_pos(*text, start).line;
            std::string to;
            bool caseOnly = false;
            if (!resolve(s, to, caseOnly) || to == rel || importLines.count({to, line})) continue;
            reference(rel, s, "literal", "", line, false, false, perFile);
        }
    }
};

bool plain_candidate(const std::string& path) {
    const std::string lower = to_lower(path);
    if (tooling_detail::dev_only_path(path) || starts_with(lower, "plugins/") || starts_with(lower, "docs/") ||
        starts_with(lower, "store/"))
        return false;
    const std::string type = asset_type_of(path);
    if (type != "other" && type != "script") return true;
    if (assets::kind_of(path) != assets::AssetKind::Other) return true;
    return ends_with(lower, ".timeline.json") || ends_with(lower, ".song.json") || ends_with(lower, ".vfx.json") ||
           (starts_with(lower, "locales/") && ends_with(lower, ".json"));
}

Json edge_json(const GraphEdge& e, bool otherIsFrom) {
    Json j = Json::object({{"path", otherIsFrom ? e.from : e.to}, {"kind", e.kind}});
    if (!e.pointer.empty()) j["pointer"] = e.pointer;
    if (e.line > 0) j["line"] = e.line;
    if (e.written != (otherIsFrom ? e.from : e.to) && !otherIsFrom) j["written"] = e.written;
    if (!e.exists) j["missing"] = true;
    if (e.caseOnly) j["caseOnly"] = true;
    if (e.weak) j["weak"] = true;
    return j;
}

Json capped(const Json& list) {
    Json out = Json::array();
    for (const Json& j : list) {
        if (out.size() >= kMaxListed) break;
        out.push_back(j);
    }
    return out;
}

Json strings_json(const std::vector<std::string>& v) {
    Json a = Json::array();
    for (std::size_t i = 0; i < v.size() && i < kMaxListed * 2; ++i) a.push_back(v[i]);
    return a;
}

[[noreturn]] void bad(const std::string& pointer, const std::string& message, const std::string& hint) {
    throw CommandError("invalid_argument", pointer + ": " + message, hint);
}

// A project-relative path argument: no absolute paths, no "..", forward slashes. Returns it cleaned (no "./", no trailing '/').
std::string clean_path(const Json& v, const std::string& pointer) {
    if (!v.is_string() || v.get<std::string>().empty())
        bad(pointer, "expected a project-relative path (a string).", "Write it like \"assets/hero.png\".");
    std::string p = v.get<std::string>();
    if (p.find('\\') != std::string::npos) std::replace(p.begin(), p.end(), '\\', '/');
    while (starts_with(p, "./")) p.erase(0, 2);
    while (p.size() > 1 && p.back() == '/') p.pop_back();
    if (fs::is_absolute(p) || p[0] == '/' || p == ".." || starts_with(p, "../") || p.find("/../") != std::string::npos)
        bad(pointer, "'" + v.get<std::string>() + "' is not inside the project.",
            "Give the path relative to the project folder, with forward slashes: \"assets/hero.png\".");
    return p;
}

struct Located {
    std::string path;        // the project file or folder, as spelt in the project
    bool folder = false;
    std::string caseWarning;  // set when only the case of the argument differs
};

Located locate(const ProjectGraph& g, const std::string& given, const std::string& pointer, bool allowFolder) {
    Located out;
    auto find_exact = [&](const std::string& p) -> int {  // 1 file, 2 folder, 0 none
        if (std::binary_search(g.files.begin(), g.files.end(), p)) return 1;
        const auto it = std::lower_bound(g.files.begin(), g.files.end(), p + "/");
        if (it != g.files.end() && starts_with(*it, p + "/")) return 2;
        return 0;
    };
    int kind = find_exact(given);
    out.path = given;
    if (kind == 0) {  // another case?
        const std::string lower = to_lower(given);
        std::set<std::string> spellings;
        for (const std::string& f : g.files) {
            if (to_lower(f) == lower) spellings.insert(f);
            for (std::size_t slash = f.find('/'); slash != std::string::npos; slash = f.find('/', slash + 1))
                if (to_lower(f.substr(0, slash)) == lower) spellings.insert(f.substr(0, slash));
        }
        if (spellings.size() == 1) {
            out.path = *spellings.begin();
            kind = find_exact(out.path);
            out.caseWarning = "'" + given + "' matches '" + out.path +
                              "' only when case is ignored; paths are compared case-sensitively (Linux), so use '" +
                              out.path + "'.";
        }
    }
    if (kind == 0)
        throw CommandError("not_found", pointer + ": the project has no file or folder '" + given + "'.",
                           did_you_mean(given, g.files) + " project.graph reads files that are inside the project (folders "
                           "starting with '.', node_modules and a top-level build/ are left out).");
    out.folder = kind == 2;
    if (out.folder && !allowFolder)
        bad(pointer, "'" + out.path + "' is a folder.",
            "`path` takes a file; `rename` and `delete` also take a folder (everything under it).");
    return out;
}

std::string at_text(const GraphEdge& e) {
    if (!e.pointer.empty()) return e.pointer;
    if (e.line > 0) return "line " + std::to_string(e.line);
    return {};
}

}  // namespace

Result<ProjectGraph> build_project_graph(const std::string& projectDir) {
    Builder b;
    b.dir = projectDir;
    std::error_code ec;
    if (!stdfs::is_directory(fs::os_path(fs::path_from_utf8(projectDir)), ec))
        return make_error("'" + projectDir + "' is not a folder.", "Open a project folder (the one with factoria.json).");
    b.list_files();
    for (const std::string& f : std::vector<std::string>(b.g.files)) {  // a copy: the walk reads b.g.files
        const std::string lower = to_lower(f);
        if (ends_with(lower, ".json"))
            b.json_file(f);
        else if (ends_with(lower, ".js"))
            b.script_file(f);
    }
    return std::move(b.g);
}

std::vector<std::string> graph_root_descriptions() {
    return {"factoria.json and everything it names (the start scene, the other scenes it lists, icons, fonts, the locale "
            "file of each language)",
            "every script (*.js): scripts load files by name and run as tools, tests and plugins, so what they name counts "
            "as used",
            "everything under store/ (the store listing)"};
}

std::vector<std::string> graph_unused_files(const ProjectGraph& graph) {
    std::map<std::string, std::vector<std::string>> next;
    for (const GraphEdge& e : graph.edges)
        if (e.exists && !e.weak) next[e.from].push_back(e.to);
    std::set<std::string> reached;
    std::vector<std::string> work;
    for (const std::string& f : graph.files) {
        const std::string lower = to_lower(f);
        if (f == kProjectFileName || ends_with(lower, ".js") || starts_with(lower, "store/")) {
            reached.insert(f);
            work.push_back(f);
        }
    }
    while (!work.empty()) {
        const std::string f = std::move(work.back());
        work.pop_back();
        const auto it = next.find(f);
        if (it == next.end()) continue;
        for (const std::string& t : it->second)
            if (reached.insert(t).second) work.push_back(t);
    }
    std::vector<std::string> out;
    for (const std::string& f : graph.files)
        if (!reached.count(f) && plain_candidate(f)) out.push_back(f);
    return out;
}

std::vector<GraphEdge> graph_used_by(const ProjectGraph& graph, const std::string& path) {
    std::vector<GraphEdge> out;
    for (const GraphEdge& e : graph.edges)
        if (e.exists && e.to == path) out.push_back(e);
    return out;
}

std::vector<GraphEdge> graph_uses(const ProjectGraph& graph, const std::string& path) {
    std::vector<GraphEdge> out;
    for (const GraphEdge& e : graph.edges)
        if (e.from == path) out.push_back(e);
    return out;
}

std::vector<GraphEdge> graph_breaks_if_removed(const ProjectGraph& graph, const std::string& path) {
    std::vector<GraphEdge> out;
    for (const GraphEdge& e : graph.edges)
        if (e.exists && is_under(e.to, path) && !is_under(e.from, path)) out.push_back(e);
    return out;
}

std::vector<std::string> graph_break_lines(const std::vector<GraphEdge>& breaks) {
    std::vector<std::string> out;
    for (const GraphEdge& e : breaks) {
        std::string line = e.from;
        const std::string at = at_text(e);
        if (!at.empty()) line += " " + at;
        line += " (" + e.kind + (e.weak ? ", only a note in assets.json" : "") + ")";
        out.push_back(std::move(line));
    }
    return out;
}

void register_project_graph_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo info;
    info.name = "project.graph";
    info.category = "project";
    info.readOnly = true;
    info.summary = "Who uses what: the files a file uses, the files that use it, unused assets, what a rename or delete breaks.";
    info.description =
        "Reads the project (scenes, prefabs, scripts, factoria.json, assets.json, materials, timelines, songs, locale "
        "tables) and answers from the references between files. Give ONE of: `path` (a file: returns {uses, usedBy}, each "
        "entry with the other file, its kind and the JSON pointer or script line), `unused` (assets nothing reaches), "
        "`rename` {from, to} (every reference that would point nowhere), `delete` (a file or folder: what breaks). With "
        "none, returns the totals and the references that match a file only in another case. Changes nothing. "
        "Example: {\"path\":\"assets/hero.png\"}" FA_COMMAND_DETAILS
        "Edges: the reflected asset fields of each component and the `prefab` of an instance (kind = the asset type, or "
        "\"prefab\"); script imports and string literals that are project paths (\"import\", \"literal\"; a path built at run "
        "time is invisible); factoria.json (\"project\", plus locales/<language>.json); assets.json entries (\"manifest\": "
        "weak, they describe a file and do not keep it alive); any other string of a JSON document that is a project path "
        "(\"timeline\", \"song\", \"material\", \"string\"...). Paths are project-relative, compared case-sensitively; a "
        "reference that matches only ignoring case has `caseOnly` and is listed in `caseMismatches` (it works on Windows and "
        "macOS and breaks on Linux). A reference to a file that is not there has `missing`.\n"
        "`unused` roots: factoria.json and what it names, every script (*.js), and everything under store/. A candidate is an "
        "asset (picture, sound, model, font, video, hdri, material, palette), scene, prefab, timeline, song or locale table "
        "outside tools/, tests/, plugins/, docs/ and store/ that no root reaches through non-weak edges. Files a script "
        "loads by a name it builds at run time look unused: check the list before deleting.\n"
        "`rename` / `delete` take a file or a folder. They return `breaks` (file, pointer or line, kind), and for rename "
        "`fixes` (references to a file that is missing today and would work after the rename) and `toExists`. No command moves "
        "a file and updates its references: after moving or copying the file (fs.write, fs.delete) edit each reference listed "
        "(scene.set_component, fs.edit) and run project.validate. Lists are cut at 200 entries (`total` says how many).";
    info.inputSchema = Json::parse(R"({"type":"object","properties":{
        "path":{"type":"string","description":"A project file (\"assets/hero.png\"): returns what it uses and what uses it."},
        "unused":{"type":"boolean","description":"true: list the files no root reaches (roots in the result)."},
        "rename":{"type":"object","description":"What a rename or move would break.","properties":{
            "from":{"type":"string","description":"The file or folder as it is now."},
            "to":{"type":"string","description":"Where it would go."}},"required":["from","to"]},
        "delete":{"type":"string","description":"A file or folder (project-relative): returns the references that would point nowhere."}}})");
    registry.add(info, [projectDir](const Json& args) {
        if (!args.is_object() && !args.is_null()) bad("", "expected an object.", "Example: {\"path\":\"assets/hero.png\"}");
        std::vector<std::string> modes;
        for (const char* k : {"path", "rename", "delete"})
            if (args.is_object() && args.contains(k) && !args[k].is_null()) modes.push_back(k);
        const bool unused = args.is_object() && args.contains("unused") && args["unused"].is_boolean() && args["unused"].get<bool>();
        if (args.is_object() && args.contains("unused") && !args["unused"].is_boolean())
            bad("/unused", "expected true or false.", "Pass {\"unused\": true} or leave it out.");
        if (unused) modes.push_back("unused");
        if (modes.size() > 1)
            bad("/" + modes[1],
                "`" + modes[0] + "` and `" + modes[1] + "` ask different questions; give only one of path, unused, rename, delete.",
                "Call project.graph once for each.");
        std::string renameFrom, renameTo;
        if (!modes.empty() && modes[0] == "rename") {
            const Json& r = args["rename"];
            if (!r.is_object() || !r.contains("from") || !r.contains("to"))
                bad("/rename", "expected {\"from\": ..., \"to\": ...}.", "Example: {\"rename\":{\"from\":\"assets/a.png\",\"to\":\"assets/b.png\"}}");
            renameFrom = clean_path(r["from"], "/rename/from");
            renameTo = clean_path(r["to"], "/rename/to");
            if (renameFrom == renameTo) bad("/rename/to", "`to` is the same path as `from`.", "Give the new path.");
        }
        std::string pathArg, deleteArg;
        if (!modes.empty() && modes[0] == "path") pathArg = clean_path(args["path"], "/path");
        if (!modes.empty() && modes[0] == "delete") deleteArg = clean_path(args["delete"], "/delete");

        auto built = build_project_graph(projectDir);
        if (!built.ok()) throw CommandError("failed", built.error().message, built.error().hint);
        const ProjectGraph& g = *built;
        Json warnings = Json::array();
        if (g.truncated)
            warnings.push_back("The project has more than " + std::to_string(kMaxGraphFiles) + " files: the rest are not in the graph.");
        for (const std::string& s : g.skipped) warnings.push_back("Skipped " + s + ".");
        auto list_json = [](const std::vector<GraphEdge>& edges, bool otherIsFrom) {
            Json all = Json::array();
            for (const GraphEdge& e : edges) all.push_back(edge_json(e, otherIsFrom));
            return Json::object({{"total", all.size()}, {"items", capped(all)}});
        };

        Json out = Json::object();
        if (modes.empty()) {
            std::map<std::string, std::size_t> byKind;
            std::size_t missing = 0;
            Json caseMismatches = Json::array();
            for (const GraphEdge& e : g.edges) {
                ++byKind[e.kind];
                if (!e.exists) ++missing;
                if (e.caseOnly) {
                    Json j = Json::object({{"file", e.from}, {"written", e.written}, {"actual", e.to}});
                    if (!e.pointer.empty()) j["pointer"] = e.pointer;
                    if (e.line > 0) j["line"] = e.line;
                    caseMismatches.push_back(j);
                }
            }
            Json kinds = Json::object();
            for (const auto& [k, n] : byKind) kinds[k] = n;
            out["files"] = g.files.size();
            out["edges"] = g.edges.size();
            out["edgesByKind"] = kinds;
            out["missingReferences"] = missing;
            out["caseMismatches"] = capped(caseMismatches);
            if (!caseMismatches.empty() && caseMismatches.size() > kMaxListed) out["caseMismatchesTotal"] = caseMismatches.size();
            if (!caseMismatches.empty())
                warnings.push_back(std::to_string(caseMismatches.size()) +
                                   " reference(s) match a file only when case is ignored: they work on Windows and macOS and fail on Linux.");
        } else if (modes[0] == "path") {
            const Located at = locate(g, pathArg, "/path", false);
            if (!at.caseWarning.empty()) warnings.push_back(at.caseWarning);
            out["path"] = at.path;
            const std::vector<GraphEdge> uses = graph_uses(g, at.path);
            out["uses"] = list_json(uses, false);
            out["usedBy"] = list_json(graph_used_by(g, at.path), true);
            for (const GraphEdge& e : uses)
                if (e.caseOnly)
                    warnings.push_back(e.from + " " + at_text(e) + " writes '" + e.written + "' but the file is '" + e.to + "'.");
        } else if (modes[0] == "unused") {
            const std::vector<std::string> list = graph_unused_files(g);
            out["roots"] = strings_json(graph_root_descriptions());
            out["total"] = list.size();
            out["unused"] = strings_json(list);
            out["note"] =
                "A file a script loads by a name it builds at run time (\"assets/enemy_\" + n + \".png\") shows here: check "
                "before deleting.";
        } else if (modes[0] == "delete") {
            const Located at = locate(g, deleteArg, "/delete", true);
            if (!at.caseWarning.empty()) warnings.push_back(at.caseWarning);
            const std::vector<GraphEdge> breaks = graph_breaks_if_removed(g, at.path);
            out["delete"] = at.path;
            out["folder"] = at.folder;
            out["breaks"] = list_json(breaks, true);
            out["lines"] = strings_json(graph_break_lines(breaks));
            out["note"] = breaks.empty() ? "Nothing in the project names it: deleting it breaks no reference."
                                         : "Each entry is a reference that would name a file that is not there.";
        } else {  // rename
            const Located at = locate(g, renameFrom, "/rename/from", true);
            if (!at.caseWarning.empty()) warnings.push_back(at.caseWarning);
            const std::vector<GraphEdge> breaks = graph_breaks_if_removed(g, at.path);
            std::string target = renameTo;
            const bool caseOnlyRename = to_lower(at.path) == to_lower(target);
            Json fixes = Json::array();
            bool toExists = false;
            for (const std::string& f : g.files)
                if (is_under(f, target) && !is_under(f, at.path)) toExists = true;
            for (const GraphEdge& e : g.edges) {
                if (e.exists) continue;
                // A reference that names a file where `from` would arrive.
                if (is_under(e.written, target)) {
                    const std::string rest = e.written.substr(target.size());
                    if (std::binary_search(g.files.begin(), g.files.end(), at.path + rest) || e.written == target)
                        fixes.push_back(edge_json(e, true));
                }
            }
            out["rename"] = Json::object({{"from", at.path}, {"to", target}});
            out["folder"] = at.folder;
            out["breaks"] = list_json(breaks, true);
            out["fixes"] = capped(fixes);
            out["toExists"] = toExists;
            out["fixedByCommand"] = false;
            out["note"] =
                "No command renames or moves a file and updates the references to it today. Each entry of `breaks` names the "
                "file and the pointer or line to edit (scene.set_component or fs.edit); run project.validate "
                "afterwards.";
            if (toExists && !caseOnlyRename)
                warnings.push_back("'" + target + "' already exists in the project: a move would overwrite it.");
            if (caseOnlyRename)
                warnings.push_back("`from` and `to` differ only in case: Windows and macOS see one file, so the move has to go "
                                   "through a temporary name there.");
        }
        out["warnings"] = warnings;
        return out;
    });
    declare_command_capabilities(registry, {{"project.graph", capability_sets::reads()}});
}

}  // namespace fa
