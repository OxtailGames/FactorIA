// The page "Set up this computer" of the Settings window (File > Set Up This Computer..., the "Set up" buttons of the
// Export window and of the platform pages): what an export needs that is not part of FactorIA (the Android JDK + SDK, the
// players of other platforms, CMake, Xcode), with one button per component that installs it, and the license dialog that
// comes first. The logic is setup_job.h (fa::setup_status, fa::setup_install on a worker thread); this file declares it.
#include <algorithm>
#include <filesystem>

#include "editor_internal.h"
#include "fa/platform/clipboard.h"
#include "fa/toolui/widgets/basic.h"
#include "fa/toolui/widgets/feedback.h"
#include "fa/toolui/widgets/layout.h"
#include "fa/toolui/widgets/menus.h"
#include "panel_parts.h"
#include "settings_dock.h"
#include "shell.h"

namespace fa::editor {

namespace {

// A tooltip that wraps (the default one grows as wide as its text).
void tip(const std::string& text) {
    if (text.empty()) return;
    if (ImGui::BeginItemTooltip()) {
        ImGui::PushTextWrapPos(ImGui::GetFontSize() * 32.0f);
        ImGui::TextUnformatted(text.c_str());
        ImGui::PopTextWrapPos();
        ImGui::EndTooltip();
    }
}

void wrapped(const ImVec4& color, const std::string& text) {
    ImGui::PushStyleColor(ImGuiCol_Text, color);
    ImGui::TextWrapped("%s", text.c_str());
    ImGui::PopStyleColor();
}

void note(const std::string& text) {
    ImGui::PushStyleColor(ImGuiCol_Text, ImGui::GetStyleColorVec4(ImGuiCol_TextDisabled));
    ImGui::TextWrapped("%s", text.c_str());
    ImGui::PopStyleColor();
}

toolui::ColorRole state_ink(const SetupComponent& c) {
    using toolui::ColorRole;
    if (c.state == "installed") return ColorRole::Ok;
    if (c.state == "partial") return ColorRole::Text;
    // DXC is for contributors to the engine only: almost every user lacks it, and that is not a problem to paint red.
    if (c.state == "missing") return c.id == "dxc" ? ColorRole::TextDim : ColorRole::Danger;
    return ColorRole::TextDim;
}

// A wrapped line of data (a path, a problem, a step of a report).
void line_of(toolui::Ui& ui, std::string_view key, const std::string& text,
             toolui::ColorRole ink = toolui::ColorRole::Text) {
    toolui::NodeDesc desc;
    desc.kind = "label";
    desc.role = toolui::Role::Text;
    desc.text = toolui::literal_text(text);
    desc.look.wrap = true;
    desc.decor.ink = ink;
    desc.layout.shrink = 0.0f;
    ui.leaf(key, desc);
}

// "jdk" -> "JDK": the key of a component's path, as a label.
std::string path_label(const std::string& key) {
    if (key == "jdk") return "JDK";
    if (key == "sdk") return "Android SDK";
    if (key == "sdkmanager") return "sdkmanager";
    if (key == "mobile") return "Mobile libraries";
    if (key == "cmake") return "CMake";
    if (key == "developerDir") return "Developer folder";
    if (key == "player-windows") return "Windows player";
    if (key == "player-linux") return "Linux player";
    if (key == "player-macos") return "macOS player";
    return key;
}

}  // namespace

// ---- the editor's side ----------------------------------------------------------------------------------------------

SetupContext Editor::make_setup_context() {
    SetupContext c = setupTestContext_ ? *setupTestContext_ : SetupContext{};
    c.cache = setupCache_;  // the license text and the install read the same Android listing
    return c;
}

void Editor::open_setup_window() {
    open_settings("setup");
    if (!setupJob_.running() && !setupStatus_.refreshing()) setupStatus_.refresh(make_setup_context(), time_);
}

void Editor::request_setup(const SetupAction& action) {
    if (setupJob_.running()) {
        open_settings("setup");
        notify("A setup is running: wait for it, or cancel it in Set Up This Computer.", 1);
        return;
    }
    setupPending_ = action;
    if (action.component == "android" || find_vendor_sdk(action.component)) {
        // The Android SDK license is Google's agreement with the user, a vendor SDK's NVIDIA's, Intel's or AMD's: it is
        // shown, in full, before anything is downloaded.
        setupLicenseOpen_ = true;
        setupLicenseTick_ = false;
        if (setupLicense_.state() != SetupLicenseLoad::State::Ready || setupLicense_.component() != action.component) {
            setupLicense_.reset();
            setupLicense_.start(make_setup_context(), action.component);
        }
        if (shell_) shell_->ui().invalidate();
        wake_in(0.0, "panels");
        return;
    }
    start_setup_install(action, false);
}

void Editor::start_setup_install(const SetupAction& action, bool acceptLicenses) {
    setupPending_ = action;
    setupLast_.reset();
    setupScrollToReport_ = true;
    open_settings("setup");  // the progress and the report are shown there
    if (!setupJob_.start(action.options(acceptLicenses), make_setup_context())) {
        notify("A setup is already running.", 1);
        return;
    }
    FA_INFO("editor", "setting up {}", setup_what(action.component, action.platforms));
}

void Editor::poll_setup() {
    bool news = setupStatus_.poll();

    // The license text arrived (or failed). Licenses that are accepted already need no dialog: the install just starts.
    if (setupLicense_.poll()) {
        news = true;
        if (setupLicenseOpen_ && setupLicense_.state() == SetupLicenseLoad::State::NotNeeded) {
            setupLicenseOpen_ = false;
            setupLicense_.reset();
            start_setup_install(setupPending_, false);
        }
    }

    if (auto done = setupJob_.take_result()) {
        news = true;
        const int level =
            done->ok ? (done->report.warnings.empty() ? 0 : 1) : (done->cancelled || done->licenseRequired ? 1 : 2);
        notify(setup_summary(*done), level);
        if (done->licenseRequired &&
            (done->options.component == "android" || find_vendor_sdk(done->options.component))) {
            // The install refused: the license was not accepted (it changed, or the status was stale). Ask again.
            setupLicenseOpen_ = true;
            setupLicenseTick_ = false;
            setupLicense_.reset();
            setupLicense_.start(make_setup_context(), done->options.component);
        }
        const bool changed = done->ok && !done->report.steps.empty();
        setupLast_ = std::move(done);
        setupScrollToReport_ = true;
        if (!shell_ || !shell_->shown("settings")) open_settings("setup");
        setupRefreshAgain_ = true;  // look at the computer again, as soon as no other look is in flight
        exportChecked_ = -100;      // the Export rows may be ready now
        if (settings_) {
            settings_->setupHome.clear();  // the folder may have been created by it
            settings_->rowsStale = true;   // what each platform lacks is looked at again
        }
        if (changed && platformSettings_.loaded() && !platformSettings_.machine_dirty()) {
            platformSettings_.reload_machine();  // setup wrote the JDK and SDK it installed into export.json
            if (settings_) settings_->toolchain.reset();
        }
    }
    if (news) {
        if (shell_) shell_->ui().invalidate();
        wake_in(0.0, "panels");
    }

    // What the windows that show the status need: fresh while one of them is open, never while an install changes the folders.
    const bool page = shell_ && settings_ && shell_->shown("settings") && settings_->window.page() == "setup";
    const bool wanted = page || showExport_ || platform_settings_shown();
    if (!setupJob_.running() && !setupStatus_.refreshing() &&
        (setupRefreshAgain_ || (wanted && setupStatus_.stale(time_, 20.0)))) {
        setupRefreshAgain_ = false;
        setupStatus_.refresh(make_setup_context(), time_);
    }
}

void Editor::draw_setup_buttons(const std::string& platform, const char* idPrefix, bool explain) {
    if (!setupStatus_.has()) return;
    const ExportStatus* row = nullptr;
    const auto& targets = export_targets();
    for (size_t i = 0; i < targets.size() && i < exportStatus_.size(); ++i)
        if (platform == targets[i].platform) row = &exportStatus_[i];
    if (!row) return;
    const bool busy = setupJob_.running();
    const std::vector<SetupAction> actions = setup_actions_for_row(platform, *row, setupStatus_.status());
    if (explain && !row->ready && !actions.empty()) wrapped(kStatusWarn, export_error_text(row->error));
    for (const SetupAction& a : actions) {
        ImGui::PushID(a.key.c_str());
        if (!a.why.empty()) note(a.why);
        ImGui::BeginDisabled(busy);
        if (ImGui::Button(a.label.c_str())) request_setup(a);
        ImGui::EndDisabled();
        at_track(std::string("setup:") + idPrefix + ":" + platform + ":" + a.key, !busy);
        tip(busy ? std::string("A setup is already running (Set Up This Computer shows it).") : a.tooltip);
        ImGui::PopID();
    }
}

// ---- the page -------------------------------------------------------------------------------------------------------

void Editor::settings_setup_page(SettingsForm& form) {
    using namespace toolui;
    Ui& ui = form.ui;
    SettingsDock& d = settings_dock();
    const bool busy = setupJob_.running();
    const bool refreshing = setupStatus_.refreshing();
    const SetupStatus& status = setupStatus_.status();

    form.note("intro", "editor.settings.setup.intro"_k);
    form.row("setup.folder", [&] {
        Layout words;
        words.gap = Space::X4;
        words.grow = 1.0f;
        ui.column("words", words);
        if (!setupStatus_.has()) {
            ui.text("checking", "editor.settings.setup.checking"_k);
        } else {
            if (d.setupHome != status.home) {  // one look at the disk, kept until an install finishes
                d.setupHome = status.home;
                std::error_code ec;
                d.setupHomeExists = std::filesystem::is_directory(utf8_path(status.home), ec);
            }
            line_of(ui, "home", status.home);
            ButtonProps show;
            show.name = literal_text(std::string("Show in ") + file_manager_name());
            show.enabled = d.setupHomeExists;
            show.reason = "editor.settings.setup.nothingInstalled"_k;
            show.tooltip = "editor.settings.setup.showTip"_k;
            Layout own;
            own.direction = Direction::Row;
            ui.row("do", own);
            if (form.button("show", "setup:show-folder", show))
                if (std::string why = open_in_file_manager(status.home); !why.empty()) notify(why, 1);
            ui.close();
        }
        ui.close();
    });
    Layout bar;
    bar.direction = Direction::Row;
    bar.gap = Space::X8;
    bar.shrink = 0.0f;
    ui.row("again", bar);
    ButtonProps again;
    again.name = "editor.settings.setup.checkAgain"_k;
    again.enabled = !busy && !refreshing;
    again.reason = busy ? "editor.settings.platform.setupBusy"_k : "editor.settings.setup.checking"_k;
    again.tooltip = "editor.settings.setup.checkAgainTip"_k;
    if (form.button("refresh", "setup:refresh", again)) {
        setupStatus_.refresh(make_setup_context(), time_);
        ui.invalidate();
    }
    if (refreshing && setupStatus_.has()) ui.text("looking", "editor.settings.setup.checking"_k);
    ui.close();

    // One block per component.
    Layout buttons;  // its own line, so that a button is as wide as its words
    buttons.direction = Direction::Row;
    buttons.shrink = 0.0f;
    for (const SetupComponent& c : status.components) {
        const std::string id = "setup." + c.id;
        const auto declare = [&] {
            line_of(ui, "title", c.title);
            std::string state = setup_state_label(c.state);
            const std::string size = setup_size_text(c.installSizeMb);
            if (!size.empty() && c.state != "installed")
                state += "  -  " + std::string(ui.strings().resolve("editor.settings.setup.download"_k)) + " " + size;
            line_of(ui, "state", state, state_ink(c));
            line_of(ui, "details", c.details, ColorRole::TextDim);
            int n = 0;
            for (const auto& [key, value] : c.paths)
                line_of(ui, "path" + std::to_string(n++), path_label(key) + ": " + value, ColorRole::TextDim);
            for (const std::string& p : c.problems)
                line_of(ui, "problem" + std::to_string(n++), "- " + p, ColorRole::Danger);
            if (const std::optional<SetupAction> action = setup_action_for_component(c, status.home)) {
                ButtonProps install;
                install.name = literal_text(action->label);
                install.enabled = !busy;
                install.reason = "editor.settings.platform.setupBusy"_k;
                install.tooltip = literal_text(action->tooltip);
                ui.row("do", buttons);
                if (form.button("install", "setup:install:" + c.id, install)) d.setupAsked = *action;
                ui.close();
            }
        };
        form.block(id, declare);
    }

    // The install that runs, or the report of the last one.
    if (busy) {
        const SetupInstallOptions o = setupJob_.options();
        const std::string what = setup_what(o.component, o.platforms);
        const std::string doing =
            std::string(ui.strings().resolve(setupJob_.cancelling() ? "editor.settings.setup.cancelling"_k
                                                                    : "editor.settings.setup.settingUp"_k)) +
            " " + what + "...";
        line_of(ui, "doing", doing);
        form.mark("setup:report", "doing");
        const double fraction = setupJob_.fraction();
        ProgressProps bar_;
        bar_.name = literal_text(doing);
        bar_.value = fraction >= 0.0 ? static_cast<float>(fraction) : 0.0f;
        bar_.showPercent = fraction >= 0.0;
        progress(ui, "progress", bar_);
        form.mark("setup:progress", "progress");
        const std::string latest = setupJob_.progress_line();
        line_of(ui, "latest",
                latest.empty() ? std::string(ui.strings().resolve("editor.settings.setup.working"_k)) : latest,
                ColorRole::TextDim);
        wake_in(0.1, "set up");  // the lines and the bar move while the page is on screen
        ButtonProps cancel;
        cancel.name = "editor.settings.setup.cancel"_k;
        cancel.enabled = !setupJob_.cancelling();
        cancel.reason = "editor.settings.setup.cancelling"_k;
        cancel.tooltip = "editor.settings.setup.cancelTip"_k;
        if (form.button("cancel", "setup:cancel", cancel)) {
            setupJob_.cancel();
            ui.invalidate();
        }
        const std::vector<std::string> lines = setupJob_.recent_lines();
        if (!lines.empty()) {
            SectionProps log;
            log.name = "editor.settings.setup.log"_k;
            log.defaultOpen = false;
            section(ui, "log", log, [&] {
                ScrollAreaProps area;
                area.name = "editor.settings.setup.log"_k;
                area.focusable = true;
                area.layout.height = 180.0f;
                area.layout.shrink = 0.0f;
                const std::string areaId = ui.child_id("lines");
                const Rect outer = ui.last_rect(areaId), content = ui.last_rect(areaId + "/content");
                const bool atBottom =
                    ui.scroll_offset(areaId).y * ui.scale() >= content.h - outer.h - 4.0f * ui.scale();
                scroll_area_begin(ui, "lines", area);
                ui.column("content", Layout{});
                for (std::size_t i = 0; i < lines.size(); ++i) line_of(ui, "l" + std::to_string(i), lines[i]);
                ui.close();
                scroll_area_end(ui);
                const std::uint64_t added = setupJob_.line_count();  // the list itself stops growing
                if (atBottom && d.setupLogSeen != added) {  // follow the newest line unless it was scrolled up
                    d.setupLogSeen = added;
                    ui.set_scroll(areaId, {0.0f, 1e6f});
                }
            });
            form.mark("setup:log", "log");
        }
    } else if (!setupLast_) {
        form.note("idle", "editor.settings.setup.idle"_k);
    } else {
        const SetupOutcome& o = *setupLast_;
        const std::string what = setup_what(o.options.component, o.options.platforms);
        Layout words;
        words.gap = Space::X4;
        words.shrink = 0.0f;
        ui.column("report", words);
        int n = 0;
        const auto put = [&](const std::string& text, ColorRole ink = ColorRole::Text) {
            line_of(ui, "r" + std::to_string(n++), text, ink);
        };
        const auto steps = [&] {
            for (const SetupStep& s : o.report.steps)
                put("- " + s.title + ": " + s.outcome + (s.detail.empty() ? "" : " - " + s.detail));
        };
        if (o.ok) {
            put(setup_summary(o), ColorRole::Ok);
            steps();
            for (const auto& [key, value] : o.report.paths) put(path_label(key) + ": " + value, ColorRole::TextDim);
            for (const std::string& w : o.report.warnings) put(w, ColorRole::Danger);
            if (!o.report.nextSteps.empty()) {
                put(std::string(ui.strings().resolve("editor.settings.setup.nextSteps"_k)));
                for (std::size_t i = 0; i < o.report.nextSteps.size(); ++i)
                    put(std::to_string(i + 1) + ". " + o.report.nextSteps[i]);
            }
        } else if (o.cancelled) {
            put("Setup of " + what + " cancelled. Nothing was installed by it.", ColorRole::Danger);
        } else if (o.licenseRequired) {
            put("The " + setup_license_name(o.options.component) +
                    " license has to be accepted before anything is downloaded. Press Install again to read it.",
                ColorRole::Danger);
        } else {
            put("Setup of " + what + " failed: " + o.error, ColorRole::Danger);
            if (!o.hint.empty()) put("How to fix it: " + o.hint, ColorRole::TextDim);
            steps();
        }
        ui.close();
        form.mark("setup:report", "report");
        ButtonProps copy;
        copy.name = "editor.settings.setup.copy"_k;
        if (form.button("copy", "setup:copy-report", copy)) {
            ui.clipboard().set(setup_report_text(o));
            notify("Setup report copied", 0);
        }
    }
}

// ---- the license of the Android SDK or a vendor SDK -----------------------------------------------------------------

void Editor::declare_setup_license(std::vector<std::pair<std::string, std::string>>& nodes) {
    using namespace toolui;
    Ui& ui = shell_->ui();
    SettingsDock& d = settings_dock();
    if (!setupLicenseOpen_) return;
    using State = SetupLicenseLoad::State;
    const State state = setupLicense_.state();
    const bool ready = state == State::Ready && !setupLicense_.licenses().empty();
    const std::string licenseName = setup_license_name(setupPending_.component);
    const float scale = std::max(ui.scale(), 0.01f);

    DialogProps props;
    props.title = literal_text(licenseName + " license");
    props.layout.width = std::clamp(ui.frame_size().width / scale - 40.0f, 200.0f, 780.0f);
    DialogButton accept;
    accept.key = "accept";
    accept.name = "editor.settings.setup.accept"_k;
    accept.enabled = ready && setupLicenseTick_;
    accept.reason = "editor.settings.setup.tickFirst"_k;
    DialogButton decline;
    decline.key = "decline";
    decline.name = "editor.settings.setup.decline"_k;
    decline.cancel = true;
    props.buttons = {accept, decline};

    DialogResult result = dialog_begin(ui, "setupLicense", props);
    line_of(ui, "about",
            setupPending_.component == "android"
                ? std::string(ui.strings().resolve("editor.settings.setup.androidLicense"_k))
                : "Installing " + licenseName +
                      " downloads the vendor's SDK, which comes with a license agreement between you and the vendor; "
                      "what it asks of your game is at the top of the text. Read it, and accept it to continue. "
                      "FactorIA never accepts it for you, and nothing is downloaded before you do.",
            ColorRole::TextDim);
    if (ready) {
        const SetupLicense& lic = setupLicense_.licenses().front();
        line_of(ui, "licenseTitle", lic.title.empty() ? licenseName + " license" : lic.title);
        // The full text in a box of its own, read-only, scrolling.
        ScrollAreaProps area;
        area.name = literal_text(licenseName + " license");
        area.focusable = true;
        area.layout.height = std::clamp(ui.frame_size().height / scale - 300.0f, 100.0f, 360.0f);
        area.layout.shrink = 0.0f;
        nodes.emplace_back("setup:license-text", ui.child_id("text"));
        scroll_area_begin(ui, "text", area);
        std::size_t pos = 0;
        int n = 0;
        while (pos <= lic.text.size()) {
            std::size_t end = lic.text.find('\n', pos);
            if (end == std::string::npos) end = lic.text.size();
            std::string paragraph = lic.text.substr(pos, end - pos);
            while (!paragraph.empty() && paragraph.back() == '\r') paragraph.pop_back();
            if (!paragraph.empty()) line_of(ui, "p" + std::to_string(n++), paragraph);
            if (end == lic.text.size()) break;
            pos = end + 1;
        }
        scroll_area_end(ui);
    } else if (state == State::Failed) {
        line_of(ui, "error", setupLicense_.error(), ColorRole::Danger);
        ButtonProps retry;
        retry.name = "editor.settings.setup.tryAgain"_k;
        if (button(ui, "retry", retry).clicked) {
            setupLicense_.reset();
            setupLicense_.start(make_setup_context(), setupPending_.component);
            ui.invalidate();
        }
        nodes.emplace_back("setup:license-retry", ui.child_id("retry"));
    } else {
        ui.text("loading", "editor.settings.setup.loading"_k);
        nodes.emplace_back("setup:license-loading", ui.child_id("loading"));
    }
    CheckboxProps tick;
    tick.name = "editor.settings.setup.haveRead"_k;
    tick.value = ready && setupLicenseTick_ ? CheckState::On : CheckState::Off;
    tick.enabled = ready;
    tick.reason = "editor.settings.setup.loading"_k;
    if (const CheckResult r = checkbox(ui, "tick", tick); r.changed) {
        setupLicenseTick_ = r.checked;
        ui.invalidate();
    }
    nodes.emplace_back("setup:license-check", ui.child_id("tick"));
    line_of(ui, "nothing", std::string(ui.strings().resolve("editor.settings.setup.nothingIfDecline"_k)),
            ColorRole::TextDim);
    dialog_end(ui, props, result);
    const std::string dialog = ui.child_id("setupLicense");
    nodes.emplace_back("setup:license", dialog);
    nodes.emplace_back("setup:license-accept", dialog + "/buttons/accept");
    nodes.emplace_back("setup:license-decline", dialog + "/buttons/decline");
    if (result.chosen == "accept") d.setupAnswer = 1;
    if (result.chosen == "decline") d.setupAnswer = -1;
}

// After the build: the answer to the license (it opens the page, which cannot be done while the frame is declared).
void Editor::run_setup_act() {
    const int answer = std::exchange(settings_dock().setupAnswer, 0);
    if (answer == 0 || !setupLicenseOpen_) return;
    const std::string licenseName = setup_license_name(setupPending_.component);
    // Checked again: what was read must still be there, and the box ticked.
    const bool ready = setupLicense_.state() == SetupLicenseLoad::State::Ready && setupLicenseTick_;
    if (answer > 0 && !ready) return;
    setupLicenseOpen_ = false;
    setupLicense_.reset();
    setupLicenseTick_ = false;
    if (answer > 0)
        start_setup_install(setupPending_, true);  // the user agreed: the only place acceptLicenses is true
    else
        notify("Nothing was installed: the " + licenseName + " license was declined.", 1);
    if (shell_) shell_->ui().invalidate();
    wake_in(0.0, "panels");
}

}  // namespace fa::editor
