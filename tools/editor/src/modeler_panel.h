// The Model panel (docs/editor/EDITOR_ANIMATION.md, "Model panel"): the tree of operations of a *.model.json, its
// picture, and a column with the parameters, the parts, the knobs, the brush, the outline tool, the comparison with a
// reference and the two models before and after. It asks its host for everything else and knows no editor:
// tools/editor/tests/model_panel_tests.cpp covers it. What it shows is kept in ModelerUi (modeler_ui.h), which the
// editor owns; every change of the document goes through ModelerModel. Its pictures are drawn on a thread
// (modeler_view.h), so building it costs the same for a model of a hundred triangles and of a million.
#pragma once

#include <array>
#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/json.h"
#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/canvas.h"
#include "fa/toolui/widgets/menus.h"
#include "fa/toolui/widgets/pickers.h"
#include "image_picture.h"
#include "model_paint_tool.h"
#include "modeler_ui.h"
#include "modeler_view.h"

namespace fa::editor {

// The files of the project the panel offers, project-relative and sorted. `revision` is another number when they are.
struct ModelFileLists {
    std::vector<std::string> documents;  // the *.model.json under assets/
    std::vector<std::string> pictures;   // the textures: a reference picture, a stencil
    std::vector<std::string> models;     // .glb, .gltf and *.model.json under assets/: the two of a comparison
    std::uint64_t revision = 0;
};

struct ModelPanelHost {
    ModelerModel* model = nullptr;  // the editor's; the panel does nothing without one
    std::function<ModelPaintTool&()> paint;
    std::function<ModelerCompare&()> pair;
    std::function<const ModelFileLists&()> files;
    std::function<void(const toolui::Text& message, int level)> notify;
    std::function<void(const ModelerEditOutcome&)> edited;  // every edit ends here: the Undo step, or why it failed
    std::function<void(const ModelPaintOutcome&)> painted;  // the same of a stamp or a layer edit
    std::function<void(const std::string& rel)> open;       // another document
    std::function<void()> save, check;                      // both run aside: `commandBusy` while they do
    std::function<bool()> commandBusy;
    std::function<bool()> baking;  // Save is reading the files: nothing changes the model or its paint meanwhile
    // Once a frame: the evaluation that arrived, the brush's workers, the file on disk.
    std::function<void()> tick;
    std::function<bool()> editing;  // false while the game runs
    std::function<void()> startTree, cancelTree, cancelVariants, startCompare, cancelCompare;
    std::function<void(const std::vector<std::string>& vary)> startVariants;
    std::function<double()> treeSeconds, variantsSeconds, compareSeconds;  // of the run in course
    toolui::ColorAt dropper;                                               // the editor's eyedropper
};

class ModelPanel {
public:
    // `state` and `pictures` outlive the panel. threaded = false: the pictures are drawn inside declare() (tests).
    ModelPanel(ModelerUi& state, PictureStore& pictures, bool threaded = true);
    ~ModelPanel();
    ModelPanel(const ModelPanel&) = delete;
    ModelPanel& operator=(const ModelPanel&) = delete;

    // One build of the panel, in front.
    void declare(toolui::Ui& ui, const ModelPanelHost& host);
    // Once a frame while it is in front, also with no build: what arrived. True: what it shows changed, build again.
    bool update(toolui::Ui& ui, const ModelPanelHost& host);
    // Not in front: a gesture half way is given up and no picture is made.
    void idle(const ModelPanelHost& host);
    // Only the brush's controls, over the model document `doc`: the Model paint section of the scene. nodes() is theirs.
    void declare_paint(toolui::Ui& ui, const ModelPanelHost& host, const std::string& doc);
    // The document was opened, closed or changed from outside the panel (Undo): what was half done goes.
    void document_changed(const ModelPanelHost& host);
    void open_pair(const ModelPanelHost& host, const std::string& before, const std::string& after);

    void focus_canvas() { wantsCanvas_ = true; }
    bool focused(const toolui::Ui& ui) const;
    // The nodes of the last build, by what an autotest calls them ("mod:save", "mod:view").
    const std::vector<std::pair<std::string, std::string>>& nodes() const { return nodes_; }
    std::string node(const std::string& name) const;  // "": not declared
    // A picture is being drawn or waits to be (the autotest waits for it).
    bool drawing() const;
    void set_threaded(bool on);

private:
    struct Tree;   // the operation tree as the tree widget reads it
    struct Parts;  // the parts of the model as the list widget reads them
    // The texture of one picture, kept while the size stays.
    struct Shown {
        PictureStore* store;
        std::uint64_t texture = 0, subject = 0;
        int width = 0, height = 0;
        explicit Shown(PictureStore& s) : store(&s) {}
        Shown(const Shown&) = delete;
        Shown& operator=(const Shown&) = delete;
        ~Shown() { drop(); }
        void drop();
        bool show(const Image& image);
        std::uint32_t view() const { return texture ? store->view(texture) : 0; }
    };

