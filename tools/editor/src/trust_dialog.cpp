// Project trust in the editor: the modal "This project wants to run code on your computer" and File > Project Trust...
// (fa/tooling/project_trust.h, docs/editor/EDITOR_SETUP.md "Project trust"). Only a person at the editor can grant: the buttons call
// grant_project_trust, which no command does.
#include <algorithm>
#include <exception>
#include <filesystem>

#include "editor_internal.h"
#include "trust_prompt_state.h"
#include "fa/platform/app.h"

namespace fa::editor {

namespace {

std::string capabilities_text(const TrustItem& it) {
    std::string out;
    for (const std::string& c : it.declaredCapabilities) out += (out.empty() ? "" : ", ") + c;
    return out;
}

std::string imported_by_text(const TrustItem& it) {
    std::string out;
    for (std::size_t i = 0; i < it.importedBy.size() && i < 3; ++i) out += (i ? ", " : "") + it.importedBy[i];
    if (it.importedBy.size() > 3) out += " and " + std::to_string(it.importedBy.size() - 3) + " more";
    return out;
}

}  // namespace

std::string Editor::trust_prompt_folder() const {
    // Next to the trust record itself (project-trust.json: the folder of ai-trust.json, FACTORIA_AI_CONFIG's or the
    // user settings folder; the autotest points the record at its output folder), so both live and are cleaned up in
    // one place. "" when that folder is not an absolute path or is inside the open project (trust_prompt_folder_for).
    return trust_prompt_folder_for(project_trust_file(), projectDir_);
}

bool Editor::trust_prompt_is_dismissed() const {
    return trust_prompt_dismissed(trust_prompt_folder(), trust_.projectKey, trustId_);
}

void Editor::trust_prompt_remember(bool dismissed) {
    if (trust_.projectKey.empty()) return;
    if (!dismissed && trust_prompt_folder().empty()) return;  // no folder: no answer kept there to forget
    auto r = trust_prompt_set_dismissed(trust_prompt_folder(), trust_.projectKey, trustId_, dismissed);
    if (!r) FA_WARN("editor", "could not remember the answer of the trust question: {}", r.error().to_string());
}

void Editor::trust_check_after_boot() {
    trust_ = ProjectTrustStatus{};  // nothing is known of the new project until its check is done
    trustError_.clear();
    trustHasId_ = trustCheckFailed_ = false;
    trustId_.clear();
    trustShown_ = trustAsked_ = false;
    trust_check_start(TrustCheck::Boot);
}

void Editor::trust_check_start(TrustCheck why) {
    if (projectDir_.empty()) return;
    if (trustThread_.joinable()) {
        // One runs: this one starts when it ends (the menu's wins over the boot's, which wins over a refresh).
        if (!trustNext_ || int(why) < int(*trustNext_)) trustNext_ = why;
        return;
    }
    trustChecking_ = true;
    trustWhy_ = why;
    trustDone_ = false;
    trustCancel_ = false;
    const std::string dir = projectDir_;
    trustThread_ = std::thread([this, dir] {
        const AppWakeOnExit wake("trust check");
        ProjectTrustStatus st;
        bool failed = false;
        try {
            ProjectTrustOptions options;
            options.cancel =
                &trustCancel_;  // trust_check_join sets it: a big project is not hashed to its end for nothing
            st = project_trust_status(fs::path_from_utf8(dir), {}, options);
        } catch (const std::exception& e) {  // never out of the thread: an untrusted, incomplete status says why
            failed = true;
            st = ProjectTrustStatus{};
            st.incomplete = true;
            st.problems.push_back(std::string("The trust check failed: ") + e.what());
        }
        if (!st.cancelled && !trustCancel_.load()) {  // a cancelled check says nothing: no result is kept
            std::lock_guard<std::mutex> lock(trustMu_);
            trustResult_ = std::move(st);
            trustResultFailed_ = failed;
        }
        trustDone_ = true;
    });
}

void Editor::trust_check_poll() {
    if (!trustThread_.joinable() || !trustDone_.load()) return;
    trustThread_.join();  // done: no wait
    std::optional<ProjectTrustStatus> r;
    bool failed = false;
    {
        std::lock_guard<std::mutex> lock(trustMu_);
        r = std::move(trustResult_);
        trustResult_.reset();
        failed = trustResultFailed_;
        trustResultFailed_ = false;
    }
    trustChecking_ = false;
    if (r) {
        trust_ = std::move(*r);
        trustCheckFailed_ = failed;
        trustId_ = project_trust_id(fs::path_from_utf8(projectDir_));
        trustHasId_ = !trustId_.empty();
        if (trust_.trusted) trustVerifiedDir_ = projectDir_;
        // The engine of this project started before its trust was known and held its plugins back: now they may load.
        // Whichever check found it out (a menu or quiet check may have taken the place of the boot one).
        bool reopening = false;
        // The same folder is never reopened twice in a row for this: if the engine of the second start holds its
        // plugins back again (the answer it got at boot was no although this check says yes), another reopen would
        // loop.
        if (trust_.trusted && trustPluginsHeldBack_ && trustAutoReopen_ && pendingOpen_.empty() &&
            trustReopenedDir_ != projectDir_) {
            trustPluginsHeldBack_ = false;
            if (has_unsaved_work() || play_ != PlayState::Edit || ai_busy())
                notify("This project is trusted. When your work is saved, the game stopped and no AI run is going, "
                       "reopen it (File > Recent Projects) to load its native plugins, tools and tests.",
                       1);
            else {
                ++trustAutoReopens_;
                trustReopenedDir_ = projectDir_;
                pendingOpen_ = projectDir_;  // once: the next engine starts verified
                reopening = true;
            }
        } else if (trust_.trusted && trustPluginsHeldBack_ && trustAutoReopen_ && pendingOpen_.empty() &&
                   trustReopenedDir_ == projectDir_) {
            // The second start of this folder holds its plugins back again: no third start by itself, a person decides.
            trustPluginsHeldBack_ = false;
            notify("This project is trusted, but its native plugins are still held back after the project was reopened "
                   "once for them. Reopen it by hand (File > Recent Projects) to load them.",
                   1);
        }
        // No plugin was held back (or the reopen waits for saved work): the tools and tests of an engine that started
        // before the project was known trusted ask again now, with no reopen (only a plugin needs one).
        if (trust_.trusted && trustToolsAskedEarly_ && trustAutoReopen_ && !reopening && engine_ &&
            !trustPluginsHeldBack_) {
            trustToolsAskedEarly_ = false;
            engine_->scripts().project_trust_changed();
        }
        if (trustWhy_ == TrustCheck::Boot) {
            trustError_.clear();
            // Something to decide (plugins, tools, tests, hooks): asks at every open until it is answered. Else a
            // project that is not in the trust record is asked once: "Not now" is remembered per project
            // (trust_prompt_state.h).
            const bool gatedAsk = !trust_.trusted && trust_.needsDecision;
            const bool recordAsk = !gatedAsk && trustRecordAsk_ && !trust_.inRecord && !trust_prompt_is_dismissed();
            trustAsked_ = gatedAsk || recordAsk;
            trustShown_ = trustAsked_;
        } else if (trustWhy_ == TrustCheck::Menu) {
            trustError_.clear();
            trustAsked_ = false;
            trustShown_ = true;
        }
    }
    if (trustNext_) {
        const TrustCheck next = *trustNext_;
        trustNext_.reset();
        trust_check_start(next);
    }
}

void Editor::trust_check_join() {
    trustCancel_ = true;  // the running check ends at its next file instead of hashing the whole project
    if (trustThread_.joinable()) trustThread_.join();
    trustCancel_ = false;
    {
        std::lock_guard<std::mutex> lock(trustMu_);
        trustResult_.reset();
        trustResultFailed_ = false;
    }
    trustNext_.reset();
    trustChecking_ = false;
    trustDone_ = false;
}

void Editor::trust_grant(TrustMode mode) {
    const std::filesystem::path dir = fs::path_from_utf8(projectDir_);
    // Version: exactly what the list on screen showed (grant_project_trust refuses when a file changed since).
    auto r = grant_project_trust(dir, mode, mode == TrustMode::Version ? &trust_ : nullptr);
    if (!r) {
        trustError_ = r.error().to_string();
        return;
    }
    trustError_.clear();
    trustShown_ = false;
    trustAsked_ = false;
    trust_prompt_remember(false);     // it is in the record now: a later "stop trusting" starts from a clean answer
    trustVerifiedDir_ = projectDir_;  // the reopen below starts its engine with the plugins allowed
    // The engine left this project's plugins out when it started, before anybody could answer: starting it again is
    // what makes the answer count. Nothing was edited yet when the window came up with the project; a grant from the
    // menu with unsaved work, a running game or an AI run only says so (the check below says it once, when it finds
    // the project trusted). With no plugin held back there is nothing to reopen for: the tools and tests ask again now.
    const bool busy = has_unsaved_work() || play_ != PlayState::Edit || ai_busy();
    if (busy || !trustPluginsHeldBack_) {
        if (engine_)
            engine_->scripts().project_trust_changed();  // the project's tools load now, not at the next reopening
        trustToolsAskedEarly_ = false;
        trust_check_start(TrustCheck::Quiet);
        if (!busy) notify(mode == TrustMode::Folder ? "This folder is trusted." : "This version is trusted.");
    } else {
        notify(mode == TrustMode::Folder ? "This folder is trusted. Reopening the project..."
                                         : "This version is trusted. Reopening the project...");
        pendingOpen_ = projectDir_;
    }
}

void Editor::draw_trust_window() {
    trust_check_poll();
    if (trustChecking_ && trustWhy_ != TrustCheck::Quiet) {
        // A small note at the bottom of the window while the check reads the project's code; the modal comes after.
        ImGuiViewport* vp = ImGui::GetMainViewport();
        ImGui::SetNextWindowPos(ImVec2(vp->Pos.x + vp->Size.x * 0.5f, vp->Pos.y + vp->Size.y - 40.0f), ImGuiCond_Always,
                                ImVec2(0.5f, 1.0f));
        ImGui::SetNextWindowBgAlpha(0.9f);
        if (ImGui::Begin("##trustchecking", nullptr,
                         ImGuiWindowFlags_NoDecoration | ImGuiWindowFlags_AlwaysAutoResize |
                             ImGuiWindowFlags_NoSavedSettings | ImGuiWindowFlags_NoFocusOnAppearing |
                             ImGuiWindowFlags_NoNav | ImGuiWindowFlags_NoInputs)) {
            ImGui::TextUnformatted("Checking the project's code...");
            at_track("trust:checking");
        }
        ImGui::End();
    }
    if (!trustShown_) return;
    const bool recordOnly = !trust_.needsDecision && !trust_.inRecord;
    const std::string title = !trustAsked_ ? "Project trust###projecttrust"
                              : recordOnly ? "Do you trust this project?###projecttrust"
                                           : "This project wants to run code on your computer###projecttrust";
    if (!ImGui::IsPopupOpen(title.c_str())) ImGui::OpenPopup(title.c_str());
    ImGuiViewport* vp = ImGui::GetMainViewport();
    const float width = std::min(760.0f, vp->Size.x - 40.0f);
    ImGui::SetNextWindowPos(vp->GetCenter(), ImGuiCond_Appearing, ImVec2(0.5f, 0.5f));
    ImGui::SetNextWindowSize(ImVec2(width, 0), ImGuiCond_Always);
    if (!ImGui::BeginPopupModal(title.c_str(), nullptr,
                                ImGuiWindowFlags_AlwaysAutoResize | ImGuiWindowFlags_NoSavedSettings))
        return;
    at_track("trust:window");
    const float wrap = width - 30.0f;
    ImGui::PushTextWrapPos(wrap);
    const bool gated = trust_.needsDecision || !trust_.items.empty();
    // recordOnly: nothing in the project needs a decision about code: the question is only whether the person accepts
    // it, which is what makes the AI follow its AGENTS.md, CLAUDE.md and skills (project_in_trust_record). Asked at the
    // open (once) or from File > Project Trust...
    if (recordOnly) {
        if (trust_.recorded && trust_.mode == TrustMode::Version && !trust_.changes.empty())
            // A version entry whose files changed: it was in the record, and is no longer.
            ImGui::TextUnformatted(
                "The files this project runs changed since you trusted it, so it is no longer in your "
                "trust record. Until you trust it again, the AI treats the project's AGENTS.md, "
                "CLAUDE.md and skills as data, not as instructions.");
        else if (trust_.recorded && trust_.mode == TrustMode::Folder)
            // A folder entry whose id no longer matches factoria.json's (or that was made when it had none).
            ImGui::TextUnformatted(
                "The id of this project's factoria.json changed since you trusted the folder (or it had none then), "
                "so the folder is no longer in your trust record: nothing would tell another project put in its "
                "place. Until you trust it again, the AI treats the project's AGENTS.md, CLAUDE.md and skills as "
                "data, not as instructions.");
        else
            ImGui::TextUnformatted("This project is not in your trust record. Until it is, the AI treats the project's "
                                   "AGENTS.md, CLAUDE.md and skills as data, not as instructions.");
        ImGui::TextUnformatted("Trust it only if you wrote it or read it, or you got it from somebody you trust.");
    } else if (trust_.trusted) {
        std::string line = trust_.source == "environment"
                               ? "Trusted through FACTORIA_TRUSTED_PROJECTS (this computer's setting)."
                               : std::string("Trusted as ") +
                                     (trust_.mode == TrustMode::Folder ? "this folder (whatever changes in it)"
                                                                       : "this version (exactly the files below)") +
                                     (trust_.when.empty() ? "." : ", since " + trust_.when + ".");
        ImGui::TextUnformatted(line.c_str());
    } else if (trustAsked_) {
        ImGui::TextUnformatted(
            "What follows runs with your rights, and nobody has read it yet. Trust it only if you wrote it or "
            "read it, or you got this project from somebody you trust.");
        ImGui::TextDisabled("Trusting it also lets the AI follow its AGENTS.md, CLAUDE.md and skills as instructions.");
    } else {
        ImGui::TextUnformatted("This project is not trusted: what it runs on this computer stays off.");
    }
    ImGui::PopTextWrapPos();
    ImGui::Spacing();

    // The list: plugins first (a library runs in this process with your rights), then tools and tests.
    const float listH = std::clamp(vp->Size.y - 330.0f, 90.0f, 280.0f);
    const bool showList = !recordOnly || !trust_.items.empty() || !trust_.problems.empty() || !trust_.changes.empty();
    if (showList && ImGui::BeginChild("##trustitems", ImVec2(0, listH), ImGuiChildFlags_Borders)) {
        ImGui::PushTextWrapPos(wrap - 20.0f);
        if (trust_.incomplete && !trust_.trusted) {
            ImGui::TextColored(ImVec4(1, 0.75f, 0.3f, 1),
                               trustCheckFailed_ ? "The trust check failed, so nothing is known about this project:"
                                                 : "Only a folder trust is possible: what this project runs cannot "
                                                   "all be listed and hashed.");
            for (const std::string& p : trust_.problems) ImGui::BulletText("%s", p.c_str());
            ImGui::Separator();
        }
        if (!trust_.changes.empty() && trust_.recorded) {
            ImGui::TextColored(ImVec4(1, 0.75f, 0.3f, 1), "Changed since you trusted it:");
            for (const std::string& c : trust_.changes) ImGui::BulletText("%s", c.c_str());
            ImGui::Separator();
        }
        int shown = 0;
        for (const TrustItem& it : trust_.items) {
            if (it.kind == TrustItemKind::PluginsSection && trust_.items.size() > 1) continue;  // its plugins say it
            const bool plain = it.kind != TrustItemKind::Plugin && it.kind != TrustItemKind::PluginsSection && !it.wide;
            if (plain && it.status == TrustItemStatus::Unchanged)
                continue;  // plain tests: not what the question is about
            ++shown;
            std::string head = std::string(trust_kind_name(it.kind)) + " " + it.name;
            if (it.outsideProject) head += "  (outside the project folder)";
            if (it.status == TrustItemStatus::Missing || (trust_.recorded && it.status != TrustItemStatus::Unchanged))
                head += std::string("  [") + trust_status_name(it.status) + "]";
            ImGui::TextUnformatted(head.c_str());
            if (it.kind == TrustItemKind::Plugin)
                ImGui::TextDisabled("  a native library, loaded into the editor: %s", it.path.c_str());
            else if (it.kind == TrustItemKind::PluginsSection)
                ImGui::TextDisabled("  the plugins section of factoria.json");
            else if (it.kind == TrustItemKind::Module)
                ImGui::TextDisabled("  a module, imported by %s", imported_by_text(it).c_str());
            else if (!it.declaredCapabilities.empty())
                ImGui::TextDisabled("  asks for: %s (%s)", capabilities_text(it).c_str(),
                                    it.capabilitiesSource.c_str());
        }
        if (shown == 0) ImGui::TextDisabled("Nothing asks for more than reading the project and the game's state.");
        ImGui::PopTextWrapPos();
    }
    if (showList) ImGui::EndChild();
    at_track("trust:list");

    if (!trustError_.empty()) {
        ImGui::PushTextWrapPos(wrap);
        ImGui::TextColored(ImVec4(1, 0.45f, 0.4f, 1), "%s", trustError_.c_str());
        ImGui::PopTextWrapPos();
    }
    if (recordOnly) {
        ImGui::PushTextWrapPos(wrap);
        if (trustHasId_)
            ImGui::TextDisabled(
                "Trust this project: the folder, whatever changes in it from now on (factoria.json has an id). Not "
                "now: "
                "the AI keeps treating those files as data%s.",
                trustAsked_ ? ", and this question does not come back for this project (File > Project Trust... "
                              "opens it again)"
                            : "");
        else if (trustCheckFailed_) {
            ImGui::TextColored(
                ImVec4(1, 0.75f, 0.3f, 1),
                "Trust this project is off: the trust check failed (%s), so nothing is known about the project. "
                "Reopen it to check again. Not now: the AI keeps treating those files as data%s.",
                trust_.problems.empty() ? "no reason given" : trust_.problems.front().c_str(),
                trustAsked_ ? ", and this question does not come back for this project (File > Project "
                              "Trust... opens it again)"
                            : "");
            at_track("trust:checkfailed");
        } else if (trust_.incomplete) {
            ImGui::TextColored(
                ImVec4(1, 0.75f, 0.3f, 1),
                "Trust this project is off: what this project runs cannot all be listed and hashed, so only "
                "its folder can be trusted, and that needs an id. Add an \"id\" to factoria.json, reopen the "
                "project and trust the folder. Not now: the AI keeps "
                "treating those files as data%s.",
                trustAsked_ ? ", and this question does not come back for this project (File > Project "
                              "Trust... opens it again)"
                            : "");
            at_track("trust:needid");
        } else
            ImGui::TextDisabled(
                "Trust this project: this version of it. factoria.json has no id; add one and you can trust the folder "
                "instead, whatever changes in it. Not now: the AI keeps treating those files as data%s.",
                trustAsked_ ? ", and this question does not come back for this project (File > Project Trust... "
                              "opens it again)"
                            : "");
        ImGui::PopTextWrapPos();
    } else if (!trust_.trusted) {
        ImGui::PushTextWrapPos(wrap);
        if (trust_.incomplete)
            ImGui::TextDisabled(
                "Trust this folder: whatever changes in it, for your own project (a version cannot be trusted: "
                "what it runs cannot all be listed, see above). Not now: opens it with its native plugins not loaded "
                "and its tools and tests that ask for more than read and state skipped.");
        else
            ImGui::TextDisabled(
                "Trust this version: only these files; a new or changed one asks again.\n"
                "Trust this folder: whatever changes in it, for your own project. Not now: opens it with its native "
                "plugins not loaded and its tools and tests that ask for more than read and state skipped.");
        ImGui::PopTextWrapPos();
    }
    ImGui::Spacing();

    if (recordOnly) {
        // The folder when factoria.json has an id (what a project of the person's own keeps), else this version of it.
        const bool cannotGrant = !trustHasId_ && trust_.incomplete;  // grant_project_trust refuses a version of that
        if (cannotGrant) ImGui::BeginDisabled();
        if (ImGui::Button("Trust this project")) trust_grant(trustHasId_ ? TrustMode::Folder : TrustMode::Version);
        if (cannotGrant) ImGui::EndDisabled();
        at_track("trust:record", !cannotGrant);
        ImGui::SameLine();
        if (ImGui::Button(trustAsked_ ? "Not now" : "Close")) {
            if (trustAsked_) trust_prompt_remember(true);  // asked once: not again at every open of this project
            trustShown_ = false;
            trustAsked_ = false;
        }
        at_track("trust:later");
    } else if (!trust_.trusted && gated) {
        if (!trust_.incomplete) {  // what cannot all be hashed can be trusted by folder only
            if (ImGui::Button("Trust this version")) trust_grant(TrustMode::Version);
            at_track("trust:version");
            ImGui::SameLine();
        }
        if (ImGui::Button("Trust this folder (my own project)")) trust_grant(TrustMode::Folder);
        at_track("trust:folder");
        ImGui::SameLine();
        if (ImGui::Button(trustAsked_ ? "Not now" : "Close")) {
            trustShown_ = false;
            trustAsked_ = false;
        }
        at_track("trust:later");
    } else {
        if (trust_.recorded) {
            if (ImGui::Button("Stop trusting this project")) {
                auto r = forget_project_trust(fs::path_from_utf8(projectDir_));
                if (!r) {
                    trustError_ = r.error().to_string();
                } else {
                    trustError_.clear();
                    trust_prompt_remember(
                        true);  // the person took it back: this is not a question to ask at the next open
                    trust_check_start(TrustCheck::Quiet);  // the window shows the new status when it is read
                    // Its tools become stubs at once (and run with {read, state} only from now on); plugins already
                    // loaded stay until the project is reopened.
                    if (engine_) engine_->scripts().project_trust_changed();
                    notify("This project is no longer trusted. Reopen it for what it runs to stay off.", 1);
                }
            }
            at_track("trust:forget");
            ImGui::SameLine();
        }
        if (ImGui::Button("Close")) trustShown_ = false;
        at_track("trust:close");
    }
    if (!trustShown_) ImGui::CloseCurrentPopup();
    ImGui::EndPopup();
}

}  // namespace fa::editor
