// AI Assistant panel.
//
// THREADING MODEL (important): the agent loop (ai::AgentSession) runs on a background
// thread. The engine, world, renderer and GPU are NOT thread-safe, so the agent is given a
// PROXY CommandRegistry (make_proxy_registry) that mirrors engine.commands(). Each proxy
// handler does not run the command itself; it pushes {name,args} into MainThreadQueue and
// blocks until Editor::on_frame() (main thread, before engine.frame()) executes it on the
// real registry and fulfils the promise. Events from the agent (text deltas, tool calls,
// usage) are appended to the run's pending list (AiRun, ai_runs.h) and drained on the main thread each frame.
//
// SEVERAL CHATS AT ONCE: every chat that is working has its own AiRun: agent thread, cancel flag, proxy registry, MCP
// endpoint, pending events and liveness (up to limits.maxConcurrentRuns of ai.json at a time). Their commands share the one
// MainThreadQueue, so the main thread applies them one at a time; each job carries its chat's id, which is how the editor
// knows which run changed which file (ai_note_command, the same-file warning and the Revert scope in ai_revert.cpp).
//
// CLI AGENTS (Claude Code) run their own loop in a child process and call tools over MCP. The editor serves MCP itself
// (one loopback HTTP endpoint with a secret path per run, AiRun::mcp) on that run's proxy registry, and the CLI's MCP
// config points there. Their edits therefore land in the live world, show in the viewport as they happen, take undo
// snapshots, and the play guards (ai_start, ai_blocks_play) cover them like an API provider's.
//
// CONVERSATIONS: the panel holds several chats as tabs (chat_, ai_chat.h). Each chat keeps its own transcript, the
// ai::Conversation that carries it from one message to the next (Claude Code session id / API message history), token
// totals, the unsent text and the pending pictures. A run names the chat its agent thread works for; the events are
// applied to that chat even when another tab is in front.
#include <algorithm>
#include <cstdio>
#include <ctime>
#include <string_view>

#include "ai_project_edit.h"
#include "editor_internal.h"
#include "fa/ai/commands.h"
#include "fa/ai/project_settings.h"
#include "fa/live/protocol.h"
#include "fa/mcp/server.h"
#include "fa/platform/app.h"
#include "fa/tooling/play_auto.h"
#include "imgui_internal.h"
#include "sokol_app.h"
#include "ui_backend.h"

namespace fa::editor {

namespace {

constexpr const auto& kRoleNames = ai::kAllRoles;  // all seven, in the order of the Roles window
constexpr const char* kEfforts[] = {"", "low", "medium", "high", "xhigh", "max"};  // "" = the role's default
constexpr u64 kContextLimits[] = {0, 100000, 200000, 300000, 400000, 500000, 600000, 800000};  // 0 = the model's window
constexpr const char* kRolesBlurb =
    "Your messages go to the Orchestrator. It answers and plans, and hands implementation work to\n"
    "the Worker, small mechanical edits to Fast, art to the Artist and sound to Audio by itself.\n"
    "A role you untick is not used: the Orchestrator does that work itself (nobody else is started).\n"
    "The Art critic and the Reviewer only run when you press Art critique or Game review; they cannot\n"
    "change anything. Unticked, their reviews run on the Orchestrator's model.";
constexpr std::size_t kMaxPendingImages = 10;  // per message (the API providers take 20 and the CLIs read each one)
constexpr float kThumb = 56.0f;                // pending pictures
constexpr float kThumbSent = 48.0f;            // pictures in the transcript

i64 now_epoch() { return static_cast<i64>(std::time(nullptr)); }

// The editor's own clock for "how long since": steady, in milliseconds (never the simulation's clock).
long long now_ms() {
    return std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::steady_clock::now().time_since_epoch())
        .count();
}
double now_seconds() { return static_cast<double>(now_ms()) / 1000.0; }

// One line of at most n bytes (cut at a UTF-8 character boundary), "..." when it was longer.
std::string short_line(std::string s, size_t n) {
    std::ranges::replace(s, '\n', ' ');
    if (s.size() <= n) return s;
    size_t cut = n;
    while (cut > 0 && (static_cast<unsigned char>(s[cut]) & 0xC0) == 0x80) --cut;
    s.resize(cut);
    return s + "...";
}

std::string clip(std::string s, size_t n) {
    if (s.size() > n) {
        s.resize(n);
        s += "\n... (truncated)";
    }
    return s;
}

// Lays small groups out left to right and starts a new row when the next one does not fit. Call place(width) right
// before submitting each group.
struct Flow {
    float avail = ImGui::GetContentRegionAvail().x;
    float spacing = ImGui::GetStyle().ItemSpacing.x;
    float used = 0;
    void place(float width) {
        if (used > 0 && used + spacing + width <= avail + 1.0f) {
            ImGui::SameLine();
            used += spacing + width;
        } else {
            used = width;
        }
    }
};

ImVec4 bar_color(double used) {
    if (used >= 0.9) return ImVec4(0.85f, 0.32f, 0.28f, 1);
    if (used >= 0.7) return ImVec4(0.88f, 0.68f, 0.22f, 1);
    return ImVec4(0.30f, 0.62f, 0.42f, 1);
}

// Right-click menu of a text box: Cut, Copy, Paste, Select all (ImGui has none). Opening the menu takes the focus from the
// box, so Cut, Paste and Select all activate it again (ActivateItemByID) and text_menu_callback applies them on the next
// frame inside ImGui's own buffer: cursor, wrapping and Ctrl+Z stay right. Copy reads the selection directly.
enum class TextAction { None, Cut, Paste, SelectAll, End };  // End only moves the cursor
struct PendingTextAction {
    ImGuiID id = 0;
    TextAction action = TextAction::None;
    bool atEnd = false;  // the box has no cursor of its own (another box was used last): paste at the end
};
PendingTextAction pendingTextAction;  // one menu is open at a time

int text_menu_callback(ImGuiInputTextCallbackData* d) {
    PendingTextAction& p = pendingTextAction;
    if (p.id != d->ID || p.action == TextAction::None) return 0;
    if (p.atEnd) d->CursorPos = d->SelectionStart = d->SelectionEnd = d->BufTextLen;
    int a = std::clamp(std::min(d->SelectionStart, d->SelectionEnd), 0, d->BufTextLen);
    int b = std::clamp(std::max(d->SelectionStart, d->SelectionEnd), 0, d->BufTextLen);
    if (a == b) a = b = std::clamp(d->CursorPos, 0, d->BufTextLen);
    if (p.action == TextAction::Cut) {
        ImGui::SetClipboardText(std::string(d->Buf + a, d->Buf + b).c_str());
        d->DeleteChars(a, b - a);
    } else if (p.action == TextAction::Paste) {
        if (const char* clip = ImGui::GetClipboardText(); clip && *clip) {
            d->DeleteChars(a, b - a);
            d->InsertChars(a, clip);
        }
    } else if (p.action == TextAction::SelectAll) {
        d->SelectAll();
    }
    p = {};
    return 0;
}

// A picture of the project (project-relative path) fitted in a size x size box; a grey button when the engine cannot
// read it (gif, webp) or the file is gone: the AI still gets the file either way.
void draw_thumb(Editor& ed, const std::string& path, float size) {
    const TextureEntry* t = ed.texture_for(path);
    if (t && t->w > 0 && t->h > 0) {
        const float scale = std::min(size / static_cast<float>(t->w), size / static_cast<float>(t->h));
        ImGui::Image(ImTextureRef(ImTextureID(ui::texture_from_view(t->view, true))),
                     ImVec2(static_cast<float>(t->w) * scale, static_cast<float>(t->h) * scale));
    } else {
        ImGui::BeginDisabled();
        ImGui::Button("image", ImVec2(size, size));
        ImGui::EndDisabled();
    }
    if (ImGui::IsItemHovered()) ImGui::SetTooltip("%s", path.c_str());
}

std::string reset_text(const LimitView& v, i64 now) {
    if (v.resetsAt <= 0) return "reset time unknown";
    if (v.wasReset) return "reset at " + format_clock(v.resetsAt, now);
    return "resets " + format_clock(v.resetsAt, now);
}

// What the cost estimate means, wherever the editor shows it.
constexpr const char* kApiCostTip =
    "API cost estimate: what this conversation's tokens would cost on the provider's pay-per-token API (USD, from the "
    "price\n"
    "the CLI reports or the engine's price table). While an agent works it is the engine's running estimate (every "
    "agent\n"
    "counts, workers included); the CLI's own total replaces it when the agent finishes.\n"
    "With a subscription (Claude Code / Codex sign-in, a ChatGPT plan...) none of this is charged on top of the plan: "
    "there\n"
    "only the plan windows at the top of the panel matter.";

// The provider's plan windows (a subscription's quota). They belong to the provider, not to a chat, so the panel draws
// them above the chat tabs. Nothing here is a guess: every number comes from what the CLI reported.
void draw_plan_windows(const ProviderLimits* limits, const std::string& provider, bool limitsExpected) {
    const i64 now = now_epoch();
    Flow flow;  // items wrap: a narrow panel gets one per row, a wide one several
    const float barW = std::min(180.0f, flow.avail);
    bool anyWindow = false;
    if (limits) {
        for (const ai::LimitWindow& w : sorted_limits(limits->windows)) {
            const LimitView v = limit_view(w, now);
            anyWindow = true;
            const std::string reset = reset_text(v, now);
            flow.place(barW + flow.spacing + ImGui::CalcTextSize(reset.c_str()).x);
            ImGui::BeginGroup();
            const std::string overlay = v.label + (v.known ? "  " + format_percent(v.used) + " used" : std::string());
            ImGui::PushStyleColor(ImGuiCol_PlotHistogram, bar_color(v.used));
            ImGui::ProgressBar(static_cast<float>(v.used), ImVec2(barW, 0), overlay.c_str());
            ImGui::PopStyleColor();
            ImGui::SameLine();
            ImGui::AlignTextToFramePadding();
            ImGui::TextDisabled("%s", reset.c_str());
            ImGui::EndGroup();
            if (ImGui::IsItemHovered()) {
                std::string tip = v.label + ": " +
                                  (v.known ? format_percent(v.used) + " of this window used." : "usage not reported.");
                if (v.wasReset)
                    tip += "\nThe window has reset since the last report (shown as 0% until " + provider +
                           " reports again).";
                else if (v.resetsAt > 0)
                    tip += "\nResets " + format_date_time(v.resetsAt) + ".";
                if (limits->updated > 0) {
                    tip += "\nAs of " + format_clock(limits->updated, now) + ": " + provider +
                           " reports the plan windows once per message,\n"
                           "after its first model call, so they do not move while it works.";
                }
                ImGui::SetTooltip("%s", tip.c_str());
            }
        }
    }
    if (limitsExpected && !anyWindow) {
        const char* note = "Plan usage updates after the first message.";
        flow.place(ImGui::CalcTextSize(note).x);
        ImGui::AlignTextToFramePadding();
        ImGui::TextDisabled("%s", note);
    }
}

// Context, tokens and cost estimate of one chat (below the tabs). Nothing here is a guess: every number comes from what
// the CLI or the API reported; what has not arrived yet is not drawn.
void draw_usage_area(const AiChat& chat, bool subscription) {
    Flow flow;  // items wrap: a narrow panel gets one per row, a wide one several
    const float barW = std::min(180.0f, flow.avail);
    if (chat.contextTokens > 0) {
        const bool known = chat.contextWindow > 0;
        const std::string text =
            "Context " + format_tokens(chat.contextTokens) + (known ? " / " + format_tokens(chat.contextWindow) : "");
        const float w = known ? barW : ImGui::CalcTextSize(text.c_str()).x;
        flow.place(w);
        ImGui::BeginGroup();
        if (known) {
            const double frac =
                std::min(1.0, static_cast<double>(chat.contextTokens) / static_cast<double>(chat.contextWindow));
            ImGui::PushStyleColor(ImGuiCol_PlotHistogram, bar_color(frac));
            ImGui::ProgressBar(static_cast<float>(frac), ImVec2(barW, 0), text.c_str());
            ImGui::PopStyleColor();
        } else {
            ImGui::AlignTextToFramePadding();
            ImGui::TextUnformatted(text.c_str());
        }
        ImGui::EndGroup();
        if (ImGui::IsItemHovered()) {
            ImGui::BeginTooltip();
            ImGui::Text("How much the model reads on every message: the whole conversation so far (input and cached\n"
                        "tokens of the last model call)%s.",
                        known ? ", against the size of its context window" : "");
            const ai::ContextSplit& split = chat.contextSplit;
            if (split.known()) {
                // Estimates from the request's size (about 3.75 bytes per token), not the provider's count.
                ImGui::Separator();
                ImGui::Text("Where the last call's context went (estimated):");
                std::string system = format_tokens(ai::estimate_tokens(split.systemBytes));
                if (split.catalogCount > 0) {
                    system += ", of which the catalog of " + std::to_string(split.catalogCount) +
                              " more commands: " + format_tokens(ai::estimate_tokens(split.catalogBytes));
                }
                ImGui::BulletText("System prompt: %s", system.c_str());
                ImGui::BulletText("Tool definitions: %s (%d tools)",
                                  format_tokens(ai::estimate_tokens(split.toolBytes)).c_str(), split.toolCount);
                ImGui::BulletText("Conversation: %s",
                                  format_tokens(ai::estimate_tokens(split.conversationBytes)).c_str());
            }
            ImGui::EndTooltip();
        }
    }
    ai::Usage u = chat.usage;
    u += chat.run.usage();  // the run in progress: every agent's running totals, live
    const double cost = chat.costUsd + chat.run.cost();
    if (cost > 0) {
        char text[96];
        // A CLI with a sign-in (Claude Code, Codex) runs on a subscription: the dollars are what the same tokens would cost
        // on the pay-per-token API, none of it is charged on top of the plan.
        std::snprintf(text, sizeof text, "API cost est. $%.4f%s", cost,
                      subscription ? " (not billed on a subscription)" : "");
        flow.place(ImGui::CalcTextSize(text).x);
        ImGui::AlignTextToFramePadding();  // same height as the bar next to it
        ImGui::TextUnformatted(text);
        if (ImGui::IsItemHovered()) ImGui::SetTooltip("%s", kApiCostTip);
    }
    if (u.inputTokens || u.outputTokens || u.cacheReadTokens || u.cacheCreationTokens) {
        char text[160];
        std::snprintf(text, sizeof text, "Tokens in %s  out %s  cache %s", format_tokens(u.inputTokens).c_str(),
                      format_tokens(u.outputTokens).c_str(),
                      format_tokens(u.cacheReadTokens + u.cacheCreationTokens).c_str());
        flow.place(ImGui::CalcTextSize(text).x);
        ImGui::AlignTextToFramePadding();
        ImGui::TextUnformatted(text);
        if (ImGui::IsItemHovered()) {
            ImGui::SetTooltip(
                "Tokens used by this conversation so far, live while an agent works.\nin = new input, out = what the "
                "model wrote,\n"
                "cache = input read from or written to the prompt cache.\n"
                "Claude Code reports a message's output tokens early, so out can lag until the agent finishes.");
        }
    }
}

// "Opus 5.5  (opus)", or just the id when the provider gives no name.
std::string model_label(const ai::ModelInfo& m) { return m.name.empty() ? m.id : m.name + "  (" + m.id + ")"; }

// What a model's tooltip says: its description, and the model an alias stands for.
std::string model_tip(const ai::ModelInfo& m) {
    std::string tip = m.description;
    if (!m.resolved.empty()) tip += (tip.empty() ? "= " : "\n= ") + m.resolved;
    return tip;
}

}  // namespace