    void track(const std::string& name, std::string nodeId) { nodes_.emplace_back(name, std::move(nodeId)); }
    // modeler_panel.cpp: the frame, the toolbar, New tree and the tree column
    void toolbar(toolui::Ui& ui, const ModelPanelHost& host);
    void tree_bar(toolui::Ui& ui, const ModelPanelHost& host);
    void tree_column(toolui::Ui& ui, const ModelPanelHost& host);
    void operations(toolui::Ui& ui, const ModelPanelHost& host);
    void findings(toolui::Ui& ui, const ModelPanelHost& host);
    bool can_edit(const ModelPanelHost& host) const;  // Edit, and no stroke is being written
    // modeler_panel_view.cpp: the picture, what is drawn over it and the mouse on it
    void view_column(toolui::Ui& ui, const ModelPanelHost& host);
    void view_bar(toolui::Ui& ui, const ModelPanelHost& host);
    void canvas(toolui::Ui& ui, const ModelPanelHost& host);
    void canvas_input(toolui::Ui& ui, const ModelPanelHost& host, const std::string& id);
    void outline_sync(ModelerModel& m);
    void outline_view(ModelerModel& m, ModelViewOptions& options);
    void outline_write(const ModelPanelHost& host, const OutlineWrite& write);
    void outline_overlay(toolui::Ui& ui, toolui::CanvasPainter& painter, const ModelViewCamera& camera);
    void brush_overlay(toolui::Ui& ui, toolui::CanvasPainter& painter, const ModelViewCamera& camera,
                       const ModelPanelHost& host);
    void pair_view(toolui::Ui& ui, const ModelPanelHost& host);
    // modeler_panel_side.cpp: parameters, parts, knobs and variants
    void side(toolui::Ui& ui, const ModelPanelHost& host);
    void params_section(toolui::Ui& ui, const ModelPanelHost& host);
    void parameter(toolui::Ui& ui, const ModelPanelHost& host, const Json& field, const Json& shown);
    void bound_parameter(toolui::Ui& ui, const ModelPanelHost& host, const std::string& key, const Json& value,
                         const std::vector<ModelerBinding>& bindings);
    void bind_button(toolui::Ui& ui, const ModelPanelHost& host, const Json& field, const Json& shown);
    void bind_form(toolui::Ui& ui, const ModelPanelHost& host, const Json& field, const Json& shown);
    void parts_section(toolui::Ui& ui, const ModelPanelHost& host);
    void knobs_section(toolui::Ui& ui, const ModelPanelHost& host);
    void knob_value(toolui::Ui& ui, const ModelPanelHost& host, const ModelKnob& knob);
    void knob_form(toolui::Ui& ui, const ModelPanelHost& host);
    void variants_form(toolui::Ui& ui, const ModelPanelHost& host);
    // modeler_panel_more.cpp: the brush, the outline, the reference and the two models
    void paint_section(toolui::Ui& ui, const ModelPanelHost& host);
    void paint_controls(toolui::Ui& ui, const ModelPanelHost& host, const std::string& doc);
    void paint_layers(toolui::Ui& ui, const ModelPanelHost& host, const std::string& doc);
    void refresh_options(const ModelFileLists& files);  // the drop down lists, when the project's files changed
    void outline_section(toolui::Ui& ui, const ModelPanelHost& host);
    void compare_section(toolui::Ui& ui, const ModelPanelHost& host);
    void pair_section(toolui::Ui& ui, const ModelPanelHost& host);
    void view_modes(toolui::Ui& ui, const std::string& prefix, ModelViewMode mode,
                    const std::function<void(ModelViewMode)>& set);
    void legend(toolui::Ui& ui, ModelViewMode mode);

    // What changes what the panel shows: update() compares it with the last one.
    std::uint64_t stamp(const ModelPanelHost& host) const;
    ModelPictureRequest request(toolui::Ui& ui, const ModelPanelHost& host, int width, int height);
    void follow_atlas(const Image& painted);  // atlas_ becomes what `painted` is
    ModelViewOptions view_options(const ModelPanelHost& host, int width, int height);

    ModelerUi& u_;
    PictureStore& store_;
    ModelPictureMaker picture_, panes_[2];
    Shown shown_, paneShown_[2], diff_;
    std::vector<std::pair<std::string, std::string>> nodes_;
    std::string root_, viewId_, shownPath_;
    bool wantsCanvas_ = false, narrow_ = false;
    int viewRows_ = -1;  // which rows are above the view, to ask for the picture once they are laid out
    std::uint64_t serial_ = 1, stamp_ = 0, filesRevision_ = ~std::uint64_t{0};
    std::uint64_t diffSerial_ = 0;
    std::uint64_t paneWanted_[2] = {}, paneWantedRevision_[2] = {};  // what each pane last asked for
    // the tree, read again when the document changes
    std::unique_ptr<Tree> tree_;
    std::unique_ptr<Parts> parts_;
    toolui::Selection selection_, partsSelection_;
    std::string seenSelected_;
    // the drop down lists, made again when the files of the project change
    std::vector<toolui::DropOption> documentOptions_, pictureOptions_, modelOptions_, newOpOptions_;
    // the picture: its logical size and the pixels per point of the last build
    Vec2 viewSize_{}, paneSize_{};
    float scale_ = 1.0f;
    float treeWidth_ = 260.0f, sideWidth_ = 320.0f;  // logical, from the panel's width
    double wheeled_ = -1.0;  // ui time of the last wheel step: the view counts as moving for a moment after it
    // the painted channel as the picture thread reads it: two copies in turn, so a stroke writes into the one nobody
    // reads only what changed, and never allocates or copies the whole atlas (64 MB at 4096) each picture
    struct AtlasCopy {
        std::shared_ptr<Image> image;
        PaintTiles stale;   // what the tool's picture has that this copy has not
        bool whole = true;  // ...or all of it
    };
    std::array<AtlasCopy, 2> atlases_;
    std::size_t atlasSlot_ = 0;
    std::shared_ptr<const Image> atlas_;  // the copy in use
    std::uint64_t atlasRevision_ = ~std::uint64_t{0};
    // what the pointer does on the view
    bool orbiting_ = false, panning_ = false, pressed_ = false;
    Vec2 pointerAt_{};  // picture pixels
    bool pointerOn_ = false;
    std::string liveField_;  // "pointer#key" of the parameter being dragged ("" = none)
    std::string liveKnob_;   // ...and the knob
    bool liveSeen_ = false;
};

}  // namespace fa::editor
