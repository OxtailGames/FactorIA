#pragma once
// The "3D bone clips" view of the Animation panel on the editor's own toolkit: the bone list, the dope sheet of the
// clip's tracks (anim_sheet.h), the picture of the posed model with the rotation gizmos and IK handles drawn over it,
// and the inspector. The document is Anim3DModel (anim3d_model.h): every change is one anim3d.* / ik3d.key command and
// one undo step, so an AI can make the same edit. The picture is drawn by the software renderer on a thread of its own.
#include <array>
#include <cstdint>
#include <map>
#include <memory>
#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "anim3d_model.h"
#include "anim_clips_panel.h"  // AnimNodes
#include "anim_sheet.h"
#include "background_job.h"
#include "fa/core/image.h"
#include "fa/tooling/model_view.h"
#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/lists.h"

namespace fa::editor {

class Editor;

Json anim3d_panel_strings();  // the texts of the view (anim3d_strings.cpp)

class Anim3DView final : public SheetHost {
public:
    explicit Anim3DView(Editor& ed);
    ~Anim3DView() override;

    void declare(toolui::Ui& ui);
    // Once per frame while the view is shown (`now`, the editor's clock): playback, the file on disk, finished jobs.
    void update(double now);
    void focus() { wantsFocus_ = true; }
    // A drag in the picture or in the sheet is given up and the playback stops: the view is not on screen.
    void cancel();
    // Frees what was built for the project (the pictures belong to the editor: Editor::anim3d_release_textures).
    void release();
    // The files of the project changed: the drop downs list them again when they are next looked at.
    void rescan() { listsStale_ = true; }

    // ---- what the autotest and the tests read
    struct Mark {  // something drawn that has no node of its own (a joint, a gizmo ring, an IK handle)
        std::string name;
        Rect px;
        std::string node;
    };
    const AnimNodes& nodes() const { return nodes_; }
    const AnimNodes& lists() const { return lists_; }         // prefix of the names, id of the drop down's list
    const AnimNodes& bone_rows() const { return boneRows_; }  // rows of the virtual bone list: name, node id
    const std::string& bone_list() const { return boneList_; }
    const std::vector<Mark>& marks() const { return marks_; }
    AnimSheet& sheet() { return sheet_; }
    bool sheet_shown() const { return sheetShown_; }
    std::uint64_t builds() const { return builds_; }  // times the rows were built from a clip
    bool rendering() const { return render_.running(); }

    // ---- SheetHost
    const SheetKeys& keys(std::size_t row) override;
    bool selected(std::size_t row, std::size_t first, std::size_t last) const override;
    double snapped(double t) const override;
    void scrub(double t) override;
    bool pick_key(std::size_t row, std::size_t key, bool shift) override;
    void narrow_key(std::size_t row, std::size_t key) override;
    SheetMove move(double dt, bool scale) override;
    void commit_move(const SheetMove& move) override;
    void box(std::size_t firstRow, std::size_t lastRow, double t0, double t1, bool add) override;
    void click_empty(int row, double t, bool shift) override;
    void click_row(std::size_t row, bool shift, bool fold) override;
    void double_row(std::size_t row, double t) override;
    void pick_lane(std::size_t lane, int item) override;
    void move_lane(std::size_t lane, std::size_t item, double t) override;
    void double_lane(std::size_t lane, int item, double t) override;
    bool sheet_key(const toolui::FieldInput& input) override;

private:
    class Bones;  // the rows of the virtual bone list

    Anim3DModel& model();
    void sync();  // what no longer exists in the clip leaves the selection