// ---------------------------------------------------------------------------------------------------------------------

// The menu of the InputText just submitted on `text` (which must pass text_menu_callback with CallbackAlways).
void Editor::text_menu(const std::string& text, bool readOnly) {
    const ImGuiID id = ImGui::GetItemID();
    if (id == 0 || !ImGui::BeginPopupContextItem())
        return;  // 0: the box is scrolled out of a small window (no menu to open)
    const ImGuiInputTextState* s = ImGui::GetInputTextState(id);
    // ImGui keeps a box's cursor only while its text is unchanged (an editable box) and no other box was used since.
    const bool fresh =
        !s || (!readOnly && std::string_view(s->TextA.Data ? s->TextA.Data : "", size_t(s->TextLen)) != text);
    size_t a = 0, b = 0;
    if (!fresh && s->HasSelection()) {
        a = std::min<size_t>(std::min(s->GetSelectionStart(), s->GetSelectionEnd()), text.size());
        b = std::min<size_t>(std::max(s->GetSelectionStart(), s->GetSelectionEnd()), text.size());
    }
    auto later = [&](TextAction action) {
        pendingTextAction = {id, action, fresh};
        ImGui::ActivateItemByID(id);
    };
    auto item = [&](const char* label, const char* keys, bool enabled) {
        const bool chosen = ImGui::MenuItem(label, keys, false, enabled);
        at_track(std::string("textmenu:") + label);
        return chosen;
    };
    if (!readOnly && item("Cut", "Ctrl+X", a < b)) later(TextAction::Cut);
    if (item("Copy", "Ctrl+C", a < b)) ImGui::SetClipboardText(text.substr(a, b - a).c_str());
    if (!readOnly) {
        const char* clip = ImGui::GetClipboardText();
        if (item("Paste", "Ctrl+V", clip && *clip)) later(TextAction::Paste);
    }
    ImGui::Separator();
    if (item("Select all", "Ctrl+A", !text.empty())) later(TextAction::SelectAll);
    ImGui::EndPopup();
}

// A transcript message as a read-only, word-wrapped text box sized to its text: drag to select, Ctrl+C or the right-click
// menu to copy. It looks like plain text and scrolls with the transcript.
void Editor::message_text(const char* id, std::string& text, const ImVec4* color) {
    const ImGuiStyle& st = ImGui::GetStyle();
    const float w = ImGui::GetContentRegionAvail().x;
    const float wrap =
        std::max(1.0f, w - st.FramePadding.x * 2 - st.ScrollbarSize);  // what ImGuiInputTextFlags_WordWrap uses
    // Its line count as InputTextLineIndexBuild counts it, so the box never needs a scrollbar of its own.
    const char* end = text.data() + text.size();
    int lines = 0;
    for (const char* p = text.data(); p < end; p = *p == '\n' ? p + 1 : p) {
        ++lines;
        p = ImFontCalcWordWrapPositionEx(ImGui::GetFont(), ImGui::GetFontSize(), p, end, wrap,
                                         ImDrawTextFlags_WrapKeepBlanks);
    }
    lines = std::max(lines, 1) + (!text.empty() && text.back() == '\n' ? 1 : 0);
    ImGui::PushStyleColor(ImGuiCol_FrameBg, ImVec4(0, 0, 0, 0));
    if (color) ImGui::PushStyleColor(ImGuiCol_Text, *color);
    ImGui::InputTextMultiline(
        id, &text, ImVec2(w, static_cast<float>(lines) * ImGui::GetFontSize() + st.FramePadding.y * 2),
        ImGuiInputTextFlags_ReadOnly | ImGuiInputTextFlags_WordWrap | ImGuiInputTextFlags_CallbackAlways,
        text_menu_callback);
    at_track("ai:message");
    ImGui::PopStyleColor(color ? 2 : 1);
    text_menu(text, true);
}

void Editor::ai_refresh_providers() {
    if (aiDetecting_.load()) return;
    if (aiDetectThread_.joinable()) aiDetectThread_.join();
    aiDetecting_ = true;
    aiDetectThread_ = std::thread([this] {
        const AppWakeOnExit wake("ai detect");
        ai::AiConfig cfg;
        std::string err;
        auto loaded = ai::load_config();
        if (loaded)
            cfg = *loaded;
        else {
            err = loaded.error().to_string();
            cfg = ai::default_config();
        }
        std::vector<ai::ProviderStatus> st = ai::detect_providers(cfg);
        {
            std::lock_guard<std::mutex> lock(aiMu_);
            aiConfig_ = cfg;
            aiStatus_ = st;
            aiConfigError_ = err;
        }
        ai_project_invalidate();  // the project's resolution is over the config just read
        aiDetected_ = true;
        // The models each available provider offers (the Roles window's lists): asked of the providers themselves, so new
        // releases show up. Claude Code starts its CLI for this, a local server may be down: hence after the detection.
        std::map<std::string, ProviderModels> models;
        for (const ai::ProviderStatus& s : st) {
            if (!s.available || ai::is_asset_only_kind(cfg.providers.at(s.name).kind)) continue;
            ProviderModels& pm = models[s.name];
            if (auto listed = ai::list_models(cfg.providers.at(s.name)))
                pm.models = std::move(*listed);
            else
                pm.error = listed.error().to_string();
        }
        {
            std::lock_guard<std::mutex> lock(aiMu_);
            aiModels_ = std::move(models);
        }
        aiDetecting_ = false;
    });
}

std::shared_ptr<CommandRegistry> Editor::make_proxy_registry(AiRun& run) {
    AiRun* const r =
        &run;  // outlives the registry: ai_end_run joins the thread and stops the endpoint before it frees the run
    auto reg = std::make_shared<CommandRegistry>();
    for (const CommandInfo* ci : engine_->commands().list()) {
        CommandInfo info = *ci;
        const std::string name = info.name;
        // A critic's or reviewer's run (its MCP endpoint included) holds only the commands that observe and play: the capability set
        // of those roles has to allow the PNGs of game.screenshot, so the set alone would not keep scene.save out.
        if (ai::is_review_role(run.role) && !ai::is_read_only_tool(info)) continue;
        // With `device` a command waits for a linked game, so it runs here too. The handler is copied now: the agent
        // thread never reads the engine's registry.
        const CommandHandler onDevice =
            live::is_device_command(name) ? engine_->commands().handler(name) : CommandHandler();
        if (name == "play.auto") {
            // A run plays for minutes in a `factoria` child process and touches no engine state of the editor, so it runs right here on
            // the agent thread: through the queue it would hold the UI thread for the whole run (the window frozen, Stop and closing
            // unable to end it). The run's cancel flag kills the child when the person presses Stop.
            reg->add(info, [this, r, name, onDevice, dir = projectDir_](const Json& args) -> Json {
                struct Listed {  // the Play sessions window reads the folder again, whether the run ended well or not
                    std::atomic<bool>& flag;
                    ~Listed() {
                        flag = true;
                        app_wake("play sessions");
                    }
                } listed{playSessionsOutside_};
                if (onDevice &&
                    command_runs_on_device(name, args))  // no child: the link to the device is this process's
                    return run_waiting_for_device(onDevice, args, r->cancel);
                return play_auto_in_child(dir, args, &r->cancel);
            });
            continue;
        }
        reg->add(info, [this, r, name, onDevice](const Json& args) -> Json {
            if (onDevice && command_runs_on_device(name, args))
                return run_waiting_for_device(onDevice, args, r->cancel);
            // The run's chat id tags the job: the main thread knows which chat each command belongs to (ai_note_command).
            CommandResult res = queue_.call(name, args, &r->cancel, r->chatId);
            if (!res.ok) {
                throw CommandError(res.error.value("code", "failed"), res.error.value("message", "command failed"),
                                   res.error.value("hint", ""));
            }
            return res.result;
        });
    }
    // ai.run: a CLI orchestrator delegates with it over MCP. It runs on the caller's thread (an MCP connection), not
    // through the queue: the sub-agent's own commands come back through this proxy, so the main thread stays free.
    ai::AiCommandOptions ao;
    ao.loadConfig = [this]() -> Result<ai::AiConfig> { return ai_project_config(true); };
    ao.projectDir = [dir = projectDir_] { return dir; };
    // ai.settings.get/set read and write the same ai.json the editor loaded, and tell the editor when a command changed a file so the
    // windows do not keep showing (and later saving over) the old values.
    ao.aiConfigPath = ai_user_config().sourcePath;
    ao.onUserConfigChanged = [this] {
        ai_project_invalidate();
        aiUserFileChanged_ = true;
        app_wake("ai settings");
    };
    ao.onProjectConfigChanged = [this] {
        ai_project_invalidate();
        aiProjectFileChanged_ = true;
        app_wake("ai settings");
    };
    ao.providerFactory = aiFactory_;
    // Paid asset calls count into this chat's run and, above limits.askAboveUsd, wait for the user's card (ai_asset_approval.h):
    // the wait is on this agent/MCP thread, the UI thread only draws the card.
    ao.assetRunKey = r->chatId;
    ao.assetApprover = [this](const ai::AssetApprovalRequest& req) { return aiApprovals_.ask(req); };
    ao.cancel = &r->cancel;
    ao.cancelCause = [r] { return r->cancel_cause(); };
    ao.mcpUrl = r->mcp.url();
    // The worker's events reach the panel live: into the run's pending events (one lock, same queue as the orchestrator's
    // own events, so the order is the order they happened), drawn one level in. They are drained into the chat that
    // started the run, whichever tab is in front.
    ao.onRunStart = [r](const ai::AiRunInfo& info) { r->delegate_started(info, now_ms()); };
    ao.onRunEvent = [r](const ai::AiRunInfo& info, const ai::AgentEvent& ev) { r->delegate_event(info, ev, now_ms()); };
    ao.onRunProcess = [r](const ai::AiRunInfo& info, long long pid) { r->delegate_process(info, pid); };
    ao.onRunEnd = [r](const ai::AiRunInfo& info, bool ok, const std::string& report, const std::string& error) {
        r->delegate_ended(info, ok, report, error, now_ms());
    };
    ai::register_ai_commands(*reg, ao);
    // The filter above only saw the engine's commands: a critic's or reviewer's endpoint must not list or run ai.run, ai.review,
    // ai.settings.set... either. Only what observes and plays stays.
    if (ai::is_review_role(run.role)) {
        std::vector<std::string> drop;
        for (const CommandInfo* ci : reg->list())
            if (!ai::is_read_only_tool(*ci)) drop.push_back(ci->name);
        for (const std::string& n : drop) reg->remove(n);
    }
    // The AI module's own commands run right here on the agent thread, not through the queue (where run_queued offers each review sheet
    // a command makes). One that changes the project and answers with a review sheet id (assets.generate_image with a count: a sheet of
    // candidates for a slot) has its sheet offered the same way: the toast is posted to the UI thread (poll_review shows it).
    std::vector<std::string> own;
    for (const CommandInfo* ci : reg->list())
        if (!ci->readOnly && !engine_->commands().has(ci->name) && ci->name != "assets.pick" &&
            ci->name != "review.pick")
            own.push_back(ci->name);
    for (const std::string& name : own) {
        CommandInfo info = *reg->info(name);
        CommandHandler inner = reg->handler(name);
        if (!inner) continue;
        reg->add(std::move(info), [this, inner, project = projectDir_](const Json& args) -> Json {
            Json out = inner(args);
            if (ReviewAnnounce a = review_announce_from(out, args); !a.sheet.empty()) {
                a.project = project;  // poll_review drops it if another project is open by then
                std::lock_guard<std::mutex> lock(reviewInboxMu_);
                reviewInbox_.push_back(std::move(a));
            }
            return out;
        });
    }
    return reg;
}

AiRun* Editor::ai_run_of(const std::string& chatId) const {
    for (const auto& r : aiRuns_)
        if (r->chatId == chatId) return r.get();
    return nullptr;
}

bool Editor::ai_chat_running(const std::string& chatId) const {
    const AiRun* r = ai_run_of(chatId);
    return r && r->active();
}

bool Editor::ai_running() const {
    return std::ranges::any_of(aiRuns_, [](const auto& r) { return r->active(); });
}

int Editor::ai_max_runs() {
    int limit = 1;
    if (!ai_with_project_config([&](const ai::AiConfig& cfg) { limit = cfg.limits.maxConcurrentRuns; })) {
        std::lock_guard<std::mutex> lock(aiMu_);
        limit = aiConfig_.limits.maxConcurrentRuns;
    }
    return std::clamp(limit, 1, ai::kMaxConcurrentRunsCap);
}

