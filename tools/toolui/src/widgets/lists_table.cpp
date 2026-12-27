// The table (fa/toolui/widgets/lists.h): the rows of a list with columns. The header above them sorts, resizes, moves and
// shows the columns; the frozen ones stay while the rest scroll sideways, all by the same offset.
#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <memory>
#include <numeric>
#include <utility>

#include "clip.h"
#include "fa/platform/clipboard.h"
#include "widgets/lists_core.h"
#include "widgets/widget.h"

namespace fa::toolui {

namespace {

constexpr float kLeastWidth = 16.0f, kMostWidth = 4096.0f;  // of a column

// A whole text as a finite number; false: it is not one.
bool number_of(const std::string& text, double& out) {
    if (text.empty()) return false;
    const char first = text.front();
    if (!(first == '-' || first == '+' || first == '.' || (first >= '0' && first <= '9'))) return false;
    char* end = nullptr;
    out = std::strtod(text.c_str(), &end);
    return end == text.c_str() + text.size() && std::isfinite(out);
}

// Every column key once, in the order of the state: the ones it does not say follow as declared.
std::vector<std::string> ordered_columns(const TableState& state, const std::vector<TableColumn>& columns) {
    std::vector<std::string> out;
    out.reserve(columns.size());
    std::set<std::string_view> left;
    for (const TableColumn& c : columns) left.insert(c.key);
    for (const std::string& key : state.order)
        if (left.erase(key)) out.push_back(key);
    for (const TableColumn& c : columns)
        if (left.erase(c.key)) out.push_back(c.key);
    return out;
}

}  // namespace

int TableModel::compare(std::size_t a, std::size_t b, std::string_view column) const {
    const std::string x = cell(a, column), y = cell(b, column);
    double u = 0.0, v = 0.0;
    const bool left = number_of(x, u), right = number_of(y, v);
    if (left != right) return left ? -1 : 1;
    if (left) return u < v ? -1 : u > v ? 1 : 0;
    const auto lower = [](char c) { return static_cast<unsigned char>(c >= 'A' && c <= 'Z' ? c - 'A' + 'a' : c); };
    for (std::size_t i = 0; i < x.size() && i < y.size(); ++i)
        if (lower(x[i]) != lower(y[i])) return lower(x[i]) < lower(y[i]) ? -1 : 1;
    return x.size() < y.size() ? -1 : x.size() > y.size() ? 1 : 0;
}

std::vector<std::string> shown_columns(const TableState& state, const std::vector<TableColumn>& columns) {
    std::vector<std::string> all = ordered_columns(state, columns), out;
    for (const std::string& key : all)
        if (!state.hidden.count(key)) out.push_back(key);
    if (out.empty() && !all.empty()) out.push_back(all.front());
    return out;
}

bool set_column_hidden(TableState& state, const std::vector<TableColumn>& columns, const std::string& column,
                       bool hidden) {
    const bool known =
        std::any_of(columns.begin(), columns.end(), [&](const TableColumn& c) { return c.key == column; });
    if (!known) return false;
    if (!hidden) return state.hidden.erase(column) > 0;
    if (state.hidden.count(column) || shown_columns(state, columns).size() <= 1) return false;
    state.hidden.insert(column);
    return true;
}

namespace lists {

namespace {

constexpr std::size_t kMaxSorted = std::size_t(1) << 22;  // rows that are sorted; more stay in the model's order
constexpr std::size_t kMaxCopy = std::size_t(16) << 20;   // bytes put on the clipboard at once
constexpr std::size_t kFitLongest = 20;                   // the longest texts measured to fit a column

// The order of a sort being made: the keys are collected once, then sorted in short runs that are merged two by two,
// all of it cut wherever a build has had enough.
struct SortJob {
    static constexpr std::size_t kRun = 32;

    const TableModel* model = nullptr;
    std::size_t rows = 0;
    std::size_t still = 0;  // of those rows, the ones the model still has; the rest go to the end, never asked about
    bool stale = false;     // the model changed meanwhile: this order is shown, and then another is made
    std::string by;
    bool down = false;
    std::vector<std::string> keys;
    std::vector<std::uint32_t> order, spare;
    std::size_t width = 0;                      // of the runs being merged; 0: the short runs are being sorted
    std::size_t lo = 0, i = 0, j = 0, out = 0;  // where it is: of the pair from lo, the next of each run
    bool merging = false;

    bool less(std::uint32_t a, std::uint32_t b) const {
        if (a >= still || b >= still) return a < b;
        const int way = model->compare(a, b, by);
        if (way != 0) return down ? way > 0 : way < 0;
        return keys[a] < keys[b];
    }

