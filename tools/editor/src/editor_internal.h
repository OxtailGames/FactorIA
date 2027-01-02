// Editor state shared by all panels. One instance lives for the whole run_editor() call.
//
// THREADING: everything here runs on the main (UI/GPU) thread EXCEPT the AI agent
// thread and the MCP endpoint's connection threads (ai_panel.cpp). Neither touches
// the engine directly: the command registry they use is a proxy whose handlers
// enqueue jobs into MainThreadQueue and block until the main thread has executed
// them (Editor::on_frame -> queue.pump()).
#pragma once

#include <algorithm>
#include <array>
#include <atomic>
#include <chrono>
#include <cstdint>
#include <condition_variable>
#include <deque>
#include <functional>
#include <initializer_list>
#include <future>
#include <map>
#include <memory>
#include <optional>
#include <mutex>
#include <set>
#include <string>
#include <string_view>
#include <thread>
#include <unordered_map>
#include <vector>

#include "ai_compare.h"
#include "ai_revert_view.h"
#include "fa/ai/activity.h"
#include "fa/ai/commands.h"
#include "fa/ai/config.h"
#include "fa/ai/detect.h"
#include "fa/ai/plugin_install.h"
#include "fa/ai/project_settings.h"
#include "fa/ai/provider.h"
#include "fa/ai/review.h"
#include "fa/ai/skills.h"
#include "fa/ai/session.h"
#include "project_wall.h"
#include "project_windows.h"
#include "tool_forms.h"
#include "scene_overlay.h"
#include "scene_input.h"
#include "scene_world_layer.h"
#include "shell.h"
#include "text_input_bridge.h"
#include "fa/core/asset_manifest.h"
#include "fa/tooling/assets_move.h"
#include "fa/tooling/graphics_settings.h"
#include "fa/tooling/project_trust.h"
#include "level_gen_model.h"
#include "vehicle_section.h"
#include "timebar_model.h"
#include "dressup_ui.h"
#include "editor_camera_ui.h"
#include "fa/core/fs.h"
#include "fa/core/file_watch.h"
#include "fa/core/image.h"
#include "fa/core/log.h"
#include "fa/core/process.h"
#include "fa/editor/editor.h"
#include "fa/editor/update.h"
#include "fa/mcp/http_server.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/play_session.h"
#include "fa/toolui/drag.h"
#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/markdown.h"
#include "fa/toolui/widgets/menus.h"
#include "fa/render/billboard.h"
#include "fa/scene/bones2d.h"
#include "fa/scene/bounds.h"
#include "fa/scene/light_probes.h"
#include "fa/scene/serialize.h"
#include "fa/scene/terrain.h"
#include "fa/tooling/export.h"  // executable_dir: where the update goes
#include "fa/tooling/qr.h"
#include "fa/tooling/self_update.h"
#include "fa/tooling/tooling.h"
#include "ai_asset_approval.h"
#include "ai_memory_model.h"
#include "cell_edit.h"
#include "bar_text.h"
#include "frame_policy.h"
#include "frame_toolbar.h"
#include "interface_settings.h"
#include "settings_graphics_page.h"
#include "quick_field.h"
#include "frame_probe.h"
#include "ai_chat.h"
#include "ai_runs.h"
#include "ai_usage.h"
#include "anim3d_ui.h"
#include "anim_ui.h"
#include "foliage_ui.h"
#include "tilemap_ui.h"
#include "terrain_ui.h"
#include "modeler_jobs.h"
#include "table_ui.h"
#include "fx_preview.h"
#include "time_of_day_preview.h"
#include "timeline_ui.h"
#include "dialogue_ui.h"
#include "viewport_view.h"
#include "editor_tools.h"
#include "perf_model.h"
#include "device_call.h"
#include "devices_model.h"
#include "devices_panel.h"
#include "export_panel.h"
#include "fa/tooling/live_host.h"
#include "phone_model.h"
#include "cells_ui.h"
#include "level_gen_ui.h"
#include "postfx_ui.h"
#include "auto_play_job.h"
#include "play_sessions_model.h"
#include "child_command_job.h"
#include "examples_browser.h"
#include "review_loader.h"
#include "review_model.h"
#include "review_view.h"
#include "feedback_share_ui.h"
#include "gizmo_model.h"
#include "joint_gizmo_model.h"
#include "image_model.h"
#include "image_provider.h"
#include "eyedropper.h"
#include "vector_model.h"
#include "sound_ui.h"
#include "graph_model.h"
#include "particle_ui.h"
#include "modeler_ui.h"
#include "scene_paint.h"
#include "music_ui.h"
#include "inspector_model.h"
#include "menu_bar.h"
#include "menu_model.h"
#include "native_menu.h"
#include "platform_settings.h"
#include "project_browser_model.h"
#include "selection.h"
#include "setup_job.h"
#include "undo_stack.h"
#include "soft_body_ui.h"
#include "spline_ui.h"
#include "voxel_ui.h"
#include "level_ui.h"
#include "world_map_ui.h"

struct sapp_event;

namespace fa::editor {

using toolui::operator""_k;

struct AtScript;         // the autotest's script under construction (autotest_common.h)
struct AiCompareButton;  // ai_panel_view.h
struct ImageDock;        // image_editor.cpp
struct VoxelDock;        // voxel_editor.cpp
struct LevelDock;        // level_editor.cpp
struct SettingsDock;     // settings_dock.h
class SettingsForm;      // settings_window.h
struct LevelHost;        // level_panel.h
class LevelPanel;
struct VoxelHost;  // voxel_panel.h
class VoxelPanel;
struct ImageHost;  // image_panel.h
struct ImageViewState;
struct ArtCheckUi;
struct DialoguePanelHost;  // dialogue_panel.h
class ImagePanel;
class Anim3DView;
class AnimClipsPanel;
class AnimGraphPanel;
struct VectorDock;  // vector_editor.cpp
struct VectorHost;  // vector_panel.h
class VectorPanel;
class HelpDocs;
struct ModelerDock;        // modeler_editor.cpp
struct ModelPanelHost;     // modeler_panel.h
struct GraphDock;          // material_graph_editor.cpp
struct MaterialGraphHost;  // material_graph_panel.h
class MaterialGraphPanel;
class GraphPreview;
struct ToolSections;  // tool_sections.h: the Terrain, Foliage and Tilemap sections of the Inspector
enum class ToolKind;
class InspectorDrawers;
class InspectorHost;
struct InspectorSelection;

// The line over the viewport that says which tool takes the mouse (tool_sections.cpp).
void draw_tool_status(SceneOverlay& dl, Vec2 imgMin, Vec2 size, const std::string& text);

enum class PlayState { Edit, Playing, Paused };

// ------------------------------------------------------------------------------------------
// Thread-safe queue that moves command calls from the AI threads to the main thread. Several runs call it at the same time
// (up to limits.maxConcurrentRuns agent threads, each with its own cancel flag and tag): jobs run one at a time on the
// main thread, in the order they were queued, and a job names the run it came from (current_tag) so the editor knows which
// chat a command belongs to.
class MainThreadQueue {
public:
    // Called from worker threads. Blocks until the main thread ran the command, the queue was closed, or `cancel` became
    // true (that run was stopped: its job is dropped if it has not started, other runs' jobs are not touched), or the
    // calling thread's request cancel flag (command_cancel_flag(): an MCP client's notifications/cancelled) became true,
    // with the same effect. A job the main thread already runs finishes there. `tag` is handed back by current_tag() while
    // the job runs.
    CommandResult call(const std::string& name, const Json& args, const std::atomic<bool>* cancel,
                       const std::string& tag = {});
    // Main thread: runs queued jobs (each through `run`) until `budgetMs` is used up (at least one job runs; the rest
    // stay queued for the next frame so the UI keeps updating). Returns how many ran. `run` may call take_current() and
    // return nullopt: it then owns the reply and must fulfil the promise later (sliced long commands). The pump stops
    // after such a job, so a second long command from another run waits for the slice instead of replacing it.
    // With `only`, the jobs whose tag it refuses stay where they are.
    int pump(const std::function<std::optional<CommandResult>(const std::string&, const Json&)>& run,
             double budgetMs = 1e9, const std::function<bool(const std::string&)>& only = {});
    // Main thread: true while a job is being run (inside `run`, until its promise is taken over).
    bool running() const { return current_ != nullptr; }
    // Inside `run`: takes over the promise of the job being run.
    std::shared_ptr<std::promise<CommandResult>> take_current() { return std::move(current_); }
    // Inside `run`: the tag the caller gave (the chat id of the run that made the call; "" for any other caller).
    const std::string& current_tag() const { return currentTag_; }
    // Inside `run`: turns true when the caller gives the job up, also after take_current().
    std::shared_ptr<std::atomic<bool>> current_abandoned() const { return currentAbandoned_; }
    void close();  // fails pending and future calls (editor shutting down / project switch)
    void reopen();
    std::size_t size();  // jobs waiting (a test and the autotest look at it)

private:
    struct Job {
        std::string name, tag;
        Json args;
        // Who asked and what they may do (command_context() of the calling thread: the caller, the capability set and the words of a
        // refusal), installed again on the main thread while it runs: a command an MCP client or an AI role queued keeps its set.
        CommandContext context;
        std::shared_ptr<std::promise<CommandResult>> promise;
        std::shared_ptr<std::atomic<bool>> abandoned;  // the caller gave up (Stop): the job is skipped, not run
    };
    std::mutex mu_;
    std::deque<Job> jobs_;
    std::shared_ptr<std::promise<CommandResult>> current_;
    std::string currentTag_;
    std::shared_ptr<std::atomic<bool>> currentAbandoned_;
    bool closed_ = false;
};

// ------------------------------------------------------------------------------------------
struct Toast {
    toolui::Text text;  // a key, so that it follows the language; literal for what the engine says
    int level = 0;      // 0 info, 1 warn, 2 error
    double seconds =
        0;  // how long it stays, counted while it is in sight (the toast widget: a long operation may come first)
    std::uint64_t id = 0;          // of its widget: kept while the same thing is said again (add_toast)
    toolui::Text actionLabel;      // optional button in the toast (empty: none)
    std::function<void()> action;  // what the button does
    std::string actionId;          // autotest widget name of the button
    int count = 1;                 // how many times in a row it was said
};

struct TextureEntry {
    std::uint32_t image = 0, view = 0;
    int w = 0, h = 0;
    bool failed = false;
    std::int64_t mtime = 0;  // the file's time when it was read (Editor::texture_for reads it again when it changes)
    double checkedAt = 0;    // time_ of the last look at the file's time (a look costs a stat: at most twice a second)
};

// A picture of the review sheets (review_panel.cpp): its texture once the reader decoded it and the UI thread uploaded it.
struct ReviewTextureSlot {
    TextureEntry tex;
    std::uint64_t usedBuild = 0;  // the last build of the view that showed it
    toolui::Text error;           // why it cannot be shown (empty = fine, or not read yet)
};

// What the viewport selects, outlines and hit-tests for one entity. The geometry is the engine's own footprint of the
// entity's 2D visuals (fa/scene/bounds.h, shared with `entity.bounds()`), plus a marker for entities that draw nothing.
struct PickBounds {
    bool valid = false;
    bool screenSpace = false;            // the entity is picked on the screen (design pixels, y down), not in the world
    std::vector<VisualFootprint> parts;  // local-space boxes (y up) of its visuals, or one marker
    int layer = 0;                       // highest draw layer among the parts
};

// One part's outline in WORLD xy (world-space parts) or DESIGN pixels (screen-space parts): the box the part occupies after the
// entity's transform, and the silhouette points (differs from the box for a diamond).
struct PickOutline {
    bool screenSpace = false;
    bool hasHull = false;
    std::array<Vec2, 4> box{}, hull{};
};

// pick.cpp: pure functions over a World (no window or renderer), so they can be tested headless.
PickBounds pick_bounds(const World& w, Entity e, const VisualMeasure& measure);
std::vector<PickOutline> pick_outlines(const World& w, Entity e, const PickBounds& b, Vec2 designSize);
Vec2 pick_origin(const World& w, Entity e, const PickBounds& b, Vec2 designSize);
// `point` is world xy for world-space entities and a design pixel for screen-space ones. On a hit, *layerOut gets the layer.
bool pick_hit(const World& w, Entity e, const PickBounds& b, Vec2 point, Vec2 designSize, int* layerOut = nullptr);

// M109: a Sprite with a Billboard is a quad in the 3D scene, turned toward the camera that draws it, so in a perspective view it is picked and
// outlined by that quad, not by the 2D footprint. `view` is the drawing camera (billboard_view_of). False when the entity has no
// world-space Billboard sprite the renderer would draw. The corners are bottom-left, bottom-right, top-right, top-left, as the renderer
// places them (fa/render/billboard.h).
BillboardView billboard_view_of(const World& w, Entity camera);
bool billboard_quad(const World& w, Entity e, const VisualMeasure& measure, const BillboardView& view,
                    std::array<Vec3, 4>& corners);
// True when every corner is in front of the camera at `eye` looking along `forward` (a corner at or behind it has no screen point).
bool quad_in_front(const std::array<Vec3, 4>& quad, Vec3 eye, Vec3 forward);
// The ray's distance to the quad (both sides hit); false for a miss.
bool ray_hits_quad(Vec3 origin, Vec3 dir, const std::array<Vec3, 4>& quad, float& t);
// The flat side of an entity, for a view head on to the XY plane: pick_bounds without what such a view takes by its ray. A mesh,
// a geometry cache and a billboard sprite are 3D things: they have no handle of their own, and a billboard's Sprite no flat box
// (the result is then not valid when nothing else is left). `handle`: the result is the handle of an entity that draws nothing
// at all (the small square of an empty, light or camera; the outline of a Collider2D or a SoftBody2D counts as drawn).
PickBounds flat_pick_bounds(const World& w, Entity e, const VisualMeasure& measure, bool& handle);

// One thing in memory that closing the project would lose (Editor::unsaved_things).
struct UnsavedThing {
    std::string what;              // a sentence for the dialogs
    std::function<bool()> save;    // false: not written (a toast says why)
    std::function<void()> forget;  // drops it
    bool person = false;           // what it writes is the person's to save: never on an agent's press
};

// The agent name of "Save and open" in the question of a project switch: its own, and the person's alone, while one of
// `things` is the person's to save.
const char* switch_save_mark(const std::vector<UnsavedThing>& things);

enum class AiAnswer : std::uint8_t;

class Editor {
public:
    // The panels hand the textures they hold to these as they go, so they are declared first: destroyed last.
    struct RetiredTexture {
        std::uint64_t frame = 0;
        std::uint32_t image = 0, view = 0;
    };
    std::vector<RetiredTexture> retiredTextures_;  // replaced or let go: freed two frames later
    std::uint64_t uiFrame_ = 0;

    explicit Editor(EditorOptions options);
    ~Editor();

    // sokol callbacks
    void on_init();
    void on_frame(double dt);
    void on_cleanup();
    void on_event(const sapp_event* e);
    void feed_probe_input(InputProbe& input);
    int run();

    // ---------------------------------------------------------------- project / scene
    bool open_project(const std::string& dir);  // deferred to the next frame start
    // ~/.factoria/editor_recent.json (recent_projects.h); never read or written in the autotest.
    std::string recent_projects_file() const;
    void load_recent_projects();  // once, when the editor starts: recentProjects_ = the ones that exist
    void remember_recent_project(const std::string& dir);  // opened: first in the file, merged with what it holds
    void forget_recent_project(const std::string& dir);    // deleted from disk: out of the file
    // The cover picture of the "My games" wall (project_wall.h): the game's frame, 320 x 180, in <project>/.factoria/cover.png.
    // `always` false: skipped when one was written within the last minute (a save). Does nothing without a renderer, in the
    // autotest (unless a section turns it on: atCoverOn_) and for a flat (blank) frame.
    void write_project_cover(bool always);
    bool boot(const std::string& dir);  // immediate (tears down and rebuilds graphics)
    void forget_project();              // of boot(): what was of the project that closes
    bool has_project() const { return engine_ != nullptr; }
    World& world() { return engine_->world(); }
    // The project's importLimits (factoria.json), for the panels that decode a project picture; the defaults with no project.
    ImportLimits import_limits() const { return engine_ ? engine_->world().import_limits() : ImportLimits{}; }
    Engine& engine() { return *engine_; }
    const std::string& project_dir() const { return projectDir_; }
    const std::string& scene_path() const { return scenePath_; }
    bool open_scene(const std::string& path);
    void sync_scene_path();
    std::string command_scene_path();  // what a command without a path means: the open scene, or the running game's
    bool is_open_scene_file(const std::string& path) const;  // however it is spelled
    // Whether a scene.import_ascii or scene.ascii_edit call would write the open scene's file.
    bool writes_open_scene(const std::string& command, const Json& args) const;
    void note_clean_scene();    // the world is what the scene's file holds: after a load or a save
    void settle_clean_state();  // after the outermost edit: what a script changed since then is marked unsaved
    // Replacing the scene now would lose something no file holds (inside a call: unsaved before it, or changed by it).
    bool scene_drop_loses_work();
    void follow_scene_change();  // a scene change a script or an async load asked for was just made
    // What a script asked to load is made when its call ends, or dropped and answered with `unsaved_changes`.
    void end_scripted_scene_change(CommandResult& r);
    void begin_call_state();  // the outermost edit starts: remembers the scene if nothing of it is unsaved
    void
    reload_imported_scene();  // an import a script made over the open scene: the viewport reads the file when the call ends
    void install_command_overrides();
    bool save_scene_now();
    // keepUndo: Ctrl+Z brings back what was on screen before. keepHistory (with it): and the steps before that stay, for
    // a file the person changed from inside the editor.
    void reload_scene_from_disk(bool keepUndo = false, bool keepHistory = false);
    // `withCells` false: the cells carried in the snapshot ("$cells") are not put back (Play streams them by distance and suspends the
    // editor's cells); true: they come back, and the cells loaded since the snapshot stay as they are (cell_edit.h). `withCells`
    // false is also the start of Play: the terrains with edits are held in playTerrains_ and the game gets copies; true after that
    // (Stop) puts the held ones back, the game's copies are dropped.
    void restore_scene(const Json& snapshot, bool withCells = true);
    // snapshot_scene plus the cells loaded for editing, under "$cells" (snapshot_scene leaves streamed cells out): what the undo stack,
    // Play and the AI's revert keep. restore_scene reads it back.
    Json snapshot_state();
    void
    reset_feel_choices();  // feel.reduceMotion / reducedEffects back to following the system (a Play session starts and ends)

    // ---------------------------------------------------------------- play mode
    PlayState play_state() const { return play_; }
    void play();
    void pause();
    void step_once();
    bool game_may_run();
    void load_game();
    void stop(bool tellWaiting = true);  // false: the caller applies what was changed during Play right after
    void tell_waiting_vehicle_changes();
    void check_vehicle();          // "Check vehicle": the report of the section's vehicle, worked out on a thread
    void vehicle_report_poll();    // every frame
    void vehicle_report_settle();  // before a project is let go

    // ---------------------------------------------------------------- play sessions (play_session.cpp)
    // Play .. Stop is recorded (input, frame times, warnings/errors, F9 marks) and written to .factoria/sessions/<name>/ at Stop.
    void session_begin();
    void session_end();
    void session_frame(double dt, std::uint64_t frameBefore);  // after Engine::frame while Playing
    void session_note_input_end();                             // where going back in time stopped the recording
    void mark_problem();                                       // F9: pause, screenshot, ask for a note
    // The time bar (timebar.cpp): the engine keeps the past of a game played here (timebar_host, before the frame),
    // timebar_apply does the one restore the bar asked for, timebar_read reads what there is to show.
    void timebar_host();
    void timebar_apply();
    void timebar_read();
    void timebar_step_back();  // F8
    void timebar_keep_moment();
    void timebar_toggle_keep();
    void timebar_moved();  // after the engine restored: selection, scene path, what to say
    // The bar as a row of the toolbar or of the Play overlay, with its popups.
    // What the bar's list and tooltips say in numbers. While the game runs they change at every step: they are said
    // again ten times a second.
    const TimebarModel::Figures& timebar_figures();
    // What the autotest and editor.ui name: noted by the build, recorded by track_timebar() once it has been laid out.
    void timebar_note(std::string name, std::string node, std::optional<Rect> px = std::nullopt);
    void track_timebar();
    void declare_timebar(toolui::Ui& ui);
    void declare_timebar_slider(toolui::Ui& ui, float width);  // 0: the room there is
    void declare_timebar_popup(toolui::Ui& ui, const std::string& anchor, bool withBar);
    void declare_timebar_mark_row(toolui::Ui& ui, const TimebarMark& mark, std::size_t index, bool inMenu);
    void mark_finish(bool save);
    bool declare_mark_ask();  // true: the question is up (declare_app_dialogs)
    void ai_attach_session(const SessionReport& report, const std::string& note);  // summary + mark pictures
    void ai_attach_last_session();  // summary into the message + mark pictures

    // ---------------------------------------------------------------- selection & edits
    // The selection is what the user points at in the viewport for the AI; nothing edits it by hand. It is a set of entity
    // ids with a primary (selection.h); selected() and selected_id() are the primary, so a caller that wants one entity
    // needs nothing else. Every write goes through `selection_`.
    Entity selected();
    void select(Entity e);
    void select_id(const std::string& id) { selection_.replace(id); }
    // Selects exactly `ids` (in that order) with `primary` as the primary (the last id when `primary` is not in the list),
    // and makes it the row the next Shift click starts from and the tree scrolls to. Paste and Duplicate select what they made.
    void select_ids(const std::vector<std::string>& ids, const std::string& primary);
    const std::string& selected_id() const { return selection_.primary(); }
    // The whole set. In Edit it first drops the ids whose entity no longer exists (deleted, or removed by an undo or a
    // scene load), so what it returns is alive; in Play and Pause it does not prune (the game may destroy an entity that
    // Stop brings back), so the readers skip an id that is gone. selected() and selected_id() never prune, so a selected
    // entity that an undo removed and a redo brings back is still selected.
    const Selection& selection();
    // For the code that edits the set (Ctrl/Shift clicks, select all): add, toggle, range.
    Selection& selection_mut() { return selection_; }
    // The set as it is, without pruning: for drawing (every frame) and for reading. A caller that meets an id that is no longer in
    // the scene skips it; the ones that act (copy, delete, move) call selection() or selection_roots().
    const Selection& selection_peek() const { return selection_; }
    // What a delete, a duplicate, a reparent or a gizmo drag of the selection acts on: the selected entities that exist and have
    // no selected ancestor, in the order the Hierarchy shows them (the tree order of the scene). Prunes the set first.
    std::vector<std::string> selection_roots();
    // Records an undo snapshot (coalesced per key) and marks the scene dirty. Call BEFORE mutating.
    // Returns true when it pushed a new snapshot entry (false: coalesced into the last one, or not in edit mode).
    bool begin_edit(const std::string& key);
    void mark_dirty() {
        note_scene_edit();
        note_cells_edit();
    }
    void note_scene_edit() {
        dirty_ = true;
        ++sceneEdits_;
    }
    // Tells the cells (cell_edit.h) which loaded cell an edit may have changed: the cells of the selected entities (and `extraId`, an
    // entity a command names), so the dirty check hashes those first and the others one per frame. With nothing to name it checks
    // every cell. Undo, Redo and snapshots always check every cell.
    void note_cells_edit(const std::string& extraId = std::string());
    // Unsaved changes of the scene file or of a cell of a streamed world loaded for editing (Cells section). Terrain data not written
    // yet is not counted here: has_unsaved_work() adds it.
    bool dirty() const { return dirty_ || cells_.any_dirty(); }
    // Unsaved edits (scene or cells), or a Terrain has samples, holes or splat weights not written yet (they are not in the scene file):
    // what closing, reloading and opening another scene ask about.
    void save_focused_document();  // Ctrl+S and File > Save: the focused document panel saves its file, else the scene
    // Unsaved work (unsaved.cpp): one list that the quit dialog, the project switch and has_unsaved_work() share.
    std::vector<UnsavedThing> unsaved_things();
    // What the AI pages of Settings hold and have not written, each with its page (settings_ai_drafts.cpp): for that
    // list, and for the question asked when Settings closes.
    std::vector<std::pair<const char*, UnsavedThing>> ai_unsaved_things();
    bool save_ai_drafts();  // false: something was not written, and it is still there
    void forget_ai_drafts();
    std::string ai_draft_page();  // the page to go back to: the one in front if it holds changes, else the first
    bool has_unsaved_work();      // the list is not empty: closing the project would lose something
    bool save_all_unsaved(std::string* failed);  // stops at the first save that fails and names it in *failed
    void forget_all_unsaved();
    bool has_unsaved_scene();       // dirty() or has_unsaved_terrain(): what a scene reload, switch or export concerns
    bool has_unsaved_dialogue();    // the Dialogue panel's buffer has edits that are not saved
    bool has_unsaved_terrain();     // a Terrain has samples, holes or splat weights not written yet
    void forget_unsaved_terrain();  // "Discard and quit": the terrains count as written, so closing does not ask again
    bool save_unsaved_graph();
    bool save_unsaved_platform_settings();
    bool save_unsaved_graphics_settings();
    bool save_unsaved_tool_servers();  // the open form and the pasted JSON go into the list first
    bool declare_quit_ask();
    bool declare_project_switch_ask();
    // Throws unsaved_changes when a command that replaces the scene would drop unsaved changes without discardUnsaved.
    bool check_scene_replace(const char* command, const Json& args);
    // What Ctrl+Z and the Edit menu do: a file's tab that has the keyboard steps its document, else the scene.
    void undo();
    void redo();
    // The scene's history alone, whatever has the keyboard: what a tool or a control of the scene calls.
    void step_scene(bool forward);
    // Records a command entry (forward and inverse command lists, nothing of the scene) as one undo step, coalesced the
    // way begin_edit coalesces: the same key within kEditCoalesceSeconds merges into the previous entry if that one is a
    // command entry (a snapshot entry and a command entry never merge into each other). Clears redo and marks the scene
    // dirty. Returns false (nothing recorded) outside edit mode. edit_command calls it AFTER the command succeeded, with
    // the plan undo_inverse.h built before it ran (docs/EDITOR.md, "Undo entries").
    bool push_command_entry(const std::string& key, std::vector<UndoCommand> forward, std::vector<UndoCommand> inverse,
                            CoalesceMode mode = CoalesceMode::Replace);
    // Removes the oldest undo entries of terrain `id` whose step the terrain's own history let go (editor_app.cpp).
    void drop_terrain_entries_past_history(const std::string& id);
    // The foliage counterpart (editor_app.cpp): after_command hands every foliage.* result to note_foliage_result, which takes the
    // undo and redo rows of steps the foliage history lost out of both lists (`all`: every foliage command of `id`).
    void note_foliage_result(const Json& args, const CommandResult& r);
    // Why a foliage history forgot: what the toast says.
    enum class FoliageWhy { Silent, Cleared, Evicted, Trimmed };
    void drop_foliage_rows(const std::string& id, bool all, std::uint64_t historyId, std::uint64_t lost,
                           FoliageWhy why);
    size_t undo_depth() const { return undo_.size(); }
    size_t redo_depth() const { return redo_.size(); }

private:
    void step_history(bool forward);
    void step_group(bool forward);
    // The entries of `group` left on top, up to one that goes on over later frames (a move of files).
    void step_rest_of_group(std::uint64_t group, bool forward);
    // One undo (forward false) or redo step of a Command entry: all of its commands or none (a failure puts the scene back).
    bool run_undo_commands(const UndoCommands& cmds, bool forward);

public:
    // ---------------------------------------------------------------- UI helpers
    // A message at the top of the window. Three are in sight and the older ones fold into an "N more" line that opens
    // the log; the same one twice in a row is one with a count; one without a button takes no clicks.
    void notify(const toolui::Text& text, int level = 0);
    std::string english(const toolui::Text& text) const;  // for the Log, which stays English
    // A toast with a button: it stays longer and does not vanish while the mouse is over it.
    void notify_action(const toolui::Text& text, const toolui::Text& label, std::function<void()> action,
                       const std::string& id);
    void add_toast(Toast toast);
    void show_log();  // the Console's Log view, in front
    void open_screenshots_folder();
    void
    set_window_title(const std::string& title);  // the OS window's title (editor_window_title); windowTitle_ keeps it
    void focus_window(const char* name) { pendingFocus_ = name; }
    void run_console_line(const std::string& line);
    void console_print(const CommandResult& r);
    void console_poll_device();  // the answers of the commands typed with `device`
    // Commands typed in the Console or called by the AI go through these two hooks (editor_app.cpp):
    // command_edits_scene() is false for commands that only write FILES (prefab.save, scene.format, scene.ascii_edit,
    // scene.import_ascii with `path`) and for the feel.* effects (a moment of the running game), so they neither take an undo snapshot nor mark the scene dirty; after_command() reloads
    // the scene when scene.import_ascii or scene.ascii_edit rebuilt the scene file that is open (Ctrl+Z brings back what was
    // on screen).
    bool command_edits_scene(const std::string& name, const Json& args) const;
    void after_command(const std::string& name, const Json& args, const CommandResult& result);
    const TextureEntry* texture_for(const std::string& path);
    VisualMeasure visual_measure();  // texture sizes and text layout for the engine's bounds code
    PickBounds bounds_of(Entity e);
    void mesh_local_box(Entity e, Vec3& lo,
                        Vec3& hi);  // the selection box of a MeshRenderer in its own space (viewport.cpp)
    Entity pick_at(Vec2 designPos);
    // Two questions, two answers: whether the game is a 2D one (its camera's projection), and whether the picture in the
    // viewport is drawn in perspective (the free camera can look at a 3D scene from the top).
    bool scene_is_2d();
    bool view_is_perspective();
    bool view_is_flat();  // orthographic and head on to the XY plane: where the 2D tools work
    // The game's HUD is in the picture: always with the game's camera, which is also what shows outside Edit.
    bool hud_shown() const { return play_ != PlayState::Edit || !viewCam_.free || viewCam_.hud; }
    // The viewport's own camera (editor_camera_ui.cpp).
    Entity game_camera();
    EditorCamera view_camera_of_game(Renderer& r);
    bool view_bounds(const std::vector<Entity>& entities, bool points, DVec3& lo, DVec3& hi);
    void view_camera_sync();
    void view_camera_read_settings();  // before the engine draws: the renderer is given the view, or none
    void view_camera_follow_scene();
    // True: the camera has the mouse. `hovered`: the pointer is on the picture.
    bool view_camera_input(Renderer& r, Vec2 imgMin, Vec2 size, bool hovered);
    void view_camera_set_free(bool on);
    void view_camera_begin_gesture(Renderer& r);
    void view_camera_preset(CameraPreset preset);
    void view_camera_frame(bool selectionOnly);
    bool view_camera_place_game();
    void view_camera_set_trackpad(bool on);
    void view_camera_touched();
    void view_camera_save();
    void view_camera_rest();
    ViewportCameraUi viewCam_;
    // Transform gizmos of the viewport (viewport_gizmo.cpp). gizmo_frame runs once per viewport frame (edit and paused): keys,
    // layout, hover, starting / updating / ending a drag. It returns true when the click was taken by a handle (so it must not
    // select). gizmo_draw paints the handles with the draw list. Every change is a scene.set_component call on Transform through
    // edit_command, so undo, the scene file and "lost on Stop" come with it.
    bool gizmo_frame(Renderer& r, Vec2 imgMin, Vec2 size, bool hovered);
    void gizmo_draw(SceneOverlay& dl);
    // One step of a drag of several entities (viewport_gizmo.cpp): writes the move, the turn or the scale to every member.
    CommandResult write_group_drag(Vec3 primaryValue, Vec3 groupWorld, float turn, std::string* err);
    void gizmo_end_drag(bool cancel);
    // 3D joints of the viewport (viewport_joints.cpp). joints_frame runs once per viewport frame before gizmo_frame (edit
    // and paused) while no tool owns the clicks: hover, starting / updating / ending a drag of a handle; true when the
    // pointer is on a handle, so the gizmo and the click selection leave it alone. joints_draw paints the lines, and the
    // handles only in a frame joints_frame ran.
    struct JointView {
        std::string id;
        JointFrame frame;
        float radius = 0;      // world length of the arcs and cones: the same size on screen
        bool handles = false;  // the primary selection is the joint's entity or the body it connects
        bool ownConnected = false, ownSwing2 = false;
    };
    std::vector<JointView> joint_views(Renderer& r, Vec2 imgMin, Vec2 size);
    bool joints_frame(Renderer& r, Vec2 imgMin, Vec2 size, bool hovered);
    void joints_draw(SceneOverlay& dl, Renderer& r, Vec2 imgMin, Vec2 size);
    void joint_end_drag(bool cancel);
    // The selected WorldCanvas (viewport_canvas.cpp), called like the joints' pair: canvas_frame handles the two size
    // handles and says when the pointer is on one; canvas_draw paints the outline, and the handles only in that frame.
    bool canvas_frame(Renderer& r, Vec2 imgMin, Vec2 size, bool hovered);
    void canvas_draw(SceneOverlay& dl, Renderer& r, Vec2 imgMin, Vec2 size);
    void canvas_end_drag(bool cancel);
    Vec2 image_size_of(const std::string& path);

