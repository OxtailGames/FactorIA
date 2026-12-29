// Feedback sharing in the editor (docs/EDITOR.md, "Sharing feedback"): the consent dialog, File > Feedback Settings, the
// Send feedback window and the share column of the Engine Feedback panel. The client is fa/tooling/feedback_share.h; the rules
// the panel applies (which entries the window lists, the text it shows, what Send stores and queues) are feedback_share_model.h.
//
// THE SHARING MODE IS CHOSEN BY A PERSON, HERE AND ONLY HERE. share_choose_mode() is called by the consent dialog and by the
// radio buttons of Feedback Settings, both of which only a click can reach. No command, MCP tool, script or AI may set the mode
// (there is no command for it, and ai.review_feedback never touches it): do not add one.
#include <algorithm>
#include <sstream>

#include "app_dialogs.h"
#include "editor_internal.h"
#include "fa/core/strings.h"
#include "fa/platform/app.h"
#include "fa/tooling/feedback_check.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/layout.h"

namespace fa::editor {

using toolui::operator""_k;

namespace {

std::string removals_text(const std::vector<Removal>& removed) {
    std::string out;
    for (const Removal& r : removed) {
        if (!out.empty()) out += "; ";
        out += r.kind + " in " + r.field + " (\"" + r.text + "\")";
    }
    return out;
}

// The outbox as the Send window needs it: the ids of `file` that are queued (on their way) and those that wait for an answer.
SendOutbox outbox_of_file(const ShareEnv& env, const std::string& file) {
    SendOutbox out;
    for (const OutboxItem& it : load_outbox(env).items) {
        if (!share_same_path(it.file, file)) continue;
        (it.state == OutboxState::Waiting ? out.waiting : out.queued).insert(it.localId);
    }
    return out;
}

const Json* entry_in(const Json& doc, const std::string& id) {
    if (!doc.is_object() || !doc.contains("entries") || !doc["entries"].is_array()) return nullptr;
    for (const Json& e : doc["entries"])
        if (e.is_object() && e.value("id", std::string()) == id) return &e;
    return nullptr;
}

}  // namespace

// ------------------------------------------------------------------------------------------------------------ the mode

void Editor::share_choose_mode(ShareMode mode) {
    if (auto r = set_share_mode(ui_share_env(), mode); !r) {
        notify(r.error().to_string(), 2);
        return;
    }
    share_.mode = effective_share_mode(load_share_settings(share_env()), projectDir_);
    share_.consentOpen = false;
    share_.tickAt = -10;    // the next tick queues what the mode allows
    share_.flushAt = -100;  // ...and sends it at once
    share_.settingsPolled = -10;
    switch (mode) {
        case ShareMode::Always:
            notify(
                "Feedback sharing: always. Entries with a share text go to the engine developers as they are written.",
                0);
            break;
        case ShareMode::Ask:
            notify("Feedback sharing: you are asked before anything is sent (Send feedback in Help > Engine Feedback).",
                   0);
            break;
        case ShareMode::Never:
            // A batch whose request is already on its way cannot be called back; the next one is not made.
            notify(std::string("Feedback sharing is off. Nothing more leaves this computer.") +
                       (share_.flushRunning ? " A batch that is already being uploaded finishes." : ""),
                   0);
            break;
        default: break;
    }
    // Send feedback was pressed while the mode was unset: the window opens now that a person chose.
    const bool after = share_.sendAfterConsent;
    share_.sendAfterConsent = false;
    if (after && (mode == ShareMode::Always || mode == ShareMode::Ask)) open_send_window();
}

// This project's own choice (nullopt = follow the default). Like share_choose_mode, only a person's click gets here.
void Editor::share_choose_project_mode(std::optional<ShareMode> mode) {
    if (projectDir_.empty()) return;
    if (auto r = set_project_share_mode(ui_share_env(), projectDir_, mode); !r) {
        notify(r.error().to_string(), 2);
        return;
    }
    share_.mode = effective_share_mode(load_share_settings(share_env()), projectDir_);
    share_.tickAt = -10;
    share_.flushAt = -100;
    share_.settingsPolled = -10;
    const std::string name = fs::filename(projectDir_);
    const std::string running = share_.flushRunning ? " A batch that is already being uploaded finishes." : "";
    if (!mode) {
        std::string text = "Feedback sharing for " + name + " follows your default again.";
        // Removing the choice is not a yes: what waited for an answer while the project asked keeps waiting.
        const std::size_t waiting =
            engine_ ? share_waiting(share_env(), fs::join(projectDir_, engine_->project().feedbackFile)).size() : 0;
        if (waiting > 0 && share_.mode == ShareMode::Always)
            text += " " + std::to_string(waiting) + (waiting == 1 ? " entry still waits" : " entries still wait") +
                    " for your confirmation (Send feedback); " + (waiting == 1 ? "it is" : "they are") +
                    " not sent until you say yes.";
        else if (share_.mode == ShareMode::Never)
            text += " Nothing more leaves this computer." + running;
        notify(text, 0);
    } else if (*mode == ShareMode::Never)
        notify("Feedback sharing is off for " + name + ". Nothing more of this project leaves this computer." + running,
               0);
    else if (*mode == ShareMode::Ask)
        notify("Feedback sharing for " + name + ": you are asked before anything is sent.", 0);
    else
        notify("Feedback sharing for " + name + ": always.", 0);
    const bool after = share_.sendAfterConsent;
    share_.sendAfterConsent = false;
    if (after && (share_.mode == ShareMode::Always || share_.mode == ShareMode::Ask)) open_send_window();
}

// ---------------------------------------------------------------------------------------------------------------- threads

void Editor::share_start_flush(bool force, std::uint64_t session) {
    ShareUi& s = share_;
    if (s.flushRunning) return;
    if (s.flushThread.joinable()) s.flushThread.join();
    s.flushRunning = true;
    s.flushAt = time_;
    s.flushThread = std::thread([&s, env = share_env(), force, session] {
        const AppWakeOnExit wake("feedback send");
        FlushOptions o;
        o.force = force;
        o.oneBatch = false;
        o.timeoutSec = 15;
        const FlushResult r = share_flush(env, o);
        {
            std::lock_guard<std::mutex> lock(s.mu);
            s.flushMessage = r.message;
            s.flushSent = r.sent + r.merged;
            s.flushSession = session;
            s.flushNew = true;
        }
        s.flushRunning = false;
    });
}

// The engine developers' answers to the reports this installation sent: a rejection comes back as the entry's status and reason.
void Editor::share_start_verdicts(const std::string& feedbackFile) {
    ShareUi& s = share_;
    if (s.verdictRunning) return;
    if (s.verdictThread.joinable()) s.verdictThread.join();
    s.verdictRunning = true;
    s.verdictAt = time_;
    s.verdictThread = std::thread([&s, env = share_env(), feedbackFile] {
        const AppWakeOnExit wake("feedback verdicts");
        const VerdictResult r = share_sync_verdicts(env, feedbackFile, 15);
        {
            std::lock_guard<std::mutex> lock(s.mu);
            s.verdictResult = r;
            s.verdictNew = true;
        }
        s.verdictRunning = false;
    });
}

void Editor::share_start_sign_in() {
    ShareUi& s = share_;
    if (s.signInRunning) return;
    if (s.signInThread.joinable()) s.signInThread.join();
    {
        std::lock_guard<std::mutex> lock(s.mu);
        s.haveCode = false;
        s.signInError.clear();
        s.signedInAs.clear();
    }
    s.signInCancel = false;
    s.signInRunning = true;
    s.signInThread = std::thread([&s, env = share_env()] {
        const AppWakeOnExit wake("sign in");
        auto r = github_sign_in(
            env,
            [&s](const DeviceCode& c) {
                std::lock_guard<std::mutex> lock(s.mu);
                s.code = c;
                s.haveCode = true;
                app_wake("sign in");
            },
            [&s] { return s.signInCancel.load(); });
        {
            std::lock_guard<std::mutex> lock(s.mu);
            if (r)
                s.signedInAs = r->login.empty() ? std::string("GitHub") : r->login;
            else if (!s.signInCancel)
                s.signInError = r.error().to_string();
            s.haveCode = false;
        }
        s.signInRunning = false;
    });
}

// The AI check of the texts of the Send window: ai.review_feedback with a candidate `share`, one entry after the other on one thread.
// The command is the real one, registered on a copy of the engine's command list whose handlers are never called (the review only
// reads the names and summaries). Given a text it reads the feedback file and calls the model and writes nothing, and it never sets
// the sharing mode or sends anything. With no model configured the first answer is `no_model` and the rest is skipped.
void Editor::share_start_ai_checks() {
    ShareUi& s = share_;
    if (s.aiRunning || !s.sendAiStart) return;
    s.sendAiStart = false;
    std::vector<ShareUi::AiJob> jobs;
    jobs.swap(s.aiJobs);
    jobs.erase(
        std::remove_if(jobs.begin(), jobs.end(), [&](const ShareUi::AiJob& j) { return j.session != s.sendSession; }),
        jobs.end());
    if (jobs.empty()) return;
    if (s.aiThread.joinable()) s.aiThread.join();
    auto reg = std::make_shared<CommandRegistry>();
    for (const CommandInfo* ci : engine_->commands().list()) {
        if (ci->name.rfind("ai.", 0) == 0) continue;
        reg->add(*ci, [](const Json&) -> Json {
            throw CommandError("unavailable", "this command is not available inside the feedback review", "");
        });
    }
    ai::AiCommandOptions ao;
    ao.loadConfig = [this]() -> Result<ai::AiConfig> {
        std::lock_guard<std::mutex> lock(aiMu_);
        return aiConfig_.providers.empty() ? ai::default_config() : aiConfig_;
    };
    ao.projectDir = [dir = projectDir_] { return dir; };
    // The same hooks as the AI panel's run: ai.settings.get/set read and write the ai.json the editor loaded, and the editor is told when
    // a command changed a file, so the AI pages of Settings do not keep showing (and later saving over) the old values.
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
    ai::register_ai_commands(*reg, ao);
    s.aiRunning = true;
    s.aiThread = std::thread([&s, reg, jobs] {
        const AppWakeOnExit wake("feedback check");
        for (const ShareUi::AiJob& job : jobs) {
            if (s.sendLive.load() != job.session) break;  // the window was closed: nobody wants the rest
            const CommandResult res =
                reg->call("ai.review_feedback", Json::object({{"id", job.id}, {"share", job.text.to_json()}}));
            const bool noModel = !res.ok && res.error.value("code", std::string()) == "no_model";
            {
                std::lock_guard<std::mutex> lock(s.mu);
                ShareUi::AiDone d;
                d.session = job.session;
                d.id = job.id;
                d.result = res.ok
                               ? res.result
                               : Json::object({{"error", res.error.value("message", std::string("the check failed"))},
                                               {"hint", res.error.value("hint", std::string())},
                                               {"code", res.error.value("code", std::string())}});
                s.aiDone.push_back(std::move(d));
            }
            if (noModel) break;  // no AI is set up: every other row would say the same
        }
        s.aiRunning = false;
    });
}

// ------------------------------------------------------------------------------------------------------------------ tick

namespace {
// The send window's view of an AI answer, applied to its row. Returns false when the answer says there is no model.
bool apply_ai_answer(ShareUi::SendRowUi& r, const Json& answer, const EngineNames& names, const ProjectNames& project) {
    if (answer.contains("error")) {
        if (answer.value("code", std::string()) == "no_model") return false;
        r.review = ShareUi::SendReview::Error;
        r.reviewNote = "The AI check could not run: " + answer.value("error", std::string()) + " " +
                       answer.value("hint", std::string());
        return true;
    }
    if (!answer.value("pass", false)) {
        r.review = ShareUi::SendReview::Failed;
        r.checked = false;
        std::string note;
        if (answer.contains("reasons") && answer["reasons"].is_array())
            for (const Json& why : answer["reasons"])
                if (why.is_string()) note += (note.empty() ? "" : " ") + why.get<std::string>();
        const std::string fix = answer.value("fix", std::string());
        r.reviewNote = "The AI check did not pass: " + note + (fix.empty() ? "" : " How to fix it: " + fix);
        return true;
    }
    r.review = ShareUi::SendReview::Passed;
    r.reviewPassed = true;
    r.reviewNote = "Checked by AI.";
    if (answer.value("rewritten", false) && answer.contains("share") && answer["share"].is_object()) {
        std::string problem;
        const ShareFields rewritten = ShareFields::from_entry(Json::object({{"share", answer["share"]}}));
        if (!(rewritten == r.row.fields)) {
            if (set_send_text(r.row, r.entry, rewritten, names, project, problem)) {
                r.rewritten = true;
                r.reviewNote = "Checked by AI: the text was rewritten in engine terms.";
            } else {
                r.reviewNote =
                    "Checked by AI. Its rewrite could not be used (" + problem + "), so the text is as it was.";
            }
        }
    }
    return true;
}
}  // namespace

void Editor::feedback_share_tick() {
    ShareUi& s = share_;
    std::vector<ShareUi::AiDone> answers;
    bool flushNewHere = false, flushForWindow = false, flushBusy = false;
    int flushSent = 0;
    std::string flushMessage;
    VerdictResult verdicts;
    bool verdictsNew = false, signedIn = false;
    {  // what the threads handed over
        std::lock_guard<std::mutex> lock(s.mu);
        if (s.flushNew) {
            s.flushNew = false;
            flushNewHere = true;
            flushSent = s.flushSent;
            flushMessage = s.flushMessage;
            // The window that asked for this flush is still the one showing: it reports the outcome row by row.
            flushForWindow = s.flushSession != 0 && s.flushSession == s.sendSession && s.sendOpen &&
                             s.sendPhase == ShareUi::SendPhase::Sending;
        }
        flushBusy = s.flushNew;
        if (!s.signedInAs.empty()) {
            signedIn = true;
            s.settingsMessage = "Signed in as " + s.signedInAs + ".";
            s.signedInAs.clear();
            s.settingsPolled = -10;
        }
        answers.swap(s.aiDone);
        if (s.verdictNew) {
            s.verdictNew = false;
            verdictsNew = true;
            verdicts = s.verdictResult;
        }
    }
    if (verdictsNew && (verdicts.declined > 0 || verdicts.restored > 0)) {
        if (verdicts.declined > 0)
            notify(std::to_string(verdicts.declined) +
                       (verdicts.declined == 1 ? " feedback entry was" : " feedback entries were") +
                       " rejected by the engine developers. Tick \"closed\" in Engine Feedback to read why.",
                   1);
        if (verdicts.restored > 0)
            notify(std::to_string(verdicts.restored) +
                       (verdicts.restored == 1 ? " rejected feedback entry is" : " rejected feedback entries are") +
                       " open again: the engine developers took the rejection back.",
                   0);
        feedbackMtime_ = INT64_MIN;
        feedbackPolled_ = -10;
        s.docStamp = INT64_MIN;
    }
    if (flushNewHere) {
        if (flushSent > 0 && !flushForWindow)
            notify("Shared " + std::to_string(flushSent) + (flushSent == 1 ? " feedback entry" : " feedback entries") +
                       " with the engine developers. Thank you.",
                   0);
        s.settingsPolled = -10;
        feedbackMtime_ = INT64_MIN;  // `shared` was written into the file
        feedbackPolled_ = -10;
        if (flushForWindow) send_window_finished(flushSent, flushMessage);
    }
    if (!answers.empty()) {
        const EngineNames names = collect_engine_names(&engine_->commands());
        const ProjectNames project = collect_project_names(projectDir_);
        for (const ShareUi::AiDone& d : answers) {
            if (d.session != s.sendSession || !s.sendOpen || s.sendPhase != ShareUi::SendPhase::Choose)
                continue;  // not this window's
            for (ShareUi::SendRowUi& r : s.sendRows) {
                if (r.row.id != d.id) continue;
                if (!apply_ai_answer(r, d.result, names, project)) {
                    s.sendAiAvailable = false;  // no AI is set up: the rows are shown as they are
                    for (ShareUi::SendRowUi& other : s.sendRows)
                        if (other.review == ShareUi::SendReview::Queued) other.review = ShareUi::SendReview::None;
                }
                break;
            }
        }
    }
    if ((flushNewHere || signedIn) && shell_) {
        s.settingsPolled = -10;  // the Feedback page of Settings reads again
        shell_->ui().invalidate();
    }
    share_start_ai_checks();
    if (s.sendFlushWanted && !s.flushRunning && !flushBusy) {
        s.sendFlushWanted = false;
        share_start_flush(true, s.sendFlushSession);
    }
    // A retry that is due does not wait for the next look at the files: its frame may come sooner than a second after one.
    const bool retryDue = s.queueRetryAt > 0 && time_ >= s.queueRetryAt;
    if (!files_due(s.tickAt, s.tickSeen, 1.0) && !retryDue) return;
    if (retryDue) {
        s.queueRetryAt = 0;
        s.tickAt = time_;
        s.docStamp = INT64_MIN;  // the file did not change: read it again, or there is nothing to queue
    }
    const ShareKeyCacheScope folderFacts(
        s.folderCache);                   // the per-item stat calls of the outbox are not repeated every second
    const ShareEnv env = ui_share_env();  // a busy lock is waited for 0.3 s at most: the tick tries again in a second
    const ShareSettings settings = load_share_settings(env);
    s.mode = effective_share_mode(settings, projectDir_);  // this project's own choice, else the default
    s.sharingAvailable = !share_endpoint(env, settings).empty();
    const bool haveProject = engine_ && !projectDir_.empty();

    std::string file;
    Json doc;
    bool docLoaded = false;
    if (haveProject) {
        file = fs::join(projectDir_, engine_->project().feedbackFile);
        const bool exists = fs::exists(engine_->project().feedbackFile);
        std::int64_t stamp = exists ? fs::modified_time(engine_->project().feedbackFile) : 0;
        // A file's time moves in steps (about 15 ms on Windows): a write right after the read can keep the time the read saw,
        // so after a change the file is read once more on the next tick, whatever its time says.
        if (file != s.docFile || stamp != s.docStamp || s.mode != s.checkedMode || s.docRecheck) {
            s.docRecheck = file != s.docFile || stamp != s.docStamp || s.mode != s.checkedMode;
            s.docFile = file;
            s.docStamp = stamp;
            s.entryCount = 0;
            if (exists) {
                if (auto r = load_feedback(file); r && r->contains("entries") && (*r)["entries"].is_array()) {
                    doc = *r;
                    // An open entry that says the engine lacks something it has (the check before filing, run again here for the
                    // ones written without it) is rejected with the reason; a person can reopen it, and then it stays open.
                    if (auto rejected = reject_claimed_feedback_file(file, &engine_->commands());
                        rejected && !rejected->empty()) {
                        if (auto again = load_feedback(file);
                            again && again->contains("entries") && (*again)["entries"].is_array())
                            doc = *again;
                        std::string ids;
                        for (const std::string& id : *rejected) ids += (ids.empty() ? "" : ", ") + id;
                        notify("Rejected " + ids + ": the engine already has what " +
                                   std::string(rejected->size() == 1 ? "it says" : "they say") +
                                   " is missing. The reason is in Help > Engine Feedback (tick \"closed\").",
                               1);
                        feedbackMtime_ = INT64_MIN;
                        feedbackPolled_ = -10;
                    }
                    // Entries that are not open (fixed in the engine, won't fix, duplicate) go to the archive file next to this
                    // one as soon as they are seen: the panel and the Send window only deal with what is open.
                    bool anyClosed = false;
                    for (const Json& e : doc["entries"])
                        if (e.value("status", std::string("open")) != "open") anyClosed = true;
                    if (anyClosed) {
                        const ShareWaitCap shortWait(
                            ui_lock_wait_sec());  // the UI thread does not wait seconds for a lock another program holds
                        if (auto moved = archive_closed_feedback_file(file); moved && moved->moved > 0) {
                            if (auto again = load_feedback(file);
                                again && again->contains("entries") && (*again)["entries"].is_array())
                                doc = *again;
                            stamp = fs::modified_time(engine_->project().feedbackFile);
                            s.docStamp = stamp;
                            feedbackMtime_ = INT64_MIN;
                            feedbackPolled_ = -10;
                        }
                    }
                    docLoaded = true;
                    s.entryCount = int(doc["entries"].size());
                }
            }
        }
    } else {
        s.docFile.clear();
        s.entryCount = 0;
    }
    s.checkedMode = s.mode;
    if (s.mode != ShareMode::Unset && s.consentOpen) {  // answered somewhere else (the terminal)
        s.consentOpen = false;
        const bool after = s.sendAfterConsent;
        s.sendAfterConsent = false;
        if (after && (s.mode == ShareMode::Always || s.mode == ShareMode::Ask)) open_send_window();
    }

    // First time: a project with feedback entries and no answer yet. Where sharing is not available nothing could be sent, so
    // nothing is asked either (File > Feedback Settings says why).
    if (s.mode == ShareMode::Unset && s.entryCount > 0 && !s.consentLater && !s.consentOpen && docLoaded &&
        s.sharingAvailable) {
        s.consentOpen = true;
        share_fill_consent_preview(file, doc);
    }

    // always / ask: the entries with a share text and no answer yet go to the outbox (a rejection is written back with its reason).
    // An entry without a share text waits for Send feedback, which makes the text and asks.
    if (docLoaded && (s.mode == ShareMode::Always || s.mode == ShareMode::Ask)) {
        const std::vector<std::string> ids = entries_to_queue(doc);
        if (!ids.empty() && time_ >= s.queueRetryAt) {
            const EngineNames engine = collect_engine_names(&engine_->commands());
            auto q = share_queue(env, file, projectDir_, engine, ids);
            if (q) {
                s.queueError.clear();
                s.queueRetryAt = 0;
                if (q->rejected > 0)
                    notify(std::to_string(q->rejected) + (q->rejected == 1 ? " share text was" : " share texts were") +
                               " not accepted by the sanitizer. Help > Engine Feedback says why.",
                           1);
                feedbackMtime_ = INT64_MIN;
                feedbackPolled_ = -10;
            } else {
                // The lock was busy (or a file could not be written): nothing was changed. A busy lock costs the UI thread up to
                // 0.3 s, so it is not asked again every second; the person is told once per message, and again every two minutes
                // while it lasts.
                s.queueRetryAt = time_ + 10.0;
                if (s.queueError != q.error().message || time_ - s.queueErrorAt > 120.0) {
                    s.queueError = q.error().message;
                    s.queueErrorAt = time_;
                    notify("Feedback entries could not be queued for sharing yet: " + q.error().to_string(), 1);
                }
            }
        }
    }

    // ask (and always, for entries that were queued before it): the entries that wait for the person's answer (the Send feedback
    // window lists them). `always` never answers yes for an item that waits.
    if (s.mode == ShareMode::Ask || s.mode == ShareMode::Always) {
        s.waiting = file.empty() ? std::vector<OutboxItem>{} : share_waiting(env, file);  // this project's entries only
        int fresh = 0;
        for (const OutboxItem& it : s.waiting)
            if (s.notified.insert(it.key).second) ++fresh;
        if (fresh > 0 && !s.sendOpen) {
            notify_action(
                std::to_string(s.waiting.size()) +
                    (s.waiting.size() == 1 ? " feedback entry waits" : " feedback entries wait") +
                    " for your answer before anything is sent.",
                "Review", [this] { open_send_window(); }, "share:notify");
        }
    } else {
        s.waiting.clear();
    }

    // always / ask: send what is due (the confirmed ones, in ask mode), at most one flush every few seconds.
    if ((s.mode == ShareMode::Always || s.mode == ShareMode::Ask) && !s.flushRunning && time_ - s.flushAt > 5.0 &&
        share_has_due(env))
        share_start_flush(false);

    // always / ask: what the engine developers decided about the reports already sent (a rejection comes back with its reason),
    // asked at the start and about every half hour, only when this project has a feedback file.
    if (haveProject && (s.mode == ShareMode::Always || s.mode == ShareMode::Ask) && s.sharingAvailable &&
        !s.verdictRunning && !s.flushRunning && time_ - s.verdictAt > 1800.0 &&
        fs::exists(engine_->project().feedbackFile))
        share_start_verdicts(file);
    // What waits for a time of its own (a retry, the outbox's next attempt, the next look for verdicts) needs a frame
    // now and then; a file that is read once more, one soon.
    if (s.docRecheck) wake_in(1.0, "feedback");
    if (s.queueRetryAt > time_)
        wake_in(s.queueRetryAt - time_, "feedback retry");
    else
        cancel_wake("feedback retry");
    if (haveProject && (s.mode == ShareMode::Always || s.mode == ShareMode::Ask)) wake_in(60.0, "feedback");
}

// What the consent dialog previews: the next report as the server would receive it, for the entries the Send feedback window would list.
void Editor::share_fill_consent_preview(const std::string& file, const Json& doc) {
    ShareUi& s = share_;
    s.consentPreview.clear();
    s.consentEntries = 0;
    if (!engine_) return;
    const EngineNames engine = collect_engine_names(&engine_->commands());
    const ProjectNames project = collect_project_names(projectDir_);
    std::vector<Json> sent;
    for (const SendRow& row : plan_send(doc, outbox_of_file(share_env(), file), engine, project))
        if (row.canSend) sent.push_back(row.sent);
    if (sent.empty()) return;
    s.consentEntries = int(sent.size());
    s.consentPreview = build_share_payload(share_env(), sent).dump(2);
}

// ------------------------------------------------------------------------------------------------------- consent dialog

bool Editor::declare_share_consent() {
    ShareUi& s = share_;
    if (!s.consentOpen) return false;
    toolui::Ui& ui = shell_->ui();
    toolui::DialogProps ask;
    ask.title = "editor.app.share.title"_k;
    ask.message = "editor.app.share.intro"_k;
    ask.buttons = {
        {.key = "later", .name = "editor.app.share.later"_k, .cancel = true, .tooltip = "editor.app.share.laterTip"_k},
        {.key = "never", .name = "editor.app.share.neverButton"_k, .tooltip = "editor.app.share.neverTip"_k},
        {.key = "ask", .name = "editor.app.share.ask"_k, .tooltip = "editor.app.share.askTip"_k},
        {.key = "always", .name = "editor.app.share.always"_k, .tooltip = "editor.app.share.alwaysTip"_k}};
    ask.layout.width = 720.0f;
    toolui::DialogResult answer = toolui::dialog_begin(ui, "editor/share-consent", ask);
    dialog_line(ui, "sent-title", "editor.app.share.sentTitle"_k, toolui::ColorRole::Text, true);
    dialog_line(ui, "sent", "editor.app.share.sent"_k);
    dialog_line(ui, "never-title", "editor.app.share.neverTitle"_k, toolui::ColorRole::Text, true);
    dialog_line(ui, "never", "editor.app.share.never"_k);
    if (s.consentPreview.empty()) {
        dialog_line(ui, "no-preview", "editor.app.share.noPreview"_k, toolui::ColorRole::TextDim);
    } else {
        dialog_line(ui, "preview-of",
                    toolui::Text("editor.app.share.preview"_k, Json::object({{"count", s.consentEntries}})));
        toolui::ScrollAreaProps area;
        area.name = "editor.app.share.previewName"_k;
        area.focusable = true;
        area.layout.height = 180.0f;
        area.layout.shrink = 0.0f;
        name_node("share:consent:preview", toolui::scroll_area_begin(ui, "preview", area).node);
        dialog_line(ui, "text", toolui::literal_text(s.consentPreview), toolui::ColorRole::TextDim);
        toolui::scroll_area_end(ui);
    }
    dialog_line(ui, "change", "editor.app.share.change"_k, toolui::ColorRole::TextDim);
    toolui::dialog_end(ui, ask, answer);
    name_buttons(answer, {{"share:consent:always", "always"},
                          {"share:consent:ask", "ask"},
                          {"share:consent:never", "never"},
                          {"share:consent:later", "later"}});
    if (answer.chosen.empty()) return true;
    if (answer.chosen == "always") {
        share_choose_mode(ShareMode::Always);
    } else if (answer.chosen == "ask") {
        share_choose_mode(ShareMode::Ask);
    } else if (answer.chosen == "never") {
        share_choose_mode(ShareMode::Never);
    } else {
        s.consentLater = true;
        s.consentOpen = false;
    }
    if (!s.consentOpen) s.sendAfterConsent = false;  // Decide later: no Send window
    ui.invalidate();
    return true;
}

// ------------------------------------------------------------------------------------------------- the Send feedback window

// The button of the panel (and the notification of the ask mode): by the mode it opens the window, asks for consent first, or says why not.
void Editor::open_send_window() {
    ShareUi& s = share_;
    if (!engine_ || projectDir_.empty()) return;
    const ShareEnv env = ui_share_env();
    const ShareSettings settings = load_share_settings(env);
    s.mode = effective_share_mode(settings, projectDir_);  // this project's own choice, else the default
    s.sharingAvailable = !share_endpoint(env, settings).empty();
    if (!s.sharingAvailable) {
        notify(share_unavailable_message(), 1);
        return;
    }
    if (s.mode == ShareMode::Never) {
        notify("Sharing is off. Turn it on in File > Feedback Settings to send feedback.", 1);
        return;
    }
    if (s.mode == ShareMode::Unset) {  // a person decides first: the consent dialog, then the window
        s.sendAfterConsent = true;
        s.consentLater = false;
        s.consentOpen = true;
        const std::string file = fs::join(projectDir_, engine_->project().feedbackFile);
        Json doc;
        if (auto r = load_feedback(file); r) doc = *r;
        share_fill_consent_preview(file, doc);
        return;
    }
    if (s.sendOpen && s.sendPhase == ShareUi::SendPhase::Choose) {  // already showing: keep the person's checks
        return;
    }
    build_send_window();
}

void Editor::build_send_window() {
    ShareUi& s = share_;
    const ShareEnv env = ui_share_env();
    const std::string file = fs::join(projectDir_, engine_->project().feedbackFile);
    auto loaded = load_feedback(file);
    if (!loaded.ok()) {
        notify(loaded.error().to_string(), 2);
        return;
    }
    const EngineNames names = collect_engine_names(&engine_->commands());
    const ProjectNames project = collect_project_names(projectDir_);
    s.sendLive = 0;  // anything still running for the window that was showing is not wanted any more
    s.sendSession++;
    s.sendLive = s.sendSession;
    {
        std::lock_guard<std::mutex> lock(s.mu);
        s.aiDone.clear();
    }
    s.sendFile = file;
    s.sendRows.clear();
    s.aiJobs.clear();
    s.sendPhase = ShareUi::SendPhase::Choose;
    s.sendMessage.clear();
    s.sendFlushWanted = false;
    s.sendAiAvailable = true;
    for (SendRow& row : plan_send(*loaded, outbox_of_file(env, file), names, project)) {
        ShareUi::SendRowUi r;
        if (const Json* e = entry_in(*loaded, row.id)) r.entry = *e;
        r.checked = row.checked;
        r.row = std::move(row);
        // The AI check of a text that is going out and was not checked before (an entry marked reviewed already was).
        if (r.checked && r.row.canSend && !r.row.reviewed) {
            r.review = ShareUi::SendReview::Queued;
            s.aiJobs.push_back({s.sendSession, r.row.id, r.row.fields});
        }
        s.sendRows.push_back(std::move(r));
    }
    s.sendAiStart = !s.aiJobs.empty();
    s.sendOpen = true;
}

// Send: the checked rows are stored and queued, the others are left out; then the outbox is flushed and the rows show the outcome.
void Editor::send_window_apply() {
    ShareUi& s = share_;
    std::vector<SendChoice> choices;
    // A row that cannot be sent has no text to leave out: it is not part of the choice and stays as it is.
    for (const ShareUi::SendRowUi& r : s.sendRows)
        if (r.row.canSend) choices.push_back({r.row.id, r.checked, r.row.fields, r.reviewPassed});
    const EngineNames names = collect_engine_names(&engine_->commands());
    const SendApplied applied = apply_send(ui_share_env(), s.sendFile, projectDir_, names, choices);
    feedbackMtime_ = INT64_MIN;
    feedbackPolled_ = -10;
    s.tickAt = -10;
    if (!applied.error.empty()) {
        s.sendMessage = applied.error;
        return;
    }
    int queued = 0;
    for (ShareUi::SendRowUi& r : s.sendRows) {
        for (const SendRowResult& res : applied.rows) {
            if (res.id != r.row.id) continue;
            r.resultKind = res.status;
            if (res.status == "queued") {
                r.result = "sending...";
                ++queued;
            } else if (res.status == "rejected") {
                r.result = "Not sent: " + res.message;
            } else if (res.status == "failed") {
                r.result = "Not sent: " + res.message;
            } else {
                r.result = "Left out. It is offered again, unchecked, the next time.";
            }
        }
    }
    if (queued > 0) {
        s.sendPhase = ShareUi::SendPhase::Sending;
        s.sendFlushWanted = true;
        s.sendFlushSession = s.sendSession;
        s.sendMessage = "Sending...";
    } else {
        s.sendPhase = ShareUi::SendPhase::Done;
        s.sendMessage = "Nothing was sent.";
    }
}

// The flush Send asked for is over: what each queued row became is read from the feedback file.
void Editor::send_window_finished(int sent, const std::string& message) {
    ShareUi& s = share_;
    Json doc;
    if (auto r = load_feedback(s.sendFile); r) doc = *r;
    int ok = 0, left = 0;
    for (ShareUi::SendRowUi& r : s.sendRows) {
        if (r.resultKind != "queued") continue;
        const Json* e = entry_in(doc, r.row.id);
        const std::string status = e && e->contains("shared") && (*e)["shared"].is_object()
                                       ? (*e)["shared"].value("status", std::string())
                                       : std::string();
        const std::string reason = e && e->contains("shared") && (*e)["shared"].is_object()
                                       ? (*e)["shared"].value("reason", std::string())
                                       : std::string();
        if (status == "sent") {
            r.resultKind = "sent";
            r.result = "Sent. Thank you.";
            ++ok;
        } else if (status == "rejected") {
            r.resultKind = "rejected";
            r.result = "The server did not accept it: " + reason;
        } else {
            r.resultKind = "waiting";
            r.result = "Not sent yet" + (message.empty() ? std::string() : ": " + message) +
                       ". It stays in the outbox and goes when the server answers.";
            ++left;
        }
    }
    s.sendPhase = ShareUi::SendPhase::Done;
    s.sendMessage = ok > 0 ? "Sent " + std::to_string(ok) + (ok == 1 ? " entry" : " entries") +
                                 " to the engine developers." +
                                 (left > 0 ? " " + std::to_string(left) + " could not be sent yet." : std::string())
                           : (left > 0 ? "Nothing could be sent yet." : "Nothing was sent.");
    (void)sent;
}

bool Editor::declare_send_window() {
    ShareUi& s = share_;
    if (!s.sendOpen) {
        if (s.sendLive.load() != 0) s.sendLive = 0;
        return false;
    }
    toolui::Ui& ui = shell_->ui();
    const bool choosing = s.sendPhase == ShareUi::SendPhase::Choose;
    const toolui::DialogButton out =
        choosing ? toolui::DialogButton{.key = "cancel",
                                        .name = "editor.app.cancel"_k,
                                        .cancel = true,
                                        .tooltip = "editor.app.send.cancelTip"_k}
                 : toolui::DialogButton{.key = "close", .name = "editor.app.close"_k, .cancel = true};
    toolui::DialogProps ask;
    ask.title = "editor.app.send.title"_k;
    ask.buttons = {out};
    ask.layout.width = 760.0f;
    toolui::DialogResult answer = toolui::dialog_begin(ui, "editor/send-feedback", ask);
    if (s.sendRows.empty()) {
        name_node("send:empty", dialog_line(ui, "empty", "editor.app.send.empty"_k, toolui::ColorRole::TextDim));
    } else if (choosing) {
        dialog_line(ui, "intro", "editor.app.send.intro"_k);
    }
    int checkedCount = 0;
    bool checking = false;
    for (ShareUi::SendRowUi& r : s.sendRows) {
        send_window_row(r, choosing);
        if (r.checked && r.row.canSend) {
            ++checkedCount;
            if (r.review == ShareUi::SendReview::Queued) checking = true;
        }
    }
    if (!s.sendMessage.empty()) name_node("send:message", dialog_line(ui, "message", toolui::literal_text(s.sendMessage)));
    if (s.sendPhase == ShareUi::SendPhase::Sending)
        dialog_line(ui, "sending", "editor.app.send.sending"_k, toolui::ColorRole::TextDim);
    const bool canSend = checkedCount > 0 && !checking;
    if (choosing) {
        toolui::DialogButton send{.key = "send", .name = "editor.app.send.send"_k, .enabled = canSend};
        if (!canSend) send.reason = checking ? "editor.app.send.waitTip"_k : "editor.app.send.noneTip"_k;
        ask.buttons.push_back(send);
    }
    toolui::dialog_end(ui, ask, answer);
    if (choosing)
        name_buttons(answer, {{"send:ok", "send"}, {"send:cancel", "cancel"}});
    else
        name_buttons(answer, {{"send:close", "close"}});
    if (answer.chosen.empty()) return true;
    if (answer.chosen == "send") {
        send_window_apply();
    } else {
        s.sendOpen = false;
        s.sendLive = 0;
    }
    ui.invalidate();
    return true;
}

// One entry of the Send feedback window: its box, what would leave this computer and what became of it.
void Editor::send_window_row(ShareUi::SendRowUi& r, bool choosing) {
    toolui::Ui& ui = shell_->ui();
    const bool usable = r.row.canSend;
    const std::string& id = r.row.id;
    if (!usable) r.checked = false;
    toolui::NodeDesc box;
    box.role = toolui::Role::Group;
    box.name = toolui::literal_text(id);
    box.layout.direction = toolui::Direction::Column;
    box.layout.gap = toolui::Space::X4;
    box.layout.paddingX = box.layout.paddingY = toolui::Space::X8;
    box.layout.shrink = 0.0f;
    box.decor.skin = toolui::Skin::Row;
    ui.open(id, box);
    open_row(ui, "head", true);
    const std::string title = usable ? r.row.fields.title : r.entry.value("title", std::string());
    toolui::CheckboxProps tick;
    tick.name = "editor.app.send.include"_k;
    tick.hideName = true;
    tick.value = r.checked ? toolui::CheckState::On : toolui::CheckState::Off;
    tick.enabled = usable && choosing;
    const toolui::CheckResult ticked = toolui::checkbox(ui, "send", tick);
    name_node("send:check:" + id, ticked.node);
    if (ticked.changed) r.checked = ticked.checked;
    name_node("send:title:" + id, dialog_line(ui, "title", toolui::literal_text(title), toolui::ColorRole::Text, true));
    dialog_line(ui, "meta",
                toolui::Text(r.row.resend ? "editor.app.send.metaAgain"_k : "editor.app.send.meta"_k,
                             Json::object({{"id", id}, {"category", r.row.category}, {"severity", r.row.severity}})),
                toolui::ColorRole::TextDim);
    ui.close();  // head
    if (!usable) {
        name_node("send:problem:" + id,
                  dialog_line(ui, "problem",
                              toolui::Text("editor.app.send.problem"_k, Json::object({{"why", r.row.problem}})),
                              toolui::ColorRole::Danger));
    } else {
        auto field = [&](const char* key, const toolui::Text& label, const std::string& text) {
            if (text.empty()) return toolui::kNoNode;
            dialog_line(ui, std::string(key) + "-name", label, toolui::ColorRole::TextDim);
            return dialog_line(ui, key, toolui::literal_text(text));
        };
        name_node("send:text:" + id, field("missing", "editor.app.send.missing"_k, r.row.fields.missing));
        field("suggestion", "editor.app.send.suggestion"_k, r.row.fields.suggestion);
        field("workaround", "editor.app.send.workaround"_k, r.row.fields.workaround);
        if (!r.row.removed.empty())
            dialog_line(ui, "removed",
                        toolui::Text("editor.app.send.removed"_k,
                                     Json::object({{"what", removals_text(r.row.removed)}})),
                        toolui::ColorRole::TextDim);
    }
    if (!r.row.note.empty()) dialog_line(ui, "note", toolui::literal_text(r.row.note), toolui::ColorRole::TextDim);
    if (r.review == ShareUi::SendReview::Queued) {
        name_node("send:reviewing:" + id,
                  dialog_line(ui, "reviewing", "editor.app.send.checking"_k, toolui::ColorRole::TextDim));
    } else if (!r.reviewNote.empty()) {
        const toolui::ColorRole ink = r.review == ShareUi::SendReview::Passed   ? toolui::ColorRole::Ok
                                      : r.review == ShareUi::SendReview::Failed ? toolui::ColorRole::Danger
                                                                                : toolui::ColorRole::Text;
        name_node("send:review:" + id, dialog_line(ui, "review", toolui::literal_text(r.reviewNote), ink));
    }
    if (!r.result.empty()) {
        const toolui::ColorRole ink = r.resultKind == "sent" ? toolui::ColorRole::Ok
                                      : r.resultKind == "queued" || r.resultKind == "waiting" || r.resultKind == "skipped"
                                          ? toolui::ColorRole::Text
                                          : toolui::ColorRole::Danger;
        name_node("send:result:" + id, dialog_line(ui, "result", toolui::literal_text(r.result), ink));
    }
    ui.close();  // the entry
}

// ---------------------------------------------------------------------------------------------------- panel: share column

}  // namespace fa::editor
