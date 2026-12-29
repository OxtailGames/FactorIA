// JS tools (tools/*.js -> project.<name> commands), eval, syntax check, hot reload and the test runner.
#include <algorithm>
#include <format>
#include <memory>
#include <mutex>
#include <vector>

#include "fa/core/date.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/i18n.h"
#include "fa/core/js_capability_scan.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/platform/input.h"
#include "fa/render/renderer.h"
#include "fa/script/bytecode.h"
#include <cstdio>
#include "debugger_internal.h"
#include "script_internal.h"

namespace fa {

using Impl = ScriptSystem::Impl;

namespace {

std::string sanitize_tool_name(std::string s) {
    for (char& c : s)
        if (!(std::isalnum(static_cast<unsigned char>(c)) || c == '_')) c = '_';
    return s;
}

std::string capability_list_text(const std::vector<std::string>& names) {
    std::string out;
    for (const std::string& n : names) out += (out.empty() ? "" : ", ") + n;
    return out;
}

std::string js_to_string(JSContext* ctx, JSValueConst v) {
    const char* s = JS_ToCString(ctx, v);
    std::string out = s ? s : "";
    if (s) JS_FreeCString(ctx, s);
    return out;
}

}  // namespace

namespace {
// Words a capability_denied refusal inside a tool of an untrusted project.
class UntrustedToolHint final : public CapabilityHintProvider {
public:
    std::string hint(const CapabilityDenial& d) const override {
        return "This project is not trusted, so its tools run with {read, state} only and `" + d.command.name +
               "` needs " + d.missing.to_string() + ". " + trust_how_text();
    }
};
}  // namespace

std::shared_ptr<const CapabilityHintProvider> untrusted_tool_hint() {
    static const std::shared_ptr<const CapabilityHintProvider> hint = std::make_shared<UntrustedToolHint>();
    return hint;
}

// How a person trusts the project (the tests and tools that were skipped say it).
const char* trust_how_text() {
    return "Read what the project's tools and tests do, then trust it: `factoria trust <project folder>` (a person at "
           "a "
           "terminal; `--folder` for your own project), or open it in the editor and choose \"Trust this version\". "
           "Tests and tools that ask for {read, state} only run without it. Do not trust the project yourself: ask the "
           "user to read "
           "it and trust it.";
}

std::optional<std::pair<std::string, std::string>> Impl::untrusted_refusal(const std::string& what, bool real) {
    if (!untrusted_code_running(real)) return std::nullopt;
    return std::make_pair(
        what + " was not run: this project is not trusted, so the code of its tools and tests gets {read, state} "
               "only and may not use the network, the platform's services or the clipboard.",
        std::string("This project is not trusted. ") + trust_how_text());
}

SkippedTool* Impl::stub_for(const std::string& commandName) {
    for (SkippedTool& t : skippedTools)
        if (!t.command.empty() && t.command == commandName) return &t;
    return nullptr;
}

void Impl::add_skipped_tool(SkippedTool t, const std::string& cname) {
    // The name is taken: a tool that runs wins over a stub, whatever the order of the files; between two stubs the first file wins.
    // The loser is listed as skipped (without a command) and gets a load error that names both files.
    std::string taker;
    if (auto it = tools.find(cname); it != tools.end())
        taker = it->second.file + " (a tool that is loaded)";
    else if (SkippedTool* other = stub_for(cname))
        taker = other->file + " (also skipped, and loaded first)";
    else if (host->commands().has(cname))
        taker = "the built-in command " + cname;
    if (!taker.empty()) {
        ScriptError e;
        e.file = t.file;
        e.message =
            "tool name '" + cname.substr(std::string("project.").size()) + "' of " + t.file + " (skipped: " +
            (t.evaluated ? "its declaration is wider than {read, state}" : "it asks for more than {read, state}") +
            ", and this project is not trusted) is also the name of " + taker + "; " +
            (tools.count(cname) ? "the tool that runs keeps the name" : "the first keeps the name") +
            ". Rename one of them";
        record_error(std::move(e), t.file);
    } else {
        t.command = cname;
        CommandInfo info;
        info.name = cname;
        info.summary = "SKIPPED (project not trusted): tool " + t.file + " asks for more than {read, state}.";
        info.description = t.reason + " " + trust_how_text();
        info.category = "project";
        host->commands().add(std::move(info), [reason = t.reason](const Json&) -> Json {
            throw CommandError("project_not_trusted", reason, trust_how_text());
        });
    }
    skippedTools.push_back(std::move(t));
}

// ---------------------------------------------------------------------------------------------------------------------
// Tools
// ---------------------------------------------------------------------------------------------------------------------
void Impl::unregister_tools() {
    if (!host) return;
    for (auto& [name, t] : tools) host->commands().remove(name);
    tools.clear();
    for (const SkippedTool& t : skippedTools)
        if (!t.command.empty()) host->commands().remove(t.command);
    skippedTools.clear();
}

void Impl::reload_tools(bool askAgain) {
    if (!host || !ctx) return;
    std::set<std::string> before;
    for (auto& [name, t] : tools) before.insert(name);
    unregister_tools();
    // The answer is asked again for every (re)load: a project can be trusted while the editor runs. Not inside a test run, which
    // loads the tools again for every test file (reset_modules) and asked once when it started: hashing the project each time
    // would be the cost of the run. refresh_modules has just asked and says so (askAgain false): the host is asked once.
    if (!inTestRun && askAgain) trustCache.reset();
    // The host is asked only when something below needs the answer (a tool file to scan or to scope): a project with no tools
    // never asks (the editor's answer also decides what is held back from plugins). What was asked is what refresh_modules compares.
    toolsLoadedTrusted.reset();

    std::vector<std::string> files = fs::list("tools", true, ".js");
    for (const std::string& file : files) {
        if (iequals(std::string_view(file).substr(0, 14), "tools/windows/") ||
            iequals(std::string_view(file).substr(0, 16), "tools/inspector/") ||
            iequals(std::string_view(file).substr(0, 14), "tools/actions/") ||
            iequals(std::string_view(file).substr(0, 14), "tools/editors/") ||
            iequals(std::string_view(file).substr(0, 12), "tools/scene/"))
            continue;  // the editor's windows, controls, actions, file editors and scene drawings, not tools
        // A project nobody trusted runs no tool that asks for more than {read, state}: the file is not evaluated at all (its
        // top level would run with the user's rights), it is read as text and scanned. The same rule as the trust dialog's
        // list (fa/core/js_capability_scan.h). A file that cannot be read goes on: the import reports it. The text that was scanned is
        // the text that is evaluated (pinnedSources, used by the module loader), so a file that changes in between cannot be scanned
        // as one thing and run as another; its hash is the one of that text too.
        std::optional<std::string> scanned;
        if (auto source = fs::read_text(file)) {
            scanned = *source;
            const DeclaredCapabilities declared = scan_declared_capabilities(*source, true);
            if (declared.wide && !project_trusted()) {
                SkippedTool t;
                t.file = file;
                t.capabilities = declared.names;
                std::string name = scan_tool_name(*source);
                if (name.empty()) {  // the name is not readable without running the file: its file name stands for it
                    std::string stem =
                        file.substr(file.find_last_of('/') == std::string::npos ? 0 : file.find_last_of('/') + 1);
                    if (stem.size() > 3 && stem.compare(stem.size() - 3, 3, ".js") == 0) stem.resize(stem.size() - 3);
                    name = sanitize_tool_name(stem);
                }
                const std::string asks = declared.source == "unknown"
                                             ? "capabilities that cannot be read without running it"
                                             : "the capabilities [" + capability_list_text(declared.names) + "]";
                t.reason = "tool " + file + " was skipped: it asks for " + asks +
                           " (more than {read, state}) and this project is not trusted, so none of its code ran.";
                add_skipped_tool(std::move(t), "project." + name);
                continue;
            }
        }
        // Fresh evaluation every time. In a project nobody trusted the tool's top level (and the modules it imports) runs inside
        // a CommandCapabilityScope of {read, state}: what the static scan above did not see cannot use more than that while the
        // file is evaluated, whatever the caller of script.reload or the editor's own set is.
        namespaces.erase(module_name_for(file));
        versions[file] += 1;
        ScriptError detail;
        const bool trusted = project_trusted();
        std::optional<CommandCapabilityScope> narrowTopLevel;
        if (!trusted) narrowTopLevel.emplace(capability_sets::test_script(), untrusted_tool_hint());
        UntrustedCodeScope untrustedTop(untrustedRunning, !trusted);
        if (scanned) pinnedSources[file] = *scanned;
        auto ns = import_module(file, &detail);
        pinnedSources.erase(file);
        narrowTopLevel.reset();
        if (!ns) {
            if (detail.message.empty()) {
                detail.file = file;
                detail.message = ns.error().message;
            }
            record_error(detail, file);
            continue;
        }
        JSValue nsv = *ns;
        JsVal def(ctx, JS_GetPropertyStr(ctx, nsv, "default"));
        JS_FreeValue(ctx, nsv);
        auto bad = [&](const std::string& why) {
            ScriptError e;
            e.file = file;
            e.message =
                "tool " + why + ". A tool module must `export default { name, summary, run(args, ctx) { ... } }`";
            record_error(std::move(e), file);
        };
        if (!JS_IsObject(def.get())) {
            bad("has no default export object");
            continue;
        }
        JsVal nameV(ctx, JS_GetPropertyStr(ctx, def.get(), "name"));
        JsVal runV(ctx, JS_GetPropertyStr(ctx, def.get(), "run"));
        if (!JS_IsString(nameV.get())) {
            bad("is missing a string `name`");
            continue;
        }
        if (!JS_IsFunction(ctx, runV.get())) {
            bad("is missing a `run` function");
            continue;
        }
        std::string name = sanitize_tool_name(js_to_string(ctx, nameV.get()));
        if (name.empty()) {
            bad("has an empty name");
            continue;
        }
        std::string cname = "project." + name;
        // A stub of another file (wide, not trusted) may hold the name: it is evicted below, only once this tool is certain to be
        // registered (a tool dropped by a check that follows leaves the stub where it was).
        if (host->commands().has(cname) && !stub_for(cname)) {
            ScriptError e;
            e.file = file;
            e.message = "tool name '" + name + "' collides with built-in command " + cname + "; rename the tool";
            record_error(std::move(e), file);
            continue;
        }
        if (tools.count(cname)) {
            ScriptError e;
            e.file = file;
            e.message = "tool name '" + name + "' is already used by " + tools[cname].file;
            record_error(std::move(e), file);
            continue;
        }
        auto str_prop = [&](const char* k) {
            JsVal v(ctx, JS_GetPropertyStr(ctx, def.get(), k));
            return JS_IsString(v.get()) ? js_to_string(ctx, v.get()) : std::string();
        };
        CommandInfo info;
        info.name = cname;
        info.summary = str_prop("summary");
        if (info.summary.empty()) info.summary = "Project tool from " + file;
        info.description = str_prop("description");
        info.category = "project";
        JsVal ro(ctx, JS_GetPropertyStr(ctx, def.get(), "readOnly"));
        info.readOnly = JS_IsUndefined(ro.get()) ? false : JS_ToBool(ctx, ro.get()) > 0;
        // Optional `capabilities: ["read", "state"]`: what the tool can do outside the engine's memory (capability.h). Without
        // it the registry derives the set from readOnly. A tool with a typo in a name is not registered (its error teaches).
        JsVal capsV(ctx, JS_GetPropertyStr(ctx, def.get(), "capabilities"));
        if (!JS_IsUndefined(capsV.get())) {
            auto caps = CapabilitySet::parse_declaration(to_json(capsV.get()), "/capabilities");
            if (!caps.ok()) {
                ScriptError e;
                e.file = file;
                e.message = "tool '" + name + "': `capabilities` of the default export: " + caps.error().message + " " +
                            caps.error().hint;
                record_error(std::move(e), file);
                continue;
            }
            info.capabilities = *caps;
            info.capabilitiesDeclared = true;
            info.readOnly = caps->without(Capability::Read).empty();
            // readOnly is derived from the set, so a `readOnly: true` next to more than {read} is overridden: say so once.
            if (JS_ToBool(ctx, ro.get()) > 0 && !info.readOnly)
                FA_WARN("script",
                        "tool '{}' ({}): `readOnly: true` is ignored because `capabilities` is {}; readOnly is derived "
                        "from the "
                        "capabilities (true only for [\"read\"]). Drop `readOnly` or `capabilities`.",
                        name, file, caps->to_string());
        }
        JsVal inputV(ctx, JS_GetPropertyStr(ctx, def.get(), "input"));
        if (JS_IsObject(inputV.get())) {
            Json schema = to_json(inputV.get());
            if (schema.is_object()) {
                if (!schema.contains("type")) schema["type"] = "object";
                if (!schema.contains("properties")) schema["properties"] = Json::object();
                info.inputSchema = std::move(schema);
            }
        }
        ToolEntry entry;
        entry.commandName = cname;
        entry.file = file;
        entry.fn = std::move(def);
        if (scanned)
            entry.hash = sha256_hex(*scanned).substr(0, 16);  // the text that ran
        else if (auto text = fs::read_text(file))
            entry.hash = sha256_hex(*text).substr(0, 16);
        entry.loadedAt = iso_utc_ms(unix_time_ms_now());
        // A stub of another file (wide, not trusted) holds the name: this tool runs, so it wins. The stub gives the name up and its
        // file gets the load error, naming both (the same result whichever file comes first).
        if (SkippedTool* stub = stub_for(cname)) {
            ScriptError e;
            e.file = stub->file;
            e.message = "tool name '" + name + "' of " + stub->file + " (skipped: " +
                        (stub->evaluated ? "its declaration is wider than {read, state}"
                                         : "it asks for more than {read, state}") +
                        ", and this project is not trusted) is also the name of " + file +
                        ", a tool that is loaded; the tool that runs keeps the name. Rename one of them";
            record_error(std::move(e), stub->file);
            host->commands().remove(cname);
            stub->command.clear();
        }
        tools[cname] = std::move(entry);
        host->commands().add(std::move(info), [this, cname](const Json& args) -> Json {
            auto it = tools.find(cname);
            if (it == tools.end() || !ctx)
                throw CommandError("unavailable", "tool '" + cname + "' is no longer loaded",
                                   "Call project tools after the script system is initialized.");
            // A tool's fa.call runs with the set of whoever called the tool: it is already the thread's, and no scope here widens or
            // narrows it (a game script that called the tool is bounded by the scope that call was made in). The mode covers the
            // jobs this call pumps itself while the tool is running (an async tool continues there). run_jobs runs EVERY pending
            // job in that mode, so a game promise continuation or event listener that is pending then also runs with the caller's
            // set (docs/scripting/SCRIPTING_RENDER_SERVICES.md, "What fa.call can do from a game"); a job pumped after the call returns runs in the mode of whoever
            // pumps it. Game code the tool triggers directly (game.step, a behaviour callback) is back to Game.
            //
            // A project nobody trusted: the tool's own code, and every module it imports, runs inside a scope of {read, state}
            // (it only narrows: the caller's set intersected with it). Whatever the tool declared and the scan saw, it cannot
            // write a file, run a program or use the network through fa.call; the first "project_not_trusted" refusal says so.
            std::optional<CommandCapabilityScope> untrustedScope;
            const bool untrusted = !project_trusted();
            if (untrusted) untrustedScope.emplace(capability_sets::test_script(), untrusted_tool_hint());
            UntrustedCodeScope untrustedCode(untrustedRunning, untrusted);
            CapModeScope callerSet(*this, CapMode::Caller);
            const std::string toolFile = it->second.file;
            // Which version of the tool file ran, so a stale tool is visible: added to an object result.
            const Json version =
                Json::object({{"file", toolFile}, {"hash", it->second.hash}, {"loadedAt", it->second.loadedAt}});
            auto stamp = [&version](Json j) {
                if (j.is_null()) j = Json::object();
                if (j.is_object() && !j.contains("toolVersion")) j["toolVersion"] = version;
                return j;
            };
            // Converts a thrown JS value into a CommandError. ToolError(message, hint, data) is an expected failure
            // (not a script bug): its hint and data reach the caller. Any other error is "failed".
            auto throw_js = [&](JSValueConst exc) {
                std::string kind;
                if (JS_IsObject(exc)) {
                    JsVal nm(ctx, JS_GetPropertyStr(ctx, exc, "name"));
                    if (JS_IsString(nm.get())) kind = js_to_string(ctx, nm.get());
                }
                if (kind == "ToolError") {
                    auto str = [&](const char* k) {
                        JsVal v(ctx, JS_GetPropertyStr(ctx, exc, k));
                        return JS_IsString(v.get()) ? js_to_string(ctx, v.get()) : std::string();
                    };
                    std::string msg = str("message"), hint = str("hint"), code = str("code");
                    JsVal dv(ctx, JS_GetPropertyStr(ctx, exc, "data"));
                    Json data = JS_IsUndefined(dv.get()) ? Json(nullptr) : to_json(dv.get());
                    throw CommandError(code.empty() ? "tool_error" : code, msg, hint, std::move(data));
                }
                ScriptError e = error_from_exception(exc, "", toolFile);
                record_error(e, cname);
                std::string loc = e.file + (e.line > 0 ? ":" + std::to_string(e.line) : "");
                throw CommandError(
                    "failed", e.message + (loc.empty() ? "" : " (at " + loc + ")"),
                    "Fix the error in " + toolFile +
                        " (see script errors), or throw new ToolError(message, hint) for expected failures.");
            };
            JSValueConst defv = it->second.fn.get();
            JsVal run(ctx, JS_GetPropertyStr(ctx, defv, "run"));
            JsVal a(ctx, from_json(args.is_null() ? Json::object() : args));
            bool failed = false;
            JSValue r =
                call(cname, "", run.get(), defv, {a.get(), factoria.get()}, &failed, 10.0, true, CapMode::Caller);
            if (JS_IsException(r)) {
                JSValue exc = JS_GetException(ctx);
                JsVal guard(ctx, exc);
                throw_js(exc);
            }
            if (failed) {
                if (debug_session_ended())
                    throw CommandError("failed", "tool " + cname + " was stopped because the debug session ended", "");
                throw CommandError("failed", "script took too long (" + limit_text(10.0) + ") in tool " + cname,
                                   "Avoid infinite loops in tools.");
            }
            JsVal result(ctx, r);
            if (JS_PromiseState(ctx, result.get()) != JS_PROMISE_NOT_A_PROMISE) {
                run_jobs();
                auto st = JS_PromiseState(ctx, result.get());
                if (st == JS_PROMISE_REJECTED) {
                    JsVal reason(ctx, JS_PromiseResult(ctx, result.get()));
                    throw_js(reason.get());
                }
                if (st == JS_PROMISE_PENDING)
                    throw CommandError("failed", "tool returned a promise that never resolved",
                                       "Tools must finish synchronously or await only already-resolved promises.");
                JsVal value(ctx, JS_PromiseResult(ctx, result.get()));
                run_jobs();
                return stamp(to_json(value.get()));
            }
            run_jobs();
            return stamp(to_json(result.get()));
        });
        // What was evaluated decides, not the static scan (a first filter that can be fooled: a decoy declaration, a re-export, a
        // computed key, a regex literal that hides the text): a tool of an untrusted project whose registered capabilities (the
        // registry fills in a tool that declares none from readOnly) are wider than {read, state} is not kept. Its top level ran
        // with {read, state} at most (above), and it is unregistered here.
        if (!trusted) {
            const CommandInfo* registered = host->commands().info(cname);
            if (registered && !capability_sets::test_script().has_all(registered->capabilities)) {
                SkippedTool t;
                t.file = file;
                t.evaluated = true;
                t.capabilities = registered->capabilities.names();
                t.reason = "tool " + file + " was skipped: its declaration, as evaluated, asks for the capabilities [" +
                           capability_list_text(t.capabilities) +
                           "] (more than {read, state}) and this project is not trusted. Its top-level code ran with "
                           "{read, state} at most and the tool is not registered.";
                host->commands().remove(cname);
                tools.erase(cname);
                add_skipped_tool(std::move(t), cname);
            }
        }
    }
    toolsLoadedTrusted = trustCache;  // empty when nothing asked: refresh_modules then has nothing to compare
    ++toolsRevision;
    std::set<std::string> after;
    for (auto& [name, t] : tools) after.insert(name);
    if (toolsChanged && before != after)
        toolsChanged();
    else if (toolsChanged && !suppressToolNotify)
        toolsChanged();
}

// ---------------------------------------------------------------------------------------------------------------------
// eval
// ---------------------------------------------------------------------------------------------------------------------
Result<Json> Impl::eval(std::string_view code) {
    static const char kWrapper[] = "(function(__fa_code){ with (globalThis.factoria) { return eval(__fa_code); } })";
    JsVal fn(ctx, JS_Eval(ctx, kWrapper, sizeof(kWrapper) - 1, "<eval>", JS_EVAL_TYPE_GLOBAL));
    JsVal codeV(ctx, JS_NewStringLen(ctx, code.data(), code.size()));
    CapModeScope callerSet(*this,
                           CapMode::Caller);  // the code typed into script.eval acts for whoever called it, like a tool
    // In a project nobody trusted, what script.eval runs (the code, and the pending jobs it pumps: a project promise continuation
    // or listener) gets {read, state} at most through fa.call, like a tool of that project.
    std::optional<CommandCapabilityScope> untrustedScope;
    const bool untrusted = !project_trusted();
    if (untrusted) untrustedScope.emplace(capability_sets::test_script(), untrusted_tool_hint());
    auto debugEntry = debug_entry(*this);
    const size_t depth = push_guard("eval", 5.0);
    timedOut = false;
    JSValue arg = codeV.get();
    JSValue r = JS_Call(ctx, fn.get(), JS_UNDEFINED, 1, &arg);
    pop_guard(depth);
    auto fail = [&](JSValue exc) -> Result<Json> {
        ScriptError e = error_from_exception(exc, "", "<eval>");
        JS_FreeValue(ctx, exc);
        if (timedOut) {
            timedOut = false;
            if (!debug_session_ended()) record_cut("eval", "", limit_text(5.0));
            e.message = debug_session_ended() ? "eval was stopped because the debug session ended"
                                              : "script took too long (" + limit_text(5.0) + ") in eval";
        }
        std::string msg = e.message;
        if (e.line > 0 && e.file != "<eval>" && !e.file.empty())
            msg += " (at " + e.file + ":" + std::to_string(e.line) + ")";
        std::string hint =
            "Names from \"factoria\" (world, input, vec2, ...) are in scope. Use `world.find(\"id\")` to get entities.";
        return Error{msg, hint};
    };
    if (JS_IsException(r)) return fail(JS_GetException(ctx));
    JsVal value(ctx, r);
    if (JS_PromiseState(ctx, value.get()) != JS_PROMISE_NOT_A_PROMISE) {
        run_jobs();
        auto st = JS_PromiseState(ctx, value.get());
        if (st == JS_PROMISE_REJECTED) return fail(JS_PromiseResult(ctx, value.get()));
        if (st == JS_PROMISE_PENDING) return Json("<pending promise>");
        value = JsVal(ctx, JS_PromiseResult(ctx, value.get()));
    }
    run_jobs();
    JsVal ser(ctx, JS_UNDEFINED);
    {
        JsVal sfn(ctx, JS_GetPropertyStr(ctx, hooks.get(), "serialize"));
        JSValue v = value.get();
        JSValue sr = JS_Call(ctx, sfn.get(), JS_UNDEFINED, 1, &v);
        if (JS_IsException(sr)) return fail(JS_GetException(ctx));
        ser = JsVal(ctx, sr);
    }
    if (!JS_IsString(ser.get())) return Json(nullptr);
    std::string text = js_to_string(ctx, ser.get());
    Json j = parse_json_lenient(text);
    if (j.is_discarded()) return Json(text);
    return j;
}

// ---------------------------------------------------------------------------------------------------------------------
// check_syntax
// ---------------------------------------------------------------------------------------------------------------------
Result<void> Impl::check_syntax(std::string_view modulePath, std::string* brokenImport) {
    auto norm = fs::normalize_checked(modulePath);
    if (!norm) return Error{norm.error().message, norm.error().hint};
    std::string path = *norm;
    auto text = fs::read_text(path);
    if (!text) {
        std::vector<std::string> candidates = fs::list("", true, ".js");
        return Error{"cannot read '" + path + "': " + text.error().message,
                     candidates.empty() ? text.error().hint : did_you_mean(path, candidates)};
    }
    if (is_script_bytecode(
            *text)) {  // compiled by a --release export: it compiled then, what can be wrong is the version
        if (auto payload = script_bytecode_payload(*text, path); !payload.ok()) return payload.error();
        return {};
    }
    std::string unique = "<syntax>/" + path;
    brokenData.reset();
    JSValue r =
        JS_Eval(ctx, text->c_str(), text->size(), unique.c_str(), JS_EVAL_TYPE_MODULE | JS_EVAL_FLAG_COMPILE_ONLY);
    if (JS_IsException(r)) {
        JSValue exc = JS_GetException(ctx);
        if (brokenData) {  // an imported .json that does not parse: report that file, not the importer
            JS_FreeValue(ctx, exc);
            if (brokenImport) *brokenImport = brokenData->file;
            return brokenData->error;
        }
        std::string name, msg;
        {
            JSValue n = JS_GetPropertyStr(ctx, exc, "name");
            JSValue m = JS_GetPropertyStr(ctx, exc, "message");
            name = js_to_string(ctx, n);
            msg = js_to_string(ctx, m);
            JS_FreeValue(ctx, n);
            JS_FreeValue(ctx, m);
        }
        ScriptError e = error_from_exception(exc, "", path);
        JS_FreeValue(ctx, exc);
        std::string loc = path;
        // The stack of a syntax error ends with "at <syntax>/path:line:col".
        int line = e.line, col = e.column;
        if (line <= 0) {
            size_t p = e.stack.find(unique + ":");
            if (p != std::string::npos) {
                std::sscanf(e.stack.c_str() + p + unique.size() + 1, "%d:%d", &line, &col);
            }
        }
        if (line > 0) loc += ":" + std::to_string(line) + (col > 0 ? ":" + std::to_string(col) : "");
        std::string full = loc + ": " + (name.empty() ? "SyntaxError" : name) + ": " + msg;
        full = replace_all(full, unique, path);
        return Error{
            full, "Fix the syntax error at that position; modules use ES2023 syntax (import/export, classes, async)."};
    }
    JS_FreeValue(ctx, r);
    return {};
}

// ---------------------------------------------------------------------------------------------------------------------
// hot reload
// ---------------------------------------------------------------------------------------------------------------------
void Impl::reload_module(std::string_view modulePath) {
    auto norm = fs::normalize_checked(modulePath);
    if (!norm) return;
    std::string path = *norm;
    loggedKeys.clear();
    std::vector<std::string> affected = bump_module_versions(path);
    // What the old code of these files reported no longer holds, and must not fill the list for good.
    std::erase_if(errors, [&](const ScriptError& e) {
        return std::find(affected.begin(), affected.end(), e.file) != affected.end();
    });
    bool toolsAffected = false;
    for (const auto& p : affected)
        if (p.rfind("tools/", 0) == 0) toolsAffected = true;
    // Recreate behaviours whose class came from an affected module (entity state is kept, props re-applied,
    // onStart runs again). Failed loads are retried.
    for (auto& b : behaviours) {
        if (b->dead) continue;
        bool hit =
            b->loadFailed || b->faulted || std::find(affected.begin(), affected.end(), b->path) != affected.end();
        if (hit) destroy_behaviour(*b, false);
    }
    compact();
    sync();
    run_jobs();
    if (toolsAffected) reload_tools();
    FA_INFO("script", "reloaded {} ({} module(s) affected)", path, affected.size());
}

// ---------------------------------------------------------------------------------------------------------------------
// tests
// ---------------------------------------------------------------------------------------------------------------------
void Impl::reset_modules() {
    // Every project module gets a fresh instance (module-level state does not leak between test files).
    std::vector<std::string> files(everLoaded.begin(), everLoaded.end());
    for (const std::string& p : files) {
        namespaces.erase(module_name_for(p));
        versions[p] += 1;
    }
    // Tools import modules too: re-evaluate them so they share the fresh instances. No MCP notification.
    auto cb = std::move(toolsChanged);
    toolsChanged = nullptr;
    reload_tools();
    toolsChanged = std::move(cb);
}

void Impl::after_test_load() {
    host->world().rng().reseed(seed);
    host->input().clear_action_overrides();
    drop_all_behaviours();
    call_method("scene reset", "", hooks.get(), "resetScene", {});
    run_jobs();
    construct_all();
    run_jobs();
}

namespace {
constexpr double kQuitFlushSeconds = 3.0;
}

int Impl::service_call(const char* method, std::initializer_list<JSValue> args) {
    if (!initialized) return 0;
    JSValue r = call_method("services", "", hooks.get(), method, args);
    int32_t v = 0;
    if (JS_IsNumber(r)) JS_ToInt32(ctx, &v, r);
    JS_FreeValue(ctx, r);
    return v;
}

bool Impl::begin_quit_flush() {
    service_call("serviceQuit", {});
    run_jobs();  // an answer the fake gave at once settles here
    return service_call("servicePending", {}) > 0;
}

void Impl::update_quit_wait(double dt) {
    quitWaited += dt;
    if (service_call("servicePending", {}) > 0 && quitWaited < kQuitFlushSeconds) return;
    quitDeferred = false;
    do_request_quit();
}

void Impl::do_request_quit() {
    if (inTestRun)
        testQuitRequested = true;  // a test observes the request (game.quitRequested); the run goes on
    else
        host->request_quit();
}

void Impl::request_quit() {
    if (quitDeferred) return;  // already waiting for the analytics request
    if (begin_quit_flush()) {
        quitDeferred = true;
        quitWaited = 0.0;
        return;
    }
    do_request_quit();
}

// The interface scale and the text size of a test file, set without the `ui.scale` / `ui.textScale` events a change sends: they
// describe the reset, not something the test did, and would reach the first listener of the next test.
void Impl::set_scales_quietly(float uiScale, float textScale) {
    host->set_ui_scale(uiScale);
    host->set_text_scale(textScale);
    auto& events = host->world().events().game;
    std::erase_if(events, [](const GameEvent& e) { return e.name == "ui.scale" || e.name == "ui.textScale"; });
}

void Impl::drop_runtime_textures() {
    if (Renderer* r = host->renderer())
        for (const auto& [id, img] : runtimeTextures) r->destroy_runtime_texture(id);
    runtimeTextures.clear();
}

void Impl::reset_for_test_file() {
    drop_runtime_textures();
    Json proj = host->project_settings();
    std::string scene = "scenes/main.scene.json";
    if (proj.is_object() && proj.contains("mainScene") && proj["mainScene"].is_string())
        scene = proj["mainScene"].get<std::string>();
    drop_all_behaviours();
    reset_modules();
    storage = Json::object();
    storageLoaded = true;
    storageCorrupt = false;
    storageTextHook.reset();
    testQuitRequested = false;
    quitDeferred = false;
    quitByGame = false;
    appEnded = false;
    testSystemLanguages.clear();
    host->background_loads_reset();  // no background load and no warm file of the earlier test file
    inbox.clear();  // no record of the outside (and no connection set aside) from the earlier test file
    futureSockets.clear();
    orphansLogged.clear();
    generateJobs = 0;          // resetSession (below) rejects the handles of tilemap.generate and cancels their jobs
    owner->reset_app_state();  // focused, not suspended, the date the host started with (before the scene loads)
    if (PlatformServices* platform = host->platform_services())
        platform->reset_session();  // a fresh fake store per test file
    // Every test file starts in the default language, like a headless run (before the scene loads, so it is translated).
    if (const I18n* loc = host->i18n(); loc && loc->enabled() && loc->language() != loc->default_language())
        host->set_language(loc->default_language());
    call_method("reset session", "", hooks.get(), "resetSession", {});
    if (fs::exists(scene)) {
        std::string err = host->load_scene_now(scene);
        if (!err.empty()) log(LogLevel::Warn, "script", "test reset: could not load start scene " + scene + ": " + err);
    } else {
        host->world().clear();
    }
    host->input().release_all();
    set_scales_quietly(host->default_ui_scale(), 1.0f);
    host->world().set_ui_mirror_rtl(host->default_ui_mirror_rtl());
    {  // the tooltip delay and look of factoria.json, whatever an earlier test file set (ui.tooltipDelay)
        Result<UiTooltipSettings> tip =
            parse_tooltip_settings(proj.is_object() && proj.contains("ui") ? proj["ui"] : Json(), "factoria.json#/ui");
        host->world().set_ui_tooltip_settings(tip.ok() ? tip.value() : UiTooltipSettings{});
    }
    timeScale = 1.0;
    call_method("reset session", "", hooks.get(), "resetSession", {});
    after_test_load();
}

TestReport Impl::run_tests(const std::vector<std::string>& files, std::string_view nameFilter) {
    TestReport rep;
    inTestRun = true;
    trustCache.reset();  // asked again for every run, and only when a test asks for more than {read, state}
    // console.log/warn/error (category "script", info and above) is captured into the report, per test. The global
    // level is lowered to info while tests run so --log-level warn does not hide console.log; stderr keeps showing
    // only what the caller's level allowed, minus script lines (they are in the report instead).
    const LogLevel savedLevel = log_level();
    // The sink runs on the thread that logs (a job worker too) and may still run once after remove_log_sink (the log
    // calls a copy of the sink list outside its lock): it owns its buffer and locks it.
    struct Captured {
        std::mutex mu;
        std::vector<LogEntry> lines;
    };
    auto captured = std::make_shared<Captured>();
    int sinkId = add_log_sink([captured](const LogEntry& e) {
        if (e.category != "script" || e.level < LogLevel::Info) return;
        std::lock_guard<std::mutex> lk(captured->mu);
        captured->lines.push_back(e);
    });
    // Every ERROR of the run, of any category, in an ERROR-only list: the log ring holds 4096 records of every level, and a chatty
    // test could push an earlier test's error out of it before the runner read it (logErrors reads this list during the run).
    auto errorList = std::make_shared<TestErrors>();
    int errorSinkId = add_log_sink([errorList](const LogEntry& e) {
        if (e.level < LogLevel::Error) return;
        std::lock_guard<std::mutex> lk(errorList->mu);
        if (errorList->list.size() < kMaxTestErrors)
            errorList->list.push_back(e);
        else {
            ++errorList->dropped;
            errorList->lastDroppedSeq = e.seq;
        }
    });
    testErrors = errorList;
    // The errors the game already knew (loggedKeys) come back after the run: an editor that runs tests on a live Play must not
    // make its known errors log again.
    std::set<std::string> savedLoggedKeys = loggedKeys;
    if (savedLevel > LogLevel::Info) set_log_level(LogLevel::Info);
    set_log_stderr_filter([savedLevel](const LogEntry& e) { return e.category != "script" && e.level >= savedLevel; });
    struct Restore {
        int sink, errorSink;
        LogLevel level;
        ~Restore() {
            remove_log_sink(sink);
            remove_log_sink(errorSink);
            set_log_level(level);
            set_log_stderr_filter({});
        }
    } restore{sinkId, errorSinkId, savedLevel};
    std::vector<std::pair<std::uint64_t, std::uint64_t>> ranges;  // per rep.cases entry; {0,0} = none
    // Tests never touch the real save file: in-memory storage, fresh for every test file.
    const StorageMode savedMode = storageMode;
    storageMode = StorageMode::Memory;
    const float savedTextScale = host->text_scale(), savedUiScale = host->ui_scale();
    for (const std::string& f : files) {
        auto norm = fs::normalize_checked(f);
        std::string path = norm ? *norm : f;
        reset_for_test_file();
        // The test file's own code (its top level, the test bodies, hooks) acts with test_script() plus what each test asks for
        // (`capabilities`, set per test by testRun); the game's scripts it steps keep the game's set (call() puts them back to Game).
        testCaps = capability_sets::test_script();
        CapModeScope testMode(*this, CapMode::Test);
        bump_module_versions(path);
        {
            JSValue pv = JS_NewString(ctx, path.c_str());
            JSValue r = call_method("test setup", "", hooks.get(), "testBegin", {pv});
            JS_FreeValue(ctx, r);
            JS_FreeValue(ctx, pv);
        }
        ScriptError detail;
        auto ns = import_module(path, &detail, CapMode::Test);  // the test file's own top level is test code
        if (!ns) {
            if (detail.message.empty()) {
                detail.file = path;
                detail.message = ns.error().message;
            }
            if (detail.file.empty()) detail.file = path;
            rep.loadErrors.push_back(detail);
            record_error(detail, path);
            continue;
        }
        JS_FreeValue(ctx, *ns);
        JsVal filterV(ctx, JS_NewStringLen(ctx, nameFilter.data(), nameFilter.size()));
        JsVal fn(ctx, JS_GetPropertyStr(ctx, hooks.get(), "testRun"));
        JSValue farg = filterV.get();
        // No guard for the whole file: testRun gives each test its own (60 s), so a long file of quick tests (a Debug
        // build on a busy machine) is not cut short. A test over its limit ends the call and skips the rest of the file.
        timedOut = false;
        const size_t depth = guards.size();
        JSValue r = JS_Call(ctx, fn.get(), hooks.get(), 1, &farg);
        pop_guard(depth);  // the frame of the test the watchdog stopped (its N.guardEnd() never ran)
        if (JS_IsException(r)) {
            JSValue exc = JS_GetException(ctx);
            ScriptError e = error_from_exception(exc, "", path);
            JS_FreeValue(ctx, exc);
            if (timedOut) {
                timedOut = false;
                if (!debug_session_ended())
                    record_cut(timedOutLabel.empty() ? "a test" : timedOutLabel, path, limit_text(timedOutSeconds));
                e.message =
                    debug_session_ended()
                        ? "the tests were stopped because the debug session ended; the rest of " + path + " was skipped"
                        : "a test used more than 60 s of CPU time (or " +
                              std::to_string(static_cast<int>(60 * kWallCapFactor)) +
                              " s on the clock while blocked) and was stopped; the rest of " + path +
                              " was skipped. Split the test in two, or make the work it does cheaper";
            }
            JsVal curV(ctx, JS_UNDEFINED);
            {
                JsVal cf(ctx, JS_GetPropertyStr(ctx, hooks.get(), "testCurrent"));
                JSValue cr = JS_Call(ctx, cf.get(), hooks.get(), 0, nullptr);
                if (!JS_IsException(cr))
                    curV = JsVal(ctx, cr);
                else
                    JS_FreeValue(ctx, JS_GetException(ctx));
            }
            TestCaseResult c;
            c.file = path;
            c.name = JS_IsString(curV.get()) ? js_to_string(ctx, curV.get()) : "<runner>";
            c.passed = false;
            c.message = e.message;
            rep.cases.push_back(c);
            ranges.push_back({0, 0});
            ++rep.failed;
            continue;
        }
        JsVal results(ctx, r);
        run_jobs();
        int64_t n = 0;
        JS_GetLength(ctx, results.get(), &n);
        for (int64_t i = 0; i < n; ++i) {
            JsVal item(ctx, JS_GetPropertyUint32(ctx, results.get(), static_cast<uint32_t>(i)));
            Json j = to_json(item.get());
            TestCaseResult c;
            c.file = path;
            c.name = j.value("name", "");
            c.passed = j.value("passed", false);
            c.message = j.value("message", "");
            c.milliseconds = j.value("ms", 0.0);
            c.loggedError = j.value("loggedError", false);
            if (j.value("skipped", false)) continue;
            if (j.value("trustSkipped",
                        false)) {  // asked for more than {read, state} in a project nobody trusted: did not run
                c.skipped = true;
                ++rep.skipped;
                rep.cases.push_back(std::move(c));
                ranges.push_back({0, 0});
                continue;
            }
            if (j.contains("granted") && j["granted"].is_array())
                for (const Json& g : j["granted"])
                    if (g.is_string()) c.grantedCapabilities.push_back(g.get<std::string>());
            c.passed ? ++rep.passed : ++rep.failed;
            rep.cases.push_back(std::move(c));
            ranges.push_back(
                {static_cast<std::uint64_t>(j.value("seq0", 0.0)), static_cast<std::uint64_t>(j.value("seq1", 0.0))});
        }
    }
    std::vector<LogEntry> capturedLines;
    {
        std::lock_guard<std::mutex> lk(captured->mu);
        capturedLines.swap(captured->lines);
    }
    for (const LogEntry& e : capturedLines) {
        TestLogLine line{e.level, e.message};
        bool placed = false;
        for (std::size_t i = 0; i < rep.cases.size() && !placed; ++i)
            if (ranges[i].second > ranges[i].first && e.seq > ranges[i].first && e.seq <= ranges[i].second) {
                rep.cases[i].logs.push_back(line);
                placed = true;
            }
        if (!placed) rep.otherLogs.push_back(line);
    }
    reset_for_test_file();
    testCaps = capability_sets::test_script();
    set_scales_quietly(savedUiScale, savedTextScale);
    inTestRun = false;
    trustCache.reset();  // the next load or tool call that needs the answer asks the host again
    testErrors.reset();
    loggedKeys = std::move(savedLoggedKeys);
    storageMode = savedMode;
    storage = Json::object();
    storageLoaded = false;
    storageCorrupt = false;
    storageTextHook.reset();
    return rep;
}

}  // namespace fa
