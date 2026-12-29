// Project trust in the editor: the page "Project trust" of the Settings window, and the question asked when a project is
// opened (fa/tooling/project_trust.h, docs/editor/EDITOR_SETUP.md "Project trust"). Only a person at the editor can grant:
// the buttons call grant_project_trust, which no command does.
#include <algorithm>
#include <exception>
#include <filesystem>

#include "editor_internal.h"
#include "fa/platform/app.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"
#include "settings_dock.h"
#include "shell.h"
#include "trust_prompt_state.h"

namespace fa::editor {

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
        // A check that says no takes the rights back at once (a file changed under a version trust, a record forgotten in a
        // terminal): the windows of the project look at this at every command they run.
        if (trust_.trusted)
            trustVerifiedDir_ = projectDir_;
        else if (trustVerifiedDir_ == projectDir_)
            trustVerifiedDir_.clear();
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
            trustError_.clear();  // the page that asked for it is already open
        }
        if (shell_) shell_->ui().invalidate();
        wake_in(0.0, "panels");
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
    // The person looked at the project as it is now: its windows run as their files say now, and are let before the
    // next frame loads them again, which does not wait for the files to be looked at.
    if (projectWindows_) {
        projectWindows_->let_run_what_is_there();  // it forgets what was let and lets the windows again
        if (toolForms_) toolForms_->let_run_what_is_there();
    } else {
        windowAllowances_.erase(projectDir_);
    }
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

namespace {

TrustView trust_view_of(const ProjectTrustStatus& trust, bool asked, bool hasId, bool failed, std::string_view error) {
    return TrustView{trust, asked, hasId, failed, error};
}

}  // namespace

void Editor::settings_trust_page(SettingsForm& form) {
    using namespace toolui;
    Ui& ui = form.ui;
    const bool open = !projectDir_.empty();
    // A check that was dropped (never one that failed: it would be tried on every build) is made again.
    if (open && trust_.projectKey.empty() && !trustChecking_ && !trustCheckFailed_) trust_check_start(TrustCheck::Menu);
    const bool checking = open && trustChecking_ && trustWhy_ != TrustCheck::Quiet;
    const bool known = open && !checking;
    const TrustView view = trust_view_of(trust_, false, trustHasId_, trustCheckFailed_, trustError_);
    form.row("trust.state", [&] {
        Layout words;
        words.gap = Space::X4;
        words.grow = 1.0f;
        ui.column("words", words);
        if (!open)
            ui.text("none", "editor.settings.trust.noProject"_k);
        else if (checking)
            ui.text("checking", "editor.settings.trust.checking"_k);
        else
            declare_trust_state(ui, view);
        ui.close();
    });
    form.mark("trust:window", "row:trust.state");
    if (!known) return;
    std::vector<std::pair<std::string, std::string>> marks;
    declare_trust_body(ui, view, marks);
    for (auto& [name, node] : marks) form.window.mark(std::move(name), std::move(node));
    Layout bar;
    bar.direction = Direction::Row;
    bar.gap = Space::X8;
    bar.wrap = true;
    bar.shrink = 0.0f;
    ui.row("buttons", bar);
    for (const TrustButton& b : trust_buttons(view)) {
        ButtonProps one;
        one.name = b.name;
        one.style = b.danger ? ButtonStyle::Danger : ButtonStyle::Plain;
        // While a grant or a forget is being read back, the status above is the old one.
        one.enabled = b.enabled && !trust_check_pending();
        if (trust_check_pending()) one.reason = "editor.settings.trust.checking"_k;
        if (form.button(b.key, b.mark, one)) settings_dock().trustAct = b.act;
    }
    ui.close();
}

