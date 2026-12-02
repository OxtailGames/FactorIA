// The script map and script.symbolicate (fa/tooling/script_map.h).
#include "fa/tooling/script_map.h"

#include <algorithm>
#include <cctype>
#include <cstdio>
#include <map>
#include <set>

#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/strings.h"
#include "fa/core/capability.h"
#include "fa/tooling/script_instrument.h"
#include "util.h"

namespace fa {

namespace {

constexpr const char* kMapFormat = "factoria.scriptmap/1";
constexpr int kMaxListedCandidates = 12;
constexpr std::uintmax_t kMaxTraceBytes = 8ull * 1024 * 1024;  // script.symbolicate: the trace or log
constexpr std::uintmax_t kMaxMapBytes = 64ull * 1024 * 1024;   // script.symbolicate: the map file
std::string megabytes(std::uintmax_t bytes) {
    char buf[32];
    std::snprintf(buf, sizeof buf, "%.1f MB", static_cast<double>(bytes) / (1024.0 * 1024.0));
    return buf;
}

bool is_identifier(const std::string& s) {
    if (s.empty() || std::isdigit(static_cast<unsigned char>(s[0]))) return false;
    return std::all_of(s.begin(), s.end(),
                       [](unsigned char c) { return std::isalnum(c) || c == '_' || c == '$' || c >= 0x80; });
}

// The name QuickJS prints for a function the instrumenter calls "Player.onUpdate", "Seq.[Symbol.iterator]", "Box.#secret" or
// "(anonymous)". The class is what goes before the FIRST dot (a class name has none; a computed key such as
// "[Symbol.iterator]" does), and a method keeps its own spelling: a computed key in brackets, a private name with its `#`. A
// leading "static ", "get " or "set " of the member is not part of the name a frame shows for the function ("get x" is
// matched by name_matches).
std::string quickjs_name(const std::string& qualified) {
    if (qualified == "(anonymous)") return "<anonymous>";
    std::string member = qualified;
    const std::size_t dot = qualified.find('.');
    if (dot != std::string::npos && is_identifier(qualified.substr(0, dot))) member = qualified.substr(dot + 1);
    for (const char* prefix : {"static ", "get ", "set "})
        if (member.rfind(prefix, 0) == 0 && member.size() > std::string(prefix).size())
            member = member.substr(std::string(prefix).size());
    return member;
}

}  // namespace

// ------------------------------------------------------------------------------------------------ the map

Json ScriptMap::to_json() const {
    Json mods = Json::array();
    for (const ScriptMapModule& m : modules) {
        Json fns = Json::array();
        for (const ScriptMapFunction& f : m.functions) {
            Json o = Json::object({{"name", f.name}, {"line", f.line}, {"column", f.column}});
            if (f.qualified != f.name) o["qualified"] = f.qualified;
            if (f.endLine > f.line) o["endLine"] = f.endLine;
            fns.push_back(std::move(o));
        }
        Json o = Json::object({{"file", m.file}, {"imports", m.imports}, {"functions", std::move(fns)}});
        if (!m.analysed) o["analysed"] = false;
        mods.push_back(std::move(o));
    }
    return Json::object(
        {{"format", kMapFormat},
         {"about",
          "The script map of a release export built without debug info (export.scriptDebugInfo false). Keep it "
          "and do NOT ship it: it holds the paths and function names the game's scripts no longer carry. "
          "`factoria call script.symbolicate '{\"map\":\"<this file>\",\"trace\":\"<stack trace or log>\"}'` "
          "turns a stack trace from a player's log back into files and lines."},
         {"game", game},
         {"engine", engine},
         {"buildId", buildId},
         {"keptDebugInfo", keptDebugInfo},
         {"modules", std::move(mods)}});
}

std::string script_build_id(std::vector<std::pair<std::string, std::string>> scripts) {
    std::sort(scripts.begin(), scripts.end());
    std::string all;
    for (const auto& [path, bytes] : scripts) {
        all += path;
        all += '\0';
        all += std::to_string(bytes.size());
        all += '\0';
        all += bytes;
    }
    return sha256_hex(all).substr(0, 16);
}

ScriptMapModule make_script_map_module(const std::string& file, std::string_view source,
                                       const std::vector<std::string>& imports, std::string& warning) {
    ScriptMapModule m;
    m.file = file;
    for (const std::string& i : imports)
        if (i != "factoria" && i != "factoria:test") m.imports.push_back(i);
    // The top level of a module is a function QuickJS calls "<eval>".
    m.functions.push_back({"<eval>", "(module top level)", 1, 1, 0});
    auto parsed = instrument_script(file, source, 0);
    if (!parsed.ok()) {
        m.analysed = false;
        warning = "the functions of '" + file + "' could not be listed for the script map (" + parsed.error().message +
                  "): its frames resolve to the module only";
        return m;
    }
    for (const ScriptDebugInfo::Function& f : parsed->info.functions)
        m.functions.push_back({quickjs_name(f.name), f.name, f.line, f.column, f.endLine});
    return m;
}

Result<ScriptMap> parse_script_map(std::string_view text, const std::string& where) {
    auto j = parse_json(std::string(text), where);
    if (!j.ok()) return j.error();
    const Json& root = *j;
    auto fail = [&](const std::string& pointer, const std::string& what) -> Result<ScriptMap> {
        return make_error(where + " " + (pointer.empty() ? "/" : pointer) + ": " + what,
                          "A script map is the <game>-<platform>.scriptmap.json an export with export.scriptDebugInfo "
                          "false writes beside its folder; pass that file as `map`.");
    };
    auto str = [](const Json& o, const char* key) {
        return o.contains(key) && o[key].is_string() ? o[key].get<std::string>() : std::string();
    };
    auto num = [](const Json& o, const char* key) {
        if (!o.contains(key) || !o[key].is_number()) return 0;
        const double v = o[key].get<double>();
        return v < 0 ? 0 : v > 1e9 ? 1000000000 : static_cast<int>(v);
    };
    if (!root.is_object() || str(root, "format") != kMapFormat)
        return fail("", "this is not a script map (expected an object with \"format\": \"" + std::string(kMapFormat) +
                            "\")");
    ScriptMap map;
    map.game = str(root, "game");
    map.engine = str(root, "engine");
    map.buildId = str(root, "buildId");
    if (map.buildId.empty()) return fail("/buildId", "missing or not a string: the map does not name its build");
    if (root.contains("keptDebugInfo") && root["keptDebugInfo"].is_array())
        for (const Json& k : root["keptDebugInfo"])
            if (k.is_string()) map.keptDebugInfo.push_back(k.get<std::string>());
    if (!root.contains("modules") || !root["modules"].is_array()) return fail("/modules", "expected an array");
    std::size_t mi = 0;
    for (const Json& mj : root["modules"]) {
        const std::string mp = "/modules/" + std::to_string(mi++);
        if (!mj.is_object() || !mj.contains("file") || !mj["file"].is_string())
            return fail(mp, "expected an object with a \"file\" string");
        ScriptMapModule m;
        m.file = mj["file"].get<std::string>();
        m.analysed = !mj.contains("analysed") || !mj["analysed"].is_boolean() || mj["analysed"].get<bool>();
        if (mj.contains("imports")) {
            if (!mj["imports"].is_array()) return fail(mp + "/imports", "expected an array of module paths");
            for (const Json& i : mj["imports"])
                if (i.is_string()) m.imports.push_back(i.get<std::string>());
        }
        if (mj.contains("functions")) {
            if (!mj["functions"].is_array()) return fail(mp + "/functions", "expected an array");
            std::size_t fi = 0;
            for (const Json& fj : mj["functions"]) {
                const std::string fp = mp + "/functions/" + std::to_string(fi++);
                if (!fj.is_object() || !fj.contains("name") || !fj["name"].is_string())
                    return fail(fp, "expected an object with a \"name\" string");
                ScriptMapFunction f;
                f.name = fj["name"].get<std::string>();
                f.qualified = fj.contains("qualified") && fj["qualified"].is_string()
                                  ? fj["qualified"].get<std::string>()
                                  : f.name;
                f.line = num(fj, "line");
                f.column = num(fj, "column");
                f.endLine = num(fj, "endLine");
                m.functions.push_back(std::move(f));
            }
        }
        map.modules.push_back(std::move(m));
    }
    return map;
}

// ------------------------------------------------------------------------------------------------ symbolicate

namespace {

struct Cand {
    const ScriptMapModule* module = nullptr;
    const ScriptMapFunction* fn = nullptr;  // null: the module only (its functions were not listed)
};

enum class Kind { Other, Stripped, Kept };

struct Item {
    std::string line;  // the trace line, without its line break
    Kind kind = Kind::Other;
    bool frame = false;  // an "at ..." line: consecutive ones are one stack
    std::string name;    // Stripped: the function name; Kept: the file
    std::size_t at = 0;  // Stripped: where the "(<null>...)" part starts in `line`, and where it ends
    std::size_t end = 0;
    std::vector<Cand> cands;
    std::string build;                 // the build the log named last before this line ("" when none yet)
    std::size_t candidatesBefore = 0;  // how many functions of the map had this name before the callers narrowed them
};

std::string trim(const std::string& s) {
    std::size_t a = 0, b = s.size();
    while (a < b && std::isspace(static_cast<unsigned char>(s[a]))) ++a;
    while (b > a && std::isspace(static_cast<unsigned char>(s[b - 1]))) --b;
    return s.substr(a, b - a);
}

// "at fn (<null>)" -> Stripped; "at fn (file:line:col)" or "at file:line:col" -> Kept; any other "at ..." line is a frame we
// leave alone ("(native)").
void classify(Item& it) {
    const std::string t = trim(it.line);
    // QuickJS prints a frame without file name and line table as "at fn (<null>:0:1)" (older and newer builds may print
    // "(<null>)"): the function name and a position that is not one.
    const std::size_t lp = it.line.rfind(" (<null>");
    if (lp != std::string::npos) {
        const std::string tail = trim(it.line.substr(lp + 2));  // "<null>:0:1)" or "<null>)"
        bool shape = !tail.empty() && tail.back() == ')';
        for (std::size_t i = 7; shape && i + 1 < tail.size(); ++i)
            shape = std::isdigit(static_cast<unsigned char>(tail[i])) || tail[i] == ':' || tail[i] == '-';
        shape = shape && tail.rfind("<null>", 0) == 0 && (tail.size() == 7 || tail[6] == ':');
        std::size_t at = std::string::npos;
        for (std::size_t p = it.line.rfind("at ", lp); shape && p != std::string::npos;
             p = p == 0 ? std::string::npos : it.line.rfind("at ", p - 1)) {
            if (p == 0 || std::isspace(static_cast<unsigned char>(it.line[p - 1]))) {
                at = p;
                break;
            }
        }
        if (shape && at != std::string::npos) {
            it.frame = true;
            it.kind = Kind::Stripped;
            it.name = trim(it.line.substr(at + 3, lp - (at + 3)));
            it.at = lp + 1;
            it.end = it.line.rfind(')') + 1;
            return;
        }
    }
    if (t.rfind("at ", 0) != 0) return;
    it.frame = true;
    std::string where = t.substr(3);
    if (const std::size_t parenAt = where.rfind('(');
        parenAt != std::string::npos && !where.empty() && where.back() == ')')
        where = where.substr(parenAt + 1, where.size() - parenAt - 2);
    const std::size_t c2 = where.rfind(':');
    const std::size_t c1 = c2 == std::string::npos || c2 == 0 ? std::string::npos : where.rfind(':', c2 - 1);
    if (c1 == std::string::npos || c1 == 0) return;
    auto digits = [](const std::string& s) {
        return !s.empty() && std::all_of(s.begin(), s.end(), [](unsigned char c) { return std::isdigit(c) != 0; });
    };
    if (!digits(where.substr(c1 + 1, c2 - c1 - 1)) || !digits(where.substr(c2 + 1))) return;
    it.kind = Kind::Kept;
    it.name = where.substr(0, c1);
}

bool name_matches(const std::string& frame, const std::string& fn) {
    // The parser does not know the value of a computed key (`[Symbol.iterator]() {}`): it lists the method as
    // "[computed]", and QuickJS prints a symbol-keyed method as "[Symbol.iterator]" (a getter as "get [Symbol.iterator]").
    if (fn == "[computed]") {
        const std::string bare = frame.rfind("get ", 0) == 0 || frame.rfind("set ", 0) == 0 ? frame.substr(4) : frame;
        return !bare.empty() && bare[0] == '[';
    }
    return frame == fn || frame == "get " + fn || frame == "set " + fn;
}

std::set<std::string> files_of(const Item& it) {
    std::set<std::string> out;
    if (it.kind == Kind::Kept) {
        out.insert(it.name);
        return out;
    }
    for (const Cand& c : it.cands) out.insert(c.module->file);
    return out;
}

// The build a trace line names: the first "script build <16 hex digits>" on it, lowercase; "" when it has none.
std::string build_marker_of_line(std::string_view line) {
    constexpr std::string_view kMark = "script build ";
    for (std::size_t at = line.find(kMark); at != std::string_view::npos; at = line.find(kMark, at + 1)) {
        std::size_t b = at + kMark.size(), e = b;
        while (e < line.size() && std::isxdigit(static_cast<unsigned char>(line[e]))) ++e;
        // A word boundary on both sides: "xscript build <id>" and "script build <id>z" are not markers either.
        const auto isWord = [](char c) { return std::isalnum(static_cast<unsigned char>(c)) || c == '_'; };
        if (e - b != 16 || (at > 0 && isWord(line[at - 1])) || (e < line.size() && isWord(line[e]))) continue;
        std::string id(line.substr(b, 16));
        for (char& c : id) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
        return id;
    }
    return std::string();
}

}  // namespace

Result<Json> symbolicate_trace(const ScriptMap& map, std::string_view trace) {
    // The build the trace came from, when the log says so: a "script build <16 hex digits>" line (the game logs one at
    // start). A run of hex digits of another length is not a build id and is ignored. ONE rule for the list of builds
    // and for the segments of the log: a line names at most one build, the FIRST valid marker on it (a second marker on
    // the same line is text, not a new run), so the two always agree.
    std::vector<std::string> traceBuilds;  // distinct, in order of first appearance
    const std::string text(trace);
    for (std::size_t pos = 0; pos <= text.size();) {
        std::size_t eol = text.find('\n', pos);
        if (eol == std::string::npos) eol = text.size();
        const std::string id = build_marker_of_line(std::string_view(text).substr(pos, eol - pos));
        if (!id.empty() && std::find(traceBuilds.begin(), traceBuilds.end(), id) == traceBuilds.end())
            traceBuilds.push_back(id);
        pos = eol + 1;
    }
    std::string traceBuild = traceBuilds.empty() ? std::string() : traceBuilds.front();
    std::vector<std::string> buildNotes;
    if (traceBuilds.size() > 1) {
        std::string all;
        for (const std::string& id : traceBuilds) all += (all.empty() ? "" : ", ") + id;
        const bool has = std::find(traceBuilds.begin(), traceBuilds.end(), map.buildId) != traceBuilds.end();
        buildNotes.push_back(
            "The log names " + std::to_string(traceBuilds.size()) + " different builds (" + all +
            "): it holds the output of more than one run. Only the frames after a \"script build " + map.buildId +
            "\" line (this map's build) are resolved; the frames of the other builds are "
            "returned unresolved (status otherBuild): use the map of that build for them. Frames before "
            "the first \"script build\" line are read with this map.");
        if (has) traceBuild = map.buildId;
    }
    if (!traceBuild.empty() && traceBuild != map.buildId)
        return make_error("no map for this build: the map is of build " + map.buildId +
                              ", the trace comes from build " + traceBuild + " (the game logged \"script build " +
                              traceBuild + "\" at start), so nothing was resolved",
                          "Pass the .scriptmap.json that the export of build " + traceBuild +
                              " wrote (the export's report names it as scriptMap). The build id changes with every "
                              "export whose scripts changed, so keep each released build's map with the release.");

    std::map<std::string, const ScriptMapModule*> byFile;
    for (const ScriptMapModule& m : map.modules) byFile[m.file] = &m;

    // The build each line belongs to: a "script build <id>" line starts a segment (several runs in one log).
    auto build_of_line = [&](const std::string& line) { return build_marker_of_line(line); };
    std::string currentBuild;
    std::vector<Item> items;
    for (std::size_t pos = 0; pos <= text.size();) {
        std::size_t eol = text.find('\n', pos);
        if (eol == std::string::npos) eol = text.size();
        Item it;
        it.line = text.substr(pos, eol - pos);
        if (!it.line.empty() && it.line.back() == '\r') it.line.pop_back();
        if (const std::string id = build_of_line(it.line); !id.empty()) currentBuild = id;
        it.build = currentBuild;
        classify(it);
        items.push_back(std::move(it));
        pos = eol + 1;
    }

    for (Item& it : items) {
        if (it.kind != Kind::Stripped) continue;
        if (traceBuilds.size() > 1 && !it.build.empty() && it.build != map.buildId) continue;  // another build's frame
        for (const ScriptMapModule& m : map.modules) {
            for (const ScriptMapFunction& f : m.functions)
                if (name_matches(it.name, f.name)) it.cands.push_back({&m, &f});
        }
        it.candidatesBefore = it.cands.size();
    }

    // A frame's caller is the next frame of the same stack. The callee is in the caller's module or in a module that
    // module imports (a call through a callback or a native function leaves a "(native)" line between them: not narrowed).
    auto reachable = [&](const std::string& from, const std::string& to) {
        if (from == to) return true;
        const auto it = byFile.find(from);
        if (it == byFile.end()) return false;
        const auto& imp = it->second->imports;
        return std::find(imp.begin(), imp.end(), to) != imp.end();
    };
    // Narrowing needs ONE known module on the other side of the call: a caller that is itself spread over several modules
    // (or whose module the map cannot name) says nothing, so the candidates stay and the frame is marked ambiguous.
    for (int pass = 0; pass < 2; ++pass) {
        for (std::size_t i = 0; i + 1 < items.size(); ++i) {
            Item &callee = items[i], &caller = items[i + 1];
            if (!callee.frame || !caller.frame || callee.kind != Kind::Stripped) continue;
            if (caller.kind == Kind::Other || (caller.kind == Kind::Stripped && caller.cands.empty())) continue;
            const std::set<std::string> callerFiles = files_of(caller);
            if (callerFiles.size() == 1) {
                const std::string& from = *callerFiles.begin();
                std::vector<Cand> kept;
                for (const Cand& c : callee.cands)
                    if (reachable(from, c.module->file)) kept.push_back(c);
                if (!kept.empty()) callee.cands = std::move(kept);
            }
            if (caller.kind != Kind::Stripped) continue;
            const std::set<std::string> calleeFiles = files_of(callee);
            if (calleeFiles.size() != 1) continue;
            std::vector<Cand> keptCallers;
            for (const Cand& k : caller.cands)
                if (reachable(k.module->file, *calleeFiles.begin())) keptCallers.push_back(k);
            if (!keptCallers.empty()) caller.cands = std::move(keptCallers);
        }
    }
    // Why a frame with several candidates was not narrowed: said on the frame, never silent.
    auto ambiguity_note = [&](std::size_t i) {
        std::string why = std::to_string(items[i].cands.size()) +
                          " functions in the map have this name; the lines are where each is defined";
        if (i + 1 < items.size() && items[i + 1].frame && items[i + 1].kind != Kind::Other) {
            const std::set<std::string> callerFiles = files_of(items[i + 1]);
            if (callerFiles.size() > 1)
                why += ". The frame that called it is itself in several modules, so it does not narrow the choice";
            else if (callerFiles.size() == 1)
                why +=
                    ". The frame that called it is in " + *callerFiles.begin() +
                    ", which is not a module that holds one of them nor imports one of them (a callback, an event or a "
                    "function passed as a value can come from any module), so it does not narrow the choice";
        } else {
            why += ". No frame of the same stack calls it that could narrow the choice";
        }
        return why;
    };

    Json frames = Json::array();
    std::string rewritten;
    int resolved = 0, ambiguous = 0, unknown = 0, probable = 0, otherBuild = 0;
    // Functions of a module the map did not analyse, or whose debug info was kept, are not listed: a name that is unique
    // among the listed ones may still belong to one of them.
    // The note of a "probable" frame names them: the check is about the map, not about that frame's own module (a
    // stripped frame does not say which module it is in).
    std::string unlistedNames;
    for (const ScriptMapModule& m : map.modules)
        if (!m.analysed) unlistedNames += (unlistedNames.empty() ? "" : ", ") + m.file;
    for (const std::string& f : map.keptDebugInfo) unlistedNames += (unlistedNames.empty() ? "" : ", ") + f;
    const bool hasUnlisted = !unlistedNames.empty();
    auto where_text = [](const Cand& c) {
        return c.module->file + ":" + std::to_string(c.fn ? c.fn->line : 1) +
               (c.fn && c.fn->qualified != c.fn->name && c.fn->qualified != "(anonymous)" ? " " + c.fn->qualified : "");
    };
    auto cand_json = [](const Cand& c) {
        Json o = Json::object({{"file", c.module->file}});
        if (c.fn) {
            o["line"] = c.fn->line;
            o["column"] = c.fn->column;
            o["function"] = c.fn->qualified;
        }
        return o;
    };
    for (std::size_t i = 0; i < items.size(); ++i) {
        Item& it = items[i];
        std::string line = it.line;
        if (it.kind == Kind::Stripped) {
            Json f = Json::object({{"traceLine", i + 1}, {"frame", trim(it.line)}, {"name", it.name}});
            std::string replacement;
            if (traceBuilds.size() > 1 && !it.build.empty() && it.build != map.buildId) {
                ++otherBuild;
                f["status"] = "otherBuild";
                f["note"] = "this frame follows \"script build " + it.build +
                            "\" in the log, a run of another build "
                            "than this map's (" +
                            map.buildId +
                            "), so it was not resolved: call script.symbolicate "
                            "again with the map that the export of build " +
                            it.build + " wrote";
                replacement = "(<null>, build " + it.build + ")";
            } else if (it.cands.size() == 1) {
                const Cand& c = it.cands[0];
                if (hasUnlisted) {
                    ++probable;
                    f["status"] = "probable";
                    f["note"] = "the only function of this name that the map lists, but the map lists no functions "
                                "for " +
                                unlistedNames +
                                " (not analysed, or kept its debug info), and a frame does not "
                                "say which module it is in, so a function of one of them may have this name";
                } else {
                    ++resolved;
                    f["status"] = "resolved";
                }
                f["file"] = c.module->file;
                f["line"] = c.fn->line;
                f["column"] = c.fn->column;
                f["function"] = c.fn->qualified;
                if (it.candidatesBefore > 1)
                    f["narrowedFrom"] =
                        it.candidatesBefore;  // chosen among that many because of the frame that called it
                f["lineMeans"] = "where the function is defined: the line that failed inside it is not in a build "
                                 "without debug info";
                replacement = "(" + where_text(c) + ", defined here)";
            } else if (it.cands.empty()) {
                ++unknown;
                f["status"] = "unknown";
                f["note"] = "no function of this name is in the map: a function of the engine's own scripts, a "
                            "function created at run time, or a module the map does not list";
                replacement = "(<null>, not in the map)";
            } else {
                ++ambiguous;
                f["status"] = "ambiguous";
                Json list = Json::array();
                std::string shown;
                int n = 0;
                for (const Cand& c : it.cands) {
                    if (n++ < kMaxListedCandidates) {
                        list.push_back(cand_json(c));
                        shown += (shown.empty() ? "" : ", ") + where_text(c);
                    }
                }
                f["candidates"] = std::move(list);
                if (static_cast<int>(it.cands.size()) > kMaxListedCandidates) {
                    f["moreCandidates"] = static_cast<int>(it.cands.size()) - kMaxListedCandidates;
                    shown += ", ...";
                }
                f["note"] = ambiguity_note(i);
                replacement = "(one of " + shown + ")";
            }
            frames.push_back(std::move(f));
            line = it.line.substr(0, it.at) + replacement + it.line.substr(it.end);
        }
        rewritten += line;
        if (i + 1 < items.size()) rewritten += '\n';
    }
    Json notes = Json::array();
    for (const std::string& n : buildNotes) notes.push_back(n);
    if (traceBuild.empty() && (resolved + ambiguous + unknown + probable) > 0)
        notes.push_back(
            "The trace names no build (a line \"script build <id>\" of the game's log): that this map belongs "
            "to the build that wrote it is not checked. Map build: " +
            map.buildId + ".");
    if (!map.keptDebugInfo.empty() && (resolved + ambiguous + unknown + probable) > 0)
        notes.push_back("Frames that already show a file and line (modules that use import() or import.meta keep them) "
                        "were left as they are.");
    return Json::object({{"build", Json::object({{"map", map.buildId},
                                                 {"trace", traceBuild.empty() ? Json(nullptr) : Json(traceBuild)},
                                                 {"traceBuilds", traceBuilds},
                                                 {"checked", !traceBuild.empty()}})},
                         {"frames", std::move(frames)},
                         {"resolved", resolved},
                         {"ambiguous", ambiguous},
                         {"unknown", unknown},
                         {"probable", probable},
                         {"otherBuild", otherBuild},
                         {"trace", rewritten},
                         {"notes", std::move(notes)}});
}

// ------------------------------------------------------------------------------------------------ the command

void register_script_map_commands(CommandRegistry& registry, const std::string& projectDir) {
    CommandInfo c;
    c.name = "script.symbolicate";
    c.category = "script";
    c.readOnly = true;
    c.summary = "Turn a stack trace from a shipped game back into files and lines, with the export's script map.";
    c.description =
        "A release export built without script debug info (export.scriptDebugInfo false, the default for --release) "
        "writes <game>-<platform>.scriptmap.json beside the export. A stack trace in a player's log then reads \"at "
        "onUpdate (<null>:0:1)\"; this reads it with the map: {map, trace}. `trace` is text with one or more such "
        "lines (a "
        "whole log is fine: the frames are found in it). Returns {build, frames: [{traceLine, name, status: "
        "resolved|probable|ambiguous|unknown|otherBuild, file, line, column, function, candidates}], resolved, "
        "probable, ambiguous, unknown, otherBuild, trace "
        "(the text with each frame rewritten), notes}. A frame gives the function's DEFINITION line, not the line that "
        "failed: the line table is not shipped. A name several functions share lists them as candidates, narrowed by "
        "the "
        "frame that called it, only when that frame's module is known: otherwise every candidate is listed and the "
        "frame is "
        "marked ambiguous, with a note that says why. "
        "Example: "
        "{\"map\":\"build/export/my-game-linux.scriptmap.json\",\"trace\":\"TypeError: x is undefined\\n    at "
        "onUpdate "
        "(<null>:0:1)\"}." FA_COMMAND_DETAILS
        "Another build: when the trace names one build and it is not the map's, the call fails with \"no map for "
        "this build\" (pass the map of that build); when a log names several builds, the frames after another "
        "build's `script build <id>` line come back as status otherBuild with a note naming the map to use, and the "
        "rest are resolved. "
        "Why only the definition line: QuickJS stores the file name each function records and its line table in its "
        "debug info, and that is what the export strips (module names and import specifiers stay in the bytecode), "
        "so "
        "what a frame keeps is the function's own name. The map holds, per module, its path and imports and, per "
        "function, its "
        "name, line and column (from the debugger's parser), and the id of the build (the game logs \"script build "
        "<id>\" once at start, and the pack holds the same id). A module that uses import() or import.meta keeps its "
        "debug info and shows its file and line as it is. Anonymous functions are all called <anonymous>. See "
        "docs/EXPORTING.md, \"Scripts without their map\".";
    c.inputSchema = Json::parse(R"({"type":"object","required":["map","trace"],"properties":{
        "map":{"type":"string","description":"Path of the .scriptmap.json the export wrote (absolute, relative to the current folder, or relative to the project). At most 64 MB."},
        "trace":{"type":"string","description":"The stack trace, or a log that holds one or more: lines like \"    at onUpdate (<null>:0:1)\". A line \"script build <id>\" in it is checked against the map's build. At most 8 MB."}}})");
    registry.add(c, [projectDir](const Json& a) {
        const std::string mapPath = a.contains("map") && a["map"].is_string() ? a["map"].get<std::string>() : "";
        if (mapPath.empty())
            throw CommandError("invalid_argument", "/map: missing or not a string",
                               "Pass the path of the .scriptmap.json.");
        if (!a.contains("trace") || !a["trace"].is_string())
            throw CommandError("invalid_argument", "/trace: expected the text of a stack trace or a log", "");
        if (const std::size_t n = a["trace"].get_ref<const std::string&>().size(); n > kMaxTraceBytes)
            throw CommandError(
                "invalid_argument",
                "/trace: the text is " + megabytes(n) + ", more than the " + megabytes(kMaxTraceBytes) +
                    " script.symbolicate reads",
                "Pass the part of the log that holds the stack trace (a few lines around the error, with "
                "the \"script build <id>\" line if you have it), not the whole log.");
        std::filesystem::path file = fs::path_from_utf8(mapPath);
        std::error_code ec;
        if (!std::filesystem::exists(fs::os_path(file), ec) && file.is_relative() && !projectDir.empty())
            file = fs::path_from_utf8(projectDir) / file;
        std::error_code sizeEc;
        const std::uintmax_t mapBytes = std::filesystem::file_size(fs::os_path(file), sizeEc);
        if (!sizeEc && mapBytes > kMaxMapBytes)
            throw CommandError(
                "invalid_argument",
                "/map: '" + mapPath + "' is " + megabytes(mapBytes) + ", more than the " + megabytes(kMaxMapBytes) +
                    " script.symbolicate reads",
                "A script map is the <game>-<platform>.scriptmap.json an export writes (a few hundred KB "
                "for a big game): this file is something else, or damaged. Pass the one named as "
                "scriptMap in the export's report.");
        auto text = tooling_detail::read_file(file);
        if (!text)
            throw CommandError("not_found", "/map: cannot read '" + mapPath + "'",
                               "Pass the <game>-<platform>.scriptmap.json an export with export.scriptDebugInfo false "
                               "wrote next to its folder (the export's report names it as scriptMap).");
        auto map = parse_script_map(*text, mapPath);
        if (!map.ok()) throw CommandError("invalid_argument", map.error().message, map.error().hint);
        auto out = symbolicate_trace(*map, a["trace"].get<std::string>());
        if (!out.ok()) throw CommandError("invalid_argument", out.error().message, out.error().hint);
        return *out;
    });
    declare_command_capabilities(registry, {{"script.symbolicate", capability_sets::reads()}});
}

}  // namespace fa
