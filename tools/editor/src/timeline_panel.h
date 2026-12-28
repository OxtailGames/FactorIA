// The Timeline panel on the tools' own interface (tools/toolui): the toolbar, the tracks and their clips on the shared
// timeline widget, the curves of a property track, the markers, the inspector of what is selected and what timeline.check
// says. What it edits is CutsceneModel; this class only declares widgets and keeps what the view remembers. It knows
// nothing of the Editor: what it needs comes in CutsceneHost, so the panel is tested without a window.
#pragma once

#include <cstdint>
#include <functional>
#include <memory>
#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/math.h"
#include "fa/toolui/tree.h"
#include "fa/toolui/widgets/canvas.h"
#include "fa/toolui/widgets/curves.h"
#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/menus.h"
#include "timeline_model.h"

namespace fa::editor {

// The strings of the panel ("editor.timeline.*"), merged into the English table.
Json timeline_panel_strings();

// The channels of a property track as curves over time: what the curve view of the panel reads. A gesture edits a copy
// of the keys (begin, apply) and take() gives them back to be written; the document is not touched before that.
class CutsceneCurves final : public toolui::CurveModel {
public:
    // Shows the track `index` of `doc` (null or not a property track: nothing).
    // True when it is another track than before (its view starts over).
    bool show(std::shared_ptr<const TimelineDoc> doc, int index);
    bool editable() const { return track_ != nullptr && !track_->stepped; }
    const ClipTrack* track() const { return track_; }

    // A gesture: keys moved, their slopes and what they go on as.
    void apply(const toolui::CurveEdit& edit);
    bool editing() const { return editing_; }
    void give_up();
    // The keys as they are now, in the form a key of timeline.restore takes; ends the gesture.
    Json take();
    // The keys of the track with one more at `t` (the curve's value there) or without the keys `ids`.
    Json with_key(const toolui::CurveAdd& add) const;
    Json without(const std::vector<toolui::CurveRemove>& ids) const;

    std::size_t curve_count() const override;
    toolui::CurveInfo curve(std::size_t i) const override;
    std::uint64_t revision() const override { return revision_; }
    std::uint64_t curve_revision(std::size_t) const override { return keysRevision_; }
    std::size_t key_count(std::size_t) const override { return order_.size(); }
    toolui::CurveKeyPoint key(std::size_t i, std::size_t k) const override;
    void sample(std::size_t i, std::span<const double> times, std::span<double> values) const override;

private:
    void sort();
    Json json_of(const std::vector<ClipKey>& keys) const;

    std::shared_ptr<const TimelineDoc> doc_;
    const ClipTrack* track_ = nullptr;
    int index_ = -1;
    ClipTrack working_;               // the keys as shown: the track's, or what the gesture made of them
    std::vector<std::size_t> order_;  // of working_.keys, by time: a key's id is its index, so it stays when it moves
    bool editing_ = false;
    std::uint64_t revision_ = 1, keysRevision_ = 1;
};

struct CutsceneHost {
    CutsceneModel* model = nullptr;
    bool hasProject = false;
    bool canEdit = true;                              // false while the game runs
    const std::vector<std::string>* files = nullptr;  // the *.timeline.json of the project, sorted
    std::uint64_t filesRevision = 0;                  // changes when `files` does
    // The preview.
    double playhead = 0.0;
    bool playing = false;
    bool loop = true;
    std::string audioNote;
    // What the last Check said.
    const std::vector<CutsceneIssue>* issues = nullptr;
    std::uint64_t issuesRevision = 0;
    std::string checkNote;

    std::function<void(const std::string&)> open;                    // shows a file in the panel
    std::function<void(const std::string&, double seconds)> create;  // timeline.create of a path, and shows it
    // Runs the commands of one edit: one step of Undo (`key` says which edits may join it). False: model->error says why.
    std::function<bool(const std::string& key, const std::vector<ModelCall>&)> edit;
    std::function<void(double)> seek;
    std::function<void()> togglePlay, stop, check;
    std::function<void(bool)> setLoop;
    std::function<void(const CutsceneIssue&)> showIssue;
    // The value an entity's field has now, for the first key of a new property track.
    std::function<std::optional<Json>(const std::string& entity, const std::string& component,
                                      const std::string& field)>
        liveValue;
    std::function<void(const std::string&, int)> notify;  // a toast: text, level (0 info, 1 warning, 2 error)
};

class TimelinePanel {
public:
    enum class Form { None, New, Track, Item };
    struct NewForm {
        std::string name = "trailer";
        double seconds = 10.0;
    };
    struct TrackForm {
        std::string kind = "property", name, entity, component = "Transform", field = "position";
    };
    static constexpr int kFps = 30;

