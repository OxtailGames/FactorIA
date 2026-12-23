#include "fa/ai/session.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <ctime>
#include <filesystem>
#include <fstream>
#include <mutex>

#include "fa/ai/extension_plan.h"
#include "fa/ai/hooks.h"
#include "fa/ai/memory_consolidate.h"
#include "fa/ai/project_settings.h"
#include "fa/ai/retrospective.h"
#include "fa/ai/savers.h"
#include "fa/ai/tool_catalog.h"
#include "fa/core/date.h"
#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/core/screenshot_files.h"
#include "fa/core/strings.h"
#include "fa/tooling/project_trust.h"
#include "util.h"

namespace fa::ai {

namespace fsys = std::filesystem;
using namespace util;

namespace {

constexpr std::size_t kMaxToolResultChars = 60000;
constexpr const char* kPlaceholderModel = "CHANGE_ME";

class Transcript {
public:
    void open(const std::string& projectDir, const std::string& name) {
        if (projectDir.empty()) return;
        std::error_code ec;
        fsys::path dir = fsys::path(projectDir) / ".factoria" / "ai" / "sessions";
        fsys::create_directories(dir, ec);
        path_ = (dir / (name + ".jsonl")).generic_string();  // forward slashes on every OS (stable for tools/AIs)
        f_.open(path_, std::ios::binary | std::ios::app);
        if (!f_) path_.clear();
    }
    // Every line gets "t", the UTC time it was written ("2026-10-30T14:03:22.481Z"), unless the caller set one.
    void write(Json line) {
        if (!f_.is_open()) return;
        const std::int64_t now = unix_time_ms_now();
        if (!line.contains("t")) line["t"] = iso_utc_ms(now);
        f_ << dump(line) << "\n";
        f_.flush();
        lastMs_ = now;
    }
    // An event of a CLI agent. Adds "ms": a thinking event, the time since the line before it (the model was thinking
    // that long, also when the text is hidden and the event has none); a tool_end, the time since its tool_start (the
    // tool's own duration, matched by the tool call id, else the oldest running tool of that name).
    void write_event(const AgentEvent& ev, Json line) {
        if (!f_.is_open()) return;
        const std::int64_t now = unix_time_ms_now();
        if (ev.type == AgentEvent::Type::ThinkingDelta && lastMs_ > 0)
            line["ms"] = std::max<std::int64_t>(0, now - lastMs_);
        if (ev.type == AgentEvent::Type::ToolStart) {
            running_.push_back({ev.toolId, ev.toolName, now});
        } else if (ev.type == AgentEvent::Type::ToolEnd) {
            for (auto it = running_.begin(); it != running_.end(); ++it) {
                if (ev.toolId.empty() ? it->name == ev.toolName : it->id == ev.toolId) {
                    line["ms"] = std::max<std::int64_t>(0, now - it->startMs);
                    running_.erase(it);
                    break;
                }
            }
        }
        if (!ev.toolId.empty()) line["id"] = ev.toolId;
        write(std::move(line));
    }
    const std::string& path() const { return path_; }

private:
    struct Running {
        std::string id, name;
        std::int64_t startMs = 0;
    };
    std::ofstream f_;
    std::string path_;
    std::int64_t lastMs_ = 0;
    std::vector<Running> running_;
};

// "20261014-153012", with "-2", "-3"... when another session of this process already took that second: several runs started
// together (the editor runs more than one chat at a time) must not append to one transcript file.
std::string make_stamp() {
    static std::mutex mu;
    static std::time_t lastSecond = 0;
    static int sameSecond = 0;
    auto t = std::time(nullptr);
    int sequence = 0;
    {
        std::lock_guard<std::mutex> lock(mu);
        sameSecond = (t == lastSecond) ? sameSecond + 1 : 0;
        lastSecond = t;
        sequence = sameSecond;
    }
    std::tm tm{};
#ifdef _WIN32
    localtime_s(&tm, &t);
#else
    localtime_r(&t, &tm);
#endif
    char buf[32];
    std::strftime(buf, sizeof buf, "%Y%m%d-%H%M%S", &tm);
    return sequence == 0 ? std::string(buf) : std::string(buf) + "-" + std::to_string(sequence + 1);
}

std::string clip_text(std::string s, std::size_t n) {
    if (s.size() > n) {
        const std::size_t total = s.size();
        s.resize(n);
        s += "\n...[truncated " + std::to_string(total - n) + " chars]";
    }
    return s;
}

}  // namespace

Json SessionResult::to_json() const {
    Json j = Json::object({{"ok", ok},
                           {"finalText", finalText},
                           {"stopReason", stopReason},
                           {"error", error},
                           {"hint", hint},
                           {"usage", usage.to_json()},
                           {"costUsd", costUsd},
                           {"assetCostUsd", std::round(assetCostUsd * 10000.0) / 10000.0},
                           {"turns", turns},
                           {"transcript", transcriptPath}});
    if (!conversation.cliSessionId.empty()) j["sessionId"] = conversation.cliSessionId;
    if (!escalations.empty()) j["escalations"] = Json(escalations);
    if (!costNote.empty()) j["costNote"] = costNote;
    return j;
}

Json Conversation::to_json() const {
    Json hist = Json::array();
    for (const auto& m : history) hist.push_back(saved_message_json(m));
    return Json::object({{"key", key}, {"cliSessionId", cliSessionId}, {"cliCostUsd", cliCostUsd}, {"history", hist}});
}

Conversation Conversation::from_json(const Json& j) {
    Conversation c;
    c.key = str(j, "key");
    c.cliSessionId = str(j, "cliSessionId");
    c.cliCostUsd = num(j, "cliCostUsd");
    if (const Json* hist = child(j, "history"); hist && hist->is_array()) {
        for (const auto& m : *hist) c.history.push_back(message_from_json(m));
    }
    return c;
}

// The ai.* commands are for people (they start other agents or spend money); ai.review_feedback is the exception: the agent that
// writes a feedback entry's `share` text checks it with it.
bool is_agent_tool_excluded(std::string_view name) {
    // The project memory is the one part of ai.* an agent uses: it remembers what the user decides (ai.memory_set).
    return fa::starts_with(name, "ai.") && name != "ai.review_feedback" && name != "ai.memory" &&
           name != "ai.memory_set" && name != "ai.memory_delete";
}

std::string tool_name_for_command(std::string_view name) {
    std::string out(name);
    for (auto& c : out) {
        if (!(std::isalnum(static_cast<unsigned char>(c)) || c == '_' || c == '-')) c = '_';
    }
    return out;
}

bool is_read_only_tool(const CommandInfo& info) {
    if (info.readOnly) return true;
    // Playing the game changes the running session, not the project's files.
    static const char* const kPlay[] = {
        "game.step", "game.input", "game.click", "game.pause", "game.resume", "game.screenshot", "scene.load",
        "scene.reload", "ui.set_text_scale", "ui.set_scale", "ui.set_slider", "ui.check_layout", "i18n.set_language",
        "screen.set_safe_area",
        // The game reviewers' automatic player: a headless run of the game with a bot that writes only
        // a session under .factoria/sessions/ (play.sessions / play.report read it); it changes no
        // file of the project, so the read-only roles may start it. Only the reviewer's prompt
        // tells it to (the art critic has no use for it).
        "play.auto",
        // One PNG of poses / frames (a filmstrip): {read, state}, so not readOnly. By default it is
        // an engine-chosen temporary picture under .factoria/; a `path` needs writeProject, which
        // these roles lack. The art critic and the reviewers look at an animation or an effect.
        "anim.filmstrip", "vfx.filmstrip", "anim.exposure",
        // What changed between two pictures (game.screenshot_diff: regions + a picture, temporary unless `path`, which needs
        // writeProject) and between two scenes (scene.diff).
        "game.screenshot_diff", "scene.diff",
        // The commands that look at an asset or a sound (M92.1b2a): they are {read,state}, not readOnly,
        // because each can also keep its picture at a caller-given path. By default they write only an
        // engine-chosen temporary picture; a path of the caller (`out`, `path`, `pictureOut`) needs
        // writeProject, which these roles lack (the registry refuses it with capability_denied).
        "model.preview", "model.compare_reference", "assets.contact_sheet", "assets.preview_sheet",
        "assets.preview_in_scene", "assets.check_art", "assets.check_set", "audio.render", "assets.spectrogram",
        "assets.check_mix", "music.info", "music.check", "music.mix", "anim3d.preview", "skin3d.preview"};
    for (const char* name : kPlay) {
        // The play commands also have to fit the critics' capability set (role_capabilities): one that declares more (a process,
        // the network) is not a play command, whatever its name.
        if (info.name == name) return role_capabilities(kRoleReviewer).has_all(info.capabilities);
    }
    return false;
}

std::string mcp_tool_name_for(std::string_view commandName) {
    std::string out = tool_name_for_command(commandName);
    if (out.size() > 64) out.resize(64);
    return out;
}

bool cli_offers_ai_run(bool mayDelegate, int depth, bool viaEditorEndpoint) {
    return mayDelegate && !(depth > 0 && viaEditorEndpoint);
}

std::vector<std::string> cli_disallowed_tools(const CommandRegistry& registry, std::string_view role,
                                              bool canDelegate) {
    std::vector<std::string> out = {"Agent", "Task"};
    if (!canDelegate) out.push_back("mcp__factoria__ai_run");
    out.push_back("mcp__factoria__ai_review");
    const bool review = is_review_role(role);
    const CapabilitySet granted = role_capabilities(role);
    if (review) {
        for (const char* t : {"Edit", "MultiEdit", "Write", "NotebookEdit", "Bash"}) out.push_back(t);
    }
    for (const CommandInfo* info : registry.list()) {
        if (info->name == "ai.run" || info->name == "ai.review") continue;  // already listed
        // A critic gets the observing and playing commands; every role loses the commands its capabilities do not cover
        // (the editor's endpoint and `factoria mcp` refuse them too: FACTORIA_CAPABILITIES).
        if ((review && !is_read_only_tool(*info)) || !granted.has_all(info->capabilities))
            out.push_back("mcp__factoria__" + mcp_tool_name_for(info->name));
    }
    return out;
}

ToolDef delegate_tool_def() {
    ToolDef d;
    d.name = kDelegateTool;
    d.description =
        "Delegate a self-contained task to a sub-agent with its own context and a cheaper model. role \"worker\" "
        "implements features and fixes; role \"fast\" does small mechanical edits; role \"artist\" makes the game's "
        "art (images, textures, sprites, models, the look); role \"audio\" makes its sound effects, music, voice "
        "and mixing. The sub-agent has the same tools but cannot delegate and does not see this conversation: include "
        "all needed context in `task`. Returns the sub-agent's final report. (Art critics and game reviewers are not "
        "available here: the user asks for reviews.)";
    d.inputSchema =
        Json::parse(R"({"type":"object","properties":{"role":{"type":"string","enum":["worker","fast","artist","audio"],
            "description":"Which sub-agent runs the task."},"task":{"type":"string","description":"Complete task description with file paths and acceptance criteria."}},
            "required":["role","task"],"additionalProperties":false})");
    return d;
}