    // True: `order` is the order of all the rows.
    bool step(Slice& slice) {
        if (keys.capacity() < rows) keys.reserve(rows);
        while (keys.size() < rows) {
            keys.push_back(keys.size() < still ? model->key(keys.size()) : std::string());
            if (!slice.more()) return false;
        }
        if (order.empty()) {
            order.resize(rows);
            spare.resize(rows);
            std::iota(order.begin(), order.end(), 0u);
        }
        const auto before = [this](std::uint32_t a, std::uint32_t b) { return less(a, b); };
        while (width == 0) {
            const std::size_t end = std::min(rows, lo + kRun);
            std::stable_sort(order.begin() + std::ptrdiff_t(lo), order.begin() + std::ptrdiff_t(end), before);
            lo = end;
            if (lo == rows) width = kRun, lo = 0;
            if (!slice.more(4 * kRun)) return false;
        }
        while (width < rows) {
            while (lo < rows) {
                const std::size_t mid = std::min(rows, lo + width), end = std::min(rows, lo + 2 * width);
                if (!merging) i = lo, j = mid, out = lo, merging = true;
                while (out < end) {
                    const bool right = j < end && (i >= mid || less(order[j], order[i]));
                    spare[out++] = order[right ? j++ : i++];
                    if (!slice.more() && out < end) return false;
                }
                merging = false;
                lo = end;
            }
            order.swap(spare);
            lo = 0;
            width *= 2;
        }
        return true;
    }
};

// The model's rows in the order of the sort. A large one is sorted over several builds: until then the order it had is
// shown (the model's, the first time), and it is replaced whole.
class TableRows : public ListModel {
public:
    const TableModel* model = nullptr;
    std::vector<std::uint32_t> from, to;  // shown -> model and back; empty: the model's order
    std::string sort, shownSort;          // the one asked for, and the one of `from`
    bool descending = false, shownDescending = false, built = false;
    bool resorted = false;  // the rows are shown by another sort than before
    std::uint64_t source = 0, revisions = 0;
    std::size_t rows = 0;
    std::unique_ptr<SortJob> job;  // the order of `sort`, while it is being made

    std::size_t at(std::size_t i) const { return i < from.size() ? from[i] : i; }
    std::size_t count() const override { return rows; }
    std::string key(std::size_t i) const override { return model->key(at(i)); }
    std::optional<std::size_t> index_of(std::string_view k) const override {
        if (!model) return std::nullopt;
        const auto i = model->index_of(k);
        if (!i || *i >= rows) return std::nullopt;
        return *i < to.size() ? std::size_t(to[*i]) : *i;
    }
    std::string text(std::size_t i) const override { return model->text(at(i)); }
    std::optional<Icon> icon(std::size_t i) const override { return model->icon(at(i)); }
    bool can_rename(std::size_t i) const override { return model->can_rename(at(i)); }
    bool mixed_heights() const override { return model && model->mixed_heights(); }
    float height(std::size_t i) const override { return model->height(at(i)); }
    std::uint64_t revision() const override { return revisions; }

    // Takes what the model and the sort are now. False: they are as they were.
    bool build(const TableModel* of, const std::string& by, bool down) {
        const std::uint64_t revision = of ? of->revision() : 0;
        const std::size_t n = of ? of->count() : 0;
        const bool same = built && model == of && source == revision && rows == n;
        if (same && sort == by && descending == down) return false;
        const bool another = model != of;
        const bool resort = sort != by || descending != down;
        model = of;
        source = revision;
        rows = n;
        sort = by;
        descending = down;
        built = true;
        const bool sorted = !by.empty() && n >= 2 && n <= kMaxSorted;
        bool moved = !same;
        if (!sorted || another) {
            moved = moved || !from.empty();
            resorted = resorted || (!another && shownSort != by);
            from.clear();
            to.clear();
            shownSort.clear();
        } else if (!same && !from.empty()) {  // the order had, of the rows there are now
            from.erase(std::remove_if(from.begin(), from.end(), [n](std::uint32_t i) { return i >= n; }), from.end());
            for (std::size_t i = from.size(); i < n; ++i) from.push_back(static_cast<std::uint32_t>(i));
            back();
        }
        if (!sorted) {
            job.reset();
        } else if (job && !another && !resort && n > kSyncRows) {
            // The model changed while its order is being made: that goes on, or one that keeps changing would never be
            // sorted. What comes out is nearly right, and the next one starts from the model as it is then.
            job->still = std::min(job->still, n);
            job->stale = true;
        } else {
            begin();
            if (n <= kSyncRows) {
                Slice all = Slice::whole();
                moved = step(all) || moved;
            }
        }
        if (moved) ++revisions;
        return moved;
    }

