// The editor's side of the AI Assistant panel (ai_panel_view.cpp, docs/editor/EDITOR_ASSISTANT.md): what the panel shows
// of the editor's chats and runs, what its buttons do with them, and when it is built again. The runs themselves are in
// ai_panel.cpp, ai_review.cpp and ai_revert.cpp.
#include <chrono>
#include <ctime>
#include <fstream>

#include "ai_editor.h"
#include "ai_link.h"
#include "editor_internal.h"
#include "ui_backend.h"

namespace fa::editor {

namespace {

constexpr std::uint64_t kPictureFile = 64u * 1024u * 1024u;  // no larger picture is read
constexpr int kLargeSide = 2048;                             // of the picture seen large, in pixels
constexpr double kStampEvery = 2.0;                          // seconds between looks at a picture's file
constexpr std::size_t kLockLines = 4;                        // held folders named one by one

long long steady_ms() {
    return std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::steady_clock::now().time_since_epoch())
        .count();
}

void mix(std::size_t& into, std::size_t value) { into = into * 1000003u ^ value; }

}  // namespace

AiDock& Editor::ai_dock() {
    if (!aiDock_) aiDock_ = std::make_shared<AiDock>();
    AiDock& d = *aiDock_;
    if (d.root == projectDir_) return d;
    d.root = projectDir_;
    d.thumbs.clear();
    d.stamps.clear();
    d.largeHeld.clear();
    FileThumbnails::Textures textures;
    textures.make = [](const Image& image, std::uint32_t& texture, std::uint32_t& view) {
        return ui::make_texture(image.width, image.height, image.rgba.data(), texture, view);
    };
    textures.drop = [this](std::uint32_t texture, std::uint32_t view) {
        retiredTextures_.push_back({uiFrame_, texture, view});  // this frame may still draw it
    };
    // Runs on the pictures' thread. The paths come from the chat, which the model writes: ai_picture_file refuses
    // whatever is not a file of the project.
    d.thumbs.set_functions(std::move(textures),
                           [root = fs::path_from_utf8(projectDir_), limits = import_limits()](const std::string& path) {
                               const std::optional<std::filesystem::path> file = ai_picture_file(root, path);
                               if (!file) return Image{};
                               std::error_code ec;
                               const auto size = std::filesystem::file_size(*file, ec);
                               if (ec || size == 0 || size > kPictureFile) return Image{};
                               std::ifstream in(*file, std::ios::binary);
                               std::vector<std::uint8_t> bytes(static_cast<std::size_t>(size));
                               if (!in.read(reinterpret_cast<char*>(bytes.data()), std::streamsize(bytes.size())))
                                   return Image{};
                               Result<Image> image = decode_image(bytes.data(), bytes.size(), limits, path);
                               return image ? std::move(*image) : Image{};
                           });
    return d;
}

std::optional<toolui::Thumbnail> Editor::ai_picture(const std::string& path, bool large) {
    AiDock& d = ai_dock();
    AiDock::Stamp& stamp = d.stamps[path];
    if (const double now = clock_now(); now >= stamp.next) {  // a file written over is read again
        stamp.next = now + kStampEvery;
        if (const auto file = ai_picture_file(fs::path_from_utf8(projectDir_), path)) {
            std::error_code ec;
            const auto written = std::filesystem::last_write_time(*file, ec);
            if (!ec) stamp.value = static_cast<std::uint64_t>(written.time_since_epoch().count());
        }
    }
    if (large) d.large = path;
    const float scale = shell_ ? shell_->ui().scale() : 1.0f;
    const int side = large ? kLargeSide : static_cast<int>(AiTranscript::kThumb * scale + 0.5f);
    const ThumbnailPicture* p = d.thumbs.get(path, stamp.value, side);
    if (!p) return std::nullopt;
    toolui::Thumbnail out;
    out.view = p->view;
    out.size = {static_cast<float>(p->width), static_cast<float>(p->height)};
    return out;
}

