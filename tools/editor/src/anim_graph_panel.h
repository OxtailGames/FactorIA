#pragma once
// The "Graph" view of the Animation panel on the editor's own toolkit (docs/editor/EDITOR_ANIMATION_GRAPH.md): a
// *.animgraph.json file, or the inline fields of one Animator, as a diagram with forms beside it. Every edit is one
// animator.* call (anim_graph_model.cpp) and one step of Undo. The diagram and its gestures are anim_graph_view.h; the
// forms beside it are anim_graph_forms.cpp.
#include <cstddef>
#include <cstdint>
#include <filesystem>
#include <future>
#include <map>
#include <memory>
#include <optional>
#include <set>
#include <string>
#include <utility>
#include <vector>

#include "anim_graph_model.h"
#include "anim_graph_view.h"
#include "fa/scene/skeleton.h"
#include "fa/toolui/menu_model.h"
#include "fa/toolui/widgets/canvas.h"
#include "fa/toolui/widgets/menus.h"

namespace fa::editor {

class Editor;
struct AnimGraphBones;  // the bone tree of a mask (anim_graph_forms.cpp)

Json anim_graph_strings();  // the texts of the panel (anim_graph_strings.cpp)

class AnimGraphPanel {
public:
    explicit AnimGraphPanel(Editor& ed);
    ~AnimGraphPanel();

    // Shows the graph file `graph` ("": the inline fields of `entity`); `live` is the running entity to watch.
    bool open(const std::string& graph, const std::string& entity, const std::string& live = "");
    // An undo or redo step of an edit of a graph: {"$animgraph": args of animator.restore}.
    void apply_undo(const Json& entry, bool forward);

    void declare(toolui::Ui& ui);
    // The panel takes more room the first time the view is chosen.
    void prepare_window();
    // Once per frame while the panel is shown: the files, the running machine and a pending check.
    void update(double now);
    void focus() { wantsFocus_ = true; }
    // A drag or a link being made is dropped: nothing was written yet.
    void cancel();
    // Gives the autotest the places of the last frame (ag:node:*, ag:edge:*, ag:port:*, ag:canvas, the controls).
    void track();

    enum class Tab { Selection, Parameters, Layers, Check, Live };

    // ---- what the autotest and the tests read
    const std::vector<std::pair<std::string, std::string>>& nodes() const { return nodes_; }  // name -> node id
    const std::vector<std::string>& rig_files() const { return rigFiles_; }  // the models the Layers tab offers
    AnimGraphModel* model() { return model_.get(); }
    std::vector<std::string> selected() const;  // the names of the selected nodes
    int selected_transition() const;            // its index on the level on screen; -1 none
    const Json& findings() const { return findings_; }
    const Json& live_state() const { return live_; }
    double zoom() const { return view_.zoomX; }
    double draw_ms() const { return drawMs_; }        // the last time the diagram was drawn
    int drawn_nodes() const { return drawn_; }        // nodes drawn that time
    std::uint64_t builds() const { return builds_; }  // times the diagram was built from the graph
    std::uint64_t polls() const { return livePolls_; }
    // The points of the blend space on screen: ag:blend:pointN and its place in pixels of the window.
    const std::vector<std::pair<std::string, Rect>>& plot_points() const { return plotPoints_; }
    void show_tab(Tab tab);
    void fit();
    void select(const std::string& name);
    void select_transition(int index);
    // A point of a node of the diagram, at (fx, fy) of its size, in pixels of the window. False when there is none.
    bool node_screen(const std::string& name, float fx, float fy, float& x, float& y) const;
    // The middle of the condition of an arrow: of the transition with this index, or (-1) the entry's first.
    bool edge_screen(int transition, float& x, float& y) const;
    bool port_screen(const std::string& name, float& x, float& y) const;
    void run_check();
    AnimDiagram& diagram() { return diagram_; }
    bool linking() const { return tool_.linking(); }
    bool menu_open() const { return !menu_.empty(); }  // the context menu of the diagram

    bool shown = false;      // the Animation panel shows this view
    bool floatNext = false;  // it is about to: the panel takes more room once

private:
    struct Form;  // one row of a form at a time (anim_graph_forms.cpp)