    // Goes on with the sort. True: the rows are shown in the new order.
    bool step(Slice& slice) {
        if (!job || !job->step(slice)) return false;
        from = std::move(job->order);
        if (job->stale) {
            const auto still = static_cast<std::uint32_t>(job->still);
            from.erase(std::remove_if(from.begin(), from.end(), [still](std::uint32_t i) { return i >= still; }),
                       from.end());
            for (std::size_t i = still; i < rows; ++i) from.push_back(static_cast<std::uint32_t>(i));
        }
        back();
        resorted = resorted || (!shownSort.empty() || rows > kSyncRows ? shownSort != job->by : true);
        resorted = resorted || shownDescending != job->down;
        shownSort = job->by;
        shownDescending = job->down;
        if (job->stale)
            begin();
        else
            job.reset();
        return true;
    }

private:
    void begin() {
        job = std::make_unique<SortJob>();
        job->model = model;
        job->rows = job->still = rows;
        job->by = sort;
        job->down = descending;
    }
    void back() {
        to.resize(from.size());
        for (std::size_t i = 0; i < from.size(); ++i) to[from[i]] = static_cast<std::uint32_t>(i);
    }
};

// Kept by the table's id.
struct TableMem {
    TableState own;
    TableRows rows;
    double across = 0.0;  // how far the columns that are not frozen are scrolled
    float given = 0.0f;   // what their boxes were told
    float startWidth = 0.0f;
    std::optional<float> before;  // the width the state had when a resize began
    bool hadWidth = false;
    std::string moving;  // the column whose header is dragged
    std::size_t movingTo = 0;
    float barGrab = 0.0f;
    bool barHeld = false;
};

struct Column {
    const TableColumn* spec = nullptr;
    float width = 0.0f;
};

std::string one_line(std::string text) {
    for (char& c : text)
        if (c == '\t' || c == '\n' || c == '\r') c = ' ';
    return text;
}

class TableView : public View {
public:
    TableView(Ui& ui, std::string_view key, ViewSpec spec, TableMem& table, const TableProps& props, TableResult& out)
        : View(ui, key, std::move(spec), &table.rows, out), table_(table), props_(props), result_(out),
          state_(props.state ? *props.state : table.own), headerId_(id_ + "/header"), across_(id_ + "/across/bar") {
        lay_columns();
        rebuild();
    }

private:
    // ---- The columns ------------------------------------------------------------------------------------------------
    float width_of(const TableColumn& column) const {
        const auto it = state_.width.find(column.key);
        float w = it != state_.width.end() ? it->second : column.width;
        if (!std::isfinite(w)) w = 120.0f;
        return std::clamp(w, least_of(column), kMostWidth);
    }
    static float least_of(const TableColumn& column) {
        return std::isfinite(column.minWidth) ? std::clamp(column.minWidth, kLeastWidth, kMostWidth) : kLeastWidth;
    }

    void lay_columns() {
        shown_.clear();
        frozenWidth_ = restWidth_ = 0.0f;
        for (const std::string& key : shown_columns(state_, props_.columns)) {
            const auto it = std::find_if(props_.columns.begin(), props_.columns.end(),
                                         [&](const TableColumn& c) { return c.key == key; });
            if (it != props_.columns.end()) shown_.push_back({&*it, width_of(*it)});
        }
        frozen_ = std::min<std::size_t>(std::size_t(std::max(0, props_.frozen)), shown_.size());
        for (std::size_t i = 0; i < shown_.size(); ++i) (i < frozen_ ? frozenWidth_ : restWidth_) += shown_[i].width;
        if (props_.cells && !column_at(selection().column) && !shown_.empty()) {
            selection().column = selection().anchorColumn = shown_.front().spec->key;
        }
    }

    std::optional<std::size_t> column_at(std::string_view key) const {
        for (std::size_t i = 0; i < shown_.size(); ++i)
            if (shown_[i].spec->key == key) return i;
        return std::nullopt;
    }

    // The id of the cell of a column under a row's (or under the header's).
    std::string cell_id(const std::string& under, std::size_t column) const {
        return row_id(column < frozen_ ? under : under + "/~scroll", shown_[column].spec->key);
    }

    bool rebuild() {
        const bool sortable = std::any_of(props_.columns.begin(), props_.columns.end(),
                                          [&](const TableColumn& c) { return c.key == state_.sort && c.sortable; });
        const std::string by = sortable ? state_.sort : std::string();
        bool moved = table_.rows.build(props_.model, by, state_.descending);
        if (!stepped_ && table_.rows.job) {  // one part of a long sort in each build
            stepped_ = true;
            Slice slice;
            if (table_.rows.step(slice)) ++table_.rows.revisions, moved = true;
        }
        // Another order is not followed: the view stays where it is.
        if (table_.rows.resorted) mem_.anchorKey.clear();
        table_.rows.resorted = false;
        return moved;
    }
    bool refresh() override { return rebuild(); }
    bool settled() const override { return !table_.rows.job; }

    double across_view() const {
        return measured_ ? std::max(0.0, double(body_.w / scale_) - double(frozenWidth_)) : 0.0;
    }
    double across_most() const { return measured_ ? std::max(0.0, double(restWidth_) - across_view()) : 0.0; }

    void show_column(std::size_t column) {
        if (column < frozen_ || column >= shown_.size() || !measured_) return;
        double left = 0.0;
        for (std::size_t i = frozen_; i < column; ++i) left += shown_[i].width;
        const double right = left + shown_[column].width;
        if (right > table_.across + across_view()) table_.across = right - across_view();
        if (left < table_.across) table_.across = left;
    }

    void changed_layout() {
        result_.layoutChanged = true;
        ui_.invalidate();
    }

    void set_width(const TableColumn& column, float width) {
        const float used = std::clamp(width, least_of(column), kMostWidth);
        if (used == width_of(column)) return;
        state_.width[column.key] = used;
        changed_layout();
    }