AiPanelHost Editor::ai_panel_host() {
    AiPanelHost host;
    host.newChat = [this] {
        chat_.add(static_cast<i64>(std::time(nullptr)));
        aiReviewsShown_ = false;
        close_review();
    };
    host.selectChat = [this](const std::string& id) {
        if (const int at = chat_.index_of(id); at >= 0) chat_.select(at);
        aiReviewsShown_ = false;
        close_review();
    };
    host.closeChat = [this](const std::string& id) {
        const int at = chat_.index_of(id);
        if (at < 0) return;
        if (ai_chat_busy(id))
            notify("The assistant is still working in this chat. Press Stop first, then close it.", 1);
        else
            chat_.close(at);  // saves it first: it stays in History
    };
    host.history = [this] { return chat_.history(); };
    host.chatBusy = [this](const std::string& id) { return ai_chat_busy(id); };
    host.reopenChat = [this](const std::string& id) {
        if (!chat_.reopen(id)) notify("Cannot open that chat: its file is missing or damaged.", 2);
    };
    host.eraseChat = [this](const std::string& id) {
        if (!ai_chat_busy(id)) chat_.erase(id);
    };
    host.openSheet = [this](const std::string& sheet, int n) { open_review_at(sheet, n); };
    host.openProviderDocs = [this] {
        auto doc = read_doc("ai-providers");
        docsTitle_ = "AI_PROVIDERS.md";
        docsText_ = doc ? *doc : doc.error().to_string();
        showDocs_ = true;
        wake_in(0.0, "panels");
    };
    host.redetect = [this] { ai_refresh_providers(); };
    host.reviewRole = [this](const std::string& kind) {
        const std::string role = ai::review_role_for_kind(kind);
        AiPanelReviewRole out;
        out.name = ai::role_display_name(role);
        const auto read = [&](const ai::AiConfig& cfg) {
            const ai::RoleConfig rc = cfg.effective_role(role);  // off: the Orchestrator's provider and model
            out.provider = rc.provider;
            out.model = rc.model;
            out.off = !cfg.role_enabled(role);
        };
        if (!ai_with_project_config(read)) {
            std::lock_guard<std::mutex> lock(aiMu_);
            read(aiConfig_.providers.empty() ? ai::default_config() : aiConfig_);
        }
        return out;
    };
    host.startReview = [this](const std::string& kind) { ai_review_request(kind, aiReviewCount_, aiReviewFocus_); };
    host.showReviews = [this](bool shown) {
        aiReviewsShown_ = shown;
        if (shown) aiReviewDirty_ = true;
        close_review();
    };
    host.sheets = [this](toolui::Ui& ui) { declare_review_view(ui); };
    host.selectReview = [this](const std::string& id) { aiReviewSelected_ = id; };
    host.sendReview = [this](const ai::Review& review) { ai_review_send(review); };
    host.releaseLock = [this](const std::string& folder) { aiLocks_.release(chat_.current().id, folder); };
    host.stuckStop = [this] {
        if (AiRun* run = ai_run_of(chat_.current().id)) run->request_cancel("stuck_stop");
    };
    host.stuckCheck = [this] {
        if (AiRun* run = ai_run_of(chat_.current().id)) ai_check_activity(*run);
    };
    host.answer = [this](std::uint64_t id, AiAnswer answer) { ai_answer_card(id, answer); };
    host.revert = [this](std::size_t item) { ai_revert_request(chat_.current().id, static_cast<int>(item)); };
    host.undoRevert = host.revert;
    ai_changes_host(host);

    const std::filesystem::path root = fs::path_from_utf8(projectDir_);
    const auto hasEntity = [this](const std::string& name) { return engine_ && !world().find(name).is_null(); };
    host.isLink = [root, hasEntity](const std::string& target) {
        return ai_link(target, root, hasEntity).kind != AiLinkKind::None;
    };
    host.openLink = [this, root, hasEntity](const std::string& target) {
        const AiLink link = ai_link(target, root, hasEntity);
        std::string error;
        if (link.kind == AiLinkKind::Web) {
            error = open_url(target);
        } else if (link.kind == AiLinkKind::Entity) {
            const std::string id = world().id_of(world().find(target));
            select_id(id);
            hierRevealId_ = id;
        } else if (link.kind == AiLinkKind::File) {
            // Scenes open here; anything else is only shown where it is, never run.
            if (fs::path_to_utf8(link.file.filename()).ends_with(".scene.json")) {
                std::error_code ec;
                open_project_file(fs::path_to_utf8(std::filesystem::relative(link.file, root, ec)), "scene");
            } else {
                error = reveal_in_file_manager(fs::path_to_utf8(link.file));
            }
        }
        if (!error.empty()) notify(error, 2);
    };
    host.fullPicture = [this](const std::string& path) { return ai_picture(path, true); };

    host.compose.send = [this](const std::string& task) { ai_start(task); };
    host.compose.stop = [this] {
        if (AiRun* run = ai_run_of(chat_.current().id)) run->request_cancel("user_stop");
    };
    host.compose.pickPicture = [this] {
        ai_dock().pickPicture = true;  // a modal dialog is not opened inside a build
        wake_in(0.0, "panels");
    };
    host.compose.pastePicture = [this] { ai_paste_image(); };
    host.compose.attach = [this](const std::string& path) { ai_attach_path(path); };
    host.compose.attachSession = [this] { ai_attach_last_session(); };
    host.compose.removePending = [this](std::size_t at) {
        std::vector<ChatAttachment>& pending = chat_.current().pending;
        if (at < pending.size())
            pending.erase(pending.begin() + static_cast<std::ptrdiff_t>(at));  // the project's copy stays
    };
    host.compose.picture = [this](const std::string& path) { return ai_picture(path, false); };
    return host;
}