    // ---------------------------------------------------------------- panels
    void build_ui(int width, int height);  // of the window, in pixels
    // The main menu (main_menu.cpp): build_main_menu makes the tree from the editor's state (`native`: for the system menu bar of
    // macOS: no Quit in File, an Export menu instead of the bar's click item, no version text), draw_main_menu shows it.
    menu::MainMenu build_main_menu(bool native);
    void draw_main_menu();                   // the macOS system menu bar, kept up to date
    float menu_bar_height() const;           // logical units of the window's own menu bar, 0 without one
    void declare_main_menu(toolui::Ui& ui);  // that bar (menu_bar.h), into the shell's row for it
    void track_main_menu();                  // its names for the autotest and the agents, after the build
    menu::BarState menuBar_;
    std::unique_ptr<NativeMenu> nativeMenu_;    // the macOS system menu bar; null = the window has its own bar
    bool nativeMenuChecked_ = false;            // nativeMenu_ is made on the first frame
    std::string nativeMenuLanguage_;            // the language nativeMenu_ was built in
    const toolui::Strings& menu_words() const;  // the menu's: the frame's, or English before there is one
    // menu_words().resolve(key), kept until the language changes: a string that already had it takes it without
    // allocating.
    const std::string& said(toolui::TextKey key);
    std::unordered_map<std::string_view, std::string> said_;
    std::uint64_t saidGeneration_ = 0;
    // The frame (shell.h, shell_editor.cpp): the toolbar, the dock with the panels and the status line. Made with the
    // first frame of an open project, dropped when it closes.
    std::unique_ptr<Shell> shell_;
    BarText barText_;                               // what the frame's bars say, made again when it changes
    std::optional<ShellPrefs> savedPrefs_;          // the switches the layout store was last given
    std::array<bool*, kShellPanels> panel_flags();  // the show* flags, in the order of shell_panels()
    void build_shell();
    void save_shell();
    void drop_shell();
    // Settings and Help with no project open, alone over the start screen (welcome_settings.cpp).
    bool welcome_settings_open() const { return !engine_ && (showSettings_ || aiCloseAsk_ || welcomeHelp_); }
    void build_welcome_shell();
    void welcome_settings_step(int width, int height, float scale, float top);
    void welcome_keys();
    void open_welcome_settings();
    void leave_welcome_settings();
    bool welcomeBack_ = false,
         welcomeAsk_ = false;  // writes the layout file and lets go of the frame (before the painter goes)
    void panel_closed(std::size_t panel);
    void declare_toolbar();
    ToolbarState toolbar_;         // the Panels button's list (frame_toolbar.h)
    InterfaceSettings interface_;  // theme, scale, names, motion; the two other switches are the members below
    // The theme and the scale are the person's (interface_settings.h): the file, what it holds now, reading it.
    std::filesystem::path person_settings_file() const;
    void read_person_interface(std::vector<std::string>& warnings);
    InterfaceSettings savedPerson_;  // what the person's file was last told
    // The language to show: the person's choice, else the system's (English if the editor has none that fits).
    std::string interface_language() const;
    bool language_chosen_here() const;
    void apply_interface();
    std::vector<std::string> systemLanguages_;  // filled by run(): empty in tests and the autotest, which read English
    std::string autotestLanguage_;              // FA_EDITOR_AUTOTEST_LANGUAGE, in the autotest only
    // ---- The Settings window (settings_window.h, settings_editor.cpp)
    std::shared_ptr<SettingsDock> settings_;
    bool showSettings_ = false;
    SettingsDock& settings_dock();
    void declare_settings_panel();
    void update_settings_panel();
    void open_settings(std::string_view page);
    void open_interface_settings() { open_settings("interface"); }
    void settings_interface_page(SettingsForm& form);
    void settings_graphics_page(SettingsForm& form, bool footer);
    // ---- The field at the bottom (quick_field_editor.cpp)
    std::vector<toolui::menus::Item> quick_actions();
    std::vector<QuickFixed> quick_fixed();
    QuickFieldHost quick_host();
    void quick_pick(const QuickPick& pick);
    std::optional<QuickField> quick_;
    QuickPick quickPick_;        // made while the frame is declared, done once it is
    bool aiFocusInput_ = false;  // the AI Assistant's message box takes the keyboard
    // What a double click on a file of the Project panel does. False: nothing opens a file of its kind.
    bool open_project_file(const std::string& path, const std::string& type);
    // The row over the scene and the View button's list (view_button.cpp).
    void declare_view_header();
    void track_view_header();
    const std::vector<toolui::menus::Item>& view_items();
    bool view_scene_is_flat();  // scene_is_2d(), asked again only when the world changed
    void at_track_menu(const std::vector<toolui::menus::Item>& items);
    std::vector<toolui::menus::Item> viewItems_;
    std::uint64_t viewItemsKey_ = 0;
    std::array<std::uint64_t, 3> flatKey_{};
    bool flat_ = true;
    std::array<std::string, 3> viewIds_;          // the nodes of the row's camera, place and View buttons
    void show_in_files(const std::string& path);  // the Files panel, at that file
    void open_panel(std::string_view id);         // opens it or brings it to the front
    // Play takes the whole window (the Play menu's switch): the scene and, over it, Pause and Stop.
    bool full_play() const { return shell_ && playFullWindow_ && play_ != PlayState::Edit; }
    void declare_play_overlay();
    void validate_now();     // File > Validate Project
    void take_screenshot();  // File > Save Screenshot
    void declare_status_bar();
    bool route_event(const sapp_event& e);                                   // true: the running game may get it too
    void pump_text_input();                                                  // the input method and the focused field
    std::unique_ptr<TextInputBridge> textInput_;                             // none without a window
    void at_track_node(const std::string& name, const std::string& nodeId);  // a node of the toolkit, by a legacy name
    // What a toolkit canvas draws: a rectangle of pixels inside the node `nodeId`.
    void at_track_rect(const std::string& name, const Rect& px, const std::string& nodeId, bool enabled = true);
    // A point of the view over the scene (logical units): a handle, a point of a tool.
    void at_track_scene(const std::string& name, Vec2 at, bool enabled = true);
    // Back to the welcome screen (no project): the UI and the engine are torn down on the next frame like in open_project.
    void close_project() { pendingWelcome_ = true; }
    void draw_viewport();
    void declare_scene_room(toolui::Ui& ui, const std::string& area);
    // A dialog or a menu of the toolkit is open: the scene's keys and its pointer wait.
    bool popup_open() const { return shell_ && shell_->ui().blocking_modal(0) != toolui::kNoNode; }
    // The Log (log_editor.cpp, log_panel.cpp).
    class LogPanel& log_panel();
    // The Performance panel (perf_editor.cpp).
    class PerfPanel& perf_panel();
    struct PerfHost perf_host();
    void declare_perf_panel();
    void update_perf_panel();
    void track_perf();
    // The Reports panel (reports_editor.cpp): play sessions and AI reviews.
    class ReportsPanel& reports_panel();
    struct ReportsHost reports_host();
    void open_reports(const std::string& tab, const std::string& select = {});
    void open_report_place(const std::string& scene,
                           const std::string& entity);  // opens it; the entity once it is open
    void declare_reports_panel();
    void update_reports_panel();
    void track_reports();
    struct LogHost log_host();
    void keep_log_history();
    void declare_log_panel();
    void update_log_panel();
    void track_log();
    // The Console panel's Audio and Validation views (log_views.cpp).
    struct ConsoleViews& console_views();
    bool audio_view_shown();
    void start_validation();  // project.validate in the background
    void take_validation();
    // The AI Assistant (ai_editor.cpp, ai_panel_view.cpp).
    struct AiDock& ai_dock();
    void declare_ai_panel();
    void update_ai_panel();
    void track_ai();
    struct AiPanelHost ai_panel_host();
    std::size_t ai_panel_signature();
    std::optional<toolui::Thumbnail> ai_picture(const std::string& path, bool large);
    void ai_answer_card(std::uint64_t id, AiAnswer answer);
    // The AI pages of the Settings window that edit the project's settings file (settings_roles_editor.cpp and the
    // others): false while ai.json is being read, with the row the page is walked by.
    bool settings_ai_ready(SettingsForm& form, std::string_view row);
    void settings_ai_banner(SettingsForm& form);  // the project's file: accept, ignore, delete
    // Before Save replaces a file that was never accepted; true when "Replace it" was pressed.
    bool settings_ai_replace_question(SettingsForm& form, std::string_view from);
    std::string ai_config_problem();  // why ai.json could not be read, "" when it could
    void settings_roles_page(SettingsForm& form, bool footer);
    void restart_ai_roles(const ai::AiConfig& cfg);          // the rows start from `cfg`, keeping edits when asked to
    bool ai_roles_pending() const;                           // edits that Save has not written
    bool save_ai_roles(bool asDefaults, bool over = false);  // the person alone; over: a file changed outside
    void settings_assets_page(SettingsForm& form, bool footer);  // settings_assets_editor.cpp
    bool ai_limits_edited() const;
    bool ai_assets_pending();                // routes, sites, keys, programs or limits that Save has not written
    bool save_ai_limits(bool over = false);  // the person alone
    void reset_ai_assets_tab();              // the project's routes and sites back to your defaults
    void settings_extensions_page(SettingsForm& form, bool footer);  // settings_extensions_editor.cpp
    void settings_extensions_footer(SettingsForm& form);             // one Save for it and the Token savers
    void look_at_ai_extensions();                                    // whether each one loads, read aside
    bool ai_extensions_pending() const;
    bool save_ai_extensions(bool over = false);  // the person alone
    void add_ai_extension();
    void import_ai_hooks();
    void settings_savers_page(SettingsForm& form, bool footer);  // settings_savers_editor.cpp
    void declare_ai_economizer(SettingsForm& form);
    void poll_ai_economizer();
    std::string ai_roles_summary();  // the current roles, one per line (tooltip of the AI menu's Roles...)
    // The AI pages of Settings that edit ai.json or the project's file (AI > AI Settings... and AI > Roles... open them): Roles,
    // Assets, Extensions and Token savers. Save goes through ai::save_asset_settings and its kin: only the sections a page
    // edits change in the user's ai.json.
    // The Memory page of Settings (AI > Memory...; settings_memory_page.cpp, ai_memory_model.h)
    void open_ai_memory();
    void settings_memory_page(SettingsForm& form);  // settings_memory_editor.cpp
    void reset_ai_memory_state();  // project switch and quit: stops a Tidy that is running and forgets the page's state
    // Fills the draft from `cfg`. keepAssets: carry the unsaved edits of the Assets page over (a Save on another page).
    // `cfg` is the user's config (ai.json as loaded): the extensions and providers come from it; the asset routes and
    // sites come from the open project's resolved config when a project is open (ai_window_config).
    // What of the old draft stays when it is filled again: nothing, the drafts of the other pages (the Extensions and
    // Token savers pages' and the typed limits), or everything typed (the rows not touched follow the files).
    enum class AiDraftKeep { Nothing, OtherPages, Typed };
    void ai_settings_load(const ai::AiConfig& cfg, AiDraftKeep keep = AiDraftKeep::Nothing);
    Result<ai::AssetSettings> ai_settings_build(const ai::AiConfig& cfg) const;
    bool ai_settings_dirty(const ai::AiConfig& cfg) const;
    // The AI settings of the open project (ai_project_ui.cpp; docs/ai-providers/AI_PROVIDERS_AGENT.md "The AI pages of Settings", docs/AI_PROVIDERS.md "Per project"): with a
    // project open the pages edit <project>/.factoria/ai/settings.json (ai::resolve_ai_config_over says where each value comes
    // from, ai_project_edit.h what to write); without one it edits ai.json. The editor is the only writer that records trust.
    struct AiProjectUi {
        bool have = false;  // `resolved` is the resolution of `dir`
        std::string dir;
        ai::ResolvedAiConfig resolved;
        std::optional<Error> error;  // the resolution failed: the project's file was accepted and is invalid now
        long long atMs = 0;
        std::string
            ignoredHash;  // the file the user chose to ignore (its hash): no banner, no effect, a Save replaces it
        std::string actionError;  // why Accept / Reset / Save of the project's file failed
        // Two questions the pages ask where the person is (settings_roles_editor.cpp).
        bool replaceAsk = false;  // "Replace the project's AI settings file?": a Save would replace the ignored file
        bool replaceOk = false;   // the user confirmed: the next ai_project_save may replace it (and clears this)
        std::string askFrom;      // which Save asked ("roles", "assets")
        bool deleteAsk = false;   // "Delete the project's AI settings file?"
    } aiProj_;
    std::atomic<bool> aiProjStale_{true};  // the next ai_project_refresh() resolves again
    void
    ai_project_invalidate();  // ANY thread: drop every cache of the project's resolution (a save, reset, accept, ai.json change, project switch)
    const AiProjectUi&
    ai_project_refresh();  // main thread: the resolution of the open project (again when stale or older than a second)
    ai::AiConfig ai_user_config();  // ai.json as the editor holds it (the engine's defaults when it was not read yet)
    ai::AiConfig
    ai_window_config();  // what the AI pages edit: the project's resolved config with a project open, else ai.json's
    bool ai_project_open() const { return !projectDir_.empty(); }
    bool
    ai_project_locked();  // a file that waits for Accept / Ignore, or one that cannot be read: nothing is saved or reset until then
    void ai_project_accept();
    // Before a Save replaces the project's ignored file: its copy (settings.replaced.json), or the error that says Save must be confirmed or
    // the copy could not be made. Nothing to do (ok) when no ignored file would be replaced. Called before anything else is written.
    Result<void> ai_project_keep_replaced_copy();
    Result<void>
    ai_project_save(const Json& overrides, const std::string* expectedHash = nullptr,
                    bool* changed = nullptr);  // save_project_settings(..., recordTrust=true): what the user chose here
    // The editor's own write of the project's file: the drafts made from the file as it was (`before`, its hash) now come
    // from it as it is. A draft made from another one keeps its hash, so its Save still finds the change.
    void ai_project_file_written(const std::string& before);
    // Save over a file the user ignored (it came with the project and was never accepted) replaces it: first ask. True = go ahead; false =
    // the page was told to ask (`from` is the Save that asked).
    bool ai_project_replace_allowed(const char* from);
    void ai_project_delete_file();  // removes the project's file and forgets its trust record (after the question)
    Result<void> ai_project_reset(const std::string& pointer);
    Result<void> ai_project_after_defaults(
        const ai::AiConfig& wanted);  // after Save as my defaults: the project's file keeps only what still differs
    Result<void> ai_user_config_reload();  // load ai.json again into aiConfig_ (and drop the caches)
    // ai.settings.set (run by an AI agent or an MCP client) wrote the user's ai.json (aiUserFileChanged_) or the
    // project's file (aiProjectFileChanged_) behind the windows' back. The callbacks run on the calling thread: they drop the caches
    // and raise the flag, and this (main thread, once per frame) does the rest: reload ai.json, detect the providers again (the key
    // and program checks) and reload the Roles edits and the draft of the AI pages, keeping the rows the person had changed.
    std::atomic<bool> aiUserFileChanged_{false}, aiProjectFileChanged_{false};
    void ai_settings_changed_elsewhere();
    std::string ai_project_settings_path() const;
    // The Help window (help_panel.cpp): the documentation and the Engine Feedback of the project, in two tabs.
    void open_help(std::string_view page);  // the Documentation tab, at `page` ("": where it was)
    void open_feedback();                   // the Engine Feedback tab
    HelpDocs& help_docs();
    void declare_help_panel();
    void update_help_panel();  // after the frame: its widgets by name
    std::shared_ptr<HelpDocs> help_;
    std::string helpTab_ = "docs";                                // "docs" | "feedback"
    std::vector<std::pair<std::string, std::string>> helpNodes_;  // name, node of what the last build declared
    bool welcomeHelp_ = false;                                    // Help is up over the start screen
    void show_help_window();
    void declare_feedback_tab();      // feedback_panel.cpp
    void declare_feedback_dialogs();  // its three questions, declared last
    // Feedback sharing (feedback_share_ui.cpp; docs/EDITOR.md, "Sharing feedback"). share_choose_mode is the only place that sets the
    // sharing mode, reached by a click in the consent dialog or Feedback Settings and by nothing else: no command, MCP tool or script.
    void feedback_share_tick();  // once per frame: the threads' results, then (each second) consent, queue, ask, flush
    bool declare_share_consent();  // the dialog that asks while the mode is unset
    bool
    declare_send_window();  // the Send feedback dialog: every entry that would be sent, with its text and a checkbox
    void send_window_row(ShareUi::SendRowUi& r, bool choosing);
    void settings_share_page(SettingsForm& form);  // Settings > Feedback
    bool share_refresh_status();                   // what it shows, read again; true when that changed
    void open_share_settings();
    void open_send_window();   // Send feedback: by the mode, the window, the consent dialog first, or why not
    void build_send_window();  // plans the rows from the feedback file and starts their AI check
    void send_window_apply();  // Send: store and queue the checked rows, leave the others out, flush
    void send_window_finished(int sent, const std::string& message);  // the flush Send asked for is over
    void share_fill_consent_preview(const std::string& file, const Json& doc);
    void share_choose_mode(ShareMode mode);                         // the default
    void share_choose_project_mode(std::optional<ShareMode> mode);  // this project's own (nullopt = follow the default)
    void share_start_flush(bool force, std::uint64_t session = 0);
    void share_start_verdicts(
        const std::string& feedbackFile);  // ask the server what the engine developers decided (a thread)
    void share_start_sign_in();
    void share_start_ai_checks();
    ShareUi share_;
    std::shared_ptr<ShareAutotestNet> atShareNet_;
    std::unique_ptr<ScopedShareEnv>
        atShareEnv_;  // the autotest: a fake transport and a config folder of its own, no network
    // The "Post-processing" section of the Inspector (postfx_panel.cpp; the level row, a camera or a PostProcess volume):
    // the stack a camera draws in the order the effects run, with each effect's switch, fields, the source of each value
    // (the camera's own PostProcess, a volume), what this renderer draws (render.supports) and the custom passes. Edits
    // and the look buttons are postprocess.set / postprocess.apply_preset calls through edit_command (one undo step
    // each); the A/B checkbox switches the renderer's stack off without touching the data (Renderer::set_post_bypass).
    void declare_postfx_section(toolui::Ui& ui, InspectorHost& host, const InspectorDrawers& drawers,
                                const std::string& entity);  // "": the level row (the main camera)
    // PostProcess.customPasses of the edit target (`list`): add, enable, reorder, remove, position, material and params,
    // each one a postprocess.set of the whole array (postfx_custom.h).
    void declare_postfx_custom(toolui::Ui& ui, InspectorHost& host, const Json& list);
    void update_postfx_section();  // every frame: the A/B switch released when out of sight; built again on changes
    bool postfx_fits(Entity e);    // a Camera or a PostProcess: the section is shown for it
    void postfx_release();         // the A/B switch goes back to "stack on"
    // postprocess.set on the edit target; false (and postFx_.error) when refused; ownStep: never merged with the edit
    // before (a click, not a drag); entry: the customPasses index being edited, part of the undo key (a drag on one
    // pass never merges into another's)
    bool postfx_edit(const Json& fields, bool ownStep = false, int entry = -1);
    bool postfx_preset(const std::string& name);  // postprocess.apply_preset on the edit target
    std::string
    postfx_target_id();  // the entity an edit goes to: the chosen volume, else the camera (the main one when none chosen)
    PostFxUi postFx_;
    // Animation panel (anim_editor.cpp; Panels > Animation): the clips of the selected entity's Animator as a dopesheet and a curve
    // view (anim_clips_panel.cpp, on the toolkit), a time ruler to scrub, event markers, record mode and the onion skin. Every edit of a clip is an anim.* command through
    // anim_edit(), so the Console and the AI see the same calls; a clip file is not part of the scene, so its undo steps are
    // entries of the same stack (`{"$clip": {path, clip}}`: the arguments of anim.restore) and undo() / redo() run them.
    AnimClipsPanel& anim_clips();
    void declare_animation_panel();  // the panel's body in the dock
    void update_animation_panel();   // once a frame: playback and the pose
    Anim3DView& anim_view3d();       // the 3D mode (anim3d_view.h)
    void track_anim_nodes(const std::vector<std::pair<std::string, std::string>>& nodes,
                          const std::vector<std::pair<std::string, std::string>>& lists, bool plainKeys);
    void track_animation();    // the autotest's names of the panel's controls
    void anim_show_autorig();  // the panel, on its clips, at Auto-rig
    std::shared_ptr<AnimClipsPanel> animClips_;
    std::shared_ptr<Anim3DView> anim3dView_;
    std::string animModesId_;         // the node of the 2D | 3D | Graph switch
    bool animGraphDeclared_ = false;  // the view declared last was the graph
    void anim_refresh_owner();
    Entity anim_owner();
    std::string anim_clip_path();  // the file of the clip being edited ("" = none)
    bool anim_edit(const std::string& key, const std::vector<ModelCall>& calls, std::string* error = nullptr);
    bool anim_new_clip(const std::string& name, double duration, bool loop, std::string* error = nullptr);
    void anim_select_clip(const std::string& name);
    void anim_pose();    // poses the animated entity at the playhead (edit mode)
    void anim_unpose();  // puts the rest values back (before a save, a scene edit, Play)
    void anim_set_playhead(double t, bool pose = true);
    void anim_apply_clip_undo(const Json& entry, bool forward);  // an undo / redo step of a clip file
    bool anim_generate_clip(std::string* error = nullptr);
    bool anim_record_edit(const std::string& key, const Json& args, CommandResult& out, std::string* error);
    void anim_cancel_step();  // Esc during a recorded gizmo drag: the key it wrote goes away
    void anim_update_onion(Renderer& r);
    void anim_draw_onion(SceneOverlay& dl, Renderer& r);
    void anim_draw_record_frame(SceneOverlay& dl, Vec2 imgMin, Vec2 size);
    bool anim_recording() const { return anim_.recording && showAnimation_; }
    AnimUi anim_;
    // Timeline panel (timeline_editor.cpp; Panels > Timeline): the *.timeline.json of the selected entity's Timeline
    // component, or one opened by hand (timeline_panel.cpp draws it). Every edit is a timeline.* command run by
    // timeline_edit(), so the Console and the AI see the same calls; a timeline file is not part of the scene, so its undo
    // steps are entries of the editor's own stack ({"$timeline": timeline.restore arguments}). Scrubbing writes the sampled
    // values into the world WITHOUT marking it changed and timeline_unpose() puts the rest values back (before a save, a
    // scene edit, Play, closing the panel).
    void declare_timeline_panel();
    void update_timeline_panel();  // once a frame: the file, the preview's clock, the pose
    void track_timeline();         // the autotest's names of the panel's controls
    CutsceneHost timeline_host();
    bool open_timeline_document(const std::string& rel);  // *.timeline.json; false and a toast on failure
    void timeline_switch(const std::string& rel, bool pinned);
    void timeline_refresh_file();
    void timeline_reload(bool now = false);  // `now`: a big file is read here too, not aside
    void timeline_take(CutsceneFile file);
    void timeline_create(const std::string& rel, double seconds);
    Entity timeline_root();  // the entity whose Timeline plays the open file ("" entities of its tracks are this one)
    bool timeline_loops();
    bool timeline_edit(const std::string& key, const std::vector<ModelCall>& calls, std::string* error = nullptr);
    void timeline_apply_undo(const Json& entry, bool forward);  // an undo / redo step of a timeline file
    void timeline_set_playhead(double t);
    void timeline_toggle_play();
    void timeline_stop();    // back to 0, the scene at rest, silence
    void timeline_pose();    // writes the sampled values into the world (edit mode, no dirty mark)
    void timeline_unpose();  // puts the rest values back
    void timeline_stop_audio(bool letSoundsFinish = false);  // silences the preview
    void timeline_close();                                   // the panel was closed: no preview, no pose, no sound
    void timeline_run_check();
    void timeline_select_issue(const CutsceneIssue& issue);
    void timeline_draw_overlay(SceneOverlay& dl, Vec2 imgMin,
                               Vec2 size);  // cards and fades of the preview over the viewport
    TimelineUi timeline_;

