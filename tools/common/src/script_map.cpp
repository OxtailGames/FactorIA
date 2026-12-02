// The script map and script.symbolicate (fa/tooling/script_map.h).
#include "fa/tooling/script_map.h"

#include <algorithm>
#include <cctype>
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

// The name QuickJS prints for a function the instrumenter calls "Player.onUpdate" or "(anonymous)".
std::string quickjs_name(const std::string& qualified) {
    if (qualified == "(anonymous)") return "<anonymous>";
    const std::size_t dot = qualified.rfind('.');
    return dot == std::string::npos ? qualified : qualified.substr(dot + 1);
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
        return make_error(where + pointer + ": " + what,
                          "A script map is the <game>-<platform>.scriptmap.json an export with export.scriptDebugInfo "
                          "false writes beside its folder; pass that file as `map`.");
    };
    if (!root.is_object() || root.value("format", std::string()) != kMapFormat)
        return fail("", "this is not a script map (expected an object with \"format\": \"" + std::string(kMapFormat) +
                            "\")");
    ScriptMap map;
    map.game = root.value("game", std::string());
    map.engine = root.value("engine", std::string());
    map.buildId = root.value("buildId", std::string());
    if (map.buildId.empty()) return fail("/buildId", "missing: the map does not name its build");
    if (root.contains("keptDebugInfo") && root["keptDebugInfo"].is_array())
        for (const Json& k : root["keptDebugInfo"])
            if (k.is_string()) map.keptDebugInfo.push_back(k.get<std::string>());
    if (!root.contains("modules") || !root["modules"].is_array()) return fail("/modules", "expected an array");
    std::size_t mi = 0;
    for (const Json& mj : root["modules"]) {
        const std::string mp = "/modules/" + std::to_string(mi++);
        if (!mj.is_object() || !mj.contains("file") || !mj["file"].is_string())
            return fail(mp, "expected an object with a \"file\"");
        ScriptMapModule m;
        m.file = mj["file"].get<std::string>();
        m.analysed = mj.value("analysed", true);
        if (mj.contains("imports") && mj["imports"].is_array())
            for (const Json& i : mj["imports"])
                if (i.is_string()) m.imports.push_back(i.get<std::string>());
        if (mj.contains("functions") && mj["functions"].is_array()) {
            for (const Json& fj : mj["functions"]) {
                if (!fj.is_object() || !fj.contains("name") || !fj["name"].is_string())
                    return fail(mp + "/functions", "expected objects with a \"name\"");
                ScriptMapFunction f;
                f.name = fj["name"].get<std::string>();
                f.qualified = fj.value("qualified", f.name);
                f.line = fj.value("line", 0);
                f.column = fj.value("column", 0);
                f.endLine = fj.value("endLine", 0);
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

}  // namespace

Result<Json> symbolicate_trace(const ScriptMap& map, std::string_view trace) {
    // The build the trace came from, when the log says so ("script build <id>").
    std::string traceBuild;
    const std::string text(trace);
    constexpr std::string_view kMark = "script build ";
    if (const std::size_t at = text.find(kMark); at != std::string::npos) {
        std::size_t e = at + kMark.size();
        while (e < text.size() && std::isxdigit(static_cast<unsigned char>(text[e]))) ++e;
        traceBuild = text.substr(at + kMark.size(), e - at - kMark.size());
    }
    if (!traceBuild.empty() && traceBuild != map.buildId)
        return make_error("this map is of build " + map.buildId + " but the trace comes from build " + traceBuild +
                              " (the game logged \"script build " + traceBuild + "\" at start)",
                          "Use the .scriptmap.json the export of that build wrote. The build id changes with every "
                          "export whose scripts changed, so keep each released build's map with the release.");

    std::map<std::string, const ScriptMapModule*> byFile;
    for (const ScriptMapModule& m : map.modules) byFile[m.file] = &m;

    std::vector<Item> items;
    for (std::size_t pos = 0; pos <= text.size();) {
        std::size_t eol = text.find('\n', pos);
        if (eol == std::string::npos) eol = text.size();
        Item it;
        it.line = text.substr(pos, eol - pos);
        if (!it.line.empty() && it.line.back() == '\r') it.line.pop_back();
        classify(it);
        items.push_back(std::move(it));
        pos = eol + 1;
    }

    for (Item& it : items) {
        if (it.kind != Kind::Stripped) continue;
        for (const ScriptMapModule& m : map.modules) {
            for (const ScriptMapFunction& f : m.functions)
                if (name_matches(it.name, f.name)) it.cands.push_back({&m, &f});
        }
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
    for (int pass = 0; pass < 2; ++pass) {
        for (std::size_t i = 0; i + 1 < items.size(); ++i) {
            Item &callee = items[i], &caller = items[i + 1];
            if (!callee.frame || !caller.frame || callee.kind != Kind::Stripped) continue;
            if (caller.kind == Kind::Other || (caller.kind == Kind::Stripped && caller.cands.empty())) continue;
            const std::set<std::string> callerFiles = files_of(caller);
            std::vector<Cand> kept;
            for (const Cand& c : callee.cands)
                if (std::any_of(callerFiles.begin(), callerFiles.end(),
                                [&](const std::string& f) { return reachable(f, c.module->file); }))
                    kept.push_back(c);
            if (!kept.empty()) callee.cands = std::move(kept);
            if (caller.kind != Kind::Stripped) continue;
            const std::set<std::string> calleeFiles = files_of(callee);
            std::vector<Cand> keptCallers;
            for (const Cand& k : caller.cands)
                if (std::any_of(calleeFiles.begin(), calleeFiles.end(),
                                [&](const std::string& f) { return reachable(k.module->file, f); }))
                    keptCallers.push_back(k);
            if (!keptCallers.empty()) caller.cands = std::move(keptCallers);
        }
    }

    Json frames = Json::array();
    std::string rewritten;
    int resolved = 0, ambiguous = 0, unknown = 0;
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
            if (it.cands.size() == 1) {
                ++resolved;
                const Cand& c = it.cands[0];
                f["status"] = "resolved";
                f["file"] = c.module->file;
                f["line"] = c.fn->line;
                f["column"] = c.fn->column;
                f["function"] = c.fn->qualified;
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
                f["note"] = std::to_string(it.cands.size()) +
                            " functions in the map have this name; the lines are where each is defined";
                replacement = "(one of " + shown + ")";
            }
            frames.push_back(std::move(f));
            line = it.line.substr(0, it.at) + replacement + it.line.substr(it.end);
        }
        rewritten += line;
        if (i + 1 < items.size()) rewritten += '\n';
    }
    Json notes = Json::array();
    if (traceBuild.empty() && (resolved + ambiguous + unknown) > 0)
        notes.push_back(
            "The trace names no build (a line \"script build <id>\" of the game's log): that this map belongs "
            "to the build that wrote it is not checked. Map build: " +
            map.buildId + ".");
    if (!map.keptDebugInfo.empty() && (resolved + ambiguous + unknown) > 0)
        notes.push_back("Frames that already show a file and line (modules that use import() or import.meta keep them) "
                        "were left as they are.");
    return Json::object({{"build", Json::object({{"map", map.buildId},
                                                 {"trace", traceBuild.empty() ? Json(nullptr) : Json(traceBuild)},
                                                 {"checked", !traceBuild.empty()}})},
                         {"frames", std::move(frames)},
                         {"resolved", resolved},
                         {"ambiguous", ambiguous},
                         {"unknown", unknown},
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
        "resolved|ambiguous|unknown, file, line, column, function, candidates}], resolved, ambiguous, unknown, trace "
        "(the text with each frame rewritten), notes}. A frame gives the function's DEFINITION line, not the line that "
        "failed: the line table is not shipped. A name several functions share lists them as candidates, narrowed by "
        "the "
        "frame that called it. A map of another build than the log's `script build <id>` line is refused. Example: "
        "{\"map\":\"build/export/my-game-linux.scriptmap.json\",\"trace\":\"TypeError: x is undefined\\n    at "
        "onUpdate "
        "(<null>:0:1)\"}." FA_COMMAND_DETAILS
        "Why only the definition line: QuickJS stores a module's file name and each function's line table in its debug "
        "info, and that is what the export strips (nothing opaque is left to print in their place), so what a frame "
        "keeps is the function's own name. The map holds, per module, its path and imports and, per function, its "
        "name, line and column (from the debugger's parser), and the id of the build (the game logs \"script build "
        "<id>\" once at start, and the pack holds the same id). A module that uses import() or import.meta keeps its "
        "debug info and shows its file and line as it is. Anonymous functions are all called <anonymous>. See "
        "docs/EXPORTING.md, \"Scripts without their map\".";
    c.inputSchema = Json::parse(R"({"type":"object","required":["map","trace"],"properties":{
        "map":{"type":"string","description":"Path of the .scriptmap.json the export wrote (absolute, relative to the current folder, or relative to the project)."},
        "trace":{"type":"string","description":"The stack trace, or a log that holds one or more: lines like \"    at onUpdate (<null>:0:1)\". A line \"script build <id>\" in it is checked against the map's build."}}})");
    registry.add(c, [projectDir](const Json& a) {
        const std::string mapPath = a.value("map", std::string());
        if (mapPath.empty())
            throw CommandError("invalid_argument", "/map: missing", "Pass the path of the .scriptmap.json.");
        if (!a.contains("trace") || !a["trace"].is_string())
            throw CommandError("invalid_argument", "/trace: expected the text of a stack trace or a log", "");
        std::filesystem::path file = fs::path_from_utf8(mapPath);
        std::error_code ec;
        if (!std::filesystem::exists(fs::os_path(file), ec) && file.is_relative() && !projectDir.empty())
            file = fs::path_from_utf8(projectDir) / file;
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
