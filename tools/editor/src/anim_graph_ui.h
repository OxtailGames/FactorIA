// The "Graph" tab of the Animation panel (docs/editor/EDITOR_ANIMATION_GRAPH.md): the diagram of an animation graph and
// the inspector of what is selected on it. Drawn by anim_graph_panel.cpp over AnimGraphModel (anim_graph_model.h), which
// holds the logic and makes every edit with animator.* commands.
#pragma once

#include <cstdint>
#include <filesystem>
#include <map>
#include <memory>
#include <string>
#include <vector>

#include "anim_graph_model.h"
#include "fa/core/json.h"

struct ImDrawList;
struct ImVec2;

namespace fa {
struct SkeletonAsset;
}

namespace fa::editor {

class Editor;

class AnimGraphPanel {
public:
    explicit AnimGraphPanel(Editor& editor) : ed_(editor) {}

    // Shows a graph file (project-relative) or the inline fields of an Animator (entity id), one of the two. `live` is the
    // entity whose running machine is watched ("" = the selected one, or the first that uses the graph). False with a
    // toast when it cannot be read.
    bool open(const std::string& graph, const std::string& entity, const std::string& live = "");
    void prepare_window();  // before the window's Begin: floats it large enough the first time
    void draw();            // the body of the Animation window while the Graph tab is chosen
    void apply_undo(const Json& entry, bool forward);

    // ------------------------------------------------------------------------------- what the autotest reads and drives
    enum class Tab { Selection, Parameters, Layers, Check, Live };
    AnimGraphModel* model() { return model_.get(); }
    const std::vector<std::string>& selected() const { return selected_; }
    int selected_transition() const { return transition_; }
    const Json& findings() const { return findings_; }
    const Json& live_state() const { return live_; }
    float zoom() const { return zoom_; }
    double draw_ms() const { return drawMs_; }  // the CPU time of the last frame of the canvas
    int drawn_nodes() const { return drawnNodes_; }
    void show_tab(Tab tab) { wantTab_ = int(tab); }
    void fit() { fitNext_ = true; }
    void select(const std::string& node);
    void select_transition(int index);
    // Where a point of a node (0..1 across it) is on screen; false when the node is not on this level.
    bool node_screen(const std::string& node, float fx, float fy, float& x, float& y);
    void run_check();

    bool shown = false;      // the tab is the one chosen in the mode row
    bool floatNext = false;  // maximize the panel next frame if it is small (the tab was just chosen)

private:
    enum class Drag { None, Press, Move, Link, Pan, Box };
    struct Mark {
        int errors = 0, warnings = 0;
        std::string text;
    };

    AnimGraphModel& ensure_model();
    std::string blocked() const;  // why nothing can be edited now ("" = it can)
    bool commit(const AnimGraphEdit& edit);
    void after_change();
    void remember_file();
    bool file_changed();  // written, deleted or back since the last look; also keeps readOnly_
    void poll_file();
    void poll_live();
    void forget_selection();
    void drop_stale_selection();               // after a change that was not made here
    void stamp_selection();                    // remembers which transition is selected, for that
    void mark_scene(const Json& restoreArgs);  // an edit that wrote Animators: the scene is not saved
    bool big_graph() const;                    // too big to be checked after every edit
    void refresh_context();                    // the clips and the inline overrides of the live entity
    std::string live_entity() const;
    Vec2 to_graph(float sx, float sy) const;

    void draw_toolbar();
    void draw_open_combo();
    void draw_canvas(float width, float height);
    void draw_nodes(ImDrawList& dl);
    void draw_edges(ImDrawList& dl);
    void canvas_input(bool hovered);
    void canvas_keys();
    void canvas_menu();
    void start_link(const AnimViewNode& from);
    bool link_source(const AnimViewNode& n) const;
    void finish_link(const std::string& target);
    void draw_popups();
    void add_state(AnimNodeKind kind, Vec2 at);
    void delete_selection();
    void duplicate_selection();
    void copy_selection();
    void paste_at(Vec2 at);
    void open_rename(const std::string& name);
    void enter_machine(const std::string& name);
    void go_up();

