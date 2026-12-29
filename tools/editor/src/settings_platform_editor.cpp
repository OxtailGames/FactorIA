// The editor's side of the platform pages of the Settings window (settings_platform_page.h): opening and closing them,
// what their buttons do, the keystore that is being created, and what is read aside for them.
#include <algorithm>
#include <filesystem>

#include "editor_internal.h"
#include "settings_dock.h"
#include "shell.h"

namespace fa::editor {

namespace stdfs = std::filesystem;
using namespace toolui;

namespace {

bool is_platform_page(std::string_view id) {
    return id == "general" || id == "windows" || id == "macos" || id == "linux" || id == "android" || id == "ios";
}

std::string page_of(SettingsTab tab) { return tab == SettingsTab::General ? "general" : settings_tab_platform(tab); }

std::string toolchain_key(const MachineExportConfig& machine) { return machine.androidJdk + "\n" + machine.androidSdk; }

}  // namespace

bool Editor::platform_settings_shown() const {
    return shell_ && settings_ && shell_->shown("settings") && is_platform_page(settings_->window.page());
}

void Editor::open_platform_settings(SettingsTab tab) {
    if (!engine_) return;
    SettingsDock& d = settings_dock();
    if (!platformSettings_.loaded() || platformSettings_.project_dir() != projectDir_ || !platformSettings_.dirty()) {
        d.platform = {};
        read_platform_settings();
    }
    d.platformPage = d.lastPlatformPage = page_of(tab);  // loaded: the page does not load it again
    open_settings(d.lastPlatformPage);
}

void Editor::reset_platform_settings_state() {
    keystoreJob_.wait();
    (void)keystoreJob_.take_result();
    platformSettings_.clear();
    platformCloseAsk_ = false;
    keystoreOpen_ = false;
    keystoreForm_ = KeystoreForm{};
    keystoreError_.clear();
    if (!settings_) return;
    settings_->icons.clear();
    settings_->platform = {};
    settings_->platformPage.clear();
    settings_->platformRead.cancel();
    settings_->act = PlatformAct::None;
    settings_->setupAsked.reset();
    settings_->rows.clear();
    settings_->rowsStale = true;
    settings_->wasOpen = false;
}

void Editor::request_close_platform_settings() {
    if (platformSettings_.loaded() && platformSettings_.dirty())
        platformCloseAsk_ = true;
    else
        showSettings_ = false;
    wake_in(0.0, "panels");
}

// The Settings panel is closed (called on every frame it stays so).
void Editor::settings_panel_closed() {
    graphicsSupportStale_ = true;  // opening it again asks the renderer again
    if (!settings_ || !settings_->wasOpen) return;
    SettingsDock& d = *settings_;
    d.wasOpen = false;
    d.platformPage.clear();
    d.window.drop_secrets(shell_->ui());
    d.agents = {};
    if (aiToolTestCancel_) aiToolTestCancel_->store(true);
    // Edits of the AI pages, and a key typed there, stay until the person has said what to do with them.
    if (!ai_unsaved_things().empty()) {
        aiCloseAsk_ = true;
        wake_in(0.0, "panels");
    } else {
        forget_ai_drafts();
    }
    if (!platformSettings_.loaded()) return;
    if (platformSettings_.dirty())
        platformCloseAsk_ = true;
    else
        platformSettings_.clear();  // the passwords it read do not stay in memory
    wake_in(0.0, "panels");
}

void Editor::set_windows_format(const std::string& format) {
    if (auto r = save_windows_format(projectDir_, format); !r.ok()) {
        notify(toolui::Text("editor.settings_platform.say.cannotChangeTheWindowsFormat"_k,
                            Json{{"error", r.error().message}, {"error2", r.error().hint}}),
               2);
        return;
    }
    platformSettings_.note_saved_windows_format(format);
    export_.invalidate();
}

void Editor::set_android_format(const std::string& format) {
    if (auto r = save_android_format(projectDir_, format); !r.ok()) {
        notify(toolui::Text("editor.settings_platform.say.cannotChangeTheAndroidFormat"_k,
                            Json{{"error", r.error().message}, {"error2", r.error().hint}}),
               2);
        return;
    }
    platformSettings_.note_saved_android_format(format);
    export_.invalidate();
}

bool Editor::save_unsaved_platform_settings() {
    SettingsDock& d = settings_dock();
    if (auto r = platformSettings_.save(); !r.ok()) {
        d.platform.message = r.error().message + " " + r.error().hint;
        notify(toolui::literal_text(d.platform.message), 2);
        return false;
    }
    d.platform.message.clear();
    d.platform.backgroundMode = -1;
    d.icons.clear();
    d.rowsStale = true;
    export_.invalidate();  // the Export panel's rows read what was just saved
    notify("editor.settings_platform.say.platformSettingsSaved"_k, 0);
    return true;
}

void Editor::settings_platform_page(SettingsForm& form, std::string_view id, bool footer) {
    SettingsDock& d = settings_dock();
    if (!engine_ || projectDir_.empty()) {
        if (!footer) form.note("noProject", "editor.settings.platform.noProject"_k);
        return;
    }
    // Read when a platform page comes into sight, unless there are edits. What was read before stays in sight while it
    // is read again.
    const auto unread = [this] {
        return !platformSettings_.loaded() || platformSettings_.project_dir() != projectDir_;
    };
    if (unread() || (!footer && !d.platformWasSeen && d.platformPage.empty() && !platformSettings_.dirty())) {
        d.platform = {};
        read_platform_settings();
    }
    if (!footer) d.platformPage = d.lastPlatformPage = std::string(id);
    if (unread()) {  // nothing to edit yet
        if (footer) return;
        d.window.still_reading();
        // A quick read shows nothing: a word that comes and goes at once is a flash.
        if (std::chrono::steady_clock::now() - d.platformReadSince < std::chrono::milliseconds(100))
            form.ui.wake_in(0.1);
        else
            form.note("reading", "editor.settings.platform.readingSettings"_k);
        return;
    }
    PlatformPage page{platformSettings_, d.platform, {}, nullptr, {}, PlatformAct::None, {}};
    page.icon = [this, &d](const std::string& rel, int recommended) -> const IconViews::View& {
        return d.icons.get(projectDir_, rel, recommended, files_revision() + projBrowser_.revision);
    };
    if (!footer && id == "android") {
        d.toolchainWanted = toolchain_key(platformSettings_.machine);
        if (d.toolchain && d.toolchainKey == d.toolchainWanted) page.toolchain = &*d.toolchain;
        search_toolchain();
    }
    page.setup = [this](SettingsForm& f, std::string_view platform) { settings_setup_buttons(f, platform); };
    if (footer)
        declare_platform_footer(form, page);
    else
        declare_platform_page(form, id, page);
    if (page.act != PlatformAct::None) {
        d.act = page.act;
        d.actArg = std::move(page.arg);
    }
}

void Editor::read_platform_settings() {
    SettingsDock& d = settings_dock();
    if (d.platformRead.valid() && d.platformReadFor == projectDir_ && d.platformReadSeen == platformSettings_.reads())
        return;  // this is being read
    d.platformReadFor = projectDir_;
    d.platformReadSeen = platformSettings_.reads();
    d.platformReadSince = std::chrono::steady_clock::now();
    PlatformSettings blank;
    blank.env = platformSettings_.env;
    blank.toolchainSearch = platformSettings_.toolchainSearch;
    auto work = [blank = std::move(blank), dir = projectDir_](const std::atomic<bool>&) mutable {
        blank.load(dir);
        (void)blank.validate();  // and what the first build would ask of it
        (void)blank.keystore_seen();
        return std::move(blank);
    };
    if (platformReadInline_) {
        take_platform_settings(work(std::atomic<bool>{false}));
        return;
    }
    d.platformRead.start("settings", std::move(work));
}

void Editor::take_platform_settings(PlatformSettings&& read) {
    SettingsDock& d = settings_dock();
    // Late: another project is open, the copy was read or cleared since, or it holds edits now.
    if (d.platformReadFor != projectDir_ || d.platformReadSeen != platformSettings_.reads() ||
        (platformSettings_.project_dir() == projectDir_ && platformSettings_.dirty()))
        return;
    platformSettings_.adopt(std::move(read));
    d.icons.clear();
    d.rowsStale = true;
}

void Editor::search_toolchain() {
    SettingsDock& d = settings_dock();
    if (d.toolchainJob.running() || (d.toolchain && d.toolchainKey == d.toolchainWanted)) return;
    MachineExportConfig machine;
    machine.androidJdk = platformSettings_.machine.androidJdk;
    machine.androidSdk = platformSettings_.machine.androidSdk;
    d.toolchainKey = d.toolchainWanted;
    d.toolchain.reset();
    d.toolchainJob.start("settings", [machine, where = platformSettings_.toolchainSearch](const std::atomic<bool>&) {
        return where ? find_android_toolchain(machine, *where) : find_android_toolchain(machine);
    });
}

void Editor::settings_setup_buttons(SettingsForm& form, std::string_view platform) {
    SettingsDock& d = settings_dock();
    if (d.rowsStale && !d.rowsJob.running()) {
        d.rowsStale = false;
        std::vector<ExportOptions> options;
        for (const ExportTarget& t : export_targets())
            options.push_back(export_options(projectDir_, t.platform, export_.settings));
        d.rowsJob.start("settings", [options = std::move(options)](const std::atomic<bool>& cancel) {
            std::vector<ExportStatus> out;
            for (const ExportOptions& o : options) {
                if (cancel.load()) break;
                out.push_back(check_export(o));
            }
            return out;
        });
    }
    if (!setupStatus_.has()) return;
    const ExportStatus* row = nullptr;
    const auto& targets = export_targets();
    for (std::size_t i = 0; i < targets.size() && i < d.rows.size(); ++i)
        if (platform == targets[i].platform) row = &d.rows[i];
    if (!row) return;
    const bool busy = setupJob_.running();
    const std::string name(platform);
    const std::vector<SetupAction> actions = setup_actions_for_row(name, *row, setupStatus_.status());
    if (!actions.empty() && !row->ready && platform != "android")
        form.warning("setupWhy:" + name, literal_text(export_error_text(row->error)));
    for (const SetupAction& a : actions) {
        if (!a.why.empty()) form.note("why:" + a.key, literal_text(a.why));
        ButtonProps props;
        props.name = literal_text(a.label);
        props.enabled = !busy;
        props.reason = "editor.settings.platform.setupBusy"_k;
        props.tooltip = literal_text(a.tooltip);
        if (form.button("setup:" + a.key, "setup:platform:" + name + ":" + a.key, props)) d.setupAsked = a;
    }
}

// The dialogs of the pages, at the window's level.
void Editor::declare_settings_dialogs() {
    if (!shell_ || (!settings_ && !trustShown_ && !trustChecking_ && !setupLicenseOpen_)) return;
    SettingsDock& d = settings_dock();
    Ui& ui = shell_->ui();
    d.dialogNodes.clear();
    declare_trust_question(d.dialogNodes);
    declare_setup_license(d.dialogNodes);
    if (!keystoreOpen_ && !d.keystoreDialog.empty()) {
        ui.forget_within(d.keystoreDialog);
        d.keystoreDialog.clear();
    }
    if (keystoreOpen_) {
        const auto req = make_keystore_request(keystoreForm_, platformSettings_.project_dir(),
                                               d.toolchain ? d.toolchain->jdk : std::string());
        KeystoreDialog dialog{keystoreForm_};
        dialog.busy = keystoreJob_.running();
        dialog.error = keystoreError_;
        if (!d.toolchain)
            dialog.problem = ui.strings().resolve("editor.settings.platform.looking"_k);
        else if (!req.ok())
            dialog.problem = req.error().message;
        const std::string typed = clean_project_path(keystoreForm_.path);
        dialog.insideProject = !typed.empty() && typed[0] != '/' && !(typed.size() >= 2 && typed[1] == ':');
        d.keystoreChoice = declare_keystore_dialog(ui, dialog, d.dialogNodes, d.keystoreDialog);
    }
    if (platformCloseAsk_)
        d.unsavedChoice = declare_platform_unsaved_dialog(ui, d.dialogNodes);
    else if (aiCloseAsk_) {  // one question at a time
        std::string pages;
        for (const auto& [page, thing] : ai_unsaved_things()) {
            if (const SettingsPage* at = settings_page(page))
                pages += (pages.empty() ? "" : ", ") + std::string(ui.strings().resolve(toolui::Text(at->title)));
        }
        d.aiChoice = declare_ai_unsaved_dialog(ui, pages, d.dialogNodes);
    }
}

// After the build: what the dialogs and the pages asked for.
void Editor::run_platform_acts() {
    if (!settings_) return;
    run_trust_act();
    run_setup_act();
    SettingsDock& d = *settings_;
    if (at_recording() && shell_)
        for (const auto& [name, node] : d.dialogNodes)
            if (shell_->ui().find(node)) at_track_node(name, node);
    PlatformSettings& ps = platformSettings_;
    bool changed = false;

    switch (std::exchange(d.keystoreChoice, KeystoreChoice::None)) {
        case KeystoreChoice::Create: {
            auto req =
                make_keystore_request(keystoreForm_, ps.project_dir(), d.toolchain ? d.toolchain->jdk : std::string());
            if (req.ok() && !keystoreJob_.running()) {
                keystoreError_.clear();
                keystoreRunning_ = *req;
                keystoreRunningForm_ = keystoreForm_;
                keystoreJob_.start(*req);
            }
            changed = true;
            break;
        }
        case KeystoreChoice::Cancel:
            keystoreForm_.password.clear();
            keystoreForm_.repeat.clear();
            keystoreOpen_ = false;
            changed = true;
            break;
        case KeystoreChoice::Folder: {
            const std::string picked = pick_folder("Create the keystore in", ps.project_dir());
            if (!picked.empty()) {
                const std::u8string name = fs::path_from_utf8(keystoreForm_.path).filename().u8string();
                stdfs::path file = fs::path_from_utf8(picked);
                file /= name.empty() ? stdfs::path("upload.keystore") : stdfs::path(name);
                keystoreForm_.path = project_relative_or_absolute(ps.project_dir(), fs::path_to_utf8(file));
            }
            changed = true;
            break;
        }
        case KeystoreChoice::None: break;
    }

    const UnsavedPlatformChoice unsaved = std::exchange(d.unsavedChoice, UnsavedPlatformChoice::None);
    if (unsaved != UnsavedPlatformChoice::None) {
        platformCloseAsk_ = false;
        changed = true;
        if (unsaved == UnsavedPlatformChoice::Save) {
            if (auto r = ps.save(); r.ok()) {
                d.platform.message.clear();
                export_.invalidate();
                showSettings_ = false;
                notify("editor.settings_platform.say.platformSettingsSaved"_k, 0);
            } else {
                d.platform.message = r.error().message + " " + r.error().hint;
                open_settings(d.lastPlatformPage);
            }
        } else if (unsaved == UnsavedPlatformChoice::Discard) {
            ps.revert();
            showSettings_ = false;
        } else {
            open_settings(d.lastPlatformPage);
        }
    }

    const UnsavedPlatformChoice ai = std::exchange(d.aiChoice, UnsavedPlatformChoice::None);
    if (ai != UnsavedPlatformChoice::None) {
        aiCloseAsk_ = false;
        changed = true;
        if ((ai == UnsavedPlatformChoice::Save && save_ai_drafts()) || ai == UnsavedPlatformChoice::Discard)
            forget_ai_drafts();
        else
            open_settings(ai_draft_page());
    }

    const PlatformAct act = std::exchange(d.act, PlatformAct::None);
    changed = changed || act != PlatformAct::None;
    switch (act) {
        case PlatformAct::None: break;
        case PlatformAct::ChooseIcon: {
            std::string* path = platform_icon_path(ps.project, d.actArg);
            if (!path) break;
            const std::string assets = ps.project_dir() + "/assets";
            std::error_code ec;
            const std::string picked =
                pick_file("Choose a square PNG or JPG image",
                          stdfs::is_directory(fs::path_from_utf8(assets), ec) ? assets : ps.project_dir(), "Images",
                          {"png", "jpg", "jpeg"});
            if (picked.empty()) break;
            if (auto imported = import_icon_file(ps.project_dir(), picked); !imported.ok()) {
                notify(toolui::literal_text(imported.error().message + " " + imported.error().hint), 2);
            } else {
                *path = imported->relPath;
                if (imported->copied) notify(toolui::literal_text(imported->note), 0);
                d.icons.clear();
            }
            break;
        }
        case PlatformAct::ChooseJdk:
        case PlatformAct::ChooseSdk: {
            const bool jdk = act == PlatformAct::ChooseJdk;
            std::string& value = jdk ? ps.machine.androidJdk : ps.machine.androidSdk;
            const std::string picked =
                pick_folder(jdk ? "Choose the JDK folder (it has bin/java)" : "Choose the Android SDK folder",
                            value.empty() ? home_dir() : value);
            if (!picked.empty()) value = picked;
            break;
        }
        case PlatformAct::ChooseKeystore: {
            const std::string picked = pick_file("Choose the keystore", ps.project_dir(), "Keystores", {});
            if (!picked.empty())
                ps.project.android.signing.keystore = project_relative_or_absolute(ps.project_dir(), picked);
            break;
        }
        case PlatformAct::CreateKeystore:
            keystoreForm_ = default_keystore_form(ps.project_dir());
            keystoreError_.clear();
            keystoreOpen_ = true;
            break;
        case PlatformAct::ToolchainRefresh: d.toolchain.reset(); break;
        case PlatformAct::OpenSetup: open_setup_window(); break;
        case PlatformAct::Save:
            if (auto r = ps.save(); !r.ok()) {
                d.platform.message = r.error().message + " " + r.error().hint;
            } else {
                d.platform.message.clear();
                d.platform.backgroundMode = -1;
                d.icons.clear();
                d.rowsStale = true;
                export_.invalidate();  // the Export panel's rows read what was just saved
                notify("editor.settings_platform.say.platformSettingsSaved"_k, 0);
            }
            break;
        case PlatformAct::Revert:
            ps.revert();
            d.icons.clear();
            d.platform = {};
            break;
        case PlatformAct::Reload: reread_platform_project(); break;
        case PlatformAct::Close: request_close_platform_settings(); break;
        case PlatformAct::ShowError:
            d.window.go_to(d.actArg);
            changed = true;
            break;
    }
    if (d.setupAsked) {
        request_setup(*std::exchange(d.setupAsked, std::nullopt));
        changed = true;
    }
    if (changed && shell_) {
        shell_->ui().invalidate();
        wake_in(0.0, "panels");
    }
}

// factoria.json as it is now: the pictures and what each platform lacks are looked at again.
void Editor::reread_platform_project() {
    SettingsDock& d = settings_dock();
    platformSettings_.reload_project();
    d.icons.clear();
    d.rowsStale = true;
    d.platform.diskChanged = false;
}

void Editor::poll_platform_settings() {
    // A keystore that was being created finished: use it (fills the signing settings), or say why it failed.
    if (auto done = keystoreJob_.take_result()) {
        const KeystoreRequest req = keystoreRunning_;
        const KeystoreForm form = keystoreRunningForm_;
        keystoreRunning_.password.clear();
        keystoreRunningForm_.password.clear();
        keystoreRunningForm_.repeat.clear();
        if (!done->ok()) {
            keystoreError_ = done->error().message + " " + done->error().hint;
        } else {
            keystoreError_.clear();
            PlatformSettings& ps = platformSettings_;
            const std::string setting = project_relative_or_absolute(ps.project_dir(), req.path);
            ps.project.android.signing.keystore = setting;
            ps.project.android.signing.alias = req.alias;
            std::string text = "Created the keystore " + req.path + ".";
            if (form.remember) {
                ps.rememberPasswords = true;
                ps.machine.androidKeystorePassword = req.password;
                ps.machine.androidKeyPassword.clear();  // one password: the key uses the keystore's
            }
            if (form.gitignore && setting.rfind("/", 0) != 0 && !(setting.size() > 1 && setting[1] == ':'))
                if (std::string ignored = add_to_gitignore(ps.project_dir(), setting); !ignored.empty())
                    text += " " + ignored;
            text += " Press Save to keep it in the settings, and back the file up.";
            notify(toolui::literal_text(text), 0);
            keystoreForm_.password.clear();
            keystoreForm_.repeat.clear();
            keystoreOpen_ = false;
        }
        if (shell_) shell_->ui().invalidate();
        wake_in(0.0, "panels");
    }
    if (!settings_) return;
    SettingsDock& d = *settings_;
    bool news = d.icons.poll();
    if (d.toolchainJob.ready()) {
        d.toolchain = d.toolchainJob.take();
        news = true;
    }
    if (d.rowsJob.ready()) {
        d.rows = d.rowsJob.take();
        news = true;
    }
    if (d.platformRead.ready()) {
        take_platform_settings(d.platformRead.take());
        news = true;
    }
    if (news && shell_) {
        shell_->ui().invalidate();
        wake_in(0.0, "panels");
    }
    if (keystoreJob_.running()) wake_in(0.1, "settings");

    if (!platform_settings_shown() || !platformSettings_.loaded()) return;
    if (!files_due(platformPolled_, platformSeen_, 0.5)) return;
    if (platformSettings_.refresh_keystore() && shell_) {  // made or removed meanwhile
        shell_->ui().invalidate();
        wake_in(0.0, "panels");
    }
    if (platformSettings_.project_file_changed()) {  // an AI or another tool wrote factoria.json
        if (!platformSettings_.project_dirty()) {
            reread_platform_project();
            notify("editor.settings_platform.say.factoriaJsonChangedOnDisk"_k, 0);
        } else {
            d.platform.diskChanged = true;
        }
        if (shell_) shell_->ui().invalidate();
        wake_in(0.0, "panels");
    }
}

}  // namespace fa::editor