    // Inspector previews (fx_preview.cpp, fx_preview.h; docs/editor/EDITOR_ANIMATION.md, "Previews in the Inspector (UiMotion, Text reveal, SpriteFx)"): a UiMotion transition
    // or the reveal of a Text played in the edit view. One at a time. They write no command, no undo step and no dirty mark; the
    // Text reveal writes revealElapsed / revealSeen into the world, so fx_preview_stop() runs before anything reads the scene (a save,
    // a snapshot, Play, an undo step, a command that edits it) and when the selection changes.
    FxPreview fxPreview_;
    void fx_preview_start_motion(Entity e, int transition, bool all);
    void fx_preview_start_reveal(Entity e);
    void fx_preview_tick(double dt);  // once a frame, before the engine draws
    // Called before a command of the console, the MCP / AI dispatcher, an Inspector edit or a copy runs: stops the preview when the
    // command is not read-only or could serialize entities (scene.*, entity.*, prefab.*), so none of them reads a preview's value.
    void fx_preview_before_command(const std::string& name);
    void fx_preview_stop();  // puts the pose / the Text back (no-op when nothing plays)

    // Dialogue panel (dialogue_panel.cpp; Panels > Dialogue): the text and graph of one *.dialogue file, its problems and
    // its preview. dialogue_editor.cpp: Save, Fix ids and New are dialogue.* commands run by dialogue_edit(), whose
    // `undo` is a step of the editor's own stack ({"$dialogue": dialogue.restore arguments}). Not part of the scene.
    void declare_dialogue_panel();
    DialoguePanelHost dialogue_host();
    void track_dialogue();  // the autotest's names of the panel's controls
    bool open_dialogue_document(
        const std::string& rel);  // *.dialogue; shows the panel, asks first when the open file has edits
    void dialogue_request_open(const std::string& rel);
    bool dialogue_load(const std::string& rel);
    void dialogue_take_disk();
    void dialogue_poll();
    void dialogue_sync(const std::string& raw);
    void dialogue_answer(const std::string& answer);  // to the question about unsaved edits
    bool dialogue_edit(const std::string& key, const std::vector<ModelCall>& calls, std::string* error = nullptr,
                       int* done = nullptr);
    bool dialogue_save(bool writeIds);
    void dialogue_fix_ids();
    bool dialogue_new(const std::string& name, const std::string& speakers);
    void dialogue_apply_undo(const Json& entry, bool forward);  // an undo / redo step of a dialogue file
    void dialogue_jump(int line, int column);           // the cursor goes to a 1-based line and character column
    void dialogue_play_voice(const std::string& path);  // of the preview; "" stops it
    DialogueUi dialogue_;
    bool lastEditRecorded_ = false;  // the last edit_command wrote a clip key instead of a field
    // Table panel (table_editor.cpp; Panels > Table, a double click on a *.table.json in the Project panel): a data table
    // (docs/DATA_TABLES.md) as a grid (table_panel.cpp draws it). Every edit is a data.* command run by table_edit(), so
    // the Console and the AI see the same calls; a table file is not part of the scene, so its undo steps are entries of
    // the editor's own stack ({"$table": data.restore arguments}).
    void declare_table_panel();
    void update_table_panel();  // once a frame: the file, what was read and ordered aside, the Used by scan
    void track_table();         // the autotest's names of the panel's controls
    TableHost table_host();
    bool open_table_document(const std::string& rel);  // *.table.json; false and a toast on failure
    void table_switch(const std::string& rel);
    void table_reload(bool force = false);  // a big table is read aside
    void table_take(TableRead read);
    void table_order();  // the sort and filter of a big table, aside
    const std::vector<std::string>& table_row_ids(const std::string& table);
    void table_scan_used_by(bool again);
    TableEditResult table_edit(const std::string& key, const std::string& command, const Json& args);
    // data.set of a big table is written on a thread: the person's press never waits for it.
    bool table_write_aside(const std::string& command) const;
    TableEditResult table_write(const std::shared_ptr<TableWrite>& write, bool first);
    TableEditResult table_written(const std::shared_ptr<TableWrite>& write, const CommandResult& r);
    // A command that rewrites a big document (data.set, level.set_brush, voxel.set) runs on a thread with a registry of its
    // own (aside_writes.cpp), one at a time in the order pressed, and `done` takes its answer on the UI thread.
    struct AsideCommand {
        std::string command;
        Json args;
        std::function<TableEditResult(const CommandResult&)> done;
        FileCommandHooks hooks;
    };
    std::deque<AsideCommand> aside_;
    std::unique_ptr<FileCommandJob> asideJob_;
    bool asideWaits_ = false;       // tests: a command runs only when the next frame, or a waiter, asks for it
    std::uint64_t asideSteps_ = 0;  // numbers the pending steps of Undo
    TableEditResult run_aside(AsideCommand command);
    void start_aside();
    TableEditResult take_aside(FileCommandDone done);
    void poll_aside_writes();    // once a frame
    bool finish_aside_writes();  // waits for all of them; false when one was refused
    // A big level or voxel model is written aside too. The next press or key waits for it, so that nothing is made from
    // the document as it was before the write.
    bool document_write_aside(const std::string& path, bool big = false) const;
    void finish_document_writes();
    // The step of Undo of a command that still runs: it is settled with its payload, or goes when `payload` is null.
    std::uint64_t push_pending_step(const char* key);
    void settle_pending_step(const char* key, std::uint64_t step, const Json& payload);
    void table_apply_undo(const Json& entry, bool forward);  // an undo / redo step of a table file
    // ends the Used by scan before an edit writes a file (Windows cannot replace a file that is open); false: still reading
    bool stop_used_by_scan();
    TableUi table_;
    // Animation panel, 3D mode (anim3d_view.h, anim3d_editor.cpp; the "3D bone clips" button of the Animation panel, or a double click on a 3D *.anim.json in the Project
    // panel): a factoria.anim3d/1 clip of a rigged model as a dopesheet, a viewport that shows the skinned model posed by the playhead, a bone list, the
    // bone tools (a rotation gizmo, IK handles, mirror pose) and the generators. The rules are in anim3d_model.h: every edit is the anim3d.* / ik3d.key
    // call an AI would make, and its undo is an entry of the editor's stack (`{"$clip3d": {path, clip}}`: the arguments of anim3d.restore).
    // The two paths of the viewport (motion_debug.cpp) and what the "Motion matching" section of the Animation panel
    // lists (anim_forms.cpp): what anim3d.motion_debug says about the selected entity's MotionMatcher, once per frame.
    void draw_motion_debug_overlay(SceneOverlay& dl, Vec3 eye, Vec3 forward,
                                   const std::function<Vec2(Vec3)>& project_world);
    bool refresh_motion_debug(
        Entity sel);               // false when `sel` has no MotionMatcher; else motionDebug_ is this frame's answer
    bool showMotionDebug_ = true;  // the viewport paths (the checkbox of the section)
    Json motionDebug_;
    std::uint64_t motionDebugFrame_ = ~std::uint64_t{0};
    bool motionDebugWasPlaying_ =
        false;  // the game played when the section was last drawn (it opens on Play, closes on Stop)
    bool motionDebugOpen_ = false;  // the section was open the last time it was drawn (the autotest reads it)
    Entity motionDebugEntity_;
    void anim3d_prepare_window();  // the first time the 3D mode shows, the panel leaves its dock and grows
    Entity
    anim3d_spring_entity();  // the selected entity, or the nearest parent, that has a SpringBones (null when none)
    // The morph target names of the selected entity, or of the nearest parent, that has a MorphWeights (empty when none): the Shapes group lists them.
    std::vector<std::string> anim3d_morph_names();
    Entity anim3d_morph_entity();  // that entity (null when none)
    // The Shapes slider: sets the weight of `target` on the picked entity's MorphWeights, so the scene viewport shows it. An undoable
    // scene edit in Edit mode (the component is part of the scene); nothing in Play.
    void anim3d_preview_shape(const std::string& target, float value);
    Anim3DModel& anim3d_ensure_model();
    bool open_anim3d_clip(const std::string& rel,
                          const std::string& rig = {});  // false and a toast when it does not load
    void anim3d_commit(const Anim3DEdit& edit);          // the undo entry of an edit, a toast for an error
    void anim3d_apply_undo(const Json& entry, bool forward);
    void anim3d_release_textures();
    void anim3d_load_sheet(Anim3DUi::Sheet& sheet, const std::string& what, const Json& result);
    void anim3d_show_filmstrip();
    void anim3d_show_weights();
    double anim3d_snap(double t) const;
    Anim3DUi anim3d_;
    // The "Graph" tab of the Animation panel (anim_graph_panel.cpp).
    friend class AnimClipsPanel;
    friend class Anim3DView;
    friend class AnimGraphPanel;
    AnimGraphPanel& anim_graph_panel();
    bool open_anim_graph(const std::string& graph, const std::string& entity, const std::string& live = "");
    void anim_graph_apply_undo(const Json& entry, bool forward);
    std::shared_ptr<AnimGraphPanel> animGraph_;
    // Image panel (Panels > Image, or a double click on a *.image.json in the Project panel): an ImagePanel
    // (image_panel*.cpp) over the document of image_model.h. Every edit is an image.* command, and its undo steps are
    // entries of the same stack as the scene's (`{"$image": {"step": id}}`). The art check is a part of the panel.
    // image_editor.cpp.
    ImageModel& image_ensure_model();  // makes the panel's model on first use
    ImageDock& image_dock();           // the panel, its textures and the image provider's requests
    ImageHost image_host();
    ImagePanel* image_panel();  // null before it was first shown
    // What the autotest reads and sets of the panel.
    ImageViewState& image_view();
    ArtCheckUi& image_art();
    ImageProvider& image_provider();
    void image_provider_recheck();  // the providers configured are looked up again
    void declare_image_panel();
    void update_image_panel();
    void track_image();
    bool image_focused() const;                        // the keyboard is in the panel: Ctrl+S saves the image
    bool open_image_document(const std::string& rel);  // opens (or switches to) it; false and a toast on failure
    void image_edited(const ImageEditOutcome& out);    // the undo entry, the Project panel, a toast for an error
    void image_apply_undo(const Json& entry, bool forward);
    void window_files_apply_undo(const Json& entry, bool forward);  // project_windows.cpp
    // What the project's windows and its tools' forms share (project_windows.cpp).
    // A command of the project's code as one step of Undo: `key` joins what one event of a window changes, `step` is its
    // group; what it wrote in the project's files is undone with it (`wroteFiles` is then set).
    CommandResult run_as_one_step(const std::string& key, std::uint64_t step, const std::string& name, const Json& args,
                                  bool* wroteFiles = nullptr);
    // Its file asks for more than an agent gets and is not the one the person let run.
    bool file_needs_allow(const std::string& id, const CapabilitySet& asks, const std::string& key) const;
    // The bar that says so, with the person's Allow; true when they pressed it.
    bool declare_file_allow_bar(toolui::Ui& ui, const std::string& path, const CapabilitySet& asks);
    void image_collect_steps();  // drops the undo steps no stack entry points to
    void image_release_textures();
    // The eyedropper of every colour picker (eyedropper.cpp): the image canvas, else the scene's picture.
    toolui::ColorAt color_dropper();
    void answer_eyedropper();  // between two frames
    Eyedropper eyedropper_;
    std::uint64_t vpImageFrame_ = 0;  // the uiFrame_ that last drew the viewport's picture
    void image_save();
    Vec2 image_screen_pos(float x, float y) const;    // of a pixel of the picture; the autotest drives the canvas
    void open_art_check(const std::string& picture);  // shows the panel and checks `picture` (project-relative)
    std::unique_ptr<ImageModel> image_;
    std::shared_ptr<ImageDock> imageDock_;
    bool showImage_ = false;
    // Vector panel (vector_panel*.cpp, vector_editor.cpp; Panels > Vector, or a double click on a *.svg in the Project
    // panel): an SVG as a canvas with a pen, node editing, shape tools and boolean buttons, a layer list (the groups and
    // elements of the SVG) and an inspector, on the editor's own toolkit. The rules are in vector_model.h: every edit it
    // keeps is a vector.* command, so the Console and an AI make the same edit, and each edit is ONE entry of the editor's
    // undo stack. The svg layers of an image document open here too.
    VectorModel& vector_ensure_model();  // makes the panel's model on first use
    VectorDock& vector_dock();           // the panel and its textures
    VectorHost vector_host();
    VectorPanel* vector_panel();  // null until the panel was first shown
    void declare_vector_panel();
    void update_vector_panel();
    void track_vector();
    bool vector_focused();
    bool open_vector_document(const std::string& rel);  // a *.svg file; false and a toast on failure
    bool open_vector_layer(const std::string& documentRel,
                           const std::string& layer);  // an svg layer of an image document
    bool show_vector_document(bool ok, const std::string& what);
    bool create_vector_document(const std::string& name, int size);
    void vector_edited(const VectorEditOutcome& out);  // after an edit: the undo entry, a toast for an error
    void vector_apply_undo(const Json& entry, bool forward);
    void vector_collect_steps();  // drops the undo steps no stack entry points to
    void vector_close_document();
    void vector_release_textures();
    void vector_save();
    Vec2 vector_screen_pos(double x, double y) const;  // of a point of the drawing; the autotest drives the canvas
    std::unique_ptr<VectorModel> vector_;
    std::shared_ptr<VectorDock> vectorDock_;
    bool showVector_ = false;
    // Sound panel (Panels > Sound, or a double click on a *.sfx.json, *.audio.json, .wav or .ogg in the Project panel): a sound
    // patch, an audio document or a plain sound file as a waveform and spectrogram with measurements, macro knobs, an inspector, the step chain
    // of a document with draggable loop points, variants and an A/B at the same loudness. The rules are in sound_model.h: every edit it keeps
    // is a command call (sfx.tweak, sfx.edit, audio.edit, ...), so the Console and an AI make the same edit. SoundPanel (sound_panel.cpp)
    // draws it with the toolkit; sound_editor.cpp ties it to the editor.
    SoundModel& sound_ensure_model();  // makes the panel's model and player on first use
    SoundHost sound_host();
    void declare_sound_panel();
    void update_sound_panel();
    void track_sound();  // the autotest's names of the panel's controls
    bool
    open_sound_document(const std::string& rel);  // *.sfx.json, *.audio.json, .wav, .ogg; false and a toast on failure
    void sound_edited(const SoundEditOutcome& out);  // after an edit: the undo entry, a toast for an error
    void sound_apply_undo(const Json& entry, bool forward);
    void sound_collect_steps();  // drops the undo steps no stack entry points to
    void sound_close_document();
    void sound_release();
    void sound_save();
    Vec2 sound_screen_pos(double seconds, double yFraction) const;  // the autotest drives the waveform
    SoundUi sound_;
    bool showSound_ = false;
    // Particles panel (particle_editor.cpp; the widgets are particle_panel.h): an effect document played by the engine's
    // own timeline (update_vfx and one ParticleSim per emitter, ParticlePreview). The rules are in particle_model.h:
    // every edit it keeps is a vfx.edit call, so the Console and an AI make the same edit.
    ParticleModel& particle_ensure_model();  // makes the panel's model and preview on first use
    ParticleHost particle_host();
    void declare_particle_panel();
    void update_particle_panel();  // once a frame: the preview's clock and the look at the file
    void track_particle();
    bool open_particle_document(const std::string& rel);   // *.vfx.json; false and a toast on failure
    void particle_edited(const ParticleEditOutcome& out);  // after an edit: the undo entry, a toast for an error
    void particle_apply_undo(const Json& entry, bool forward);
    void particle_reload();  // Reload: takes the file as it is and drops the undo/redo step it made stale
    void
    particle_drop_stale_step();     // removes the refused step from both stacks (the file is no longer what it expects)
    void particle_collect_steps();  // drops the undo steps no stack entry points to
    void particle_close_document();
    Vec2 particle_time_pos(double seconds, double yFraction = 0.5) const;  // the autotest drives the timeline
    Vec2 particle_canvas_pos(float worldX, float worldY) const;            // ...and the canvas
    ParticleUi particle_;
    bool showParticle_ = false;

    // Graph panel (material_graph_panel*.cpp, material_graph_canvas.cpp, material_graph_editor.cpp; Panels > Graph, or a
    // double click on a *.material.json with a graph in the Project panel): the node graph of a material on the editor's
    // own toolkit, with a preview and the material's properties. The rules are in graph_model.h: every edit is one undo
    // step ({"$graph": {"step": id}} entries), and Save is material.graph.generate.
    GraphModel& graph_ensure_model();  // makes the panel's model on first use (and again for another project)
    GraphDock& graph_dock();           // the panel, its preview and its textures
    MaterialGraphHost graph_host();
    MaterialGraphPanel* graph_panel();  // null until the panel was first shown
    GraphPreview* graph_preview();      // the same
    void declare_graph_panel();
    void update_graph_panel();
    void track_graph();
    bool graph_focused();
    bool graph_preview_busy() const;  // a compile the autotest waits for
    // *.material.json; false and a toast on failure (or when it asked about unsaved changes first). `discard`: do not
    // ask.
    bool open_graph_document(const std::string& rel, bool startGraph = false, bool discard = false);
    void graph_edited(const GraphEditOutcome& out);  // after an edit: the undo entry, a toast for an error
    // "Try on scene camera" of a post material: adds `material` (project-relative) to the PostProcess.customPasses of
    // the camera that draws the scene (the first of rendering_cameras) with postprocess.set, as one undo step; a toast
    // says what happened. True when it was added.
    bool graph_try_on_camera(const std::string& material);
    void graph_apply_undo(const Json& entry, bool forward);
    void graph_collect_steps();  // drops the undo steps no stack entry points to
    void graph_save();           // asks first about a file changed outside or a snippet edited by hand
    void graph_close_document();
    void graph_release_textures();
    Vec2 graph_node_screen(const std::string& id, const std::string& port = "", bool output = false) const;
    std::unique_ptr<GraphModel> graph_;
    std::shared_ptr<GraphDock> graphDock_;
    bool showGraph_ = false;

    // Scene settings (scene_settings_panel.cpp), a section of the Inspector while the level is selected: the
    // SceneSettings of the open scene (sky, fog, ambient light, gravity, music, colour space) drawn from the reflection
    // with the Inspector's field drawers. Every edit is scene.set_component {component: "SceneSettings"} with no id
    // through edit_command (one undo step); the rules are in scene_settings_model.h. The autotest drives
    // scene_settings_edit / scene_settings_reset, the section's own paths.
    void declare_scene_settings_section(toolui::Ui& ui, InspectorHost& host, const InspectorDrawers& drawers);
    bool scene_settings_edit(const std::string& field, const Json& value, bool merge = false,
                             std::string* error = nullptr);
    bool scene_settings_reset(const std::string& field, std::string* error = nullptr);
    // The level's own row of the Hierarchy (level_sections.cpp): the scene itself is selected, which is no entity. It
    // lasts until the selection changes by anything else.
    std::optional<std::uint64_t> levelAt_;  // selection_.revision() when the row was pressed
    bool level_selected() const { return levelAt_ && selection_.revision() == *levelAt_; }
    void select_level();
    std::string level_name() const;                // the scene's file name without ".scene.json"
    bool open_level_section(std::string_view id);  // "sceneSettings", "lightmap": false for another id
    void add_level_sections(InspectorDrawers& drawers);
    void update_level_sections();  // every frame
    void reveal_level_section(const std::string& bodyId);
    struct LevelSections& level_state();
    std::shared_ptr<struct LevelSections> levelSections_;
    // The "Time of day" fold of the Scene settings (time_of_day_preview.h, scene_settings_panel.cpp): an hour slider, a "play the day"
    // toggle and "Set as start time", for a scene with a TimeOfDay. Previewing poses the sun, moon, sky, ambient light, fog and 2D tint
    // of the world WITHOUT marking the scene changed; tod_unpose() puts the authored values back (before a save, a scene edit, an
    // undo, the snapshot of a step, cells being saved) and the section poses again, tod_close() ends the preview (Play, leaving the
    // section, another scene or project). The commands editor.timeofday.preview {time} and editor.timeofday.stop do the same.
    struct TimeOfDayUi {
        bool active = false;  // a preview is on (the world holds the pose, or tod_unpose() took it away for a moment)
        bool play = false;    // "play the day": the hour advances every frame
        bool dirtyPose = false;        // the pose must be written again
        double hour = 12.0;            // the previewed hour
        float speed = 1.0f;            // game hours per real second while playing
        std::uint64_t generation = 0;  // World::scene_generation() the preview started in: another scene ends it
    };
    void declare_time_of_day(toolui::Ui& ui, InspectorHost& host);
    bool
    tod_preview(double hour,
                std::string* error = nullptr);  // starts or moves the preview (Edit mode, a TimeOfDay in the scene)
    void tod_unpose();                          // puts the authored values back for a moment (the preview goes on)
    void tod_close();                           // ends the preview: authored values back, no playing
    bool tod_set_start_time(std::string* error = nullptr);  // TimeOfDay.time = the previewed hour, one undo step
    TimeOfDayUi todUi_;
    TimeOfDayPreview todPreview_;

    // Graphics page of the Settings window (settings_graphics_page.cpp): the project's render.graphicsPreset,
    // render.upscaler {mode, quality, sharpness}, render.dynamicResolution, render.latency {mode, boost} and render.frameGeneration {mode, minBaseFps} in factoria.json, a working copy with Save and Revert, checked by the
    // engine's own parsers (fa/tooling/graphics_settings.h). The autotest drives the same functions and widgets.
    void graphics_settings_reload();                            // reads factoria.json again (opening, Revert)
    bool graphics_settings_save(std::string* error = nullptr);  // Save: false and a message when refused
    void graphics_settings_check_disk();  // factoria.json written by another: take it, or say so when there are edits
    double graphicsPolled_ = -10;
    std::uint64_t graphicsSeen_ = 0;
    double memoryPolled_ = -10;  // when the Memory page last looked at memory.json
    GraphicsSettings graphicsWork_, graphicsSaved_;
    std::string graphicsDir_;  // the project the working copy was read for
    std::string graphicsLoadError_, graphicsMessage_;
    // The low-latency and frame-generation groups: the renderer's render.supports table (asked when the window opens, on Revert and at most every 10 s,
    // because a vendor probe behind it may touch the disk; the autotest pins a fixed table with graphicsSupportPinned_ so what is usable does not depend
    // on this machine's GPU) and the lines the groups last showed (the sentence of the chosen mode, the latency advice of the frame generation and the
    // engine's readout).
    Json graphicsSupport_;
    double graphicsSupportAt_ = 0.0;
    bool graphicsSupportStale_ = true;
    bool graphicsSupportPinned_ = false;
    bool graphicsAhead_ = false;  // graphics_page_ahead: due at the next frame
    bool graphics_support_unread() const;
    void graphics_support_read();
    void graphics_page_ahead();
    GraphicsPageLines graphicsLines_;  // what the Graphics page says of each choice (the autotest reads it)

    // Lightmap (lightmap_panel.cpp), a section of the Inspector while the level is selected: the options of
    // lightmap.bake_start, a progress bar with the phase of the job, Cancel (lightmap.bake_cancel), the result of the
    // last bake (pages, texels, time) and its errors with the hint. The bake runs on a job thread; the editor polls
    // lightmap.bake_status a few times a second (a cheap call, never a wait). The bake is started with apply false and
    // the editor sets SceneSettings.lightmaps itself through edit_command (one undo step, a dirty scene), only when the
    // scene it was started on is still the open one and the game is not running. The Device choice (CPU, GPU, Auto) is
    // the command's `device` (its tooltip is the command's own doc string); the editor has a graphics context, so on a
    // Mac a GPU bake runs in a helper process of the engine and the result says which device baked, where and why
    // (result.device). The autotest drives lightmap_start / lightmap_cancel.
    struct LightmapUi {
        float texelsPerMeter = 16;
        int samples = 64;
        int shadowSamples = 16;
        int pageSizeIndex = 2;         // kLightmapPageSizes
        int skyIndex = 0;              // kLightmapSkies
        int deviceIndex = 0;           // kLightmapDevices: cpu | gpu | auto (lightmap.bake_start `device`)
        std::string path;              // "" = next to the open scene
        std::string job;               // the running or last job's id ("" = none)
        std::string scene;             // the scene (scenePath_) the job was started on
        const void* engine = nullptr;  // the engine whose registry holds the job (another project: the job is gone)
        std::string state;             // running | done | failed | cancelled | "" (nothing started)
        std::string phase;
        double progress = 0, elapsed = 0, eta = -1;
        std::uint64_t rays = 0;
        toolui::Text error, hint, note;  // a refused start, a failed or cancelled job, what the hand-over did
        Json result;                     // the finished job's result (lightmap.bake)
        double lastPoll = -1;            // time_ of the last lightmap.bake_status
    };
    void declare_lightmap_section(toolui::Ui& ui, InspectorHost& host, const InspectorDrawers& drawers);
    bool lightmap_start(std::string* error = nullptr);
    void lightmap_cancel();
    void lightmap_poll();
    LightmapUi lightmap_;