    void sort_by(const TableColumn& column) {
        if (!column.sortable) return;
        if (state_.sort != column.key) {
            state_.sort = column.key;
            state_.descending = false;
        } else if (!state_.descending) {
            state_.descending = true;
        } else {
            state_.sort.clear();
            state_.descending = false;
        }
        changed_layout();
    }

    // Puts `key` before the column that is `at`th among the other ones shown; past the last: after it.
    void move_column(const std::string& key, std::size_t at) {
        std::vector<std::string> others;
        for (const Column& c : shown_)
            if (c.spec->key != key) others.push_back(c.spec->key);
        std::vector<std::string> all = ordered_columns(state_, props_.columns);
        const std::vector<std::string> was = all;
        all.erase(std::remove(all.begin(), all.end(), key), all.end());
        auto where = all.end();
        if (at < others.size())
            where = std::find(all.begin(), all.end(), others[at]);
        else if (!others.empty())
            where = std::next(std::find(all.begin(), all.end(), others.back()));
        all.insert(where, key);
        if (all == was) return;
        state_.order = std::move(all);
        changed_layout();
    }

    // As wide as its name and as its widest text among the rows seen and the longest ones.
    void fit(const TableColumn& column) {
        TextLook look;
        const float padding = 2.0f * ui_.theme().space(Space::X6);
        float wide = ui_.text_width(ui_.strings().resolve(column.name), look) + ui_.theme().iconSize +
                     ui_.theme().size(Size::Grip) + padding;
        const auto measure = [&](std::size_t row) {
            const std::string text = clipped(props_.model->cell(row, column.key), kMaxRowName);
            wide = std::max(wide, ui_.text_width(text, look) + padding);
        };
        if (props_.model) {
            for (const Declared& row : mem_.rows)
                if (const auto i = props_.model->index_of(row.key)) measure(*i);
            std::vector<std::pair<std::size_t, std::size_t>> longest;  // bytes, row: the shortest first
            const auto longer = [](const auto& a, const auto& b) { return a.first > b.first; };
            for (std::size_t i = 0; i < props_.model->count(); ++i) {
                const std::size_t bytes = props_.model->cell(i, column.key).size();
                if (longest.size() == kFitLongest && bytes <= longest.front().first) continue;
                if (longest.size() == kFitLongest) {
                    std::pop_heap(longest.begin(), longest.end(), longer);
                    longest.pop_back();
                }
                longest.emplace_back(bytes, i);
                std::push_heap(longest.begin(), longest.end(), longer);
            }
            for (const auto& [bytes, row] : longest) measure(row);
        }
        set_width(column, std::ceil(wide));
    }

    // ---- Input ------------------------------------------------------------------------------------------------------
    void header_input(std::size_t i) {
        const TableColumn& column = *shown_[i].spec;
        const std::string cell = cell_id(headerId_, i);
        const Response r = ui_.response(cell);
        const Response grip = ui_.response(cell + "/grip");
        if (r.focusGained) show_column(i);
        if (r.context) result_.headerContext = column.key;
        if (r.clicked() && !r.dragEnded) sort_by(column);
        for (const FieldInput& input : r.input) {
            if (input.kind != FieldInput::Kind::Key) continue;
            const std::uint8_t primary = ui_.input_settings().mac ? mods::kSuper : mods::kCtrl;
            const bool side = input.key == UiKey::Left || input.key == UiKey::Right;
            const int way = input.key == UiKey::Left ? -1 : 1;
            if (side && input.modifiers == primary) {
                const std::size_t at = way < 0 ? (i > 0 ? i - 1 : 0) : i + 1;
                move_column(column.key, at);
            } else if (side && input.modifiers == mods::kShift) {
                set_width(column, width_of(column) + float(way) * 8.0f);
            } else if (input.key == UiKey::Enter && input.modifiers == mods::kShift) {
                fit(column);
            }
        }

        // Its header dragged: the column goes where the pointer is.
        if (r.dragStarted) table_.moving = column.key;
        if (table_.moving == column.key && (r.dragging || r.dragEnded)) {
            const float x = ui_.last_rect(cell).x + r.pointer.x * scale_;
            std::size_t at = 0;
            for (std::size_t other = 0; other < shown_.size(); ++other) {
                if (other == i) continue;
                const Rect rect = ui_.last_rect(cell_id(headerId_, other));
                if (x > rect.x + rect.w * 0.5f) ++at;
            }
            table_.movingTo = at;
            if (r.dragEnded) {
                if (!r.dragCancelled) move_column(column.key, at);
                table_.moving.clear();
            }
        }
        if (table_.moving == column.key && r.dragCancelled) table_.moving.clear();

        if (grip.dragStarted) {
            const auto it = state_.width.find(column.key);
            table_.hadWidth = it != state_.width.end();
            table_.before = table_.hadWidth ? std::optional<float>(it->second) : std::nullopt;
            table_.startWidth = width_of(column);
        }
        if (grip.dragCancelled) {
            if (table_.hadWidth && table_.before)
                state_.width[column.key] = *table_.before;
            else
                state_.width.erase(column.key);
            changed_layout();
        } else if (grip.dragging || grip.dragEnded) {
            set_width(column, table_.startWidth + grip.dragTotal.x);
        }
        if (grip.doubleClicked) fit(column);
        if (grip.setValue && grip.setValue->is_number())
            set_width(column, float(std::clamp(grip.setValue->get<double>(), 0.0, double(kMostWidth))));
    }

