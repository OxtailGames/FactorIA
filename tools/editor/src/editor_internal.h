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
#include "shell.h"
#include "fa/core/asset_manifest.h"
#include "fa/tooling/assets_move.h"
#include "fa/tooling/graphics_settings.h"
#include "fa/tooling/project_trust.h"
#include "level_gen_model.h"
#include "vehicle_panel_model.h"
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
#include "quick_field.h"
#include "frame_probe.h"
#include "ai_chat.h"
#include "ai_runs.h"
#include "ai_usage.h"
#include "anim3d_ui.h"
#include "anim_graph_ui.h"
#include "anim_ui.h"
#include "foliage_ui.h"
#include "tilemap_ui.h"
#include "terrain_ui.h"
#include "table_ui.h"
#include "fx_preview.h"
#include "time_of_day_preview.h"
#include "timeline_ui.h"
#include "dialogue_ui.h"
#include "viewport_view.h"
#include "editor_tools.h"
#include "device_call.h"
#include "devices_model.h"
#include "network_model.h"
#include "export_job.h"
#include "fa/tooling/live_host.h"
#include "phone_model.h"
#include "postfx_ui.h"
#include "auto_play_job.h"
#include "play_sessions_model.h"
#include "child_command_job.h"
#include "examples_browser.h"
#include "review_loader.h"
#include "review_model.h"
#include "feedback_share_ui.h"
#include "gizmo_model.h"
#include "joint_gizmo_model.h"
#include "art_check_model.h"
#include "image_ui.h"
#include "vector_ui.h"
#include "sound_ui.h"
#include "graph_ui.h"
#include "particle_ui.h"
#include "modeler_ui.h"
#include "scene_paint.h"
#include "music_ui.h"
#include "imgui.h"
#include "imgui_stdlib.h"
#include "inspector_model.h"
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

struct AtScript;  // the autotest's script under construction (autotest_common.h)
struct AiCompareButton;  // ai_panel_view.h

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
    int pump(const std::function<std::optional<CommandResult>(const std::string&, const Json&)>& run,
             double budgetMs = 1e9);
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
    std::string text;
    int level = 0;  // 0 info, 1 warn, 2 error
    double expires = 0;
    double seconds =
        0;  // how long it stays, counted from the first frame that shows it (a long operation may come first)
    bool shown = false;
    std::string actionLabel;       // optional button in the toast (empty: none)
    std::function<void()> action;  // what the button does
    std::string actionId;          // autotest widget name of the button
};

struct TextureEntry {
    std::uint32_t image = 0, view = 0;
    int w = 0, h = 0;
    bool failed = false;
    std::int64_t mtime = 0;  // the file's time when it was read (Editor::texture_for reads it again when it changes)
    double checkedAt =
        0;  // ImGui::GetTime() of the last look at the file's time (a look costs a stat: at most twice a second)
};

// A picture of the Review window (review_panel.cpp): its texture once the reader decoded it and the UI thread uploaded it.
struct ReviewTextureSlot {
    TextureEntry tex;
    std::uint64_t usedFrame = 0;  // uiFrame_ when it was last drawn: unused for a while, it is freed
    std::string error;            // why it cannot be shown ("" = fine, or not read yet)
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

// pick.cpp: pure functions over a World (no window, renderer or ImGui), so they can be tested headless.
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
};

// The Vehicle window (vehicle_panel.cpp) and what it keeps between frames.
struct VehiclePanelState {
    std::string vehicle;   // id of the vehicle shown
    std::string followed;  // the selection the combo last followed
    Entity ownEntity = kNullEntity;
    std::shared_ptr<VehicleRecording> own;        // the recording the panel started, and stops
    std::shared_ptr<VehicleRecording> recording;  // what the graphs show: kept after Stop
    std::string recordingOf;                      // the id it is of
    float seconds = 10.0f;                        // the window of the graphs
    int wheelChannel = 0;
    int curveWheel = 0;
    std::map<std::string, VehicleEdits> edits;  // made while playing and not applied yet, by scene; never an empty one
    Json report;                                // of reportOf, in reportScene
    std::string reportOf, reportScene;
};

enum class AiAnswer : std::uint8_t;

class Editor {
public:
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
    void stop();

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
    void draw_timebar();
    bool draw_timebar_slider(float width);  // true while it is dragged
    void timebar_moved();                   // after the engine restored: selection, scene path, what to say
    void draw_timebar_popup(bool withBar);
    void draw_timebar_mark_row(const TimebarMark& mark, bool inMenu);
    void mark_finish(bool save);
    void draw_mark_popup();
    void ai_attach_session(const std::string& name, const std::string& note);  // summary + mark pictures of one session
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
    // Unsaved changes of the scene file or of a cell of a streamed world loaded for editing (Cells panel). Terrain data not written
    // yet is not counted here: has_unsaved_work() adds it.
    bool dirty() const { return dirty_ || cells_.any_dirty(); }
    // Unsaved edits (scene or cells), or a Terrain has samples, holes or splat weights not written yet (they are not in the scene file):
    // what closing, reloading and opening another scene ask about.
    void save_focused_document();  // Ctrl+S and File > Save: the focused document panel saves its file, else the scene
    // Unsaved work (unsaved.cpp): one list that the quit dialog, the project switch and has_unsaved_work() share.
    std::vector<UnsavedThing> unsaved_things();
    bool has_unsaved_work();                     // the list is not empty: closing the project would lose something
    bool save_all_unsaved(std::string* failed);  // stops at the first save that fails and names it in *failed
    void forget_all_unsaved();
    bool has_unsaved_scene();       // dirty() or has_unsaved_terrain(): what a scene reload, switch or export concerns
    bool has_unsaved_dialogue();    // the Dialogue panel's buffer has edits that are not saved
    bool has_unsaved_terrain();     // a Terrain has samples, holes or splat weights not written yet
    void forget_unsaved_terrain();  // "Discard and quit": the terrains count as written, so closing does not ask again
    bool save_unsaved_graph();
    bool save_unsaved_platform_settings();
    bool save_unsaved_graphics_settings();
    void draw_quit_ask();
    void draw_project_switch_ask();
    // Throws unsaved_changes when a command that replaces the scene would drop unsaved changes without discardUnsaved.
    bool check_scene_replace(const char* command, const Json& args);
    void undo();
    void redo();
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
    void drop_foliage_rows(const std::string& id, bool all, std::uint64_t historyId, std::uint64_t lost,
                           const std::string& why);
    size_t undo_depth() const { return undo_.size(); }
    size_t redo_depth() const { return redo_.size(); }

private:
    void step_history(bool forward);
    // One undo (forward false) or redo step of a Command entry: all of its commands or none (a failure puts the scene back).
    bool run_undo_commands(const UndoCommands& cmds, bool forward);

public:
    // ---------------------------------------------------------------- UI helpers
    void notify(const std::string& text, int level = 0);
    // A toast with a button: it stays longer and does not vanish while the mouse is over it.
    void notify_action(const std::string& text, const std::string& label, std::function<void()> action,
                       const std::string& id);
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
    void view_camera_sync();  // before the engine draws: the renderer is given the view, or none
    void view_camera_follow_scene();
    // True: the camera has the mouse. `over`: the mouse is on the picture even while a text field has the focus.
    bool view_camera_input(Renderer& r, ImVec2 imgMin, ImVec2 size, bool hovered, bool over);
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
    bool gizmo_frame(Renderer& r, ImVec2 imgMin, ImVec2 size, bool hovered);
    void gizmo_draw(ImDrawList* dl);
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
    std::vector<JointView> joint_views(Renderer& r, ImVec2 imgMin, ImVec2 size);
    bool joints_frame(Renderer& r, ImVec2 imgMin, ImVec2 size, bool hovered);
    void joints_draw(ImDrawList* dl, Renderer& r, ImVec2 imgMin, ImVec2 size);
    void joint_end_drag(bool cancel);
    // The selected WorldCanvas (viewport_canvas.cpp), called like the joints' pair: canvas_frame handles the two size
    // handles and says when the pointer is on one; canvas_draw paints the outline, and the handles only in that frame.
    bool canvas_frame(Renderer& r, ImVec2 imgMin, ImVec2 size, bool hovered);
    void canvas_draw(ImDrawList* dl, Renderer& r, ImVec2 imgMin, ImVec2 size);
    void canvas_end_drag(bool cancel);
    Vec2 image_size_of(const std::string& path);