    TimelinePanel();
    ~TimelinePanel();
    TimelinePanel(const TimelinePanel&) = delete;
    TimelinePanel& operator=(const TimelinePanel&) = delete;

    void declare(toolui::Ui& ui, const CutsceneHost& host);
    // Another file: the view fits it again, forms close, the tabs start over.
    void opened();
    // Puts the keyboard on the tracks at the next build.
    void focus_tracks() { wantsFocus_ = true; }
    bool focused() const { return focused_; }
    void show_tab(const std::string& tab) { tab_ = tab; }

    // What the autotest and the tests look at and set.
    const std::string& tab() const { return tab_; }
    Form form() const { return form_; }
    NewForm& new_form() { return newForm_; }
    TrackForm& track_form() { return trackForm_; }
    std::string& item_text() { return itemText_; }
    std::string& item_command() { return itemCommand_; }
    bool snap() const { return snap_; }
    const toolui::CanvasView& view() const { return view_; }
    // The controls of the last build by the autotest's names, and the drop-down lists whose options are named
    // "<prefix><option name>" once open.
    const std::vector<std::pair<std::string, std::string>>& nodes() const { return nodes_; }
    const std::vector<std::pair<std::string, std::string>>& lists() const { return lists_; }
    const std::vector<toolui::menus::Item>& menu() const { return menu_; }  // of the last context press
    const std::string& tracks_id() const { return tracksId_; }
    // Where a time is on the tracks, in the window's pixels: on row `row`, or on the ruler with row < 0.
    std::optional<Vec2> time_px(const toolui::Ui& ui, double seconds, int row) const;

private:
    void declare_toolbar(toolui::Ui& ui, const CutsceneHost& host);
    void declare_form(toolui::Ui& ui, const CutsceneHost& host);
    void declare_tracks(toolui::Ui& ui, const CutsceneHost& host);
    void declare_header(toolui::Ui& ui, const CutsceneHost& host, std::string_view rowKey);
    void declare_side(toolui::Ui& ui, const CutsceneHost& host);
    void declare_inspector(toolui::Ui& ui, const CutsceneHost& host);
    void inspect_key(toolui::Ui& ui, const CutsceneHost& host, const CutsceneModel::ClipRef& ref);
    void inspect_item(toolui::Ui& ui, const CutsceneHost& host, int track, int source);
    void inspect_track(toolui::Ui& ui, const CutsceneHost& host, int track);
    void declare_markers(toolui::Ui& ui, const CutsceneHost& host);
    void declare_curve(toolui::Ui& ui, const CutsceneHost& host);
    void declare_check(toolui::Ui& ui, const CutsceneHost& host);
    void add_key_or_item(const CutsceneHost& host);
    void add_item(const CutsceneHost& host);
    void add_track(const CutsceneHost& host);
    void remove_selected(const CutsceneHost& host);
    bool run(const CutsceneHost& host, const std::string& key, const std::vector<ModelCall>& calls);
    std::string once(const char* key);  // an undo key that no other edit shares
    void node(const std::string& name, const std::string& id) { nodes_.emplace_back(name, id); }

    toolui::CanvasView view_, curveView_;
    toolui::Selection curveSelection_, markerSelection_, issueSelection_;
    CutsceneCurves curves_;
    std::string tab_ = "inspector", tracksId_, rootId_;
    bool focused_ = false, wantsFocus_ = false, snap_ = true;
    Form form_ = Form::None;
    NewForm newForm_;
    TrackForm trackForm_;
    std::string itemText_, itemCommand_;
    // The context menu of the tracks: what it was asked for, and its items (built when asked).
    std::string menuClip_, menuRow_;
    double menuTime_ = 0.0;
    std::vector<toolui::menus::Item> menu_;
    // What the header of a track asked for; done once the widgets of the build are declared.
    std::function<void()> later_;
    std::uint64_t presses_ = 0;  // makes the undo key of each button press its own
    std::string curveOf_;        // the track the curve view was fitted to
    // Caches: the files of the drop-down, and the rows of the two lists.
    std::vector<toolui::DropOption> fileOptions_;
    std::uint64_t filesRevision_ = ~std::uint64_t{0};
    toolui::VectorModel markerRows_, issueRows_;
    std::weak_ptr<const TimelineDoc> markersOf_;
    std::uint64_t issuesSeen_ = ~std::uint64_t{0};
    std::vector<std::pair<std::string, std::string>> nodes_, lists_;
};

}  // namespace fa::editor
