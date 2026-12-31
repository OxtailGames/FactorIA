// User-level AI configuration (~/.factoria/ai.json) and key resolution.
//
// Keys come ONLY from environment variables or this user file (never from a
// game project). See docs/AI_PROVIDERS.md and schemas/ai-config.schema.json.
#pragma once

#include <functional>
#include <map>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/ai/extensions.h"
#include "fa/ai/types.h"
#include "fa/core/capability.h"
#include "fa/core/command.h"
#include "fa/core/json_schema.h"

namespace fa::ai {

// The last four only generate assets (images, sounds, 3D models; docs/AI_PROVIDERS.md, "Asset providers"): roles cannot use them.
enum class ProviderKind {
    Anthropic,
    OpenAICompatible,
    ClaudeCode,
    Codex,
    GenericCli,
    ElevenLabs,
    Meshy,
    Fake,
    AssetCommand
};
const char* provider_kind_name(ProviderKind k);  // "anthropic", "openai-compatible", "claude-code", ...
bool is_cli_kind(ProviderKind k);
bool is_asset_only_kind(ProviderKind k);  // elevenlabs, meshy, fake, asset-command

// What an asset provider makes; the names are the keys of "assets" in ai.json.
enum class MediaKind { Image, Sound, Music, Voice, Model3d };
inline constexpr MediaKind kMediaKinds[] = {MediaKind::Image, MediaKind::Sound, MediaKind::Music, MediaKind::Voice,
                                            MediaKind::Model3d};
const char* media_kind_name(MediaKind k);  // "image", "sound", "music", "voice", "model3d"
// openai-compatible: image, voice. elevenlabs: sound, music, voice. meshy: model3d. fake and asset-command: all.
bool provider_makes(ProviderKind k, MediaKind m);

// What an asset provider charges, in US dollars: the numbers behind the estimate every generation result shows (`estimatedCostUsd`)
// and the limits and the approval question (Limits::maxAssetCostUsd, askAboveUsd; fa/ai/asset_cost.h). A kind without a price is
// unknown: its estimate is null, it always asks first, and a project with a cost limit refuses it. ai.json "assetPricing".
struct AssetPricing {
    // image: USD for one picture by the size the provider draws ("1024x1024", "1536x1024", "1024x1536") and the quality asked for
    // ("low", "medium", "high", "auto"). The size "default" and the quality "default" are the fallbacks; a number in the file is
    // stored as {"default": number}.
    std::map<std::string, std::map<std::string, double>> image;
    std::optional<double> voicePer1000Chars;  // voice: USD per 1000 characters of text
    std::optional<double> soundPerSecond;     // sound: USD per second of audio
    std::optional<double> musicPerSecond;     // music: USD per second of audio
    std::optional<double> model3d;            // model3d: USD per model
    std::string checked;                      // the day the prices were looked up ("2026-11-06"); "" = by the user
    std::string source;                       // where they are published (a URL)
    std::string note;                         // how they were derived, what they do not cover
    std::string
        model;  // the image model the `image` figures were read for; "" = any. A call for another model is priced from
                // the same table and the estimate says it is unverified
    std::vector<std::string>
        unverified;  // kinds ("voice", "model3d") whose figure is the engine's own derivation, not read from the provider's page
    bool empty() const { return image.empty() && !voicePer1000Chars && !soundPerSecond && !musicPerSecond && !model3d; }
};

struct ProviderConfig {
    std::string name;
    ProviderKind kind = ProviderKind::OpenAICompatible;
    std::string preset;  // openai|openrouter|gemini|groq|deepseek|ollama|lmstudio or ""
    std::string baseUrl;
    std::string apiKeyEnv;  // explicit env var name
    std::string apiKey;     // from the user config file only
    std::vector<std::pair<std::string, std::string>> headers;
    std::string defaultModel;
    bool useAntCli = true;
    bool sendReasoningEffort = false;
    // CLI agents
    std::string command;            // "claude", "codex" or user command
    std::vector<std::string> argv;  // template; empty = built-in default for the kind
    // claude-code and codex: how much the agent may do without asking ("permissionMode" of the provider in ai.json; one of
    // permission_modes(kind)). "" = the kind's default (default_permission_mode). Added to the argv by apply_permission_mode.
    std::string permissionMode;
    std::map<std::string, std::string> env;
    std::vector<std::string> unsetEnv;
    // Environment variables of the editor's process that this provider's program may see besides the base list (PATH, HOME...)
    // and what its kind needs (its API key variable, Claude Code's CLAUDE_*/ANTHROPIC_*, Codex's CODEX_*/OPENAI_*, proxies,
    // certificates): names, or "PREFIX*". "inheritEnv" of the provider in ai.json. Everything else (signing passwords, the keys
    // of other providers) stays out of the program's environment.
    std::vector<std::string> inheritEnv;
    // The top-level "inheritEnv" of the file (AiConfig::inheritEnv), copied here by load_config so the code that starts the
    // program needs only the provider. Not written back.
    std::vector<std::string> inheritEnvGlobal;
    std::string factoriaCommand = "factoria";
    Pricing pricing;  // known=false unless configured
    AssetPricing
        assetPricing;     // asset providers: what one image, second, 1000 characters or model costs ("assetPricing")
    std::string license;  // asset providers: the license note recorded for what they generate ("" = a built-in note)
    int maxRetries = 5;
    double timeoutSeconds = 600;
};

// The price of `model` on this provider: its "pricing", else the built-in table, else, on a Claude provider (anthropic,
// claude-code), the table's highest price with `assumed` set, else unknown (there is no table for the others).
Pricing pricing_for(const ProviderConfig& provider, std::string_view model);

// The "assetPricing" object of ai.json for `p` (see the schema); {} when there is nothing to say. The built-in providers' prices are
// written only when the user changed them.
Json asset_pricing_to_json(const AssetPricing& p);

// Which provider (and model, voice) generates one kind of asset: an entry of "assets" in ai.json. There is no default:
// generation costs money, so a missing kind is an error that shows what to add.
struct AssetRoute {
    std::string provider;
    std::string model;  // "" = the provider's default for the kind
    std::string voice;  // voice: the provider's voice name or id
};

// Websites the AI should look at when it searches for assets (the "assetSources" section of ai.json; the editor's AI > Assets
// page edits it). Empty lists mean "no preference": the AI searches the internet as it wishes.
struct AssetSite {
    std::string
        url;  // a web address or just a domain: "https://opengameart.org", "kenney.nl", "github.com/KhronosGroup"
    std::string note;  // optional: what the site is good for, or its license ("CC0 packs")
};
enum class SiteCategory { Images, Models, Audio, Fonts, Other };
inline constexpr SiteCategory kSiteCategories[] = {SiteCategory::Images, SiteCategory::Models, SiteCategory::Audio,
                                                   SiteCategory::Fonts, SiteCategory::Other};
const char*
site_category_key(SiteCategory c);  // "images", "models", "audio", "fonts", "other": the keys of "assetSources"
const char* site_category_title(
    SiteCategory c);  // "Images and textures", "3D models", "Audio (sounds and music)", "Fonts", "Other"

struct AssetSources {
    std::vector<AssetSite> images, models, audio, fonts, other;
    // false: the AI looks at these sites first and may also search the internet. true: ONLY these sites.
    bool onlyListed = false;
    std::vector<AssetSite>& list(SiteCategory c);
    const std::vector<AssetSite>& list(SiteCategory c) const;
    bool empty() const;  // no site in any category (onlyListed alone does nothing)
};
// "https://OpenGameArt.org/content/x?a=1" -> "opengameart.org". Accepts a web address or a bare domain (with or without a path,
// a port, a "www."); "" when the text is not a usable address (spaces, no dot and not localhost, empty labels).
std::string asset_site_host(std::string_view urlOrDomain);
// The distinct hosts of every site, in the order they are listed.
std::vector<std::string> asset_source_hosts(const AssetSources& sources);

struct RoleConfig {
    std::string provider;
    std::string model;
    std::string effort;
    int maxTokens = 0;
    // Most context a session keeps (tokens; 0 = the model's whole window). Past it the earlier turns are summarized:
    // Claude Code compacts (CLAUDE_CODE_AUTO_COMPACT_WINDOW), the Anthropic API compacts on the server.
    u64 maxContextTokens = 0;
    // false = the user turned the role off (the Roles window's "Enabled" checkbox): the orchestrator does that work itself.
    // Always true for the orchestrator. For artCritic and reviewer, off means a review runs on the orchestrator's
    // provider, model and effort (AiConfig::effective_role).
    bool enabled = true;
    // Tool groups (command categories such as "assets", "anim", "ui", or exact command names) the built-in agent always gets
    // with their full definition, on top of its core commands; every other command is a line of the catalog it can describe
    // and call (tool_catalog.h). "all" = every command in full. Unset = default_tool_groups(role); {} = none. API providers only.
    std::optional<std::vector<std::string>> toolGroups;
};

struct Limits {
    int maxTurns = 40;
    double maxCostUsd = 0;   // 0 = unlimited
    u64 maxTotalTokens = 0;  // 0 = unlimited
    // The editor warns "may be stuck" when a running agent (the orchestrator or a sub-agent) has produced no event for this
    // many seconds (it offers Stop and "Check activity"). 0 = never warn. Only the editor reads it.
    int stuckAfterSeconds = 180;
    // How many AI chats the editor lets run at the same time (each chat has its own agent, status and Stop). Values outside
    // 1..kMaxConcurrentRunsCap are brought into that range with a warning. Only the editor reads it.
    int maxConcurrentRuns = 3;
    // A chat's run that writes a project file takes the lock of the file's folder, and another run that writes in a folder a live
    // run holds is refused with an error that names that run (limits.folderLocks). false = no locks: two chats may write in the
    // same folder (the same-file warning still tells them). Only the editor reads it.
    bool folderLocks = true;
    // Most the asset providers may charge, estimated in US dollars (limits.maxAssetCostUsd). A paid call that would pass it is refused
    // before the provider is called. 0 = no limit.
    double maxAssetCostPerRunUsd =
        0;  // all the asset calls of one agent run (a chat's run; the whole process for the CLI and MCP)
    double maxAssetCostPerDayUsd =
        0;  // all the asset calls of this project today, in every process (a file in the user's folder)
    // A paid asset call whose estimate is above this waits for the user (limits.askAboveUsd). The fake provider and local programs
    // cost nothing and never ask.
    double askAboveUsd = 0.50;
    // How deep agents may delegate to agents (limits.maxAgentDepth). The orchestrator is depth 0 and its sub-agents depth 1: a
    // session at depth d may delegate (agent_delegate, or ai_run for a CLI agent) while d < maxAgentDepth. 1 = only the
    // orchestrator delegates; 0 = nobody does. Past it agent_delegate answers `delegation_too_deep`.
    int maxAgentDepth = 2;
    // Escalation to a stronger model (docs/ai-providers/AI_PROVIDERS_AGENT.md, "Nested agents and escalation"): when a role's run fails this many
    // times in a row on the same task (same role, same task text, in one session), the next attempt uses the next stronger
    // model of the same provider (models.h stronger_model). 0 = never.
    int escalateAfterFailures = 2;
    // How many steps up one task may climb. Each step needs `escalateAfterFailures` more failures on the new model.
    int maxEscalations = 1;
};
inline constexpr int kMaxConcurrentRunsCap = 8;
inline constexpr int kMaxAgentDepthCap = 5;
inline constexpr int kMaxEscalationsCap = 5;

// The engine's own token savers ("savers" in ai.json; savers.h, docs/AI_PROVIDERS.md "Token savers"). They run in FactorIA's own
// loop, that is for the API providers (anthropic, openai-compatible); Claude Code and Codex run their own.
struct Savers {
    // The same command failing with the same error code three times in a run gets one short redirect, with no model call.
    bool loopGuard = true;
    // A role (orchestrator, worker, fast...) whose model reads the stuck run and writes the redirect instead; "" = the engine's
    // fixed text. Its tokens count in the run's cost and limits. Off by default: it is an extra model call.
    std::string loopGuardJudge;
    // Count the tools the runs of a project load from the catalog and propose the groups to load up front (the user accepts).
    bool learnedToolGroups = true;
    // Propose one line for the project's AGENTS.md for a command that keeps failing the same way until a fix works.
    bool projectFacts = true;
    // After a run that took at least `retrospectiveSteps` model calls or cost `retrospectiveCostUsd`, look back over it: a mechanical
    // pass over the transcripts finds where the work went, and the fast role turns at most three findings that pass the efficiency
    // gate into efficiency feedback entries (docs/ENGINE_FEEDBACK.md) and project-fact proposals. One extra fast-role call, only when
    // the pass found a candidate; its cost is added to the run. Off by default: it is a model call nobody asked for.
    bool retrospective = false;
    int retrospectiveSteps = 150;
    double retrospectiveCostUsd = 3.0;

