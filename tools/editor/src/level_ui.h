// The state of the Level panel (level_panel.cpp; Panels > Level): the open *.level.json, what is selected in it and the values of the
// tool widgets. Lives inside the Editor; closing the project replaces it with a new one. The viewport tool (package 2b) reads `doc`,
// `path` and `selected` from here and sends its edits through Editor::level_run, which gives them the undo entry and the reload.
#pragma once

#include <atomic>
#include <cstdint>
#include <memory>
#include <optional>
#include <string>
#include <thread>
#include <vector>

#include "fa/core/json.h"
#include "fa/scene/level_check.h"
#include "fa/scene/level_doc.h"
#include "level_guides.h"
#include "level_model.h"
#include "surface_pick.h"

namespace fa::editor {

// One gesture of the viewport tool (level_tool.cpp): from the press to the release, or from the first click to the commit. Everything
// the gesture computes is level space (the space of the document); the preview is a copy of the document the gesture started from.
struct LevelGesture {
    bool active = false;
    LevelToolMode mode = LevelToolMode::Off;
    std::shared_ptr<const LevelDoc>
        start;                 // the document when the gesture began (a drag is a pure function of it and the mouse)
    std::string path;          // the document's path when it began
    bool holdsButton = false;  // the current stage lasts while the mouse button is down (a drag)
    int stage = 0;  // Box, Polygon: 1 the rectangle / the corners, 2 the height. Clip: 1 first point, 2 plane
    // drawing
    LevelPlane plane;
    Vec2 a{0, 0}, b{0, 0};     // Box: the rectangle's two corners on the plane (s, t)
    std::vector<Vec2> points;  // Polygon: the clicked corners
    float height = 0.0f;
    // dragging
    std::size_t index = 0;             // the brush a Face, Edge or Vertex drag works on
    std::vector<std::size_t> indices;  // the brushes a Move or Rotate works on
    LevelPick pick;                    // what the press hit
    Vec3 startPoint{0, 0, 0};
    Vec3 pivot{0, 0, 0};
    Vec3 pressDir{0, 0, -1};  // the press ray's direction: the camera-facing plane of an Edge, Vertex or Move drag
    float startAngle = 0.0f;  // Rotate: the angle of the press around the axis, degrees
    // clip
    Vec3 p0{0, 0, 0}, p1{0, 0, 0};
    Vec3 viewDir{0, 0, -1};
    LevelClipKeep keep = LevelClipKeep::Below;
    int axis = 1;  // Rotate: the world axis turned about (0 x, 1 y, 2 z), fixed at the press
    // the result so far
    std::shared_ptr<const LevelDoc>
        preview;                      // what a release would write (a drag); null while the mouse gives no valid edit
    std::optional<LevelBrush> brush;  // what a click would add (Box, Polygon)
    std::string error;                // why there is no preview (the model's teaching error)
};

// One run of the Check button (level_guides_ui.cpp): fa::level_check on a COPY of the document, on its own thread so the editor
// never waits for it. The thread writes `ok`, `error` and `report` and then sets `done` (release); the UI reads them only after it
// sees `done` (acquire). The destructor joins, so a job that is dropped while it runs waits for the check to end (the check cannot
// be cancelled: fa::level_check takes no stop flag, so closing the editor or opening another level in the middle of a check of a very
// large level waits for it); the thread touches nothing but this struct.
struct LevelCheckJob {
    std::shared_ptr<const LevelDoc> doc;  // what is checked
    LevelCheckOptions options;
    LevelBody body;  // the numbers behind `options`, with where each one came from
    std::string path;
    std::uint64_t docVersion = 0;  // LevelUi::docVersion when it started: a different one makes the result stale
    std::atomic<bool> done{false};
    bool ok = false;
    std::string error;
    LevelCheckReport report;
    std::thread thread;
    LevelCheckJob() = default;
    LevelCheckJob(const LevelCheckJob&) = delete;
    LevelCheckJob& operator=(const LevelCheckJob&) = delete;
    ~LevelCheckJob() {
        if (thread.joinable()) thread.join();
    }
};

struct LevelUi {
    std::string path;      // the project path typed in the Open field
    std::string openPath;  // the document that is open ("" = none)
    std::shared_ptr<const LevelDoc>
        doc;                 // what the file holds now (read again after every command and when its file changes)
    std::string error;       // why the document did not open or load
    std::string status;      // the last thing that happened
    std::string noUndoNote;  // set when the last edit said `restoreSkipped`: it cannot be undone
    Json lastResult;         // the result of the last command level_run ran
    bool focused = false;
    std::uint64_t drawnFrame = ~std::uint64_t{0};  // Editor::uiFrame_ of the last frame the panel window was visible
    double lastPollAt = -100.0;                    // Editor::time_ of the last look at the file (about every 0.3 s)
    std::uint64_t seen = 0;
    std::int64_t stampTime = -1,
                 stampSize = -1;   // the file's time and size when it was last read: a different pair means a new read
    std::uint64_t docVersion = 0;  // counts the documents loaded

