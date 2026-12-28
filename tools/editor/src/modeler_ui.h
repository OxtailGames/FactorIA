// The state of the Model panel (modeler_panel.h): which node and part are picked, how the viewport looks at the model and the
// findings of the last check. The editor owns it: the scene's paint window, the camera and the autotest read it too. The rules
// that need no window (the document, the edits, the evaluation, the undo steps) are in modeler_model.h.
#pragma once

#include <array>
#include <cstdint>
#include <map>
#include <memory>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/image.h"
#include "fa/core/json.h"
#include "fa/core/math.h"
#include "model_paint_tool.h"
#include "modeler_before_after.h"
#include "modeler_model.h"
#include "outline_draw.h"

namespace fa::editor {

// The names model.compare_reference accepts for `view` (assets_model_compare.cpp, named_views), front first.
inline constexpr const char* kModelCompareViews[] = {"front", "back", "left", "right", "three_quarter", "top"};
inline constexpr int kModelCompareViewCount =
    static_cast<int>(sizeof kModelCompareViews / sizeof kModelCompareViews[0]);

struct ModelerUi {
    std::unique_ptr<ModelerModel> model;
    std::string openError;  // why the file the user asked for could not be opened
    bool focused = false;
    double lastPoll = -100.0;  // Editor::time_ of the last look at the file on disk
    std::uint64_t seen = 0;

    // ---- what is picked
    std::string selected;       // the pointer of the node picked in the tree ("" = none)
    std::string highlight;      // the part drawn in the accent colour in the viewport ("" = none)
    std::string newOp = "box";  // the operation the Add button makes

    // ---- the viewport
    float yaw = 30.0f, pitch = 20.0f;  // degrees
    float zoom = 1.0f;
    bool shaded = true, wireframe = true, orthographic = false, ground = true, figure = false;
    bool dragging = false;          // the mouse is orbiting the model
    bool showPair = false;          // the canvas shows the two models of "Before and after" instead of the document
    bool sideOpen = false;          // a narrow panel: the side column is in front of the tree
    Rect viewRect;                  // the picture in framebuffer pixels of the window (last build)
    std::uint64_t renderCount = 0;  // pictures shown so far (the autotest waits for it to change)
    double renderMs = 0;            // what the last one took on its thread
    bool hasPicture = false;        // the view shows a picture of the open document
    int pictureWidth = 0;           // its width in pixels
    float viewK = 1.0f;             // canvas pixels per pixel of the picture's camera (the autotest aims with it)

    // ---- paint mode (model_paint_panel.cpp): the left button paints, the other two orbit
    std::unique_ptr<ModelPaintTool> paint;  // made on first use
    bool painting = false;
    bool paintPicking = false, paintPlacing = false;  // the next click picks a value, or places the stencil
    bool paintArmed = false;               // the left button is down and the stroke has not met the model yet
    float paintLastX = 0, paintLastY = 0;  // where the mouse was on the last frame of a stroke
    std::optional<PaintHit> paintHit;      // where the brush touches the model
    std::string paintAdding;               // the new layer that is being written: its name is cleared once it is there
    std::string paintNewLayer, paintRemove;  // the name typed for a new layer; the layer asked to be removed
    std::string paintLayerName;              // the layer whose opacity the slider holds
    float paintLayerOpacity = 1;
    bool paintLayerEditing = false;

    // ---- drawing outlines: the left button draws, the other two pan
    struct Outline {
        bool on = false;
        OutlineDraw tool;
        OutlineView view = OutlineView::Front;
        int step = 3;  // of the grid steps in the panel: 0 is off, 3 is 10 cm
        float zoom = 1;
        Vec3 center{};           // the middle of the view, which does not follow the model while drawing
        float radius = 1.5f;     // what the view holds, in metres
        std::string path;        // the document the drawing belongs to
        std::string framedNode;  // the edited node ("" = a new outline) and the view the framing was made for
        int framedView = -1;
        bool keepFrame = false;  // the next change of node keeps the view (after drawing one, or New outline)
    } outline;

    // ---- parameters
    std::string textKey, text;  // the text field being typed in (its key) and what it holds
    bool overwriteBaked = false;
    // The "bind to a knob" popup of a parameter: of which field, and what is picked in it.
    std::string bindKey;
    int bindIndex = 0;  // the entry of a list the knob feeds (0 = x, 1 = y, 2 = z)
    double bindScale = 1, bindOffset = 0;