    // The "Cells" section of the Inspector (cells_panel.cpp; the level row, a StreamedWorld or anything in a loaded
    // cell): editing a streamed world (docs/BIG_WORLDS_STREAMING.md, "Editing a streamed world"). `cells_` is the model
    // (cell_edit.h): which cells are loaded as editable entities, which are dirty, Save. The viewport draws their grid
    // while the section is in sight. Edit mode only: Play streams by distance and the editor's cells are put back at Stop.
    void declare_cells_section(toolui::Ui& ui, InspectorHost& host, const std::string& entity);
    void update_cells_section();  // every frame: whether it is in sight; built again on changes
    bool cells_fits(Entity e);    // a StreamedWorld, a cell's root or anything in a loaded cell: the section is shown
    void draw_cells_overlay(SceneOverlay& dl, Renderer& r, const std::function<Vec2(Vec3)>& project);
    void
    cells_refresh_rows();  // cellsUi_.rows: the loaded cells and the nearest ones of the index, when the view or the state changed
    bool cells_view_point(double& a, double& b);  // the camera's position on the world's plane (absolute metres)
    bool cells_load_around_view(toolui::Text* message);
    bool cells_save(bool only, std::int32_t i, std::int32_t j);
    // "Cell 1,0" under the entity's name in the Inspector, and the warning that Save moves it ("": none).
    void cells_inspector_lines(Entity e, std::string& line, std::string& warning);
    CellEdit cells_;
    CellsUi cellsUi_;
    // Music panel (Panels > Music, or a double click on a *.song.json in the Project panel): a song as a piano roll, a
    // drum grid, an arrangement and a mixer, played by the same transport a game's entity.music uses (an intensity
    // slider fades the layers, a section can be looped). The rules are in music_model.h: every edit it keeps is a command
    // call (music.edit, music.arpeggio, music.bassline, music.drums), so the Console and an AI make the same edit; Save
    // bakes (music.render). MusicPanel (music_panel.cpp, music_roll_panel.cpp, music_mixer_panel.cpp) draws it with the
    // toolkit; music_editor.cpp ties it to the editor.
    MusicModel& music_ensure_model();  // makes the panel's model and preview on first use
    MusicHost music_host();
    void declare_music_panel();
    void update_music_panel();
    void track_music();                                // the autotest's names of the panel's controls
    bool open_music_document(const std::string& rel);  // *.song.json; false and a toast on failure
    void music_edited(const MusicEditOutcome& out);    // after an edit: the undo entry, a toast for an error
    void music_apply_undo(const Json& entry, bool forward);
    void music_collect_steps();  // drops the undo steps no stack entry points to
    void music_close_document();
    void music_release();
    void music_save();
    Vec2 music_screen_pos(std::int64_t tick, int pitch) const;          // the autotest drives the piano roll
    Vec2 music_drum_cell_pos(const std::string& lane, int step) const;  // ...and the drum grid
    MusicUi music_;
    bool showMusic_ = false;
    // Model panel (modeler_panel.h, on the editor's own toolkit; Panels > Model, or a double click on a *.model.json in the
    // Project panel): a model document as its operation tree, the picked node's parameters, knobs, paint, outlines, the
    // comparison with a reference and a view of the mesh. The rules are in modeler_model.h: every edit it keeps is a
    // model.edit call, so the Console and an AI make the same edit; Save bakes (model.bake). The glue is modeler_editor.cpp.
    ModelerModel& modeler_ensure_model();   // makes the panel's model on first use
    ModelerCompare& modeler_ensure_pair();  // ...and the two models of its "Before and after" view
    ModelerDock& modeler_dock();            // ...and the panel itself
    ModelPanelHost modeler_host();          // what the panel asks of the editor
    void modeler_tick();                    // once a frame while the panel is shown
    void declare_modeler_panel();
    void update_modeler_panel();
    void track_modeler();  // the autotest's controls
    bool modeler_drawing() const;
    Vec2 modeler_screen_pos(float fx,
                            float fy) const;  // the autotest drives the viewport: a point as fractions of the picture
    bool open_model_document(const std::string& rel);  // *.model.json; false and a toast on failure
    void modeler_close_document();
    void modeler_release();  // project switch: kills the children and forgets the document
    // model.check and model.bake, on a thread so that the window never waits
    bool modeler_command_busy() const;
    bool modeler_baking() const;  // ...and a stroke of paint waits for this
    void modeler_run_command(const std::string& name, const Json& args);
    void modeler_poll_command();  // every frame
    void modeler_check();
    void modeler_save();
    void modeler_edited(const ModelerEditOutcome& out);  // after an edit: the undo entry, a toast for an error
    void modeler_apply_undo(const Json& entry, bool forward);
    void modeler_collect_steps();  // drops the undo steps no stack entry points to
    // tree.create, model.variants (and review.sheet) and model.compare_reference, each in a child factoria
    void modeler_start_tree();
    void modeler_poll_tree();    // every frame: tree.create finished -> the new document opens in the panel
    void modeler_cancel_tree();  // project switch, autotest section: kills the child and forgets the run
    void modeler_start_variants(const std::vector<std::string>& vary);
    void modeler_poll_variants();    // every frame: model.variants finished -> review.sheet -> the review sheets view
    void modeler_cancel_variants();  // project switch, autotest section: kills the child and forgets the run
    void modeler_start_compare();
    void modeler_poll_compare();    // every frame: the child finished -> the numbers and the picture
    void modeler_cancel_compare();  // project switch, autotest section: kills the child and forgets the run
    // Paint mode (model_paint_panel.cpp; the rules are in model_paint_tool.h). A stroke is one model.paint.stroke and one
    // undo step.
    ModelPaintTool& model_paint_tool();      // makes it on first use
    void model_paint_tick(ModelerModel& m);  // every frame: the session's worker, and the stroke waiting to be written
    // The button, the drag and Esc over a picture of the model: `pressed` = the left button went down on it this frame,
    // `watching` = the cursor is over it (or a drag that began there goes on).
    void model_paint_stroke_input(const PaintHitAt& hitAt, bool pressed, bool watching);
    void model_paint_draw_brush(SceneOverlay& dl, const PaintToScreen& project,
                                Vec2 p0);                            // ring, stencil; the note at p0
    void model_paint_reload(const std::vector<std::string>& files);  // what the renderer reads again
    // Painting in the scene viewport (scene_paint_tool.cpp; Panels > Model paint): the same brush on the selected entity,
    // armed in its Model paint section.
    void scene_paint_tick();  // every frame: the target, the brush's owner, the tool
    void scene_paint_target();
    void set_scene_paint(bool armed);
    bool scene_paint_stroking() const;
    std::size_t scene_paint_shown();  // of what the section says
    void declare_scene_paint_section(toolui::Ui& ui, InspectorHost& host, const std::string& id, bool playing);
    void declare_scene_brush(toolui::Ui& ui, const std::string& document, InspectorHost& inspector);
    bool scene_paint_active();  // the brush is armed and the selected entity can be painted (edit mode)
    bool scene_paint_frame(Renderer& r, Vec2 imgMin, Vec2 size, bool hovered);  // true when the click was taken
    void scene_paint_draw(SceneOverlay& dl, Renderer& r, Vec2 imgMin, Vec2 size);
    void model_paint_outcome(const ModelPaintOutcome& out);  // the undo entry, the toasts
    void model_paint_apply_undo(const Json& entry, bool forward);
    void model_paint_collect_steps();
    ModelerUi modeler_;
    std::shared_ptr<ModelerDock> modelerDock_;
    ScenePaintUi scenePaint_;
    ChildCommandJob modelerVariantsJob_;  // model.variants, then review.sheet (ModelerUi::variantsStage says which)
    ChildCommandJob modelerTreeJob_;      // tree.create (ModelerUi::treeRunning)
    ChildCommandJob modelerCompareJob_;   // model.compare_reference (ModelerUi::compareRunning)
    bool showModeler_ = false;
    // Bone tools (bone_tools.cpp; a section of the Inspector, bone_section.cpp): draw a bone chain by clicking, bind a
    // sprite to bones, the weight colours of the selected bone and a brush to paint them, IK targets as handles. They call
    // bones.create, skin.bind, skin.auto_weights, skin.set_weights and scene.set_component through edit_command.
    void declare_bone_section(toolui::Ui& ui, InspectorHost& host, const std::string& id, bool playing);
    void set_bone_tool(BoneTool tool);
    bool bone_rig(Entity e);                 // the section is offered on it
    bool bone_same_rig(Entity a, Entity b);  // an armed tool follows the selection from one to the other
    void bone_end_gesture(bool cancel);      // a stroke or an IK drag; cancel takes it back
    // Ends a gesture; `cancel` takes back its undo step, if it made one and it is still the last.
    void end_edit_gesture(EditGesture& gesture, bool cancel);
    bool bone_tools_active() const { return showInspector_ && bone_.tool != BoneTool::Off; }
    bool bone_tools_frame(Renderer& r, Vec2 imgMin, Vec2 size, bool hovered);  // true when the click was taken
    void bone_tools_draw(SceneOverlay& dl, Renderer& r, Vec2 imgMin, Vec2 size);
    void bone_finish_chain();
    void bone_cancel_chain();
    bool bone_bind(std::string* error = nullptr);
    bool bone_autorig(std::string* error = nullptr);
    void rig2d_apply_undo(const Json& entry, bool forward);  // an undo / redo step of a rig prefab file (rig2d.restore)
    bool bone_paint_at(Vec2 localPoint, bool firstOfStroke);
    Entity bone_skin_entity();
    SkinBox sprite_local_box(Entity e);  // the rectangle a Sprite covers in its own space, as the renderer lays it out
    BoneUi bone_;
    // Terrain tool (terrain_tool.cpp; a section of the Inspector, terrain_section.cpp): sculpt, paint and cut holes in the selected Terrain with a brush in the
    // viewport. A stroke is applied live and is ONE undo step ([terrain.redo] / [terrain.undo] command entry) pushed at the release.
    bool terrain_tool_active();  // a mode is picked and the selected entity has a Terrain3D (edit mode)
    bool terrain_tool_frame(Renderer& r, Vec2 imgMin, Vec2 size, bool hovered);  // true when the click was taken
    void terrain_tool_draw(SceneOverlay& dl, Renderer& r, Vec2 imgMin, Vec2 size);
    bool terrain_stroke_active() const;
    void terrain_stroke_begin(Entity e, Vec2 at);
    bool terrain_stroke_flush();
    void terrain_stroke_end();
    void terrain_stroke_cancel();
    TerrainUi terrain_;
    // World Map section of the Inspector (world_map_section.cpp; the work is world_map_panel.cpp): paint the elevation, the
    // rainfall and a sculpt layer of a *.worldmap.json on a canvas or on the 3D terrain; the target Terrain3D follows tile
    // by tile (world_map_job.h). One stroke is ONE editor undo entry ({"$worldmap": ...}) that undoes the painting in the
    // model and rebuilds what it changed.
    void declare_world_map_section(toolui::Ui& ui, InspectorHost& host);
    void declare_world_map_file(toolui::Ui& ui, InspectorHost& host);
    void declare_world_map_target(toolui::Ui& ui, InspectorHost& host);
    void declare_world_map_brush(toolui::Ui& ui, InspectorHost& host);
    void declare_world_map_view(toolui::Ui& ui, InspectorHost& host);
    void worldmap_answer(WorldMapAsk ask);  // "Yes" to what the section asked
    void worldmap_create();                 // the New map form
    bool worldmap_canvas_press(Vec2 mapMetres);
    void worldmap_canvas_drag(Vec2 mapMetres, bool ended, bool cancelled);
    bool worldmap_canvas_key(const toolui::FieldInput& input);  // [ and ] (Shift: strength), Escape in a stroke
    void worldmap_send_whole();                                 // the painted map to the tiles worker
    void worldmap_load_paint();                                 // the worker's copy again, a slice of it
    void worldmap_copy_maps();  // a slice of what the terrain and overlay workers wait for
    void worldmap_send_paint(MapLayer layer, WorldRect rect);
    void worldmap_send_look();
    void worldmap_arm(bool on);  // "Paint in the viewport": the other viewport tools are given up
    bool worldmap_building() const;
    void worldmap_cancel_build();
    bool worldmap_in_sight();        // the section is open, on screen and fits what is selected
    std::size_t worldmap_shown();    // of what the section says: another value builds it again
    void worldmap_follow_terrain();  // the finished tiles of the terrain job go into the heights
    void worldmap_update();          // every frame: the overlays and the terrain tiles the workers finished
    bool worldmap_tool_active();     // "Paint in the viewport" is on, the Inspector is open, a map is open and built
    bool worldmap_tool_frame(Renderer& r, Vec2 imgMin, Vec2 size, bool hovered);  // true when the click was taken
    void worldmap_tool_draw(SceneOverlay& dl, Renderer& r, Vec2 imgMin, Vec2 size);
    void worldmap_apply_undo(const Json& entry, bool forward);  // an undo / redo step of a stroke
    bool has_unsaved_world_map();
    bool worldmap_open(std::string path);  // by value: a caller passes W.openPath, which closing the old map clears
    void worldmap_close_map();
    bool worldmap_build();
    bool worldmap_save();
    void worldmap_stroke_begin(Vec2 mapMetres, bool from3d);
    bool worldmap_stroke_flush();
    void worldmap_stroke_end();
    void worldmap_stroke_cancel();
    void worldmap_apply_change(const MapChange& c);
    void worldmap_request_overlays();
    Entity worldmap_target();
    WorldMapUi worldMap_;
    // Voxel panel (voxel_panel.cpp, voxel_editor.cpp; Panels > Voxel): a *.voxel.json as a palette, layers, frames and one Y slice to paint on. Every edit is a
    // voxel.* command run by voxel_run, which pushes ONE undo entry ({"$voxel": the command's `restore`}, run as its own command); the
    // commands write the file, so the panel has no unsaved state. The viewport tools (107.4b) edit through voxel_run too.
    VoxelDock& voxel_dock();
    VoxelPanel* voxel_panel();
    const VoxelHost& voxel_host();
    void declare_voxel_panel();
    void update_voxel_panel();
    void track_voxel();
    void voxel_idle();              // gives up the strokes in progress
    void voxel_forget_panel();      // another project: nothing of the panel is carried over
    void voxel_release_textures();  // the painter is closing: the panel's textures go with it
    void voxel_bake();
    bool open_voxel_document(const std::string& rel);  // *.voxel.json; false and a toast on failure
    bool voxel_ran(const std::string& command, const Json& args, const CommandResult& r, std::uint64_t step,
                   const std::shared_ptr<const VoxelDoc>& read);
    bool voxel_run(const char* command,
                   const Json& args);  // runs a voxel.* command; its result is in voxel_.lastResult
    void voxel_reload(bool force);
    void poll_voxel_bake();  // every frame: the child factoria's bake result
    void voxel_apply_undo(const Json& entry, bool forward);
    // The viewport tool (voxel_tool.cpp): add, remove, paint, box and extrude on the open document, one stroke = one voxel.* command = one
    // undo entry. The document sits at the world origin (voxel_model.h, "the viewport tool"). Edit mode only.
    bool voxel_tool_available(
        std::string* why = nullptr);  // the panel is visible with a document, the game is not running, no bake runs
    void
    voxel_tool_keys();  // 1 to 5 pick the mode and [ ] the palette entry, also while the mode is Off (viewport.cpp, every frame)
    bool voxel_tool_active();  // the Voxel panel is open with a document, a mode is picked and the game is not running
    bool voxel_tool_frame(Renderer& r, Vec2 imgMin, Vec2 size, bool hovered);  // true when the click was taken
    void voxel_tool_draw(SceneOverlay& dl, Renderer& r, Vec2 imgMin, Vec2 size);
    void voxel_tool_refresh();  // builds the preview mesh again when the document or the frame changed
    // The entry points the frame function calls with the mouse's world ray; the autotest calls them with rays of its own.
    VoxelPick voxel_tool_pick(Vec3 origin, Vec3 dir);
    bool voxel_tool_press(Vec3 origin, Vec3 dir, bool opposite);  // starts a stroke; false when the ray has no target
    void voxel_tool_drag(Vec3 origin, Vec3 dir);                  // adds what the ray points at to the stroke
    bool voxel_tool_release();  // sends the stroke as one command; false when nothing was sent
    void voxel_tool_cancel();   // drops the stroke, sends nothing
    bool voxel_tool_resolve(const VoxelPick& pick, VoxelToolMode mode, bool opposite, VoxelCoord& at,
                            toolui::Text* why);
    VoxelUi voxel_;
    std::shared_ptr<VoxelDock> voxelDock_;
    std::shared_ptr<LevelDock> levelDock_;
    std::uint64_t focusLosses_ = 0;  // times the window lost the keyboard: a brush stroke begun before is given up
    // Blockout panel (level_panel.cpp, level_editor.cpp; Panels > Blockout): a *.level.json as brushes, groups and material slots with the edits that act on the
    // selection. Every edit is a level.* command run by level_run, which pushes ONE undo entry ({"$level": the command's `restore`},
    // run as level.restore); the commands write the file, so the panel has no unsaved state. The viewport tool (113.2b) edits through
    // level_run too.
    LevelDock& level_dock();
    LevelPanel* level_panel();
    const LevelHost& level_host();
    void declare_level_panel();
    void update_level_panel();
    void track_level();
    void level_forget_panel();  // another project: nothing of the panel is carried over
    void level_add_to_scene();
    bool open_level_document(const std::string& rel);  // *.level.json; false and a toast on failure
    bool level_ran(const std::string& command, const Json& args, const CommandResult& r, std::uint64_t step,
                   const std::shared_ptr<const LevelDoc>& read);
    bool level_write_aside(const std::string& command, const Json& args, std::shared_ptr<const LevelDoc> basis,
                           std::function<void(const Json&)> done);
    void level_adopt(std::shared_ptr<const LevelDoc> doc);
    bool level_add_brush(const Json& args);  // level.add_brush, and the new brush selected
    void level_refused_stale();
    bool level_run(
        const char* command, const Json& args,
        std::function<void(const Json&)> done = {});  // runs a level.* command; its result is in level_.lastResult
    // level_run for an edit that writes numbers of `basis` (the document the edit started from): refused, with a toast and a reload,
    // when the file no longer holds `basis` (something else wrote it meanwhile). The tool's drags, the grid size and the guides use it.
    bool level_run_from(const char* command, const Json& args, const LevelDoc& basis);
    void level_reload(bool force);
    void level_apply_undo(const Json& entry, bool forward);
    // The Level tool (level_tool.cpp; Blockout panel > Viewport tool): draws, drags, clips and hollows brushes with the mouse. A gesture
    // is ONE level.* command run by level_run, so it is ONE undo step. The entry points take rays in LEVEL space (the frame turns the
    // mouse into one with the inverse of the LevelGeometry entity's transform); the autotest drives them with rays too.
    bool level_tool_available();
    bool
    level_tool_active();     // the Blockout panel is open with a document, a mode is picked and the game is not running
    void level_tool_keys();  // 1 to 9 and 0 pick the mode, W E R Q give the viewport back (viewport.cpp, every frame)
    bool level_tool_frame(Renderer& r, Vec2 imgMin, Vec2 size, bool hovered);  // true when the click was taken
    void level_tool_draw(SceneOverlay& dl, Renderer& r, Vec2 imgMin, Vec2 size);
    std::optional<LevelPick> level_tool_pick(Vec3 origin, Vec3 dir, LevelToolMode mode);
    bool level_tool_press(Vec3 origin,
                          Vec3 dir);  // a click: false when it did nothing (the reason is in level_.toolStatus)
    void level_tool_move(Vec3 origin,
                         Vec3 dir);  // the mouse moved (button down for a drag, up while a stage waits for a click)
    bool level_tool_release();       // ends a drag: writes the edit; false when nothing was written
    bool level_tool_confirm();       // Enter: closes a polygon, applies the clip or the hollow
    void level_tool_flip();          // Tab: the other side of the clip stays
    void level_tool_back();          // Backspace: takes the last polygon corner (or the height stage) back
    void level_tool_cancel();        // Esc: drops the gesture, writes nothing
    bool level_tool_commit(const LevelDoc& before, const LevelDoc& after, const std::string& path);
    Mat4
    level_space_matrix();  // the world matrix of the LevelGeometry entity that shows the open document (identity when none)
    // Character guides and the Check button (level_guides_tool.cpp; docs/editor/EDITOR_MODELING.md, "Character guides"). The guides
    // read the body from the document's `guides`, then the CharacterController3D of the guide entity, then the first one in the scene.
    // Check runs fa::level_check on a copy of the document on its own thread; its findings are drawn in the viewport while the list is
    // shown. Editing a number is one level.restore (one Undo step), like the grid size.
    Entity level_geometry_entity();  // the LevelGeometry entity that shows the open document (null when none)
    LevelBody level_body();          // the numbers the guides and Check use now, with where each came from
    void level_guides_draw(SceneOverlay& dl, Renderer& r, Vec2 imgMin, Vec2 size,
                           bool hovered);  // the viewport overlay
    void level_check_start();              // no-op while a check runs or no document is open
    bool level_check_running() const;
    bool level_check_stale() const;       // the document changed since the last check started
    void level_focus_finding(int index);  // selects the finding's brushes and marks its spot in the viewport
    // Play from here (play_from_here.cpp): Play with the player's character put where the mouse points (the viewport's right click
    // menu, Play > Play from here, Shift+F5 from the middle of the view). The scene runs as the normal Play does: only the player's
    // position and heading differ at its first frame. Stop gives the edit scene back, so nothing of it is saved.
    Entity play_character();  // the entity Play from here moves (null when there is none)
    bool play_from(Vec3 worldPoint,
                   float yawDegrees);  // false (and a toast) when there is no character or Play cannot start
    bool play_from_viewport_centre();  // the surface at the middle of the viewport
    // A right click (no drag), Shift+F10 or the menu key over the scene: opens the menu of the surface there.
    void viewport_context_menu(Renderer& r, Vec2 imgMin, Vec2 size, bool hovered);
    struct PlayHere {
        bool open = false;  // the menu is shown
        bool keyboard = false;
        bool hasSurface = false;
        Vec3 point{0, 0, 0};
        float yaw = 0.0f;
        std::uint64_t scene = 0;  // World::scene_generation the surface was found in
        Rect at{};                // where the menu opens, in pixels of the framebuffer
    } playHere_;
    LevelUi level_;
    // Foliage tool (foliage_tool.cpp; a section of the Inspector, foliage_section.cpp): add or erase the instances of the selected Foliage with the same brush. A
    // stroke is sent as a few foliage.paint pieces (rate-limited: each rewrites the whole instances file) and is ONE undo step
    // ([foliage.redo] / [foliage.undo]) pushed at the release.
    bool foliage_tool_active();  // a mode is picked and the selected Foliage has a terrain (edit mode)
    bool foliage_tool_frame(Renderer& r, Vec2 imgMin, Vec2 size, bool hovered);  // true when the click was taken
    void foliage_tool_draw(SceneOverlay& dl, Renderer& r, Vec2 imgMin, Vec2 size);
    bool foliage_stroke_active() const;
    void foliage_stroke_begin(Entity e, Vec2 at);
    bool foliage_stroke_flush(bool final);
    void foliage_stroke_end();
    void foliage_stroke_cancel();
    FoliageUi foliage_;
    // Tilemap tool (tilemap_tool.cpp; a section of the Inspector, tilemap_section.cpp): paint the tiles or the logic values of the selected Tilemap (one layer of
    // a map). A stroke is collected (and drawn as ghost tiles) and becomes ONE command on the release, so it is one undo step; after
    // every tilemap.* command in edit mode after_command runs the rule layers once (Engine::update_tile_rules).
    bool tilemap_tool_active();  // a mode is picked, the camera is 2D and the selected entity has a Tilemap
    bool tilemap_tool_frame(Renderer& r, Vec2 imgMin, Vec2 size, bool hovered);  // true when the click was taken
    void tilemap_tool_draw(SceneOverlay& dl, Renderer& r, Vec2 imgMin, Vec2 size);
    bool tilemap_stroke_active() const;
    void tilemap_palette_use_brush();
    void tilemap_stroke_begin(Entity e, CellPos at);
    void tilemap_stroke_end();
    void tilemap_stroke_cancel();
    TilemapUi tilemap_;
    // The three tools' sections of the Inspector (tool_sections.cpp): the entries that open one, and when an armed tool is
    // given up (another selection or tool, Escape, Play).
    void add_tool_sections(InspectorDrawers& drawers);
    void update_tool_sections();                  // every frame
    void cancel_strokes_on_focus_loss();          // every frame, before the viewport's tools
    bool open_tool_section(std::string_view id);  // "terrainTool", "foliageTool", "tilemapTool": false for another id
    void reveal_tool_section(const std::string& bodyId);
    void declare_terrain_section(toolui::Ui& ui, InspectorHost& host, const std::string& id, bool playing);
    void declare_foliage_section(toolui::Ui& ui, InspectorHost& host, const std::string& id, bool playing);
    void declare_tilemap_section(toolui::Ui& ui, InspectorHost& host, const std::string& id, bool playing);
    bool tool_section_has_keys(std::string_view section) const;  // the keyboard is on a control of it
    void foliage_whole(const std::string& command, const std::string& id);
    void note_foliage_instances();
    bool tool_applies(ToolKind kind, Entity e);
    bool tool_armed(ToolKind kind) const;
    void disarm_tool(ToolKind kind);
    void arm_tool(ToolKind kind);
    std::uint32_t other_viewport_tools();
    void disarm_scene_tools();      // every tool of the scene view is put down (a brush of the project takes the mouse)
    void release_scene_gestures();  // a held handle or stroke of a project's scene file ends as a release does
    void set_terrain_mode(TerrainMode mode);
    void set_foliage_mode(FoliageMode mode);
    void set_tilemap_mode(TilemapMode mode);
    std::shared_ptr<ToolSections> toolSections_;
    // Spline tool (spline_tool.cpp; Panels > Spline tool): draw and edit the points and handles of the selected Spline in the viewport,
    // 2D and 3D. Every change is a scene.set_components on Spline.points through edit_command (a drag is one undo step).
    void declare_spline_section(toolui::Ui& ui, InspectorHost& host, const std::string& id, bool playing);
    void set_spline_editing(bool on);  // arms the tool, or gives it up
    void spline_type_points(const std::string& id, const char* what, const Json& points);  // one gesture, one step
    void spline_type_end(bool cancel);
    void spline_end_gesture(SplineUi::Drag& drag, bool cancel);
    bool
    spline_tool_active();  // "Edit points" is on, the Inspector shown, play stopped and the selected entity has a Spline
    bool spline_tool_frame(Renderer& r, Vec2 imgMin, Vec2 size, bool hovered);  // true when the click was taken
    void spline_tool_draw(SceneOverlay& dl, Renderer& r, Vec2 imgMin,
                          Vec2 size);  // every spline's curve; the handles of the selected
    void spline_tool_keys();           // P toggles the tool, W / E / R / Q hand the viewport back to the gizmos
    void spline_end_drag(bool cancel);
    SplineUi::Cached* spline_cached(Entity e);  // the built curve of a Spline entity (rebuilt when its data changed)
    Entity spline_pick(Renderer& r, Vec2 design, bool threeD,
                       float* depth);  // the spline whose curve is under the cursor
    bool spline_write(const std::string& id, const std::string& key, const Json& points, std::string* err);
    std::string spline_edit_key(const std::string& id, const char* what);
    SplineUi spline_;
    // Soft body tool (soft_body_tool.cpp; a section of the Inspector): move, add and remove the points of the selected SoftBody2D's
    // outline in the viewport. Every change is a scene.set_component through edit_command (one gesture, one undo step).
    void declare_soft_body_section(toolui::Ui& ui, InspectorHost& host, const std::string& id, bool playing);
    void set_soft_editing(bool on);
    void soft_tool_from_sprite(const std::string& id);
    bool soft_tool_active();  // the tool is on, play is stopped and the selection has a SoftBody2D
    bool soft_tool_frame(Renderer& r, Vec2 imgMin, Vec2 size, bool hovered);  // true when the click was taken
    void soft_tool_draw(SceneOverlay& dl, Renderer& r, Vec2 imgMin, Vec2 size);
    void soft_tool_keys();  // P toggles the tool, W / E / R / Q hand the viewport back to the gizmos
    void soft_tool_end_drag(bool cancel);
    SoftToolStart soft_tool_state(Entity e);
    bool soft_tool_write(const SoftToolStart& start, const std::vector<Vec2>& points, const std::string& key);
    bool soft_tool_step(Entity e, const std::optional<std::vector<Vec2>>& points, const char* what);
    void soft_tool_delete_point(Entity e);
    SoftBodyUi softTool_;
    // Files panel (files_panel.cpp): the project's files; drag them onto Inspector asset fields and the Viewport.
    void poll_files();          // every frame: takes what the jobs read and starts what is due; reads no file
    bool poll_files_meaning();  // its "Meaning" search; true: what it shows changed
    bool files_busy() const;    // a read, a search or a thumbnail is on its way
    // An entity dragged from the Hierarchy onto a folder of the panel is saved there as a prefab: one undo step, which
    // deletes the file again.
    toolui::DropVerdict prefab_verdict(const toolui::DragData& data, const std::string& folder) const;
    void save_prefab_into(const toolui::DragData& data, const std::string& folder);
    void files_panel_follow(const AssetMove& move);  // the panel's selection and open folders after a move
    // The folders a lock check took for a command that answers in a later frame (sliced game.step, project.test, a move):
    // handed to the job when it is queued, given back when it fails.
    struct AiLockRecord {
        std::string chat;
        std::vector<std::string> folders;
    };
    // Renaming and moving files (files_move.cpp): assets.move with the editor's checks, what follows it and its undo
    // step. All but a script's call plan and write on a job.
    void check_asset_move(const AssetMove& move);  // throws CommandError: nothing may be written
    void follow_moved_documents(const AssetMove& move);
    void push_asset_move_undo(const Json& args, const Json& result);
    Json run_editor_asset_move(const Json& args);  // the whole command at once, for a script's fa.call
    void begin_files_move(Json args);              // the plan, on a job; throws CommandError
    void start_files_move(Json args);              // the Files panel's: asks first, and says how it went
    // The command for a caller that can wait: `answer` gets its result when it ends, or now when it is refused. `record`:
    // a new undo step.
    void defer_asset_move(const Json& args, std::function<void(const CommandResult&)> answer, AiLockRecord locks,
                          std::shared_ptr<std::atomic<bool>> abandoned, bool record);
    void step_asset_move(UndoEntry entry, bool forward);  // undo or redo of a move
    void write_files_move();
    void end_files_move(const CommandResult& r);
    void drop_files_move();           // the project is closing
    void poll_files_move();           // every frame
    bool files_move_running() const;  // a move is under way (and not waiting for an answer)
    bool files_move_writing()
        const;  // ... and nothing may edit or save: it writes, the scene follows it, or it is an undo or a redo
    std::size_t files_move_question() const;  // > 0: it waits for an answer; how many other files it rewrites
    void answer_files_move(bool move);
    std::shared_ptr<struct FilesMove> filesMove_;
    std::uint64_t waitingGroup_ = 0;  // the group of the move being undone or redone: the rest follows it
    bool deferMove_ = false;          // the assets.move being called only starts its job
    bool replayingHistory_ = false;   // undo or redo is running commands
    void declare_files_panel();       // the toolkit's panel, in its room in the dock
    void declare_files_dialogs();     // "Delete file?" and an art action: over the whole window, after the dock
    void track_files();               // the autotest's and the agents' handles on it, once the frame is built
    std::vector<toolui::menus::Item> file_menu_items(const std::string& path);  // the right-click menu of a file
    toolui::menus::Item rename_menu_item(const std::string& key, bool folder);
    std::vector<toolui::menus::Item> new_file_items(const std::string& folder);  // of the project's own editors
    toolui::DropVerdict move_verdict(const toolui::DragData& data, const std::string& folder) const;
    void
    regenerate_assets(const Json& args);  // assets.regenerate with a toast for the result; the panel rescans afterwards
    // The right-click menu's art actions on a file (files_actions.cpp): a dialog with the command's options, Preview
    // (dryRun) and Run, the command in a child process so the UI never waits for it.
    void open_browser_action(BrowserAction a, const std::string& path);
    void declare_browser_action_dialog(std::vector<std::pair<std::string, std::string>>& nodes);
    void track_browser_action(const std::string& name);  // what agents are told besides a widget's place
    void start_browser_action(bool dryRun);
    void poll_browser_action();    // every frame: the child's result
    void reset_browser_action();   // project switch: stops the child, drops the dialog and its result
    void declare_recipe_notice();  // "N assets out of date  [Regenerate] [Not now]"
    void declare_sheet_preview(const std::string& path, const assets::Sheet& sheet, float height);
    // Files panel sheet preview: the clip being played ("" = every frame), when it started, and the frame it shows now.
    std::string sheetPreviewPath_, sheetPreviewChoice_;
    double sheetPreviewStart_ = 0.0;
    int sheetPreviewFrame_ = -1;
    // A file dragged over the view (files_panel.cpp): a prefab or a geometry cache is spawned where it is dropped.
    void viewport_drop(toolui::Ui& ui, const toolui::DropHover& over);
    void project_files_changed();  // the editor wrote or deleted a file: the Files panel reads again
    // Hierarchy (hierarchy_panel.cpp) and Inspector (inspector_panel.cpp): hand editing. Every change is a command call
    // (scene.set_component, scene.set_parent, scene.spawn, scene.destroy...) through edit_command(), the Console's path.
    // A command with an inverse builder (undo_inverse.h) becomes one Command undo entry after it succeeded (one per `key`
    // within kEditCoalesceSeconds, and one per drag); every other command takes a whole-scene snapshot first. A refused call
    // leaves no undo step behind. `error` gets the command's message when it failed. `snapshot` forces the snapshot for a
    // caller whose edit changes more than its command says (the IK drag also turns the bones). `record` false never turns a
    // field edit into a key of the Animation panel's record mode: the Console and the AI edit the scene itself.
    CommandResult edit_command(const std::string& key, const std::string& name, const Json& args,
                               std::string* error = nullptr, bool snapshot = false, bool record = true);
    void declare_hierarchy_panel();   // the toolkit's Hierarchy, in its room in the dock
    void declare_hierarchy_level();   // its first row: the scene itself
    void declare_hierarchy_dialog();  // "Attach to bone...": declared over the whole window, after the dock
    void track_hierarchy();           // the autotest's and the agents' handles on it, once the frame is built
    bool hierarchy_shows(const std::string& id) const;  // it has a row for this entity, on screen or not
    std::string hierarchy_search_text() const;          // what is typed in its search
    // The toolkit's Inspector (inspector_panel.cpp): its body in the dock, what it asks over the whole window, and the
    // autotest's and the agents' handles on it once the frame is built.
    void sync_inspector();
    class ControlSurface* control_surface();  // the Inspector as the project's controls write in it; null: none yet
    void
    check_inspector_layout();  // asks for a build when the last layout brought rows into sight  // once a frame, before the panels declare
    void declare_inspector_panel();
    void declare_inspector_dialogs();
    void track_inspector();
    friend struct InspectorPanel;
    std::shared_ptr<struct InspectorPanel> inspector_;
    void hierarchy_spawn(const std::string& parentId, const std::string& name, const Json& components = Json::object());
    void create_world_panel(const std::string& parentId);  // "Create world panel" (docs/UI_WORLD.md)
    // The items of a Hierarchy context menu that make a ready thing under `parentId` ("": at the top level): "Create soft
    // body" (jelly, slime, balloon and tyre with no asset), "Create interaction" (the kit of XR_INTERACTION.md) and
    // "Create world panel".
    void hierarchy_create_items(const std::string& parentId, std::vector<toolui::menus::Item>& out);
    std::vector<toolui::menus::Item> entity_menu_items(const std::string& id);  // the menu of a row
    void hierarchy_duplicate_selection();  // one copy of every selected entity (and its children), one undo step
    // Copy, Cut and Paste of entities (entity_clipboard.cpp). Copy puts the selected entities and their children on the system
    // clipboard as scene.copy_entities text and returns whether it did; Cut is a Copy and a delete (one undo step); Paste
    // creates what the clipboard holds next to the primary (under its parent, or at the top level), one undo step, and selects it.
    bool entity_copy();
    void entity_cut();
    void entity_paste();
    // True when Ctrl+C, X and V (Cmd on macOS) are the entity clipboard's: in Edit mode, with the Hierarchy or the Viewport holding
    // the keyboard (the Animation, Image... panels use those keys for their own) and no text box.
    bool entity_clipboard_keys_active() const;
    // True while a text field has the keyboard: no shortcut of the editor or of a tool acts.
    bool typing() const;
    void hierarchy_destroy_selection();  // every selected entity, one undo step
    // Moves `dragged` under `parentId` ("" = the top level); when `dragged` is selected the whole selection moves, in tree order,
    // as one undo step.
    void hierarchy_reparent(const std::string& dragged, const std::string& parentId);
    void attach_to_bone(const std::string& id, const std::string& hostId, const std::string& bone);
    // The Inspector's Vehicle section and the vehicle overlay of the viewport (vehicle_tool.cpp, vehicle_section.cpp).
    void declare_vehicle_section(toolui::Ui& ui, InspectorHost& host, const std::string& id, bool playing);
    Entity vehicle_of(Entity e);  // the Vehicle of a vehicle or of a wheel of it; else null
    bool vehicle_section_in_sight();
    void update_vehicle_recording();
    void vehicle_tune(const std::vector<std::string>& ids, const std::string& component, const std::string& field,
                      float value);
    void vehicle_tune_end(bool cancel);
    bool apply_vehicle_edits();  // false: not all of them (a toast says why)
    void draw_vehicle_debug(SceneOverlay& dl, Renderer& renderer, Vec2 imgMin, Vec2 size);
    // The Level generator section of the Inspector (level_gen_panel.cpp; the model is level_gen_model.h).
    bool level_gen_fits(Entity e);  // it has a Tilemap
    void declare_level_gen_section(toolui::Ui& ui, InspectorHost& host);
    void declare_level_gen_plan(toolui::Ui& ui, InspectorHost& host);
    void update_level_gen_section();  // every frame: the generation moves on while in sight; built again on changes
    void level_gen_reset();           // another project: the sample, the job and the picture are forgotten
    void level_gen_drop_picture();
    LevelGenCaller level_gen_caller();
    // Dress-up (dressup_edit.cpp, docs/editor/EDITOR_DRESSUP.md): the Inspector's section of the selected entity's
    // CharacterAppearance. Every change is a scene.set_component (an undo step); Bake is kit.compose with a `$kit` step.
    DressupCaller dressup_caller();
    void declare_dressup_section(toolui::Ui& ui, InspectorHost& host, const std::string& id, bool playing);
    void dressup_refresh(const std::string& id, const CharacterAppearance& c);
    bool dressup_set_fields(const std::string& id, const std::string& what, const Json& fields, bool held);
    std::optional<toolui::Thumbnail> dressup_picture(const std::string& item);
    bool dressup_bake_start(const std::string& id, std::string* error = nullptr);
    void dressup_bake_done(const struct FileCommandDone& done);
    void dressup_bake_poll();
    void dressup_bake_settle();  // before a project is let go: the bake ends, or is taken back
    bool dressup_baking() const;
    void update_dressup();                                 // every frame
    void kit_apply_undo(const Json& entry, bool forward);  // an undo / redo step of a baked kit file (kit.restore)
    void level_gen_keep();
    void level_gen_save();
    void level_gen_write(bool overwrite);
    void level_gen_refresh_sample();  // the selection's Tilemap and the sample's solid tiles
    LevelGenUi levelGenUi_;
    // The editor's own dialogs and notices (dialogs.cpp): the project window first (what is asked stands over it), then at
    // most one question, the notice of an update on disk and the toasts. track_app_dialogs() after the build names them.
    void declare_project_dialog();
    void declare_projects_tab();
    void declare_delete_project_ask();
    void declare_app_dialogs();
    bool declare_scene_ask();   // unsaved.cpp
    bool declare_reload_ask();  // unsaved.cpp
    void track_app_dialogs();
    void name_node(std::string name, toolui::NodeIndex node);
    void name_buttons(const toolui::DialogResult& dialog,
                      std::initializer_list<std::pair<std::string_view, std::string_view>> names);
    std::vector<std::pair<std::string, std::string>>
        appNodes_;                        // (name, node id) of what this build's dialogs declared
    std::string dlgTab_ = "projects";     // of the project window: games, projects, examples
    toolui::VectorModel dlgRecentModel_;  // its recent projects
    toolui::Selection dlgRecentSel_;
    std::shared_ptr<const toolui::MarkdownDoc> updateDoc_;  // the release notes, parsed once
    std::string updateDocOf_;
    toolui::MarkdownPlace updatePlace_;
    // AI panel text: the right-click menu of the InputText just submitted on `text` (Cut/Copy/Paste/Select all), and a
    // transcript message as a selectable read-only box (ai_panel.cpp)
    void declare_toasts();
    bool declare_update_dialog();
    void start_update_check(
        bool manual);  // dialogs.cpp: asks GitHub on a thread; `manual` says the answer even when there is none