    void draw_side();
    void draw_selection_tab();
    void draw_level_inspector();
    void draw_state_inspector(const std::string& name);
    void draw_blend(const std::string& name, const Json& def);
    void draw_transition_inspector(int index);
    // The `when` box over `buffer`; true when the text is to be written over `stored`.
    bool draw_condition(const char* id, std::string& buffer, const std::string& stored);
    bool draw_name_combo(const char* label, const std::vector<std::string>& names, const std::string& current,
                         std::string& out);
    void draw_params_tab();
    void draw_layers_tab();
    void draw_layer(const Json& layer);
    void draw_mask(const Json& layer);
    void draw_check_tab();
    void draw_live_tab();
    void draw_scrub();
    void go_to(const std::string& part);
    void rebuild_marks();

    std::vector<std::string> param_names(bool numbersOnly = false) const;
    std::vector<std::string> clip_names() const;
    const std::string& clip_file(const std::string& clip) const;  // "" when the clip is no file
    bool clip_additive(const std::string& clip);

    Editor& ed_;
    std::unique_ptr<AnimGraphModel> model_;
    std::string liveEntity_;
    std::string status_;

    // the canvas
    std::vector<std::string> selected_;  // node names of the level on screen
    int transition_ = -1;
    Json transitionWas_;  // the selected transition as it was last seen: an index alone does not say which one it is
    float zoom_ = 1.0f, panX_ = 0, panY_ = 0;
    float originX_ = 0, originY_ = 0, width_ = 0, height_ = 0, scale_ = 1.0f;  // of the last frame
    bool fitNext_ = true, focused_ = false;
    Drag drag_ = Drag::None;
    float pressX_ = 0, pressY_ = 0;
    int button_ = 0;
    std::map<std::string, Vec2> dragged_;  // the nodes under the pointer and where they started
    Vec2 dragDelta_{};
    std::string linkFrom_, linkTo_, menuNode_, hoverNode_;
    bool linkMode_ = false, openLink_ = false, openMenu_ = false, openRename_ = false;
    bool linkFromEntry_ = false;  // the link starts at the entry node, which a state may share its name with
    int menuEdge_ = -1;
    Vec2 menuAt_{};
    std::string linkWhen_, renameFrom_, renameTo_;
    double drawMs_ = 0;
    int drawnNodes_ = 0;

    // the side column
    int wantTab_ = -1;
    std::string editKey_;  // whose text the buffers hold: level, selection and model generation
    std::string nameBuf_, whenBuf_, onEnterBuf_, onExitBuf_, whenError_;
    bool completionHover_ = false;
    std::string newParam_, newLayer_, otherName_, maskName_, extractPath_;
    bool newParamBool_ = false;
    int blendPoint_ = -1;  // the point being dragged
    float previewX_ = 0, previewY_ = 0;
    bool previewSet_ = false;
    Json blendDrag_;

    // masks
    std::shared_ptr<const SkeletonAsset> skeleton_;
    std::string skeletonPath_, skeletonError_, maskBone_;
    std::vector<std::string> rigFiles_, graphFiles_;

    // the file on disk
    std::filesystem::file_time_type fileTime_{};
    std::uintmax_t fileSize_ = 0;
    bool fileKnown_ = false, fileThere_ = false;
    std::string entityStamp_;   // the fields of an inline Animator at the last look
    double polledAt_ = -100.0;  // Editor time of the last look for a change from outside
    std::uint64_t seen_ = 0;
    bool readOnly_ = false;

    // checks
    Json findings_ = Json::array();
    bool checked_ = false, checkWanted_ = false;
    std::string checkedRevision_;  // of the graph the findings are about
    double checkAt_ = 0;
    std::uint64_t marksGeneration_ = 0;
    std::map<std::string, Mark> marks_;  // by node name of the level on screen
    std::map<int, Mark> edgeMarks_;

    // the live entity
    Json live_;
    Json clips_ = Json::array(), clipFiles_ = Json::object();
    std::string inlineNote_;
    std::map<std::string, bool> additive_;
    bool follow_ = false;
    std::string scrubState_;
    float scrubTime_ = 0;
    Json scrubValues_ = Json::object(), scrubResult_;
};

}  // namespace fa::editor
