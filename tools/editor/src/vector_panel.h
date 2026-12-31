// The Vector panel (docs/editor/EDITOR_PANELS.md, "Vector panel"): the canvas of one SVG and its tools, the layers and
// the inspector. It asks its host for everything else and knows no editor:
// tools/editor/tests/vector_panel_tests.cpp covers it. Every change of the drawing is a command of the VectorModel.
#pragma once

#include <cstdint>
#include <functional>
#include <memory>
#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/canvas.h"
#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/pickers.h"
#include "image_picture.h"
#include "vector_model.h"
#include "vector_picture.h"

namespace fa::editor {

// A drawing past either of these is not run through the command for every move of a drag: the canvas shows the outlines
// of what moves, and the command runs once, when the button is let go.
inline constexpr std::size_t kVectorLiveItems = 600;
inline constexpr std::size_t kVectorLiveBytes = 128 * 1024;
// More selected shapes than this have one box around them all instead of one each.
inline constexpr std::size_t kVectorMaxBoxes = 2000;
// At most this many points of outlines are drawn over the picture; the shapes past them have their box.
inline constexpr std::size_t kVectorMaxOutline = 120000;
// At most this many anchors are drawn by the Node tool.
inline constexpr int kVectorMaxAnchors = 4000;
// The picture is at most this many pixels on a side.
inline constexpr int kVectorMaxPicture = 4096;
inline constexpr double kVectorMinZoom = 0.02, kVectorMaxZoom = 256.0;

struct VectorHost {
    VectorModel* model = nullptr;                                   // the editor's; the panel does nothing without one
    bool editable = true;                                           // false while the game runs
    std::function<std::vector<std::string>()> documents;            // the *.svg of the project, relative, sorted
    std::function<void(const std::string& rel)> open;               // opens one (and calls VectorPanel::opened)
    std::function<void(const std::string& name, int size)> create;  // an empty drawing assets/<name>.svg
    std::function<bool(const std::string& name)> exists;            // whether assets/<name>.svg is there already
    std::function<void(const toolui::Text& message, int level)> notify;
    std::function<void(const VectorEditOutcome&)> edited;  // every edit ends here: the Undo step, or why it failed
    std::function<void()> save;
    std::function<void(const std::string& document, const std::string& layer)> openImage;
    // Another number when files of the project changed: the open drawing is looked at again. None: at every update.
    std::function<std::uint64_t()> filesRevision;
    toolui::ColorAt dropper;  // the editor's eyedropper; none: the colours have no button for it
};

// What the panel keeps that is not a widget's own.
struct VectorViewState {
    VectorTool tool = VectorTool::Select;
    std::string shapeKind = "star";
    bool checker = true;
    toolui::CanvasView canvas;  // canvas units are drawing units
    bool fitNext = true;
    Vec2 fittedSize{};  // of the canvas at the last fit, in pixels
    // the popups
    std::string newDocName = "art/new";
    int newDocSize = 100;
    double offsetDistance = 4;
    int offsetJoin = 0;
    bool offsetCopy = false;
    double simplifyTolerance = 0.5, smoothness = 1;
    int mirrorAxis = 0;
    bool mirrorWeld = true;
    double shadeDepth = 0;
    int shadeLight = 0;
    double newGuide = 0;
    toolui::Text openError;
};

class VectorPanel {
public:
    // `pictures` outlives the panel. Not threaded: the picture is drawn where it is asked for.
    explicit VectorPanel(PictureStore& pictures, bool threaded = true);
    ~VectorPanel();
    VectorPanel(const VectorPanel&) = delete;
    VectorPanel& operator=(const VectorPanel&) = delete;

    // One build of the panel, in front. `ui.invalidate()` and `wake_in` ask for what comes next.
    void declare(toolui::Ui& ui, const VectorHost& host);
    // Once a frame while it is in front, also with no build: the picture that arrived, the files on disk.
    // True: what it shows changed, build again.
    bool update(toolui::Ui& ui, const VectorHost& host);
    // Not in front: a gesture half way is given up.
    void idle(const VectorHost& host);

    VectorViewState& view() { return view_; }
    // A drawing was opened (or failed to): what belonged to the one before is let go.
    void opened(VectorModel& model, bool ok);
    void forget_project();
    void focus_canvas() { wantsCanvas_ = true; }
    bool focused(const toolui::Ui& ui) const;
    bool dragging() const;
    // The picture is not the drawing as it is yet.
    bool picture_pending() const;

    // The nodes of the last build, by what an autotest calls them ("vec:canvas", "vec:tool:Pen").
    const std::vector<std::pair<std::string, std::string>>& nodes() const { return nodes_; }
    std::string node(const std::string& name) const;  // "": not declared
    // Where a point of the drawing is on screen, logical units of the window.
    Vec2 drawing_to_window(const toolui::Ui& ui, double x, double y) const;
    Vec2 canvas_size() const { return canvasSize_; }  // logical units, of the last build
    double zoom() const { return view_.canvas.zoomX; }
    double raster_ms() const { return rasterMs_; }  // of the last picture

    const VectorRenderer& renderer() const { return renderer_; }
    VectorRenderer& renderer() { return renderer_; }
    // The part of the drawing the picture on screen shows; no area when there is none.
    VecRect picture_region() const { return pictures_[front_].width() > 0 ? shownRegion_ : VecRect{}; }

private:
    struct Shapes;  // the shapes as the canvas reads them
    struct Layers;  // the tree of elements
    struct Tool;    // what the pointer and the keyboard do on the canvas
    struct Drag;    // of one gesture