    // Project trust (trust_dialog.cpp, docs/editor/EDITOR_SETUP.md "Project trust"): the page "Project trust" of the Settings
    // window, and the question asked over the editor when a project is opened.
    // boot() reads the status once (trust_check_after_boot); a project that is not trusted and has plugins, or tools and tests that
    // ask for more than {read, state}, opens the question. Trust this version / this folder records it and reopens the
    // project so the engine loads what was held back; Not now leaves the project open as it is. File > Project Trust... opens
    // the page for any project.
    // The check hashes what the project would run, so it runs on a worker thread (trust_check_start): "Checking the project's
    // code..." shows meanwhile and the question opens when it is done. trust_check_join (boot, before the old project goes;
    // ~Editor) waits for it and drops its result. trust_check_pending(): a check runs or waits to run; what acts on trust_
    // (the autotest, a plugin's or a test's gate) waits until it is false.
    enum class TrustCheck { Menu, Boot, Quiet };  // the menu's / ask if it must / only refresh trust_
    void trust_check_after_boot();
    void trust_check_start(TrustCheck why);
    void trust_check_poll();  // every frame (build_ui): takes a finished check's status
    void trust_check_join();
    bool trust_check_pending() const { return trustChecking_; }
    void settings_trust_page(SettingsForm& form);
    void settings_editor_files_page(SettingsForm& form);  // settings_files_page.cpp
    Json editor_extensions();                             // what editor.extensions answers (project_list.cpp)
    void settings_agents_page(SettingsForm& form);        // settings_ai_editor.cpp
    // The "checking" note and the question of an opened project, over the editor; {name, node id} of their widgets.
    void declare_trust_question(std::vector<std::pair<std::string, std::string>>& nodes);
    void run_trust_act();  // after the build: what a button of either asked for
    void trust_grant(TrustMode mode);
    // "Not now" of the record question (trust_prompt_state.h): the editor's own folder for it ("" when it has none to
    // use), and the answer for the project of trust_.
    std::string trust_prompt_folder() const;
    bool trust_prompt_is_dismissed() const;  // "Not now" is on record for the project of trust_ (and its current id)
    void trust_prompt_remember(bool dismissed);
    // Ask about a project that is not in the trust record when it opens (the autotest turns it off outside section T4: its other
    // sections open projects of their own and a modal would stop them).
    bool trustRecordAsk_ = true;
    bool trustHasId_ = false;         // factoria.json has an `id` (read when a check ends): a folder trust is possible
    std::string trustId_;             // that id (the one the "Not now" answer is kept for), "" when there is none
    bool trustCheckFailed_ = false;   // the check of trust_ threw: its status is empty and `problems` says why
    bool trustResultFailed_ = false;  // under trustMu_: the same for trustResult_
    std::thread trustThread_;
    std::mutex trustMu_;
    std::optional<ProjectTrustStatus> trustResult_;  // under trustMu_: what the worker read
    std::atomic<bool> trustDone_{false};             // the worker is done (joining it does not wait)
    std::atomic<bool> trustCancel_{false};           // trust_check_join: the worker stops reading the project
    bool trustChecking_ = false;                     // UI thread: a check runs
    TrustCheck trustWhy_ = TrustCheck::Quiet;        // UI thread: why the running check was started
    std::optional<TrustCheck> trustNext_;            // UI thread: asked while one ran, started when it ends
    ProjectTrustStatus trust_;  // the status read when the project opened (or after a grant / forget)
    bool trustShown_ = false;   // the question is up (asked when the project opened)
    bool trustAsked_ =
        false;                // it was opened because the project is not trusted (the title says so; Not now closes it)
    std::string trustError_;  // a grant or forget that failed, shown in the window
    // Native plugins and the trust check (EngineConfig::projectTrusted, docs/editor/EDITOR_SETUP.md "Project trust"): the engine starts
    // inside boot(), before the check that hashes the project can answer (it runs on a worker thread, and a UI thread never
    // hashes a project), and project code must not run while that is pending. So boot() gives the engine a projectTrusted
    // that answers false (no plugin opens, no wide tool or test runs; trustToolsAskedEarly_), unless this editor already
    // knows the project is trusted: trustVerifiedDir_ is the project a finished check or a grant of this session found
    // trusted, and its engine asks fa::project_trusted itself (the hashes are cached by then). Whether a plugin was held back is asked of
    // the engine afterwards (trustPluginsHeldBack_), never noted by that answer, which scripts ask too. When a check finds
    // the project trusted and the engine held its plugins back, the project reopens once (trust_check_poll) so they load;
    // with unsaved work it says so instead. A project with tools only does not reopen: its script system is told. A reopen never repeats: the second engine starts verified.
    std::string trustVerifiedDir_;
    std::atomic<bool> trustPluginsHeldBack_{
        false};  // the engine left a plugin out for trust (Engine::plugins_held_back_for_trust)
    std::string
        trustReopenedDir_;  // the folder the last automatic reopen for plugins was of: not reopened again at once
    bool trustToolsAskedEarly_ =
        false;                     // the engine started before the project was known trusted: its tools may be stubs
    int trustAutoReopens_ = 0;     // how many times the check reopened a project by itself (the autotest counts them)
    bool trustAutoReopen_ = true;  // the autotest turns it off outside its trust section

    // The Export panel (export_editor.cpp, export_panel.h; File > Export Game..., Panels > Export): one button per
    // platform. export_model.h checks each row with fa::plan_export on a thread of its own and a button runs
    // fa::export_project on another (export_job.h); the panel shows the report it returns.
    void open_export_window();
    void declare_export_panel();  // the toolkit panel "export"
    void update_export_panel();   // after the frame: what it asked for, and its widgets by name
    void run_export_act();
    void poll_export();         // every frame, window open or not: takes a finished export's report
    void reset_export_state();  // project switch: waits for a running export, forgets settings and report

    // Devices panel (devices_editor.cpp, devices_panel.h; Panels > Devices): project.live, "Run on this device"
    // (devices_model.h) and "Play on phone", the web server of project.serve_web for the Wi-Fi (phone_model.h).
    void poll_devices();           // every frame, shown or not: takes a finished run's result and a device's picture
    void declare_devices_panel();  // the toolkit panel "devices"
    void update_devices_panel();   // after the frame: what it asked for, what changed, and its widgets by name
    void run_devices_act();
    void reset_devices_state();  // project switch: cancels what runs and stops project.live
    void open_phone_window();    // File > Play on Phone...: the Devices panel at its phone part
    void poll_phone();           // every frame: takes a finished start's error
    void
    reset_phone_state();  // project switch: asks for the server of the project that closes to stop (on the helper thread)
    // Play > Let the AI Play (reports_editor.cpp, auto_play_job.h): play.auto in a child process on a worker thread. Its
    // progress and Cancel are in the Reports panel; a run that finishes opens its report there.
    void start_auto_play();
    void poll_auto_play();         // every frame: takes a finished run's outcome
    void reset_auto_play_state();  // project switch: stops a running bot and forgets the list
    // Review sheets (review_panel.cpp, review_view.cpp; AI > Review..., docs/EDITOR.md "Review sheets"): the sheets review.sheet
    // made, shown in the assistant's panel with keyboard picking, Compare two and the History of past picks. The reader thread
    // (review_loader.h) lists, reads and decodes; the UI thread uploads one picture a frame. A pick is review.pick (assets.pick for
    // asset candidates) through the command registry.
    void open_review(const std::string& sheet = std::string(), bool focus = true);
    void close_review();                       // back to the conversation
    void declare_review_view(toolui::Ui& ui);  // inside the assistant's panel
    void declare_review_pick_dialog();         // "Pick this one?", over the whole window
    void answer_review();                      // after the shell's build: does the confirmed pick
    void poll_review();         // every frame: the reader's results, one upload, the seeds sheet job, a pick waiting
    void reset_review_state();  // project switch, autotest section: stops the reader and the job, frees the textures
    void review_release_textures();
    void review_request_pick(int n);  // opens the confirmation (or says why the number cannot be picked)
    void review_do_pick();     // the confirmed pick: keeps what was confirmed, then starts it (or waits for the reader)
    void review_start_pick();  // starts review_.pickPlan in a child factoria (reviewPickJob_)
    // A running pick gets kReviewPickShutdownSeconds to finish; one that hangs has its child killed, which is logged (FA_WARN, with the
    // command, sheet and arguments) and, when the editor stays alive (`editorStays`: a project switch), told in a toast.
    void review_end_pick_for_shutdown(bool editorStays);
    void review_finish_pick(const ChildCommandOutcome& done);  // its result in the window (poll_review)
    // review_pick_plan, plus what the window itself forbids: a pick still running, an older sheet of asset candidates (superseded).
    ReviewPickPlan review_plan_for(const ReviewSheetView& sheet, int n, bool drop, const std::string& note) const;
    // A toast with Open in Review; `slot`: a sheet of asset candidates for that slot (assets.generate_image with a count).
    void open_review_at(const std::string& sheet, int n);  // and asks to pick `n` once the sheet is read
    void review_ask_waiting();
    void review_announce_sheet(const std::string& sheet, const std::string& label, const std::string& slot,
                               const std::string& who, const std::string& chat = std::string());
    void start_level_seeds_sheet();  // the Level generator's "Sheet of N seeds"
    void review_show_sheet(
        const std::string& id);  // shows that sheet (its manifest and pictures are read on the reader thread)
    // The texture of a picture of the shown sheet, asked of the reader the first time (tex.view is 0 until it is uploaded, `error` when
    // it cannot be read). Marked as used this frame; one not drawn for a while is freed.
    const ReviewTextureSlot& review_texture(const std::string& key, const std::filesystem::path& file, int maxSide,
                                            bool projectFile);

    // The platform pages of the Settings window (settings_platform_editor.cpp; File > Platform Settings..., the Export
    // panel's Settings... buttons): the game icon and what each platform's export needs, as a working copy that Save
    // writes with fa::save_export_settings (platform_settings.h has the logic).
    void open_platform_settings(SettingsTab tab = SettingsTab::General);
    bool platform_settings_shown() const;
    void settings_platform_page(SettingsForm& form, std::string_view id, bool footer);
    void search_toolchain();  // aside: the JDK and SDK the machine settings find
    void settings_setup_buttons(SettingsForm& form, std::string_view platform);
    void settings_panel_closed();
    void declare_settings_dialogs();  // the keystore and the unsaved question, at the window's level
    void run_platform_acts();         // after the build: what they and the pages asked for
    void poll_platform_settings();    // every frame: factoria.json changed on disk, what was read aside, keytool
    void reread_platform_project();   // factoria.json changed on disk: read again, rows and icons with it
    void read_platform_settings();    // both files, on a thread: nothing on screen waits for the disk
    void take_platform_settings(PlatformSettings&& read);  // what that brought, unless it came late
    void reset_platform_settings_state();                  // project switch: forgets the working copy
    void request_close_platform_settings();                // closes now, or asks first when there are unsaved changes
    void set_windows_format(
        const std::string& format);  // the Export panel's Windows format menu: saves export.windows.format
    void set_android_format(const std::string& format);  // the Export panel's format menu: saves export.android.format

    // The page "Set up this computer" of the Settings window (setup_panel.cpp; File > Set Up This Computer..., the
    // "Set up" buttons of the Export panel and the platform pages): the components fa::setup_status looks at and
    // fa::setup_install on a worker thread (setup_job.h has the logic). Nothing is installed without a click; the
    // Android SDK license is shown first.
    void open_setup_window();
    void settings_setup_page(SettingsForm& form);
    // The dialog that shows a license before its install, over the editor; {name, node id} of its widgets.
    void declare_setup_license(std::vector<std::pair<std::string, std::string>>& nodes);
    void run_setup_act();  // after the build: the answer to it
    void poll_setup();     // every frame: takes a finished install, status and license text in; keeps the status fresh
    // Runs `action` (the Android SDK license dialog first when the license is not accepted yet) and shows the Set up this computer page.
    void request_setup(const SetupAction& action);
    SetupContext
    make_setup_context();  // the real downloader and process runner, the editor's shared Android listing cache
    void start_setup_install(const SetupAction& action, bool acceptLicenses);