std::vector<ToolDef> tools_from_registry(const CommandRegistry& registry, bool withDelegate, bool readOnly) {
    std::vector<ToolDef> tools;
    for (const CommandInfo* info : registry.list()) {  // sorted by name
        if (is_agent_tool_excluded(info->name)) continue;
        if (readOnly && !is_read_only_tool(*info)) continue;
        tools.push_back(tool_def_for_command(*info));
    }
    if (withDelegate) tools.push_back(delegate_tool_def());
    std::stable_sort(tools.begin(), tools.end(), [](const ToolDef& a, const ToolDef& b) { return a.name < b.name; });
    return tools;
}

std::string cancel_cause_text(const std::string& cause) {
    static const std::map<std::string, std::string> words = {
        {"user_stop", "the user pressed Stop"},
        {"stuck_stop", "the user pressed Stop on the no-activity warning"},
        {"watchdog_process_gone", "the editor's watchdog thought the agent process was gone"},
        {"activity_check_process_gone", "Check activity found the agent process gone"},
        {"project_closed", "the project was closed"},
        {"editor_closing", "the editor was closing"},
        {"editor_restart", "the editor was restarting"},
        {"run_ended", "the run had already ended"},
        {"client_cancelled", "the MCP client cancelled the request (notifications/cancelled)"},
    };
    auto it = words.find(cause);
    return it != words.end() ? it->second : cause;
}

std::string cancelled_message(const std::string& cause) {
    return cause.empty() ? std::string("cancelled") : "cancelled: " + cancel_cause_text(cause);
}

AgentSession::AgentSession(CommandRegistry& registry, AiConfig config, SessionOptions options)
    : registry_(registry), config_(std::move(config)), opt_(std::move(options)) {
    factory_ = [](const ProviderConfig& pc) { return make_chat_provider(pc); };
}

void AgentSession::emit(AgentEvent e, int depth, const std::string& role) {
    e.depth = depth;
    if (e.role.empty()) e.role = role;
    if (onEvent_) onEvent_(e);
}

void AgentSession::add_usage(const Usage& u, double cost) {
    totalUsage_ += u;
    totalCost_ += cost;
}

std::string AgentSession::note_assumed_price(const std::string& model, const Pricing& p, const Usage& u) {
    if (!p.assumed || u.total() == 0 || assumedPriceNotes_.count(model)) return {};
    return assumedPriceNotes_[model] = assumed_price_note(model, p);
}

std::string AgentSession::cost_note() const {
    std::string out;
    for (const auto& [model, note] : assumedPriceNotes_) out += (out.empty() ? "" : " ") + note;
    return out;
}

bool AgentSession::over_budget(std::string& why) const { return over_budget(totalUsage_, totalCost_, why); }

bool AgentSession::over_budget(const Usage& usageNow, double costNow, std::string& why) const {
    double maxCost = opt_.maxCostUsd >= 0 ? opt_.maxCostUsd : config_.limits.maxCostUsd;
    u64 maxTokens = opt_.maxTotalTokens > 0 ? opt_.maxTotalTokens : config_.limits.maxTotalTokens;
    if (maxCost > 0 && costNow >= maxCost) {
        why = "Cost budget reached ($" + std::to_string(costNow) + " >= $" + std::to_string(maxCost) + ")";
        if (const std::string note = cost_note(); !note.empty()) why += ". " + note;
        return true;
    }
    if (maxTokens > 0 && usageNow.total() >= maxTokens) {
        why = "Token budget reached (" + std::to_string(usageNow.total()) + " >= " + std::to_string(maxTokens) + ")";
        return true;
    }
    return false;
}

SessionResult AgentSession::run(const std::string& task, const std::vector<std::string>& imageFiles) {
    totalUsage_ = {};
    totalCost_ = 0;
    totalAssetCost_ = 0;
    assumedPriceNotes_.clear();
    delegateCount_ = 0;
    stamp_ = make_stamp();
    images_.clear();
    imagePaths_.clear();
    SessionResult r;
    runInRecord_.reset();
    trustWarned_ = false;
    const ScopedRunProjectTrust runTrust(run_in_record());
    for (const auto& path : imageFiles) {
        auto img = load_image_data(path);
        if (!img) {
            r.stopReason = "error";
            r.error = img.error().message;
            r.hint = img.error().hint;
            r.conversation = opt_.conversation;
            break;
        }
        images_.push_back(std::move(*img));
        imagePaths_.push_back(path);
    }
    if (r.error.empty()) r = run_role(opt_.role, task, opt_.startDepth);
    r.escalations = escalationLog_;
    if (r.conversation.key.empty()) r.conversation = opt_.conversation;  // nothing ran: the conversation is as it was
    maybe_retrospective(r);
    r.usage = totalUsage_;
    r.costUsd = totalCost_;
    r.assetCostUsd = totalAssetCost_;
    AgentEvent e;
    e.type = r.ok ? AgentEvent::Type::Done : AgentEvent::Type::Error;
    e.text = r.ok ? r.finalText : r.error;
    e.isError = !r.ok;
    e.usage = totalUsage_;
    e.costUsd = totalCost_;
    e.assetCostUsd = totalAssetCost_;
    emit(e, 0, opt_.role);
    // After the answer is out (the chat does not look hung while the memory is tidied); its cost, when a model was asked, still
    // counts in the totals returned.
    maybe_consolidate_memory(r);
    r.usage = totalUsage_;
    r.costUsd = totalCost_;
    r.costNote = cost_note();
    return r;
}

void AgentSession::maybe_retrospective(const SessionResult& r) {
    if (r.stopReason == "cancelled" || !opt_.saveTranscript || opt_.projectDir.empty()) return;
    if (retrospective_running_here() || !retrospective_due(config_.savers, r.turns, totalCost_)) return;
    RetrospectiveOptions ro;
    ro.idPrefix =
        stamp_ +
        "-";  // this run's own transcripts (<stamp>-<role>...): the dash keeps a stamp that merely starts the same out
    if (factoryInjected_) ro.providerFactory = factory_;
    if (opt_.env) ro.runtime.env = opt_.env;
    ro.cancel = cancel_;
    ro.onUsage = [this](const Usage& u, double cost) { add_usage(u, cost); };
    ro.onAssumedPrice = [this](const std::string& m, const Pricing& p, const Usage& u) { note_assumed_price(m, p, u); };
    auto result = run_retrospective(config_, ro, opt_.projectDir);
    AgentEvent info;
    info.type = AgentEvent::Type::Info;
    if (!result.ok())
        info.text = result.error().message == "cancelled" ? "Retrospective stopped: nothing was filed."
                                                          : "Retrospective skipped: " + result.error().message;
    else if (!result->filed.empty() || !result->facts.empty() || !result->fixCheckProblem.empty())
        info.text =
            "Retrospective: " + result->note +
            (result->fixCheckProblem.empty() ? "" : (result->note.empty() ? "" : " ") + result->fixCheckProblem);
    else
        return;  // nothing to say: the run did not waste anything worth a report
    emit(info, 0, opt_.role);
}

bool AgentSession::may_delegate(const std::string& role, int depth) const {
    if (!opt_.allowDelegation || !config_.can_delegate_to_anyone() || is_review_role(role)) return false;
    if (depth >= config_.limits.maxAgentDepth) return false;
    // A session at depth 0 (a chat or a run) delegates only as the orchestrator; an agent below it, of any role that is not a review
    // role, may while the depth limit allows (ai.run starts its role at the depth its caller passed: startDepth).
    return depth > 0 || role == kRoleOrchestrator;
}

namespace {
// An error that says nothing about the model's strength: the network or the account, not the answer. The providers word their
// errors in a fixed way (describe_http_error: "<Provider> API error <status> ...", "<Provider> request failed: ...", "transfer
// interrupted", "stream error", "overloaded_error"), so the text is what tells a transport, authentication or rate-limit error
// (no response, 401, 403, 404, 408, 429, 5xx) from the model's own failure (a 400, a broken answer). A model that is asked again
// after a dropped connection or a 429 has not failed.
bool is_transient_error(const std::string& message) {
    for (const char* marker : {" request failed:", " transfer interrupted:", "overloaded_error", "rate_limit_error",
                               " stream error", "stream ended before"})
        if (message.find(marker) != std::string::npos) return true;
    const std::string api = " API error ";
    const std::size_t at = message.find(api);
    if (at == std::string::npos) return false;
    std::size_t i = at + api.size();
    int status = 0, digits = 0;
    for (; i < message.size() && message[i] >= '0' && message[i] <= '9' && digits < 4; ++i, ++digits)
        status = status * 10 + (message[i] - '0');
    if (digits == 0) return false;  // "API error: <message>" (an error body on a 200): the model's call went wrong
    return status == 401 || status == 403 || status == 404 || status == 408 || status == 429 || status >= 500;
}

// What counts as a failure for escalation, in one place: the run ended in error, ran out of turns or was refused. A run the
// user cancelled or that stopped at a cost or token limit did not fail on the model's strength, and a finished one succeeded;
// an error of the network, the key or the rate limit (is_transient_error) did not either.
bool is_escalation_failure(const SessionResult& r) {
    if (r.ok) return false;
    if (r.stopReason == "error") return !is_transient_error(r.error);
    return r.stopReason == "max_turns" || r.stopReason == "refusal";
}
}  // namespace

