// The editor's main menu: the tree built from the editor's state (build_main_menu) and the two ways it is shown (draw_main_menu):
// the system menu bar on macOS (native_menu_apple.mm), a bar of the window elsewhere (menu_bar.cpp). See menu_model.h.
#include "fa/core/engine_version.h"
#include "editor_internal.h"
#include "editor_strings.h"
#include "project_windows.h"
#include "menu_bar.h"
#include "fa/core/build_info.h"
#include "fa/tooling/docs.h"
#include "native_menu.h"
#include "recent_projects.h"
#include "sokol_app.h"

namespace fa::editor {

using toolui::operator""_k;

const toolui::Strings& Editor::menu_words() const {
    if (shell_) return shell_->strings();
    static const toolui::Strings english = [] {
        toolui::Strings out;
        add_editor_strings(out);
        return out;
    }();
    return english;
}

const std::string& Editor::said(toolui::TextKey key) {
    const toolui::Strings& words = menu_words();
    if (saidGeneration_ != words.generation()) {
        said_.clear();
        saidGeneration_ = words.generation();
    }
    auto [it, added] = said_.try_emplace(key.key());
    if (added) it->second = words.resolve(key);
    return it->second;
}

menu::MainMenu Editor::build_main_menu(bool native) {
    using menu::Item;
    const bool have = engine_ != nullptr;
    const bool editing = have && play_ == PlayState::Edit;
    const toolui::Strings& strings = menu_words();
    // An item's key stays its English words (or its autotest name), so node ids are the same in every language.
    const auto words = [&strings](const toolui::Text& text) { return strings.resolve(text); };
    const auto named = [&strings](Item item, const toolui::Text& name) {
        item.key = item.searchAlso = strings.resolve_english(name);
        return item;
    };
    const auto action = [&](const toolui::Text& name, std::function<void()> run, bool enabled = true) {
        return named(menu::action(words(name), std::move(run), enabled), name);
    };
    const auto submenu = [&](const toolui::Text& name, std::vector<Item> items) {
        return named(menu::submenu(words(name), std::move(items)), name);
    };
    const auto lazy = [&](const toolui::Text& name, std::function<std::vector<Item>()> items, bool enabled) {
        return named(menu::lazy_submenu(words(name), std::move(items), enabled), name);
    };
    auto with = [&words](Item i, std::string at, const toolui::Text& tip = {}) {
        i.atName = std::move(at);
        if (!i.atName.empty()) i.key.clear();  // the autotest name is its key
        i.tooltip = tip.empty() ? std::string() : words(tip);
        return i;
    };
    const auto doc_item = [&](const toolui::Text& label, const char* page) {
        return action(label, [this, page] { open_help(page); });
    };

    // ---- File
    std::vector<Item> file;
    const auto projects = [this] {
        leave_welcome_settings();
        showProjectDialog_ = true;
    };
    file.push_back(action("editor.menu.item.newProject"_k, projects));
    file.push_back(action("editor.menu.item.openProject"_k, projects));
    file.push_back(lazy(
        "editor.menu.item.recentProjects"_k,
        [this] {
            std::vector<Item> items;
            for (std::size_t i = 0; i < recentProjects_.size() && i < kRecentProjectsInMenu; ++i)  // the wall shows all
                items.push_back(menu::action(recentProjects_[i], [this, r = recentProjects_[i]] { open_project(r); }));
            return items;
        },
        !recentProjects_.empty()));
    file.push_back(menu::separator());
    Item save = action("editor.menu.item.save"_k, [this] { save_focused_document(); }, editing);
    save.shortcut = "Ctrl+S";
    save.yieldsToText = true;
    file.push_back(with(std::move(save), "menu:save"));
    file.push_back(action(
        "editor.menu.item.reloadScene"_k,
        [this] {
            if (has_unsaved_scene())
                showReloadConfirm_ = true;
            else
                reload_scene_from_disk();
        },
        have));
    file.push_back(with(action(
                            "editor.menu.item.validateProject"_k, [this] { validate_now(); }, have),
                        "menu:validate", "editor.menu.tip.runFactoriaValidateOnThe"_k));
    // The scene list is read from disk only when the submenu opens.
    file.push_back(lazy(
        "editor.menu.item.openScene"_k,
        [this] {
            std::vector<Item> items;
            for (const auto& f : fs::list("", true))
                if (f.size() > 11 && f.ends_with(".scene.json") && f[0] != '.') {
                    Item i = menu::action(f, [this, f] {
                        if (has_unsaved_scene())
                            pendingScene_ = f;
                        else
                            open_scene(f);
                    });
                    i.checked = f == scenePath_;
                    items.push_back(std::move(i));
                }
            return items;
        },
        have));
    file.push_back(menu::separator());
    file.push_back(with(action(
                            "editor.menu.item.saveScreenshot"_k, [this] { take_screenshot(); }, have),
                        "menu:screenshot", "editor.menu.tip.saveTheGameViewAs"_k));
    file.push_back(action("editor.menu.item.openScreenshotsFolder"_k, [this] { open_screenshots_folder(); }, have));
    file.push_back(with(action(
                            "editor.menu.item.exportGame"_k, [this] { open_export_window(); }, have),
                        "", "editor.menu.tip.packageTheGameForWindows"_k));
    file.push_back(with(action(
                            "editor.menu.item.playOnPhone"_k, [this] { open_phone_window(); }, have),
                        "menu:play-phone", "editor.menu.tip.playTheWebBuildOn"_k));
    file.push_back(with(action(
                            "editor.menu.item.platformSettings"_k, [this] { open_platform_settings(); }, have),
                        "menu:platform-settings", "editor.menu.tip.theGameIconAndWhat"_k));
    file.push_back(with(action(
                            "editor.menu.item.graphicsSettings"_k, [this] { open_settings("graphics"); }, have),
                        "menu:graphics", "editor.menu.tip.theProjectSGraphicsQuality"_k));
    file.push_back(with(action("editor.menu.item.feedbackSettings"_k, [this] { open_share_settings(); }),
                        "menu:feedback-settings", "editor.menu.tip.shareWhatTheEngineLacked"_k));
    file.push_back(with(action(
                            "editor.menu.item.projectTrust"_k,
                            [this] {
                                open_settings("trust");  // the page says "checking" until the check is done
                                trust_check_start(TrustCheck::Menu);
                            },
                            have),
                        "menu:project-trust", "editor.menu.tip.whetherThisProjectMayRun"_k));
    file.push_back(with(action("editor.menu.item.setUpThisComputer"_k, [this] { open_setup_window(); }), "menu:setup",
                        "editor.menu.tip.installWhatAnExportNeeds"_k));
    Item interfaceItem = action("editor.menu.item.interfaceSettings"_k, [this] { open_interface_settings(); });
    if (!native) interfaceItem.shortcut = "Ctrl+,";  // on macOS the app menu's Settings... has Cmd+,
    file.push_back(
        with(std::move(interfaceItem), "menu:interface-settings", "editor.menu.tip.theEditorItselfDarkOr"_k));
    if (!native) {  // on macOS Quit is in the app menu
        file.push_back(menu::separator());
        file.push_back(action("editor.menu.item.quit"_k, [] { sapp_request_quit(); }));
    }

    // ---- Edit
    std::vector<Item> edit;
    // A tab of a project's file editor that has the keyboard answers for its own document.
    const std::optional<bool> fileUndo = projectWindows_ ? projectWindows_->focused_can_undo(false) : std::nullopt;
    const std::optional<bool> fileRedo = projectWindows_ ? projectWindows_->focused_can_undo(true) : std::nullopt;
    Item undoItem =
        action("editor.menu.item.undo"_k, [this] { undo(); }, fileUndo ? *fileUndo : editing && !undo_.empty());
    undoItem.shortcut = "Ctrl+Z";
    undoItem.yieldsToText = true;
    edit.push_back(with(std::move(undoItem), "menu:undo"));
    Item redoItem =
        action("editor.menu.item.redo"_k, [this] { redo(); }, fileRedo ? *fileRedo : editing && !redo_.empty());
    redoItem.shortcut = "Ctrl+Y";
    redoItem.macShortcut = "Ctrl+Shift+Z";  // the Mac's redo
    redoItem.yieldsToText = true;
    edit.push_back(std::move(redoItem));
    edit.push_back(menu::separator());
    // Copy, Cut, Paste and Duplicate of entities. The native macOS menu shows no key for the first three (it would take Cmd+C
    // from the other panels); the keys work in the Hierarchy and the Viewport.
    const bool haveSelection = editing && !selection_peek().empty();
    const std::string clipTip = native ? words("editor.menu.tip.nativeClipboardShortcuts"_k) : std::string();
    Item copyItem = action("editor.menu.item.copy"_k, [this] { entity_copy(); }, haveSelection);
    if (!native) copyItem.shortcut = "Ctrl+C";
    edit.push_back(with(std::move(copyItem), "menu:copy",
                        toolui::Text("editor.menu.tip.putsTheSelectedEntitiesWith"_k, Json{{"clipTip", clipTip}})));
    Item cutItem = action("editor.menu.item.cut"_k, [this] { entity_cut(); }, haveSelection);
    if (!native) cutItem.shortcut = "Ctrl+X";
    edit.push_back(with(std::move(cutItem), "menu:cut", "editor.menu.tip.copyThenDeleteTheSelected"_k));
    Item pasteItem = action("editor.menu.item.paste"_k, [this] { entity_paste(); }, editing && clipboard_has_text());
    if (!native) pasteItem.shortcut = "Ctrl+V";
    edit.push_back(with(std::move(pasteItem), "menu:paste", "editor.menu.tip.createsTheEntitiesOnThe"_k));
    edit.push_back(with(action(
                            "editor.menu.item.duplicate"_k, [this] { hierarchy_duplicate_selection(); }, haveSelection),
                        "menu:duplicate", "editor.menu.tip.aCopyOfEverySelected"_k));
    edit.push_back(menu::separator());
    const int lastRun = ai_last_revertable_run();
    edit.push_back(with(action(
                            "editor.menu.item.revertLastAiRun"_k,
                            [this] { ai_revert_request(chat_.current().id, ai_last_revertable_run()); },
                            editing && !ai_chat_busy(chat_.current().id) && lastRun >= 0),
                        "menu:revert-ai", "editor.menu.tip.putsTheProjectSFiles"_k));

    // ---- Play
    std::vector<Item> playMenu;
    playMenu.push_back(
        with(action(
                 "editor.menu.item.playFromHereShiftF5"_k, [this] { play_from_viewport_centre(); }, editing && have),
             "menu:play-from-here", "editor.menu.tip.playWithThePlayerS"_k));
    playMenu.push_back(with(action(
                                "editor.menu.item.stepOneFrameF10"_k, [this] { step_once(); },
                                have && !(play_ == PlayState::Edit && ai_running())),
                            "menu:play-step", "editor.menu.tip.advanceExactlyOneFixedFrame"_k));
    playMenu.push_back(
        with(action(
                 "editor.menu.item.stepBackF8"_k, [this] { timebar_step_back(); }, have && play_ != PlayState::Edit),
             "menu:play-step-back", "editor.menu.tip.pausesTheGameAndShows"_k));
    menu::Item fullPlay =
        with(action("editor.menu.item.playTakesTheWholeWindow"_k, [this] { playFullWindow_ = !playFullWindow_; }),
             "menu:play-full", "editor.menu.tip.onWhileTheGamePlays"_k);
    fullPlay.checked = playFullWindow_;
    playMenu.push_back(std::move(fullPlay));
    menu::Item keepPast = with(action("editor.menu.item.keepThePastWhilePlaying"_k, [this] { timebar_toggle_keep(); }),
                               "menu:play-keep-past", "editor.menu.tip.whileTheGamePlaysHere"_k);
    keepPast.checked = timebarPrefs_.keep;
    playMenu.push_back(std::move(keepPast));
    playMenu.push_back(
        with(action(
                 "editor.menu.item.letTheAiPlay"_k, [this] { start_auto_play(); }, editing && !autoPlay_.running()),
             "menu:play-auto", "editor.menu.tip.aBotPlaysTheProject"_k));
    playMenu.push_back(with(action(
                                "editor.menu.item.playSessions"_k, [this] { open_reports("sessions"); }, have),
                            "menu:play-sessions", "editor.menu.tip.theSessionsYouRecordedWith"_k));

    // ---- AI
    std::vector<Item> ai;
    ai.push_back(with(action("editor.menu.item.aiSettings"_k, [this] { open_settings("roles"); }), "menu:ai-settings",
                      "editor.menu.tip.theRolesWhichProviderAnd"_k));
    const bool detected = aiDetected_.load();
    // The providers are looked for when a project opens; on the start screen the page does it.
    Item roles = with(
        action("editor.menu.item.roles"_k, [this] { open_settings("roles"); }, !have || detected), "menu:ai-roles");
    roles.tooltipFn = [this, detected, have] {
        if (!detected && have) return menu_words().resolve("editor.menu.tip.readingAiSettings"_k);
        return menu_words().resolve(
            toolui::Text("editor.menu.tip.rolesTooltip"_k, Json{{"roles", ai_roles_summary()}}));
    };
    ai.push_back(std::move(roles));
    // The sheets are a view of the assistant's panel: chosen again while in front, the conversation comes back.
    const bool sheets = review_.show && shell_ && shell_->shown("ai");
    Item review = action("editor.menu.item.review"_k, [this, sheets] {
        if (sheets)
            close_review();
        else
            open_review();
    });
    review.checked = sheets;
    ai.push_back(with(std::move(review), "menu:review", "editor.menu.tip.theReviewSheetsNCandidates"_k));
    ai.push_back(with(action(
                          "editor.menu.item.memory"_k, [this] { open_ai_memory(); }, !projectDir_.empty()),
                      "menu:ai-memory", "editor.menu.tip.whatTheAssistantRemembersAbout"_k));

    // ---- Help
    std::vector<Item> help;
    help.push_back(with(action(
                            "editor.menu.item.documentation"_k, [this] { open_help({}); }, true),
                        "menu:documentation", "editor.menu.tip.theDocumentationBuiltIntoThe"_k));
    help.push_back(with(action(
                            "editor.menu.item.engineFeedback"_k, [this] { open_feedback(); }, engine_ != nullptr),
                        "menu:engine-feedback", "editor.menu.tip.whatTheEngineLackedIn"_k));
    help.push_back(doc_item("editor.menu.item.aiProvidersSetup"_k, "ai-providers"));
    help.push_back(doc_item("editor.menu.item.scriptingGuide"_k, "scripting"));
    help.push_back(doc_item("editor.menu.item.engineFeedbackGuide"_k, "engine-feedback"));
    if (!update_repo().empty()) {  // a downloaded package; builds from source and the AppImage do not update themselves
        Item check = with(action("editor.menu.item.checkForUpdates"_k, [this] { start_update_check(true); }),
                          "menu:check-updates", "editor.menu.tip.askGithubNowWhetherA"_k);
        // Asked each time the menu is shown (and when the native macOS menu opens), not only when the frame built it:
        // the check ends on its own thread, and an idle editor draws no frame in between.
        check.enabledFn = [this] { return updateStage_ == UpdateStage::Idle && !updateChecking_; };
        help.push_back(std::move(check));
        Item atStart = action("editor.menu.item.checkForUpdatesWhenThe"_k, [this] {
            updateCheckAtStart_ = !updateCheckAtStart_;
            if (autotest_) return;  // the autotest never touches the user's files
            if (auto r = set_update_check_enabled(update_settings_file(), updateCheckAtStart_); !r)
                notify(toolui::Text("editor.menu.say.cannotSaveThisSetting"_k, Json{{"error", r.error().to_string()}}),
                       1);
        });
        atStart.checked = updateCheckAtStart_;
        atStart.atName = "menu:update-check-at-start";
        atStart.key.clear();
        atStart.tooltip = words("editor.menu.tip.updatesAtStart"_k);
        help.push_back(std::move(atStart));
    }

    menu::MainMenu m;
    m.items.push_back(with(submenu("editor.menu.item.file"_k, std::move(file)), "menu:file"));
    m.items.push_back(with(submenu("editor.menu.item.edit"_k, std::move(edit)), "menu:edit"));
    m.items.push_back(with(submenu("editor.menu.item.play"_k, std::move(playMenu)), "menu:play"));
    m.items.push_back(with(submenu("editor.menu.item.ai"_k, std::move(ai)), "menu:ai"));
    if (native) {
        // A system menu bar cannot hold a click item: Export is a menu of its own, with the shortcut.
        Item exp = with(action(
                            "editor.menu.item.exportGame"_k, [this] { open_export_window(); }, have),
                        "menu:export", "editor.menu.tip.packageTheGameForWindows"_k);
        exp.shortcut = "Ctrl+E";
        std::vector<Item> items;
        items.push_back(std::move(exp));
        m.items.push_back(submenu("editor.menu.item.export"_k, std::move(items)));
    }
    m.items.push_back(submenu("editor.menu.item.help"_k, std::move(help)));
    if (!native) {
        // Not a menu: a click on the bar itself, always in reach.
        m.items.push_back(with(action(
                                   "editor.menu.item.exportGame2"_k, [this] { open_export_window(); }, have),
                               "menu:export", "editor.menu.tip.packageTheGameForWindows2"_k));
        // The engine version at the right end of the bar, so it is always clear which FactorIA is running.
        m.trailing = std::string("FactorIA ") + FA_ENGINE_VERSION;
        m.trailingTooltip = words(toolui::Text("editor.menu.tip.versionAndBuild"_k,
                                               Json{{"version", FA_ENGINE_VERSION}, {"build", build_fingerprint()}}));
        m.trailingAtName = "menu:version";
    }
    return m;
}

void Editor::draw_main_menu() {
    // The system menu bar is built again in the new language: its own items do not follow the tree.
    if (nativeMenu_ && nativeMenuLanguage_ != menu_words().language()) {
        nativeMenu_.reset();
        nativeMenuChecked_ = false;
    }
    if (!nativeMenuChecked_) {
        nativeMenuLanguage_ = menu_words().language();
        nativeMenuChecked_ = true;
        // The autotest clicks the window's bar; FA_EDITOR_NATIVE_MENU=0 asks for it too.
        if (!autotest_ && native_menu_wanted()) {
            NativeAppMenuSpec spec;
            const toolui::Strings& words = menu_words();
            spec.words.about = words.resolve("editor.menu.system.about"_k);
            spec.words.settings = words.resolve("editor.menu.system.settings"_k);
            spec.words.services = words.resolve("editor.menu.system.services"_k);
            spec.words.hide = words.resolve("editor.menu.system.hide"_k);
            spec.words.hideOthers = words.resolve("editor.menu.system.hideOthers"_k);
            spec.words.showAll = words.resolve("editor.menu.system.showAll"_k);
            spec.words.quit = words.resolve("editor.menu.system.quit"_k);
            spec.words.window = words.resolve("editor.menu.system.window"_k);
            spec.words.minimize = words.resolve("editor.menu.system.minimize"_k);
            spec.words.zoom = words.resolve("editor.menu.system.zoom"_k);
            spec.words.bringAllToFront = words.resolve("editor.menu.system.bringAllToFront"_k);
            spec.version = FA_ENGINE_VERSION;
            spec.build = build_fingerprint();
            spec.openSettings = [this] { open_interface_settings(); };
            spec.quit = [] { sapp_request_quit(); };
            nativeMenu_ = make_native_menu(spec);
        }
    }
    if (!nativeMenu_) return;  // the window's own bar is declared with the frame (declare_main_menu)
    nativeMenu_->update(build_main_menu(true), typing());
    if (nativeMenu_->drain() > 0) scenePicture_.touch();  // what the user picked in the system menu
}

float Editor::menu_bar_height() const {
    // While the game has the whole window there is no bar.
    if (nativeMenu_ || full_play()) return 0.0f;
    return (shell_ ? shell_->theme() : toolui::Theme()).size(toolui::Size::Control);
}

void Editor::declare_main_menu(toolui::Ui& ui) {
    menuBar_.record = at_recording();
    menu::MainMenu model = build_main_menu(false);
    menu::declare_menu_bar(ui, model, menuBar_);
}

void Editor::track_main_menu() {
    if (!at_recording() || menu_bar_height() <= 0.0f) return;
    for (const auto& [name, node] : menuBar_.named) at_track_node(name, node);
    at_track_menu(menuBar_.shown);
}

}  // namespace fa::editor
