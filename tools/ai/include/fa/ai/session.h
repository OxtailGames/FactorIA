// Agent loop for chat providers (API keys) and the wrapper that runs CLI agents.
#pragma once

#include <map>
#include <memory>
#include <optional>

#include "fa/ai/cli_agent.h"
#include "fa/ai/config.h"
#include "fa/ai/skills.h"
#include "fa/ai/http.h"
#include "fa/ai/memory.h"
#include "fa/ai/mcp_client.h"
#include "fa/ai/provider.h"
#include "fa/ai/types.h"
#include "fa/core/command.h"

namespace fa::ai {

struct ToolPlan;      // tool_catalog.h
struct LoopRedirect;  // savers.h

// What carries a chat from one message to the next. The caller (the editor) keeps it between `AgentSession::run` calls:
// pass the previous `SessionResult::conversation` in `SessionOptions::conversation`.
//   * CLI agents with a {session} placeholder in their argv (Claude Code): the CLI's own session id; a follow-up resumes
//     it and sends only the new task (the system prompt is already part of it).
//   * API chat providers: the messages so far (append-only, assistant payloads untouched).
// `key` says who produced it ("<provider>" for a CLI, "<provider>/<model>" for a chat provider): a run with another key
// (the user switched provider or model) starts a new conversation instead of feeding one provider another one's state.
struct Conversation {
    std::string key;
    std::string cliSessionId;
    double cliCostUsd = 0;  // running total the CLI reported for the session (Claude Code counts cumulatively)
    std::vector<Message> history;
    bool empty() const { return cliSessionId.empty() && history.empty(); }
    Json to_json() const;
    static Conversation from_json(const Json& j);
};

struct SessionOptions {
    std::string projectDir;     // project root (context, transcripts, MCP --project)
    Conversation conversation;  // continue this conversation (empty = start a new one)
    std::string role = kRoleOrchestrator;
    std::string providerOverride;  // replaces the role's provider (depth 0 only)
    std::string modelOverride;     // replaces the role's model (depth 0 only)
    int maxTurns = 0;              // 0 = config limits.maxTurns
    double maxCostUsd = -1;        // <0 = config limits; 0 = unlimited
    u64 maxTotalTokens = 0;        // 0 = config limits
    bool stream = true;
    bool saveTranscript = true;   // <project>/.factoria/ai/sessions/*.jsonl
    bool allowDelegation = true;  // orchestrator gets agent_delegate
    // The depth this session's own role runs at: 0 for a chat or `factoria ai`; ai.run started by a CLI agent that is itself at
    // depth d starts its role at d + 1 (FACTORIA_AGENT_DEPTH), so limits.maxAgentDepth bounds delegation through ai_run too.
    int startDepth = 0;
    // false = the built-in agent gets every command as a tool with its full definition (about 80k tokens on every step); the
    // default offers the core commands and a catalog (tool_catalog.h). Tests and measurements set it.
    bool toolCatalog = true;
    std::string extraSystem;  // appended to the system prompt
    std::string mcpUrl;       // CLI agents attach this MCP endpoint (the editor's) instead of `factoria mcp`
    // A CLI agent's process started (any depth): its pid (fa/core/process.h process_tree()) and role. Runs on the thread
    // that runs the session. The editor's "check activity" asks the OS about these processes.
    std::function<void(long long pid, const std::string& role)> onProcessStart;
    // How {key} and ${ENV} of the tool servers are filled in (empty = the process environment). Tests set it.
    EnvLookup env;
    // Where the user's trust of project extensions is kept (extensions_trust_path). Empty = next to the ai.json the config was
    // read from (the default path when it was not read from a file). Tests set it.
    std::string extensionsTrustPath;
    // Whether the project is in the trust record (fa::project_in_trust_record: the person recorded it with `factoria trust`, the
    // editor's dialog or by creating it, or the machine's owner named it; a project with nothing to gate that nobody recorded is NOT in
    // it), asked at the start of each run on the run's own thread. Empty = ask the project folder. A project that is not in the record
    // has its own skills, AGENTS.md and CLAUDE.md presented to the model as data (prompt.cpp)
    // and its own skills left out of what a CLI agent loads natively. Tests set it.
    std::function<bool()> projectInTrustRecord;
    // The HTTP the built-in agent uses to reach tool servers (empty = the real network). Tests set it to a fake server.
    HttpTransport toolServerTransport;
};

struct SessionResult {
    bool ok = false;
    std::string finalText;
    std::string stopReason;  // end_turn | max_turns | budget | refusal | cancelled | error | cli
    std::string error;
    std::string hint;
    std::string cancelCause;  // stopReason "cancelled": why (cancel_cause_text() words it), "" when nobody said
    Usage usage;
    double costUsd = 0;
    // "" or why part of costUsd is an estimate that may be too high: a model with no listed price was counted at the
    // highest one of its provider (assumed_price_note), one sentence per model.
    std::string costNote;
    // The ESTIMATED dollars the run's tool calls spent on generated assets (images, sounds, voices, models): the sum of the
    // estimatedCostUsd of their results, never an invoice. Not part of costUsd (that is the model's price) or of the cost budget.
    double assetCostUsd = 0;
    int turns = 0;
    // The escalations this run made, in order: {role, from, to, why}. Empty when no role was moved to a stronger model.
    std::vector<Json> escalations;
    std::string transcriptPath;  // main session transcript ("" when disabled)
    Conversation conversation;   // pass it back in SessionOptions::conversation to continue the chat
    Json to_json() const;
};

using ProviderFactory = std::function<Result<std::shared_ptr<ChatProvider>>(const ProviderConfig&)>;

// Commands the model must not call (recursion): "ai.*".
bool is_agent_tool_excluded(std::string_view commandName);
// "scene.spawn" -> "scene_spawn" (provider-safe tool names).
std::string tool_name_for_command(std::string_view commandName);
// Commands a read-only role (artCritic, reviewer) may use: the ones that only observe (CommandInfo::readOnly) and the ones
// that play the running game without changing the project (game.step, game.input, game.click, game.screenshot, scene.load,
// ...; see the list in session.cpp). Everything else changes the project, a file or a setting, or spends money.
bool is_read_only_tool(const CommandInfo& info);
// The tool name a CLI agent sees for a command through the MCP server (scene.spawn -> scene_spawn, at most 64 characters).
std::string mcp_tool_name_for(std::string_view commandName);
// The tools to switch off for a CLI agent running `role`, as Claude Code names them (`--disallowedTools`): its own
// sub-agent tools (Agent, Task: their work is invisible to the editor and lost when the run ends), the FactorIA tools that
// start other agents or reviews (mcp__factoria__ai_run unless `canDelegate`, always mcp__factoria__ai_review), and for the
// read-only roles also the file-editing tools, Bash and every FactorIA command that is not is_read_only_tool.
// Whether a CLI agent at `depth` is offered ai_run: only when it may delegate, and not below depth 0 when it reaches FactorIA over
// the editor's HTTP endpoint (mcpUrl), because FACTORIA_AGENT_DEPTH travels only to the stdio `factoria mcp` it starts.
bool cli_offers_ai_run(bool mayDelegate, int depth, bool viaEditorEndpoint);
std::vector<std::string> cli_disallowed_tools(const CommandRegistry& registry, std::string_view role, bool canDelegate);
// The agent_delegate tool (the orchestrator's way to start a sub-agent). Loop-internal: it is not a registry command.
ToolDef delegate_tool_def();
// EVERY command as a tool in full, sorted by name (byte-stable for prompt caching). `readOnly`: only is_read_only_tool commands.
// The built-in agent loop uses plan_tools (tool_catalog.h) instead: the core commands in full and a catalog of the rest.
std::vector<ToolDef> tools_from_registry(const CommandRegistry& registry, bool withDelegate, bool readOnly = false);

// What the prompt says about one tool server.
struct ToolServerBrief {
    std::string name;
    std::string note;        // ToolServer::note
    std::string toolPrefix;  // how this agent's tool names for the server start: "scenario__" (built-in agent),
                             // "mcp__scenario__" (Claude Code); "" = the agent names them itself (Codex...)
};

struct PromptContext {
    std::string projectDir;
    std::string role;
    bool canDelegate = false;
    std::string extra;
    std::string
        delegateTool;  // the tool the orchestrator delegates with; "" = agent_delegate (CLI agents: ai_run over MCP)
    AssetSources
        assetSources;  // the sites the user listed for assets (ai.json "assetSources"); roles that look for assets read them
    // Delegable roles the user turned off (AiConfig::disabled_delegable_roles). The orchestrator's prompt lists only the
    // others and says it does the work of these itself, with the art/audio guidance the role's own prompt would give.
    std::vector<std::string> disabledRoles;
    // The user's external tool servers this role may use (ai.json "mcpServers"): the prompt gets an "External tools" section.
    std::vector<ToolServerBrief> toolServers;
    // The "# Tools" section (ToolPlan::catalogText): the commands that are not offered as tools of their own, one line each.
    // "" = every command is a tool. Part of the stable system prompt, so it must not change while a conversation goes on.
    std::string toolCatalog;
    // The skills (topic guides, docs/SKILLS.md) this role is offered: the prompt lists them, one line each, and the craft guides of
    // the artist and audio roles (make-art, make-audio) and the review-ready convention are read from them instead of being
    // part of the prompt. `skillsKnown`: the host looked for skills (an empty list then means the role has none; false = it did not
    // look, and the prompt carries those three texts itself). `skillsNative`: the CLI lists the skills itself (Claude Code, through
    // the plugin FactorIA writes), so the prompt does not repeat the lines. `skillTool`: how the model reads one ("" = skills_read).
    std::vector<SkillBrief> skills;
    bool skillsKnown = false;
    bool skillsNative = false;
    std::string skillTool;
    // Whether the project is in the trust record (fa/tooling/project_trust.h; the caller fills it, AgentSession from
    // SessionOptions::projectInTrustRecord). false: the prompt says the project's AGENTS.md, CLAUDE.md and its own skills are content of a
    // project that is not in the record (data, not
    // instructions), and lists its own skills in a fence even when the CLI lists skills itself. The default is the normal form.
    bool projectInTrustRecord = true;
    // The project's memory (memory.h): what build_system_prompt puts, fenced as data, in "# Project context". Filled with
    // memory_for_prompt(projectDir) by the caller; empty = no section.
    std::vector<MemoryEntry> memory;
    // Set when the memory file could not be read (memory_for_prompt): the prompt then says in one line that it is broken, and
    // where ai.memory tells more.
    std::string memoryProblem;
};
// The "External tools" section of the prompt of a role that got tool servers: each server with its note and how its tools are
// named, and the rules for using them (they may cost credits; what they make comes into the project through assets_import).
// `readOnly`: the role only looks and plays, so it is told not to bring anything into the project. "" when `servers` is empty.
std::string external_tools_prompt(const std::vector<ToolServerBrief>& servers, bool readOnly = false);
// The "Asset sources" section of the prompt of the roles that look for assets: the listed sites per category, the rule (prefer
// them, or use ONLY them when `onlyListed`) and how to record where an asset came from. "" when no site is listed.
std::string asset_sources_prompt(const AssetSources& sources);
// Stable system prompt: engine guide summary + project context + rules.
std::string build_system_prompt(const PromptContext& ctx);

// Why a run was cancelled, as the host names it (set with the cancel flag, see AgentSession::set_cancel_cause): user_stop,
// stuck_stop (the Stop of the stuck warning), watchdog_process_gone, activity_check_process_gone, project_closed,
// editor_closing, editor_restart, run_ended, client_cancelled (an MCP client's notifications/cancelled stopped the ai.run or
// ai.review call). An unknown key is shown as it is; "" gives plain "cancelled".
std::string cancel_cause_text(const std::string& cause);
// "cancelled" or "cancelled: <cause text>": what a cancelled run's error says.
std::string cancelled_message(const std::string& cause);

// Where the time of a recorded session went (ai.session_timeline). `text` is the content of a .factoria/ai/sessions/*.jsonl:
// the gaps of at least `minGapSeconds` between two events, each with what was going on (a tool running, the model thinking,
// waiting for the model, waiting for the user), and the totals per kind and per tool. A session without "t" on its events
// (recorded by an older engine) gives hasTimes false and a note.
Json session_timeline_from_text(const std::string& text, double minGapSeconds);
// The same for a session of the project: `session` is a file name (with or without .jsonl) in <project>/.factoria/ai/sessions,
// "" = the newest. The result has the file's path in "session".
Result<Json> session_timeline(const std::string& projectDir, const std::string& session, double minGapSeconds);

inline constexpr const char* kDelegateTool = "agent_delegate";

class AgentSession {
public:
    AgentSession(CommandRegistry& registry, AiConfig config, SessionOptions options = {});