// The project's config: the editor's in-memory ai.json with the project's settings file on top (ai::resolve_ai_config_over), so
// the editor has one source for the user's side. A project without a settings file runs with aiConfig_ exactly as it is, passed
// by reference (no copy: the panels ask every frame). With a file, the resolution is cached for a second (the panels share it) and
// a run (`fresh`) resolves again. The existence of the file is checked at most once a second as well, not per frame and panel.
bool Editor::ai_with_project_config(const std::function<void(const ai::AiConfig&)>& use, Error* error, bool fresh) {
    const long long nowMs = now_ms();
    std::string key;
    bool hasFile = false;
    std::shared_ptr<const ai::AiConfig> cached;  // a resolution from the last second
    bool cacheHit = false;
    Error cachedError;
    std::uint64_t generation = 0;  // the invalidation count the resolution below starts from
    {
        std::lock_guard<std::mutex> lock(aiProjMu_);
        generation = aiProjGen_;
        if (!projectDir_.empty() && (fresh || aiProjFileDir_ != projectDir_ || nowMs - aiProjFileAtMs_ >= 1000)) {
            std::error_code ec;  // never the throwing overload: this runs on the UI thread every frame
            aiProjFileDir_ = projectDir_;
            aiProjFileAtMs_ = nowMs;
            aiProjHasFile_ =
                std::filesystem::is_regular_file(utf8_path(projectDir_) / ".factoria" / "ai" / "settings.json", ec);
        }
        hasFile = !projectDir_.empty() && aiProjHasFile_;
        key = projectDir_;
        if (hasFile && !fresh && aiProjKey_ == key && nowMs - aiProjAtMs_ < 1000) {
            cacheHit = true;
            cached = aiProjConfig_;
            cachedError = aiProjError_;
        }
    }
    if (cacheHit) {  // `use` runs without the cache lock: it may ask for the config again
        if (!cached) {
            if (error) *error = cachedError;
            return false;
        }
        use(*cached);
        return true;
    }
    if (!hasFile) {
        std::lock_guard<std::mutex> lock(aiMu_);
        if (aiConfig_.providers.empty()) {
            const ai::AiConfig defaults = ai::default_config();
            use(defaults);
        } else {
            use(aiConfig_);
        }
        return true;
    }
    ai::AiConfig inherited;
    {
        std::lock_guard<std::mutex> lock(aiMu_);
        inherited = aiConfig_.providers.empty() ? ai::default_config() : aiConfig_;
    }
    auto resolved = ai::resolve_ai_config_over(key, inherited);
    std::shared_ptr<const ai::AiConfig> config;
    {
        std::lock_guard<std::mutex> lock(aiProjMu_);
        // Resolved without the lock: if ai_project_invalidate() ran meanwhile (a save, an Accept, a changed ai.json) this answer was
        // read from files that may have changed since, and is used by this call only, never kept for the next second.
        const bool stillCurrent = generation == aiProjGen_;
        if (resolved) config = std::make_shared<const ai::AiConfig>(std::move(resolved->config));
        if (stillCurrent) {
            aiProjKey_ = key;
            aiProjAtMs_ = nowMs;
            if (resolved) {
                aiProjConfig_ = config;
            } else {
                aiProjConfig_.reset();
                aiProjError_ = resolved.error();
            }
        }
    }
    if (!config) {
        if (error) *error = resolved.error();
        return false;
    }
    use(*config);
    return true;
}

Result<ai::AiConfig> Editor::ai_project_config(bool fresh) {
    std::optional<ai::AiConfig> copy;
    Error error;
    if (!ai_with_project_config([&](const ai::AiConfig& cfg) { copy = cfg; }, &error, fresh)) return error;
    return std::move(*copy);
}

// The chat tabs belong to the open project (<project>/.factoria/ai/chats): when the project changed (boot() stopped the
// agent first, which saved its chat), load the new project's tabs. Called by everything that touches chat_, so boot()
// needs no knowledge of the chats.
void Editor::ai_sync_chats() {
    const std::string want =
        projectDir_.empty() ? std::string() : utf8_string(utf8_path(projectDir_) / ".factoria" / "ai" / "chats");
    if (chat_.dir == want) return;
    chat_.open_dir(want);
    aiHistory_.clear();
    aiHistoryDelete_.clear();
    aiTabForce_ = 2;
}

// Adds a copied picture to the active chat's pending strip, or tells the user why not.
void Editor::ai_add_pending(Result<ChatAttachment> attached) {
    if (attached)
        chat_.current().pending.push_back(*attached);
    else
        notify(attached.error().to_string(), 1);
}

void Editor::ai_attach_path(const std::string& path) {
    ai_sync_chats();
    if (!engine_) {
        notify("Open a project first: attached pictures are kept in the project's .factoria/ai/attachments folder.", 1);
        return;
    }
    if (chat_.current().pending.size() >= kMaxPendingImages) {
        notify("At most " + std::to_string(kMaxPendingImages) +
                   " pictures per message. Send this one first, then attach more.",
               1);
        return;
    }
    ai_add_pending(attach_file(projectDir_, path));
}

void Editor::ai_paste_image() {
    ai_sync_chats();
    if (!engine_) return;
    const std::vector<std::uint8_t> png = clipboard_image_png();
    if (png.empty()) return;  // no picture on the clipboard: nothing to attach
    if (chat_.current().pending.size() >= kMaxPendingImages) {
        notify("At most " + std::to_string(kMaxPendingImages) +
                   " pictures per message. Send this one first, then paste more.",
               1);
        return;
    }
    ai_add_pending(attach_bytes(projectDir_, "paste.png", png));
}

void Editor::ai_on_files_dropped() {
    const int n = sapp_get_num_dropped_files();
    if (n <= 0) return;
    showAi_ = true;
    focus_window("AI Assistant");
    for (int i = 0; i < n; ++i) ai_attach_path(sapp_get_dropped_file_path(i));
}

// The run of `chat`, not yet registered: its own MCP endpoint (the one CLI agents attach) is up. nullptr, with a notice, when
// every slot of limits.maxConcurrentRuns is taken or the endpoint cannot start. Reviews (ai_review.cpp) start their runs the same way.
std::unique_ptr<AiRun> Editor::ai_new_run(const AiChat& chat) {
    if (ai_run_count() >= ai_max_runs()) {
        notify(std::to_string(ai_run_count()) +
                   " chats are already running (the limit is limits.maxConcurrentRuns in ai.json). " +
                   "Wait for one to finish or press Stop in its tab.",
               1);
        return nullptr;
    }
    auto owned = std::make_unique<AiRun>(chat.id);
    AiRun& run = *owned;
    // StreamHandler: a long ai.run call reports progress (what the worker does) as MCP notifications on its own request, so
    // Claude Code, which aborts a call that stays silent for 300 s, keeps waiting for as long as the worker really works.
    auto started =
        run.mcp.start([r = &run, dir = projectDir_, session = run.mcpSession](
                          std::string_view message, const McpHttpServer::Notify& emit) -> std::optional<std::string> {
            std::shared_ptr<CommandRegistry> proxy;
            std::string role;
            {
                std::lock_guard<std::mutex> lock(r->mu);
                proxy = r->proxy;
                role = r->endpointRole;
            }
            if (!proxy) return std::nullopt;  // not reached: the URL is handed out after the run's proxy exists
            // The CLI agent behind this endpoint can do what its role's capabilities allow and no more (a builder's CLI cannot publish
            // through MCP; a critic's registry holds only the commands that observe and play, make_proxy_registry); the scopes travel
            // with each command to the main thread (MainThreadQueue).
            CommandCapabilityScope roleCapabilities(ai::role_capabilities(role), ai::role_denial_hint(role));
            SimpleMcpHost host(*proxy, dir);
            McpServer server(host);  // one server per message, sharing the run's session (handshake, cancellation)
            server.share_session(session);
            server.set_notification_sink([&emit](const std::string& n) { emit(n); });
            return server.handle_message(message);
        });
    if (!started) {
        notify(started.error().to_string(), 2);
        return nullptr;
    }
    return owned;
}

void Editor::ai_start(const std::string& task) {
    if (!engine_ || task.empty()) return;
    if (play_ != PlayState::Edit) {  // its scene edits would be thrown away at Stop
        notify("Stop the game first (F5): changes made while it runs are thrown away at Stop.", 1);
        return;
    }
    ai_sync_chats();
    ai_drain_events();  // the result of the previous run may still be waiting
    // One run per chat; several chats run at the same time, up to limits.maxConcurrentRuns. Each run has its own agent
    // thread, cancel flag, proxy registry and MCP endpoint; their commands share the one main-thread queue.
    if (ai_chat_busy(chat_.current().id)) return;
    AiChat& chat = chat_.current();
    std::unique_ptr<AiRun> owned = ai_new_run(chat);
    if (!owned) return;
    AiRun& run = *owned;

    ChatItem user;
    user.kind = ChatItem::Kind::User;
    user.text = task;
    std::vector<std::string> imageFiles;  // absolute paths for the agent
    for (const ChatAttachment& a : chat.pending) {
        user.images.push_back(a.path);
        imageFiles.push_back(utf8_string(utf8_path(projectDir_) / utf8_path(a.path)));
    }
    chat.pending.clear();
    const std::string revertNote =
        revert_line(chat.items);  // before this message: what the user reverted since the last one
    chat.items.push_back(std::move(user));
    if (chat.title.empty()) chat.title = chat_title_from(task);
    chat.updated = now_epoch();
    chat.forceScroll = true;
    chat.run.clear();

    // The entity selected in the viewport is what "this" and "it" mean. The transcript shows only what was typed.
    std::string prompt = task;
    if (const Entity sel = selected(); !sel.is_null()) {
        std::vector<std::pair<std::string, std::string>> others;  // the rest of a multi-selection, in selection order
        for (const std::string& oid : selection_peek().ids()) {
            const Entity o = oid == world().id_of(sel) ? kNullEntity : world().find_by_id(oid);
            if (!o.is_null()) others.emplace_back(world().info(o).name, oid);
        }
        prompt = selection_line(world().info(sel).name, world().id_of(sel), others) + "\n" + task;
    }
    if (!revertNote.empty()) prompt = revertNote + "\n" + prompt;

    run.startedAt = now_epoch();
    ai::asset_run_begin(chat.id);  // the run's asset spending starts at 0 and "Approve all" is off again
    run.reset_live(now_ms());      // a fresh run: nothing is left of any earlier one's liveness
    aiTouch_.begin(chat.id);
    ai_run_checkpoint_begin(run, task);  // before the agent thread exists: it cannot touch a file first
    aiRuns_.push_back(std::move(owned));
    ai_launch(run, prompt, imageFiles);
}

void Editor::ai_launch(AiRun& run, const std::string& prompt, const std::vector<std::string>& imageFiles) {
    AiChat* chat = chat_.find(run.chatId);
    if (!chat) {  // the chat is gone (the project changed): nothing to run for
        ai_end_run(run, nullptr);
        return;
    }
    if (run.thread.joinable()) run.thread.join();
    auto resolved = ai_project_config(true);
    if (!resolved) {
        // The project's AI settings file is invalid (or ai.json is): the run ends with the error that names the file, the JSON
        // pointer and the fix, instead of running with settings the user did not mean.
        ai::SessionResult res;
        res.ok = false;
        res.stopReason = "error";
        res.error = resolved.error().message;
        res.hint = resolved.error().hint;
        run.running = true;
        run.lastActivityMs = now_ms();
        run.turn_ended(std::move(res));
        return;
    }
    ai::AiConfig cfg = std::move(*resolved);
    run.stuckAfterSeconds = cfg.limits.stuckAfterSeconds;
    run.folderLocks = cfg.limits.folderLocks;
    ai::SessionOptions opt;
    opt.projectDir = projectDir_;
    // The orchestrator hands the work to the other roles itself (the "AI roles" popup). A review (ai_review.cpp) runs a critic or
    // a reviewer instead, who cannot delegate.
    opt.role = run.role.empty() ? std::string(ai::kRoleOrchestrator) : run.role;
    opt.extraSystem = run.extraSystem;
    opt.allowDelegation = !ai::is_review_role(opt.role);
    opt.conversation = chat->conversation;  // resumes the chat when the provider is the same one that produced it
    opt.mcpUrl = run.mcp.url();
    AiRun* const r = &run;
    opt.onProcessStart = [r](long long pid, const std::string& role) { r->process_started(pid, role); };
    run.provider = cfg.effective_role(opt.role).provider;
    auto proxy = make_proxy_registry(run);
    {
        std::lock_guard<std::mutex> lock(run.mu);
        run.proxy = proxy;
        run.endpointRole = opt.role;
    }
    run.running = true;
    run.lastActivityMs = now_ms();
    ai::ProviderFactory factory = aiFactory_;
    run.thread = std::thread([r, cfg, opt, prompt, imageFiles, proxy, factory] {
        const AppWakeOnExit wake("ai");
        ai::AgentSession session(*proxy, cfg, opt);
        if (factory) session.set_provider_factory(factory);
        session.set_event_handler([r](const ai::AgentEvent& ev) { r->note_event(ev, now_ms()); });
        session.set_cancel_flag(&r->cancel);
        session.set_cancel_cause([r] { return r->cancel_cause(); });
        r->turn_ended(session.run(prompt, imageFiles));
    });
}

// Stops every run: the project is closing, or the editor is. Each agent thread ends (its queued commands fail at once), its
// endpoint stops, its last events are applied and its chat is saved.
void Editor::ai_stop(const char* cause) {
    for (auto& r : aiRuns_) r->request_cancel(cause);
    aiApprovals_.close();                 // a call waiting for the user's yes ends as stopped
    ai::asset_run_begin(kImagePanelRun);  // the Image panel's spending in this run of the project starts at 0 too
    queue_.close();
    for (auto& r : aiRuns_) {
        if (r->thread.joinable()) r->thread.join();
        r->mcp.stop();  // after the cancel and the closed queue: its requests (ai.run included) end instead of waiting
        r->running = false;
    }
    std::vector<std::string> ids;
    for (const auto& r : aiRuns_) ids.push_back(r->chatId);
    for (const std::string& id : ids) {
        if (AiRun* r = ai_run_of(id))
            ai_drain_run(*r);  // the cancelled run's last events and result (cancel set: no continuation)
        if (AiRun* r = ai_run_of(id)) ai_end_run(*r, chat_.find(id));  // a worker that never reported back
    }
    queue_.reopen();
    aiApprovals_.reopen();
    aiCardNotified_.clear();
    ai_flush_conflicts();
}