    void track(const std::string& name, std::string nodeId) { nodes_.emplace_back(name, std::move(nodeId)); }
    void toolbar(toolui::Ui& ui, const VectorHost& host);
    void new_drawing(toolui::Ui& ui, const VectorHost& host, const std::string& anchor);
    void snap_popup(toolui::Ui& ui, const VectorHost& host, const std::string& anchor);
    void tools(toolui::Ui& ui, const VectorHost& host);
    void actions(toolui::Ui& ui, const VectorHost& host);
    void node_actions(toolui::Ui& ui, const VectorHost& host);
    void status(toolui::Ui& ui, const VectorHost& host);
    // vector_panel_side.cpp
    void side(toolui::Ui& ui, const VectorHost& host);
    void layers(toolui::Ui& ui, const VectorHost& host);
    void inspector(toolui::Ui& ui, const VectorHost& host);
    void paint_row(toolui::Ui& ui, const VectorHost& host, const char* prop, const std::string& current);
    // A value of the selection that a widget is changing: shown while it changes (a small drawing), ONE Undo step when
    // it ends.
    void
    forget_edit(VectorModel* model);  // what a field holds that the drawing does not have; the preview with a model
    void live(const VectorHost& host, const std::string& id, const toolui::WidgetResult& r, const toolui::Text& label,
              const std::function<bool()>& preview, const std::function<VectorEditOutcome()>& apply);
    void shape_params(toolui::Ui& ui, const VectorHost& host);
    // vector_panel_canvas.cpp
    void canvas(toolui::Ui& ui, const VectorHost& host);
    void fit(toolui::CanvasView& shown, Vec2 sizePx, float scale) const;
    void zoom_to(double to);
    void cancel_gesture(VectorModel& model);
    void press(toolui::CanvasPoint at, std::uint8_t modifiers, int presses);
    void move(toolui::CanvasPoint at);
    void release();
    bool key(const toolui::FieldInput& in);
    bool wants_escape() const;
    void pick_tool(VectorModel& model, VectorTool tool);
    void underlay(toolui::CanvasPainter& painter);
    void overlay(toolui::CanvasPainter& painter);
    void schedule_picture(toolui::Ui& ui, const VectorHost& host);
    bool take_picture();
    bool drag_busy() const;
    void reset_shapes();
    void reset_drag();  // forgets the gesture under way, as it is
    void delete_nodes(VectorModel& model);
    static std::shared_ptr<Layers> make_layers();
    void changed() { ++drawn_; }  // what is drawn over the picture is something else

    PictureStore& store_;
    VectorViewState view_;
    std::vector<std::pair<std::string, std::string>> nodes_;
    std::string root_;  // the panel's node
    std::string canvasId_;
    bool wantsCanvas_ = false;
    const VectorHost* host_ = nullptr;  // only while declare() runs
    VectorModel* model_ = nullptr;      // the host's, of the last declare()

    std::unique_ptr<Shapes> shapes_;
    std::shared_ptr<Layers> layers_;
    std::unique_ptr<Tool> tool_;
    std::unique_ptr<Drag> drag_;
    std::uint64_t drawn_ = 1;
    std::uint64_t seenRevision_ = 0, seenSelection_ = 0;
    Vec2 canvasSize_;
    toolui::CanvasPoint pointer_;  // under the pointer, while hovered_
    bool hovered_ = false;
    std::string hot_;                        // the shape under it
    std::uint8_t held_ = 0, movedWith_ = 0;  // mods:: bits of the press that goes on, and at its last move
    toolui::Selection canvasSelection_;      // the model's, as the canvas walks it with the keyboard
    std::uint64_t filesSeen_ = 0;
    bool filesLooked_ = false;

    // the picture
    VectorRenderer renderer_;
    ImagePicture pictures_[2];  // the one on screen and the one being sent
    int front_ = 0;
    VecRect shownRegion_, askedRegion_;
    std::uint64_t shownRevision_ = 0, askedRevision_ = 0;
    double askedZoom_ = 0;
    bool asked_ = false;
    double viewChangedAt_ = -1;  // the view moved and the picture waits for it to be still
    double seenView_[3] = {0, 0, 0};
    std::shared_ptr<const std::string> svgCopy_;
    std::uint64_t svgCopyRevision_ = 0;
    VectorPictureDone uploading_;
    double rasterMs_ = 0;

    // inspector and popups
    std::string previewing_;  // the field whose drag is being previewed
    std::string editing_;     // the field that holds a value the drawing does not have yet
    double editedNumber_ = 0;
    std::string editedText_;
    // what the inspector's fields are of: another selection gives up what was being done in them
    std::vector<std::string> inspected_;
    std::string inspectedPath_;
    std::uint64_t inspectedPicks_ = 0, inspectedCount_ = 0;
    std::string renameNext_;  // the row whose rename starts at the next build
    std::string newOpen_, snapOpen_, actionOpen_, paintOpen_;
    toolui::Selection layerSelection_;
    toolui::OpenKeys openGroups_;
    std::uint64_t layerSelectionSeen_ = 0;
    std::string hoverRef_;  // the element under the pointer in the tree
};

}  // namespace fa::editor