    // ---------------------------------------------------------------- panels
    void build_ui();
    // The main menu (main_menu.cpp): build_main_menu makes the tree from the editor's state (`native`: for the system menu bar of
    // macOS: no Quit in File, an Export menu instead of the bar's click item, no version text), draw_main_menu shows it.
    menu::MainMenu build_main_menu(bool native);
    void draw_main_menu();
    std::unique_ptr<NativeMenu> nativeMenu_;  // the macOS system menu bar; null = the ImGui bar draws the menu
    bool nativeMenuChecked_ = false;          // nativeMenu_ is made on the first frame
    // The frame (shell.h, shell_editor.cpp): the toolbar, the dock with the panels and the status line. Made with the
    // first frame of an open project, dropped when it closes.
    std::unique_ptr<Shell> shell_;
    BarText barText_;                               // what the frame's bars say, made again when it changes
    std::optional<ShellPrefs> savedPrefs_;          // the switches the layout store was last given
    std::array<bool*, kShellPanels> panel_flags();  // the show* flags, in the order of shell_panels()
    void build_shell();
    void save_shell();
    void drop_shell();  // writes the layout file and lets go of the frame (before the painter goes)
    void panel_closed(std::size_t panel);
    void declare_toolbar();
    ToolbarState toolbar_;         // the Panels button's list (frame_toolbar.h)
    InterfaceSettings interface_;  // theme, scale, names, motion; the two other switches are the members below
    // The theme and the scale are the person's (interface_settings.h): the file, what it holds now, reading it.
    std::filesystem::path person_settings_file() const;
    void read_person_interface(std::vector<std::string>& warnings);
    std::pair<ThemeChoice, double> savedPerson_{InterfaceSettings{}.theme, InterfaceSettings{}.scale};
    bool showInterface_ = false;  // the dialog of those settings is open
    void apply_interface();
    void declare_interface_dialog();
    void open_interface_settings() { showInterface_ = true, wake_in(0.0, "panels"); }
    // ---- The field at the bottom (quick_field_editor.cpp)
    std::vector<toolui::menus::Item> quick_actions();
    std::vector<QuickFixed> quick_fixed();
    QuickFieldHost quick_host();
    void quick_pick(const QuickPick& pick);
    // The text field of a panel that had the keyboard when the field at the bottom took it: Escape there gives it back,
    // with its text and caret (shell_editor.cpp).
    void note_panel_field();
    void return_panel_field();
    void carry_panel_drag();  // shell_editor.cpp: what the toolkit drags, offered to ImGui's targets
    std::optional<toolui::PanelPayload> panelDrag_;
    ImGuiID panelField_ = 0;
    bool panelFieldNumber_ = false;  // it is a number's box, opened to be typed in
    int panelFieldReturning_ = 0;    // frames until it has the keyboard again: its keys act on nothing else meanwhile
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
    std::array<std::string, 3> viewIds_;   // the nodes of the row's camera, place and View buttons
    void open_panel(std::string_view id);  // opens it or brings it to the front
    // Play takes the whole window (the Play menu's switch): the scene and, over it, Pause and Stop.
    bool full_play() const { return shell_ && playFullWindow_ && play_ != PlayState::Edit; }
    void declare_play_overlay();
    void validate_now();     // File > Validate Project
    void take_screenshot();  // File > Save Screenshot
    void declare_status_bar();
    void draw_timebar_window();
    bool route_event(const sapp_event& e);  // true: the ImGui side got it (and the running game may too)
    bool begin_panel(const char* id, const char* title, ImGuiWindowFlags flags = 0) {
        if (!shell_) return ImGui::Begin(title, nullptr, flags);
        return shell_->begin_panel(id, title, flags);
    }
    void at_track_node(const std::string& name, const std::string& nodeId);  // at_track() of a toolkit node
    // Back to the welcome screen (no project): the UI and the engine are torn down on the next frame like in open_project.
    void close_project() { pendingWelcome_ = true; }
    void draw_viewport();
    // The Log (log_editor.cpp, log_panel.cpp).
    class LogPanel& log_panel();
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
    void draw_ai_roles_tab(const ai::AiConfig& cfg, const std::vector<ai::ProviderStatus>& status);
    std::string ai_roles_summary();  // the current roles, one per line (tooltip of the AI menu's Roles...)
    // AI settings window (ai_settings.cpp; AI > AI Settings... and AI > Roles...): a Roles tab (the provider and model of each role),
    // and an Assets tab: where each kind of asset is made (provider, model, voice, API key) and which websites the AI looks at. Save goes through
    // ai::save_asset_settings: only "assets", "assetSources" and the provider fields these need change in the user's ai.json.
    void open_ai_settings(bool rolesTab = false);  // rolesTab: show the Roles tab (else the tab the window had)
    void draw_ai_settings_window();
    // Memory window (ai_memory_panel.cpp, ai_memory_model.h; AI > Memory...): the project memory the AI keeps (.factoria/ai/memory.json)
    // by kind, a search box, an entry edited in place, deleted after a question, added, a Tidy button that shows the dry run before it
    // applies, the recently removed ones with Restore, and links as chips that jump to the entry. Every change is an ai.memory* command.
    void open_ai_memory();
    void draw_ai_memory_window();
    void
    reset_ai_memory_state();  // project switch and quit: stops a Tidy that is running and forgets the window's state
    // Fills the draft from `cfg`. keepAssets / keepTools: carry that tab's unsaved edits over (a Save on the other tab).
    // `cfg` is the user's config (ai.json as loaded): the tool servers, extensions and providers come from it; the asset routes and
    // sites come from the open project's resolved config when a project is open (ai_window_config).
    void ai_settings_load(const ai::AiConfig& cfg, bool keepAssets = false, bool keepTools = false);
    Result<ai::AssetSettings> ai_settings_build(const ai::AiConfig& cfg) const;
    bool ai_settings_dirty(const ai::AiConfig& cfg) const;
    // The AI settings of the open project (ai_project_ui.cpp; docs/ai-providers/AI_PROVIDERS_AGENT.md "The AI settings window", docs/AI_PROVIDERS.md "Per project"): with a
    // project open the window edits <project>/.factoria/ai/settings.json (ai::resolve_ai_config_over says where each value comes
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
        // Two confirmations (draw_ai_project_popups). The Save and Delete buttons live in child windows, so they only raise a request
        // here and the banner, at the window's own ID level, opens the popup.
        bool replaceAsk =
            false;  // open "Replace the project's AI settings file?": a Save would replace the file the user ignored
        bool replaceOk = false;     // the user confirmed: the next ai_project_save may replace it (and clears this)
        std::uint64_t okFrame = 0;  // the UI frame of that confirmation: it counts for the rest of that frame only
        std::string askFrom,
            retryFrom;           // which Save asked ("roles", "assets"), and which one the confirmation presses again
        bool deleteAsk = false;  // open "Delete the project's AI settings file?"
    } aiProj_;
    std::atomic<bool> aiProjStale_{true};  // the next ai_project_refresh() resolves again
    void
    ai_project_invalidate();  // ANY thread: drop every cache of the project's resolution (a save, reset, accept, ai.json change, project switch)
    const AiProjectUi&
    ai_project_refresh();  // main thread: the resolution of the open project (again when stale or older than a second)
    ai::AiConfig ai_user_config();  // ai.json as the editor holds it (the engine's defaults when it was not read yet)
    ai::AiConfig
    ai_window_config();  // what the AI settings window edits: the project's resolved config with a project open, else ai.json's
    bool ai_project_open() const { return !projectDir_.empty(); }
    bool
    ai_project_locked();  // a file that waits for Accept / Ignore, or one that cannot be read: nothing is saved or reset until then
    void
    draw_ai_project_banner();  // the top of the window: where the values are edited, what waits for Accept, the file's problems
    void ai_project_accept();
    // Before a Save replaces the project's ignored file: its copy (settings.replaced.json), or the error that says Save must be confirmed or
    // the copy could not be made. Nothing to do (ok) when no ignored file would be replaced. Called before anything else is written.
    Result<void> ai_project_keep_replaced_copy();
    Result<void>
    ai_project_save(const Json& overrides);  // save_project_settings(..., recordTrust=true): what the user chose here
    // Save over a file the user ignored (it came with the project and was never accepted) replaces it: first ask. True = go ahead; false =
    // the popup was requested (`from` is the Save that asked; ai_project_save_retry(from) is true on the frame after the confirmation).
    bool ai_project_replace_allowed(const char* from);
    bool ai_project_save_retry(const char* from);
    void ai_project_delete_file();  // removes the project's file and forgets its trust record (after the popup)
    void draw_ai_project_popups();  // the two confirmations, at the level of the window that draws the banner
    Result<void> ai_project_reset(const std::string& pointer);
    Result<void> ai_project_after_defaults(
        const ai::AiConfig& wanted);  // after Save as my defaults: the project's file keeps only what still differs
    Result<void> ai_user_config_reload();  // load ai.json again into aiConfig_ (and drop the caches)
    // ai.settings.set (run by an AI agent or an MCP client) wrote the user's ai.json (aiUserFileChanged_) or the
    // project's file (aiProjectFileChanged_) behind the windows' back. The callbacks run on the calling thread: they drop the caches
    // and raise the flag, and this (main thread, once per frame) does the rest: reload ai.json, detect the providers again (the key
    // and program checks) and reload the AI settings window's Roles edits and draft, keeping the rows the person had changed.
    std::atomic<bool> aiUserFileChanged_{false}, aiProjectFileChanged_{false};
    void ai_settings_changed_elsewhere();
    std::string ai_project_settings_path() const;
    void draw_feedback_panel();
    void draw_feedback_add_window();  // the Add feedback modal of the panel
    // Feedback sharing (feedback_share_ui.cpp; docs/EDITOR.md, "Sharing feedback"). share_choose_mode is the only place that sets the
    // sharing mode, reached by a click in the consent dialog or Feedback Settings and by nothing else: no command, MCP tool or script.
    void feedback_share_tick();  // once per frame: the threads' results, then (each second) consent, queue, ask, flush
    void draw_share_consent();   // the modal that asks while the mode is unset
    void draw_send_window();  // the Send feedback modal: every entry that would be sent, with its text and a checkbox
    void draw_share_settings_window();  // File > Feedback Settings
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
    void draw_feedback_share_cell(const Json& entry, const char* track = nullptr);  // the panel table's share column
    ShareUi share_;
    std::shared_ptr<ShareAutotestNet> atShareNet_;
    std::unique_ptr<ScopedShareEnv>
        atShareEnv_;  // the autotest: a fake transport and a config folder of its own, no network
    // Post-processing panel (postfx_panel.cpp; Panels > Post-processing): the stack a camera draws in the order the effects run, with
    // each effect's switch, fields, the source of each value (the camera's own PostProcess, a volume),
    // and what this renderer draws (render.supports); edits and the preset buttons are postprocess.set / postprocess.apply_preset
    // calls through edit_command (one undo step each) on the camera's own PostProcess or on a volume; the A/B checkbox switches
    // the renderer's stack off without touching the data (Renderer::set_post_bypass). The autotest drives postfx_edit / postfx_preset.
    void draw_postfx_panel();
    void postfx_release();  // the panel closed: the A/B switch goes back to "stack on"
    // postprocess.set on the edit target; false (and postFx_.error) when refused; ownStep: never merged with the edit
    // before (a click, not a drag); entry: the customPasses index being edited, part of the undo key (a drag on one
    // pass never merges into another's)
    bool postfx_edit(const Json& fields, bool ownStep = false, int entry = -1);
    bool postfx_preset(const std::string& name);  // postprocess.apply_preset on the edit target
    // The "Custom passes" section of the panel: the edit target's PostProcess.customPasses (`list`) with add, enable,
    // reorder, remove, position, material and param edits; each one is a postprocess.set of the whole array
    // (postfx_custom.h), one undo step. `resolved`: the stack the camera draws (how many passes volumes add, what the
    // renderer could not parse).
    void draw_postfx_custom(const Json& list, const Json& resolved);
    std::string
    postfx_target_id();  // the entity an edit goes to: the chosen volume, else the camera (the main one when none chosen)
    PostFxUi postFx_;
    bool showPostFx_ = false;
    // Animation panel (anim_panel.cpp; Panels > Animation): the clips of the selected entity's Animator as a dopesheet and a curve
    // view, a time ruler to scrub, event markers, record mode and the onion skin. Every edit of a clip is an anim.* command through
    // anim_edit(), so the Console and the AI see the same calls; a clip file is not part of the scene, so its undo steps are
    // entries of the same stack (`{"$clip": {path, clip}}`: the arguments of anim.restore) and undo() / redo() run them.
    void draw_animation_panel();
    void draw_anim_toolbar(const std::shared_ptr<const ClipAsset>& clip, const std::string& path);
    void draw_anim_time_area(const std::shared_ptr<const ClipAsset>& clip, const std::string& path);
    void draw_anim_curves(const std::shared_ptr<const ClipAsset>& clip, const std::string& path, ImVec2 origin,
                          ImVec2 size);
    void anim_key_menu(const std::shared_ptr<const ClipAsset>& clip, const std::string& path);
    void anim_event_popups(const std::string& path);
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
    void draw_anim_generate();  // the "Generate a clip" section: anim2d.generate for a rig prefab (anim_generate.cpp)
    bool anim_generate_clip(std::string* error = nullptr);
    bool anim_record_edit(const std::string& key, const Json& args, CommandResult& out, std::string* error);
    void anim_cancel_step();  // Esc during a recorded gizmo drag: the key it wrote goes away
    void anim_update_onion(Renderer& r);
    void anim_draw_onion(ImDrawList* dl, Renderer& r);
    void anim_draw_record_frame(ImDrawList* dl, ImVec2 imgMin, ImVec2 size);
    double anim_x_to_time(float x) const { return anim_.viewStart + double(x - anim_.timeX0) / double(anim_.pps); }
    float anim_time_to_x(double t) const { return anim_.timeX0 + float((t - anim_.viewStart) * double(anim_.pps)); }
    bool anim_recording() const { return anim_.recording && showAnimation_; }
    AnimUi anim_;
    // Timeline panel (timeline_panel.cpp; Panels > Timeline): the *.timeline.json of the selected entity's Timeline component, or one
    // opened by hand, as a ruler, one row per track and an inspector. Every edit is a timeline.* command run by timeline_edit(), so the
    // Console and the AI see the same calls; a timeline file is not part of the scene, so its undo steps are entries of the editor's own
    // stack ({"$timeline": timeline.restore arguments}). Scrubbing writes the sampled values into the world WITHOUT marking it
    // changed and timeline_unpose() puts the rest values back (before a save, a scene edit, Play, closing the panel).
    void draw_timeline_panel();
    void draw_timeline_toolbar();
    void draw_timeline_tracks();
    void draw_timeline_bottom();
    void draw_timeline_inspector();
    void draw_timeline_check();
    bool open_timeline_document(const std::string& rel);  // *.timeline.json; false and a toast on failure
    void timeline_switch(const std::string& rel, bool pinned);
    void timeline_refresh_file();
    void timeline_reload();
    Entity timeline_root();  // the entity whose Timeline plays the open file ("" entities of its tracks are this one)
    bool timeline_edit(const std::string& key, const std::vector<ModelCall>& calls, std::string* error = nullptr);
    void timeline_apply_undo(const Json& entry, bool forward);  // an undo / redo step of a timeline file
    void timeline_set_playhead(double t);
    void timeline_pose();    // writes the sampled values into the world (edit mode, no dirty mark)
    void timeline_unpose();  // puts the rest values back
    void timeline_audio_step(double from, double dt,
                             bool loop);                     // the sounds and music of one Play step of the preview
    void timeline_stop_audio(bool letSoundsFinish = false);  // silences the preview (Stop, a scrub, closing the panel)
    void timeline_close();                                   // the panel was closed: no preview, no pose, no sound
    void timeline_run_check();
    void timeline_select_issue(const TimelineUi::Issue& issue);
    void timeline_draw_overlay(ImDrawList* dl, ImVec2 imgMin,
                               ImVec2 size);  // cards and fades at the playhead, over the viewport
    double timeline_x_to_time(float x) const {
        return timeline_.viewStart + double(x - timeline_.timeX0) / double(timeline_.pps);
    }
    float timeline_time_to_x(double t) const {
        return timeline_.timeX0 + float((t - timeline_.viewStart) * double(timeline_.pps));
    }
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

    // Dialogue panel (dialogue_panel.cpp; Panels > Dialogue): the text of one *.dialogue file with the colours of its syntax, the problems
    // of the parser and checker under the lines, the nodes and the issues in a side column. Typing edits a buffer (dialogue_model.h);
    // Save and Fix ids are dialogue.* commands run by dialogue_edit(), whose `undo` is a step of the editor's own stack
    // ({"$dialogue": dialogue.restore arguments}). A dialogue file is not part of the scene.
    void draw_dialogue_panel();
    void draw_dialogue_toolbar();
    void draw_dialogue_text(ImVec2 size);
    void draw_dialogue_side(ImVec2 size);
    void draw_dialogue_status();
    bool open_dialogue_document(
        const std::string& rel);  // *.dialogue; shows the panel, asks first when the open file has edits
    void dialogue_request_open(const std::string& rel);
    bool dialogue_load(const std::string& rel);
    void dialogue_take_disk();
    void dialogue_poll();
    void dialogue_sync(const std::string& raw);
    bool dialogue_edit(const std::string& key, const std::vector<ModelCall>& calls, std::string* error = nullptr,
                       int* done = nullptr);
    bool dialogue_save(bool writeIds);
    void dialogue_fix_ids();
    bool dialogue_new(const std::string& name, const std::string& speakers);
    void dialogue_apply_undo(const Json& entry, bool forward);  // an undo / redo step of a dialogue file
    void dialogue_jump(int line, int column);  // the cursor goes to a 1-based line and character column
    // The flow graph and "Play from this node" (dialogue_graph_panel.cpp): a second view of the same buffer and a preview pane under it.
    void draw_dialogue_graph(ImVec2 size);
    void draw_dialogue_preview(ImVec2 size);
    void dialogue_graph_sync();  // links, boxes and places again when the buffer was parsed again (not every frame)
    void dialogue_graph_save_pins();  // writes the places the user dragged to the sidecar (.factoria/dialogue-layout/)
    void dialogue_select_node(int node);  // a click on a box: the cursor goes to the node's header, its box is lit
    void
    dialogue_play(const std::string& node);  // "" = the start node; plays the buffer as it is now in the preview pane
    DialogueUi dialogue_;
    bool lastEditRecorded_ = false;  // the last edit_command wrote a clip key instead of a field
    // Table panel (table_panel.cpp; Panels > Table, a double click on a *.table.json in the Project panel): a data table (docs/DATA_TABLES.md)
    // as a grid with one typed editor per column, errors at the cell, filter, sort, bulk edit, CSV, and the files that use it. The
    // model (table_model.h) holds no ImGui. Every edit is a data.* command run by table_edit(), so the Console and the AI see the same
    // calls; a table file is not part of the scene, so its undo steps are entries of the editor's own stack ({"$table": data.restore
    // arguments}).
    struct TableWidgetOut {
        bool changed = false, committed = false, reverted = false;
    };
    void draw_table_panel();
    void draw_table_toolbar();
    void draw_table_grid(float height);
    void draw_table_cell(int row, int column);
    void draw_table_side();
    void draw_table_column_menu(int column);
    void draw_table_popups();
    TableWidgetOut table_value_widget(const TableValueSpec& spec, bool localized, Json& value,
                                      const std::string& localKey,
                                      float width = 0.0f);  // width 0: the rest of the cell
    const std::vector<std::string>& table_row_ids(const std::string& table);
    bool open_table_document(const std::string& rel);  // *.table.json; false and a toast on failure
    void table_switch(const std::string& rel);
    void table_reload(bool force = false);
    void table_read_values();  // data.check and the computed columns of the document just read
    bool table_edit(const std::string& key, const std::string& command, const Json& args, std::string* error = nullptr);
    void table_apply_undo(const Json& entry, bool forward);  // an undo / redo step of a table file
    void table_start_used_by();
    // The drawing code never runs a command (it would read the file again under the frame's own references): it queues the edit, and
    // draw_table_panel runs one queued edit per frame once everything is drawn.
    void table_queue(const std::string& key, const std::string& command, const Json& args,
                     std::function<void()> onOk = {}, const std::string& closePopup = std::string(),
                     bool closeList = false);
    void table_run_pending();
    // ends the Used by scan before an edit writes a file (Windows cannot replace a file that is open); false: still reading
    bool stop_used_by_scan();
    void table_validate_edit_state();
    bool table_has_command(const char* name) const;
    TableUi table_;
    // Animation panel, 3D mode (anim3d_panel.cpp; the "3D bone clips" button of the Animation panel, or a double click on a 3D *.anim.json in the Project
    // panel): a factoria.anim3d/1 clip of a rigged model as a dopesheet, a viewport that shows the skinned model posed by the playhead, a bone list, the
    // bone tools (a rotation gizmo, IK handles, mirror pose) and the generators. The rules are in anim3d_model.h: every edit is the anim3d.* / ik3d.key
    // call an AI would make, and its undo is an entry of the editor's stack (`{"$clip3d": {path, clip}}`: the arguments of anim3d.restore).
    bool draw_animation_mode_row();  // the 2D | 3D switch; true when the 3D mode is on
    // The "Motion matching" section of the Animation panel and the two paths of the viewport (motion_debug.cpp): what anim3d.motion_debug says about the
    // selected entity's MotionMatcher, read once per frame. `collapsedInEdit`: the section starts closed while the game is stopped (the 3D clip editor needs the room).
    void draw_motion_debug_section(bool collapsedInEdit);
    void draw_motion_debug_overlay(ImDrawList* dl, Vec3 eye, Vec3 forward,
                                   const std::function<ImVec2(Vec3)>& project_world);
    bool refresh_motion_debug(
        Entity sel);               // false when `sel` has no MotionMatcher; else motionDebug_ is this frame's answer
    bool showMotionDebug_ = true;  // the viewport paths (the checkbox of the section)
    Json motionDebug_;
    int motionDebugFrame_ = -1;
    bool motionDebugWasPlaying_ =
        false;  // the game played when the section was last drawn (it opens on Play, closes on Stop)
    bool motionDebugOpen_ = false;  // the section was open the last time it was drawn (the autotest reads it)
    Entity motionDebugEntity_;
    void
    anim3d_prepare_window();  // before Begin: the first time the 3D mode shows, the panel leaves its dock and grows
    void draw_animation_panel_3d();
    void draw_anim3d_sheets();  // the filmstrip and the weights picture, in their own window
    void anim3d_toolbar();
    void anim3d_bone_list();
    void anim3d_viewport();
    void anim3d_dopesheet();
    void anim3d_inspector();
    Entity
    anim3d_spring_entity();  // the selected entity, or the nearest parent, that has a SpringBones (null when none)
    // The morph target names of the selected entity, or of the nearest parent, that has a MorphWeights (empty when none): the Shapes group lists them.
    std::vector<std::string> anim3d_morph_names();
    Entity anim3d_morph_entity();  // that entity (null when none)
    // The Shapes slider: sets the weight of `target` on the picked entity's MorphWeights, so the scene viewport shows it. An undoable
    // scene edit in Edit mode (the component is part of the scene); nothing in Play.
    void anim3d_preview_shape(const std::string& target, float value);
    void anim3d_scan_lists();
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
    Vec2 anim3d_time_point(double t) const;  // the ruler at time t (the autotest scrubs by it)
    Anim3DUi anim3d_;
    // The "Graph" tab of the Animation panel (anim_graph_panel.cpp).
    friend class AnimGraphPanel;
    AnimGraphPanel& anim_graph_panel();
    bool open_anim_graph(const std::string& graph, const std::string& entity, const std::string& live = "");
    void anim_graph_apply_undo(const Json& entry, bool forward);
    std::unique_ptr<AnimGraphPanel> animGraph_;
    // Image panel (image_panel.cpp, image_canvas.cpp; Panels > Image, or a double click on a *.image.json in the Project panel): the layered
    // image document as a canvas with brushes, selections and a transform, a layer list with an inspector, adjustments and effects, a
    // palette bar and a frame strip. The rules are in image_model.h: every edit it keeps is an image.* command, so the Console and the
    // AI make the same calls, and its undo steps are entries of the same stack as the scene's (`{"$image": {"step": id}}`).
    ImageModel& image_ensure_model();  // makes the panel's model on first use
    void draw_image_panel();
    void draw_image_toolbar(ImageModel& m);
    void draw_image_tools(ImageModel& m);
    void draw_image_options(ImageModel& m);
    void draw_image_light_row(ImageModel& m);  // the "Light" preview toggle and its settings (image_panel.cpp)
    void draw_image_canvas(ImageModel& m, ImVec2 size);
    void draw_image_palette(ImageModel& m);
    void draw_image_frames(ImageModel& m);
    void draw_image_side(ImageModel& m);
    void draw_image_terrain(ImageModel& m);  // terrain paint preview of a tileset document (image_canvas.cpp)
    void draw_image_layers(ImageModel& m);
    void draw_image_provider(ImageModel& m);  // Inpaint selection... / Generate layer... (image_provider_panel.cpp)
    void image_provider_refresh();
    void image_provider_start(ImageModel& m);
    void image_provider_estimate(ImageModel& m);
    void image_provider_estimate_poll(ImageModel& m);
    void image_provider_poll(ImageModel& m);
    void draw_image_layer_inspector(ImageModel& m);
    void draw_image_operations(ImageModel& m, const ImageLayer& layer, bool effect);
    void image_canvas_input(ImageModel& m, bool hovered, bool editable);
    void image_draw_selection(ImageModel& m, ImDrawList* dl);
    void image_draw_transform(ImageModel& m, ImDrawList* dl, bool editable);
    void image_update_textures(ImageModel& m);
    void image_fit();
    ImVec2 image_to_screen(float x, float y) const;
    ImVec2 image_from_screen(ImVec2 p) const;
    bool open_image_document(
        const std::string& rel);  // opens (or switches to) the document in the panel; false and a toast on failure
    void image_edited(
        const ImageEditOutcome& out);  // after an edit: the undo entry, the Project panel, a toast for an error
    void image_apply_undo(const Json& entry, bool forward);
    void image_collect_steps();  // drops the undo steps no stack entry points to
    void image_close_document();
    void image_release_textures();
    void image_save();
    Vec2 image_screen_pos(float x, float y) const {
        auto p = image_to_screen(x, y);
        return Vec2{p.x, p.y};
    }  // the autotest drives the canvas
    ImageUi image_;
    bool showImage_ = false;
    // Art check window (art_check_panel.cpp; the "Check art" button of the Image panel and the Project panel's file menu): the rules of
    // assets.check_art for one picture, a button for every rule that has a fix. The rules are in art_check_model.h.
    void open_art_check(const std::string& picture);  // shows the window and checks `picture` (project-relative)
    void draw_art_check_window();
    void
    draw_image_art_actions(ImageModel& m);  // the Image panel's "Art" section: grid, pixel art, clean edges, Check art
    ArtCheckUi artCheck_;
    // Vector panel (vector_panel.cpp, vector_canvas.cpp; Panels > Vector, or a double click on a *.svg in the Project panel): an SVG as a
    // canvas with a pen, node editing, shape tools and boolean buttons, a layer list (the groups and elements of the SVG) and an
    // inspector. The rules are in vector_model.h: every edit it keeps is a vector.* command, so the Console and an AI make the same
    // edit, and each edit is ONE entry of the editor's undo stack. The svg layers of an image document open here too.
    VectorModel& vector_ensure_model();  // makes the panel's model on first use
    void draw_vector_panel();
    void draw_vector_toolbar(VectorModel& m);
    void draw_vector_tools(VectorModel& m);
    void draw_vector_actions(VectorModel& m);
    void draw_vector_canvas(VectorModel& m, ImVec2 size);
    void draw_vector_side(VectorModel& m);
    void draw_vector_layers(VectorModel& m);
    void draw_vector_inspector(VectorModel& m);
    void draw_vector_shape_params(VectorModel& m, const VecItem& item);
    void vector_canvas_input(VectorModel& m, bool hovered, bool editable);
    void vector_draw_overlay(VectorModel& m, ImDrawList* dl);
    void vector_update_texture(VectorModel& m);
    void vector_fit();
    ImVec2 vector_to_screen(VecPoint p) const;
    VecPoint vector_from_screen(ImVec2 p) const;
    bool open_vector_document(const std::string& rel);  // a *.svg file; false and a toast on failure
    bool open_vector_layer(const std::string& documentRel,
                           const std::string& layer);  // an svg layer of an image document
    void vector_edited(const VectorEditOutcome& out);  // after an edit: the undo entry, a toast for an error
    void vector_apply_undo(const Json& entry, bool forward);
    void vector_collect_steps();  // drops the undo steps no stack entry points to
    void vector_close_document();
    void vector_release_textures();
    void vector_save();
    Vec2 vector_screen_pos(double x, double y) const {
        auto p = vector_to_screen(VecPoint{x, y});
        return Vec2{p.x, p.y};
    }  // the autotest drives the canvas
    VectorUi vector_;
    bool showVector_ = false;
    // Sound panel (sound_panel.cpp; Panels > Sound, or a double click on a *.sfx.json, *.audio.json, .wav or .ogg in the Project panel): a sound
    // patch, an audio document or a plain sound file as a waveform and spectrogram with measurements, macro knobs, an inspector, the step chain
    // of a document with draggable loop points, variants and an A/B at the same loudness. The rules are in sound_model.h: every edit it keeps
    // is a command call (sfx.tweak, sfx.edit, audio.edit, ...), so the Console and an AI make the same edit.
    SoundModel& sound_ensure_model();  // makes the panel's model and player on first use
    void draw_sound_panel();
    void draw_sound_toolbar(SoundModel& m);
    void draw_sound_transport(SoundModel& m);
    void draw_sound_wave(SoundModel& m);
    void draw_sound_spectrogram(const SoundRender& r);
    void draw_sound_measures(SoundModel& m);
    void draw_sound_macros(SoundModel& m);
    void draw_sound_fields(SoundModel& m, const std::string& pointer, bool top);
    void draw_sound_json_field(SoundModel& m, const SoundField& f, float width);
    void draw_sound_chain(SoundModel& m);
    void draw_sound_step_fields(SoundModel& m, const SoundChainStep& s);
    void draw_sound_ab(SoundModel& m);
    void draw_sound_variants(SoundModel& m);
    void draw_sound_presets(SoundModel& m);
    void sound_play_clip(SoundRenderPtr clip, double gainDb, int heard, const std::string& name);
    void sound_toggle_play();
    void sound_play_slot(int which);  // 1 = A, 2 = B
    bool
    open_sound_document(const std::string& rel);  // *.sfx.json, *.audio.json, .wav, .ogg; false and a toast on failure
    void sound_edited(const SoundEditOutcome& out);  // after an edit: the undo entry, a toast for an error
    void sound_apply_undo(const Json& entry, bool forward);
    void sound_collect_steps();  // drops the undo steps no stack entry points to
    void sound_close_document();
    void sound_release_textures();
    void sound_save();
    Vec2 sound_screen_pos(double seconds, double yFraction) const;  // the autotest drives the waveform
    SoundUi sound_;
    bool showSound_ = false;
    // Particle panel (particle_panel.cpp; Panels > Particles, or a double click on a *.vfx.json in the Project panel): an effect document played
    // by the engine's own timeline (update_vfx and one ParticleSim per emitter, ParticlePreview) with a time scrubber, a parts list and an
    // inspector built from the emitter's reflected fields, with gradient and curve editors. The rules are in particle_model.h: every edit it
    // keeps is a vfx.edit call, so the Console and an AI make the same edit.
    ParticleModel& particle_ensure_model();  // makes the panel's model and preview on first use
    void draw_particle_panel();
    void draw_particle_toolbar(ParticleModel& m);
    void draw_particle_canvas(ParticleModel& m);
    void draw_particle_timeline(ParticleModel& m);
    void draw_particle_parts(ParticleModel& m);
    void draw_particle_inspector(ParticleModel& m);
    void draw_particle_object_fields(ParticleModel& m, const std::string& base, const TypeInfo& type, const Json& patch,
                                     bool essentialsOnly);
    bool draw_particle_row(ParticleModel& m, const std::string& key, const FieldInfo& f, const std::string& pointer,
                           const Json& cur, bool present);
    bool draw_particle_curve_field(ParticleModel& m, const std::string& pointer, const std::string& label,
                                   const Json& cur, float lo, float hi);
    bool draw_particle_gradient_field(ParticleModel& m, const std::string& pointer, const std::string& label,
                                      const Json& cur);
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

    // Graph panel (graph_panel.cpp; Panels > Graph, or a double click on a *.material.json with a graph in the Project
    // panel): the node-graph editor of a material, with a canvas, a node palette, an inspector for the constants, the
    // checker's problems and a live preview. The rules are in graph_model.h: every edit is one undo step ({"$graph":
    // {"step": id}} entries), and Save is material.graph.generate.
    GraphModel&
    graph_ensure_model();  // makes the panel's model and preview on first use (and again for another project)
    void draw_graph_panel();
    void draw_graph_toolbar(GraphModel& m);
    void
    draw_graph_questions(GraphModel& m);  // the modal questions: overwrite a hand-edited snippet, drop unsaved changes
    void draw_graph_canvas(GraphModel& m);
    void draw_graph_palette(GraphModel& m);
    void draw_graph_side(GraphModel& m);
    void draw_graph_params(
        GraphModel& m);  // the params of the material: sliders that change the preview only, and "Set as default"
    void draw_graph_node_inspector(GraphModel& m, const std::string& id);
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
    void graph_save(bool force, bool overwriteExternal = false);
    void graph_reset_entry_ui();  // graph_panel.cpp: the params/textures forms of the document that was open
    void graph_close_document();
    void graph_release_textures();
    void
    graph_pre_frame();  // before ui::new_frame: the preview's compile result and its capture (they commit the GPU frame)
    Vec2 graph_screen_pos(float graphX, float graphY) const;  // the autotest drives the canvas
    Vec2 graph_node_screen(const std::string& id, const std::string& port = "", bool output = false) const;
    GraphUi graph_;
    bool showGraph_ = false;

    // Scene settings panel (scene_settings_panel.cpp; Panels > Scene settings): the SceneSettings of the open scene (sky,
    // fog, ambient light, gravity, music, colour space) drawn from the reflection, a sky material's params typed by
    // material.info (draw_material_params). Every edit is scene.set_component {component: "SceneSettings"} with no id
    // through edit_command (one undo step); the rules are in scene_settings_model.h. The autotest drives
    // scene_settings_edit / scene_settings_reset, the panel's own paths.
    void draw_scene_settings_panel();
    bool scene_settings_edit(const std::string& field, const Json& value, bool merge = false,
                             std::string* error = nullptr);
    bool scene_settings_reset(const std::string& field, std::string* error = nullptr);
    bool showSceneSettings_ = false;
    // The "Time of day" section of that panel (time_of_day_preview.h, scene_settings_panel.cpp): an hour slider, a "play the day"
    // toggle and "Set as start time", for a scene with a TimeOfDay. Previewing poses the sun, moon, sky, ambient light, fog and 2D tint
    // of the world WITHOUT marking the scene changed; tod_unpose() puts the authored values back (before a save, a scene edit, an
    // undo, the snapshot of a step, cells being saved) and the section poses again, tod_close() ends the preview (Play, closing the
    // section or the panel, another project). The commands editor.timeofday.preview {time} and editor.timeofday.stop do the same.
    struct TimeOfDayUi {
        bool active = false;  // a preview is on (the world holds the pose, or tod_unpose() took it away for a moment)
        bool play = false;    // "play the day": the hour advances every frame
        bool dirtyPose = false;        // the pose must be written again
        double hour = 12.0;            // the previewed hour
        float speed = 1.0f;            // game hours per real second while playing
        std::uint64_t generation = 0;  // World::scene_generation() the preview started in: another scene ends it
    };
    void draw_time_of_day_section();
    bool
    tod_preview(double hour,
                std::string* error = nullptr);  // starts or moves the preview (Edit mode, a TimeOfDay in the scene)
    void tod_unpose();                          // puts the authored values back for a moment (the preview goes on)
    void tod_close();                           // ends the preview: authored values back, no playing
    bool tod_set_start_time(std::string* error = nullptr);  // TimeOfDay.time = the previewed hour, one undo step
    TimeOfDayUi todUi_;
    TimeOfDayPreview todPreview_;

    // Graphics settings window (graphics_settings_panel.cpp; Panels > Graphics): the project's render.graphicsPreset,
    // render.upscaler {mode, quality, sharpness}, render.dynamicResolution, render.latency {mode, boost} and render.frameGeneration {mode, minBaseFps} in factoria.json, a working copy with Save and Revert, checked by the
    // engine's own parsers (fa/tooling/graphics_settings.h). The autotest drives the same functions and widgets.
    void draw_graphics_settings_panel();
    void graphics_settings_reload();                            // reads factoria.json again (opening, Revert)
    bool graphics_settings_save(std::string* error = nullptr);  // Save: false and a message when refused
    bool showGraphics_ = false;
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
    std::string graphicsLatencyLine_, graphicsFrameGenLine_, graphicsFrameGenHint_, graphicsFrameGenState_;
    std::string graphicsRayTracingLine_, graphicsRayTracingCannotShow_,
        graphicsRayTracingPresetNote_;  // what the ray tracing group says (the autotest reads them)
    std::string
        graphicsScreenNote_;  // what the display screen group says of the chosen mode on this renderer (empty: nothing)

    // Lightmap panel (lightmap_panel.cpp; Panels > Lightmap): the options of lightmap.bake_start, a progress bar with the phase of the job,
    // Cancel (lightmap.bake_cancel), the result of the last bake (pages, texels, time) and its errors with the hint. The bake runs on a
    // job thread; the panel polls lightmap.bake_status a few times a second (a cheap call, never a wait). The bake is started with
    // apply false and the panel sets SceneSettings.lightmaps itself through edit_command (one undo step, a dirty scene), only when the
    // scene it was started on is still the open one and the game is not running. The Device choice (CPU, GPU, Auto) is the command's `device`
    // (its tooltip is the command's own doc string); the editor has a graphics context, so on a Mac a GPU bake runs in a helper process of
    // the engine and the finished panel says which device baked, where and why (result.device). The autotest drives lightmap_start / lightmap_cancel.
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
        std::string error, hint, note;  // a refused start, a failed or cancelled job, what the hand-over did
        Json result;                    // the finished job's result (lightmap.bake)
        double lastPoll = -1;           // time_ of the last lightmap.bake_status
    };
    void draw_lightmap_panel();
    bool lightmap_start(std::string* error = nullptr);
    void lightmap_cancel();
    void lightmap_poll();
    LightmapUi lightmap_;
    bool showLightmap_ = false;

    // Cells panel (cells_panel.cpp; Panels > Cells): editing a streamed world (docs/BIG_WORLDS_STREAMING.md, "Editing a streamed world"). `cells_` is the
    // model (cell_edit.h): which cells are loaded as editable entities, which are dirty, Save. The panel lists the cells nearest the view,
    // loads / unloads / selects them, and the viewport draws their grid (cells_overlay) in the colours of the list. Edit mode only: Play
    // streams by distance and the editor's cells are put back at Stop.
    struct CellsUi {
        int radiusCells = 1;  // "Load around": how many cells out from the camera's cell
        bool overlay = true;  // draw the grid in the viewport
        bool follow = false;  // load around the free camera each time it stops

        std::int32_t askI = 0, askJ = 0;  // the dirty cell the "unload?" question is about
        bool ask = false;
        std::string status;         // the last result line of the panel
        std::vector<CellRow> rows;  // the list, rebuilt when the view cell or the state changes
        std::int64_t rowsKey = INT64_MIN;
        std::int32_t focusI = 0, focusJ = 0;
        bool hasFocus = false;
    };
    void draw_cells_panel();
    void draw_cells_overlay(ImDrawList* dl, Renderer& r, const std::function<ImVec2(Vec3)>& project);
    void
    cells_refresh_rows();  // cellsUi_.rows: the loaded cells and the nearest ones of the index, when the view or the state changed
    bool cells_view_point(double& a, double& b);  // the camera's position on the world's plane (absolute metres)
    bool cells_load_around_view(std::string* message);
    bool cells_save(bool only, std::int32_t i, std::int32_t j);
    // "Cell 1,0" under the entity's name in the Inspector, and the warning that Save moves it ("": none).
    void cells_inspector_lines(Entity e, std::string& line, std::string& warning);
    CellEdit cells_;
    CellsUi cellsUi_;
    bool showCells_ = false;
    // Music panel (music_panel.cpp, music_mixer_panel.cpp; Panels > Music, or a double click on a *.song.json in the Project panel): a song as a
    // piano roll, a drum grid, an arrangement and a mixer, played by the same transport a game's entity.music uses (an intensity slider fades
    // the layers, a section can be looped). The rules are in music_model.h: every edit it keeps is a command call (music.edit, music.arpeggio,
    // music.bassline, music.drums), so the Console and an AI make the same edit; Save bakes (music.render).
    MusicModel& music_ensure_model();  // makes the panel's model and preview on first use
    void draw_music_panel();
    void draw_music_toolbar(MusicModel& m);
    void draw_music_transport(MusicModel& m);
    void draw_music_roll(MusicModel& m);
    void draw_music_drums(MusicModel& m);
    void draw_music_arrangement(MusicModel& m);
    void draw_music_mixer(MusicModel& m);
    void music_play(int section, bool loop);  // -1: from the start of the song
    void music_toggle_play();
    bool open_music_document(const std::string& rel);  // *.song.json; false and a toast on failure
    void music_edited(const MusicEditOutcome& out);    // after an edit: the undo entry, a toast for an error
    void music_apply_undo(const Json& entry, bool forward);
    void music_collect_steps();  // drops the undo steps no stack entry points to
    void music_close_document();
    void music_save();
    Vec2 music_screen_pos(std::int64_t tick, int pitch) const;          // the autotest drives the piano roll
    Vec2 music_drum_cell_pos(const std::string& lane, int step) const;  // ...and the drum grid
    MusicUi music_;
    bool showMusic_ = false;
    // Model panel (modeler_panel.cpp; Panels > Model, or a double click on a *.model.json in the Project panel): a model document as its operation
    // tree, the picked node's parameters as sliders and a live view of the mesh it evaluates to, with the picked part highlighted. The rules are
    // in modeler_model.h: every edit it keeps is a model.edit call, so the Console and an AI make the same edit; Save bakes (model.bake).
    ModelerModel& modeler_ensure_model();  // makes the panel's model on first use
    void draw_modeler_panel();
    void draw_modeler_toolbar(ModelerModel& m);
    void draw_modeler_tree(ModelerModel& m);
    // The "New tree" row (modeler_panel.cpp): preset, seed with its dice, height, impostor and Create, which runs tree.create in a child
    // factoria (its bake takes seconds, and the editor never waits) and opens the document it made.
    void draw_modeler_new_tree(ModelerModel& m);
    void modeler_start_tree();
    void modeler_poll_tree();    // every frame: tree.create finished -> the new document opens in the panel
    void modeler_cancel_tree();  // project switch, autotest section: kills the child and forgets the run
    void draw_modeler_viewport(ModelerModel& m);
    void draw_modeler_params(ModelerModel& m);
    // Knobs (modeler_knobs_panel.cpp): one widget per knob (the drag shows in the view, letting go writes the knob's default), "+ Knob",
    // and Variants (model.variants and a review sheet of them, in child factorias so the window never waits). `folded`: the section
    // sits in a collapsing header above the tree (a node is picked); else it is the whole panel on the right (nothing is picked).
    void draw_modeler_knobs(ModelerModel& m, bool folded);
    // The "bind to a knob" button and popup of the parameter `key` (field description `f`), and what a bound parameter shows.
    void draw_modeler_bind_button(ModelerModel& m, const std::string& ptr, const Json& f, const Json& shown);
    void draw_modeler_bound_field(ModelerModel& m, const std::string& ptr, const std::string& key,
                                  const std::vector<ModelerBinding>& bound);
    void modeler_start_variants(ModelerModel& m, const std::vector<std::string>& vary);
    void modeler_poll_variants();    // every frame: model.variants finished -> review.sheet -> the Review window
    void modeler_cancel_variants();  // project switch, autotest section: kills the child and forgets the run
    // "Compare with reference..." (modeler_compare_panel.cpp): model.compare_reference in a child factoria (the editor never waits),
    // its numbers and difference picture beside the model.
    void draw_modeler_compare(ModelerModel& m);
    void modeler_start_compare(ModelerModel& m);
    void modeler_poll_compare();    // every frame: the child finished -> the numbers and the picture
    void modeler_cancel_compare();  // project switch, autotest section: kills the child and forgets the run
    bool open_model_document(const std::string& rel);    // *.model.json; false and a toast on failure
    void modeler_edited(const ModelerEditOutcome& out);  // after an edit: the undo entry, a toast for an error
    void modeler_apply_undo(const Json& entry, bool forward);
    void modeler_collect_steps();  // drops the undo steps no stack entry points to
    // Paint mode (model_paint_panel.cpp; the rules are in model_paint_tool.h): the brush's controls take the right column, and
    // on the picture the left button paints. A stroke is one model.paint.stroke and one undo step.
    ModelPaintTool& model_paint_tool();      // makes it on first use
    void model_paint_tick(ModelerModel& m);  // every frame: the session's worker, and the stroke waiting to be written
    void draw_model_paint_params(ModelerModel& m);
    void draw_model_paint_controls(const std::string& doc);  // ...of the Model panel and of the Model paint window
    void model_paint_input(const ModelViewCamera& camera, float x0, float y0, bool hovered);  // after the canvas button
    void model_paint_overlay(const ModelViewCamera& camera, float x0, float y0);              // after the picture
    // The button, the drag and Esc over a picture of the model: `pressed` = the left button went down on it this frame,
    // `watching` = the cursor is over it (or a drag that began there goes on).
    void model_paint_stroke_input(const PaintHitAt& hitAt, bool pressed, bool watching);
    void model_paint_draw_brush(const PaintToScreen& project, float x0, float y0);  // ring, stencil; the note at x0, y0
    void model_paint_reload(const std::vector<std::string>& files);                 // what the renderer reads again
    // Painting in the scene viewport (scene_paint_tool.cpp; Panels > Model paint): the same brush on the selected entity.
    void scene_paint_tick();  // every frame: the target, the brush's owner, the tool
    void draw_scene_paint_panel();
    bool scene_paint_active();  // the window is open and the selected entity can be painted (edit mode)
    bool scene_paint_frame(Renderer& r, ImVec2 imgMin, ImVec2 size, bool hovered);  // true when the click was taken
    void scene_paint_draw(ImDrawList* dl, Renderer& r, ImVec2 imgMin, ImVec2 size);
    void model_paint_outcome(const ModelPaintOutcome& out);  // the undo entry, the toasts
    void model_paint_apply_undo(const Json& entry, bool forward);
    void model_paint_collect_steps();
    // Drawing outlines (modeler_outline_panel.cpp; the rules are in outline_draw.h).
    void modeler_outline_sync(ModelerModel& m);  // before any input: the picked outline node, and what a change drops
    void draw_modeler_outline_controls(ModelerModel& m);
    void modeler_outline_view(const ModelerModel& m, ModelViewOptions& o);  // the camera of the drawing view
    void modeler_outline_input(ModelerModel& m, const ModelViewCamera& camera, float x0, float y0, bool hovered);
    void modeler_outline_overlay(const ModelViewCamera& camera, float x0, float y0, float w, float h);
    void modeler_outline_write(ModelerModel& m, const OutlineWrite& write);  // one model.edit, one undo step
    void modeler_close_document();
    void modeler_release_textures();
    void modeler_save();
    Vec2 modeler_screen_pos(float fx,
                            float fy) const;  // the autotest drives the viewport: a point as fractions of the picture
    ModelerUi modeler_;
    ScenePaintUi scenePaint_;
    ChildCommandJob modelerVariantsJob_;  // model.variants, then review.sheet (ModelerUi::variantsStage says which)
    ChildCommandJob modelerTreeJob_;      // tree.create (ModelerUi::treeRunning)
    ChildCommandJob modelerCompareJob_;   // model.compare_reference (ModelerUi::compareRunning)
    bool showModeler_ = false;
    // View modes and "Model compare" (modeler_before_after_panel.cpp; Panels > Model compare, or the Model panel's "Compare with exported
    // .glb" and "Compare with LOD 1"): two models from ONE camera, in one view mode, with assets.compare_models' numbers. The logic is
    // ModelerCompare (modeler_before_after.h); viewing is local, nothing in the project is written.
    bool draw_model_view_modes(ModelViewMode& mode,
                               const char* trackPrefix);  // the mode radios; true when one was picked
    void draw_model_view_legend(ModelViewMode mode);      // the colour scale and what the colours mean
    void draw_modeler_compare_buttons(ModelerModel& m);   // the Model panel's two ways into the window
    void draw_model_compare_panel();
    void modeler_open_pair(const std::string& before,
                           const std::string& after);  // shows the window and starts the load
    ModelerCompare& modeler_ensure_pair();
    void modeler_sweep_graveyard();  // destroys the textures replaced a few frames ago
    bool showModelCompare_ = false;
    // Bone tools (bone_tools.cpp; Panels > Bone tools): draw a bone chain by clicking, bind a sprite to bones, the weight colours of
    // the selected bone and a brush to paint them, IK targets as handles. They call bones.create, skin.bind, skin.auto_weights,
    // skin.set_weights and scene.set_component through edit_command.
    void draw_bone_tools_panel();
    bool bone_tools_active() const { return showBoneTools_ && bone_.tool != BoneTool::Off; }
    bool bone_tools_frame(Renderer& r, ImVec2 imgMin, ImVec2 size, bool hovered);  // true when the click was taken
    void bone_tools_draw(ImDrawList* dl, Renderer& r, ImVec2 imgMin, ImVec2 size);
    void bone_finish_chain();
    void bone_cancel_chain();
    bool bone_bind(std::string* error = nullptr);
    void draw_bone_autorig();  // the "Auto-rig" section: rig2d.create from a folder of part pictures (bone_autorig.cpp)
    bool bone_autorig(std::string* error = nullptr);
    void rig2d_apply_undo(const Json& entry, bool forward);  // an undo / redo step of a rig prefab file (rig2d.restore)
    bool bone_paint_at(Vec2 localPoint, bool firstOfStroke);
    Entity bone_skin_entity();
    SkinBox sprite_local_box(Entity e);  // the rectangle a Sprite covers in its own space, as the renderer lays it out
    BoneUi bone_;
    // Terrain tool (terrain_tool.cpp; Panels > Terrain tool): sculpt, paint and cut holes in the selected Terrain with a brush in the
    // viewport. A stroke is applied live and is ONE undo step ([terrain.redo] / [terrain.undo] command entry) pushed at the release.
    void draw_terrain_tool_panel();
    bool
    terrain_tool_active();  // the panel is open, a mode is picked and the selected entity has a Terrain3D (edit mode)
    bool terrain_tool_frame(Renderer& r, ImVec2 imgMin, ImVec2 size, bool hovered);  // true when the click was taken
    void terrain_tool_draw(ImDrawList* dl, Renderer& r, ImVec2 imgMin, ImVec2 size);
    bool terrain_stroke_active() const;
    void terrain_stroke_begin(Entity e, Vec2 at);
    bool terrain_stroke_flush();
    void terrain_stroke_end();
    void terrain_stroke_cancel();
    TerrainUi terrain_;
    // World Map panel (world_map_panel.cpp; Panels > World Map): paint the elevation, the rainfall and a sculpt layer of a
    // *.worldmap.json in a 2D view or on the 3D terrain; the target Terrain3D follows tile by tile (world_map_job.h). One stroke is
    // ONE editor undo entry ({"$worldmap": ...}) that undoes the painting in the model and rebuilds what it changed.
    void draw_world_map_panel();
    void worldmap_update();       // every frame: the overlays and the terrain tiles the workers finished
    bool worldmap_tool_active();  // the panel is open, "Paint in the viewport" is on, a map is open and built
    bool worldmap_tool_frame(Renderer& r, ImVec2 imgMin, ImVec2 size, bool hovered);  // true when the click was taken
    void worldmap_tool_draw(ImDrawList* dl, Renderer& r, ImVec2 imgMin, ImVec2 size);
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
    // Voxel panel (voxel_panel.cpp; Panels > Voxel): a *.voxel.json as a palette, layers, frames and one Y slice to paint on. Every edit is a
    // voxel.* command run by voxel_run, which pushes ONE undo entry ({"$voxel": the command's `restore`}, run as its own command); the
    // commands write the file, so the panel has no unsaved state. The viewport tools (107.4b) edit through voxel_run too.
    void draw_voxel_panel();
    bool open_voxel_document(const std::string& rel);  // *.voxel.json; false and a toast on failure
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
    bool voxel_tool_frame(Renderer& r, ImVec2 imgMin, ImVec2 size, bool hovered);  // true when the click was taken
    void voxel_tool_draw(ImDrawList* dl, Renderer& r, ImVec2 imgMin, ImVec2 size);
    void voxel_tool_refresh();  // builds the preview mesh again when the document or the frame changed
    // The entry points the frame function calls with the mouse's world ray; the autotest calls them with rays of its own.
    VoxelPick voxel_tool_pick(Vec3 origin, Vec3 dir);
    bool voxel_tool_press(Vec3 origin, Vec3 dir, bool opposite);  // starts a stroke; false when the ray has no target
    void voxel_tool_drag(Vec3 origin, Vec3 dir);                  // adds what the ray points at to the stroke
    bool voxel_tool_release();  // sends the stroke as one command; false when nothing was sent
    void voxel_tool_cancel();   // drops the stroke, sends nothing
    bool voxel_tool_resolve(const VoxelPick& pick, VoxelToolMode mode, bool opposite, VoxelCoord& at, std::string* why);
    VoxelUi voxel_;
    // Level panel (level_panel.cpp; Panels > Level): a *.level.json as brushes, groups and material slots with the edits that act on the
    // selection. Every edit is a level.* command run by level_run, which pushes ONE undo entry ({"$level": the command's `restore`},
    // run as level.restore); the commands write the file, so the panel has no unsaved state. The viewport tool (113.2b) edits through
    // level_run too.
    void draw_level_panel();
    bool open_level_document(const std::string& rel);  // *.level.json; false and a toast on failure
    bool level_run(const char* command,
                   const Json& args);  // runs a level.* command; its result is in level_.lastResult
    // level_run for an edit that writes numbers of `basis` (the document the edit started from): refused, with a toast and a reload,
    // when the file no longer holds `basis` (something else wrote it meanwhile). The tool's drags, the grid size and the guides use it.
    bool level_run_from(const char* command, const Json& args, const LevelDoc& basis);
    void level_reload(bool force);
    void level_apply_undo(const Json& entry, bool forward);
    // The Level tool (level_tool.cpp; Level panel > Viewport tool): draws, drags, clips and hollows brushes with the mouse. A gesture
    // is ONE level.* command run by level_run, so it is ONE undo step. The entry points take rays in LEVEL space (the frame turns the
    // mouse into one with the inverse of the LevelGeometry entity's transform); the autotest drives them with rays too.
    bool level_tool_available();
    bool level_tool_active();  // the Level panel is open with a document, a mode is picked and the game is not running
    void level_tool_keys();    // 1 to 9 and 0 pick the mode, W E R Q give the viewport back (viewport.cpp, every frame)
    bool level_tool_frame(Renderer& r, ImVec2 imgMin, ImVec2 size, bool hovered);  // true when the click was taken
    void level_tool_draw(ImDrawList* dl, Renderer& r, ImVec2 imgMin, ImVec2 size);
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
    // Character guides and the Check button (level_guides_ui.cpp; docs/editor/EDITOR_MODELING.md, "Character guides"). The guides
    // read the body from the document's `guides`, then the CharacterController3D of the guide entity, then the first one in the scene.
    // Check runs fa::level_check on a copy of the document on its own thread; its findings are drawn in the viewport while the list is
    // shown. Editing a number is one level.restore (one Undo step), like the grid size.
    Entity level_geometry_entity();  // the LevelGeometry entity that shows the open document (null when none)
    LevelBody level_body();          // the numbers the guides and Check use now, with where each came from
    void draw_level_guides_section(const LevelDoc& doc,
                                   const std::string& path);  // inside the panel's "Grid and guides"
    void draw_level_check_section();                          // the panel's "Check" header: the button and the findings
    void level_guides_draw(ImDrawList* dl, Renderer& r, ImVec2 imgMin, ImVec2 size,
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
    void viewport_context_menu(Renderer& r, ImVec2 imgMin, ImVec2 size, bool hovered);
    struct PlayHere {
        bool popup = false;  // a right click asked for the menu: open it on the next frame
        bool hasSurface = false;
        Vec3 point{0, 0, 0};
        float yaw = 0.0f;
    } playHere_;
    LevelUi level_;
    // Foliage tool (foliage_tool.cpp; Panels > Foliage tool): add or erase the instances of the selected Foliage with the same brush. A
    // stroke is sent as a few foliage.paint pieces (rate-limited: each rewrites the whole instances file) and is ONE undo step
    // ([foliage.redo] / [foliage.undo]) pushed at the release.
    void draw_foliage_tool_panel();
    bool
    foliage_tool_active();  // the panel is open, a mode is picked and the selected Foliage has a terrain (edit mode)
    bool foliage_tool_frame(Renderer& r, ImVec2 imgMin, ImVec2 size, bool hovered);  // true when the click was taken
    void foliage_tool_draw(ImDrawList* dl, Renderer& r, ImVec2 imgMin, ImVec2 size);
    bool foliage_stroke_active() const;
    void foliage_stroke_begin(Entity e, Vec2 at);
    bool foliage_stroke_flush(bool final);
    void foliage_stroke_end();
    void foliage_stroke_cancel();
    FoliageUi foliage_;
    // Tilemap tool (tilemap_tool.cpp; Panels > Tilemap tool): paint the tiles or the logic values of the selected Tilemap (one layer of
    // a map). A stroke is collected (and drawn as ghost tiles) and becomes ONE command on the release, so it is one undo step; after
    // every tilemap.* command in edit mode after_command runs the rule layers once (Engine::update_tile_rules).
    void draw_tilemap_tool_panel();
    bool
    tilemap_tool_active();  // the panel is open, a mode is picked, the camera is 2D and the selected entity has a Tilemap
    bool tilemap_tool_frame(Renderer& r, ImVec2 imgMin, ImVec2 size, bool hovered);  // true when the click was taken
    void tilemap_tool_draw(ImDrawList* dl, Renderer& r, ImVec2 imgMin, ImVec2 size);
    bool tilemap_stroke_active() const;
    // The tileset palette in the panel (tilemap_palette.cpp): the picture cut into tiles to click and drag on, the flips of the current
    // pick and the terrain brushes; and for the logic layer the list of the named values.
    void draw_tilemap_palette(const Tilemap& tm);
    void draw_tilemap_logic_palette(const Tilemap& tm);
    void tilemap_palette_use_brush();
    void tilemap_stroke_begin(Entity e, CellPos at);
    void tilemap_stroke_end();
    void tilemap_stroke_cancel();
    TilemapUi tilemap_;
    // Spline tool (spline_tool.cpp; Panels > Spline tool): draw and edit the points and handles of the selected Spline in the viewport,
    // 2D and 3D. Every change is a scene.set_component on Spline.points through edit_command (a drag is one undo step).
    void draw_spline_tool_panel();
    bool
    spline_tool_active();  // the panel is open, "Edit points" is on, play is stopped and the selected entity has a Spline
    bool spline_tool_frame(Renderer& r, ImVec2 imgMin, ImVec2 size, bool hovered);  // true when the click was taken
    void spline_tool_draw(ImDrawList* dl, Renderer& r, ImVec2 imgMin,
                          ImVec2 size);  // every spline's curve; the handles of the selected
    void spline_tool_keys();             // P toggles the tool, W / E / R / Q hand the viewport back to the gizmos
    void spline_end_drag(bool cancel);
    SplineUi::Cached* spline_cached(Entity e);  // the built curve of a Spline entity (rebuilt when its data changed)
    Entity spline_pick(Renderer& r, Vec2 design, bool threeD,
                       float* depth);  // the spline whose curve is under the cursor
    bool spline_write(const std::string& id, const std::string& key, const Json& points, std::string* err);
    std::string spline_edit_key(const std::string& id, const char* what);
    SplineUi spline_;
    // Soft body tool (soft_body_tool.cpp; Panels > Soft body tool): move, add and remove the points of the selected SoftBody2D's
    // outline in the viewport. Every change is a scene.set_component through edit_command (one gesture, one undo step).
    void draw_soft_tool_panel();
    bool
    soft_tool_active();  // the panel is open, "Edit points" is on, play is stopped and the selection has a SoftBody2D
    bool soft_tool_frame(Renderer& r, ImVec2 imgMin, ImVec2 size, bool hovered);  // true when the click was taken
    void soft_tool_draw(ImDrawList* dl, Renderer& r, ImVec2 imgMin, ImVec2 size);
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
    bool deferMove_ = false;         // the assets.move being called only starts its job
    bool replayingHistory_ = false;  // undo or redo is running commands
    void declare_files_panel();      // the toolkit's panel, in its room in the dock
    void declare_files_dialogs();    // "Delete file?" and an art action: over the whole window, after the dock
    void track_files();              // the autotest's and the agents' handles on it, once the frame is built
    std::vector<toolui::menus::Item> file_menu_items(const std::string& path);  // the right-click menu of a file
    toolui::menus::Item rename_menu_item(const std::string& key, bool folder);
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
    void
    viewport_accept_drop(Renderer& r,
                         Vec2 design);  // a prefab dropped on the Viewport: scene.spawn at the point under the mouse
    void project_files_changed();       // the editor wrote or deleted a file: the Files panel reads again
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
    void declare_hierarchy_dialog();  // "Attach to bone...": declared over the whole window, after the dock
    void track_hierarchy();           // the autotest's and the agents' handles on it, once the frame is built
    bool hierarchy_shows(const std::string& id) const;  // it has a row for this entity, on screen or not
    std::string hierarchy_search_text() const;          // what is typed in its search
    // The toolkit's Inspector (inspector_panel.cpp): its body in the dock, what it asks over the whole window, and the
    // autotest's and the agents' handles on it once the frame is built.
    void sync_inspector();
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
    // True while a text field has the keyboard, ImGui's or the toolkit's: no shortcut of the editor or of a tool acts.
    bool typing() const;
    void hierarchy_destroy_selection();  // every selected entity, one undo step
    // Moves `dragged` under `parentId` ("" = the top level); when `dragged` is selected the whole selection moves, in tree order,
    // as one undo step.
    void hierarchy_reparent(const std::string& dragged, const std::string& parentId);
    void attach_to_bone(const std::string& id, const std::string& hostId, const std::string& bone);
    // Draws the widget of one reflected field for the JSON `current`; returns true and sets `out` when the user changed it.
    // `mix` (several entities selected): where the other entities' values differ from `current`, the primary's (inspector_model.h).
    // `forced` (several selected, a number array): which numbers the user committed, even when the value typed is the primary's own.
    bool draw_field_widget(const std::string& key, const FieldInfo& f, const Json& current, bool disabled, Json& out,
                           const FieldMix* mix = nullptr, std::vector<bool>* forced = nullptr);
    void draw_material_params(Entity e, const Json& current, const std::string& component,
                              const std::string& paramsField);
    void draw_profiler_panel();
    // The Vehicle window and the vehicle overlay of the viewport (vehicle_panel.cpp; the model has no ImGui).
    void draw_vehicle_panel();
    void draw_vehicle_apply();
    bool apply_vehicle_edits();  // false: not all of them (a toast says why)
    void draw_vehicle_graphs(const VehicleRecording* recording);
    void draw_vehicle_wheels(Entity vehicle, const VehicleRecording* recording);
    void draw_vehicle_curves(Entity vehicle);
    void draw_vehicle_tune(Entity vehicle);
    void draw_vehicle_report();
    void draw_vehicle_debug(ImDrawList* dl, Renderer& renderer, ImVec2 imgMin, ImVec2 size);
    void update_vehicle_recording();
    // Level generator window (level_gen_panel.cpp; the model, level_gen_model.h, has no ImGui).
    void draw_level_gen_panel();
    void draw_level_gen_preview(float height);
    LevelGenCaller level_gen_caller();
    // Dress-up window (dressup_panel.cpp, docs/editor/EDITOR_DRESSUP.md): Panels > Dress-up dresses the selected entity's
    // CharacterAppearance. Every change is a scene.set_component (an undo step); Bake is kit.compose with a `$kit` undo step.
    DressupCaller dressup_caller();
    void draw_dressup_panel();
    void dressup_refresh(const std::string& id, const CharacterAppearance& c);
    bool dressup_set_fields(const std::string& what, const Json& fields);
    bool dressup_bake_now(std::string* error = nullptr);
    void kit_apply_undo(const Json& entry, bool forward);  // an undo / redo step of a baked kit file (kit.restore)
    void level_gen_keep();
    void level_gen_save();
    void level_gen_write(
        bool overwrite);  // fs.write of the level file; without overwrite an existing file opens the Replace popup
    void
    level_gen_refresh_sample();  // the selection's Tilemap and the sample's solid tiles, for the buttons and the preview colours
    void draw_project_dialog();
    // AI panel text: the right-click menu of the InputText just submitted on `text` (Cut/Copy/Paste/Select all), and a
    // transcript message as a selectable read-only box (ai_panel.cpp)
    void draw_docs_window();
    void draw_toasts();
    void draw_update_popup();  // dialogs.cpp
    void start_update_check(
        bool manual);  // dialogs.cpp: asks GitHub on a thread; `manual` says the answer even when there is none

    // Project trust (trust_dialog.cpp, docs/editor/EDITOR_SETUP.md "Project trust"): the modal "This project wants to run code on your computer".
    // boot() reads the status once (trust_check_after_boot); a project that is not trusted and has plugins, or tools and tests that
    // ask for more than {read, state}, opens the modal over the editor. Trust this version / this folder records it and reopens the
    // project (the plugins are loaded by the engine's init, which runs before this window exists: the reopen is what makes the grant
    // count); Not now leaves the project open as it is. File > Project Trust... shows the same window for any project.
    // The check hashes what the project would run, so it runs on a worker thread (trust_check_start): "Checking the project's
    // code..." shows meanwhile and the modal opens when it is done. trust_check_join (boot, before the old project goes;
    // ~Editor) waits for it and drops its result. trust_check_pending(): a check runs or waits to run; what acts on trust_
    // (the autotest, a plugin's or a test's gate) waits until it is false.
    enum class TrustCheck {
        Menu,
        Boot,
        Quiet
    };  // open the window / open the modal if it must ask / only refresh trust_
    void trust_check_after_boot();
    void trust_check_start(TrustCheck why);
    void trust_check_poll();  // every frame (draw_trust_window): takes a finished check's status
    void trust_check_join();
    bool trust_check_pending() const { return trustChecking_; }
    void draw_trust_window();  // trust_dialog.cpp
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
    bool trustShown_ = false;   // the window is open (asked by boot, or by the menu)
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

    // Export window (export_panel.cpp): one button per platform. Each row is checked with fa::plan_export and a button
    // runs fa::export_project on a worker thread (export_job.h); the window shows the report it returns.
    void open_export_window();
    void draw_export_window();
    void poll_export();            // every frame, window open or not: takes a finished export's report
    void refresh_export_status();  // plan_export for every platform
    void reset_export_state();     // project switch: waits for a running export, forgets settings and report

    // Devices panel (devices_panel.cpp; Panels > Devices): project.live and "Run on this device" (devices_model.h).
    void draw_devices_panel();   // every frame, shown or not: takes a finished run's result
    void reset_devices_state();  // project switch: cancels what runs and stops project.live

    // Play on Phone window (phone_panel.cpp; File > Play on Phone...): the web server of project.serve_web for the Wi-Fi, its address as
    // a QR code, what to check when the phone cannot open it. The server itself is web_server() (fa/tooling/serve_web.h).
    void open_phone_window();
    void draw_phone_window();
    void poll_phone();  // every frame: takes a finished start's error
    void
    reset_phone_state();  // project switch: asks for the server of the project that closes to stop (on the helper thread)
    // Play sessions window and Play > Let the AI Play (play_sessions_panel.cpp, auto_play_job.h, play_sessions_model.h): the sessions
    // under .factoria/sessions/ (yours and the AI bot's, marked), one session's report, and the button that runs play.auto in a
    // child process on a worker thread. Progress and Cancel in the window; the finished run opens its report.
    void open_play_sessions(const std::string& select = std::string());
    void draw_play_sessions_window();
    void draw_play_session_report();
    void refresh_play_sessions();
    void start_auto_play();
    void poll_auto_play();         // every frame: takes a finished run's outcome
    void reset_auto_play_state();  // project switch: stops a running bot and forgets the list
    // Review window (review_panel.cpp; AI > Review..., docs/EDITOR.md "Review window"): the sheets review.sheet made, one shown big with
    // keyboard picking, Compare two and the History of past picks. The reader thread (review_loader.h) lists, reads and decodes; the
    // UI thread uploads one picture a frame. A pick is review.pick (assets.pick for asset candidates) through the command registry.
    void open_review(const std::string& sheet = std::string(), bool focus = true);
    void draw_review_window();
    void draw_review_sheet_tab();
    void draw_review_compare_tab();
    void draw_review_history_tab();
    void draw_review_pick_popup();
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
    void review_announce_sheet(const std::string& sheet, const std::string& label, const std::string& slot,
                               const std::string& who);
    void start_level_seeds_sheet();  // the Level generator's "Sheet of N seeds"
    void review_show_sheet(
        const std::string& id);  // shows that sheet (its manifest and pictures are read on the reader thread)
    // The texture of a picture of the shown sheet, asked of the reader the first time (tex.view is 0 until it is uploaded, `error` when
    // it cannot be read). Marked as used this frame; one not drawn for a while is freed.
    const ReviewTextureSlot& review_texture(const std::string& key, const std::filesystem::path& file, int maxSide,
                                            bool projectFile);

    // Platform settings window (platform_settings_panel.cpp; File > Platform Settings..., the Export window's Settings...
    // buttons): the game icon and what each platform's export needs, as a working copy that Save writes with
    // fa::save_export_settings (platform_settings.h has the logic).
    void open_platform_settings(SettingsTab tab = SettingsTab::General);
    void draw_platform_settings_window();
    void
    poll_platform_settings();  // every frame: factoria.json changed on disk, icon pictures, a keystore being created
    void reset_platform_settings_state();    // project switch: forgets the working copy
    void request_close_platform_settings();  // closes now, or asks first when there are unsaved changes
    void set_windows_format(
        const std::string& format);  // the Export window's Windows format combo: saves export.windows.format
    void
    set_android_format(const std::string& format);  // the Export window's format combo: saves export.android.format
    // A project picture scaled down for a preview (<project>/<relPath>, at most 256 px a side), loaded again when the file
    // changes; nullptr when it cannot be read.
    const TextureEntry* icon_preview(const std::string& relPath);

    // Set Up This Computer window (setup_panel.cpp; File > Set Up This Computer..., the "Set up" buttons of the Export and
    // Platform settings windows): the five components fa::setup_status looks at and fa::setup_install on a worker thread
    // (setup_job.h has the logic). Nothing is installed without a click; the Android SDK license is shown first.
    void open_setup_window();
    void draw_setup_window();
    void draw_setup_license_dialog();  // the modal that shows the Android SDK license before its install
    void poll_setup();  // every frame: takes a finished install, status and license text in; keeps the status fresh
    // Runs `action` (the Android SDK license dialog first when the license is not accepted yet) and shows the Set Up window.
    void request_setup(const SetupAction& action);
    // The "Set up" buttons of `platform`'s row (Export window, Platform settings tabs); idPrefix names them for the autotest.
    // `explain`: say why the row is not ready above them (the tabs do not show the row's own error).
    void draw_setup_buttons(const std::string& platform, const char* idPrefix, bool explain = false);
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
    std::string ai_editing_note();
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
    void ai_change_refused(const std::vector<std::string>& refused);
    // "Compare" (ai_compare.cpp): the viewport as it was when a run started, beside it as it is now.
    void ai_compare_take(const std::string& checkpoint);
    AiCompareButton ai_compare_button(const ChatItem& run);
    void ai_compare_toggle(std::size_t item);
    void ai_compare_close();
    void ai_compare_poll();
    void draw_ai_compare(ImVec2 min, ImVec2 size);
    AiComparison aiCompare_;
    struct {
        EditorCamera camera;
        bool free = false, placed = false, hud = true;
    } aiCompareWas_;  // the person's view while a comparison is open
    std::uint32_t aiCompareImage_ = 0, aiCompareView_ = 0;  // the texture of the picture of before
    std::string aiCompareProject_;
    std::uint64_t vpDrawnFrame_ = 0;  // the uiFrame_ the viewport last showed the scene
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
    std::string bootError_;
    bool gfxUp_ = false;
    bool uiUp_ = false;
    bool dirty_ = false;
    std::uint64_t sceneEdits_ = 0;  // grows with every edit of the open scene (note_scene_edit)
    PlayState play_ = PlayState::Edit;
    struct PlayRun {
        bool active = false;
        PlaySession session;
        std::vector<double> frameMs;
        ProfileSummary profile;  // the profiler's numbers of the session (session.json "profile")
        std::uint64_t startFrame = 0, logSeq = 0;
        bool skipNext = true;  // the first frame after Play / Resume is not a frame time (scene restore, popup)
    } run_;
    bool markOpen_ = false, markFocus_ = false;
    std::string markNote_;
    PlayMark markPending_;
    std::string playNotice_;  // offered in the AI panel after Stop when the session has marks or errors ("" = none)
    int stepPending_ = 0;
    TimebarModel timebar_;
    TimebarPrefs timebarPrefs_;                  // kept in the layout file
    std::vector<std::string> timebarSelected_;   // what was selected when Play started
    std::string timebarRename_, timebarForget_;  // the moment being renamed, or waiting for the second click
    char timebarRenameText_[65] = {};
    bool timebarRowDrawn_ =
        false;                    // a row of a kept moment is on screen this frame (its rename and forget state stays)
    float timebarRestW_ = 0.0f;   // the width of the toolbar's buttons after the bar
    float timebarDragW_ = 0.0f;   // the slider's width while it is dragged (0 = not)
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
    double fps_ = 60.0;
    std::uint64_t skippedTurns_ = 0;  // app_skipped_turns() at the last frame
    std::uint64_t uiFrame_ = 0;
    int scriptErrors_ = 0;
    std::string iniPath_;
    bool resetLayout_ = false;
    // Which panels are open is in the layout file (shell.h). Without one, what this older ImGui file says is taken over.
    std::string oldIniPath_;
    const char* pendingFocus_ = nullptr;

    // viewport (ImGui logical coordinates; sokol event coordinates / dpi match them)
    ImVec2 vpImageMin_{0, 0}, vpImageSize_{1, 1};
    bool vpHovered_ = false, vpFocused_ = false;
    float vpScale_ = 1.0f;               // the zoom the game view is shown at in the Scene panel
    std::uint64_t filesFocusFrame_ = 0;  // the uiFrame_ the Files panel last had the keyboard
    std::uint64_t hierFocusFrame_ =
        0;  // the uiFrame_ the Hierarchy window last had the keyboard (the shortcuts run before it is drawn)
    bool vpFocusNext_ = false;  // focus the Viewport window on its next draw (set when Play starts)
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
    float menuTop_ = 0.0f;        // what the ImGui menu bar takes, as it was last seen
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
    std::chrono::steady_clock::time_point typedAt_{};  // the last key: the caret stops blinking a while after it
    std::chrono::steady_clock::time_point lastFrameAt_{};
    FrameStep next_frame_step(double dt);  // frame_step() with the wall time since the last frame
    void note_motion();                    // after the engine's frame: what in the picture moves by itself
    DebugView
    viewport_view_shown();  // what the corner label names: the chosen view while editing, else the renderer's own (render.debug_view)
    // the LightProbeGroup gizmo (probe_gizmo.cpp; the Lightmap panel's "Show probes"): the probes of each group as they are now, by entity id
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
    bool showProbes_ = true;  // View button > Show light probes (and the Lightmap panel's checkbox)
    std::map<std::string, ProbeGizmoCache> probeGizmo_;
    int probeCacheFrame_ = -1;
    int probeStaleGroups_ = 0;  // LightProbeGroups whose baked probes are not what the scene asks for now
    int probeGroupsBaked_ = 0;  // LightProbeGroups of the scene that match the baked file
    const ProbeSet* baked_probes_ = nullptr;
    // Updates probeGizmo_ for this frame (a group is rebuilt only when it changed) and the two counters above; once per frame.
    void refresh_probe_cache(Renderer& r);
    void draw_probe_gizmos(ImDrawList* dl, Renderer& r, Vec3 eye, Vec3 forward,
                           const std::function<ImVec2(Vec3)>& project_world);
    // The selected RealtimeGI's grid box and probe points (gi_gizmo.cpp), perspective views only; `project_world` maps a world point to the screen.
    void draw_gi_gizmo(ImDrawList* dl, Renderer& r, Entity grid, Vec3 eye, Vec3 forward,
                       const std::function<ImVec2(Vec3)>& project_world);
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
    bool showAnimation_ = false, showBoneTools_ = false, showTerrainTool_ = false, showScenePaint_ = false,
         showFoliageTool_ = false, showTilemapTool_ = false, showSplineTool_ = false, showWorldMap_ = false,
         showVoxel_ = false, showLevel_ = false, showSoftTool_ = false;
    bool showVehicle_ = false;
    VehiclePanelState vehiclePanel_;
    bool showLevelGen_ = false;
    bool showDressup_ = false;
    DressupUi dressup_;
    LevelGenSession levelGen_;
    LevelGenOptions levelGenOpt_;
    std::string levelGenKeepName_ = "generated", levelGenSavePath_ = "levels/generated.json", levelGenMessage_;
    bool levelGenMessageBad_ = false;
    std::string levelGenSaveTarget_,
        levelGenSaveContent_;  // the file Save asked about and what it would write (the Replace popup repeats it)
    bool levelGenReplaceOpen_ = false;  // open the "Replace <file>?" popup this frame
    std::vector<int> levelGenSolid_;    // solid tile numbers of the sample, for the preview colours
    std::string levelGenSelId_;         // the selection levelGenSelTilemap_ was read for
    bool levelGenSelTilemap_ = false;   // the selected entity has a Tilemap
    bool levelGenSampleStale_ =
        true;  // read the selection and the sample's Tilemap again (selection change, a command, an undo, a sample change)
    ProjectBrowser projBrowser_;
    BrowserActionUi browserAct_;
    ChildCommandJob browserJob_;
    ChildCommandJob voxelBakeJob_;                  // the Voxel panel's Bake (voxel_panel.cpp)
    std::string voxelBakePath_, voxelBakeProject_;  // the document and the project that bake was started for
    bool showProjectDialog_ = false, showDocs_ = false;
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
    std::string updateNote_;                   // written before updateNoteLevel_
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
    bool diskRestartRequested_ = false;  // the autotest: Restart was accepted (it must not really reopen the editor)
    void poll_disk_update();             // every frame (dialogs.cpp)
    bool disk_update_due();              // the notice is showing
    std::string disk_restart_blocker();  // why Restart is not possible now; "" = it is
    void request_disk_restart();  // quits (the unsaved-changes dialog still asks) and reopens on the same project
    void draw_disk_update_notice();
    std::string pendingScene_;  // open-scene request waiting for the unsaved-changes dialog
    std::string windowTitle_;   // what set_window_title last set ("FactorIA <version> — <project>")

    // Memory window
    bool showAiMemory_ = false, aiMemoryFocus_ = false;
    std::unique_ptr<AiMemoryModel> aiMemory_;
    struct AiMemoryUi {
        std::string search, addText, editId, editText, confirmDelete, scrollTo, highlight;
        int addKind = 0, editKind = 0;
        bool tidyModel = false;
        bool focusEdit = false;
        double lastCheck = -100.0, highlightUntil = 0.0;
        std::uint64_t seen = 0;
        std::string openKind;  // a group that must be open this frame (a link jumped into it)
    } aiMemoryUi_;

    // Play sessions window
    bool showPlaySessions_ = false, playSessionsFocus_ = false, playSessionsDirty_ = true;
    std::atomic<bool> playSessionsOutside_{
        false};  // an AI agent thread ran play.auto (make_proxy_registry): the list reads the folder again
    AutoPlayJob autoPlay_;
    std::optional<AutoPlayOutcome> autoPlayLast_;  // the last run's outcome (an error stays under the button)
    double autoPlaySeconds_ = kAutoPlayDefaultSeconds;
    // Review window
    struct ReviewDeadTexture {
        std::uint32_t image = 0, view = 0;
        std::uint64_t frame = 0;
    };
    struct ReviewUi {
        bool show = false, wasShown = false, focus = false, listDirty = true, sheetDirty = false;
        std::uint64_t gen = 1;       // the listing's generation (a project switch bumps it): older results are dropped
        std::uint64_t sheetGen = 1;  // the shown sheet's generation (another sheet bumps it): its manifest and pictures
        bool listLoading = false, listLoaded = false;
        std::vector<ReviewListRow> rows;
        std::vector<ReviewHistoryRow> history;
        std::map<std::string, std::string>
            superseded;  // review_superseded(rows): an older candidates sheet -> the newest of its slot
        std::string listError;
        std::string sheetId;  // the sheet shown ("" = the first in the list)
        bool sheetLoading = false;
        std::optional<ReviewSheetView> sheet;
        std::string sheetError;
        int selected = 0;
        int tab = 0, tabSet = -1;  // 0 Sheet, 1 Compare, 2 History; tabSet selects one next frame
        float zoom = 0;            // 0 = fit the window, else the scale of sheet.png
        int compareA = 1, compareB = 2;
        bool compareSource = true;  // the candidates' own pictures (image items), else the thumbnails
        std::map<std::string, ReviewTextureSlot> textures;
        std::deque<ReviewLoaded> uploads;  // decoded pictures waiting for their frame (one upload a frame)
        // the pick
        bool confirmRequest = false, confirmOpen = false, keepFiles = false, pickPending = false;
        std::optional<ReviewSheetView>
            pickSheet;            // the sheet a running pick answers (a copy: the shown one can change meanwhile)
        ReviewPickPlan pickPlan;  // ...its command and arguments
        int pickN = 0;
        std::uint64_t confirmFrame = 0;
        int confirmN = 0;
        std::string note;
        ReviewPickPlan plan;
        std::string pickMessage;  // what the last pick did (or why it failed)
        bool pickBad = false;
        std::vector<std::string> pickLines;  // its moved files and warnings
        // the Level generator's sheet of seeds
        int seedsCount = kReviewSeedsDefault;
    };
    ReviewUi review_;
    std::vector<ReviewDeadTexture> reviewGraveyard_;
    ReviewLoader reviewLoader_;
    ChildCommandJob reviewSeedsJob_;
    ChildCommandJob
        reviewPickJob_;  // review.pick / assets.pick: they move files (with retries on Windows) and write manifests
    // Review sheets an AI module command made on an agent thread (make_proxy_registry): offered in a toast by poll_review.
    std::mutex reviewInboxMu_;
    std::vector<ReviewAnnounce> reviewInbox_;
    bool autoPlayPictures_ = true;
    std::vector<PlaySessionRow> playSessionRows_;
    std::string playSessionsPick_;       // the folder shown in the report pane
    std::uint64_t playSessionsGen_ = 0;  // bumped at every listing: the report is re-read after it
    Json playSessionDoc_;
    std::string playSessionDocName_, playSessionDocError_;
    std::uint64_t playSessionDocGen_ = 0;

    // Export window
    bool showExport_ = false, exportFocus_ = false, exportScroll_ = false;
    ExportSettings exportSettings_;
    std::vector<ExportStatus> exportStatus_;  // one per export_targets() entry, refreshed every few seconds while shown
    double exportChecked_ = -100;
    std::uint64_t exportSeen_ = 0;
    ExportJob exportJob_;
    std::optional<ExportOutcome> exportLast_;  // the last export's report (or error), shown under the buttons
    ProjectExportSettings exportSaved_;  // what factoria.json says now (the Android row's format), read with the rows
    std::string exportSavedError_;       // why it could not be read ("" = fine)

    // Devices panel
    bool showDevices_ = false, devicesLan_ = false;
    DevicesModel devices_;
    DeviceConsoleCalls deviceConsole_;          // the Console's commands that wait for a device
    std::optional<DeployOutcome> devicesLast_;  // the last "Run on this device", shown under the lists

    // Play on Phone window
    bool showPhone_ = false, phoneFocus_ = false;
    PhoneSession phone_;
    bool phoneStopPending_ = false;  // a project switch asked for the server to stop; poll_phone() starts the stop job
    std::string phoneError_, phoneHint_;  // why the last Start did not start the server
    std::string phoneQrUrl_;              // the address phoneQr_ was made for
    std::optional<QrCode> phoneQr_;
    int phoneUrlIndex_ = 0;  // which LAN address the code shows
    std::string
        phonePlayer_;  // ServeWebOptions::playerBinary ("" = the installed web player); the autotest sets a stand-in
    bool phoneAllowMismatch_ =
        false;  // ServeWebOptions::allowPlayerMismatch; the autotest's stand-in has no build fingerprint

    // Platform settings window
    bool showPlatformSettings_ = false, platformFocus_ = false, platformCloseAsk_ = false, platformDiskChanged_ = false;
    PlatformSettings platformSettings_;
    SettingsTab platformTab_ = SettingsTab::General;  // the tab shown (platformTabSet_: select it next frame)
    bool platformTabSet_ = false;
    int platformBgMode_ = -1;      // Android adaptive background: -1 = by its value, 0 colour, 1 image
    std::string platformMessage_;  // what the last Save said when it failed
    double platformPolled_ = -10;
    std::uint64_t platformSeen_ = 0;
    IconChecks iconChecks_;  // the icon files the window shows, checked when they change
    struct IconPreview {
        TextureEntry tex;
        std::int64_t mtime = -2;
        double checkedAt = -1e9;
        std::uint64_t seen = 0;
    };
    std::map<std::string, IconPreview> iconPreviews_;          // the pictures the window shows (icon_preview)
    bool keystoreOpen_ = false, keystoreOpenRequest_ = false;  // the Create keystore... popup
    KeystoreForm keystoreForm_;
    std::string keystoreError_;
    KeystoreJob keystoreJob_;
    KeystoreRequest keystoreRunning_;  // what the job in flight creates
    KeystoreForm keystoreRunningForm_;

    // Set Up This Computer window
    bool showSetup_ = false, setupFocus_ = false;
    int setupScroll_ = 0;             // frames left to scroll the Set up window to its report
    SetupJob setupJob_;               // the install that runs (one at a time)
    SetupStatusCache setupStatus_;    // what each component says now; refreshed on a worker, never downloads
    bool setupRefreshAgain_ = false;  // an install finished: look again when the refresh in flight is done
    std::shared_ptr<SetupCache> setupCache_ =
        std::make_shared<SetupCache>();      // one Android listing for the license and the install
    std::optional<SetupOutcome> setupLast_;  // the last install's report (or error), shown in the window
    SetupLicenseLoad setupLicense_;          // the Android SDK license text, loaded when the dialog opens
    bool setupLicenseOpen_ = false, setupLicenseRequest_ = false,
         setupLicenseTick_ = false;  // the dialog; the "I accept" checkbox
    SetupAction setupPending_;       // what the license dialog installs when it is accepted
    std::optional<SetupContext>
        setupTestContext_;  // tests: a fake downloader and process runner instead of the real ones

    // textures for ImGui (texture_for, viewport.cpp), and image sizes for the selection bounds
    std::unordered_map<std::string, TextureEntry> textures_;
    // Pictures texture_for replaced because their file changed: freed two frames later (this frame's draw list may still name them).
    struct RetiredTexture {
        std::uint64_t frame = 0;
        std::uint32_t image = 0, view = 0;
    };
    std::vector<RetiredTexture> retiredTextures_;
    void free_retired_textures(bool all = false);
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
    std::string docsText_, docsTitle_;

    // project dialog
    std::string dlgOpenPath_;
    std::string dlgNewName_ = "my-game";
    std::string dlgNewParent_;
    int dlgTemplate_ = 0;
    std::string dlgError_;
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
    std::string dlgExampleError_;        // the last create's message and hint
    SetupContext
    make_examples_context();  // fa::examples_context(): the installed version, curl, ~/.factoria (tests inject)
    void draw_examples_tab();
    void poll_examples_tab();   // every frame the window is up: takes a finished create in (opens the project)
    void close_examples_tab();  // the window is closed: cancels the jobs, forgets the list
    // The "My games" tab (dialogs.cpp, project_wall.h).
    void draw_wall_tab();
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
        ImVec2 start{0, 0}, now{0, 0};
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
    unsigned inspTypingId_ = 0;      // the ImGui id of the mixed number being typed into (see draw_field_widget)
    bool inspTypingEdited_ = false;  // ...and its text was changed since the box opened
    std::string inspEntity_;         // entity the inspector showed last frame (state resets when it changes)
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

    // Profiler panel (Panels > Profiler) and the `profile` section of play sessions (fa/core/profiler.h). The profiler runs only while
    // a play session records or the panel is open; profile_tick() runs once per UI frame after the engine frame.
    ProfilerView profView_;
    void sample_post_passes();      // ProfilerView::post from the renderer's last frame (profiler_panel.cpp)
    int profMemoryIn_ = 0;          // frames until the next memory sample
    bool profShowThreads_ = false;  // select the Profiler's Threads tab on its next draw (autotest)
    // The Profiler's Network tab (network_panel.cpp).
    void draw_profiler_network(ImGuiTableFlags flags);
    NetworkModel netModel_;
    NetworkFeed netFeed_;
    int netSource_ = -1;  // the linked device measured, -1 this editor's game
    NetSort netSort_ = NetSort::Rate;
    bool netShowFields_ = false;
    bool profShowNetwork_ = false;  // select the Profiler's Network tab on its next draw (autotest)
    void profile_tick(std::uint64_t frameBefore);

    // toasts
    std::vector<Toast> toasts_;
    bool toastHover_ = false;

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
    // Detail windows: double-clicking a row opens one for that entry (several can be open at once; each is movable and resizable).
    std::vector<std::string> fbWindows_;
    // The question a status change or a delete asks first: why an entry is rejected (a reason is required), or "delete it?".
    struct FbAsk {
        std::string id;      // the entry
        std::string status;  // "rejected": asking for the reason | "delete": asking for the confirmation
        std::string reason;  // typed by the person
        std::string error;
        bool open = false;
    } fbAsk_;
    void draw_feedback_windows();  // the detail windows (after the panel)
    void draw_feedback_detail(const Json& entry, const std::string& path,
                              bool inWindow);  // fields + share + actions of one entry
    void draw_feedback_actions(const Json& entry,
                               const std::string& path);  // status combo, Copy, Delete (+ their popups)
    void feedback_reload_soon();                          // read both files again, and run the share tick, next frame
    const Json* feedback_entry(const std::string& id) const;  // an entry of the file or of the archive (nullptr: none)
    bool fbAddOpen_ = false;                                  // the Add feedback modal is open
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
    void feedback_apply_retrospective();  // every frame: takes the answer of the thread, if there is one

    // AI
    FrameRecord frameRecord_;
    std::unique_ptr<FrameProbe> probe_;  // FA_EDITOR_PROBE (scripts/editor-baseline)
    MainThreadQueue queue_;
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
    AiRevertChoice aiRevertChoice_ = AiRevertChoice::None;  // pressed in this build, done after it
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
    int aiReviewCount_ = 1;        // the count the buttons use (1..kMaxReviewers)
    std::string aiReviewFocus_;    // what to look at ("" = everything)
    std::string aiReviewAsk_;      // the review kind ("art", "game") waiting for Start in the confirmation dialog
    bool aiReviewsShown_ = false;  // the "AI reviews" window
    std::vector<ai::Review> aiReviewList_;  // saved reviews, newest first (reloaded when aiReviewDirty_)
    bool aiReviewDirty_ = true;
    std::string aiReviewSelected_;  // id of the review whose report the window shows
    LimitsByProvider aiLimits_;     // plan windows reported since the editor started, shared by every tab
    bool aiRolesOpen_ = false;      // request to restart the role edits from the loaded config this frame
    std::optional<ai::AiConfig>
        aiRolesBase_;  // the config aiRolesEdit_ started from (what the Roles tab showed): an edit is a row that differs from it
    bool aiRolesKeepEdits_ =
        false;  // with aiRolesOpen_: the restart keeps the rows edited since aiRolesBase_ (a reload behind the window's back, Accept)
    float aiInputH_ = 0;  // the AI message box's height the user dragged it to (0 = 3 lines); kept in the layout file
    std::map<std::string, ai::RoleConfig> aiRolesEdit_;  // the roles being edited in the Roles tab
    std::set<std::string> aiRolesTyping_;                // roles whose model is a text box (Other... picked)
    bool showAiSettings_ = false, aiSettingsFocus_ = false;
    int aiSettingsTab_ =
        0;  // tab to select next frame in the AI settings window: 0 none, 1 Roles, 2 Assets, 3 External tools, 4 Extensions, 5 Agents
    struct
        AiSettingsDraft {  // the AI settings window's working copy (dropped when it closes: a typed key must not linger)
        bool loaded = false;
        std::string title;    // the window's title as drawn last ("AI settings - This project: <name>")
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
        // "Spending limits" (Assets tab): limits.maxAssetCostUsd.perRun / perDay and limits.askAboveUsd of ai.json, with their own Save.
        double limRun = 0, limDay = 0, limAsk = 0.5;
        std::string limError, limMessage;
        std::vector<ai::ProviderStatus> status;  // key / program checks, taken when the window loaded the file
        // The "External tools" tab: the user's tool servers (ai.json "mcpServers") being edited.
        struct ToolTests {  // what the Test buttons found; shared with the thread that runs them
            std::mutex mu;
            std::map<std::string, std::string> text;  // by server name: "Connected: 3 tools..." / the error
            std::map<std::string, bool> ok;
            CancelFlag cancel{false};  // set when the window closes: a running test stops waiting
        };
        struct ToolsDraft {
            std::vector<ai::ToolServer> servers;         // the working copy, in the order of the file
            int editing = -1;                            // index of the server in the form; -1 = form closed
            bool adding = false;                         // the form makes a new server
            ai::ToolServer edit;                         // the form
            std::string editHeaders, editArgs, editEnv;  // the form's multi-line / one-line text fields
            std::string editError;                       // why Apply refused
            bool showPaste = false;
            std::string pasteText, pasteName, pasteMessage;
            bool pasteFailed = false;
            std::string saveError;
            std::shared_ptr<ToolTests> tests = std::make_shared<ToolTests>();
            std::vector<std::string>
                inheritEnvGlobal;  // ai.json's top-level inheritEnv: a server made in the form or pasted gets it too (its Test inherits it)
        } tools;
        // The "Agents" tab: the permission mode of each CLI agent (ai.json providers.<name>.permissionMode).
        struct AgentsDraft {
            std::map<std::string, std::string>
                mode;             // by provider: the mode picked in the combo (only providers the person touched)
            std::string confirm;  // the provider whose dangerous mode waits for the confirmation ("" = none)
            std::string message;  // what the last Save did, or why it failed
            bool failed = false;
        } agents;
        // The "Extensions" tab: plugins, skill folders and hooks (ai.json "extensions" and the project's .factoria/extensions.json).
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
            std::map<std::string, std::string>
                status;  // by "kind:source:name": why it cannot load ("" = ready), refreshed every second
            double statusAt = -10;
            std::uint64_t statusSeen = 0;
            Json hooksReport;  // ai::hooks_report as saved + the runs of this process, refreshed every second
            double hooksAt = -10;
            std::uint64_t hooksSeen = 0;
            std::vector<ai::SkillInfo>
                skills;  // every skill the Skills list shows (ai::scan_skills of the working copy), refreshed with `status`
            ai::Savers savers;  // the token savers' switches, the working copy (ai.json "savers")
            Json saversReport;  // ai::savers_report: this project's counts and the proposals, refreshed every second
            double saversAt = -10;
            std::uint64_t saversSeen = 0;
            std::string saversMessage;  // what the last accept / decline did
        } ext;
    } aiSettings_;
    ai::ProviderFactory aiFactory_;  // test hook: replaces the real providers (autotest mock)
    ai::HttpTransport
        aiToolTransport_;  // test hook: the HTTP the External tools tab's Test button uses (empty = the network)
    std::thread aiToolTestThread_;  // the running Test of a tool server (one at a time)
    std::atomic<bool> aiToolTestRunning_{false};
    void draw_ai_tools_tab(const ai::AiConfig& cfg, bool configReadable);
    void ai_tool_form_open(int index);                  // opens the form on server `index` (-1: a new one)
    Result<ai::ToolServer> ai_tool_form_build() const;  // the form as a server, validated like ai.json would
    void ai_tool_test(
        const ai::ToolServer& server);  // Test button: connects off the main thread, writes the draft's ToolTests
    void ai_settings_discard();         // closes the draft (stops a running Test)
    // Loads what the files say now into the open window without losing what the person typed (ai_project_edit.h, ai_*_keep_edits): the
    // rows they changed stay, the others show the new values. userChanged: ai.json changed too, so the providers' programs and the External
    // tools / Extensions tabs show the file again. true when something unsaved was kept.
    bool ai_settings_reload_keeping_edits(bool userChanged);
    void ai_settings_save_assets(bool asDefaults);  // Save / Save as my defaults of the Assets tab
    void draw_ai_extensions_tab(const ai::AiConfig& cfg, bool configReadable);  // ai_extensions.cpp
    void draw_ai_agents_tab(const ai::AiConfig& cfg,
                            bool configReadable);      // ai_permissions.cpp: the permission mode of each CLI agent
    void ai_agents_reload(const std::string& notice);  // ai_permissions.cpp: after a save, the editor follows ai.json
    // The Add TokenEconomizer section of that tab (ai_economizer.cpp): a dry run of ai::plugin_install says what is installed, the button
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
        false;  // test hook: the autotest lets the tab ask the real CLI only in the section that fakes it
    bool aiEconomizerOk_ = true;
    std::string aiEconomizerMessage_;  // what the last install did (or why it failed)
    void draw_ai_economizer_view(const ai::AiConfig& cfg, bool configReadable);
    void ai_plugin_start(const ai::AiConfig& cfg, const ai::PluginInstallRequest& request,
                         bool install);  // off the UI thread
    void
    draw_ai_savers_view(const ai::AiConfig& cfg);  // the Token savers section of that tab: switches, judge, proposals
    void draw_ai_hooks_view(const Json& report);   // the Hooks section of that tab: handlers and recent runs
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
    // Widgets the autotest clicks with injected mouse events: name -> centre in logical (ImGui) coordinates. Filled by
    // at_track() right after a widget is submitted, only when the autotest runs.
    std::map<std::string, Vec2> atWidgets_;
    std::map<std::string, std::uint64_t> atWidgetFrame_;  // uiFrame_ when the widget was last submitted
    std::map<std::string, bool>
        atWidgetEnabled_;  // false when the widget was submitted disabled (at_track's `enabled`)
    std::map<std::string, bool>
        atWidgetShown_;  // false when the widget was submitted but is scrolled out of its window
    // Both record a panel's widget by name, for the autotest and for editor.ui.* while a call is in flight.
    void at_track(const std::string& name, bool enabled = true);
    void at_track_number(const std::string& name, bool enabled = true);  // of a group that takes a typed number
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
    void at_track_at(const std::string& name, Vec2 centre,
                     bool enabled = true);    // a point inside the last item (a part of it)
    Vec2 at_widget(const std::string& name);  // centre of a widget drawn in the last frames (fails the test otherwise)
    // Where the dock put a panel, by the name of its window: what a section asks instead of ImGui's windows. Nothing:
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
    void at_section_FR(AtScript& at);  // autotest_frame.cpp: Panels, View, the field at the bottom, the settings
    void at_section_AU(AtScript& at);  // autotest_agent.cpp: an agent through editor.ui.* alone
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
    void at_section_WM(AtScript& at);  // autotest_world_map.cpp: the World Map panel
    void at_section_L1(AtScript& at);  // autotest_level.cpp: the Level panel and its undo
    void at_section_L2(AtScript& at);  // autotest_level.cpp: the Level tool (draw, drag, clip, hollow, hidden groups)
    void at_section_L5(AtScript& at);  // autotest_level.cpp: the character guides, Check and Play from here
    void at_section_UW(AtScript& at);  // autotest_unsaved.cpp: unsaved work is never dropped without asking
    void at_section_UX(AtScript& at);  // autotest_unsaved_more.cpp: the quit dialog's halves, MCP, the start window
    void at_section_V1(AtScript& at);  // autotest_voxel.cpp: the Voxel panel's viewport tool
    void at_section_J3(AtScript& at);  // autotest_joints.cpp: the 3D joints of the viewport
    void at_section_WC(AtScript& at);  // autotest_canvas.cpp: the size handles of a WorldCanvas
    void at_section_VH(AtScript& at);  // autotest_vehicle.cpp: the Vehicle window
    void at_section_D4(AtScript& at);  // autotest_dressup.cpp: the Dress-up window
    void at_section_M7(AtScript& at);  // autotest_ai_memory.cpp
    void at_section_V2(AtScript& at);  // autotest_m88_views.cpp: View button > Viewport view
    void at_section_CM(AtScript& at);  // autotest_editor_camera.cpp: the viewport's own camera
    void at_section_M8(AtScript& at);  // autotest_m88_compare.cpp: the Model panel's view modes and Model compare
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
    void agent_record_number();  // what was just recorded takes a typed number (a group, which ImGui does not say of)
    // What at_track() just recorded writes over a file when `replaces`: the person's alone then.
    void agent_replaces(bool replaces);
    std::optional<CapabilitySet> agent_acting() const;  // the caller's set while its press is being fed
    void agent_build_ui();  // build_ui() as that caller: held to its set, noted as its run's
    void agent_reap();      // answers the calls given up
    void agent_record(const std::string& name, Vec2 min, Vec2 max, bool enabled, bool shown);  // logical units
    void agent_record_node(const std::string& name, const std::string& nodeId);
    void secret_item();  // after a password field: neither lists nor pictures show what it holds
    std::optional<CommandResult> agent_run(const std::string& name, const Json& args);
    void agent_after_frame();
    void agent_abort(const std::string& why);
    void inject_key(int type, int keyCode);
    void inject_char(unsigned codepoint);  // a typed character (sapp CHAR event): what an InputText receives
    Vec2 atMouse_{};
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
    // What atWaitUntil_ waits for, in words (set next to it by a wait that wants to be honest): when the 60 s run out, the
    // autotest fails with "waited 60 s for <this>"; empty = the wait expires with only a warning in the log.
    std::string atWaitWhat_;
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
// Puts the next button on the line of the previous item when it fits in the window, else on a new line: a row of buttons that
// wraps in a small window instead of running out of it. Call it right before the button, after the previous item.
inline void fit_same_line(const char* nextLabel) {
    const ImGuiStyle& st = ImGui::GetStyle();
    const float w = ImGui::CalcTextSize(nextLabel, nullptr, true).x + st.FramePadding.x * 2;
    const float right = ImGui::GetCursorScreenPos().x + ImGui::GetContentRegionAvail().x;
    if (ImGui::GetItemRectMax().x + st.ItemSpacing.x + w <= right) ImGui::SameLine();
}