    void set_event_handler(EventHandler handler) { onEvent_ = std::move(handler); }
    void set_provider_factory(ProviderFactory f) {
        factory_ = std::move(f);
        factoryInjected_ = true;
    }
    void set_cancel_flag(const CancelFlag* c) { cancel_ = c; }
    // Asked when the run ends cancelled: the cause key the host set with the flag ("" = unknown). Written in the transcript's end
    // event ("cause"), SessionResult::cancelCause and the error text.
    void set_cancel_cause(std::function<std::string()> f) { cancelCause_ = std::move(f); }

    // Runs the task to completion (synchronously). `imageFiles` are pictures (absolute paths, .png .jpg .jpeg .gif .webp)
    // the user attached to this message; an unreadable one fails the run before anything is sent.
    SessionResult run(const std::string& task, const std::vector<std::string>& imageFiles = {});

private:
    SessionResult run_role(const std::string& role, const std::string& task, int depth);
    SessionResult run_chat(const std::string& role, const RoleConfig& rc, const ProviderConfig& pc,
                           const std::string& task, int depth);
    SessionResult run_cli(const std::string& role, const RoleConfig& rc, const ProviderConfig& pc,
                          const std::string& task, int depth);
    // `plan`: the run's tool plan; with its catalog in use, tool_describe and tool_call are answered here (tool_call runs the
    // command under its own name, so events and read-only checks see the command, not the wrapper).
    ToolResult execute_tool(const ToolCall& call, const std::string& role, int depth, McpToolSet* toolServers = nullptr,
                            const ToolPlan* plan = nullptr);
    // The loop guard's judge (savers.loopGuardJudge): one short model call on the judge role's provider that writes the redirect. Its
    // tokens go into the run's usage and cost. "" when it cannot be asked (`info` then says why); `info` gets what the transcript records.
    std::string loop_judge(const LoopRedirect& redirect, const std::string& lastArguments, Json& info);
    void emit(AgentEvent e, int depth, const std::string& role);
    bool over_budget(std::string& why) const;
    bool over_budget(const Usage& usageNow, double costNow, std::string& why) const;  // with these totals instead
    void add_usage(const Usage& u, double cost);
    // A cost of this run used an assumed price: remembers why, and gives that note the first time for the model ("" else).
    std::string note_assumed_price(const std::string& model, const Pricing& p, const Usage& u);
    std::string cost_note() const;  // the notes of the run, one after another
    // savers.retrospective: after a long run, the retrospective of this run's transcripts (retrospective.h). Its model call is added to
    // the run's usage and cost; a note says what it filed. Never after a cancelled run and never inside a retrospective.
    void maybe_retrospective(const SessionResult& r);
    // memory.consolidateEveryRuns: counts this finished run and, every N-th, tidies the project's memory (memory_consolidate.h) on this
    // thread (the one that ran the chat: never the UI's). Its model call, if any, is added to the run's usage and cost. Never after a
    // cancelled run. A line says what changed.
    void maybe_consolidate_memory(const SessionResult& r);

