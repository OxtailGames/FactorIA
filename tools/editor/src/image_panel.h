// The Image panel (docs/editor/EDITOR_PANELS.md, "Image panel"): the canvas and its tools, the layers, the inspector of a
// layer, palette, frames, the art tools and the art check. It asks its host for everything else and knows no editor:
// tools/editor/tests/image_panel_tests.cpp covers it. Every change of a document is a command of the ImageModel.
#pragma once

#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <mutex>
#include <optional>
#include <set>
#include <string>
#include <utility>
#include <vector>

#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/pickers.h"
#include "art_check_model.h"
#include "file_thumbnails.h"
#include "image_feed.h"
#include "image_light.h"
#include "image_model.h"
#include "image_provider.h"

namespace fa::editor {

// The lit preview is drawn from at most this many pixels on the picture's long side: the lighting pass runs on the CPU
// for every move of the light.
inline constexpr int kLitMaxSide = 640;
// The terrain map of a tileset is sent to be drawn over at most this many pixels on the long side.
inline constexpr int kTerrainMaxSide = 1024;

struct ImageHost {
    ImageModel* model = nullptr;                          // the editor's; the panel does nothing without one
    bool editable = true;                                 // false while the game runs
    std::function<std::vector<std::string>()> documents;  // the *.image.json of the project, relative
    std::function<bool(const std::string& rel)> open;     // opens one (and calls ImagePanel::opened)
    std::function<CommandResult(const std::string& name, const Json& args)> command;  // the model is told of it
    std::function<void(const toolui::Text& message, int level)> notify;
    std::function<void(const ImageEditOutcome&)> edited;  // every edit ends here: the Undo step, or why it failed
    std::function<void()> filesChanged;
    std::function<void()> save;
    std::function<void(const std::string& document, const std::string& layer)> editVector;
    std::function<std::string(const std::string& command, const std::string& field)> help;  // of a command's field
    // Another number when files of the project changed: the open document is looked at again. None: at every update.
    std::function<std::uint64_t()> filesRevision;
    toolui::ColorAt dropper;            // the editor's eyedropper; none: the colour has no button for it
    ImageProvider* provider = nullptr;  // none: no buttons of the image provider
};

// What the panel keeps that is not a widget's own.
struct ImageViewState {
    ImageTool tool = ImageTool::Brush;
    ImageBrushSettings brush;
    int secondaryIndex = 1;
    Color secondaryColor = Color::white();
    ImageWandSettings wand;
    SelectOp selectOp = SelectOp::Replace;
    float selectionPx = 2;
    bool tint = false;
    bool nearest = true;       // of the next transform
    float zoom = 1;            // logical units per pixel of the picture
    float panX = 0, panY = 0;  // of the picture's corner, logical units from the canvas's
    bool fitNext = true;
    bool showGrid = true;
    int gridMajor = 8;
    bool tiled = false;
    bool checker = true;
    bool playing = false;
    bool terrainOpen = true;
    // the picture lit by a layer used as its normal map
    bool lit = false;
    std::string litLayer;
    bool litOrbit = false, litFlipGreen = false;
    float litHeight = 40, litIntensity = 1;
    float litX = -1, litY = -1;  // of the lamp, pixels of the picture
    std::string litWhy;
    // art tools
    bool artOpen = false;
    int gridMinCell = 2, gridMaxCell = 64;
    float gridMinConfidence = 0.5f;
    ImageModel::PixelGridInfo grid;
    std::string gridKey, artError;
    // the popups
    std::string newDocName = "art/new";
    int newDocSize = 64;
    int resizeWidth = 0, resizeHeight = 0, resizeAnchor = 4;
    std::string paletteHex = "#808080", paletteName;
    int selectedOp = -1;
    bool selectedOpEffect = false;
    std::string openError;
    // what the last build of the canvas drew
    bool gridDrawn = false, tiledDrawn = false, litDrawn = false;
    float canvasW = 0, canvasH = 0;  // logical units
};

class ImagePanel {
public:
    // `pictures` outlives the panel. Not threaded: the picture is composed where it is asked for.
    explicit ImagePanel(PictureStore& pictures, bool threaded = true);
    ~ImagePanel();
    ImagePanel(const ImagePanel&) = delete;
    ImagePanel& operator=(const ImagePanel&) = delete;