void Editor::ai_end_run(AiRun& run, AiChat* c) {
    const std::string chatId = run.chatId;
    aiLocks_.release_run(
        chatId);  // the run's folder locks end with it, whatever ended it (done, Stop, failure, project closed)
    if (c) {
        for (ChatItem& it : c->items) {  // a tool call whose end never came (the call was cut off)
            if (it.kind == ChatItem::Kind::Tool && !it.done) {
                it.done = true;
                it.isError = true;
                it.result = "no result: the run ended before this call returned";
            }
        }
        c->run.settle_all(c->usage, c->costUsd);  // a run cut short (Stop, a closed project) keeps what it spent
        ai_run_checkpoint_finish(run, *c);
        chat_.save(*c);  // saved after every run (no timer): the chat survives a crash or a closed editor
        chat_.save_open_list();
        if (c->id != chat_.current().id)  // the run was in a tab that is not in front: say it is over
            notify("The assistant finished in chat \"" +
                       (c->title.empty() ? std::string("New chat") : short_line(c->title, 40)) + "\"",
                   0);
    } else {
        run.checkpointId.clear();
        aiTouch_.end(chatId, {});
    }
    if (chatId == aiReview_.chatId)
        aiReview_.stopped = run.cancel.load();  // the user stopped a reviewer (ai_review_tick)
    run.request_cancel("run_ended");  // anything of this run still blocked on the queue or on its endpoint ends
    if (run.thread.joinable()) run.thread.join();
    run.mcp.stop();
    run.clear_live();
    std::erase_if(aiRuns_, [&](const std::unique_ptr<AiRun>& r) { return r.get() == &run; });  // frees `run`
}

// What the orchestrator is told when a worker it started finished after its turn ended.
static std::string continuation_prompt(const std::vector<std::pair<ai::AiRunInfo, std::string>>& reports) {
    std::string out =
        "The worker you started with ai_run finished after your turn ended, so its result never reached you. "
        "Here is what it reported.\n";
    for (const auto& [info, text] : reports) {
        out += "\n--- " + info.role + " worker, task: " + clip(info.task, 300) + "\n" + text + "\n";
    }
    out += "\nCarry on from here: check the result against what the user asked, finish whatever is left, and tell the "
           "user "
           "what was done. Do not start the same work again.";
    return out;
}

// Called every frame while a run is on, from ai_drain_run. About every 5 s it samples the CPU use of the CLI agents'
// processes (what "Check activity" compares) and notices a process that is gone while its run is not over: a crashed
// CLI whose descendants keep the pipes open would otherwise leave the panel saying "running" for good.
void Editor::ai_watchdog_tick(AiRun& run) {
    if (!run.active()) return;
    const double now = now_seconds();
    if (now - run.sampledAt < 5) return;
    run.sampledAt = now;
    const std::vector<AiProc> procs = run.processes();
    const double idle = static_cast<double>(now_ms() - run.lastActivityMs.load()) / 1000.0;
    std::vector<ProcessEntry> all;
    const AiProc* dead = nullptr;
    for (const AiProc& p : procs) {
        std::vector<ProcessEntry> tree = process_tree(p.pid);
        // The process list can miss a process that lives, and a run that still reports is not dead: only the OS's own answer
        // (process_alive) together with silence for the grace period counts as gone.
        if (agent_process_gone(p.pid, tree.empty(), idle, &process_alive)) {
            double& since = run.deadSince[p.pid];
            if (since == 0)
                since = now;
            else if (now - since >= 10 && !dead)
                dead = &p;  // gone for two samples, and its run is still going
        } else if (tree.empty()) {
            run.deadSince.erase(p.pid);  // alive or still reporting, just not in the list this time
        } else {
            run.deadSince.erase(p.pid);
            all.insert(all.end(), tree.begin(), tree.end());
        }
    }
    run.lastTree = all;
    run.cpu.add(now, all);
    if (dead && !run.cancel.load()) {
        if (AiChat* chat = chat_.find(run.chatId)) {
            ChatItem it;
            it.kind = ChatItem::Kind::Error;
            it.text = "The " + dead->label + " agent's process (pid " + std::to_string(dead->pid) +
                      ") is gone (the OS reports no such process) but its run did not end: stopping the run. The agent "
                      "probably crashed or was closed.";
            chat->items.push_back(std::move(it));
            chat->scrollDown = true;
        }
        run.request_cancel("watchdog_process_gone");
    }
}

// The "Check activity" button of the stuck warning: looks at the agents' processes, the tool in flight, the project's
// files and the last event, says in the chat whether the agent is working, and snoozes the warning for another period.
void Editor::ai_check_activity(AiRun& run) {
    AiChat* chat = chat_.find(run.chatId);
    if (!chat) return;
    const long long nowM = now_ms();
    std::vector<AiProc> procs;
    std::string lastEvent;
    AiTool tool;
    bool hasTool = false;
    int stuckAfter = 180;
    {
        std::lock_guard<std::mutex> lock(run.mu);
        procs = run.procs;
        lastEvent = run.activity;
        if (!run.tools.empty()) {
            tool = run.tools.back();  // the newest call: the innermost one (a worker's under the orchestrator's ai_run)
            hasTool = true;
        }
    }
    {
        int configured = run.stuckAfterSeconds.load();
        if (configured < 0) {  // the project's limit (its settings file may change it), else ai.json's
            configured = 180;
            if (!ai_with_project_config([&](const ai::AiConfig& cfg) { configured = cfg.limits.stuckAfterSeconds; })) {
                std::lock_guard<std::mutex> lock(aiMu_);
                configured = aiConfig_.limits.stuckAfterSeconds;
            }
        }
        if (configured > 0) stuckAfter = configured;
    }
    ai::ActivityInput in;
    in.runSeconds = static_cast<double>(nowM - run.startMs.load()) / 1000.0;
    in.idleSeconds = static_cast<double>(nowM - run.lastActivityMs.load()) / 1000.0;
    in.lastEvent = lastEvent;
    if (hasTool) {
        in.tool = tool.text.empty() ? tool.name : tool.text;
        in.toolSeconds = static_cast<double>(nowM - tool.startMs) / 1000.0;
    }
    in.trackedProcess = !procs.empty();
    for (const AiProc& p : procs) {
        std::vector<ProcessEntry> tree = process_tree(p.pid);
        if (tree.empty()) {
            if (agent_process_gone(p.pid, true, in.idleSeconds, &process_alive)) continue;
            ProcessEntry self;  // the list missed it, but it lives (or the run still reports): count it, CPU unknown
            self.pid = p.pid;
            self.name = p.label;
            tree.push_back(self);
        }
        ++in.roots;
        in.processes.insert(in.processes.end(), tree.begin(), tree.end());
    }
    run.cpu.add(now_seconds(), in.processes);
    in.cpuPercent = run.cpu.percent();
    in.cpuWindowSeconds = run.cpu.span();
    in.changesWithinSeconds = 120;
    in.changes = ai::recent_file_changes(projectDir_, in.changesWithinSeconds);
    const ai::ActivityVerdict v = ai::judge_activity(in);
    ChatItem it;
    it.kind = v.stuck ? ChatItem::Kind::Error : ChatItem::Kind::Info;
    it.text = "Activity check: " + v.summary;
    for (const std::string& d : v.details) it.text += "\n  " + d;
    chat->items.push_back(std::move(it));
    chat->scrollDown = true;
    run.snoozeUntil = now_seconds() + stuckAfter;  // asked once: quiet until another period of silence has passed
    if (v.processGone && !run.cancel.load()) {
        ChatItem stop;
        stop.kind = ChatItem::Kind::Info;
        stop.text = "stopping the run";
        chat->items.push_back(std::move(stop));
        run.request_cancel("activity_check_process_gone");
    }
}

void Editor::ai_drain_events() {
    std::vector<std::string> ids;
    for (const auto& r : aiRuns_) ids.push_back(r->chatId);
    for (const std::string& id : ids)
        if (AiRun* r = ai_run_of(id)) ai_drain_run(*r);  // (a run that ends is erased: look it up each time)
    ai_flush_conflicts();  // what commands run since the last frame changed in two chats at once
}

void Editor::ai_drain_run(AiRun& run) {
    AiRun::Drained d = run.drain();
    std::vector<ai::AgentEvent>& events = d.events;
    std::optional<ai::SessionResult>& result = d.result;
    const bool detached = d.detached, orphansDone = d.orphansDone;
    if (!events.empty() || result || run.running.load() || detached) ai_watchdog_tick(run);
    if (events.empty() && !result && !(detached && orphansDone)) return;
    AiChat
        orphan;  // the run's chat is gone (the project changed under it): its text is dropped, the plan limits are kept
    AiChat* found = chat_.find(run.chatId);
    AiChat& c = found ? *found : orphan;
    std::vector<ChatItem>& items = c.items;
    using T = ai::AgentEvent::Type;
    auto note = [&](ChatItem::Kind kind, const std::string& text, int depth) {
        ChatItem it;
        it.kind = kind;
        it.text = text;
        it.depth = depth;
        items.push_back(std::move(it));
    };
    for (const auto& ev : events) {
        c.scrollDown = true;
        switch (ev.type) {
            case T::SessionStart:
                note(ChatItem::Kind::Info, "session started (" + std::string(ai::role_display_name(ev.role)) + ")",
                     ev.depth);
                break;
            case T::TextDelta:
                if (items.empty() || items.back().kind != ChatItem::Kind::Assistant || items.back().depth != ev.depth) {
                    ChatItem it;
                    it.kind = ChatItem::Kind::Assistant;
                    it.depth = ev.depth;
                    it.role = ev.role;
                    items.push_back(std::move(it));
                }
                items.back().text += ev.text;
                break;
            case T::ThinkingDelta:
                if (items.empty() || items.back().kind != ChatItem::Kind::Thinking) {
                    ChatItem it;
                    it.kind = ChatItem::Kind::Thinking;
                    it.depth = ev.depth;
                    items.push_back(std::move(it));
                }
                items.back().text += ev.text;
                break;
            case T::ToolStart: {
                ChatItem it;
                it.kind = ChatItem::Kind::Tool;
                it.tool = ev.toolName;
                it.input = ev.toolInput;
                it.depth = ev.depth;
                items.push_back(std::move(it));
                // A CLI agent's own file tools (Write, Edit) change files without going through the editor's commands.
                ai_note_files(run.chatId, tool_touched_files(ev.toolName, ev.toolInput, projectDir_));
                break;
            }
            case T::ToolEnd:
                for (auto it = items.rbegin(); it != items.rend(); ++it) {
                    if (it->kind == ChatItem::Kind::Tool && it->tool == ev.toolName && !it->done) {
                        it->result = ev.toolResult;
                        it->isError = ev.isError;
                        it->done = true;
                        break;
                    }
                }
                break;
            case T::Usage:
                c.run.update(ev.runId, ev.usage, ev.costUsd);  // this agent's totals; the others' stay
                // Context and plan windows describe the chat's own provider; a delegated worker's (depth > 0) are not these.
                if (ev.depth == 0) {
                    if (ev.contextTokens) c.contextTokens = ev.contextTokens;
                    if (ev.contextWindow) c.contextWindow = ev.contextWindow;
                    if (ev.contextSplit.known()) c.contextSplit = ev.contextSplit;
                    if (!ev.limits.empty() && !run.provider.empty()) {
                        ProviderLimits& pl = aiLimits_[run.provider];
                        ai::merge_limit_windows(pl.windows, ev.limits);
                        pl.updated = now_epoch();
                    }
                }
                break;
            case T::Info: note(ChatItem::Kind::Info, ev.text, ev.depth); break;
            case T::Error:
                note(ChatItem::Kind::Error, ev.text, ev.depth);
                // A run that ends in an error still spent what it spent (the parser's own errors carry no usage).
                if (ev.usage.total() > 0 || ev.costUsd > 0) c.run.update(ev.runId, ev.usage, ev.costUsd);
                break;
            case T::Done: c.run.update(ev.runId, ev.usage, ev.costUsd); break;
        }
    }
    if (result) {
        ChatItem it;
        if (!result->ok) {
            it.kind = ChatItem::Kind::Error;
            it.text = (result->error.empty() ? "run ended: " + result->stopReason : result->error) +
                      (result->hint.empty() ? "" : "\nHint: " + result->hint);
        } else if (detached) {
            it.kind = ChatItem::Kind::Info;
            it.text = "The orchestrator's turn ended while its worker is still running. When the worker finishes, its "
                      "report goes "
                      "back to the orchestrator and the work continues (Stop ends both).";
        } else {
            it.kind = ChatItem::Kind::Info;
            it.text = "done (" + result->stopReason + ", " + std::to_string(result->turns) + " turn(s))";
        }
        items.push_back(std::move(it));
        // The orchestrator's final totals replace its live ones and join the chat's; the workers' (whose usage the
        // orchestrator's result does not hold) join too, unless one still runs: that one settles when it ends.
        c.run.settle_orchestrator(result->usage, result->costUsd, c.usage, c.costUsd, !detached);
        if (!result->conversation.empty())
            c.conversation = result->conversation;  // a failed first run keeps the old one
        c.updated = now_epoch();
        c.scrollDown = true;
        if (detached) {
            run.detachedOk = result->ok && !run.cancel.load();
            for (ChatItem& t : items) {  // the orchestrator's ai_run call will never return
                if (t.kind == ChatItem::Kind::Tool && !t.done && t.depth == 0) {
                    t.done = true;
                    t.isError = true;
                    t.result = "no result: the orchestrator's turn ended while the worker still ran";
                }
            }
        } else {
            ai_end_run(run, found);
            return;
        }
    }
    if (detached && orphansDone) {
        // Every worker that outlived the orchestrator's turn is done. Its report is in the chat; the orchestrator, whose
        // session never saw it, is continued with it (the same Claude Code session) unless Stop was pressed.
        std::vector<std::pair<ai::AiRunInfo, std::string>> reports;
        for (const AiDelegate& dg : d.finished) {
            ChatItem head;
            head.kind = dg.ok ? ChatItem::Kind::Info : ChatItem::Kind::Error;
            head.depth = 1;
            const std::string who = ai::role_display_name(dg.info.role);
            head.text = dg.ok ? who + " agent finished" : who + " agent failed: " + dg.error;
            items.push_back(std::move(head));
            std::string streamed;  // the report is usually the worker's last streamed text: do not print it twice
            for (std::size_t k = items.size() > 40 ? items.size() - 40 : 0; k < items.size(); ++k)
                if (items[k].kind == ChatItem::Kind::Assistant && items[k].depth == 1) streamed += items[k].text;
            const bool shown = streamed.find(dg.report) != std::string::npos;
            if (dg.ok && !dg.report.empty() && !shown) {
                ChatItem rep;
                rep.kind = ChatItem::Kind::Assistant;
                rep.depth = 1;
                rep.role = dg.info.role;
                rep.text = dg.report;
                items.push_back(std::move(rep));
            }
            reports.emplace_back(dg.info, dg.ok ? dg.report : "The worker failed: " + dg.error);
        }
        c.scrollDown = true;
        c.run.settle_all(c.usage, c.costUsd);  // what the orphaned workers spent after the orchestrator's turn
        const bool cont = found && run.detachedOk && !run.cancel.load() && engine_ && play_ == PlayState::Edit;
        run.clear_live();
        if (cont) {
            ChatItem continueItem;
            continueItem.kind = ChatItem::Kind::Info;
            continueItem.text = "continuing the orchestrator with the worker's report";
            items.push_back(std::move(continueItem));
            run.detachedOk = false;
            ai_launch(run, continuation_prompt(reports), {});  // `running` is true before the flag below drops
            run.detached = false;
            c.updated = now_epoch();
        } else {
            if (run.cancel.load()) {
                ChatItem stoppedItem;
                stoppedItem.kind = ChatItem::Kind::Info;
                stoppedItem.text = "stopped";
                items.push_back(std::move(stoppedItem));
            }
            ai_end_run(run, found);
        }
    }
}

