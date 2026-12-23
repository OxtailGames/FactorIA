// CLI agents: the user's own subscription through an official CLI that runs its
// OWN agent loop (Claude Code, Codex, any other CLI). FactorIA spawns it with
// the FactorIA MCP server attached (`factoria mcp --project <dir>`, or the
// editor's own endpoint, CliRunRequest::mcpUrl) and forwards its events.
// FactorIA never touches subscription credentials.
#pragma once

#include <filesystem>
#include <functional>
#include <map>
#include <string>
#include "fa/ai/config.h"
#include "fa/ai/process.h"
#include "fa/ai/types.h"
#include "fa/tooling/mcp_config.h"

namespace fa::ai {

// Where a CLI agent's executable is: PATH first, then the folders its installers use (~/.local/bin, ~/.claude/local,
// npm / bun / volta / nvm bins, Homebrew, %APPDATA%\npm). An editor opened from Finder or the Dock gets a short PATH
// without them, so a CLI that works in a terminal would look missing. `home` is $HOME (%USERPROFILE% on Windows);
// "" when not found. A command with a slash is a path and is only checked as given.
std::string find_cli(const std::string& command, const EnvLookup& env = system_env());

struct CliRunRequest {
    std::string prompt;                   // full prompt (task + rules), or just the task when resuming a session
    std::string model;                    // may be empty (CLI default)
    std::string projectDir;               // working directory and MCP project
    std::string sessionId;                // CLI session to continue ({session}); empty = start a new one
    std::vector<ImageData> images;        // images attached to the prompt (sent inline when the CLI reads stream-json)
    std::vector<std::string> imagePaths;  // the same images as absolute file paths (the text fallback names them)
    // An MCP endpoint already serving this project (the editor's, fa/mcp/http_server.h): the {mcp_config} file points
    // there, so the CLI's tool calls run on that process's world. Empty = the config starts `factoria mcp --project`.
    std::string mcpUrl;
    // Tools to switch off, Claude Code names (`--disallowedTools`, appended to the argv of a claude-code provider): its own
    // sub-agent tools so that it delegates only through ai_run, and for the read-only roles the tools that edit.
    std::vector<std::string> disallowedTools;
    // Claude Code: the hosts of the sites the user listed for assets ("assetSources" in ai.json; asset_source_hosts). Each becomes
    // an allow rule `WebFetch(domain:<host>)` (and its "www." twin: the rule matches the exact host) so the agent can read
    // those pages without asking. With webOnlyListed also WebSearch is switched off, so the agent can only fetch from them.
    std::vector<std::string> webDomains;
    bool webOnlyListed = false;
    // A read-only role (artCritic, reviewer). Claude Code is covered by disallowedTools. Codex (default argv): its read-only
    // sandbox (`--sandbox read-only`) and the FactorIA MCP server started with `--read-only`, which offers only
    // is_read_only_tool commands.
    bool readOnly = false;
    // The role this run plays and what its calls may do (role_capabilities). The set (narrowed by what the calling thread may
    // do) goes to the CLI process as FACTORIA_CAPABILITIES, with FACTORIA_ROLE, so the `factoria mcp` it starts and any `factoria`
    // it runs from its shell refuse what the role could not do (CommandCapabilityFloor; cli_process_environment). The editor's own
    // MCP endpoint (mcpUrl) enforces the role's set itself.
    std::string role;
    // The depth of an agent that the `factoria mcp` this CLI starts would start with ai_run: the CLI's own depth plus one. It goes to
    // that server as FACTORIA_AGENT_DEPTH (kAgentDepthEnvVar), where ai.run refuses a depth above limits.maxAgentDepth.
    int agentDepth = 1;
    CapabilitySet capabilities = capability_sets::agent();
    // The user's external tool servers (ai.json "mcpServers") this run's role may use, with their keys filled in. Claude Code
    // gets them in the {mcp_config} file and `mcp__<name>` in --allowedTools; Codex (default argv) gets `-c mcp_servers.<name>.*`
    // arguments; any other CLI finds them in the {mcp_config} file if its argv has that placeholder.
    std::vector<ResolvedToolServer> toolServers;
    // Extensions (plan_extensions, extension_plan.h): plugin folders / .zip files (`--plugin-dir` for Claude Code, {plugin_dirs}
    // for a generic CLI), skill folders (Claude Code: copied into a plugin written for the run), the merged hooks (a private
    // settings file for the run: `--settings` for Claude Code, {settings} for a generic CLI) and whether the user's own
    // Claude Code plugins and settings stay out (`--setting-sources project,local`).
    std::vector<std::string> pluginDirs;
    std::vector<std::string> skillDirs;
    Json hooks;
    bool userPluginsOff = false;
    // The project's .claude/settings*.json runs a program or widens what the AI may do (env, allowed tools) and the project is not trusted: Claude Code starts without the
    // project and local setting sources (ExtensionPlan::projectSettingsOff).
    bool projectSettingsOff = false;
    // Called once with the CLI process's pid when it started (ProcessOptions::onStart).
    std::function<void(long long pid)> onStart;
    // Asked after every parsed line with the usage so far (tokens, cost and whether the cost is an estimate); true kills
    // the CLI (the run's budget is spent). The result is `cancelled`.
    std::function<bool(const Usage& usage, double costUsd, bool costIsEstimate)> stopWhen;
};

struct CliRunResult {
    bool ok = false;
    std::string finalText;
    Usage usage;         // tokens of THIS run
    double costUsd = 0;  // when the CLI reports it. Claude Code reports the running total of a resumed session.
    bool costIsEstimate =
        false;  // the CLI never reported a total (cancelled, crashed): costUsd is the engine's estimate
    // model -> why its part of that estimate is at an assumed price (assumed_price_note); empty when costUsd is the CLI's.
    std::map<std::string, std::string> assumedPriceNotes;
    int exitCode = 0;
    int turns = 0;
    std::string sessionId;
    std::string error;  // set when !ok
    std::string hint;
    bool cancelled = false;
};

// {prompt} {model} {project} {mcp_config} {session} {settings} {plugin_dirs} {project_json} {factoria} {factoria_json}.
// Elements whose placeholder expands to an empty string are dropped together with
// a preceding bare flag ("-m", "{model}" disappears when no model is set; "--resume", "{session}" when
// there is no session to continue yet).
// {settings} is the run's private hooks settings file (`settingsPath`); {plugin_dirs} is the plugin folders of the run
// (`pluginDirs`): the element "{plugin_dirs}" after a bare flag repeats the flag once per folder ("--plugin-dir", "{plugin_dirs}"
// -> --plugin-dir a --plugin-dir b), an element that only contains it ("--plugins={plugin_dirs}") repeats once per folder, and
// with no folder the element goes away with its flag.
// A template without {prompt} gets the prompt on standard input (the built-in ones do). Placeholders are expanded in one
// pass: what a placeholder put in (a prompt that contains "{model}") is never expanded again.
std::vector<std::string> expand_cli_argv(const std::vector<std::string>& tmpl, const CliRunRequest& req,
                                         const std::string& mcpConfigPath, const std::string& factoriaCommand,
                                         const std::string& settingsPath = {},
                                         const std::vector<std::string>& pluginDirs = {});

// A prompt passed on the command line must not be read as an option ("-rf ..." or "--help"): for Claude Code and Codex,
// whose CLIs end their options at "--", a template whose element "{prompt}" is a positional argument (the first element,
// after a word that is not a flag, or after Claude Code's -p/--print) gets it moved to the end, after "--". A template that
// already has "--" right before {prompt}, one whose {prompt} follows another flag (it may be that flag's value) and every
// generic CLI (which may not know "--") are returned as they are; a "--" elsewhere may be a flag's value and does not count. The built-in templates send the prompt on standard input and have no {prompt}.
std::vector<std::string> with_end_of_options(ProviderKind kind, std::vector<std::string> tmpl);

// The permission rules for the sites in `domains`, as Claude Code names them: `WebFetch(domain:host)` and the same for the host
// with or without "www." (the rule matches the exact host).
std::vector<std::string> web_fetch_rules(const std::vector<std::string>& domains);

// Adds the provider's permission mode (`permissionMode` of ProviderConfig, "" = not set) to an expanded argv: Claude Code gets
// `--permission-mode <mode>`, Codex `--sandbox <mode>` (before the "-" that reads standard input; the mode "default" adds no
// flag, Codex's own configuration decides). The built-in argv always gets one (the kind's default when none is set); a user
// template (`builtInArgv` false) only when the provider names a mode. A permission flag the argv already has wins: nothing is
// added, also for a read-only role: your own command line is yours. A read-only role (`readOnly`) does not run with the loosest
// modes of the SETTING: Codex gets `--sandbox read-only` whatever the mode, Claude Code `acceptEdits` instead of
// `bypassPermissions` or `auto` (its edit tools are switched off by disallowedTools). Other CLIs are left alone.
void apply_permission_mode(ProviderKind kind, bool builtInArgv, const std::string& permissionMode, bool readOnly,
                           std::vector<std::string>& argv);

// Adds what `req` restricts to an expanded argv: Claude Code gets `--disallowedTools <comma separated>` (with WebSearch when
// `webOnlyListed`) and the WebFetch rules of `webDomains` added to its `--allowedTools` list; Codex with its
// built-in argv and a read-only role gets `--sandbox read-only` and `--read-only` for the FactorIA MCP server it starts.
// Other CLIs are left alone.
void apply_role_restrictions(ProviderKind kind, bool builtInArgv, const CliRunRequest& req,
                             std::vector<std::string>& argv);

// Adds the extensions of `req` to an expanded argv. Claude Code: `--plugin-dir <dir>` for every folder in `pluginDirs`,
// `--settings <settingsPath>` when there is one, and `--setting-sources` with the sources that stay: `project,local` when
// req.userPluginsOff (inheritUserPlugins false), `user` when req.projectSettingsOff (the project is not trusted), an empty
// value when both. A flag the
// template already produced through {plugin_dirs} / {settings} (`templateHasPluginDirs` / `templateHasSettings`) or that is
// already in the argv is not added twice. Other CLIs get nothing here: only their {plugin_dirs} / {settings} placeholders.
void apply_extension_args(ProviderKind kind, bool templateHasPluginDirs, bool templateHasSettings,
                          const CliRunRequest& req, const std::vector<std::string>& pluginDirs,
                          const std::string& settingsPath, std::vector<std::string>& argv);

// True when the template of this provider (its "argv", else the built-in one) has a {session} placeholder: the CLI can
// continue an earlier session, so a follow-up message needs only the new task.
bool cli_supports_resume(const ProviderConfig& cfg);

// True when argv asks the CLI to read stream-json on standard input (`--input-format stream-json`, or `=stream-json`).
// Then stdin is ONE JSON line (make_stream_json_input) instead of plain text.
bool argv_wants_stream_json_input(const std::vector<std::string>& argv);
// `{"type":"user","message":{"role":"user","content":[{"type":"text",...},{"type":"image","source":{...base64...}}]}}`
std::string make_stream_json_input(const std::string& text, const std::vector<ImageData>& images);
// CLIs without stream-json input get the pictures as files to read: `prompt` + "Attached images (read them): <paths>".
std::string prompt_with_image_paths(const std::string& prompt, const std::vector<std::string>& paths);

// Plan windows from a Codex `rate_limits` object ({"primary": {"used_percent", "window_minutes", "resets_at" |
// "resets_in_seconds"}, "secondary": {...}}). Windows are named by their length: 300 minutes = "five_hour",
// 10080 = "seven_day". `now` (epoch seconds) turns resets_in_seconds into a time.
std::vector<LimitWindow> parse_codex_rate_limits(const Json& rateLimits, i64 now);
// Updates `into` with `from`: a window with the same name is replaced, a new one is appended.
void merge_limit_windows(std::vector<LimitWindow>& into, const std::vector<LimitWindow>& from);

// JSON for `claude --mcp-config`: {"type": "http", "url": mcpUrl} when there is one, else a `factoria mcp --project`
// stdio server. Both carry "timeout": kMcpToolTimeoutMs, Claude Code's per-server limit (milliseconds) on one tool call.
// Without it Claude Code aborts a call that sends no sign of life for 300 s; an ai_run that hands a whole task to
// the worker runs far longer. The server also sends progress while such a call runs (notifications/progress), so this
// is only the ceiling for a call that really never ends.
inline constexpr long long kMcpToolTimeoutMs = kClaudeCodeMcpToolTimeoutMs;  // 4 hours
// `servers` (the user's tool servers) are added next to "factoria", each as Claude Code's .mcp.json writes a server:
// {"type": "http", "url", "headers"} or {"command", "args", "env"}, with the same "timeout" from timeoutSeconds. The result then
// holds keys: write it where only the user can read it, and delete it when the run ends.
// `factoriaEnv` (cli_capability_env) goes into the "env" of the stdio `factoria` server: Claude Code starts an MCP server with a
// short environment of its own, so the floor of the role has to be written where the server is started.
Json make_mcp_config(const std::string& projectDir, const std::string& factoriaCommand, const std::string& mcpUrl = {},
                     const std::vector<ResolvedToolServer>& servers = {},
                     const std::map<std::string, std::string>& factoriaEnv = {});

// The environment variable that carries the depth of the agent that ai.run starts (set by cli_capability_env, read by ai.run).
inline constexpr const char* kAgentDepthEnvVar = "FACTORIA_AGENT_DEPTH";

// The variables that hand a role's capabilities to the `factoria` a CLI agent starts: FACTORIA_CAPABILITIES (the set of the
// request, narrowed by `calling`, the provider's own value and the process environment), FACTORIA_ROLE (when the request has
// one) and FACTORIA_CALLER (the provider's own value, else the process's, else "agent").
std::map<std::string, std::string> cli_capability_env(const CliRunRequest& req,
                                                      const std::map<std::string, std::string>& providerEnv,
                                                      CapabilitySet calling);
// Codex (default argv): `-c mcp_servers.factoria.env={...}` carrying the same variables to the `factoria mcp` it starts.
std::vector<std::string> codex_factoria_env_args(const std::map<std::string, std::string>& factoriaEnv);

// Codex (default argv): the `-c key=value` arguments that add `servers` as MCP servers (mcp_servers.<name>.url, .command,
// .args, .tool_timeout_sec, .startup_timeout_sec). Header values and the env of a stdio server are secrets and stay out of the
// argument list (anyone can read it with `ps`): headers go through .env_http_headers and `env`, which name environment
// variables, and `env` receives those variables for the Codex process. Arguments of a server ({key} in "args") are in the list.
std::vector<std::string> codex_tool_server_args(const std::vector<ResolvedToolServer>& servers,
                                                std::map<std::string, std::string>& env);

// Install/login instructions per CLI.
std::string cli_install_hint(const ProviderConfig& cfg);

// The provider's CLI found in PATH, ready to run: argv = {its path}, plus the provider's env and unsetEnv. The caller adds
// the arguments. An Error (with the install hint) when the provider has no command or it is not installed.
Result<ProcessOptions> cli_process_options(const ProviderConfig& cfg);

// Incremental parser for the CLI's line output -> AgentEvents.
class CliStreamParser {
public:
    explicit CliStreamParser(ProviderKind kind) : kind_(kind) {}
    void feed_line(std::string_view line, std::vector<AgentEvent>& out);

