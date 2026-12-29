// What lists, trees, tables and grids share: rows that are declared only while they are seen, the selection by key, the
// keyboard, renaming in place, and drag and drop (fa/toolui/widgets/lists.h).
#pragma once

#include <chrono>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <type_traits>
#include <vector>

#include "fa/toolui/widgets/fields.h"
#include "fa/toolui/widgets/lists.h"

namespace fa::toolui::lists {

inline constexpr std::size_t kOverscan = 1;       // lines declared past each end of what is seen
inline constexpr int kMostCuts = 3;               // builds in a row cut by a change of the model, then no more
inline constexpr std::size_t kMaxRowName = 1024;  // bytes of a row's text that are shown
inline constexpr std::size_t kMaxRowKey = 100;    // a longer key is hashed in the row's id
inline constexpr std::size_t kMaxFind = 128;      // bytes typed to find a row
inline constexpr std::size_t kManyRows = 4096;    // a range of this many is held as a list, not as a set
inline constexpr std::size_t kSyncRows = 8192;    // sorted at once; more are sorted a part per build
inline constexpr std::size_t kSyncNodes = 4096;   // of a tree, read in a build whatever the clock says
inline constexpr std::size_t kFindRows = 8192;    // looked at in a build for the row that was typed
inline constexpr std::chrono::microseconds kSliceTime{1500};  // of a slow operation, in a build
inline constexpr std::size_t kMaxSuggested = 1000;            // rows a "did you mean" is looked for in
inline constexpr double kFindSeconds = 1.0;                   // after this long, typing starts a new search
inline constexpr double kOpenSeconds = 0.6;                   // a closed node held over opens
inline constexpr float kEdgeSpeed = 480.0f;                   // logical units a second while a drag is at an edge
inline constexpr float kMaxRowHeight = 4096.0f;               // of a mixed row

// The part of a slow one-shot operation that one build does: `atLeast` units of work, then more until about kSliceTime
// has gone. The result is the same however it is cut.
class Slice {
public:
    explicit Slice(std::size_t atLeast = 0) : atLeast_(atLeast), from_(std::chrono::steady_clock::now()) {}
    static Slice whole() { return Slice(static_cast<std::size_t>(-1)); }  // to the end
    bool more(std::size_t units = 1) {                                    // false: go on in the next build
        done_ += units;
        if (over_ || done_ < atLeast_ || done_ - checked_ < 256) return !over_;
        checked_ = done_;
        over_ = std::chrono::steady_clock::now() - from_ >= kSliceTime;
        return !over_;
    }

private:
    std::size_t atLeast_, done_ = 0, checked_ = 0;
    std::chrono::steady_clock::time_point from_;
    bool over_ = false;
};

// The key of the node of a row, and the id it gets under `prefix`.
std::string row_node_key(std::string_view key);
std::string row_id(std::string_view prefix, std::string_view key);

struct Declared {
    std::string key, id;
    std::size_t at = 0;  // the row it was: of two with one key, the one that was pressed
};

// What a model says of its rows: another one when they are not the same.
struct Stamp {
    std::size_t count = 0;
    std::uint64_t revision = 0;
    bool operator==(const Stamp&) const = default;
};

// Kept by the view's id.
struct ViewState {
    Selection own;        // the selection of a view that was given none
    double offset = 0.0;  // of the rows, logical units from their top
    float given = 0.0f;   // what the scroll area was told, to see a scroll that came from elsewhere
    bool placed = false;
    std::string anchorKey;  // the first row seen: it stays where it is when the model changes
    double anchorDelta = 0.0;
    std::vector<Declared> rows;  // declared by the last build
    std::size_t cursorRow = 0;   // where the cursor was, for when its row goes away
    std::size_t anchorRow = 0;   // where the row a range starts from was
    std::string find;
    double findAt = -1.0e9;
    // The search for what was typed, while it takes more than a build: rows [0, sought) from seekFrom are not it.
    std::string seek, seekCursor;
    std::size_t seekFrom = 0, sought = 0;
    Stamp seekStamp;
    std::string renaming, renameColumn, renameText;
    std::optional<std::string> renameStart;  // of an edit that typing started: what the field opens with
    bool renameNew = false;
    std::size_t renameSelect = 0;  // of the name, the bytes selected when its field opens
    Stamp renameStamp;             // of the model when the row being renamed was last declared
    std::string renameValue;       // the name the field was given
    int cuts = 0;                  // builds in a row during which the model changed, up to kMostCuts
    // What the row check of the last build asks: kept here so that the check is one pointer (RowCheck).
    std::weak_ptr<const void> checkedLife;
    const ListModel* checked = nullptr;
    // Where each line of mixed heights starts.
    std::vector<double> tops;
    const void* topsModel = nullptr;
    std::uint64_t topsRevision = 0;
    std::size_t topsCount = 0;
    float topsScale = 0.0f;
    float barGrab = 0.0f;
    bool barHeld = false;
    double scrollAt = -1.0;  // the last step of the scroll of a drag at an edge
    std::string hover;       // the node a drag rests on
    double hoverSince = 0.0;
    std::optional<std::string> reveal;  // waits until the view has a size and its rows their order
    bool revealed = false;              // the row of `reveal` was shown, and the order is still being made
    bool atEnd = true;                  // the last build left it scrolled to its end (ViewSpec::followEnd)
};

struct ViewSpec {
    std::string_view kind;
    Role role = Role::List, rowRole = Role::ListItem;
    Selection* selection = nullptr;
    bool multiple = true, renamable = false, dropBetween = true, dropInto = false;
    bool typeToFind = true;
    bool sheet = false;      // TableProps::edit
    bool followEnd = false;  // ListProps::followEnd
    bool panelKeys = false;  // TableProps::panelKeys, GridProps::panelKeys
    Text name, placeholder;
    const DragSource* drag = nullptr;
    const DropCheck* accept = nullptr;
    const std::function<bool(const std::string&)>* dropsInto = nullptr;  // TreeProps::dropsInto
    const std::function<void(Ui&, const RowInfo&)>* content = nullptr;
    const std::function<void(Ui&, const RowInfo&)>* tail = nullptr;
    const std::function<void()>* above = nullptr;
    const std::string* rename = nullptr;  // the row whose rename starts at this build
    const RenameCheck* renameCheck = nullptr;
    Text tooltip, reason;
    bool enabled = true, shown = true;
    Layout layout;
};

// One build of one view. The rows are those of `model`, in its order.
class View {
public:
    View(Ui& ui, std::string_view key, ViewSpec spec, const ListModel* model, ListResult& out);
    virtual ~View() = default;
    void run();
    bool partial() const { return partial_; }  // the last run() left rows it would have declared

protected:
    // ---- What a kind of view changes ----------------------------------------------------------------------------------
    virtual std::size_t columns(float /*widthPx*/) const { return 1; }
    virtual float line_height() const;  // of lines of one height
    virtual float line_gap() const { return 0.0f; }
    virtual float body_width() const;                       // what the rows would like to be given
    virtual std::size_t wanted_lines() const { return 8; }  // and how many lines, at most
    virtual bool even_lines() const { return false; }       // every line line_height(), whatever the model says
    virtual bool bar_room() const { return false; }         // the room of the scroll bar is kept while there is none
    virtual void read_input() {}                            // its own input, before the shared one
    virtual bool key_input(const FieldInput&) { return false; }
    virtual void row_input(std::size_t /*row*/, const Declared&) {}
    // Text that reached the view: true when it is used (else it looks for a row).
    virtual bool text_input(const std::string&) { return false; }
    // Input that came after the one that started a rename, before its field exists: true when it is used.
    virtual bool pending_input(const FieldInput&) { return false; }
    // Around the field of a rename: what it is given, and what it did (true: the rename ends now, `commit` says
    // whether what it holds is given).
    virtual void field_props(TextFieldProps&) {}
    virtual bool field_done(const std::string& /*fieldId*/, bool /*left*/, bool& /*commit*/) { return false; }
    virtual bool refresh() { return false; }       // the model is another after the input
    virtual bool settled() const { return true; }  // false: rows or their order are still being made
    virtual bool stale() const { return false; }   // rows of before are shown: some may be gone (row_lost)
    virtual void declare_row(std::size_t row, const std::string& nodeKey);
    // The row being renamed, its field alone: for a build that a change of the model cut before it. Nothing is asked of
    // the model, whose rows may be in other places.
    virtual void declare_renamed();
    // Of a model that changes at every build: the row is not in it any more.
    virtual bool row_lost(std::size_t /*row*/) const { return false; }
    virtual std::optional<std::size_t> item_at(double x, double y) const;  // logical, from the top left of the rows
    virtual DropPlace place_at(double x, double y) const;
    virtual Rect mark_of(const DropPlace& place) const;  // of the drop indicator, logical, from the top of the rows
    virtual void held_over(const DropPlace&) {}
    virtual void before_rows() {}
    virtual void after_rows() {}
    virtual void body_desc(NodeDesc&) {}
    virtual bool wheel_wanted() const { return false; }
    virtual std::string field_id(const std::string& rowId, const std::string& /*column*/) const {
        return rowId + "/rename";
    }
    virtual bool can_rename(std::size_t row) const { return model_->can_rename(row); }
    virtual std::string rename_value(std::size_t row, const std::string& /*column*/) const {
        return model_->edit_text(row);
    }
    virtual std::string rename_column() const { return {}; }
    // The model the caller gave, or what stands for it: its stamp, and whether it has a row for the key of a node.
    virtual Stamp source_stamp() const;
    virtual const ListModel* checked_rows() const { return model_; }
    virtual RowCheck row_check();