// What the Play button says while the assistant works: the chats it works in.
std::string Editor::ai_editing_note() {
    std::vector<std::string> names;
    for (const auto& r : aiRuns_) {
        if (!r->active()) continue;
        const AiChat* c = chat_.find(r->chatId);
        names.push_back("\"" + (!c || c->title.empty() ? std::string("New chat") : short_line(c->title, 30)) + "\"");
    }
    std::string who;
    for (std::size_t i = 0; i < names.size(); ++i)
        who += (i == 0 ? "" : i + 1 == names.size() ? " and " : ", ") + names[i];
    return "The assistant is changing the scene" + (who.empty() ? std::string() : " (chat " + who + ")") +
           ": wait for it to finish (or press Stop in the AI panel).";
}

// ---------------------------------------------------------------------------------------------------------------------

// The Roles tab of the AI settings window: the provider, model and effort of the seven roles. Save writes them into
// ai.json (only its "roles"; everything else in the file stays) and reloads it, so the next message uses them. The edits
// start from the loaded roles whenever aiRolesOpen_ is set (the window opening, "Roles..." in the AI menu, Save, Revert).
void Editor::draw_ai_roles_tab(const ai::AiConfig& cfg, const std::vector<ai::ProviderStatus>& status) {
    if (aiRolesOpen_) {
        std::set<std::string> stillTyping;
        std::map<std::string, ai::RoleConfig> restarted;
        if (aiRolesKeepEdits_ &&
            aiRolesBase_) {  // the files changed under the window: the rows the person changed stay as typed
            restarted = ai_roles_keep_edits(aiRolesEdit_, *aiRolesBase_, cfg);
            for (const std::string& name : aiRolesTyping_) {
                const auto was = aiRolesEdit_.find(name);
                if (was != aiRolesEdit_.end() && !ai_same_role(was->second, aiRolesBase_->role(name)))
                    stillTyping.insert(name);
            }
        } else {
            for (const char* name : kRoleNames) restarted[name] = cfg.role(name);
        }
        aiRolesEdit_ = std::move(restarted);
        aiRolesTyping_ = std::move(stillTyping);
        aiRolesBase_ = cfg;
        aiRolesKeepEdits_ = false;
        aiRolesOpen_ = false;
    }
    // With a project open the roles are the project's (cfg is its resolved config): each row says where its value comes from and Save
    // writes the project's file. `res` is a copy: Reset and Save re-resolve while the rows are drawn.
    const bool projectMode = ai_project_open();
    std::optional<ai::ResolvedAiConfig> res;
    if (projectMode) {
        if (const AiProjectUi& proj = ai_project_refresh(); proj.have) res = proj.resolved;
    }
    const bool locked = projectMode && ai_project_locked();
    const int columns = res ? 7 : 6;
    ImGui::BeginChild("##rolesbody", ImVec2(0, 0), ImGuiChildFlags_None, ImGuiWindowFlags_HorizontalScrollbar);
    ImGui::TextUnformatted(kRolesBlurb);
    ImGui::Spacing();
    std::map<std::string, ProviderModels> models;  // a copy: the detection thread replaces them
    {
        std::lock_guard<std::mutex> lock(aiMu_);
        models = aiModels_;
    }
    for (int group = 0; group < ai::kRoleGroupCount; ++group) {
        ImGui::SeparatorText(ai::role_group_title(group));
        if (ImGui::BeginTable(("##roles" + std::to_string(group)).c_str(), columns, ImGuiTableFlags_SizingFixedFit)) {
            // Fixed widths so the three tables line up like one (narrower with the "From" column, so it fits the window).
            ImGui::TableSetupColumn("Enabled", ImGuiTableColumnFlags_WidthFixed, res ? 56.0f : 64.0f);
            ImGui::TableSetupColumn("Role", ImGuiTableColumnFlags_WidthFixed, res ? 84.0f : 96.0f);
            ImGui::TableSetupColumn("Provider", ImGuiTableColumnFlags_WidthFixed, res ? 150.0f : 180.0f);
            ImGui::TableSetupColumn("Model", ImGuiTableColumnFlags_WidthFixed, res ? 176.0f : 270.0f);
            ImGui::TableSetupColumn("Effort", ImGuiTableColumnFlags_WidthFixed, res ? 96.0f : 90.0f);
            ImGui::TableSetupColumn("Context", ImGuiTableColumnFlags_WidthFixed, res ? 76.0f : 90.0f);
            if (res) ImGui::TableSetupColumn("From", ImGuiTableColumnFlags_WidthFixed, 150);
            ImGui::TableHeadersRow();
            for (const char* name : kRoleNames) {
                if (ai::role_group(name) != group) continue;
                ai::RoleConfig& r = aiRolesEdit_[name];
                ImGui::PushID(name);
                ImGui::TableNextRow();
                ImGui::TableNextColumn();
                const bool orchestrator = std::string_view(name) == ai::kRoleOrchestrator;
                {
                    bool on = orchestrator || r.enabled;
                    ImGui::BeginDisabled(orchestrator);  // the orchestrator is always there
                    if (ImGui::Checkbox("##enabled", &on) && !orchestrator) r.enabled = on;
                    at_track(std::string("ai:roles:enabled:") + name, !orchestrator);
                    ImGui::EndDisabled();
                    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled | ImGuiHoveredFlags_ForTooltip)) {
                        if (orchestrator)
                            ImGui::SetTooltip("The Orchestrator is always on: it talks to you and does the work "
                                              "of\nevery role that is turned off.");
                        else if (ai::is_review_role(name))
                            ImGui::SetTooltip("Off: the %s button still works, but the review runs on "
                                              "the\nOrchestrator's provider, model and effort (still read-only).",
                                              ai::role_display_name(name));
                        else
                            ImGui::SetTooltip("Off: the Orchestrator does the work of the %s role itself\nand nothing "
                                              "is delegated to it.",
                                              ai::role_display_name(name));
                    }
                }
                ImGui::TableNextColumn();
                ImGui::AlignTextToFramePadding();
                ImGui::TextUnformatted(ai::role_display_name(name));
                if (ImGui::IsItemHovered(ImGuiHoveredFlags_ForTooltip)) ImGui::SetTooltip("%s", ai::role_summary(name));
                ImGui::BeginDisabled(!orchestrator &&
                                     !r.enabled);  // an off role keeps its settings but they are not used
                ImGui::TableNextColumn();
                ImGui::SetNextItemWidth(res ? 140.0f : 170.0f);
                if (ImGui::BeginCombo("##provider", r.provider.c_str())) {
                    for (const auto& [pname, pc] : cfg.providers) {
                        if (ai::is_asset_only_kind(pc.kind)) continue;  // they generate assets, they cannot play a role
                        const auto found = std::ranges::find(status, pname, &ai::ProviderStatus::name);
                        const ai::ProviderStatus* st = found == status.end() ? nullptr : &*found;
                        const std::string label = pname + (st && !st->available ? "  (not available)" : "");
                        if (ImGui::Selectable(label.c_str(), r.provider == pname) && r.provider != pname) {
                            r = {pname,    "", "", r.maxTokens, r.maxContextTokens,
                                 r.enabled};  // another provider: its default model and effort
                            aiRolesTyping_.erase(name);
                        }
                        if (st && ImGui::IsItemHovered())
                            ImGui::SetTooltip("%s\n%s", st->detail.c_str(), st->available ? "" : st->hint.c_str());
                    }
                    ImGui::EndCombo();
                }
                ImGui::TableNextColumn();
                ImGui::SetNextItemWidth(res ? 166.0f : 260.0f);
                const auto rstatus = std::ranges::find(status, r.provider, &ai::ProviderStatus::name);
                const auto listed = models.find(r.provider);
                const bool listOk = listed != models.end() && listed->second.error.empty();
                // A provider that could not list its models (Claude Code not installed or not logged in yet) still offers
                // the ones it always accepts, so picking it never leaves a bare text box.
                const auto pcfg = cfg.providers.find(r.provider);
                const std::vector<ai::ModelInfo> fallback = listOk || pcfg == cfg.providers.end()
                                                                ? std::vector<ai::ModelInfo>{}
                                                                : ai::fallback_models(pcfg->second.kind);
                const std::string listError = listed != models.end() ? listed->second.error : std::string();
                if (rstatus != status.end() && !rstatus->available) {
                    // Nothing to pick from: say why instead of a model box (the role keeps its model for when it is set up).
                    ImGui::BeginDisabled();
                    if (ImGui::BeginCombo("##model", "Provider not available")) ImGui::EndCombo();
                    ImGui::EndDisabled();
                    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled)) {
                        ImGui::SetTooltip("%s\n%s", rstatus->detail.c_str(), rstatus->hint.c_str());
                    }
                } else if ((listOk || !fallback.empty()) && !aiRolesTyping_.contains(name)) {
                    // The models the provider offers; "Other..." types one that is not in the list.
                    const std::vector<ai::ModelInfo>& list = listOk ? listed->second.models : fallback;
                    const auto current = std::ranges::find(list, r.model, &ai::ModelInfo::id);
                    const std::string preview = r.model.empty()         ? "default"
                                                : current != list.end() ? model_label(*current)
                                                                        : r.model;
                    if (ImGui::BeginCombo("##model", preview.c_str())) {
                        const auto def =
                            std::ranges::find(list, "default", &ai::ModelInfo::id);  // Claude Code lists its default
                        if (ImGui::Selectable("default", r.model.empty())) r.model.clear();
                        if (ImGui::IsItemHovered()) {
                            ImGui::SetTooltip("The default of the role (Anthropic API) or of the CLI itself.%s%s",
                                              def == list.end() ? "" : "\n",
                                              def == list.end() ? "" : model_tip(*def).c_str());
                        }
                        for (const ai::ModelInfo& m : list) {
                            if (m.id == "default") continue;  // the item above is the same choice
                            if (ImGui::Selectable(model_label(m).c_str(), r.model == m.id)) r.model = m.id;
                            if (ImGui::IsItemHovered() && !model_tip(m).empty())
                                ImGui::SetTooltip("%s", model_tip(m).c_str());
                        }
                        if (ImGui::Selectable("Other...")) aiRolesTyping_.insert(name);
                        ImGui::SetItemTooltip("Type a model name that is not in the list.");
                        ImGui::EndCombo();
                    }
                    if (!listOk) {
                        ImGui::SetItemTooltip(
                            "Its models could not be listed, so these are the aliases it always accepts.\n%s",
                            listError.empty() ? "Still asking it (Refresh models)." : listError.c_str());
                    }
                } else {
                    ImGui::InputTextWithHint("##model", "default", &r.model);
                    // Typed text that is empty or in the list sends the role back to the list.
                    const std::vector<ai::ModelInfo>& back = listOk ? listed->second.models : fallback;
                    if (ImGui::IsItemDeactivated() && (listOk || !fallback.empty()) &&
                        (r.model.empty() || std::ranges::find(back, r.model, &ai::ModelInfo::id) != back.end())) {
                        aiRolesTyping_.erase(name);
                    }
                    ImGui::SetItemTooltip(
                        "Model name for this provider, e.g. opus / sonnet / haiku (Claude Code), claude-sonnet-5-5\n"
                        "(Anthropic API). Empty = the default: Anthropic's for the role, or the CLI's own.%s%s",
                        listed != models.end() && !listed->second.error.empty() ? "\nIts models could not be listed: "
                                                                                : "",
                        listed != models.end() ? listed->second.error.c_str() : "");
                }
                ImGui::TableNextColumn();
                ImGui::SetNextItemWidth(res ? 88.0f : 90.0f);
                if (ImGui::BeginCombo("##effort", r.effort.empty() ? "default" : r.effort.c_str())) {
                    for (const char* e : kEfforts) {
                        if (ImGui::Selectable(*e ? e : "default", r.effort == e)) r.effort = e;
                    }
                    ImGui::EndCombo();
                }
                ImGui::SetItemTooltip("How hard the model thinks (API providers). CLI agents use their own setting.");
                ImGui::TableNextColumn();
                ImGui::SetNextItemWidth(res ? 68.0f : 80.0f);
                const auto context_label = [](u64 n) { return n == 0 ? std::string("full") : format_tokens(n); };
                if (ImGui::BeginCombo("##context", context_label(r.maxContextTokens).c_str())) {
                    for (const u64 n : kContextLimits) {
                        if (ImGui::Selectable(context_label(n).c_str(), r.maxContextTokens == n))
                            r.maxContextTokens = n;
                    }
                    ImGui::EndCombo();
                }
                ImGui::SetItemTooltip(
                    "Most context a session of this role keeps. When it gets there, the earlier part of the\n"
                    "conversation is replaced by a summary, so each message reads (and costs) less.\n"
                    "full = the model's whole window. Claude Code and the Anthropic API; other providers ignore it.");
                ImGui::EndDisabled();
                if (res) {
                    ImGui::TableNextColumn();
                    const ai::SettingSource source = ai_group_source(*res, std::string("/roles/") + name);
                    ImGui::AlignTextToFramePadding();
                    // A role the file does not name but that follows one it does (the artist and the audio role follow the worker): its value is
                    // the project's, and the way back is to reset the role it follows.
                    const bool named = res->overrides.is_object() && res->overrides.contains("roles") &&
                                       res->overrides["roles"].is_object() && res->overrides["roles"].contains(name);
                    if (source == ai::SettingSource::Project && !named) {
                        ImGui::TextColored(kProjectBlue, "%s", ai_source_label(source));
                        ImGui::SetItemTooltip(
                            "This role is not in the project's file: it follows another role that this project sets "
                            "(the Worker or the\n"
                            "Orchestrator). Reset that role to bring this one back to your defaults.");
                    } else if (source == ai::SettingSource::Project) {
                        ImGui::TextColored(kProjectBlue, "%s", ai_source_label(source));
                        ImGui::SetItemTooltip(
                            "This project's file sets this role. Reset to my defaults goes back to: %s%s.",
                            res->inherited.role_enabled(name) ? "" : "off, ",
                            (res->inherited.role(name).provider + " / " +
                             (res->inherited.role(name).model.empty() ? "default" : res->inherited.role(name).model))
                                .c_str());
                        ImGui::SameLine();
                        ImGui::BeginDisabled(locked);
                        if (ImGui::SmallButton("Reset")) {
                            if (auto done = ai_project_reset(std::string("/roles/") + name); !done) {
                                notify(done.error().to_string(), 2);
                            } else {
                                aiRolesEdit_[name] = ai_window_config().role(
                                    name);  // this row only: the other rows keep their unsaved edits
                                aiRolesTyping_.erase(name);
                            }
                        }
                        at_track(std::string("ai:roles:reset:") + name, !locked);
                        ImGui::SetItemTooltip(
                            "Reset to my defaults: this role goes back to what your ai.json gives it.");
                        ImGui::EndDisabled();
                    } else {
                        ImGui::TextDisabled("%s", ai_source_label(source));
                        ImGui::SetItemTooltip("%s",
                                              source == ai::SettingSource::You
                                                  ? "From your ai.json: every project that does not change it uses it."
                                                  : "The engine's own value (your ai.json does not set it).");
                    }
                }
                ImGui::PopID();
            }
            ImGui::EndTable();
        }
    }
    const std::string userSource = ai_user_config().sourcePath;
    const std::string path = userSource.empty() ? ai::default_config_path() : userSource;
    if (projectMode) {
        ImGui::PushStyleColor(ImGuiCol_Text, ImGui::GetStyleColorVec4(ImGuiCol_TextDisabled));
        ImGui::TextWrapped("Saved in %s, this project's own file (not part of the game). Only what differs from your "
                           "defaults is written.",
                           ai_project_settings_path().c_str());
        ImGui::PopStyleColor();
    } else {
        ImGui::TextDisabled("Saved in %s", path.c_str());
    }
    fit_same_line("Refresh models");
    const bool checking = aiDetecting_.load();
    ImGui::BeginDisabled(checking);
    if (ImGui::SmallButton("Refresh models")) ai_refresh_providers();
    ImGui::EndDisabled();
    if (ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled)) {
        ImGui::SetTooltip("Ask each provider again which models it offers (newly released ones show up here)");
    }
    if (checking) {
        ImGui::SameLine();
        ImGui::TextDisabled("Checking models...");
    }
    ImGui::BeginDisabled(locked);
    const bool saveRetried =
        projectMode && ai_project_save_retry("roles");  // the user confirmed replacing the ignored file
    if (ImGui::Button("Save") || saveRetried) {
        if (projectMode && !ai_project_replace_allowed("roles")) {
            // the confirmation popup was requested; Replace presses this Save again
        } else if (projectMode) {
            // The project's file keeps only what differs from your defaults; a role you did not touch is not pinned.
            auto overrides = ai_project_overrides_for(*res, &aiRolesEdit_, nullptr, nullptr);
            if (!overrides) {
                notify(overrides.error().to_string(), 2);
            } else if (auto saved = ai_project_save(*overrides); !saved) {
                notify(saved.error().to_string(), 2);
            } else {
                notify("AI roles saved for this project. The next message uses them.");
                aiRolesOpen_ = true;  // the edits restart from the resolved config
            }
        } else {
            // A role the user did not change is not written: artist, audio, artCritic and reviewer follow the orchestrator's and
            // the worker's provider until they are set here (docs/AI_PROVIDERS.md), and writing them would pin today's values.
            const std::map<std::string, ai::RoleConfig> toSave = ai_roles_for_defaults(cfg, aiRolesEdit_);
            if (auto saved = ai::save_roles(toSave, path); !saved) {
                notify(saved.error().to_string(), 2);
            } else {
                auto loaded =
                    ai::load_config(path);  // the file now says what the roles are, with the defaults filled in
                {
                    std::lock_guard<std::mutex> lock(aiMu_);
                    if (loaded) aiConfig_ = std::move(*loaded);
                    aiConfigError_ = loaded ? std::string() : loaded.error().to_string();
                }
                ai_project_invalidate();
                notify("AI roles saved. The next message uses them.");
                aiRolesOpen_ = true;  // the edits restart from the file
            }
        }
    }
    at_track("ai:roles:save", !locked);
    ImGui::SetItemTooltip("%s", projectMode ? "Save these roles for this project only. The next message uses them."
                                            : "Save these roles in your ai.json. The next message uses them.");
    ImGui::EndDisabled();
    if (locked && ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled)) {
        ImGui::SetTooltip("Accept or ignore the project's settings file at the top of this window first.");
    }
    fit_same_line("Revert");
    if (ImGui::Button("Revert")) aiRolesOpen_ = true;
    at_track("ai:roles:revert");
    ImGui::SetItemTooltip("Throw away the changes made here since the last Save.");
    if (projectMode) {
        fit_same_line("Reset tab to my defaults");
        ImGui::BeginDisabled(locked || !res || ai_group_source(*res, "/roles") != ai::SettingSource::Project);
        if (ImGui::Button("Reset tab to my defaults")) {
            if (auto done = ai_project_reset("/roles"); !done) {
                notify(done.error().to_string(), 2);
            } else {
                aiRolesOpen_ = true;
                notify("The roles of this project are back to your defaults.");
            }
        }
        at_track("ai:roles:reset-tab",
                 !(locked || !res || ai_group_source(*res, "/roles") != ai::SettingSource::Project));
        ImGui::SetItemTooltip("Remove every role override of this project: all seven roles use your ai.json again (the "
                              "limits and assets stay as they are).");
        ImGui::EndDisabled();
        fit_same_line("Save as my defaults");
        if (ImGui::Button("Save as my defaults")) {
            const ai::AiConfig wanted = ai_apply_edits(res ? res->config : cfg, &aiRolesEdit_, nullptr, nullptr);
            const std::map<std::string, ai::RoleConfig> toSave =
                ai_roles_for_defaults(res ? res->inherited : cfg, aiRolesEdit_);
            if (auto saved = ai::save_roles(toSave, path); !saved) {
                notify(saved.error().to_string(), 2);
            } else if (auto loaded = ai_user_config_reload(); !loaded) {
                notify("Saved, but ai.json no longer loads: " + loaded.error().to_string(), 2);
            } else {
                if (auto kept = ai_project_after_defaults(wanted); !kept) {
                    notify("Your defaults were saved in " + path +
                               ", but this project's AI settings file was not updated: " + kept.error().to_string(),
                           2);
                } else {
                    notify("These roles are now your defaults: new projects start from them.");
                }
                aiRolesOpen_ = true;
            }
        }
        at_track("ai:roles:save-defaults");
        ImGui::SetItemTooltip("Write every role you see here, the ones this project sets and the ones that come from "
                              "your defaults, into your\n"
                              "ai.json (%s), so every project that does not change them, and every new project, starts "
                              "from them. This project\n"
                              "keeps only what still differs. Artist, Audio, Art critic and Reviewer are not written "
                              "while they still follow\n"
                              "the Orchestrator and the Worker.",
                              path.c_str());
    }
    ImGui::EndChild();
}