// The first size of a window that is centred on the main viewport: `wanted`, made smaller to fit its work area so the
// window's own buttons (Save, Close...) are never off screen on a small display.
inline ImVec2 fit_work_area(ImVec2 wanted) {
    const ImGuiViewport* vp = ImGui::GetMainViewport();
    return ImVec2(std::min(wanted.x, vp->WorkSize.x * 0.96f), std::min(wanted.y, vp->WorkSize.y * 0.96f));
}
// The first place of a large panel that floats the first time it opens (Image, Sound, Music, Modeler): `pos` (from the
// work area's corner) and `wanted`, the size made to fit the work area and the place moved up and left so the whole
// window is on screen, its right-hand inspector included, on a small display (the macOS CI runner's is 1024 x 642).
inline void first_floating_window(ImVec2 pos, ImVec2 wanted) {
    const ImGuiViewport* vp = ImGui::GetMainViewport();
    const ImVec2 size = fit_work_area(wanted);
    const float x = std::max(0.0f, std::min(pos.x, vp->WorkSize.x - size.x));
    const float y = std::max(0.0f, std::min(pos.y, vp->WorkSize.y - size.y));
    ImGui::SetNextWindowPos(ImVec2(vp->WorkPos.x + x, vp->WorkPos.y + y), ImGuiCond_FirstUseEver);
    ImGui::SetNextWindowSize(size, ImGuiCond_FirstUseEver);
}
// Status colours of the Export and Platform settings windows.
inline const ImVec4 kStatusReady(0.5f, 0.9f, 0.55f, 1), kStatusFailed(1, 0.45f, 0.4f, 1),
    kStatusWarn(1, 0.8f, 0.35f, 1);
inline const ImVec4 kProjectBlue(0.55f, 0.75f, 1.0f, 1.0f);  // "This project" in the AI settings rows
// The window title: "FactorIA <version> — <project name>", or "FactorIA <version>" with no project open (the Open or
// create a project dialog). `version` is the engine's, FA_ENGINE_VERSION: what `factoria version` prints.
std::string editor_window_title(std::string_view version, std::string_view projectName);
// While the game runs the Hierarchy and Inspector edit the running game: say they are lost on Stop (hierarchy_panel.cpp).
void draw_play_banner(const Editor& ed);
std::string lower_str(std::string s);
std::string home_dir();           // HOME, else USERPROFILE (Windows sets no HOME), else ""
Key engine_key(int sappKeycode);  // the engine's key of a sokol one; Key::Unknown: none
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
// and pastes. Every copy and paste of the editor, ImGui's included, goes through these two.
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
const char* file_manager_name();
// Opens an https:// address in the default browser without waiting. Returns "" or what went wrong.
std::string open_url(const std::string& url);

}  // namespace fa::editor