    // AI
    void ai_refresh_providers();
    void ai_start(const std::string& task);  // sends `task` (+ the pending pictures) in the active chat
    void
    ai_stop(const char* cause);  // stops every run: joins the agent threads, applies their last events, saves the chats
    void ai_stop_run(const std::string& chatId);  // stops one chat's run the same way (the others go on)
    void ai_drain_events();                       // every run's pending events and result (one frame's worth)
    void ai_drain_run(AiRun& run);
    // Launches the agent thread of `run` for `prompt` (ai_start's second half; also the automatic continuation of an
    // orchestrator whose delegated worker finished after its turn ended).
    void ai_launch(AiRun& run, const std::string& prompt, const std::vector<std::string>& imageFiles);
    // Ends `run`: its checkpoint item, the saved chat, the endpoint stopped, the run forgotten. `c` is its chat or nullptr.
    void ai_end_run(AiRun& run, AiChat* c);
    // The run of `chat`, not yet in aiRuns_, its MCP endpoint up; nullptr (with a notice) when every slot is taken.
    std::unique_ptr<AiRun> ai_new_run(const AiChat& chat);
    // Reviews (ai_review.cpp): art critiques and game reviews, started ONLY by the user's buttons. A review is one more run
    // (it counts toward limits.maxConcurrentRuns) in the chat tab it was asked from.
    void ai_review_request(const std::string& kind, int count, const std::string& focus);
    void ai_review_next();  // starts the next reviewer of the job
    void ai_review_tick();  // every frame: takes a finished reviewer's report in, starts the next one
    void ai_review_abort(const std::string& why);
    void ai_review_send(const ai::Review& review);  // posts a review to an orchestrator chat as a user message
    // Everything about "is it still working": called every frame while a run is on (ai_panel.cpp).
    void ai_watchdog_tick(AiRun& run);
    void ai_check_activity(
        AiRun& run);  // the "Check activity" button: inspects the processes, writes the verdict in the chat
    // The tool calls and file changes of a run, for the same-file warning and the Revert scope (ai_revert.cpp).
    void ai_note_command(const std::string& chatId, const std::string& name, const Json& args,
                         const CommandResult& result);
    void ai_note_files(const std::string& chatId, const std::vector<std::string>& files);
    // The same for the files of the command `name`: a folder it changes counts as the folder itself (ai_lock_entries).
    void ai_note_files(const std::string& chatId, const std::string& name, const Json& args,
                       const std::vector<std::string>& files);
    std::vector<std::string> ai_lock_entries(const std::string& name, const Json& args,
                                             std::vector<std::string> files) const;
    // The project files a command writes (as ai_note_command sees them; `result` may be null before the call).
    std::vector<std::string> ai_command_files(const std::string& name, const Json& args, const Json& result);
    // limits.folderLocks (ai_runs.h, FolderLocks): before a command of an AI run (`chatId`) runs on the main thread, takes the lock of
    // the folder of each file it writes; the refusal (code folder_locked) when another live run holds one. nullopt = go ahead.
    std::optional<CommandResult> ai_folder_lock_check(const std::string& chatId, const std::string& name,
                                                      const Json& args);
    AiLockRecord ai_take_lock_record();
    void ai_give_back_locks(const AiLockRecord& record, const CommandResult& result);
    void
    ai_warn_conflicts(const std::vector<FileConflict>& conflicts);  // queues them; ai_flush_conflicts tells the chats
    void ai_flush_conflicts();
    // Revert an AI run (ai_revert.cpp): a checkpoint of the project before each run, the Revert button after it.
    void ai_run_checkpoint_begin(AiRun& run, const std::string& task);  // in ai_start, before the agent thread exists
    void ai_run_checkpoint_finish(AiRun& run,
                                  AiChat& chat);  // when the run's result is drained: the "changed N files" item
    // Runs (one per chat, at most ai_max_runs() at a time). A run exists from ai_start until its result is drained.
    AiRun* ai_run_of(const std::string& chatId) const;
    bool ai_busy() const { return !aiRuns_.empty(); }  // any chat has a run
    bool ai_chat_busy(const std::string& chatId) const { return ai_run_of(chatId) != nullptr; }
    bool ai_chat_running(const std::string& chatId) const;  // that chat's run is going (or waits for its worker)
    int ai_run_count() const { return static_cast<int>(aiRuns_.size()); }
    int ai_max_runs();  // limits.maxConcurrentRuns of ai.json (and the project's)
    // The config a run of the open project uses: the editor's own (ai.json as loaded, or what a test put there) with the project's
    // AI settings (<project>/.factoria/ai/settings.json) applied when it has them and the user accepted them. Any thread. A project
    // with a settings file is re-read at most once a second unless `fresh` (a run starting): the panels ask every frame.
    Result<ai::AiConfig> ai_project_config(bool fresh = false);
    // The same without a copy: calls `use` with the config (valid during the call; `use` must not lock aiMu_). False, and the
    // project file's problem in `error`, when the project's file was accepted and is invalid now (ai.json changed): `use` is not called.
    bool ai_with_project_config(const std::function<void(const ai::AiConfig&)>& use, Error* error = nullptr,
                                bool fresh = false);
    // What the Play button says while the assistant works: which chats.
    toolui::Text ai_editing_note();
    std::size_t ai_note_signature();     // changes when ai_editing_note() would say something else
    int ai_last_revertable_run() const;  // index of the active chat's newest Run item not reverted, or -1
    void ai_revert_request(const std::string& chatId,
                           int item);  // opens the confirm dialog for a Run (Revert) or Revert (Undo revert) item
    void declare_ai_revert_dialog();
    void answer_ai_revert();
    void ai_revert_apply(bool includeShared);
    void ai_remember_scene(const std::string& checkpointId, bool dirty);  // the world as it is now, for ai_revert_apply
    // What other chats' runs that overlapped or followed one (started at `startedAt`) changed, for plan_revert.
    std::vector<RunRecord> ai_other_runs(const std::string& chatId, i64 startedAt);
    // What a run changed, by entry, and the person's Keep and Undo (ai_changes_editor.cpp).
    struct AiChangesState& ai_changes_state();  // the open project's (<project>/.factoria/ai/changes)
    void ai_build_changes(const std::string& checkpoint, std::shared_ptr<const Json> before,
                          std::shared_ptr<const Json> after, const CheckpointDiff& diff);
    void ai_changes_host(struct AiPanelHost& host);
    std::size_t ai_changes_signature();  // changes when the panel's change blocks must be built again
    bool ai_changes_busy() const;        // a model is being made or read
    // "keep", "undo", "redo", "open", "overwrite", "skip" or "cancel" on `count` entries from `first` of a run's item.
    void ai_change_act(std::size_t item, std::size_t first, std::size_t count, const std::string& act);
    enum class AiChangeAnswer { Ask, Overwrite, Skip };  // what to do with what changed since the run
    // `asked`: the entries the person was already asked about; anything else that differs is asked about.
    void ai_change_apply(const std::string& chatId, std::size_t item, std::vector<std::size_t> entries, bool redo,
                         AiChangeAnswer answer, const std::set<std::size_t>& asked = {});
    void ai_changes_poll();          // once a frame: the files of an Undo that were read are put in place
    bool ai_change_pending() const;  // an Undo of files is being prepared
    void ai_change_finish(const std::string& chatId, std::size_t item, std::vector<std::size_t> scene,
                          std::map<std::size_t, std::string> files, bool redo, AiChangeAnswer answer,
                          const std::set<std::size_t>& asked, const struct AiUndoRead& read);
    std::string ai_change_held(const std::string& rel);
    std::string ai_change_question(const struct ChangeModel& model, const std::set<std::size_t>& changed,
                                   const std::map<std::size_t, std::string>& who);
    std::map<std::size_t, std::string> ai_change_shared(const std::string& chatId, i64 startedAt,
                                                        const std::map<std::size_t, std::string>& files);
    std::string ai_change_scene_sharers(const std::string& chatId, const ChatItem& run);
    void ai_change_refused(const std::vector<std::string>& refused);
    // "Compare" (ai_compare.cpp): the viewport as it was when a run started, beside it as it is now.
    void ai_compare_take(const std::string& checkpoint);
    AiCompareButton ai_compare_button(const ChatItem& run);
    void ai_compare_toggle(std::size_t item);
    void ai_compare_close();
    void ai_compare_poll();
    void draw_ai_compare(Vec2 min, Vec2 size, bool hovered, bool focused);
    AiComparison aiCompare_;
    struct {
        EditorCamera camera;
        bool free = false, placed = false, hud = true;
    } aiCompareWas_;                                        // the person's view while a comparison is open
    std::uint32_t aiCompareImage_ = 0, aiCompareView_ = 0;  // the texture of the picture of before
    std::string aiCompareProject_;
    std::uint64_t vpDrawnFrame_ = 0;  // the uiFrame_ the viewport last showed the scene
    // What the scene's node shows (the shell holds it too), and what writes it each frame.
    std::shared_ptr<toolui::Canvas> sceneCanvas_ = std::make_shared<toolui::Canvas>();
    SceneOverlay overlay_;
    SceneWorldLayer worldLayer_;       // the outlines of the whole world's colliders, kept between frames
    std::vector<Entity> dragScratch_;  // what the gizmo drag moves, of this frame
    SceneInput sceneInput_;            // what the tools of the scene read of the pointer and the keyboard
    void give_up_scene_drags();        // Play: the drags of objects over the scene are undone before its snapshot
    // The hint of what is under the pointer on the scene (scene_hints.cpp): a tool says its own in `sceneTipSays_`.
    struct SceneTip {
        std::string text;
        Vec2 at{};
        double since = 0.0;
        bool shown = false;
    } sceneTip_;
    std::string sceneTipSays_;
    std::vector<toolui::menus::Item> sceneMenuItems_;  // of the scene's menu as last declared
    void update_scene_tooltip();
    void declare_scene_popups();  // the hint and the scene's menu, declared with the toolbar over the scene
    bool sceneDialog_ = false, scenePlaying_ = false;  // as of the last frame: opening either gives a drag up
    void ai_change_marks_follow(const struct ChangeMarkStep& step, bool forward);
    bool ai_has_unsaved_file(const std::string& rel);  // the editor holds unsaved changes of that project file
    void ai_sync_chats();        // the chat tabs belong to the open project: switch when it changed
    void ai_on_files_dropped();  // sokol file drop: images become pending attachments of the active chat
    void ai_attach_path(const std::string& path);
    void ai_add_pending(Result<ChatAttachment> attached);
    void ai_paste_image();  // clipboard picture -> pending attachment (does nothing without one)
    std::shared_ptr<CommandRegistry> make_proxy_registry(AiRun& run);
    // Paid asset calls that wait for the user's yes (ai_asset_approval.h): asked in the conversation of their chat.
    void ai_asset_notify_other_chats();  // a card in a chat that is not in front: tell the user once
    MainThreadQueue& queue() { return queue_; }
    // True while any chat's run is going: an agent thread, or the wait for a delegated worker whose orchestrator turn already
    // ended.
    bool ai_running() const;
    bool ai_streaming() const;  // a run's text is coming in
    bool ai_blocks_play();      // in edit mode while the assistant works: true (and says why), Play / Step must wait
    const std::vector<ChatItem>& chat() const { return chat_.current().items; }  // transcript of the active chat

    // autotest
    void autotest_pre_frame();
    void autotest_post_frame(bool& wantShot);
    bool autotest_active() const { return autotest_; }

    // Kept public so panel .cpp files stay simple.
    EditorOptions options_;
    std::unique_ptr<Engine> engine_;
    std::string projectDir_;
    std::string projectName_;
    std::string scenePath_;
    std::string pendingOpen_;
    bool pendingWelcome_ = false;  // close_project(): back to the welcome screen on the next frame
    toolui::Text bootError_;
    bool gfxUp_ = false;
    bool uiUp_ = false;
    bool dirty_ = false;
    std::uint64_t sceneEdits_ = 0;    // grows with every edit of the open scene (note_scene_edit)
    std::uint64_t aiSceneEdits_ = 0;  // those of them the assistant's chats made
    PlayState play_ = PlayState::Edit;
    struct PlayRun {
        bool active = false;
        PlaySession session;
        std::vector<double> frameMs;
        ProfileSummary profile;  // the profiler's numbers of the session (session.json "profile")
        std::uint64_t startFrame = 0, logSeq = 0;
        bool skipNext = true;  // the first frame after Play / Resume is not a frame time (scene restore, popup)
    } run_;
    bool markOpen_ = false;
    std::string markNote_;
    PlayMark markPending_;
    toolui::Text playNotice_;  // offered in the AI panel after Stop when the session has marks or errors ("" = none)
    int stepPending_ = 0;
    TimebarModel timebar_;
    TimebarModel::Figures timebarFigures_;
    double timebarFiguresAt_ = -1.0;             // time_ they were made at
    TimebarPrefs timebarPrefs_;                  // kept in the layout file
    std::vector<std::string> timebarSelected_;   // what was selected when Play started
    std::string timebarRename_, timebarForget_;  // the moment being renamed, or waiting for the second click
    std::string timebarRenameText_;
    std::string timebarMenu_;  // the moment whose right click menu is open
    Vec2 timebarMenuAt_{};     // framebuffer px
    bool timebarPopup_ = false;
    struct TimebarNode {
        std::string name, node;
        std::optional<Rect> px;  // a place inside the node, in framebuffer pixels
    };
    std::vector<TimebarNode> timebarNodes_;
    // The bar's picture, drawn again only when what it shows changes.
    std::shared_ptr<const toolui::Canvas> timebarPicture_;
    std::uint64_t timebarPictureOf_ = 0;
    bool timebarFailed_ = false;  // this drag already said it could not go somewhere
    bool timebarDragging_ = false, timebarJumped_ = false;
    // A long AI command (game.step with many frames, project.test) run one slice per UI frame; returns true when done.
    std::function<bool()> slicedJob_;
    std::function<void()>
        slicedAbort_;           // answers the caller of slicedJob_ when the project goes away before it is done
    bool slicedTests_ = false;  // slicedJob_ is project.test
    void drop_sliced_job();
    std::optional<CommandResult> run_queued(const std::string& name, const Json& args);
    Json playSnapshot_;
    // The terrains with unsaved edits or history that Play started with, held as they were (a terrain of the game world is a copy
    // of each, with no history): Stop gives these back, so what the game did to a terrain never reaches the editor.
    struct HeldTerrain {
        std::string id, heightmap;
        std::shared_ptr<TerrainHeights> heights;
    };
    std::vector<HeldTerrain> playTerrains_;
    bool playHoldsTerrain_ = false;
    Selection selection_;
    UndoStack undo_, redo_;
    std::string lastEditKey_;
    double lastEditTime_ = -100.0;
    // What the entry of lastEditKey_ is: a snapshot (begin_edit) or a command entry (push_command_entry). An edit only
    // coalesces into an entry of its own kind.
    UndoEntry::Kind lastEditKind_ = UndoEntry::Kind::Snapshot;
    double time_ = 0.0;
    // Seconds the interface advances in this frame, what a preview that plays by itself moves on by.
    double ui_dt() const { return sceneInput_.dt > 0.0f ? double(sceneInput_.dt) : 1.0 / 60.0; }
    double fps_ = 60.0;
    std::uint64_t skippedTurns_ = 0;  // app_skipped_turns() at the last frame
    int scriptErrors_ = 0;
    bool resetLayout_ = false;
    // Which panels are open is in the layout file (shell.h). Without one, what this older editor's file says is taken
    // over.
    std::string oldIniPath_;
    const char* pendingFocus_ = nullptr;

    // viewport (design points; sokol event coordinates / dpi match them)
    Vec2 vpImageMin_{0, 0}, vpImageSize_{1, 1};
    bool vpHovered_ = false, vpFocused_ = false;
    float vpScale_ = 1.0f;               // the zoom the game view is shown at in the Scene panel
    std::uint64_t filesFocusFrame_ = 0;  // the uiFrame_ the Files panel last had the keyboard
    std::uint64_t hierFocusFrame_ =
        0;  // the uiFrame_ the Hierarchy window last had the keyboard (the shortcuts run before it is drawn)
    std::optional<AppCursor> sceneCursor_;  // the pointer's shape over the view, when the editor chooses it
    int aiCompareDrag_ = -1;                // the button that drags the comparison's line, -1: none
    bool vpMouseCaptured_[3] = {false, false, false};
    bool showColliders_ = true;
    bool showNav_ = false;  // draw the NavMesh3D walkable cells (Window > Show navmesh)
    // View button > Viewport view (viewport_view.h): the renderer's debug view the viewport draws while the scene is edited. Saved with the layout (the
    // [FactorIAEditor][Panels] section of the ini, ViewportView=<name>), not per project: no other View toggle is saved with a project.
    DebugView viewportView_ = DebugView::None;
    // View button > Animate effects in edit view: the renderer reads SpriteFx's moving effects from the editor's own clock while the
    // game is not playing (Renderer::set_fx_clock); the world clock, the scene and the undo history are not touched.
    bool animateFx_ = true;
    // Draw only when needed (frame_policy.h; the View button and the interface settings, kept in the layout file). The platform loop asks needs_frame before
    // each turn; a panel that moves by itself says so while it is built (keep_animating, for that frame only), and one
    // that wants a frame later asks for it (wake_in: the time is kept until it comes, see WakeList).
    bool playFullWindow_ = true;  // the Play menu's switch, kept in the layout file
    bool stageShown_ = false;     // the last frame was Play in the whole window
    bool drawOnDemand_ = true;
    FrameRequest needs_frame();
    const char* running_job();     // the work on another thread the editor follows now (null = none)
    bool draws_on_demand() const;  // the switch (in the autotest: only its own section)
    void keep_animating() { animating_ = true; }
    void wake_in(double seconds, const char* owner = "panel") {
        if (seconds >= 0.0) wakes_.ask(owner, time_ + seconds);
    }
    void cancel_wake(const char* owner) { wakes_.cancel(owner); }
    // What only shows something moving (marching ants, a clip or particle preview) does so while the window has the
    // focus and shows.
    double clock_now() const;  // time_ (the last frame's start) plus the real time since
    bool in_view() const;
    int logSink_ = 0;  // wakes the loop for a line another thread logs (the Console shows it)
    void keep_previewing() {
        if (in_view()) animating_ = true;
    }
    void preview_in(double seconds) {
        if (in_view()) wake_in(seconds, "preview");
    }
    // A panel that shows files asks this before it looks at them: true when the project's watcher saw a change or the
    // window got the focus back since its last look, or `seconds` passed and a frame runs anyway. Without a watcher (the
    // autotest) a frame is asked for every `seconds`. `at`: Editor::time_ of the last look (-100: now), `seen`: the
    // revision it saw then.
    bool files_due(double& at, std::uint64_t& seen, double seconds);
    std::uint64_t files_revision() const;  // the engine's, and it also moves when the focus returns
    bool animating_ = false;
    ScenePicture scenePicture_;                            // when the edit view draws the scene again (frame_policy.h)
    std::unordered_set<std::uint64_t> tilemapHiddenBits_;  // the layers this frame's viewport hides
    // What the scene's picture depends on, as it is now.
    SceneKey scene_key() const;
    WakeList wakes_;  // on time_'s clock
    bool focused_ = true;
    std::uint64_t focusReturns_ = 0;
    std::uint64_t echoSeen_ = 0;  // files_revision() the last frame saw
    double echoAt_ = -1.0;        // one more frame then, for what a panel keeps for a second or two (< 0: none)
    bool jobRan_ = false;         // needs_frame saw a job running last time: one more frame takes its result
    std::chrono::steady_clock::time_point lastFrameAt_{};
    FrameStep next_frame_step(double dt);  // frame_step() with the wall time since the last frame
    void note_motion();                    // after the engine's frame: what in the picture moves by itself
    DebugView
    viewport_view_shown();  // what the corner label names: the chosen view while editing, else the renderer's own (render.debug_view)
    // the LightProbeGroup gizmo (probe_gizmo.cpp; the Lightmap section's "Show probes"): the probes of each group as they are now, by entity id
    struct ProbeGizmoCache {
        std::uint64_t key = 0;
        bool built = false;
        std::string
            error;  // non-empty: the group has a mistake (the Inspector and the bake say which); nothing is drawn
        ProbeSet set;
        bool showGizmo = true;  // LightProbeGroup.showGizmo of the entity
        bool stale = false;     // baked file exists but has no group like this one (edited or added since the bake)
        // Per group of `set`: the group of the baked set it matches (null: grey, not baked as it is now); valid for the frame in `probeCacheFrame_`.
        std::vector<const ProbeGroup*> baked;
    };
    bool showProbes_ = true;  // View button > Show light probes (and the Lightmap section's checkbox)
    std::map<std::string, ProbeGizmoCache> probeGizmo_;
    std::uint64_t probeCacheFrame_ = ~std::uint64_t{0};  // no frame yet
    int probeStaleGroups_ = 0;  // LightProbeGroups whose baked probes are not what the scene asks for now
    int probeGroupsBaked_ = 0;  // LightProbeGroups of the scene that match the baked file
    const ProbeSet* baked_probes_ = nullptr;
    // Updates probeGizmo_ for this frame (a group is rebuilt only when it changed) and the two counters above; once per frame.
    void refresh_probe_cache(Renderer& r);
    void draw_probe_gizmos(SceneOverlay& dl, Renderer& r, Vec3 eye, Vec3 forward,
                           const std::function<Vec2(Vec3)>& project_world);
    // The selected RealtimeGI's grid box and probe points (gi_gizmo.cpp), perspective views only; `project_world` maps a world point to the screen.
    void draw_gi_gizmo(SceneOverlay& dl, Renderer& r, Entity grid, Vec3 eye, Vec3 forward,
                       const std::function<Vec2(Vec3)>& project_world);
    std::vector<NavLinkDraw> navLinks_;  // last links drawn (same rule as navCells_)
    std::vector<NavCell>
        navCells_;  // last cells drawn; kept while the mouse is down so a drag does not rebake each frame
    // gizmos (viewport_gizmo.cpp)
    GizmoMode gizmoMode_ = GizmoMode::Move;
    std::vector<GizmoShape> gizmoShapes_;  // this frame's handles (panel pixels); empty when no gizmo shows
    GizmoHandle gizmoHover_;
    bool gizmoMixedSpace_ = false;  // the selection mixes screen-space (HUD) and world entities: no group handles
    // What the mix check last found, kept for the same selection and undo position for half a second (it measures every
    // selected entity): gizmo_mixed_space().
    struct GizmoSpaceCache {
        std::vector<std::string> ids;
        std::string primary;
        std::uint64_t stamp = 0;
        double at = -1.0;
        bool mixed = false;
    } gizmoSpaceCache_;
    bool gizmo_mixed_space(Entity primary);
    struct GizmoDrag {
        bool active = false;
        GizmoHandle handle;
        GizmoMode mode = GizmoMode::Move;
        std::string id, key;
        Vec2 mouseStart{};
        Transform start;  // the entity's Transform when the drag began (held on a bone: its offset, rotation and scale)
        Vec3 last{};      // the last value written (of the field the mode edits)
        Vec3 pivot{};
        Vec3 local[3] = {{1, 0, 0}, {0, 1, 0}, {0, 0, 1}};
        Mat4 parentWorld;
        bool hasParent = false, wrote = false,
             recorded = false;  // recorded: the edits went to a clip key (record mode)
        bool held = false;      // on a bone: the drag writes BoneAttachment, `parentWorld` is the frame of the bone
        Vec3 planeStart{};      // free move: where the mouse was on the drag plane
        // The entities a multi-selection drag moves (selection_roots(), the primary included when it has no selected ancestor);
        // empty for one entity, which `id`, `start` and `parentWorld` describe.
        struct Member {
            std::string id;
            Transform start;
            Mat4 parentWorld;
            bool hasParent = false, held = false;
            Vec3 startWorld{};
        };
        std::vector<Member> members;
        AngleTracker angle;
        float sign = 1;
        UndoStack redoBefore;
        bool dirtyBefore = false;
    } gizmoDrag_;
    // 3D joints (viewport_joints.cpp)
    bool showJoints_ = false;  // every joint of the scene, not only the selection's
    std::string jointHover_;   // "<entity id>:<handle>" of the handle under the pointer or being dragged
    std::array<std::uint64_t, 4> jointSynced_{};  // scene generation, revision, entity count and step of the last sync
    std::uint64_t jointSyncs_ = 0;                // syncs run for the joints (the autotest reads it)
    std::vector<JointView> jointViews_;           // joints_frame's views, drawn again by joints_draw
    std::uint64_t jointViewsFrame_ = 0, jointViewsRevision_ = 0;  // the uiFrame_ and revision they were read at
    struct JointDrag {
        bool active = false, wrote = false;
        bool recorded = false;  // the writes went to a clip (record mode)
        JointHandle handle = JointHandle::Anchor;
        std::string id, primary, key, field;  // field: the one the handle sets
        Vec2 mouseStart{};
        JointFrame frame;  // as it was when the drag began: the handles move on these circles, rails and planes
        float radius = 0;
        Joint3D start;
        Vec3 world{}, planeStart{};       // anchors: the point dragged, and where the mouse was on its plane
        float angle = 0, angleStart = 0;  // hinge limits and cone: the mouse's angle on the circle
        Json startFields, lastFields;     // what the drag may change, before it and as last written
        UndoStack redoBefore;
        bool dirtyBefore = false;
    } jointDrag_;
    struct CanvasDrag {
        bool active = false, wrote = false;
        bool recorded = false;  // the writes went to a clip (record mode)
        bool width = true;      // the side the handle sets
        std::string id, key;
        Vec2 mouseStart{}, start{}, last{};  // start, last: the size before the drag and as last written
        Vec3 pivot{}, axis{};                // the handle in the world and the direction it grows the canvas
        float scale = 1.0f;                  // world metres per local metre along that direction
        UndoStack redoBefore;
        bool dirtyBefore = false;
    } canvasDrag_;
    int canvasHover_ = 0;              // 0 none, 1 the width handle, 2 the height handle
    std::uint64_t canvasHandles_ = 0;  // the frame canvas_frame last ran in
    bool showOverlay_ = true;
    float dpi_ = 1.0f;

    // panel visibility
    bool showViewport_ = true;
    bool showConsole_ = false, showAi_ = false, showFeedback_ = false, showProfiler_ = false, showProject_ = false;
    bool showTimeline_ = false;
    bool showTable_ = false;
    bool showDialogue_ = false;
    bool showAnimation_ = false, showVoxel_ = false, showLevel_ = false;
    VehiclePanelState vehiclePanel_;
    DressupUi dressup_;
    ProjectBrowser projBrowser_;
    BrowserActionUi browserAct_;
    ChildCommandJob browserJob_;
    ChildCommandJob voxelBakeJob_;                  // the Voxel panel's Bake (voxel_editor.cpp)
    std::string voxelBakePath_, voxelBakeProject_;  // the document and the project that bake was started for
    bool showProjectDialog_ = false;
    bool showQuitDialog_ = false, showReloadConfirm_ = false;
    std::string switchSaveFailed_;  // "Unsaved changes##project": what "Save and open" could not write
    // What was unsaved before the edit that is running a command (begin_edit marks the scene dirty ahead of the call):
    // the guard of scene.load / scene.reload reads it. Empty outside such a call.
    std::optional<bool> unsavedBeforeEdit_;
    std::optional<Json> cleanState_;      // the world as the last load or save inside the running edit left it
    std::optional<Json> callStartState_;  // the world as the running edit found it, when it had nothing unsaved
    // An async scene.load the caller let drop the unsaved changes: the path and the state it was allowed to drop.
    std::optional<std::pair<std::string, Json>> dropAccepted_;
    // A short game.step or game.input is running as an edit, and whether the async load above was still allowed when it began.
    bool simulating_ = false, simulatingAccepted_ = false;
    bool testsRunning_ = false;         // project.test is using the live world: the editor's guards stay out
    bool importReloadPending_ = false;  // a script imported over the open scene
    std::uint64_t sceneSwaps_ = 0;      // scene loads that replaced the world
    std::uint64_t sceneSaves_ = 0;      // times the scene was written to its file