    void across_input() {
        // A scroll of one of the boxes that came from elsewhere (the registry) is taken.
        const auto taken = [&](const std::string& box) {
            if (!ui_.has_state(box)) return false;
            const float now = ui_.scroll_offset(box).x;
            if (std::abs(now - table_.given) <= 2.0f) return false;
            table_.across = double(now);
            return true;
        };
        if (measured_ && !taken(headerId_ + "/~scroll"))
            for (const Declared& row : mem_.rows)
                if (taken(row.id + "/~scroll")) break;

        for (const std::string& area : {bodyId_, headerId_}) {
            const Response r = ui_.response(area);
            if (r.wheel.x != 0.0f && std::isfinite(r.wheel.x))
                table_.across += double(r.preciseWheel ? r.wheel.x : r.wheel.x * ui_.input_settings().wheelStep);
        }

        const Response bar = ui_.response(across_);
        const float length = ui_.last_rect(across_).w / scale_;
        const double most = across_most();
        if ((bar.pressed || bar.clicked()) && most > 0.0 && length > 0.0f) {
            const float thumb = thumb_across(length);
            const float left = float(table_.across / most) * (length - thumb);
            if (!table_.barHeld) {
                const float p = bar.pointer.x;
                table_.barGrab = p >= left && p <= left + thumb ? p - left : thumb * 0.5f;
                table_.barHeld = true;
            }
            if (length > thumb)
                table_.across =
                    double(std::clamp((bar.pointer.x - table_.barGrab) / (length - thumb), 0.0f, 1.0f)) * most;
        }
        if (!bar.pressed) table_.barHeld = false;
    }

    float thumb_across(float length) const {
        const float least = 3.0f * ui_.theme().size(Size::Bar);
        return std::min(length, std::max(least, float(double(length) * across_view() / double(restWidth_))));
    }

    void read_input() override {
        for (std::size_t i = 0; i < shown_.size(); ++i) header_input(i);
        lay_columns();
        across_input();
    }

    void row_input(std::size_t i, const Declared& declared) override {
        if (!props_.cells) return;
        for (std::size_t c = 0; c < shown_.size(); ++c) {
            const Response r = ui_.response(cell_id(declared.id, c));
            const std::string& column = shown_[c].spec->key;
            out_.hovered = out_.hovered || r.hovered;
            if (r.clicked()) {
                out_.clicked = true;
                const bool extend = props_.multiple && (r.modifiers & mods::kShift) != 0;
                const bool same = selection().column == column;
                if (!extend) selection().anchorColumn = column;
                selection().column = column;
                if (!same) out_.changed = true;
                click(i, extend ? mods::kShift : std::uint8_t(0));
            }
            if (r.doubleClicked) out_.activated = declared.key;
            if (r.context) {
                if (!selection().contains(declared.key)) select_only(declared.key);
                selection().cursor = declared.key;
                mem_.cursorRow = i;
                selection().column = selection().anchorColumn = column;
                out_.context = declared.key;
            }
        }
    }

    // The columns from the first to the last selected cell; of rows, all of them.
    std::pair<std::size_t, std::size_t> column_range() const {
        if (shown_.empty()) return {0, 0};
        if (!props_.cells) return {0, shown_.size() - 1};
        const std::size_t a = column_at(selection().anchorColumn).value_or(0);
        const std::size_t b = column_at(selection().column).value_or(0);
        return {std::min(a, b), std::max(a, b)};
    }

    void copy() {
        if (!props_.model || shown_.empty()) return;
        const auto [first, last] = column_range();
        std::string text;
        bool any = false;
        for (const std::string& key : selected_in_order()) {
            const auto row = props_.model->index_of(key);
            if (!row) continue;
            if (any) text += '\n';
            any = true;
            for (std::size_t c = first; c <= last; ++c) {
                if (c != first) text += '\t';
                text += one_line(props_.model->cell(*row, shown_[c].spec->key));
                if (text.size() > kMaxCopy) return;  // all of it or nothing
            }
        }
        if (!any) return;
        ui_.clipboard().set(text);
        result_.copied = std::move(text);
    }