// The person's answer to a paid asset call, and the line of it the chat keeps.
void Editor::ai_answer_card(std::uint64_t id, AiAnswer answer) {
    for (const AssetCard& card : aiApprovals_.cards()) {
        if (card.id != id) continue;
        const ai::AssetDecision decision = answer == AiAnswer::Yes   ? ai::AssetDecision::Approve
                                           : answer == AiAnswer::All ? ai::AssetDecision::ApproveAll
                                                                     : ai::AssetDecision::Cancel;
        AiChat* chat = chat_.find(card.chatId);
        if (!aiApprovals_.answer(card.id, decision) || !chat) return;
        const AssetCardText text = asset_card_text(card.plan);
        ChatItem item;
        item.kind = ChatItem::Kind::Info;
        item.text = answer == AiAnswer::Cancel ? "You declined: " + text.what
                    : answer == AiAnswer::All
                        ? "You approved (all paid asset calls of this run): " + text.what + ", " + text.estimate
                        : "You approved: " + text.what + ", " + text.estimate;
        chat->items.push_back(std::move(item));
        chat->scrollDown = true;
        return;
    }
}

// What the panel shows that no event of a run announces: the chats, the runs going, what waits for the person.
std::size_t Editor::ai_panel_signature() {
    std::size_t at = 0;
    const std::hash<std::string> hash;
    mix(at, chat_.tabs.size());
    mix(at, static_cast<std::size_t>(chat_.active));
    const AiChat& chat = chat_.current();
    mix(at, hash(chat.id));
    mix(at, chat.items.size());
    mix(at, chat.pending.size());
    mix(at, static_cast<std::size_t>(ai_run_count()));
    for (const auto& run : aiRuns_) mix(at, (run->running.load() ? 1u : 0u) + (run->detached.load() ? 2u : 0u));
    mix(at, static_cast<std::size_t>(aiApprovals_.generation()));
    mix(at, static_cast<std::size_t>(play_));
    mix(at, playNotice_.size());
    mix(at, (aiReview_.active ? 1u : 0u) + (aiReviewsShown_ ? 2u : 0u) + (aiReviewDirty_ ? 4u : 0u) +
                (aiDetected_.load() ? 8u : 0u) + (aiDetecting_.load() ? 16u : 0u) + (aiFocusInput_ ? 32u : 0u));
    mix(at, static_cast<std::size_t>(aiReview_.next));
    mix(at, review_.show ? 1u : 0u);
    mix(at, std::hash<float>()(aiInputH_));
    mix(at, ai_changes_signature());
    const auto read = [&](const ai::AiConfig& cfg) { mix(at, hash(cfg.role(ai::kRoleOrchestrator).provider)); };
    if (!ai_with_project_config(read)) {
        std::lock_guard<std::mutex> lock(aiMu_);
        read(aiConfig_);
    }
    return at;
}

