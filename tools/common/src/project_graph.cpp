// project.graph: who uses what (fa/tooling/project_graph.h). Reads the project, never writes.
#include "fa/tooling/project_graph.h"

#include <algorithm>
#include <atomic>
#include <cstdlib>
#include <filesystem>
#include <functional>
#include <map>
#include <optional>
#include <set>

#include "fa/core/asset_manifest.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/runtime/project.h"
#include "fa/scene/dialogue.h"
#include "fa/scene/table.h"
#include "fa/script/module_path.h"
#include "fa/tooling/project_trust.h"
#include "js_scan.h"
#include "project_refs.h"
#include "util.h"

namespace fa {

namespace stdfs = std::filesystem;

namespace {

constexpr std::uintmax_t kMaxJsonBytes = 32u << 20;
constexpr std::uintmax_t kMaxDomBytes =
    4u << 20;  // a JSON document over this is scanned as text: no document tree for a data dump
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
    return path == folder ||
           (path.size() > folder.size() && path.compare(0, folder.size(), folder) == 0 && path[folder.size()] == '/');
}

// 1-based line of increasing byte offsets of a text, counted once over the text (source_pos recounts from the start each time).
struct LineCounter {
    const std::string& text;
    std::size_t pos = 0;
    int line = 1;
    int at(std::size_t offset) {
        if (offset > text.size()) offset = text.size();
        if (offset < pos) {
            pos = 0;
            line = 1;
        }
        for (; pos < offset; ++pos)
            if (text[pos] == '\n') ++line;
        return line;
    }
};

// "a%20b.png" -> "a b.png" (a glTF uri is percent-encoded).
std::string percent_decode(const std::string& s) {
    auto hex = [](char c) {
        return c >= '0' && c <= '9'   ? c - '0'
               : c >= 'a' && c <= 'f' ? c - 'a' + 10
               : c >= 'A' && c <= 'F' ? c - 'A' + 10
                                      : -1;
    };
    std::string out;
    for (std::size_t i = 0; i < s.size(); ++i) {
        if (s[i] == '%' && i + 2 < s.size() && hex(s[i + 1]) >= 0 && hex(s[i + 2]) >= 0) {
            out += char(hex(s[i + 1]) * 16 + hex(s[i + 2]));
            i += 2;
        } else {
            out += s[i];
        }
    }
    return out;
}

// The words of a line (blanks separate them).
std::vector<std::string> line_words(std::string_view line) {
    std::vector<std::string> out;
    std::size_t i = 0;
    while (i < line.size()) {
        while (i < line.size() && (line[i] == ' ' || line[i] == '\t' || line[i] == '\r')) ++i;
        const std::size_t start = i;
        while (i < line.size() && line[i] != ' ' && line[i] != '\t' && line[i] != '\r') ++i;
        if (i > start) out.emplace_back(line.substr(start, i - start));
    }
    return out;
}

// The file name of an .mtl texture line ("map_Kd -s 1 1 1 wood.png" -> "wood.png"): the options before it are skipped with their arguments.
std::string mtl_texture_name(std::string_view line) {
    static const std::map<std::string, int> optionArgs = {
        {"-blendu", 1}, {"-blendv", 1}, {"-cc", 1}, {"-clamp", 1}, {"-bm", 1}, {"-imfchan", 1},
        {"-texres", 1}, {"-type", 1},   {"-mm", 2}, {"-o", 3},     {"-s", 3},  {"-t", 3}};
    const auto w = line_words(line);
    std::size_t i = 1;
    while (i < w.size() && optionArgs.count(w[i])) {
        const int n = optionArgs.at(w[i++]);
        for (int k = 0; k < n && i < w.size(); ++k) {
            char* end =
                nullptr;  // -o, -s and -t take up to 3 numbers (the last two optional): stop at a word that is not one
            std::strtod(w[i].c_str(), &end);
            if (n == 3 && k > 0 && (end == w[i].c_str() || *end != '\0')) break;
            ++i;
        }
    }
    if (i >= w.size()) return {};
    std::string name = w[i];
    for (std::size_t k = i + 1; k < w.size(); ++k) name += " " + w[k];  // a name with blanks
    return name;
}

// A JSON text read as tokens, no document tree: every string with its JSON pointer, keys included (`isKey`). Nesting deeper than
// kMaxJsonDepth ends the scan. Not a validator: it reads what a valid document says and skips what it cannot make sense of.
template <class F>
void scan_json_text(const std::string& t, const std::atomic<bool>* cancel, F&& on) {
    struct Frame {
        bool array = false;
        int index = 0;
        std::string key;
    };
    std::vector<Frame> stack;
    auto pointer = [&] {
        std::string p;
        for (const Frame& f : stack) p += "/" + (f.array ? std::to_string(f.index) : pointer_escape(f.key));
        return p;
    };
    for (std::size_t i = 0; i < t.size(); ++i) {
        if ((i & 0xFFFFF) == 0 && cancel && cancel->load()) return;
        const char c = t[i];
        if (c == '{' || c == '[') {
            if (int(stack.size()) >= kMaxJsonDepth) return;
            Frame f;
            f.array = c == '[';
            stack.push_back(std::move(f));
            // An object's first string is a key; a key is set when it is read.
            if (c == '{') stack.back().key.clear();
        } else if (c == '}' || c == ']') {
            if (!stack.empty()) stack.pop_back();
        } else if (c == ',') {
            if (!stack.empty() && stack.back().array) ++stack.back().index;
        } else if (c == '"') {
            std::size_t j = i + 1;
            bool escaped = false;
            while (j < t.size() && t[j] != '"') j += t[j] == '\\' ? (escaped = true, 2) : 1;
            if (j >= t.size()) return;  // unterminated
            std::string value = t.substr(i + 1, j - i - 1);
            if (escaped) {
                auto parsed = Json::parse(t.substr(i, j - i + 1), nullptr, false);
                if (!parsed.is_string()) {
                    i = j;
                    continue;
                }
                value = parsed.get<std::string>();
            }
            std::size_t k = j + 1;
            while (k < t.size() && (t[k] == ' ' || t[k] == '\t' || t[k] == '\r' || t[k] == '\n')) ++k;
            const bool isKey = k < t.size() && t[k] == ':' && !stack.empty() && !stack.back().array;
            if (isKey) stack.back().key = value;
            if (!on(value, isKey, pointer)) return;
            i = j;
        }
    }
}

struct Builder {
    const std::atomic<bool>* cancel = nullptr;
    bool cancelled() const { return cancel && cancel->load(); }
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
                   const std::string& pointer, int line, bool weak, bool reportMissing, std::size_t& perFile,
                   bool relative = false, const std::string& spec = {}) {
        std::string to;
        bool caseOnly = false;
        GraphEdge e;
        e.from = from;
        e.written = written;
        e.kind = kind;
        e.pointer = pointer;
        e.line = line;
        e.weak = weak;
        e.relative = relative;
        if (relative) e.spec = spec;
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
            if (cancelled()) break;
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
            for (const Json& v : j)
                walk_strings(from, v, pointer + "/" + std::to_string(i++), kind, weak, keys, done, depth + 1, perFile);
        } else if (j.is_object()) {
            for (auto it = j.begin(); it != j.end(); ++it) {
                const std::string p = pointer + "/" + pointer_escape(it.key());
                if (keys && it.key().find('.') != std::string::npos)
                    reference(from, it.key(), kind, p, 0, weak, false, perFile);
                walk_strings(from, it.value(), p, kind, weak, keys, done, depth + 1, perFile);
            }
        }
    }

    // The weather states a Weather names (state, schedule and pool entries): an edge of kind "weather" when the text is a file path.
    void weather_edges(const std::string& from, const Json& w, const std::string& pointer, std::set<std::string>& done,
                       std::size_t& perFile) {
        auto one = [&](const std::string& ptr, const Json& v) {
            if (!v.is_string()) return;
            const std::string name = v.get<std::string>();
            if (name.find('/') == std::string::npos && name.find('\\') == std::string::npos &&
                !ends_with(to_lower(name), ".json"))
                return;  // a built-in state, not a file
            done.insert(ptr);
            reference(from, name, "weather", ptr, 0, false, true, perFile);
        };
        if (const auto s = w.find("state"); s != w.end()) one(pointer + "/state", *s);
        for (const char* list : {"schedule", "pool"}) {
            const auto it = w.find(list);
            if (it == w.end() || !it->is_array()) continue;
            for (std::size_t i = 0; i < it->size(); ++i)
                if ((*it)[i].is_object())
                    if (const auto s = (*it)[i].find("state"); s != (*it)[i].end())
                        one(pointer + "/" + list + "/" + std::to_string(i) + "/state", *s);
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
            if (const auto w = comps->find("Weather"); w != comps->end() && w->is_object())
                weather_edges(from, *w, pointer + "/components/Weather", done, perFile);
            for (auto it = comps->begin(); it != comps->end(); ++it)
                tooling_detail::for_each_component_asset(
                    it.key(), it.value(), pointer + "/components/" + pointer_escape(it.key()),
                    [&](const std::string& ptr, const FieldInfo& f, const Json& value) {
                        done.insert(ptr);
                        if (value.is_string()) {
                            const std::string& named = value.get_ref<const std::string&>();
                            reference(from, named,
                                      ends_with(to_lower(named), ".voxel.json")   ? "voxel"
                                      : ends_with(to_lower(named), ".level.json") ? "level"
                                                                                  : f.assetType,
                                      ptr, 0, false, true, perFile);
                        }
                    });
        };
        if (prefab) {
            if (j.contains("entity")) tooling_detail::for_each_entity(j["entity"], "/entity", entity);
        } else if (j.contains("entities") && j["entities"].is_array()) {
            int i = 0;
            for (const Json& e : j["entities"])
                tooling_detail::for_each_entity(e, "/entities/" + std::to_string(i++), entity);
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

    // The edge kind of a JSON document with no special reader.
    static std::string json_kind(const std::string& lower) {
        if (ends_with(lower, ".timeline.json")) return "timeline";
        if (ends_with(lower, ".voxel.json")) return "voxel";
        if (ends_with(lower, ".level.json")) return "level";
        if (ends_with(lower, ".rewrite.json")) return "rewrite";
        if (ends_with(lower, ".daycycle.json")) return "daycycle";
        if (ends_with(lower, ".weather.json")) return "weather";
        if (ends_with(lower, ".visemes.json")) return "visemes";
        if (ends_with(lower, ".moods.json")) return "moods";
        if (ends_with(lower, ".animgraph.json")) return "animgraph";
        if (ends_with(lower, ".worldmap.json")) return "worldmap";
        if (ends_with(lower, ".biomes.json")) return "biomes";
        if (ends_with(lower, kTableSuffix)) return "table";
        if (ends_with(lower, ".song.json")) return "song";
        if (ends_with(lower, ".material.json")) return "material";
        if (starts_with(lower, "locales/")) return "localization";
        return "json";
    }

    // Reads `rel` as text when it is at most `cap` bytes; else notes it in `skipped`.
    std::optional<std::string> read_capped(const std::string& rel, std::uintmax_t cap, const char* capText,
                                           const char* what) {
        std::error_code ec;
        const stdfs::path p = fs::os_path(fs::path_from_utf8(dir) / fs::path_from_utf8(rel));
        const auto size = stdfs::file_size(p, ec);
        if (ec) return std::nullopt;
        if (size > cap) {
            g.skipped.push_back(rel + " (over " + capText + ": not " + what + ")");
            return std::nullopt;
        }
        return tooling_detail::read_file(p);
    }

    void json_file(const std::string& rel) {
        if (ends_with(to_lower(rel), ".voxel.json"))
            return;  // names no other file: its strings are colours, names and cells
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
        std::size_t perFile = 0;
        const std::string lower = to_lower(rel);
        if (size > kMaxDomBytes) {  // a data dump: its quoted strings are read from the text, no document tree
            if (rel == kFeedbackFileName) return;
            const bool manifest = rel == assets::kManifestFile;
            std::string kind = rel == kProjectFileName ? "project" : manifest ? "manifest" : json_kind(lower);
            if (ends_with(lower, ".scene.json") || ends_with(lower, ".prefab.json")) kind = "string";
            scan_json_text(*text, cancel, [&](const std::string& s, bool isKey, const auto& pointer) {
                if (perFile >= kMaxEdgesPerFile) return false;
                if (isKey ? !(manifest && s.find('.') != std::string::npos)
                          : !(s.size() >= 3 && s.size() <= 512 && s.find('.') != std::string::npos))
                    return true;
                reference(rel, s, kind, pointer(), 0, manifest, false, perFile);
                return true;
            });
            return;
        }
        auto parsed = parse_json(*text, rel);
        if (!parsed.ok() || (!parsed->is_object() && !parsed->is_array())) return;
        const Json& j = *parsed;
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
            walk_strings(rel, j, "", json_kind(lower), false, false, {}, 0, perFile);
            if (j.is_object() && ends_with(lower, kTableSuffix)) table_row_edges(rel, j, perFile);
        }
    }

    // A data table: the files its cells name are edges of kind "table" (walk_strings: textures, prefabs, sounds...); the tables its
    // `row` columns point at are edges too, to their files (found by file name under assets/, as the commands find them).
    std::map<std::string, std::string> tableFileOfName;
    bool tablesIndexed = false;
    void table_row_edges(const std::string& rel, const Json& j, std::size_t& perFile) {
        const auto cols = j.find("columns");
        if (cols == j.end() || !cols->is_array()) return;
        if (!tablesIndexed) {
            tablesIndexed = true;
            for (const std::string& f : g.files)
                if (starts_with(f, "assets/") && ends_with(to_lower(f), kTableSuffix)) {
                    const std::size_t slash = f.find_last_of('/');
                    std::string name = f.substr(slash + 1, f.size() - slash - 1 - std::string(kTableSuffix).size());
                    // A `row` column names the table by its `name` field, which defaults to the file name.
                    std::error_code ec;
                    const stdfs::path fp = fs::os_path(fs::path_from_utf8(dir) / fs::path_from_utf8(f));
                    const auto size = stdfs::file_size(fp, ec);
                    if (!ec && size <= kTableMaxFileBytes)
                        if (const auto text = tooling_detail::read_file(fp))
                            if (auto doc = parse_json(*text, f); doc.ok() && doc->is_object() &&
                                                                 doc->contains("name") && (*doc)["name"].is_string() &&
                                                                 !(*doc)["name"].get<std::string>().empty())
                                name = (*doc)["name"].get<std::string>();
                    tableFileOfName.emplace(name, f);
                }
        }
        int i = 0;
        for (const Json& c : *cols) {
            const std::string at = "/columns/" + std::to_string(i++);
            if (!c.is_object()) continue;
            const Json* spec = &c;
            std::string pointer = at + "/table";
            if (c.contains("type") && c["type"] == "list" && c.contains("of") && c["of"].is_object()) {
                spec = &c["of"];
                pointer = at + "/of/table";
            }
            if (!spec->contains("type") || (*spec)["type"] != "row" || !spec->contains("table") ||
                !(*spec)["table"].is_string())
                continue;
            const auto it = tableFileOfName.find((*spec)["table"].get<std::string>());
            if (it != tableFileOfName.end()) reference(rel, it->second, "table", pointer, 0, false, true, perFile);
        }
    }

    // A dialogue: the voice recordings of its lines (by the id, assets/voice/<language>/<stem>/<id>.<ext>, or by a `#voice:` path) and
    // the scripts its `call`s name (scripts/<name>.js, when there is one).
    void dialogue_file(const std::string& rel) {
        const auto text = read_capped(rel, kDialogueMaxFileBytes, "2 MiB", "read");
        if (!text) return;
        const DialogueParse parse = parse_dialogue(*text, rel);
        std::size_t perFile = 0;
        const DialogueDoc& doc = parse.doc;
        const std::vector<DialogueTextRef> refs = dialogue_texts(doc);
        std::map<std::string, int> lineOf;  // the id as the file system compares it (dialogue_file_key) -> line
        for (const DialogueTextRef& r : refs) lineOf.emplace(dialogue_file_key(r.id), r.line);
        if (!voiceIndexed) {  // once per scan: the recordings by dialogue folder, so a dialogue reads only its own
            voiceIndexed = true;
            for (const std::string& f : g.files) {
                if (!starts_with(f, "assets/voice/")) continue;
                const std::vector<std::string> parts = split(f, '/');
                if (parts.size() != 5) continue;
                const std::size_t dot = parts[4].rfind('.');
                if (dot == std::string::npos) continue;
                voiceByStem[dialogue_file_key(parts[3])].push_back({dialogue_file_key(parts[4].substr(0, dot)), f});
            }
        }
        if (const auto own = voiceByStem.find(dialogue_file_key(doc.stem)); own != voiceByStem.end())
            for (const auto& [idKey, f] : own->second) {
                const auto at = lineOf.find(idKey);
                if (at != lineOf.end()) reference(rel, f, "voice", "", at->second, false, true, perFile);
            }
        std::set<std::string> calls;
        std::function<void(const std::vector<DialogueStmt>&)> walk = [&](const std::vector<DialogueStmt>& body) {
            for (const DialogueStmt& s : body) {
                const auto voice_tags = [&](const DialogueText& text, int line) {
                    for (const DialogueTag& t : text.tags)
                        if (t.name == "voice" && t.value.find('/') != std::string::npos)
                            reference(rel, t.value, "voice", "", line, false, true, perFile);
                };
                if (s.kind == DialogueStmtKind::Line) voice_tags(s.text, s.text.line);
                for (const DialogueChoice& c : s.choices) voice_tags(c.text, c.text.line > 0 ? c.text.line : c.line);
                if (s.kind == DialogueStmtKind::Call && calls.insert(s.callName).second)
                    for (const char* ext : {".js", ".ts"})
                        if (reference(rel, "scripts/" + s.callName + ext, "call", "", s.line, false, false, perFile))
                            break;
                for (const DialogueChoice& c : s.choices) walk(c.body);
                for (const DialogueBranch& b : s.branches) walk(b.body);
            }
        };
        for (const DialogueNode& n : doc.nodes) walk(n.body);
    }
    bool voiceIndexed = false;
    std::map<std::string, std::vector<std::pair<std::string, std::string>>>
        voiceByStem;  // folder key -> (id key, file)

    // A glTF: the files its buffers and images name (a `data:` uri holds the bytes itself).
    void gltf_file(const std::string& rel) {
        const auto text = read_capped(rel, kMaxJsonBytes, "32 MiB", "read");
        if (!text) return;
        auto parsed = parse_json(*text, rel);
        if (!parsed.ok() || !parsed->is_object()) return;
        std::size_t perFile = 0;
        const std::string folder = fs::parent(rel);
        for (const char* key : {"buffers", "images"}) {
            const auto list = parsed->find(key);
            if (list == parsed->end() || !list->is_array()) continue;
            int i = 0;
            for (const Json& item : *list) {
                const int index = i++;
                if (!item.is_object() || !item.contains("uri") || !item["uri"].is_string()) continue;
                const std::string raw = item["uri"].get<std::string>();
                if (starts_with(raw, "data:") || raw.find("://") != std::string::npos) continue;
                const std::string uri = percent_decode(raw);
                if (uri.empty() || uri[0] == '/' || fs::is_absolute(uri)) continue;
                const auto n = fs::normalize_checked(folder.empty() ? uri : folder + "/" + uri);
                if (!n) continue;
                reference(rel, *n, std::string(key) == "buffers" ? "buffer" : "image",
                          "/" + std::string(key) + "/" + std::to_string(index) + "/uri", 0, false, true, perFile);
            }
        }
    }

    // The path a model file names, relative to its own folder (and, for a texture, the folder above it, as the importer looks).
    std::optional<std::string> model_neighbour(const std::string& folder, const std::string& name,
                                               bool alsoParent) const {
        std::string written = name;
        std::replace(written.begin(), written.end(), '\\', '/');
        std::vector<std::string> bases = {folder};
        if (alsoParent && !folder.empty()) bases.push_back(fs::parent(folder));
        for (const std::string& base : bases) {
            const auto n = fs::normalize_checked(base.empty() ? written : base + "/" + written);
            std::string to;
            bool caseOnly = false;
            if (n && resolve(*n, to, caseOnly)) return *n;
        }
        return std::nullopt;
    }

    // An .obj: the `mtllib` lines. A .mtl: the texture of each `map_*` line.
    void model_text_file(const std::string& rel, bool obj) {
        const auto text = read_capped(rel, kMaxJsonBytes, "32 MiB", "read");
        if (!text) return;
        std::size_t perFile = 0;
        const std::string folder = fs::parent(rel);
        int lineNo = 0;
        std::size_t at = 0;
        while (at < text->size() && perFile < kMaxEdgesPerFile) {
            ++lineNo;
            if ((lineNo & 0xFFFF) == 0 && cancelled()) return;
            std::size_t end = text->find('\n', at);
            if (end == std::string::npos) end = text->size();
            const std::string_view line(text->data() + at, end - at);
            at = end + 1;
            const auto w = line_words(line);
            if (w.empty()) continue;
            if (obj && w[0] == "mtllib") {
                if (w.size() < 2) continue;
                std::string names = w[1];  // the whole rest of the line is one name, else each word is one
                for (std::size_t k = 2; k < w.size(); ++k) names += " " + w[k];
                std::vector<std::string> candidates = {names};
                for (std::size_t k = 1; k < w.size() && w.size() > 2; ++k) candidates.push_back(w[k]);
                bool found = false;
                for (const std::string& c : candidates) {
                    if (const auto n = model_neighbour(folder, c, false)) {
                        reference(rel, *n, "mtllib", "", lineNo, false, true, perFile);
                        found = true;
                        break;
                    }
                }
                if (!found && w.size() == 2) {
                    std::string written = w[1];
                    std::replace(written.begin(), written.end(), '\\', '/');
                    if (const auto n = fs::normalize_checked(folder.empty() ? written : folder + "/" + written))
                        reference(rel, *n, "mtllib", "", lineNo, false, true, perFile);
                }
            } else if (!obj && starts_with(to_lower(w[0]), "map_")) {
                const std::string name = mtl_texture_name(line);
                if (name.empty()) continue;
                if (const auto n = model_neighbour(folder, name, true)) {
                    reference(rel, *n, "map", "", lineNo, false, true, perFile);
                } else {
                    std::string written = name;
                    std::replace(written.begin(), written.end(), '\\', '/');
                    if (const auto n2 = fs::normalize_checked(folder.empty() ? written : folder + "/" + written))
                        reference(rel, *n2, "map", "", lineNo, false, true, perFile);
                }
            }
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
            if (n.size() >= prefix.size() + suffix.size() && starts_with(n, prefix) && ends_with(n, suffix))
                out.push_back(f);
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
        LineCounter lines{*text};
        std::set<std::pair<std::string, int>>
            importLines;  // what an import edge already says, so a literal does not repeat it
        const auto exists = [&](const std::string& path) { return fileSet.count(path) > 0; };
        for (const std::string& spec : scan_imports(*text).specifiers) {
            auto r = resolve_module_path(rel, spec, exists);
            if (!r || r->empty() || *r == "factoria" || *r == "factoria:test") continue;
            const std::string file = module_file_of(*r);
            std::vector<std::string> targets;
            if (file.find('*') != std::string::npos)
                targets = glob_files(file);
            else
                targets.push_back(file);
            if (targets.empty()) continue;
            std::size_t at = text->find("\"" + spec + "\"");
            if (at == std::string::npos) at = text->find("'" + spec + "'");
            const int line = at == std::string::npos ? 0 : lines.at(at);
            const bool relative = starts_with(spec, "./") || starts_with(spec, "../");
            for (const std::string& t : targets) {
                if (reference(rel, t, "import", "", line, false, true, perFile, relative, spec))
                    importLines.insert({t, line});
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
            const bool relative = starts_with(s, "./") || starts_with(s, "../");
            const std::string spec = s;  // as written, before it is joined with the script's folder
            if (relative) {
                auto n = fs::normalize_checked(parentDir.empty() ? s : parentDir + "/" + s);
                if (!n) continue;
                s = *n;
            }
            std::string to;
            bool caseOnly = false;
            if (!resolve(s, to, caseOnly) || to == rel) continue;
            const int line = lines.at(start);  // counted once the literal is known to name a file
            if (importLines.count({to, line})) continue;
            reference(rel, s, "literal", "", line, false, false, perFile, relative, spec);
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
    return ends_with(lower, ".timeline.json") || ends_with(lower, ".voxel.json") || ends_with(lower, ".level.json") ||
           ends_with(lower, ".rewrite.json") || ends_with(lower, ".daycycle.json") ||
           ends_with(lower, ".weather.json") || ends_with(lower, ".visemes.json") || ends_with(lower, ".moods.json") ||
           ends_with(lower, ".animgraph.json") || ends_with(lower, ".worldmap.json") ||
           ends_with(lower, ".biomes.json") || ends_with(lower, kTableSuffix) || ends_with(lower, ".song.json") ||
           ends_with(lower, ".vfx.json") || ends_with(lower, kDialogueSuffix) ||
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
    if (e.kind == "outgoing") j["names"] = e.to;  // the file its relative path stops reaching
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
    std::string path;  // the project file or folder, as spelt in the project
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
                           did_you_mean(given, g.files) +
                               " project.graph reads files that are inside the project (folders "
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

Result<ProjectGraph> build_project_graph(const std::string& projectDir, const std::atomic<bool>* cancel) {
    Builder b;
    b.dir = projectDir;
    std::error_code ec;
    if (!stdfs::is_directory(fs::os_path(fs::path_from_utf8(projectDir)), ec))
        return make_error("'" + projectDir + "' is not a folder.",
                          "Open a project folder (the one with factoria.json).");
    b.cancel = cancel;
    const auto cancelled = [&] { return make_error("The scan was cancelled.", "Ask again to scan the project."); };
    b.list_files();
    for (const std::string& f : std::vector<std::string>(b.g.files)) {  // a copy: the walk reads b.g.files
        if (b.cancelled()) return cancelled();
        const std::string lower = to_lower(f);
        if (ends_with(lower, ".json"))
            b.json_file(f);
        else if (ends_with(lower, ".js"))
            b.script_file(f);
        else if (ends_with(lower, kDialogueSuffix))
            b.dialogue_file(f);
        else if (ends_with(lower, ".gltf"))
            b.gltf_file(f);
        else if (ends_with(lower, ".obj"))
            b.model_text_file(f, true);
        else if (ends_with(lower, ".mtl"))
            b.model_text_file(f, false);
    }
    if (b.cancelled()) return cancelled();
    return std::move(b.g);
}

std::vector<std::string> graph_root_descriptions() {
    return {
        "factoria.json and everything it names (the start scene, the other scenes it lists, icons, fonts, the locale "
        "file of each language)",
        "every script (*.js): scripts load files by name and run as tools, tests and plugins, so what they name counts "
        "as used",
        "everything under store/ (the store listing)",
        "every *.worldmap.json: the world map panel and terrain.from_map read them by path, so the pictures and biomes "
        "they name count as used"};
}

std::vector<std::string> graph_unused_files(const ProjectGraph& graph) {
    std::map<std::string, std::vector<std::string>> next;
    for (const GraphEdge& e : graph.edges)
        if (e.exists && !e.weak) next[e.from].push_back(e.to);
    std::set<std::string> reached;
    std::vector<std::string> work;
    for (const std::string& f : graph.files) {
        const std::string lower = to_lower(f);
        if (f == kProjectFileName || ends_with(lower, ".js") || starts_with(lower, "store/") ||
            ends_with(lower, ".worldmap.json")) {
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

std::vector<GraphEdge> graph_breaks_if_moved(const ProjectGraph& graph, const std::string& from,
                                             const std::string& to) {
    std::vector<GraphEdge> out = graph_breaks_if_removed(graph, from);
    const auto exists = [&](const std::string& path) {
        return std::binary_search(graph.files.begin(), graph.files.end(), path);
    };
    for (const GraphEdge& e : graph.edges) {
        // A relative path of a file that moves, to a file that stays: it breaks only when, read from the file's new folder, it no
        // longer names that file (a move between two folders at the same depth keeps "../lib/x.js" working; a deeper one does not).
        if (!e.exists || !e.relative || e.spec.empty() || !is_under(e.from, from) || is_under(e.to, from)) continue;
        const std::string movedFrom = to + e.from.substr(from.size());
        const std::string folder = fs::parent(movedFrom);
        const auto joined = fs::normalize_checked(folder.empty() ? e.spec : folder + "/" + e.spec);
        if (joined && *joined == e.to) continue;
        const auto module =
            resolve_module_path(movedFrom, e.spec, exists);  // an import without ".js", as the loader reads it
        if (module && module_file_of(*module) == e.to) continue;
        GraphEdge outgoing = e;
        outgoing.kind = "outgoing";
        out.push_back(std::move(outgoing));
    }
    return out;
}

std::vector<std::string> graph_break_lines(const std::vector<GraphEdge>& breaks) {
    std::vector<std::string> out;
    for (const GraphEdge& e : breaks) {
        std::string line = e.from;
        const std::string at = at_text(e);
        if (!at.empty()) line += " " + at;
        if (e.kind == "outgoing")
            line += " (its relative path to " + e.to + " would stop reaching it)";
        else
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
    info.summary =
        "Who uses what: the files a file uses, the files that use it, unused assets, what a rename or delete breaks.";
    info.description =
        "Reads the project (scenes, prefabs, scripts, factoria.json, assets.json, materials, timelines, songs, "
        "dialogues, locale "
        "tables) and answers from the references between files. Give ONE of: `path` (a file: returns {uses, usedBy}, "
        "each "
        "entry with the other file, its kind and the JSON pointer or script line), `unused` (assets nothing reaches), "
        "`rename` {from, to} (every reference that would point nowhere), `delete` (a file or folder: what breaks). "
        "With "
        "none, returns the totals and the references that match a file only in another case. Changes nothing. "
        "Example: {\"path\":\"assets/hero.png\"}" FA_COMMAND_DETAILS
        "Edges: the reflected asset fields of each component and the `prefab` of an instance (kind = the asset type, "
        "or "
        "\"prefab\"); script imports and string literals that are project paths (\"import\", \"literal\"; a path built "
        "at run "
        "time is invisible); factoria.json (\"project\", plus locales/<language>.json); assets.json entries "
        "(\"manifest\": "
        "weak, they describe a file and do not keep it alive); any other string of a JSON document that is a project "
        "path "
        "(\"timeline\", \"rewrite\", \"table\", \"song\", \"material\", \"string\"...); the `document` of a "
        "VoxelVolume "
        "(\"voxel\") and the `document` of a LevelGeometry (\"level\"), whose material slots' `texture` and `material` "
        "strings are edges of their own; the tables a data table's "
        "`row` columns "
        "point at (\"table\"); the files a .gltf names in its buffers and images "
        "(\"buffer\", "
        "\"image\"), the voice recordings (\"voice\") and the scripts (\"call\") a .dialogue file uses, the `mtllib` "
        "of an .obj (\"mtllib\") and the `map_*` textures of an .mtl (\"map\"). Paths are "
        "project-relative, compared case-sensitively; a "
        "reference that matches only ignoring case has `caseOnly` and is listed in `caseMismatches` (it works on "
        "Windows and "
        "macOS and breaks on Linux). A reference to a file that is not there has `missing`.\n"
        "`unused` roots: factoria.json and what it names, every script (*.js), everything under store/, and every "
        "*.worldmap.json (so the pictures and biomes it names are used). A "
        "candidate is an "
        "asset (picture, sound, model, font, video, hdri, material, palette, voxel and level document), scene, prefab, "
        "timeline, "
        "rewrite rules, "
        "table, song, "
        "dialogue "
        "or locale "
        "table "
        "outside tools/, tests/, plugins/, docs/ and store/ that no root reaches through non-weak edges. Files a "
        "script "
        "loads by a name it builds at run time look unused: check the list before deleting.\n"
        "A .voxel.json is a candidate and a target of references, but it is not scanned for references itself.\n"
        "`rename` / `delete` take a file or a folder. They return `breaks` (file, pointer or line, kind), and for "
        "rename "
        "`fixes` (references to a file that is missing today and would work after the rename) and `toExists`. A rename "
        "of a "
        "script (or of a folder with scripts) also lists, with kind \"outgoing\", the script's own relative imports "
        "and "
        "\"./x\" literals that the move to another folder stops resolving (`names` is the file they reached). No "
        "command moves "
        "a file and updates its references: after moving or copying the file (fs.write, fs.delete) edit each reference "
        "listed "
        "(scene.set_component, fs.edit) and run project.validate. Lists are cut at 200 entries (`total` says how "
        "many).";
    info.inputSchema = Json::parse(R"({"type":"object","properties":{
        "path":{"type":"string","description":"A project file (\"assets/hero.png\"): returns what it uses and what uses it."},
        "unused":{"type":"boolean","description":"true: list the files no root reaches (roots in the result)."},
        "rename":{"type":"object","description":"What a rename or move would break.","properties":{
            "from":{"type":"string","description":"The file or folder as it is now."},
            "to":{"type":"string","description":"Where it would go."}},"required":["from","to"]},
        "delete":{"type":"string","description":"A file or folder (project-relative): returns the references that would point nowhere."}}})");
    registry.add(info, [projectDir](const Json& args) {
        if (!args.is_object() && !args.is_null())
            bad("", "expected an object.", "Example: {\"path\":\"assets/hero.png\"}");
        std::vector<std::string> modes;
        for (const char* k : {"path", "rename", "delete"})
            if (args.is_object() && args.contains(k) && !args[k].is_null()) modes.push_back(k);
        const bool unused =
            args.is_object() && args.contains("unused") && args["unused"].is_boolean() && args["unused"].get<bool>();
        if (args.is_object() && args.contains("unused") && !args["unused"].is_boolean())
            bad("/unused", "expected true or false.", "Pass {\"unused\": true} or leave it out.");
        if (unused) modes.push_back("unused");
        if (modes.size() > 1)
            bad("/" + modes[1],
                "`" + modes[0] + "` and `" + modes[1] +
                    "` ask different questions; give only one of path, unused, rename, delete.",
                "Call project.graph once for each.");
        std::string renameFrom, renameTo;
        if (!modes.empty() && modes[0] == "rename") {
            const Json& r = args["rename"];
            if (!r.is_object() || !r.contains("from") || !r.contains("to"))
                bad("/rename", "expected {\"from\": ..., \"to\": ...}.",
                    "Example: {\"rename\":{\"from\":\"assets/a.png\",\"to\":\"assets/b.png\"}}");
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
            warnings.push_back("The project has more than " + std::to_string(kMaxGraphFiles) +
                               " files: the rest are not in the graph.");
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
            if (!caseMismatches.empty() && caseMismatches.size() > kMaxListed)
                out["caseMismatchesTotal"] = caseMismatches.size();
            if (!caseMismatches.empty())
                warnings.push_back(std::to_string(caseMismatches.size()) +
                                   " reference(s) match a file only when case is ignored: they work on Windows and "
                                   "macOS and fail on Linux.");
        } else if (modes[0] == "path") {
            const Located at = locate(g, pathArg, "/path", false);
            if (!at.caseWarning.empty()) warnings.push_back(at.caseWarning);
            out["path"] = at.path;
            const std::vector<GraphEdge> uses = graph_uses(g, at.path);
            out["uses"] = list_json(uses, false);
            out["usedBy"] = list_json(graph_used_by(g, at.path), true);
            for (const GraphEdge& e : uses)
                if (e.caseOnly)
                    warnings.push_back(e.from + " " + at_text(e) + " writes '" + e.written + "' but the file is '" +
                                       e.to + "'.");
        } else if (modes[0] == "unused") {
            const std::vector<std::string> list = graph_unused_files(g);
            out["roots"] = strings_json(graph_root_descriptions());
            out["total"] = list.size();
            out["unused"] = strings_json(list);
            out["note"] = "A file a script loads by a name it builds at run time (\"assets/enemy_\" + n + \".png\") "
                          "shows here: check "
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
            const std::vector<GraphEdge> breaks = graph_breaks_if_moved(g, at.path, renameTo);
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
            out["lines"] = strings_json(graph_break_lines(breaks));
            out["fixes"] = capped(fixes);
            out["toExists"] = toExists;
            out["fixedByCommand"] = false;
            out["note"] = "No command renames or moves a file and updates the references to it today. Each entry of "
                          "`breaks` names the "
                          "file and the pointer or line to edit (scene.set_component or fs.edit); run project.validate "
                          "afterwards.";
            if (toExists && !caseOnlyRename)
                warnings.push_back("'" + target + "' already exists in the project: a move would overwrite it.");
            if (caseOnlyRename)
                warnings.push_back(
                    "`from` and `to` differ only in case: Windows and macOS see one file, so the move has to go "
                    "through a temporary name there.");
        }
        out["warnings"] = warnings;
        return out;
    });
    declare_command_capabilities(registry, {{"project.graph", capability_sets::reads()}});
}

}  // namespace fa
