// Lists, trees, tables and grids of pictures (docs/design/TOOLUI_WIDGETS.md, "Views of many rows"). Each shows a
// model it does not copy: it asks for the rows it needs, so 100,000 rows cost what the ones on screen cost. A row is
// known by its key, never by its place: what is selected, open, being renamed or dragged stays when the model is
// filtered, sorted or read again.
#pragma once

#include <cstddef>
#include <cstdint>
#include <functional>
#include <initializer_list>
#include <iterator>
#include <map>
#include <memory>
#include <optional>
#include <set>
#include <string>
#include <string_view>
#include <unordered_map>
#include <vector>

#include "fa/toolui/widgets/common.h"

namespace fa::toolui {

// ---- Models ----------------------------------------------------------------------------------------------------------

// Every model is one: between two builds a view asks its model whether it has a row (registry_scroll_to), and this is how
// it knows that the model is still there. Copying a model makes another one, and so does assigning over one: what it had
// is gone, whatever its revision says.
class ModelLife {
public:
    ModelLife() = default;
    ModelLife(const ModelLife&) {}
    ModelLife& operator=(const ModelLife&) {
        token_ = std::make_shared<char>(char(0));
        return *this;
    }
    std::weak_ptr<const void> watch() const { return token_; }

private:
    std::shared_ptr<const void> token_ = std::make_shared<char>(char(0));
};

// The rows of a list, in the order they are shown. Keys are the model's own and not empty; two rows never share one.
class ListModel : public ModelLife {
public:
    virtual ~ListModel() = default;
    virtual std::size_t count() const = 0;
    virtual std::string key(std::size_t row) const = 0;
    // Asked often: answer without looking at every row.
    virtual std::optional<std::size_t> index_of(std::string_view key) const = 0;
    virtual std::string text(std::size_t row) const = 0;  // what the row is called: shown, searched by typing
    // What a rename starts with, when that is not all of text(): a file without its folder, a name without its id.
    virtual std::string edit_text(std::size_t row) const { return text(row); }
    // Of edit_text(), how many bytes are selected when a rename starts (a name without its extension); 0: all of it.
    virtual std::size_t edit_select(std::size_t) const { return 0; }
    // What the pointer resting on the row says ("": nothing). A tooltip on a row's content would take its clicks.
    virtual std::string tip(std::size_t) const { return {}; }
    virtual std::optional<Icon> icon(std::size_t) const { return std::nullopt; }
    // Of a grid's tile with no picture: a short word in the icon's place ("": the icon).
    virtual std::string badge(std::size_t) const { return {}; }
    // Of a grid's tile: a word in its corner saying that something is wrong with it ("": none).
    virtual std::string mark(std::size_t) const { return {}; }
    virtual bool can_rename(std::size_t) const { return true; }
    // Rows of different heights: then height() of every row is read once per revision() and count().
    virtual bool mixed_heights() const { return false; }
    virtual float height(std::size_t) const { return kAuto; }  // logical units; kAuto: a control's
    // Another value whenever the rows, their order or their heights are others, and only then: a view reads it during
    // its build. A callback that changes the model at every build stops being given another one after three in a row,
    // and the view says so in Ui::errors().
    virtual std::uint64_t revision() const { return 0; }
};

// A model of rows the caller holds in a vector. Call changed() after changing them.
class VectorModel : public ListModel {
public:
    struct Item {
        std::string key, text;
        std::optional<Icon> icon;
    };
    std::vector<Item> items;

