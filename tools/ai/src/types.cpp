#include "fa/core/fs.h"
#include "fa/ai/types.h"

#include <algorithm>
#include <cstdio>
#include <filesystem>
#include <fstream>
#include <iterator>

#include "fa/core/strings.h"
#include "util.h"

namespace fa::ai {

using namespace util;

Message Message::user(std::string text, std::vector<ImageData> images) {
    Message m;
    m.role = Role::User;
    m.text = std::move(text);
    m.images = std::move(images);
    return m;
}

std::string image_media_type_for_path(std::string_view path) {
    const std::size_t dot = path.rfind('.');
    if (dot == std::string_view::npos) return {};
    const std::string ext = lower(std::string(path.substr(dot + 1)));
    if (ext == "png") return "image/png";
    if (ext == "jpg" || ext == "jpeg") return "image/jpeg";
    if (ext == "gif") return "image/gif";
    if (ext == "webp") return "image/webp";
    return {};
}

Result<ImageData> load_image_data(const std::string& path) {
    const std::string mediaType = image_media_type_for_path(path);
    if (mediaType.empty()) {
        return make_error("'" + path + "' is not an image type the AI accepts",
                          "Use a .png, .jpg, .jpeg, .gif or .webp file.");
    }
    // The path is UTF-8 (the editor passes what the OS dialog gave it); path(std::string) would read it as ANSI on Windows.
    fa::fs::ReadStream in(
        std::filesystem::path(std::u8string(reinterpret_cast<const char8_t*>(path.data()), path.size())),
        std::ios::binary);
    if (!in)
        return make_error("Cannot read the image '" + path + "'",
                          "Does the file still exist, and can this user read it?");
    const std::string bytes((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    if (bytes.empty()) return make_error("The image '" + path + "' is empty", "Attach a different file.");
    return ImageData{mediaType, fa::base64_encode(bytes.data(), bytes.size())};
}

Json saved_message_json(const Message& m) {
    Json j = Json::object({{"role", m.role == Role::User ? "user" : "assistant"}, {"text", m.text}});
    if (!m.toolCalls.empty()) {
        Json calls = Json::array();
        for (const auto& c : m.toolCalls) {
            Json cj = Json::object({{"id", c.id}, {"name", c.name}, {"input", c.input}});
            if (!c.inputError.empty()) cj["inputError"] = c.inputError;
            calls.push_back(std::move(cj));
        }
        j["toolCalls"] = std::move(calls);
    }
    if (!m.toolResults.empty()) {
        Json results = Json::array();
        for (const auto& r : m.toolResults) {
            std::string content = r.content;
            Json rj = Json::object({{"toolUseId", r.toolUseId}, {"isError", r.isError}});
            if (!r.images.empty()) {
                content += "\n[" + std::to_string(r.images.size()) +
                           " image(s) returned here are not kept in the saved conversation]";
            }
            rj["content"] = std::move(content);
            results.push_back(std::move(rj));
        }
        j["toolResults"] = std::move(results);
    }
    if (!m.raw.is_null()) j["raw"] = m.raw;
    if (!m.images.empty()) {
        j["text"] = m.text + (m.text.empty() ? "" : "\n") + "[" + std::to_string(m.images.size()) +
                    " image(s) attached here are not kept in the saved conversation]";
    }
    return j;
}

Message message_from_json(const Json& j) {
    Message m;
    m.role = str(j, "role") == "assistant" ? Role::Assistant : Role::User;
    m.text = str(j, "text");
    if (const Json* calls = child(j, "toolCalls"); calls && calls->is_array()) {
        for (const auto& c : *calls) {
            ToolCall tc;
            tc.id = str(c, "id");
            tc.name = str(c, "name");
            if (const Json* in = child(c, "input")) tc.input = *in;
            tc.inputError = str(c, "inputError");
            m.toolCalls.push_back(std::move(tc));
        }
    }
    if (const Json* results = child(j, "toolResults"); results && results->is_array()) {
        for (const auto& r : *results) {
            ToolResult tr;
            tr.toolUseId = str(r, "toolUseId");
            tr.content = str(r, "content");
            tr.isError = flag(r, "isError");
            m.toolResults.push_back(std::move(tr));
        }
    }
    if (const Json* raw = child(j, "raw")) m.raw = *raw;
    return m;
}

Message Message::tool_results(std::vector<ToolResult> results) {
    Message m;
    m.role = Role::User;
    m.toolResults = std::move(results);
    return m;
}

const char* stop_reason_name(StopReason r) {
    switch (r) {
        case StopReason::EndTurn: return "end_turn";
        case StopReason::ToolUse: return "tool_use";
        case StopReason::MaxTokens: return "max_tokens";
        case StopReason::PauseTurn: return "pause_turn";
        case StopReason::Refusal: return "refusal";
        case StopReason::Other: return "other";
    }
    return "other";
}

const char* event_type_name(AgentEvent::Type t) {
    switch (t) {
        case AgentEvent::Type::SessionStart: return "session_start";
        case AgentEvent::Type::TextDelta: return "text";
        case AgentEvent::Type::ThinkingDelta: return "thinking";
        case AgentEvent::Type::ToolStart: return "tool_start";
        case AgentEvent::Type::ToolEnd: return "tool_end";
        case AgentEvent::Type::Usage: return "usage";
        case AgentEvent::Type::Info: return "info";
        case AgentEvent::Type::Done: return "done";
        case AgentEvent::Type::Error: return "error";
    }
    return "info";
}

Usage& Usage::operator+=(const Usage& o) {
    inputTokens += o.inputTokens;
    outputTokens += o.outputTokens;
    cacheCreationTokens += o.cacheCreationTokens;
    cacheReadTokens += o.cacheReadTokens;
    return *this;
}

Json Usage::to_json() const {
    return Json::object({{"inputTokens", inputTokens},
                         {"outputTokens", outputTokens},
                         {"cacheCreationTokens", cacheCreationTokens},
                         {"cacheReadTokens", cacheReadTokens}});
}

u64 estimate_tokens(u64 bytes) { return static_cast<u64>(static_cast<double>(bytes) / kBytesPerToken + 0.5); }

Json ContextSplit::to_json() const {
    return Json::object({{"systemBytes", systemBytes},
                         {"catalogBytes", catalogBytes},
                         {"toolBytes", toolBytes},
                         {"conversationBytes", conversationBytes},
                         {"systemTokens", estimate_tokens(systemBytes)},
                         {"toolTokens", estimate_tokens(toolBytes)},
                         {"conversationTokens", estimate_tokens(conversationBytes)},
                         {"totalTokens", estimate_tokens(totalBytes())},
                         {"toolCount", toolCount},
                         {"catalogCount", catalogCount}});
}

ContextSplit ContextSplit::from_json(const Json& j) {
    ContextSplit c;
    if (!j.is_object()) return c;
    auto u = [&](const char* key) {
        auto it = j.find(key);
        return (it != j.end() && it->is_number()) ? static_cast<u64>(it->get<double>()) : u64(0);
    };
    c.systemBytes = u("systemBytes");
    c.catalogBytes = u("catalogBytes");
    c.toolBytes = u("toolBytes");
    c.conversationBytes = u("conversationBytes");
    c.toolCount = static_cast<int>(u("toolCount"));
    c.catalogCount = static_cast<int>(u("catalogCount"));
    return c;
}

ContextSplit estimate_context(const ChatRequest& req) {
    constexpr u64 kImageBytes = 4000;  // a picture costs about a thousand tokens whatever its base64 length
    constexpr u64 kToolOverhead = 60;  // the JSON around a definition: keys, quotes, braces
    auto dump = [](const Json& j) { return j.dump(-1, ' ', false, Json::error_handler_t::replace).size(); };
    ContextSplit c;
    c.systemBytes = req.system.size();
    for (const ToolDef& t : req.tools) {
        c.toolBytes += t.name.size() + t.description.size() + dump(t.inputSchema) + kToolOverhead;
        ++c.toolCount;
    }
    for (const Message& m : req.messages) {
        c.conversationBytes += m.text.size() + m.images.size() * kImageBytes;
        if (m.raw.is_array()) {
            c.conversationBytes += dump(m.raw);
        } else {
            for (const ToolCall& call : m.toolCalls) c.conversationBytes += call.name.size() + dump(call.input);
        }
        for (const ToolResult& r : m.toolResults)
            c.conversationBytes += r.content.size() + r.images.size() * kImageBytes;
    }
    return c;
}

namespace {

// USD per 1M tokens, from https://platform.claude.com/docs/en/about-claude/pricing (read 2026-12-22); cacheWrite is the
// 5-minute write. `version` is major * 10 + minor. Estimates only.
struct ClaudePrice {
    std::string_view family;
    int version;
    double input, output, cacheRead, cacheWrite;
    u64 longPromptAbove = 0;
    double longPromptFactor = 1;
};
constexpr ClaudePrice kClaudePrices[] = {
    {"fable", 52, 8, 40, 0.20, 10},     {"fable", 51, 10, 50, 0.25, 12.5},
    {"fable", 50, 10, 50, 1.0, 12.5},   {"mythos", 52, 8, 40, 0.20, 10},
    {"mythos", 51, 10, 50, 0.25, 12.5}, {"mythos", 50, 10, 50, 1.0, 12.5},
    {"opus", 56, 4, 20, 0.20, 5},       {"opus", 55, 4, 20, 0.20, 5},
    {"opus", 50, 5, 25, 0.50, 6.25},    {"opus", 48, 5, 25, 0.50, 6.25},
    {"opus", 47, 5, 25, 0.50, 6.25},    {"opus", 46, 5, 25, 0.50, 6.25},
    {"opus", 45, 5, 25, 0.50, 6.25},    {"opus", 41, 15, 75, 1.50, 18.75},
    {"opus", 40, 15, 75, 1.50, 18.75},  {"sonnet", 56, 2, 10, 0.10, 2.5},
    {"sonnet", 55, 2, 10, 0.10, 2.5},   {"sonnet", 50, 2, 10, 0.20, 2.5},
    {"sonnet", 46, 3, 15, 0.30, 3.75},  {"sonnet", 45, 3, 15, 0.30, 3.75},
    {"sonnet", 40, 3, 15, 0.30, 3.75},  {"haiku", 55, 0.10, 0.50, 0.01, 0.125, 100000, 5},
    {"haiku", 45, 1, 5, 0.10, 1.25},
};

Pricing to_pricing(const ClaudePrice& c) {
    Pricing p{c.input, c.output, c.cacheRead, c.cacheWrite, true};
    p.longPromptAbove = c.longPromptAbove;
    p.longPromptFactor = c.longPromptFactor;
    return p;
}

// The highest of each price in the rows of one family ("" = every row), assumed.
Pricing highest_of(std::string_view family) {
    Pricing p;
    for (const ClaudePrice& c : kClaudePrices) {
        if (!family.empty() && c.family != family) continue;
        p.input = std::max(p.input, c.input);
        p.output = std::max(p.output, c.output);
        p.cacheRead = std::max(p.cacheRead, c.cacheRead);
        p.cacheWrite = std::max(p.cacheWrite, c.cacheWrite);
    }
    p.known = p.assumed = true;
    return p;
}

// The version written right after the family name: "-5-5", "-4.5", "-5", "-4-20250514" (a date is not a minor
// version). 0 when there is none.
int version_after(std::string_view model, std::size_t at) {
    auto digits = [&](std::size_t from) {
        std::size_t n = 0;
        while (from + n < model.size() && model[from + n] >= '0' && model[from + n] <= '9') ++n;
        return n;
    };
    if (at >= model.size() || model[at] != '-' || digits(at + 1) != 1) return 0;
    const int major = model[at + 1] - '0';
    int minor = 0;
    const std::size_t next = at + 2;
    if (next < model.size() && (model[next] == '-' || model[next] == '.') && digits(next + 1) == 1)
        minor = model[next + 1] - '0';
    return major * 10 + minor;
}

}  // namespace

Pricing builtin_pricing(std::string_view model) {
    const std::string_view bare = model.substr(0, model.find('['));  // "sonnet[1m]" is "sonnet"
    for (const ClaudePrice& c : kClaudePrices) {
        if (bare == c.family) return highest_of(c.family);
        const std::size_t at = model.find(c.family);
        if (at != std::string_view::npos && version_after(model, at + c.family.size()) == c.version)
            return to_pricing(c);
    }
    return {};
}

Pricing highest_claude_pricing() { return highest_of({}); }

double prompt_price_factor(const Usage& u, const Pricing& p) {
    const u64 prompt = u.inputTokens + u.cacheReadTokens + u.cacheCreationTokens;
    return p.longPromptAbove > 0 && prompt > p.longPromptAbove ? p.longPromptFactor : 1.0;
}

double estimate_cost(const Usage& u, const Pricing& p) {
    if (!p.known) return 0;
    return prompt_price_factor(u, p) *
           (static_cast<double>(u.inputTokens) * p.input + static_cast<double>(u.outputTokens) * p.output +
            static_cast<double>(u.cacheReadTokens) * p.cacheRead +
            static_cast<double>(u.cacheCreationTokens) * p.cacheWrite) /
           1e6;
}

std::string assumed_price_note(std::string_view model, const Pricing& p) {
    char rates[64];
    std::snprintf(rates, sizeof rates, "$%g input / $%g output", p.input, p.output);
    return "No price is listed for the model '" + std::string(model) +
           "', so its cost is an estimate at the highest listed price (" + rates +
           " per million tokens) and may be far above the real one; set \"pricing\" on the provider in "
           "~/.factoria/ai.json for its price.";
}

}  // namespace fa::ai

namespace fa::ai {

namespace {

std::string shorten(std::string text, std::size_t max) {
    for (char& c : text)
        if (c == '\n' || c == '\r' || c == '\t') c = ' ';
    const std::size_t first = text.find_first_not_of(' ');
    text = first == std::string::npos ? std::string() : text.substr(first);
    if (text.size() > max) {
        std::size_t cut = max;
        while (cut > 0 && (static_cast<unsigned char>(text[cut]) & 0xC0) == 0x80)
            --cut;  // not inside a UTF-8 character
        text = text.substr(0, cut) + "...";
    }
    return text;
}

}  // namespace

std::string describe_agent_event(const AgentEvent& e) {
    switch (e.type) {
        case AgentEvent::Type::ToolStart: {
            std::string name = e.toolName;
            if (name.rfind("mcp__factoria__", 0) == 0) name = name.substr(15);  // "scene_spawn"
            std::string detail;
            if (e.toolInput.is_object()) {
                for (const char* key :
                     {"command", "description", "file_path", "path", "pattern", "url", "name", "task"}) {
                    if (e.toolInput.contains(key) && e.toolInput[key].is_string() &&
                        !e.toolInput[key].get<std::string>().empty()) {
                        detail = shorten(e.toolInput[key].get<std::string>(), 60);
                        break;
                    }
                }
            }
            return "running " + name + (detail.empty() ? std::string() : " (" + detail + ")");
        }
        case AgentEvent::Type::TextDelta: return "writing";
        case AgentEvent::Type::ThinkingDelta: return "thinking";
        case AgentEvent::Type::Usage: {
            // The tokens and cost so far ride along: a terminal that tails a sub-agent's progress sees what it spends.
            if (e.usage.total() == 0) return "working";
            char cost[32] = "";
            if (e.costUsd > 0) std::snprintf(cost, sizeof cost, ", $%.2f", e.costUsd);
            return "working (" + std::to_string((e.usage.total() + 500) / 1000) + "k tokens" + cost + ")";
        }
        case AgentEvent::Type::Error: return "error: " + shorten(e.text, 100);
        case AgentEvent::Type::Info: return shorten(e.text, 100);
        case AgentEvent::Type::Done: return "finished";
        case AgentEvent::Type::SessionStart: return "started";
        case AgentEvent::Type::ToolEnd: break;
    }
    return {};
}

}  // namespace fa::ai