    // One build of the panel, in front. `ui.invalidate()` and `wake_in` ask for what comes next.
    void declare(toolui::Ui& ui, const ImageHost& host);
    // Once a frame while it is in front, also with no build: what the worker finished, playback, the files on disk.
    // True: what it shows changed, build again.
    bool update(toolui::Ui& ui, const ImageHost& host);
    // Not in front: a gesture half way is given up.
    void idle(const ImageHost& host);

    ImageViewState& view() { return view_; }
    // A document was opened (or failed to): what belonged to the one before is let go.
    void opened(ImageModel& model, bool ok);
    void forget_project();
    void focus_canvas() { wantsCanvas_ = true; }
    bool focused(const toolui::Ui& ui) const;
    bool dragging() const { return drag_ != Drag::None; }

    ArtCheckUi& art() { return art_; }
    void open_art_check(std::string path, const ImageHost& host);

    // The nodes of the last build, by what an autotest calls them ("img:canvas", "img:tool:brush").
    const std::vector<std::pair<std::string, std::string>>& nodes() const { return nodes_; }
    std::string node(const std::string& name) const;  // "": not declared
    // Where a point of the picture is on screen, logical units of the window.
    Vec2 image_to_window(const toolui::Ui& ui, float x, float y) const;
    // The picture under a point of the window (pixels of the framebuffer), for the eyedropper; none outside it.
    std::optional<Color> sample(const toolui::Ui& ui, const ImageModel& model, Vec2 windowPixel) const;
    const ImageFeed& feed() const { return feed_; }
    const ImageLight& light() const { return light_; }  // the Light preview's picture
    bool previews_pending() const;                      // a thumbnail or the picture is still on its way

private:
    enum class Drag { None, Stroke, Rect, Ellipse, Lasso, Move, Pan, TransformMove, TransformScale, TransformRotate };
    struct Tree;  // the layers as the tree reads them
    // What the thumbnails are made of: the thread reads it, the panel writes it.
    struct ThumbSource {
        std::mutex mutex;
        std::shared_ptr<const ImageDocument> doc, shell;  // the document, and it without its layers
        ImageRenderOptions options;
    };

    void schedule(toolui::Ui& ui, const ImageHost& host);
    void track(const std::string& name, std::string nodeId) { nodes_.emplace_back(name, std::move(nodeId)); }
    void toolbar(toolui::Ui& ui, const ImageHost& host);
    void new_document(toolui::Ui& ui, const ImageHost& host, const std::string& anchor);
    void resize_popup(toolui::Ui& ui, const ImageHost& host, const std::string& anchor);
    void tools(toolui::Ui& ui, const ImageHost& host);
    void options(toolui::Ui& ui, const ImageHost& host);
    void light_row(toolui::Ui& ui, const ImageHost& host);
    void palette(toolui::Ui& ui, const ImageHost& host);
    void frames(toolui::Ui& ui, const ImageHost& host);
    void status(toolui::Ui& ui, const ImageHost& host);
    void side(toolui::Ui& ui, const ImageHost& host);
    void layers(toolui::Ui& ui, const ImageHost& host);
    void art_tools(toolui::Ui& ui, const ImageHost& host);
    void terrain(toolui::Ui& ui, const ImageHost& host);
    void inspector(toolui::Ui& ui, const ImageHost& host);
    void operations(toolui::Ui& ui, const ImageHost& host, bool effect);
    void art_check(toolui::Ui& ui, const ImageHost& host);
    void provider_buttons(toolui::Ui& ui, const ImageHost& host);
    void provider_dialog(toolui::Ui& ui, const ImageHost& host);