    bool operator==(const Savers&) const = default;
    bool is_default() const { return *this == Savers{}; }
};

// ai.json "memory": how the project memory (memory.h) looks after itself.
struct MemorySettings {
    // Every this many finished AI runs of a project the engine tidies its memory (memory_consolidate.h: merge duplicates, drop stale
    // facts, link related entries; a text model also helps when a role can be reached). 0 = never; `ai.memory_consolidate` still works.
    int consolidateEveryRuns = 20;
    // The automatic pass asks a text model for more merges and links too (a short call that costs tokens). false (the default): the
    // rules only, which cost nothing. `ai.memory_consolidate` called by hand asks the model unless it is given model:false.
    bool consolidateWithModel = false;

    bool operator==(const MemorySettings&) const = default;
    bool is_default() const { return *this == MemorySettings{}; }
};

inline constexpr const char* kRoleOrchestrator = "orchestrator";
inline constexpr const char* kRoleWorker = "worker";
inline constexpr const char* kRoleFast = "fast";
inline constexpr const char* kRoleArtist = "artist";  // makes the game's art (images, textures, sprites, models, look)
inline constexpr const char* kRoleAudio = "audio";    // makes the game's audio (sound effects, music, voice, mixing)
inline constexpr const char* kRoleArtCritic = "artCritic";  // looks at the game and criticizes its art; read-only
inline constexpr const char* kRoleReviewer =
    "reviewer";  // plays the game like a press reviewer and scores it; read-only

// Every role, in the order UIs list them.
inline constexpr const char* kAllRoles[] = {kRoleOrchestrator, kRoleWorker,    kRoleFast,    kRoleArtist,
                                            kRoleAudio,        kRoleArtCritic, kRoleReviewer};
inline constexpr const char* kExtraRoles[] = {kRoleArtist, kRoleAudio, kRoleArtCritic,
                                              kRoleReviewer};  // not in old ai.json files
bool is_known_role(std::string_view role);
// artCritic and reviewer: they look and play and give an opinion, they never change the project (SessionOptions::role
// enforces it: only read-only tools, no file edits).
bool is_review_role(std::string_view role);
// What a role's tool calls may do (core/capability.h), enforced by AgentSession (every tool call runs inside a
// CommandCapabilityScope with this set, on top of the Agent caller), by the tools it offers (a command the set does not cover is
// not offered), by the MCP endpoint of the editor's run and by the environment of the CLI agents it starts (FACTORIA_CAPABILITIES).
//   orchestrator, worker, fast, artist, audio: capability_sets::agent() (all but writeAnywhere and publish).
//   artCritic, reviewer: {read, state} (the value of capability_sets::mcp_read_only()) and only is_read_only_tool commands. They
//   look and play; "state" is the running game (game.step, game.input). They have no writeProject: game.screenshot, anim.filmstrip, anim.exposure
//   and vfx.filmstrip work without a `path` (they keep the image in memory / under .factoria/) and are refused with capability_denied
//   when given one, and the registry refuses every command that edits the project (scene.save...) even if one were offered. Never
//   writeProject, writeAnywhere, network, process, spend or publish.
// An unknown role gets the critics' set (what cannot be read is not widened).
CapabilitySet role_capabilities(std::string_view role);
// The words of a capability_denied hint for a call of `role`: a CapabilityHintProvider (install it with the role's
// CommandCapabilityScope or CommandCapabilityFloor) whose hint names the role, the capability set it was given and what to do (ask
// the user, or use a builder role). Null for an unknown role (the registry's generic hint).
std::shared_ptr<const CapabilityHintProvider> role_denial_hint(std::string_view role);
// The roles the orchestrator may hand a task to (ai_run / agent_delegate): worker, fast, artist, audio. The critics and
// the reviewers run only when the USER asks (the editor's review buttons, `factoria ai review`, ai.review).
bool is_delegable_role(std::string_view role);
// One line: what the role does (Roles window, docs).
const char* role_summary(std::string_view role);
// What the user reads instead of the ai.json key: "Orchestrator", "Worker", "Fast", "Artist", "Audio", "Art critic",
// "Reviewer". An unknown name comes back unchanged.
const char* role_display_name(std::string_view role);
// The Roles window groups the roles: 0 = orchestrator, worker, fast; 1 = artist, audio; 2 = art critic, reviewer.
inline constexpr int kRoleGroupCount = 3;
int role_group(std::string_view role);    // -1 for an unknown role
const char* role_group_title(int group);  // "Orchestration and code", "Art and audio", "Critics and reviewers"
// The teaching error for a role that is off (message: what is off and what happens instead; hint: where to turn it on).
std::string role_off_message(std::string_view role);
std::string role_off_hint(std::string_view role);

using EnvLookup = std::function<std::string(const std::string& name)>;  // "" when unset

// An external tool server (MCP) the user configured in ai.json ("mcpServers"; docs/AI_PROVIDERS.md, "External tools (MCP
// servers)"): a service such as Scenario (AI game art) or a local program whose tools the AI may call when it helps. The shape
// follows Claude Code's .mcp.json (type, url, headers, command, args, env) plus FactorIA's own fields. Only the USER file has
// them: a game project can never add a server (it would run a program or send data to a host the user did not choose).
struct ToolServer {
    std::string name;  // [A-Za-z0-9_-], not "factoria": the key under "mcpServers"
    std::string type;  // "http" (Streamable HTTP) or "stdio" (a local program)
    std::string url;   // http
    std::vector<std::pair<std::string, std::string>> headers;  // http; values may use {key} and ${ENV}
    std::string command;                                       // stdio
    std::vector<std::string> args;                             // stdio; may use {key} and ${ENV}
    std::map<std::string, std::string> env;                    // stdio; values may use {key} and ${ENV}
    std::string apiKeyEnv;                                     // name of the env var that holds the key ({key})
    std::string apiKey;                                        // the key itself (user file only; an env var is better)
    std::vector<std::string> inheritEnv;        // stdio; variables of the editor's environment the program may see
                                                // besides the base list (names or "PREFIX*"); see ProviderConfig
    std::vector<std::string> inheritEnvGlobal;  // AiConfig::inheritEnv, copied by load_config; not written back
    std::string note;                           // goes to the AI's prompt: what the server is good for
    std::vector<std::string> roles;             // who may use it; empty = kDefaultToolServerRoles
    bool enabled = true;
    double timeoutSeconds = 120;  // one tools/call (generating an image takes a while)

