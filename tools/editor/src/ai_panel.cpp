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
#include "ai_editor.h"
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
constexpr std::size_t kMaxPendingImages = 10;      // per message (the API providers take 20 and the CLIs read each one)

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

}  // namespace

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
        reg->add(std::move(info), [this, inner, project = projectDir_, chat = r->chatId](const Json& args) -> Json {
            Json out = inner(args);
            if (ReviewAnnounce a = review_announce_from(out, args); !a.sheet.empty()) {
                a.project = project;  // poll_review drops it if another project is open by then
                a.chat = chat;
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

bool Editor::ai_streaming() const {
    const long long now = now_ms();
    return std::ranges::any_of(aiRuns_, [now](const auto& r) { return r->active() && r->streaming(now); });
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
    aiReviewsShown_ = false;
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
    open_panel("ai");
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
    if (ai_change_pending()) {  // its checkpoint would wait on this thread for the files being read
        notify("An undo is still being prepared: try again in a moment.", 1);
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
    if (aiDock_) aiDock_->dirty = true;  // text that grows changes nothing ai_panel_signature() counts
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

// ---- paid asset calls that wait for the user's yes (ai_asset_approval.h; asked in the conversation, ai_editor.cpp) -------------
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

}  // namespace fa::editor
