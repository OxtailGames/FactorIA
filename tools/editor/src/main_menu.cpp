// The editor's main menu: the tree built from the editor's state (build_main_menu) and the two ways it is shown (draw_main_menu):
// the system menu bar on macOS (native_menu_apple.mm), a bar of the window elsewhere (menu_bar.cpp). See menu_model.h.
#include "fa/core/engine_version.h"
#include "editor_internal.h"
#include "project_windows.h"
#include "menu_bar.h"
#include "fa/core/build_info.h"
#include "fa/tooling/docs.h"
#include "native_menu.h"
#include "recent_projects.h"
#include "sokol_app.h"

namespace fa::editor {

menu::MainMenu Editor::build_main_menu(bool native) {
    using menu::Item;
    const bool have = engine_ != nullptr;
    const bool editing = have && play_ == PlayState::Edit;
    auto with = [](Item i, std::string at, std::string tip = "") {
        i.atName = std::move(at);
        i.tooltip = std::move(tip);
        return i;
    };
    auto doc_item = [this](const char* label, const char* page) {
        return menu::action(label, [this, page] { open_help(page); });
    };

    // ---- File
    std::vector<Item> file;
    const auto projects = [this] {
        leave_welcome_settings();
        showProjectDialog_ = true;
    };
    file.push_back(menu::action("New Project...", projects));
    file.push_back(menu::action("Open Project...", projects));
    file.push_back(menu::lazy_submenu(
        "Recent Projects",
        [this] {
            std::vector<Item> items;
            for (std::size_t i = 0; i < recentProjects_.size() && i < kRecentProjectsInMenu; ++i)  // the wall shows all
                items.push_back(menu::action(recentProjects_[i], [this, r = recentProjects_[i]] { open_project(r); }));
            return items;
        },
        !recentProjects_.empty()));
    file.push_back(menu::separator());
    Item save = menu::action("Save", [this] { save_focused_document(); }, editing);
    save.shortcut = "Ctrl+S";
    save.yieldsToText = true;
    file.push_back(with(std::move(save), "menu:save"));
    file.push_back(menu::action(
        "Reload Scene",
        [this] {
            if (has_unsaved_scene())
                showReloadConfirm_ = true;
            else
                reload_scene_from_disk();
        },
        have));
    file.push_back(with(menu::action(
                            "Validate Project", [this] { validate_now(); }, have),
                        "menu:validate", "Run factoria validate on the whole project"));
    // The scene list is read from disk only when the submenu opens.
    file.push_back(menu::lazy_submenu(
        "Open Scene",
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
    file.push_back(with(
        menu::action(
            "Save Screenshot", [this] { take_screenshot(); }, have),
        "menu:screenshot",
        "Save the game view as PNG into .factoria/screenshots (a hidden folder: the toast that follows has a button to "
        "show it)"));
    file.push_back(menu::action("Open Screenshots Folder", [this] { open_screenshots_folder(); }, have));
    file.push_back(with(menu::action(
                            "Export Game...", [this] { open_export_window(); }, have),
                        "", "Package the game for Windows, macOS, Linux, Android or iOS"));
    file.push_back(with(menu::action(
                            "Play on Phone...", [this] { open_phone_window(); }, have),
                        "menu:play-phone",
                        "Play the web build on a phone on the same Wi-Fi: its address as a QR code, rebuilt and "
                        "reloaded when the project changes"));
    file.push_back(with(menu::action(
                            "Platform Settings...", [this] { open_platform_settings(); }, have),
                        "menu:platform-settings",
                        "The game icon and what each platform's export needs: Android version and signing key, macOS "
                        "category, iOS team..."));
    file.push_back(with(menu::action(
                            "Graphics Settings...", [this] { open_settings("graphics"); }, have),
                        "menu:graphics",
                        "The project's graphics: quality preset, upscaler, latency, frame generation, ray tracing, "
                        "render resolution and display screen"));
    file.push_back(with(menu::action("Feedback Settings...", [this] { open_share_settings(); }),
                        "menu:feedback-settings",
                        "Share what the engine lacked with its developers: the mode (Always, Ask me each time, Never), "
                        "the GitHub sign-in "
                        "and what waits to be sent"));
    file.push_back(
        with(menu::action(
                 "Project Trust...",
                 [this] {
                     open_settings("trust");  // the page says "checking" until the check is done
                     trust_check_start(TrustCheck::Menu);
                 },
                 have),
             "menu:project-trust",
             "Whether this project may run code on this computer (its native plugins, tools and tests): what it "
             "contains, what changed since you trusted it, and a button to stop trusting it"));
    file.push_back(
        with(menu::action("Set Up This Computer...", [this] { open_setup_window(); }), "menu:setup",
             "Install what an export needs: the Android build tools, the players of other platforms, CMake, Xcode"));
    Item interfaceItem = menu::action("Interface Settings...", [this] { open_interface_settings(); });
    if (!native) interfaceItem.shortcut = "Ctrl+,";  // on macOS the app menu's Settings... has Cmd+,
    file.push_back(with(std::move(interfaceItem), "menu:interface-settings",
                        "The editor itself: dark or light, the size of its text and buttons, names beside the icons, "
                        "motion, and what Play does"));
    if (!native) {  // on macOS Quit is in the app menu
        file.push_back(menu::separator());
        file.push_back(menu::action("Quit", [] { sapp_request_quit(); }));
    }

    // ---- Edit
    std::vector<Item> edit;
    // A tab of a project's file editor that has the keyboard answers for its own document.
    const std::optional<bool> fileUndo = projectWindows_ ? projectWindows_->focused_can_undo(false) : std::nullopt;
    const std::optional<bool> fileRedo = projectWindows_ ? projectWindows_->focused_can_undo(true) : std::nullopt;
    Item undoItem = menu::action("Undo", [this] { undo(); }, fileUndo ? *fileUndo : editing && !undo_.empty());
    undoItem.shortcut = "Ctrl+Z";
    undoItem.yieldsToText = true;
    edit.push_back(with(std::move(undoItem), "menu:undo"));
    Item redoItem = menu::action("Redo", [this] { redo(); }, fileRedo ? *fileRedo : editing && !redo_.empty());
    redoItem.shortcut = "Ctrl+Y";
    redoItem.macShortcut = "Ctrl+Shift+Z";  // the Mac's redo
    redoItem.yieldsToText = true;
    edit.push_back(std::move(redoItem));
    edit.push_back(menu::separator());
    // Copy, Cut, Paste and Duplicate of entities. The native macOS menu shows no key for the first three (it would take Cmd+C
    // from the other panels); the keys work in the Hierarchy and the Viewport.
    const bool haveSelection = editing && !selection_peek().empty();
    const std::string clipTip =
        native ? "Shortcut: Cmd+C, Cmd+X and Cmd+V while the Hierarchy or the Viewport has the keyboard. "
               : std::string();
    Item copyItem = menu::action("Copy", [this] { entity_copy(); }, haveSelection);
    if (!native) copyItem.shortcut = "Ctrl+C";
    edit.push_back(with(std::move(copyItem), "menu:copy",
                        clipTip + "Puts the selected entities, with their children, on the clipboard as text. Paste "
                                  "them in this scene, another scene or another editor."));
    Item cutItem = menu::action("Cut", [this] { entity_cut(); }, haveSelection);
    if (!native) cutItem.shortcut = "Ctrl+X";
    edit.push_back(
        with(std::move(cutItem), "menu:cut", "Copy, then delete the selected entities (Undo brings them back)."));
    Item pasteItem = menu::action("Paste", [this] { entity_paste(); }, editing && clipboard_has_text());
    if (!native) pasteItem.shortcut = "Ctrl+V";
    edit.push_back(
        with(std::move(pasteItem), "menu:paste",
             "Creates the entities on the clipboard next to the selected one (under its parent), selects them, "
             "one undo step. A reference to an entity this scene does not have is cleared."));
    edit.push_back(with(menu::action(
                            "Duplicate", [this] { hierarchy_duplicate_selection(); }, haveSelection),
                        "menu:duplicate", "A copy of every selected entity, with its children, next to the original."));
    edit.push_back(menu::separator());
    const int lastRun = ai_last_revertable_run();
    edit.push_back(
        with(menu::action(
                 "Revert Last AI Run", [this] { ai_revert_request(chat_.current().id, ai_last_revertable_run()); },
                 editing && !ai_chat_busy(chat_.current().id) && lastRun >= 0),
             "menu:revert-ai",
             "Puts the project's files and the open scene back as they were before the last run of the AI Assistant in "
             "this chat."));

    // ---- Play
    std::vector<Item> playMenu;
    playMenu.push_back(with(
        menu::action(
            "Play from here (Shift+F5)", [this] { play_from_viewport_centre(); }, editing && have),
        "menu:play-from-here",
        "Play with the player's character set down on the surface in the middle of the viewport, facing the way the "
        "camera looks (Shift+F5).\nRight click a surface in the viewport to start from that one instead. The player "
        "is the Level's guide entity, else the first CharacterController3D, else the entity tagged Player. Stop gives "
        "the scene back as it was."));
    playMenu.push_back(
        with(menu::action(
                 "Step one frame (F10)", [this] { step_once(); }, have && !(play_ == PlayState::Edit && ai_running())),
             "menu:play-step", "Advance exactly one fixed frame (F10). While the game plays, F8 goes one step back."));
    playMenu.push_back(
        with(menu::action(
                 "Step back (F8)", [this] { timebar_step_back(); }, have && play_ != PlayState::Edit),
             "menu:play-step-back",
             "Pauses the game and shows it one fixed step earlier (the bar next to Stop drags further back)."));
    menu::Item fullPlay = with(
        menu::action("Play takes the whole window", [this] { playFullWindow_ = !playFullWindow_; }), "menu:play-full",
        "On: while the game plays it fills the window, with Pause and Stop over it (F5 stops, F6 pauses).\n"
        "Off: it plays in the Scene panel and the other panels stay.");
    fullPlay.checked = playFullWindow_;
    playMenu.push_back(std::move(fullPlay));
    menu::Item keepPast =
        with(menu::action("Keep the past while playing", [this] { timebar_toggle_keep(); }), "menu:play-keep-past",
             "While the game plays here, what happened stays reachable: the bar next to Stop takes the "
             "game back.\nAn editor preference: factoria.json and the exported game do not change.\nA project "
             "with its own runtime.rewind keeps the past whatever this says.");
    keepPast.checked = timebarPrefs_.keep;
    playMenu.push_back(std::move(keepPast));
    playMenu.push_back(with(menu::action(
                                "Let the AI Play", [this] { start_auto_play(); }, editing && !autoPlay_.running()),
                            "menu:play-auto",
                            "A bot plays the project from its start, faster than real time, and finds what is stuck or "
                            "broken (play.auto). It runs in a\n"
                            "separate process, so the editor stays free; the report opens in Play Sessions when it "
                            "ends. Plays the project as saved on disk."));
    playMenu.push_back(
        with(menu::action(
                 "Play Sessions...", [this] { open_reports("sessions"); }, have),
             "menu:play-sessions",
             "The sessions you recorded with Play .. Stop and the ones the AI's bot played, with their reports"));

    // ---- AI
    std::vector<Item> ai;
    ai.push_back(with(menu::action("AI Settings...", [this] { open_settings("roles"); }), "menu:ai-settings",
                      "The roles (which provider and model plays the orchestrator, worker, artist, critics...), which "
                      "service makes the\n"
                      "AI's images, sounds and 3D models (with its key), the websites it looks at for assets, its "
                      "extensions and tool servers"));
    const bool detected = aiDetected_.load();
    // The providers are looked for when a project opens; on the start screen the page does it.
    Item roles = with(menu::action("Roles...", [this] { open_settings("roles"); }, !have || detected), "menu:ai-roles");
    roles.tooltipFn = [this, detected, have] {
        if (!detected && have) return std::string("Reading ai.json...");
        return std::string("Choose the provider and model of each role (Settings, AI > Roles). Takes effect with the "
                           "next message.\n") +
               ai_roles_summary();
    };
    ai.push_back(std::move(roles));
    // The sheets are a view of the assistant's panel: chosen again while in front, the conversation comes back.
    const bool sheets = review_.show && shell_ && shell_->shown("ai");
    Item review = menu::action("Review...", [this, sheets] {
        if (sheets)
            close_review();
        else
            open_review();
    });
    review.checked = sheets;
    ai.push_back(with(std::move(review), "menu:review",
                      "The review sheets: N candidates (images, levels, scenes...) as numbered thumbnails; pick one "
                      "by its number and the others move to a drop folder"));
    ai.push_back(with(menu::action(
                          "Memory...", [this] { open_ai_memory(); }, !projectDir_.empty()),
                      "menu:ai-memory",
                      "What the assistant remembers about this project between chats: facts, decisions and "
                      "preferences.\n"
                      "Search them, edit or delete one, add your own, and Tidy the duplicates"));

    // ---- Help
    std::vector<Item> help;
    help.push_back(with(menu::action(
                            "Documentation", [this] { open_help({}); }, true),
                        "menu:documentation", "The documentation built into the editor (F1)"));
    help.push_back(with(menu::action(
                            "Engine Feedback", [this] { open_feedback(); }, engine_ != nullptr),
                        "menu:engine-feedback", "What the engine lacked in this project"));
    help.push_back(doc_item("AI providers setup", "ai-providers"));
    help.push_back(doc_item("Scripting guide", "scripting"));
    help.push_back(doc_item("Engine feedback guide", "engine-feedback"));
    if (!update_repo().empty()) {  // a downloaded package; builds from source and the AppImage do not update themselves
        Item check =
            with(menu::action("Check for Updates...", [this] { start_update_check(true); }), "menu:check-updates",
                 "Ask GitHub now whether a newer FactorIA is out (works with the start-up check turned off)");
        // Asked each time the menu is shown (and when the native macOS menu opens), not only when the frame built it:
        // the check ends on its own thread, and an idle editor draws no frame in between.
        check.enabledFn = [this] { return updateStage_ == UpdateStage::Idle && !updateChecking_; };
        help.push_back(std::move(check));
        Item atStart = menu::action("Check for Updates When the Editor Opens", [this] {
            updateCheckAtStart_ = !updateCheckAtStart_;
            if (autotest_) return;  // the autotest never touches the user's files
            if (auto r = set_update_check_enabled(update_settings_file(), updateCheckAtStart_); !r)
                notify("Cannot save this setting: " + r.error().to_string(), 1);
        });
        atStart.checked = updateCheckAtStart_;
        atStart.atName = "menu:update-check-at-start";
        atStart.tooltip =
            "Ask GitHub for a newer FactorIA each time the editor opens. Off: the editor never asks by itself; "
            "Check for Updates... still does";
        help.push_back(std::move(atStart));
    }

    menu::MainMenu m;
    m.items.push_back(with(menu::submenu("File", std::move(file)), "menu:file"));
    m.items.push_back(with(menu::submenu("Edit", std::move(edit)), "menu:edit"));
    m.items.push_back(with(menu::submenu("Play", std::move(playMenu)), "menu:play"));
    m.items.push_back(with(menu::submenu("AI", std::move(ai)), "menu:ai"));
    if (native) {
        // A system menu bar cannot hold a click item: Export is a menu of its own, with the shortcut.
        Item exp = with(menu::action(
                            "Export Game...", [this] { open_export_window(); }, have),
                        "menu:export", "Package the game for Windows, macOS, Linux, Android or iOS");
        exp.shortcut = "Ctrl+E";
        std::vector<Item> items;
        items.push_back(std::move(exp));
        m.items.push_back(menu::submenu("Export", std::move(items)));
    }
    m.items.push_back(menu::submenu("Help", std::move(help)));
    if (!native) {
        // Not a menu: a click on the bar itself, always in reach.
        m.items.push_back(
            with(menu::action(
                     "Export Game", [this] { open_export_window(); }, have),
                 "menu:export",
                 "Package the game for Windows, macOS, Linux, Android or iOS (File > Export Game... does the same)"));
        // The engine version at the right end of the bar, so it is always clear which FactorIA is running.
        m.trailing = std::string("FactorIA ") + FA_ENGINE_VERSION;
        m.trailingTooltip = std::string("FactorIA ") + FA_ENGINE_VERSION + ", build " + build_fingerprint();
        m.trailingAtName = "menu:version";
    }
    return m;
}

void Editor::draw_main_menu() {
    if (!nativeMenuChecked_) {
        nativeMenuChecked_ = true;
        // The autotest clicks the window's bar; FA_EDITOR_NATIVE_MENU=0 asks for it too.
        if (!autotest_ && native_menu_wanted()) {
            NativeAppMenuSpec spec;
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