    bool is_stdio() const { return type == "stdio"; }
    // Whether `role` gets this server's tools: it is enabled and the role is in `roles` (in the defaults when `roles` is
    // empty). The review roles (artCritic, reviewer) get a server only when `roles` lists them.
    bool serves_role(std::string_view role) const;
};
inline constexpr const char* kToolServerFactoria = "factoria";  // reserved: the engine's own tool server
inline constexpr std::size_t kMaxToolServerName = 40;
// Who gets a server that lists no roles: the roles that build the game, not the ones that judge it.
inline constexpr const char* kDefaultToolServerRoles[] = {kRoleOrchestrator, kRoleWorker, kRoleFast, kRoleArtist,
                                                          kRoleAudio};
// "" when `name` is a usable server name, else what is wrong with it (empty, characters outside [A-Za-z0-9_-], "factoria",
// longer than kMaxToolServerName characters).
std::string tool_server_name_problem(std::string_view name);

// A server with its {key} and ${ENV} references filled in, ready to connect or to hand to a CLI agent. Never logged or
// printed: it holds the key.
struct ResolvedToolServer {
    std::string name;
    std::string type;
    std::string url;
    std::vector<std::pair<std::string, std::string>> headers;
    std::string command;
    std::vector<std::string> args;
    std::map<std::string, std::string> env;
    std::vector<std::string>
        inheritEnv;  // stdio: the server's own + the file's list + its apiKeyEnv: what its program may inherit
    double timeoutSeconds = 120;
    std::string keySource;  // "env:SCENARIO_API_KEY", "config" or "" (the server does not use {key}, or has none)
    bool usesKey = false;   // some header/arg/env value contains {key}
    bool is_stdio() const { return type == "stdio"; }
};
// Fills in {key} (the env var named by apiKeyEnv, else apiKey) and ${NAME} / ${NAME:-default} (environment variables) in
// header values, args and env values. Error (what is missing and where to put it) when a reference has nothing to fill it in.
Result<ResolvedToolServer> resolve_tool_server(const ToolServer& server, const EnvLookup& env);
// Parses one server (the value under its name in "mcpServers"). `at` is the JSON pointer used in errors
// ("/mcpServers/scenario"). With `ignored` set, keys this version does not know are listed there and skipped instead of an
// error (pasted .mcp.json entries often have a few).
Result<ToolServer> parse_tool_server(const Json& entry, std::string name, std::string_view at,
                                     std::vector<std::string>* ignored = nullptr);
// Parses the whole "mcpServers" object, or Claude Code's {"mcpServers": {...}} wrapper around it.
Result<std::vector<ToolServer>> parse_tool_servers(const Json& object, std::string_view at,
                                                   std::vector<std::string>* ignored = nullptr);
// One server as ai.json writes it; the key is replaced by "***" when redactKeys.
Json tool_server_to_json(const ToolServer& server, bool redactKeys);
// The "inheritEnv" array at `at` (a JSON pointer for errors): environment variable names, each optionally ending in * to name
// every variable with that prefix ("AWS_*"). Error when it is not an array of such strings, a name has whitespace or "=", or a
// name is only "*" (an empty prefix would let the program inherit everything).
Result<std::vector<std::string>> parse_env_names(const Json& array, std::string_view at);
// Writes ONLY "mcpServers" into the config file at `path` (created when missing) and keeps everything else in it, the way
// save_asset_settings does. An empty list removes the section. The file is written with owner-only permissions (0600; on
// Windows a protected DACL for the current user). A file that does not load (not JSON, or not a valid config) is left
// alone (error). `expected` (when given) is the list the caller read: a file whose servers are others now is left alone
// too, and `*changed` is set. The reading, the comparison and the writing are under one lock.
Result<void> save_tool_servers(const std::vector<ToolServer>& servers, std::string_view path,
                               const std::vector<ToolServer>* expected = nullptr, bool* changed = nullptr);
// Writes text where only the owner can read it, from the first byte (fs::write_private, core/private_file.h: a temporary file
// made private before the text goes in, then renamed over `path`; a symlinked `path` is written through). Linux and macOS: mode
// 0600. Windows: a protected DACL with one entry, full control for the current user.
Result<void> write_private_file(std::string_view path, const std::string& text);

struct AiConfig {
    std::string defaultProvider = "anthropic";
    // "inheritEnv" at the top of ai.json: names (or "PREFIX*") of environment variables that EVERY program the AI starts may
    // inherit (hooks, CLI agents, asset commands, stdio tool servers), on top of the base list and of what each provider kind
    // needs. For a CLI that needs AWS_PROFILE or SSH_AUTH_SOCK. Programs started by the AI do not see the rest of the editor's
    // environment (signing passwords, other providers' keys).
    std::vector<std::string> inheritEnv;
    std::map<std::string, ProviderConfig> providers;
    std::map<std::string, RoleConfig> roles;   // always has the seven roles after load
    std::map<std::string, AssetRoute> assets;  // by media_kind_name; empty unless the file sets "assets"
    AssetSources assetSources;  // the sites to look at for assets; empty unless the file sets "assetSources"
    std::vector<ToolServer>
        toolServers;  // the external tool servers (MCP), in the file's order; empty unless the file sets "mcpServers"
    ExtensionsConfig
        extensions;  // plugins, skills and hooks the CLI agents load; empty unless the file sets "extensions"
    Limits limits;
    MemorySettings memory;   // the project memory's upkeep (ai.json "memory")
    Savers savers;           // the token savers of the built-in loop; all on (no judge) unless the file sets "savers"
    std::string sourcePath;  // "" when defaults only
    std::vector<std::string> warnings;

