// What a project's scene files (tools/scene/<name>.js, docs/EXTENDING_EDITOR.md) do in the scene view: which of them are
// alive for the selection, what their draw(ctx) is told, the shapes kept in world space and painted over the picture,
// their handles and their brushes. The files and their runtimes are ProjectWindows' (project_windows.h).
//
// Everything here runs on the main thread. draw(ctx) is asked when what it is told changes, never for a camera move.
#pragma once

#include <cstdint>
#include <map>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/scene/world.h"
#include "project_windows.h"
#include "scene_overlay.h"
#include "scene_shapes.h"
#include "scene_world_layer.h"
#include "surface_pick.h"
#include "undo_stack.h"

namespace fa {
class Renderer;
}

namespace fa::editor {

// The picture of the scene view in this build.
struct SceneExtensionView {
    SceneProjector camera;  // world -> design points of the editor
    const Renderer* renderer = nullptr;
    Entity eye = kNullEntity;  // the camera the picture is seen through
    Vec2 imageMin, imageSize;  // of the picture, design points
    Vec2 design;               // and its size in the game's own pixels
    bool flat = false;         // a 2D view
    float dpi = 1.0f;
    // The ray under a point of the editor's window.
    void ray(Vec2 at, Vec3& origin, Vec3& dir) const;
};

class ProjectScene {
public:
    static constexpr int kFiles = 16;          // scene files alive at once
    static constexpr int kEntities = 200;      // entities one file is told of
    static constexpr float kGrab = 9.0f;       // how near the pointer takes a handle, design points
    static constexpr double kPlayEvery = 0.1;  // while the game runs, how often what moved is looked at
    static constexpr int kBatch = 256;         // dabs sent without waiting for the code to be free

    explicit ProjectScene(ProjectWindows& host);
    ~ProjectScene();

    // Before ProjectWindows looks at its runtimes: starts, tells and lets go of the files.
    void frame();
    // True when some scene file of the project could be used (nothing else is done without one).
    bool any() const;

    // ---- the pointer of the scene view
    bool holding() const { return drag_.active || stroke_.active; }  // nothing else takes the pointer
    bool armed() const { return !armed_.empty(); }
    bool hovering() const { return !hotFile_.empty(); }  // the pointer is on a handle
    // The armed brush: true when the pointer is its. `free`: the pointer is over the picture and no one else has it.
    bool brush(const SceneExtensionView& view, bool free);
    // The handles: true when the pointer is on one or holds one.
    bool handles(const SceneExtensionView& view, bool free);
    // The shapes, the handles and the brush's ring. `node`: the scene's, which lists the handles for an agent.
    void paint(SceneOverlay& into, const SceneExtensionView& view, const std::string& node);
    // What the scene's hint says of the files: what stopped, what is slow, what was left out. "": nothing.
    std::string hint() const;

    // ---- the brushes, as tools of the scene
    struct Tool {
        std::string id;  // "scene/<name>"
        std::string title;
        bool armed = false;
    };
    // Those that can be armed now; made again only when what it depends on changed.
    const std::vector<Tool>& tools();
    void arm(const std::string& id);  // the armed one again: put down
    void disarm();

    // ---- what the view's menu turns on and off, kept for the person
    struct Entry {
        std::string id, title;
        bool on = true;
        bool asks = false;        // waits for Allow
        std::string name;         // of its file, without .js
        bool twin = false;        // another file has its title
        std::string usedInstead;  // the one that is drawn in its place, "": it is this one
    };
    std::vector<Entry> entries() const;
    std::uint64_t menu_key() const;  // another one when what the menu says may have changed; 0: no scene file
    void show(const std::string& id, bool on);
    bool all_shown() const;
    void show_all(bool on);
    void use(const std::string& id);  // of two with one title, this one from now on (factoria.json)
    void allow(const std::string& id);

    // ---- what a gesture writes
    CommandResult set(const std::string& id, std::uint64_t step, const Json& args);  // ctx.set of a scene file
    // Why a write of this step (ctx.set, a command of ctx.call) is dropped, null: it is not.
    const char* why_dropped(std::uint64_t step) const;
    // Before such a write: notes what Esc puts back beside the scene.
    void note_write(std::uint64_t step);

    // A held gesture ends as a release does (Undo, Play, Save of another kind).
    void release();
    // Waits for what gestures that are over still have to write, so nothing is lost.
    void finish();
    // Another project or scene: nothing held survives.
    void forget();

    std::string replaced_by(const std::string& id) const;  // the file drawn instead of it, by name; "": none
    bool enabled(const std::string& id) const;             // neither turned off nor replaced; asked every frame

    bool idle() const;                                       // tests: no gesture and no runtime at work
    const SceneDrawing* drawing(std::string_view id) const;  // tests: what a file has drawn, null: it has nothing
    int pictures() const { return pictures_; }               // tests: how often the kept shapes were projected
    int resolves() const { return resolves_; }               // and how often a file's list was read
    int lists() const { return lists_; }                     // and how often what an agent finds in the scene was made

    // An item of the scene's list was given a value by an agent: a world point (or a distance for an axis handle), or
    // the world points of one stroke of the armed brush. Returns why not, "": done.
    std::string agent_set(const std::string& item, const Json& value);

private:
    // replaced_by() of the files another is drawn instead of, as of the host's extensionsRevision_.
    mutable std::map<std::string, std::string, std::less<>> replaced_;
    mutable std::optional<std::uint64_t> replacedAt_;