    bool key_input(const FieldInput& input) override {
        const std::uint8_t primary = ui_.input_settings().mac ? mods::kSuper : mods::kCtrl;
        if (input.key == UiKey::C && input.modifiers == primary) {
            copy();
            return true;
        }
        const bool side = input.key == UiKey::Left || input.key == UiKey::Right;
        if (!props_.cells) {
            if (!side || input.modifiers != 0) return false;
            table_.across += (input.key == UiKey::Left ? -1.0 : 1.0) * double(ui_.input_settings().wheelStep);
            return true;
        }
        if (count() == 0 || shown_.empty()) return true;
        const bool extend = props_.multiple && (input.modifiers & mods::kShift) != 0;
        const std::uint8_t modifiers = extend ? mods::kShift : std::uint8_t(0);
        const auto cursor = cursor_index();
        const std::size_t here = cursor.value_or(0), last = count() - 1;
        const std::size_t seen = std::size_t(view_ / double(lineHeight_));
        const std::size_t page = seen > 1 ? seen - 1 : 1;
        std::optional<std::size_t> to;
        switch (input.key) {
            case UiKey::Up: to = cursor && here > 0 ? here - 1 : 0; break;
            case UiKey::Down: to = cursor ? std::min(here + 1, last) : 0; break;
            case UiKey::PageUp: to = here > page ? here - page : 0; break;
            case UiKey::PageDown: to = std::min(here + page, last); break;
            case UiKey::Home: to = 0; break;
            case UiKey::End: to = last; break;
            case UiKey::Left:
            case UiKey::Right: {
                const std::size_t c = column_at(selection().column).value_or(0);
                const std::size_t next =
                    input.key == UiKey::Left ? (c > 0 ? c - 1 : 0) : std::min(c + 1, shown_.size() - 1);
                selection().column = shown_[next].spec->key;
                if (!extend) {
                    selection().anchorColumn = selection().column;
                    if (cursor) select_only(selection().cursor);
                }
                if (next != c) out_.changed = true;
                if (!cursor) move(0, 0);
                show_column(next);
                return true;
            }
            case UiKey::A:
                if ((input.modifiers & primary) == 0 || !props_.multiple) return false;
                select_range(0, last, false);
                selection().anchorColumn = shown_.front().spec->key;
                selection().column = shown_.back().spec->key;
                return true;
            case UiKey::Space: return true;
            default: return false;
        }
        if (!extend) selection().anchorColumn = selection().column;
        move(*to, modifiers);
        return true;
    }

    // ---- Renaming ---------------------------------------------------------------------------------------------------
    std::string rename_column() const override {
        if (props_.cells && column_at(selection().column)) return selection().column;
        return shown_.empty() ? std::string() : shown_.front().spec->key;
    }
    std::string rename_value(std::size_t row, const std::string& column) const override {
        return props_.model ? props_.model->cell(table_.rows.at(row), column) : std::string();
    }
    std::string field_id(const std::string& rowId, const std::string& column) const override {
        const auto c = column_at(column);
        return (c ? cell_id(rowId, *c) : rowId) + "/rename";
    }

    // ---- Declaring --------------------------------------------------------------------------------------------------
    float body_width() const override {
        return std::min(frozenWidth_ + restWidth_, 3.0f * ui_.theme().size(Size::Field));
    }
    bool wheel_wanted() const override { return across_most() > 0.5; }
    // The rows kept here are built from the caller's model: that one says whether they are still right.
    Stamp source_stamp() const override {
        return props_.model ? Stamp{props_.model->count(), props_.model->revision()} : Stamp{};
    }
    const ListModel* checked_rows() const override { return props_.model; }

    void header_cell(std::size_t i) {
        const TableColumn& column = *shown_[i].spec;
        const bool sorted = state_.sort == column.key && column.sortable;
        NodeDesc d;
        d.kind = "columnHeader";
        d.role = Role::Button;
        d.name = column.name;
        if (sorted) d.value = state_.descending ? "descending" : "ascending";
        d.input.click = true;
        d.input.focus = true;
        d.input.drag = true;
        d.input.context = true;
        d.decor.skin = Skin::Header;
        d.layout.direction = Direction::Row;
        d.layout.align = Align::Center;
        d.layout.alignSelf = Align::Stretch;
        d.layout.width = d.layout.minWidth = shown_[i].width;
        d.layout.shrink = 0.0f;
        ui_.open(row_node_key(column.key), d);
        NodeDesc label;
        label.kind = "text";
        label.text = column.name;
        label.decor.ink = ColorRole::TextDim;
        label.layout.grow = 1.0f;
        label.layout.minWidth = 0.0f;
        label.layout.paddingX = Space::X6;
        ui_.leaf("label", label);
        if (sorted) {
            NodeDesc arrow;
            arrow.kind = "icon";
            arrow.layout.width = arrow.layout.height = ui_.theme().iconSize;
            arrow.layout.shrink = 0.0f;
            arrow.decor.icon = state_.descending ? Icon::ChevronDown : Icon::ChevronUp;
            arrow.decor.ink = ColorRole::TextDim;
            ui_.leaf("arrow", arrow);
        }
        NodeDesc grip;
        grip.kind = "columnGrip";
        grip.role = Role::Splitter;
        grip.name = "toolui.lists.resize"_k;
        grip.value = std::round(shown_[i].width);
        grip.input.click = true;
        grip.input.drag = true;
        grip.input.set = true;
        grip.decor.skin = Skin::Splitter;
        grip.layout.width = grip.layout.minWidth = ui_.theme().size(Size::Grip);
        grip.layout.shrink = 0.0f;
        grip.layout.alignSelf = Align::Stretch;
        ui_.leaf("grip", grip);
        ui_.close();
    }