void Editor::declare_ai_panel() {
    ai_sync_chats();
    AiDock& d = ai_dock();
    toolui::Ui& ui = shell_->ui();
    if (shell_->take_keys("ai") && !ui.focus().starts_with(ui.child_id(""))) {
        if (review_.show)
            review_.focus = true;  // the keys pick a number
        else
            d.panel.composer().focus();
    }
    d.seen = ai_panel_signature();  // before the build: what a press in it changes is seen after
    d.dirty = false;

    AiChat& chat = chat_.current();
    AiRun* const run = ai_run_of(chat.id);
    const bool running = run && run->active();  // includes the wait for a worker that outlived its orchestrator's turn

    AiPanelState state;
    d.rows = ai_chat_rows(
        chat_, [this](const std::string& id) { return ai_chat_running(id); },
        [this](const std::string& id) { return aiApprovals_.waiting_for(id); });
    state.chats = d.rows;
    state.chat = chat.id;
    state.items = &chat.items;
    state.draft = &chat.input;
    state.pending = chat.pending;

    d.cards.clear();
    if (aiApprovals_.waiting_for(chat.id))
        for (const AssetCard& card : aiApprovals_.cards()) {
            if (card.chatId != chat.id) continue;
            const AssetCardText text = asset_card_text(card.plan);
            d.cards.push_back({card.id, text.title, text.what, text.estimate, text.prompt});
        }
    state.cards = d.cards;

    // "Ready" = an API key or a CLI sign-in was found; local servers are listed as available without being checked.
    const bool detected = aiDetected_.load();
    bool anyReady = false, anyListed = false;
    {
        std::lock_guard<std::mutex> lock(aiMu_);
        for (const ai::ProviderStatus& s : aiStatus_) {
            anyListed = anyListed || s.available;
            anyReady = anyReady || (s.available && (s.isCli || !s.keySource.empty()));
        }
        d.configError = aiConfigError_;
    }
    state.providers = !detected  ? (aiDetecting_.load() ? AiProviders::Detecting : AiProviders::NotStarted)
                      : anyReady ? AiProviders::Ready
                                 : AiProviders::None;
    state.localListed = anyListed;
    state.noProvider = detected && !anyListed;
    state.configError = d.configError;

    int maxRuns = 1, stuckAfter = 0;
    const auto read = [&](const ai::AiConfig& cfg) {
        d.provider = cfg.role(ai::kRoleOrchestrator).provider;
        maxRuns = cfg.limits.maxConcurrentRuns;
        stuckAfter = cfg.limits.stuckAfterSeconds;
    };
    if (projectDir_.empty() || !ai_with_project_config(read)) {
        std::lock_guard<std::mutex> lock(aiMu_);
        read(aiConfig_);
    }
    state.provider = d.provider;
    state.limitsName = d.provider;
    state.limitsExpected = true;  // a CLI sign-in (plan windows), or a provider not detected yet
    {
        std::lock_guard<std::mutex> lock(aiMu_);
        for (const ai::ProviderStatus& s : aiStatus_)
            if (s.name == d.provider) state.limitsExpected = s.isCli;
    }
    if (const auto it = aiLimits_.find(d.provider); it != aiLimits_.end()) state.limits = &it->second;
    state.now = static_cast<i64>(std::time(nullptr));

    state.contextTokens = chat.contextTokens;
    state.contextWindow = chat.contextWindow;
    state.split = chat.contextSplit;
    state.usage = chat.usage;
    state.usage += chat.run.usage();  // the run in progress: every agent's running totals
    state.cost = chat.costUsd + chat.run.cost();

    const int runsOn = ai_run_count();
    state.running = running;
    state.busy = ai_chat_busy(chat.id);
    state.gameRuns = play_ != PlayState::Edit;  // the assistant edits in edit mode only (ai_start)
    state.otherRunning = running ? 0 : runsOn;
    state.atCap = !running && runsOn >= std::clamp(maxRuns, 1, ai::kMaxConcurrentRunsCap) ? runsOn : 0;

    d.locks.clear();
    if (running) {
        state.detached = run->detached.load();
        const long long now = steady_ms();
        state.elapsed = static_cast<double>(now - run->startMs.load()) / 1000.0;
        state.idle = static_cast<double>(now - run->lastActivityMs.load()) / 1000.0;
        state.assetSpent = ai::asset_run_spent(chat.id);
        const std::vector<std::string> held = aiLocks_.held(chat.id);
        for (std::size_t i = 0; i < held.size() && i < kLockLines; ++i)
            d.locks.push_back({held[i], lock_folder_label(held[i])});
        state.moreLocks = held.size() - d.locks.size();
        const int after = run->stuckAfterSeconds.load() >= 0 ? run->stuckAfterSeconds.load() : stuckAfter;
        // A run that waits for the person's yes is not stuck.
        state.stuck = after > 0 && d.cards.empty() && state.idle >= after &&
                      static_cast<double>(now) / 1000.0 >= run->snoozeUntil;
    }
    const std::string activity = running ? run->activity_line() : std::string();
    state.activity = activity;
    state.locks = d.locks;
    state.playNotice = playNotice_;

    state.reviewBusy = runsOn >= ai_max_runs() || aiReview_.active;
    state.sendBusy = state.reviewBusy || ai_chat_busy(chat.id);
    if (aiReview_.active) {
        state.reviewRunning = aiReview_.kind;
        state.reviewAt = std::min(aiReview_.next + 1, aiReview_.count);
        state.reviewOf = aiReview_.count;
    }
    state.reviewCount = &aiReviewCount_;
    state.reviewFocus = &aiReviewFocus_;
    state.maxReviewers = ai::kMaxReviewers;
    state.reviewsShown = aiReviewsShown_;
    state.sheetsShown = review_.show;
    if (aiReviewsShown_ && aiReviewDirty_) {
        aiReviewList_ = ai::list_reviews(projectDir_, {}, 50);
        aiReviewDirty_ = false;
    }
    state.reviews = &aiReviewList_;
    state.review = aiReviewSelected_;

    if (aiFocusInput_ && !running) {
        d.panel.composer().focus();  // asked from the field at the bottom or the Log: Enter there sends it
        aiFocusInput_ = false;
    }
    if (chat.forceScroll) d.panel.transcript().to_end();  // the person sent something
    chat.forceScroll = chat.scrollDown = false;
    if (d.inputHeight != aiInputH_) d.panel.composer().set_height(d.inputHeight = aiInputH_);
    d.large.clear();
    d.panel.declare(ui, state, ai_panel_host());
    if (d.panel.composer().height() != d.inputHeight) aiInputH_ = d.inputHeight = d.panel.composer().height();
    d.draftSize = chat_.current().input.size();
    if (d.large != d.largeHeld) {
        if (!d.largeHeld.empty()) d.thumbs.release(d.largeHeld, true);
        d.largeHeld = d.large;
    }
    d.thumbs.end_build();
}