    const std::string& final_text() const { return finalText_; }
    const Usage& usage() const { return usage_; }
    // Tokens and cost are live: every assistant message adds its usage (also a sub-agent's), the cost is estimated with
    // the price table until the `result` brings the CLI's own totals, which replace them.
    double cost_usd() const { return costUsd_; }
    bool cost_is_estimate() const { return !costFinal_; }
    // model -> note, for the models of the stream counted at an assumed price.
    const std::map<std::string, std::string>& assumed_price_notes() const { return assumedNotes_; }
    // The price of a model that has none in the table (ProviderConfig::pricing); the model of each message is looked up first.
    void set_pricing(Pricing p) { pricing_ = p; }
    bool saw_result() const { return sawResult_; }
    bool result_is_error() const { return resultIsError_; }
    const std::string& error_text() const { return errorText_; }
    int turns() const { return turns_; }
    const std::string& session_id() const { return sessionId_; }

private:
    void feed_claude(const Json& j, std::vector<AgentEvent>& out);
    void feed_codex(const Json& j, std::vector<AgentEvent>& out);
    ProviderKind kind_;
    std::string finalText_, errorText_, sessionId_;
    Usage usage_;
    double costUsd_ = 0;
    bool costFinal_ = false;  // costUsd_ is the CLI's total
    Pricing pricing_;
    std::map<std::string, std::string> assumedNotes_;
    std::string newNote_;  // one to show: feed_claude turns it into an Info event
    struct MessageUsage {
        Usage usage;
        u64 cacheWrite1h = 0;
        double cost = 0;
        bool seen = false;
    };
    std::map<std::string, MessageUsage> messages_;  // Claude: by message id (one assistant event per content block)
    int anonMessages_ = 0;
    bool count_message(const Json& msg);  // true when the totals changed
    int turns_ = 0;
    bool sawResult_ = false, resultIsError_ = false;
    std::map<std::string, std::string> toolNames_;  // tool_use id -> name
    u64 contextTokens_ = 0, contextWindow_ = 0;     // after the last model call / the model's window (0 = unknown)
    void usage_event(std::vector<AgentEvent>& out, std::vector<LimitWindow> limits = {}) const;
};

// True when text looks like "not logged in / invalid credentials".
bool looks_like_auth_failure(std::string_view text);

class CliAgent {
public:
    explicit CliAgent(ProviderConfig cfg) : cfg_(std::move(cfg)) {}
    // Runs to completion, calling `onEvent` for each parsed event.
    Result<CliRunResult> run(const CliRunRequest& req, const EventHandler& onEvent, const CancelFlag* cancel) const;
    const ProviderConfig& config() const { return cfg_; }

private:
    ProviderConfig cfg_;
};

// Deletes the private run folders (`factoria-run_*`, real folders only) of `tmpBase` that are a day old AND hold nothing
// written within the last day: a folder whose newest file is recent belongs to a run in progress and stays. Looks at the
// first 4096 entries of `tmpBase`. A run does this for the temporary folder; it is exposed so a test can use its own folder.
void sweep_stale_temp_run_dirs(const std::filesystem::path& tmpBase);

}  // namespace fa::ai