    // ---- What they use --------------------------------------------------------------------------------------------------
    Selection& selection() const { return *selection_; }
    std::size_t count() const { return count_; }
    // The model is not the one that was measured: no row of it may be asked for by its place. Of one that changes at
    // every build (kMostCuts) only another count says so: the places up to it are still there.
    bool changed() const {
        const Stamp now = source_stamp();
        return capped_ ? now.count != stamp_.count : !(now == stamp_);
    }
    std::size_t line_count() const { return lines_; }
    double line_top(std::size_t line) const;
    double line_size(std::size_t line) const;
    double total() const;
    std::size_t line_at(double y) const;
    std::optional<std::size_t> cursor_index() const;
    // Where the row of `key` is: `last` when it is still there (two rows may have one key), else what the model finds.
    const KeySet::Rows* range_shown() const;  // the range selected, when it is of the rows as they are now
    std::optional<std::size_t> position_of(std::string_view key, std::size_t last) const;
    std::optional<std::size_t> find_row(std::string_view key) const;  // by key, or by the key of its node
    std::vector<std::string> selected_in_order() const;
    bool draggable() const { return spec_.drag && *spec_.drag; }
    bool keys_shown() const;  // the keyboard is on the view and shows

    void select_only(const std::string& key);
    void select_range(std::size_t from, std::size_t to, bool add);
    void click(std::size_t row, std::uint8_t modifiers);
    void move(std::size_t row, std::uint8_t modifiers);  // the keyboard goes there
    void show(std::size_t row);                          // scrolls until it is seen
    void begin_rename(std::size_t row, std::optional<std::string> typed = std::nullopt);
    void end_rename();
    void cancel_rename();  // what was typed is not given
    std::string rename_id() const;