    // One file while it is alive.
    struct Live {
        std::vector<std::string> ids;         // the entities it is told of
        std::vector<std::string> components;  // and what it is for on each
        std::shared_ptr<const Json> context;  // the last one sent
        std::uint64_t signature = 0;          // of what it was built from
        std::uint64_t contextRevision = 0;    // another one for each context
        SceneDrawing drawing;
        std::vector<std::string> referenced;  // the entities the drawing is placed on
        std::uint64_t treeRevision = 0, placed = 0, placedAt = 0;
        std::string primary;  // the entity of a shape without `of`
        std::string problem;  // of its list
        std::string said;     // what the log was told last
        double usedAt = 0.0;
        double lookedAt = -1.0;
        bool alive = false;
    };
    // A gesture's writes: one step of Undo, and what Esc puts back.
    struct Held {
        std::string id, component, field;
        Json value;
    };
    struct Gesture {
        std::optional<ProjectWindows::Actor> by;
        std::uint64_t scene = 0;  // World::scene_generation() at the press,
        bool playing = false;     // and whether the game ran: what its writes are for
        // The undo list before its writes, noted while the newest entry is not its own.
        std::size_t depth = 0;
        bool dirty = false;
        std::uint64_t saves = 0;   // Editor::sceneSaves_ then
        UndoStack redo;            // what the first of them threw away
        std::vector<Held> before;  // while the game runs, which keeps no steps
        bool cancelled = false;
    };
    struct Drag {
        bool active = false, moved = false;
        std::string file;
        SceneHandle handle;
        std::uint64_t step = 0;
        Vec2 press, grab;  // the pointer at the press, and from it to the handle
        Vec3 last;         // the last point sent
    };
    struct Stroke {
        bool active = false, first = true;
        std::string file;
        std::uint64_t step = 0;
        std::vector<Json> dabs;  // not sent yet
        Vec3 last;               // of the last dab
        Vec2 from;               // the pointer then
    };
    struct BrushHit {
        Vec3 point{0, 0, 0}, normal{0, 1, 0};
        std::string entity;
        int col = 0, row = 0;
        bool cell = false;
    };
    class Items;

    const ProjectWindows::File* file_of(std::string_view id) const;
    ProjectWindows::Window* window_of(std::string_view id) const;
    bool visible() const;
    std::string title_of(const ProjectWindows::File& file) const;
    void match(const ProjectWindows::File& file, Live& live) const;
    void tell(const ProjectWindows::File& file, ProjectWindows::Window& w, Live& live);
    void resolve(const std::string& id, Live& live, bool flat);
    void log_once(const std::string& id, Live& live, const std::string& what);
    bool send(const std::string& file, std::uint64_t step, const std::string& path, const std::string& event,
              Json value);

    std::optional<Vec3> drag_point(const SceneExtensionView& view, Vec2 pointer, bool snap);
    Json drag_value(const SceneHandle& h, Vec3 point, bool done) const;
    void end_drag(bool cancel);
    std::optional<BrushHit> brush_hit(const SceneExtensionView& view, Vec2 at);
    void add_dabs(const SceneExtensionView& view, Vec2 to);
    Json dab(const BrushHit& hit) const;
    void flush(bool last);
    void end_stroke(bool cancel);
    std::uint64_t open_gesture();  // a new step: of who is acting, in the scene that is open
    void cancel_step(std::uint64_t step);
    const SceneHandle* handle_at(const SceneExtensionView& view, Vec2 at, std::string* file) const;
    void paint_ring(SceneOverlay& into, const SceneExtensionView& view);
    void list_items(const SceneExtensionView& view, const std::string& node);

    ProjectWindows& host_;
    Editor& editor_;
    std::map<std::string, Live, std::less<>> live_;  // by file id
    std::map<std::uint64_t, Gesture> gestures_;      // by step; the last few
    Drag drag_;
    Stroke stroke_;
    std::string armed_;
    SceneBrush brush_;  // of the armed one, as the keys left it
    std::optional<BrushHit> ring_;
    SurfaceScene surfaces_;  // what a brush and a handle on the surface land on
    std::uint64_t surfacesAt_ = 0;
    std::string hotFile_, hotHandle_, hotEntity_;

    std::shared_ptr<toolui::Canvas> kept_ = std::make_shared<toolui::Canvas>();
    SceneProjector keptCamera_;
    Vec2 keptOrigin_, keptMin_, keptSize_;
    float keptScale_ = 0.0f;
    std::uint64_t keptColors_ = 0;
    std::uint64_t version_ = 1, keptVersion_ = 0;  // of the drawings
    int pictures_ = 0, resolves_ = 0;

    std::vector<Tool> tools_;
    std::uint64_t toolsKey_ = 0;
    std::uint64_t toggled_ = 0;  // turns of the view's menu
    std::shared_ptr<const Items> items_;
    std::string itemsNode_;
    SceneExtensionView view_;  // of the last picture: an agent's point is resolved as the pointer on it would be
    std::uint64_t listedVersion_ = 0;  // what items_ was made from
    std::string listedArmed_;
    float listedDpi_ = 0.0f;
    int lists_ = 0;
    bool pending_ = false;  // something was sent that may still write
    bool finishing_ = false;
};

}  // namespace fa::editor
