// The state and logic of the editor's Timeline panel with no drawing: the open cutscene, its rows (the tracks of one entity
// sit under a row that folds), the selection and the command calls an edit makes. timeline_panel.cpp draws it through the
// toolkit's timeline widget; timeline_model_tests.cpp drives it.
//
// ONE SET OF CODE. An edit is a list of timeline.* calls, the same a Console, an AI or a script makes. An edit of one clip or
// of the keys of one track is its own command; one that moves or removes several clips of several tracks is ONE
// timeline.restore with the edited document, so it is one write of the file and one undo step.
#pragma once

#include <cstddef>
#include <cstdint>
#include <map>
#include <memory>
#include <optional>
#include <set>
#include <string>
#include <string_view>
#include <vector>

#include "anim_model.h"
#include "fa/core/json.h"
#include "fa/scene/timeline.h"
#include "fa/toolui/widgets/lists.h"
#include "fa/toolui/widgets/timeline.h"

namespace fa::editor {

// What reading a cutscene from the disk gave.
struct CutsceneFile {
    std::shared_ptr<const TimelineDoc> doc;  // null when it does not load
    Json raw;                                // the file as written
    std::string error;                       // why it does not load, with the hint
    bool unchanged = false;                  // `doc` is the one the caller had: `raw` was not read again
};
// Reads and parses `path` (project relative). Safe on a worker thread. With `known`, a file whose document is still that
// one is not read a second time (the `unchanged` of the result).
CutsceneFile read_cutscene(const std::string& path, const std::shared_ptr<const TimelineDoc>& known = nullptr);

// One problem timeline.check found, and what it names.
struct CutsceneIssue {
    bool error = true;
    std::string pointer, message, fix;
    int track = -1, item = -1, key = -1;  // indices of the file; -1: none
};
std::vector<CutsceneIssue> cutscene_issues(const Json& checkResult);

bool cutscene_has_items(TimelineTrackKind k);   // every kind but a property track
bool cutscene_has_length(TimelineTrackKind k);  // card, fade and music items last; the others are moments
double cutscene_item_end(const TimelineDoc& doc, TimelineTrackKind k, const TimelineItem& item);
std::string cutscene_item_label(TimelineTrackKind k, const TimelineItem& item);

class CutsceneModel final : public toolui::TimelineModel {
public:
    struct Row {
        int track = -1;     // index in the file; -1: the row of a group
        std::string group;  // the entity of the group this row is, or is a member of
    };
    struct ClipRef {
        int track = -1;
        bool item = false;
        int source = -1;  // an item: its index in the file
        double t = 0.0;   // seconds: where the key or the item is
    };

    std::string path;   // the file that is open ("" = none)
    std::string error;  // why it does not load

    // ---- the document
    void reset();  // forgets everything, the path too
    // Takes what was read. True when the document is another one (the rows were made again).
    bool take(CutsceneFile file);
    const TimelineDoc* doc() const { return doc_.get(); }
    const std::shared_ptr<const TimelineDoc>& shared() const { return doc_; }
    const Json& raw() const { return raw_; }

    // ---- rows
    const std::vector<Row>& rows() const { return rows_; }
    bool folded(const std::string& group) const { return folded_.count(group) > 0; }
    void set_folded(const std::string& group, bool folded);
    int row_of(int track) const;  // -1: the track is in a folded group, or is none

    // ---- the widget's view of it
    std::size_t track_count() const override { return rows_.size(); }
    toolui::TimelineTrack track(std::size_t i) const override;
    std::size_t clip_count(std::size_t row) const override;
    toolui::TimelineClip clip(std::size_t row, std::size_t k) const override;
    std::size_t marker_count() const override { return doc_ ? doc_->markers.size() : 0; }
    toolui::TimelineMarker marker(std::size_t i) const override;
    double duration() const override { return doc_ ? doc_->duration : 0.0; }
    std::uint64_t revision() const override { return revision_; }
    std::optional<toolui::Text> refuses(std::string_view clip, std::string_view track) const override;

    static std::string row_key(int track);
    static std::string group_key(const std::string& entity);
    static std::string key_id(int track, double t);
    static std::string item_id(int track, int source);
    // Null for the marks a folded group shows and for what is not a clip of this document.
    std::optional<ClipRef> ref(std::string_view clip) const;

    // ---- selection
    toolui::Selection selection;  // of clip keys (the widget's)
    int selectedTrack = -1;
    int selectedItem = -1;  // index in the file
    void select_track(int track);
    void select_clip(const std::string& clip);
    void selection_changed();  // the widget changed `selection`: what track and item that is
    std::vector<double> selected_key_times(int track) const;
    const TimelineItem* item_at(int track, int source) const;
    const ClipKey* key_near(int track, double t) const;

    // ---- edits, as command calls (empty: nothing to do)
    // Moves the clips by `seconds`, clamped so that none leaves the document. `moved` gets their keys after the edit.
    std::vector<ModelCall> move(const std::vector<std::string>& clips, double seconds,
                                std::vector<std::string>* moved = nullptr) const;
    // An end of an item was dragged: what it has now.
    std::vector<ModelCall> trim(std::string_view clip, double start, double length,
                                std::vector<std::string>* moved = nullptr) const;
    // `error` says why nothing is removed.
    std::vector<ModelCall> remove(const std::vector<std::string>& clips, std::string* error = nullptr) const;
    std::vector<ModelCall> set_key(int track, const Json& key) const;
    std::vector<ModelCall> move_key(int track, double from, double to) const;
    // All the keys of a property track at once, as the curve view leaves them (never none).
    std::vector<ModelCall> replace_keys(int track, Json keys) const;
    std::vector<ModelCall> add_item(int track, const Json& item) const;
    std::vector<ModelCall> set_item(int track, int source, const Json& set) const;
    std::vector<ModelCall> set_track(int track, const char* field, const Json& value) const;
    std::vector<ModelCall> remove_track(int track) const;
    std::vector<ModelCall> set_duration(double seconds) const;
    // Markers: the command takes the whole list.
    std::vector<ModelCall> add_marker(double t, const std::string& name) const;
    std::vector<ModelCall> rename_marker(int marker, const std::string& name) const;
    std::vector<ModelCall> move_marker(int marker, double t) const;
    std::vector<ModelCall> remove_marker(int marker) const;

private:
    void build_rows();
    void index_items();
    void prune_selection();
    ModelCall call(const char* command, Json args) const;
    std::vector<ModelCall> markers_call(Json list) const;
    Json markers_json() const;

    std::shared_ptr<const TimelineDoc> doc_;
    Json raw_;
    std::vector<Row> rows_;
    std::map<std::string, std::vector<int>> groups_;  // entity -> its tracks, when there are two or more
    std::set<std::string> folded_;
    std::vector<std::vector<int>> itemIndex_;              // [track][index in the file] -> index in the document
    std::vector<std::vector<std::pair<int, int>>> marks_;  // [row of a folded group] -> (track, key or item)
    std::uint64_t revision_ = 1;
};

}  // namespace fa::editor
