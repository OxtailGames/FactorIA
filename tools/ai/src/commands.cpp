#include "fa/ai/cli_agent.h"
#include "fa/ai/commands.h"

#include <algorithm>
#include <atomic>
#include <charconv>
#include <chrono>
#include <condition_variable>
#include <map>
#include <memory>
#include <mutex>
#include <optional>
#include <thread>

#include "asset_commands.h"
#include "fa/ai/image_provider.h"
#include "assets_review.h"
#include "vfx_review.h"
#include "review_build_to.h"
#include "review_fix_step.h"
#include "fa/ai/command_hooks.h"
#include "fa/ai/detect.h"
#include "fa/ai/extension_plan.h"
#include "fa/ai/mcp_client.h"
#include "fa/ai/memory.h"
#include "fa/ai/memory_consolidate.h"
#include "fa/ai/plugin_install.h"
#include "fa/ai/project_settings.h"
#include "fa/ai/retrospective.h"
#include "fa/ai/review.h"
#include "fa/ai/savers.h"
#include "fa/ai/skills.h"
#include "fa/ai/tool_catalog.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "feedback_review.h"
#include "settings_commands.h"
#include "util.h"

namespace fa::ai {

using namespace util;

namespace {

// Runs one session the way ai.run and ai.review do: its events go to the caller as MCP progress (when the call carries a
// progressToken: the reply can take many minutes and Claude Code aborts a call that stays silent for 300 s) and to the
// host's callbacks. Every event runs on this thread: the progress scope is this thread's.
SessionResult run_agent_session(CommandRegistry& registry, const AiConfig& cfg, SessionOptions so,
                                const AiRunInfo& info, const AiCommandOptions& opts) {
    so.mcpUrl = opts.mcpUrl;
    if (opts.onRunProcess)
        so.onProcessStart = [&opts, info](long long pid, const std::string&) { opts.onRunProcess(info, pid); };
    // Two ways to be cancelled: the host's flag (the editor's Stop) and the request's (an MCP client's
    // notifications/cancelled, installed by the MCP server: fa/core/command.h). The session watches one flag, so with both a
    // thread sets a merged one when either is set.
    const CancelFlag* request = command_cancel_flag();
    // Sets `merged` once either flag is set, until it is destroyed; the destructor stops and joins the thread on every way
    // out of this function (a callback or the session may throw). Declared before the session, so it outlives it.
    struct Merger {
        CancelFlag merged{false};
        std::mutex mu;
        std::condition_variable cv;
        bool done = false;
        std::thread thread;
        Merger(const CancelFlag* a, const CancelFlag* b)
            : thread([this, a, b] {
                  std::unique_lock<std::mutex> lock(mu);
                  while (!done) {
                      if (a->load() || b->load()) {
                          merged.store(true);
                          return;
                      }
                      cv.wait_for(lock, std::chrono::milliseconds(50));
                  }
              }) {}
        ~Merger() {
            {
                std::lock_guard<std::mutex> lock(mu);
                done = true;
            }
            cv.notify_all();
            thread.join();
        }
        Merger(const Merger&) = delete;
        Merger& operator=(const Merger&) = delete;
    };
    std::optional<Merger> merger;
    const CancelFlag* flag = opts.cancel;
    if (request && opts.cancel) {
        merger.emplace(request, opts.cancel);
        flag = &merger->merged;
    } else if (request) {
        flag = request;
    }
    AgentSession session(registry, cfg, so);
    session.set_event_handler([&opts, info](const AgentEvent& e) {
        if (opts.onEvent) opts.onEvent(e);
        if (opts.onRunEvent) opts.onRunEvent(info, e);
        const std::string what = describe_agent_event(e);
        if (!what.empty()) report_command_progress(info.role + (e.depth > 0 ? " > " : ": ") + what);
    });
    if (opts.providerFactory) session.set_provider_factory(opts.providerFactory);
    session.set_cancel_flag(flag);
    session.set_cancel_cause([&opts, request]() -> std::string {
        if (request && request->load()) return "client_cancelled";
        return opts.cancelCause ? opts.cancelCause() : std::string();
    });
    report_command_progress(info.role + ": starting");
    if (opts.onRunStart) opts.onRunStart(info);
    SessionResult r = session.run(info.task);
    merger.reset();  // the session no longer reads the merged flag
    if (opts.onRunEnd) opts.onRunEnd(info, r.ok, r.finalText, r.ok ? std::string() : r.error);
    return r;
}

AiRunInfo next_run_info(const std::string& role, const std::string& task) {
    static std::atomic<int> nextRun{1};
    AiRunInfo info;
    info.id = "run-" + std::to_string(nextRun.fetch_add(1));
    info.role = role;
    info.task = task;
    return info;
}

Json review_json(const Review& r, bool withText) {
    Json sub = Json::object();
    for (const auto& [k, v] : r.subScores) sub[k] = v;
    Json j = Json::object({{"id", r.id},
                           {"path", r.path},
                           {"role", r.role},
                           {"persona", r.persona},
                           {"time", r.time},
                           {"engineVersion", r.engineVersion},
                           {"gameVersion", r.gameVersion},
                           {"model", r.model},
                           {"score", r.score < 0 ? Json(nullptr) : Json(r.score)},
                           {"subScores", sub},
                           {"summary", r.summary}});
    if (r.pixelArt.is_object()) j["pixelArt"] = r.pixelArt;
    if (withText) j["text"] = r.text;
    return j;
}

}  // namespace

void register_test_asset_commands(CommandRegistry& registry, std::function<std::string()> projectDir) {
    if (registry.has("assets.provenance")) return;
    register_read_only_asset_commands(registry, std::move(projectDir));
}

void register_ai_commands(CommandRegistry& registry, AiCommandOptions options) {
    auto opts = std::make_shared<AiCommandOptions>(std::move(options));
    auto project_dir = [opts]() -> std::string {
        if (opts->projectDir) return opts->projectDir();
        return fs::project_root().string();
    };
    // The config of the open project: ai.json with the project's own settings applied (project_settings.h). A project without
    // a settings file gets exactly load_config().
    auto load = [opts, project_dir]() -> Result<AiConfig> {
        if (opts->loadConfig) return opts->loadConfig();
        return load_resolved_config(project_dir(), opts->aiConfigPath,
                                    opts->runtime.env ? opts->runtime.env : system_env());
    };

    {
        CommandInfo info;
        info.name = "ai.providers";
        info.category = "ai";
        info.summary = "List configured AI providers and roles, or diagnose which ones are usable (doctor).";
        info.description =
            "action \"list\" (default) shows providers and the role mapping from ~/.factoria/ai.json. action "
            "\"doctor\" "
            "also checks for CLIs (claude, codex, ant) and API keys (never printed). `assets` maps each kind of asset "
            "(image, sound, music, voice, model3d) to the provider that generates it (assets.generate_* commands). The "
            "list only "
            "reads the config; the doctor starts the CLIs to ask their version, so it needs the Process capability (a "
            "read-only "
            "caller gets capability_denied). Example: {\"action\":\"doctor\"}";
        info.inputSchema = Json::parse(R"({"type":"object","properties":{
            "action":{"type":"string","enum":["list","doctor"],"default":"list","description":"list or doctor."}},
            "additionalProperties":false})");
        info.readOnly = true;
        registry.add(std::move(info), [load, project_dir, opts](const Json& args) -> Json {
            auto cfg = load();
            if (!cfg) throw CommandError("invalid_config", cfg.error().message, cfg.error().hint);
            const bool doctor = str(args, "action", "list") == "doctor";
            // The listing only reads; doctor runs `<cli> --version` (a program). Declared {read} so a critic or `factoria mcp
            // --read-only` still gets the listing.
            if (doctor)
                require_capability(Capability::Process, "ai.providers",
                                   "running each CLI with --version (action \"doctor\")");
            if (doctor) {
                std::string dir = project_dir();
                if (!dir.empty())
                    for (const auto& w : scan_project_for_keys(dir, 500)) cfg->warnings.push_back(w);
            }
            DetectOptions dopt;
            dopt.probeVersions = doctor;
            auto status = detect_providers(*cfg, dopt);
            Json providers = Json::array();
            for (const auto& s : status) providers.push_back(s.to_json());
            Json roles = Json::object();
            for (const auto& [name, r] : cfg->roles) {
                roles[name] = Json::object(
                    {{"provider", r.provider}, {"model", r.model}, {"effort", r.effort}, {"enabled", r.enabled}});
                if (r.maxContextTokens > 0) roles[name]["maxContextTokens"] = r.maxContextTokens;
                if (r.toolGroups) roles[name]["toolGroups"] = *r.toolGroups;
            }
            Json assets = Json::object();
            for (const auto& [kind, r] : cfg->assets) {
                assets[kind] = Json::object({{"provider", r.provider}, {"model", r.model}, {"voice", r.voice}});
            }
            Json out = Json::object({{"configPath", cfg->sourcePath.empty() ? default_config_path() : cfg->sourcePath},
                                     {"configFound", !cfg->sourcePath.empty()},
                                     {"providers", providers},
                                     {"roles", roles},
                                     {"assets", assets},
                                     {"warnings", cfg->warnings}});
            Json toolServers = Json::array();
            for (const auto& t : tool_server_statuses(*cfg, opts->runtime.env)) toolServers.push_back(t.to_json());
            out["toolServers"] = toolServers;
            if (doctor) out["report"] = format_doctor_report(*cfg, status, opts->runtime.env, project_dir());
            return out;
        });
    }
    {
        CommandInfo info;
        info.name = "ai.tool_servers";
        info.category = "ai";
        info.summary = "List the external tool servers (MCP) the user configured in ai.json, and optionally test them.";
        info.description =
            "The user's \"mcpServers\" (docs/AI_PROVIDERS.md, External tools): services such as Scenario (game art) or "
            "local "
            "programs whose tools the AI may call. Each entry has name, type (http|stdio), target (URL without its "
            "query, or "
            "program), enabled, roles (who gets it), usesKey, keySource (where the key was found, never the key), "
            "problem (what "
            "is missing, \"\" when ready) and note. With test:true each enabled, ready server is contacted (initialize "
            "+ "
            "tools/list; no tool is called, nothing is spent) and gets `connected`, `server` (how it introduced "
            "itself), `tools` "
            "[{name, description}] or `error` + `hint`. Keys are never returned. `name` limits the call to one server. "
            "The plain list only reads the config; test:true starts programs and opens connections, so it needs the "
            "Process and "
            "Network capabilities (a read-only caller gets capability_denied). Example: "
            "{\"test\":true,\"name\":\"scenario\"}";
        info.inputSchema = Json::parse(R"({"type":"object","properties":{
            "test":{"type":"boolean","default":false,"description":"Connect to each server and list its tools."},
            "name":{"type":"string","description":"Only this server (a name from the list)."}},
            "additionalProperties":false})");
        info.readOnly = true;
        registry.add(std::move(info), [load, opts](const Json& args) -> Json {
            auto cfg = load();
            if (!cfg) throw CommandError("invalid_config", cfg.error().message, cfg.error().hint);
            const std::string only = str(args, "name");
            if (!only.empty() && !std::any_of(cfg->toolServers.begin(), cfg->toolServers.end(),
                                              [&](const ToolServer& s) { return s.name == only; })) {
                std::vector<std::string> known;
                for (const auto& s : cfg->toolServers) known.push_back(s.name);
                throw CommandError("unknown_tool_server", "No tool server named '" + only + "'",
                                   known.empty()
                                       ? "ai.json has no \"mcpServers\" yet (docs/AI_PROVIDERS.md, External tools)."
                                       : fa::did_you_mean(only, known));
            }
            const bool test = flag(args, "test", false);
            // The listing only reads; test:true starts a stdio server or contacts an address. Declared {read} so a critic or
            // `factoria mcp --read-only` still gets the listing.
            if (test) {
                require_capability(Capability::Process, "ai.tool_servers", "starting a stdio tool server (test:true)");
                require_capability(Capability::Network, "ai.tool_servers", "contacting a tool server (test:true)");
            }
            Json servers = Json::array();
            for (const auto& st : tool_server_statuses(*cfg, opts->runtime.env)) {
                if (!only.empty() && st.name != only) continue;
                const ToolServer* server = nullptr;
                for (const auto& s : cfg->toolServers)
                    if (s.name == st.name) server = &s;
                Json entry = st.to_json();
                entry["note"] = server->note;
                if (test) {
                    if (!st.enabled) {
                        entry["connected"] = false;
                        entry["error"] = "The server is turned off (enabled false).";
                    } else if (!st.problem.empty()) {
                        entry["connected"] = false;
                        entry["error"] = st.problem;
                    } else {
                        auto resolved = resolve_tool_server(*server, opts->runtime.env);
                        McpOptions mo;
                        mo.transport = opts->runtime.transport;
                        mo.cancel = opts->cancel;
                        auto client = McpClient::connect(*resolved, mo);
                        if (client) {
                            entry["connected"] = true;
                            entry["server"] = (*client)->server_description();
                            Json tools = Json::array();
                            for (const auto& t : (*client)->tools()) {
                                tools.push_back(Json::object({{"name", t.name}, {"description", t.description}}));
                            }
                            entry["tools"] = tools;
                        } else {
                            entry["connected"] = false;
                            entry["error"] = client.error().message;
                            if (!client.error().hint.empty()) entry["hint"] = client.error().hint;
                        }
                    }
                }
                servers.push_back(std::move(entry));
            }
            return Json::object({{"servers", servers}, {"configured", cfg->toolServers.size()}});
        });
    }
    {
        CommandInfo info;
        info.name = "ai.extensions";
        info.category = "ai";
        info.summary =
            "Show the extensions (plugins, skills, hooks) AI runs load, per role, and what stops one from loading.";
        info.description =
            "The user's \"extensions\" in ai.json plus the project's .factoria/extensions.json "
            "(docs/AI_PROVIDERS.md, Extensions). Returns {inheritUserPlugins, projectFile:{path, exists, "
            "hash, trusted, error}, entries:[{kind plugin|skill|hooks, name, source user|project, enabled, "
            "roles, target (the folder it resolves to), problem + fix when it cannot load, trusted for a "
            "project's plugin or hooks}], roles:{<role>:{provider, providerKind, receives:[{kind, name, "
            "source}], skipped:[{kind, name, source, reason, fix}], notes, userPluginsOff, "
            "projectSettingsSkipped}}, claudeSettings:{files:[{path, exists, needsTrust, grants (what in the "
            "file runs a program or widens what the AI may do: hooks, enabledPlugins, statusLine, env, "
            "permissions.allow, defaultMode...)}], needsTrust, trusted, loadedByClaudeCode, message + fix "
            "when a file needs trust and the project is not trusted: Claude Code then runs without them}, "
            "denyRules:[{file, rule, tool, fix}] (rules in the project's .claude/settings*.json that remove "
            "FactorIA's own tools from Claude Code), scope}. Example: {\"role\":\"worker\"}" FA_COMMAND_DETAILS
            "Claude Code uses plugins, skills and hooks; Codex uses skills only; a generic CLI uses plugins "
            "and hooks when its argv has {plugin_dirs} / {settings}; the API providers (anthropic, "
            "openai-compatible) use skills and hooks in FactorIA's own loop, not plugins. A plugin or hook "
            "that comes from a project loads only after the USER trusts the project in the editor (AI "
            "settings > Extensions); no command can grant that. Read-only.";
        info.inputSchema = Json::parse(R"({"type":"object","properties":{
            "role":{"type":"string","description":"Only this role (orchestrator, worker, fast, artist, audio, artCritic, reviewer). Omit for all."}},
            "additionalProperties":false})");
        info.readOnly = true;
        registry.add(std::move(info), [load, project_dir, opts](const Json& args) -> Json {
            auto cfg = load();
            if (!cfg) throw CommandError("invalid_config", cfg.error().message, cfg.error().hint);
            const std::string role = str(args, "role");
            if (!role.empty() && !is_known_role(role)) {
                const std::vector<std::string> names(std::begin(kAllRoles), std::end(kAllRoles));
                throw CommandError("unknown_role", "No role named '" + role + "'", fa::did_you_mean(role, names));
            }
            ExtensionContext ctx = make_extension_context(*cfg, project_dir(), opts->runtime.env);
            Json out = extensions_report(*cfg, ctx, role);
            out["configPath"] = cfg->sourcePath.empty()
                                    ? default_config_path(opts->runtime.env ? opts->runtime.env : system_env())
                                    : cfg->sourcePath;
            return out;
        });
    }
    {
        SkillsCommandOptions so;
        so.loadConfig = load;
        so.projectDir = project_dir;
        so.env = opts->runtime.env;
        register_skills_commands(registry, std::move(so));
    }
    {
        CommandInfo info;
        info.name = "ai.hooks";
        info.category = "ai";
        info.summary =
            "List the hooks (programs and JavaScript modules run on events) and the recent runs of every hook.";
        info.description =
            "The \"hooks\" entries of `extensions` in ai.json and the project's .factoria/extensions.json "
            "(docs/HOOKS.md). Returns "
            "{entries:[{name, source user|project, enabled, roles, runsProgram, trusted (a project's entry that starts "
            "a program), "
            "events:{<Event>:[{matcher, handlers:[{type command|js|http|prompt|agent, target (the command, the module "
            "or the url), "
            "timeout?, runsHere}]}]}, problem + fix when it cannot be used}], events (the events FactorIA runs: "
            "SessionStart, "
            "UserPromptSubmit, PreToolUse, PostToolUse, PostToolUseFailure, Stop, SessionEnd, and beforeCommand / "
            "afterCommand around "
            "every command of the registry; a call refused with capability_denied is not hooked), "
            "defaultTimeoutSeconds, notRun (handlers only Claude Code runs), "
            "recentRuns:[{event, matched, extension, source, type, target, startedMs, ms, exitCode, timedOut, failed, "
            "error, decision, "
            "reason, output, stderr}] (this process's last runs, newest last)}. Read-only. Example: {\"recent\":20}";
        info.inputSchema = Json::parse(R"({"type":"object","properties":{
            "role":{"type":"string","description":"Only the entries this role loads (orchestrator, worker, fast, artist, audio, artCritic, reviewer). Omit for all."},
            "recent":{"type":"integer","minimum":0,"maximum":300,"default":50,"description":"How many recent runs to include."}},
            "additionalProperties":false})");
        info.readOnly = true;
        registry.add(std::move(info), [load, project_dir, opts](const Json& args) -> Json {
            auto cfg = load();
            if (!cfg) throw CommandError("invalid_config", cfg.error().message, cfg.error().hint);
            const std::string role = str(args, "role");
            if (!role.empty() && !is_known_role(role)) {
                const std::vector<std::string> names(std::begin(kAllRoles), std::end(kAllRoles));
                throw CommandError("unknown_role", "No role named '" + role + "'", fa::did_you_mean(role, names));
            }
            ExtensionContext ctx = make_extension_context(*cfg, project_dir(), opts->runtime.env);
            return hooks_report(*cfg, ctx, role,
                                args.contains("recent") ? static_cast<std::size_t>(num(args, "recent")) : 50);
        });
    }
    {
        CommandInfo info;
        info.name = "ai.hooks_test";
        info.category = "ai";
        info.summary = "Run the configured hooks of one event with a sample input and show what they decide.";
        info.description =
            "Try a hook before relying on it: runs the handlers configured for `event` whose matcher fits `match` with "
            "`input` as the "
            "event's JSON (the common fields session_id, cwd, hook_event_name... are added), exactly as the AI loop or "
            "the registry "
            "would. The handlers REALLY run (a program does what it does). Returns {event, matched, groups, "
            "outcome:{blocked, reason, "
            "blockedBy, stop, stopReason, context, feedback, systemMessages, allowed, updatedInput?, failed, "
            "runs:[{...exitCode, ms, "
            "decision, reason, output, stderr, failed, error}]}, skipped, note?}. `match` is what the matcher is "
            "compared with: the tool "
            "name (PreToolUse, PostToolUse, PostToolUseFailure), the command name (beforeCommand, afterCommand), the "
            "source of "
            "SessionStart or the reason of SessionEnd. A project's hooks that start a program run only after the user "
            "trusts the "
            "project in the editor. Example: "
            "{\"event\":\"PreToolUse\",\"match\":\"scene_spawn\",\"input\":{\"tool_name\":\"scene_spawn\","
            "\"tool_input\":{\"name\":\"Coin\"}}}";
        info.inputSchema = Json::parse(R"({"type":"object","properties":{
            "event":{"type":"string","description":"SessionStart, UserPromptSubmit, PreToolUse, PostToolUse, PostToolUseFailure, Stop, SessionEnd, beforeCommand or afterCommand."},
            "match":{"type":"string","default":"","description":"What the matcher is compared with (tool name, command name, source). Omit for events without a matcher."},
            "input":{"type":"object","default":{},"description":"The event's own fields, e.g. {tool_name, tool_input} for PreToolUse, {command, args} for beforeCommand, {prompt} for UserPromptSubmit."},
            "role":{"type":"string","default":"orchestrator","description":"Whose entries count for the AI events (the engine's command events use every role's)."}},
            "required":["event"],"additionalProperties":false})");
        registry.add(std::move(info), [load, project_dir, opts](const Json& args) -> Json {
            auto cfg = load();
            if (!cfg) throw CommandError("invalid_config", cfg.error().message, cfg.error().hint);
            const std::string name = str(args, "event");
            const auto event = parse_hook_event(name);
            if (!event) {
                throw CommandError("unknown_event", "No hook event named '" + name + "' that FactorIA runs",
                                   fa::did_you_mean(name, engine_hook_event_names()) +
                                       " Events: " + fa::join(engine_hook_event_names(), ", ") + ".");
            }
            const Json* in = child(args, "input");
            ExtensionContext ctx = make_extension_context(*cfg, project_dir(), opts->runtime.env);
            auto out = test_hooks(*cfg, ctx, *event, str(args, "match"), in ? *in : Json::object(),
                                  str(args, "role", kRoleOrchestrator), opts->cancel);
            if (!out) throw CommandError("unknown_role", out.error().message, out.error().hint);
            return *out;
        });
    }
    {
        CommandInfo info;
        info.name = "ai.savers";
        info.category = "ai";
        info.summary = "Show the engine's token savers (loop guard, learned tool groups, project facts), what this "
                       "project's runs learned and the proposals waiting for an answer.";
        info.description =
            "The engine has these savers, each with a switch in ai.json \"savers\" and in the editor's Settings > "
            "AI > Token savers (docs/AI_PROVIDERS.md, Token savers): the loop guard, learned tool groups and project "
            "facts of the built-in agent loop (the "
            "API providers) and the retrospective after a long run (ai.retrospective). Returns {switches:{loopGuard, "
            "loopGuardJudge, learnedToolGroups, "
            "projectFacts, retrospective, retrospectiveSteps, retrospectiveCostUsd}, "
            "thresholds, projectFile:{path, exists} (.factoria/ai/savers.json), runs:{<role>:n}, "
            "groups:{<role>:{<group>:{runs, commands:{<command>:n}, "
            "status accepted|declined|\"\"}}} (the commands the runs loaded from the tool catalog), "
            "acceptedGroups:{<role>:[group]}, "
            "facts:{<id>:{runs, status, line}}, proposals:{toolGroups:[{role, group, runs, commands, "
            "definitionBytes}], facts:[{id, command, "
            "code, runs, line}]}}. A proposal changes nothing until it is accepted with ai.saver_group or "
            "ai.saver_fact; nothing is ever denied. "
            "Read-only. Example: {}";
        info.inputSchema = Json::parse(R"({"type":"object","properties":{},"additionalProperties":false})");
        info.readOnly = true;
        registry.add(std::move(info), [load, project_dir, &registry](const Json&) -> Json {
            auto cfg = load();
            if (!cfg) throw CommandError("invalid_config", cfg.error().message, cfg.error().hint);
            return savers_report(*cfg, registry, project_dir());
        });
    }
    {
        CommandInfo info;
        info.name = "ai.saver_group";
        info.category = "ai";
        info.summary =
            "Accept or decline a proposed tool group for this project (loaded in full up front from the next run).";
        info.description = "The runs of a project count the commands they load from the tool catalog (ai.savers shows "
                           "the counts and proposals). Accept: from the "
                           "next run on, `role` loads the commands of `group` (a command category such as assets or "
                           "anim) in full besides its own toolGroups, in "
                           "this project only (kept in .factoria/ai/savers.json; ai.json is not changed). Decline: the "
                           "group is not proposed again. Forget: undecided "
                           "again. Nothing is ever denied: a command outside the loaded groups stays reachable through "
                           "the catalog. Returns {role, group, status, "
                           "note}. Example: {\"role\":\"worker\",\"group\":\"assets\",\"answer\":\"accept\"}";
        info.inputSchema = Json::parse(R"({"type":"object","properties":{
            "role":{"type":"string","description":"The role that gets the group: orchestrator, worker, fast, artist, audio, artCritic or reviewer."},
            "group":{"type":"string","description":"A command category (the part of a command name before the dot, e.g. assets)."},
            "answer":{"type":"string","enum":["accept","decline","forget"],"description":"accept, decline or forget (back to undecided)."}},
            "required":["role","group","answer"],"additionalProperties":false})");
        info.readOnly = false;
        registry.add(std::move(info), [project_dir, &registry](const Json& args) -> Json {
            const auto answer = parse_saver_answer(str(args, "answer"));
            if (!answer)
                throw CommandError("invalid_arguments", "answer must be accept, decline or forget",
                                   "Example: {\"role\":\"worker\",\"group\":\"assets\",\"answer\":\"accept\"}");
            auto r = answer_tool_group(registry, project_dir(), str(args, "role"), str(args, "group"), *answer);
            if (!r) throw CommandError("saver_failed", r.error().message, r.error().hint);
            return *r;
        });
    }
    {
        CommandInfo info;
        info.name = "ai.saver_fact";
        info.category = "ai";
        info.summary = "Accept or decline a proposed project fact: one line added to the project's AGENTS.md.";
        info.description =
            "A command that failed with the same error code in several runs until a later call of it worked proposes "
            "one line for AGENTS.md "
            "(ai.savers lists them with their id). Accept appends the line under \"## Project facts\" in the project's "
            "AGENTS.md (created when "
            "missing); `line` replaces the proposed line. Nothing is written before an accept. Decline: not proposed "
            "again. Forget: undecided "
            "again (the line is not removed from AGENTS.md). Returns {id, status, written?, file?}. Example: "
            "{\"id\":\"scene.load:not_found\",\"answer\":\"accept\"}";
        info.inputSchema = Json::parse(R"({"type":"object","properties":{
            "id":{"type":"string","description":"The fact's id as ai.savers shows it: command:code."},
            "answer":{"type":"string","enum":["accept","decline","forget"],"description":"accept (write it), decline or forget (back to undecided)."},
            "line":{"type":"string","description":"With accept: the line to write instead of the proposed one."}},
            "required":["id","answer"],"additionalProperties":false})");
        info.readOnly = false;
        registry.add(std::move(info), [project_dir](const Json& args) -> Json {
            const auto answer = parse_saver_answer(str(args, "answer"));
            if (!answer)
                throw CommandError("invalid_arguments", "answer must be accept, decline or forget",
                                   "Example: {\"id\":\"scene.load:not_found\",\"answer\":\"accept\"}");
            auto r = answer_fact(project_dir(), str(args, "id"), *answer, str(args, "line"));
            if (!r) throw CommandError("saver_failed", r.error().message, r.error().hint);
            return *r;
        });
    }
    {
        CommandInfo info;
        info.name = "ai.memory";
        info.category = "ai";
        info.summary = "List the project memory: the facts, decisions and preferences the AI keeps about this project.";
        info.description =
            "The AI keeps short entries about THIS project between chats in .factoria/ai/memory.json (gitignored; "
            "docs/AI_PROVIDERS_EXTENSIONS.md, Project memory). The newest entries are in the system prompt of the "
            "editor AI; this lists them all. Returns {entries:[{id, kind fact|decision|preference, text, links:[id], "
            "source user|ai|savers, created, lastSeen}], count, total}, newest lastSeen first. With deleted:true it "
            "lists "
            "the entries that were deleted lately (the last 200, newest deletion first) instead, each with deletedAt "
            "and "
            "reason; ai.memory_set {restore:id} brings one back. A memory file that cannot be read is an error with "
            "the "
            "JSON pointer of the problem; this command only reads and leaves the file where it is (the next "
            "ai.memory_set "
            "moves it aside as memory.json.broken and starts empty). Read-only. Example: "
            "{\"kind\":\"decision\",\"query\":\"palette\",\"limit\":10}";
        info.inputSchema = Json::parse(R"({"type":"object","properties":{
            "kind":{"type":"string","enum":["fact","decision","preference"],"description":"Only entries of this kind."},
            "query":{"type":"string","description":"Only entries whose text contains this (case-insensitive)."},
            "limit":{"type":"integer","minimum":1,"description":"At most this many entries (default: all)."},
            "deleted":{"type":"boolean","default":false,"description":"List the deleted entries (what ai.memory_set restore can bring back) instead of the live ones."}},
            "additionalProperties":false})");
        info.readOnly = true;
        registry.add(std::move(info), [project_dir](const Json& args) -> Json {
            double limit = num(args, "limit", 0);
            limit = std::clamp(limit, 0.0, 100000.0);
            if (flag(args, "deleted", false)) {
                auto d = memory_deleted(project_dir());
                if (!d) throw CommandError("memory_failed", d.error().message, d.error().hint);
                Json entries = Json::array();
                for (const MemoryDeleted& m : *d) {
                    if (limit > 0 && entries.size() >= static_cast<std::size_t>(limit)) break;
                    Json j = memory_entry_json(m.entry);
                    j["deletedAt"] = m.deletedAt;
                    j["reason"] = m.reason;
                    entries.push_back(std::move(j));
                }
                return Json::object({{"entries", entries}, {"count", entries.size()}, {"total", d->size()}});
            }
            std::size_t total = 0;
            auto r = memory_list(project_dir(), str(args, "kind"), str(args, "query"), static_cast<std::size_t>(limit),
                                 &total);
            if (!r)
                throw CommandError(str(args, "kind").empty() ? "memory_failed" : "invalid_arguments", r.error().message,
                                   r.error().hint);
            Json entries = Json::array();
            for (const MemoryEntry& e : *r) entries.push_back(memory_entry_json(e));
            return Json::object({{"entries", std::move(entries)}, {"count", r->size()}, {"total", total}});
        });
    }
    {
        CommandInfo info;
        info.name = "ai.memory_set";
        info.category = "ai";
        info.summary = "Remember a fact, decision or preference about this project, edit an entry of the memory, or "
                       "restore a deleted one.";
        info.description =
            "Adds an entry to the project memory (.factoria/ai/memory.json), or edits the one with `id`. Use it when "
            "the user states a decision or a preference that later chats should know (\"always use the pixel font\"), "
            "one short statement per entry. Text inside <private>...</private> (any letter case, spaces allowed inside "
            "the "
            "brackets) is cut out before anything is stored; "
            "a text that is only private stores nothing (stored:false). At most 1000 bytes of text and 500 entries. "
            "`links` are ids of related entries; an unknown id is an error with a did-you-mean. An edit WITHOUT "
            "`links` "
            "keeps the entry's links; `links:[]` clears them. `source` says who spoke: when an AI calls this command "
            "(an agent "
            "session, the editor's MCP endpoint, a CLI agent) the stored source is always `ai`, whatever is passed; "
            "`user` "
            "is only kept when the user's own call (the editor's Memory page, `factoria call`) passes it. "
            "`restore:id` brings back an entry that ai.memory_delete or the consolidation removed (ai.memory with "
            "deleted:true lists them); it needs no other field and the links other entries had to it do not come back. "
            "Returns {stored, id, created, privateRemoved, entry, note}. Example: "
            "{\"kind\":\"preference\",\"text\":\"Menus use the pixel "
            "font at 16 px\"}";
        info.inputSchema = Json::parse(R"({"type":"object","properties":{
            "id":{"type":"string","description":"Edit this entry (an id from ai.memory). Leave out to add a new one."},
            "kind":{"type":"string","enum":["fact","decision","preference"],"description":"fact: true about the project; decision: the user chose it; preference: how the user likes things done. Required unless restore is given."},
            "text":{"type":"string","description":"The statement, at most 1000 bytes. <private>...</private> spans are removed. Required unless restore is given."},
            "links":{"type":"array","items":{"type":"string"},"description":"Ids of related entries. Left out on an edit: the links stay. []: no links."},
            "source":{"type":"string","enum":["user","ai"],"description":"Who said it (default ai; an edit keeps the entry's source). An AI caller always gets ai."},
            "restore":{"type":"string","description":"The id of a deleted entry to bring back (ai.memory with deleted:true lists them). No other field is used."}},
            "additionalProperties":false})");
        info.readOnly = false;
        registry.add(std::move(info), [project_dir](const Json& args) -> Json {
            if (const std::string restore = str(args, "restore"); !restore.empty()) {
                auto r = memory_restore(project_dir(), restore);
                if (!r) throw CommandError("memory_failed", r.error().message, r.error().hint);
                return Json::object({{"stored", true},
                                     {"id", r->entry.id},
                                     {"created", true},
                                     {"privateRemoved", false},
                                     {"entry", memory_entry_json(r->entry)},
                                     {"note", "Restored."}});
            }
            if (str(args, "kind").empty() || !args.contains("text"))
                throw CommandError("invalid_arguments",
                                   "ai.memory_set needs `kind` and `text` (or `restore` with a deleted id)",
                                   "Example: {\"kind\":\"decision\",\"text\":\"Ten levels, no more\"}");
            MemoryEntry in;
            in.id = str(args, "id");
            in.kind = str(args, "kind");
            in.text = str(args, "text");
            in.source = str(args, "source");
            // Only the user's own call may sign as the user: an AI (agent session, MCP endpoint, CLI agent) is always `ai`.
            if (command_caller() != CommandCaller::User) in.source = kMemorySourceAi;
            bool setLinks = false;
            if (const Json* links = child(args, "links"); links && links->is_array()) {
                setLinks = true;
                for (const Json& l : *links)
                    if (l.is_string()) in.links.push_back(l.get<std::string>());
            }
            auto r = memory_upsert(project_dir(), std::move(in), setLinks);
            if (!r) throw CommandError("memory_failed", r.error().message, r.error().hint);
            Json out = Json::object({{"stored", r->stored}, {"privateRemoved", r->privateRemoved}});
            if (!r->stored) {
                out["id"] = "";
                out["created"] = false;
                out["note"] = "Nothing was stored: the text was empty or only <private> text.";
                return out;
            }
            out["id"] = r->entry.id;
            out["created"] = r->created;
            out["entry"] = memory_entry_json(r->entry);
            out["note"] = r->privateRemoved ? "Stored without the <private> text." : "Stored.";
            return out;
        });
    }
    {
        CommandInfo info;
        info.name = "ai.memory_delete";
        info.category = "ai";
        info.summary = "Delete an entry of the project memory (and the links to it); it can be restored.";
        info.description =
            "Removes the entry `id` from .factoria/ai/memory.json and the links other entries had to it. The entry is "
            "kept "
            "in the file's list of deleted entries (the last 200): ai.memory with deleted:true lists them and "
            "ai.memory_set {restore:id} brings one back. An unknown id is an error with a did-you-mean. Returns "
            "{id, deleted, restorable}. Example: {\"id\":\"mem-3\"}";
        info.inputSchema = Json::parse(R"({"type":"object","properties":{
            "id":{"type":"string","description":"The entry's id, as ai.memory shows it."}},
            "required":["id"],"additionalProperties":false})");
        info.readOnly = false;
        registry.add(std::move(info), [project_dir](const Json& args) -> Json {
            const std::string id = str(args, "id");
            auto r = memory_remove(project_dir(), id);
            if (!r) throw CommandError("memory_failed", r.error().message, r.error().hint);
            return Json::object({{"id", id}, {"deleted", true}, {"restorable", true}});
        });
    }
    {
        CommandInfo info;
        info.name = "ai.memory_consolidate";
        info.category = "ai";
        info.summary =
            "Tidy the project memory: merge duplicates, drop facts about things that are gone, link related entries.";
        info.description =
            "One pass over .factoria/ai/memory.json. Rules, no model: entries of the same kind and source with the "
            "same text, or one inside the other as whole words, are merged (the older id stays; what a merge removes "
            "or rewrites is kept as deleted \"merged into mem-N\", restorable); a FACT that names a project file or "
            "command that is gone is dropped (skipped, with a note, when there is no factoria.json or most files are "
            "missing); entries naming the same file, command or `entity` are linked. With model:true (default) and "
            "an AI role, a text model also proposes merges and links, checked against the store (an invented or "
            "unseen id, or removing a user entry, is ignored and listed in `ignored`; a user's text never changes). "
            "The five newest old files are kept (memory.json.bak, .bak.1 ...). dryRun:true writes nothing. It also "
            "runs by itself every `memory.consolidateEveryRuns` finished runs (rules only unless "
            "`memory.consolidateWithModel`); agents do not get it (tokens). Returns {dryRun, changed, backup, "
            "merged, dropped, linked, ignored, notes, counts, modelUsed, modelNote, model, summary}. Example: "
            "{\"dryRun\":true}. Details: docs/ai-providers/AI_PROVIDERS_EXTENSIONS.md, \"Consolidating the memory\".";
        info.inputSchema = Json::parse(R"({"type":"object","properties":{
            "dryRun":{"type":"boolean","default":false,"description":"Only report what would change: no file is written, no backup."},
            "model":{"type":"boolean","default":true,"description":"Also ask a text model for merges and links when an AI role can be reached. false: the rules only (free)."}},
            "additionalProperties":false})");
        info.readOnly = false;
        registry.add(std::move(info), [load, opts, project_dir, &registry](const Json& args) -> Json {
            auto cfg = load();
            if (!cfg) throw CommandError("invalid_config", cfg.error().message, cfg.error().hint);
            const std::string dir = project_dir();
            if (dir.empty())
                throw CommandError("no_project", "Consolidating the memory needs a project",
                                   "Open a project (or pass --project).");
            ConsolidateOptions co;
            co.dryRun = flag(args, "dryRun", false);
            co.useModel = flag(args, "model", true);
            co.text.providerFactory = opts->providerFactory;
            co.text.runtime = opts->runtime;
            co.text.cancel = opts->cancel;
            auto r = memory_consolidate(dir, *cfg, registry, co);
            if (!r) throw CommandError("memory_failed", r.error().message, r.error().hint);
            return r->to_json();
        });
    }
    {
        CommandInfo info;
        info.name = "ai.plugin_install";
        info.category = "ai";
        info.summary = "Install a Claude Code marketplace plugin (the user's action) and add it to ai.json extensions.";
        info.description =
            "Runs the Claude Code CLI's own commands with the executable of the claude-code provider: `claude plugin "
            "marketplace add "
            "<marketplace>`, then `claude plugin install <plugin> --scope user`; a step already done (the marketplace "
            "listed by `claude plugin "
            "marketplace list`, the plugin installed for the user by `claude plugin list`; an install for one folder "
            "does not count) is skipped. Then adds a plugin entry name@marketplace to the user's ai.json "
            "\"extensions\" (the other keys stay), with `roles`. It installs software, so only the USER starts it (the "
            "editor's Settings > AI > "
            "Token savers > Add TokenEconomizer, or the CLI); the built-in agent and the MCP server never offer it. "
            "`preset` \"tokeneconomizer\" "
            "fills marketplace microsoft/TokenEconomizer, plugin tokeneconomizer@tokeneconomizer and requiresPython "
            "3.10 (checks python3 / "
            "python before installing). `dryRun` returns what it would do. Returns {ok, dryRun, provider, command, "
            "marketplace, plugin, "
            "python:{required, command, version, ok, message}, steps:[{id marketplace|plugin|entry, command, needed, "
            "status "
            "would_run|not_needed|done|skipped|failed, detail}], entry:{name, added, present, path}, message}. "
            "Failures name the step, what "
            "the CLI said and how to fix it. Example: {\"preset\":\"tokeneconomizer\",\"dryRun\":true}";
        info.inputSchema = Json::parse(R"({"type":"object","properties":{
            "preset":{"type":"string","enum":["tokeneconomizer"],"description":"A known plugin: fills marketplace, plugin and requiresPython (your own values win)."},
            "marketplace":{"type":"string","description":"What `claude plugin marketplace add` takes: owner/repo of GitHub, a git URL or a path."},
            "plugin":{"type":"string","description":"name@marketplace, as `claude plugin install` takes it."},
            "roles":{"type":"array","items":{"type":"string"},"description":"Roles that load the entry (default: orchestrator, worker, fast, artist, audio)."},
            "name":{"type":"string","description":"The entry's name in ai.json (default: the plugin's name)."},
            "note":{"type":"string","description":"The entry's note."},
            "requiresPython":{"type":"string","description":"Minimum Python version the plugin needs, e.g. 3.10. Checked before installing."},
            "dryRun":{"type":"boolean","description":"Report the commands and whether each is needed; install nothing."}},
            "additionalProperties":false})");
        info.readOnly = false;
        registry.add(std::move(info), [opts](const Json& args) -> Json {
            // It writes the entry into ai.json: it starts from the user's file, not from what this project switched on or off.
            auto cfg = opts->loadConfig ? opts->loadConfig() : load_config();
            if (!cfg) throw CommandError("invalid_config", cfg.error().message, cfg.error().hint);
            PluginInstallRequest req;
            if (const std::string preset = str(args, "preset"); !preset.empty()) {
                if (preset != "tokeneconomizer")
                    throw CommandError("unknown_preset", "No preset named '" + preset + "'",
                                       "The only preset is tokeneconomizer; or give marketplace and plugin.");
                req = token_economizer_request();
            }
            if (!str(args, "marketplace").empty()) req.marketplace = str(args, "marketplace");
            if (!str(args, "plugin").empty()) req.plugin = str(args, "plugin");
            if (!str(args, "name").empty()) req.entryName = str(args, "name");
            if (!str(args, "note").empty()) req.note = str(args, "note");
            if (!str(args, "requiresPython").empty()) req.requiresPython = str(args, "requiresPython");
            if (const Json* roles = child(args, "roles"); roles && roles->is_array()) {
                for (const Json& r : *roles) {
                    if (r.is_string()) req.roles.push_back(r.get<std::string>());
                }
            }
            req.dryRun = flag(args, "dryRun");
            PluginInstallHooks hooks;
            hooks.onStep = [](const Json& step) {
                const std::string status = str(step, "status");
                if (status == "running") report_command_progress(str(step, "detail"));
            };
            auto r = plugin_install(*cfg, req, hooks);
            if (!r) throw CommandError("plugin_install_failed", r.error().message, r.error().hint);
            return *r;
        });
    }
    {
        CommandInfo info;
        info.name = "ai.models";
        info.category = "ai";
        info.summary = "List the models each AI provider offers (the values for roles.<role>.model).";
        info.description =
            "Asks the providers themselves, so newly released models show up: Claude Code through its CLI (aliases "
            "such as "
            "opus first, then full names; no model call, no usage), the Anthropic API and OpenAI-compatible APIs "
            "through "
            "GET /models. Codex and generic CLIs cannot list their models: their entry has an error. Without "
            "`provider` "
            "it lists every provider that ai.providers reports available; one provider's failure is in its own entry "
            "(error, hint) and does not fail the call. Returns {providers:[{name, models:[{id, name, description, "
            "resolved}], "
            "error?, hint?}]}: id is the value for roles.<role>.model, name the display name (empty when the provider "
            "gives "
            "none), description one line, resolved the model an alias stands for (empty for a full name). "
            "Example: {\"provider\":\"claude-code\"}";
        info.inputSchema = Json::parse(R"({"type":"object","properties":{
            "provider":{"type":"string","description":"Only this provider (a name from ai.providers). Omit for every available one."}},
            "additionalProperties":false})");
        info.readOnly = true;
        registry.add(std::move(info), [load, opts](const Json& args) -> Json {
            auto cfg = load();
            if (!cfg) throw CommandError("invalid_config", cfg.error().message, cfg.error().hint);
            std::vector<std::string> names;
            if (const std::string only = str(args, "provider"); !only.empty()) {
                if (!cfg->provider(only)) {
                    std::vector<std::string> known;
                    for (const auto& [name, _] : cfg->providers) known.push_back(name);
                    throw CommandError("unknown_provider", "No provider named '" + only + "'",
                                       fa::did_you_mean(only, known));
                }
                names.push_back(only);
            } else {
                DetectOptions dopt;
                dopt.probeVersions = false;
                dopt.env = opts->runtime.env;
                for (const auto& s : detect_providers(*cfg, dopt)) {
                    if (s.available && !is_asset_only_kind(cfg->provider(s.name)->kind)) names.push_back(s.name);
                }
            }
            Json providers = Json::array();
            for (const auto& name : names) {
                Json entry = Json::object({{"name", name}, {"models", Json::array()}});
                if (auto models = list_models(*cfg->provider(name), opts->runtime)) {
                    for (const ModelInfo& m : *models) {
                        entry["models"].push_back(Json::object({{"id", m.id},
                                                                {"name", m.name},
                                                                {"description", m.description},
                                                                {"resolved", m.resolved}}));
                    }
                } else {
                    entry["error"] = models.error().message;
                    if (!models.error().hint.empty()) entry["hint"] = models.error().hint;
                }
                providers.push_back(std::move(entry));
            }
            return Json::object({{"providers", providers}});
        });
    }
    {
        CommandInfo info;
        info.name = "ai.run";
        info.category = "ai";
        info.summary = "Run an AI agent on a task in the current project (blocks until it finishes).";
        info.description =
            "Uses the provider/model mapped to `role` in ~/.factoria/ai.json with this project's AI settings laid over "
            "it (the "
            "project's .factoria/ai/settings.json, once the user accepted it; ai.settings.get says what the project "
            "runs with) "
            "(default role orchestrator). CLI providers "
            "(claude-code, codex) run their own loop with the FactorIA MCP server attached; API providers run the "
            "built-in "
            "tool loop. An orchestrator that is itself a CLI agent delegates with this tool: role \"worker\" (code), "
            "\"fast\" (small edits), \"artist\" (all the art) or \"audio\" (all the sound) and a self-contained task; "
            "the "
            "result's finalText is the sub-agent's report. The roles artCritic and reviewer are refused here: only the "
            "user "
            "asks for reviews (ai.review). A role the user turned off (roles.<role>.enabled false in ai.json) is "
            "refused "
            "too (error role_off): do that work yourself. An agent started by another agent counts one level deeper "
            "(FACTORIA_AGENT_DEPTH); past limits.maxAgentDepth the call fails with delegation_too_deep. costUsd is an "
            "estimate; costNote, when present, names the models that have no listed price and were counted at the "
            "highest one of the provider, so the figure may be far above the real cost. Example: "
            "{\"task\":\"Add a pause menu\",\"role\":\"orchestrator\",\"maxCostUsd\":2}";
        info.inputSchema = Json::parse(R"({"type":"object","properties":{
            "task":{"type":"string","description":"What the agent should do."},
            "role":{"type":"string","enum":["orchestrator","worker","fast","artist","audio"],"default":"orchestrator"},
            "provider":{"type":"string","description":"Override the role's provider (e.g. claude-code, codex, openrouter)."},
            "model":{"type":"string","description":"Override the role's model."},
            "maxTurns":{"type":"integer","minimum":1},
            "maxCostUsd":{"type":"number","minimum":0},
            "stream":{"type":"boolean","default":true}},
            "required":["task"],"additionalProperties":false})");
        info.readOnly = false;
        registry.add(std::move(info), [load, opts, project_dir, &registry](const Json& args) -> Json {
            auto cfg = load();
            if (!cfg) throw CommandError("invalid_config", cfg.error().message, cfg.error().hint);
            SessionOptions so;
            so.projectDir = project_dir();
            so.role = str(args, "role", kRoleOrchestrator);
            if (is_review_role(so.role)) {
                throw CommandError(
                    "not_delegable",
                    "Role '" + so.role +
                        "' cannot be started with ai.run: critics and reviewers run only when the user asks",
                    "The user asks for a review with the editor's review buttons or `factoria ai review " +
                        review_kind_for_role(so.role) + "` (ai.review). Use role worker, fast, artist or audio.");
            }
            if (!is_known_role(so.role)) {
                throw CommandError("unknown_role", "No role named '" + so.role + "'",
                                   fa::did_you_mean(so.role, std::vector<std::string>{"orchestrator", "worker", "fast",
                                                                                      "artist", "audio"}));
            }
            if (!cfg->role_enabled(so.role)) {
                // When this project's AI settings turned it off, the refusal says which setting and how to change it.
                const Error off = role_off_error(so.role, so.projectDir, opts->aiConfigPath,
                                                 opts->runtime.env ? opts->runtime.env : system_env());
                throw CommandError("role_off", off.message, off.hint);
            }
            // A CLI agent that called ai_run passed its own depth plus one (FACTORIA_AGENT_DEPTH, cli_capability_env): the agent this
            // starts is one level deeper than its caller, and limits.maxAgentDepth bounds how deep that goes.
            {
                const EnvLookup envLookup = opts->runtime.env ? opts->runtime.env : system_env();
                const std::string depthText = envLookup(kAgentDepthEnvVar);
                int depthIn = 0;
                if (!depthText.empty()) {
                    const char* end = depthText.data() + depthText.size();
                    int v = 0;
                    const auto [ptr, ec] = std::from_chars(depthText.data(), end, v);
                    if (ec == std::errc() && ptr == end && v >= 0) {
                        depthIn = std::clamp(v, 0, 1000);
                    } else {
                        // Not a whole number of zero or more: the depth is unknown, so this run counts as depth 0. Say so, because
                        // limits.maxAgentDepth cannot bound a chain of agents whose depth is lost.
                        cfg->warnings.push_back(
                            std::string(kAgentDepthEnvVar) + "=\"" + depthText.substr(0, 40) +
                            "\" is not a whole number of 0 or more, so this agent counts as depth 0 and "
                            "limits.maxAgentDepth cannot bound the agents below it. Unset it or set a "
                            "number (the engine sets it itself for the agents it starts).");
                    }
                }
                if (depthIn > cfg->limits.maxAgentDepth) {
                    throw CommandError(
                        "delegation_too_deep",
                        "ai.run would start an agent at depth " + std::to_string(depthIn) +
                            ", past limits.maxAgentDepth (" + std::to_string(cfg->limits.maxAgentDepth) + ")",
                        "Do this part of the task yourself. The limit is limits.maxAgentDepth in ai.json or the "
                        "project's "
                        "AI settings (default 2: the orchestrator's sub-agents may delegate once more).");
                }
                if (depthIn > 0 && so.role == kRoleOrchestrator) {
                    throw CommandError(
                        "delegation_too_deep",
                        "ai.run cannot start an orchestrator from inside another agent (depth " +
                            std::to_string(depthIn) + ")",
                        "Delegate with role worker, fast, artist or audio; an orchestrator is started only by "
                        "the user.");
                }
                so.startDepth = depthIn;
            }
            so.providerOverride = str(args, "provider");
            so.modelOverride = str(args, "model");
            so.maxTurns = static_cast<int>(num(args, "maxTurns"));
            if (args.contains("maxCostUsd")) so.maxCostUsd = num(args, "maxCostUsd");
            so.stream = flag(args, "stream", true);
            for (const auto& w : scan_project_for_keys(so.projectDir, 500)) cfg->warnings.push_back(w);
            const AiRunInfo info = next_run_info(so.role, str(args, "task"));
            SessionResult r = run_agent_session(registry, *cfg, so, info, *opts);
            Json out = r.to_json();
            out["warnings"] = cfg->warnings;
            if (!r.ok) {
                // What the run spent before it stopped, for a caller that budgets (review.fix_step).
                throw CommandError(r.stopReason.empty() ? "failed" : r.stopReason,
                                   r.error.empty() ? "agent run failed" : r.error, r.hint,
                                   Json::object({{"costUsd", r.costUsd}, {"turns", r.turns}}));
            }
            return out;
        });
    }
    {
        CommandInfo info;
        info.name = "ai.review";
        info.category = "ai";
        info.summary = "Ask the art critics (kind art) or the game reviewers (kind game) for their opinion and a score "
                       "(blocks until done).";
        info.description = "Starts `count` read-only AI reviewers (1 to 5, one after the other, each with a different "
                           "persona; the first is "
                           "always the all-rounder, so the score of one reviewer stays comparable over time). They "
                           "play the current build "
                           "(REVIEW.md first), never change the project, and write a report with a score from 0 to 10 "
                           "and sub-scores. Each "
                           "review is saved in <project>/.factoria/ai/reviews/ and returned: {reviews:[{id, path, "
                           "persona, score, subScores, "
                           "summary, text, and for a pixel-art game's art critique pixelArt: {rule: {score, note}}}], "
                           "averageScore, costUsd, errors}. Only a person asks for reviews: the "
                           "orchestrator is told not to call "
                           "this. The roles artCritic and reviewer of ~/.factoria/ai.json choose the models. Example: "
                           "{\"kind\":\"game\",\"count\":3,\"focus\":\"the first five minutes\"}";
        info.inputSchema = Json::parse(R"({"type":"object","properties":{
            "kind":{"type":"string","enum":["art","game"],"description":"art: the art critics (role artCritic). game: the game reviewers (role reviewer)."},
            "count":{"type":"integer","minimum":1,"maximum":5,"default":1,"description":"How many critics or reviewers, each with a different persona."},
            "focus":{"type":"string","description":"Something to pay special attention to (optional), e.g. \"the UI\" or \"the boss fight\"."},
            "provider":{"type":"string","description":"Override the role's provider."},
            "model":{"type":"string","description":"Override the role's model."},
            "maxTurns":{"type":"integer","minimum":1},
            "maxCostUsd":{"type":"number","minimum":0,"description":"Cost limit of each review."},
            "stream":{"type":"boolean","default":true}},
            "required":["kind"],"additionalProperties":false})");
        info.readOnly = false;  // it spends money and writes the review files
        registry.add(std::move(info), [load, opts, project_dir, &registry](const Json& args) -> Json {
            auto cfg = load();
            if (!cfg) throw CommandError("invalid_config", cfg.error().message, cfg.error().hint);
            const std::string kind = str(args, "kind");
            const std::string role = review_role_for_kind(kind);
            if (role.empty())
                throw CommandError("invalid_arguments", "kind must be \"art\" or \"game\", got '" + kind + "'", "");
            const std::string dir = project_dir();
            if (dir.empty())
                throw CommandError("no_project", "A review needs a project to play",
                                   "Open a project (or pass --project).");
            const int count = std::clamp(static_cast<int>(num(args, "count", 1)), 1, kMaxReviewers);
            const std::string focus = str(args, "focus");
            const auto& personas = review_personas(role);
            const RoleConfig rc = cfg->effective_role(role);
            Json reviews = Json::array(), errors = Json::array();
            double total = 0, scoreSum = 0, cost = 0;
            int scored = 0;
            for (int i = 0; i < count; ++i) {
                if (opts->cancel && opts->cancel->load()) {
                    errors.push_back("stopped before reviewer " + std::to_string(i + 1));
                    break;
                }
                SessionOptions so;
                so.projectDir = dir;
                so.role = role;
                so.providerOverride = str(args, "provider");
                so.modelOverride = str(args, "model");
                so.maxTurns = static_cast<int>(num(args, "maxTurns"));
                if (args.contains("maxCostUsd")) so.maxCostUsd = num(args, "maxCostUsd");
                so.stream = flag(args, "stream", true);
                so.allowDelegation = false;
                so.extraSystem = persona_prompt(personas[static_cast<std::size_t>(i)], i, count);
                const AiRunInfo info = next_run_info(role, review_task(role, focus));
                SessionResult r = run_agent_session(registry, *cfg, so, info, *opts);
                cost += r.costUsd;
                if (!r.ok || trim(r.finalText).empty()) {
                    errors.push_back(personas[static_cast<std::size_t>(i)].name + ": " +
                                     (r.ok ? std::string("the reviewer wrote no report")
                                           : (r.error.empty() ? r.stopReason : r.error)));
                    continue;
                }
                const ParsedReport parsed = parse_review_report(r.finalText);
                Review review;
                review.role = role;
                review.persona = personas[static_cast<std::size_t>(i)].name;
                review.provider = so.providerOverride.empty() ? rc.provider : so.providerOverride;
                review.model = so.modelOverride.empty() ? rc.model : so.modelOverride;
                review.focus = focus;
                review.text = parsed.text;
                review.summary = parsed.summary;
                review.score = parsed.score;
                review.subScores = parsed.subScores;
                review.pixelArt = parsed.pixelArt;
                review.costUsd = r.costUsd;
                auto saved = save_review(dir, review);
                if (saved)
                    review = *saved;
                else
                    errors.push_back(review.persona + ": the review could not be saved: " + saved.error().message);
                reviews.push_back(review_json(review, true));  // returned to the caller even when it could not be saved
                if (review.score >= 0) {
                    scoreSum += review.score;
                    ++scored;
                }
            }
            total = static_cast<double>(reviews.size());
            if (total == 0) {
                throw CommandError("review_failed",
                                   errors.empty() ? "no review was written" : errors.front().get<std::string>(),
                                   "Check `factoria ai providers` for the role '" + role + "' and try again.");
            }
            Json out = Json::object(
                {{"kind", kind}, {"role", role}, {"reviews", reviews}, {"errors", errors}, {"costUsd", cost}});
            out["averageScore"] = scored > 0 ? Json(scoreSum / scored) : Json(nullptr);
            return out;
        });
    }
    {
        CommandInfo info;
        info.name = "ai.review_feedback";
        info.category = "ai";
        info.summary = "Check an ENGINE_FEEDBACK.json entry's `share` text before it can be shared: a real gap, about "
                       "the engine, not possible yet.";
        info.description =
            "Run this after feedback.report when you wrote a `share` text (the editor's Send feedback window "
            "runs it on every text it is about to send). A cheap model checks the entry against the engine's "
            "command list and documentation: (1) the gap is real, (2) it is about the engine and not about "
            "the game, (3) the engine cannot already do it. The text also goes through the automatic "
            "sanitizer, which refuses anything with names, paths or quotes from the game. On a PASS the "
            "entry is marked reviewed: true and, if the text needed it, `share` is rewritten in engine terms "
            "(components, fields, commands and API names only; nothing about the game). On a FAIL nothing is "
            "changed: you get `reasons` (which check failed and why) and `fix`, what to change (rewrite the "
            "share text, use what the engine already has, or drop `share`). The model is the \"fast\" role "
            "of ai.json, the cheapest one (the orchestrator when fast is off; docs/AI_PROVIDERS.md). The "
            "result is {id, pass, checks:{real, aboutEngine, notPossibleYet, sanitizer}, reasons, fix, "
            "rewritten, reviewed, share, role}. Example: {\"id\":\"FB-0003\"} "
            "It never changes the sharing mode and never sends anything." FA_COMMAND_DETAILS
            "This command never changes the sharing mode and never sends anything: only a person decides "
            "whether entries leave the machine. With `share` it reviews that text instead of the saved one "
            "and writes nothing (the answer's `share` is the text to use, `stored` is false): the editor's "
            "Send feedback window does this before it stores what it sends.";
        info.inputSchema = Json::parse(R"({"type":"object","properties":{
            "id":{"type":"string","description":"The entry to review, e.g. FB-0003 (feedback.list shows the ids). It needs a `share` text, saved or given in `share`."},
            "share":{"type":"object","description":"A share text to review instead of the saved one: {title, missing, suggestion?, workaround?}. Nothing is written to the file.",
                     "properties":{"title":{"type":"string"},"missing":{"type":"string"},"suggestion":{"type":"string"},"workaround":{"type":"string"}},
                     "additionalProperties":false}},
            "required":["id"],"additionalProperties":false})");
        info.readOnly = false;  // marks the entry reviewed and may rewrite its `share`; spends tokens
        registry.add(std::move(info), [load, opts, project_dir, &registry](const Json& args) -> Json {
            auto cfg = load();
            if (!cfg) throw CommandError("invalid_config", cfg.error().message, cfg.error().hint);
            const std::string dir = project_dir();
            if (dir.empty())
                throw CommandError("no_project", "Reviewing feedback needs a project",
                                   "Open a project (or pass --project).");
            const Json* candidate = child(args, "share");
            return review_feedback_entry(registry, *cfg, *opts, dir, str(args, "id"),
                                         candidate && candidate->is_object() ? *candidate : Json());
        });
    }
    {
        CommandInfo info;
        info.name = "ai.reviews";
        info.category = "ai";
        info.summary =
            "List the saved reviews of the art critics and the game reviewers, newest first, with their scores.";
        info.description =
            "Reads <project>/.factoria/ai/reviews/. Each entry has id, path, role, persona, time, "
            "engineVersion, gameVersion, "
            "score (0 to 10, null when none), subScores, summary and, for a pixel-art game's art critique, pixelArt "
            "({rule: {score, note}}); `text` (the report) only with "
            "includeText. Use it to see "
            "how the score changes between builds. Example: {\"kind\":\"game\",\"limit\":10}";
        info.inputSchema = Json::parse(R"({"type":"object","properties":{
            "kind":{"type":"string","enum":["art","game"],"description":"Only the art critiques or only the game reviews. Omit for both."},
            "limit":{"type":"integer","minimum":1,"description":"At most this many (newest first)."},
            "includeText":{"type":"boolean","default":false,"description":"Include each report's full text."}},
            "additionalProperties":false})");
        info.readOnly = true;
        registry.add(std::move(info), [project_dir](const Json& args) -> Json {
            const std::string kind = str(args, "kind");
            const std::string role = kind.empty() ? std::string() : review_role_for_kind(kind);
            if (!kind.empty() && role.empty())
                throw CommandError("invalid_arguments", "kind must be \"art\" or \"game\", got '" + kind + "'", "");
            const bool withText = flag(args, "includeText", false);
            Json out = Json::array();
            for (const Review& r : list_reviews(project_dir(), role, static_cast<std::size_t>(num(args, "limit")))) {
                out.push_back(review_json(r, withText));
            }
            return Json::object({{"reviews", out}});
        });
    }
    {
        CommandInfo info;
        info.name = "ai.session_timeline";
        info.category = "ai";
        info.summary =
            "Show where the time of a recorded AI session went: the long gaps and what was going on in each.";
        info.description =
            "Reads one transcript of <project>/.factoria/ai/sessions/ (every event has \"t\", the UTC time with ms; "
            "tool_end has "
            "\"ms\", the duration of the tool; thinking has \"ms\", how long the model thought, also when its text is "
            "hidden). "
            "Returns `gaps`: each pause of at least minGapSeconds with start, end, seconds, activity (tool, thinking, "
            "model = "
            "waiting for the model, user = waiting for the user) and detail (the tool's name...), and `totals` per "
            "activity with "
            "the tools sorted by time. A session recorded before events carried times gives hasTimes false and a note. "
            "`context` splits what each model call carried (built-in agent only): per step the system prompt, the tool "
            "definitions and the conversation, in bytes and estimated tokens, plus how many commands were tools and "
            "how many "
            "only catalog lines, and the totals of the run. Example: {\"minGapSeconds\":60}";
        info.inputSchema = Json::parse(R"({"type":"object","properties":{
            "session":{"type":"string","description":"File name of the session (20261014-153012-orchestrator or with .jsonl) in .factoria/ai/sessions. Omit for the newest."},
            "minGapSeconds":{"type":"number","minimum":0,"default":30,"description":"List only the gaps at least this long (seconds). Totals always count every gap."}},
            "additionalProperties":false})");
        info.readOnly = true;
        registry.add(std::move(info), [project_dir](const Json& args) -> Json {
            auto r = session_timeline(project_dir(), str(args, "session"),
                                      args.contains("minGapSeconds") ? num(args, "minGapSeconds") : 30.0);
            if (!r) throw CommandError("not_found", r.error().message, r.error().hint);
            return *r;
        });
    }
    {
        CommandInfo info;
        info.name = "ai.retrospective";
        info.category = "ai";
        info.summary = "Look back at this project's recorded AI runs, find where they wasted steps, minutes or tokens "
                       "and file at most three efficiency entries.";
        info.description =
            "Efficiency feedback without writing the report by hand (docs/ENGINE_FEEDBACK.md, \"Efficiency "
            "feedback\"; docs/AI_PROVIDERS.md, \"Retrospective\"). Step 1 is mechanical, no model: it reads "
            "the transcripts of <project>/.factoria/ai/sessions and measures the usual waste (the same "
            "command failing with the same code, the same doc or file read again and again, tool results "
            "over 40 KB, five or more screenshots in a row, calls that waited a minute or more, long "
            "edit-run-check loops, commands an open ENGINE_FEEDBACK workaround already names). The same "
            "transcripts always give the same candidates and numbers. Step 2 is one short call of the fast "
            "role that picks at most three candidates a fix in the ENGINE would remove and writes each as an "
            "entry; every entry goes through the same gate as feedback.report with kind \"efficiency\" "
            "(threshold per fix type, the cheapest fix, dedupe by fix), and what the gate refuses comes back "
            "in `dropped` with the reason. A lesson that is true only of this game becomes a project-fact "
            "proposal instead (ai.savers shows it; ai.saver_fact accepts it). Example: "
            "{\"since\":\"2026-11-01\"}" FA_COMMAND_DETAILS
            "Nothing is shared or sent: entries stay in ENGINE_FEEDBACK.json like any other. Evidence "
            "already counted by an open efficiency entry is skipped (`alreadyFiled`). It also checks the "
            "fixes of earlier entries: an efficiency entry the engine fixed (fixed-in-engine, with the "
            "version, the day and what one occurrence cost before) is compared with the same pattern in the "
            "transcripts since that day, when the engine of this build is at least the fixing version; the "
            "answer (waiting, gone, worked, partial, no_change) is returned in `fixChecks` and recorded on "
            "the entry (`fixCheck`, nothing is written with candidatesOnly), and a pattern a fix did not "
            "remove is filed again with `afterFix` set to that version. Returns {sessions:[{id, agent, "
            "steps, minutes, tokens, costUsd, estimated}], candidates:[{id, pattern, summary, count, spans, "
            "measured, maxShare, potentialSaving, suggestedFix, appliesTo, projectOnly}], alreadyFiled, "
            "fixChecks:[{entry, pattern, fixedIn, fixedAt, result, sessionsAfter, spansAfter, ratio, before, "
            "after?, text}], filed:[{candidate, id, merged, title, fixType, saving, measured}], "
            "dropped:[{candidate, code, reason}], skipped:[{id, reason}] (transcripts not read: over 64 MB, "
            "or past the 256 MB one pass reads), facts:[{candidate, id, line}], model, usage, costUsd (what "
            "the model call cost), note}. Without a model (no key, fast role off and no orchestrator) the "
            "candidates come back and `note` says why. It runs by itself after a long run when ai.json "
            "savers.retrospective is on (150 model calls or $3 by default). One runs at a time: a second "
            "call gets code busy. A Stop while it works returns code cancelled and files nothing. Spends "
            "tokens of the fast role.";
        info.inputSchema = Json::parse(R"({"type":"object","properties":{
            "sessions":{"type":"array","items":{"type":"string"},"maxItems":40,"description":"Transcripts to read, by file name in .factoria/ai/sessions (20261014-153012-orchestrator, with or without .jsonl; ai.session_timeline names them). Omit for the newest 40."},
            "since":{"type":"string","description":"Only transcripts that began at or after this UTC date (2026-11-01) or date and time (2026-11-01T09:30). Omit for all."},
            "candidatesOnly":{"type":"boolean","default":false,"description":"Only the mechanical pass: no model is asked and nothing is filed. Free and repeatable."}},
            "additionalProperties":false})");
        info.readOnly = false;  // files entries; spends tokens
        registry.add(std::move(info), [load, opts, project_dir](const Json& args) -> Json {
            auto cfg = load();
            if (!cfg) throw CommandError("invalid_config", cfg.error().message, cfg.error().hint);
            const std::string dir = project_dir();
            if (dir.empty())
                throw CommandError("no_project", "A retrospective needs a project",
                                   "Open a project (or pass --project).");
            RetrospectiveOptions ro;
            if (const Json* list = child(args, "sessions"); list && list->is_array())
                for (const Json& id : *list) {
                    if (!id.is_string() || id.get<std::string>().empty())
                        throw CommandError(
                            "invalid_arguments", "/sessions must hold transcript names (strings), got " + id.dump(),
                            "Pass names like \"20261014-153012-orchestrator\"; ai.session_timeline shows them.");
                    ro.sessions.push_back(id.get<std::string>());
                }
            ro.since = str(args, "since");
            ro.candidatesOnly = flag(args, "candidatesOnly", false);
            ro.providerFactory = opts->providerFactory;
            ro.runtime = opts->runtime;
            ro.cancel = opts->cancel;
            auto r = run_retrospective(*cfg, ro, dir);
            if (!r) {
                const bool busy = r.error().message.rfind("busy", 0) == 0;
                const bool stopped = r.error().message.rfind("cancelled", 0) == 0;  // Stop: not a wrong argument
                throw CommandError(busy      ? "busy"
                                   : stopped ? "cancelled"
                                             : "invalid_arguments",
                                   r.error().message, r.error().hint);
            }
            return r->to_json();
        });
    }
    {
        CommandInfo info;
        info.name = "ai.tool_plan";
        info.category = "ai";
        info.summary = "Show which commands the built-in AI agent of a role gets as tools in full and which only as "
                       "catalog lines.";
        info.description =
            "The built-in agent (API providers) does not send every command's definition on every step: it gets the "
            "core commands "
            "(files, docs, scene, running the game, validating, scripts) and the tool groups of the role (ai.json "
            "roles.<role>.toolGroups, default: artist assets, audio assets and audio) in full, plus tool_describe and "
            "tool_call, "
            "and lists the other commands in its system prompt. Returns `tools` (name and estimated bytes of each tool "
            "sent), "
            "`catalogCommands`, the estimated `toolBytes`/`toolTokens` against `fullBytes`/`fullTokens` (every command "
            "in full), "
            "`groups` (the tool groups loaded), `notes` (a group that matches nothing, with suggestions) and "
            "`categories` "
            "(per category: commands, inCatalog, inFull). CLI agents (claude-code...) choose their own "
            "tools; this plan is what the API providers get. Example: {\"role\":\"artist\",\"catalog\":true}";
        info.inputSchema = Json::parse(R"({"type":"object","properties":{
            "role":{"type":"string","default":"orchestrator","description":"Role to plan for: orchestrator, worker, fast, artist, audio, artCritic, reviewer."},
            "catalog":{"type":"boolean","default":false,"description":"Also list every catalog command (command, category, summary)."}},
            "additionalProperties":false})");
        info.readOnly = true;
        registry.add(std::move(info), [load, &registry](const Json& args) -> Json {
            auto cfg = load();
            if (!cfg) throw CommandError("invalid_config", cfg.error().message, cfg.error().hint);
            const std::string role = str(args, "role", kRoleOrchestrator);
            auto roleIt = cfg->roles.find(role);
            if (roleIt == cfg->roles.end()) {
                std::vector<std::string> names;
                for (const auto& [n, _] : cfg->roles) names.push_back(n);
                throw CommandError("unknown_role", "No role named '" + role + "'", fa::did_you_mean(role, names));
            }
            ToolPlanOptions po;
            po.withDelegate = role == kRoleOrchestrator && cfg->can_delegate_to_anyone();
            po.readOnly = is_review_role(role);
            po.granted = role_capabilities(role);
            po.groups = roleIt->second.toolGroups ? *roleIt->second.toolGroups : default_tool_groups(role);
            const ToolPlan plan = plan_tools(registry, po);
            Json tools = Json::array();
            for (const ToolDef& t : plan.tools) {
                tools.push_back(
                    Json::object({{"name", t.name},
                                  {"bytes", t.name.size() + t.description.size() + dump(t.inputSchema).size() + 60}}));
            }
            std::map<std::string, int> total, inCatalog;
            for (const CommandInfo* info : registry.list()) {
                if (is_agent_tool_excluded(info->name) || (po.readOnly && !is_read_only_tool(*info)) ||
                    !po.granted.has_all(info->capabilities))
                    continue;
                ++total[info->category];
            }
            for (const CatalogEntry& e : plan.catalog) ++inCatalog[e.category];
            Json categories = Json::object();
            for (const auto& [cat, n] : total) {
                categories[cat] =
                    Json::object({{"commands", n}, {"inCatalog", inCatalog[cat]}, {"inFull", n - inCatalog[cat]}});
            }
            Json out = Json::object({{"role", role},
                                     {"useCatalog", plan.useCatalog},
                                     {"tools", tools},
                                     {"toolCount", plan.tools.size()},
                                     {"toolBytes", plan.toolBytes},
                                     {"toolTokens", estimate_tokens(plan.toolBytes)},
                                     {"catalogCommands", plan.catalog.size()},
                                     {"catalogBytes", plan.catalogText.size()},
                                     {"catalogTokens", estimate_tokens(plan.catalogText.size())},
                                     {"fullBytes", plan.fullBytes},
                                     {"fullTokens", estimate_tokens(plan.fullBytes)},
                                     {"groups", plan.loadedGroups},
                                     {"notes", plan.notes},
                                     {"categories", categories}});
            if (flag(args, "catalog", false)) {
                Json catalog = Json::array();
                for (const CatalogEntry& e : plan.catalog) {
                    catalog.push_back(
                        Json::object({{"command", e.command}, {"category", e.category}, {"summary", e.summary}}));
                }
                out["catalog"] = catalog;
            }
            return out;
        });
    }
    register_settings_commands(registry, project_dir, opts->aiConfigPath,
                               opts->runtime.env ? opts->runtime.env : system_env(), opts->onUserConfigChanged,
                               opts->onProjectConfigChanged);
    register_asset_commands(registry, load, project_dir, opts->runtime, opts->cancel, opts->assetRunKey,
                            opts->assetApprover);
    register_image_provider_commands(registry, load, project_dir, opts->runtime, opts->cancel, opts->assetRunKey,
                                     opts->assetApprover);
    register_assets_review(registry, load, project_dir, *opts);
    register_vfx_review(registry, load, project_dir, *opts);
    register_review_fix_step(registry, load, project_dir, *opts);
    register_review_build_to(registry, load, project_dir, *opts);

    // What each command can do outside the engine's memory (capability.h). The ai.* rows below are the table of the commands
    // registered in this function; the other files declare their own. An agent() scope (the builder roles) gets all of them but
    // ai.plugin_install (writeAnywhere: it installs software for the user); the critics' {read, state} none that spawns or bills.
    {
        using capability_sets::reads;
        using capability_sets::writes_project;
        // Starts a model run (a CLI agent or an API loop) that bills the user and may write files of the project.
        constexpr CapabilitySet agentRun{Capability::Read, Capability::WriteProject, Capability::Process,
                                         Capability::Network, Capability::Spend};
        // One model call (a CLI agent needs process) that bills the user and writes a file of the project (entries, reviews).
        constexpr CapabilitySet modelAndFile{Capability::Read, Capability::WriteProject, Capability::Process,
                                             Capability::Network, Capability::Spend};
        declare_command_capabilities(
            registry,
            {
                {"ai.providers",
                 reads()},  // action doctor runs `<cli> --version`: the handler asks for Process only then
                {"ai.models", CapabilitySet{Capability::Read, Capability::Process,
                                            Capability::Network}},  // asks a CLI or an API for its models
                {"ai.tool_servers",
                 reads()},  // test:true starts or contacts a server: the handler asks for Process and Network only then
                {"ai.extensions", reads()},
                {"ai.hooks", reads()},
                {"ai.hooks_test",
                 CapabilitySet{
                     Capability::Read, Capability::Process, Capability::Network,
                     Capability::
                         Spend}},  // the handlers REALLY run: any effect of a hook (a program, a request, a model call, a command) can happen
                {"ai.savers", reads()},
                {"ai.saver_group", writes_project()},  // .factoria/ai/savers.json
                {"ai.saver_fact", writes_project()},   // the project's AGENTS.md
                {"ai.memory", reads()},
                {"ai.memory_set", writes_project()},     // .factoria/ai/memory.json
                {"ai.memory_delete", writes_project()},  // .factoria/ai/memory.json
                {"ai.memory_consolidate",
                 modelAndFile},  // rewrites .factoria/ai/memory.json (and its .bak); one model call
                {"ai.plugin_install",
                 CapabilitySet{Capability::Read, Capability::WriteAnywhere, Capability::Process, Capability::Network}},
                {"ai.run", agentRun},
                {"ai.review", agentRun},               // plays the game with reviewer agents; writes the review files
                {"ai.review_feedback", modelAndFile},  // rewrites ENGINE_FEEDBACK.json
                {"ai.reviews", reads()},
                {"ai.session_timeline", reads()},
                {"ai.retrospective", modelAndFile},  // files entries in ENGINE_FEEDBACK.json
                {"ai.tool_plan", reads()},
            });
    }

    // beforeCommand / afterCommand hooks around every command of this registry, for every caller (docs/HOOKS.md).
    CommandHooksOptions hooksOptions;
    hooksOptions.loadConfig = load;
    hooksOptions.projectDir = project_dir;
    hooksOptions.env = opts->runtime.env;
    hooksOptions.cancel = opts->cancel;
    install_command_hooks(registry, std::move(hooksOptions));
}

}  // namespace fa::ai