void AgentSession::maybe_consolidate_memory(const SessionResult& r) {
    if (!r.ok || r.stopReason == "cancelled" || opt_.projectDir.empty())
        return;  // a run that failed or was stopped does not count
    std::string countProblem;
    if (!memory_note_run(opt_.projectDir, config_.memory.consolidateEveryRuns, &countProblem)) {
        if (!countProblem.empty()) {  // the count of this run was lost: say so, the run itself went well
            AgentEvent info;
            info.type = AgentEvent::Type::Info;
            info.text = "The project memory did not count this run toward its tidy-up: " + countProblem;
            emit(info, 0, opt_.role);
        }
        return;
    }
    ConsolidateOptions co;
    co.useModel = config_.memory.consolidateWithModel;  // the automatic pass is free unless the user opted in
    if (factoryInjected_) co.text.providerFactory = factory_;
    if (opt_.env) co.text.runtime.env = opt_.env;
    co.text.cancel = cancel_;
    co.text.onUsage = [this](const Usage& u, double cost) { add_usage(u, cost); };
    co.text.onAssumedPrice = [this](const std::string& m, const Pricing& p, const Usage& u) {
        note_assumed_price(m, p, u);
    };
    auto result = memory_consolidate(opt_.projectDir, config_, registry_, co);
    AgentEvent info;
    info.type = AgentEvent::Type::Info;
    if (!result.ok())
        info.text = "The project memory was not tidied: " + result.error().message;
    else if (result->changed)
        info.text = "Project memory tidied: " + result->summary() +
                    " (the old file is kept as memory.json.bak; `ai.memory` lists it).";
    else
        return;  // nothing to tidy
    emit(info, 0, opt_.role);
}

SessionResult AgentSession::run_role(const std::string& role, const std::string& task, int depth) {
    RoleConfig rc = config_.effective_role(role);  // a review role that is off runs on the orchestrator's model
    if (depth == opt_.startDepth) {
        if (!opt_.providerOverride.empty()) {
            rc.provider = opt_.providerOverride;
            if (opt_.modelOverride.empty()) {
                const ProviderConfig* p = config_.provider(rc.provider);
                rc.model = p ? p->defaultModel : "";
                if (p && p->kind == ProviderKind::Anthropic) {
                    rc.model = config_.effective_role(role).model;
                }
            }
        }
        if (!opt_.modelOverride.empty()) rc.model = opt_.modelOverride;
    }
    const ProviderConfig* pc = config_.provider(rc.provider);
    SessionResult res;
    if (!pc) {
        std::vector<std::string> names;
        for (const auto& [n, _] : config_.providers) names.push_back(n);
        res.stopReason = "error";
        res.error = "Role '" + role + "' uses unknown provider '" + rc.provider + "'";
        res.hint = fa::did_you_mean(rc.provider, names);
        return res;
    }
    // Escalation: the same role asked the same task failed `escalateAfterFailures` times in a row, so this attempt uses the next
    // stronger model of the same provider (stronger_model), once per step, up to limits.maxEscalations.
    const Limits& lim = config_.limits;
    const std::string key = role + '\n' + task;
    Json escalated;
    if (lim.escalateAfterFailures > 0 && lim.maxEscalations > 0) {
        EscalationState& st = escalation_[key];
        if (!st.model.empty()) {
            rc.model = st.model;
            // The banner and the log say it on every attempt that runs on the escalated model, not only the first.
            {
                escalated = Json::object(
                    {{"role", role}, {"from", st.fromModel}, {"to", st.model}, {"why", st.lastEscalationWhy}});
                AgentEvent info;
                info.type = AgentEvent::Type::Info;
                info.text = "Running " + role + " on " + st.model + ", escalated from " + st.fromModel + ": " +
                            st.lastEscalationWhy + ".";
                emit(info, depth, role);
            }
        }
        if (st.failures >= lim.escalateAfterFailures) {
            if (st.steps < lim.maxEscalations) {
                auto next = stronger_model(pc->kind, rc.model);
                AgentEvent info;
                info.type = AgentEvent::Type::Info;
                if (next) {
                    escalated = Json::object({{"role", role},
                                              {"from", rc.model},
                                              {"to", *next},
                                              {"why", std::to_string(st.failures) + " failures in a row on this task" +
                                                          (st.lastWhy.empty() ? "" : " (last: " + st.lastWhy + ")")}});
                    info.text = "Escalating " + role + " from " + rc.model + " to " + *next + ": " +
                                escalated["why"].get<std::string>() + ".";
                    st.fromModel = rc.model;
                    st.lastEscalationWhy = escalated["why"].get<std::string>();
                    rc.model = *next;
                    st.model = *next;
                    ++st.steps;
                } else {
                    st.steps = lim.maxEscalations;  // said once: the next failures do not ask again
                    info.text = "Not escalating " + role + " after " + std::to_string(st.failures) +
                                " failures in a row: " + next.error().message + ". " + next.error().hint;
                }
                st.failures = 0;
                emit(info, depth, role);
                if (!escalated.is_null()) escalationLog_.push_back(escalated);
            }
        }
    }
    SessionResult out =
        is_cli_kind(pc->kind) ? run_cli(role, rc, *pc, task, depth) : run_chat(role, rc, *pc, task, depth);
    if (lim.escalateAfterFailures > 0 && lim.maxEscalations > 0) {
        if (out.ok) {
            escalation_.erase(key);  // a success resets the count and the climb
        } else if (is_escalation_failure(out)) {
            EscalationState& st = escalation_[key];
            ++st.failures;
            st.lastWhy = clip_text(out.error.empty() ? out.stopReason : out.error, 160);
        }
    }
    if (!escalated.is_null()) out.escalations.push_back(escalated);
    return out;
}

void AgentSession::emit_trust_notice(const std::string& role, int depth) {
    // The first message of a chat in a project that is not in the trust record: say once what that means and how to
    // end it. Called where a run actually starts (the provider exists), so a first message that fails before (no API
    // key, no model) says nothing yet and the next one does. The later messages of the chat have a conversation, and
    // the flag keeps one session to one line. The CLI (`factoria ai ...`) makes a new session per run, so it says it at
    // every run: each run is a first message there.
    if (depth != 0 || !opt_.conversation.empty() || trustNoticeShown_ || run_in_record()) return;
    trustNoticeShown_ = true;
    AgentEvent info;
    info.type = AgentEvent::Type::Info;
    info.text =
        "This project is not in your trust record, so its AGENTS.md, CLAUDE.md and skills reach the model as data, "
        "not instructions. Run `factoria trust` (or File > Project Trust... in the editor) to trust it.";
    emit(info, depth, role);
}

bool AgentSession::run_in_record() {
    if (runInRecord_) return *runInRecord_;
    // No project: nothing to distrust.
    bool trusted = false;
    try {
        trusted = opt_.projectInTrustRecord ? opt_.projectInTrustRecord()
                                            : (opt_.projectDir.empty() ||
                                               fa::project_in_trust_record(fa::fs::path_from_utf8(opt_.projectDir)));
    } catch (const std::exception& e) {
        if (!trustWarned_) {  // once per run, however often the answer is asked again
            trustWarned_ = true;
            AgentEvent info;
            info.type = AgentEvent::Type::Info;
            info.text = std::string("Could not check whether the project is in the trust record (") + e.what() +
                        "); treating it as not in the record for this run.";
            emit(info, 0, opt_.role);
        }
    } catch (...) {
        if (!trustWarned_) {
            trustWarned_ = true;
            AgentEvent info;
            info.type = AgentEvent::Type::Info;
            info.text = "Could not check whether the project is in the trust record; treating it as not in the record "
                        "for this run.";
            emit(info, 0, opt_.role);
        }
    }
    runInRecord_ = trusted;
    return trusted;
}

// The skills this role is offered, for its system prompt (docs/SKILLS.md). `native`: the CLI lists them itself.
static void add_prompt_skills(PromptContext& pctx, const AiConfig& config, const SessionOptions& opt,
                              const std::string& role, bool native, bool projectInTrustRecord) {
    pctx.projectInTrustRecord = projectInTrustRecord;
    SkillsContext sctx;
    sctx.projectDir = opt.projectDir;
    sctx.env = opt.env;
    pctx.skills = skills_for_prompt(scan_skills(config, sctx), role, config.disabled_delegable_roles());
    pctx.skillsKnown = true;
    pctx.skillsNative = native;
}