    // anim3d_view.cpp
    void declare_toolbar(toolui::Ui& ui);
    void declare_new_clip(toolui::Ui& ui);
    void declare_left(toolui::Ui& ui);
    void declare_shapes(toolui::Ui& ui);
    void declare_bones(toolui::Ui& ui);
    void declare_sheet_bar(toolui::Ui& ui);
    void declare_sheet(toolui::Ui& ui, float height);
    void build_rows();
    void build_lanes();
    void pick_track(int row);
    Key3D key_of(std::size_t row, std::size_t key);
    void selection_changed();  // the sheet's marks are drawn again
    void follow_scene();       // the shapes of the selected entity
    const std::string& doc();  // the rig document next to the rig ("" none)
    static int marker_index(const std::vector<AnimMarker>& markers, const std::string& name, double t);
    void pick_bone(const std::string& bone);
    void pick_shape(const std::string& target);
    void toggle_play();
    void delete_picked();
    void scan_lists(toolui::Ui& ui);
    // anim3d_view_picture.cpp
    void declare_middle(toolui::Ui& ui, float height);
    void declare_view_tools(toolui::Ui& ui);
    void declare_picture(toolui::Ui& ui);
    void take_picture();
    void cancel_gesture();
    const Pose& shown_pose();  // the pose on screen: the playhead's or the one being dragged, swung by the springs
    // anim3d_view_inspector.cpp
    void declare_inspector(toolui::Ui& ui, float width, float height);
    void section_bone(toolui::Ui& ui);
    void section_springs(toolui::Ui& ui);
    void section_add_chain(toolui::Ui& ui);
    void section_shape(toolui::Ui& ui);
    void section_key(toolui::Ui& ui);
    void section_clip(toolui::Ui& ui);
    void section_events(toolui::Ui& ui);
    void section_markers(toolui::Ui& ui);
    void section_generate(toolui::Ui& ui);
    void section_retarget(toolui::Ui& ui);
    void declare_sheets(toolui::Ui& ui);  // the filmstrip and the weights, in the picture's place
    // A number of the document: what is dragged or typed is held until the edit ends; the value then, when another one.
    std::optional<double> held_number(toolui::Ui& ui, const char* key, const std::string& of,
                                      toolui::NumberFieldProps props, const std::string& name);

    void named(const std::string& name, const std::string& id) { nodes_.emplace_back(name, id); }

    Editor& ed_;
    AnimSheet sheet_;
    toolui::Selection boneSelection_;
    std::unique_ptr<Bones> bones_;
    // ---- the rows built from the clip
    std::shared_ptr<const Anim3DClip> built_;  // the clip the rows are of
    std::vector<int> tracks_;                  // of each row of the sheet, its track
    std::vector<std::optional<SheetKeys>> cache_;
    std::uint64_t builtRevision_ = ~std::uint64_t{0};
    std::string builtKey_;  // path, rig and what filters the rows
    std::uint64_t builds_ = 0;
    std::uint64_t seenRevision_ = ~std::uint64_t{0};
    std::string lanesKey_;
    std::string pickedKey_;
    std::string interpKey_, interp_;  // the easing of the picked keys, and of which pick it was worked out
    bool interpMixed_ = false;
    std::string docRig_, doc_;
    std::uint64_t docFiles_ = ~std::uint64_t{0};
    // ---- popups and forms
    bool newOpen_ = false, newFocus_ = false;
    std::string newAnchor_;
    bool wantsFocus_ = false;
    bool sheetShown_ = false;
    int fitWait_ = 0;         // builds since a fit was asked for
    double playedAt_ = -1.0;  // the clock at the last step of the playback; < 0: not playing then
    double springAt_ = -1.0;  // the clock at the last step of the springs
    // ---- the clips and rigs of the project, read on a thread
    struct Lists {
        std::vector<std::string> clips, rigs;
    };
    BackgroundJob<Lists> listJob_;
    bool listsStale_ = true;
    std::uint64_t listsFiles_ = 0, listsRevision_ = 1;
    bool clipListOpen_ = false, rigListOpen_ = false;
    // ---- the node of the picked entity's model that has morph targets, read on a thread
    struct MeshNode {
        std::string path, node;
        std::int64_t stamp = 0;
    };
    BackgroundJob<MeshNode> meshJob_;
    // ---- the picture
    struct Picture {
        std::uint64_t key = 0;
        std::uint64_t generation = 0;
        Image image;
    };
    BackgroundJob<Picture> render_;
    std::uint64_t generation_ = 0;  // another clip, rig or project: an older picture is dropped
    std::uint64_t askedKey_ = ~std::uint64_t{0};
    int viewW_ = 0, viewH_ = 0;
    std::map<std::string, double> held_;  // numbers being edited, by what they are of
    std::string heldKey_;                 // the key whose value is being edited
    std::optional<std::array<float, 4>> heldValue_;
    std::string pictureId_;
    Pose pose_;
    Color background_{0.13f, 0.14f, 0.17f, 1.0f};  // of the picture: the theme's sunken surface
    float panelWidth_ = 0.0f, panelHeight_ = 0.0f, aboveHeight_ = 0.0f;
    std::string rootId_, aboveId_;
    int hoverBone_ = -1;
    Vec2 pointer_{-1.0f, -1.0f};
    AnimNodes nodes_, lists_, boneRows_;
    std::string boneList_;
    std::vector<Mark> marks_;
};

}  // namespace fa::editor