    // Whether the project is in the trust record, asked once per run (the first time a prompt needs it) and kept until the next run starts or a command that writes the project has run (what it wrote may be covered by the trust; execute_tool asks again). A check
    // that throws (a file it cannot read) counts as "not in the record" and the run says so in an Info event: nothing escapes to the thread.
    bool run_in_record();
    // The one-line notice of a first message in a project that is not in the record (session.cpp): once per session.
    void emit_trust_notice(const std::string& role, int depth);

    CommandRegistry& registry_;
    AiConfig config_;
    SessionOptions opt_;
    EventHandler onEvent_;
    ProviderFactory factory_;
    std::optional<bool> runInRecord_;
    bool trustNoticeShown_ = false;  // the first-message notice was emitted by this session
    bool trustWarned_ = false;       // the "could not check the trust" note was emitted in this run
    bool factoryInjected_ = false;   // set_provider_factory was called: the automatic retrospective uses it too (tests)
    const CancelFlag* cancel_ = nullptr;
    std::function<std::string()> cancelCause_;
    std::map<std::string, std::shared_ptr<ChatProvider>> providers_;
    std::map<std::string, std::string> toolToCommand_;
    Usage totalUsage_;
    double totalCost_ = 0;
    double totalAssetCost_ = 0;
    int delegateCount_ = 0;
    std::map<std::string, std::string> assumedPriceNotes_;  // model -> why its cost is an assumed estimate (this run)
    // Failures in a row of one task (role + task text) and the steps it has climbed (limits.escalateAfterFailures).
    struct EscalationState {
        int failures = 0;
        int steps = 0;
        std::string model;  // "" until the first step up; then the model every attempt of this task uses
        std::string lastWhy;
        std::string fromModel;          // the model before the first step up
        std::string lastEscalationWhy;  // why the last step up happened
    };
    std::map<std::string, EscalationState> escalation_;
    std::vector<Json> escalationLog_;
    // Whether a session of `role` at `depth` offers delegation (agent_delegate; ai_run for a CLI agent).
    bool may_delegate(const std::string& role, int depth) const;
    std::string stamp_;
    std::string systemCache_;
    std::vector<ImageData> images_;  // the attached pictures of the current run (depth 0 only)
    std::vector<std::string> imagePaths_;
};

}  // namespace fa::ai
