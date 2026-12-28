// The AI Assistant panel on the editor's own toolkit: the chats as tabs with their history, what the providers and the
// plan say, the reviews, the conversation, what the run at work is doing and the field it is written to. No editor
// knowledge and no run: what it shows arrives in AiPanelState and what it asks for goes through AiPanelHost.
#pragma once

#include <cstddef>
#include <cstdint>
#include <functional>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "ai_chat.h"
#include "ai_composer.h"
#include "ai_conversation.h"
#include "ai_transcript.h"
#include "ai_usage.h"
#include "fa/ai/review.h"
#include "fa/ai/types.h"
#include "fa/toolui/tree.h"

namespace fa::editor {

// A paid call that waits for the person, in the words of asset_card_text.
struct AiPanelCard {
    std::uint64_t id = 0;
    std::string title, what, estimate, prompt;
};

enum class AiAnswer : std::uint8_t { Yes, All, Cancel };

// A folder the chat's run holds for writing.
struct AiPanelLock {
    std::string folder;  // what `releaseLock` is told
    std::string label;
};

// Who a review would run on.
struct AiPanelReviewRole {
    std::string name;  // the role's, for people
    std::string provider, model;
    bool off = false;  // turned off: it runs on the Orchestrator's model
};

enum class AiProviders : std::uint8_t { Ready, Detecting, NotStarted, None };

// The panel as it is now, filled at each build. Views and pointers last for that build.
struct AiPanelState {
    // The chats.
    std::vector<AiChatRow> chats;
    std::string_view chat;                         // the active one's id
    const std::vector<ChatItem>* items = nullptr;  // of the active one
    std::string* draft = nullptr;                  // its unsent text
    std::span<const ChatAttachment> pending;       // its unsent pictures
    std::span<const AiPanelCard> cards;            // what waits for an answer in it
    // The providers.
    AiProviders providers = AiProviders::Ready;
    bool localListed = false;  // local servers can be chosen although nothing is configured
    bool noProvider = false;   // nothing could answer
    std::string configError;
    std::string provider;  // who answers ("claude / opus"); "": nothing to say
    // What has been used.
    const ProviderLimits* limits = nullptr;
    std::string_view limitsName;
    bool limitsExpected = false;  // a provider that reports its plan
    i64 now = 0;                  // epoch seconds
    u64 contextTokens = 0, contextWindow = 0;
    ai::ContextSplit split;
    ai::Usage usage;
    double cost = 0.0;
    // The run of the active chat.
    bool running = false, detached = false, gameRuns = false;
    bool busy = false;  // it may still write: nothing of it is reverted meanwhile
    int otherRunning = 0, atCap = 0;
    double elapsed = 0.0, idle = 0.0;  // seconds
    std::string activity;              // the last thing it did
    double assetSpent = 0.0;           // USD, an estimate
    std::vector<AiPanelLock> locks;
    std::size_t moreLocks = 0;
    bool stuck = false;
    std::string_view playNotice;  // after Stop: the play session had something to look at
    // The reviews.
    bool reviewBusy = false;         // no review can start now
    bool sendBusy = false;           // a report cannot be posted now
    std::string_view reviewRunning;  // "art" or "game" while one runs
    int reviewAt = 0, reviewOf = 0;
    int* reviewCount = nullptr;
    std::string* reviewFocus = nullptr;
    int maxReviewers = 1;
    bool reviewsShown = false;
    bool sheetsShown = false;  // the review sheets take the conversation's place (review_view.h)
    const std::vector<ai::Review>* reviews = nullptr;
    std::string_view review;  // the one chosen; "": the first
};

// The "Compare" button of a run's changes.
struct AiCompareButton {
    bool open = false;    // the comparison of this run is over the viewport
    toolui::Text reason;  // why there is nothing to compare ("" = it can be)
};

struct AiPanelHost {
    std::function<void()> newChat;
    std::function<void(const std::string& id)> selectChat, closeChat;
    std::function<std::vector<ChatHistoryEntry>()> history;  // the saved chats, the newest first
    std::function<bool(const std::string& id)> chatBusy;
    std::function<void(const std::string& id)> reopenChat, eraseChat;
    std::function<void()> openProviderDocs, redetect;
    std::function<AiPanelReviewRole(const std::string& kind)> reviewRole;
    std::function<void(const std::string& kind)> startReview;  // with *reviewCount and *reviewFocus
    std::function<void(bool shown)> showReviews;
    std::function<void(toolui::Ui& ui)> sheets;  // declares the review sheets
    // A number chosen in a sheet's block of the conversation (0: only open it).
    std::function<void(const std::string& sheet, int n)> openSheet;
    std::function<void(const std::string& id)> selectReview;
    std::function<void(const ai::Review& review)> sendReview;
    std::function<void(const std::string& folder)> releaseLock;
    std::function<void()> stuckStop, stuckCheck;
    std::function<void(std::uint64_t card, AiAnswer answer)> answer;
    std::function<void(std::size_t item)> revert, undoRevert;  // the item of a run, or of a revert
    AiChangesSource changes;                                   // what each run changed, by entry
    std::function<AiCompareButton(std::size_t item)> compare;  // of a run's item; null: no button
    // "keep", "undo", "redo", "open" (an entity's), "overwrite", "skip" or "cancel" on `count` entries from `first`.
    std::function<void(std::size_t item, std::size_t first, std::size_t count, const std::string& act)> change;
    std::function<bool(const AiBlock& entry)> staleChange;  // its value changed since the run
    std::function<bool(const std::string& target)> isLink;
    std::function<void(const std::string& target)> openLink;
    std::function<std::optional<toolui::Thumbnail>(const std::string& path)> fullPicture;  // for the large view
    AiComposerHost compose;
};

class AiPanel {
public:
    // One build of the panel, in front.
    void declare(toolui::Ui& ui, const AiPanelState& state, const AiPanelHost& host);

