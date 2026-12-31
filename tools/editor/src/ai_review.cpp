// Reviews in the AI Assistant panel: "Art critique" and "Game review" buttons, the list of past reviews with their scores,
// and "Send to orchestrator". docs/EDITOR.md ("Reviews"), docs/AI_PROVIDERS.md ("Reviews").
//
// A review runs ONLY when the user presses a button here (the orchestrator cannot start one). It opens a chat tab of its own
// and runs the N reviewers one after another through the same run machinery as a message (ai_launch), with the role
// artCritic or reviewer: those roles can look and play but not change anything (ai/session.h, is_read_only_tool). When a
// reviewer finishes, ai_review_tick takes its last message, splits off the score, saves it in
// <project>/.factoria/ai/reviews/ and starts the next one. Nothing is sent to the orchestrator until the user presses
// "Send to orchestrator". A reviewer is one run like any chat's: it counts toward limits.maxConcurrentRuns, and the
// orchestrator's chats go on while it works.
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <ctime>

#include "editor_internal.h"
#include "reports_panel.h"

namespace fa::editor {

using toolui::operator""_k;

namespace {

std::string score_text(double score) {
    if (score < 0) return "-";
    char buf[24];
    std::snprintf(buf, sizeof buf, "%.1f", score);
    return buf;
}

}  // namespace

void Editor::ai_review_request(const std::string& kind, int count, const std::string& focus) {
    if (!engine_ || aiReview_.active) return;
    const std::string role = ai::review_role_for_kind(kind);
    if (role.empty()) return;
    if (play_ != PlayState::Edit) {
        notify("editor.ai_review.say.stopTheGameFirstF5"_k, 1);
        return;
    }
    ai_sync_chats();
    ai_drain_events();
    if (ai_run_count() >= ai_max_runs()) {
        notify(toolui::Text("editor.ai_review.say.theAssistantIsBusyChats"_k, Json{{"aiRunCount", ai_run_count()}}), 1);
        return;
    }
    ai::AiConfig cfg;
    if (auto resolved = ai_project_config(true)) {
        cfg = std::move(*resolved);
    } else {  // an invalid project settings file: the run itself reports it
        std::lock_guard<std::mutex> lock(aiMu_);
        cfg = aiConfig_.providers.empty() ? ai::default_config() : aiConfig_;
    }
    const ai::RoleConfig rc = cfg.effective_role(role);  // off: the Orchestrator's provider and model
    AiChat& chat =
        chat_.add(static_cast<i64>(std::time(nullptr)));  // its own tab: the orchestrator's chat is not touched
    chat.title = kind == "art" ? "Art critique" : "Game review";
    close_review();
    aiReview_ = AiReviewJob{};
    aiReview_.active = true;
    aiReview_.kind = kind;
    aiReview_.role = role;
    aiReview_.focus = focus;
    aiReview_.chatId = chat.id;
    aiReview_.count = std::clamp(count, 1, ai::kMaxReviewers);
    aiReview_.provider = rc.provider;
    aiReview_.model = rc.model;
    ai_review_next();
}

void Editor::ai_review_abort(const std::string& why) {
    if (!why.empty()) notify(toolui::literal_text(why), 2);
    aiReview_.active = false;
}

void Editor::ai_review_next() {
    AiChat* chat = chat_.find(aiReview_.chatId);
    if (!chat) {
        ai_review_abort("The review stopped: its chat tab is gone.");
        return;
    }
    std::unique_ptr<AiRun> owned = ai_new_run(*chat);
    if (!owned) {  // every slot is taken (a chat started meanwhile) or the endpoint cannot start: ai_new_run said why
        ai_review_abort("");
        return;
    }
    const auto& personas = ai::review_personas(aiReview_.role);
    const int index = std::clamp(aiReview_.next, 0, static_cast<int>(personas.size()) - 1);
    const ai::ReviewPersona& persona = personas[static_cast<std::size_t>(index)];

    chat->conversation = {};  // every reviewer starts from nothing: no memory of the one before, nor of any other chat
    ChatItem user;
    user.kind = ChatItem::Kind::User;
    user.role = "review";  // marks the tab as a review's (ai_review_send does not post into it)
    user.text = std::string(aiReview_.kind == "art" ? "Art critique" : "Game review") + " " +
                std::to_string(index + 1) + " of " + std::to_string(aiReview_.count) + ": " + persona.name +
                (aiReview_.focus.empty() ? std::string() : "\nFocus: " + aiReview_.focus);
    chat->items.push_back(std::move(user));
    aiReview_.itemStart = chat->items.size();
    aiReview_.costBefore = chat->costUsd;
    chat->updated = static_cast<i64>(std::time(nullptr));
    chat->forceScroll = true;
    chat->run.clear();

    AiRun& run = *owned;
    run.role = aiReview_.role;
    run.extraSystem = ai::persona_prompt(persona, index, aiReview_.count);
    run.startedAt = static_cast<i64>(std::time(nullptr));
    run.reset_live(
        std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::steady_clock::now().time_since_epoch())
            .count());
    aiReview_.stopped = false;
    aiTouch_.begin(chat->id);  // no checkpoint: a reviewer changes nothing, so there is nothing to revert
    aiRuns_.push_back(std::move(owned));
    ai_launch(run, ai::review_task(aiReview_.role, aiReview_.focus), {});
}