    VectorModel() = default;
    explicit VectorModel(std::vector<Item> list) : items(std::move(list)) {}
    void changed() {
        ++revision_;
        indexed_ = false;
    }
    std::size_t count() const override { return items.size(); }
    std::string key(std::size_t row) const override { return items[row].key; }
    std::optional<std::size_t> index_of(std::string_view key) const override;
    std::string text(std::size_t row) const override { return items[row].text; }
    std::optional<Icon> icon(std::size_t row) const override { return items[row].icon; }
    std::uint64_t revision() const override { return revision_; }

private:
    mutable std::unordered_map<std::string, std::size_t> index_;
    mutable bool indexed_ = false;
    std::uint64_t revision_ = 0;
};

// The nodes of a tree. "" is what holds the roots. revision() must change with every change of the tree: what is shown
// of it is kept until then.
class TreeModel : public ModelLife {
public:
    virtual ~TreeModel() = default;
    virtual std::size_t child_count(std::string_view key) const = 0;
    virtual std::string child(std::string_view key, std::size_t i) const = 0;
    virtual std::optional<std::string> parent(std::string_view key) const = 0;  // "" of a root; none: no such node
    virtual std::string text(std::string_view key) const = 0;
    virtual std::string edit_text(std::string_view key) const { return text(key); }  // as ListModel::edit_text
    virtual std::string tip(std::string_view) const { return {}; }                   // as ListModel::tip
    virtual std::optional<Icon> icon(std::string_view) const { return std::nullopt; }
    virtual bool can_rename(std::string_view) const { return true; }
    virtual std::uint64_t revision() const { return 0; }
};

// ---- What is kept by the caller --------------------------------------------------------------------------------------

// The selected keys: a std::set of them, except for a range of thousands of rows, which is kept as the list of their
// keys in the order of the model (made in about a millisecond; a set of 100,000 takes twenty) plus what was added and
// taken out since. Iterating gives each key once; in the order of the keys only while no such range is held.
class KeySet {
public:
    using Set = std::set<std::string, std::less<>>;
    // A range of rows. Shared between copies and never changed once a set holds it.
    struct Rows {
        std::vector<std::string> keys;
        const void* model = nullptr;  // with the next four: which rows of which model they are
        std::weak_ptr<const void> life;
        std::size_t count = 0, first = 0;
        std::uint64_t revision = 0;
        // A flat hash of `keys` (the row plus one, 0: free), made the first time a key is looked for. One block: a
        // hundred thousand nodes would take the milliseconds a frame has.
        mutable std::vector<std::uint32_t> index;
        bool holds(std::string_view key) const;
    };

    class const_iterator {
    public:
        using iterator_category = std::forward_iterator_tag;
        using value_type = std::string;
        using difference_type = std::ptrdiff_t;
        using pointer = const std::string*;
        using reference = const std::string&;

        const_iterator() = default;
        reference operator*() const { return row_ < rows() ? of_->rows_->keys[row_] : *at_; }
        pointer operator->() const { return &**this; }
        const_iterator& operator++() {
            if (row_ < rows()) {
                ++row_;
                skip();
            } else {
                ++at_;
            }
            return *this;
        }
        const_iterator operator++(int) {
            const_iterator was = *this;
            ++*this;
            return was;
        }
        bool operator==(const const_iterator& other) const { return row_ == other.row_ && at_ == other.at_; }

    private:
        friend class KeySet;
        const_iterator(const KeySet* of, std::size_t row, Set::const_iterator at) : of_(of), row_(row), at_(at) {}
        std::size_t rows() const { return of_->rows_ ? of_->rows_->keys.size() : 0; }
        void skip() {
            while (row_ < rows() && of_->removed_.count(of_->rows_->keys[row_])) ++row_;
        }
        const KeySet* of_ = nullptr;
        std::size_t row_ = 0;
        Set::const_iterator at_{};
    };

    KeySet() = default;
    KeySet(std::initializer_list<std::string> keys) : set_(keys) {}
    KeySet(Set keys) : set_(std::move(keys)) {}
    // The keys of a range, and others that are not in it.
    KeySet(std::shared_ptr<const Rows> rows, Set others) : set_(std::move(others)), rows_(std::move(rows)) {}

    bool contains(std::string_view key) const {
        if (set_.find(key) != set_.end()) return true;
        return rows_ && removed_.find(key) == removed_.end() && rows_->holds(key);
    }
    std::size_t count(std::string_view key) const { return contains(key) ? 1 : 0; }
    std::size_t size() const { return set_.size() + (rows_ ? rows_->keys.size() - removed_.size() : 0); }
    bool empty() const { return size() == 0; }
    bool insert(const std::string& key);                                         // false: it was there
    void insert(const const_iterator&, const std::string& key) { insert(key); }  // as a std::set takes it
    std::size_t erase(std::string_view key);
    void clear() {
        set_.clear();
        removed_.clear();
        rows_.reset();
    }
    const_iterator begin() const {
        const_iterator out(this, 0, set_.begin());
        out.skip();
        return out;
    }
    const_iterator end() const { return const_iterator(this, rows_ ? rows_->keys.size() : 0, set_.end()); }
    bool operator==(const KeySet& other) const;

