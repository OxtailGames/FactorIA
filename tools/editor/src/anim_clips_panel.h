#pragma once
// The "2D clips" view of the Animation panel on the editor's own toolkit: the clips of the selected entity's Animator
// as a sheet of keys or as curves, event markers, record mode, the onion skin switch and the two forms that make things
// (Generate a clip, Auto-rig). Every change is one anim.* command (anim_edit.cpp), so an AI can make the same edit.
#include <cstdint>
#include <memory>
#include <optional>
#include <string>
#include <tuple>
#include <utility>
#include <vector>

#include "anim_sheet.h"
#include "anim_ui.h"
#include "fa/scene/anim_clip.h"
#include "fa/toolui/menu_model.h"
#include "fa/toolui/widgets/curves.h"
#include "fa/toolui/widgets/lists.h"

namespace fa::editor {

class Editor;
namespace menus = toolui::menus;

// What a panel tells the autotest: the name of a control and the node that draws it.
using AnimNodes = std::vector<std::pair<std::string, std::string>>;

Json anim_panel_strings();  // the texts of the panel (anim_strings.cpp)

class AnimClipsPanel final : public SheetHost {
public:
    explicit AnimClipsPanel(Editor& ed);
    ~AnimClipsPanel() override;

    void declare(toolui::Ui& ui);
    // Once per frame while the panel is shown (`now`, the editor's clock): playback advances and the entity is posed at
    // the playhead.
    void update(double now);
    void focus() { wantsFocus_ = true; }
    void show_rig() { rigOpen_ = revealRig_ = true; }  // the Auto-rig form, open and in view
    // Frees what was built for the clip.
    void release();
    // A drag of keys is dropped: nothing was written yet.
    void cancel();

    // ---- what the autotest reads
    const AnimNodes& nodes() const { return nodes_; }
    const AnimNodes& lists() const { return lists_; }  // prefix of the names, id of the drop down's list
    // The motion matching section, which the 3D view shows too; `nodes` gets the names of its widgets.
    void declare_motion(toolui::Ui& ui, AnimNodes& nodes);
    const std::vector<menus::Item>& menu() const { return menu_; }
    AnimSheet& sheet() { return sheet_; }
    bool sheet_shown() const { return sheetShown_; }
    std::uint64_t builds() const { return builds_; }                            // times the rows were built from a clip
    std::uint64_t curve_selections() const { return curveSelectionRevision_; }  // times the curves got a selection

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
    void pick_lane(std::size_t lane, int item) override;
    void move_lane(std::size_t lane, std::size_t item, double t) override;
    void double_lane(std::size_t lane, int item, double t) override;
    bool sheet_key(const toolui::FieldInput& input) override;

private:
    class Curves;  // the toolkit's model of the drawn tracks

    void declare_toolbar(toolui::Ui& ui);
    void declare_new_clip(toolui::Ui& ui);
    void declare_event(toolui::Ui& ui);
    void declare_sheet(toolui::Ui& ui);
    void notice_selection();
    void declare_curves(toolui::Ui& ui);
    void declare_menu(toolui::Ui& ui);
    void declare_generate(toolui::Ui& ui);
    void declare_autorig(toolui::Ui& ui);
    void build_rows();
    void node(const std::string& name, const std::string& id) { nodes_.emplace_back(name, id); }
    void toggle_play();
    void open_event(int event, double at);
    void apply_event();
    void delete_selection();
    void paste();
    void copy();
    void set_interp(const std::string& name);
    bool edit(const std::string& what, const std::vector<ModelCall>& calls);
    std::vector<KeyId> ids_at(std::size_t row, std::size_t key) const;

    Editor& ed_;
    AnimSheet sheet_;
    std::shared_ptr<const ClipAsset> clip_;
    std::string path_;
    // ---- the rows built from the clip
    std::shared_ptr<const ClipAsset> built_;
    std::set<std::string> builtCollapsed_;
    std::vector<TrackGroup> groups_;
    std::vector<std::optional<SheetKeys>> cache_;
    std::uint64_t builds_ = 0;
    KeySet seenSelection_;
    int seenEvent_ = -1;
    std::set<int> seenCurves_;
    KeySet pressBase_;  // the key under the pointer when it was already selected
    double pressT_ = 0.0;
    // ---- curves
    std::unique_ptr<Curves> curves_;
    toolui::CanvasView curveView_;
    toolui::Selection curveSelection_;
    std::uint64_t curveSelectionRevision_ = 1;
    // {track, channel, key} picked in the curves, so that one channel of a key stays picked alone; empty: every channel of
    // the panel's selection.
    std::set<std::tuple<int, int, KeyId>> curvePicks_;
    bool curvesStale_ = true;  // what is selected changed outside the curves
    bool curveFit_ = true;
    // ---- popups and forms
    bool newOpen_ = false, eventOpen_ = false;
    bool newFocus_ = false, eventFocus_ = false;  // the name box takes the keyboard when its popup opens
    std::string newAnchor_, eventAnchor_;
    std::vector<menus::Item> menu_;
    Rect menuAt_;
    bool menuKeyboard_ = false;
    bool generateOpen_ = false, rigOpen_ = false, motionOpen_ = false;
    bool sheetShown_ = false, wantsFocus_ = false, revealRig_ = false;
    double playedAt_ = -1.0;  // the clock at the last step of the playback; < 0: not playing then
    AnimNodes nodes_, lists_;
};

}  // namespace fa::editor