    AiComposer& composer() { return composer_; }
    const AiComposer& composer() const { return composer_; }
    AiTranscript& transcript() { return transcript_; }
    const AiConversation& conversation() const { return conversation_; }
    // The nodes of the last build, by what an autotest and an agent call them.
    const std::vector<std::pair<std::string, std::string>>& nodes() const { return nodes_; }

private:
    void tabs(toolui::Ui& ui, const AiPanelState& state, const AiPanelHost& host);
    void history(toolui::Ui& ui, const AiPanelState& state, const AiPanelHost& host, const std::string& anchor);
    void providers(toolui::Ui& ui, const AiPanelState& state, const AiPanelHost& host);
    void review_row(toolui::Ui& ui, const AiPanelState& state, const AiPanelHost& host);
    void usage(toolui::Ui& ui, const AiPanelState& state);
    void talk(toolui::Ui& ui, const AiPanelState& state, const AiPanelHost& host);
    void run(toolui::Ui& ui, const AiPanelState& state, const AiPanelHost& host);
    void compose(toolui::Ui& ui, const AiPanelState& state, const AiPanelHost& host);
    void reviews(toolui::Ui& ui, const AiPanelState& state, const AiPanelHost& host);
    void review_dialog(toolui::Ui& ui, const AiPanelState& state, const AiPanelHost& host);
    void node(std::string name, std::string id) { nodes_.emplace_back(std::move(name), std::move(id)); }
    void later(std::function<void()> act) { later_.push_back(std::move(act)); }

    AiConversation conversation_;
    AiTranscript transcript_;
    AiComposer composer_;
    std::string chat_;
    std::uint64_t lastCard_ = 0;
    std::vector<AiAsk> asks_;
    std::vector<AiPlanRow> plan_;
    std::vector<std::pair<std::string, std::string>> nodes_;
    std::vector<std::function<void()>> later_;  // what was pressed, done when the build is over

    bool historyOpen_ = false;
    std::string historyQuery_, historyDelete_;  // the chat whose Delete asks a second time
    std::vector<ChatHistoryEntry> saved_;
    std::string reviewAsk_;  // "art" or "game" while the question is open
    toolui::TextEditor report_;
    std::string reportOf_;  // the review `report_` holds
};

}  // namespace fa::editor
