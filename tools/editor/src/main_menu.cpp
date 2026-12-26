// The editor's main menu: the tree built from the editor's state (build_main_menu) and the two ways it is shown (draw_main_menu):
// the system menu bar on macOS (native_menu_apple.mm), the in-window ImGui bar elsewhere (menu_imgui.cpp). See menu_model.h.
#include "fa/core/engine_version.h"
#include "editor_internal.h"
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
    auto toggle = [](const char* label, bool& flag) {
        Item i = menu::action(label, [&flag] { flag = !flag; });
        i.checked = flag;
        return i;
    };
    auto doc_item = [this](const char* label, const char* doc, const char* title) {
        return menu::action(label, [this, doc, title] {
            auto d = read_doc(doc);
            docsTitle_ = title;
            docsText_ = d ? *d : d.error().to_string();
            showDocs_ = true;
        });
    };

    // ---- File
    std::vector<Item> file;
    file.push_back(menu::action("New Project...", [this] { showProjectDialog_ = true; }));
    file.push_back(menu::action("Open Project...", [this] { showProjectDialog_ = true; }));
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
    file.push_back(with(menu::action("Feedback Settings...", [this] { open_share_settings(); }),
                        "menu:feedback-settings",
                        "Share what the engine lacked with its developers: the mode (Always, Ask me each time, Never), "
                        "the GitHub sign-in "
                        "and what waits to be sent"));
    file.push_back(
        with(menu::action(
                 "Project Trust...",
                 [this] { trust_check_start(TrustCheck::Menu); },  // the window opens when the check is done
                 have),
             "menu:project-trust",
             "Whether this project may run code on this computer (its native plugins, tools and tests): what it "
             "contains, what changed since you trusted it, and a button to stop trusting it"));
    file.push_back(
        with(menu::action("Set Up This Computer...", [this] { open_setup_window(); }), "menu:setup",
             "Install what an export needs: the Android build tools, the players of other platforms, CMake, Xcode"));
    if (!native) {  // on macOS Quit is in the app menu
        file.push_back(menu::separator());
        file.push_back(menu::action("Quit", [] { sapp_request_quit(); }));
    }

    // ---- Edit
    std::vector<Item> edit;
    Item undoItem = menu::action("Undo", [this] { undo(); }, editing && !undo_.empty());
    undoItem.shortcut = "Ctrl+Z";
    undoItem.yieldsToText = true;
    edit.push_back(with(std::move(undoItem), "menu:undo"));
    Item redoItem = menu::action("Redo", [this] { redo(); }, editing && !redo_.empty());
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

    // ---- View
    std::vector<Item> view;
    view.push_back(toggle("Viewport", showViewport_));
    view.push_back(with(toggle("Hierarchy", showHierarchy_), "menu:hierarchy"));
    view.push_back(with(toggle("Inspector", showInspector_), "menu:inspector"));
    view.push_back(toggle("Console", showConsole_));
    view.push_back(with(toggle("Project", showProject_), "menu:project",
                        "The project's files: filter, search, drag onto the Inspector or the Viewport, open scenes"));
    view.push_back(toggle("AI Assistant", showAi_));
    view.push_back(toggle("Engine Feedback", showFeedback_));
    view.push_back(with(
        toggle("Audio", showAudio_), "menu:audio",
        "The live audio.log: every sound played, with its bus, volume, source entity and whether the clip loaded"));
    view.push_back(with(toggle("Profiler", showProfiler_), "menu:profiler",
                        "Where the time goes while the game plays: milliseconds per engine system and per script "
                        "behaviour class, GPU time, memory"));
    view.push_back(with(
        toggle("Devices", showDevices_), "menu:devices",
        "Run the game on a phone, an emulator or a simulator, and send it saved scripts and scenes while it runs"));
    view.push_back(with(
        toggle("Post-processing", showPostFx_), "menu:postfx",
        "The post-processing stack of a camera: each effect in the order it runs, where every value comes from, what "
        "this renderer draws, looks to start from, and a switch to compare with the stack off"));
    view.push_back(
        with(toggle("Level generator", showLevelGen_), "menu:levelgen",
             "Make a level from a sample you drew: pick a seed, regenerate, preview it and keep the one you like"));
    view.push_back(
        with(toggle("Dress-up", showDressup_), "menu:dressup",
             "Dress the selected character: pick an item and a colour ramp for each slot of its kit, see what a "
             "helmet or a coat hides, roll a random character, and bake it to a sprite sheet or a prefab"));
    view.push_back(with(toggle("Review", review_.show), "menu:review",
                        "The review sheets: N candidates (images, levels, scenes...) as numbered thumbnails; pick one "
                        "by its number and the others move to a drop folder"));
    view.push_back(with(toggle("Animation", showAnimation_), "menu:animation",
                        "The clips of the selected entity's Animator: dopesheet and curves, scrubbing, record mode, "
                        "event markers and the onion skin"));
    view.push_back(
        with(toggle("Timeline", showTimeline_), "menu:timeline",
             "The *.timeline.json of the selected entity's Timeline: tracks of keys, cards, fades, sounds, music, "
             "events and "
             "commands on one ruler, a scrubbable playhead that poses the scene without changing it, and Check"));
    view.push_back(
        with(toggle("Table", showTable_), "menu:table",
             "A data table (*.table.json): one row per item, one typed column per field, errors at the cell, "
             "sort, filter, bulk edit, CSV import and export, and the files that use the table"));
    view.push_back(
        with(toggle("Dialogue", showDialogue_), "menu:dialogue",
             "The *.dialogue files of the project as text with syntax colours, the errors and warnings under their "
             "lines, the nodes and the list of issues; Save also writes the ids of the texts"));
    view.push_back(with(toggle("Image", showImage_), "menu:image",
                        "Paint and edit an image document (*.image.json): layers, brushes, selections, transform, "
                        "adjustments and effects; Save bakes the PNG"));
    view.push_back(with(toggle("Vector", showVector_), "menu:vector",
                        "Draw and edit an SVG (*.svg): pen, node editing, shape tools, boolean buttons, layers and an "
                        "inspector; every edit is a vector.* command"));
    view.push_back(with(toggle("Sound", showSound_), "menu:sound",
                        "Look at and edit a sound: waveform, spectrogram, loudness, macro knobs, a patch inspector, "
                        "the step chain of an audio document with loop points, variants and an A/B at the same "
                        "loudness; every edit is a sfx.* or audio.* command"));
    view.push_back(with(toggle("Particles", showParticle_), "menu:particles",
                        "Edit a particle effect document (*.vfx.json): emitters, lights, sounds and commands on one "
                        "timeline with a time scrubber, a live preview played by the engine's own simulation, gradient "
                        "and curve editors and an inspector; every edit is a vfx.edit command"));
    view.push_back(
        with(toggle("Graph", showGraph_), "menu:graph",
             "Edit a material as a node graph (a *.material.json with a \"graph\"): nodes and typed links on a "
             "canvas, a searchable node palette, constants, the checker's problems on the node they name and a "
             "live preview; Save is material.graph.generate"));
    view.push_back(with(toggle("Scene settings", showSceneSettings_), "menu:scenesettings",
                        "The settings of the whole scene: the sky (colours, or a sky material with its params), fog, "
                        "ambient light, gravity, music and colour space; every change is one undo step"));
    view.push_back(with(toggle("Graphics", showGraphics_), "menu:graphics",
                        "The project's graphics preset (render.graphicsPreset) and upscaler (render.upscaler: mode, "
                        "quality, sharpness) in factoria.json, with Save and Revert; the engine's own checks name a "
                        "wrong value and what to use"));
    view.push_back(
        with(toggle("Lightmap", showLightmap_), "menu:lightmap",
             "Bake the scene's baked lights, its sky and its static meshes into lightmaps (lightmap.bake_start): "
             "a progress bar with the phase, Cancel, and a summary of the pages; the scene then uses them"));
    view.push_back(with(toggle("Cells", showCells_), "menu:cells",
                        "Edit a streamed world (a scene with a StreamedWorld): load the cells around the camera or the "
                        "ones you pick as "
                        "editable entities, see which cells have unsaved changes, and save each one to its own file; "
                        "the viewport draws the "
                        "cell grid. Edit mode only: Play streams by distance"));
    view.push_back(with(toggle("Music", showMusic_), "menu:music",
                        "Edit a song (*.song.json): a piano roll, a drum grid, the arrangement of sections and layers "
                        "and a mixer, played by the player a game's entity.music uses (an intensity slider fades the "
                        "layers); every edit is a music.* command and Save bakes the song"));
    view.push_back(with(toggle("Model", showModeler_), "menu:model",
                        "Edit a 3D model document (*.model.json): its operation tree, the parameters of the picked "
                        "node as sliders and a live view of the mesh, with the picked part highlighted; every edit is "
                        "a model.edit command and Save bakes the .glb"));
    view.push_back(
        with(toggle("Model compare", showModelCompare_), "menu:modelcompare",
             "Two models side by side (an original and its export, a LOD, a simplified or compressed copy) from ONE "
             "camera: orbit or zoom over either and both move. Pick a view mode (shaded, normals, texel density, "
             "overdraw); the numbers are the ones assets.compare_models returns. Nothing is written"));
    view.push_back(with(
        toggle("Bone tools", showBoneTools_), "menu:bonetools",
        "Draw a bone chain by clicking in the viewport, bind a sprite to bones, paint weights and drag IK targets"));
    view.push_back(
        with(toggle("Terrain tool", showTerrainTool_), "menu:terraintool",
             "Sculpt, paint and cut holes in the selected Terrain with a brush in the viewport; one stroke is one "
             "undo step and Save writes the terrain files"));
    view.push_back(
        with(toggle("Model paint", showScenePaint_), "menu:modelpaint",
             "Paint on the selected model in the viewport: a MeshRenderer whose .glb was baked from a model document. "
             "The brush, the layers and the undo steps are the ones of the Model panel's Paint"));
    view.push_back(with(
        toggle("Foliage tool", showFoliageTool_), "menu:foliagetool",
        "Paint or erase the instances of the selected Foliage with a brush on its terrain; one stroke is one undo step "
        "and every piece of a stroke rewrites the instances file"));
    view.push_back(
        with(toggle("Tilemap tool", showTilemapTool_), "menu:tilemaptool",
             "Paint tiles or logic values on the selected Tilemap layer with a brush, line, rectangle, flood fill or "
             "stamp; one stroke is one undo step"));
    view.push_back(with(
        toggle("Spline tool", showSplineTool_), "menu:splinetool",
        "Draw and edit the points and handles of the selected Spline in the viewport (2D and 3D); a drag is one undo "
        "step. P turns the viewport editing on and off"));
    view.push_back(with(toggle("Soft body tool", showSoftTool_), "menu:softbodytool",
                        "Move, add and remove the points of the selected SoftBody2D's outline in the viewport; a drag "
                        "is one undo step. "
                        "P turns the viewport editing on and off"));
    view.push_back(
        with(toggle("World Map", showWorldMap_), "menu:worldmap",
             "Paint the elevation, the rainfall and a sculpt layer of a world map in a 2D view or on the terrain "
             "in the viewport; the terrain follows tile by tile; one stroke is one undo step"));
    view.push_back(with(
        toggle("Voxel", showVoxel_), "menu:voxel",
        "Edit a voxel document (*.voxel.json): its palette, layers and frames, and one slice of cells to paint; one "
        "stroke is one undo step. Double click a *.voxel.json in the Project panel to open it"));
    view.push_back(
        with(toggle("Level", showLevel_), "menu:level",
             "Edit a greybox level document (*.level.json): its brushes, groups and material slots, and hollow, "
             "mirror, array and clip on the selection; every edit is one undo step. Double click a "
             "*.level.json in the Project panel to open it"));
    view.push_back(with(
        toggle("Vehicle", showVehicle_), "menu:vehicle",
        "Graphs, the grip of each wheel, engine and tyre curves, live tuning and a check of the selected vehicle"));
    view.push_back(menu::separator());
    view.push_back(toggle("Show colliders", showColliders_));
    view.push_back(toggle("Show joints", showJoints_));
    view.push_back(
        with(toggle("Show light probes", showProbes_), "",
             "Draws the probes of every LightProbeGroup in the 3D viewport (a sphere coloured by the light it "
             "baked, grey before a bake or after the group was edited, a red cross inside geometry); "
             "LightProbeGroup.showGizmo hides one group. The Lightmap panel's \"Show probes\" is the same switch"));
    view.push_back(
        with(toggle("Show navmesh", showNav_), "",
             "Draws the walkable cells of every NavMesh3D (green; red where a moving obstacle blocks; blue on a "
             "walkable moving body) and its off-mesh links (yellow lines), the ground nav.findPath walks on"));
    view.push_back(toggle("Selection overlay", showOverlay_));
    view.push_back(
        with(toggle("Animate effects in edit view", animateFx_), "menu:animate-fx",
             "SpriteFx's effects that move on their own (wave, wobble, glitch, hologram, wind) run in the edit view on "
             "the editor's "
             "own clock, so\nyou see them while you tune them. Off: they stand at time 0 until you press Play. Nothing "
             "in the "
             "scene changes, and Play\nuses the game's clock. With the system's reduce motion on the moving effects "
             "stay still\nand this clock is not used."));
    view.push_back(
        with(toggle("Draw only when needed", drawOnDemand_), "menu:draw-on-demand",
             "The editor draws a frame when something changes: your input, a command of the AI, a running game, an "
             "animation.\nThe rest of the time it sleeps, which saves battery. Off: a frame on every refresh of the "
             "display."));
    {
        // One radio item per view of the renderer's own list (debug_view_infos: the names render.debug_view takes), Lit first.
        std::vector<Item> views;
        for (const DebugViewInfo& info : debug_view_infos()) {
            const DebugView v = info.view;
            Item item = menu::action(info.label, [this, v] { viewportView_ = v; });
            item.checked = viewportView_ == v;
            item.atName = std::string("menu:viewport-view:") + info.name;
            views.push_back(std::move(item));
        }
        view.push_back(
            with(menu::submenu("Viewport view", std::move(views)), "menu:viewport-view", viewport_view_menu_tip()));
    }
    view.push_back(menu::action("Reset layout", [this] { resetLayout_ = true; }));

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
                 "Play Sessions...", [this] { open_play_sessions(); }, have),
             "menu:play-sessions",
             "The sessions you recorded with Play .. Stop and the ones the AI's bot played, with their reports"));

    // ---- AI
    std::vector<Item> ai;
    ai.push_back(with(menu::action("AI Settings...", [this] { open_ai_settings(); }), "menu:ai-settings",
                      "The roles (which provider and model plays the orchestrator, worker, artist, critics...), which "
                      "service makes the\n"
                      "AI's images, sounds and 3D models (with its key), and the websites it looks at for assets"));
    const bool detected = aiDetected_.load();
    Item roles = with(menu::action("Roles...", [this] { open_ai_settings(true); }, detected), "menu:ai-roles");
    roles.tooltipFn = [this, detected] {
        if (!detected) return std::string("Reading ai.json...");
        return std::string("Choose the provider and model of each role (AI Settings, Roles tab). Takes effect with the "
                           "next message.\n") +
               ai_roles_summary();
    };
    ai.push_back(std::move(roles));
    ai.push_back(with(menu::action(
                          "Memory...", [this] { open_ai_memory(); }, !projectDir_.empty()),
                      "menu:ai-memory",
                      "What the assistant remembers about this project between chats: facts, decisions and "
                      "preferences.\n"
                      "Search them, edit or delete one, add your own, and Tidy the duplicates"));

    // ---- Help
    std::vector<Item> help;
    help.push_back(doc_item("AI providers setup", "ai-providers", "AI_PROVIDERS.md"));
    help.push_back(doc_item("Scripting guide", "scripting", "SCRIPTING.md"));
    help.push_back(doc_item("Engine feedback guide", "engine-feedback", "ENGINE_FEEDBACK.md"));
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
    m.items.push_back(with(menu::submenu("View", std::move(view)), "menu:view"));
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
        // The autotest clicks the ImGui bar; FA_EDITOR_NATIVE_MENU=0 asks for it too.
        if (!autotest_ && native_menu_wanted()) {
            NativeAppMenuSpec spec;
            spec.version = FA_ENGINE_VERSION;
            spec.build = build_fingerprint();
            spec.openSettings = [this] { open_ai_settings(); };
            spec.quit = [] { sapp_request_quit(); };
            nativeMenu_ = make_native_menu(spec);
        }
    }
    const menu::MainMenu m = build_main_menu(nativeMenu_ != nullptr);
    if (nativeMenu_) {
        nativeMenu_->update(m, ImGui::GetIO().WantTextInput);
        if (nativeMenu_->drain() > 0) scenePicture_.touch();  // what the user picked in the system menu
        return;
    }
    if (full_play()) return;  // the game has the whole window
    menu::draw_imgui_bar(m, [this](const std::string& name, bool enabled) { at_track(name, enabled); });
}

}  // namespace fa::editor