    // ---- the document (anim_graph_panel.cpp)
    void ensure_model();
    toolui::Text blocked() const;  // why nothing can be edited; empty: it can
    void mark_scene(const Json& undo);
    bool commit(const AnimGraphEdit& edit);
    void after_change();
    void remember_file();
    bool file_changed();
    void poll_file();
    std::string live_entity() const;
    void poll_live();
    void apply_live();
    void refresh_context();
    void run_pending_check();
    bool big_graph() const;
    std::vector<std::string> param_names(bool numbersOnly) const;
    std::vector<std::string> clip_names() const;
    std::string clip_file(const std::string& clip) const;
    bool clip_additive(const std::string& file);
    std::vector<std::string> project_files(const std::vector<std::string>& endings) const;

    // ---- what is selected and shown
    void sync_diagram();
    void rebuild_marks();
    void set_selection(std::vector<std::string> keys);
    void forget_selection();
    void drop_stale_selection();
    void stamp_selection();
    std::vector<std::string> selected_states() const;
    std::string single_node() const;  // the item key of the one selected node, "" otherwise
    void after_canvas(const toolui::CanvasViewResult& r, toolui::Ui& ui, const std::vector<std::string>& before);
    void run_asks(toolui::Ui& ui);

    // ---- edits
    void add_state(AnimNodeKind kind, const std::string& clip, std::optional<Vec2> at = std::nullopt);
    void delete_selection();
    void duplicate();
    void copy(toolui::Ui& ui);
    void paste(toolui::Ui& ui, std::optional<Vec2> at = std::nullopt);
    void open_rename(const std::string& name);
    void rename(const std::string& from, const std::string& to);
    void finish_link(const std::string& from, const std::string& to, bool fromEntry);
    void link(const std::string& from, const std::string& to, const Json& extra, bool onExit);
    void enter_machine(const std::string& name);
    void go_up();
    void go_to(const std::string& part);  // the layer, machine, state or transition a finding or a search points at
    void show_machine(const std::string& machine);
    void align(int kind);  // 0 left, 1 top, 2 spread across, 3 spread down
    void nudge(double dx, double dy, bool repeat);
    Vec2 new_place() const;  // where a state added without a pointer goes: a free place in view

    // ---- what is declared
    void declare_empty(toolui::Ui& ui);
    void declare_toolbar(toolui::Ui& ui);
    void declare_open(toolui::Ui& ui);
    void declare_status(toolui::Ui& ui);
    void declare_canvas(toolui::Ui& ui);
    void declare_menu(toolui::Ui& ui);
    void declare_add(toolui::Ui& ui);
    void declare_find(toolui::Ui& ui);
    // A `when` field with its error and completions; true when what is in `buffer` is to be applied.
    bool declare_condition(toolui::Ui& ui, const std::string& trackName, std::string& buffer, const std::string& stored,
                           bool& submitted);
    void declare_rename(toolui::Ui& ui);
    void declare_link(toolui::Ui& ui);
    // ---- the forms (anim_graph_forms.cpp)
    void declare_side(toolui::Ui& ui);
    void declare_state_form(Form& f, const std::string& name);
    void declare_blend_form(Form& f, const std::string& name, const Json& def);
    void declare_blend_plot(Form& f, const std::string& name, const Json& blend);
    void declare_transition_form(Form& f, int index);
    void declare_level_form(Form& f);
    void declare_selection_tab(Form& f);
    void declare_params(Form& f);
    void declare_layers(Form& f);
    void declare_layer(Form& f, const Json& layer);
    void declare_mask(Form& f, const Json& layer);
    void declare_bones(Form& f, const Json& mask, const std::string& named);
    void declare_check(Form& f);
    void declare_live(Form& f);
    void declare_scrub(Form& f);

    void mark(const std::string& name, const toolui::Ui& ui, toolui::NodeIndex index);  // a control for the autotest

