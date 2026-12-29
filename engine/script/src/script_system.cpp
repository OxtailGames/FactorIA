// ScriptSystem: public API + runtime/module/error plumbing. Behaviours live in script_behaviours.cpp, natives in
// script_natives.cpp, tools/tests/eval in script_tools.cpp, API description in script_api.cpp.
#include <algorithm>
#include <atomic>
#include <cctype>
#include <cstdlib>
#include <cstring>
#include <format>
#include <map>
#include <sstream>
#if defined(_WIN32)
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#else
#include <time.h>
#endif

#include "fa_script_js.h"
#include "fa/audio/audio.h"
#include "fa/core/deprecation.h"
#include "fa/core/fs.h"
#include "fa/core/js_capability_scan.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/platform/accessibility.h"
#include "fa/platform/input.h"
#include "fa/scene/components.h"
#include "fa/scene/real_world.h"
#include "fa/script/bytecode.h"
#include "fa/script/module_path.h"
#include "fa/script/script_budget.h"
#include "fa/ui/ui.h"
#include "debugger_internal.h"
#include "script_internal.h"
#include "script_stack.h"

#ifdef __APPLE__
#include <TargetConditionals.h>
#endif

namespace fa {

// The heap goes in the arena without being asked for where reserving address space is free.
#if defined(__EMSCRIPTEN__) || defined(__ANDROID__) || (defined(__APPLE__) && TARGET_OS_IPHONE) ||                     \
    defined(__SANITIZE_ADDRESS__)
constexpr bool kArenaByDefault = false;  // ASan: the ordinary allocator keeps its checks
#elif defined(__has_feature)
constexpr bool kArenaByDefault = !__has_feature(address_sanitizer);
#else
constexpr bool kArenaByDefault = true;
#endif

std::string_view embedded_script(std::string_view name) {
    for (const auto& f : script_js::files())
        if (f.path == name) return f.data;
    return {};
}

std::string source_caret(const std::string& file, int line, int column) {
    if (file.empty() || line <= 0 || file[0] == '<') return {};
    auto text = fs::read_text(file);
    if (!text) return {};
    std::istringstream in(*text);
    std::string src;
    for (int i = 0; i < line; ++i)
        if (!std::getline(in, src)) return {};
    if (!src.empty() && src.back() == '\r') src.pop_back();
    std::string pad;
    for (int i = 0; i + 1 < column && i < static_cast<int>(src.size()); ++i) pad += src[i] == '\t' ? '\t' : ' ';
    return "\n  " + src + "\n  " + pad + "^";
}

std::string ScriptError::to_string() const {
    std::string s = file.empty() ? "<script>" : file;
    if (line > 0) s += ":" + std::to_string(line) + (column > 0 ? ":" + std::to_string(column) : "");
    s += ": " + message;
    if (!entityId.empty()) s += " (entity '" + entityId + "')";
    return s;
}

static Json logs_json(const std::vector<TestLogLine>& logs) {
    Json a = Json::array();
    for (const auto& l : logs) a.push_back(Json::object({{"level", log_level_name(l.level)}, {"message", l.message}}));
    return a;
}

static std::string join_names(const std::vector<std::string>& names) {
    std::string out;
    for (const std::string& n : names) out += (out.empty() ? "" : ", ") + n;
    return out;
}

std::string TestReport::warning() const {
    if (passed > 0 || failed > 0 || !loadErrors.empty() || skipped == 0) return {};
    return "WARNING: no test ran: all " + std::to_string(skipped) +
           " were skipped because they ask for more than {read, state} and the project is not trusted, so nothing was "
           "checked. " +
           trust_how_text();
}

Json TestReport::to_json() const {
    Json j = Json::object();
    j["ok"] = ok();
    j["passed"] = passed;
    j["failed"] = failed;
    if (skipped > 0)
        j["skipped"] = skipped;  // tests that asked for more than {read, state} in a project nobody trusted
    Json arr = Json::array();
    for (const auto& c : cases) {
        Json o = Json::object();
        o["file"] = c.file;
        o["name"] = c.name;
        o["passed"] = c.passed;
        if (c.skipped) o["skipped"] = true;
        if (!c.grantedCapabilities.empty()) o["grantedCapabilities"] = c.grantedCapabilities;
        if (!c.message.empty()) o["message"] = c.message;
        if (c.loggedError) o["loggedError"] = true;
        o["ms"] = std::round(c.milliseconds * 100.0) / 100.0;
        if (!c.logs.empty()) o["logs"] = logs_json(c.logs);
        arr.push_back(std::move(o));
    }
    j["cases"] = std::move(arr);
    if (const std::string w = warning(); !w.empty()) j["warning"] = w;
    if (!otherLogs.empty()) j["logs"] = logs_json(otherLogs);
    Json errs = Json::array();
    for (const auto& e : loadErrors) {
        errs.push_back(Json::object(
            {{"file", e.file}, {"line", e.line}, {"column", e.column}, {"message", e.message}, {"stack", e.stack}}));
    }
    j["loadErrors"] = std::move(errs);
    j["summary"] = summary();
    return j;
}

std::string TestReport::summary() const {
    std::string s;
    for (const auto& c : cases) {
        s += c.skipped ? "  SKIP " : c.passed ? "  PASS " : "  FAIL ";
        s += c.file + " > " + c.name;
        if (!c.grantedCapabilities.empty()) s += " [granted: " + join_names(c.grantedCapabilities) + "]";
        if (!c.passed && !c.message.empty()) s += "\n       " + replace_all(c.message, "\n", "\n       ");
        s += "\n";
    }
    for (const auto& e : loadErrors) s += "  ERROR " + e.to_string() + "\n";
    s += std::format("{} passed, {} failed", passed, failed);
    if (skipped > 0) s += std::format(", {} skipped (the project is not trusted)", skipped);
    if (const auto n = std::count_if(cases.begin(), cases.end(),
                                     [](const TestCaseResult& c) { return !c.passed && c.loggedError; });
        n > 0)
        s += std::format(" ({} because the game logged an error or an expected error never came)", n);
    if (!loadErrors.empty()) s += std::format(", {} file(s) failed to load", loadErrors.size());
    return s;
}

// ---------------------------------------------------------------------------------------------------------------------
// Runtime callbacks
// ---------------------------------------------------------------------------------------------------------------------
namespace {

ScriptSystem::Impl* impl_of(JSContext* ctx) { return static_cast<ScriptSystem::Impl*>(JS_GetContextOpaque(ctx)); }

char* dup_js_string(JSContext* ctx, const std::string& s) {
    char* p = static_cast<char*>(js_malloc(ctx, s.size() + 1));
    if (!p) return nullptr;
    std::memcpy(p, s.c_str(), s.size() + 1);
    return p;
}

char* normalize_cb(JSContext* ctx, const char* base, const char* name, void* opaque) {
    auto* I = static_cast<ScriptSystem::Impl*>(opaque);
    std::string err;
    std::string r = I->normalize_module(base ? base : "", name, &err);
    if (r.empty()) {
        JS_ThrowPlainError(ctx, "%s", err.c_str());
        return nullptr;
    }
    return dup_js_string(ctx, r);
}

JSModuleDef* loader_cb(JSContext* ctx, const char* name, void* opaque) {
    auto* I = static_cast<ScriptSystem::Impl*>(opaque);
    (void)ctx;
    return I->load_module(name);
}

int interrupt_cb(JSRuntime*, void* opaque) {
    return static_cast<ScriptSystem::Impl*>(opaque)->check_interrupt() ? 1 : 0;
}

// Like Node: a rejection counts as unhandled only if still unhandled once the job queue has drained (run_jobs), so
// `p.then(() => store.call()).catch(...)` is fine: the store promise gets its handler one microtask later.
void rejection_cb(JSContext* ctx, JSValueConst promise, JSValueConst reason, bool is_handled, void* opaque) {
    auto* I = static_cast<ScriptSystem::Impl*>(opaque);
    auto& list = I->pendingRejections;
    if (!is_handled) {
        list.push_back({JS_DupValue(ctx, promise), JS_DupValue(ctx, reason)});
        return;
    }
    for (size_t i = 0; i < list.size(); ++i)
        if (JS_VALUE_GET_PTR(list[i].promise) == JS_VALUE_GET_PTR(promise)) {
            JS_FreeValue(ctx, list[i].promise);
            JS_FreeValue(ctx, list[i].reason);
            list.erase(list.begin() + static_cast<std::ptrdiff_t>(i));
            return;
        }
}

}  // namespace

// ---------------------------------------------------------------------------------------------------------------------
// Guard / interrupt
// ---------------------------------------------------------------------------------------------------------------------
size_t ScriptSystem::Impl::push_guard(const std::string& label, double seconds) {
    const size_t depth = guards.size();
    const double cpu = thread_cpu_seconds();
    guards.push_back({label, seconds, cpu, cpu + seconds,
                      std::chrono::steady_clock::now() +
                          std::chrono::microseconds(static_cast<long long>(seconds * wallCapFactor * 1e6)),
                      0.0});
    return depth;
}

void ScriptSystem::Impl::credit_engine_work(double cpuSeconds, double wallSeconds) {
    for (GuardFrame& g : guards) {
        g.cpuDeadline += std::max(0.0, cpuSeconds);
        const double wall = std::max(0.0, std::min(wallSeconds, maxWallCredit - g.wallCredit));
        g.wallCredit += wall;
        g.wallDeadline += std::chrono::microseconds(static_cast<long long>(wall * 1e6));
    }
}

void ScriptSystem::Impl::pop_guard(size_t depth) {
    if (guards.size() > depth) guards.erase(guards.begin() + static_cast<std::ptrdiff_t>(depth), guards.end());
}

double ScriptSystem::Impl::thread_cpu_seconds() {
#if defined(_WIN32)
    FILETIME creation, exit, kernel, user;
    if (!GetThreadTimes(GetCurrentThread(), &creation, &exit, &kernel, &user)) return 0;
    auto to_s = [](const FILETIME& f) {
        return static_cast<double>((static_cast<uint64_t>(f.dwHighDateTime) << 32) | f.dwLowDateTime) * 1e-7;
    };
    return to_s(kernel) + to_s(user);
#else
    timespec ts{};
    if (clock_gettime(CLOCK_THREAD_CPUTIME_ID, &ts) != 0) return 0;
    return static_cast<double>(ts.tv_sec) + static_cast<double>(ts.tv_nsec) * 1e-9;
#endif
}

// The clock of the frame budget: the CPU time of this thread (what the watchdog counts, so a loaded machine or a callback waiting
// on a native is not charged), except where that clock is too coarse (Windows counts it in ticks of ~15 ms) or not kept (the
// web): there the steady clock. Only the warning and the profiler's mark read it, never the simulation.
double ScriptSystem::Impl::budget_clock() {
#if defined(_WIN32) || defined(__EMSCRIPTEN__)
    return std::chrono::duration<double>(std::chrono::steady_clock::now().time_since_epoch()).count();
#else
    return thread_cpu_seconds();
#endif
}

// End of a frame of the engine: tests the script time the frame added up against the budget. Over it: the profiler marks the
// frame and a warning is logged, the first time and then at most once every kBudgetWarnSeconds of game time.
void ScriptSystem::Impl::end_frame(std::uint64_t frame, double dt) {
    constexpr double kBudgetWarnSeconds = 5.0;
    frameOpen = false;
    budgetClock += std::max(0.0, dt);
    const double seconds = frameSeconds;
    const double smallSeconds = frameSmallSeconds;
    const std::uint64_t smallCalls = frameSmallCalls;
    std::unordered_map<std::string, double> labels;
    labels.swap(frameLabels);
    frameSeconds = frameSmallSeconds = 0;
    frameSmallCalls = 0;
    // A frame that loads a scene (its onStart calls, the files, the first spawns) is a cost the player sees as a loading
    // screen, not as a slow frame: it is left out of the budget.
    if (loadFramesLeft > 0) {
        --loadFramesLeft;
        return;
    }
    if (!budget_active()) return;
    const double ms = seconds * 1000.0;
    if (!(ms > frameBudgetMs)) return;
    if (Profiler::on()) Profiler::get().add_over_budget("scripts", ms, frameBudgetMs);
    ++framesOverSinceWarn;
    if (budgetWarned && budgetClock < nextBudgetWarn) return;
    std::vector<std::pair<std::string, double>> top(labels.begin(), labels.end());
    double attributed = 0;
    for (const auto& kv : top) attributed += kv.second;
    if (smallCalls > 0) {
        top.emplace_back(
            std::format("{} callbacks (each under {:.0f} us, all together)", smallCalls, kMinLabelSeconds * 1e6),
            smallSeconds);
        attributed += smallSeconds;
    }
    if (seconds - attributed > kMinLabelSeconds)
        top.emplace_back("(timers, promises and other script work outside the behaviours' callbacks)",
                         seconds - attributed);
    std::sort(top.begin(), top.end(), [](const auto& a, const auto& b) {
        return a.second != b.second ? a.second > b.second : a.first < b.first;
    });
    std::string slowest;
    for (std::size_t i = 0; i < top.size() && i < 3; ++i)
        slowest += std::format("{}{} {:.1f} ms", i ? ", " : "", top[i].first, top[i].second * 1000.0);
    std::string text = std::format("scripts took {:.1f} ms in frame {}, over the budget of {:g} ms "
                                   "(runtime.scriptFrameBudgetMs in factoria.json). ",
                                   ms, frame, frameBudgetMs);
    if (!slowest.empty()) text += "Slowest: " + slowest + ". ";
    text += budgetWarned ? std::format("{} frame{} over budget since the last warning. ", framesOverSinceWarn,
                                       framesOverSinceWarn == 1 ? "" : "s")
                         : std::string("This is the first warning of this run. ");
    text += std::format(
        "It repeats at most once every {:g} s of game time. Make those callbacks cheaper, or raise the budget (0 turns "
        "the "
        "check off); the watchdog stops a callback only after {:g} s (docs/PERFORMANCE.md, \"Script budgets\")",
        kBudgetWarnSeconds, callbackLimit);
    log(LogLevel::Warn, kScriptBudgetLogCategory, std::move(text));
    budgetWarned = true;
    framesOverSinceWarn = 0;
    nextBudgetWarn = budgetClock + kBudgetWarnSeconds;
}

std::string ScriptSystem::Impl::limit_text(double seconds) const {
    return timedOutWall ? std::format("> {:g} s on the clock", seconds * wallCapFactor)
                        : std::format("> {:g} s of CPU time", seconds);
}

std::string ScriptWatchdogCut::to_string() const {
    std::string s = "the script watchdog stopped ";
    if (!script.empty() && callback != script)
        s += "'" + callback + "' of " + script;
    else
        s += "'" + callback + "'";
    return s + " (" + limit + ")";
}

void ScriptSystem::Impl::record_cut(const std::string& label, const std::string& file, const std::string& limit) {
    ScriptWatchdogCut c;
    const size_t hash = label.find('#');
    if (hash != std::string::npos) {
        c.script = label.substr(0, hash);
        c.callback = label.substr(hash + 1);
    } else {
        c.script = file;
        c.callback = label;
    }
    c.limit = limit;
    ++cutCount;
    // Always logged (record_error drops a repeat and a quiet call): a run with a cut is not the run the player or the
    // replay would have, and the user has to see which script did it.
    if (cutCount <= 50)
        log(LogLevel::Error, "script",
            c.to_string() +
                ": the rest of the callback did not run, so this run is not valid (a replay of it would differ "
                "on a faster or slower machine). Fix the loop or make the work cheaper");
    if (cuts.size() >= kMaxCuts) {
        cuts.erase(cuts.begin());
        ++droppedCuts;
    }
    cuts.push_back(std::move(c));
}

bool ScriptSystem::Impl::debug_session_ended() const { return debugger && debugger->impl().interrupt_requested(); }

bool ScriptSystem::Impl::check_interrupt() {
    if (debug_session_ended()) {  // stop running scripts
        timedOut = true;
        timedOutLabel = "debugger terminate";
        return true;
    }
    if (guards.empty()) return false;
    auto now = std::chrono::steady_clock::now();
    const double cpu = thread_cpu_seconds();
    for (size_t i = guards.size(); i-- > 0;) {
        const bool cpuOut = cpu > guards[i].cpuDeadline;
        if (cpuOut || now > guards[i].wallDeadline) {
            timedOutWall = !cpuOut;
            timedOut = true;
            timedOutLabel = guards[i].label;
            timedOutSeconds = guards[i].seconds;
            timedOutDepth = i;
            return true;
        }
    }
    return false;
}

ScriptSystem::Impl::RunningScope::RunningScope(const Impl& impl) {
    if (!impl.running.valid()) return;
    ctx_ = impl.ctx;
    holder_ = JS_DupValue(ctx_, impl.running.get());
    previous_ = JS_GetPropertyStr(ctx_, holder_, "of");
}

ScriptSystem::Impl::RunningScope::~RunningScope() {
    if (!ctx_) return;
    JS_SetPropertyStr(ctx_, holder_, "of", previous_);  // takes the reference
    JS_FreeValue(ctx_, holder_);
}

void ScriptSystem::Impl::RunningScope::set(JSValueConst behaviour) {
    if (ctx_) JS_SetPropertyStr(ctx_, holder_, "of", JS_DupValue(ctx_, behaviour));
}

void ScriptSystem::Impl::run_jobs() {
    if (!rt) return;
    ProfBehaviourScope prof(kProfOtherName,
                            kProfNoPath);  // promise jobs (and flushing their rejections) belong to no behaviour
    for (int guardCount = 0; guardCount < 100000; ++guardCount) {
        JSContext* jctx = nullptr;
        auto entry = debug_entry(*this);
        const size_t depth = guards.size();
        timedOut = false;
        int r = 0;
        {
            RunningScope context(*this);
            context.set(JS_NULL);  // a promise job does not say which behaviour it continues
            ++promiseJob;
            r = JS_ExecutePendingJob(rt, &jctx);
            --promiseJob;
        }
        pop_guard(depth);  // a job the watchdog stopped inside a JS guard (an async world.on listener) left its frame
        if (r == 0) break;
        if (r < 0) {
            if (timedOut && (debug_session_ended() || timedOutDepth < depth)) {
                // Stopped by terminate, or the caller's time ran out (an async test pumping its jobs): the caller
                // reports it.
                JS_FreeValue(ctx, JS_GetException(ctx));
                break;
            }
            if (timedOut) {  // a JS guard inside the job ran out (an async world.on listener)
                timedOut = false;
                JSValue exc = JS_GetException(ctx);
                std::string stack = cut_stack(exc);
                JS_FreeValue(ctx, exc);
                record_cut(timedOutLabel, "", limit_text(timedOutSeconds));
                ScriptError e;
                e.message = std::format("script took too long ({}) in {}", limit_text(timedOutSeconds), timedOutLabel);
                e.stack = std::move(stack);  // where it was stopped; the message stays one per label
                record_error(std::move(e), "promise job");
                continue;
            }
            report_pending_exception("", "promise job");
        }
    }
    flush_rejections();
}

void ScriptSystem::Impl::flush_rejections() {
    auto list = std::move(pendingRejections);
    pendingRejections.clear();
    for (auto& r : list) {
        ScriptError e = error_from_exception(r.reason, "", "promise");
        e.message = "unhandled promise rejection: " + e.message;
        record_error(std::move(e), "promise");
        JS_FreeValue(ctx, r.promise);
        JS_FreeValue(ctx, r.reason);
    }
}

// ---------------------------------------------------------------------------------------------------------------------
// Errors
// ---------------------------------------------------------------------------------------------------------------------
std::string ScriptSystem::Impl::strip_versions(std::string s) const {
    size_t pos = 0;
    while ((pos = s.find("?v=", pos)) != std::string::npos) {
        size_t end = pos + 3;
        while (end < s.size() && std::isdigit(static_cast<unsigned char>(s[end]))) ++end;
        s.erase(pos, end - pos);
    }
    return s;
}

namespace {

std::string get_str_prop(JSContext* ctx, JSValueConst obj, const char* name) {
    JSValue v = JS_GetPropertyStr(ctx, obj, name);
    std::string out;
    if (!JS_IsUndefined(v) && !JS_IsNull(v)) {
        const char* s = JS_ToCString(ctx, v);
        if (s) {
            out = s;
            JS_FreeCString(ctx, s);
        }
    }
    JS_FreeValue(ctx, v);
    return out;
}

// Finds the first stack frame that is user code ("    at fn (file:line:col)" or "    at file:line:col").
bool parse_first_user_frame(const std::string& stack, std::string& file, int& line, int& col) {
    size_t pos = 0;
    while (pos < stack.size()) {
        size_t eol = stack.find('\n', pos);
        std::string ln = stack.substr(pos, eol == std::string::npos ? std::string::npos : eol - pos);
        pos = eol == std::string::npos ? stack.size() : eol + 1;
        size_t at = ln.find("at ");
        if (at == std::string::npos) continue;
        std::string rest = ln.substr(at + 3);
        size_t lp = rest.rfind('(');
        if (lp != std::string::npos) {
            size_t rp = rest.rfind(')');
            rest = rest.substr(lp + 1, rp == std::string::npos ? std::string::npos : rp - lp - 1);
        }
        if (rest.empty() || rest[0] == '<' || rest.find("native") != std::string::npos) continue;
        // file:line:col
        size_t c2 = rest.rfind(':');
        if (c2 == std::string::npos) continue;
        size_t c1 = rest.rfind(':', c2 - 1);
        if (c1 == std::string::npos) continue;
        try {
            line = std::stoi(rest.substr(c1 + 1, c2 - c1 - 1));
            col = std::stoi(rest.substr(c2 + 1));
        } catch (...) {
            continue;
        }
        file = rest.substr(0, c1);
        return true;
    }
    return false;
}

std::string hint_for(const std::string& msg) {
    auto has = [&](const char* s) { return msg.find(s) != std::string::npos; };
    // "'x' has no 'y'. ... Its members: a, b, ..." lists names: a member called null or undefined is not a null value.
    if (has(" has no '") && has("Its members:")) return "";
    if (has("was destroyed")) return "Check entity.alive before using an entity that may have been destroyed.";
    if (has("took too long"))
        return "Avoid long or infinite loops inside callbacks; spread the work over several frames.";
    // "not a function" comes first: the message of a call the player lacks says both, and the name to check is the useful part.
    if (has("not a function"))
        return "Check the method name against `factoria api` / types/factoria.d.ts, and that the object is not null "
               "(entity.get(name) returns null when the component is missing).";
    if (has("older than the game's engine"))
        return "The game was made with a newer FactorIA than the player running it. Run `factoria setup players` and "
               "export again, "
               "or build the player from the same checkout as factoria (docs/EXPORTING.md, \"The player must come from "
               "the same build as `factoria`\"); "
               "for the web, `cmake --build --preset web-release` and export: it prefers build/web-release.";
    if (has("cannot read property") || has("null") || has("undefined"))
        return "A value was null/undefined. world.find(id) and entity.get(name) return null when nothing matches; "
               "check before using the result.";
    if (has("not defined")) return "Import it first: import { world, input, vec2 } from \"factoria\";";
    return "";
}

// The string-named enumerable own members of a JS object, in definition order.
std::vector<std::string> own_member_names(JSContext* ctx, JSValueConst obj) {
    std::vector<std::string> names;
    JSPropertyEnum* tab = nullptr;
    uint32_t n = 0;
    if (JS_GetOwnPropertyNames(ctx, &tab, &n, obj, JS_GPN_STRING_MASK | JS_GPN_ENUM_ONLY) < 0) {
        JS_FreeValue(ctx, JS_GetException(ctx));
        return names;
    }
    for (uint32_t i = 0; i < n; ++i) {
        if (const char* s = JS_AtomToCString(ctx, tab[i].atom)) {
            names.emplace_back(s);
            JS_FreeCString(ctx, s);
        }
    }
    JS_FreePropertyEnum(ctx, tab, n);
    return names;
}

}  // namespace

// A script that needs something the API object it uses does not have fails with QuickJS's generic message. Names the module and
// the missing export, or the object and method of the call, with the closest real name and the members. Only an exported
// player can be older than the game's engine (in `test`, `run`, `mcp` and the editor the engine and the player are one binary),
// so only there the message says why.
void ScriptSystem::Impl::explain_missing_api(ScriptError& e) {
    std::string& message = e.message;
    const std::string tail = exportedPlayer ? "; this player may be older than the game's engine" : "";
    // SyntaxError: Could not find export 'x' in module 'factoria'
    static const std::string find = "ould not find export '";
    if (const size_t at = message.find(find); at != std::string::npos) {
        const size_t end = message.find('\'', at + find.size());
        const size_t mod = message.find(" in module '", end == std::string::npos ? at : end);
        if (end != std::string::npos && mod != std::string::npos) {
            const size_t modEnd = message.find('\'', mod + 12);
            if (modEnd != std::string::npos) {
                const std::string name = message.substr(at + find.size(), end - at - find.size());
                const std::string module = message.substr(mod + 12, modEnd - mod - 12);
                if (module == "factoria" || module.rfind("factoria:", 0) == 0) {
                    const std::vector<std::string> exports =
                        own_member_names(ctx, module == "factoria" ? factoria.get() : testApi.get());
                    message += " (module '" + module + "' has no export '" + name + "'" +
                               (exports.empty() ? std::string() : ". " + did_you_mean(name, exports, 40)) + tail + ")";
                }
            }
        }
        return;
    }
    // TypeError: not a function, at `scene.preload(...)` where `scene` is one of the engine's objects without that member.
    // QuickJS does not name the callee: it is read from the source line, at the column of the property access.
    if (message.find("not a function") == std::string::npos || e.line <= 0 || e.column <= 0 || e.file.empty() ||
        e.file[0] == '<' || !JS_IsObject(factoria.get()))
        return;
    auto text = fs::read_text(e.file);
    if (!text) return;
    std::istringstream in(*text);
    std::string src;
    for (int i = 0; i < e.line; ++i)
        if (!std::getline(in, src)) return;
    const auto ident = [](char c) { return std::isalnum(static_cast<unsigned char>(c)) || c == '_' || c == '$'; };
    size_t dot = static_cast<size_t>(e.column - 1);  // the column is the method's name, or the dot before it
    if (dot < src.size() && src[dot] != '.' && dot > 0) --dot;
    if (dot == 0 || dot >= src.size() || src[dot] != '.') return;
    size_t objStart = dot, methodEnd = dot + 1;
    while (objStart > 0 && ident(src[objStart - 1])) --objStart;
    while (methodEnd < src.size() && ident(src[methodEnd])) ++methodEnd;
    const std::string object = src.substr(objStart, dot - objStart), method = src.substr(dot + 1, methodEnd - dot - 1);
    if (object.empty() || method.empty()) return;
    JSValue api = JS_GetPropertyStr(ctx, factoria.get(), object.c_str());
    if (JS_IsObject(api)) {
        JSAtom atom = JS_NewAtom(ctx, method.c_str());
        const int has = JS_HasProperty(ctx, api, atom);
        JS_FreeAtom(ctx, atom);
        if (has == 0) {
            const std::vector<std::string> members = own_member_names(ctx, api);
            message += " (the engine's '" + object + "' from \"factoria\" has no '" + method + "', if " + object +
                       " is that object" +
                       (members.empty() ? std::string() : ". " + did_you_mean(method, members, 40)) + tail + ")";
        }
    }
    JS_FreeValue(ctx, api);
}

bool ScriptSystem::Impl::heap_near_cap() const {
    if (!rt) return false;
    JSMemoryUsage mu;
    JS_ComputeMemoryUsage(rt, &mu);
    const double cap = memoryLimitMB * 1024.0 * 1024.0;
    return cap > 0 && static_cast<double>(mu.malloc_size) >= cap * 0.9;
}

// Where the watchdog stopped a script: the stack of the exception it raised, so the error points at the loop (or at the
// call into the engine that took the time, which is the frame the cut lands in once it returns). Empty without a stack.
std::string ScriptSystem::Impl::cut_stack(JSValueConst exc) {
    if (!JS_IsObject(exc)) return {};
    std::string rawStack = get_str_prop(ctx, exc, "stack");
    if (debugger) rawStack = debugger->impl().map_stack(rawStack);
    return strip_versions(rawStack);
}

ScriptError ScriptSystem::Impl::error_from_exception(JSValueConst exc, const std::string& entityId,
                                                     const std::string& where) {
    ScriptError e;
    e.entityId = entityId;
    if (JS_IsObject(exc)) {
        std::string name = get_str_prop(ctx, exc, "name");
        std::string msg = get_str_prop(ctx, exc, "message");
        std::string rawStack = get_str_prop(ctx, exc, "stack");
        if (debugger) rawStack = debugger->impl().map_stack(rawStack);  // instrumented columns -> the author's columns
        e.stack = strip_versions(rawStack);
        e.message = (name.empty() || name == "Error") ? msg : (msg.empty() ? name : name + ": " + msg);
        std::string file;
        int line = 0, col = 0;
        if (parse_first_user_frame(e.stack, file, line, col)) {
            e.file = file;
            e.line = line;
            e.column = col;
        } else {
            e.file = strip_versions(get_str_prop(ctx, exc, "fileName"));
            std::string ln = get_str_prop(ctx, exc, "lineNumber");
            std::string cl = get_str_prop(ctx, exc, "columnNumber");
            if (!ln.empty()) e.line = std::atoi(ln.c_str());
            if (!cl.empty()) e.column = std::atoi(cl.c_str());
            if (debugger && e.line > 0) {
                std::string raw = get_str_prop(ctx, exc, "fileName");
                debugger->impl().map_location(raw, e.line, e.column);
            }
        }
    } else if (JS_IsNull(exc) && heap_near_cap()) {
        // QuickJS throws null when the heap is so full that it cannot allocate even its "out of memory" error (it
        // depends on the allocator and the build: GCC Release on Linux does it, Clang on macOS does not).
        e.message = "InternalError: out of memory";
    } else {
        const char* s = JS_ToCString(ctx, exc);
        e.message = s ? std::string("uncaught ") + s : "uncaught exception";
        if (s) JS_FreeCString(ctx, s);
    }
    if (e.file.empty()) e.file = where;
    e.message = strip_versions(e.message);
    explain_missing_api(e);
    if (e.message.find("out of memory") != std::string::npos)
        e.message += std::format(" (the scripts reached their memory cap: runtime.scriptMemoryMB is {:g} MB on {}{}; "
                                 "raise it in factoria.json, "
                                 "or keep less in memory; docs/PERFORMANCE.md, \"Script budgets\")",
                                 memoryLimitMB, script_platform_name(), memoryLimitDefault ? " (the default)" : "");
    return e;
}

void ScriptSystem::Impl::record_error(ScriptError e, const std::string& where) {
    ++errorEvents;
    std::string key = e.file + ":" + std::to_string(e.line) + ":" + e.message;
    // A frame without a line table (a build exported without script debug info) has line 0: two failures of one message in
    // different functions are told apart by the first stack line QuickJS printed as "(<null>...)" (a native frame such as
    // "at getEntity (native)" can come before it). The watchdog's "script took too long" is one error per label however
    // deep the script was when it was cut, so it gets no frame in its key.
    if (e.line == 0 && e.message.rfind("script took too long", 0) != 0) {
        const size_t nul = e.stack.find("(<null>");
        if (nul != std::string::npos) {
            const size_t start = e.stack.rfind('\n', nul);
            const size_t end = e.stack.find('\n', nul);
            key += ":" + e.stack.substr(start == std::string::npos ? 0 : start + 1,
                                        end == std::string::npos ? std::string::npos
                                                                 : end - (start == std::string::npos ? 0 : start + 1));
        }
    }
    bool fresh = loggedKeys.insert(key).second;
    if (!fresh) return;
    std::string hint = hint_for(e.message);
    std::string text = errorLabel + e.to_string();
    if (!where.empty() && where != e.file) text += " [in " + where + "]";
    if (e.message.find("not a function") != std::string::npos) text += source_caret(e.file, e.line, e.column);
    if (!hint.empty()) text += "\n  hint: " + hint;
    if (!e.stack.empty()) text += "\n" + e.stack;
    log(LogLevel::Error, "script", text);
    if (debugger) debugger->impl().on_error(e);
    if (errors.size() < 500) {
        e.serial = ++errorSerial;
        errors.push_back(std::move(e));
    }
}

void ScriptSystem::Impl::report_pending_exception(const std::string& entityId, const std::string& where) {
    JSValue exc = JS_GetException(ctx);
    ScriptError e = error_from_exception(exc, entityId, where);
    JS_FreeValue(ctx, exc);
    record_error(std::move(e), where);
}

// ---------------------------------------------------------------------------------------------------------------------
// Calling JS from C++
// ---------------------------------------------------------------------------------------------------------------------
JSValue ScriptSystem::Impl::call(const std::string& label, const std::string& entityId, JSValueConst fn,
                                 JSValueConst thisVal, std::initializer_list<JSValue> args, bool* failed,
                                 double limitSeconds, bool quiet, CapMode mode) {
    if (failed) *failed = false;
    CapModeScope capMode_(*this,
                          mode);  // fa.call from this callback runs with the set of its kind (script_capabilities.cpp)
    double limit = limitSeconds < 0 ? callbackLimit : limitSeconds;
    auto debugEntry = debug_entry(*this);
    const size_t depth = push_guard(label, limit);
    std::vector<JSValueConst> av(args.begin(), args.end());
    timedOut = false;
    lastCallTimedOut = false;
    // The frame budget names its slowest callbacks: the callbacks a frame's entry point calls directly, not the ones they call.
    const bool timed = frameDepth > 0 && depth == 0 && budget_active();
#if defined(_WIN32) || defined(__EMSCRIPTEN__)
    const double t0 = timed ? budget_clock() : 0.0;
#else
    const double t0 = guards[depth].cpuStart;  // budget_clock() is the thread's CPU time: push_guard just read it
#endif
    JSValue r = JS_UNDEFINED;
    {
        RunningScope context(*this);
        r = JS_Call(ctx, fn, thisVal, static_cast<int>(av.size()), av.data());
    }
    if (timed) {
        const double took = budget_clock() - t0;
        if (took >= kMinLabelSeconds) {
            frameLabels[label] += took;
        } else {
            frameSmallSeconds += std::max(0.0, took);
            ++frameSmallCalls;
        }
    }
    pop_guard(depth);
    if (JS_IsException(r)) {
        if (failed) *failed = true;
        if (timedOut && timedOutDepth < depth && !debug_session_ended()) {
            // The caller's time ran out (a test calling game.step), not this callback's: the caller reports it.
            JS_FreeValue(ctx, JS_GetException(ctx));
            return JS_UNDEFINED;
        }
        if (timedOut) {
            timedOut = false;
            lastCallTimedOut = true;
            JSValue exc = JS_GetException(ctx);
            std::string stack = cut_stack(exc);
            JS_FreeValue(ctx, exc);
            if (debug_session_ended()) return JS_UNDEFINED;  // stopped by terminate, not slow
            ScriptError e;
            // A JS guard inside this call ran out first (a timer callback, a world.on listener): name that one.
            const bool inner = timedOutDepth > depth && !timedOutLabel.empty();
            record_cut(inner ? timedOutLabel : label, "", limit_text(inner ? timedOutSeconds : limit));
            e.message = std::format("script took too long ({}) in {}", limit_text(inner ? timedOutSeconds : limit),
                                    inner ? timedOutLabel : label);
            e.stack = std::move(stack);  // where it was stopped; the message stays one per label
            e.file = label;
            e.entityId = entityId;
            // Use the behaviour's file when the label is "path#method".
            size_t hash = label.find('#');
            if (hash != std::string::npos) e.file = label.substr(0, hash);
            if (!quiet) record_error(std::move(e), label);
        } else if (quiet) {
            // caller inspects the pending exception itself
            return JS_EXCEPTION;
        } else {
            report_pending_exception(entityId, label);
        }
        return JS_UNDEFINED;
    }
    return r;
}

// `profile`: the behaviour the method belongs to; when the profiler is on, the call (only if the method exists) is charged to its class.
JSValue ScriptSystem::Impl::call_method(const std::string& label, const std::string& entityId, JSValueConst obj,
                                        const char* method, std::initializer_list<JSValue> args, bool* failed,
                                        const Behaviour* profile) {
    if (failed) *failed = false;
    JSValue fn = JS_GetPropertyStr(ctx, obj, method);
    if (JS_IsException(fn)) {
        if (failed) *failed = true;
        report_pending_exception(entityId, label);
        return JS_UNDEFINED;
    }
    if (!JS_IsFunction(ctx, fn)) {
        JS_FreeValue(ctx, fn);
        if (failed) *failed = false;
        return JS_UNDEFINED;
    }
    std::optional<ProfBehaviourScope> prof;
    if (profile) prof.emplace(profile->className, profile->path);
    RunningScope context(*this);
    if (profile) context.set(profile->ending ? JS_NULL : profile->instance.get());
    JSValue r = call(label, entityId, fn, obj, args, failed);
    JS_FreeValue(ctx, fn);
    return r;
}

// ---------------------------------------------------------------------------------------------------------------------
// JSON conversion
// ---------------------------------------------------------------------------------------------------------------------
Json ScriptSystem::Impl::to_json(JSValueConst v) {
    if (JS_IsUndefined(v) || JS_IsNull(v)) return Json(nullptr);
    if (JS_IsBool(v)) return Json(JS_ToBool(ctx, v) != 0);
    if (JS_IsNumber(v)) {
        double d = 0;
        JS_ToFloat64(ctx, &d, v);
        if (std::floor(d) == d && std::fabs(d) < 9e15) return Json(static_cast<long long>(d));
        return Json(d);
    }
    if (JS_IsString(v)) {
        size_t len = 0;
        const char* s = JS_ToCStringLen(ctx, &len, v);
        Json j(std::string(s ? s : "", len));
        if (s) JS_FreeCString(ctx, s);
        return j;
    }
    JSValue s = JS_JSONStringify(ctx, v, JS_UNDEFINED, JS_UNDEFINED);
    if (JS_IsException(s)) {
        JSValue exc = JS_GetException(ctx);
        JS_FreeValue(ctx, exc);
        return Json(nullptr);
    }
    if (JS_IsUndefined(s)) return Json(nullptr);
    size_t len = 0;
    const char* text = JS_ToCStringLen(ctx, &len, s);
    Json j = parse_json_lenient(std::string_view(text ? text : "null", text ? len : 4));
    if (text) JS_FreeCString(ctx, text);
    JS_FreeValue(ctx, s);
    if (j.is_discarded()) return Json(nullptr);
    return j;
}

JSValue ScriptSystem::Impl::from_json(const Json& j) {
    switch (j.type()) {
        case Json::value_t::null: return JS_NULL;
        case Json::value_t::boolean: return JS_NewBool(ctx, j.get<bool>());
        case Json::value_t::number_integer: return JS_NewInt64(ctx, j.get<long long>());
        case Json::value_t::number_unsigned:
            return JS_NewInt64(ctx, static_cast<long long>(j.get<unsigned long long>()));
        case Json::value_t::number_float: return JS_NewFloat64(ctx, j.get<double>());
        case Json::value_t::string: {
            const std::string& s = j.get_ref<const std::string&>();
            return JS_NewStringLen(ctx, s.data(), s.size());
        }
        default: break;
    }
    // A string from outside (a file, the network) may not be UTF-8: replaced, never thrown.
    std::string text = j.dump(-1, ' ', false, Json::error_handler_t::replace);
    return JS_ParseJSON(ctx, text.c_str(), text.size(), "<json>");
}

// ---------------------------------------------------------------------------------------------------------------------
// Modules
// ---------------------------------------------------------------------------------------------------------------------
std::string ScriptSystem::Impl::module_file(const std::string& normalized) const { return module_file_of(normalized); }

std::string ScriptSystem::Impl::module_name_for(const std::string& path) const {
    auto it = versions.find(path);
    if (it == versions.end() || it->second == 0) return path;
    return path + "?v=" + std::to_string(it->second);
}

std::string ScriptSystem::Impl::normalize_module(const std::string& base, const std::string& spec, std::string* err) {
    if (spec == "factoria" || spec == "factoria:test") return spec;
    std::string basePath = module_file(base);
    // check_syntax compiles under the name "<syntax>/<project path>": resolve imports as for the real module.
    const bool syntaxBase = basePath.rfind("<syntax>/", 0) == 0;
    if (syntaxBase) basePath = basePath.substr(9);
    bool baseIsProject =
        !basePath.empty() && basePath[0] != '<' && basePath != "factoria" && basePath != "factoria:test";
    // The rule itself is shared with the project trust's import closure (fa/script/module_path.h): what it hashes is what
    // this loads.
    auto resolved = resolve_module_path(basePath, spec, [](const std::string& p) { return fs::exists(p); });
    if (!resolved) {
        if (err) *err = resolved.error().message;
        return {};
    }
    std::string path = std::move(*resolved);
    if (baseIsProject && !syntaxBase) {
        importers[path].insert(basePath);
    }
    std::string name = module_name_for(path);
    if (baseIsProject && !syntaxBase) {
        auto& edges = moduleImports[base];
        if (std::find(edges.begin(), edges.end(), name) == edges.end()) edges.push_back(name);
    }
    if (!firstImporter.count(name)) firstImporter[name] = baseIsProject ? basePath : std::string();
    return name;
}

JSModuleDef* ScriptSystem::Impl::load_module(const char* cname) {
    std::string name = cname;
    if (name == "factoria" || name == "factoria:test") return make_builtin_module(name);
    std::string file = module_file(name);
    if (file.find('*') != std::string::npos) return load_glob_module(name, file);
    // A tool file reload_tools has just scanned is evaluated from the text it scanned, not from a second read (pinnedSources).
    Result<std::string> text = Error{"", ""};
    if (auto pin = pinnedSources.find(file); pin != pinnedSources.end()) {
        text = std::move(pin->second);
        pinnedSources.erase(pin);
    } else {
        text = fs::read_text(file);
    }
    if (!text) {
        std::string from = firstImporter.count(name) && !firstImporter[name].empty()
                               ? " (imported from '" + firstImporter[name] + "')"
                               : "";
        JS_ThrowReferenceError(ctx, "Cannot load module '%s'%s: %s", file.c_str(), from.c_str(),
                               text.error().to_string().c_str());
        return nullptr;
    }
    if (fs::extension(file) == ".json") {
        // JSON data module: `import levels from "./levels.json"` -> default export = the parsed data.
        auto parsed = parse_json(*text, file);  // "file:LINE:COL: invalid JSON: ..." + hint
        if (!parsed.ok()) {
            brokenData = BrokenData{file, parsed.error()};
            JS_ThrowSyntaxError(ctx, "%s", parsed.error().to_string().c_str());
            return nullptr;
        }
        std::string src = "export default " + *text + ";";
        JSValue jf =
            JS_Eval(ctx, src.c_str(), src.size(), name.c_str(), JS_EVAL_TYPE_MODULE | JS_EVAL_FLAG_COMPILE_ONLY);
        if (JS_IsException(jf)) return nullptr;
        auto* jm = static_cast<JSModuleDef*>(JS_VALUE_GET_PTR(jf));
        JS_FreeValue(ctx, jf);
        everLoaded.insert(file);
        moduleMtime[file] = fs::modified_time(file);
        return jm;
    }
    JSValue func;
    if (is_script_bytecode(*text)) {
        // A script a `--release` export compiled (fa/script/bytecode.h): same module, no parsing. Whatever is wrong with it
        // (another FactorIA or QuickJS version, a damaged file) is a teaching error, never a crash.
        auto fail = [&](const std::string& why, const std::string& hint) -> JSModuleDef* {
            // JS_ThrowReferenceError formats into a 256 byte buffer, which would cut the hint, the part that matters: set the
            // message of the error whole.
            JS_ThrowReferenceError(ctx, "Cannot load module '%s'", file.c_str());
            JSValue exc = JS_GetException(ctx);
            const std::string message = why + " (hint: " + hint + ")";
            JS_DefinePropertyValueStr(ctx, exc, "message", JS_NewString(ctx, message.c_str()),
                                      JS_PROP_WRITABLE | JS_PROP_CONFIGURABLE);
            JS_Throw(ctx, exc);
            return nullptr;
        };
        auto payload = script_bytecode_payload(*text, file);
        if (!payload.ok()) return fail(payload.error().message, payload.error().hint);
        func = JS_ReadObject(ctx, reinterpret_cast<const uint8_t*>(payload->data()), payload->size(),
                             JS_READ_OBJ_BYTECODE);
        if (JS_IsException(func)) {
            JSValue exc = JS_GetException(ctx);
            const char* what = JS_ToCString(ctx, exc);
            std::string why = what ? what : "unreadable";
            if (what) JS_FreeCString(ctx, what);
            JS_FreeValue(ctx, exc);
            return fail("Cannot load module '" + file + "': its compiled code cannot be read (" + why +
                            "); it is damaged or was compiled by another QuickJS",
                        "Export the game again with this FactorIA version (`factoria export --release`).");
        }
        if (JS_VALUE_GET_TAG(func) != JS_TAG_MODULE) {
            JS_FreeValue(ctx, func);
            return fail("Cannot load module '" + file + "': it is compiled code but not a module",
                        "Export the game again with this FactorIA version.");
        }
    } else {
        // Debug mode: the debugger's instrumenter rewrites the module (statement hooks, frames); when it cannot, the original
        // source runs (and its breakpoints stay unverified).
        std::string instrumented;
        int mid = 0;
        std::shared_ptr<const ScriptDebugInfo> info;
        if (debugger && fs::extension(file) == ".js") {
            ScriptDebugger::Impl& D = debugger->impl();
            std::string project = strip_versions(name);
            mid = D.register_module(project, name);
            auto r = D.instrument(project, *text, mid);
            if (r.ok()) {
                instrumented = std::move(r.value().code);
                info = std::make_shared<const ScriptDebugInfo>(std::move(r.value().info));
            } else {
                mid = 0;
                D.client.output("stderr",
                                "debugger: cannot instrument " + project + ": " + r.error().message +
                                    "; running it without breakpoints",
                                project, 0);
            }
        }
        const std::string& code = info ? instrumented : *text;
        func = JS_Eval(ctx, code.c_str(), code.size(), name.c_str(), JS_EVAL_TYPE_MODULE | JS_EVAL_FLAG_COMPILE_ONLY);
        if (info && !JS_IsException(func)) debugger->impl().module_loaded(mid, info);
    }
    if (JS_IsException(func)) return nullptr;
    auto* m = static_cast<JSModuleDef*>(JS_VALUE_GET_PTR(func));
    JS_FreeValue(ctx, func);
    everLoaded.insert(file);
    moduleMtime[file] = fs::modified_time(file);
    return m;
}

// `import tables from "../data/dialogue/*.json"`: the default export is an object keyed by file name ("ch1.json"), in sorted
// order, of the parsed files directly in that folder. The module is "imported" by every matched file, so editing one reloads it
// (a file added later is seen on the next start). In an exported game the folder listing comes from game.pak.
JSModuleDef* ScriptSystem::Impl::load_glob_module(const std::string& name, const std::string& file) {
    auto matches = [](std::string_view pat,
                      std::string_view str) {  // `*` = any run of characters (greedy with backtracking)
        size_t p = 0, s = 0, star = std::string_view::npos, mark = 0;
        while (s < str.size()) {
            if (p < pat.size() && pat[p] == '*') {
                star = p++;
                mark = s;
            } else if (p < pat.size() && pat[p] == str[s]) {
                ++p;
                ++s;
            } else if (star != std::string_view::npos) {
                p = star + 1;
                s = ++mark;
            } else
                return false;
        }
        while (p < pat.size() && pat[p] == '*') ++p;
        return p == pat.size();
    };
    const std::string dir = fs::parent(file), pattern = fs::filename(file);
    std::string src = "export default {";
    bool first = true;
    std::vector<std::string> used;
    for (const std::string& f : fs::list(dir, false, ".json")) {
        const std::string base = fs::filename(f);
        if (!matches(pattern, base)) continue;
        auto text = fs::read_text(f);
        if (!text) {
            JS_ThrowReferenceError(ctx, "Cannot load module '%s': %s", f.c_str(), text.error().to_string().c_str());
            return nullptr;
        }
        auto parsed = parse_json(*text, f);
        if (!parsed.ok()) {
            brokenData = BrokenData{f, parsed.error()};
            JS_ThrowSyntaxError(ctx, "%s", parsed.error().to_string().c_str());
            return nullptr;
        }
        src += (first ? "" : ",") + Json(base).dump() + ":" + *text;
        first = false;
        used.push_back(f);
    }
    src += "};";
    JSValue jf = JS_Eval(ctx, src.c_str(), src.size(), name.c_str(), JS_EVAL_TYPE_MODULE | JS_EVAL_FLAG_COMPILE_ONLY);
    if (JS_IsException(jf)) return nullptr;
    auto* jm = static_cast<JSModuleDef*>(JS_VALUE_GET_PTR(jf));
    JS_FreeValue(ctx, jf);
    everLoaded.insert(file);
    moduleMtime[file] = fs::modified_time(file);
    for (const std::string& f : used) {
        importers[f].insert(file);
        everLoaded.insert(f);
        moduleMtime[f] = fs::modified_time(f);
    }
    return jm;
}

namespace {
int builtin_init(JSContext* ctx, JSModuleDef* m) {
    auto* I = impl_of(ctx);
    const char* name = JS_AtomToCString(ctx, JS_GetModuleName(ctx, m));
    bool isTest = name && std::string_view(name) == "factoria:test";
    if (name) JS_FreeCString(ctx, name);
    JSValueConst ns = isTest ? I->testApi.get() : I->factoria.get();
    JSPropertyEnum* tab = nullptr;
    uint32_t n = 0;
    if (JS_GetOwnPropertyNames(ctx, &tab, &n, ns, JS_GPN_STRING_MASK | JS_GPN_ENUM_ONLY) < 0) return -1;
    for (uint32_t i = 0; i < n; ++i) {
        const char* key = JS_AtomToCString(ctx, tab[i].atom);
        JSValue v = JS_GetProperty(ctx, ns, tab[i].atom);
        JS_SetModuleExport(ctx, m, key, v);
        JS_FreeCString(ctx, key);
    }
    JS_SetModuleExport(ctx, m, "default", JS_DupValue(ctx, ns));
    JS_FreePropertyEnum(ctx, tab, n);
    return 0;
}
}  // namespace

JSModuleDef* ScriptSystem::Impl::make_builtin_module(const std::string& name) {
    JSModuleDef* m = JS_NewCModule(ctx, name.c_str(), builtin_init);
    if (!m) return nullptr;
    JSValueConst ns = name == "factoria:test" ? testApi.get() : factoria.get();
    JSPropertyEnum* tab = nullptr;
    uint32_t n = 0;
    if (JS_GetOwnPropertyNames(ctx, &tab, &n, ns, JS_GPN_STRING_MASK | JS_GPN_ENUM_ONLY) < 0) return nullptr;
    for (uint32_t i = 0; i < n; ++i) {
        const char* key = JS_AtomToCString(ctx, tab[i].atom);
        JS_AddModuleExport(ctx, m, key);
        JS_FreeCString(ctx, key);
    }
    JS_AddModuleExport(ctx, m, "default");
    JS_FreePropertyEnum(ctx, tab, n);
    return m;
}

Result<JSValue> ScriptSystem::Impl::import_module(const std::string& path, ScriptError* detail, CapMode topLevelMode) {
    std::string err;
    std::string name = normalize_module("<import>", path, &err);
    if (name.empty()) return Error{err, "Use project-relative paths such as \"scripts/player.js\"."};
    auto cached = namespaces.find(name);
    if (cached != namespaces.end()) return JS_DupValue(ctx, cached->second.get());

    Json quoted = name;
    std::string src = "import * as m from " + quoted.dump() + "; globalThis.__fa_import = m;";
    if (topLevelMode != CapMode::Game) {
        // QuickJS evaluates the whole static import graph inside the one JS_Eval below, under `topLevelMode`, so a game module the
        // test file imports would run its top level as test code. Compile the graph first (nothing runs; normalize_module records
        // every import in moduleImports, also of modules that were already compiled and not evaluated, e.g. by check_syntax, which
        // the loader is not called for again), then evaluate the closure of the module's static imports, dependencies first, as
        // game code; the module itself is then the only one left to run under `topLevelMode`. A load or syntax error is left to
        // the real evaluation below, which reports it.
        // Nothing runs, but the loader reads and compiles files: it runs inside a guard and a debug entry like the evaluation.
        JSValue pre;
        {
            auto preEntry = debug_entry(*this);
            const size_t preDepth = push_guard("compiling " + path, 10.0);
            pre = JS_Eval(ctx, src.c_str(), src.size(), "<import>", JS_EVAL_TYPE_MODULE | JS_EVAL_FLAG_COMPILE_ONLY);
            pop_guard(preDepth);
        }
        if (JS_IsException(pre)) {
            JS_FreeValue(ctx, JS_GetException(ctx));
        } else {
            JS_FreeValue(ctx, pre);
            std::vector<std::string>
                order;  // post-order: a module comes after everything it imports, source order among siblings
            std::set<std::string> seen{name};
            std::function<void(const std::string&)> visit = [&](const std::string& from) {
                auto edges = moduleImports.find(from);
                if (edges == moduleImports.end()) return;
                const std::vector<std::string> targets = edges->second;  // a copy: the map may grow while we walk
                for (const std::string& dep : targets) {
                    if (dep == "factoria" || dep == "factoria:test" || !seen.insert(dep).second) continue;
                    visit(dep);
                    order.push_back(dep);
                }
            };
            visit(name);
            for (const std::string& dep : order) {
                auto ns = import_module(module_file(dep), detail);  // Game: the default
                if (!ns) return ns.error();
                JS_FreeValue(ctx, *ns);
            }
        }
    }
    auto debugEntry = debug_entry(*this);
    const size_t depth = push_guard("loading " + path, 10.0);
    timedOut = false;
    // The top level of a module is game code, not the tool, eval or test that happened to import it first (a module is evaluated
    // once and cached, so what it did at load must not depend on who loaded it): it never runs with a wider set than the game's.
    // Only the test file run_tests imports asks for Test.
    CapModeScope topLevel(*this, topLevelMode);
    JSValue r = JS_Eval(ctx, src.c_str(), src.size(), "<import>", JS_EVAL_TYPE_MODULE);
    pop_guard(depth);
    auto fail = [&](JSValue exc) -> Result<JSValue> {
        ScriptError e = error_from_exception(exc, "", path);
        JS_FreeValue(ctx, exc);
        if (timedOut) {
            timedOut = false;
            if (!debug_session_ended()) record_cut("loading " + path, path, limit_text(10.0));
            e.message = debug_session_ended() ? "loading " + path + " was stopped because the debug session ended"
                                              : "script took too long (" + limit_text(10.0) + ") while loading " + path;
            e.file = path;
        }
        std::string where = e.file.empty() || e.file == "<import>" ? path : e.file;
        if (detail) {
            *detail = e;
            detail->file = where;
        }
        std::string msg = where;
        if (e.line > 0) msg += ":" + std::to_string(e.line) + (e.column > 0 ? ":" + std::to_string(e.column) : "");
        msg += ": " + e.message;
        return Error{msg, hint_for(e.message)};
    };
    if (JS_IsException(r)) return fail(JS_GetException(ctx));
    if (JS_PromiseState(ctx, r) != JS_PROMISE_NOT_A_PROMISE) {
        run_jobs();
        switch (JS_PromiseState(ctx, r)) {
            case JS_PROMISE_REJECTED: {
                JSValue reason = JS_PromiseResult(ctx, r);
                JS_FreeValue(ctx, r);
                return fail(reason);
            }
            case JS_PROMISE_PENDING:
                JS_FreeValue(ctx, r);
                return Error{"module '" + path + "' uses top-level await on something that never resolves",
                             "Remove top-level await from gameplay modules."};
            default: break;
        }
    }
    JS_FreeValue(ctx, r);
    JSValue global = JS_GetGlobalObject(ctx);
    JSValue ns = JS_GetPropertyStr(ctx, global, "__fa_import");
    JSAtom atom = JS_NewAtom(ctx, "__fa_import");
    JS_DeleteProperty(ctx, global, atom, 0);
    JS_FreeAtom(ctx, atom);
    JS_FreeValue(ctx, global);
    if (!JS_IsObject(ns)) {
        JS_FreeValue(ctx, ns);
        return Error{"module '" + path + "' did not produce a namespace", ""};
    }
    namespaces[name] = JsVal(ctx, JS_DupValue(ctx, ns));
    everLoaded.insert(module_file(name));
    return ns;
}

std::vector<std::string> ScriptSystem::Impl::bump_module_versions(const std::string& path) {
    std::set<std::string> affected;
    std::vector<std::string> work{path};
    while (!work.empty()) {
        std::string p = work.back();
        work.pop_back();
        if (!affected.insert(p).second) continue;
        auto it = importers.find(p);
        if (it != importers.end())
            for (const auto& imp : it->second) work.push_back(imp);
    }
    for (const auto& p : affected) {
        // The edges are keyed by the versioned name, which the bump below retires; nothing looks the old name up again (its
        // importers are in `affected` and lose their entries and namespaces too), so the entry only wastes memory.
        moduleImports.erase(module_name_for(p));
        namespaces.erase(module_name_for(p));
        versions[p] += 1;
    }
    return {affected.begin(), affected.end()};
}

JSClassID g_navHandleClass = 0;
JSClassID g_debugFrameClass = 0;

void reserve_class_ids(JSRuntime* rt) {
    JSClassID nav = 0, frame = 0;
    JS_NewClassID(rt, &nav);
    JS_NewClassID(rt, &frame);
    g_navHandleClass = nav;
    g_debugFrameClass = frame;
}

// ---------------------------------------------------------------------------------------------------------------------
// init / shutdown
// ---------------------------------------------------------------------------------------------------------------------
bool ScriptSystem::Impl::init(ScriptHost& h, std::string* error) {
    host = &h;
    host->drop_script_jobs(
        wfcJobIds);  // jobs of an earlier context: their handles are gone and nothing would step them
    host->drop_script_assemble_jobs(assembleJobIds);
    host->drop_script_background_loads();  // and its background loads: no update may reach a handle that is gone
    wfcJobIds.clear();
    assembleJobIds.clear();
    ensure_builtin_components();
    // runtime.scriptMemoryMB and runtime.scriptFrameBudgetMs: a number or a number per platform (load_project checked the file;
    // a value out of range here, from a host that did not, is pulled into the range).
    Json proj = h.project_settings();
    {
        const Json none;
        const Json* runtimeSection = &none;
        if (proj.is_object())
            if (auto it = proj.find("runtime"); it != proj.end() && it->is_object()) runtimeSection = &*it;
        auto setting = [&](const char* key) -> const Json& {
            if (runtimeSection->is_object())
                if (auto it = runtimeSection->find(key); it != runtimeSection->end()) return *it;
            return none;
        };
        const std::string platform = script_platform_name();
        const Json& memory = setting("scriptMemoryMB");
        memoryLimitMB = std::clamp(resolve_per_platform_number(memory, platform, kDefaultScriptMemoryMB),
                                   kMinScriptMemoryMB, kMaxScriptMemoryMB);
        // The engine default is in use when the project sets nothing for this platform (no setting, or an object that names
        // neither this platform nor "default").
        memoryLimitDefault = resolve_per_platform_number(memory, platform, -1.0) < 0.0;
        frameBudgetMs = std::clamp(
            resolve_per_platform_number(setting("scriptFrameBudgetMs"), platform, kDefaultScriptFrameBudgetMs), 0.0,
            kMaxScriptFrameBudgetMs);
        frameDepth = 0;
        frameSeconds = 0;
        frameLabels.clear();
        loadFramesLeft = 0;
        frameOpen = false;
        budgetClock = nextBudgetWarn = 0;
        framesOverSinceWarn = 0;
        budgetWarned = false;
    }
    // In 64 bits and saturated: a 32-bit size_t (the web build) cannot hold more than 4095 MB.
    const std::uint64_t memoryBytes = static_cast<std::uint64_t>(memoryLimitMB * 1024.0 * 1024.0);
    // Snapshots (fa/script/snapshot.h): the whole runtime (JSRuntime included) in an arena of ours, so that it can be
    // copied. FA_SCRIPT_ARENA=1 / 0 is for the engine's own tests and measurements: an exported game does not read it.
    bool wantArena = snapshotsWanted || kArenaByDefault;
    if (const char* env = exportedPlayer ? nullptr : std::getenv("FA_SCRIPT_ARENA")) {
        if (std::string_view(env) == "1") wantArena = true;
        if (std::string_view(env) == "0") wantArena = snapshotsWanted;
    }
    if (wantArena) {
        // Room for the cap's fragmentation; only address space (web: blocks taken as needed) until it is used.
        const std::uint64_t capacity = memoryBytes + memoryBytes / 2 + (16u << 20);
        arena = ScriptArena::create(static_cast<std::size_t>(std::min<std::uint64_t>(capacity, SIZE_MAX / 2)));
        // The system gave less address space than the scripts may use: a game that asked for no snapshots keeps its memory.
        const bool shortOfRoom = arena && arena->capacity() < memoryBytes;
        if (shortOfRoom && !snapshotsWanted) arena.reset();
        if (shortOfRoom && snapshotsWanted)
            log(LogLevel::Warn, "script",
                "the script heap can only grow to " + std::to_string(arena->capacity() >> 20) +
                    " MB: the system has no room for the project's limit in one piece "
                    "(lower runtime.scriptMemoryMB in factoria.json)");
        if (arena) {
            navRegistry = std::make_unique<NavRegistry>();
            static std::atomic<std::uint64_t> serials{0};
            runtimeSerial = ++serials;
        } else {
            log(LogLevel::Warn, "script",
                "no memory for the script heap arena: the game runs, but its scripts cannot be captured or restored "
                "(lower runtime.scriptMemoryMB in factoria.json)");
        }
    }
    rt = arena ? JS_NewRuntime2(&ScriptArena::functions(), arena.get()) : JS_NewRuntime();
    if (!rt) {
        if (error) *error = "failed to create the JavaScript runtime";
        return false;
    }
    reserve_class_ids(rt);
    JS_SetMemoryLimit(rt, static_cast<size_t>(std::min<std::uint64_t>(memoryBytes, SIZE_MAX)));
    JS_SetMaxStackSize(rt, script_stack_budget());  // this thread runs the runtime; JS_NewRuntime took its stack top
    JS_SetInterruptHandler(rt, interrupt_cb, this);
    JS_SetModuleLoaderFunc(rt, normalize_cb, loader_cb, this);
    JS_SetHostPromiseRejectionTracker(rt, rejection_cb, this);
    ctx = JS_NewContext(rt);
    if (!ctx) {
        if (error) *error = "failed to create the JavaScript context";
        return false;
    }
    JS_SetContextOpaque(ctx, this);
    install_quickjs_fixes(ctx);
    // A release export compiled without debug info names the build once, so a stack trace in a player's log can be matched
    // with the export's script map (`script.symbolicate`). The id is a hash of the compiled scripts: no path, no name.
    if (auto build = fs::read_text(kScriptBuildFile); build.ok() && !build->empty() && build->size() <= 64)
        log(LogLevel::Info, "script",
            "script build " + *build + " (keep the export's .scriptmap.json to read stack traces)");

    if (proj.is_object() && proj.contains("seed") && proj["seed"].is_number()) seed = proj["seed"].get<std::uint64_t>();

    JSValue N = JS_NewObject(ctx);
    install_natives(N);
    JS_SetPropertyStr(ctx, N, "exportedPlayer",
                      JS_NewBool(ctx, exportedPlayer));  // the prelude adds its read checks unless true
    native = JsVal(ctx, N);

    std::string_view src = embedded_script("factoria.js");
    if (src.empty()) {
        if (error) *error = "internal error: factoria.js prelude is missing from the binary";
        return false;
    }
    JSValue fnv = JS_Eval(ctx, src.data(), src.size(), "<factoria>", JS_EVAL_TYPE_GLOBAL);
    if (JS_IsException(fnv)) {
        JSValue exc = JS_GetException(ctx);
        ScriptError e = error_from_exception(exc, "", "<factoria>");
        JS_FreeValue(ctx, exc);
        if (error) *error = "script prelude failed to compile: " + e.to_string();
        return false;
    }
    JSValue hv = JS_Call(ctx, fnv, JS_UNDEFINED, 1, &N);
    JS_FreeValue(ctx, fnv);
    if (JS_IsException(hv)) {
        JSValue exc = JS_GetException(ctx);
        ScriptError e = error_from_exception(exc, "", "<factoria>");
        JS_FreeValue(ctx, exc);
        if (error) *error = "script prelude failed to run: " + e.to_string() + "\n" + e.stack;
        return false;
    }
    hooks = JsVal(ctx, hv);
    factoria = JsVal(ctx, JS_GetPropertyStr(ctx, hooks.get(), "factoria"));
    testApi = JsVal(ctx, JS_GetPropertyStr(ctx, hooks.get(), "test"));
    running = JsVal(ctx, JS_GetPropertyStr(ctx, hooks.get(), "running"));

    // Deprecated script API: the prelude wraps what the table lists (nothing in a run without the tooling's table).
    if (!Deprecations::global().keys(kDeprecatedScript).empty()) {
        Json targets = deprecation_targets();
        if (!targets.empty()) {
            JSValue arg = from_json(targets);
            JSValue r = call_method("deprecated script API", "", hooks.get(), "applyDeprecations", {arg});
            JS_FreeValue(ctx, r);
            JS_FreeValue(ctx, arg);
        }
    }

    // Global conveniences.
    JSValue global = JS_GetGlobalObject(ctx);
    JS_DefinePropertyValueStr(ctx, global, "factoria", JS_DupValue(ctx, factoria.get()),
                              JS_PROP_CONFIGURABLE | JS_PROP_WRITABLE);
    JS_FreeValue(ctx, global);

    if (debugger) debugger->impl().attach(*this);

    observerId = h.world().on_destroy([this](Entity e) { on_entity_destroyed(e); });
    initialized = true;
    // Tooltips that are functions (ui.setTooltip, ui.setWorldTooltip): the UI asks while the pointer rests, from update().
    if (UiSystem* ui = h.ui()) {
        auto ask = [this](const char* label, const char* method, JSValue arg0, JSValue arg1) {
            if (!initialized) {
                JS_FreeValue(ctx, arg0);
                JS_FreeValue(ctx, arg1);
                return Json(nullptr);
            }
            ProfBehaviourScope prof(kProfOtherName, kProfNoPath);
            JSValue r = call_method(label, "", hooks.get(), method, {arg0, arg1});
            Json out = to_json(r);
            JS_FreeValue(ctx, r);
            return out;
        };
        UiTooltipHooks th;
        th.widget = [this, ask](Entity e) {
            return ask("ui.setTooltip function", "tooltipFor", JS_NewFloat64(ctx, static_cast<double>(e.bits())),
                       JS_UNDEFINED);
        };
        th.world = [this, ask](Vec2 p) {
            return ask("ui.setWorldTooltip function", "worldTooltip", JS_NewFloat64(ctx, p.x), JS_NewFloat64(ctx, p.y));
        };
        ui->set_tooltip_hooks(std::move(th));
        // Drop targets that are functions (ui.setDropTarget(widget, fn)): asked while a drag is over them.
        UiDropHooks dh;
        dh.widget = [this](Entity e, const Json& drag) {
            if (!initialized) return false;
            ProfBehaviourScope prof(kProfOtherName, kProfNoPath);
            JSValue info = from_json(drag);
            JSValue r = call_method("ui.setDropTarget function", "", hooks.get(), "dropAccepts",
                                    {JS_NewFloat64(ctx, static_cast<double>(e.bits())), info});
            const bool ok = JS_ToBool(ctx, r) > 0;
            JS_FreeValue(ctx, r);
            JS_FreeValue(ctx, info);
            return ok;
        };
        dh.world = [this](const Json& drag) {
            if (!initialized) return false;
            ProfBehaviourScope prof(kProfOtherName, kProfNoPath);
            JSValue info = from_json(drag);
            JSValue r = call_method("ui.setWorldDropTarget function", "", hooks.get(), "worldDropAccepts",
                                    {info, JS_UNDEFINED});
            const bool ok = JS_ToBool(ctx, r) > 0;
            JS_FreeValue(ctx, r);
            JS_FreeValue(ctx, info);
            return ok;
        };
        ui->set_drop_hooks(std::move(dh));
    }
    reload_tools();
    // A project tool edited on disk (or a module it imports) runs with its new code, not the version loaded earlier
    // in a long session (editor MCP, `factoria mcp`). Done between commands: reloading replaces the tool commands.
    host->commands().set_before_call([this](std::string_view name) {
        if (!initialized || tools.empty() || name.size() < 9 || name.rfind("project", 0) != 0 ||
            (name[7] != '.' && name[7] != '_'))
            return;
        if (!tools.count("project." + std::string(name.substr(8)))) return;
        owner->reload_changed_modules();
    });
    return true;
}

void ScriptSystem::Impl::shutdown() {
    if (!initialized && !rt) return;
    storage_drain();  // a setAsync write still running finishes before the process can end
    unregister_tools();
    if (host) {
        host->drop_script_jobs(
            wfcJobIds);  // the JS handles that would cancel the tilemap.generate jobs die with the context
        host->drop_script_assemble_jobs(assembleJobIds);  // and those of the level.assemble jobs
    }
    if (host) host->drop_script_background_loads();  // so do the handles of its background loads
    wfcJobIds.clear();
    assembleJobIds.clear();
    websockets.clear();  // the connections end with the context that held their handlers
    futureSockets.clear();
    releasedSockets.clear();
    readingSceneLoads.clear();
    inbox.clear();
    orphansLogged.clear();
    if (host) host->commands().set_before_call({});
    if (host && observerId >= 0) host->world().remove_observer(observerId);
    observerId = -1;
    if (host)
        if (UiSystem* ui = host->ui()) {
            ui->set_tooltip_hooks({});
            ui->set_drop_hooks({});
        }
    runtimeTextures
        .clear();        // the handles die with the context; the renderer frees its copies with its own asset cache
    behaviours.clear();  // JsVal destructors free values
    byEntity.clear();
    namespaces.clear();
    tools.clear();
    for (auto& r : pendingRejections) {
        JS_FreeValue(ctx, r.promise);
        JS_FreeValue(ctx, r.reason);
    }
    pendingRejections.clear();
    guards.clear();
    running.reset();
    hooks.reset();
    factoria.reset();
    testApi.reset();
    native.reset();
    if (debugger) debugger->impl().detach();
    if (ctx) JS_FreeContext(ctx);
    ctx = nullptr;
    if (rt) JS_FreeRuntime(rt);
    rt = nullptr;
    arena.reset();
    navRegistry.reset();
    initialized = false;
}

// ---------------------------------------------------------------------------------------------------------------------
// Public API
// ---------------------------------------------------------------------------------------------------------------------
ScriptSystem::ScriptSystem() : impl_(std::make_unique<Impl>()) {
    impl_->owner = this;
    impl_->set_game_role(GameRole::Player);
}
ScriptSystem::~ScriptSystem() {
    if (impl_) impl_->shutdown();
}

void ScriptSystem::set_debugger(std::shared_ptr<ScriptDebugger> debugger) { impl_->debugger = std::move(debugger); }
void ScriptSystem::set_exported_player(bool exported) { impl_->exportedPlayer = exported; }
void ScriptSystem::set_snapshots(bool wanted) { impl_->snapshotsWanted = wanted; }
void ScriptSystem::set_clock_fixed(bool fixed) { impl_->clockFixed = fixed; }
void ScriptSystem::set_game_role(GameRole role) { impl_->set_game_role(role); }
CapabilitySet ScriptSystem::game_capabilities() const { return impl_->gameCaps; }
void ScriptSystem::set_callback_limit(double seconds) { impl_->callbackLimit = seconds; }
void ScriptSystem::set_wall_cap_factor(double factor, double maxEngineSeconds) {
    impl_->wallCapFactor = std::max(1.0, factor);
    impl_->maxWallCredit = std::max(0.0, maxEngineSeconds);
}
double ScriptSystem::memory_limit_mb() const { return impl_->memoryLimitMB; }
double ScriptSystem::frame_budget_ms() const { return impl_->frameBudgetMs; }
void ScriptSystem::begin_frame() { impl_->frameOpen = true; }
void ScriptSystem::end_frame(std::uint64_t frame, double dt) { impl_->end_frame(frame, dt); }
void ScriptSystem::set_project_trusted(std::function<bool()> trusted) {
    impl_->projectTrustedFn = std::move(trusted);
    impl_->trustCache.reset();
}
const std::vector<SkippedTool>& ScriptSystem::skipped_tools() const { return impl_->skippedTools; }
std::vector<LoadedTool> ScriptSystem::loaded_tools() const {
    std::vector<LoadedTool> out;
    out.reserve(impl_->tools.size());
    for (const auto& [name, tool] : impl_->tools) out.push_back({name, tool.file, tool.hash});
    return out;
}
std::uint64_t ScriptSystem::tools_revision() const { return impl_->toolsRevision; }
void ScriptSystem::project_trust_changed() {
    impl_->trustCache.reset();
    if (impl_->initialized) impl_->reload_tools();
}
void ScriptSystem::set_plugins(std::vector<ScriptPlugin> plugins) { impl_->plugins = std::move(plugins); }
bool ScriptSystem::init(ScriptHost& host, std::string* error) { return impl_->init(host, error); }
void ScriptSystem::shutdown() { impl_->shutdown(); }

void ScriptSystem::on_scene_loaded() {
    if (impl_->host) impl_->host->world().bump_scene_generation();  // every load, also a reload of the same scene
    if (!impl_->initialized) return;
    // The frames that carry this load are left out of the frame budget (end_frame counts them down): when the load happens
    // while the engine's frame is open (a script's scene.load is applied in end_of_frame, a hot reload, an async load that
    // finished: all BEFORE end_frame of that frame) they are that frame, whose time went into the load, and the next one,
    // which runs the first onStart calls; a load between frames (the first scene, a command) is carried by the next frame.
    impl_->loadFramesLeft = impl_->frameOpen ? 2 : 1;
    impl_->drop_all_behaviours();
    impl_->call_method("scene reset", "", impl_->hooks.get(), "resetScene", {});
    impl_->run_jobs();
    // entity.behaviour exists right after a scene load; onStart runs before the first update.
    impl_->construct_all();
    impl_->run_jobs();
}

void ScriptSystem::deliver_background_loads(const Json& updates) {
    Impl& I = *impl_;
    if (!I.initialized || !updates.is_array() || updates.empty()) return;
    for (const Json& u : updates)
        if (u.value("finished", false)) I.readingSceneLoads.erase(u.value("id", 0));
    I.deliver({InboxKind::Preload, updates, {}});
}

Json platform_answer_json(const PlatformAnswer& a) {
    Json j = Json::object({{"id", a.id}, {"method", a.method}, {"ok", a.ok}});
    if (a.ok)
        j["result"] = a.result;
    else
        j["error"] = Json::object({{"code", a.error.code}, {"message", a.error.message}, {"hint", a.error.hint}});
    return j;
}

// WebSocket events, once per frame: what each connection queued since the last frame goes to the `websocketDeliver` hook of the
// prelude, which fires the handlers. A frame hands over at most 256 events and 8 MB of messages; the rest waits in the
// connection's pending list, and a connection is polled again only when its list is empty, so a game that is slow to
// consume leaves the rest in the connection's own queue, which is capped (fa/platform/websocket.h).
void ScriptSystem::Impl::deliver_websockets() {
    if (websockets.empty() && futureSockets.empty()) return;
    constexpr std::size_t kMaxEvents = 256, kMaxBytes = 8u * 1024 * 1024;
    InboxDelivery batch{InboxKind::WebSocket, {}, {}};
    std::vector<WebSocketEvent> fresh;
    std::size_t bytes = 0;
    // futureSockets: connections a restore set aside are still open, and what they receive is recorded like the rest.
    for (auto* sockets : {&websockets, &futureSockets})
        for (auto& [id, entry] : *sockets) {
            if (entry.pending.empty()) {
                fresh.clear();
                entry.ws->poll(fresh);
                for (WebSocketEvent& e : fresh) entry.pending.push_back(std::move(e));
            }
            while (!entry.pending.empty() && batch.socket.size() < kMaxEvents &&
                   (bytes == 0 || bytes + entry.pending.front().data.size() <= kMaxBytes)) {
                WebSocketEvent e = std::move(entry.pending.front());
                entry.pending.pop_front();
                bytes += e.data.size();
                const bool ended = e.type == WebSocketEvent::Type::Close;
                batch.socket.emplace_back(id, std::move(e));
                if (ended) {
                    entry.pending.clear();  // nothing follows a Close
                    break;
                }
            }
        }
    if (!batch.socket.empty()) deliver(std::move(batch));
}

void ScriptSystem::Impl::hand_over_sockets(const std::vector<std::pair<int, WebSocketEvent>>& events) {
    JSValue list = JS_NewArray(ctx);
    std::uint32_t count = 0;
    for (const auto& [id, e] : events) {
        if (orphaned(InboxKind::WebSocket, static_cast<std::uint64_t>(id))) continue;
        JSValue o = JS_NewObject(ctx);
        JS_SetPropertyStr(ctx, o, "id", JS_NewInt32(ctx, id));
        switch (e.type) {
            case WebSocketEvent::Type::Open:
                JS_SetPropertyStr(ctx, o, "type", JS_NewString(ctx, "open"));
                JS_SetPropertyStr(ctx, o, "subprotocol",
                                  JS_NewStringLen(ctx, e.subprotocol.data(), e.subprotocol.size()));
                break;
            case WebSocketEvent::Type::Text:
                JS_SetPropertyStr(ctx, o, "type", JS_NewString(ctx, "text"));
                JS_SetPropertyStr(ctx, o, "data", JS_NewStringLen(ctx, e.data.data(), e.data.size()));
                break;
            case WebSocketEvent::Type::Binary: {
                static const std::uint8_t kNone = 0;  // an empty ArrayBuffer still needs a pointer
                JS_SetPropertyStr(ctx, o, "type", JS_NewString(ctx, "binary"));
                JS_SetPropertyStr(ctx, o, "data",
                                  JS_NewArrayBufferCopy(
                                      ctx,
                                      e.data.empty() ? &kNone : reinterpret_cast<const std::uint8_t*>(e.data.data()),
                                      e.data.size()));
                break;
            }
            case WebSocketEvent::Type::Error:
                JS_SetPropertyStr(ctx, o, "type", JS_NewString(ctx, "error"));
                JS_SetPropertyStr(ctx, o, "message", JS_NewStringLen(ctx, e.error.data(), e.error.size()));
                JS_SetPropertyStr(ctx, o, "hint", JS_NewStringLen(ctx, e.hint.data(), e.hint.size()));
                JS_SetPropertyStr(ctx, o, "httpStatus", JS_NewInt32(ctx, e.httpStatus));
                break;
            case WebSocketEvent::Type::Close:
                JS_SetPropertyStr(ctx, o, "type", JS_NewString(ctx, "close"));
                JS_SetPropertyStr(ctx, o, "code", JS_NewInt32(ctx, e.code));
                JS_SetPropertyStr(ctx, o, "reason", JS_NewStringLen(ctx, e.reason.data(), e.reason.size()));
                JS_SetPropertyStr(ctx, o, "wasClean", JS_NewBool(ctx, e.wasClean));
                websockets.erase(id);  // nothing follows a Close
                futureSockets.erase(id);
                break;
        }
        JS_SetPropertyUint32(ctx, list, count++, o);
    }
    if (count > 0) call_hook("websocket events", "websocketDeliver", {list});
    JS_FreeValue(ctx, list);
}

void ScriptSystem::Impl::call_hook(const char* label, const char* hook, std::initializer_list<JSValue> args) {
    JSValue fn = JS_GetPropertyStr(ctx, hooks.get(), hook);
    JSValue r = call(label, "", fn, hooks.get(), args);
    JS_FreeValue(ctx, r);
    JS_FreeValue(ctx, fn);
    run_jobs();
}

// ---------------------------------------------------------------------------------------------------------------------
// What arrives from outside (script_inbox.h): straight to the scripts, or through the record when snapshots are in use.
// ---------------------------------------------------------------------------------------------------------------------
void ScriptSystem::Impl::deliver(InboxDelivery what) {
    if (!inbox.active()) return hand_over(what);
    inbox.push(std::move(what));
    drain_inbox();
}

void ScriptSystem::Impl::drain_inbox() {
    InboxDelivery due;
    while (inbox.take_due(due))
        if (!netLive || due.kind != InboxKind::Net) hand_over(due);
}

bool ScriptSystem::Impl::orphaned(InboxKind kind, std::uint64_t id) {
    const std::uint64_t request = inbox_request(kind, id);
    if (!inbox.abandoned_request(request)) return false;
    if (orphansLogged.size() >= 4096) orphansLogged.clear();
    if (orphansLogged.insert(request).second)
        log(LogLevel::Debug, "script",
            "snapshot restore: the answer to request " + std::to_string(id) +
                " is dropped, the restored game has not made that request");
    return true;
}

// The entries of a list of {id, ...} whose request the restored game still has.
Json ScriptSystem::Impl::without_orphans(InboxKind kind, const Json& list) {
    Json kept = Json::array();
    for (const Json& item : list)
        if (!item.is_object() || !item.contains("id") || !item["id"].is_number_integer() ||
            !orphaned(kind, item["id"].get<std::uint64_t>()))
            kept.push_back(item);
    return kept;
}

void ScriptSystem::Impl::hand_over(const InboxDelivery& what) {
    switch (what.kind) {
        case InboxKind::WebSocket: hand_over_sockets(what.socket); return;
        case InboxKind::Generate: {
            JSValue budget = JS_NewFloat64(ctx, what.data.get<double>());
            call_hook("tilemap.generate", "generateTick", {budget});
            JS_FreeValue(ctx, budget);
            return;
        }
        case InboxKind::Preload: {
            const Json list = without_orphans(InboxKind::Preload, what.data);
            if (list.empty()) return;
            JSValue lv = from_json(list);
            call_hook("background load progress", "preloadDeliver", {lv});
            JS_FreeValue(ctx, lv);
            return;
        }
        case InboxKind::StorageDone: {
            const Json list = without_orphans(InboxKind::StorageDone, what.data);
            if (list.empty()) return;
            JSValue lv = from_json(list);
            call_hook("storage.setAsync", "storageDeliver", {lv});
            JS_FreeValue(ctx, lv);
            return;
        }
        case InboxKind::Platform: {
            const Json answers = without_orphans(InboxKind::Platform, what.data["answers"]);
            const Json& events = what.data["events"];
            if (answers.empty() && events.empty()) return;
            JSValue av = from_json(answers), ev = from_json(events);
            call_hook("platform answers", "platformDeliver", {av, ev});
            JS_FreeValue(ctx, av);
            JS_FreeValue(ctx, ev);
            return;
        }
        case InboxKind::Net: {
            sync();  // what the server just sent is here: its behaviours exist and have started
            JSValue list = from_json(what.data);
            call_hook("net", "netDeliver", {list});
            JS_FreeValue(ctx, list);
            return;
        }
    }
}

void ScriptSystem::Impl::begin_inbox_step() {
    if (!inbox.active()) return;
    drain_inbox();
    // The replay is over: what it did not ask again is dropped.
    for (const std::uint64_t request : inbox.begin_step()) {
        const std::uint64_t id = request & ((std::uint64_t{1} << 56) - 1);
        if (!orphaned(InboxKind(static_cast<std::uint8_t>((request >> 56) - 1)), id)) continue;
        if (request == inbox_request(InboxKind::WebSocket, id)) futureSockets.erase(static_cast<int>(id));
        if (request == inbox_request(InboxKind::Preload, id)) host->background_load_cancel(static_cast<int>(id));
    }
}

void ScriptSystem::Impl::pause_for_suspend() {
    const Json settings = host->project_settings();
    const bool pauseOnSuspend = !settings.is_object() || !settings.contains("pauseOnSuspend") ||
                                !settings["pauseOnSuspend"].is_boolean() || settings["pauseOnSuspend"].get<bool>();
    // A match's clock runs on every machine: this one being in the background does not stop it (netLive: in one).
    if (!pauseOnSuspend || timeScale <= 0.0 || netLive) return;
    scaleBeforeSuspend = timeScale;
    timeScale = 0.0;
    pausedBySuspend = true;
}

void ScriptSystem::Impl::end_suspend_pause() {
    if (pausedBySuspend && timeScale == 0.0) timeScale = scaleBeforeSuspend;
    pausedBySuspend = false;
}

// The storage.setAsync writes that finished: tells the scripts (their promises settle) and runs what that wakes. True when
// there was something to deliver.
bool ScriptSystem::Impl::deliver_storage_done() {
    Impl& I = *this;
    const FrameScope frameScope(I);
    std::vector<storage_files::Job> done = I.storageWriter.take_done();
    if (done.empty()) return false;
    Json list = Json::array();
    for (const storage_files::Job& j : done) {
        auto m = I.storageMeta.find(j.key);
        if (m != I.storageMeta.end() && m->second.compressed == j.compress && m->second.encrypted == j.encrypt &&
            m->second.bytes < 0)
            m->second.bytes = static_cast<std::int64_t>(j.bytes);
        if (j.persist) {
            if (j.ok)
                fs::user_dir_changed();
            else
                log(LogLevel::Warn, "script",
                    "storage.setAsync could not write " + j.file.string() + " for key '" + j.key + "': " + j.error);
        }
        list.push_back(Json::object({{"id", j.id},
                                     {"ok", j.ok},
                                     {"error", j.error},
                                     {"reason", storage_files::reason_name(j.reason)},
                                     {"bytes", j.bytes}}));
    }
    I.deliver({InboxKind::StorageDone, std::move(list), {}});
    return true;
}

void ScriptSystem::dispatch_platform() {
    Impl& I = *impl_;
    if (!I.initialized || !I.host) return;
    if (I.debugger) I.debugger->impl().frame_start();  // terminate request, then the client's poll
    I.storageWriter
        .pump();  // storage.setAsync without a worker thread (the web, memory storage): its writes run here, between frames
    const Impl::FrameScope frameScope(I);  // the answers and loads below are script time of this frame
    I.drain_inbox();                       // what a restore put back and is due now
    I.deliver_storage_done();
    // tilemap.generate and level.assemble: this frame's share of the work. A fixed amount while snapshots record, so a replay
    // finishes at the same step; a replay takes its shares from the record.
    if (I.generateJobs > 0 && !I.inbox.replaying())
        I.deliver({InboxKind::Generate, I.inbox.active() ? 0.0 : I.host->preload_time_budget_ms(), {}});
    I.deliver_websockets();
    PlatformServices* services = I.host->platform_services();
    if (!services) return;
    std::vector<PlatformAnswer> answers = services->take_answers();
    const std::vector<PlatformEvent> events = services->take_events();
    // The cloud probes of storage.problems answer here, and a change of account re-reads what its key refused.
    bool accountChanged = false;
    for (const PlatformEvent& e : events)
        if (e.name == "player") accountChanged = true;
    for (const PlatformAnswer& a : answers)
        if (a.ok && a.method == "player.signIn") accountChanged = true;
    std::erase_if(answers, [&](const PlatformAnswer& a) { return I.storage_probe_answer(a); });
    if (accountChanged) I.storage_account_changed();
    if (answers.empty() && events.empty()) return;
    Json answersJson = Json::array(), eventsJson = Json::array();
    for (const PlatformAnswer& a : answers) answersJson.push_back(platform_answer_json(a));
    for (const PlatformEvent& e : events) eventsJson.push_back(Json::object({{"name", e.name}, {"data", e.data}}));
    I.deliver({InboxKind::Platform,
               Json::object({{"answers", std::move(answersJson)}, {"events", std::move(eventsJson)}}),
               {}});
}

void ScriptSystem::dispatch_back() {
    Impl& I = *impl_;
    if (!I.host || !I.host->input().back_pressed()) return;
    bool consumed = false;
    if (I.initialized) {
        const Impl::FrameScope frameScope(I);
        JSValue fn = JS_GetPropertyStr(I.ctx, I.hooks.get(), "back");
        ProfBehaviourScope prof(kProfOtherName, kProfNoPath);
        JSValue r = I.call("input.onBack", "", fn, I.hooks.get(), {});
        consumed = JS_ToBool(I.ctx, r) > 0;
        JS_FreeValue(I.ctx, r);
        JS_FreeValue(I.ctx, fn);
        I.run_jobs();
    }
    if (!consumed) I.request_quit();
}

void ScriptSystem::dispatch_gamepads() {
    Impl& I = *impl_;
    if (!I.host) return;
    const std::vector<GamepadEvent> events = I.host->input().take_gamepad_events();
    if (!I.initialized || events.empty()) return;
    for (const GamepadEvent& e : events) {
        Json data = Json::object(
            {{"slot", e.slot}, {"id", e.info.id}, {"name", e.info.name}, {"type", gamepad_type_name(e.info.type)}});
        I.host->world().events().game.push_back(
            GameEvent{e.connected ? "app.gamepadConnected" : "app.gamepadDisconnected", std::move(data), kNullEntity});
    }
    dispatch_events();
}

void ScriptSystem::dispatch_xr() {
    Impl& I = *impl_;
    if (!I.host) return;
    const std::vector<XrEvent> events = I.host->input().take_xr_events();
    if (!I.initialized || events.empty()) return;
    for (const XrEvent& e : events) {
        Json data = Json::object();
        const char* name = e.permission ? "app.xrPermission" : e.recentred ? "app.xrRecentred" : "app.xrState";
        if (e.permission)
            data = Json::object(
                {{"feature", std::string(xr::to_string(e.need))}, {"state", std::string(xr::to_string(e.access))}});
        else if (!e.recentred)
            data = Json::object({{"state", std::string(xr::to_string(e.state))},
                                 {"previous", std::string(xr::to_string(e.previous))},
                                 {"closed", e.closedByRuntime}});
        I.host->world().events().game.push_back(GameEvent{name, std::move(data), kNullEntity});
    }
    dispatch_events();
}

void ScriptSystem::dispatch_anchors() {
    Impl& I = *impl_;
    if (!I.host) return;
    const std::vector<anchors::Change> changes = I.host->input().take_anchor_events();
    if (!I.initialized || changes.empty()) return;
    const World& world = I.host->world();
    Json saved = Json::array();
    for (const anchors::Change& c : changes) {
        const char* name = "app.anchorFound";
        switch (c.kind) {
            case anchors::Change::Kind::Found: break;
            case anchors::Change::Kind::Lost: name = "app.anchorLost"; break;
            case anchors::Change::Kind::Saved:
                name = "app.anchorSaved";
                saved.push_back({{"name", c.name}, {"id", c.saved}});
                break;
            case anchors::Change::Kind::NotFound: name = "app.anchorNotFound"; break;
            case anchors::Change::Kind::Failed: name = "app.anchorFailed"; break;
            case anchors::Change::Kind::Removed: name = "app.anchorRemoved"; break;
        }
        Json data = {{"name", c.name}, {"error", c.error.empty() ? Json() : Json(c.error)}};
        for (Entity e : world.entities_with<RealAnchor>())
            if (!world.pending_destroy(e) && world.get<RealAnchor>(e)->anchor == c.name) {
                data["entity"] = world.id_of(e);
                break;
            }
        if (!data.contains("entity")) data["entity"] = Json();
        I.host->world().events().game.push_back(GameEvent{name, std::move(data), kNullEntity});
    }
    if (saved.empty()) return;
    JSValue list = I.from_json(saved);
    I.call_hook("saving anchors", "anchorsStore", {list});
    JS_FreeValue(I.ctx, list);
}

void ScriptSystem::dispatch_room() {
    Impl& I = *impl_;
    if (!I.host) return;
    const std::vector<real_room::Change> changes = I.host->input().take_room_events();
    if (!I.initialized || changes.empty()) return;
    const World& world = I.host->world();
    std::map<std::string, std::string> entities;  // piece id -> entity id
    for (Entity e : world.entities_with<RealPiece>())
        if (world.info(e).streamedProxy && !world.pending_destroy(e))
            entities.emplace(world.get<RealPiece>(e)->piece, world.id_of(e));
    for (const real_room::Change& c : changes) {
        const auto it = entities.find(c.id);
        Json data = {
            {"id", c.id},
            {"label", std::string(real_room::to_string(c.label))},
            {"entity", it != entities.end() && c.kind != real_room::Change::Kind::Removed ? Json(it->second) : Json()}};
        const char* name = c.kind == real_room::Change::Kind::Added     ? "app.roomAdded"
                           : c.kind == real_room::Change::Kind::Changed ? "app.roomChanged"
                                                                        : "app.roomRemoved";
        I.host->world().events().game.push_back(GameEvent{name, std::move(data), kNullEntity});
    }
    dispatch_events();
}

void ScriptSystem::set_xr_hold(bool held) { impl_->xrHold = held; }

void ScriptSystem::update(float dt) {
    if (!impl_->initialized) return;
    const Impl::FrameScope frameScope(*impl_);
    const double scale = time_scale();  // time.scale times the running hit-stop (feel.h)
    impl_->lastDt = dt;
    impl_->host->speech().update();
    impl_->sync();
    float scaled = static_cast<float>(dt * scale);
    impl_->service_call(
        "serviceTick", {JS_NewFloat64(impl_->ctx, dt)});  // analytics and remote config: the engine clock, never scaled
    if (impl_->quitDeferred) impl_->update_quit_wait(dt);
    if (scale > 0.0) {
        {
            ProfBehaviourScope prof(kProfOtherName, kProfNoPath);
            if (impl_->clockFixed)  // the timers and tweens tick in fixed_update; a voice follows the sound, per frame
                impl_->call_method("timers", "", impl_->hooks.get(), "voiceTick", {});
            else
                impl_->call_method("timers", "", impl_->hooks.get(), "tick", {JS_NewFloat64(impl_->ctx, scaled)});
        }
        impl_->run_callbacks("onUpdate", scaled, false);
    } else {
        impl_->run_callbacks("onUpdate", dt, true);  // paused: only runWhilePaused behaviours, with the real dt
    }
    impl_->run_jobs();
}

void ScriptSystem::fixed_update(float dt) {
    if (!impl_->initialized) return;
    const Impl::FrameScope frameScope(*impl_);
    impl_->begin_inbox_step();
    const double scale = time_scale();
    impl_->sync();
    if (scale > 0.0) {
        if (impl_->clockFixed) {
            ProfBehaviourScope prof(kProfOtherName, kProfNoPath);
            impl_->call_method("timers", "", impl_->hooks.get(), "clockTick",
                               {JS_NewFloat64(impl_->ctx, static_cast<float>(dt * scale))});
        }
        impl_->run_callbacks("onFixedUpdate", static_cast<float>(dt * scale), false);
    }
    impl_->run_jobs();
}

void ScriptSystem::late_update(float dt) {
    if (!impl_->initialized) return;
    const Impl::FrameScope frameScope(*impl_);
    const double scale = time_scale();
    if (scale > 0.0)
        impl_->run_callbacks("onLateUpdate", static_cast<float>(dt * scale), false);
    else
        impl_->run_callbacks("onLateUpdate", dt, true);
    impl_->run_jobs();
}

void ScriptSystem::settle_activation() {
    if (!impl_->initialized) return;
    const Impl::FrameScope frameScope(*impl_);
    impl_->sync();
    impl_->run_jobs();
}

bool ScriptSystem::instance_field(Entity e, std::string_view name, Json& out) {
    if (!impl_->initialized) return false;
    Behaviour* b = impl_->find_behaviour(e);
    if (!b || b->dead || b->loadFailed || !JS_IsObject(b->instance.get())) return false;
    JSContext* ctx = impl_->ctx;
    JSValue v = JS_GetPropertyStr(ctx, b->instance.get(), std::string(name).c_str());
    if (JS_IsException(v)) {
        JS_FreeValue(ctx, JS_GetException(ctx));
        return false;
    }
    const bool has = !JS_IsUndefined(v) && !JS_IsFunction(ctx, v);
    if (has) out = impl_->to_json(v);
    JS_FreeValue(ctx, v);
    return has;
}

bool ScriptSystem::set_instance_field(Entity e, std::string_view name, const Json& value) {
    if (!impl_->initialized) return false;
    Behaviour* b = impl_->find_behaviour(e);
    if (!b) {  // it arrived this moment: construct it (onStart comes later and reads the value)
        impl_->construct_for({e});
        b = impl_->find_behaviour(e);
    }
    if (!b || b->dead || b->loadFailed || !JS_IsObject(b->instance.get())) return false;
    JSContext* ctx = impl_->ctx;
    const Impl::FrameScope frameScope(*impl_);
    // As Script.props are assigned: a field that holds a vector or a colour keeps its type.
    JsVal fn(ctx, JS_GetPropertyStr(ctx, impl_->hooks.get(), "assignField"));
    JsVal key(ctx, JS_NewStringLen(ctx, name.data(), name.size()));
    JsVal v(ctx, impl_->from_json(value));
    bool failed = false;
    JsVal r(ctx, impl_->call("replicated field", "", fn.get(), impl_->hooks.get(),
                             {b->instance.get(), key.get(), v.get()}, &failed));
    return !failed;
}

void ScriptSystem::restore_after_start(Entity e, Json fields) {
    if (!impl_->initialized || !fields.is_object() || fields.empty()) return;
    const Behaviour* b = impl_->find_behaviour(e);
    if (b && !b->started) impl_->restoreAfterStart.insert_or_assign(e.bits(), std::move(fields));
}

Result<Json> ScriptSystem::eval(std::string_view code) {
    if (!impl_->initialized) return Error{"script system is not initialized", ""};
    return impl_->eval(code);
}
Result<void> ScriptSystem::check_syntax(std::string_view modulePath, std::string* brokenImport) {
    if (!impl_->initialized) return Error{"script system is not initialized", ""};
    return impl_->check_syntax(modulePath, brokenImport);
}
Result<void> ScriptSystem::check_load(std::string_view modulePath) {
    if (!impl_->initialized) return Error{"script system is not initialized", ""};
    auto norm = fs::normalize_checked(modulePath);
    if (!norm) return Error{norm.error().message, norm.error().hint};
    // A project tool of a project nobody trusted: the validation must not run what loading the tools did not (its top level).
    // One the scan sees ask for more than {read, state} is not evaluated here either (skipped_tools() lists it, and project.validate
    // says it was not checked); any other is evaluated inside a scope of {read, state}, as reload_tools does.
    std::optional<CommandCapabilityScope> narrow;
    std::optional<Impl::UntrustedCodeScope> untrustedCode;
    if (norm->rfind("tools/", 0) == 0 && !impl_->project_trusted()) {
        untrustedCode.emplace(impl_->untrustedRunning, true);
        if (auto source = fs::read_text(*norm); source && scan_declared_capabilities(*source, true).wide) return {};
        narrow.emplace(capability_sets::test_script(), untrusted_tool_hint());
    }
    auto ns = impl_->import_module(*norm, nullptr);
    if (!ns) return ns.error();
    JS_FreeValue(impl_->ctx, *ns);
    return {};
}
TestReport ScriptSystem::run_tests(const std::vector<std::string>& files, std::string_view nameFilter) {
    if (!impl_->initialized) {
        TestReport r;
        r.loadErrors.push_back({"", 0, 0, "script system is not initialized", "", ""});
        return r;
    }
    return impl_->run_tests(files, nameFilter);
}
const std::vector<ScriptError>& ScriptSystem::errors() const { return impl_->errors; }
void ScriptSystem::forget_logged_errors() { impl_->loggedKeys.clear(); }
void ScriptSystem::set_error_label(std::string label) { impl_->errorLabel = std::move(label); }
void ScriptSystem::clear_errors() {
    impl_->errors.clear();
    impl_->loggedKeys.clear();
}
std::vector<std::string> ScriptSystem::refresh_modules(bool force) {
    Impl& I = *impl_;
    std::vector<std::string> stale;
    if (!I.initialized) return stale;
    for (const std::string& f : I.everLoaded) {
        auto it = I.moduleMtime.find(f);
        if (force || it == I.moduleMtime.end() || it->second != fs::modified_time(f)) stale.push_back(f);
    }
    bool toolsAffected = false;
    for (const std::string& f : stale)
        for (const std::string& p : I.bump_module_versions(f)) {
            I.moduleMtime[p] = fs::modified_time(p);
            if (p.rfind("tools/", 0) == 0) toolsAffected = true;
        }
    // The trust answer is asked again at every scene load and script.reload (this function), so a change made elsewhere (the
    // dialog of another window, `factoria trust` or `factoria trust --forget` in another process) takes effect here: the tools are
    // loaded again when the answer is not the one they were loaded under, in either direction (trusted: the skipped tools load;
    // forgotten: the wide ones become stubs and the narrow ones get the {read, state} scope). The host's answer reads the trust
    // record and compares the project's files by (path, size, time), so asking again does not hash the project again.
    if (!I.inTestRun) I.trustCache.reset();  // a test run asked once when it started
    // Only when the tools were loaded under an answer: a project with no tools asks nothing here (the editor's answer also decides
    // what is held back from plugins, and a project with nothing to gate never asks).
    if (!toolsAffected && I.toolsLoadedTrusted && *I.toolsLoadedTrusted != I.project_trusted()) toolsAffected = true;
    clear_errors();                            // before reload_tools, which may record fresh errors
    if (toolsAffected) I.reload_tools(false);  // the answer above is the one to load under: the host is asked once
    return stale;
}
std::vector<std::string> ScriptSystem::reload_changed_modules() {
    Impl& I = *impl_;
    std::vector<std::string> stale;
    if (!I.initialized) return stale;
    for (const std::string& f : I.everLoaded) {
        auto it = I.moduleMtime.find(f);
        if (it == I.moduleMtime.end() || it->second != fs::modified_time(f)) stale.push_back(f);
    }
    for (const std::string& f : stale) {
        I.moduleMtime[f] = fs::modified_time(
            f);  // before the reload: a module that fails to load is not retried until it changes again
        I.reload_module(f);
    }
    return stale;
}
void ScriptSystem::reload_module(std::string_view modulePath) {
    if (impl_->initialized) impl_->reload_module(modulePath);
}
void ScriptSystem::reload_tools() {
    if (impl_->initialized) impl_->reload_tools();
}
void ScriptSystem::set_tools_changed_callback(std::function<void()> cb) { impl_->toolsChanged = std::move(cb); }

void ScriptSystem::set_storage_mode(StorageMode mode) {
    impl_->storage_drain();
    impl_->storageMeta.clear();
    impl_->storageMode = mode;
    impl_->storage = Json::object();
    impl_->storageLoaded = false;
    impl_->storageCorrupt = false;
    impl_->storageProblems.clear();
    impl_->storageProbes
        .clear();  // an answer in flight is for the old folder (the script ignores an answer nobody asked for)
    impl_->storageCounters.clear();
    impl_->storeCache.clear();
}
StorageMode ScriptSystem::storage_mode() const { return impl_->storageMode; }
void ScriptSystem::prepare_secret_store() { impl_->prepare_secret_store(); }
Json ScriptSystem::storage_list() { return impl_->storage_report(); }
Json ScriptSystem::storage_clear(const std::string& key, bool all) { return impl_->storage_clear_keys(key, all); }

std::vector<std::string> ScriptSystem::check_props(std::string_view modulePath, const Json& props) {
    if (!impl_->initialized) return {"script system is not initialized"};
    return impl_->check_props(std::string(modulePath), props);
}
std::vector<std::string> ScriptSystem::check_hooks(std::string_view modulePath) {
    if (!impl_->initialized) return {};
    return impl_->check_hooks(std::string(modulePath));
}

Json ScriptSystem::api_manifest() const { return impl_->api_manifest(); }
std::string ScriptSystem::typescript_declarations(const SinceFn& since) const {
    return impl_->typescript_declarations(since);
}
std::vector<std::string> ScriptSystem::script_api_keys() const { return impl_->script_api_keys(); }

double ScriptSystem::time_scale() const {
    return impl_->xrHold ? 0.0 : impl_->timeScale * impl_->host->world().feel().hit_stop_factor();
}

double ScriptSystem::user_time_scale() const { return impl_->xrHold ? 0.0 : impl_->timeScale; }
double ScriptSystem::take_time_scale() {
    impl_->end_suspend_pause();
    return std::exchange(impl_->timeScale, 1.0);
}
void ScriptSystem::set_user_time_scale(double scale) { impl_->timeScale = scale; }

bool ScriptSystem::system_reduce_motion() const {
    return impl_->host->window() ? system_accessibility().reduceMotion : impl_->testAccessibility.reduceMotion;
}

CalendarDate ScriptSystem::today() const { return impl_->date; }

TodayReading ScriptSystem::today(ClockSource source) {
    Impl& I = *impl_;
    std::filesystem::path saveFile;
    if (I.storageMode == StorageMode::Persistent && !fs::user_dir().empty()) saveFile = fs::user_dir() / "clock.json";
    return I.clock.read(source, I.date, saveFile);
}

void ScriptSystem::set_live_clock(std::function<ClockReading()> reader) { impl_->clock.set_live(std::move(reader)); }

void ScriptSystem::set_validator_time(std::function<ValidatorTimeReading()> reader) {
    impl_->clock.set_validator(std::move(reader));
}

std::string ScriptSystem::advance_clock(double seconds) {
    Impl& I = *impl_;
    if (!(seconds >= 0) || seconds > 3.0e9)  // also NaN
        return "game.advanceClock(seconds) expects a number of seconds from 0 to 3000000000, but got " +
               std::to_string(seconds) + ". To move the clock back, as a player who cheats would, use game.setDate().";
    const std::int64_t ms = std::int64_t(seconds * 1000.0 + 0.5);
    I.clock.test_advance(I.date, ms);
    set_clock_date(calendar_date_from_unix_ms(unix_ms_from_calendar_date(I.date) + ms, I.date.utcOffsetMinutes));
    return {};
}

void ScriptSystem::reboot_clock() { impl_->clock.test_reboot(impl_->date); }

void ScriptSystem::set_start_date(const CalendarDate& date) { impl_->startDate = impl_->date = date; }

std::string ScriptSystem::set_date(std::string_view iso, std::optional<int> utcOffsetMinutes) {
    auto parsed = parse_calendar_date(iso, "game.setDate:");
    if (!parsed.ok()) return parsed.error().message + ". " + parsed.error().hint;
    CalendarDate d = parsed.value();
    d.utcOffsetMinutes = utcOffsetMinutes ? *utcOffsetMinutes : impl_->date.utcOffsetMinutes;
    set_clock_date(d);
    return {};
}

void ScriptSystem::set_clock_date(const CalendarDate& now) {
    Impl& I = *impl_;
    const bool newDay = now.year != I.date.year || now.month != I.date.month ||
                        now.day != I.date.day;  // not a change of offset or time
    I.date = now;
    if (!newDay || !I.initialized) return;
    I.host->world().events().game.push_back(GameEvent{"app.dayChanged", Json::object(), kNullEntity});
    dispatch_events();
}

void ScriptSystem::report_tamper(std::string_view kind, std::string_view detail) {
    Impl& I = *impl_;
    if (kind == "secure") ++I.tamperSecure;
    if (!I.host) return;
    I.host->world().events().game.push_back(GameEvent{
        "app.tampered", Json::object({{"kind", std::string(kind)}, {"detail", std::string(detail)}}), kNullEntity});
}

void ScriptSystem::set_speed_verdict(bool suspected, double ratio, std::string_view voter) {
    Impl& I = *impl_;
    I.speedRatio = ratio;
    if (suspected == I.speedSuspected) return;
    I.speedSuspected = suspected;
    if (!suspected) return;
    if (I.host) {
        I.speedAt = Json::object(
            {{"frame", static_cast<std::uint64_t>(I.host->world().frame())}, {"time", I.host->world().time()}});
    }
    std::string detail = std::format("the clocks differ: steady/platform ratio {:.2f}", ratio);
    if (voter == "steady" || voter == "platform")
        detail += std::format(", the wall clock sides with the {} clock", voter);
    report_tamper("speed", detail);
    if (I.initialized) dispatch_events();
}

bool ScriptSystem::app_focused() const { return impl_->appFocused; }
bool ScriptSystem::app_suspended() const { return impl_->appSuspended; }

void ScriptSystem::app_event(AppLifecycle event) {
    Impl& I = *impl_;
    if (!I.initialized) return;
    auto send = [&](const char* name) {
        I.host->world().events().game.push_back(GameEvent{name, Json::object(), kNullEntity});
        dispatch_events();
    };
    // Suspending twice, or resuming a running app, changes nothing and sends nothing (platforms repeat these events).
    switch (event) {
        case AppLifecycle::Focus:
            if (I.appFocused) return;
            I.appFocused = true;
            send("app.focus");
            break;
        case AppLifecycle::Blur:
            if (!I.appFocused) return;
            I.appFocused = false;
            send("app.blur");
            break;
        case AppLifecycle::Suspend: {
            if (I.appSuspended) return;
            I.appSuspended = true;
            send(
                "app.suspend");  // first, so a script can open its own pause menu: that pause is then the one that stays
            I.storage_drain();  // a storage.setAsync still waiting is on disk before the app can be killed (or the web page hidden)
            I.service_call("serviceSuspend", {});  // sends the analytics events that wait
            const Json settings = I.host->project_settings();
            I.pause_for_suspend();
            if (!settings.is_object() || !settings.contains("pauseOnSuspend") ||
                !settings["pauseOnSuspend"].is_boolean() || settings["pauseOnSuspend"].get<bool>())
                I.host->audio().set_paused(true);
            break;
        }
        case AppLifecycle::Resume:
            if (!I.appSuspended) return;
            I.appSuspended = false;
            I.end_suspend_pause();
            I.host->audio().set_paused(false);
            send("app.resume");
            break;
    }
}

bool ScriptSystem::close_requested() {
    Impl& I = *impl_;
    if (!I.initialized) return true;
    I.quitCancelled = false;
    I.host->world().events().game.push_back(GameEvent{"app.quit", Json::object(), kNullEntity});
    dispatch_events();
    I.storage_drain();  // the quit handlers' storage.setAsync writes land before the web flushes the save folder
    const bool cancelled = I.quitCancelled;
    I.quitCancelled = false;
    if (cancelled) return false;
    // Not cancelled: the window closes, after the analytics events that wait were sent (a request in flight holds it, 3 s at most).
    if (I.quitDeferred) return false;
    if (I.begin_quit_flush()) {
        I.quitDeferred = true;
        I.quitWaited = 0.0;
        return false;
    }
    return true;
}

// Rounds of write, deliver and run that the app's end gives to chained awaited storage.setAsync calls (see app_ending).
constexpr int kEndStorageRounds = 16;

void ScriptSystem::app_ending() {
    Impl& I = *impl_;
    if (!I.initialized || I.appEnded) return;
    I.appEnded = true;
    if (!I.quitByGame) {  // game.quit() raises no "quit", on the desktop either
        I.quitCancelled = false;
        I.host->world().events().game.push_back(GameEvent{"app.quit", Json::object(), kNullEntity});
        dispatch_events();
        I.quitCancelled = false;  // too late: the system ends the app whatever the handlers say
    }
    // The analytics request for the events that wait starts now; nothing waits for it (the process ends within the system's
    // budget, so it may not reach the server).
    I.service_call("serviceQuit", {});
    I.run_jobs();  // the promise jobs the handlers left (a .then) run before the drain
    // An awaited storage.setAsync settles only when its write is delivered (dispatch_platform, one frame later in a game), so
    // the code after the await runs here: write, deliver, run what that woke, and again for the writes it started. A fixed
    // count of rounds, so a handler that writes forever cannot hold the end; the last drain leaves nothing unwritten.
    for (int round = 0; round < kEndStorageRounds; ++round) {
        I.storage_drain();
        if (!I.deliver_storage_done()) break;
    }
    I.storage_drain();  // every storage.setAsync write is on disk before the process ends
}

void ScriptSystem::reset_app_state() {
    Impl& I = *impl_;
    I.appFocused = true;
    I.appSuspended = false;
    I.pausedBySuspend = false;
    if (I.initialized) I.host->audio().set_paused(false);
    I.date = I.startDate;
    I.clock.reset_test();
}

Json ScriptSystem::stats() const {
    const auto& I = *impl_;
    Json j = Json::object();
    int alive = 0;
    for (const auto& b : I.behaviours)
        if (!b->dead && !JS_IsUndefined(b->instance.get())) ++alive;
    j["behaviours"] = alive;
    j["modulesLoaded"] = static_cast<int>(I.everLoaded.size());
    j["tools"] = static_cast<int>(I.tools.size());
    j["errors"] = static_cast<int>(I.errors.size());
    if (I.rt) {
        JSMemoryUsage mu;
        JS_ComputeMemoryUsage(I.rt, &mu);
        j["memoryBytes"] = static_cast<long long>(mu.memory_used_size);
        j["objects"] = static_cast<long long>(mu.obj_count);
        j["strings"] = static_cast<long long>(mu.str_count);
    }
    j["timeScale"] = I.timeScale;
    return j;
}

}  // namespace fa