    // Engine update (fa/editor/update.h): checked once when the editor opens. While a newer release is offered the
    // modal popup blocks the editor until Update or Not now; Update installs it, then the editor quits and reopens.
    enum class UpdateStage { Idle, Offer, Installing, Failed, Installed };
    std::atomic<UpdateStage> updateStage_{UpdateStage::Idle};
    UpdateInfo update_;        // written by updateThread_ before it sets Offer
    std::string updateError_;  // written before Failed
    std::atomic<float> updateProgress_{0};
    std::thread updateThread_;
    std::atomic<bool> updateChecking_{false};  // updateThread_ is asking GitHub
    std::atomic<int> updateNoteLevel_{-1};     // the answer of a manual check for the UI thread's toast (-1 = none yet)
    toolui::Text updateNote_;                  // written before updateNoteLevel_
    bool updateCheckAtStart_ =
        true;                     // the setting (fa/editor/update.h, update_check_enabled); the autotest never reads it
    std::thread launcherThread_;  // refresh_launcher at start: an out-of-date Dock/menu launcher of this factoria
    bool restartAfterQuit_ = false;  // on_cleanup starts the updated editor

    // The program replaced on disk (tooling/self_update.h, docs/EDITOR.md "Updates"): files copied over the installation without
    // the updater above. A non-blocking notice offers Restart / Not now; poll_disk_update() looks every few seconds and when the
    // window gets focus.
    std::unique_ptr<UpdateWatch> diskWatchOwn_;  // the autotest's watch over a fake program; null = this process's own
    UpdateWatch& disk_watch() { return diskWatchOwn_ ? *diskWatchOwn_ : process_update_watch(); }
    double diskPolled_ = -100;
    std::unique_ptr<FileWatcher> diskFile_;  // the installed program, so that a new one is seen without a timer
    bool diskPollNow_ = false;               // the window just got focus
    bool diskSettling_ = false;  // the file changed and was not seen twice alike yet: look again in a second
    FileStamp diskDismissed_;    // the file Not now was said to: the notice stays quiet until the file changes again
    bool diskDismissedSet_ = false;
    bool diskRestartRequested_ = false;   // the autotest: Restart was accepted (it must not really reopen the editor)
    void poll_disk_update();              // every frame (dialogs.cpp)
    bool disk_update_due();               // the notice is showing
    toolui::Text disk_restart_blocker();  // why Restart is not possible now; "" = it is
    void request_disk_restart();  // quits (the unsaved-changes dialog still asks) and reopens on the same project
    void declare_disk_update_notice();
    std::string pendingScene_;  // open-scene request waiting for the unsaved-changes dialog
    std::string windowTitle_;   // what set_window_title last set ("FactorIA <version> — <project>")

    // The memory of the open project (the Memory page of Settings)
    std::unique_ptr<AiMemoryModel> aiMemory_;

    // Play sessions and reports
    bool showReports_ = false;
    std::shared_ptr<class ReportsPanel> reports_;  // what the Reports panel remembers (reports_panel.cpp)
    std::string reportsScene_, reportsEntity_;     // a place a report asked for, until its scene is open
    double reportsTickAt_ = -1;                    // when the panel last redrew a run's seconds
    std::atomic<bool> playSessionsOutside_{
        false};  // an AI agent thread ran play.auto (make_proxy_registry): the list reads the folder again
    AutoPlayJob autoPlay_;
    std::optional<AutoPlayOutcome> autoPlayLast_;  // the last run's outcome (an error stays under the button)
    double autoPlaySeconds_ = kAutoPlayDefaultSeconds;
    // Review sheets
    struct ReviewDeadTexture {
        std::uint32_t image = 0, view = 0;
        std::uint64_t frame = 0;
    };
    struct ReviewUi : ReviewState {  // what the view shows (review_view.h), and what the Editor keeps behind it
        int askN = 0;                // the number to ask for once the sheet shown is read
        int blockRequests = 0;       // sheets the reader still reads for the conversation
        bool wasShown = false, listDirty = true, sheetDirty = false;
        std::uint64_t gen = 1;       // the listing's generation (a project switch bumps it): older results are dropped
        std::uint64_t sheetGen = 1;  // the shown sheet's generation (another sheet bumps it): its manifest and pictures
        std::uint64_t build = 0;     // counts the builds of the view: a texture knows the last one that used it
        std::map<std::string, ReviewTextureSlot> textures;
        std::deque<ReviewLoaded> uploads;  // decoded pictures waiting for their frame (one upload a frame)
        // the pick
        bool confirmOpen = false, keepFiles = false, pickPending = false;
        std::optional<ReviewSheetView>
            pickSheet;            // the sheet a running pick answers (a copy: the shown one can change meanwhile)
        ReviewPickPlan pickPlan;  // ...its command and arguments
        int pickN = 0;
        int confirmN = 0;
        std::string note;
        // the Level generator's sheet of seeds
        int seedsCount = kReviewSeedsDefault;
    };
    ReviewUi review_;
    std::vector<ReviewDeadTexture> reviewGraveyard_;
    ReviewLoader reviewLoader_;
    ReviewNodes reviewNodes_, reviewPickNodes_;  // what the last build of the view and of its question declared
    ReviewPickChoice reviewChoice_ = ReviewPickChoice::None;  // answered after the shell's build
    ChildCommandJob reviewSeedsJob_;
    ChildCommandJob
        reviewPickJob_;  // review.pick / assets.pick: they move files (with retries on Windows) and write manifests
    // Review sheets an AI module command made on an agent thread (make_proxy_registry): offered in a toast by poll_review.
    std::mutex reviewInboxMu_;
    std::vector<ReviewAnnounce> reviewInbox_;
    bool autoPlayPictures_ = true;

    // Export panel (export_editor.cpp)
    bool showExport_ = false;
    ExportModel export_;
    ExportPanel exportPanel_;
    std::uint64_t exportSeen_ = 0;  // files_revision() at the last look

    // Devices panel
    bool showDevices_ = false, devicesLan_ = false;
    DevicesModel devices_;
    // Opens a file of the project in the person's text editor; empty: open_in_text_editor. Tests give their own.
    std::function<std::string(const std::string&)> openText_;
    DeviceConsoleCalls deviceConsole_;          // the Console's commands that wait for a device
    std::optional<DeployOutcome> devicesLast_;  // the last "Run on this device", shown under the lists

    DevicesPanel devicesPanel_;
    // What the panel draws, read again when the model says it changed.
    Json devicesStatus_ = Json::object(), devicesAttached_ = Json::object();
    std::vector<std::string> devicesLines_;
    std::uint64_t devicesRead_ = 0, devicesLinesRead_ = 0;
    double devicesLinesAt_ = 0.0;  // time_ of the last read of the lines
    std::string devicesSeen_;      // what the panel was last built from, but for the models' revisions

    // Play on phone, a part of the Devices panel
    PhoneSession phone_;
    bool phoneStopPending_ = false;  // a project switch asked for the server to stop; poll_phone() starts the stop job
    std::string phoneError_, phoneHint_;  // why the last Start did not start the server
    std::size_t phoneUrlIndex_ = 0;       // which LAN address the code shows
    std::string
        phonePlayer_;  // ServeWebOptions::playerBinary ("" = the installed web player); the autotest sets a stand-in
    bool phoneAllowMismatch_ =
        false;  // ServeWebOptions::allowPlayerMismatch; the autotest's stand-in has no build fingerprint

    bool aiCloseAsk_ = false;  // Settings was closed with an AI page's changes, or something typed there, not saved

    // Platform pages of the Settings window
    bool platformCloseAsk_ = false;  // the panel was closed, or Close pressed, with unsaved changes
    PlatformSettings platformSettings_;
    double platformPolled_ = -10;
    bool platformReadInline_ = false;  // the autotest: its checks do not wait for a thread
    std::uint64_t platformSeen_ = 0;
    bool keystoreOpen_ = false;  // the Create keystore... dialog
    KeystoreForm keystoreForm_;
    std::string keystoreError_;
    KeystoreJob keystoreJob_;
    KeystoreRequest keystoreRunning_;  // what the job in flight creates
    KeystoreForm keystoreRunningForm_;

    // Set up this computer (a page of the Settings window)
    bool setupScrollToReport_ = false;  // an install started or ended: the page scrolls to it once it is declared
    SetupJob setupJob_;                 // the install that runs (one at a time)
    SetupStatusCache setupStatus_;      // what each component says now; refreshed on a worker, never downloads
    bool setupRefreshAgain_ = false;    // an install finished: look again when the refresh in flight is done
    std::shared_ptr<SetupCache> setupCache_ =
        std::make_shared<SetupCache>();      // one Android listing for the license and the install
    std::optional<SetupOutcome> setupLast_;  // the last install's report (or error), shown in the page
    SetupLicenseLoad setupLicense_;          // the Android SDK license text, loaded when the dialog opens
    bool setupLicenseOpen_ = false, setupLicenseTick_ = false;  // the dialog; its "I accept" checkbox
    SetupAction setupPending_;                                  // what the license dialog installs when it is accepted
    std::optional<SetupContext>
        setupTestContext_;  // tests: a fake downloader and process runner instead of the real ones

    // pictures of the project's files (texture_for, viewport.cpp), and image sizes for the selection bounds
    std::unordered_map<std::string, TextureEntry> textures_;
    // Frees retiredTextures_ once this frame's draw list cannot name them; all: now.
    void free_retired_textures(bool all = false);
    // Before the painter goes (closing, another project), once the shell is dropped: lets go of the pictures that only the
    // next project or a destructor would, and frees all that waits in retiredTextures_.
    void release_painter_pictures();
    struct ImageSizeEntry {
        Vec2 size{32, 32};
        std::int64_t mtime = 0;
    };
    std::unordered_map<std::string, ImageSizeEntry> imageSizes_;

    // console
    std::shared_ptr<class LogPanel> log_;               // what the toolkit's Log remembers (log_panel.cpp)
    std::shared_ptr<struct AiDock> aiDock_;             // the AI Assistant panel and what it shows (ai_editor.h)
    std::shared_ptr<struct AiChangesState> aiChanges_;  // what each run changed (ai_changes_editor.cpp)

    // validation / docs
    std::shared_ptr<struct ConsoleViews> views_;  // the Console's tabs, the plays' view and the validation report

    // project dialog
    std::string dlgOpenPath_;
    std::string dlgNewName_ = "my-game";
    std::string dlgNewParent_;
    int dlgTemplate_ = 0;
    toolui::Text dlgError_;
    std::vector<std::string> recentProjects_;
    std::vector<std::string> detectedProjects_;
    bool dlgScanned_ = false;
    // "My games" wall: the tiles, each tile's picture (loaded lazily, at most two a frame), the project whose Play button was
    // clicked (started once it is open), the tab the next frame selects (0 My games, 1 Projects, -1 none).
    struct WallTile {
        bool resolved = false;  // the picture was looked for (a tile that is not on screen is not)
        CoverPick pick;
        TextureEntry tex;
    };
    std::vector<WallEntry> wall_;
    bool wallStale_ = true;
    std::map<std::string, std::int64_t> recentTimes_;  // when each recent project was opened (recent_projects.h)
    std::unordered_map<std::string, WallTile> wallTiles_;
    float wallScroll_ = 0.0f;  // of its list, at the last build
    std::string playAfterOpen_;
    int playAfterOpenFrames_ = 0;
    int dlgSelectTab_ = -1;
    double coverWrittenAt_ = -1e9;  // time_ of the last cover written
    bool coverPending_ =
        false;  // a save asked for a cover: it is written at the start of the next frame, outside the UI build
    bool atCoverOn_ = false;  // autotest: a section that tests the cover turns the writing on
    std::string dlgDelete_;   // project waiting for the "Delete project?" confirmation
    // The Examples tab (examples_browser.h, dialogs.cpp): the list and the create run on worker threads
    ExamplesBrowser examples_;
    std::string dlgExampleSel_;      // the example picked in the list
    std::string dlgExampleName_;     // the new project's folder name (Folder is dlgNewParent_, shared with New project)
    std::string dlgExampleNameKey_;  // what the proposed name was made for: example | folder; changes -> propose again
    bool dlgExampleNameEdited_ = false;  // the user typed a name: no more proposals
    toolui::Text dlgExampleError_;       // the last create's message and hint
    SetupContext
    make_examples_context();  // fa::examples_context(): the installed version, curl, ~/.factoria (tests inject)
    void declare_examples_tab();
    void poll_examples_tab();   // every frame the window is up: takes a finished create in (opens the project)
    void close_examples_tab();  // the window is closed: cancels the jobs, forgets the list
    // The "My games" tab (dialogs.cpp, project_wall.h).
    void declare_wall_tab();
    void rebuild_wall();           // wall_ from the recent list, the folder scan and the times
    void wall_release_textures();  // the tiles' pictures: before ui::shutdown, and when the window closes
    void wall_forget_tile(const std::string& dir);  // a new cover was written: the tile loads it again
    void poll_play_after_open();                    // every frame: starts Play once the clicked project is open

    // Hierarchy / Inspector
    bool showHierarchy_ = true, showInspector_ = true;
    std::shared_ptr<struct HierarchyPanel> hierarchy_;  // what the toolkit's Hierarchy remembers (hierarchy_panel.cpp)
    std::shared_ptr<struct FilesPanel> files_;          // and the Files panel (files_panel.cpp)
    std::string hierRevealId_;  // entity whose ancestors open and which scrolls into view at the next build
    // The rectangle dragged on empty space in the viewport (viewport.cpp): `pending` from the press, `active` once the mouse moved
    // far enough, in panel pixels.
    struct Marquee {
        bool pending = false, active = false;
        Vec2 start{0, 0}, now{0, 0};
        SelectMods mods;
    } marquee_;
    // The entities whose outline the rectangle (design pixels) covers, in scene order (viewport.cpp).
    std::vector<std::string> marquee_hits(Vec2 designA, Vec2 designB);
    std::map<std::string, std::string>
        inspErrors_;  // field key -> the last refused edit's message (shown under the field)
    struct JsonBox {
        std::string text, error;
        bool dirty = false;  // the text differs from the value: the user is editing it (or it did not parse)
    };
    std::map<std::string, JsonBox> inspJson_;  // Json fields, by field key
    std::string inspEntity_;                   // entity the inspector showed last frame (state resets when it changes)
    // Prefab instances (inspector_panel.cpp): `prefab.overrides` of the selected entity, asked again every second and
    // after every edit the Inspector makes. `inspOvRoot_` is the instance's root ("" = not part of an instance).
    Json inspOv_;
    std::string inspOvId_, inspOvRoot_, inspOvPrefab_, inspOvWhy_;
    double inspOvAt_ = -1.0;
    std::uint64_t inspOvStamp_ = 0;
    bool inspOvStale_ = true, inspApplyAsk_ = false;
    std::uint64_t inspOvAnswers_ = 0;  // goes up each time the overrides are asked again
    std::string inspApplyId_;
    long inspApplyDepth_ = -1;  // the undo depth right after the last prefab.apply (-1: none to watch)
    size_t inspApplyLost_ = 0;  // undo_.lost() then: a clear or a cap since means the depth no longer names that entry
    void inspector_prefab_refresh(Entity e);
    // prefab.revert / prefab.apply through edit_command (one undo step); the Inspector reads the overrides again.
    void inspector_prefab_edit(const std::string& command, const std::string& id, const std::string& component,
                               const std::string& field);
    std::string inspScrollTo_;  // "Component" or "Component.field": scroll the Inspector to that row (the autotest)
    struct MaterialInfoEntry {
        Json info;
        std::string error;  // material.info failed (the file is unreadable or invalid)
        std::int64_t mtime = -2;
        double checkedAt = -1e9;
        std::uint64_t seen = 0;
    };
    std::map<std::string, MaterialInfoEntry> materialInfo_;               // by material path
    const MaterialInfoEntry& material_info_for(const std::string& path);  // material.info of a material, cached
    Json assetReport_;  // Renderer::asset_report(), refreshed twice a second
    double assetReportAt_ = -1e9;
    // MeshRenderer "Render cost" block: the answer of render.material_cost for the inspected entity, asked at most twice
    // a second. The editor only shows it: the one place that decides the cost is the renderer (material_cost.cpp).
    std::string renderCostId_;
    Json renderCost_;
    double renderCostAt_ = -1e9;
    std::map<std::string, std::pair<double, std::vector<std::string>>>
        assetFiles_;  // asset type -> files, refreshed every 2 s

    // The plays of audio.log (the Console's Audio view)
    AudioLogState audioLog_;

    // Performance panel (Panels > Performance) and the `profile` section of play sessions (fa/core/profiler.h). The profiler runs only while
    // a play session records or the panel is open; profile_tick() runs once per UI frame after the engine frame.
    ProfilerView profView_;
    std::shared_ptr<class PerfPanel> perf_;  // what the Performance panel remembers (perf_panel.cpp)
    void sample_post_passes();               // ProfilerView::post from the renderer's last frame (perf_editor.cpp)
    void profile_interface(double ms);       // what the editor's interface took in this turn
    int profMemoryIn_ = 0;                   // frames until the next memory sample
    std::uint64_t perfSteps_ = 0;            // the fixed steps run at the last profile_tick
    double perfStatusAt_ = -1.0, perfPanelMs_ = 0.0;
    bool perfSampled_ = false;  // this turn added a frame to the history
    std::vector<double> perfGpu_;
    std::string perfGpuWhy_;
    void profile_tick(std::uint64_t frameBefore);

    // toasts
    std::vector<Toast> toasts_;
    std::uint64_t toastSerial_ = 0;

    // feedback panel
    Json feedbackDoc_;
    std::string feedbackError_;
    std::int64_t feedbackMtime_ = INT64_MIN;
    bool feedbackRecheck_ =
        false;  // read once more next poll: a write right after the read may have kept the same time
    double feedbackPolled_ = -10;
    std::uint64_t feedbackSeen_ = 0;
    int fbStatus_ = 0, fbCategory_ = 0, fbSeverity_ = 0;
    std::string fbSelected_;
    // The closed entries (fixed, won't fix, duplicate, rejected) live in ENGINE_FEEDBACK.archive.json: the panel reads it too, shows
    // its entries when "closed" is ticked or a closed status is filtered, and keeps the detail windows of archived entries working.
    Json fbArchive_;
    std::int64_t fbArchiveMtime_ = INT64_MIN;
    bool fbShowClosed_ = false;
    // The question a status change or a delete asks first: why an entry is rejected (a reason is required), or "delete it?".
    struct FbAsk {
        std::string id;      // the entry
        std::string status;  // "rejected": asking for the reason | "delete": asking for the confirmation
        std::string reason;  // typed by the person
        std::string error;
        bool open = false;
    } fbAsk_;
    void feedback_poll();  // reads the files again when they changed
    void declare_feedback_detail(const Json& entry, const std::string& path);   // fields + share + actions of one entry
    void declare_feedback_actions(const Json& entry, const std::string& path);  // status, Copy, Delete
    std::shared_ptr<struct FeedbackView> fbView_;                               // what the tab keeps between builds
    void feedback_reload_soon();  // read both files again, and run the share tick, next frame
    const Json* feedback_entry(const std::string& id) const;  // an entry of the file or of the archive (nullptr: none)
    bool fbAddOpen_ = false;                                  // the Add feedback dialog is open
    int fbNewCategory_ = 0, fbNewSeverity_ = 1;
    std::string fbNewTitle_, fbNewMissing_, fbNewWorkaround_, fbNewSuggestion_, fbMessage_;
    // The Retrospective button (feedback_panel.cpp): ai.retrospective on a thread of its own (it asks a model, which takes seconds), one at a
    // time. The thread hands the answer over under `mu`; the panel applies it on the main thread and says what it filed.
    struct FbRetro {
        std::mutex mu;
        bool running = false;
        bool finished = false;  // an answer is waiting for the panel
        bool ok = false;
        std::string
            dir;  // the project the run was started for: an answer that arrives after another project was opened is dropped
        Json result;          // the answer of ai.retrospective
        std::string message;  // why it failed (with the hint)
        CancelFlag cancel{false};
    };
    std::shared_ptr<FbRetro> fbRetro_ = std::make_shared<FbRetro>();
    std::thread fbRetroThread_;
    void
    feedback_start_retrospective();  // the button: the whole retrospective of this project's runs, off the UI thread
    bool feedback_apply_retrospective();  // takes the answer of the thread, if there is one: true when it did