// The current roles, one per line: the tooltip of Roles... in the AI menu.
std::string Editor::ai_roles_summary() {
    ai::AiConfig cfg;
    if (auto resolved = ai_project_config()) {  // the open project's roles
        cfg = std::move(*resolved);
    } else {
        std::lock_guard<std::mutex> lock(aiMu_);
        cfg = aiConfig_;
    }
    std::string roles;
    for (const char* name : kRoleNames) {
        const ai::RoleConfig rc = cfg.role(name);
        roles += "\n" + std::string(ai::role_display_name(name)) + ": ";
        if (!rc.enabled) {
            roles += std::string("off (") +
                     (ai::is_review_role(name) ? "uses the Orchestrator's model" : "the Orchestrator does it") + ")";
            continue;
        }
        roles += rc.provider + (rc.model.empty() ? "" : " / " + rc.model) +
                 (rc.maxContextTokens ? " (" + format_tokens(rc.maxContextTokens) + ")" : "");
    }
    return roles;
}

// ---------------------------------------------------------------------------------------------------------------------

// ---- paid asset calls that wait for the user's yes (ai_asset_approval.h) ----------------------------------------------------------

// The room of the strip: the title and up to three rows of buttons always fit (the buttons are drawn before the text, and the text
// scrolls in a child of its own), so a narrow panel or a long prompt never hides Approve / Cancel. More than one card scrolls.
float Editor::ai_asset_cards_height(const AiChat& chat, float availableY) {
    if (!aiApprovals_.waiting_for(chat.id)) return 0;
    const float pad = ImGui::GetStyle().WindowPadding.y * 2;
    const float needed =
        ImGui::GetTextLineHeightWithSpacing() * 2 + ImGui::GetFrameHeightWithSpacing() * 3 + pad;  // title, buttons
    const float want = needed + ImGui::GetTextLineHeightWithSpacing() * 5;                         // and the text
    return std::min(want, std::max(needed, availableY * 0.6f));
}

void Editor::ai_asset_notify_other_chats() {
    const std::string front = chat_.current().id;
    const std::vector<AssetCard> cards = aiApprovals_.cards();
    // Forget the cards that are gone (answered, or their run or chat ended): the set never outgrows the cards waiting now.
    for (auto it = aiCardNotified_.begin(); it != aiCardNotified_.end();) {
        const bool alive = std::any_of(cards.begin(), cards.end(), [&](const AssetCard& c) { return c.id == *it; });
        it = alive ? std::next(it) : aiCardNotified_.erase(it);
    }
    for (const AssetCard& card : cards) {
        if (card.chatId == front || !aiCardNotified_.insert(card.id).second) continue;
        const AiChat* c = chat_.find(card.chatId);
        notify("The assistant in chat \"" +
                   (c && !c->title.empty() ? short_line(c->title, 40) : std::string("New chat")) +
                   "\" asks your approval to spend money on assets. Open that tab to answer.",
               1);
    }
}

void Editor::draw_ai_asset_cards(AiChat& chat, float height) {
    ImGui::PushStyleColor(ImGuiCol_ChildBg, ImVec4(0.26f, 0.21f, 0.08f, 1));
    ImGui::BeginChild("##assetcards", ImVec2(0, height), ImGuiChildFlags_Borders);
    ImGui::PushTextWrapPos(0.0f);
    at_track("ai:approve");
    for (const AssetCard& card : aiApprovals_.cards()) {
        if (card.chatId != chat.id) continue;
        ImGui::PushID(static_cast<int>(card.id));
        const AssetCardText text = asset_card_text(card.plan);
        // The title has the two lines ai_asset_cards_height reserves: a long provider or model name scrolls in them instead of pushing
        // the buttons down (the child is a budget, not a clip of the text: the wheel reads the rest).
        ImGui::BeginChild("##cardtitle", ImVec2(0, ImGui::GetTextLineHeightWithSpacing() * 2), ImGuiChildFlags_None);
        ImGui::PushTextWrapPos(0.0f);
        ImGui::TextColored(ImVec4(1, 0.82f, 0.4f, 1), "%s", text.title.c_str());
        ImGui::PopTextWrapPos();
        ImGui::EndChild();
        // The buttons come first so that they are always on screen; they wrap onto the next line when the panel is narrow.
        std::optional<ai::AssetDecision> decision;
        const auto place = [&](const char* label, const char* track, const char* tip, ai::AssetDecision d, bool first) {
            const float w = ImGui::CalcTextSize(label).x + ImGui::GetStyle().FramePadding.x * 2;
            if (!first) {
                // beside the button before when there is room (the right edge of the card), else on the next line
                const float right = ImGui::GetCursorScreenPos().x + ImGui::GetContentRegionAvail().x;
                if (ImGui::GetItemRectMax().x + ImGui::GetStyle().ItemSpacing.x + w <= right) ImGui::SameLine();
            }
            if (ImGui::Button(label)) decision = d;
            at_track(track);
            ImGui::SetItemTooltip("%s", tip);
        };
        place("Approve", "ai:approve:yes", "Make it and pay for it: this one call.", ai::AssetDecision::Approve, true);
        place("Approve all for this run", "ai:approve:all",
              "Make this and every further paid call of this run without asking again.\nThe spending limits in AI "
              "Settings still hold.",
              ai::AssetDecision::ApproveAll, false);
        place("Cancel", "ai:approve:cancel",
              "Do not make it. The assistant is told you said no and continues without it.", ai::AssetDecision::Cancel,
              false);
        // What will be made: a scrolling child, so a long prompt in a narrow panel is read by scrolling, not by losing the buttons.
        ImGui::BeginChild("##cardtext", ImVec2(0, ImGui::GetTextLineHeightWithSpacing() * 4), ImGuiChildFlags_None);
        ImGui::PushTextWrapPos(0.0f);
        ImGui::TextUnformatted(text.what.c_str());
        ImGui::TextDisabled("Estimate: %s. Not an invoice.", text.estimate.c_str());
        if (!text.prompt.empty()) ImGui::TextDisabled("Prompt: %s", short_line(text.prompt, 300).c_str());
        ImGui::PopTextWrapPos();
        ImGui::EndChild();
        if (decision) {
            if (aiApprovals_.answer(card.id, *decision)) {
                ChatItem it;
                it.kind = ChatItem::Kind::Info;
                it.text = *decision == ai::AssetDecision::Cancel ? "You declined: " + text.what
                          : *decision == ai::AssetDecision::ApproveAll
                              ? "You approved (all paid asset calls of this run): " + text.what + ", " + text.estimate
                              : "You approved: " + text.what + ", " + text.estimate;
                chat.items.push_back(std::move(it));
                chat.scrollDown = true;
            }
        }
        ImGui::Separator();
        ImGui::PopID();
    }
    ImGui::PopTextWrapPos();
    ImGui::EndChild();
    ImGui::PopStyleColor();
}