    NodeDesc scrolled_box() const {
        NodeDesc box;
        box.kind = "scrolled";
        box.layout.direction = Direction::Row;
        box.layout.alignSelf = Align::Stretch;
        box.layout.width = 0.0f;
        box.layout.minWidth = 0.0f;
        box.layout.grow = 1.0f;
        box.layout.scroll = ScrollAxis::X;
        box.layout.ownScroll = true;
        return box;
    }

    void before_rows() override {
        table_.across = std::max(0.0, table_.across);
        if (measured_) table_.across = std::min(table_.across, across_most());
        table_.given = float(table_.across);

        NodeDesc head;
        head.kind = "header";
        head.layout.direction = Direction::Row;
        head.layout.height = head.layout.minHeight = ui_.theme().size(Size::Control);
        head.layout.shrink = 0.0f;
        head.input.group = FocusGroup::Horizontal;
        head.input.wheel = wheel_wanted();
        head.input.wheelAxes = ScrollAxis::X;
        ui_.open("header", head);
        for (std::size_t i = 0; i < frozen_; ++i) header_cell(i);
        ui_.open("~scroll", scrolled_box());
        for (std::size_t i = frozen_; i < shown_.size(); ++i) header_cell(i);
        ui_.close();
        ui_.set_scroll(headerId_ + "/~scroll", {table_.given, 0.0f});
        if (measured_ && total() - view_ > 0.5) {  // the room of the scroll bar of the rows
            NodeDesc room;
            room.layout.width = ui_.theme().size(Size::Bar);
            room.layout.shrink = 0.0f;
            ui_.leaf("room", room);
        }
        // Where the header that is dragged would go.
        if (const auto moved = column_at(table_.moving)) {
            std::vector<std::size_t> others;
            for (std::size_t i = 0; i < shown_.size(); ++i)
                if (i != *moved) others.push_back(i);
            if (!others.empty()) {
                const bool past = table_.movingTo >= others.size();
                const Rect at = ui_.last_rect(cell_id(headerId_, past ? others.back() : others[table_.movingTo]));
                Overlay where;
                where.rect = Rect{(past ? at.x + at.w : at.x) - scale_, at.y, 2.0f * scale_, at.h};
                where.side = Side::Center;
                NodeDesc mark;
                mark.kind = "dropMark";
                mark.overlay = where;
                mark.decor.skin = Skin::DropMark;
                mark.input.passThrough = true;
                mark.layout.width = 2.0f;
                mark.layout.height = at.h / scale_;
                ui_.leaf("~column", mark);
            }
        }
        ui_.close();
    }

    void cell(std::size_t row, const RowInfo& info, std::size_t c, std::pair<std::size_t, std::size_t> range) {
        const std::string& column = shown_[c].spec->key;
        const std::string text = props_.model->cell(table_.rows.at(row), column);
        const bool selected = info.selected && (!props_.cells || (c >= range.first && c <= range.second));
        NodeDesc d;
        d.kind = "cell";
        d.role = Role::Cell;
        d.name = literal_text(clipped(text, kMaxRowName));
        d.layout.direction = Direction::Row;
        d.layout.align = Align::Center;
        d.layout.alignSelf = Align::Stretch;
        d.layout.width = d.layout.minWidth = shown_[c].width;
        d.layout.shrink = 0.0f;
        d.layout.paddingX = Space::X6;
        d.layout.gap = Space::X6;
        if (props_.cells) {
            d.selected = selected;
            d.decor.skin = Skin::Row;
            d.decor.cursor = info.cursor && column == selection().column && keys_shown();
            d.input.click = true;
            d.input.context = true;
            d.input.dragUp = draggable();
        }
        ui_.open(row_node_key(column), d);
        if (!rename_field(info.key, column, text)) {
            if (props_.cell) {
                props_.cell(ui_, {row, info.key, column, text, selected});
            } else {
                NodeDesc label;
                label.kind = "text";
                label.role = Role::Text;
                label.text = literal_text(clipped(text, kMaxRowName));
                label.layout.grow = 1.0f;
                label.layout.minWidth = 0.0f;
                ui_.leaf("label", label);
            }
        }
        ui_.close();
    }

    // Of a row that a change of the model cut short: only the cell being renamed, if it is this one.
    void renamed_cell(const std::string& key, std::size_t c) {
        const std::string& column = shown_[c].spec->key;
        if (mem_.renaming != key || mem_.renameColumn != column) return;
        NodeDesc d;
        d.layout.direction = Direction::Row;
        d.layout.alignSelf = Align::Stretch;
        d.layout.width = d.layout.minWidth = shown_[c].width;
        d.layout.shrink = 0.0f;
        d.layout.paddingX = Space::X6;
        ui_.open(row_node_key(column), d);
        rename_field(std::string(key), column, std::string(mem_.renameValue));
        ui_.close();
    }