    // The set itself, or null while a range is held.
    const Set* plain() const { return rows_ ? nullptr : &set_; }
    Set* plain() { return rows_ ? nullptr : &set_; }
    // The range held, or null; whole(): nothing was added to it nor taken out.
    const Rows* rows() const { return rows_.get(); }
    bool whole() const { return rows_ && set_.empty() && removed_.empty(); }

private:
    Set set_;  // without a range the keys; with one, those added to it
    Set removed_;
    std::shared_ptr<const Rows> rows_;
};

struct Selection {
    KeySet keys;
    std::string cursor, anchor;        // where the keyboard is, and where a range starts
    std::string column, anchorColumn;  // of a table whose cells are selected

    bool contains(std::string_view key) const { return keys.contains(key); }
    std::size_t size() const { return keys.size(); }
    void clear() {
        keys.clear();
        cursor.clear();
        anchor.clear();
    }
    // One row only.
    void select(const std::string& key) {
        keys = {key};
        cursor = anchor = key;
    }
};

// Which nodes of a tree are open: it keeps the ones the user opened or closed, by key.
class OpenKeys {
public:
    bool open(std::string_view key, bool startOpen) const { return startOpen != (other_.find(key) != other_.end()); }
    void set(std::string_view key, bool open, bool startOpen);
    void clear() {
        other_.clear();
        ++revision_;
    }
    // The keys whose state is not startOpen's: what a host saves and gives back.
    const std::set<std::string, std::less<>>& flipped() const { return other_; }
    void restore(std::set<std::string, std::less<>> flipped) {
        other_ = std::move(flipped);
        ++revision_;
    }
    std::uint64_t revision() const { return revision_; }

private:
    std::set<std::string, std::less<>> other_;
    std::uint64_t revision_ = 0;
};

// ---- What the views share --------------------------------------------------------------------------------------------

// The row a callback declares the inside of. A callback that runs while the rows are declared (content, tail, a table's
// cell, a grid's thumbnail) may change the model: erase, add or reorder rows. The change must give the model another
// count() or revision() (a tree: another revision()). The view then declares no more rows in that build and asks for one
// more. What the callback was given (RowInfo, CellInfo) is a copy, good after the change.
struct RowInfo {
    std::size_t row = 0;  // in the order shown
    std::string key, text;
    bool selected = false, cursor = false;
};

// Where something dragged would go: before or after the row of `key`, or into it. key "": into the view itself.
enum class DropSide : std::uint8_t { Before, Into, After };
struct DropPlace {
    std::string key;
    DropSide side = DropSide::Into;
};
struct Drop {
    DragData data;
    DropPlace place;
};
struct Rename {
    std::string key, value;
    std::string column;  // of a table whose cells are renamed
};
// Why a typed name is not one (an empty text: it is). The field stays open and says it under itself.
using RenameCheck = std::function<Text(const Rename&)>;

// The rows that are dragged, the selected ones in their order: what they are as data, or none.
using DragSource = std::function<std::optional<DragData>(const std::vector<std::string>& keys)>;
// Whether what is dragged can go there, and why not.
using DropCheck = std::function<DropVerdict(const DragData& data, const DropPlace& place)>;

struct ListResult : WidgetResult {
    // `changed`: what is selected is another set.
    std::optional<std::string> activated;  // a double click or Enter on this row
    std::vector<std::string> remove;       // Delete was pressed: the selected rows, in their order
    std::optional<std::string> context;    // its context menu was asked for: the row, "" the empty space
    std::optional<Rename> renamed;         // a new name was typed: the model is the caller's to change
    std::string renameField;               // while a row is renamed: the id of the field
    std::optional<Drop> dropped;           // let go over it, and accepted
    std::size_t first = 0, declared = 0;   // the rows this build declared
    // false while a slow operation on many rows goes on over several builds: the sort of a table (the old order is
    // shown), the reading of a tree (the old rows, or the first ones) or the search for a typed name.
    bool settled = true;
    bool atEnd = true;  // of a list: its last row is in sight at the bottom (ListProps::followEnd)
};

// ---- List ------------------------------------------------------------------------------------------------------------

struct ListProps {
    Text name;                          // what it is, for the registry and for tools
    const ListModel* model = nullptr;   // the rows; null: none
    Selection* selection = nullptr;     // null: the list keeps it
    bool multiple = true;               // Shift and Cmd/Ctrl select more than one
    bool renamable = false;             // F2 renames the row of the cursor
    RenameCheck renameCheck;            // none: every name is one
    bool typeToFind = true;             // typing goes to the next row that starts with it
    std::optional<std::string> rename;  // the rename of this row starts now: given for one build, to the row's key
    Text placeholder;                   // shown while there are no rows
    // The view starts at its last row and stays there while rows are added, for as long as it is there: once it is
    // scrolled back the rows stay where they are, and going down to the end again takes it up (ListResult::atEnd).
    bool followEnd = false;
    std::function<void(Ui&, const RowInfo&)> content;  // what a row holds; else its icon and its text
    std::function<void(Ui&, const RowInfo&)> tail;     // at the right end of a row: small buttons
    std::function<void()> above;  // Home, and Up on the first row, go here instead: a row the host keeps over them
    DragSource drag;                                   // rows can be dragged
    DropCheck accept;                                  // things can be dropped on it
    bool dropBetween = true;                           // between two rows
    bool dropInto = false;                             // into a row
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
};
ListResult list(Ui& ui, std::string_view key, const ListProps& props);
// The id of the node of the row (or tile) `key` of the list, tree or grid whose id is `viewId`, declared or not:
// ui.last_rect() of it is where it was, for a menu opened from the keyboard or a tool that points at it.
std::string view_row_id(std::string_view viewId, std::string_view key);

// ---- Tree ------------------------------------------------------------------------------------------------------------

struct TreeProps {
    Text name;
    const TreeModel* model = nullptr;
    Selection* selection = nullptr;
    OpenKeys* open = nullptr;  // null: the tree keeps it
    bool startOpen = false;    // a node nobody opened nor closed is open
    std::string filter;        // only the nodes whose text holds it, and their parents, opened
    bool multiple = true;
    bool renamable = false;
    RenameCheck renameCheck;            // none: every name is one
    bool typeToFind = true;             // typing goes to the next row that starts with it
    std::optional<std::string> rename;  // the rename of this row starts now: given for one build, to the row's key
    Text placeholder;
    std::function<void(Ui&, const RowInfo&)> content;
    std::function<void(Ui&, const RowInfo&)> tail;
    std::function<void()> above;  // ListProps::above
    DragSource drag;
    DropCheck accept;
    bool dropBetween = true;
    bool dropInto = true;
    // Which rows take things into them; none: every one. The others are dropped beside, on their upper or lower half.
    std::function<bool(const std::string& key)> dropsInto;
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
};
// ui.reveal(its id, key) opens the parents of `key` and scrolls to it. `first` and `declared` count the rows shown.
ListResult tree(Ui& ui, std::string_view key, const TreeProps& props);

// ---- Table -----------------------------------------------------------------------------------------------------------

struct TableColumn {
    std::string key;  // what the model and the state know it by
    Text name;
    float width = 120.0f, minWidth = 40.0f;
    bool sortable = true;
    // Of a host that sorts its rows itself (sortable false, TableResult::headerClicked): the arrow in the header
    // (1 ascending, -1 descending, 0 none) and what follows it (the place of a key among several: "2").
    int sorted = 0;
    std::string mark;
    Text tooltip;  // of the header
};

class TableModel : public ListModel {
public:
    virtual std::string cell(std::size_t row, std::string_view column) const = 0;
    // The order of two rows by a column (< 0: a first). As shipped: numbers by value and before texts, texts without
    // regard to the case of A to Z. Rows that compare the same keep the order of their keys.
    virtual int compare(std::size_t a, std::size_t b, std::string_view column) const;
    // TableProps::edit: whether a cell is edited as text where it is (false: Enter, F2, Space and a double click on it
    // give ListResult::activated, for the host's own picker), and whether dragging it sideways changes its number
    // (TableResult::scrub).
    virtual bool can_edit(std::size_t row, std::string_view) const { return can_rename(row); }
    virtual bool scrubs(std::size_t, std::string_view) const { return false; }
};

// What the user made of the columns; a host saves and gives it back.
struct TableState {
    std::vector<std::string> order;      // column keys; the ones not here follow, in the order declared
    std::map<std::string, float> width;  // the ones resized, logical units
    std::set<std::string> hidden;
    std::string sort;  // the column the rows are sorted by, "" the model's order
    bool descending = false;
};

struct CellInfo {
    std::size_t row = 0;  // in the order shown
    std::string key, column, text;
    bool selected = false;
};

struct TableProps {
    Text name;
    const TableModel* model = nullptr;
    std::vector<TableColumn> columns;
    TableState* state = nullptr;  // null: the table keeps it
    Selection* selection = nullptr;
    int frozen = 0;                                  // the first columns shown, which do not scroll sideways
    bool cells = false;                              // cells are selected, not rows
    std::function<void(Ui&, const CellInfo&)> cell;  // what a cell holds; else its text
    bool multiple = true;
    bool renamable = false;
    RenameCheck renameCheck;  // none: every name is one
    // A spreadsheet (with `cells`): typing replaces the cell of the cursor; Enter, F2 or a double click edit its text;
    // Enter goes down (Shift: up), Tab right (Shift: left), the up and down arrows too, and all the arrows when typing
    // started it; Escape gives up. What was typed comes as ListResult::renamed. Mod+C quotes a cell that holds tabs,
    // newlines or quotes, Mod+V gives TableResult::pasted, and Delete gives ListResult::remove for the host to decide.
    bool edit = false;
    // In a panel with Interaction::keepsKeyboard: a press on the panel's buttons leaves the keyboard on the table, and one
    // on the table gives it the keyboard (Interaction::panelKeys).
    bool panelKeys = false;
    std::optional<std::string> rename;  // the edit of the cursor's cell in this row starts now: given for one build
    Text placeholder;
    DragSource drag;
    DropCheck accept;
    bool dropBetween = true;
    bool dropInto = false;
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
};

// A header was clicked, or pressed with Enter or Space.
struct TableHeaderClick {
    std::string column;
    std::uint8_t modifiers = 0;  // mods:: bits
};
// A drag of a cell that TableModel::scrubs: `distance` is how far it is from where it began, in logical units.
struct TableScrub {
    enum class Phase : std::uint8_t { Move, End, Cancel };
    std::string key, column;
    float distance = 0.0f;
    bool fine = false;  // Shift is held
    Phase phase = Phase::Move;
};

struct TableResult : ListResult {
    std::optional<std::string> headerContext;  // the context menu of this column's header
    bool layoutChanged = false;                // the state is another: order, width, hidden or sort
    std::optional<std::string> copied;         // Mod+C put this on the clipboard, one line per row, tabs between cells
    std::optional<TableHeaderClick> headerClicked;
    std::optional<std::string> pasted;  // of TableProps::edit: the clipboard's text, on Mod+V
    std::optional<TableScrub> scrub;
    std::string editing;  // while a cell is edited: the id of its field
};
TableResult table(Ui& ui, std::string_view key, const TableProps& props);
// The id of the cell of `column` in the row `rowKey` of the table whose id is `tableId`; frozen: one of the columns
// that do not scroll. A cell scrolled out of sight is not declared.
std::string table_cell_id(std::string_view tableId, std::string_view rowKey, std::string_view column, bool frozen);
// The same of a column's header.
std::string table_header_id(std::string_view tableId, std::string_view column, bool frozen);

// Shows or hides a column; the last one shown cannot be hidden. False: nothing changed.
bool set_column_hidden(TableState& state, const std::vector<TableColumn>& columns, const std::string& column,
                       bool hidden);
// The columns shown, in their order.
std::vector<std::string> shown_columns(const TableState& state, const std::vector<TableColumn>& columns);

// ---- Grid of pictures ------------------------------------------------------------------------------------------------

struct Thumbnail {
    std::uint32_t view = 0;  // the texture's view, as DrawList::image takes it
    Vec2 size;               // of the picture, pixels
    Vec2 uv0{0.0f, 0.0f}, uv1{1.0f, 1.0f};
    bool nearest = false;  // pixel art
};

// Where a grid gets its pictures. It is asked at every build for the tiles seen, and told when one is no longer seen.
class ThumbnailSource {
public:
    virtual ~ThumbnailSource() = default;
    // None while there is no picture (yet): the icon is shown. A source that loads calls Ui::invalidate() when done.
    virtual std::optional<Thumbnail> thumbnail(const std::string& key) = 0;
    virtual void dropped(const std::string&) {}
};

struct GridProps {
    Text name;
    const ListModel* model = nullptr;
    Selection* selection = nullptr;
    float tile = 96.0f;  // the side of a picture, logical units
    ThumbnailSource* thumbnails = nullptr;
    bool multiple = true;
    bool renamable = false;
    RenameCheck renameCheck;            // none: every name is one
    std::optional<std::string> rename;  // the rename of this row starts now: given for one build, to the row's key
    Text placeholder;
    DragSource drag;
    DropCheck accept;
    bool dropBetween = false;
    bool dropInto = true;
    Text tooltip;
    bool enabled = true;
    Text reason;
    bool shown = true;
    Layout layout;
    // As TableProps::panelKeys: a press on a tile gives the grid the keyboard in a panel with Interaction::keepsKeyboard.
    bool panelKeys = false;
};
ListResult grid(Ui& ui, std::string_view key, const GridProps& props);

}  // namespace fa::toolui