    // AI
    FrameRecord frameRecord_;
    std::unique_ptr<FrameProbe> probe_;  // FA_EDITOR_PROBE (scripts/editor-baseline)
    MainThreadQueue queue_;
    // The windows the project makes (project_windows.h); made with the frame, gone before the queue they call.
    std::unique_ptr<ProjectWindows> projectWindows_;
    friend class ProjectWindows;
    friend class ProjectScene;
    // What the person let run of each project's windows, by project folder (project_windows.h): kept when a project is
    // opened again, forgotten when the person trusts it again.
    std::map<std::string, WindowAllowances> windowAllowances_;
    // The panels of the project's tools (tool_forms.h), and what each form holds, by project folder: kept when a project
    // is opened again.
    std::unique_ptr<ToolForms> toolForms_;
    friend class ToolForms;
    std::map<std::string, std::map<std::string, toolform::State, std::less<>>> toolFormStates_;
    std::mutex aiMu_;
    ai::AiConfig aiConfig_;
    std::mutex aiProjMu_;           // the cache of ai_with_project_config(); never held while aiMu_ is taken
    std::string aiProjFileDir_;     // the project whose settings file existence was checked ...
    long long aiProjFileAtMs_ = 0;  // ... when (steady-clock ms) ...
    bool aiProjHasFile_ = false;    // ... and what was found
    std::string aiProjKey_;         // the project of the last resolution
    long long aiProjAtMs_ = 0;
    std::shared_ptr<const ai::AiConfig> aiProjConfig_;  // null: the resolution failed (aiProjError_)
    Error aiProjError_;
    std::uint64_t aiProjGen_ =
        0;  // counts ai_project_invalidate() calls: a resolution started under an older count is not cached
    std::string aiConfigError_;
    std::vector<ai::ProviderStatus> aiStatus_;
    struct ProviderModels {  // what ai::list_models said about one available provider
        std::vector<ai::ModelInfo> models;
        std::string error;  // set when it could not list: the Roles window offers a text box instead of a list
    };
    std::map<std::string, ProviderModels> aiModels_;  // by provider name (under aiMu_); filled after the detection
    std::atomic<bool> aiDetected_{false};
    std::atomic<bool> aiDetecting_{false};  // provider detection AND the model lists that follow it
    std::thread aiDetectThread_;
    // The runs, one per chat that is working (main thread owns the vector; ai_runs.h says what is shared with the threads).
    std::vector<std::unique_ptr<AiRun>> aiRuns_;
    AssetApprovals
        aiApprovals_;  // paid asset calls waiting for the user's yes (any thread asks, the main thread answers)
    std::set<u64> aiCardNotified_;           // cards of other chats the user was told about
    std::vector<FileConflict> aiConflicts_;  // same-file conflicts found this frame, not yet written into the chats
    RunTouchTracker
        aiTouch_;          // main thread: which files each running chat changed (the same-file warning, Revert's scope)
    FolderLocks aiLocks_;  // main thread: which running chat holds which folder (limits.folderLocks)
    std::vector<std::string>
        aiLockTaken_;            // the folders the lock check of the command now running took (given back if it fails)
    std::string aiLockTakenBy_;  // ... and the chat that took them
    std::string aiDeleteDir_;  // the project-relative folder a recursive fs.delete now running removes ("" for a file)
    AiChats chat_;             // the conversations (tabs); the active one is chat_.current()
    // The world as it was when a checkpoint was taken (before a run) or replaced (before a revert), by checkpoint id: restoring
    // that checkpoint puts the world back as ONE undo step. Memory only; after a restart the scene is read from disk instead.
    struct SceneAtCheckpoint {
        std::string id, scenePath;
        std::shared_ptr<const Json> scene;  // shared with the thread that reads what a run changed
        bool dirty = false;
        std::uint64_t othersEdits = 0;  // sceneEdits_ without the chats' when it was taken
    };
    std::vector<SceneAtCheckpoint> aiScenes_;
    struct AiRevertRequest {
        bool open = false, undo = false;
        std::string chatId, target, error;
        int item = -1, laterRuns = 0;
        CheckpointDiff diff;
        RevertPlan plan;            // what other chats' runs change about it (ai_runs.h)
        std::set<std::string> own;  // the files of the run and of its chat's later runs
        std::string scene;          // the open scene's file when the run (or a later one of the chat) changed the scene
    } aiRevert_;
    AiRevertChoice aiRevertChoice_ = AiRevertChoice::None;            // pressed in this build, done after it
    std::vector<std::pair<std::string, std::string>> aiRevertNodes_;  // the autotest's names of its buttons
    // The review job in progress (ai_review.cpp): N reviewers one after another, each in the same chat tab.
    struct AiReviewJob {
        bool active = false;
        std::string kind, role, focus, chatId;
        int count = 1, next = 0;    // reviewers asked for / index of the one that runs (or runs next)
        std::size_t itemStart = 0;  // chat items before the current reviewer's run
        double costBefore = 0;
        std::string provider, model;
        std::vector<std::string> savedIds;  // the reviews this job produced
        bool stopped = false;               // the current reviewer was stopped by the user (set when its run ends)
    } aiReview_;
    int aiReviewCount_ = 1;      // the count the buttons use (1..kMaxReviewers)
    std::string aiReviewFocus_;  // what to look at ("" = everything)
    std::string aiReviewAsk_;    // the review kind ("art", "game") waiting for Start in the confirmation dialog
    LimitsByProvider aiLimits_;  // plan windows reported since the editor started, shared by every tab
    bool aiRolesOpen_ = false;   // request to restart the role edits from the loaded config this frame
    std::optional<ai::AiConfig>
        aiRolesBase_;  // the config aiRolesEdit_ started from (what the Roles page showed): an edit is a row that differs from it
    bool aiRolesKeepEdits_ =
        false;  // with aiRolesOpen_: the restart keeps the rows edited since aiRolesBase_ (a reload behind the window's back, Accept)
    float aiInputH_ = 0;  // the AI message box's height the user dragged it to (0 = 3 lines); kept in the layout file
    std::map<std::string, ai::RoleConfig> aiRolesEdit_;  // the roles being edited in the Roles page
    std::set<std::string> aiRolesTyping_;                // roles whose model is a text box (Other... picked)
    std::map<std::string, ai::RoleConfig> aiRolesRead_;  // the user's roles as the rows were made from
    bool aiRolesOutside_ = false;                        // Save found them changed: the page offers to save anyway
    std::string aiRolesProjectHash_;                     // hash of the project's file the rows were made from
    std::uint64_t aiTrustGen_ = 0;  // what is read aside about a project's trust holds until this moves
    struct AiSettingsDraft {  // the AI pages' working copy (dropped when Settings closes: a typed key must not linger)
        bool loaded = false;
        std::string project;  // the project the draft was loaded for ("" = your defaults): a switch reloads it
        std::string path;     // the ai.json it saves into
        ai::AiConfig base;    // the config the routes and sources started from: an edit is a row that differs from it
        std::map<std::string, ai::AssetRoute> routes;  // by media kind name; provider "" = none (made procedurally)
        ai::AssetSources sources;
        std::map<std::string, std::string>
            keys;                         // API keys typed this session, by provider (never shown, never logged)
        std::set<std::string> removeKey;  // providers whose stored key Save deletes
        std::map<std::string, std::string> command,
            args;                                    // asset-command providers: the program and its arguments line
        std::array<std::string, 5> newUrl, newNote;  // the "add a site" row of each category
        std::string siteError, saveError;
        // The user's routes, sites and programs as this draft read them: Save refuses a file that says something else
        // now, and then offers to save anyway (assetsOutside, limOutside, ext.changedOutside).
        ai::AssetSettings read;
        bool assetsOutside = false, limOutside = false;
        std::string projectHash;  // hash of the project's settings file the draft was made from ("" = there was none)
        // "Spending limits" (Assets page): limits.maxAssetCostUsd.perRun / perDay and limits.askAboveUsd of ai.json, with their own Save.
        double limRun = 0, limDay = 0, limAsk = 0.5;
        std::array<double, 3> limWas{};  // limRun, limDay, limAsk as ai.json has them
        std::string limError, limMessage;
        std::vector<ai::ProviderStatus> status;  // key / program checks, taken when the draft was loaded
        // The Extensions page: plugins, skill folders and hooks (ai.json "extensions" and the project's .factoria/extensions.json).
        struct ExtensionsDraft {
            std::vector<ai::Extension> user;  // the user's entries, the working copy
            bool inherit = true;              // inheritUserPlugins
            std::vector<ai::Extension>
                project;                 // the open project's entries (.factoria/extensions.json), the working copy
            bool projectExists = false;  // the project's file exists on disk
            std::string projectError;    // why the project's file could not be read ("" = fine)
            std::string projectHash;     // hash of the file as read; the trust applies to exactly this
            std::string claudeHash;      // ClaudeProjectSettings::hash as read ("" = nothing in .claude runs a program)
            std::vector<std::string>
                claudeGrants;  // what in the project's .claude/settings*.json runs a program or widens what the AI may do (env, allowed tools)
            bool projectTrusted = false;  // the user trusted the project for projectHash + claudeHash
            std::vector<ai::Extension> userLoaded, projectLoaded;  // as saved, to tell what changed
            int addKind =
                0;  // the add row: 0 plugin folder or .zip, 1 skill folder, 2 installed plugin name@marketplace
            bool addToProject = false;  // keep the new entry in the project's file instead of ai.json
            std::string addPath, addName, addError;
            bool showHooks = false;
            std::string hooksText, hooksName, hooksMessage;
            bool hooksFailed = false;
            bool showTrust = false;  // the "what would run" list of the Trust this project step
            std::string saveError, trustMessage;
            bool changedOutside = false;  // a file says something else than what this draft was made from
            double statusAt = -10;        // below zero: what was read aside (SettingsDock::extSeen) is out of date
            ai::Savers savers;            // the token savers' switches, the working copy (ai.json "savers")
            ai::Savers saversLoaded;      // as saved
            bool inheritLoaded = true;    // as saved
            std::string openSkill;        // the skill whose description and roles are shown
            bool browse = false;          // "Browse..." was pressed: the system's dialog opens after the build
            Json saversReport;  // ai::savers_report: this project's counts and the proposals, refreshed every second
            double saversAt = -10;
            std::uint64_t saversSeen = 0;
            std::string saversMessage;  // what the last accept / decline did
        } ext;
    } aiSettings_;
    ai::ProviderFactory aiFactory_;  // test hook: replaces the real providers (autotest mock)
    ai::HttpTransport
        aiToolTransport_;           // test hook: the HTTP the Test button of a tool server uses (empty = the network)
    std::thread aiToolTestThread_;  // the running Test of a tool server (one at a time)
    std::atomic<bool> aiToolTestRunning_{false};
    std::shared_ptr<CancelFlag> aiToolTestCancel_;  // of the running Test: closing the panel stops its wait
    void settings_tools_page(SettingsForm& form, bool footer);
    bool save_tool_server_list(bool over);
    void ai_tool_test(
        const ai::ToolServer& server);  // Test button: connects off the main thread, writes the draft's ToolTests
    void ai_settings_discard();         // closes the draft (stops a running Test)
    // After the draft `was` was made again from the files: a value the person had typed that another program also changed
    // flags assetsOutside (`assets`) or limOutside, so that Save asks before writing over it.
    void ai_mark_collisions(const AiSettingsDraft& was, bool assets);
    // Loads what the files say now into the open draft without losing what the person typed (ai_project_edit.h, ai_*_keep_edits): the
    // rows they changed stay, the others show the new values. userChanged: ai.json changed too, so the providers' programs, the tool
    // servers and the extensions show the file again. true when something unsaved was kept.
    bool ai_settings_reload_keeping_edits(bool userChanged);
    bool ai_settings_save_assets(bool asDefaults, bool over = false);  // Save / Save as my defaults of the Assets page
    void ai_config_saved(const std::string& notice);  // settings_ai_editor.cpp: the editor follows ai.json
    // Add TokenEconomizer, on the Token savers page (ai_economizer.cpp): a dry run of ai::plugin_install says what is installed, the button
    // asks first, the install runs on its own thread and the result lands in the draft. One job at a time.
    struct AiPluginJob {
        std::mutex mu;
        bool running = false;            // a thread works (a dry run or an install)
        bool installing = false;         // the running thread installs (its steps are in `lines`)
        bool probeDone = false;          // `probe` / `probeError` hold the answer of the last dry run
        Json probe = Json::object();     // ai::plugin_install dry-run report
        std::string probeError;          // why the dry run failed ("" = it did not)
        std::vector<std::string> lines;  // an install's progress, one line per step event
        bool finished = false;           // an install ended and the UI has not applied it yet
        bool ok = false;
        std::string message;  // the install's result (or error with its hint)
        CancelFlag cancel{false};
    };
    std::shared_ptr<AiPluginJob> aiPluginJob_ = std::make_shared<AiPluginJob>();
    std::thread aiPluginThread_;
    std::vector<std::string>
        aiPluginPython_;  // test hook: the Python programs ai::plugin_install tries (empty = python3 / python)
    bool aiEconomizerConfirm_ = false;  // the confirmation of Add TokenEconomizer is open
    bool aiPluginProbeInTest_ =
        false;  // test hook: the autotest lets the page ask the real CLI only in the section that fakes it
    bool aiEconomizerOk_ = true;
    std::string aiEconomizerMessage_;  // what the last install did (or why it failed)
    void ai_plugin_start(const ai::AiConfig& cfg, const ai::PluginInstallRequest& request,
                         bool install);  // off the UI thread
    static bool ai_extensions_edited(const AiSettingsDraft::ExtensionsDraft& x);
    void ai_extensions_load(
        const ai::AiConfig& cfg);  // the Extensions draft from the loaded config and the open project's file

    // autotest
    bool autotest_ = false;
    bool atWelcome_ = false;
    int atFrame_ = 0;
    std::string atOutDir_;
    std::string atTempProject_;
    std::vector<std::string> atFailures_;
    std::vector<std::string> atLog_;
    std::vector<std::string> atPendingShots_;
    std::thread atThread_;
    std::shared_ptr<CommandResult> atMarshalResult_;
    std::unique_ptr<AiRun> atMarshalRun_;  // the run whose proxy the marshaling check calls
    std::atomic<bool> atMarshalDone_{false};
    Vec3 atOriginalPos_{};
    std::uint64_t atStepFrame_ = 0;
    void at_check(bool cond, const std::string& what);
    void inject_mouse(int type, Vec2 logicalPos, int button = 0);  // button 0 = left, 1 = right (sapp_mousebutton)
    // Widgets the autotest clicks with injected mouse events: name -> centre in logical coordinates. Filled by
    // at_track_node() and at_track_rect() after a build, only when the autotest runs.
    std::map<std::string, Vec2> atWidgets_;
    std::map<std::string, std::uint64_t> atWidgetFrame_;  // uiFrame_ when the widget was last recorded
    std::map<std::string, bool> atWidgetEnabled_;         // false when the widget was off
    std::map<std::string, bool> atWidgetShown_;           // false when the widget is scrolled out of what shows it
    // Starts a measure of a still window (sections AU and FR): after half a second to settle, `seconds` pass on a clock;
    // the script goes on once no work on another thread is left, and atFramesDrawn_ - still->frames are the frames of
    // those seconds.
    struct AtStill {
        std::uint64_t frames = 0;
        std::atomic<bool> held{false};
        std::thread timer;
        ~AtStill() {
            if (timer.joinable()) timer.join();
        }
    };
    void at_hold(const std::shared_ptr<AtStill>& still, double seconds);
    Vec2 at_widget(const std::string& name);  // centre of a widget drawn in the last frames (fails the test otherwise)
    // Where the dock put a panel, by the name of its window: what a section asks. Nothing:
    // it is closed, behind another tab or out of sight.
    std::optional<Rect> at_panel_rect(std::string_view window) const;
    float at_panel_width(std::string_view window) const;  // 0: not on screen
    bool at_visible(const std::string& name) const;       // was the widget submitted in the last frame?
    bool at_enabled(const std::string& name) const;       // ... and not disabled (a button that cannot be pressed yet)?
    bool
    at_shown(const std::string& name) const;  // ... and not scrolled out of its window (a click would land elsewhere)?
    // Second half of the autotest (autotest_tools.cpp builds it, autotest_<group>.cpp hold the sections): a script of steps, one per frame, each followed by a wait.
    struct AtStep {
        int wait = 1;
        std::function<void()> run;
    };
    std::deque<AtStep> atSteps_;
    int atStepAt_ = 0;
    // A step aims at a widget that is drawn but scrolled out of its window (a small screen): at_widget names it here, at_track
    // scrolls its window to it, and the step runs again once it is shown. A second miss on the same widget is a failure.
    bool atInStep_ = false;
    bool atStepRetry_ = false;
    std::string atScrollTo_;
    std::vector<std::function<void()>> atPostFrame_;  // run once after the UI was drawn (swapchain read-back)
    Image atShotBefore_;
    std::uint64_t atAudioAfter_ = 0;
    std::size_t atAudioBase_ = 0;
    void at_build_tools_script();
    // One function per section of the second half of the autotest (ids of autotest_sections.h), called by at_build_tools_script in
    // the order of a full run. Each adds its steps to the script; a section of a group is in the file named on its line.
    void at_section_T(AtScript& at);
    void at_section_A(AtScript& at);
    void at_section_A2(AtScript& at);  // autotest_basics.cpp
    void at_section_B(AtScript& at);
    void at_section_C(AtScript& at);
    void at_section_D(AtScript& at);
    void at_section_E(AtScript& at);
    void at_section_F(AtScript& at);
    void at_section_G(AtScript& at);
    void at_section_H(AtScript& at);
    void at_section_DV(AtScript& at);  // autotest_devices.cpp: the Devices panel
    void at_section_DR(AtScript& at);  // autotest_draw_on_demand.cpp: drawing only when needed
    void at_section_EN(AtScript& at);  // autotest_language.cpp: the language chosen in Settings
    void at_section_FR(AtScript& at);  // autotest_frame.cpp: Panels, View, the field at the bottom, the settings
    void at_section_AU(AtScript& at);  // autotest_agent.cpp: an agent through editor.ui.* alone
    void at_section_PW(AtScript& at);  // autotest_project_windows.cpp
    void at_section_EX(AtScript& at);  // autotest_extensions.cpp: a project's control and action
    void at_section_PF(AtScript& at);  // autotest_tool_forms.cpp
    void at_section_EF(AtScript& at);  // autotest_file_editors.cpp: a project's own file editor
    void at_section_EY(AtScript& at);  // autotest_scene_scripts.cpp: a project's drawings in the scene
    void at_section_EZ(AtScript& at);  // autotest_project_extensions.cpp: the extensions of examples/gem-roller
    void at_section_AG(AtScript& at);  // autotest_anim_graph.cpp
    void at_section_TB(AtScript& at);  // autotest_timebar.cpp: the time bar
    void at_section_I(AtScript& at);
    void at_section_J(AtScript& at);
    void at_section_K(AtScript& at);
    void at_section_L(AtScript& at);
    void at_section_M(AtScript& at);   // autotest_editing.cpp
    void at_section_M4(AtScript& at);  // autotest_editing.cpp: several entities selected
    void at_section_M5(AtScript& at);  // autotest_editing.cpp: copy, cut and paste of entities
    void at_section_N(AtScript& at);
    void at_section_O(AtScript& at);
    void at_section_P(AtScript& at);
    void at_section_Q(AtScript& at);  // autotest_ai_runs.cpp
    void at_section_R(AtScript& at);
    void at_section_U(AtScript& at);
    void at_section_V(AtScript& at);
    void at_section_W(AtScript& at);
    bool at_extensions_looked() const;  // the Extensions page has what it reads aside, and nothing newer to read
    void at_section_X(AtScript& at);
    void at_section_Q2(AtScript& at);
    void at_section_D2(AtScript& at);  // autotest_ai_settings.cpp
    void at_section_E3(AtScript& at);
    void at_section_H2(AtScript& at);
    void at_section_S2(AtScript& at);  // autotest_ai_extensions.cpp
    void at_section_K2(AtScript& at);
    void at_section_F2(AtScript& at);
    void at_section_Y(AtScript& at);
    void at_section_Z(AtScript& at);
    void at_section_B2(AtScript& at);  // autotest_animation.cpp
    void at_section_C2(AtScript& at);
    void at_section_E2(AtScript& at);
    void at_section_E4(AtScript& at);
    void at_section_R2(AtScript& at);  // autotest_feedback.cpp
    void at_section_I2(AtScript& at);
    void at_section_I4(AtScript& at);  // autotest_m81_image.cpp
    void at_section_L3(AtScript& at);
    void at_section_J2(AtScript& at);  // autotest_image_vector.cpp
    void at_section_K3(AtScript& at);
    void at_section_M3(AtScript& at);  // autotest_sound_music.cpp
    void at_section_N3(AtScript& at);
    void at_section_M6(AtScript& at);  // autotest_m81_model.cpp: the Model panel's knobs and variants
    void at_section_M9(AtScript& at);  // autotest_m114_outline.cpp: drawing an outline in the Model panel
    void at_section_P3(AtScript& at);
    void at_section_O3(AtScript& at);  // autotest_model_particles.cpp
    void at_section_MD(AtScript& at);  // autotest_motion_debug.cpp
    void at_section_BA(AtScript& at);  // autotest_bone_attach.cpp
    void at_section_G3(AtScript& at);  // autotest_graph.cpp
    void at_section_Q3(AtScript& at);  // autotest_scene_settings.cpp
    void at_section_Q4(AtScript& at);  // autotest_graphics_settings.cpp
    void at_section_L4(AtScript& at);  // autotest_lightmap.cpp
    void at_section_T3(AtScript& at);  // autotest_terrain.cpp
    void at_section_F3(AtScript& at);  // autotest_foliage.cpp
    void at_section_TM(AtScript& at);  // autotest_tilemap.cpp
    void at_section_W2(AtScript& at);  // autotest_cells.cpp
    void at_section_R3(AtScript& at);
    void at_section_A3(AtScript& at);
    void at_section_T2(AtScript& at);  // autotest_play_review.cpp
    void at_section_S3(AtScript& at);
    void at_section_R4(AtScript& at);
    void at_section_P4(AtScript& at);  // autotest_editing.cpp
    void at_section_X2(AtScript& at);  // autotest_examples.cpp
    void at_section_X3(AtScript& at);  // autotest_wall.cpp: the My games tab
    void at_section_T4(AtScript& at);  // autotest_trust.cpp
    void at_section_U2(AtScript& at);  // autotest_timeline.cpp
    void at_section_T5(AtScript& at);  // autotest_tables.cpp: the Table panel
    void at_section_D3(AtScript& at);  // autotest_dialogue.cpp
    void at_section_U3(AtScript& at);  // autotest_fx_preview.cpp: the Inspector's UiMotion and Text reveal previews
    void at_section_SP(AtScript& at);  // autotest_spline.cpp: the spline tool
    void at_section_SB(AtScript& at);  // autotest_softbody.cpp: soft bodies (the outline tool, Create soft body)
    void at_section_WM(AtScript& at);  // autotest_world_map.cpp: the World Map section
    void at_section_L1(AtScript& at);  // autotest_level.cpp: the Level panel and its undo
    void at_section_L2(AtScript& at);  // autotest_level.cpp: the Level tool (draw, drag, clip, hollow, hidden groups)
    void at_section_L5(AtScript& at);  // autotest_level.cpp: the character guides, Check and Play from here
    void at_section_UW(AtScript& at);  // autotest_unsaved.cpp: unsaved work is never dropped without asking
    void at_section_UX(AtScript& at);  // autotest_unsaved_more.cpp: the quit dialog's halves, MCP, the start window
    void at_section_V1(AtScript& at);  // autotest_voxel.cpp: the Voxel panel's viewport tool
    void at_section_J3(AtScript& at);  // autotest_joints.cpp: the 3D joints of the viewport
    void at_section_WC(AtScript& at);  // autotest_canvas.cpp: the size handles of a WorldCanvas
    void at_section_VH(AtScript& at);  // autotest_vehicle.cpp: the Vehicle section
    void at_section_D4(AtScript& at);  // autotest_dressup.cpp: the Dress-up section
    void at_section_M7(AtScript& at);  // autotest_ai_memory.cpp
    void at_section_V2(AtScript& at);  // autotest_m88_views.cpp: View button > Viewport view
    void at_section_CM(AtScript& at);  // autotest_editor_camera.cpp: the viewport's own camera
    void at_section_M8(AtScript& at);  // autotest_m88_compare.cpp: the Model panel's view modes and Before and after
    void at_section_P5(AtScript& at);  // autotest_m81_browser.cpp
    void at_section_G2(AtScript& at);  // autotest_postfx.cpp
    void at_run_steps(int frame);
    bool capture_window(Image& img);
    // editor.ui.* (agent_ui_host.cpp): the calls of agents about the interface.
    struct AgentSide;
    std::shared_ptr<AgentSide> agent_;
    void agent_install();  // registers the commands on the engine that was just opened
    bool agent_listening() const;
    bool at_recording() const { return autotest_ || agent_listening(); }  // the panels' widgets are being noted
    bool agent_wants_scroll(const std::string& name) const;
    // The node recorded as `alias` writes over a file when pressed now, if `replaces`: the person's alone then.
    void agent_replaces(const std::string& alias, bool replaces);
    std::optional<CapabilitySet> agent_acting() const;  // the caller's set while its press is being fed
    // What is being done was asked by an agent's press: what only the person may save is refused.
    bool pressed_by_agent() const { return agentPressInTest_ || agent_acting().has_value(); }
    bool agentPressInTest_ = false;
    std::optional<CapabilitySet> heldCaps_;  // inside agent_held: that caller's set...
    std::string heldRun_;                    // ...and the chat of its run ("" = none)
    void agent_build_ui();                   // build_ui() as that caller: held to its set, noted as its run's
    // `work` as a press of the agent with `caps`, of the chat `run` ("" or a chat with no run: nothing is noted).
    void agent_held(const CapabilitySet& caps, const std::string& run, const std::function<void()>& work);
    void agent_reap();  // answers the calls given up
    // A rectangle that the canvas of `node` draws, in logical units.
    void agent_record(const std::string& name, Vec2 min, Vec2 max, bool enabled, bool shown, std::string_view node);
    void agent_record_node(const std::string& name, const std::string& nodeId);
    std::optional<CommandResult> agent_run(const std::string& name, const Json& args);
    void agent_after_frame();
    void agent_abort(const std::string& why);
    void inject_key(int type, int keyCode);
    void inject_char(unsigned codepoint);  // a typed character (sapp CHAR event): what an InputText receives
    Vec2 atMouse_{};
    Vec2 atTableAt_{}, atDetailTextAt_{};  // where the feedback table and its detail's title were before a wheel
    std::uint32_t atMods_ = 0;     // SAPP_MODIFIER_* the injected events carry (Ctrl held while the script drags)
    std::string atDeleteProject_;  // scratch project the autotest deletes through the Open project dialog
    size_t atUndoBeforeAi_ = 0;
    bool atWaitAi_ = false;
    bool atOnDemand_ = false;  // the autotest draws every turn, except in its section about drawing on demand
    bool atWatch_ = false;     // the next project the autotest opens watches its files, as a window a person opens does
    std::vector<ai::ProviderStatus> atSavedStatus_;
    std::string atQFake_, atQArgv_;  // section Q: the fake Claude Code and the file it records its argv and stdin in
    std::optional<ai::AiConfig>
        atSavedConfig_;    // the AI config while the CLI-agent check swaps in the fake Claude Code
    int atWaitCount_ = 0;  // frames a wait has held the script; 0 = a new wait (a step sets it)
    std::chrono::steady_clock::time_point atWaitStart_;  // when that wait began: waits are bounded in time, not frames
    bool at_keep_waiting();
    // A frame that never ends (a GPU read-back that waits for ever) would leave the window frozen on the user's screen: the
    // watchdog thread ends the process when the editor draws no frame for a minute (on_init starts it, only in the autotest).
    std::atomic<std::uint64_t> atHeartbeat_{0};
    std::atomic<bool> atWatchdogStop_{false};
    std::thread atWatchdog_;
    int atFrameBudget_ =
        8000;  // the autotest must be done by this frame: a safety net far above a ctest entry (about 4500 frames); a real download, in the manual check, needs more
    float atLayoutWidth_ = 0;  // section U: the width of the Hierarchy after the user's change
    int atReopenIn_ = 0;       // section U: frames on the welcome screen before the project is opened again
    std::string atReopenDir_;
    std::function<bool()> atWaitUntil_;  // holds the script (like atWaitAi_) until it returns true
    // What atWaitUntil_ waits for, in words (set next to it by a wait that wants to be honest): when atWaitSeconds_
    // run out, the autotest fails with "waited 60 s for <this>"; empty = the wait expires with only a warning in the log.
    std::string atWaitWhat_;
    int atWaitSeconds_ = 60;  // how long the wait may take; a step sets more where a slow machine needs it
    void save_screenshot_now(const std::string& path);
    // FA_EDITOR_AUTOTEST_SECTIONS (autotest_sections.h, read by run()): the sections to run, empty for all of them.
    std::set<std::string> atSections_;
    bool at_section_selected(const std::string& id) const { return atSections_.empty() || atSections_.count(id) > 0; }
    // What each section cost (autotest_result.json, and a table on stdout at the end): every frame drawn while it ran, the
    // frames the script held for a condition included, its seconds and its failed checks.
    struct AtSectionCost {
        std::string id;
        std::uint64_t frames = 0;
        double seconds = 0;
        std::size_t failures = 0;
    };
    std::vector<AtSectionCost> atCosts_;
    std::uint64_t atFramesDrawn_ = 0;  // every autotest frame (atFrame_ does not count the held ones)
    std::uint64_t atSectionFrame0_ = 0;
    std::chrono::steady_clock::time_point atSectionStart_{};
    std::size_t atSectionFailures0_ = 0;
    void at_section_begin(const std::string& id);  // ends the running section's cost record (if any) and starts id's
    Json at_section_report();  // ends the last record, prints the table, returns the records as JSON
};

// Helpers shared across panel files.
extern Editor* g_editor;
// The window title: "FactorIA <version> — <project name>", or "FactorIA <version>" with no project open (the Open or
// create a project dialog). `version` is the engine's, FA_ENGINE_VERSION: what `factoria version` prints.
std::string editor_window_title(std::string_view version, std::string_view projectName);
std::string lower_str(std::string s);
std::string home_dir();           // HOME, else USERPROFILE (Windows sets no HOME), else ""
Key engine_key(int sappKeycode);  // the engine's key of a sokol one; Key::Unknown: none
// shell_editor.cpp: the window's event as the toolkit's; none for one the toolkit does not take.
std::optional<toolui::InputEvent> to_toolkit(const sapp_event& e, double time);
// The same for the tools of the scene, which also hear a modifier key pressed or released on its own.
std::optional<toolui::InputEvent> to_scene_tools(const sapp_event& e, double time);
bool contains_ci(const std::string& hay, const std::string& needle);

// folder_picker.cpp: the system's folder dialog, opened at `start` (blocks until it closes). "" when cancelled, or
// when there is no dialog (Linux without zenity or kdialog).
std::string pick_folder(const std::string& title, const std::string& start);
// Same for one existing file of the given kinds (`filterName` "Images", `extensions` {"png", "jpg"}, no dot).
std::string pick_file(const std::string& title, const std::string& start, const std::string& filterName,
                      const std::vector<std::string>& extensions);
// The size of the system clipboard the editor asks sokol_app for: a longer text is cut by sokol, so a copy of entities that
// does not fit is refused (entity_copy).
inline constexpr std::size_t kClipboardBytes = std::size_t(1) << 20;
// The picture on the system clipboard as PNG bytes; empty when there is none (or no tool to read it on Linux, or the
// private clipboard is on). folder_picker.cpp reads the system one.
std::vector<std::uint8_t> clipboard_image_png();
std::vector<std::uint8_t> system_clipboard_image_png();
// Whether the system clipboard holds text (what Ctrl+V pastes into a text box); always true for the private clipboard.
bool clipboard_has_text();
bool system_clipboard_has_text();
// The same clipboard, as the toolkit's text fields reach it.
Clipboard& toolkit_clipboard();
// The editor's text clipboard (clipboard.cpp): the system clipboard, except under the editor autotest, which switches
// to a clipboard that lives in this process (clipboard_use_private) so that other programs cannot change what it copies
// and pastes. Every copy and paste of the editor goes through these two.
// clipboard_get_text returns a pointer valid until the next clipboard call; never null.
void clipboard_use_private(bool on);
bool clipboard_is_private();
void clipboard_set_text(const char* text);
const char* clipboard_get_text();
void maximize_window();
// Opens `dir` in the system's file manager (Finder, Explorer, xdg-open on Linux) without waiting for it. Returns "" or
// what went wrong. file_manager_name() is what the button says: "Finder", "Explorer" or "file manager".
std::string open_in_file_manager(const std::string& dir);
// Shows one file in the file manager, selected where the system can (Finder, Explorer); on Linux its folder opens.
std::string reveal_in_file_manager(const std::string& path);
// Opens a picture file in the system's viewer without waiting for it. Returns "" or what went wrong.
std::string open_picture(const std::string& path);
// Opens a file of text (a script) in the person's text editor, never running it. Returns "" or what went wrong.
std::string open_in_text_editor(const std::string& path);
const char* file_manager_name();
// Opens an https:// address in the default browser without waiting. Returns "" or what went wrong.
std::string open_url(const std::string& url);

}  // namespace fa::editor
