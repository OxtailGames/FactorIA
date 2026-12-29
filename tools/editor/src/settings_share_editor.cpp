// The editor's side of the Feedback page of Settings (settings_share_page.h). The sharing mode is set here by a
// person's choice and by the consent dialog, and by nothing else.
#include "editor_internal.h"
#include "settings_dock.h"
#include "settings_share_page.h"

namespace fa::editor {

void Editor::open_share_settings() {
    share_.settingsPolled = -10;
    open_settings("feedback");
}

// What the page shows of the files. True when it changed.
bool Editor::share_refresh_status() {
    const ShareEnv env = ui_share_env();
    ShareSettings settings = load_share_settings(env);
    Json status = share_status(env, projectDir_);
    const bool changed = status != share_.status || settings.mode != share_.settings.mode ||
                         settings.installId != share_.settings.installId ||
                         settings.warning != share_.settings.warning || settings.projects != share_.settings.projects;
    share_.settings = std::move(settings);
    share_.status = std::move(status);
    return changed;
}

void Editor::settings_share_page(SettingsForm& form) {
    ShareUi& s = share_;
    if (s.settingsPolled < 0) {
        share_refresh_status();
        s.settingsPolled = time_;
    }
    const ShareEnv env = ui_share_env();
    const bool project = engine_ && !projectDir_.empty();
    SharePageView view{s.settings, s.status};
    if (project) {
        view.projectDir = projectDir_;
        view.projectName = fs::filename(projectDir_);
    }
    view.hasSignInClient = !env.githubClientId.empty();
    view.signingIn = s.signInRunning;
    view.sending = s.flushRunning;
    view.message = s.settingsMessage;
    {
        std::lock_guard<std::mutex> lock(s.mu);
        if (s.haveCode) {
            view.code = s.code.userCode;
            view.address = s.code.verificationUri;
        }
        view.signInError = s.signInError;
    }
    const std::string address = view.address;
    const SharePageRequest asked = declare_share_page(form, view);
    if (s.signInRunning || s.flushRunning) form.ui.wake_in(0.1);

    if (asked.mode) share_choose_mode(*asked.mode);
    if (asked.projectMode) share_choose_project_mode(*asked.projectMode);
    if (asked.resetId) {
        if (auto r = update_share_settings(env, [](ShareSettings& st) { st.installId.clear(); }); !r)
            s.settingsMessage = r.error().to_string();
        else if (auto id = ensure_install_id(env); id)
            s.settingsMessage = "New installation id made.";
        s.settingsPolled = -10;
    }
    if (asked.signIn) share_start_sign_in();
    if (asked.cancel) s.signInCancel = true;
    if (asked.openBrowser) {
        if (autotest_)
            s.settingsMessage = "(autotest) would open " + address;
        else if (std::string why = open_url(address); !why.empty())
            s.settingsMessage = why;
    }
    if (asked.signOut) {
        if (auto r = share_sign_out(env); !r)
            s.settingsMessage = r.error().to_string();
        else
            s.settingsMessage = "Signed out. New reports are anonymous.";
        s.settingsPolled = -10;
    }
    if (asked.sendNow) share_start_flush(true);
    if (asked.review) open_send_window();
    if (asked.mode || asked.projectMode || asked.resetId || asked.signIn || asked.cancel || asked.openBrowser ||
        asked.signOut || asked.sendNow)
        form.ui.invalidate();
}

}  // namespace fa::editor