    // canvas (image_panel_canvas.cpp)
    void canvas(toolui::Ui& ui, const ImageHost& host);
    void canvas_input(const ImageHost& host, const toolui::Response& r);
    void press(const ImageHost& host, const toolui::FieldInput& in);
    void move(const ImageHost& host, float fx, float fy, std::uint8_t modifiers);
    void release(const ImageHost& host, float fx, float fy, std::uint8_t modifiers);
    void cancel_gesture(ImageModel& model);
    void key(const ImageHost& host, const toolui::FieldInput& in);
    void fit(const ImageModel& model, float width, float height);
    void zoom_at(float factor, float x, float y);
    void pick_tool(ImageModel& model, ImageTool tool);
    void draw(toolui::Ui& ui, const ImageHost& host, toolui::Canvas& out, float scale, bool hovered);
    bool upload_overlays(const ImageHost& host);  // tint, terrain, lit: true while there is more to send
    std::optional<std::pair<float, float>> image_at(float x, float y) const;  // of a point of the canvas, logical

    PictureStore& store_;
    ImageFeed feed_;
    ImageViewState view_;
    ArtCheckUi art_;
    std::vector<std::pair<std::string, std::string>> nodes_;
    std::string root_;  // the panel's node
    std::string canvasId_;
    bool wantsCanvas_ = false;

    // gesture
    Drag drag_ = Drag::None;
    bool secondaryDrag_ = false;
    float pressX_ = 0, pressY_ = 0;  // pixels of the picture
    float lastX_ = 0, lastY_ = 0;
    float mouseX_ = -1, mouseY_ = -1;              // pixel under the pointer, -1: none
    float pointerX_ = 0, pointerY_ = 0;            // pointer in the canvas, logical
    int movedX_ = 0, movedY_ = 0;                  // of a Move gesture, applied
    std::vector<std::pair<float, float>> points_;  // lasso, polygon
    bool polygonOpen_ = false;
    SelectOp dragOp_ = SelectOp::Replace;
    int tfStartDx_ = 0, tfStartDy_ = 0, tfDirX_ = 0, tfDirY_ = 0;
    float tfStartRotate_ = 0, tfStartAngle_ = 0;
    double tfStartScaleX_ = 1, tfStartScaleY_ = 1;

    // overlays
    ImagePicture tintPicture_, terrainPicture_, litPicture_;
    Image tintImage_;
    std::uint64_t tintRevision_ = 0;
    int tintRow_ = 0;
    std::uint64_t terrainRevision_ = 0, litRevision_ = 0;  // of the picture the terrain was made of; of light_'s sent
    ImageLight light_;
    struct TerrainSheet {
        Image picture;              // at most kTerrainMaxSide on the long side: what is sent to be drawn
        int width = 0, height = 0;  // of the whole map
    };
    BackgroundJob<TerrainSheet> terrain_;
    void show_terrain(const TerrainSheet& sheet);
    int terrainW_ = 0, terrainH_ = 0;
    double antsPhase_ = 0, antsAt_ = 0, playAt_ = 0, playClock_ = 0;
    std::uint64_t filesSeen_ = 0;
    bool filesLooked_ = false, feeding_ = false, overlaysPending_ = false;
    bool overlaysFresh_ = false;  // a lit picture or a terrain map arrived: update() asks for a frame
    bool fed_ = false;            // the last build composed: update() leaves it to the next one
    int shownFrame_ = -1;         // the frame the strip has in sight
    int providerSeconds_ = -1;

    // layers
    std::unique_ptr<Tree> tree_;
    toolui::Selection layerSelection_;
    toolui::OpenKeys openGroups_;
    std::shared_ptr<ThumbSource> thumbSource_;
    FileThumbnails thumbs_;
    std::map<std::uint32_t, std::uint64_t> thumbTextures_;  // FileThumbnails' texture -> the store's
    std::uint32_t nextThumb_ = 1;
    std::uint64_t thumbRevision_ = 0;
    std::string thumbDoc_;
    std::map<std::string, std::uint64_t> thumbStamps_, thumbBumps_;  // by layer path (image_layer_stamp)
    bool threaded_ = true;

    // inspector and popups
    std::string previewing_;  // the field whose drag is being previewed
    std::string newOpen_, resizeOpen_, paletteOpen_;
    std::string addMenu_;        // which "+ Add" or "..." of the side column is open
    bool providerOpen_ = false;  // the dialog that asks for the prompt
    std::vector<std::string> recentDocs_;
    std::uint64_t docsRevision_ = 1;
    std::map<std::string, std::string> jsonDraft_;
};

}  // namespace fa::editor
