// Shared types for AI providers and the agent loop.
//
// The message model is provider-neutral but lossless: assistant messages keep
// the provider-native payload in `raw` and it is sent back UNCHANGED (this is
// how Anthropic thinking blocks survive between turns). History is append-only.
#pragma once

#include <functional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/process.h"
#include "fa/core/types.h"

namespace fa::ai {

// Cooperative cancellation: callers set it to true; long operations poll it. Defined in fa_core (fa/core/process.h).
using fa::CancelFlag;
using fa::is_cancelled;

enum class Role { User, Assistant };

struct ToolDef {
    std::string name;  // provider-safe name (no '.')
    std::string description;
    Json inputSchema;  // JSON Schema object
};

struct ToolCall {
    std::string id;
    std::string name;
    Json input = Json::object();
    std::string inputError;  // non-empty when the model's arguments were not valid JSON
};

struct ImageData {
    std::string mediaType;  // "image/png"
    std::string base64;
};

// "image/png" | "image/jpeg" | "image/gif" | "image/webp" for a file name ending in .png .jpg .jpeg .gif .webp (any case),
// "" for anything else. These are the image types the providers accept.
std::string image_media_type_for_path(std::string_view path);
// Reads an image file into base64. The error names the file and what is wrong (missing, not an accepted type, empty).
Result<ImageData> load_image_data(const std::string& path);

struct ToolResult {
    std::string toolUseId;
    std::string content;  // text (usually compact JSON)
    bool isError = false;
    std::vector<ImageData> images;
    // Set when `content` is data from outside (project text, an external tool server, another model): the session, once the
    // hooks and the savers have read `content` as it is, replaces it with marker + fenced content (wrap_content_for_model).
    std::string dataMarker;
    // What the hooks and the loop guard added (feedback, context, a redirect): put after the fenced content, so it is not taken for data.
    std::string hookNotes;
};

struct Message {
    Role role = Role::User;
    std::string text;                     // user text, or concatenated assistant text
    std::vector<ToolCall> toolCalls;      // assistant only
    std::vector<ToolResult> toolResults;  // user only: ALL results of one assistant turn
    Json raw;                             // assistant only: provider-native payload, resent verbatim
    std::vector<ImageData> images;        // user only: images the user attached to this message