    // Puts the desc of a row (or tile) of `row` in `desc`: the caller adds what its view has.
    RowInfo row_desc(std::size_t row, NodeDesc& desc) const;
    // The field in the place of a name while it is renamed; false when it is not.
    bool rename_field(const std::string& key, const std::string& column, const std::string& value);
    // RenameCheck's answer for a typed name (the name it had is always one).
    Text rename_problem(const std::string& key, const std::string& column, const std::string& value,
                        const std::string& typed) const;
    // The icon and the text of a row, or the field, or what the caller's content() declares.
    void row_content(std::size_t row, const RowInfo& info);
    void row_tail(const RowInfo& info);

    Ui& ui_;
    std::string key_;
    ViewSpec spec_;
    const ListModel* model_;
    ListResult& out_;
    std::string id_, viewId_, bodyId_, barId_;
    ViewState& mem_;
    float scale_ = 1.0f;
    Rect body_;          // where the rows were, pixels
    double view_ = 0.0;  // the height seen, logical
    bool measured_ = false;
    float lineHeight_ = 24.0f;

private:
    void measure();
    void follow();
    void wheel_and_bar();
    void pointer_input();
    void start_drag();
    void keyboard(const Response& own);
    void type_to_find(const std::string& text);
    void seek_more();
    void key(const FieldInput& input);
    bool leave_upwards();  // ViewSpec::above, if there is one
    void set_from(const Json& value);
    void drop_target();
    void clamp();
    void declare();
    void declare_bar();

    Selection* selection_;
    std::size_t count_ = 0, lines_ = 0, cols_ = 1;
    bool mixed_ = false, fieldSeen_ = false;
    bool scrolled_ = false;      // the user moved the rows in this build
    std::size_t soughtNow_ = 0;  // rows this build has looked at for the typed one
    bool capped_ = false, partial_ = false;
    float lineGap_ = 0.0f;
    Stamp stamp_;  // of the last measure
    std::optional<DropPlace> mark_;
};

}  // namespace fa::toolui::lists