    // ---- knobs and variants
    std::string knobText, knobTextKey;  // the text knob being typed in (its key) and what it holds
    std::string knobPendingName;  // a colour knob changed and not yet written (written when the mouse is released)
    Json knobPending;             // ...and the value it will get
    bool knobNewOpen = false;     // the "+ Knob" form
    std::string knobNewName, knobNewDoc, knobNewText;
    int knobNewType = 0;  // 0 number, 1 switch, 2 colour, 3 text
    double knobNewDefault = 1, knobNewMin = 0, knobNewMax = 10;
    bool knobNewRange = true, knobNewBool = false;
    std::array<float, 3> knobNewColour{1.0f, 1.0f, 1.0f};
    std::string knobFormError;  // what the last "Add knob" got refused for
    bool variantsOpen = false;  // the "Variants..." form
    int variantsCount = 4, variantsSeed = 1;
    std::map<std::string, bool> variantsVary;  // knob name -> varies (absent: every knob but a switch)
    bool variantsOverwrite = false;
    int variantsStage = 0;                   // 0 idle, 1 model.variants running, 2 review.sheet running
    std::string variantsDoc, variantsLabel;  // the document the run is for, and what its sheet is called
    std::string variantsMessage;
    bool variantsBad = false;

    // ---- New tree: tree.create runs in a child factoria, its bake takes seconds
    int treePreset = 0;    // an index into modeler_tree_presets()
    int treeSeed = 1;      // 0 to 2147483647
    float treeHeight = 0;  // metres; 0 = the preset's
    bool treeImpostor = false;
    Rng treeRng{0x7472656573656564ULL};  // the dice button's chain: a fixed start, no clock (modeler_dice_seed)
    bool treeRunning = false;            // tree.create runs
    std::string treeDoc, treeProject;    // the document it makes, and the project it runs for
    std::string treeOpenAtStart;         // the document the panel had open when Create was pressed ("" = none)
    std::string treeMessage;             // what the last run said (a teaching error, or what it made)
    bool treeBad = false;
    std::uint64_t treeCount = 0;  // results taken so far (the autotest waits for it to change)

    // ---- compare with a reference picture
    struct CompareChoice {
        std::string image;  // project-relative reference picture ("" = none picked)
        int view = 0;       // index into the view names model.compare_reference accepts (front first)
    };
    std::map<std::string, CompareChoice>
        compareChoice;                      // document path -> what was picked for it (kept while the editor runs)
    bool compareOpen = false;               // the "Compare with reference..." section
    bool compareRunning = false;            // model.compare_reference runs in a child factoria
    std::string compareDoc;                 // the document the running or shown comparison is for
    std::string compareImage, compareView;  // what it compared (the picks can change while it runs)
    std::uint64_t compareRev = 0;           // doc_revision() of the document when it started
    Json compareResult;                     // the command's result (null: none yet)
    std::string compareMessage;             // a teaching error, or "cancelled"
    bool compareBad = false;
    std::shared_ptr<const Image> compareDiff;  // the difference picture
    std::uint64_t compareDiffSerial = 0;       // another for every one of them (and for none)
    bool compareShown = false;                 // the panel has it on screen
    std::uint64_t compareCount = 0;            // results taken so far (the autotest waits for it to change)

    // ---- before and after: two models from one camera
    std::unique_ptr<ModelerCompare> pair;  // made on first use
    std::string pickBefore, pickAfter;     // the two pickers' text
    // Whether the .glb and the .lod1.glb the compare buttons name exist: looked up when the .glb path changes and when the
    // files of the project do, not at every build (a file system call each).
    std::string compareButtonsFor;
    std::uint64_t compareButtonsSeen = 0;
    bool haveCompareGlb = false, haveCompareLod = false;
    std::uint64_t paneRenders[2] = {0, 0};   // pictures shown so far, by pane (the autotest waits for them to change)
    std::uint64_t paneRevision[2] = {0, 0};  // the ModelerCompare::revision() each pane's picture was made for
    bool hashPanes = false;                  // the autotest compares the pictures; nobody else pays for it
    std::uint64_t paneHash[2] = {0, 0};      // a hash of each pane's pixels, with hashPanes
    Rect paneRect[2];                        // the panes in framebuffer pixels of the window (last build)
    bool paneDragging = false;               // the mouse is orbiting over either pane

    // ---- the last model.check
    Json check;
    std::string checkError;
    std::uint64_t checkRev = ~0ULL;  // doc_revision() the findings were made for
};

}  // namespace fa::editor