// Once a frame: the panel is built again when what it shows changed, and its pictures arrive.
void Editor::update_ai_panel() {
    ai_changes_poll();
    ai_compare_poll();
    if (!aiDock_ || !shell_) return;
    AiDock& d = *aiDock_;
    if (std::exchange(d.pickPicture, false)) {
        const std::string file =
            pick_file("Attach an image", projectDir_, "Images", {"png", "jpg", "jpeg", "gif", "webp"});
        if (!file.empty()) ai_attach_path(file);
        wake_in(0.0, "panels");
    }
    if (!shell_->shown("ai")) return;
    bool changed = d.thumbs.pump();
    changed = changed || d.dirty || ai_panel_signature() != d.seen || chat_.current().input.size() != d.draftSize;
    if (changed) {
        shell_->ui().invalidate();
        wake_in(0.0, "ai");
    }
    if (d.thumbs.busy()) wake_in(0.03, "ai pictures");
    if (ai_changes_busy()) wake_in(0.03, "ai changes");
}

void Editor::track_ai() {
    if (!at_recording() || !shell_ || !aiDock_ || shell_->stage()) return;
    toolui::Ui& ui = shell_->ui();
    for (const auto& [name, node] : aiDock_->panel.nodes())
        if (ui.find(node)) at_track_node(name, node);
    at_track_menu(aiDock_->panel.composer().menu());
    at_track_menu(aiDock_->panel.transcript().menu());
}

}  // namespace fa::editor