void Editor::draw_ai_panel() {
    if (!begin_panel("ai", "AI Assistant")) {
        ImGui::End();
        return;
    }
    ai_sync_chats();
    std::vector<ai::ProviderStatus> status;
    ai::AiConfig cfg;
    std::string cfgErr;
    {
        std::lock_guard<std::mutex> lock(aiMu_);
        status = aiStatus_;
        cfg = aiConfig_;
        cfgErr = aiConfigError_;
    }
    if (!projectDir_.empty() && !cfg.providers.empty()) {  // the panel's roles and provider are the open project's
        if (auto resolved = ai_project_config()) cfg = std::move(*resolved);
    }
    const bool detected = aiDetected_.load();
    bool anyAvailable = false;
    // "Ready" = an API key or a CLI login was found; local-server presets (ollama...) are always listed
    // as available but are not verified, so they do not count as configured.
    for (auto& s : status) anyAvailable = anyAvailable || (s.available && (s.isCli || !s.keySource.empty()));
    bool anyListed = false;
    for (auto& s : status) anyListed = anyListed || s.available;

    // ---- Global, above the tabs: what is not about one chat. The provider problems, the reviews (they are run from here,
    // apart from the chat; a review opens a tab of its own) and the provider's plan windows.
    const std::string providerName = cfg.role(ai::kRoleOrchestrator).provider;
    bool providerIsCli = true;  // a CLI provider (a sign-in, not a key), or one not detected yet
    for (const auto& s : status) {
        if (s.name == providerName) providerIsCli = s.isCli;
    }
    if (!detected) {
        ImGui::TextDisabled(aiDetecting_.load() ? "Detecting providers..." : "Provider detection not started.");
    } else if (!anyAvailable) {
        ImGui::PushStyleColor(ImGuiCol_ChildBg, ImVec4(0.30f, 0.22f, 0.08f, 1));
        ImGui::BeginChild("##noprov", ImVec2(0, ImGui::GetTextLineHeightWithSpacing() * 6.6f), ImGuiChildFlags_Borders);
        ImGui::TextColored(ImVec4(1, 0.82f, 0.4f, 1), "No AI provider is configured.");
        ImGui::TextWrapped("Set an API key (ANTHROPIC_API_KEY, OPENAI_API_KEY...), or install the Claude Code / Codex "
                           "CLI and sign in.%s",
                           anyListed ? " Local servers (ollama, lmstudio) can be selected in AI > AI Settings > Roles."
                                     : "");
        if (ImGui::SmallButton("Open AI_PROVIDERS.md")) {
            auto d = read_doc("ai-providers");
            docsTitle_ = "AI_PROVIDERS.md";
            docsText_ = d ? *d : d.error().to_string();
            showDocs_ = true;
        }
        ImGui::SameLine();
        if (ImGui::SmallButton("Re-detect")) ai_refresh_providers();
        ImGui::EndChild();
        ImGui::PopStyleColor();
    }
    if (!cfgErr.empty()) ImGui::TextColored(ImVec4(1, 0.5f, 0.45f, 1), "Config: %s", cfgErr.c_str());

    const bool gameRuns = play_ != PlayState::Edit;  // the assistant edits in edit mode only (see ai_start)
    draw_ai_review_row(gameRuns);
    {
        const auto it = aiLimits_.find(providerName);
        draw_plan_windows(it == aiLimits_.end() ? nullptr : &it->second, providerName, providerIsCli);
    }
    ImGui::Spacing();

    // ---- Chat tabs: one conversation each, "+" starts another, History reopens an old one.
    {
        int closeIndex = -1, pickIndex = -1;
        bool addTab = false, showHistory = false;
        const bool forcing = aiTabForce_ > 0;
        if (ImGui::BeginTabBar("##aichats", ImGuiTabBarFlags_None)) {  // tabs shrink when they do not fit, then scroll
            for (int i = 0; i < static_cast<int>(chat_.tabs.size()); ++i) {
                const AiChat& t = chat_.tabs[static_cast<std::size_t>(i)];
                const bool isRun =
                    ai_chat_running(t.id);  // includes the wait for a worker that outlived the orchestrator's turn
                const bool asking = aiApprovals_.waiting_for(t.id);
                const std::string label = std::string(asking  ? "? "
                                                      : isRun ? "* "
                                                              : "") +
                                          (t.title.empty() ? "New chat" : t.title) + "###" + t.id;
                bool open = true;
                const ImGuiTabItemFlags flags =
                    (forcing && i == chat_.active) ? ImGuiTabItemFlags_SetSelected : ImGuiTabItemFlags_None;
                if (ImGui::BeginTabItem(label.c_str(), &open, flags)) {
                    // ImGui shows a tab selected by code one frame late: while forcing, the old tab still reports as visible.
                    if (!forcing && i != chat_.active) pickIndex = i;
                    ImGui::EndTabItem();
                }
                if (asking)
                    ImGui::SetItemTooltip(
                        "The assistant is waiting for your approval to spend money on assets: open the tab to answer");
                else if (isRun)
                    ImGui::SetItemTooltip("The assistant is working in this chat");
                if (!open) closeIndex = i;
            }
            addTab = ImGui::TabItemButton("+", ImGuiTabItemFlags_Trailing | ImGuiTabItemFlags_NoTooltip);
            ImGui::SetItemTooltip("Start a new chat in a new tab");
            showHistory = ImGui::TabItemButton("History", ImGuiTabItemFlags_Trailing | ImGuiTabItemFlags_NoTooltip);
            ImGui::SetItemTooltip("Earlier chats of this project: click one to reopen it");
            ImGui::EndTabBar();
        }
        if (forcing) --aiTabForce_;
        if (closeIndex >= 0) {
            if (ai_chat_busy(chat_.tabs[static_cast<std::size_t>(closeIndex)].id)) {
                notify("The assistant is still working in this chat. Press Stop first, then close it.", 1);
            } else {
                chat_.close(closeIndex);  // saves it first: it stays in History
                aiTabForce_ = 2;
            }
        } else if (addTab) {
            chat_.add(now_epoch());
            aiTabForce_ = 2;
        } else if (pickIndex >= 0) {
            chat_.select(pickIndex);
        }
        if (showHistory) aiHistoryOpen_ = true;
    }
    if (aiHistoryOpen_) {
        aiHistory_ = chat_.history();
        aiHistoryDelete_.clear();
        ImGui::OpenPopup("AI chat history");
        aiHistoryOpen_ = false;
    }
    ImGui::SetNextWindowSizeConstraints(ImVec2(0, 0), ImVec2(640, 380));
    if (ImGui::BeginPopup("AI chat history")) {
        std::string reopenId, eraseId;
        if (aiHistory_.empty()) ImGui::TextDisabled("No saved chats yet. A chat is saved after each answer.");
        // Three columns by hand (title, date, delete): the title column is as wide as the longest title.
        const auto title_of = [&](const ChatHistoryEntry& h) {
            return (h.title.empty() ? std::string("(untitled)") : h.title) +
                   (chat_.index_of(h.id) >= 0 ? "  (open)" : "");
        };
        float titleW = 0;
        for (const ChatHistoryEntry& h : aiHistory_)
            titleW = std::max(titleW, ImGui::CalcTextSize(title_of(h).c_str()).x);
        for (const ChatHistoryEntry& h : aiHistory_) {
            ImGui::PushID(h.id.c_str());
            const bool isRun = ai_chat_busy(h.id);
            if (ImGui::Selectable(title_of(h).c_str(), false, ImGuiSelectableFlags_None, ImVec2(titleW, 0)))
                reopenId = h.id;
            ImGui::SetItemTooltip("Open this chat in a tab; your next message continues it where it stopped");
            ImGui::SameLine();
            ImGui::TextDisabled("%s", format_date_time(h.updated).c_str());
            ImGui::SameLine();
            const bool confirm = aiHistoryDelete_ == h.id;
            ImGui::BeginDisabled(isRun);
            if (ImGui::SmallButton(confirm ? "Delete for good?" : "Delete")) {
                if (confirm)
                    eraseId = h.id;
                else
                    aiHistoryDelete_ = h.id;
            }
            ImGui::EndDisabled();
            ImGui::SetItemTooltip("%s", isRun ? "The assistant is working in this chat"
                                              : "Removes the saved chat. Click again to confirm.");
            ImGui::PopID();
        }
        if (!reopenId.empty()) {
            if (chat_.reopen(reopenId))
                aiTabForce_ = 2;
            else
                notify("Cannot open that chat: its file is missing or damaged.", 2);
            ImGui::CloseCurrentPopup();
        } else if (!eraseId.empty()) {
            chat_.erase(eraseId);
            aiHistory_ = chat_.history();
            aiHistoryDelete_.clear();
            aiTabForce_ = 2;
        }
        ImGui::EndPopup();
    }

    AiChat& chat = chat_.current();  // (no chat_ change below this line: the reference stays valid)
    AiRun* const run =
        ai_run_of(chat.id);  // this tab's run (nullptr = none); valid for the frame: nothing below ends a run
    const bool isRunTab = run && run->active();  // includes the wait for a worker that outlived the orchestrator's turn
    const int runsOn = ai_run_count();
    const int maxRuns = cfg.limits.maxConcurrentRuns;
    const bool atCap =
        !isRunTab && runsOn >= std::clamp(maxRuns, 1, ai::kMaxConcurrentRunsCap);  // every slot is taken by other chats

    ImGui::PushID(chat.id.c_str());  // every widget below belongs to the tab: its own scroll position and input text
    draw_usage_area(chat, providerIsCli);

    // Pending pictures take room from the transcript.
    const float thumbCell = std::max(kThumb, ImGui::CalcTextSize("Remove").x + ImGui::GetStyle().FramePadding.x * 2);
    float stripH = 0;
    if (!chat.pending.empty()) {
        const float sp = ImGui::GetStyle().ItemSpacing.x;
        const int perRow = std::max(1, static_cast<int>((ImGui::GetContentRegionAvail().x + sp) / (thumbCell + sp)));
        const int rows = (static_cast<int>(chat.pending.size()) + perRow - 1) / perRow;
        stripH = static_cast<float>(rows) * (kThumb + ImGui::GetTextLineHeight() + 2 * ImGui::GetStyle().ItemSpacing.y);
    }

    // Transcript.
    // The message box: 3 lines, or the height the user dragged it to with the grip above it (it grows upwards).
    const float defaultInputH = ImGui::GetTextLineHeight() * 3.4f + 8;
    const float maxInputH = std::max(defaultInputH, ImGui::GetContentRegionAvail().y * 0.7f);
    const float inputH =
        std::clamp(aiInputH_ > 0 ? aiInputH_ : defaultInputH, ImGui::GetTextLineHeight() * 1.4f + 8, maxInputH);
    constexpr float kGripH = 6.0f;
    const float noticeH = playNotice_.empty() ? 0.0f : ImGui::GetFrameHeightWithSpacing();
    // The run's status lines (below the transcript): the pulse, "worker still running", the stuck warning.
    const bool showDetached = isRunTab && run->detached.load();
    const int stuckSeconds =
        isRunTab && run->stuckAfterSeconds.load() >= 0 ? run->stuckAfterSeconds.load() : cfg.limits.stuckAfterSeconds;
    const float cardsH = ai_asset_cards_height(chat, ImGui::GetContentRegionAvail().y);
    // A run that waits for the user's yes is not stuck.
    const bool showStuck = isRunTab && stuckSeconds > 0 && cardsH == 0 &&
                           static_cast<double>(now_ms() - run->lastActivityMs.load()) / 1000.0 >= stuckSeconds &&
                           now_seconds() >= run->snoozeUntil;
    // The folders this run holds (limits.folderLocks), one line each with its Release button (the first kMaxLockLines).
    constexpr std::size_t kMaxLockLines = 4;
    const std::vector<std::string> heldFolders = isRunTab ? aiLocks_.held(chat.id) : std::vector<std::string>();
    const float lockLines =
        static_cast<float>(std::min(heldFolders.size(), kMaxLockLines) + (heldFolders.size() > kMaxLockLines ? 1 : 0));
    const float statusH = !isRunTab ? 0.0f
                                    : ImGui::GetFrameHeightWithSpacing() *
                                          (1.0f + (showDetached ? 2.0f : 0.0f) + (showStuck ? 2.0f : 0.0f) + lockLines);
    const float footer = stripH + noticeH + statusH + cardsH + kGripH + ImGui::GetStyle().ItemSpacing.y + inputH +
                         ImGui::GetFrameHeightWithSpacing() * 1.4f;  // the buttons row
    ImGui::BeginChild("##chat", ImVec2(0, -footer), ImGuiChildFlags_Borders);
    ImGui::PushTextWrapPos(0.0f);
    if (chat.items.empty()) {
#ifdef __APPLE__
        constexpr const char* kUndoKey = "Cmd+Z";
#else
        constexpr const char* kUndoKey = "Ctrl+Z";
#endif
        ImGui::TextDisabled(
            "Describe what you want built or changed. The assistant uses the same commands as the console (scene.*, "
            "fs.*, game.*...) and edits the open scene. Changes can be undone with %s.",
            kUndoKey);
        ImGui::TextDisabled("To show it a picture: drop image files on this window, press Ctrl+V with a picture "
                            "copied, or use Attach image.");
    }
    int idx = 0;
    for (ChatItem& c : chat.items) {
        ImGui::PushID(idx++);
        if (c.depth > 0) ImGui::Indent(12.0f * float(c.depth));
        switch (c.kind) {
            case ChatItem::Kind::User:
                ImGui::TextColored(ImVec4(0.55f, 0.78f, 1.0f, 1), "You");
                message_text("##text", c.text);
                if (!c.images.empty()) {
                    Flow flow;
                    for (std::size_t j = 0; j < c.images.size(); ++j) {
                        flow.place(kThumbSent);
                        ImGui::PushID(static_cast<int>(j));
                        draw_thumb(*this, c.images[j], kThumbSent);
                        ImGui::PopID();
                    }
                }
                break;
            case ChatItem::Kind::Assistant:
                ImGui::TextColored(ImVec4(0.6f, 0.9f, 0.6f, 1), "Assistant%s",
                                   c.role.empty() ? ""
                                                  : (" (" + std::string(ai::role_display_name(c.role)) + ")").c_str());
                message_text("##text", c.text);
                break;
            case ChatItem::Kind::Thinking:
                if (ImGui::TreeNodeEx("thinking", ImGuiTreeNodeFlags_SpanAvailWidth)) {
                    ImGui::TextDisabled("%s", clip(c.text, 3000).c_str());
                    ImGui::TreePop();
                }
                break;
            case ChatItem::Kind::Tool: {
                const ImVec4 col = !c.done     ? ImVec4(1, 0.85f, 0.4f, 1)
                                   : c.isError ? ImVec4(1, 0.45f, 0.4f, 1)
                                               : ImVec4(0.5f, 0.85f, 0.95f, 1);
                ImGui::PushStyleColor(ImGuiCol_Text, col);
                const bool open =
                    ImGui::TreeNodeEx("##tool", ImGuiTreeNodeFlags_SpanAvailWidth, "tool: %s %s", c.tool.c_str(),
                                      !c.done     ? "(running...)"
                                      : c.isError ? "(error)"
                                                  : "(ok)");
                ImGui::PopStyleColor();
                if (open) {
                    ImGui::TextDisabled("arguments");
                    ImGui::TextUnformatted(clip(c.input.dump(2), 2000).c_str());
                    if (c.done) {
                        ImGui::TextDisabled("result");
                        ImGui::TextUnformatted(
                            clip(c.result.is_string() ? c.result.get<std::string>() : c.result.dump(2), 3000).c_str());
                    }
                    ImGui::TreePop();
                }
                break;
            }
            case ChatItem::Kind::Info:
                if (c.isError)
                    ImGui::TextColored(ImVec4(1, 0.78f, 0.3f, 1), "%s", c.text.c_str());  // a warning, not a failure
                else
                    ImGui::TextDisabled("%s", c.text.c_str());
                break;
            case ChatItem::Kind::Error: {
                const ImVec4 red(1, 0.45f, 0.4f, 1);
                message_text("##text", c.text, &red);
                break;
            }
            case ChatItem::Kind::Run:
            case ChatItem::Kind::Revert: draw_ai_run_item(c, chat, idx - 1); break;
        }
        if (c.depth > 0) ImGui::Unindent(12.0f * float(c.depth));
        ImGui::Spacing();
        ImGui::PopID();
    }
    ImGui::PopTextWrapPos();
    // New output is followed only while the transcript is at the bottom: scrolling up to read stops the following, and
    // going back to the bottom (scrolling or "Jump to latest") starts it again.
    const bool atBottom = ImGui::GetScrollY() >= ImGui::GetScrollMaxY() - 4.0f;
    const bool scrollNow = chat.forceScroll || (chat.scrollDown && atBottom);
    if (scrollNow) ImGui::SetScrollHereY(1.0f);
    chat.scrollDown = chat.forceScroll = false;
    if (!atBottom && !scrollNow) {
        const char* label = "Jump to latest";
        const ImVec2 size(ImGui::CalcTextSize(label).x + ImGui::GetStyle().FramePadding.x * 2, ImGui::GetFrameHeight());
        const float pad = ImGui::GetStyle().WindowPadding.x;
        ImGui::SetCursorPos(
            ImVec2(ImGui::GetScrollX() + ImGui::GetWindowWidth() - size.x - pad - ImGui::GetStyle().ScrollbarSize,
                   ImGui::GetScrollY() + ImGui::GetWindowHeight() - size.y - pad));
        // A child window of its own, so it is drawn over the transcript and gets the clicks there.
        ImGui::BeginChild("##jump", size, ImGuiChildFlags_None,
                          ImGuiWindowFlags_NoScrollbar | ImGuiWindowFlags_NoBackground);
        if (ImGui::Button(label, size)) chat.forceScroll = true;
        at_track("ai:jump");
        ImGui::SetItemTooltip("Scroll to the newest output and keep following it");
        ImGui::EndChild();
    }
    ImGui::EndChild();

    // Pictures waiting to be sent, each with a remove button.
    if (!chat.pending.empty()) {
        int removeAt = -1;
        Flow flow;
        for (std::size_t i = 0; i < chat.pending.size(); ++i) {
            flow.place(thumbCell);
            ImGui::PushID(static_cast<int>(i));
            ImGui::BeginGroup();
            draw_thumb(*this, chat.pending[i].path, kThumb);
            if (ImGui::SmallButton("Remove")) removeAt = static_cast<int>(i);
            ImGui::SetItemTooltip("Do not send %s", chat.pending[i].name.c_str());
            ImGui::EndGroup();
            ImGui::PopID();
        }
        if (removeAt >= 0)
            chat.pending.erase(chat.pending.begin() + removeAt);  // the copy in .factoria/ai/attachments stays
    }

    // After Stop: the play session had marks or errors, offer to show them to the assistant.
    if (!playNotice_.empty()) {
        ImGui::TextColored(ImVec4(1, 0.85f, 0.4f, 1), "%s", playNotice_.c_str());
        ImGui::SameLine();
        if (ImGui::SmallButton("Attach##playnotice")) ai_attach_last_session();
    }

    // The run's pulse: how long it has been going, how long since the agent last did anything, and what it did. Under
    // it the warning for an agent that has been silent for limits.stuckAfterSeconds (ai.json), with the way out.
    if (isRunTab) {
        const long long nowM = now_ms();
        const double idle = static_cast<double>(nowM - run->lastActivityMs.load()) / 1000.0;
        const double elapsed = static_cast<double>(nowM - run->startMs.load()) / 1000.0;
        const std::string activity = run->activity_line();
        if (showDetached) {
            ImGui::PushTextWrapPos(0.0f);
            ImGui::TextColored(
                ImVec4(1, 0.85f, 0.4f, 1),
                "Worker still running: the orchestrator's turn ended, its report will continue the chat.");
            ImGui::PopTextWrapPos();
            at_track("ai:detached");
        }
        const double assetSpent = ai::asset_run_spent(chat.id);
        ImGui::TextDisabled(
            "running %s  |  last activity %s ago%s%s%s", ai::format_duration(elapsed).c_str(),
            ai::format_duration(idle).c_str(), activity.empty() ? "" : "  |  ", short_line(activity, 60).c_str(),
            assetSpent > 0 ? ("  |  assets ~" + ai::format_usd(assetSpent) + " (estimate)").c_str() : "");
        at_track("ai:status");
        for (std::size_t i = 0; i < heldFolders.size() && i < kMaxLockLines; ++i) {
            const std::string& folder = heldFolders[i];
            ImGui::TextDisabled("Writing in %s: other chats cannot write there", lock_folder_label(folder).c_str());
            ImGui::SameLine();
            if (ImGui::SmallButton(("Release##lock:" + folder).c_str())) aiLocks_.release(chat.id, folder);
            at_track("ai:lock:release:" + folder);  // one id per folder: the autotest presses a given one
            ImGui::SetItemTooltip("Gives %s back: another chat may write there now. This run takes it again the next "
                                  "time it writes there, "
                                  "if nobody else has it by then.",
                                  lock_folder_label(folder).c_str());
        }
        if (heldFolders.size() > kMaxLockLines)
            ImGui::TextDisabled("and %zu more folders", heldFolders.size() - kMaxLockLines);
        if (showStuck) {
            ImGui::TextColored(ImVec4(1, 0.6f, 0.35f, 1), "No activity for %s: the agent may be stuck.",
                               ai::format_duration(idle).c_str());
            at_track("ai:stuck");
            if (ImGui::SmallButton("Stop##stuck")) run->request_cancel("stuck_stop");
            at_track("ai:stuck:stop");
            ImGui::SetItemTooltip("Stops the agent (and a worker it started).");
            ImGui::SameLine();
            if (ImGui::SmallButton("Check activity##stuck")) ai_check_activity(*run);
            at_track("ai:stuck:check");
            ImGui::SetItemTooltip(
                "Looks at the agent's process (alive? using CPU?), the tool call it is waiting for, its child\n"
                "processes and the project's recent file changes, and says whether it is still working.\n"
                "The warning stays quiet for another period afterwards.");
        }
    }

    if (cardsH > 0) draw_ai_asset_cards(chat, cardsH);

    // The grip above the message box: drag it up for a taller box, double-click for the default height.
    ImGui::InvisibleButton("##ai_input_grip", ImVec2(-FLT_MIN, kGripH));
    at_track("ai:input:grip");
    if (ImGui::IsItemHovered() || ImGui::IsItemActive()) {
        ImGui::SetMouseCursor(ImGuiMouseCursor_ResizeNS);
        const ImVec2 a = ImGui::GetItemRectMin(), b = ImGui::GetItemRectMax();
        const float y = (a.y + b.y) * 0.5f, w = 40.0f, cx = (a.x + b.x) * 0.5f;
        ImGui::GetWindowDrawList()->AddLine(ImVec2(cx - w * 0.5f, y), ImVec2(cx + w * 0.5f, y),
                                            ImGui::GetColorU32(ImGuiCol_SeparatorHovered), 2.0f);
    }
    ImGui::SetItemTooltip("Drag to make the message box taller or shorter (double-click: back to 3 lines)");
    if (ImGui::IsItemActive() && ImGui::GetIO().MouseDelta.y != 0) {
        if (atBottom) chat.forceScroll = true;  // a transcript at the bottom stays there while the box grows
        aiInputH_ = std::clamp(inputH - ImGui::GetIO().MouseDelta.y, ImGui::GetTextLineHeight() * 1.4f + 8, maxInputH);
        ImGui::MarkIniSettingsDirty();
    }
    if (ImGui::IsItemHovered() && ImGui::IsMouseDoubleClicked(ImGuiMouseButton_Left)) {
        aiInputH_ = 0;
        ImGui::MarkIniSettingsDirty();
    }

    // Input.
    ImGui::BeginDisabled(isRunTab);
    if (aiFocusInput_ && !isRunTab) {
        ImGui::SetKeyboardFocusHere();  // asked from the field at the bottom: Enter here sends it
        pendingTextAction = {ImGui::GetID("##ai_input"), TextAction::End, true};  // and what is typed goes after it
        aiFocusInput_ = false;
    }
    bool submit =
        ImGui::InputTextMultiline("##ai_input", &chat.input, ImVec2(-FLT_MIN, inputH),
                                  ImGuiInputTextFlags_EnterReturnsTrue | ImGuiInputTextFlags_CtrlEnterForNewLine |
                                      ImGuiInputTextFlags_WordWrap | ImGuiInputTextFlags_CallbackAlways,
                                  text_menu_callback);
    const bool inputActive = ImGui::IsItemActive();
    at_track("ai:input");
    text_menu(chat.input, false);
    ImGui::EndDisabled();
    if (!isRunTab && chat.input.empty()) {
        // hint text drawn over the empty box
        ImVec2 p = ImGui::GetItemRectMin();
        ImGui::GetWindowDrawList()->AddText(ImVec2(p.x + 6, p.y + 4), IM_COL32(120, 125, 140, 255),
                                            gameRuns ? "The game is running: press Stop (F5) to talk to the assistant."
                                                     : "Ask the assistant...  (Enter sends, Ctrl+Enter newline)");
    }
    // Ctrl+V with a picture on the clipboard. ImGui pastes text by itself; a clipboard with text keeps doing just that.
    if (inputActive && ImGui::IsKeyChordPressed(ImGuiMod_Ctrl | ImGuiKey_V)) {
        const char* clipboardText = ImGui::GetClipboardText();
        if (!clipboardText || !*clipboardText) ai_paste_image();
    }
    const bool canRun = anyListed || !detected;
    const bool cannotRun = isRunTab || atCap || chat.input.empty() || !canRun || gameRuns;
    ImGui::BeginDisabled(cannotRun);
    if (ImGui::Button("Run") || (submit && !cannotRun)) {
        std::string task = chat.input;
        chat.input.clear();
        ai_start(task);
    }
    ImGui::EndDisabled();
    if (gameRuns && ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled)) {
        ImGui::SetTooltip("The game is running. Press Stop (F5) first: what the assistant changed while it runs\n"
                          "would be thrown away at Stop, which puts the scene back as it was before Play.");
    } else if (atCap && ImGui::IsItemHovered(ImGuiHoveredFlags_AllowWhenDisabled)) {
        ImGui::SetTooltip(
            "%d chats are running, the most the editor runs at once (limits.maxConcurrentRuns in ai.json).\n"
            "Wait for one to finish, or press Stop in its tab.",
            runsOn);
    }
    ImGui::SameLine();
    ImGui::BeginDisabled(!isRunTab);
    if (ImGui::Button("Stop") && run) run->request_cancel("user_stop");
    at_track("ai:stop");
    ImGui::EndDisabled();
    ImGui::SameLine();
    if (ImGui::Button("Attach image...")) {
        const std::string file =
            pick_file("Attach an image", projectDir_, "Images", {"png", "jpg", "jpeg", "gif", "webp"});
        if (!file.empty()) ai_attach_path(file);
    }
    ImGui::SetItemTooltip("Add a picture to your next message (png, jpg, gif, webp).\nYou can also drop image files on "
                          "the window, or press Ctrl+V in the message box with a picture copied.");
    ImGui::SameLine();
    if (ImGui::Button("Attach last play session")) ai_attach_last_session();
    ImGui::SetItemTooltip("Adds a summary of your last Play .. Stop (frame times, errors, the problems you marked with "
                          "F9) and the mark screenshots to your next message.\nA session the AI's bot played (Play > "
                          "Let the AI Play) is only used when you have none of your own.");
    if (isRunTab || runsOn > 0 || gameRuns) {
        ImGui::SameLine();
        if (isRunTab)
            ImGui::TextColored(ImVec4(1, 0.85f, 0.4f, 1), "running...");
        else if (runsOn > 0)
            ImGui::TextDisabled("%d other chat%s working", runsOn, runsOn == 1 ? "" : "s");
        else
            ImGui::TextDisabled("game running: Stop it to send");
    }
    ImGui::PopID();
    ImGui::End();
    draw_ai_reviews_window();
}

}  // namespace fa::editor