    Editor& ed_;
    std::unique_ptr<AnimGraphModel> model_;
    std::string liveEntity_, status_;
    // ---- selection and diagram
    AnimDiagram diagram_;
    AnimDiagramTool tool_{diagram_};
    toolui::CanvasView view_;
    toolui::Selection selection_;
    std::uint64_t selectionRevision_ = 1;
    std::string transitionWas_;  // the selected transition, to find it again after a change
    std::uint64_t diagramGeneration_ = 0;
    std::string diagramMachine_, diagramLayer_;
    bool fitPending_ = false, moving_ = false, sized_ = false;
    float mainWidth_ = 0.0f;  // of the diagram and the side together, in the frame before
    std::string canvasId_, hotKey_, contextKey_;
    Vec2 contextAt_;
    Rect canvasRect_;  // of the last build, pixels
    float scale_ = 1.0f;
    bool hovering_ = false;
    double drawMs_ = 0.0;
    int drawn_ = 0;
    std::uint64_t builds_ = 0;
    // ---- the file and the scene
    double polledAt_ = -100.0;
    std::uint64_t seen_ = 0;
    std::filesystem::file_time_type fileTime_{};
    std::uintmax_t fileSize_ = 0;
    bool fileKnown_ = false, fileThere_ = false, readOnly_ = false;
    std::string entityStamp_;
    // ---- check, marks, live
    Json findings_;
    bool checked_ = false, checkWanted_ = false;
    std::string checkedRevision_;  // the graph's revision the findings are about
    double checkAt_ = 0.0;
    std::uint64_t marksKey_ = 0, findingsRevision_ = 1;
    Json live_;
    double livePolledAt_ = -100.0;
    std::uint64_t liveTick_ = 0, livePolls_ = 0;
    // ---- clips of the watched entity
    std::map<std::string, std::string> clipFiles_;
    std::vector<std::string> clips_;
    std::map<std::string, bool> additive_;
    std::uint64_t additiveAt_ = 0;  // files_revision() its files were read at
    std::string inlineNote_;
    // ---- popups
    std::vector<toolui::menus::Item> menu_;
    Rect menuAt_;
    bool menuKeyboard_ = false;
    bool addOpen_ = false, openOpen_ = false;
    Vec2 addAt_;
    bool addAtSet_ = false;
    std::string addAnchor_;
    std::vector<toolui::SearchEntry> openEntries_, addEntries_, findEntries_;
    std::uint64_t openRevision_ = 0, addRevision_ = 0, findRevision_ = 0, findKey_ = 0, findReset_ = 0;
    std::optional<std::uint64_t> openListedAt_;  // files_revision() the graphs of "Open graph..." were listed at
    std::uint64_t menuGeneration_ = 0;           // the model's when the context menu was opened
    Json nudgeStep_;                             // the step of Undo of the last nudge, for the repeats of its key
    std::string renameFrom_, renameTo_;
    std::string linkFrom_, linkTo_, linkWhen_;
    bool wantsFocus_ = false;

    // ---- forms
    Tab tab_ = Tab::Selection;
    std::string editKey_;  // what the buffers below were filled for
    std::string nameBuf_, whenBuf_, onEnterBuf_, onExitBuf_, whenError_;
    std::uint64_t whenReset_ = 0;  // the condition field takes its text again (a completion)
    std::string whenTabbed_;       // the field Tab completed, until that text is applied or left
    std::string newParam_, newLayer_, otherName_, otherFor_, maskName_, extractPath_;
    bool newParamBool_ = false;
    int blendPoint_ = -1;
    double previewX_ = 0.0, previewY_ = 0.0;
    bool previewSet_ = false;
    std::shared_ptr<const SkeletonAsset> skeleton_;
    std::string skeletonPath_, skeletonError_, maskBone_;
    bool follow_ = false;
    std::string scrubState_;
    double scrubTime_ = 0.0;
    std::map<std::string, double> scrubValues_;
    Json scrubResult_;
    std::uint64_t external_ = 0;  // counts what changed the document that no form did
    std::string draftKey_;        // the number being dragged, and what it holds meanwhile
    double draft_ = 0.0;
    // the diagram of a blend space
    std::string plotId_, plotState_;
    int plotDrag_ = -1;
    bool plotMoved_ = false;
    Vec2 plotPress_;
    std::vector<Vec2> plotPlaces_;  // of the points while one is dragged
    std::vector<std::pair<std::string, Rect>> plotPoints_;
    std::shared_ptr<const toolui::Canvas> plotCanvas_;
    std::string plotKey_;
    // the model whose bones a mask lists, read on a worker
    std::future<std::pair<std::string, Result<std::shared_ptr<const SkeletonAsset>>>> skeletonLoad_;
    std::shared_ptr<AnimGraphBones> bones_;
    std::vector<std::string> rigFiles_;
    std::optional<std::uint64_t> rigListedAt_;                // files_revision() then
    std::vector<std::pair<std::string, std::string>> lists_;  // prefix -> drop down id

    std::vector<std::pair<std::string, std::string>> nodes_;
};

}  // namespace fa::editor