void Editor::ai_review_tick() {
    if (!aiReview_.active) return;
    if (ai_chat_busy(aiReview_.chatId)) return;  // the reviewer is still working
    AiChat* chat = chat_.find(aiReview_.chatId);
    if (!chat) {
        ai_review_abort("The review stopped: its chat tab is gone.");
        return;
    }
    // The run is over (ai_drain_events ended it). Its last message at the top level is the report.
    std::string finalText;
    bool failed = false;
    for (std::size_t i = aiReview_.itemStart; i < chat->items.size(); ++i) {
        const ChatItem& it = chat->items[i];
        if (it.depth != 0) continue;
        if (it.kind == ChatItem::Kind::Error) failed = true;
        if (it.kind == ChatItem::Kind::Assistant) finalText = it.text;
    }
    const bool stopped = aiReview_.stopped;
    chat->conversation =
        {};  // the next message in this tab is a normal one, not a continuation of a reviewer's session
    if (stopped || failed || finalText.empty()) {
        const std::string why = stopped  ? "The review was stopped."
                                : failed ? "The reviewer failed: see its chat for the reason."
                                         : "The reviewer ended without a report.";
        ChatItem note;
        note.kind = ChatItem::Kind::Info;
        note.text = why + (aiReview_.next + 1 < aiReview_.count ? " The remaining reviewers were not started." : "");
        chat->items.push_back(std::move(note));
        chat_.save(*chat);
        ai_review_abort(why);
        reports_panel().reviews_changed();
        return;
    }

    const auto& personas = ai::review_personas(aiReview_.role);
    const int index = std::clamp(aiReview_.next, 0, static_cast<int>(personas.size()) - 1);
    const ai::ParsedReport parsed = ai::parse_review_report(finalText);
    ai::Review review;
    review.role = aiReview_.role;
    review.persona = personas[static_cast<std::size_t>(index)].name;
    review.provider = aiReview_.provider;
    review.model = aiReview_.model;
    review.focus = aiReview_.focus;
    review.text = parsed.text;
    review.summary = parsed.summary;
    review.score = parsed.score;
    review.subScores = parsed.subScores;
    review.pixelArt = parsed.pixelArt;
    review.costUsd = std::max(0.0, chat->costUsd - aiReview_.costBefore);
    auto saved = ai::save_review(projectDir_, review);
    if (saved) {
        review = *saved;
        aiReview_.savedIds.push_back(review.id);
    } else {
        notify(toolui::Text("editor.ai_review.say.theReviewCouldNotBe"_k, Json{{"error", saved.error().to_string()}}),
               2);
    }
    reports_panel().reviews_changed(saved ? review.id : std::string());
    ChatItem done;
    done.kind = ChatItem::Kind::Info;
    done.text = "review saved" + (saved ? ": " + review.id : std::string()) +
                (review.score >= 0 ? ", score " + score_text(review.score) + "/10" : ", no score given");
    chat->items.push_back(std::move(done));
    chat_.save(*chat);

    if (++aiReview_.next < aiReview_.count) {
        ai_review_next();
        return;
    }
    aiReview_.active = false;
    // The report, with its "Send to orchestrator" button; never over a message that is being written.
    const bool writing = !chat_.current().input.empty();
    if (!writing) open_reports("reviews");
    const bool art = aiReview_.kind == "art";
    notify(writing ? toolui::Text(art ? toolui::TextKey("editor.ai.say.artReadyRead"_k)
                                      : toolui::TextKey("editor.ai.say.gameReadyRead"_k))
                   : toolui::Text(art ? toolui::TextKey("editor.ai.say.artReady"_k)
                                      : toolui::TextKey("editor.ai.say.gameReady"_k)),
           0);
}

void Editor::ai_review_send(const ai::Review& review) {
    ai_sync_chats();
    ai_drain_events();
    if (aiReview_.active) {
        notify("editor.ai_review.say.theReviewIsStillRunning"_k, 1);
        return;
    }
    if (play_ != PlayState::Edit) {
        notify("editor.ai_review.say.stopTheGameFirstF52"_k, 1);
        return;
    }
    // The active chat when it is a conversation with the orchestrator (not a review's own tab), else a new one.
    const AiChat& cur = chat_.current();
    const bool isReviewTab = std::ranges::any_of(
        cur.items, [](const ChatItem& it) { return it.kind == ChatItem::Kind::User && it.role == "review"; });
    if (isReviewTab || cur.id == aiReview_.chatId) {
        chat_.add(static_cast<i64>(std::time(nullptr)));
    }
    close_review();
    ai_start(ai::review_as_message(review));
}

}  // namespace fa::editor