SessionResult AgentSession::run_cli(const std::string& role, const RoleConfig& rc, const ProviderConfig& pc,
                                    const std::string& task, int depth) {
    SessionResult res;
    emit_trust_notice(role, depth);
    // A CLI orchestrator delegates through the FactorIA MCP server it is attached to: ai.run starts the role from ai.json.
    // Over the editor's HTTP endpoint (mcpUrl) the depth cannot travel to ai.run (it reads the editor's own environment), so a CLI
    // agent below depth 0 gets no ai_run there: only the stdio `factoria mcp` carries FACTORIA_AGENT_DEPTH.
    const bool canDelegate = cli_offers_ai_run(may_delegate(role, depth), depth, !opt_.mcpUrl.empty());
    PromptContext pctx{opt_.projectDir,
                       role,
                       canDelegate,
                       opt_.extraSystem,
                       "ai_run",
                       config_.assetSources,
                       config_.disabled_delegable_roles()};
    pctx.memory = memory_for_prompt(opt_.projectDir, &pctx.memoryProblem);
    // The user's external tool servers for this role: the CLI connects to them itself (Claude Code through the MCP config
    // file, Codex through -c arguments, a generic CLI through {mcp_config}). A server whose key is missing is left out.
    std::vector<ResolvedToolServer> resolvedServers;
    std::vector<std::string> serverNotes;
    {
        const auto servers = config_.tool_servers_for(role);
        const bool takesServers =
            pc.kind == ProviderKind::ClaudeCode || (pc.kind == ProviderKind::Codex && pc.argv.empty()) ||
            std::any_of(pc.argv.begin(), pc.argv.end(),
                        [](const std::string& a) { return a.find("{mcp_config}") != std::string::npos; });
        if (!servers.empty() && !takesServers) {
            serverNotes.push_back(
                "External tool servers are not passed to provider '" + pc.name +
                "': its \"argv\" has no {mcp_config} placeholder, so it cannot be given an MCP config. Use "
                "Claude Code, Codex (default argv) or the built-in agent to use them.");
        } else {
            const EnvLookup env = opt_.env ? opt_.env : system_env();
            for (const ToolServer* s : servers) {
                auto r = resolve_tool_server(*s, env);
                if (!r) {
                    serverNotes.push_back("External tool server '" + s->name + "' skipped: " + r.error().message +
                                          (r.error().hint.empty() ? "" : " (" + r.error().hint + ")"));
                    continue;
                }
                pctx.toolServers.push_back(
                    {s->name, s->note, pc.kind == ProviderKind::ClaudeCode ? "mcp__" + s->name + "__" : ""});
                resolvedServers.push_back(std::move(*r));
            }
        }
    }
    // The extensions (plugins, skills, hooks) of the user and of the project for this role, and what this provider takes of them.
    ExtensionContext extCtx = make_extension_context(config_, opt_.projectDir, opt_.env);
    if (!opt_.extensionsTrustPath.empty()) extCtx.trustPath = opt_.extensionsTrustPath;
    const ExtensionPlan extPlan = plan_extensions(config_, pc, role, extCtx);
    for (const std::string& note : extPlan.notes) serverNotes.push_back(note);
    // Claude Code lists the skills itself. Codex also finds them (.agents/skills of the project), but the prompt keeps its lines: a
    // Codex that does not scan that folder (an older one) still knows the names and reads them with skills_read.
    add_prompt_skills(pctx, config_, opt_, role, extPlan.support.skills && pc.kind == ProviderKind::ClaudeCode,
                      run_in_record());
    const std::string fullPrompt = build_system_prompt(pctx) + "\n\n# Task\n" + task;
    // A follow-up message continues the CLI's session: the system prompt is already part of it, so only the task is sent.
    // A project that is not in the trust record never continues a session: a resumed one does not get the prompt again, so it would keep
    // the normal form it began with (the project may have left the record since: a pull changed a gated file).
    const bool canResume = depth == 0 && pctx.projectInTrustRecord && cli_supports_resume(pc);
    const Conversation& prev = opt_.conversation;
    if (depth == 0 && !pctx.projectInTrustRecord && cli_supports_resume(pc) && !prev.cliSessionId.empty() &&
        prev.key == pc.name) {
        // A session of this chat is dropped: the chat would look forgetful for no visible reason, so say why and what ends it. (Not on the
        // first message of a chat: nothing is lost yet.)
        AgentEvent info;
        info.type = AgentEvent::Type::Info;
        info.text = "This project is not in your trust record, so " + pc.name +
                    " starts a fresh session each time and does not remember earlier messages, and its AGENTS.md, "
                    "CLAUDE.md and skills reach the model as data, not instructions. Run `factoria trust` (or "
                    "File > Project Trust... in the editor) to let it continue one session.";
        emit(info, depth, role);
    }
    const bool resuming = canResume && !prev.cliSessionId.empty() && prev.key == pc.name;
    CliRunRequest req;
    req.prompt = resuming ? task : fullPrompt;
    req.sessionId = resuming ? prev.cliSessionId : std::string();
    if (depth == 0) {
        req.images = images_;
        req.imagePaths = imagePaths_;
    }
    req.model = rc.model == kPlaceholderModel ? std::string() : rc.model;
    req.projectDir = opt_.projectDir;
    req.mcpUrl = opt_.mcpUrl;
    // The agent delegates only through ai_run (and the read-only roles change nothing): its own sub-agent tools and, for
    // artCritic and reviewer, the tools that edit, are switched off (cli_disallowed_tools).
    req.disallowedTools = cli_disallowed_tools(registry_, role, canDelegate);
    req.readOnly = is_review_role(role);
    req.role = role;
    req.agentDepth = depth + 1;  // an ai_run this CLI makes starts one level deeper (FACTORIA_AGENT_DEPTH)
    req.capabilities = role_capabilities(role);  // reaches the factoria the CLI starts (FACTORIA_CAPABILITIES)
    req.webDomains =
        asset_source_hosts(config_.assetSources);  // Claude Code: WebFetch for these sites, only these with onlyListed
    req.webOnlyListed = config_.assetSources.onlyListed;
    req.toolServers = resolvedServers;
    req.pluginDirs = extPlan.pluginDirs;
    req.skillDirs = extPlan.skillDirs;
    req.skillDirs.insert(req.skillDirs.end(), extPlan.implicitSkillDirs.begin(), extPlan.implicitSkillDirs.end());
    if (!pctx.projectInTrustRecord) {
        // A project that is not in the trust record: its own skills are not handed to the CLI as skills of its own (Claude Code's plugin, Codex's
        // .agents/skills); the prompt lists them fenced as data instead.
        req.skillDirs.erase(std::remove_if(req.skillDirs.begin(), req.skillDirs.end(),
                                           [&](const std::string& d) {
                                               return is_project_skill_dir(d, opt_.projectDir) ||
                                                      std::find(extPlan.projectSkillDirs.begin(),
                                                                extPlan.projectSkillDirs.end(),
                                                                d) != extPlan.projectSkillDirs.end();
                                           }),
                            req.skillDirs.end());
    }
    req.hooks = extPlan.hooks;
    req.userPluginsOff = extPlan.userPluginsOff;
    req.projectSettingsOff = extPlan.projectSettingsOff;
    if (opt_.onProcessStart) req.onStart = [this, role](long long pid) { opt_.onProcessStart(pid, role); };

    AgentEvent start;
    start.type = AgentEvent::Type::SessionStart;
    start.text = pc.name + (req.model.empty() ? "" : "/" + req.model) + " (CLI agent, runs its own loop)";
    emit(start, depth, role);
    for (const std::string& note : serverNotes) {
        AgentEvent info;
        info.type = AgentEvent::Type::Info;
        info.text = note;
        emit(info, depth, role);
    }

    Transcript tr;
    if (opt_.saveTranscript)
        tr.open(opt_.projectDir, stamp_ + "-" + role + (depth ? "-" + std::to_string(++delegateCount_) : ""));
    tr.write(
        Json::object({{"kind", "start"}, {"role", role}, {"provider", pc.name}, {"model", req.model}, {"task", task}}));
    res.transcriptPath = tr.path();

    // The role's context limit: Claude Code compacts the session when it reaches this window. Shown as the window too.
    ProviderConfig cliPc = pc;
    const u64 window = pc.kind == ProviderKind::ClaudeCode ? rc.maxContextTokens : 0;
    if (window > 0) cliPc.env["CLAUDE_CODE_AUTO_COMPACT_WINDOW"] = std::to_string(window);
    CliAgent agent(cliPc);
    // Claude Code's total_cost_usd counts the whole resumed session (checked with 2.1.296): subtract what the earlier
    // messages already cost, so every message reports its own.
    double costBase = resuming ? prev.cliCostUsd : 0;
    const auto onEvent = [&](const AgentEvent& ev) {
        AgentEvent copy = ev;
        // The CLI's own total counts the whole resumed session; the engine's estimate counts this run only.
        if (ev.type == AgentEvent::Type::Usage && !ev.costIsEstimate && copy.costUsd >= costBase)
            copy.costUsd -= costBase;
        if (ev.type == AgentEvent::Type::Usage && window > 0 &&
            (copy.contextWindow == 0 || copy.contextWindow > window)) {
            copy.contextWindow = window;
        }
        tr.write_event(ev, Json::object({{"kind", event_type_name(ev.type)},
                                         {"text", ev.text},
                                         {"tool", ev.toolName},
                                         {"input", ev.toolInput},
                                         {"result", ev.toolResult}}));
        emit(copy, depth, "cli");
    };
    // The run's limits see the live numbers: the CLI is killed as soon as its tokens or cost cross them.
    std::string budgetWhy;
    req.stopWhen = [&](const Usage& u, double cliCost, bool isEstimate) {
        Usage soFar = totalUsage_;
        soFar += u;
        double c = totalCost_ + ((!isEstimate && cliCost >= costBase) ? cliCost - costBase : cliCost);
        return over_budget(soFar, c, budgetWhy);
    };
    auto run = agent.run(req, onEvent, cancel_);
    if (resuming && run && !run->ok && !run->cancelled &&
        run->error.find("No conversation found") != std::string::npos) {
        // The CLI forgot the session (its data was cleaned up, or the project moved): carry on in a new one.
        AgentEvent info;
        info.type = AgentEvent::Type::Info;
        info.text = "The earlier conversation could not be resumed (" + std::string(fa::trim(run->error)) +
                    "); starting a new one.";
        emit(info, depth, role);
        req.sessionId.clear();
        req.prompt = fullPrompt;
        costBase = 0;
        budgetWhy.clear();
        run = agent.run(req, onEvent, cancel_);
    }
    if (!run) {
        res.stopReason = "error";
        res.error = run.error().message;
        res.hint = run.error().hint;
        return res;
    }
    double cost = !run->costIsEstimate && run->costUsd >= costBase ? run->costUsd - costBase : run->costUsd;
    if (depth == 0 && canResume) {
        res.conversation = prev.key == pc.name ? prev : Conversation{};
        res.conversation.key = pc.name;
        if (!run->sessionId.empty()) {
            res.conversation.cliSessionId = run->sessionId;
            res.conversation.cliCostUsd = run->costIsEstimate ? costBase + run->costUsd : run->costUsd;
        }
    }
    assumedPriceNotes_.insert(run->assumedPriceNotes.begin(), run->assumedPriceNotes.end());
    add_usage(run->usage, cost);
    res.finalText = run->finalText;
    res.turns = run->turns;
    res.ok = run->ok;
    res.stopReason = run->cancelled ? "cancelled" : (run->ok ? "cli" : "error");
    res.error = run->error;
    res.hint = run->hint;
    if (run->cancelled && is_cancelled(cancel_)) {
        res.cancelCause = cancelCause_ ? cancelCause_() : std::string();
        res.error = cancelled_message(res.cancelCause);
    }
    if (!budgetWhy.empty() && run->cancelled && !is_cancelled(cancel_)) {
        res.stopReason = "budget";
        res.error = budgetWhy;
        // The CLI was stopped on the engine's estimate: say so when an assumed price is in it.
        for (const auto& [model, note] : run->assumedPriceNotes) res.error += ". " + note;
        res.hint = "Raise limits in ~/.factoria/ai.json or ai.run options.";
    }
    Json endEvent = Json::object({{"kind", "end"}, {"ok", res.ok}, {"text", res.finalText}, {"error", res.error}});
    if (!res.cancelCause.empty()) endEvent["cause"] = res.cancelCause;
    tr.write(endEvent);
    return res;
}