    const ProviderConfig* provider(std::string_view name) const;
    // Role with defaults filled in. Unknown role names return the worker role.
    RoleConfig role(std::string_view name) const;
    // False only for a known role the user turned off. The orchestrator and unknown names are always "enabled".
    bool role_enabled(std::string_view name) const;
    // The role a run really uses: role(name), except that a review role (artCritic, reviewer) that is off runs on the
    // orchestrator's provider, model, effort and limits (it keeps its read-only prompt and tools).
    RoleConfig effective_role(std::string_view name) const;
    // The enabled tool servers `role` may use, in the file's order. Review roles get only the servers that list them.
    std::vector<const ToolServer*> tool_servers_for(std::string_view role) const;
    // The enabled extensions of the user file that `role` loads, in the file's order (plugins, skills, hooks). The project's
    // own are added by plan_extensions (extension_plan.h).
    std::vector<const Extension*> extensions_for(std::string_view role) const;
    // The delegable roles (worker, fast, artist, audio) that are off, in kAllRoles order.
    std::vector<std::string> disabled_delegable_roles() const;
    // True when at least one delegable role is on, so the orchestrator has someone to hand work to.
    bool can_delegate_to_anyone() const;
};

std::string providers_that_make(const AiConfig& cfg, MediaKind m);  // the names of the providers that make `m`: "a, b"

EnvLookup system_env();

// Linux/macOS: ~/.factoria/ai.json ; Windows: %APPDATA%/factoria/ai.json ;
// FACTORIA_AI_CONFIG overrides.
std::string default_config_path(const EnvLookup& env = system_env());

// Built-in providers and the default Anthropic role mapping.
AiConfig default_config();
// Default roles for a provider (Anthropic: opus/sonnet/haiku with xhigh/medium/max). The four newer roles (artist, audio,
// artCritic, reviewer) follow the provider the three older ones use (an ai.json that sets only those keeps working, on the
// same provider): artist, artCritic and reviewer copy the orchestrator's provider and model with effort "high", audio the
// worker's with effort "medium". Anthropic and Claude Code take the effort from the role; other providers keep the base's.
std::map<std::string, RoleConfig> default_roles_for(const AiConfig& cfg);

std::string_view config_schema_text();                         // schemas/ai-config.schema.json
std::vector<SchemaError> validate_config_json(const Json& j);  // [] when valid

Result<AiConfig> parse_config(const Json& j, std::string_view sourceName = "<memory>");
// Missing file => defaults (ok). Present but invalid => error with JSON pointers.
Result<AiConfig> load_config(std::string_view path = {}, const EnvLookup& env = system_env());
// Writes ONLY "savers" into the config file at `path` (created when missing), keeping everything else; all defaults remove the
// section. Owner-only permissions. A file that is not a JSON object is left alone (error).
Result<void> save_savers(const Savers& savers, std::string_view path);
Json savers_to_json(const Savers& savers);
// "extensions" and "savers" in one write, under one lock: a section given as nullptr stays as the file has it, so the two
// are never left half saved. save_extensions and save_savers are this with one of them.
struct UserExtensionSections {
    const ExtensionsConfig* extensions = nullptr;
    const Savers* savers = nullptr;
};
// `expected` (here and in the saves below) is what the caller's draft was read from; a caller with no draft passes none.
// The file is read again under the lock of the write, and one whose section says something else now, or that does not
// load, is left alone; `*changed` is set for the first.
Result<void> save_extension_sections(const UserExtensionSections& write, std::string_view path,
                                     const UserExtensionSections* expected = nullptr, bool* changed = nullptr);
// Writes only limits.maxAssetCostUsd (perRun, perDay) and limits.askAboveUsd into the config file at `path` (created when missing),
// keeping everything else in it; 0 per-run/per-day limits and the default askAboveUsd remove their keys. Owner-only permissions.
Result<void> save_asset_limits(const Limits& limits, std::string_view path, const Limits* expected = nullptr,
                               bool* changed = nullptr);
// Writes only "roles" into the config file at `path` (created when missing) and keeps everything else in it: providers,
// limits, a role's maxTokens. An empty model or effort (or maxContextTokens 0) removes that key, so the role's default
// applies. A file that is not a JSON object is left alone (error).
// Of `expected` only the roles being written are compared.
Result<void> save_roles(const std::map<std::string, RoleConfig>& roles, std::string_view path,
                        const std::map<std::string, RoleConfig>* expected = nullptr, bool* changed = nullptr);

// What the editor's AI > Assets page changes in the file: the asset routes, the asset sites and a few fields of the providers
// those routes use. A field left out (nullopt) stays as it is in the file.
struct AssetProviderEdit {
    std::optional<std::string> apiKey;   // "" removes the key from the file; set: written (the file is made private)
    std::optional<std::string> command;  // asset-command: the program
    std::optional<std::vector<std::string>> argv;  // asset-command: its arguments ({prompt} {output}...)
    std::string type;                              // for a provider the file does not have yet ("asset-command")
};
struct AssetSettings {
    std::map<std::string, AssetRoute> routes;  // the whole "assets" section: a kind that is not here is removed
    AssetSources sources;                      // the whole "assetSources" section
    std::map<std::string, AssetProviderEdit> providers;
    bool routesAndSources = true;  // false: "assets" and "assetSources" stay as the file has them
};
// Writes "assets" and "assetSources" (and the listed fields of providers) into the config file at `path` (created when missing)
// and keeps everything else in it, the way save_roles does. A provider entry that ends up empty is removed. On Linux and macOS
// the file is written with owner-only permissions (it may hold keys). A file that is not a JSON object is left alone (error).
// Of `expected`: the routes and sites when they are written, and the program and arguments of each provider edited.
Result<void> save_asset_settings(const AssetSettings& settings, std::string_view path,
                                 const AssetSettings* expected = nullptr, bool* changed = nullptr);
// The arguments of an asset-command provider as one line of text and back (the editor's field): words are separated by spaces,
// a word with spaces is in double quotes ("my file.png"), \" is a quote inside them. split_args(join_args(v)) == v.
std::vector<std::string> split_args(std::string_view line);
std::string join_args(const std::vector<std::string>& args);
Json config_to_json(const AiConfig& cfg, bool redactKeys = true);

struct ResolvedKey {
    std::string key;
    std::string source;  // "env:ANTHROPIC_API_KEY", "config", or "" when none
    bool found() const { return !key.empty(); }
};
// Order: apiKeyEnv -> apiKey (user config) -> the provider's conventional env var.
ResolvedKey resolve_api_key(const ProviderConfig& p, const EnvLookup& env = system_env());
// Conventional env var for a provider/preset ("ANTHROPIC_API_KEY", "OPENAI_API_KEY"...).
std::string default_key_env(const ProviderConfig& p);

// Built-in default argv templates (everything after the command).
std::vector<std::string> default_cli_argv(ProviderKind kind);

// One value of a provider's "permissionMode": what the agent may do without asking the user (a background run cannot ask, so
// what would need an answer is refused).
struct PermissionMode {
    const char* value;   // what ai.json holds, and the value of the CLI's own flag ("acceptEdits", "workspace-write")
    const char* allows;  // one line: what the agent may do in this mode (shown in Settings, ai.settings.get)
    bool
        dangerous;  // lifts the guard rails (no sandbox / no permission checks): never a default, the editor asks first
};
// The modes of a kind, safest first; empty for the kinds that have none (only claude-code and codex do).
std::vector<PermissionMode> permission_modes(ProviderKind kind);
// The mode used when the provider sets none: "acceptEdits" for claude-code (what FactorIA always passed), "default" for codex
// (no flag: Codex's own config.toml decides, read-only without one). "" for the other kinds.
std::string default_permission_mode(ProviderKind kind);
// The provider's mode: its "permissionMode", or the kind's default.
std::string effective_permission_mode(const ProviderConfig& p);
// Writes ONE provider's "permissionMode" into the config file (created when missing; an empty `mode` removes the key and the
// provider's entry when that leaves it empty), keeping everything else, after the same checks as load_config. The provider
// must exist (built-in or in the file) and be a claude-code or codex one. Owner-only permissions.
Result<void> save_provider_permission_mode(std::string_view provider, std::string_view mode, std::string_view path);
std::string default_cli_command(ProviderKind kind);  // "claude", "codex", ""

// Warn about key-looking strings in a game project (text files only, skips .git,
// build dirs and .factoria). Returns "path:line: looks like an API key (sk-ant-...)" lines.
std::vector<std::string> scan_project_for_keys(const std::string& projectDir, std::size_t maxFiles = 2000);
// Does this text contain something that looks like an API key?
bool looks_like_api_key(std::string_view text);

}  // namespace fa::ai