    static Message user(std::string text, std::vector<ImageData> images = {});
    static Message tool_results(std::vector<ToolResult> results);
};

// Message <-> JSON (the editor saves a conversation's history with it). The base64 payloads are left out (user images and
// tool-result images become a note in the text): a saved chat stays small, and the pictures are files in the project anyway.
Json saved_message_json(const Message& m);
Message message_from_json(const Json& j);

enum class StopReason { EndTurn, ToolUse, MaxTokens, PauseTurn, Refusal, Other };
const char* stop_reason_name(StopReason r);

struct Usage {
    u64 inputTokens = 0;
    u64 outputTokens = 0;
    u64 cacheCreationTokens = 0;
    u64 cacheReadTokens = 0;
    Usage& operator+=(const Usage& o);
    u64 total() const { return inputTokens + outputTokens + cacheCreationTokens + cacheReadTokens; }
    Json to_json() const;
};

// USD per 1M tokens.
struct Pricing {
    double input = 0, output = 0, cacheRead = 0, cacheWrite = 0;
    bool known = false;
    // The model is not one the table lists: the highest price of its provider stands in, so a cost is an estimate that
    // may be well above the real one (and a spending limit still triggers).
    bool assumed = false;
    // A request whose prompt (input + cache read + cache write) has more tokens than this costs longPromptFactor times as
    // much, every price alike (0 = one price for every size).
    u64 longPromptAbove = 0;
    double longPromptFactor = 1;
};
// Built-in table for Claude models, by family and version ("claude-opus-5-5", "anthropic/claude-sonnet-4.5",
// "claude-haiku-4-5-20251001"). A bare family name ("opus") gets the family's highest price, assumed. Unknown otherwise.
Pricing builtin_pricing(std::string_view model);
// The highest price of the table, price by price: what a model of a Claude provider counts as when the table has none.
Pricing highest_claude_pricing();
// 1, or p.longPromptFactor when the prompt of this one request is over p.longPromptAbove.
double prompt_price_factor(const Usage& u, const Pricing& p);
// Estimated cost in USD of ONE request (0 when pricing unknown).
double estimate_cost(const Usage& u, const Pricing& p);
// The sentence that says a cost of `model` is an estimate, for a price with `assumed` set.
std::string assumed_price_note(std::string_view model, const Pricing& p);

struct ChatRequest {
    std::string model;
    std::string effort;          // "low|medium|high|xhigh|max" or empty
    int maxTokens = 0;           // 0 = provider default
    std::string system;          // stable system prompt
    std::vector<ToolDef> tools;  // sorted by name by the caller for byte-stable caching
    std::vector<Message> messages;
    bool stream = false;
    u64 maxContextTokens = 0;  // > 0: the API summarizes earlier turns past this many input tokens (Anthropic only)
};

// Where the context of one model call went: the system prompt, the tool definitions and the conversation. Sizes are what the
// request carries (bytes of text and JSON); tokens are an estimate from them (kBytesPerToken), not the provider's count.
// The saving of the tool catalog (tool_catalog.h) shows as a smaller `toolBytes`.
struct ContextSplit {
    u64 systemBytes = 0;        // the system prompt, the tool catalog included
    u64 catalogBytes = 0;       // of systemBytes: the one-line catalog of the commands that are not offered in full
    u64 toolBytes = 0;          // the tool definitions (name, description, input schema)
    u64 conversationBytes = 0;  // messages so far: text, tool calls, tool results (a picture counts as a fixed size)
    int toolCount = 0;          // tools offered with their full definition
    int catalogCount = 0;  // commands that are only a line of the catalog (reachable through tool_describe / tool_call)
    bool known() const { return systemBytes || toolBytes || conversationBytes; }
    u64 totalBytes() const { return systemBytes + toolBytes + conversationBytes; }
    Json to_json() const;  // every size in bytes and estimated tokens
    static ContextSplit from_json(const Json& j);
};
inline constexpr double kBytesPerToken = 3.75;  // the same estimate AI_COSTS.md uses for text and JSON
u64 estimate_tokens(u64 bytes);
// The split of a request about to be sent. catalogBytes and catalogCount stay 0: only the caller knows them.
ContextSplit estimate_context(const ChatRequest& req);

struct ChatResponse {
    Message message;  // assistant message (raw filled in)
    StopReason stopReason = StopReason::EndTurn;
    std::string rawStopReason;
    Usage usage;
    u64 contextTokens = 0;  // input + cache of the call that answered, when the provider tells it apart from `usage`
    std::string model;
    std::string refusalCategory;  // only when stopReason == Refusal
    std::string refusalExplanation;
};

// Streaming callbacks (all optional).
struct ChatHooks {
    std::function<void(std::string_view)> onText;
    std::function<void(std::string_view)> onThinking;
    std::function<void(const std::string& toolName)> onToolUseStart;
    std::function<void(const std::string& message)> onRetry;  // transient failure, about to retry
};

// One rate-limit window of a plan, as CLI agents report them: "five_hour" is the session limit, "seven_day" the weekly
// one; other names may appear (a CLI can add windows at any time), so UIs treat names generically.
struct LimitWindow {
    std::string name;
    double usedFraction = -1;  // 0..1; negative = the CLI did not say
    i64 resetsAt = 0;          // epoch seconds when the window resets; 0 = unknown
};

// An event for UIs. Emitted by AgentSession and by CLI agents.
struct AgentEvent {
    enum class Type { SessionStart, TextDelta, ThinkingDelta, ToolStart, ToolEnd, Usage, Info, Done, Error };
    Type type = Type::Info;
    int depth = 0;     // 0 = main session, 1 = delegated sub-session
    std::string role;  // orchestrator|worker|fast|artist|audio|artCritic|reviewer|cli
    std::string text;  // text delta / info / error message / final text
    std::string toolName;
    std::string
        toolId;  // the provider's id of the tool call (ToolStart and its ToolEnd share it); "" when the agent gives none
    Json toolInput;
    Json toolResult;
    bool isError = false;
    ai::Usage usage;     // cumulative for Type::Usage
    double costUsd = 0;  // cumulative for Type::Usage / Done
    double assetCostUsd =
        0;  // Type::Done: the estimated dollars the run's tool calls spent on generated assets (SessionResult::assetCostUsd)
    // Type::Usage from a CLI agent: costUsd is the engine's running estimate (the price table applied to the tokens seen
    // so far), not yet the CLI's own total. The CLI's total replaces it when the run's result arrives. From an API provider:
    // part of costUsd was counted at an assumed price (SessionResult::costNote says which).
    bool costIsEstimate = false;
    // Set by a host that forwards the events of several runs (the editor, for ai.run sub-agents): which run this
    // event belongs to. Empty = the session itself.
    std::string runId;
    // Type::Usage only. An event may carry just one of these (the others stay empty / 0 = "nothing new"):
    std::vector<LimitWindow> limits;  // plan windows the CLI reported (merge them by name)
    u64 contextTokens = 0;            // tokens in the model's context after its last call (input + cache)
    u64 contextWindow = 0;            // size of the model's context window
    ContextSplit contextSplit;  // the built-in agent: where the context of the call went (known() false = not told)
};
const char* event_type_name(AgentEvent::Type t);
// One short line saying what an event means for someone watching ("running Bash (cmake --build build)", "writing",
// "thinking"); "" for events that say nothing new (tool results, the system init). Used for the progress an ai.run call
// reports to its MCP client and for the activity line of the editor's AI panel.
std::string describe_agent_event(const AgentEvent& e);
using EventHandler = std::function<void(const AgentEvent&)>;

}  // namespace fa::ai