    void declare_renamed() override {
        const auto c = column_at(mem_.renameColumn);
        if (!c) return;
        const std::string key = mem_.renaming;
        NodeDesc desc;
        desc.layout.direction = Direction::Row;
        desc.layout.height = desc.layout.minHeight = lineHeight_;
        desc.layout.shrink = 0.0f;
        ui_.open(row_node_key(key), desc);
        if (*c < frozen_) {
            renamed_cell(key, *c);
        } else {
            ui_.open("~scroll", scrolled_box());
            renamed_cell(key, *c);
            ui_.close();
            ui_.set_scroll(row_id(bodyId_, key) + "/~scroll", {table_.given, 0.0f});
        }
        ui_.close();
    }

    void declare_row(std::size_t row, const std::string& nodeKey) override {
        NodeDesc desc;
        const RowInfo info = row_desc(row, desc);
        if (props_.cells) {
            desc.selected = false;
            desc.decor.cursor = false;
        }
        desc.layout.direction = Direction::Row;
        desc.layout.height = desc.layout.minHeight = float(line_size(row));
        ui_.open(nodeKey, desc);
        const auto range = column_range();
        const std::string rowId = row_id(bodyId_, nodeKey);
        // A cell's callback may change the model: then the row's place is not this one's any more.
        for (std::size_t c = 0; c < frozen_; ++c) changed() ? renamed_cell(info.key, c) : cell(row, info, c, range);
        ui_.open("~scroll", scrolled_box());
        for (std::size_t c = frozen_; c < shown_.size(); ++c)
            changed() ? renamed_cell(info.key, c) : cell(row, info, c, range);
        ui_.close();
        ui_.set_scroll(rowId + "/~scroll", {table_.given, 0.0f});
        ui_.close();
    }

    // The bar of the columns that scroll sideways, under them.
    void after_rows() override {
        const double most = across_most();
        if (most <= 0.5) return;
        NodeDesc line;
        line.layout.direction = Direction::Row;
        line.layout.shrink = 0.0f;
        line.layout.height = line.layout.minHeight = ui_.theme().size(Size::Bar);
        ui_.open("across", line);
        NodeDesc room;
        room.layout.width = room.layout.minWidth = frozenWidth_;
        room.layout.shrink = 0.0f;
        ui_.leaf("room", room);
        const float length = float(across_view());
        const float thumb = thumb_across(length);
        const float least = std::min(thumb, 3.0f * ui_.theme().size(Size::Bar));
        const float left = float(std::clamp(table_.across / most, 0.0, 1.0)) * (length - thumb);
        NodeDesc bar;
        bar.kind = "scrollBar";
        bar.input.click = true;
        bar.input.drag = true;
        bar.layout.direction = Direction::Row;
        bar.layout.width = 0.0f;
        bar.layout.minWidth = 0.0f;
        bar.layout.grow = 1.0f;
        bar.layout.scroll = ScrollAxis::X;
        bar.layout.ownScroll = true;
        ui_.open("bar", bar);
        NodeDesc before;
        before.layout.width = 0.0f;
        before.layout.minWidth = 0.0f;
        before.layout.grow = left;
        ui_.leaf("before", before);
        NodeDesc handle;
        handle.kind = "thumb";
        handle.decor.skin = Skin::Thumb;
        handle.layout.width = handle.layout.minWidth = least;
        handle.layout.grow = thumb - least;
        ui_.leaf("thumb", handle);
        NodeDesc past = before;
        past.layout.grow = std::max(0.0f, length - thumb - left);
        ui_.leaf("past", past);
        ui_.close();
        ui_.close();
    }

    TableMem& table_;
    const TableProps& props_;
    TableResult& result_;
    TableState& state_;
    std::string headerId_, across_;
    std::vector<Column> shown_;
    std::size_t frozen_ = 0;
    float frozenWidth_ = 0.0f, restWidth_ = 0.0f;
    bool stepped_ = false;  // this build has done its part of a long sort
};

}  // namespace
}  // namespace lists

TableResult table(Ui& ui, std::string_view key, const TableProps& props) {
    TableResult out;
    lists::ViewSpec spec;
    spec.kind = "table";
    spec.role = Role::Table;
    spec.rowRole = Role::Row;
    spec.selection = props.selection;
    spec.multiple = props.multiple;
    spec.renamable = props.renamable;
    spec.renameCheck = &props.renameCheck;
    spec.dropBetween = props.dropBetween;
    spec.dropInto = props.dropInto;
    spec.name = props.name;
    spec.placeholder = props.placeholder;
    spec.drag = &props.drag;
    spec.accept = &props.accept;
    spec.tooltip = props.tooltip;
    spec.reason = props.reason;
    spec.enabled = props.enabled;
    spec.shown = props.shown;
    spec.layout = props.layout;
    lists::TableMem& mem = ui.state<lists::TableMem>(ui.child_id(key));
    lists::TableView(ui, key, std::move(spec), mem, props, out).run();
    return out;
}

}  // namespace fa::toolui