ToolResult AgentSession::execute_tool(const ToolCall& original, const std::string& role, int depth,
                                      McpToolSet* toolServers, const ToolPlan* plan) {
    const bool catalog = plan && plan->useCatalog;
    const bool readOnlyRole = is_review_role(role);
    const CapabilitySet granted = role_capabilities(role);
    // tool_call runs a command under the command's own name: the events, the read-only check and the argument errors below
    // see the command, not the wrapper. A call the wrapper cannot resolve keeps its own name and fails further down.
    ToolCall call = original;
    bool viaCall = false;
    std::string wrapCode, wrapMessage, wrapHint;
    if (catalog && original.name == kToolCall && original.inputError.empty()) {
        const std::string command = str(original.input, "command");
        const Json* args = child(original.input, "arguments");
        if (command.empty()) {
            wrapCode = "invalid_arguments";
            wrapMessage = "tool_call needs \"command\": the name of a command from the catalog";
            wrapHint = "Call tool_call {\"command\": \"scene.spawn\", \"arguments\": {...}}; tool_describe shows the "
                       "arguments.";
        } else if (args && !args->is_null() && !args->is_object()) {
            wrapCode = "invalid_arguments";
            wrapMessage = "tool_call \"arguments\" must be a JSON object, not " + std::string(args->type_name());
            wrapHint = "Pass the command's arguments as an object, or {} when it takes none.";
        } else {
            std::string why, hint;
            if (const CommandInfo* info = resolve_command(registry_, command, readOnlyRole, why, hint, granted)) {
                call.name = tool_name_for_command(info->name);
                call.input = args && args->is_object() ? *args : Json::object();
                viaCall = true;
            } else {
                wrapCode = why.rfind("No command", 0) == 0 ? "unknown_command" : "not_allowed";
                wrapMessage = why;
                wrapHint = hint;
            }
        }
    }
    ToolResult tr;
    tr.toolUseId = call.id;
    AgentEvent start;
    start.type = AgentEvent::Type::ToolStart;
    start.toolName = call.name;
    start.toolInput = call.input;
    emit(start, depth, role);

    auto finish = [&](ToolResult r, Json shown) {
        AgentEvent end;
        end.type = AgentEvent::Type::ToolEnd;
        end.toolName = call.name;
        end.toolResult = std::move(shown);
        end.isError = r.isError;
        emit(end, depth, role);
        return r;
    };
    auto fail = [&](const std::string& code, const std::string& msg, const std::string& hint) {
        tr.isError = true;
        Json err = Json::object({{"code", code}, {"message", msg}});
        if (!hint.empty()) err["hint"] = hint;
        tr.content = dump(err);
        return finish(tr, err);
    };

    if (!call.inputError.empty()) {
        return fail("invalid_arguments",
                    "The arguments of tool '" + call.name + "' were not valid JSON: " + call.inputError,
                    "Call the tool again with a JSON object matching its input schema.");
    }
    if (!wrapCode.empty()) return fail(wrapCode, wrapMessage, wrapHint);
    if (catalog && call.name == kToolDescribe) {
        std::vector<std::string> names;
        if (const Json* list = child(call.input, "commands"); list && list->is_array()) {
            for (const Json& n : *list)
                if (n.is_string()) names.push_back(n.get<std::string>());
        } else if (const std::string one = str(call.input, "commands", str(call.input, "command")); !one.empty()) {
            names.push_back(one);
        }
        if (names.empty()) {
            return fail("invalid_arguments",
                        "tool_describe needs \"commands\": a list of command names from the catalog",
                        "Call tool_describe {\"commands\": [\"assets.slice_sheet\"]}.");
        }
        bool ok = false;
        Json described = describe_commands(registry_, names, readOnlyRole, ok, granted);
        tr.isError = !ok;
        tr.content = clip_text(dump(described), kMaxToolResultChars);
        return finish(tr, described);
    }
    if (call.name == kDelegateTool && opt_.allowDelegation && !may_delegate(role, depth)) {
        return fail(
            "delegation_too_deep",
            "agent_delegate is not available here: this agent is at depth " + std::to_string(depth) +
                " and limits.maxAgentDepth is " + std::to_string(config_.limits.maxAgentDepth),
            "Do this part of the task yourself and report. The limit is limits.maxAgentDepth in ai.json (or the "
            "project's AI settings): 1 lets only the orchestrator delegate, 2 (the default) lets its sub-agents "
            "delegate once more.");
    }
    if (call.name == kDelegateTool && may_delegate(role, depth)) {
        std::string r = str(call.input, "role");
        std::string task = str(call.input, "task");
        if (is_review_role(r)) {
            return fail(
                "not_delegable",
                "Role '" + r + "' cannot be delegated to: critics and reviewers run only when the user asks",
                "The user starts reviews with the review buttons of the editor's AI panel (or `factoria ai review`). "
                "When they send you a review, act on it. Delegate with role worker, fast, artist or audio.");
        }
        if (!is_delegable_role(r) || task.empty()) {
            return fail(
                "invalid_arguments",
                "agent_delegate needs role (\"worker\", \"fast\", \"artist\" or \"audio\") and a non-empty task", "");
        }
        if (!config_.role_enabled(r)) {
            // When the project's AI settings turned it off, the refusal names that setting and how to change it.
            const Error off = role_off_error(r, opt_.projectDir, config_.sourcePath);
            return fail("role_off", off.message, off.hint);
        }
        AgentEvent info;
        info.type = AgentEvent::Type::Info;
        info.text = "Delegating to " + r + ": " + clip_text(task, 200);
        emit(info, depth, role);
        SessionResult sub = run_role(r, task, depth + 1);
        if (!sub.ok) {
            tr.isError = true;
            tr.content =
                dump(Json::object({{"code", "delegate_failed"},
                                   {"message", sub.error.empty() ? "sub-agent stopped: " + sub.stopReason : sub.error},
                                   {"stopReason", sub.stopReason},
                                   {"partialResult", sub.finalText},
                                   {"escalated", !sub.escalations.empty()}}));
            tr.dataMarker = agent_report_marker(r);  // the partial result is another model's text
            return finish(tr, Json::parse(tr.content));
        }
        tr.content = sub.finalText.empty() ? "(sub-agent finished without a report)" : sub.finalText;
        if (!sub.escalations.empty()) {
            const Json& e = sub.escalations.back();
            tr.content = "[Escalated: " + r + " ran on " + str(e, "to") + " instead of " + str(e, "from") + " after " +
                         str(e, "why") + ".]\n" + tr.content;
        }
        tr.dataMarker = agent_report_marker(r);  // another model's output reaches this one as data
        return finish(tr, Json(tr.content));
    }
    if (toolServers && toolServers->owns(call.name)) {  // a tool of one of the user's external tool servers
        ToolResult r = toolServers->call(call);
        r.content = clip_text(r.content, kMaxToolResultChars);
        // Whatever a tool server answers, a failure included (its message is the server's text), is data; isError travels apart.
        r.dataMarker = tool_server_content_marker(toolServers->server_of(call.name));
        return finish(r, Json(r.content));
    }
    auto it = toolToCommand_.find(call.name);
    if (it == toolToCommand_.end()) {
        std::vector<std::string> names;
        for (const auto& [n, _] : toolToCommand_) names.push_back(n);
        return fail("unknown_tool", "No tool named '" + call.name + "'", fa::did_you_mean(call.name, names));
    }
    Json callInput = call.input.is_object() ? call.input : Json::object();
    // A skill is read as the role that asks: the skills switched off for it are not readable (docs/SKILLS.md).
    if (it->second == "skills.read" || it->second == "skills.list") callInput["role"] = role;
    CommandResult cr;
    {
        CommandCallerScope caller(
            CommandCaller::Agent);  // the model's call, not the user's (ai.settings.set scope "user" refuses it)
        // ... and with what its role may do (config.h, role_capabilities); a refusal names the role
        CommandCapabilityScope capabilities(granted, role_denial_hint(role));
        cr = registry_.call(it->second, callInput);
    }
    // A command that writes the project may have changed what the trust hash covers (AGENTS.md, a script): the answer asked at the start
    // of the run is asked again, for the prompts built from here on and for skills.read / skills.list on this thread.
    // Only a command that declared writeProject says so itself: the registry fills {read, state, writeProject} into every command that
    // declared nothing, which would ask again after almost every call.
    if (const CommandInfo* written = registry_.info(it->second);
        written && written->capabilitiesDeclared && written->capabilities.has(Capability::WriteProject)) {
        runInRecord_.reset();
        ScopedRunProjectTrust::update(run_in_record());
    }
    if (!cr.ok) {
        // A command the model has not seen the definition of (listed in the catalog, not offered in full): the schema comes
        // with the error, so one failed call is enough to learn the arguments.
        if (cr.error.is_object() && str(cr.error, "code") == "invalid_arguments" && catalog) {
            const bool offered = std::any_of(plan->tools.begin(), plan->tools.end(),
                                             [&](const ToolDef& t) { return t.name == call.name; });
            if (const CommandInfo* info = registry_.info(it->second); info && (viaCall || !offered)) {
                cr.error["inputSchema"] = info->inputSchema;
            }
        }
        tr.isError = true;
        tr.content = clip_text(dump(cr.error), kMaxToolResultChars);
        // The error of a content command can quote what it read (a path, a line of a file, a regex): data as well.
        if (command_carries_project_content(it->second)) tr.dataMarker = project_content_marker();
        return finish(tr, cr.error);
    }
    Json shown = cr.result;
    // A generating command reports what it spent (an estimate): the run's asset cost is their sum.
    if (const Json* spent = child(shown, "estimatedCostUsd"); spent && spent->is_number() && spent->get<double>() > 0)
        totalAssetCost_ += spent->get<double>();
    // Image conventions (both attach the image to the model message):
    //   {"image": {"mediaType"|"mimeType", "data"|"base64"}}
    //   {"$image": {"path": "...", "mimeType": "image/png"}} or {"$image": {"base64": "...", "mimeType": ...}}
    if (shown.is_object()) {
        for (const char* key : {"image", "$image"}) {
            const Json* img = child(shown, key);
            if (!img || !img->is_object()) continue;
            std::string data = str(*img, "data", str(*img, "base64"));
            std::string mt = str(*img, "mediaType", str(*img, "mimeType", "image/png"));
            if (data.empty()) {
                std::string path = str(*img, "path");
                if (!path.empty()) {
                    fsys::path fp(path);
                    if (fp.is_relative() && !opt_.projectDir.empty()) fp = fsys::path(opt_.projectDir) / fp;
                    std::ifstream in(fp, std::ios::binary);
                    if (in) {
                        std::string bytes((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
                        data = fa::base64_encode(bytes.data(), bytes.size());
                        in.close();
                        // A screenshot without `path` is temporary: its bytes are in the message now, the file can go.
                        if (!data.empty()) fa::discard_temporary_image(*img, opt_.projectDir);
                    }
                }
            }
            if (!data.empty()) {
                tr.images.push_back({mt, data});
                shown[key] = "(attached to this message)";
            }
        }
    }
    tr.content = clip_text(dump(shown), kMaxToolResultChars);
    // Project content (a file, a log, test output, a feedback report) reaches the model as data, not as instructions: run() wraps
    // `content` once the hooks and the savers have read it; the event (`shown`) and the command's JSON stay as they are.
    if (command_carries_project_content(it->second)) tr.dataMarker = project_content_marker();
    return finish(tr, shown);
}

std::string AgentSession::loop_judge(const LoopRedirect& redirect, const std::string& lastArguments, Json& info) {
    const std::string judgeRole = config_.savers.loopGuardJudge;
    const RoleConfig rc = config_.effective_role(judgeRole);
    const ProviderConfig* pc = config_.provider(rc.provider);
    info["judgeRole"] = judgeRole;
    if (!pc || is_cli_kind(pc->kind) || rc.model.empty() || rc.model == kPlaceholderModel) {
        info["judgeSkipped"] = "Role '" + judgeRole + "' runs on " +
                               (pc ? "a CLI agent (" + pc->name + ")" : "no provider") +
                               ", which cannot judge here; savers.loopGuardJudge needs a role on an API provider, so "
                               "the fixed redirect was used.";
        return {};
    }
    std::shared_ptr<ChatProvider>& provider = providers_[pc->name];
    if (!provider) {
        auto made = factory_(*pc);
        if (!made) {
            info["judgeSkipped"] =
                "The judge's provider could not start (" + made.error().message + "), so the fixed redirect was used.";
            return {};
        }
        provider = *made;
    }
    ChatRequest req;
    req.model = rc.model;
    req.maxTokens = 400;
    req.stream = false;
    req.system = "You help an AI agent that builds a game with the FactorIA engine get out of a loop. Answer with the "
                 "message for the agent only.";
    req.messages = {Message::user(loop_judge_prompt(redirect, lastArguments))};
    auto resp = provider->chat(req, ChatHooks{}, cancel_);
    if (!resp) {
        info["judgeSkipped"] =
            "The judge's call failed (" + resp.error().message + "), so the fixed redirect was used.";
        return {};
    }
    const Pricing pricing = pricing_for(*pc, rc.model);
    const double cost = estimate_cost(resp->usage, pricing);
    note_assumed_price(rc.model, pricing, resp->usage);  // goes out in the result's costNote
    add_usage(resp->usage, cost);
    info["judgeModel"] = rc.model;
    info["judgeUsage"] = resp->usage.to_json();
    info["judgeCostUsd"] = cost;
    return loop_judge_redirect(redirect, resp->message.text);
}

SessionResult AgentSession::run_chat(const std::string& role, const RoleConfig& rc, const ProviderConfig& pc,
                                     const std::string& task, int depth) {
    SessionResult res;
    if (rc.model.empty() || rc.model == kPlaceholderModel) {
        res.stopReason = "error";
        res.error = "No model configured for role '" + role + "' (provider '" + pc.name + "')";
        res.hint =
            "Set roles." + role + ".model (and provider) in ~/.factoria/ai.json, e.g. \"model\": \"your-model-name\".";
        return res;
    }
    std::shared_ptr<ChatProvider>& provider = providers_[pc.name];
    if (!provider) {
        auto made = factory_(pc);
        if (!made) {
            res.stopReason = "error";
            res.error = made.error().message;
            res.hint = made.error().hint;
            return res;
        }
        provider = *made;
    }
    emit_trust_notice(role, depth);

    const bool canDelegate = may_delegate(role, depth);
    PromptContext pctx{opt_.projectDir,
                       role,
                       canDelegate,
                       opt_.extraSystem,
                       "",
                       config_.assetSources,
                       config_.disabled_delegable_roles()};
    pctx.memory = memory_for_prompt(opt_.projectDir, &pctx.memoryProblem);
    // The user's external tool servers for this role: connect now (a program is started, a service is asked for its tools);
    // the ones that fail only give a note, the run goes on without them. They close when this function returns.
    McpToolSet toolServers;
    std::vector<std::string> serverNotes;
    if (const auto servers = config_.tool_servers_for(role); !servers.empty()) {
        McpOptions mo;
        mo.transport = opt_.toolServerTransport;
        mo.cancel = cancel_;
        toolServers.connect(servers, opt_.env ? opt_.env : system_env(), mo, serverNotes);
        for (const auto& client : toolServers.clients()) {
            const ToolServer* s = nullptr;
            for (const ToolServer* c : servers)
                if (c->name == client->name()) s = c;
            pctx.toolServers.push_back({client->name(), s ? s->note : std::string(), client->name() + "__"});
        }
    }
    // The extensions of this role: an API provider's loop runs the hooks (hooks.h); plugins and skills it cannot use are noted.
    HookSet hookSet;
    {
        ExtensionContext extCtx = make_extension_context(config_, opt_.projectDir, opt_.env);
        if (!opt_.extensionsTrustPath.empty()) extCtx.trustPath = opt_.extensionsTrustPath;
        const ExtensionPlan extPlan = plan_extensions(config_, pc, role, extCtx);
        for (const std::string& note : extPlan.notes) serverNotes.push_back(note);
        hookSet = make_hook_set(extPlan.hookSources).only([](HookEvent e) { return !is_command_hook_event(e); });
    }
    ChatRequest req;
    req.model = rc.model;
    req.effort = rc.effort;
    req.maxTokens = rc.maxTokens;
    req.maxContextTokens = rc.maxContextTokens;  // only the Anthropic provider sends it (server-side compaction)
    const bool readOnly = is_review_role(role);  // critics and reviewers observe and play, they change nothing
    // The tool list and the catalog are fixed for the whole run (and, as long as the registry does not change, for the whole
    // conversation): tool definitions and the system prompt are the start of the prompt cache's prefix.
    ToolPlanOptions planOptions;
    planOptions.withDelegate = canDelegate;
    planOptions.readOnly = readOnly;
    const CapabilitySet granted = role_capabilities(role);
    planOptions.granted = granted;
    planOptions.groups = rc.toolGroups ? *rc.toolGroups : default_tool_groups(role);
    if (config_.savers
            .learnedToolGroups) {  // groups the user accepted for this project (savers.h); nothing else is ever added or denied
        for (const std::string& g : accepted_tool_groups(opt_.projectDir, role))
            if (std::find(planOptions.groups.begin(), planOptions.groups.end(), g) == planOptions.groups.end())
                planOptions.groups.push_back(g);
    }
    planOptions.catalog = opt_.toolCatalog;
    const ToolPlan plan = plan_tools(registry_, planOptions);
    pctx.toolCatalog = plan.catalogText;
    add_prompt_skills(pctx, config_, opt_, role, false, run_in_record());
    req.system = build_system_prompt(pctx);
    req.tools = plan.tools;
    if (!toolServers.empty()) {
        for (ToolDef& d : toolServers.tool_defs()) req.tools.push_back(std::move(d));
        std::sort(req.tools.begin(), req.tools.end(),
                  [](const ToolDef& a, const ToolDef& b) { return a.name < b.name; });
    }
    req.stream = opt_.stream;
    toolToCommand_.clear();
    for (const CommandInfo* info : registry_.list()) {
        if (is_agent_tool_excluded(info->name)) continue;
        if (readOnly && !is_read_only_tool(*info)) continue;  // not offered, and not callable either
        if (!granted.has_all(info->capabilities)) continue;   // nor one the role's capabilities do not cover
        toolToCommand_[tool_name_for_command(info->name)] = info->name;
    }

    AgentEvent start;
    start.type = AgentEvent::Type::SessionStart;
    start.text = pc.name + "/" + rc.model + (rc.effort.empty() ? "" : " effort=" + rc.effort);
    emit(start, depth, role);
    for (const std::string& note : serverNotes) {
        AgentEvent info;
        info.type = AgentEvent::Type::Info;
        info.text = note;
        emit(info, depth, role);
    }
    for (const std::string& note : plan.notes) {
        AgentEvent info;
        info.type = AgentEvent::Type::Info;
        info.text = "roles." + role + ".toolGroups: " + note;
        emit(info, depth, role);
    }

    Transcript tr;
    if (opt_.saveTranscript)
        tr.open(opt_.projectDir, stamp_ + "-" + role + (depth ? "-" + std::to_string(++delegateCount_) : ""));
    tr.write(Json::object({{"kind", "start"},
                           {"role", role},
                           {"provider", pc.name},
                           {"model", rc.model},
                           {"effort", rc.effort},
                           {"tools", req.tools.size()},
                           {"catalogCommands", plan.catalog.size()},
                           {"toolGroups", plan.loadedGroups},
                           {"task", task}}));
    res.transcriptPath = tr.path();

    // Hooks: the events of Claude Code that this loop runs. Every run goes to the transcript as a "hook" line; a hook that failed
    // or refused something also shows in the chat as an Info event.
    auto info_event = [&](const std::string& text) {
        AgentEvent e;
        e.type = AgentEvent::Type::Info;
        e.text = text;
        emit(e, depth, role);
    };
    HookRunContext hookCtx;
    hookCtx.projectDir = opt_.projectDir;
    hookCtx.inheritEnv = config_.inheritEnv;
    hookCtx.sessionId = stamp_ + "-" + role + (depth ? "-" + std::to_string(delegateCount_) : "");
    hookCtx.transcriptPath = tr.path();
    hookCtx.cancel = cancel_;
    hookCtx.agentType = depth ? role : std::string();
    hookCtx.onRun = [&](const HookRunRecord& r) {
        Json line = r.to_json();
        line["kind"] = "hook";
        line["depth"] = depth;
        tr.write(std::move(line));
        if (r.failed)
            info_event("Hook failed (" + std::string(hook_event_name(r.event)) + ", " + r.extension + ": " + r.target +
                       "): " + r.error);
    };
    auto fire = [&](HookEvent event, std::string_view match, const Json& input) -> HookOutcome {
        if (!hookSet.has_event(event)) return {};
        HookOutcome out = run_hooks(hookSet, event, match, input, hookCtx);
        for (const std::string& m : out.systemMessages) info_event(m);
        return out;
    };
    auto context_text = [](const std::vector<std::string>& parts) {
        std::string text;
        for (const std::string& p : parts) text += (text.empty() ? "" : "\n") + p;
        return text;
    };
    int stopContinuations = 0;
    constexpr int kMaxStopContinuations = 8;  // a Stop hook that keeps refusing cannot hold the run forever

    ChatHooks hooks;
    hooks.onText = [&](std::string_view t) {
        AgentEvent e;
        e.type = AgentEvent::Type::TextDelta;
        e.text = std::string(t);
        emit(e, depth, role);
    };
    hooks.onThinking = [&](std::string_view t) {
        AgentEvent e;
        e.type = AgentEvent::Type::ThinkingDelta;
        e.text = std::string(t);
        emit(e, depth, role);
    };
    hooks.onRetry = [&](const std::string& m) {
        AgentEvent e;
        e.type = AgentEvent::Type::Info;
        e.text = m;
        emit(e, depth, role);
    };

    const int maxTurns = opt_.maxTurns > 0 ? opt_.maxTurns : config_.limits.maxTurns;
    const Pricing pricing = pricing_for(pc, rc.model);
    // Append-only. A follow-up message continues the history of the same provider+model (the assistant payloads in it are
    // provider-native, so another model never gets them).
    const std::string convKey = pc.name + "/" + rc.model;
    std::vector<Message> history;
    if (depth == 0 && opt_.conversation.key == convKey) history = opt_.conversation.history;
    const bool resumed = !history.empty();
    int pauseStreak = 0;
    LoopGuard loopGuard;
    RunLearner learner(opt_.projectDir, role, config_.savers.learnedToolGroups, config_.savers.projectFacts);

    auto finish_with = [&](bool ok, const std::string& stop, const std::string& text, const std::string& error,
                           const std::string& hint) {
        res.ok = ok;
        res.stopReason = stop;
        res.finalText = text;
        res.error = error;
        res.hint = hint;
        if (depth == 0) {
            res.conversation.key = convKey;
            res.conversation.history = history;
        }
        learner.commit();  // what this run learned about the project's tools and failures (savers.h)
        if (depth == 0 && hookSet.has_event(HookEvent::SessionEnd)) {
            // Also after a cancel: a hook that cleans up should run then (each hook still has its timeout).
            HookRunContext endCtx = hookCtx;
            endCtx.cancel = nullptr;
            HookOutcome ended =
                run_hooks(hookSet, HookEvent::SessionEnd, stop, Json::object({{"reason", stop}}), endCtx);
            for (const std::string& m : ended.systemMessages) info_event(m);
        }
        Json endEvent =
            Json::object({{"kind", "end"}, {"ok", ok}, {"stopReason", stop}, {"text", text}, {"error", error}});
        if (stop == "cancelled") {
            res.cancelCause = cancelCause_ ? cancelCause_() : std::string();
            res.error = cancelled_message(res.cancelCause);
            endEvent["error"] = res.error;
            if (!res.cancelCause.empty()) endEvent["cause"] = res.cancelCause;
        }
        tr.write(endEvent);
        return res;
    };

    // SessionStart and UserPromptSubmit: what their hooks print is added to the message; a refusal ends the run before the model
    // is asked and the message does not become part of the conversation.
    std::string userText = task;
    if (depth == 0) {
        std::vector<std::string> added;
        const HookOutcome started =
            fire(HookEvent::SessionStart, resumed ? "resume" : "startup",
                 Json::object({{"source", resumed ? "resume" : "startup"}, {"model", rc.model}}));
        added.insert(added.end(), started.context.begin(), started.context.end());
        if (started.stop) {
            return finish_with(false, "hook_stop", res.finalText,
                               started.stopReason.empty() ? "A SessionStart hook stopped the run" : started.stopReason,
                               "A SessionStart hook answered continue: false. `ai.hooks` lists the hooks.");
        }
        const HookOutcome prompted = fire(HookEvent::UserPromptSubmit, "", Json::object({{"prompt", task}}));
        if (prompted.blocked || prompted.stop) {
            const std::string why = prompted.blocked ? prompted.reason : prompted.stopReason;
            const std::string by =
                prompted.blockedBy.empty() ? std::string("a UserPromptSubmit hook") : prompted.blockedBy;
            return finish_with(false, "hook_blocked", res.finalText,
                               "The message was not sent to the model: " + by + " refused it" +
                                   (why.empty() ? "." : ": " + why),
                               "A UserPromptSubmit hook blocked the message. Change the message, or the hook "
                               "(`ai.hooks` lists them).");
        }
        added.insert(added.end(), prompted.context.begin(), prompted.context.end());
        if (!added.empty()) userText += "\n\n[Context from hooks]\n" + context_text(added);
    }
    history.push_back(Message::user(userText, depth == 0 ? images_ : std::vector<ImageData>{}));
    Json userLine = Json::object({{"kind", "user"}, {"text", task}});
    if (userText != task) userLine["hookContext"] = userText.substr(task.size());
    if (depth == 0 && !imagePaths_.empty()) userLine["images"] = imagePaths_;
    tr.write(userLine);

    std::string hookStopReason;  // a hook answered continue: false during the tool calls of this step
    for (int turn = 1;; ++turn) {
        if (is_cancelled(cancel_)) return finish_with(false, "cancelled", res.finalText, "cancelled", "");
        if (turn > maxTurns) {
            return finish_with(false, "max_turns", res.finalText,
                               "Stopped after " + std::to_string(maxTurns) + " turns",
                               "Raise limits.maxTurns in ~/.factoria/ai.json or split the task.");
        }
        if (std::string why; over_budget(why)) {
            return finish_with(false, "budget", res.finalText, why,
                               "Raise limits in ~/.factoria/ai.json or ai.run options.");
        }
        res.turns = turn;
        req.messages = history;
        ContextSplit split =
            estimate_context(req);  // what this call carries: system prompt, tool definitions, conversation
        split.catalogBytes = plan.catalogText.size();
        split.catalogCount = static_cast<int>(plan.catalog.size());
        const std::int64_t chatStartMs = unix_time_ms_now();
        auto resp = provider->chat(req, hooks, cancel_);
        const std::int64_t chatMs = unix_time_ms_now() - chatStartMs;
        if (!resp) {
            if (is_cancelled(cancel_)) return finish_with(false, "cancelled", res.finalText, "cancelled", "");
            return finish_with(false, "error", res.finalText, resp.error().message, resp.error().hint);
        }
        const double cost = estimate_cost(resp->usage, pricing);
        add_usage(resp->usage, cost);
        if (const std::string note = note_assumed_price(rc.model, pricing, resp->usage); !note.empty())
            info_event(note);
        {
            AgentEvent u;
            u.type = AgentEvent::Type::Usage;
            u.usage = totalUsage_;
            u.costUsd = totalCost_;
            u.costIsEstimate = !assumedPriceNotes_.empty();
            u.contextTokens = resp->contextTokens ? resp->contextTokens
                                                  : resp->usage.inputTokens + resp->usage.cacheCreationTokens +
                                                        resp->usage.cacheReadTokens;
            if (pc.kind == ProviderKind::Anthropic)
                u.contextWindow = rc.maxContextTokens;  // compacts there; 0 = unknown
            u.contextSplit = split;
            emit(u, depth, role);
        }
        history.push_back(resp->message);  // APPEND the assistant message unchanged (raw content kept)
        tr.write(Json::object({{"kind", "assistant"},
                               {"stopReason", resp->rawStopReason},
                               {"text", resp->message.text},
                               {"content", resp->message.raw},
                               {"usage", resp->usage.to_json()},
                               {"costUsd", cost},
                               {"ms", chatMs},
                               {"context", split.to_json()}}));
        if (!resp->message.text.empty()) res.finalText = resp->message.text;

        switch (resp->stopReason) {
            case StopReason::Refusal: {
                std::string msg = "The model refused to continue";
                if (!resp->refusalCategory.empty()) msg += " (category: " + resp->refusalCategory + ")";
                if (!resp->refusalExplanation.empty()) msg += ": " + resp->refusalExplanation;
                return finish_with(false, "refusal", res.finalText, msg,
                                   "Rephrase the task, or switch the role to another model in ~/.factoria/ai.json.");
            }
            case StopReason::PauseTurn:
                if (++pauseStreak > 8)
                    return finish_with(false, "error", res.finalText, "Too many consecutive pause_turn responses", "");
                continue;  // resend as-is: the API continues the paused turn
            case StopReason::MaxTokens:
                pauseStreak = 0;
                if (resp->message.toolCalls.empty()) {
                    history.push_back(Message::user(
                        "Your previous response was cut off by the output limit. Continue exactly where you stopped."));
                    tr.write(Json::object({{"kind", "user"}, {"text", "(continue after max_tokens)"}}));
                    continue;
                }
                break;  // tool calls may be truncated: answered with errors below
            default: pauseStreak = 0; break;
        }

        if (resp->message.toolCalls.empty()) {
            if (depth == 0 && hookSet.has_event(HookEvent::Stop)) {
                const HookOutcome stopped = fire(HookEvent::Stop, "",
                                                 Json::object({{"stop_hook_active", stopContinuations > 0},
                                                               {"last_assistant_message", resp->message.text}}));
                if (stopped.stop) {
                    info_event("A Stop hook ended the run" +
                               (stopped.stopReason.empty() ? std::string() : ": " + stopped.stopReason));
                } else if (stopped.blocked) {
                    if (stopContinuations < kMaxStopContinuations) {
                        ++stopContinuations;
                        const std::string why =
                            stopped.reason.empty() ? "a Stop hook asked you to keep going" : stopped.reason;
                        info_event("A Stop hook asked the model to continue: " + clip_text(why, 300));
                        const std::string note = "[Stop hook] " + why;
                        history.push_back(Message::user(note));
                        tr.write(Json::object({{"kind", "user"}, {"text", note}, {"hook", stopped.blockedBy}}));
                        continue;
                    }
                    info_event("A Stop hook kept refusing to let the run end; it was ended after " +
                               std::to_string(kMaxStopContinuations) + " continuations.");
                }
            }
            return finish_with(true, "end_turn", resp->message.text, "", "");
        }

        // One tool call with its hooks: PreToolUse can refuse it or change its arguments, PostToolUse / PostToolUseFailure add to
        // the result the model sees. The hooks see the command a tool_call wrapper names, as the model asked for it.
        auto run_tool = [&](const ToolCall& original) -> ToolResult {
            const bool hooked = hookSet.has_event(HookEvent::PreToolUse) || hookSet.has_event(HookEvent::PostToolUse) ||
                                hookSet.has_event(HookEvent::PostToolUseFailure);
            if (!hooked) return execute_tool(original, role, depth, &toolServers, &plan);
            ToolCall call = original;
            std::string hookName = call.name;
            Json hookInput = call.input.is_null() ? Json::object() : call.input;
            bool wrapped = false;
            if (plan.useCatalog && call.name == kToolCall && call.inputError.empty() &&
                !str(call.input, "command").empty()) {
                const Json* args = child(call.input, "arguments");
                if (!args || args->is_null() || args->is_object()) {
                    hookName = tool_name_for_command(str(call.input, "command"));
                    hookInput = args && args->is_object() ? *args : Json::object();
                    wrapped = true;
                }
            }
            if (hookSet.has_event(HookEvent::PreToolUse)) {
                const HookOutcome pre =
                    fire(HookEvent::PreToolUse, hookName,
                         Json::object({{"tool_name", hookName}, {"tool_input", hookInput}, {"tool_use_id", call.id}}));
                if (pre.updatedInput && pre.updatedInput->is_object()) {
                    hookInput = *pre.updatedInput;
                    if (wrapped)
                        call.input["arguments"] = hookInput;
                    else
                        call.input = hookInput;
                }
                if (pre.blocked || pre.stop) {
                    const std::string why = pre.blocked ? pre.reason : pre.stopReason;
                    const std::string by = pre.blockedBy.empty() ? std::string("a PreToolUse hook") : pre.blockedBy;
                    if (pre.stop && hookStopReason.empty())
                        hookStopReason = why.empty() ? "A hook stopped the run" : why;
                    AgentEvent startEv;
                    startEv.type = AgentEvent::Type::ToolStart;
                    startEv.toolName = call.name;
                    startEv.toolInput = call.input;
                    emit(startEv, depth, role);
                    Json err = Json::object({{"code", "blocked_by_hook"},
                                             {"message", "The tool call was blocked by " + by +
                                                             (why.empty() ? std::string(".") : ": " + why)},
                                             {"hint", "The tool did not run. Change what you ask for so the hook "
                                                      "accepts it, or tell the user what blocked it."}});
                    AgentEvent endEv;
                    endEv.type = AgentEvent::Type::ToolEnd;
                    endEv.toolName = call.name;
                    endEv.toolResult = err;
                    endEv.isError = true;
                    emit(endEv, depth, role);
                    ToolResult r;
                    r.toolUseId = call.id;
                    r.isError = true;
                    r.content = dump(err);
                    return r;
                }
            }
            ToolResult r = execute_tool(call, role, depth, &toolServers, &plan);
            const HookEvent postEvent = r.isError ? HookEvent::PostToolUseFailure : HookEvent::PostToolUse;
            if (hookSet.has_event(postEvent)) {
                Json input =
                    Json::object({{"tool_name", hookName}, {"tool_input", hookInput}, {"tool_use_id", call.id}});
                if (r.isError) {
                    input["error"] = r.content;
                    input["is_interrupt"] = false;
                } else {
                    Json parsed = parse(r.content);
                    input["tool_response"] = parsed.is_discarded() ? Json(r.content) : parsed;
                }
                const HookOutcome post = fire(postEvent, hookName, input);
                if (post.updatedToolOutput)
                    r.content = post.updatedToolOutput->is_string() ? post.updatedToolOutput->get<std::string>()
                                                                    : dump(*post.updatedToolOutput);
                if (!post.feedback.empty()) r.hookNotes += "\n\n[Hook feedback]\n" + context_text(post.feedback);
                if (!post.context.empty()) r.hookNotes += "\n\n[Context from hooks]\n" + context_text(post.context);
                if (post.stop && hookStopReason.empty())
                    hookStopReason = post.stopReason.empty() ? "A hook stopped the run" : post.stopReason;
            }
            return r;
        };

        // The token savers (savers.h) watch each result: the loop guard counts failures of one command and adds its redirect to the
        // third one, the learner notes which catalog commands were loaded and which failures a later call fixed.
        auto observe = [&](const ToolCall& call, ToolResult& r) {
            std::string command;
            Json args = Json::object();
            const bool wrapper = plan.useCatalog && call.name == kToolCall && call.inputError.empty();
            std::string why, hintText;
            if (plan.useCatalog && call.name == kToolDescribe && call.inputError.empty()) {
                std::vector<std::string> names;
                if (const Json* list = child(call.input, "commands"); list && list->is_array()) {
                    for (const Json& n : *list)
                        if (n.is_string()) names.push_back(n.get<std::string>());
                } else if (const std::string one = str(call.input, "commands", str(call.input, "command"));
                           !one.empty()) {
                    names.push_back(one);
                }
                for (const std::string& n : names) {
                    if (const CommandInfo* info = resolve_command(registry_, n, readOnly, why, hintText, granted))
                        learner.tool_loaded(info->name, info->category);
                }
                return;
            }
            if (wrapper) {
                if (const CommandInfo* info =
                        resolve_command(registry_, str(call.input, "command"), readOnly, why, hintText, granted)) {
                    command = info->name;
                    if (const Json* a = child(call.input, "arguments"); a && a->is_object()) args = *a;
                    const std::string toolName = tool_name_for_command(info->name);
                    if (std::none_of(plan.tools.begin(), plan.tools.end(),
                                     [&](const ToolDef& t) { return t.name == toolName; }))
                        learner.tool_loaded(info->name, info->category);  // used without a tool_describe first
                }
            } else if (auto it = toolToCommand_.find(call.name);
                       it != toolToCommand_.end() && !toolServers.owns(call.name)) {
                command = it->second;
                if (call.input.is_object()) args = call.input;
            }
            if (command.empty()) return;
            std::string code, message, hint;
            if (r.isError) {
                std::string body = r.content;
                if (const auto cut = body.find("\n\n[Hook"); cut != std::string::npos) body.resize(cut);
                const Json e = parse(body);
                code = str(e, "code");
                message = str(e, "message");
                hint = str(e, "hint");
            }
            learner.command_result(command, !r.isError, code, message, hint, args);
            if (!config_.savers.loopGuard) return;
            auto redirect = loopGuard.record(command, !r.isError, code, message, hint);
            if (!redirect) return;
            Json line = Json::object({{"kind", "saver"},
                                      {"saver", "loopGuard"},
                                      {"command", redirect->command},
                                      {"code", redirect->code},
                                      {"count", redirect->count},
                                      {"depth", depth}});
            if (!config_.savers.loopGuardJudge.empty()) {
                const std::string judged = loop_judge(*redirect, dump(args), line);
                if (!judged.empty()) redirect->text = judged;
            }
            line["judge"] = !line.value("judgeModel", std::string()).empty();
            line["text"] = redirect->text;
            tr.write(line);
            info_event(
                "Loop guard: " + redirect->command + " failed " + std::to_string(redirect->count) + " times with " +
                redirect->code + "; the model was told to try a different way" +
                (line["judge"].get<bool>() ? " (written by the " + config_.savers.loopGuardJudge + " role)" : "") +
                ".");
            Json body = parse(r.content);
            if (body.is_object()) {
                body["loopGuard"] = redirect->text;
                r.content = dump(body);
            } else {
                r.hookNotes += "\n\n" + redirect->text;  // our own words: after the data, not inside it
            }
        };

        // Execute ALL tool calls of this assistant turn and answer them in ONE user message.
        std::vector<ToolResult> results;
        std::vector<std::int64_t> toolMs;
        const bool truncated = resp->stopReason == StopReason::MaxTokens;
        for (const auto& call : resp->message.toolCalls) {
            if (is_cancelled(cancel_)) break;
            if (truncated) {
                ToolResult r;
                r.toolUseId = call.id;
                r.isError = true;
                r.content = dump(Json::object(
                    {{"code", "truncated"},
                     {"message", "Your response hit the output token limit before this tool call could be trusted; it "
                                 "was not run."},
                     {"hint", "Repeat the call with smaller content (e.g. write big files in several steps)."}}));
                results.push_back(std::move(r));
                toolMs.push_back(0);
                continue;
            }
            const std::int64_t toolStartMs = unix_time_ms_now();
            results.push_back(run_tool(call));
            observe(call, results.back());
            // Only now: the hooks and the loop guard read the result as the command returned it; the model gets data under its
            // marker and the hooks' own words after it.
            ToolResult& done = results.back();
            if (!done.dataMarker.empty()) done.content = wrap_content_for_model(done.dataMarker, done.content);
            done.content += done.hookNotes;
            done.dataMarker.clear();
            done.hookNotes.clear();
            toolMs.push_back(unix_time_ms_now() - toolStartMs);
        }
        if (is_cancelled(cancel_)) {
            // Still answer every tool_use so the transcript stays valid.
            for (std::size_t i = results.size(); i < resp->message.toolCalls.size(); ++i) {
                ToolResult r;
                r.toolUseId = resp->message.toolCalls[i].id;
                r.isError = true;
                r.content = "{\"code\":\"cancelled\",\"message\":\"cancelled by the user\"}";
                results.push_back(std::move(r));
            }
            history.push_back(Message::tool_results(std::move(results)));
            return finish_with(false, "cancelled", res.finalText, "cancelled", "");
        }
        Json trJson = Json::array();
        for (std::size_t i = 0; i < results.size(); ++i) {
            const ToolResult& r = results[i];
            Json entry = Json::object(
                {{"toolUseId", r.toolUseId},
                 {"isError", r.isError},
                 {"content", clip_text(r.content, 4000)},
                 {"bytes", r.content.size()}});  // the full size: `content` is clipped (ai.retrospective measures it)
            if (i < toolMs.size() && i < resp->message.toolCalls.size()) {
                entry["tool"] = resp->message.toolCalls[i].name;
                entry["ms"] = toolMs[i];  // how long the tool ran
            }
            trJson.push_back(std::move(entry));
        }
        tr.write(Json::object({{"kind", "tool_results"}, {"results", trJson}}));
        history.push_back(Message::tool_results(std::move(results)));
        if (!hookStopReason.empty()) {
            return finish_with(false, "hook_stop", res.finalText, hookStopReason,
                               "A hook answered continue: false. `ai.hooks` lists the hooks.");
        }
    }
}

}  // namespace fa::ai