    // what is selected (ids, so a reload does not move it; an id that is gone is dropped on the next reload)
    std::vector<std::string> selected;
    std::string selectedGroup;
    std::string selectedSlot = "default";

    // the viewport tool (level_tool.cpp). The modifiers are what the frame read from the keyboard; the autotest sets them.
    LevelToolMode toolMode = LevelToolMode::Off;
    bool snap = true;  // snap to the document's grid size; Ctrl held turns it the other way
    bool modShift = false, modAlt = false, modCtrl = false;
    int modAxis = -1;        // 0, 1, 2: the axis key X, Y or Z held (-1 none)
    std::string toolStatus;  // the last thing the tool said (a teaching error, or what to do next)
    LevelGesture gesture;
    std::optional<LevelPick> hover;  // what the mouse points at (the frame sets it every frame)
    LevelPlane
        workPlane;  // Box and Polygon: the plane the next click lands on (the face under the mouse, or the ground)
    Vec3 workPoint{0, 0, 0};  // where the mouse meets it
    bool hasWork = false;
    float pixelWorld = 0.0f,
          pixelAngle = 0.0f;   // the size of a pixel at the camera's origin, and per metre of distance: pick tolerances
    Vec3 camForward{0, 0, 0};  // the camera's direction in level space (a clip plane contains it); 0 = use the ray
    std::shared_ptr<const LevelDoc> hollowPreview;  // Hollow mode: the room the selected brush would become
    std::string hollowKey;                          // what hollowPreview was made from
    std::string hollowError;                        // why there is no hollowPreview for hollowKey (shown every frame)
    // the face meshes the picks use (level_pick), kept for the document version they were built for
    LevelPickCache pickCache;
    std::uint64_t pickCacheVersion = ~std::uint64_t{0};
    // the overlay's outlines of the brushes (rebuilt when the document changes: only the brushes that changed are built again)
    std::uint64_t outlineVersion = ~std::uint64_t{0};
    std::shared_ptr<const LevelDoc> outlineDoc;       // the document `outlines` belong to
    std::vector<std::vector<LevelSegment>> outlines;  // [brush index]
    std::vector<char> outlineBuilt;

    // the widgets
    int addKind = 0;  // LevelBrushKind
    int addMode = 0;  // LevelBrushMode
    float hollowThickness = 0.25f;
    bool hollowOpenTop = false;
    int mirrorAxis = 0;
    float mirrorAt = 0.0f;
    bool mirrorKeep = true;
    int arrayCount = 3;
    float arrayStep[3] = {2.0f, 0.0f, 0.0f};
    float clipNormal[3] = {0.0f, 1.0f, 0.0f};
    float clipOffset = 1.0f;
    int clipKeep = 0;  // LevelClipKeep
    std::string newGroupName, newSlotName;
    // the character guides (level_guides_ui.cpp; docs/editor/EDITOR_MODELING.md, "Character guides"): what the viewport draws under
    // the mouse. The capsule is on by default, the others are off until switched on.
    SurfaceScene guideScene;  // the built cells the guides cast at, kept while nothing about them changes
    std::uint64_t guideSceneKey = 0;
    bool guideSceneValid = false;
    int guideSceneRetry = 0;  // the ImGui frame a scene with a mesh that failed to load may be collected again
    bool guideCapsule = true, guideStep = false, guideJump = false, guideReach = false, guideSlope = false;
    // the Check button: the last run (null before the first), whether its findings are drawn in the viewport, and the finding the user
    // asked to see (an index into its report, -1 none). A finding is "focused" by selecting its brushes: the viewport shows the scene's
    // own camera, so there is no camera to move.
    std::shared_ptr<LevelCheckJob> checkJob;
    bool checkShow = true;
    int checkFocus = -1;
    bool forceGuidesOpen = false;  // the autotest keeps the "Grid and guides" header open so the section is drawn
    std::string checkNote;         // the last thing the Check section said about its run (a failure, or what Focus did)
};

}  // namespace fa::editor