void Editor::declare_trust_question(std::vector<std::pair<std::string, std::string>>& nodes) {
    using namespace toolui;
    Ui& ui = shell_->ui();
    const float scale = std::max(ui.scale(), 0.01f);
    if (trustChecking_ && trustWhy_ == TrustCheck::Boot) {
        // A small note at the bottom of the window while the check reads the project's code; the question comes after.
        NodeDesc note;
        note.kind = "trustNote";
        note.role = Role::Group;
        Overlay where;
        where.rect = Rect{ui.frame_size().width * 0.5f, ui.frame_size().height - 40.0f * scale, 0.0f, 0.0f};
        where.side = Side::Above;
        where.align = toolui::Align::Center;
        note.overlay = std::move(where);
        note.decor.skin = Skin::Popup;
        note.layout.paddingX = note.layout.paddingY = Space::X8;
        ui.open("trustChecking", note);
        ui.text("words", "editor.settings.trust.checking"_k);
        ui.close();
        nodes.emplace_back("trust:checking", ui.child_id("trustChecking"));
    }
    if (!trustShown_) return;
    const TrustView view = trust_view_of(trust_, trustAsked_, trustHasId_, trustCheckFailed_, trustError_);
    std::vector<TrustButton> buttons = trust_buttons(view);
    // The button that leaves the project as it is goes first: the keyboard starts on it, so an Enter or a Space of
    // somebody who was typing when the question came up trusts nothing.
    std::stable_partition(buttons.begin(), buttons.end(),
                          [](const TrustButton& b) { return b.act == TrustAct::Later; });
    DialogProps props;
    props.title = trust_title(view);
    props.layout.width = std::clamp(ui.frame_size().width / scale - 40.0f, 200.0f, 760.0f);
    const bool recordOnly = !trust_.needsDecision && !trust_.inRecord;
    for (const TrustButton& b : buttons) {
        DialogButton one;
        one.key = b.key;
        one.name = b.name;
        // Escape is "Not now" where that is not remembered.
        one.cancel = b.act == TrustAct::Later && !recordOnly;
        one.danger = b.danger;
        one.enabled = b.enabled;
        props.buttons.push_back(std::move(one));
    }
    DialogResult result = dialog_begin(ui, "trustAsk", props);
    declare_trust_state(ui, view);
    declare_trust_body(ui, view, nodes);
    dialog_end(ui, props, result);
    const std::string dialog = ui.child_id("trustAsk");
    nodes.emplace_back("trust:window", dialog);
    for (const TrustButton& b : buttons) {
        nodes.emplace_back(b.mark, dialog + "/buttons/" + b.key);
        if (result.chosen == b.key) settings_dock().trustAct = b.act;
    }
}

void Editor::run_trust_act() {
    const TrustAct act = std::exchange(settings_dock().trustAct, TrustAct::None);
    switch (act) {
        case TrustAct::None: return;
        case TrustAct::Record: trust_grant(trustHasId_ ? TrustMode::Folder : TrustMode::Version); break;
        case TrustAct::Version: trust_grant(TrustMode::Version); break;
        case TrustAct::Folder: trust_grant(TrustMode::Folder); break;
        case TrustAct::Later:
            // The question about the record is asked once: not again at every open of this project.
            if (trustAsked_ && !trust_.needsDecision && !trust_.inRecord) trust_prompt_remember(true);
            trustShown_ = false;
            trustAsked_ = false;
            break;
        case TrustAct::Forget: {
            auto r = forget_project_trust(fs::path_from_utf8(projectDir_));
            if (!r) {
                trustError_ = r.error().to_string();
                break;
            }
            trustError_.clear();
            trustVerifiedDir_.clear();    // at once: what an open window of the project runs next gets {read, state}
            trust_prompt_remember(true);  // the person took it back: this is not a question to ask at the next open
            trust_check_start(TrustCheck::Quiet);  // the page shows the new status when it is read
            // Its tools become stubs at once (and run with {read, state} only from now on); plugins already loaded
            // stay until the project is reopened.
            if (engine_) engine_->scripts().project_trust_changed();
            notify("This project is no longer trusted. Reopen it for what it runs to stay off.", 1);
            break;
        }
    }
    if (shell_) shell_->ui().invalidate();
    wake_in(0.0, "panels");
}

}  // namespace fa::editor
